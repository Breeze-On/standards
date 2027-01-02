<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: Database -->
# Local database sandbox

Owner: Engineering

Standard for running a **local SQL Server** in Docker so Breeze On applications can develop and test without consuming Azure SQL or Entra tokens.

Hosted environments (DEV / UAT / PRD) remain **Azure SQL** with Managed Identity (or Entra Default for operators). Local password authentication is **local only** — never use SQL `sa` passwords against Azure SQL. Environment definitions: [environments.md](environments.md). Decision context: [ADR-003](../decisions/ADR-003-azure-sql-with-local-docker-sql.md).

## Purpose

- Same engine dialect as production: **SQL Server / T-SQL** (see [database.md](database.md)).
- No Azure SQL DTU/vCore use and no Entra token use for routine local runs.
- Each application applies its own `sql/current_model/` scripts against the **shared** local catalog (`BreezeOnLocal`) — not a separate per-app physical database.

## Shared local SQL instance and EAC dependency

All Breeze On applications on a developer machine share **one** local SQL Server container and **one** physical database (mirrors hosted: N App Services + one customer-environment database):

| Resource | Value |
| --- | --- |
| Container | `breezeon-sql-local` |
| Host port | `1433` |
| Physical database | `BreezeOnLocal` |

**Forbidden:** separate local databases per product application; any design that requires switching catalogs to move between EAC and a product.

Because the instance and database are shared, **`breezeon-system-admin-eac` (EAC) owns the destructive platform install** of `BreezeOnLocal` when invoked by a product: drop/recreate, EAC `sql/current_model.sql` (Identity + Security + System), Process Engine `Global` pack, Identity/Security residual, and global system administrator bootstrap — with **`-PlatformOnly`** so EAC does **not** insert business/reference seed. **Each product** then applies its own UniqueCode `current_model.sql` and complete `seed/eac/` (see [data-portability.md](data-portability.md) § Per-application `seed/eac`). ADR-031.

- **Dual-Host Runtime (mandatory):** concurrent EAC + product web hosts on distinct localhost URLs against this same catalog — [local-development-scripts.md](local-development-scripts.md) § Dual-Host Runtime.
- **EAC-consuming applications require a local EAC checkout** (sibling clone at `..\breezeon-system-admin-eac` relative to the app repo, same parent folder). An app that reads EAC registry/configuration (Applications, Business Entities, Application Configuration, Data Entities, Security Groups) cannot run local without it. Onboarding stays application-centric: product `dev-reset` is the morning entry point.
- **Consumer apps orchestrate; they do not own the platform install.** A consumer `.\scripts\dev-reset.ps1` invokes EAC `scripts\dev-reset.ps1 -SkipLaunch -PlatformOnly` as a **subprocess** (EAC drops/recreates the database, applies EAC schema (Identity + Security + System), **deploys** the sibling Process Engine `Global` pack — container, `Global.P_GET_ProcessTable`, Process, and History; PE owns those objects ([ADR-031](../decisions/ADR-031-schema-ownership-and-current-model-ssot.md)); no sequence counter — applies Identity/Security residual + GSA bootstrap, and **skips** EAC business/reference seed), then the consumer applies its own business schema (if any — e.g. `{UniqueCode}.Process` extension **after** Global exists for FK order), installs **this** repo's `seed/eac/` via EAC `seed-product-owned.ps1` (explicit path; required Applications + BusinessEntityTypes + BusinessEntities; **no** EAC fallback), and launches **EAC + itself** (Dual-Host). Contract: [local-development-scripts.md](local-development-scripts.md) § Consumer apps and EAC reset · Process two-tier: [database.md](database.md) § Process table convention · [ADR-024](../decisions/ADR-024-platform-process-root.md) · [ADR-026](../decisions/ADR-026-process-engine-and-metadata-framework.md) · [ADR-028](../decisions/ADR-028-process-runtime-ownership-process-engine.md).
- **Day-to-day launch** uses the consumer `.\scripts\dev-run.ps1` (non-destructive application-only) plus EAC `dev-run` when Dual-Host. It must **not** invoke EAC reset, recreate databases, or re-apply seed.
- Consumer apps must **not** reimplement EAC database drop, EAC/platform schema apply, or GSA bootstrap. They **do** execute their own complete `seed/eac/` after platform-only install. They must **not** carry EAC SQL configuration or current-state seeds in `sql/seed/` ([database.md](database.md) § `seed/eac/`).
- Product `docker-compose.yml` is **not** day-to-day for `breezeon-sql-local` — EAC owns the container.

