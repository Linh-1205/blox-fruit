--!strict

--[[
    FILE: CooldownManager (Module)
    LOCATION: ReplicatedStorage.Modules.CooldownManager (Adjust if needed)
    PURPOSE: Remembers when a player last attacked so they can't spam.

    NOTE: This file is a .lua, roblox uses .luau so make sure to copy-paste the code in a roblox script, and remove comments if needed.
    Tip: In my pinned repositories (This project, "Roblox-Ability-Combat-Framework"), you can view how the code works, and how to be used properly.
]]

local CooldownManager = {}
local _cooldowns: {[Instance]: {[string]: number}} = {}

-- Returns true if the action is ready to use
function CooldownManager.IsReady(entity: Instance, action: string): boolean
	local entry = _cooldowns[entity]
	if not entry or not entry[action] then return true end
	
	return os.clock() >= entry[action]
end

-- Sets the cooldown timestamp
function CooldownManager.Set(entity: Instance, action: string, duration: number)
	if not _cooldowns[entity] then
		_cooldowns[entity] = {}
		
		-- Garbage Collection: Remove data when the player leaves (IMPORTANT)
		entity.AncestryChanged:Connect(function(_, parent)
			if not parent then _cooldowns[entity] = nil end
		end)
	end
	
	_cooldowns[entity][action] = os.clock() + duration
end

return CooldownManager
