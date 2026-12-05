# Phase 3 — The Fog Watcher
The Watcher is a nonlethal guardian of lost objects. It patrols the far island, pursues the clock carrier within 22 studs, pauses for a 1.25-second warning inside 3.5 horizontal studs, and returns the clock to its pedestal if the carrier fails to evade. Any living courier on the island can repel it by facing it with a clear lantern beam. It retreats for three seconds after light leaves it. No damage, paid revive, loss of light, or permanent penalty. The town and wooden return path are outside its pursuit area.

## Visual implementation
Original folded mantle, mask, glowing eyes, hovering motion and state-dependent eye color. The live creature uses anchored noncolliding procedural geometry and 10 Hz server movement, not a physical rig or a production mesh. Warning also has text feedback. No asset ID or external audio required.

## Asset source
assets/hero/fog_watcher.obj contains an original faceted mantle with 288 triangles, UV coordinates and a companion MTL. It is a first-pass source mesh, not a complete character. Import in Blender for inspection, recalculate normals, refine silhouette, add mask/eyes, unwrap cap UVs, bake PBR maps, and export to Roblox as an approved mesh. It is not yet imported or used in the runtime. No third-party asset license required for this generated geometry. Preserve source and ownership documentation; do not commit credentials.

## Studio gates
Test solo and co-op, all approach directions, warning duration, unobstructed light, blocked light, carrier loss/reset, leaving island, death/disconnect, and no catch outside the island. Verify both routes and memory remain achievable. Check visual motion and readability on mobile and PC, no physical collisions, no excessive replicated updates. Test character position spoofing separately. CI tests the pure state machine, not Studio engine or artwork.
