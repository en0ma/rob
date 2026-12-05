# Phase 2 — Directional lantern and visual feedback
Players turn their avatar toward a bridge or memory beacon and hold the built-in interaction prompt. The lantern projects a forward spotlight. The server verifies living character, proximity, horizontal facing within 60 degrees, full 3D range, and clear raycast path; no client supplies a target, price, or reward. Carrying reduces valid range from 12 to 8 studs. The activation prompt itself remains limited to 10 studs. This is avatar-direction aim, not camera-aim or free beam targeting. Position spoofing remains a separate anti-exploit concern.

Client-only feedback: soft fading highlights on the restored bridge, memory and tower; eased light meter; private failure hints throttled on server. No new external textures or audio. The tower collision core is invisible to preserve its decorative geometry.

## Studio test matrix
- Face each beacon and hold the prompt; turn away, stand behind another solid object, walk outside range; expect rejection without spending light.
- Try both paths and memory while carrying. Test touch and controller orientation; check hold prompt behavior at low FPS.
- Test simultaneous activation, death/disconnect and round reset; verify visual and collision state, no duplicate purchases or rewards.
- Verify fading highlights are visible at low graphics settings, do not reveal hidden geometry, do not flicker; HUD remains legible.
- Check lantern direction matches avatar, actual render range and carrier range restoration.
- Validate real-device performance against art-physics-quality.md. These engine tests are not executed by Lune.

## Asset acceptance
Procedural scene remains a placeholder art kit. Production hero props need original mesh source, baked texture maps, import approval, owner-specific asset IDs and visual review in Studio. No marketplace or unapproved assets used.
