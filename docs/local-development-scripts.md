<!-- Classification: AA; Scope: platform; Domain: Engineering; Capability: Stack -->
# BreezeOn Local Development Script Standard

Owner: Engineering

**Decision:** Every BreezeOn application (and the Shared UI Gallery host) exposes **two** developer entry points:

```text
.\scripts\dev-reset.ps1   # destructive full environment reset
.\scripts\dev-run.ps1     # non-destructive application-only launch
```

There is **no** `dev-up.ps1` and **no** `dev-down.ps1`. Do not invent one-off `start.ps1` / `run-local.ps1` entry points. Helpers stay internal; humans and agents use only these two named scripts.

**Developer workflow:**

| Situation | Command |
| --- | --- |
| Morning / fresh environment | `.\scripts\dev-reset.ps1` |
| Day-to-day coding | `.\scripts\dev-run.ps1` |

Related: [local-database.md](local-database.md) (SQL Docker pattern), [application-model.md](application-model.md), AI path [`docs/ai/`](ai/README.md).

## Dual-Host Runtime (mandatory)

**AA — not optional.** Every BreezeOn application must support concurrent execution of EAC and the product application using distinct localhost URLs while sharing the same database (`BreezeOnLocal`).

| Required | Forbidden |
| --- | --- |
| EAC running locally on its registered ports | Stopping EAC to run the product |
| Product application running locally on its registered ports | Stopping the product to run EAC |
| Shared `BreezeOnLocal` (`breezeon-sql-local`) | Separate local databases per product |
| Distinct localhost URLs | Manual configuration switching between applications |
| Concurrent operation (both Kestrel hosts up) | Mutual exclusion / “only one app at a time” |

**Day-to-day Dual-Host:** after a successful `dev-reset` (or when the environment already exists), run EAC `.\scripts\dev-run.ps1` and the product `.\scripts\dev-run.ps1`. Both stay up. Product runtime reads EAC catalog facts from **shared SQL** (`P_GET_EAC*`); the Dual-Host mandate still requires both web hosts for the standard local experience (configure in EAC while testing the product).

**`dev-run` stop scope:** stop helpers must target **this application’s** ports and process name only — never EAC ports (`7261`/`5206`), never ENGINE ports (`7281`/`5226`), and never sibling product ports.

**Shared UI asset recovery:** hosts serve `BreezeOn.UI` static assets from the sibling Shared UI tree. A later host build can rebuild those assets and leave an already-running host serving an empty `breezeon-ui.css`, which renders as a blank page. After a Shared UI rebuild, launch scripts relaunch already-running local hosts that started before the new assets. That relaunch is asset recovery, not Dual-Host mutual exclusion. Open each host on its registered **HTTPS** URL. Trust the ASP.NET HTTPS development certificate (`dotnet dev-certs https --trust`); HTTP on an HTTPS port returns an empty reply.

**“EAC already exist”** means: shared DB prepared by EAC reset (schema + seed). Dual-Host additionally requires both HTTPS hosts for the standard experience.

## Triple-Host Runtime (Process Runtime apps — full ENGINE dependency)

**AA for Process Runtime consumers — not optional and not capability-subset optional.**

Applications consuming Process Runtime capabilities **must** implement the **full** ENGINE dependency model. Claiming only CreateProcess, only History, only sequence metadata resolution, or any other ENGINE subset does **not** waive any requirement. GenerateSequence through library `IProcessSequenceService` (`AddBreezeOnProcessEngine`) does **not** waive ENGINE for CreateProcess, standalone History, or `ResolveSequenceMetadata`.

Required pattern:

| Requirement | Notes |
| --- | --- |
| ENGINE Client | Sibling `ProjectReference` to `BreezeOn.ProcessEngine.Client` for CreateProcess, standalone History, and `ResolveSequenceMetadata` (HTTP; not in-proc SQL for those capabilities) |
| Process Engine library (Request Numbers) | Sibling `ProjectReference` to `BreezeOn.ProcessEngine` and `AddBreezeOnProcessEngine` (`IProcessSequenceService`, `IRequestNumberFormatter`). Does not replace the Client or the ENGINE host |
| `ProcessEngine:BaseUrl` | Points at ENGINE (`https://localhost:7281` locally) |
| Triple-Host baseline | **EAC + ENGINE + consumer** concurrently |
| ENGINE health validation | Consumer `dev-run` / `dev-reset` assert `GET …/health` (fail-fast) |
| ENGINE startup dependency checks | Consumer `dev-reset` starts ENGINE sibling when unhealthy (parity with EAC sibling start) |

