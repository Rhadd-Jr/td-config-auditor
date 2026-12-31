--!strict
-- Standalone tests: run from the repository root with:
-- luau tests/unit.spec.luau
--
-- These tests intentionally avoid Roblox-only APIs so they can run in CI.

local Validator = require("../src")
local villageManifest = require("../examples/utd-vila-v5-manifest")

local total = 0

local function test(name: string, callback: () -> ())
	callback()
	total += 1
	print("[PASS] " .. name)
end

local function expectInvalid(isValid: boolean, errors: { string }, message: string)
	assert(not isValid, message)
	assert(#errors > 0, message .. " (expected at least one error)")
end

test("accepts valid unit data", function()
	local valid, errors = Validator.Validate({
		id = "archer",
		damage = 25,
		cost = 100,
		enabled = true,
	}, {
		id = { type = "string", required = true, minLength = 1 },
		damage = { type = "number", required = true, min = 0, max = 500 },
		cost = { type = "number", required = true, min = 0, integer = true },
		enabled = { type = "boolean", required = true },
	})
	assert(valid, table.concat(errors, ", "))
	assert(#errors == 0, "Valid data should not return errors")
end)

test("rejects missing required fields", function()
	local valid, errors = Validator.Validate({ id = "archer" }, {
		id = { type = "string", required = true },
		damage = { type = "number", required = true },
	})
	expectInvalid(valid, errors, "Missing required field should fail")
end)

test("rejects incorrect value types", function()
	local valid, errors = Validator.Validate({ damage = "high" }, {
		damage = { type = "number" },
	})
	expectInvalid(valid, errors, "Incorrect value type should fail")
end)

test("rejects unsupported schema types", function()
	local valid, errors = Validator.Validate({ damage = 25 }, {
		damage = { type = "numbre" },
	})
	expectInvalid(valid, errors, "Unknown schema type should fail")
end)

test("rejects values below and above numeric boundaries", function()
	local schema = { damage = { type = "number", min = 1, max = 100 } }
	local belowValid, belowErrors = Validator.Validate({ damage = 0 }, schema)
	local aboveValid, aboveErrors = Validator.Validate({ damage = 101 }, schema)
	expectInvalid(belowValid, belowErrors, "Value below minimum should fail")
	expectInvalid(aboveValid, aboveErrors, "Value above maximum should fail")
end)

test("rejects non-finite numbers", function()
	local valid, errors = Validator.Validate({ damage = math.huge }, {
		damage = { type = "number" },
	})
	expectInvalid(valid, errors, "Infinite value should fail")
end)

test("requires whole numbers when integer is enabled", function()
	local valid, errors = Validator.Validate({ cost = 99.5 }, {
		cost = { type = "number", integer = true },
	})
	expectInvalid(valid, errors, "Fractional cost should fail")
end)

test("checks string byte-length boundaries", function()
	local schema = { id = { type = "string", minLength = 2, maxLength = 5 } }
	local tooShort, shortErrors = Validator.Validate({ id = "a" }, schema)
	local tooLong, longErrors = Validator.Validate({ id = "archers" }, schema)
	assert(not tooShort and #shortErrors > 0, "Short string should fail")
	assert(not tooLong and #longErrors > 0, "Long string should fail")
end)

test("rejects malformed numeric schema boundaries", function()
	local valid, errors = Validator.Validate({ damage = 25 }, {
		damage = { type = "number", min = 100, max = 10 },
	})
	expectInvalid(valid, errors, "Minimum greater than maximum should fail")
end)

test("accepts unique string and numeric IDs", function()
	local valid, errors = Validator.ValidateUniqueIds({
		{ id = "archer" },
		{ id = "mage" },
		{ id = 101 },
		{ id = 202 },
	})
	assert(valid, table.concat(errors, ", "))
end)

test("rejects duplicate string IDs", function()
	local valid, errors = Validator.ValidateUniqueIds({
		{ id = "archer" },
		{ id = "archer" },
	})
	expectInvalid(valid, errors, "Duplicate IDs should fail")
end)

test("rejects missing and empty IDs", function()
	local missingValid, missingErrors = Validator.ValidateUniqueIds({
		{ id = "archer" },
		{ name = "Mage" },
	})
	local emptyValid, emptyErrors = Validator.ValidateUniqueIds({
		{ id = "" },
	})
	expectInvalid(missingValid, missingErrors, "Missing ID should fail")
	expectInvalid(emptyValid, emptyErrors, "Empty ID should fail")
end)

test("rejects sparse arrays", function()
	local valid, errors = Validator.ValidateUniqueIds({
		[1] = { id = "archer" },
		[3] = { id = "mage" },
	})
	expectInvalid(valid, errors, "Sparse array should fail")
end)

test("accepts the UTD Vila V5 visual manifest", function()
	local valid, errors, warnings = Validator.ValidateMapManifest(villageManifest)
	assert(valid, table.concat(errors, ", "))
	assert(#warnings > 0, "Visual-only manifest should warn that gameplay metadata is pending")
	assert(#villageManifest.areas == 16, "Expected 16 documented visual areas")
end)

test("rejects duplicate area IDs in map manifests", function()
	local valid, errors = Validator.ValidateMapManifest({
		id = "duplicate-map",
		name = "Duplicate Map",
		areas = {
			{ id = "forge", name = "Forge", sourceCollection = "GR03", category = "service" },
			{ id = "forge", name = "Second Forge", sourceCollection = "GR04", category = "service" },
		},
		gameplay = { configured = false },
	})
	expectInvalid(valid, errors, "Duplicate area IDs should fail")
end)

test("rejects configured gameplay with missing waypoints", function()
	local valid, errors = Validator.ValidateMapManifest({
		id = "incomplete-map",
		name = "Incomplete Map",
		areas = {
			{ id = "paths", name = "Paths", sourceCollection = "GR02", category = "path" },
		},
		gameplay = {
			configured = true,
			spawn = "Gameplay/Spawn",
			goal = "Gameplay/Goal",
			waypoints = { "Gameplay/Waypoints/01" },
		},
	})
	expectInvalid(valid, errors, "Configured gameplay needs at least two waypoints")
end)


test("accepts a valid Tower Defense config and valid references", function()
	local config = {
		units = {
			{ id = "archer", evolvesTo = "archer_plus" },
			{ id = "archer_plus" },
		},
		enemies = {
			{ id = "slime" },
			{ id = "goblin" },
		},
		waves = {
			{
				spawns = {
					{ enemyId = "slime", count = 5, interval = 1 },
					{ enemyId = "goblin", count = 2, interval = 0.5 },
				},
			},
		},
	}
	local valid, errors, warnings = Validator.ValidateTowerDefenseConfig(config)
	assert(valid, table.concat(errors, ", "))
	assert(#warnings == 0)
end)

test("rejects a wave that references an unknown enemy", function()
	local valid, errors = Validator.ValidateTowerDefenseConfig({
		units = { { id = "archer" } },
		enemies = { { id = "slime" } },
		waves = { { spawns = { { enemyId = "dragon", count = 1 } } } },
	})
	expectInvalid(valid, errors, "Unknown wave enemy should fail")
end)

test("rejects a unit evolution that references an unknown unit", function()
	local valid, errors = Validator.ValidateTowerDefenseConfig({
		units = { { id = "archer", evolvesTo = "archer_final" } },
		enemies = { { id = "slime" } },
		waves = { { spawns = { { enemyId = "slime", count = 1 } } } },
	})
	expectInvalid(valid, errors, "Unknown evolution target should fail")
end)

test("rejects a unit evolving into itself", function()
	local valid, errors = Validator.ValidateTowerDefenseConfig({
		units = { { id = "archer", evolvesTo = "archer" } },
		enemies = { { id = "slime" } },
		waves = { { spawns = { { enemyId = "slime", count = 1 } } } },
	})
	expectInvalid(valid, errors, "Self evolution should fail")
end)

test("rejects duplicate IDs in Tower Defense collections", function()
	local valid, errors = Validator.ValidateTowerDefenseConfig({
		units = { { id = "archer" }, { id = "archer" } },
		enemies = { { id = "slime" } },
		waves = { { spawns = { { enemyId = "slime", count = 1 } } } },
	})
	expectInvalid(valid, errors, "Duplicate unit IDs should fail")
end)

test("rejects invalid spawn counts and intervals", function()
	local valid, errors = Validator.ValidateTowerDefenseConfig({
		units = { { id = "archer" } },
		enemies = { { id = "slime" } },
		waves = {
			{ spawns = {
				{ enemyId = "slime", count = 0, interval = -1 },
			} },
		},
	})
	expectInvalid(valid, errors, "Invalid count and interval should fail")
end)

test("rejects missing spawn entries and sparse wave arrays", function()
	local valid, errors = Validator.ValidateTowerDefenseConfig({
		units = { { id = "archer" } },
		enemies = { { id = "slime" } },
		waves = {
			[1] = { spawns = { { enemyId = "slime", count = 1 } } },
			[3] = { spawns = { { enemyId = "slime", count = 1 } } },
		},
	})
	expectInvalid(valid, errors, "Sparse wave array should fail")
end)

test("rejects non-table Tower Defense configs", function()
	local valid, errors = Validator.ValidateTowerDefenseConfig("not a config")
	expectInvalid(valid, errors, "Non-table config should fail")
end)
print(string.format("TD Config Auditor: %d standalone tests passed.", total))
