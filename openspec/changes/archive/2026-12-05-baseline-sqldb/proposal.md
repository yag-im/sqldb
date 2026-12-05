# Proposal: Baseline sqldb repo-local specs

## Why

yag.im keeps shared architecture and cross-service contracts in the OpenSpec store `yag-specs`, which this repository references. This change gives `sqldb` its own baseline for behaviour that only `sqldb` owns. The requirements move unchanged from the store (store change `move-repo-internal-requirements`), so each one exists in exactly one place.

## What Changes

- Add 3 requirements describing current `sqldb`-internal behaviour, including known defects. Those defects cite `X-nn` from the store's `ISSUES.md`.
- No code changes.

## Capabilities

### New Capabilities

- `catalogue-maintenance`: Describes how operators reload and patch the game catalogue tables with sqldb scripts.
- `schema-integrity`: Describes integrity mechanisms built into the sqldb schema: the session audit trigger and the deliberate use of soft references.

### Modified Capabilities

None.

## Impact

- Specs only. Store capabilities relevant to `sqldb` remain in `yag-specs`; use `openspec list --specs --store yag-specs` to see them.
