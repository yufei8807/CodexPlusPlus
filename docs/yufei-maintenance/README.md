# CodexPlusPlus Maintenance

This directory is the long-term maintenance layer for your Codex++ customizations.

It keeps three things separate:

1. Upstream or fork source code
2. Your reusable overrides
3. Local machine install steps

## Layout

- `manifest.json`: fork, upstream, tracked files, and current base tag
- `overrides/`: source files copied over a fresh checkout
- `user_scripts/`: Codex++ user scripts that should survive app upgrades
- `scripts/`: helper scripts for clone, upgrade, apply, and refresh

## Tracked customizations

- startup account usage refresh and query cache hydration
- context/account usage panel user script
- proxy settings UI restoration in manager
- proxy settings persistence in core settings
- launcher proxy injection
- launcher proxy diagnostics logging

## Recommended workflow

1. Prepare a local checkout of your fork:

```bash
./scripts/prepare-fork.sh ~/dev/CodexPlusPlus
```

2. Upgrade to a new upstream tag and reapply customizations:

```bash
./scripts/upgrade-to-tag.sh ~/dev/CodexPlusPlus v1.2.9
```

3. Optional: build and install in one go:

```bash
./scripts/upgrade-to-tag.sh ~/dev/CodexPlusPlus v1.2.9 --install
```

4. If you later edit files directly inside the checkout, sync them back here:

```bash
./scripts/refresh-overrides.sh ~/dev/CodexPlusPlus
```

## Notes

- The override layer uses file replacement for a small set of tracked files.
- After each upgrade, review `git diff --stat` and `git diff` inside the checkout before committing.
- App install still modifies `/Applications`, so keep that as an explicit step.
- The user script is versioned here and can be reinstalled independently of the app binaries.
