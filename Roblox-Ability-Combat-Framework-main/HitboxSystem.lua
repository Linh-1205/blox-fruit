--!strict

--[[
    FILE: HitboxSystem (Module)
    LOCATION: #
    PURPOSE: Handles the spatial math to find who got hit.

    NOTE: This file is a .lua, roblox uses .luau so make sure to copy-paste the code in a roblox script, and remove comments if needed.
    Tip: In my pinned repositories (This project, "Roblox-Ability-Combat-Framework"), you can view how the code works, and how to be used properly.
]]

local CollectionService = game:GetService("CollectionService") --Adds tags on objects, models, etc

local HitboxSystem = {}

-- Finds targets within a 3D box in front of the origin
function HitboxSystem.GetTargetsInFront(origin: CFrame, size: Vector3, ignore: {Instance}, tag: string): {Model}
	local params = OverlapParams.new()
	params.FilterDescendantsInstances = ignore --What to ignore?
	params.FilterType = Enum.RaycastFilterType.Exclude --Raycast exclude means every basepart is considered except those that are descendants of objects in the array.
	
	-- We offset the box by half its depth (Z) so it sits perfectly in front of the player (Sometimes could tewaking this can help if it's not perfect)
	local offsetOrigin = origin * CFrame.new(0, 0, -size.Z/2)
	local parts = workspace:GetPartBoundsInBox(offsetOrigin, size, params)
	
	local models = {}
	for _, part in parts do
		-- Only process objects tagged with our specific combat tag
		if CollectionService:HasTag(part.Parent, tag) or CollectionService:HasTag(part, tag) then --Check if tagged
			local m = part:FindFirstAncestorOfClass("Model")
			if m and m:FindFirstChild("Humanoid") and not table.find(models, m) then --If humanoid, and found in table then
				table.insert(models, m) --Insert the value
			end
		end
	end
	return models
end

return HitboxSystem
