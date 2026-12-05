# Phase 1 — Lantern expedition
This is an intentionally small graybox, not final artwork or a published experience. All players in a server share a round and a 60-light budget. Built-in ProximityPrompts support keyboard, touch and gamepad. The lantern is a passive personal light; the restoration action is a contextual prompt, not a free-aim beam.

## Playtest
1. Open the CI place artifact in Roblox Studio, then press Play.
2. Walk to the bridge post and restore the bridge for 40 light, or take the free wooden path (follow the right side of the island).
3. On the far island, reveal the optional memory for 30 light if affordable.
4. Pick up the clock and return to the town bell. The tower becomes visible; counters update. After 12 seconds, everyone returns home and a new expedition starts.
5. Try the alternative route. The 60-light budget makes bridge and memory mutually exclusive.

## Acceptance checks in Studio
- Solo: both choices are completable, prompt distances and HUD readable, reset after extraction, no repeat reward from one clock.
- Two players: both see same bridge, memory and budget; only one carries the clock; only carrier can extract.
- Death/disconnect: clock returns to island; another player can recover it. Falling should respawn normally.
- Touch/controller: built-in prompts and HUD usable on device.
- Security: server checks player alive, proximity and shared state; no client-authorized rewards. Position spoofing is not fully addressed yet; no persistent or paid rewards.
- Graybox: check the gap, all walkway joins, camera, fog and spawn. No Studio engine execution available in this CI yet.

## Scope decisions
The clock and memories count only within the current server, no DataStore. The tower is a visible reward, not a full building system. The bridge stays restored until round reset, to avoid collapsing beneath players. The prototype uses passive light plus proximity-based interactions; directional beam and tether/range tradeoffs are future experiments. Expected playtest duration is shorter than the final 8–12 minute expedition.
