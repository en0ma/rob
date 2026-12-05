# Phase 5 — Hero assets and presentation
## Runtime
Courier lantern is now a visible eight-piece welded prop, with noncolliding massless geometry. Existing lights and carry restrictions remain. Client effects emit two small motes per second at three beacons and an 18-particle burst at restoration events. Effects are capped, client-only, use a Roblox built-in particle texture, and add no collision or replication traffic. Confirm texture availability in Studio. Spatial sound controller responds to bridge, memory, archive, extraction and Watcher warning, plus island wind. All Sound IDs intentionally empty until approved assets are uploaded and authorized; no live custom audio yet. Existing Roblox avatar animation remains; custom rig/IK/animation is not included.

## Source asset kit
- assets/hero/courier_lantern.obj: original lathed brass housing, 832 triangles.
- assets/hero/lost_clock.obj: original lathed clock housing, 960 triangles.
- Companion MTL files and separate cap/side UVs. These are housing meshes, not complete textured or rigged hero props; add glass, cage, dial, hands, PBR maps and final material review in Blender. OBJ sources are not referenced by runtime yet; no uploaded MeshIds exist.
- scripts/generate_audio.py synthesizes four original mono PCM WAV drafts: restoration chime, archive chord, Watcher warning, seamless island wind. CI produces downloadable Rob-Original-Audio artifact. Listen, balance and master before release. No sampled music or third-party audio.
- Import meshes and audio under intended experience owner, grant permissions to staging experience, then replace runtime models and populate src/shared/AudioAssets.luau with approved rbxassetid:// IDs. No credentials in repository.

## Acceptance
CI validates OBJ indices, manifold topology, triangle budgets and UV degeneracy, and checks audio PCM format, duration and peak. These checks do not establish visual or audio quality. Open current place in Studio; test lantern attachment with R6/R15 and varied avatars, carry/death/respawn, particle quality at low/high settings, accessibility, sound attenuation and simultaneous events, mobile FPS, and original mesh import scale/normals. No release until real-device engine validation and artist/audio review. 
References: https://create.roblox.com/docs/sound/objects ; https://create.roblox.com/docs/audio/assets ; https://create.roblox.com/docs/reference/engine/classes/ParticleEmitter
