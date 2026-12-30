# Map manifest format

A map manifest is a Luau table describing named areas in a map and, when ready, the gameplay paths associated with them.

It is intentionally separate from the visual asset. A Blender project contains scene data and geometry; the Luau validator receives a manifest table. It does not parse `.blend` files.

## Visual-only stage

A map can be documented before gameplay anchors are placed. Set `gameplay.configured = false`. The manifest will pass structural validation and return a warning that gameplay metadata is incomplete.

The UTD Vila V5 example uses the collection names found in `UTD_Vila_V5.blend`: `GR01` through `GR16`. These entries describe visual groups only. They are not claims that each collection has already been imported as a Roblox Model or Folder.

## Gameplay-ready stage

After importing the visual map into Roblox and creating the actual gameplay anchors, set:

```lua
gameplay = {
    configured = true,
    spawn = "Gameplay/Spawn",
    goal = "Gameplay/Goal",
    waypoints = {
        "Gameplay/Waypoints/01",
        "Gameplay/Waypoints/02",
    },
    placementZones = {
        "Gameplay/PlacementZones/01",
    },
}
```

The current validator checks that these values are present and well-formed. It does not resolve those paths against Workspace or prove that the referenced Instances exist. Live hierarchy validation should be implemented as a separate feature once the imported Roblox hierarchy and naming convention are known.

## Area categories

- `terrain`: terrain and ground.
- `path`: paths and route-related visual areas.
- `service`: player-facing buildings or service locations.
- `nature`: vegetation, rocks, gardens, and natural scenery.
- `decoration`: furniture, lighting, walls, and decorative details.
- `residential`: houses and residential structures.
