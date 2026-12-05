"""Deterministic first-party architecture and tileable PBR draft maps.
No downloaded assets or third-party dependencies. Output: build/visual-kit.
"""
from pathlib import Path
import math
import struct
import zlib
import hashlib
import json

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "build" / "visual-kit"
N = 512

# Periodic layered value noise, with all frequencies dividing the tile.
def lattice(x, y, seed):
    n = (x * 374761393 + y * 668265263 + seed * 2246822519) & 0xffffffff
    n = ((n ^ (n >> 13)) * 1274126177) & 0xffffffff
    return (n ^ (n >> 16)) / 4294967295


def noise(u, v, nx, ny, seed):
    x, y = u * nx, v * ny
    ix, iy = math.floor(x), math.floor(y)
    a, b = x - ix, y - iy
    a, b = a*a*(3-2*a), b*b*(3-2*b)
    p = lattice(ix % nx, iy % ny, seed)
    q = lattice((ix+1) % nx, iy % ny, seed)
    r = lattice(ix % nx, (iy+1) % ny, seed)
    s = lattice((ix+1) % nx, (iy+1) % ny, seed)
    return (p*(1-a)+q*a)*(1-b)+(r*(1-a)+s*a)*b


def clamp(v):
    return max(0, min(255, round(v)))


def png(path, rows, channels):
    assert len(rows) == N and all(len(r) == N*channels for r in rows)
    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag+data))
    header = struct.pack(">IIBBBBB", N, N, 8, 2 if channels == 3 else 0, 0, 0, 0)
    payload = b"".join(b"\0" + r for r in rows)
    data = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header)
    data += chunk(b"IDAT", zlib.compress(payload, 9)) + chunk(b"IEND", b"")
    path.write_bytes(data)


MATERIALS = {
    "carved_timber": ((107, 72, 48), 174, 0, 2.8),
    "mist_slate": ((72, 101, 105), 192, 0, 2.2),
    "paper_plaster": ((208, 188, 151), 215, 0, 1.2),
    "aged_brass": ((173, 126, 62), 105, 235, 0.9),
}


def relief(name, u, v):
    fine = noise(u, v, 64, 64, 12)
    coarse = noise(u, v, 8, 8, 31)
    if name == "carved_timber":
        warp = noise(u, v, 4, 4, 19) * 0.06
        grain = 0.5 + 0.5*math.sin(math.tau*(u*12+warp+noise(u, v, 12, 3, 4)*0.25))
        return 0.58*grain + 0.26*noise(u, v, 48, 4, 23) + 0.16*fine
    if name == "mist_slate":
        layers = 0.5 + 0.5*math.sin(math.tau*(v*8+0.4*noise(u, v, 8, 4, 8)))
        return 0.4*layers + 0.35*coarse + 0.25*fine
    if name == "paper_plaster":
        return 0.55*fine + 0.45*coarse
    return 0.4*noise(u, v, 96, 8, 17) + 0.6*coarse


def material_maps(name, spec):
    color, rough, metal, strength = spec
    h = [[relief(name, x/N, y/N) for x in range(N)] for y in range(N)]
    colors, normals, roughs, metals = [], [], [], []
    for y in range(N):
        cr, nr, rr, mr = bytearray(), bytearray(), bytearray(), bytearray()
        for x in range(N):
            q = h[y][x]
            patina = noise(x/N, y/N, 8, 8, 91)
            delta = (q-0.5)*46 + (patina-0.5)*18
            cr.extend(clamp(c + delta) for c in color)
            # Tangent-space +Y normal, periodic finite differences.
            dx = (h[y][(x+1)%N] - h[y][(x-1)%N])*strength
            dy = (h[(y+1)%N][x] - h[(y-1)%N][x])*strength
            length = math.sqrt(dx*dx+dy*dy+1)
            nr.extend(clamp((a/length*0.5+0.5)*255) for a in (-dx, dy, 1))
            rr.append(clamp(rough + (0.5-q)*36 + (patina-0.5)*24))
            mr.append(clamp(metal - 50*patina if metal else 0))
        colors.append(bytes(cr)); normals.append(bytes(nr))
        roughs.append(bytes(rr)); metals.append(bytes(mr))
    for suffix, rows, channels in [
        ("Color", colors, 3), ("Normal", normals, 3),
        ("Roughness", roughs, 1), ("Metalness", metals, 1),
    ]:
        png(OUT / f"{name}_{suffix}.png", rows, channels)


