--!strict

--[[
    FILE: Slash (Module)
    LOCATION: ReplicatedStorage.Modules.Abilities.Slash (Adjust if needed)
    PURPOSE: This is a simple table that the Server reads to know the "stats" of the move.

    NOTE: This file is a .lua, roblox uses .luau so make sure to copy-paste the code in a roblox script, and remove comments if needed.
    Tip: In my pinned repositories (This project, "Roblox-Ability-Combat-Framework"), you can view how the code works, and how to be used properly.
]]

--Can be expanded further, this is mostly a template.
local Slash = {
	Name = "Slash",
	Damage = 20,
	Cooldown = 0.7,
	MaxRange = 15,
	HitboxSize = Vector3.new(8, 7, 10), -- Wide but short range
	AnimationId = "rbxassetid://0" -- Put your ID here
}

return Slash
