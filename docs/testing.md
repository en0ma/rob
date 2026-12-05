# Testing and deployment
CI executes actual pure-Luau assertions plus lint, format and place build. No secrets are needed. A successful run creates Rob-Studio-place for Studio.
## Manual engine gate
Open the artifact; Start Server with 2-4 players; verify both bootstrap logs, spawn, replication, respawn, solo and touch input. For gameplay changes verify malicious remotes, disconnect/rejoin, full inventory, persistence and purchase failure/retry. Test a real low-end mobile device and gamepad; target 30 FPS, measure memory and network.
## Future cloud stage
Use a separate private staging universe and scoped Open Cloud key in a protected GitHub environment. Follow Roblox's example https://github.com/Roblox/place-ci-cd-demo and https://create.roblox.com/docs/cloud/reference/features/luau-execution. Publish only staging artifacts and run engine assertions; protect production behind human approval. Do not paste keys in chat or commit them. No cloud deploy enabled yet. In GitHub Settings > Rules > Rulesets, require the Validate, test and build check for main if available; owner must configure.
