<!-- Classification: AA; Scope: platform; Domain: Engineering; Capability: ApplicationModel -->
# Application model

Owner: Engineering

Defines what constitutes a **standard Breeze On application** based on patterns already implemented in the ecosystem (primarily EAC). Shared libraries (e.g. `BreezeOn.UI`) follow related documentation and boundary rules but are not full applications.

**Host classification (agents):** prefer [glossary.md](glossary.md) terms — **Product Application**, **Default-IA Product Application**, **Platform Admin Application** (EAC, ENGINE), **SHARED-UI Gallery Host**, **Shared Library**. Do not use ambiguous “normal application.”

**Standards apply by default:** every hosted BreezeOn application (including platform applications such as EAC and ENGINE) complies with platform standards unless an **intentional, documented, justified, approved** exception exists. Platform-application status is not an automatic exemption. Absence of a documented exception means the standard applies.

### Product application vs customer-environment onboarding

| Concern | Meaning | SSOT |
| --- | --- | --- |
| **Product application onboarding** | Creating the next product application (**App #N**) | [`application-bootstrap-checklist.md`](application-bootstrap-checklist.md) · [`application-development-process.md`](ai/application-development-process.md) · [`application-definition.schema.json`](ai/application-definition.schema.json) · [`BREEZEON-AI-APPLICATION-ADOPTION.md`](ai/BREEZEON-AI-APPLICATION-ADOPTION.md) |
| **Customer-environment onboarding** | Provisioning / activating a customer DEV/UAT/PRD environment | [`runbooks/customer-onboarding-master-flow.md`](../runbooks/customer-onboarding-master-flow.md) |

The Customer Onboarding Master Flow does **not** create new BreezeOn application repositories.

## What exists today

| Kind | Example repository | Notes |
| --- | --- | --- |
| Platform Admin Application (product) | [`breezeon-system-admin-eac`](https://github.com/Breeze-On/breezeon-system-admin-eac) | EAC — Blazor Web App, SQL ownership, DEV hosting, `scripts/dev-*.ps1`; Product Host + UI Smoke Layer 1 (catalog-driven) |
| Platform Admin Application (product) | [`breezeon-system-process-engine`](https://github.com/Breeze-On/breezeon-system-process-engine) host `BreezeOn.Engine` | ENGINE — Process Runtime HTTP + admin UI; Product Host + UI Smoke Layer 1; **not** Default-IA; non-AE (documented). Also ships internal library + Client SDK in the same repo |
| Product Application | QCR / INV (and future App #N) | Default-IA product hosts when they include process IA; product UI Smoke Layer 1 mandatory when the app ships UI |
| Shared library + Gallery Host | [`breezeon-system-shared-ui`](https://github.com/Breeze-On/breezeon-system-shared-ui) | RCL (`BreezeOn.UI`) is a Shared Library; `BreezeOn.UI.Gallery` is the **SHARED-UI Gallery Host** (no business DB; Layer 1 unauthenticated route list — not a product application) |
| Shared library | [`breezeon-system-runtime`](https://github.com/Breeze-On/breezeon-system-runtime) | `BreezeOn.Runtime` — approved reusable backend runtime. Topic 1 is foundation only; GitHub default-branch publication pending. Current auth/backend services remain SHARED-UI until later migration |
| Shared library (inside PE repo) | `BreezeOn.ProcessEngine` / `BreezeOn.ProcessEngine.Client` | Request Number apps `ProjectReference` both: Client for ENGINE HTTP; library via `AddBreezeOnProcessEngine` for `IProcessSequenceService`. Client has no UI host obligation; ENGINE host above **does** |
| Org standards | [`standards`](https://github.com/Breeze-On/standards) | Not an application |

## Dedicated repository ownership

- One **GitHub repository** per application or shared concern ([ADR-001](../decisions/ADR-001-multi-repository-model.md)).
- Application code uses the `BreezeOn.*` namespace and `src/<Project>` layout (e.g. `src/BreezeOn.Eac`).
- The **repository name** is the application technical identifier; EAC registry `UniqueCode` is `repositoryName.ToUpperInvariant()` ([application-definition.schema.json](ai/application-definition.schema.json)); short `Code` and `ApplicationGUID` conventions: [naming.md](naming.md), [database.md](database.md).
- Do not add unrelated products or business domains into an existing application repository.

## Platform consumption requirements

**`BreezeOn.UI` (`breezeon-system-shared-ui`) is mandatory** for every BreezeOn application. Adoption is **not** optional. This includes the shell, `Bo*` components, login/logout navigation, and the page catalog / page-security model. Platform authentication and authorization are mandatory shared capabilities: **current** implementation is SHARED-UI; **approved target** is `BreezeOn.Runtime` ([ADR-036](../decisions/ADR-036-shared-runtime-repository-ownership.md)). Topic 1 does not migrate those services.

### Must consume

Verified at process **Platform bootstrap completion** before business feature development begins ([application-development-process.md](ai/application-development-process.md) Step 5).

| Capability | Requirement | SSOT |
| --- | --- | --- |
| **Product Host Contract** | Full host wiring once per app: UI + auth + AuthZ + page catalog + Data Protection + Error Message options + localization/resources — [page-development.md § Product Host Contract](ui/page-development.md#product-host-contract-required) (Gallery = chrome/assets; EAC = complete product host) | [ui/page-development.md](ui/page-development.md), [ui/overview.md](ui/overview.md) |
| **`BoAppShell` + `Bo*` UI** | Product pages use the public Shared UI API only — no Fluent UI types in product pages | [public-component-api.md](https://github.com/Breeze-On/breezeon-system-shared-ui/blob/main/docs/public-component-api.md) (`breezeon-system-shared-ui`; GitHub legacy: `breezeon-system-shared-ui`), [ADR-004](../decisions/ADR-004-breezeon-ui-abstraction-layer.md) |
| **Authentication framework** | Entra OIDC + cookie auth via the shared framework (**current:** SHARED-UI; **approved target:** `BreezeOn.Runtime`); shared App Registration per customer-environment | [Identity & Authentication](../architecture/identity-and-authentication/README.md), [ADR-009](../decisions/ADR-009-entra-oidc-cookie-authentication.md), [ADR-036](../decisions/ADR-036-shared-runtime-repository-ownership.md) |
| **Authorization framework** | `IBoAuthorizationService`, Security Groups, convention-based mutation guards (**current:** SHARED-UI; **approved target:** `BreezeOn.Runtime`) | [Authorization](../architecture/authorization/README.md), [ADR-014](../decisions/ADR-014-platform-authorization.md), [shared-runtime matrix](../architecture/shared-runtime/ownership-matrix.md) |
| **Page catalog / page security** | Register every authenticated route; fail closed on miss; Code-based `RequiredGroupCodes` | [page-security-standard.md](../architecture/authorization/page-security-standard.md) |
| **Platform Identity + Security schemas** | Apply EAC-owned definitions into the **one shared customer database** per customer-environment. **Identity remains shared. Security remains shared.** Applications must **not** create independent Identity catalogs or fork Security schemas. New customer-environment → [Master Flow](../runbooks/customer-onboarding-master-flow.md); new product app in an existing environment → consume the existing customer DB | [database.md](database.md), [ADR-010](../decisions/ADR-010-platform-identity-schema.md), [ADR-031](../decisions/ADR-031-schema-ownership-and-current-model-ssot.md) |
| **Shared catalog registration** | Every BreezeOn application is **expected to be registered** in the EAC-owned `System` application registry (`UniqueCode` = `repositoryName.ToUpperInvariant()`). **Registration / discovery / deploy-order mechanics are Future Validation** for subsequent apps | [database.md](database.md) § Shared System schema, [naming.md](naming.md), [application-definition.schema.json](ai/application-definition.schema.json) |
| **Application Context Bootstrap** | **Default-IA / AE-consuming product apps:** SHARED-UI `AddBreezeOnApplicationAccess(UniqueCode)` + AE helpers; AttributeCode page policy; do not fork EAC bootstrap SPs or bypass `IBoAuthorizationService`. **Non-AE Platform Admin hosts (EAC, ENGINE):** Code/GSA router-time AuthZ only — AE bootstrap does **not** apply; document if ever changed | [architecture/app-context/](../architecture/app-context/README.md), [ADR-022](../decisions/ADR-022-consumer-application-context-bootstrap.md) |
| **Session & Cache Architecture** | Respect approved ownership scopes; state ownership first; Topic 9 product EAC query-driven rule; URL/tab/F5/logout vs preferences; no new scopes/storage/time-only caches without approval | [session-and-cache/](../architecture/session-and-cache/README.md), [ADR-033](../decisions/ADR-033-session-and-cache-architecture.md) |
| **Process Engine** (when the app creates processes / Request Numbers) | Sibling `ProjectReference` to **both** `BreezeOn.ProcessEngine.Client` (CreateProcess / standalone History / `ResolveSequenceMetadata` HTTP; `ProcessEngine:BaseUrl`; Triple-Host) **and** `BreezeOn.ProcessEngine` (`AddBreezeOnProcessEngine` for `IProcessSequenceService` + `IRequestNumberFormatter`). Required Sequence\* columns; Request Number UI. Call library `IProcessSequenceService` — consumer owns **when**, **whether**, and **triggers** only. `CreateProcess` writes initiation history (`UserGuid`, `StepCode`, `OptionCode`, `Comments`) — do not also `RecordProcessHistory` on that path | [ADR-026](../decisions/ADR-026-process-engine-and-metadata-framework.md), [process-engine](../architecture/process-engine/README.md), [ADR-027](../decisions/ADR-027-request-number-and-sequence-allocation.md), [generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md), [ownership-matrix.md](../architecture/process-runtime/ownership-matrix.md) |

### Must not own

| Concern | Rule |
| --- | --- |
| Design-system implementation | Do not fork Fluent wrappers or parallel design tokens outside SHARED-UI |
| Independent OIDC / AspNet Identity | Do not redesign auth; do not revive `AspNet*` user stores |
| Parallel AuthZ evaluators for page/Code checks | Do not invent product-local replacements for `IBoAuthorizationService` page evaluation |
| Duplicate Identity / Security / application-catalog tables | One customer DB per customer-environment; no forked `Identity` / `Security` / application registry |
| GenerateSequence algorithm, formatter, or metadata resolution | Do not reimplement GenerateSequence, `IRequestNumberFormatter`, or `ResolveSequenceMetadata`. Do not fork `IProcessSequenceService`. When Request Numbers are in scope, consume Client **and** library. Consumer owns when, whether, and triggers only — [generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md) · [ownership-matrix.md](../architecture/process-runtime/ownership-matrix.md) |
| Org-wide deploy procedures / architecture | Product repos hold metadata only; current procedure: [hosted-deployment.md](hosted-deployment.md); architecture: [`breezeon-system-infrastructure`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/README_AI.md) |

### Application-owned responsibilities

| Concern | Owns |
| --- | --- |
| Product UI pages and page catalog entries | Application repo |
| Business schema (`docs/db-model.md`, `sql/current_model/`, `sql/seed/`) when the app owns data | Application repo |
| Host wiring (DI, `AUTHENTICATION__*` / connection config). **Current:** MI SqlClient registration is duplicated on each data-owning host. **Approved target:** shared registration in `BreezeOn.Runtime` (Topic 4) | Application repo today; runtime after Topic 4 |
| Local `scripts/dev-reset.ps1` + `scripts/dev-run.ps1` and product-specific sandbox | Application repo |
| Product deploy workflow + App Service metadata | Application repo |
| Object-admin / domain AuthZ beyond platform Codes (e.g. GroupGUID data checks) | Application / domain (EAC pattern) |

## Cross-repo consumption of SHARED-UI (interim contract)

**Current reality (interim):** product apps consume `BreezeOn.UI` via a **sibling repository checkout** and a **`ProjectReference`** to `breezeon-system-shared-ui` sources (local/GitHub folder still `breezeon-system-shared-ui` until rename). After later migration, authenticated hosts also `ProjectReference` `breezeon-system-runtime`. CI typically checks out SHARED-UI at the **unpinned default branch HEAD**. There is **no** NuGet package versioning, pin policy, or compatibility contract yet.

This is the accepted interim multi-repo contract ([ADR-001](../decisions/ADR-001-multi-repository-model.md)). **Future Validation (triggered by application #2):** NuGet (or pinned ref), compatibility policy, and release versioning — do not invent those decisions now.

## Required documentation files

| File | Role |
| --- | --- |
| `README.md` | Humans — purpose, run/deploy as implemented, links to `standards` and org profile |
| `README_AI.md` | Agents — thin repo-specific context; references `standards`; update duties |
| `AGENTS.md` | Short pointer to `standards` and critical repo facts |

Product READMEs stay **thin**: link to `standards` for org-wide rules; do not duplicate vision (org profile) or full standards.

## STANDARDS references

Every application repository must:

1. Follow [`Breeze-On/standards`](https://github.com/Breeze-On/standards) (GitHub legacy: `STANDARDS`; start at [`README_AI.md`](../README_AI.md)).
2. Keep product docs synchronized with implementation (**Current Reality Only**).
3. Update `standards` `architecture/` (and ADRs when required) when org-visible reality changes.

## Documentation requirements

- Document **implemented** behavior only ([documentation.md](documentation.md)).
- Same change set: code + affected product docs + STANDARDS/ADRs as applicable.
- Apps that own business schema: maintain `docs/db-model.md`, `sql/current_model/`, and `sql/seed/` together ([database.md](database.md)).

## Local development expectations

**Script standard (all runnable hosts):** every application and the Shared UI gallery must expose [`scripts/dev-reset.ps1`](local-development-scripts.md) (destructive fresh environment) and [`scripts/dev-run.ps1`](local-development-scripts.md) (non-destructive day-to-day launch). No `dev-up` / `dev-down` or invent-your-own start scripts.

**Dual-Host Runtime (mandatory AA):** every product must support concurrent EAC + product on distinct localhost URLs against shared `BreezeOnLocal` — claim permanent ports in the [localhost port registry](local-development-scripts.md#localhost-port-registry-permanent); document Dual-Host in README/README_AI; no stop-EAC-to-run-product, no separate local DBs ([local-development-scripts.md](local-development-scripts.md) § Dual-Host Runtime).

**Secrets split (local):**

| Kind | Authoring | Runtime |
| --- | --- | --- |
| `MSSQL_SA_PASSWORD` | This repo’s gitignored **`.env`** | Sync to `LocalSql:SaPassword` User Secrets on `dev-reset` |
| `AUTHENTICATION__AUTHORITY` / `CLIENTID` / `CLIENTSECRET` | This repo’s gitignored **`.env`** (same BreezeOn-LOCAL values as EAC) | Sync to User Secrets on `dev-reset` / `dev-run` — ASP.NET binds User Secrets |
| `IDENTITY__SEEDTENANTIDS` | **EAC `.env` only** | EAC seed / LocalDirectoryBootstrap |

Each application reads **its own** `.env`. EAC does not discover product `.env` files; products do not inherit AUTH from EAC User Secrets. Template: [`templates/local-sql/.env.example`](../templates/local-sql/.env.example). Detail: [local-development-standard.md](../architecture/identity-and-authentication/local-development-standard.md) · [local-development-scripts.md](local-development-scripts.md).

For applications with a database (EAC pattern):

- Default local engine: shared SQL Server Docker sandbox `BreezeOnLocal` ([local-database.md](local-database.md)) — EAC owns the container.
- Repo typically includes `.env.example`, init/seed scripts, and README Dual-Host steps; product `docker-compose.yml` is not day-to-day for SQL.
- Do not default Development to Azure SQL.
- Agents prefer `.\scripts\dev-run.ps1` for routine local verification; use `.\scripts\dev-reset.ps1` only when a destructive recreate is intended.

For the Shared UI gallery: same script names; no database — scripts build and launch `BreezeOn.UI.Gallery`.

## Deployment expectations

Org deploy **procedure** (secrets names in use, workflow conventions, App Service stack baseline): **[hosted-deployment.md](hosted-deployment.md)**. Org deploy / provision / infrastructure-identity **architecture**: [`breezeon-system-infrastructure` README_AI](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/README_AI.md).

Product repositories must **not** become the source of truth for deployment procedures or Azure architecture. They document only product-specific metadata (App Service name, resource group, URL, workflow path, sibling-checkout notes) and link to those SSOTs.

As implemented today:

- Hosted **DEV** on Azure App Service (Linux, .NET 10) for EAC and the Shared UI Gallery; EAC also uses Azure SQL with Managed Identity.
- Manual `workflow_dispatch` via `.github/workflows/deploy-dev.yml` and GitHub Environment **`DEV`**.
- Environment naming and meaning: [environments.md](environments.md).
- **Data-owning apps (required):** with `SQLAzureConnection` + Managed Identity, the app **MUST** reference **`Microsoft.Data.SqlClient.Extensions.Azure`** and register `ActiveDirectoryAuthenticationProvider` before any SQL open (SqlClient 7+). See [hosted-deployment.md](hosted-deployment.md) § Hosted database connection step 5 and [architecture/security.md](../architecture/security.md).

`BreezeOn.UI` is consumed as a library per the interim sibling-checkout contract above; the Gallery Host may be deployed separately for operator/demo hosting. Hosted Gallery URL checks are **operator smoke**, not UI Smoke Layer 1 — [testing.md](testing.md) § UI Smoke Layer 1 · [hosted-deployment.md](hosted-deployment.md).

## Database ownership expectations

Applications that own business tables:

| Path | Role |
| --- | --- |
| `sql/current_model/` | Executable schema SSOT (T-SQL) — bootstrap / full reset only on populated DBs use migrations ([database.md](database.md)) |
| `docs/db-model.md` | Human-readable business model |
| `sql/seed/` | Local-only sample data (required; not default-applied to hosted Azure SQL) |

Platform **`Identity.*`** / **`Security.*`** tables are **not** ASP.NET Core Identity. Definitions are owned by `breezeon-system-shared-ui`; physical tables live in the **one customer database per customer-environment**, shared by all product applications in that environment (not a separate Identity catalog per app). Intended layout:

```text
Customer
└─ One customer database
    ├─ Identity schema
    ├─ Security schema
    ├─ System schema
    ├─ EAC data
    └─ Future application data
```

Identity and Security are shared across applications within that customer database. Product `db-model.md` should reference platform Identity/Security as applied from SHARED-UI. Do not revive `AspNet*` user stores. SSOT: [Identity & Authentication](../architecture/identity-and-authentication/README.md), [Authorization](../architecture/authorization/README.md), [ADR-010](../decisions/ADR-010-platform-identity-schema.md).

Shared **System** schema ownership (EAC catalog) and application identity columns: [database.md](database.md). Every app is expected to be **registered** in that catalog; mechanics remain Future Validation (see Platform consumption). Repository-as-technical-id: [naming.md](naming.md).

## Documentation update responsibilities

When behavior, setup, schema, or architecture changes:

1. Update implementation.
2. Update product `README` / `README_AI` / `AGENTS` as needed.
3. Update `db-model` / `current_model` / `seed` together when schema changes.
4. Update `standards` (`docs/`, `architecture/`, `decisions/`) when the change is org-wide or architectural.
5. Treat documentation (including ADRs) as part of **Definition of Done**.

## Repository boundaries

| Repository | Owns |
| --- | --- |
| Application repo (e.g. EAC) | That app’s UI, host wiring, business schema, local sandbox, deploy for that app |
| `breezeon-system-shared-ui` | `BreezeOn.UI` — **UI framework** + **authentication framework** + **authorization framework** + **Identity schema definitions** + **Security schema definitions**; gallery test host; no hosted business database |
| `breezeon-system-process-engine` | ENGINE host `BreezeOn.Engine` (platform admin app); internal `BreezeOn.ProcessEngine`; consumer `BreezeOn.ProcessEngine.Client`; Process Runtime SQL definitions |
| `standards` | How we work, what exists org-wide, ADRs |
| `.github` profile | Vision / mission / ecosystem messaging only |

Current topology: [architecture/landscape.md](../architecture/landscape.md). UI standards: [docs/ui/overview.md](ui/overview.md).
