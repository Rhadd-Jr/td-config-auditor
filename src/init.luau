--!strict

export type Rule = {
	required: boolean?,
	type: string?,
	min: number?,
	max: number?,
	integer: boolean?,
	minLength: number?,
	maxLength: number?,
}

export type Schema = {
	[string]: Rule,
}

local Validator = {}

local VALID_VALUE_TYPES: { [string]: boolean } = {
	string = true,
	number = true,
	boolean = true,
	table = true,
	Instance = true,
	Vector2 = true,
	Vector3 = true,
	CFrame = true,
	Color3 = true,
	BrickColor = true,
	EnumItem = true,
	UDim = true,
	UDim2 = true,
}

local VALID_AREA_CATEGORIES: { [string]: boolean } = {
	terrain = true,
	path = true,
	service = true,
	nature = true,
	decoration = true,
	residential = true,
}

local function isFiniteNumber(value: number): boolean
	return value == value and value ~= math.huge and value ~= -math.huge
end

local function isNonNegativeInteger(value: number): boolean
	return isFiniteNumber(value) and value >= 0 and value % 1 == 0
end

local function isNonEmptyString(value: any): boolean
	return typeof(value) == "string" and string.match(value, "%S") ~= nil
end

-- Collects and checks numeric array indexes. Sparse arrays and dictionary keys are rejected.
local function collectArrayIndexes(value: any, label: string, errors: { string }): { number }
	local indexes: { number } = {}

	if typeof(value) ~= "table" then
		table.insert(errors, string.format("'%s' must be an array", label))
		return indexes
	end

	for index in pairs(value) do
		if typeof(index) ~= "number" or not isNonNegativeInteger(index) or index == 0 then
			table.insert(errors, string.format("'%s' must use positive integer indexes only", label))
		else
			table.insert(indexes, index)
		end
	end

	table.sort(indexes)

	for position, index in ipairs(indexes) do
		if position ~= index then
			table.insert(errors, string.format("'%s' must not contain missing indexes", label))
			break
		end
	end

	return indexes
end

local function validateRule(field: string, rule: any, errors: { string }): boolean
	if typeof(rule) ~= "table" then
		table.insert(errors, string.format("Schema rule for '%s' must be a table", field))
		return false
	end

	local valid = true

	if rule.required ~= nil and typeof(rule.required) ~= "boolean" then
		table.insert(errors, string.format("Schema rule for '%s': 'required' must be a boolean", field))
		valid = false
	end

	if rule.type ~= nil then
		if typeof(rule.type) ~= "string" then
			table.insert(errors, string.format("Schema rule for '%s': 'type' must be a string", field))
			valid = false
		elseif not VALID_VALUE_TYPES[rule.type] then
			table.insert(errors, string.format("Schema rule for '%s': unsupported type '%s'", field, rule.type))
			valid = false
		end
	end

	for _, key in ipairs({ "min", "max" }) do
		local value = rule[key]
		if value ~= nil and (typeof(value) ~= "number" or not isFiniteNumber(value)) then
			table.insert(errors, string.format("Schema rule for '%s': '%s' must be a finite number", field, key))
			valid = false
		end
	end

	for _, key in ipairs({ "minLength", "maxLength" }) do
		local value = rule[key]
		if value ~= nil and (typeof(value) ~= "number" or not isNonNegativeInteger(value)) then
			table.insert(errors, string.format("Schema rule for '%s': '%s' must be a non-negative integer", field, key))
			valid = false
		end
	end

	if rule.integer ~= nil and typeof(rule.integer) ~= "boolean" then
		table.insert(errors, string.format("Schema rule for '%s': 'integer' must be a boolean", field))
		valid = false
	end

	if rule.min ~= nil or rule.max ~= nil or rule.integer == true then
		if rule.type ~= "number" then
			table.insert(errors, string.format("Schema rule for '%s': numeric constraints require type = 'number'", field))
			valid = false
		end
	end

	if rule.minLength ~= nil or rule.maxLength ~= nil then
		if rule.type ~= "string" then
			table.insert(errors, string.format("Schema rule for '%s': length constraints require type = 'string'", field))
			valid = false
		end
	end

	if typeof(rule.min) == "number" and typeof(rule.max) == "number" and rule.min > rule.max then
		table.insert(errors, string.format("Schema rule for '%s': 'min' cannot be greater than 'max'", field))
		valid = false
	end

	if typeof(rule.minLength) == "number"
		and typeof(rule.maxLength) == "number"
		and rule.minLength > rule.maxLength
	then
		table.insert(errors, string.format("Schema rule for '%s': 'minLength' cannot be greater than 'maxLength'", field))
		valid = false
	end

	return valid