## Prerequisites (developer machine)

1. [Docker Desktop](https://www.docker.com/products/docker-desktop/) installed and running (Windows with WSL2 is fine).
2. A strong **SA password** that meets SQL Server complexity (at least 8 characters, upper, lower, number, symbol). Store it only in a **gitignored** `.env` and/or .NET User Secrets — never commit it and never paste it into chat or tickets.
   - **Use an ASCII-only password** (letters, digits, and basic symbols such as `!#%*`). Avoid `$` (Compose/PowerShell) and non-ASCII characters such as `£` (encoding mismatches between `.env`, Docker, and sqlcmd).
   - Replace the `.env.example` placeholder. The same `MSSQL_SA_PASSWORD` must be used in every local repo `.env` and must match the password already stored in the `breezeon-sql-local` volume.
   - Local reset/run scripts fail immediately when `.env` still contains the example placeholder, or when SQL Server rejects the `sa` login. Waiting for SQL readiness does not repair a password mismatch.
   - With `env_file: .env`, store the **literal** password (do not use `$$` unless interpolating inside a compose `environment:` value).
   - Use `env_file: .env` in compose (see template) so the password is not re-expanded via `"${MSSQL_SA_PASSWORD}"`.
3. Optional: Azure Data Studio or SSMS to inspect `localhost,1433`.

## Standard container

| Setting | Value |
| --- | --- |
| Image | `mcr.microsoft.com/mssql/server:2022-latest` |
| Host port | `1433` |
| EULA | `ACCEPT_EULA=Y` |
| SA password | `MSSQL_SA_PASSWORD` from `.env` (gitignored) |
| Data | Named Docker volume (persists across restarts) |

Starter files live in [`templates/local-sql/`](../templates/local-sql/). Copy them into each application repository root and adjust the database name / init script for that app.

## Database naming

| | Convention | EAC example |
| --- | --- | --- |
| Logical product DB | Product family name | BreezeOn |
| Environment | `Local` | Local |
| Physical database name | `{Logical}Local` | `BreezeOnLocal` |

## Connection string (local)

Use SQL authentication against the container:

```text
Server=localhost,1433;Initial Catalog={PhysicalDb};User Id=sa;Password=***;TrustServerCertificate=True;Encrypt=True
```

Do **not** commit the real password. Typical pattern:

- Docker Compose reads `MSSQL_SA_PASSWORD` from `.env`.
- The app resolves the same password from environment variable `MSSQL_SA_PASSWORD` and/or configuration `LocalSql:SaPassword` (User Secrets) and substitutes it into the Development connection string.

Optional: override the connection string with User Secrets to point at Azure SQL when intentionally testing hosted DEV (requires `az login` for Entra Default). That is not the default local path.

## Init sequence

The sequence below is executed by the repository that owns the reset. For `BreezeOnLocal` that is **EAC** (`scripts/dev-reset.ps1`); EAC-consuming apps invoke it and then apply only their own business schema/seed (see § Shared local SQL instance and EAC dependency).

1. `docker compose up -d` (from the app repo that owns `docker-compose.yml`).
2. Wait until the SQL service is healthy.
3. Create the physical database if it does not exist.
4. Rebuild/apply each owner's authoritative **`sql/current_model.sql`** (metadata-driven owned-schema cleanup + allowlisted creates). EAC applies Identity/Security/System, then Process Engine Global, then the product UniqueCode schema ([database.md](database.md) § Database Deployment Standard · ADR-031). Consolidation **fails closed** on allowlist orphans. Committed `sql/current_model.sql` is refreshed via export in the same change set as source/allowlist edits. Local workflow is **full database reset** (drop DB then apply) for multi-owner heal; hosted evolution uses migration deltas only — never migration replay as reconstruct.
5. EAC post-schema smoke: assert objects in `sql/framework-required-objects.json` exist (`OBJECT_ID`) before seed/bootstrap continues.
6. Build a **consolidated** seed deployment script from `sql/seed/` sources (and any JSON→T-SQL generation) and apply it with **one** `sqlcmd` execution ([database.md](database.md) § Database Seed Maintenance Standard). Never default-apply seed to hosted Azure SQL. Seed/`seed/eac` are **not** framework DDL channels.
7. Configure the app’s local SA password (`LocalSql:SaPassword` user-secrets and/or `MSSQL_SA_PASSWORD`) and launch via `.\scripts\dev-reset.ps1` (fresh environment). For day-to-day relaunch use `.\scripts\dev-run.ps1`. Prefer applying empty/history EF migrations on app startup rather than a separate `dotnet ef database update` in every reset when the host already calls `Database.Migrate()`.

Apps that own business schema **must** maintain `sql/seed/` and update it in the same change set as schema changes (see [database.md](database.md)). Products that host Status Report **must** seed 15–20 local processes with history and child-grid rows ([status-report.md](ui/patterns/status-report.md) § Local process sample seed). After EAC framework DDL lands, consumers must run **`dev-reset`** (not `dev-run`) so `BreezeOnLocal` is rebuilt from the allowlisted model.

### SSMS / Azure Data Studio

| Setting | Value |
| --- | --- |
| Server | `localhost,1433` |
| Auth | SQL Server Authentication (`sa` + `.env` password) |
| Trust server certificate | Yes (local Docker) |

### Agents

Product apps with SQL must use the org script standard ([local-development-scripts.md](local-development-scripts.md)): `.\scripts\dev-reset.ps1` for destructive recreate (ensure Docker SQL → drop/recreate → init → EAC-owned seed/bootstrap → product schema → product `seed/eac` → Dual-Host launch) and `.\scripts\dev-run.ps1` for non-destructive day-to-day launch. EAC-consuming apps satisfy platform drop/recreate/init/bootstrap by invoking EAC `scripts\dev-reset.ps1 -SkipLaunch` as a subprocess from **reset only**, then apply **this** repo's `seed/eac`. Never commit or print `.env` passwords.

## What belongs where

| Location | Owns |
| --- | --- |
| **`standards`** `docs/local-database.md` + `templates/local-sql/` | Org pattern and copy-paste starter |
| **`breezeon-system-admin-eac`** | Local database drop/recreate, EAC + platform schema, GSA bootstrap; with `-PlatformOnly` skips EAC business/reference seed (`scripts/dev-reset.ps1`); reusable product seed entry `scripts/seed-product-owned.ps1` |
| **Each app repo** | `scripts/dev-reset.ps1` + `scripts/dev-run.ps1`, `docker-compose.yml` when applicable, `.env.example`, gitignored `.env`, init/seed scripts, Development connection wiring, README / README_AI local run steps. EAC consumers invoke sibling EAC `scripts/dev-reset.ps1 -SkipLaunch` from **reset**, then apply **this** repo's `seed/eac`; **run** launches the app only |
| **Each EAC-consuming app** `seed/eac/` | Portable EAC configuration for that app (JSON / xlsx); applied by that app's reset (explicit path; no sibling discovery) — [data-portability.md](data-portability.md) |
| **Each owner** `sql/current_model/` + `sql/current_model.sql` | Editable sources + only supported rebuild artifact (ADR-031); `current-state.sql` forbidden |
| **Each app** `sql/seed/` | Required local-only sample data sources (keep in sync with schema); aggregated into `generated/seed.sql` for deploy |
| **Each app** `generated/` | Temporary consolidated SQL (gitignored); regenerated by local init/seed/`dev-reset` |

## Hosted vs local (do not mix)

| | Local sandbox | Hosted (e.g. DEV) |
| --- | --- | --- |
| Engine | SQL Server container | Azure SQL |
| Auth | SQL login (`sa` or local login) | Managed Identity / Entra Default |
| Secrets | `.env` / User Secrets | App Service settings (no SQL password for the app) |
