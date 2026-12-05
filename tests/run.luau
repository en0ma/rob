--!strict
-- Lune uses filesystem module paths rather than Roblox instances.
-- selene: allow(incorrect_standard_library_use)
local LightBudget = require("../src/shared/LightBudget")

local function expectSpend(balance: number, amount: number, expected: number, accepted: boolean)
	local remaining, success = LightBudget.spend(balance, amount)
	assert(remaining == expected, "Unexpected balance")
	assert(success == accepted, "Unexpected acceptance")
end

expectSpend(10, 3, 7, true)
expectSpend(10, 10, 0, true)
expectSpend(10, 11, 10, false)
expectSpend(10, -1, 10, false)
expectSpend(10, 0, 10, false)
expectSpend(10, 0.5, 10, false)
expectSpend(10, math.huge, 10, false)
expectSpend(10, 0 / 0, 10, false)
expectSpend(-1, 1, 0, false)
expectSpend(math.huge, 1, 0, false)
expectSpend(0 / 0, 1, 0, false)
expectSpend(0, 1, 0, false)
print("PASS: 12 light budget test cases")