end

--[[
	Validates a data table against a schema.

	Returns true and an empty error list when valid.
	Returns false and a list of validation errors otherwise.
]]
function Validator.Validate(data: any, schema: any): (boolean, { string })
	if typeof(data) ~= "table" then
		return false, { "Data must be a table" }
	end

	if typeof(schema) ~= "table" then
		return false, { "Schema must be a table" }
	end

	local dataTable = data :: { [string]: any }
	local schemaTable = schema :: { [string]: any }
	local errors: { string } = {}

	for field, rule in pairs(schemaTable) do
		if typeof(field) ~= "string" then
			table.insert(errors, "Schema field names must be strings")
		elseif validateRule(field, rule, errors) then
			local value = dataTable[field]
			local ruleTable = rule :: { [string]: any }

			if value == nil then
				if ruleTable.required == true then
					table.insert(errors, string.format("'%s' is required", field))
				end
			elseif ruleTable.type ~= nil and typeof(value) ~= ruleTable.type then
				table.insert(
					errors,
					string.format("'%s' must be a %s (got %s)", field, ruleTable.type, typeof(value))
				)
			elseif typeof(value) == "number" then
				if not isFiniteNumber(value) then
					table.insert(errors, string.format("'%s' must be a finite number", field))
				else
					if ruleTable.min ~= nil and value < ruleTable.min then
						table.insert(errors, string.format("'%s' must be at least %s", field, tostring(ruleTable.min)))
					end

					if ruleTable.max ~= nil and value > ruleTable.max then
						table.insert(errors, string.format("'%s' must be at most %s", field, tostring(ruleTable.max)))
					end

					if ruleTable.integer == true and value % 1 ~= 0 then
						table.insert(errors, string.format("'%s' must be an integer", field))
					end
				end
			elseif typeof(value) == "string" then
				if ruleTable.minLength ~= nil and #value < ruleTable.minLength then
					table.insert(errors, string.format("'%s' must contain at least %d bytes", field, ruleTable.minLength))
				end

				if ruleTable.maxLength ~= nil and #value > ruleTable.maxLength then
					table.insert(errors, string.format("'%s' must contain at most %d bytes", field, ruleTable.maxLength))
				end
			end
		end
	end

	table.sort(errors)
	return #errors == 0, errors
end

-- Checks that every entry in a dense array has a unique, non-empty string or finite number ID.
-- idField defaults to "id".
function Validator.ValidateUniqueIds(entries: any, idField: any?): (boolean, { string })
	if typeof(entries) ~= "table" then
		return false, { "Entries must be an array" }
	end

	local field = if idField == nil then "id" else idField
	if not isNonEmptyString(field) then
		return false, { "ID field must be a non-empty string" }
	end

	local errors: { string } = {}
	local indexes = collectArrayIndexes(entries, "entries", errors)
	local seenStrings: { [string]: number } = {}
	local seenNumbers: { [number]: number } = {}

	for _, index in ipairs(indexes) do
		local entry = entries[index]
		if typeof(entry) ~= "table" then
			table.insert(errors, string.format("Entry at index %d must be a table", index))
		else
			local id = (entry :: { [string]: any })[field]
			if typeof(id) == "string" then
				if id == "" then
					table.insert(errors, string.format("Entry at index %d has an empty ID", index))
				elseif seenStrings[id] ~= nil then
					table.insert(errors, string.format("Duplicate ID '%s' at indexes %d and %d", id, seenStrings[id], index))
				else
					seenStrings[id] = index
				end
			elseif typeof(id) == "number" and isFiniteNumber(id) then
				if seenNumbers[id] ~= nil then
					table.insert(errors, string.format("Duplicate ID '%s' at indexes %d and %d", tostring(id), seenNumbers[id], index))
				else
					seenNumbers[id] = index
				end
			else
				table.insert(errors, string.format("Entry at index %d must have a non-empty string or finite number ID in '%s'", index, field))
			end
		end
	end

	table.sort(errors)
	return #errors == 0, errors
end

