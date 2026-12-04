<!-- Classification: DEC; Scope: platform; Domain: Platform; Capability: Database -->
# ADR-031 — Schema ownership and current-model SSOT

Status: Accepted

Supersedes conflicting ownership / rebuild wording in [ADR-010](ADR-010-platform-identity-schema.md), [ADR-014](ADR-014-platform-authorization.md), and [ADR-028](ADR-028-process-runtime-ownership-process-engine.md) (Global container / Identity / Security definition owners). Those ADRs remain in force for schema shape and runtime behavior except where this record replaces ownership and reconstruction rules.

## Context

Multiple database script concepts (`current_model` sources, consolidated `current_model.sql`, `current-state.sql`, per-file DROP lists, migrations used as reconstruct paths) forced developers to choose among rebuild strategies. Cross-owner hard FKs also blocked schema-isolated re-apply. Definition ownership for Identity and Security lived in SHARED-UI while EAC orchestrated deploy; Global schema container ownership was split between EAC and Process Engine.

## Decision

### Schema definition ownership

| Schema / objects | Authoritative owner repository |
| --- | --- |
| `Identity` (all objects) | `breezeon-system-admin-eac` |
| `Security` (all objects) | `breezeon-system-admin-eac` |
| `System` (all objects) | `breezeon-system-admin-eac` |
| `dbo.BreezeOnSchemaVersions` | `breezeon-system-admin-eac` |
| `Global` (schema container and **all** Global objects, including Process Runtime and `Global.P_GET_ProcessTable`) | `breezeon-system-process-engine` |
| `{UniqueCode}` application schemas | Owning product application repository |

`breezeon-system-shared-ui` owns presentation and identity/authorization **services**; it does **not** own authoritative T-SQL schema definitions.

### Single rebuild artifact

- Editable sources remain under `sql/current_model/` (one file per object) for maintainability.
- Committed **`sql/current_model.sql`** is the **only** supported schema reconstruction / execution artifact for that owner (regenerated from allowlisted sources; never hand-edited).
- **`sql/current-state.sql`**, schema snapshots as rebuild sources, and migration-replay reconstruction are **forbidden**.
- `current_model` contains **zero seed data**. Seed lives only under `sql/seed/` and/or `seed/eac/`.
- Hosted `sql/migration_scripts/` may exist as deployment deltas; they are **not** the source of truth and must not be used to rebuild a database from scratch.

### Cross-owner references

- Hard foreign keys are allowed **only within one schema owner**.
- References that cross ownership boundaries are **soft references** (GUID/Code columns without FK), including application `{UniqueCode}.Process.ProcessGUID` → `Global.Process`.

### Rebuild behavior

Each owner’s consolidated `sql/current_model.sql` begins with a **metadata-driven cleanup** limited to that owner’s schemas (catalog discovery via `sys.*`; no hardcoded drop object lists), then recreates the latest model from allowlisted sources. Re-applying the same script must be idempotent (1× / 2× / 3× converge).

### Local / clean apply order

1. EAC `sql/current_model.sql` (`Identity`, `Security`, `System`, ledger)
2. Process Engine `sql/current_model.sql` (`Global`)
3. Application `sql/current_model.sql` (`{UniqueCode}` only)

## Consequences

- Identity/Security DDL moves from SHARED-UI into EAC; Global container and `P_GET_ProcessTable` move fully into Process Engine.
- App → `Global.Process` hard FKs are removed.
- **Schema Rebuild governance is local-first** (not GitHub Actions):
  1. **Export validation** — deterministic `export-schema-rebuild` keeps `sql/current_model.sql` current.
  2. **Mandatory pre-push validation** — platform hook via `install-schema-governance-hooks.ps1` blocks a stale rebuild script from leaving the workstation.
  3. **Local rebuild validation** — `test-schema-rebuild` multi-applies against local SQL when schema rebuild behavior changes.
- Generation of `sql/current_model.sql` must be **deterministic** (no timestamps or other volatile metadata).
- New applications scaffold `sql/current_model/` + `sql/current_model.sql` on day one and install schema governance hooks during bootstrap/setup.
- Hosted environments evolve through **migrations**, not by replaying `current_model.sql` on populated databases.
