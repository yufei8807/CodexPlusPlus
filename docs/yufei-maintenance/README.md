# CodexPlusPlus Maintenance

This directory is the long-term maintenance layer for your Codex++ customizations.

It keeps four things separate:

1. Upstream or fork source code
2. Your reusable patch set
3. Local machine install steps
4. User scripts that should survive app upgrades

## Layout

- `manifest.json`: fork, upstream, tracked files, patch root, and current base tag
- `patches/`: per-file patches applied onto a fresh checkout/tag
- `user_scripts/`: Codex++ user scripts that should survive app upgrades
- `scripts/`: helper scripts for clone, upgrade, apply, install, and patch refresh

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
./scripts/upgrade-to-tag.sh ~/dev/CodexPlusPlus v1.2.18
```

3. Optional: build and install in one go:

```bash
./scripts/upgrade-to-tag.sh ~/dev/CodexPlusPlus v1.2.18 --install
```

4. If you later edit files directly inside the checkout, regenerate the patch set:

```bash
./scripts/refresh-patches.sh ~/dev/CodexPlusPlus
```

## Notes

- The patch layer applies tracked hunks instead of replacing full source files.
- `upgrade-to-tag.sh` updates the embedded `base_tag` in the copied maintenance snapshot so future patch refreshes diff against the new upstream tag.
- Legacy wrappers `apply-overrides.sh` and `refresh-overrides.sh` still exist and forward to the patch-based scripts.
- After each upgrade, review `git diff --stat` and `git diff` inside the checkout before committing.
- App install still modifies `/Applications`, so keep that as an explicit step.
- The user script is versioned here and can be reinstalled independently of the app binaries.