local function validateStringArray(value: any, label: string, errors: { string }, minimumCount: number): number
	local indexes = collectArrayIndexes(value, label, errors)

	if #indexes < minimumCount then
		table.insert(errors, string.format("'%s' must contain at least %d entries", label, minimumCount))
	end

	for _, index in ipairs(indexes) do
		if not isNonEmptyString(value[index]) then
			table.insert(errors, string.format("'%s' entry at index %d must be a non-empty string", label, index))
		end
	end

	return #indexes
end

-- Validates a visual-map manifest and, optionally, its gameplay references.
-- Returns: isValid, errors, warnings.
function Validator.ValidateMapManifest(manifest: any): (boolean, { string }, { string })
	if typeof(manifest) ~= "table" then
		return false, { "Map manifest must be a table" }, {}
	end

	local errors: { string } = {}
	local warnings: { string } = {}
	local data = manifest :: { [string]: any }

	if not isNonEmptyString(data.id) then
		table.insert(errors, "'id' must be a non-empty string")
	end

	if not isNonEmptyString(data.name) then
		table.insert(errors, "'name' must be a non-empty string")
	end

	if data.sourceFile ~= nil and not isNonEmptyString(data.sourceFile) then
		table.insert(errors, "'sourceFile' must be a non-empty string when provided")
	end

	local areaIndexes = collectArrayIndexes(data.areas, "areas", errors)
	if #areaIndexes == 0 then
		table.insert(errors, "Map manifest must define at least one area")
	end

	local seenAreaIds: { [string]: number } = {}
	local seenCollections: { [string]: number } = {}

	for _, index in ipairs(areaIndexes) do
		local area = data.areas[index]
		if typeof(area) ~= "table" then
			table.insert(errors, string.format("Area at index %d must be a table", index))
		else
			local areaData = area :: { [string]: any }
			local areaId = areaData.id
			local areaName = areaData.name
			local collection = areaData.sourceCollection
			local category = areaData.category

			if not isNonEmptyString(areaId) then
				table.insert(errors, string.format("Area at index %d must have a non-empty 'id'", index))
			elseif seenAreaIds[areaId] ~= nil then
				table.insert(errors, string.format("Duplicate area ID '%s' at indexes %d and %d", areaId, seenAreaIds[areaId], index))
			else
				seenAreaIds[areaId] = index
			end

			if not isNonEmptyString(areaName) then
				table.insert(errors, string.format("Area at index %d must have a non-empty 'name'", index))
			end

			if not isNonEmptyString(collection) then
				table.insert(errors, string.format("Area at index %d must have a non-empty 'sourceCollection'", index))
			elseif seenCollections[collection] ~= nil then
				table.insert(errors, string.format("Duplicate source collection '%s' at indexes %d and %d", collection, seenCollections[collection], index))
			else
				seenCollections[collection] = index
			end

			if not isNonEmptyString(category) or not VALID_AREA_CATEGORIES[category] then
				table.insert(
					errors,
					string.format(
						"Area at index %d has an invalid category (expected terrain, path, service, nature, decoration, or residential)",
						index
					)
				)
			end
		end
	end

	if data.gameplay == nil then
		table.insert(warnings, "Gameplay metadata is not configured; this manifest currently describes visual areas only.")
	elseif typeof(data.gameplay) ~= "table" then
		table.insert(errors, "'gameplay' must be a table when provided")
	else
		local gameplay = data.gameplay :: { [string]: any }

		if typeof(gameplay.configured) ~= "boolean" then
			table.insert(errors, "'gameplay.configured' must be a boolean")
		elseif gameplay.configured == false then
			table.insert(warnings, "Gameplay metadata is marked as not configured yet.")
		else
			if not isNonEmptyString(gameplay.spawn) then
				table.insert(errors, "Configured gameplay requires a non-empty 'spawn' path")
			end

			if not isNonEmptyString(gameplay.goal) then
				table.insert(errors, "Configured gameplay requires a non-empty 'goal' path")
			elseif isNonEmptyString(gameplay.spawn) and gameplay.spawn == gameplay.goal then
				table.insert(errors, "'spawn' and 'goal' must refer to different paths")
			end

			validateStringArray(gameplay.waypoints, "gameplay.waypoints", errors, 2)

			if gameplay.placementZones ~= nil then
				validateStringArray(gameplay.placementZones, "gameplay.placementZones", errors, 1)
			end
		end
	end

	table.sort(errors)
	table.sort(warnings)
	return #errors == 0, errors, warnings
end



