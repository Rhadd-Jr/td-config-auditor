# TD Config Auditor

[![Luau CI](https://github.com/Rhadd-Jr/td-config-auditor/actions/workflows/luau-ci.yml/badge.svg)](https://github.com/Rhadd-Jr/td-config-auditor/actions/workflows/luau-ci.yml)

A lightweight Luau library for validating configuration data and map hierarchies in Roblox Tower Defense projects.

The goal is simple: catch common data-entry mistakes before they become bugs in your game.

## Features

- Check required fields and value types.
- Set numeric minimums, maximums, and integer requirements.
- Set minimum and maximum string byte lengths.
- Detect duplicate IDs and sparse arrays.
- Validate visual-map manifests and report when gameplay metadata is still missing.
- Inspect real Roblox Instance hierarchies by relative path.
- Check Instance classes and attribute values.
- Return sorted, human-readable validation errors and warnings.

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

A manifest requires a non-empty `id` and `name`, a dense `areas` array, and areas with unique IDs, unique source collection names, names, and supported categories. Gameplay metadata is optional during the visual-only stage. Set `gameplay.configured = true` to require spawn, goal, and at least two waypoint paths.

This function validates the manifest data only. It does not read Blender files or inspect a live Roblox place.

### `Validator.ValidateInstanceHierarchy(root, checks)`

Checks actual Roblox Instances below a supplied root Instance. Paths are slash-separated and resolve through direct children, not recursive descendant searches.

Each check supports:

| Field | Type | Description |
| --- | --- | --- |
| `path` | string | Required relative path below `root`, such as `Gameplay/Spawn`. |
| `required` | boolean | Defaults to `true`. Missing optional paths produce warnings. |
| `expectedClass` | string | Optional Roblox class checked with `Instance:IsA`, such as `Folder`, `Model`, or `BasePart`. |
| `attributes` | table | Optional map of attribute names to expected values. |

Returns `isValid, errors, warnings`. It detects missing required paths, invalid paths, duplicate checks, class mismatches, and attribute mismatches.

The function checks only the paths you provide. It does not infer gameplay semantics from geometry or decide whether a path is physically playable.

### `Validator.ValidateTowerDefenseConfig(config)`

Validates the required `units`, `enemies`, and `waves` arrays and their cross-references. It checks unique unit/enemy IDs, optional unit `evolvesTo` references, wave enemy references, positive integer spawn counts, and non-negative spawn intervals. See [Tower Defense configuration](docs/tower-defense-config.md) and the sample in `examples/tower-defense-config.luau`.

## Examples

- `examples/basic-usage.luau`: validates a Tower Defense unit configuration.
- `examples/tower-defense-config.luau`: sample Tower Defense configuration data.
- `examples/validate-tower-defense-config.server.luau`: runnable Roblox Studio validation example.
- `examples/utd-vila-v5-manifest.luau`: records the visual collections identified in the UTD Vila V5 Blender project.
- `examples/validate-imported-map.server.luau`: checks a suggested Roblox hierarchy for the imported village.
- `tests/Validator.spec.luau`: assertions for data, manifests, and live Instance hierarchy checks.

Run `luau tests/unit.spec.luau` from the repository root for standalone tests. Run `tests/Validator.spec.luau` from a Script in Roblox Studio with the module in `ReplicatedStorage` as `TDConfigAuditor`. See [Testing](docs/testing.md) for the distinction between the two suites.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for the contribution workflow and test requirements.

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for the initial MVP scope.

## Current scope

This is an early MVP. It validates individual fields, unique IDs, dense arrays, manifest metadata, and explicitly provided Roblox Instance paths. It does not yet validate nested schemas, path connectivity, spatial overlaps, enemy movement reachability, or game balance. Tower Defense collection validation currently focuses on IDs and references, not combat balance.

## License

MIT. See [LICENSE](LICENSE).
