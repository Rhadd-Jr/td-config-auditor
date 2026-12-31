# Tower Defense configuration validation

`Validator.ValidateTowerDefenseConfig(config)` checks a combined Tower Defense data table and validates references between its collections.

It returns three values:

- `isValid`: whether the config passed.
- `errors`: sorted validation errors.
- `warnings`: reserved for non-blocking notices. The current implementation returns an empty warnings list.

## Expected structure

```lua
local config = {
    units = {
        { id = "archer", evolvesTo = "archer_elite" },
        { id = "archer_elite" },
    },

    enemies = {
        { id = "slime" },
        { id = "goblin" },
    },

    waves = {
        {
            spawns = {
                { enemyId = "slime", count = 5, interval = 1 },
                { enemyId = "goblin", count = 2, interval = 2.5 },
            },
        },
    },
}
```

## Rules currently checked

**Units**
- The `units` collection must be a dense array with at least one entry.
- Every unit must be a table with a unique, non-empty string `id`.
- Optional `evolvesTo` must be a non-empty string that references another unit in the same collection.
- A unit cannot evolve into itself.

**Enemies**
- The `enemies` collection must be a dense array with at least one entry.
- Every enemy must be a table with a unique, non-empty string `id`.

**Waves**
- The `waves` collection must be a dense array with at least one entry.
- Every wave must be a table containing at least one spawn instruction in a dense `spawns` array.
- Every spawn instruction must reference an enemy ID that exists in `enemies`.
- `count` must be a positive integer.
- Optional `interval` must be a finite, non-negative number.

The validator intentionally does not impose damage, health, cost, range, cooldown, or balancing rules. Those vary between games and should be expressed with `Validator.Validate(data, schema)` or added as optional rules later.

## Example

See `examples/tower-defense-config.luau` for a complete sample. The sample is demonstration data, not actual UTD unit or enemy data.
