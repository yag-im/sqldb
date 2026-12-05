# catalogue-maintenance Specification

## Purpose

Describes how operators reload and patch the game catalogue tables with sqldb scripts. Shared contracts and system context live in the `yag-specs` store.

## Requirements

### Requirement: Operator-maintained catalogue data
The operator script `scripts/update_tables.sh <env>` SHALL truncate `games.games`, `games.companies`, `games.genres` and `games.platforms`, `\copy` them from CSV, then re-apply patches `200`–`204`. Those patches insert manual rows with ids ≥ 1000000, change `games.releases.is_visible`, delete a release, and change genres and descriptions.
Owner: sqldb (operator) · [Confirmed] · Evidence: sqldb `scripts/update_tables.sh:26-48`, `scripts/patches/201_patch_games.sql`, `202_patch_games_tmp.sql`.

#### Scenario: Catalogue reload renumbers games
- **WHEN** `update_tables.sh` truncates `games.games` with `RESTART IDENTITY`
- **THEN** existing `games.releases.game_id` values may no longer match, nothing detects it, and releases must be refreshed from the ports project
