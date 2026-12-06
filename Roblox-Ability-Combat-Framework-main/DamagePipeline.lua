--!strict

--[[
    FILE: DamagePipeline (Module)
    LOCATION: ReplicatedStorage.Modules.DamagePipeline (Adjust if needed)
    PURPOSE: The central "bouncer" for damage. Every hit goes through here!?

    NOTE: This file is a .lua, roblox uses .luau so make sure to copy-paste the code in a roblox script, and remove comments if needed.
    Tip: In my pinned repositories (This project, "Roblox-Ability-Combat-Framework"), you can view how the code works, and how to be used properly.
]]
local DamagePipeline = {}

--Apply damage (The health must be verified anyway; to check if player is actually alive)
function DamagePipeline.Apply(attacker: Player, victim: Model, amount: number)
	local humanoid = victim:FindFirstChildOfClass("Humanoid")
	
	-- Safety checks: Don't hit dead people or non-humans
	if not humanoid or humanoid.Health <= 0 then return end
	
	-- Verify the attacker is still in the game and has a body
	local attackerChar = attacker.Character
	if not (attackerChar and attackerChar.PrimaryPart) then return end
	
	-- You can add armor calculations or buffs here later!
	humanoid:TakeDamage(amount)
end

return DamagePipeline