class Mesh:
    """Closed components with tiled per-face UVs; not a baked atlas."""
    def __init__(self, name):
        self.name = name
        self.vertices = []
        self.uv = []
        self.faces = []

    def prism(self, xz, y0, y1, material):
        # xz is counterclockwise in the x-z plane.
        n = len(xz)
        base = len(self.vertices)
        self.vertices.extend((x, y, z) for y in (y0, y1) for x, z in xz)
        def tri(a,b,c,uv):
            offset = len(self.uv)
            self.uv.extend(uv)
            self.faces.append((material, [(base+i+1, offset+j+1) for j,i in enumerate((a,b,c))]))
        for i in range(1,n-1):
            tri(0,i,i+1,[(0,0),(1,0),(1,1)])
            tri(n,n+i+1,n+i,[(0,0),(1,1),(1,0)])
        for i in range(n):
            j = (i+1)%n
            tri(i,n+i,n+j,[(0,0),(0,1),(1,1)])
            tri(i,n+j,j,[(0,0),(1,1),(1,0)])

    def box(self, center, size, material, bevel=0.04, yaw=0):
        x,y,z = center
        a,b,c = (s/2 for s in size)
        d = min(bevel,a*0.45,c*0.45)
        points = [(-a+d,-c),(a-d,-c),(a,-c+d),(a,c-d),
                  (a-d,c),(-a+d,c),(-a,c-d),(-a,-c+d)]
        co,si = math.cos(yaw),math.sin(yaw)
        self.prism([(x+px*co-pz*si,z+px*si+pz*co) for px,pz in points],y-b,y+b,material)

    def export(self):
        lines = [f"# Original Project Rob modular {self.name}", "mtllib architecture.mtl", f"o {self.name}", "s off"]
        lines += ["v %.6f %.6f %.6f" % p for p in self.vertices]
        lines += ["vt %.6f %.6f" % p for p in self.uv]
        current = None
        for material, face in self.faces:
            if current != material:
                lines.append("usemtl "+material); current=material
            lines.append("f "+" ".join(f"{i}/{j}" for i,j in face))
        path = OUT / (self.name+".obj")
        path.write_text("\n".join(lines)+"\n",encoding="utf-8")
        assert 0 < len(self.faces) <= 8000
        print(f"{self.name}: {len(self.faces)} triangles")
        return len(self.faces)


def architecture():
    # Facade with recessed-looking timber, small panes, carved cornice and stone plinth.
    wall = Mesh("timber_facade")
    wall.box((0,2.75,0),(8,5.5,0.5),"paper_plaster")
    wall.box((0,0.35,0.05),(8.4,0.7,0.8),"mist_slate")
    for x in (-3.8,0,3.8):
        wall.box((x,2.75,0.34),(0.32,5.5,0.28),"carved_timber")
    for y in (0.8,3.2,5.4):
        wall.box((0,y,0.37),(8.2,0.24,0.3),"carved_timber")
    for x in (-2,2):
        for dx in (-0.73,0.73):
            wall.box((x+dx,4.25,0.48),(0.18,1.65,0.2),"carved_timber")
        for dy in (-0.76,0,0.76):
            wall.box((x,4.25+dy,0.48),(1.6,0.16,0.2),"carved_timber")
        for dx in (-0.34,0.34):
            wall.box((x+dx,4.25,0.42),(0.58,1.38,0.12),"enamel_glass")
    for i in range(12):
        wall.box((-3.8+i*0.69,5.65,0.40),(0.36,0.38,0.38),"carved_timber")
    # Standalone repeating cornice and roof shingles, modeled as separate components.
    roof = Mesh("slate_roof_panel")
    roof.box((0,0,0),(5.4,0.25,8.5),"mist_slate")
    for row in range(8):
        for col in range(7):
            x = -2.28+col*0.76+(row%2)*0.12
            z = -3.68+row*1.02
            roof.box((x,0.18+row*0.009,z),(0.74,0.13,1.08),"mist_slate",0.08)
    rail = Mesh("brass_bridge_rail")
    rail.box((0,1.7,0),(6,0.25,0.3),"aged_brass")
    rail.box((0,0.42,0),(6,0.18,0.2),"carved_timber")
    for x in (-2.7,-0.9,0.9,2.7):
        rail.box((x,0.9,0),(0.24,1.8,0.24),"aged_brass")
        rail.box((x,1.85,0),(0.36,0.18,0.36),"aged_brass")
    return {mesh.name+".obj":mesh.export() for mesh in (wall,roof,rail)}


def main():
    OUT.mkdir(parents=True,exist_ok=True)
    mtl = []
    for name, (rgb, _, _, _) in MATERIALS.items():
        mtl += ["newmtl "+name,"Kd "+" ".join(f"{c/255:.4f}" for c in rgb),
                f"map_Kd {name}_Color.png", f"map_Bump {name}_Normal.png",""]
        material_maps(name,MATERIALS[name])
    mtl += ["newmtl enamel_glass","Kd 1.0 0.67 0.22","Ke 0.65 0.32 0.07",""]
    (OUT/"architecture.mtl").write_text("\n".join(mtl),encoding="utf-8")
    counts = architecture()
    assert len(list(OUT.glob("*.png"))) == 16
    manifest = {"texture_size":N,"normal_convention":"+Y tangent space",
                "triangles":counts,"files":{}}
    for path in sorted(OUT.iterdir()):
        if path.is_file() and path.name != "manifest.json":
            manifest["files"][path.name] = hashlib.sha256(path.read_bytes()).hexdigest()
    (OUT/"manifest.json").write_text(json.dumps(manifest,indent=2)+"\n",encoding="utf-8")
    print("PASS: 16 PBR draft maps, 3 architectural mesh modules and manifest")


if __name__ == "__main__":
    main()
