# schema-integrity Specification

## Purpose

Describes integrity mechanisms built into the sqldb schema: the session audit trigger and the deliberate use of soft references. Shared contracts and system context live in the `yag-specs` store.

## Requirements

### Requirement: Session audit log is written by the database
A trigger SHALL copy every INSERT, UPDATE and DELETE on `sessions.sessions` into `sessions.sessions_logs`, logging a DELETE with `status='closed'`. A BEFORE UPDATE trigger SHALL refresh `sessions.sessions.updated`.
Owner: sqldb · [Confirmed] · Evidence: sqldb `init/102_sessions_create_tables.sql:37-72`.

#### Scenario: Closing a session
- **WHEN** yagsvc deletes a session row
- **THEN** `sessions_logs` receives a copy of it with status `closed`, and no live row ever has status `closed`

### Requirement: Soft references and foreign keys
`games.releases.game_id`, `games.releases.platform_id`, `sessions.app_release_uuid` and `stats.webrtc_stats_logs.session_id` SHALL have no foreign keys. The only real FKs SHALL be to `accounts.users(id)`, with no ON DELETE action.
Owner: sqldb · [Confirmed] · Evidence: sqldb `init/100…:54,59`, `init/102…:9`, `init/103…:4-26`.

#### Scenario: Deleting a user
- **WHEN** an operator deletes an `accounts.users` row that sessions, logs, stats or OAuth links reference
- **THEN** the delete fails on the FK
