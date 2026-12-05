--!strict
local Pose = {}

function Pose.attach(root: BasePart, humanoid: Humanoid, prop: Model): { Instance }
	local objects: { Instance } = {}
	local character = humanoid.Parent
	if not character or humanoid.RigType ~= Enum.HumanoidRigType.R15 then
		return objects
	end
	local case = prop:FindFirstChild("BrassCase")
	if not case or not case:IsA("BasePart") then
		return objects
	end
	for _, side in { "Left", "Right" } do
		local upper = character:FindFirstChild(side .. "UpperArm")
		local hand = character:FindFirstChild(side .. "Hand")
		if upper and upper:IsA("BasePart") and hand and hand:IsA("BasePart") then
			local sign = if side == "Left" then -1 else 1
			local target = Instance.new("Attachment")
			target.Name = side .. "ClockGrip"
			local offset = Vector3.new(sign * 0.85, -0.3, -1.25)
			target.Position = offset
			target.Parent = root
			local ik = Instance.new("IKControl")
			ik.Name = side .. "CarryPose"
			ik.Type = Enum.IKControlType.Position
			ik.ChainRoot = upper
			ik.EndEffector = hand
			ik.Target = target
			ik.SmoothTime = 0.15
			ik.Weight = 0.8
			ik.Parent = humanoid
			table.insert(objects, ik)
			table.insert(objects, target)
		end
	end
	return objects
end

function Pose.clear(objects: { Instance })
	for _, object in objects do
		object:Destroy()
	end
	table.clear(objects)
end

return Pose
