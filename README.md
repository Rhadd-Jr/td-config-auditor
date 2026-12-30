# TD Config Auditor

A lightweight Luau library for validating configuration tables in Roblox Tower Defense projects.

The goal is simple: catch common data-entry mistakes before they become bugs in your game.

## Features

- Check required fields.
- Check value types with Luau's `typeof`.
- Set minimum and maximum numeric values.
- Require whole numbers for values such as costs and wave indexes.
- Set minimum and maximum string byte lengths.
- Detect duplicate or missing IDs in configuration arrays.
- Receive a sorted list of validation errors.
- Validate your own unit, enemy, wave, and other configuration schemas.

## Installation

Place the contents of `src/init.luau` in a ModuleScript named `TDConfigAuditor` inside `ReplicatedStorage`.

You can also adapt the module location to your project. Update the `require` path in the examples if you use a different location.

## Quick start

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Validator = require(ReplicatedStorage:WaitForChild("TDConfigAuditor"))

local unit = {
    id = "archer",
    damage = 25,
    cost = 100,
}

local schema = {
    id = {
        type = "string",
        required = true,
        minLength = 1,
    },
    damage = {
        type = "number",
        required = true,
        min = 0,
    },
    cost = {
        type = "number",
        required = true,
        min = 0,
        integer = true,
    },
}

local isValid, errors = Validator.Validate(unit, schema)

if not isValid then
    for _, message in ipairs(errors) do
        warn(message)
    end
end
```

## API

### `Validator.Validate(data, schema)`

Validates a data table against a schema.

Returns two values:

- `isValid`: `true` when no errors were found; otherwise `false`.
- `errors`: an array of human-readable error messages. The array is empty when the data is valid.

Each schema field supports these options:

| Option | Type | Description |
| --- | --- | --- |
| `required` | boolean | Rejects a missing (`nil`) field when set to `true`. |
| `type` | string | Expected result from Luau's `typeof`, such as `"string"`, `"number"`, or `"boolean"`. |
| `min` | number | Minimum allowed numeric value. |
| `max` | number | Maximum allowed numeric value. |
| `integer` | boolean | Requires a whole number when set to `true`. |
| `minLength` | number | Minimum string byte length (non-negative integer). |
| `maxLength` | number | Maximum string byte length (non-negative integer). |

Numeric constraints require `type = "number"`. String-length constraints require `type = "string"`. Invalid schema rules are reported as errors rather than silently ignored. Unknown data fields are currently ignored.

### `Validator.ValidateUniqueIds(entries, idField?)`

Checks an array of entries for missing or duplicate IDs. The ID must be a non-empty string or a finite number. The optional `idField` parameter defaults to `"id"`.

Returns the same `isValid, errors` pair as `Validate`. Collection indexes must be positive integers.

## Example and tests

- `examples/basic-usage.luau` contains a Tower Defense unit configuration example.
- `tests/Validator.spec.luau` contains basic assertions for valid data and common validation failures, including duplicate IDs.

To run the test script in Roblox Studio, place the ModuleScript in `ReplicatedStorage` as `TDConfigAuditor`, then run the test file from a Script.

## Current scope

This is an early MVP. It validates individual fields and duplicate IDs in a single collection. It does not yet validate nested tables, references between units and enemies, wave composition, or game balance. Those should be added as separate features with tests rather than hidden assumptions in the validator.

## License

MIT. See [LICENSE](LICENSE).
