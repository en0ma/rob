# Phase 4 — Resonance and discovery journal
Two island resonators must be illuminated within 18 seconds. Either order works; repeat activation does not extend the window. Solo and multiplayer are supported. Both use the existing facing and line-of-sight checks and do not consume shared light. The revealed archive is a glowing floor marker and decorative stone arch, not a navigable room. Extract the clock to record the discovery. Carrier earns clock, optional memory and solved resonance flags; online players who activated either successful resonator earn resonance too. Expiration clears contributors, reset starts a new puzzle.

## Persistence
Three unique boolean discoveries, not a currency or paid inventory. Live servers use DiscoveryJournal_v1 and UpdateAsync with monotonic union, so repeated saves and overlapping servers cannot duplicate or remove flags. Failed writes remain pending and retry periodically, on leave and shutdown; outages can still lose unsaved progress. Studio uses session-only memory by design, even with API access enabled. New discoveries can merge safely even if initial load fails. No data migration, trading or paid rewards.

## Engine QA
- Test both puzzle orders, exact timeout, solo route, two-player simultaneous triggers, blocked beam and insufficient proximity.
- Verify expiration resets visual state, extraction credits eligible players, new round clears puzzle, journal count survives respawn.
- Use a private published staging experience to test persistence across servers, concurrent UpdateAsync, failed reads/writes, shutdown and rejoin. No production universe or credentials are configured.
- Verify fog encounter still permits both routes. Test actual visual polish, framerate and mobile UX in Studio and on devices.
- CI covers pure rule logic, not Roblox DataStore or physics execution.
