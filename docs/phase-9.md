# Phase 9 — Private alpha candidate
## Carry and physics
Clock visual assembled in an unparented folder before attachment, held in front of the courier, massless and noncolliding. R15 procedural hand IK uses two position targets attached to the root; removed with carry. R6 keeps the welded clock without IK. This is a first-pass pose, not authored skeletal animation clips, and needs diverse-avatar Studio testing. The root velocity is cleared on round teleport. Hidden bridge/tower query flags now follow collision state, and relic/clock face proxy does not block raycasts. Reject nonfinite interaction distance. No full movement anti-cheat yet.

## Presentation
Client-only fading chapter titles on restoration, memory, archive and extraction. No camera takeover or forced cutscene. Existing audio/mesh imports remain outstanding. Phase 8 formatting corrected; visual kit must pass generation and geometry checks.

## Candidate verification
CI produces the place and SHA256 checksum. Download only a successful run. The read-only Studio-only AlphaSmoke.server.luau checks initialization, expected objects and collider/query consistency at startup, printing PASS or an explicit assertion. This is not run by GitHub Actions. It does not test player physics or networking.

1. Open the place in Studio, Play, inspect Output for smoke result and other errors. Test R15 and R6, scaled avatars, carrying while jumping, falling, resetting, dying, Watcher catch, extraction, disconnect and respawn. Verify clock assembly does not anchor or drag avatar, arm pose is readable, speed/light resets and no ghost attachments.
2. Test both routes, all discovery rewards, 2/4-player races, mobile touch and controller. Verify title readability and actual performance.
3. Publish to a **new private staging experience** under intended owner, not production. Do not enable purchases. Test live journal and telemetry.
4. Upload and authorize reviewed asset IDs, inspect screenshots and audio. Record results and defects, including device FPS and memory. No public release until these pass.
5. No Roblox access keys, experience IDs or live deployment are configured. Keep API keys in GitHub secrets, never chat/source. Staging publication requires owner access.
