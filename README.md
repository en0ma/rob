# Project Rob

Working title: **Project Rob: The Wandering Town** (proposed; title not cleared). Public Roblox game development foundation. See [game design](docs/game-design.md), [monetization](docs/monetization.md), and [testing](docs/testing.md).

## Development
Install [Rokit](https://github.com/rojo-rbx/rokit), then run `rokit install`. Run `stylua --check src tests`, `selene src tests`, `lune run tests/run`, and `rojo build default.project.json -o Rob.rbxlx`. Use `rojo serve` with the Rojo Studio plugin. Open the CI artifact in Studio for multiplayer and device tests. Never commit secrets or private assets.

## CI
GitHub Actions checks formatting, lint, real unit tests, and builds a Studio place artifact. Engine testing requires Studio or separate staging universe credentials. No automatic production deployment or paid products enabled.

## Play the Phase 1 graybox
See [prototype controls and acceptance tests](docs/prototype.md). Download the latest successful CI artifact, open Rob.rbxlx in Roblox Studio and press Play. The game is not published.
