# Project Rob

Roblox game development foundation. Working title: **Hushlight: The Wandering Town** (not cleared for release). See `docs/` for the proposed design and business plan. No production deployment or paid products are enabled.

## Development
Install [Rokit](https://github.com/rojo-rbx/rokit), then run `rokit install`. Run `stylua --check src tests`, `selene src tests`, `lune run tests/run`, and `rojo build default.project.json -o Rob.rbxlx`. Use `rojo serve` and the Rojo Studio plugin to sync scripts. Open the CI artifact in Studio for multiplayer and device tests. Do not commit secrets, production IDs, or private assets to this public repo.

## CI
GitHub Actions checks formatting, lint, unit tests, and builds a Studio place artifact. Engine behavior must be tested in Studio until a separate staging universe and authorized Open Cloud credentials exist. No automatic production deployment.
