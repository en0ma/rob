# Monetization and release plan
Proposed prices in Robux; experiments, not existing products. Free core game and story. No paid light, revive pressure, pay-to-win, paid RNG, or coercive countdowns.
| SKU | Type | Proposed R$ | Benefit |
| --- | --- | ---: | --- |
| Lantern artist | Pass | 149 | Permanent cosmetic lantern skins |
| Town decorator | Pass | 249 | Cosmetic signs and decoration options |
| Founder's outfit | Pass | 399 | Outfit, lantern and title; no gameplay advantage |
| Support the town | Developer product | 49/99/199 | Clearly disclosed optional tip, no gameplay benefit |
| Private expedition | Private server | 99/month | Friends-only sessions; free public play remains |
Add catalog only after alpha proves the loop. Use regional pricing and display actual platform prices via MarketplaceService; no hard-coded UI price. Earned cosmetics stay meaningful.
## Implementation and launch gates
Create experience under intended owner/group; publish private staging, then complete content maturity questionnaire and all publishing eligibility requirements. Create passes/products in Creator Dashboard, configure private servers and enable regional pricing as applicable. Configure IDs outside source and validate entitlement server-side; ProcessReceipt must be idempotent, grant only after durable save, return NotProcessedYet on failures. Test repeated receipts, concurrent joins, disconnect, failed writes, cancellation and incorrect IDs. Analytics should capture completed grants, not merely prompts. Do not use purchase prompts until player knows the core loop. No active SKUs or live cashout established yet.
## Revenue and measurement
Track first-session completion, D1/D7, session duration, repeat expeditions, payer conversion and net earned Robux, refunds and complaints. Compare against similar-experience benchmarks. Do not buy ads until retention is improving. Creator Rewards can complement item revenue, subject to eligibility. DevEx requires eligible Earned Robux, identity/tax/payment and terms compliance. Illustrative gross spend: 1,000 daily players x 2% daily payer conversion x 149 R$ average = 2,980 R$/day before fees; not a forecast, no implied cashout.
## Sources
https://create.roblox.com/docs/production/monetization
https://create.roblox.com/docs/production/monetization/regional-pricing
https://create.roblox.com/docs/creator-rewards
https://create.roblox.com/docs/production/monetization/developer-exchange
https://create.roblox.com/docs/production/analytics
https://create.roblox.com/docs/discovery
