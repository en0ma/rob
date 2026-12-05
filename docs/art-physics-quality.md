# Art and physics quality gates

Goal: premium stylized fantasy art, not photorealism. This pass is an original procedural part-based art kit, not final AAA meshes or a rendered approval. The reference aesthetic is carved timber, teal slate, enamel, patinated brass, layered fog and warm light.

## Implemented in the visual slice
- Modular cottages, pine silhouettes, cobbles, wood path dressing, signal lanterns, bridge planks, clock prop and tower detail.
- Atmosphere, bloom and color grade; natural engine materials with consistent palette.
- Static props anchored; decorative detail noncolliding/nonqueryable by default; simple wall and rail colliders. Explicit walking-surface friction, zero bounce. Carry prop welded/massless, carrier movement and light reduced while carrying; restore original settings on release.
- No marketplace models, external textures or unverified asset IDs.

## Production asset specification
| Asset | Initial triangle budget per mesh | Texture budget |
|---|---:|---|
| Hero lantern / clock | 4,000–8,000 | 1024 atlas |
| Modular building kit | 1,000–4,000 per piece | 1024 shared atlas |
| Pine / rock / clutter | 300–1,500 | 512–1024 shared atlas |
| Hero character | 10,000–18,000 | 1024–2048 atlas |
Numbers are provisional and subject to Roblox import limits and profiling. Author in Blender; triangulate, UV unwrap, apply transforms, clean normals, establish pivots, consistent scale and original PBR color/normal/roughness/metalness maps. Keep original source and licenses; upload to intended Roblox owner, then reference approved IDs. Use Automatic render fidelity and simple collision proxies. No unlicensed third-party content.

## Release gates (not measured)
- Review screenshots at low/high graphics levels and mobile aspect ratios. Check readability without bloom/shadows, no clipping, no distracting full-screen effects.
- Benchmark actual baseline mobile device at 30 FPS minimum target; 60 FPS target on capable desktop. Profile 1 and 4 players, GPU, CPU, memory and physics.
- Test walk, jump, edges, path joins, bridge restoration/reset, collision proxies, carrier death/disconnect, speed and lamp restoration, no welded prop movement jitter.
- Require artist review of asset silhouette, materials, scale, composition and visual consistency; test animation/audio separately. No production release until engine playtest and performance review.
- Do not enable persistent or paid rewards until server validation and exploit checks pass.

References: https://create.roblox.com/docs/onboarding/artists ; https://create.roblox.com/docs/art/modeling/surface-appearance ; https://create.roblox.com/docs/performance-optimization/design ; https://create.roblox.com/docs/performance-optimization/improve ; https://create.roblox.com/docs/workspace/collisions ; https://create.roblox.com/docs/environment
