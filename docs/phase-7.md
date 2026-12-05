# Phase 7 — Experience polish and private alpha handoff

- Watcher authoritative movement remains 10 Hz. Client creates a noncolliding cosmetic clone, smooths position and heading at render rate, animates folds and hover, interpolates eye colors. Original server model remains available for raycast-independent logic and spatial audio. Bounded three-direction obstacle probe avoids simple solid obstacles; not a complete navmesh or pathfinder.
- Added Cartographer's Lookout east of the lost island, a connected stone terrace with rails, glowing marker and two lore inscriptions. Optional exploration only; no new progression flag, no encounter extension to terrace. Existing island rules still apply. 
- First-join introduction card with story and core instructions, no forced camera, no persistent tutorial state. Uses standard default Roblox avatar locomotion, not custom animation clips.
- Relic label hides with the relic, resonator labels fixed, death handler guards stale character.
- Purchases remain disabled. Meshes and audio source still need final artist review, Roblox uploads and approved IDs.

## Private alpha checklist
1. Download newest **successful** CI artifact Rob-Studio-place, extract Rob.rbxlx, open in Studio and test Play. Inspect Output for all errors. Try both light choices, both resonator orders, archive reveal, Watcher warning/repulsion/catch, extraction, reset, death, reconnect, cosmetics, lookout and lore prompts.
2. Use Studio local server with two and four clients. Verify Watcher clone exists once per client, movement is smooth, server and visual positions remain close enough for fair warning; check near obstacles, cliff boundaries, camera and sound. Test latency, simultaneous interactions, mobile emulator and gamepad.
3. Publish as a new private test experience under intended owner. Do not overwrite production or enable purchases. Test DataStore across separate published server sessions; review analytics in Creator Dashboard. Do not enter credentials in repo or chat. 
4. Profile on actual lower-end mobile and desktop; record FPS, memory, frame times, screenshots and errors. Measure onboarding completion and actual expedition duration. No AAA quality signoff without these checks.
5. Upload original approved meshes and audio; import textures/rigs, verify ownership/permissions, add IDs only after review. No paid features until staging and security review.
6. After successful review, configure scoped staging-only Open Cloud publishing in GitHub Actions with protected environment approval; no credentials or deployment set up today.