| Host | Role |
| --- | --- |
| EAC | Catalog / App Context; deploys Global SQL pack |
| ENGINE (`BreezeOn.Engine`) | Process Runtime HTTP: CreateProcess (includes initiation history), standalone History, `ResolveSequenceMetadata`. GenerateSequence is **not** an ENGINE HTTP capability. Mandatory like EAC for Process Runtime apps |
| Consumer (e.g. INV) | Business UI/persistence; `ProcessEngine:BaseUrl` → ENGINE; calls library `IProcessSequenceService` for GenerateSequence (when / whether / triggers only) |

Startup order: EAC (DB ready) → ENGINE (`/health`) → consumer. Product `dev-run` must not stop EAC or ENGINE.

Apps with **no** Process Runtime consumption remain Dual-Host (EAC + product).

## Localhost port registry (permanent)

Port ownership is **permanent** unless explicitly retired through STANDARDS review. Claim ports in this table in the **same change set** as application creation / adoption, `launchSettings.json`, README, README_AI, onboarding docs, and Entra redirect URI documentation.

| Owner | HTTPS | HTTP | Notes |
| --- | --- | --- | --- |
| EAC (`breezeon-system-admin-eac`) | `7261` | `5206` | Locked |
| ENGINE (`breezeon-system-process-engine` / `BreezeOn.Engine`) | `7281` | `5226` | Locked — mandatory Triple-Host platform dependency; BreezeOn-LOCAL redirects `https://localhost:7281/signin-oidc` · `signout-callback-oidc`; UI requires Global System Administrator |
| INV (`breezeon-corp-fin-inv`) | `7271` | `5216` | Locked |
| QCR (`breezeon-busops-const-qcr`) | `7272` | `5217` | Locked |
| Future product | next free `727x` / `521x` | | Claim here before first PR |

