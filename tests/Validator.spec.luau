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

local missingRequired = { id = "archer", damage = 25 }
isValid, errors = Validator.Validate(missingRequired, schema)
assert(not isValid, "Expected a missing required field to fail")

local wrongType = { id = "archer", damage = "high", cost = 100 }
isValid, errors = Validator.Validate(wrongType, schema)
assert(not isValid, "Expected an incorrect field type to fail")

local negativeDamage = { id = "archer", damage = -1, cost = 100 }
isValid, errors = Validator.Validate(negativeDamage, schema)
assert(not isValid, "Expected a value below the minimum to fail")

local excessiveDamage = { id = "archer", damage = 501, cost = 100 }
isValid, errors = Validator.Validate(excessiveDamage, schema)
assert(not isValid, "Expected a value above the maximum to fail")

local fractionalCost = { id = "archer", damage = 25, cost = 99.5 }
isValid, errors = Validator.Validate(fractionalCost, schema)
assert(not isValid, "Expected a non-integer cost to fail")

local emptyId = { id = "", damage = 25, cost = 100 }
isValid, errors = Validator.Validate(emptyId, schema)
assert(not isValid, "Expected a string shorter than minLength to fail")

local invalidTypeSchema = { damage = { type = "numbre" } }
isValid, errors = Validator.Validate({ damage = 25 }, invalidTypeSchema)
assert(not isValid, "Expected an unsupported schema type to fail")

isValid, errors = Validator.Validate("not a table", schema)
assert(not isValid, "Expected non-table data to fail")

isValid, errors = Validator.Validate(validData, "not a schema")
assert(not isValid, "Expected a non-table schema to fail")

local uniqueUnits = { { id = "archer" }, { id = "mage" } }
isValid, errors = Validator.ValidateUniqueIds(uniqueUnits)
assert(isValid, "Expected unique IDs to pass: " .. table.concat(errors, ", "))

local duplicateUnits = { { id = "archer" }, { id = "archer" } }
isValid, errors = Validator.ValidateUniqueIds(duplicateUnits)
assert(not isValid, "Expected duplicate IDs to fail")

local sparseUnits = {
	[1] = { id = "archer" },
	[3] = { id = "mage" },
}
isValid, errors = Validator.ValidateUniqueIds(sparseUnits)
assert(not isValid, "Expected a sparse array to fail")

local visualMapManifest = {
	id = "sample_village",
	name = "Sample Village",
	areas = {
		{ id = "paths", name = "Paths", sourceCollection = "GR02", category = "path" },
		{ id = "forge", name = "Forge", sourceCollection = "GR03", category = "service" },
	},
	gameplay = { configured = false },
}
local warnings
isValid, errors, warnings = Validator.ValidateMapManifest(visualMapManifest)
assert(isValid, "Expected a visual-only map manifest to pass: " .. table.concat(errors, ", "))
assert(#warnings > 0, "Expected a warning when gameplay metadata is not configured")

local duplicateMapManifest = {
	id = "duplicate_test",
	name = "Duplicate Test",
	areas = {
		{ id = "forge", name = "Forge", sourceCollection = "GR03", category = "service" },
		{ id = "forge", name = "Other Forge", sourceCollection = "GR04", category = "service" },
	},
	gameplay = { configured = false },
}
isValid, errors = Validator.ValidateMapManifest(duplicateMapManifest)
assert(not isValid, "Expected duplicate area IDs to fail")

local sparseMapManifest = {
	id = "sparse_test",
	name = "Sparse Test",
	areas = {
		[1] = { id = "paths", name = "Paths", sourceCollection = "GR02", category = "path" },
		[3] = { id = "forge", name = "Forge", sourceCollection = "GR03", category = "service" },
	},
	gameplay = { configured = false },
}
isValid, errors = Validator.ValidateMapManifest(sparseMapManifest)
assert(not isValid, "Expected a sparse map area list to fail")

local configuredMapManifest = {
	id = "configured_test",
	name = "Configured Test",
	areas = {
		{ id = "paths", name = "Paths", sourceCollection = "GR02", category = "path" },
	},
	gameplay = {
		configured = true,
		spawn = "Gameplay/Spawn",
		goal = "Gameplay/Goal",
		waypoints = { "Gameplay/Waypoints/01", "Gameplay/Waypoints/02" },
		placementZones = { "Gameplay/PlacementZones/01" },
	},
}
isValid, errors = Validator.ValidateMapManifest(configuredMapManifest)
assert(isValid, "Expected a configured map manifest to pass: " .. table.concat(errors, ", "))


-- Live Roblox hierarchy validation tests
local mapRoot = Instance.new("Folder")
mapRoot.Name = "TestMap"

local visualFolder = Instance.new("Folder")
visualFolder.Name = "Visual"
visualFolder.Parent = mapRoot

local terrainModel = Instance.new("Model")
terrainModel.Name = "GR01"
terrainModel.Parent = visualFolder

local gameplayFolder = Instance.new("Folder")
gameplayFolder.Name = "Gameplay"
gameplayFolder.Parent = mapRoot

local spawn = Instance.new("Part")
spawn.Name = "Spawn"
spawn:SetAttribute("MapRole", "Spawn")
spawn.Parent = gameplayFolder

local goal = Instance.new("Part")
goal.Name = "Goal"
goal.Parent = gameplayFolder

local runtimeChecks = {
	{ path = "Visual", expectedClass = "Folder" },
	{ path = "Visual/GR01", expectedClass = "Model" },
	{ path = "Gameplay/Spawn", expectedClass = "BasePart", attributes = { MapRole = "Spawn" } },
	{ path = "Gameplay/Goal", expectedClass = "BasePart" },
}
local runtimeWarnings
isValid, errors, runtimeWarnings = Validator.ValidateInstanceHierarchy(mapRoot, runtimeChecks)
assert(isValid, "Expected a valid Instance hierarchy: " .. table.concat(errors, ", "))
assert(#runtimeWarnings == 0, "Expected no warnings for the complete test hierarchy")

isValid, errors = Validator.ValidateInstanceHierarchy(mapRoot, {
	{ path = "Gameplay/MissingAnchor" },
})
assert(not isValid, "Expected a missing required Instance to fail")

isValid, errors, runtimeWarnings = Validator.ValidateInstanceHierarchy(mapRoot, {
	{ path = "Gameplay/OptionalAnchor", required = false },
})
assert(isValid, "An optional missing Instance should not fail validation")
assert(#runtimeWarnings == 1, "Expected one warning for an optional missing Instance")

isValid, errors = Validator.ValidateInstanceHierarchy(mapRoot, {
	{ path = "Gameplay/Spawn", expectedClass = "Folder" },
})
assert(not isValid, "Expected a class mismatch to fail")

isValid, errors = Validator.ValidateInstanceHierarchy(mapRoot, {
	{ path = "Gameplay/Spawn", attributes = { MapRole = "Goal" } },
})
assert(not isValid, "Expected an attribute mismatch to fail")

isValid, errors = Validator.ValidateInstanceHierarchy(mapRoot, {
	{ path = "../Outside" },
})
assert(not isValid, "Expected parent traversal in a path to fail")

isValid, errors = Validator.ValidateInstanceHierarchy(mapRoot, {
	{ path = "Gameplay/Spawn" },
	{ path = "Gameplay/Spawn" },
})
assert(not isValid, "Expected duplicate hierarchy checks to fail")

isValid, errors = Validator.ValidateInstanceHierarchy({}, runtimeChecks)
assert(not isValid, "Expected a non-Instance root to fail")

mapRoot:Destroy()

print("TD Config Auditor: all tests passed.")
