-- Run this Script in Roblox Studio after importing the map.
-- Expected hierarchy convention:
--
-- Workspace
--   UTD_Vila_V5 (Model)
--     Visual
--       GR01 ... GR16 (Models, Folders, or other Instances)
--     Gameplay
--       Spawn (BasePart)
--       Goal (BasePart)
--       Waypoints
--         01 (BasePart)
--         02 (BasePart)
--       PlacementZones
--         01 (BasePart)
--
-- This is a suggested organization, not a claim about the current imported model.
-- Adapt the paths below if your Explorer hierarchy uses different names.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Validator = require(ReplicatedStorage:WaitForChild("TDConfigAuditor"))

local map = workspace:FindFirstChild("UTD_Vila_V5")
if map == nil then
	warn("TD Config Auditor: could not find Workspace.UTD_Vila_V5")
	return
end

local checks = {
	{ path = "Visual", expectedClass = "Folder" },
	{ path = "Visual/GR01" },
	{ path = "Visual/GR02" },
	{ path = "Visual/GR03" },
	{ path = "Visual/GR04" },
	{ path = "Visual/GR05" },
	{ path = "Visual/GR06" },
	{ path = "Visual/GR07" },
	{ path = "Visual/GR08" },
	{ path = "Visual/GR09" },
	{ path = "Visual/GR10" },
	{ path = "Visual/GR11" },
	{ path = "Visual/GR12" },
	{ path = "Visual/GR13" },
	{ path = "Visual/GR14" },
	{ path = "Visual/GR15" },
	{ path = "Visual/GR16" },

	-- These are gameplay anchors to add in Roblox, not objects confirmed in the Blender file.
	{ path = "Gameplay/Spawn", expectedClass = "BasePart" },
	{ path = "Gameplay/Goal", expectedClass = "BasePart" },
	{ path = "Gameplay/Waypoints/01", expectedClass = "BasePart" },
	{ path = "Gameplay/Waypoints/02", expectedClass = "BasePart" },
	{ path = "Gameplay/PlacementZones/01", expectedClass = "BasePart" },
}

local isValid, errors, warnings = Validator.ValidateInstanceHierarchy(map, checks)

if isValid then
	print("TD Config Auditor: map hierarchy passed.")
else
	warn("TD Config Auditor: map hierarchy has errors.")
	for _, message in ipairs(errors) do
		warn("- " .. message)
	end
end

for _, message in ipairs(warnings) do
	warn("Warning: " .. message)
end