Validation: ports in `Properties/launchSettings.json` must match this registry; collisions fail adoption / Platform bootstrap completion. Prefer automated checks ([§ Validation](#validation-and-enforcement)).

## Required layout

```text
scripts/
├─ dev-reset.ps1
└─ dev-run.ps1
```

Optional helpers (e.g. `dev-common.ps1`, `local-db-init.ps1`, `local-db-seed.ps1`) may exist under `scripts/`. They are never the documented human/agent entry points.

A short `scripts/README.md` may point at the product README § Local Development.

## Purpose

Provide a clear two-command local developer experience:

1. Clone the repository  
2. Configure a local gitignored `.env` (from `.env.example`) and User Secrets for **BreezeOn-LOCAL**  
3. Run `.\scripts\dev-reset.ps1` once for a fresh environment (validates first-time startup)  
4. Use `.\scripts\dev-run.ps1` for day-to-day relaunch  

## Responsibilities — `dev-reset.ps1`

`dev-reset.ps1` performs all environment preparation the application needs, including where applicable:

1. Stop existing application processes for this repo  
2. Ensure required Docker containers are up (prefer leaving a healthy SQL container running; do not stop/start unnecessarily)  
3. Load `.env` configuration  
4. Validate required environment variables (fail fast with clear errors)  
5. Verify dependencies are available (e.g. .NET SDK, Docker)  
6. Recreate the local development database (SQL apps)  
7. Build consolidated schema/seed SQL from ordered sources into `generated/`, apply each with one sqlcmd (committed SQL export is a separate maintenance script when used)  
8. Run any local bootstrap required by the product (e.g. targeted directory upsert)  
9. Launch the application (`dotnet run` / host start; prefer app-startup migrate over a separate `dotnet ef database update` when the host already migrates) — validates first-time startup  
10. Display a success / failure summary (URLs, what was reset) and point day-to-day relaunch at `dev-run.ps1`  

Steps that do not apply to a host (e.g. no SQL for Shared UI Gallery) are skipped with clear script output.

`dev-reset` is **destructive** for local data when the app owns a local database. Product READMEs must state that clearly.

## Responsibilities — `dev-run.ps1`

`dev-run.ps1` is the **non-destructive**, application-only launch path. It must:

1. Print a clear banner that this is a non-destructive application-only launch  
2. Verify dependencies available for launch (e.g. .NET SDK)  
3. Verify required User Secrets exist (read-only), matching the keys the host validates on startup where appropriate  
4. Verify a local SQL connection is configured when the host uses local SQL (read-only; do not rewrite secrets from `.env`)  
5. Assume the local database already exists for EAC-consuming / SQL apps (prepared by EAC reset); Dual-Host day-to-day also expects the EAC host to be started via EAC `dev-run` (or left running from reset)  
6. Stop existing processes for **this** application if necessary (this app’s ports/process only — Dual-Host)  
7. Launch **only** the application being developed (standard local launch: `dotnet run` / host start) — does not stop EAC  
8. Display a short summary (this app’s URLs + reminder of Dual-Host: EAC URL from the port registry; shared `BreezeOnLocal`)  

`dev-run.ps1` must **never**:

- Recreate databases  
- Invoke EAC `scripts/dev-reset.ps1`  
- Reset Docker / docker compose down-up as a reset  
- Re-apply EAC or product seed configuration  
- Perform other destructive environment operations  
- Stop EAC or sibling product hosts  

If prerequisites are missing, fail fast with a clear error that points the developer to `.\scripts\dev-reset.ps1` for a fresh environment.

## Consumer apps and EAC reset

Applications that consume EAC (registry, Application Configuration, Security Groups, Data Entities) share the local SQL container and `BreezeOnLocal` database with **`breezeon-system-admin-eac`** ([local-database.md](local-database.md) § Shared local SQL instance and EAC dependency). Onboarding remains **application-centric**: the product repo’s `dev-reset.ps1` is the single morning entry point. For these apps:

1. `dev-reset.ps1` locates the **sibling** EAC checkout (same parent folder as the app repo; folder name `breezeon-system-admin-eac`) and fails fast with a clear error when it is missing (minimize mental model to “clone EAC next to the app”).
2. `dev-reset.ps1` invokes EAC `scripts\dev-reset.ps1` as a **subprocess** with **`-SkipLaunch -PlatformOnly`** so platform install is non-blocking and EAC does **not** insert business/reference seed. EAC owns: database drop/recreate, EAC and platform schema (allowlisted `current_model` consolidation with local fail-fast + required-object smoke), discovery/apply of sibling **Process Engine** Process and History SQL pack (`Global.Process` / `ProcessHistory` + SPs — PE **owns**; EAC **deploys**; no sequence counter), Identity/Security residual, and GSA bootstrap ([database.md](database.md) § EAC Framework Synchronization · [ADR-026](../decisions/ADR-026-process-engine-and-metadata-framework.md) · [ADR-028](../decisions/ADR-028-process-runtime-ownership-process-engine.md)). Log line: platform install only — product will install `seed/eac`.
3. After EAC subprocess finishes, the consumer applies its own business schema (`sql/current_model/`) when it owns any, then installs **this** repo's complete `seed/eac/` via EAC `scripts/seed-product-owned.ps1 -ProductSeedEacDirectory <explicit path>` (required non-empty `Applications.json`, `BusinessEntityTypes.json`, `BusinessEntities.json`; fail-fast; no EAC fallback — [data-portability.md](data-portability.md) § Per-application `seed/eac`), then **launches EAC and the product** (Dual-Host end state). **Process Runtime apps** additionally start/assert **ENGINE** (`7281` `/health`) before the product — Triple-Host end state (full ENGINE dependency model). After pulling EAC framework DDL or PE Process Runtime SQL changes, use **`dev-reset`** — `dev-run` does not redeploy System / PE Global objects.
4. The consumer script **must not** reimplement EAC database drop, EAC/platform schema apply, or GSA bootstrap, and must not keep a private copy of EAC SQL configuration or current-state seeds in `sql/seed/`. It **must** execute its own `seed/eac` with an explicit path (no sibling seed scan; no `*.merged.json`; no reliance on EAC Business Entity Types/Entities/Applications).
5. `dev-run.ps1` must **not** invoke EAC reset, recreate databases, or re-apply seed. It launches only the consumer application (EAC stays up if already running; start EAC with EAC `dev-run` when needed for Dual-Host). **Process Runtime apps** must **assert ENGINE health** before launch (fail-fast; do not silently proceed).
6. Product `docker-compose.yml` is **not** the day-to-day path for `breezeon-sql-local` — EAC owns the SQL container.

## Secrets

- Script-oriented configuration comes from a local **gitignored** `.env` at **that** repo root (never cross-repo `.env` discovery).  
- Required keys (documented in `.env.example`): `MSSQL_SA_PASSWORD` (replace the example placeholder; same value in every local repo and on the existing `breezeon-sql-local` volume); `AUTHENTICATION__AUTHORITY` / `CLIENTID` / `CLIENTSECRET` (BreezeOn-LOCAL); EAC also may set `IDENTITY__SEEDTENANTIDS`. Scripts fail immediately when the SA password is still the placeholder or SQL rejects `sa` login.  
- `dev-reset.ps1` / `dev-run.ps1` sync `AUTHENTICATION__*` (and `LocalSql:SaPassword` from `MSSQL_SA_PASSWORD` on reset) into .NET **User Secrets** for that repo’s host project — runtime still binds User Secrets ([local-development-standard.md](../architecture/identity-and-authentication/local-development-standard.md)).  
- Ship `.env.example` documenting required variables (never real secrets).  
- No passwords hardcoded in scripts or docs.  
- No secrets committed.  
- Missing required variables must produce clear errors.  

Apps with no script secrets today still keep `.env` / `.env.example` so the script model is uniform (example may state “no required variables”).

## Application vs Shared UI

| Concern | Application with SQL (e.g. EAC) | Shared UI Gallery |
| --- | --- | --- |
| Docker SQL | Required for `dev-reset` | Not used |
| Required `.env` vars | At least `MSSQL_SA_PASSWORD` | None required today |
| Schema / seed | `sql/current_model/` + `sql/seed/` sources → `generated/*.sql` single sqlcmd (EAC consumers: EAC reset runs first via subprocess on `dev-reset` only) | N/A |
| EF migrations | Apply on recreate as configured | N/A |
| Launch target | Product web project | `BreezeOn.UI.Gallery` |
| `dev-run.ps1` | App-only launch; assume SQL/EAC already up | Gallery-only launch |

Same **script names and UX**; inapplicable steps are no-ops or clearly skipped.

## README requirements

Each product `README.md` (and thin `README_AI.md`) must include a **Local Development** section covering:

- Prerequisites (.NET SDK, Docker Desktop when required, local `.env`; sibling EAC checkout for consumers)  
- Morning / fresh: `.\scripts\dev-reset.ps1` (what it does; destructive when applicable; Dual-Host end state)  
- Day-to-day Dual-Host: EAC `.\scripts\dev-run.ps1` + product `.\scripts\dev-run.ps1` (both stay up)  
- Required `.env` variables and User Secrets  
- Expected outcome: **this app’s HTTPS/HTTP URLs** (from the [port registry](#localhost-port-registry-permanent)), **EAC** `https://localhost:7261`, shared DB `BreezeOnLocal`  
- BreezeOn-LOCAL redirect URIs for this app’s HTTPS port  
- Common troubleshooting  

Do **not** document invent-your-own startup scripts (`dev-up` / `dev-down` / one-off `start.ps1`). Document only the two standard entry points. Do **not** teach stop-EAC-to-run-product, mutual exclusion, or a second local database.

## Validation and enforcement

Every new application **must** before Platform bootstrap completion:

1. Claim unique ports in the [port registry](#localhost-port-registry-permanent).  
2. Document Dual-Host execution (README + README_AI).  
3. Document shared-database execution (`BreezeOnLocal`).  
4. Pass onboarding validation using **only** the documented `dev-reset` / `dev-run` process.  
5. Demonstrate successful concurrent execution with EAC.  

**Process Runtime apps additionally must:**

6. Claim / respect ENGINE ports `7281`/`5226` and sibling `breezeon-system-process-engine` checkout.  
7. Adopt the **full** ENGINE dependency model (Client + `ProcessEngine:BaseUrl` + Triple-Host + health validation + startup checks, and `AddBreezeOnProcessEngine` when Request Numbers are in scope) — no subset bypass. Library sequence execution does not waive ENGINE for Create, History, or metadata.  
8. Demonstrate consumer `dev-run` fail-fast when ENGINE `/health` is down, and Triple-Host reset path (EAC → ENGINE healthy → consumer).  

**Automated enforcement (prefer over docs-only):** STANDARDS ships [`scripts/assert-localhost-ports.ps1`](../scripts/assert-localhost-ports.ps1) — fails when a product `launchSettings.json` HTTPS/HTTP pair is missing from the registry, collides with another owner, or mismatches the registered ports. Run it in the same change set as port claims; product CI may invoke it against the product repo path.

## Maintenance standard

**Whenever local development requirements change, `dev-reset.ps1` and `dev-run.ps1` must be updated in the same change set** (reset for environment preparation; run for launch prerequisites and launch path).

Examples:

- New Docker dependency  
- New database  
- New migration workflow  
- New environment variables / User Secrets  
- New local prerequisite  

`dev-reset.ps1` remains the authoritative **destructive** recreate process. `dev-run.ps1` remains the authoritative **non-destructive** day-to-day launch.

## AI agent standard

When creating or modifying a BreezeOn application:

1. Ship both `dev-reset.ps1` and `dev-run.ps1` (required layout).  
2. Do not invent a custom developer startup workflow (`dev-up` / `dev-down` / one-off start scripts).  
3. Keep README / `README_AI.md` instructions aligned with both scripts.  
4. Keep both scripts updated as development requirements evolve.  
5. For autonomous local verification: prefer `.\scripts\dev-run.ps1` when the environment already exists; use `.\scripts\dev-reset.ps1` only when a destructive recreate is intended.  

Product `README_AI.md` must tell agents which script to use for routine vs fresh-environment verification.

## Recommendations for future applications

1. Copy an existing host’s `scripts/dev-reset.ps1` + `scripts/dev-run.ps1` + `dev-common.ps1` pattern; strip or add SQL/Docker steps as needed.  
2. Add `.env.example` on day one, even if empty of required secrets.  
3. Wire Local Development in `README.md` and Autonomous local test in `README_AI.md` before the first PR that expects humans/agents to run the app.  
4. Do not reintroduce `dev-up` / `dev-down` or one-off “start.ps1” / “run-local.ps1” entry points — use the two required names only.  
5. Keep lower-level helpers internal; never promote them as the human/agent entry point.

## Current reality

Implemented for:

- [`breezeon-corp-fin-inv`](https://github.com/Breeze-On/breezeon-corp-fin-inv) — `scripts/dev-reset.ps1` + `scripts/dev-run.ps1` (Process Runtime consumer; **Triple-Host** ports `7271`/`5216` + ENGINE `7281`; full ENGINE dependency model)  
- [`breezeon-system-process-engine`](https://github.com/Breeze-On/breezeon-system-process-engine) — ENGINE host `BreezeOn.Engine` (`7281`/`5226`); `dev-run` / `dev-reset` wait on `/health`  
- [`breezeon-busops-const-qcr`](https://github.com/Breeze-On/breezeon-busops-const-qcr) — Triple-Host Process Runtime **consumer** ports `7272`/`5217` (INV remains the sole Process Runtime reference)  
- [`breezeon-system-admin-eac`](https://github.com/Breeze-On/breezeon-system-admin-eac) — `scripts/dev-reset.ps1` (+ `-SkipLaunch`) + `scripts/dev-run.ps1` (platform reset owner; ports `7261`/`5206`; deploys PE SQL pack; does **not** require ENGINE process)  
- [`breezeon-system-shared-ui`](https://github.com/Breeze-On/breezeon-system-shared-ui) — `scripts/dev-reset.ps1` + `scripts/dev-run.ps1` (Gallery; no SQL)  

Future BreezeOn applications must ship **both** scripts, claim ports in the registry, meet Dual-Host Runtime, and — when consuming Process Runtime — the **full** ENGINE dependency model ([application-development-process.md](ai/application-development-process.md) New App Development checklist).
