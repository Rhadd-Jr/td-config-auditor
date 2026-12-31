# Map manifest and live hierarchy validation

A map manifest documents the map's named visual areas. Live hierarchy validation checks actual Roblox Instances after the map has been imported into a Roblox place.

These are separate tasks: the Blender project describes scene data and geometry; the Luau library receives tables and Roblox Instances. It does not parse `.blend` files.

## 1. Visual-only manifest

The UTD Vila V5 example records the collection names identified in the Blender project: `GR01` through `GR16`. These entries describe visual groups only. They do not claim that the collections have been imported as Roblox Models or Folders.

## 2. Suggested Roblox hierarchy

The following is a convention for organizing the imported map. It is a suggested target, not a description of the current place file:

```text
Workspace
└── UTD_Vila_V5 (Model)
    ├── Visual (Folder)
    │   ├── GR01
    │   ├── GR02
    │   ├── ...
    │   └── GR16
    └── Gameplay (Folder)
        ├── Spawn (Part)
        ├── Goal (Part)
        ├── Waypoints (Folder)
        │   ├── 01 (Part)
        │   └── 02 (Part)
        └── PlacementZones (Folder)
            └── 01 (Part)
```

The imported collection objects can be Models, Folders, or other Instances. The example checks their existence without assuming their class. Gameplay anchors are expected to be BaseParts in this proposed convention.

## 3. Validate the real hierarchy

Use `Validator.ValidateInstanceHierarchy(root, checks)`. The root is a Roblox Instance, and each check path is resolved one direct child at a time below that root.

```lua
local isValid, errors, warnings = Validator.ValidateInstanceHierarchy(map, {
    { path = "Visual/GR01" },
    { path = "Gameplay/Spawn", expectedClass = "BasePart" },
    { path = "Gameplay/Goal", expectedClass = "BasePart" },
})
```

Set `required = false` for an optional path. Missing optional paths become warnings; missing required paths are errors. You can also require attribute values:

```lua
{
    path = "Gameplay/Spawn",
    expectedClass = "BasePart",
    attributes = {
        MapRole = "Spawn",
    },
}
```

The validator reports missing paths, invalid relative paths, duplicate checks, class mismatches, and attribute mismatches.

## 4. Gameplay-ready stage

After the actual anchors exist in Roblox, update the Luau map manifest's gameplay metadata with their relative paths. `ValidateMapManifest` checks the manifest's structure; `ValidateInstanceHierarchy` checks that the corresponding Instances exist and match the expected classes and attributes.

Neither function verifies that a path is walkable, that waypoints form a continuous route, that placement areas are balanced, or that enemies can physically reach the goal. Those require spatial and gameplay checks and are future work.

## 5. Running tests

Run `tests/Validator.spec.luau` from a Script in Roblox Studio. The hierarchy tests create a temporary Folder and Parts under Workspace, validate them, then destroy the temporary test model.
