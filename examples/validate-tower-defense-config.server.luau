-- Run this Script in Roblox Studio with the TDConfigAuditor
-- ModuleScript inside ReplicatedStorage.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Validator = require(ReplicatedStorage:WaitForChild("TDConfigAuditor"))

local config = {
	units = {
		{ id = "archer", evolvesTo = "archer_elite" },
		{ id = "archer_elite" },
		{ id = "mage" },
	},
	enemies = {
		{ id = "slime" },
		{ id = "goblin" },
	},
	waves = {
		{
			spawns = {
				{ enemyId = "slime", count = 5, interval = 1 },
				{ enemyId = "goblin", count = 2, interval = 2.5 },
			},
		},
		{
			spawns = {
				{ enemyId = "goblin", count = 8, interval = 1.25 },
			},
		},
	},
}

local isValid, errors, warnings = Validator.ValidateTowerDefenseConfig(config)

if isValid then
	print("TD Config Auditor: Tower Defense configuration is valid.")
else
	warn("TD Config Auditor: configuration contains errors.")
	for _, message in ipairs(errors) do
		warn("- " .. message)
	end
end

for _, message in ipairs(warnings) do
	warn("Warning: " .. message)
end
