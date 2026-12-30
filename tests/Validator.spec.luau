-- This test script assumes the library is available as
-- ReplicatedStorage.TDConfigAuditor (a ModuleScript).
-- Run it from a Script in Roblox Studio.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Validator = require(ReplicatedStorage:WaitForChild("TDConfigAuditor"))

local schema = {
	id = { type = "string", required = true, minLength = 1 },
	damage = { type = "number", required = true, min = 0, max = 500 },
	cost = { type = "number", required = true, min = 0, integer = true },
}

local validData = {
	id = "archer",
	damage = 25,
	cost = 100,
}

local isValid, errors = Validator.Validate(validData, schema)
assert(isValid, "Expected valid data to pass: " .. table.concat(errors, ", "))

local missingRequired = {
	id = "archer",
	damage = 25,
}
isValid, errors = Validator.Validate(missingRequired, schema)
assert(not isValid, "Expected a missing required field to fail")
assert(#errors > 0, "Expected at least one error for a missing required field")

local wrongType = {
	id = "archer",
	damage = "high",
	cost = 100,
}
isValid, errors = Validator.Validate(wrongType, schema)
assert(not isValid, "Expected an incorrect field type to fail")

local negativeDamage = {
	id = "archer",
	damage = -1,
	cost = 100,
}
isValid, errors = Validator.Validate(negativeDamage, schema)
assert(not isValid, "Expected a value below the minimum to fail")

local excessiveDamage = {
	id = "archer",
	damage = 501,
	cost = 100,
}
isValid, errors = Validator.Validate(excessiveDamage, schema)
assert(not isValid, "Expected a value above the maximum to fail")

local fractionalCost = {
	id = "archer",
	damage = 25,
	cost = 99.5,
}
isValid, errors = Validator.Validate(fractionalCost, schema)
assert(not isValid, "Expected a non-integer cost to fail")

local emptyId = {
	id = "",
	damage = 25,
	cost = 100,
}
isValid, errors = Validator.Validate(emptyId, schema)
assert(not isValid, "Expected a string shorter than minLength to fail")

isValid, errors = Validator.Validate("not a table", schema)
assert(not isValid, "Expected non-table data to fail")

isValid, errors = Validator.Validate(validData, "not a schema")
assert(not isValid, "Expected a non-table schema to fail")

local uniqueUnits = {
	{ id = "archer" },
	{ id = "mage" },
}
isValid, errors = Validator.ValidateUniqueIds(uniqueUnits)
assert(isValid, "Expected unique IDs to pass: " .. table.concat(errors, ", "))

local duplicateUnits = {
	{ id = "archer" },
	{ id = "archer" },
}
isValid, errors = Validator.ValidateUniqueIds(duplicateUnits)
assert(not isValid, "Expected duplicate IDs to fail")

local missingUnitId = {
	{ id = "archer" },
	{ name = "Mage" },
}
isValid, errors = Validator.ValidateUniqueIds(missingUnitId)
assert(not isValid, "Expected a missing ID to fail")

print("TD Config Auditor: all tests passed.")
