--!strict
local LightBudget = {}

function LightBudget.spend(balance: number, amount: number): (number, boolean)
	if balance ~= balance or balance < 0 or balance == math.huge or balance % 1 ~= 0 then
		return 0, false
	end
	if amount ~= amount or amount <= 0 or amount == math.huge or amount % 1 ~= 0 then
		return balance, false
	end
	if amount > balance then
		return balance, false
	end
	return balance - amount, true
end

return LightBudget
