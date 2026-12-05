"""Check first-party OBJ source before it is approved for Studio import."""
from collections import Counter
from math import isfinite
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LIMITS = {"fog_watcher.obj": 8000, "courier_lantern.obj": 8000, "lost_clock.obj": 8000}


def cross(a, b, c):
    u = [b[i] - a[i] for i in range(3)]
    v = [c[i] - a[i] for i in range(3)]
    return (
        u[1] * v[2] - u[2] * v[1],
        u[2] * v[0] - u[0] * v[2],
        u[0] * v[1] - u[1] * v[0],
    )


def validate(path, limit):
    vertices, uv, faces = [], [], []
    for line in path.read_text(encoding="utf-8").splitlines():
        words = line.split()
        if not words:
            continue
        if words[0] == "v":
            v = tuple(map(float, words[1:]))
            assert len(v) == 3 and all(isfinite(x) for x in v), "invalid vertex"
            vertices.append(v)
        elif words[0] == "vt":
            t = tuple(map(float, words[1:]))
            assert len(t) == 2 and all(0 <= x <= 1 for x in t), "invalid UV"
            uv.append(t)
        elif words[0] == "f":
            assert len(words) == 4, "non-triangle face"
            faces.append([tuple(map(int, w.split("/"))) for w in words[1:]])
        elif words[0] == "mtllib":
            assert len(words) == 2 and Path(words[1]).name == words[1]
            assert path.with_name(words[1]).is_file(), "missing material"
    assert vertices and uv and 0 < len(faces) <= limit, "invalid triangle count"
    edges = Counter()
    directed = Counter()
    for face in faces:
        assert all(len(c) == 2 for c in face), "missing UV"
        assert all(1 <= v <= len(vertices) and 1 <= t <= len(uv) for v, t in face)
        vi = [v for v, _ in face]
        assert len(set(vi)) == 3, "duplicate vertex in triangle"
        a, b, c = [vertices[v - 1] for v in vi]
        assert sum(x*x for x in cross(a, b, c)) > 1e-12, "degenerate triangle"
        ta, tb, tc = [uv[t - 1] for _, t in face]
        area = (tb[0]-ta[0])*(tc[1]-ta[1]) - (tb[1]-ta[1])*(tc[0]-ta[0])
        assert abs(area) > 1e-10, "degenerate UV"
        for i in range(3):
            x, y = vi[i], vi[(i+1)%3]
            edges[tuple(sorted((x, y)))] += 1
            directed[x, y] += 1
    assert all(n == 2 for n in edges.values()), "mesh is not closed manifold"
    assert all(directed[x, y] == directed[y, x] for x, y in directed), "inconsistent winding"
    print(f"PASS: {path.name}: {len(vertices)} vertices, {len(faces)} triangles, {len(uv)} UVs")


if __name__ == "__main__":
    for name, limit in LIMITS.items():
        validate(ROOT / "assets" / "hero" / name, limit)
    visual = ROOT / "build" / "visual-kit"
    if visual.exists():
        for name in ("timber_facade.obj", "slate_roof_panel.obj", "brass_bridge_rail.obj"):
            validate(visual / name, 8000)
