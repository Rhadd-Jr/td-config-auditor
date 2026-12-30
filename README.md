# TD Config Auditor

A lightweight Luau library for validating configuration data in Roblox Tower Defense projects.

The goal is simple: catch common data-entry mistakes before they become bugs in your game.

## Features

- Check required fields and value types.
- Set numeric minimums, maximums, and integer requirements.
- Set minimum and maximum string byte lengths.
- Detect duplicate IDs and sparse arrays.
- Validate visual-map manifests and report when gameplay metadata is still missing.
- Return sorted, human-readable validation errors.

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
    id = { type = "string", required = true, minLength = 1 },
    damage = { type = "number", required = true, min = 0 },
    cost = { type = "number", required = true, min = 0, integer = true },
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

Returns `isValid, errors`. The error list is empty when valid. Supported `type` values are `string`, `number`, `boolean`, `table`, `Instance`, `Vector2`, `Vector3`, `CFrame`, `Color3`, `BrickColor`, `EnumItem`, `UDim`, and `UDim2`.

| Option | Type | Description |
| --- | --- | --- |
| `required` | boolean | Rejects a missing (`nil`) field when true. |
| `type` | string | Expected result from Luau's `typeof`. |
| `min` / `max` | number | Inclusive numeric boundaries. |
| `integer` | boolean | Requires a whole number when true. |
| `minLength` / `maxLength` | number | Inclusive string byte-length boundaries (non-negative integers). |

Numeric constraints require `type = "number"`. String-length constraints require `type = "string"`. Unknown data fields are currently ignored.

### `Validator.ValidateUniqueIds(entries, idField?)`

Checks a dense array for missing or duplicate IDs. IDs must be non-empty strings or finite numbers. The optional `idField` defaults to `"id"`. Sparse arrays and dictionary keys are rejected.

Returns `isValid, errors`.

### `Validator.ValidateMapManifest(manifest)`

Checks the structure of a map manifest and returns `isValid, errors, warnings`.

A manifest requires:
- A non-empty `id` and `name`.
- A dense `areas` array.
- Each area to have a unique `id`, a `name`, a unique `sourceCollection`, and a supported `category`.

Supported area categories are `terrain`, `path`, `service`, `nature`, `decoration`, and `residential`.

Gameplay metadata is optional while a map is still visual-only. Set `gameplay.configured = true` to require non-empty `spawn` and `goal` paths plus at least two `waypoints`. `placementZones` is optional, but when supplied it must be a non-empty array of non-empty strings. A visual-only manifest passes validation with a warning rather than pretending gameplay is ready.

**Important:** map manifests describe data supplied by the developer. This function does not read Blender files, inspect 3D geometry, or verify that the paths exist in a live Roblox place.

## Examples

- `examples/basic-usage.luau`: validates a Tower Defense unit configuration.
- `examples/utd-vila-v5-manifest.luau`: records the visual collections identified in the UTD Vila V5 Blender project.
- `tests/Validator.spec.luau`: basic assertions for valid input and common validation failures.

To run the test script in Roblox Studio, place the ModuleScript in `ReplicatedStorage` as `TDConfigAuditor`, then run the test file from a Script.

## Current scope

This is an early MVP. It validates individual fields, unique IDs, dense arrays, and map-manifest metadata. It does not yet validate nested configuration schemas, live Roblox Instance hierarchies, cross-references between units and enemies, wave composition, or game balance.

## License

MIT. See [LICENSE](LICENSE).
