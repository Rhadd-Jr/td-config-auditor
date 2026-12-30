-- This example assumes the library is available as
-- ReplicatedStorage.TDConfigAuditor (a ModuleScript).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Validator = require(ReplicatedStorage:WaitForChild("TDConfigAuditor"))

local unit = {
	id = "flame_knight",
	name = "Flame Knight",
	damage = 125,
	range = 18,
	cooldown = 1.5,
	cost = 750,
}

local unitSchema = {
	id = {
		type = "string",
		required = true,
		minLength = 1,
	},
	name = {
		type = "string",
		required = true,
		minLength = 1,
	},
	damage = {
		type = "number",
		required = true,
		min = 0,
	},
	range = {
		type = "number",
		required = true,
		min = 0,
	},
	cooldown = {
		type = "number",
		required = true,
		min = 0.01,
	},
	cost = {
		type = "number",
		required = true,
		min = 0,
		integer = true,
	},
}

local isValid, errors = Validator.Validate(unit, unitSchema)

if isValid then
	print("Unit configuration is valid.")
else
	warn("Unit configuration has errors:")
	for _, message in ipairs(errors) do
		warn("- " .. message)
	end
end