local function collectEntityIds(entries: any, indexes: { number }, label: string, errors: { string }): { [string]: number }
	local ids: { [string]: number } = {}

	for _, index in ipairs(indexes) do
		local entry = entries[index]
		if typeof(entry) ~= "table" then
			table.insert(errors, string.format("%s entry at index %d must be a table", label, index))
		else
			local id = (entry :: { [string]: any }).id
			if not isNonEmptyString(id) then
				table.insert(errors, string.format("%s entry at index %d must have a non-empty string 'id'", label, index))
			elseif ids[id] ~= nil then
				table.insert(errors, string.format("Duplicate %s ID '%s' at indexes %d and %d", label, id, ids[id], index))
			else
				ids[id] = index
			end
		end
	end

	return ids
end

-- Validates Tower Defense units, enemies, waves, and their cross-references.
--
-- Expected structure:
-- {
--     units = { { id = "archer", evolvesTo = "archer_plus" } },
--     enemies = { { id = "slime" } },
--     waves = { { spawns = { { enemyId = "slime", count = 5, interval = 1 } } } },
-- }
--
-- Returns: isValid, errors, warnings.
function Validator.ValidateTowerDefenseConfig(config: any): (boolean, { string }, { string })
	if typeof(config) ~= "table" then
		return false, { "Tower Defense config must be a table" }, {}
	end

	local data = config :: { [string]: any }
	local errors: { string } = {}
	local warnings: { string } = {}

	local unitIndexes = collectArrayIndexes(data.units, "units", errors)
	local enemyIndexes = collectArrayIndexes(data.enemies, "enemies", errors)
	local waveIndexes = collectArrayIndexes(data.waves, "waves", errors)

	if #unitIndexes == 0 then
		table.insert(errors, "Config must define at least one unit")
	end
	if #enemyIndexes == 0 then
		table.insert(errors, "Config must define at least one enemy")
	end
	if #waveIndexes == 0 then
		table.insert(errors, "Config must define at least one wave")
	end

	local unitIds = collectEntityIds(data.units, unitIndexes, "unit", errors)
	local enemyIds = collectEntityIds(data.enemies, enemyIndexes, "enemy", errors)

	-- Unit evolution references must point to a different unit in this same config.
	for _, index in ipairs(unitIndexes) do
		local unit = data.units[index]
		if typeof(unit) == "table" then
			local unitData = unit :: { [string]: any }
			if unitData.evolvesTo ~= nil then
				if not isNonEmptyString(unitData.evolvesTo) then
					table.insert(errors, string.format("Unit at index %d has an invalid 'evolvesTo' value", index))
				elseif unitData.id == unitData.evolvesTo then
					table.insert(errors, string.format("Unit '%s' cannot evolve into itself", unitData.id))
				elseif unitIds[unitData.evolvesTo] == nil then
					table.insert(
						errors,
						string.format("Unit '%s' evolves into unknown unit '%s'", tostring(unitData.id), unitData.evolvesTo)
					)
				end
			end
		end
	end

	-- Each wave must contain at least one spawn instruction. Every spawn must reference
	-- a declared enemy and have a positive integer count.
	for _, waveIndex in ipairs(waveIndexes) do
		local wave = data.waves[waveIndex]
		if typeof(wave) ~= "table" then
			table.insert(errors, string.format("Wave at index %d must be a table", waveIndex))
		else
			local waveData = wave :: { [string]: any }
			local spawnIndexes = collectArrayIndexes(waveData.spawns, string.format("waves[%d].spawns", waveIndex), errors)

			if #spawnIndexes == 0 then
				table.insert(errors, string.format("Wave at index %d must contain at least one spawn instruction", waveIndex))
			end

			for _, spawnIndex in ipairs(spawnIndexes) do
				local spawn = waveData.spawns[spawnIndex]
				if typeof(spawn) ~= "table" then
					table.insert(errors, string.format("Wave %d spawn %d must be a table", waveIndex, spawnIndex))
				else
					local spawnData = spawn :: { [string]: any }
					local enemyId = spawnData.enemyId
					local count = spawnData.count
					local interval = spawnData.interval

					if not isNonEmptyString(enemyId) then
						table.insert(errors, string.format("Wave %d spawn %d must have a non-empty 'enemyId'", waveIndex, spawnIndex))
					elseif enemyIds[enemyId] == nil then
						table.insert(errors, string.format("Wave %d references unknown enemy '%s'", waveIndex, enemyId))
					end

					if typeof(count) ~= "number" or not isFiniteNumber(count) or count < 1 or count % 1 ~= 0 then
						table.insert(errors, string.format("Wave %d spawn %d 'count' must be a positive integer", waveIndex, spawnIndex))
					end

					if interval ~= nil and (typeof(interval) ~= "number" or not isFiniteNumber(interval) or interval < 0) then
						table.insert(errors, string.format("Wave %d spawn %d 'interval' must be a finite non-negative number", waveIndex, spawnIndex))
					end
				end
			end
		end
	end

	table.sort(errors)
	table.sort(warnings)
	return #errors == 0, errors, warnings
