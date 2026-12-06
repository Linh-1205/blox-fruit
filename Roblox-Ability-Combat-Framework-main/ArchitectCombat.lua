--!strict

--[[
    ============================================================================
    FRAMEWORK: ARCHITECH-COMBAT (Ready to be used for a game) :)
    DESCRIPTION: A modular, server-authoritative combat system.
    It uses !strict, because:

    It forces type safety; (Example: instead of writing local one = "One", you write local one :string = "One") it clarifies it's a string.
    It breaks sloppy code.

    NOTE: This file is a .lua, roblox uses .luau so make sure to copy-paste the code in a roblox script, and remove comments if needed.
    Tip: In my pinned repositories (This project, "Roblox-Ability-Combat-Framework"), you can view how the code works, and how to be used properly.
    ============================================================================
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

-- [1] THE REMOTE: Setup the communication line
-- We check if it exists so we don't accidentally create duplicates.
local CombatRemote = ReplicatedStorage:FindFirstChild("CombatRemote") :: RemoteEvent
if not CombatRemote then
	local newRemote = Instance.new("RemoteEvent")
	newRemote.Name = "CombatRemote"
	newRemote.Parent = ReplicatedStorage
	CombatRemote = newRemote
end

--------------------------------------------------------------------------------
-- SHARED SYSTEMS (These should ideally be separate ModuleScripts)
--------------------------------------------------------------------------------

-- [[ HITBOX SYSTEM ]]
-- High-performance spatial queries using OverlapParams.
local HitboxSystem = {}
function HitboxSystem.GetTargetsInFront(origin: CFrame, size: Vector3, ignore: {Instance}, tag: string): {Model}
	local params = OverlapParams.new()
	params.FilterDescendantsInstances = ignore
	params.FilterType = Enum.RaycastFilterType.Exclude
	
	-- We offset the box so it actually hits what's in front of the player
	local offsetOrigin = origin * CFrame.new(0, 0, -size.Z/2)
	local parts = workspace:GetPartBoundsInBox(offsetOrigin, size, params)
	
	local models = {}
	for _, part in parts do
		-- Only process things tagged as "CombatTarget" to save CPU
		if CollectionService:HasTag(part.Parent, tag) or CollectionService:HasTag(part, tag) then
			local m = part:FindFirstAncestorOfClass("Model")
			if m and m:FindFirstChild("Humanoid") and not table.find(models, m) then
				table.insert(models, m)
			end
		end
	end
	return models
end

-- [[ DAMAGE PIPELINE ]]
-- Centralized damage handling. Add armor or buffs here later!
local DamagePipeline = {}
function DamagePipeline.Apply(attacker: Player, victim: Model, amount: number)
	local hum = victim:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end
	
	-- Make sure the attacker didn't leave or reset mid-swing
	if not attacker.Character or not attacker.Character.PrimaryPart then return end
	
	hum:TakeDamage(amount)
end

--------------------------------------------------------------------------------
-- CORE SERVER CONTROLLER
--------------------------------------------------------------------------------

local function ExecuteAbility(player: Player, abilityName: string)
	local character = player.Character
	if not character then return end
	
	-- Defensive check: Don't crash if the player is currently respawning
	local attackerRoot = character.PrimaryPart
	if not attackerRoot then return end
	
	-- Find the ability stats in ReplicatedStorage.Modules.Abilities
	local abilityFolder = ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Abilities")
	local abilityModule = abilityFolder and abilityFolder:FindFirstChild(abilityName)
	if not abilityModule then return end
	
	local data = require(abilityModule)
	
	-- Distance Check: Keeps the "kill-all" exploiters away
	local hits = HitboxSystem.GetTargetsInFront(
		attackerRoot.CFrame, 
		data.HitboxSize or Vector3.new(5,5,5), 
		{character},
		"CombatTarget" 
	)
	
	for _, victim in hits do
		local victimRoot = victim.PrimaryPart
		if not victimRoot then continue end
		
		-- Only apply damage if they are within the actual range defined in the module
		local dist = (attackerRoot.Position - victimRoot.Position).Magnitude
		if dist > (data.MaxRange or 25) then continue end
		
		DamagePipeline.Apply(player, victim, data.Damage)
	end
	
	-- Signal all clients to play visual effects/animations for this ability
	CombatRemote:FireAllClients(player, abilityName)
end

CombatRemote.OnServerEvent:Connect(ExecuteAbility)
