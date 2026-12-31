# Testing

TD Config Auditor has two test layers because some features depend on Roblox Engine objects and others do not.

## Standalone unit tests

The standalone suite covers pure Luau behavior: schema validation, required fields, numeric and string boundaries, unique IDs, sparse arrays, and the UTD Vila V5 visual manifest.

The suite runs in GitHub Actions on pushes to `main`, pull requests, and manual workflow dispatch. It uses the official Luau command-line interpreter, built from the `luau-lang/luau` source repository.

To run it locally:

1. Install the official Luau command-line interpreter.
2. Open a terminal at the repository root.
3. Run:

```sh
luau tests/unit.spec.luau
```

The script prints one `[PASS]` line for each test and exits with a failure if an assertion fails.

## Roblox Studio integration tests

`tests/Validator.spec.luau` covers Roblox-specific behavior, including `Instance.new`, class checks, attributes, and hierarchy paths.

Run this test from a Script in Roblox Studio with the `TDConfigAuditor` ModuleScript placed in `ReplicatedStorage`.

These tests are intentionally not part of the standalone CLI workflow: the plain Luau interpreter does not provide Roblox Engine services or real `Instance` objects.

## Reading CI results

Open the repository's **Actions** tab and select **Luau CI**. A green run means the standalone suite passed. It does not mean the Roblox Studio integration tests or imported map have been tested.
