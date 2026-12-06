--!strict

--[[
    FILE: CombatClient
    LOCATION: StarterPlayer.StarterPlayerScripts
    PURPOSE: Handles local input and visual replication. (Never let the client decide what to do; always use local side for calculations and input). Let the server do the important parts.

    NOTE: This file is a .lua, roblox uses .luau so make sure to copy-paste the code in a roblox script, and remove comments if needed.
    Tip: In my pinned repositories (This project, "Roblox-Ability-Combat-Framework"), you can view how the code works, and how to be used properly.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local CombatRemote = ReplicatedStorage:WaitForChild("CombatRemote") :: RemoteEvent

-- A local debounce to prevent the client from spamming their own animations
local isAttacking = false

--------------------------------------------------------------------------------
-- LOCAL ACTION
--------------------------------------------------------------------------------

local function RequestAbility(abilityName: string)
	if isAttacking then return end
	
	local character = Player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return end

	-- 1. Tell the Server our INTENT (Client can't access server-side, so it's safe)
	CombatRemote:FireServer(abilityName)
	
	-- 2. Play Local Prediction (Optional: make the player feel fast, can be tweaked to fit extra options and abilities)
	isAttacking = true
	print("Locally starting: " .. abilityName)
	
	task.delay(0.5, function()
		isAttacking = false
	end)
end

--------------------------------------------------------------------------------
-- INPUT LISTENER (What does the player do? like pressing a keycode.. )
--Can be used with a context action, if any keycode in particular is already in use. (This sample is a start, must be upgraded when dealing with many abilities)
--------------------------------------------------------------------------------

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end -- Don't attack if typing in chat
	
	if input.KeyCode == Enum.KeyCode.F then
		RequestAbility("Slash")
	elseif input.KeyCode == Enum.KeyCode.E then
		RequestAbility("HeavySwing")
	end
end)

--------------------------------------------------------------------------------
-- VISUAL REPLICATION (The "Mirror")
--------------------------------------------------------------------------------

-- This runs when the SERVER tells us SOMEONE (could be us or an enemy) attacked.
CombatRemote.OnClientEvent:Connect(function(attacker: Player, abilityName: string)
	-- Don't play the animation twice for ourselves if we already did it locally
	if attacker == Player then return end
	
	local attackerChar = attacker.Character
	if not attackerChar then return end
	
	-- Here: Load and Play the Animation for the enemy player
	print(attacker.Name .. " performed " .. abilityName)
end)