end

local function resolveInstancePath(root: Instance, path: string): Instance?
	local current = root
	local segments = string.split(path, "/")

	if #segments == 0 then
		return nil
	end

	for _, segment in ipairs(segments) do
		if segment == "" or segment == "." or segment == ".." then
			return nil
		end

		local child = current:FindFirstChild(segment)
		if child == nil then
			return nil
		end

		current = child
	end

	return current
end

-- Checks real Roblox Instances below root using slash-separated, direct-child paths.
-- Each check supports: path, required (default true), expectedClass, and attributes.
-- Returns: isValid, errors, warnings.
function Validator.ValidateInstanceHierarchy(root: any, checks: any): (boolean, { string }, { string })
	if typeof(root) ~= "Instance" then
		return false, { "Root must be a Roblox Instance" }, {}
	end

	if typeof(checks) ~= "table" then
		return false, { "Checks must be an array" }, {}
	end

	local errors: { string } = {}
	local warnings: { string } = {}
	local indexes = collectArrayIndexes(checks, "checks", errors)
	local seenPaths: { [string]: number } = {}

	for _, index in ipairs(indexes) do
		local check = checks[index]

		if typeof(check) ~= "table" then
			table.insert(errors, string.format("Check at index %d must be a table", index))
			continue
		end

		local checkData = check :: { [string]: any }
		local path = checkData.path
		local required = if checkData.required == nil then true else checkData.required
		local expectedClass = checkData.expectedClass
		local attributes = checkData.attributes

		if not isNonEmptyString(path) then
			table.insert(errors, string.format("Check at index %d must have a non-empty 'path'", index))
			continue
		end

		if typeof(required) ~= "boolean" then
			table.insert(errors, string.format("Check '%s': 'required' must be a boolean", path))
			continue
		end

		local segments = string.split(path, "/")
		local validPath = #segments > 0
		for _, segment in ipairs(segments) do
			if segment == "" or segment == "." or segment == ".." then
				validPath = false
				break
			end
		end

		if not validPath then
			table.insert(errors, string.format("Check '%s' is not a valid relative path", path))
			continue
		end

		if seenPaths[path] ~= nil then
			table.insert(errors, string.format("Duplicate Instance path '%s' at checks %d and %d", path, seenPaths[path], index))
		else
			seenPaths[path] = index
		end

		if expectedClass ~= nil and not isNonEmptyString(expectedClass) then
			table.insert(errors, string.format("Check '%s': 'expectedClass' must be a non-empty class name", path))
			continue
		end

		if attributes ~= nil and typeof(attributes) ~= "table" then
			table.insert(errors, string.format("Check '%s': 'attributes' must be a table", path))
			continue
		end

		local instance = resolveInstancePath(root, path)
		if instance == nil then
			if required then
				table.insert(errors, string.format("Required Instance '%s' was not found below '%s'", path, root:GetFullName()))
			else
				table.insert(warnings, string.format("Optional Instance '%s' was not found", path))
			end
			continue
		end

		if expectedClass ~= nil then
			local classMatches = false
			local success, result = pcall(function()
				return instance:IsA(expectedClass)
			end)

			if success then
				classMatches = result
			end

			if not classMatches then
				table.insert(
					errors,
					string.format(
						"Instance '%s' must be a %s (found %s)",
						path,
						expectedClass,
						instance.ClassName
					)
				)
			end
		end

		if typeof(attributes) == "table" then
			for attributeName, expectedValue in pairs(attributes) do
				if not isNonEmptyString(attributeName) then
					table.insert(errors, string.format("Check '%s' contains an invalid attribute name", path))
				else
					local actualValue = instance:GetAttribute(attributeName)
					if actualValue ~= expectedValue then
						table.insert(
							errors,
							string.format(
								"Instance '%s' attribute '%s' did not match the expected value",
								path,
								attributeName
							)
						)
					end
				end
			end
		end
	end

	table.sort(errors)
	table.sort(warnings)
	return #errors == 0, errors, warnings
end

return Validator
