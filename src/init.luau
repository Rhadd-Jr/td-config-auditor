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

local function isFiniteNumber(value: number): boolean
	return value == value and value ~= math.huge and value ~= -math.huge
end

local function isNonNegativeInteger(value: number): boolean
	return isFiniteNumber(value) and value >= 0 and value % 1 == 0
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

	if rule.type ~= nil and typeof(rule.type) ~= "string" then
		table.insert(errors, string.format("Schema rule for '%s': 'type' must be a string", field))
		valid = false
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
				if ruleTable.min ~= nil and value < ruleTable.min then
					table.insert(errors, string.format("'%s' must be at least %s", field, tostring(ruleTable.min)))
				end

				if ruleTable.max ~= nil and value > ruleTable.max then
					table.insert(errors, string.format("'%s' must be at most %s", field, tostring(ruleTable.max)))
				end

				if ruleTable.integer == true and value % 1 ~= 0 then
					table.insert(errors, string.format("'%s' must be an integer", field))
				end

				if not isFiniteNumber(value) then
					table.insert(errors, string.format("'%s' must be a finite number", field))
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

-- Checks that every entry in a collection has a unique, non-empty string or finite number ID.
-- The collection must be an array. idField defaults to "id".
function Validator.ValidateUniqueIds(entries: any, idField: any?): (boolean, { string })
	if typeof(entries) ~= "table" then
		return false, { "Entries must be a table" }
	end

	local field = if idField == nil then "id" else idField
	if typeof(field) ~= "string" or field == "" then
		return false, { "ID field must be a non-empty string" }
	end

	local errors: { string } = {}
	local seen: { [string]: number } = {}
	local indexes: { number } = {}

	for index in pairs(entries) do
		if typeof(index) ~= "number" or index < 1 or index % 1 ~= 0 then
			table.insert(errors, "Collection keys must be positive integers")
		else
			table.insert(indexes, index)
		end
	end

	table.sort(indexes)

	for _, index in ipairs(indexes) do
		local entry = entries[index]
		if typeof(entry) ~= "table" then
			table.insert(errors, string.format("Entry at index %d must be a table", index))
		else
			local id = (entry :: { [string]: any })[field]
			if typeof(id) == "string" then
				if id == "" then
					table.insert(errors, string.format("Entry at index %d has an empty ID", index))
				else
					local normalizedId = "string:" .. id
					if seen[normalizedId] ~= nil then
						table.insert(errors, string.format("Duplicate ID '%s' at indexes %d and %d", id, seen[normalizedId], index))
					else
						seen[normalizedId] = index
					end
				end
			elseif typeof(id) == "number" and isFiniteNumber(id) then
				local normalizedId = "number:" .. tostring(id)
				if seen[normalizedId] ~= nil then
					table.insert(errors, string.format("Duplicate ID '%s' at indexes %d and %d", tostring(id), seen[normalizedId], index))
				else
					seen[normalizedId] = index
				end
			else
				table.insert(errors, string.format("Entry at index %d must have a non-empty string or finite number ID in '%s'", index, field))
			end
		end
	end

	table.sort(errors)
	return #errors == 0, errors
end

return Validator
