# Contributing

Thanks for considering a contribution to TD Config Auditor.

## Before opening a pull request

1. Open an issue describing the bug or proposed change.
2. Keep changes focused. Avoid mixing unrelated refactors and features.
3. Add or update standalone tests for behavior that does not require Roblox Engine APIs.
4. Add or update Roblox Studio integration tests when a change uses `Instance`, services, or other engine features.
5. Update the README or documentation when public behavior changes.

## Running standalone tests

Install the official Luau command-line interpreter and run this from the repository root:

```sh
luau tests/unit.spec.luau
```

GitHub Actions runs this same suite on pushes to `main` and pull requests.

## Roblox Studio integration tests

Run `tests/Validator.spec.luau` from a Script in Roblox Studio with the module available as `ReplicatedStorage.TDConfigAuditor`.

Do not claim Studio integration tests passed unless they were actually run in Roblox Studio.

## Code expectations

- Keep the public API small and documented.
- Prefer clear validation errors over silent coercion.
- Do not add assumptions about a specific game's balance.
- Keep examples synthetic unless they are explicitly labeled as project-specific.
- Do not include proprietary game assets or private project data in contributions.

## Pull request description

Explain the problem, the behavior changed, how it was tested, and any known limitations.
