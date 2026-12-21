<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: Hosting -->
# Hosted deployment

Owner: Engineering

**Ownership pointer:** Azure deployment / provisioning / infrastructure-identity **architecture** SSOT is [`breezeon-system-infrastructure`](https://github.com/Breeze-On/breezeon-system-infrastructure) ([README_AI.md](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/README_AI.md)). This document is the **current-reality hosted deploy procedure**—not the living Azure architecture SSOT. Provisioned Customer Environment App Services disable basic publishing credentials. Hosted application deployment to those CE hosts remains pending.

Canonical Breeze On **procedure** for **hosted application deployment as implemented today**. Product repositories must not become the source of truth for deployment procedures; they keep product-specific metadata and link here for procedure and to infrastructure for architecture.

Current Reality Only: provisioned Customer Environment App Services exist, disable basic publishing credentials, and do not yet host deployed application code. The last documented publish-profile procedure remains recorded here and cannot run against those hosts while credentials stay disabled. Target deploy identity (GitHub OIDC / Workload Identity Federation) is architecture owned by `breezeon-system-infrastructure`; this file updates when the **current procedure** changes—see [Governance](#governance).

---

## Purpose

- Give humans and AI agents **one** authoritative place for **current** hosted deploy procedure.
- Separate **org procedure** (this document) from **architecture** (infrastructure repo) and from **product metadata** (App Service name, resource group, workflow path, app-specific checkout notes).
- Keep deploy procedure docs scalable as more Breeze On applications are added.

---

## Scope

**In scope**

- GitHub Environment naming and secrets used for deploy
- Azure App Service configuration required for the current publish-profile path
- Workflow file naming and trigger convention
- **Full hosted deployment flow** — including **mandatory schema evolution** for data-owning apps, then publish, then smoke test
- What product repos may document vs must link here

**Out of scope**

- Local development (`dev-reset.ps1` / `dev-run.ps1`, Docker SQL) — see [local-development-scripts.md](local-development-scripts.md), [local-database.md](local-database.md)
- Application data model and end-user Identity auth / Entra customer onboarding — see [Customer Onboarding Master Flow](../runbooks/customer-onboarding-master-flow.md), [customer-onboarding-authentication.md](../runbooks/customer-onboarding-authentication.md), and product `docs/` (this document is App Service / SQL MI / schema-gate deploy, not Entra cutover)
- UAT / PRD Azure resource inventories (those hosts are not documented as implemented yet) — naming pattern only
- Multi-customer provisioning procedures — Master Flow / Identity architecture; do not invent here
- Infrastructure GitHub OIDC, infrastructure identifier placement, and Customer Environment provisioning — [`breezeon-system-infrastructure`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/README_AI.md). GitHub Environment publish-profile secrets in this document do not govern infrastructure OIDC.
- Deep migration script authorship rules — [database.md](database.md) § Platform schema evolution; this document owns the **deploy-time gate**

**In this document for data-owning apps:** App Service connection string name **`SQLAzureConnection`** and how to set it; **schema evolution before publish**. SQL Managed Identity **grant script** lives under [`templates/azure-sql/`](../templates/azure-sql/); access model: [architecture/security.md](../architecture/security.md).

---

## Hosted Deployment Principles

1. **`breezeon-system-infrastructure` owns living Azure deploy / provision / infrastructure-identity architecture** — including the target GitHub OIDC / WIF model. See that repo’s [`README_AI.md`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/README_AI.md).
2. **This STANDARDS document owns the current hosted deploy procedure** — publish-profile path, secret names used today, workflow naming/triggers in use, App Service stack rules for the implemented baseline.
3. **Product repositories own only product-specific deployment metadata** — physical App Service name, resource group, public URL, which workflow file publishes which project, sibling-checkout needs, and application infrastructure configuration in repo-root `infrastructure.json`. Declared Azure / GitHub infra names **must** pass the shared infra naming validator in CI (`infrastructure-names.manifest.json` + omission detection) — [infra tools/naming](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/tools/naming/README.md). Application `infrastructure.json` **must** pass the shared infra configuration schema. This document does **not** own naming patterns or infrastructure configuration contracts — those live in [`breezeon-system-infrastructure`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/architecture/deployment.md).
4. **Do not duplicate procedures** across product READMEs, README_AI, or AGENTS.
5. **Architecture vs procedure** — target mechanism changes (OIDC/WIF, containers, slots, Front Door as architecture) land in `breezeon-system-infrastructure` first. Update **this** document when the **current procedure** actually changes.
6. **AI discovery** — architecture via infrastructure [`README_AI.md`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/README_AI.md); current procedure via STANDARDS [README_AI.md](../README_AI.md) and this file. Do not invent alternate deploy recipes from product repos.

---

## Environment Standards

Three layers — do **not** conflate ([environments.md](environments.md), [glossary.md](glossary.md)):

| Layer | Role in deploy |
| --- | --- |
| **Environment Label** | Lifecycle stage: **`DEV`**, **`UAT`**, **`PRD`** (seed exclusion, Azure tokens) |
| **Customer-Environment** | Isolation unit `{Customer}-{ENV}` — Azure estate SSOT: [ADR-035](../decisions/ADR-035-customer-environment-architecture.md) · [infra customer-environment](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/architecture/customer-environment.md) |
| **GitHub Environment** | Product-repo deploy binding / secrets: exact names **`DEV`**, **`UAT`**, **`PRD`** |

The first implemented customer-environment is `Customer - Breeze On - DEV`. Provisioned CE infrastructure and pending hosted application deployment are recorded in [environments.md](environments.md) § Current DEV inventory. Do not invent multi-customer Azure inventories here. Legacy names such as `RG-BREEZEON-DEV` and `BreezeOnDV` are not current CE inventory.

Azure **resource** environment tokens are always **`dev`**, **`uat`**, and **`prd`** (never `dv` / `pp` / `pr`). Naming table: [naming.md](naming.md) § Environments. List physical names as they exist in product or architecture docs.

UAT and PRD follow the **same deploy pattern** when those App Services and GitHub Environments exist. Do not invent UAT/PRD hosting inventories here until they are implemented.

---

## GitHub Environment Convention (DEV / UAT / PRD)

| Rule | Detail |
| --- | --- |
| Names | Exact: `DEV`, `UAT`, `PRD` |
| Legacy | Do not create new Environments named `DV`, `PP`, or `PR` |
| Binding | Workflow `environment:` must match the GitHub Environment name (e.g. `environment: DEV`) |
| Secrets | Live on the **Environment**, not (by default) as repository-level substitutes for this convention |

Today’s implemented hosted deploys use Environment **`DEV`**.

---

## Azure Hosted Platform (current implementation: Azure App Service)

Approved platform for hosted Blazor Interactive Server apps and the Shared UI Gallery:

| Setting | Required value / practice |
| --- | --- |
| Platform | **Azure App Service** |
| OS | **Linux** |
| Runtime stack | **.NET 10** — `DOTNETCORE\|10.0` |
| DEV plan SKU | **Basic B1** (or higher Basic) — Always On requires Basic+ |
| Always On | **Enabled** — BreezeOn DEV baseline; Azure App Service setting (not code) |
| Publish path (documented procedure) | **Publish Profile** via `azure/webapps-deploy` |
| SCM / Basic auth | Provisioned Customer Environment App Services **disable** basic publishing credentials. Do not re-enable those credentials. Hosted application deployment to those CE hosts remains pending. |
| Health checks | **Future consideration** — no implementation or detailed standard yet |

Operators must set the App Service stack to **.NET 10** before expecting a successful hosted run. A mismatched stack (older .NET) breaks runtime even if zip deploy succeeds.

Provisioned Customer Environment App Services disable basic publishing credentials. Do not re-enable SCM or FTP basic publishing credentials on those hosts. The documented publish-profile procedure cannot run against those hosts while credentials remain disabled. Hosted application deployment to the provisioned CE hosts remains pending. Centralized application deployment is not implemented.

### DEV hosting baseline (B1)

Minimum operational baseline for healthy single-developer Azure **B1** DEV hosts while the platform remains under active construction:

| Requirement | Practice |
| --- | --- |
| Plan | **Basic B1** (Always On is unavailable on Free) |
| Always On | Enable **immediately after initial App Service creation**, before first deploy / smoke |
| How | Manual Azure Portal or `az` configuration — **not** an application/code setting |

**Rationale for Always On:** prevents idle unloads, reduces cold starts, improves development experience, and improves first-request responsiveness.

Applies to **all new** BreezeOn Azure App Services on the DEV baseline. Product-specific App Service names and resource groups are listed in product READMEs and [architecture/landscape.md](../architecture/landscape.md) — not repeated as procedure here.

---

## GitHub Secret Convention

| Secret name | Where | Value |
| --- | --- | --- |
| **`AZURE_WEBAPP_PUBLISH_PROFILE`** | GitHub Environment (`DEV` today; `UAT` / `PRD` when used) | Full Azure App Service **publish profile** XML |
| **`SHARED_UI_CHECKOUT_TOKEN`** | GitHub Environment (same as above), **when** the workflow checks out private `breezeon-system-shared-ui` | Fine-grained PAT (or GitHub App installation token) with **Contents: Read** on `Breeze-On/breezeon-system-shared-ui`. Pass as `token:` on that `actions/checkout` step. Default `GITHUB_TOKEN` cannot read other private repos (API returns **Not Found**). |

### App Service create / setup checklist (manual, once per App Service)

1. Create the App Service on a **Basic B1** (or higher Basic) plan — Linux, stack **.NET 10** (`DOTNETCORE|10.0`).
2. **Immediately enable Always On** (Configuration / General settings, or equivalent `az` command). Do not defer this to later hardening.
3. Do not enable SCM or FTP basic publishing credentials on provisioned Customer Environment App Services.
4. Do not download a publish profile from those hosts while basic publishing credentials remain disabled.
5. Hosted application deployment to the provisioned CE hosts remains pending.

Do not commit publish profiles to git. Do not document alternate secret names in product repos.

---

## Hosted database connection (data-owning apps)

Repo `appsettings.json` keeps **`ConnectionStrings:SQLAzureConnection`** empty. Local Docker SQL belongs in `appsettings.Development.json` under the **same key**. Hosted overrides come from Azure App Service — never commit Azure SQL connection strings.

| Step | Action |
| --- | --- |
| 1 | Enable **system-assigned Managed Identity** on the App Service (Identity → System assigned → On). |
| 2 | App Service → **Settings → Environment variables → Connection strings** (or `az webapp config connection-string set`). |
| 3 | Add name **`SQLAzureConnection`**, type **SQLAzure**, value: `Server=tcp:<sql-server>.database.windows.net,1433;Initial Catalog=<database>;Authentication=Active Directory Managed Identity;Encrypt=True;TrustServerCertificate=False;` |
| 4 | Grant the App Service MI as a SQL user (name = App Service name) — template [`templates/azure-sql/grant-app-service-mi.sql`](../templates/azure-sql/grant-app-service-mi.sql). |
| 5 | **MUST (SqlClient 7+) — not optional for data-owning apps:** applications that own a business database and use `Authentication=Active Directory Managed Identity` (or other Entra modes) **must** reference **`Microsoft.Data.SqlClient.Extensions.Azure`** at the same major/minor as `Microsoft.Data.SqlClient`, **and** register `ActiveDirectoryAuthenticationProvider` before any SQL open (including EF `Database.Migrate()`). **Current implementation:** each data-owning host registers this itself. **Approved target:** shared registration in `BreezeOn.Runtime` (Topic 4 — [ownership matrix](../architecture/shared-runtime/ownership-matrix.md)). Do not treat the connection string + MI SQL grant as complete without this package. Without it, startup throws `Cannot find an authentication provider for 'ActiveDirectoryManagedIdentity'` and the App Service container exits — on Free F1 that quickly becomes **QuotaExceeded**. **Does not apply** to the SHARED-UI Gallery host (or other non–data-owning hosts). Supply-chain policy: [security-governance.md](security-governance.md). |
| 6 | **MUST — SQL / MI warmup:** data-owning apps register Identity SQL via SHARED-UI `AddBreezeOnSqlIdentityConnection` (or equivalent factory registration that includes the platform warmup hosted service). SHARED-UI opens then closes one Identity connection in the background at process start so the first interactive `/signin-oidc` does not pay cold `SqlConnection.OpenAsync` / MI latency (`LoginSqlOpenMs`). Do **not** add product-specific warmup; do **not** block App Service startup on the open. Failures are logged only. SSOT: [authentication-standard.md](../architecture/identity-and-authentication/authentication-standard.md) § SQL / Managed Identity connection warmup · RC [identity-sql-connection-open-blocks-signin-oidc.md](troubleshooting/root-causes/identity-sql-connection-open-blocks-signin-oidc.md). |

Equivalent app setting name: `ConnectionStrings__SQLAzureConnection`. Apps without a business database skip this section. Full access model: [architecture/security.md](../architecture/security.md). Environment suffixes: [naming.md](naming.md).

### Sibling SHARED-UI checkout (when used)

When a product workflow checks out breezeon-system-shared-ui for `ProjectReference` restore/publish: the checkout tracks the **default branch** (accepted risk today). Do not invent package distribution. Pinning / versioned artifacts are Future Validation when app #2, production environments, or an independent SHARED-UI release cadence appear — see [security-governance.md § Sibling shared-library consumption](security-governance.md#sibling-shared-library-consumption-projectreference).

### Dependency update waves

Bump breezeon-system-shared-ui first, then consumer applications, in the **same upgrade wave** — [security-governance.md § Dependency update-wave convention](security-governance.md#dependency-update-wave-convention).

---

## Workflow Convention

| Convention | Current standard |
| --- | --- |
| File | `.github/workflows/deploy-dev.yml` for DEV (future: `deploy-uat.yml` / `deploy-prd.yml` when those Environments exist) |
| Trigger | **`workflow_dispatch` only** — not on push/PR by default |
| Environment | `environment: DEV` (exact match to GitHub Environment) |
| Deploy action | `azure/webapps-deploy` (or current org-approved equivalent) using `publish-profile: ${{ secrets.AZURE_WEBAPP_PUBLISH_PROFILE }}` |
| Display name | Workflow `name:` should read clearly as **Deploy DEV** (or Deploy UAT / Deploy PRD) |

Product workflows may include app-specific steps (e.g. checkout a sibling Shared UI repo for `ProjectReference` restore). Which repos/paths to check out are **product metadata**; the **`SHARED_UI_CHECKOUT_TOKEN`** secret name and private-repo token requirement above are part of this standard when that checkout is used.

---

## Manual Deployment Procedure

Schema evolution is a **mandatory** part of hosted deployment for **data-owning** apps. This document is the current deploy **procedure** SSOT for that gate — do not treat migrations as an optional side runbook disconnected from publish.

### Rules (populated hosted databases)

- **`sql/current_model/` is not used** to evolve a **populated** hosted / customer database.
- Hosted environments use **`sql/migration_scripts/`** (EAC / PE / product owner deltas — non-SSOT) recorded in **`dbo.BreezeOnSchemaVersions`**. Never reconstruct schema by replaying migrations (ADR-031).
- First-time **empty** catalog bootstrap (or full reset) follows Master Flow Step 1 / [database.md](database.md) — then this procedure for subsequent releases.

Detail SSOT for migration authorship, ledger, and bootstrap-vs-migration doctrine: [database.md](database.md) § Platform schema evolution (hosted). First-time customer-environment catalog: [Customer Onboarding Master Flow](../runbooks/customer-onboarding-master-flow.md) Step 1.

### Deployment flow (data-owning apps)

After Azure App Service, GitHub Environment, secrets, MI SQL access, and workflow are configured:

1. **Evaluate pending migrations** — compare SHARED-UI and product `migration_scripts/` to applied rows in `dbo.BreezeOnSchemaVersions` for the target customer database.
2. **Apply required owner migrations** — EAC (Identity / Security / System / ledger) then Process Engine (Global) then product UniqueCode, in documented order (see [database.md](database.md) · ADR-031).
3. **Apply required product migrations** — application schemas (e.g. EAC `System`) from the product repo `sql/migration_scripts/`. EAC System object evolution must include the matching `current_model` source **and** deploy allowlist update for local reset parity ([database.md](database.md) § EAC Framework Synchronization) — migrations alone do not update the local allowlist path.
4. **Validate `BreezeOnSchemaVersions` state** — confirm expected scripts are recorded; do not publish if required migrations failed or remain pending. Prefer also verifying required framework objects from EAC `sql/framework-required-objects.json` (`OBJECT_ID`) after System migrations.
5. **Publish application** — GitHub Actions:
   - Open the product repository → **Actions**.
   - Select **Deploy DEV** (workflow from `deploy-dev.yml`; same pattern for UAT/PRD when those Environments exist).
   - **Run workflow** on the intended branch (usually `main`).
   - Confirm the job uses the matching GitHub Environment (e.g. **`DEV`**) and completes publish + deploy.
6. **Execute smoke testing** — hit the App Service public URL; confirm sign-in / critical routes as applicable. Manual Portal / `az webapp restart` remains acceptable as an operator recovery path outside the workflow when needed. This is **operator / hosted smoke** (manual). It is **not** UI Smoke Layer 1 (automated local page-open under SmokeTest — product apps with TestAuth; Gallery Host unauthenticated route list) — see [testing.md](testing.md) § UI Smoke Layer 1.

### Ordered migration checklist (minimal)

| Order | Apply from | Notes |
| --- | --- | --- |
| 1 | EAC `sql/migration_scripts/` | Identity / Security / System / ledger deltas (non-SSOT) |
| 2 | Process Engine `sql/migration_scripts/` | Global deltas when present (non-SSOT) |
| 3 | Product `sql/migration_scripts/` | UniqueCode schema deltas only |

Apps **without** a business / customer database skip steps 1–4 and follow publish → operator smoke (Gallery Host pattern). Operator smoke is **not** UI Smoke Layer 1 — see step 6 and [testing.md](testing.md) § UI Smoke Layer 1.

Failures such as **“No credentials found”** usually mean the workflow’s `environment:` name does not match a GitHub Environment that holds `AZURE_WEBAPP_PUBLISH_PROFILE`, or the secret is missing/empty.

---

## Product Repository Responsibilities

Product repositories **may** document:

| Metadata | Example |
| --- | --- |
| App Service name | `app-customer-breezeon-system-shared-ui-dev` |
| Resource group | `rg-customer-breeze-on-dev` |
| Public URL | App Service default hostname |
| Workflow path | `.github/workflows/deploy-dev.yml` |
| App-specific build notes | Sibling checkout of `breezeon-system-shared-ui`, which `.csproj` is published |

Product repositories **must**:

- Link to this document for procedures, stack rules, the current-reality record that provisioned CE hosts disable basic publishing credentials, secret naming, and workflow conventions.
- Keep `README` / `README_AI` / `AGENTS` thin on deploy — no portal cookbooks, no duplicate secret how-tos.

Product repositories **must not**:

- Become the source of truth for deployment procedures.
- Redefine Environment names, secret names, or trigger policy independently of this standard.

---

## Governance

**Architecture** (Azure estate, provision, deploy identity target including OIDC/WIF, infrastructure identity) must be documented in [`breezeon-system-infrastructure`](https://github.com/Breeze-On/breezeon-system-infrastructure) **before** being referenced as org architecture elsewhere.

Changes to the **current procedure** documented here **must be reflected in this document** in the same change set as adoption in product workflows/metadata:

- Publish-profile / zip-deploy steps, and the current-reality record that provisioned CE hosts disable basic publishing credentials while hosted application deployment remains pending
- Secret **names** and GitHub Environment binding used by the current procedure
- Workflow naming, triggers, or required Actions **for the current path**
- Environment naming (`DEV` / `UAT` / `PRD`) for GitHub deploy binding
- App Service stack / Always On baseline for the implemented procedure

Do not update only a product README or a one-off workflow comment and leave this procedure stale. Index links in [README.md](../README.md) and [README_AI.md](../README_AI.md) stay in the same change set when this file is added, renamed, or removed.

**Secret storage (current):** hosted confidential-client secret belongs in the Customer Environment Key Vault as `ce-authentication-clientsecret` ([ADR-037](../decisions/ADR-037-key-vault-consumption-and-authentication-credential-modernization.md), [secret-catalog.md](../architecture/shared-runtime/secret-catalog.md)). Infrastructure V1 ENSURE creates the initial value and reuses it (current). Infrastructure V2 GENERATE is the Approved target owner of that create/reuse path when implemented ([ADR-038](../decisions/ADR-038-infrastructure-v2-provisioning-operations.md)). Infrastructure injects non-secret `KEYVAULT__URI` on consuming hosts after authorized apply and never writes `AUTHENTICATION__CLIENTSECRET`. Until Topic 3, applications have not switched and current SHARED-UI hosts still bind `AUTHENTICATION__CLIENTSECRET`. Hosted application deployment to provisioned CE hosts remains pending.

---

## Future Evolution / Notes

- **Not current reality:** OIDC / federated credentials to Azure for this hosted **application** publish-profile procedure, deployment slots, container-based App Service, Front Door, auto-deploy on push. Target deploy-identity architecture: infrastructure repo. Infrastructure provisioning OIDC is not this procedure. When the **implemented procedure** changes, update this file and then product workflows/metadata.
- **UAT / PRD:** Same conventions (`deploy-uat.yml` / `deploy-prd.yml`, Environments `UAT` / `PRD`, same secret name per Environment) when those hosts exist.
- **Publish credential scaling (Future Validation):** today’s model is one `AZURE_WEBAPP_PUBLISH_PROFILE` per GitHub Environment bound to a single hard-coded App Service per product repo. Do **not** choose OIDC vs parameterized secrets vs Environment naming changes until **customer-environment #2** exists **or** a **second App Service target** is required under the same Environment Label. Trigger infrastructure architecture + ADR / this-document (procedure) updates at that time.
- Operational incident runbooks may appear under [`runbooks/`](../runbooks/README.md); they link here for the deploy procedure rather than forking it.

### Deployment strategy

**Status: Deferred.**

Deployment reliability matters. Broader deployment standards (beyond today’s publish-profile DEV path and Always On) will be formalized in a future operational maturity phase. No redesign in this document until that phase.

---

## References

| Document | Role |
| --- | --- |
| [environments.md](environments.md) | Environment Label / customer-environment / GitHub Environment; seed exclusion; current DEV inventory |
| [glossary.md](glossary.md) | Term definitions for the three layers |
| [database.md](database.md) | Hosted schema evolution; `BreezeOnSchemaVersions`; bootstrap vs migrations |
| [Customer Onboarding Master Flow](../runbooks/customer-onboarding-master-flow.md) | First-time catalog bootstrap (Step 1) |
| [application-model.md](application-model.md) | What a Breeze On app includes; deploy expectations point here |
| [engineering.md](engineering.md) | Runtime stack (.NET 10) |
| [architecture/landscape.md](../architecture/landscape.md) | Implemented hosted topology |
| [architecture/applications/eac.md](../architecture/applications/eac.md) | EAC DEV App Service / SQL names |
| [observability.md](observability.md) | Deferred logging / telemetry / monitoring placeholders |
| [ADR-002](../decisions/ADR-002-blazor-interactive-server.md) | Interactive Server hosting model |
| [documentation.md](documentation.md) | Current-reality and same-change-set rules |
