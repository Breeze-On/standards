<!-- Classification: AA; Scope: platform; Domain: Engineering; Capability: Glossary -->
# Glossary

Owner: Documentation

Central vocabulary for Breeze On documentation and agents. Definitions reflect **current usage only**. Prefer linking here instead of restating terminology in every product README.

When a term’s meaning changes in practice, update this glossary in the **same change set**. Do not add speculative or roadmap-only terms.

Related: [documentation.md](documentation.md), [naming.md](naming.md).

---

## ADR

Architecture Decision Record — documents **why** a significant architectural decision was made (context, decision, consequences). Lives under `decisions/`.

Related:
- [adr.md](adr.md)
- [decisions/README.md](../decisions/README.md)

## AI agent (Breeze On)

An AI coding, planning, or documentation assistant operating in a Breeze-On repository. Treated as a **development assistant** only — not a release manager, cloud operator, or repository administrator. Operational boundaries: [ai-agent-governance.md](ai-agent-governance.md), [ADR-007](../decisions/ADR-007-ai-agent-operational-boundaries.md).

## AI agent operational boundaries

Org-wide deny-by-default limits on agent publish, PR lifecycle, CI/CD triggers, deploy, cloud/infrastructure changes, secrets/permission management, and repository administration. Restricted actions require **explicit authorization in the current prompt**. SSOT: [ai-agent-governance.md](ai-agent-governance.md).

## Development Agent

AI agent role that implements from an active plan under `docs/plans/in-progress/` (especially on **Build Locally**), updates permanent documentation, transfers lasting knowledge out of the plan, and moves the plan to `docs/plans/implemented/` (or deletes it) only after completion criteria are met. SSOT: [planning-and-development-agents.md](planning-and-development-agents.md).

## Implementation plan

Temporary markdown working artifact. New/active plans live under `docs/plans/in-progress/`; successfully completed plans move to `docs/plans/implemented/` (or are deleted when fully transferred). Not permanent documentation; chat is not the plan store. Updates are in-place and delta-only. SSOT: [planning-and-development-agents.md](planning-and-development-agents.md).

## Planning Agent

AI agent role responsible for feature, architecture, refactoring, technical design, migration, and performance plans. Writes plans only to `docs/plans/in-progress/*.md`, updates existing plans **in place** with **delta updates only** (never V2/duplicates), and must not render plan content in chat. SSOT: [planning-and-development-agents.md](planning-and-development-agents.md).

## Application

A deployable software solution represented by a repository / application code. Defines shared software behavior and deployment. In the EAC registry sense, a row in `System.EACApplications`. Distinct from a shared library or the STANDARDS repo.

## Product Application

A deployable BreezeOn product host (EAC, QCR, INV, App #N) with a page catalog and product authentication/authorization. **UI Smoke Layer 1** is mandatory for every product application that ships UI (authenticated TestAuth + Smoke Test User path). See [application-model.md](application-model.md) · [testing.md](testing.md) § UI Smoke Layer 1.

## Default-IA Product Application

A **Product Application** that includes the default process information architecture (typically Home, New Request, Status Report, My Tasks, and Process View when in IA). Status Report is mandatory for these apps unless requirements explicitly exclude it. Layer 1 minimum routes follow the Default-IA set in [testing.md](testing.md). Prefer this term over ambiguous “normal application.”

## Platform Admin Application

A **Product Application** with an admin page-catalog shape and `GLOBAL-SYSTEM-ADMINISTRATORS` (not product AttributeCode `ADMIN`) for admin-page coverage. Still subject to the Product Host Contract and product UI Smoke Layer 1 (catalog-driven). **Not** a Default-IA business application. Platform-admin status does **not** waive platform standards; deviations require documented approval.

Examples: **EAC** ([architecture/applications/eac.md](../architecture/applications/eac.md)); **ENGINE** (`BreezeOn.Engine` in `breezeon-system-process-engine`) — non-AE Process Runtime admin host ([process-engine](../architecture/process-engine/README.md)).

## SHARED-UI Gallery Host

Illustrative UI host in `breezeon-system-shared-ui` (`BreezeOn.UI.Gallery`). No product authentication, no page catalog, no business database. Required under **UI Smoke Layer 1** via an unauthenticated explicit left-nav route-list suite (no TestAuth / Smoke Test User). **Not** a product application and **not** App #N onboarding. See [testing.md](testing.md) § UI Smoke Layer 1 · [example-governance.md](ui/example-governance.md).

## Shared Library

A reusable library repository that is **not** an application host — e.g. `BreezeOn.UI` (SHARED-UI RCL) and `BreezeOn.ProcessEngine`. No UI Smoke Layer 1 host obligation. The Gallery Host is a deployable host of SHARED-UI, not the library itself.

## UI Smoke Layer 1

Automated page-open validation standard (not workflows / Submit / E2E). Product applications: `WebApplicationFactory` + TestAuth + Smoke Test User. Gallery Host: unauthenticated explicit route list. Mandatory local enforcement via `dotnet test`; CI PR gates optional per app after stability. SSOT: [testing.md](testing.md) § UI Smoke Layer 1 · [ADR-034](../decisions/ADR-034-smoke-test-auth-harness.md).

## Application Context

Application + Business Entity operational instance. Represented by `ApplicationEnabledGUID` in `System.EACApplicationsEnabled`. Root owner of entity-specific application configuration. Browser Tab–scoped **metadata** for consuming EAC-managed data (URL-derived when present). **Not** a Session Scope, architecture layer, or security boundary. See [ADR-006](../decisions/ADR-006-application-context-ownership.md) · [state-categories.md](../architecture/session-and-cache/state-categories.md) · [ADR-033](../decisions/ADR-033-session-and-cache-architecture.md).

## ApplicationEnabledGUID

Immutable canonical identifier for an Application Context. Generated once on create; never regenerated, reassigned, or modified. Re-create after delete yields a new GUID; prior values are never reused. See [database.md](database.md), [ADR-006](../decisions/ADR-006-application-context-ownership.md).

## AUTHENTICATION__* (environment variables)

Required end-user authentication settings: `AUTHENTICATION__AUTHORITY` and `AUTHENTICATION__CLIENTID`. Local confidential-client secret remains `AUTHENTICATION__CLIENTSECRET` in User Secrets. Hosted confidential-client secret is CE Key Vault `ce-authentication-clientsecret`, created by infrastructure provisioning (V1 ENSURE today; V2 GENERATE when implemented — [ADR-038](../decisions/ADR-038-infrastructure-v2-provisioning-operations.md)); consuming hosts receive `KEYVAULT__URI`. See [configuration-standard.md](../architecture/identity-and-authentication/configuration-standard.md).

## ApplicationGUID

Immutable relationship key for an application (and for future cross-entity links). Column name contains `GUID` → **NOT NULL**; generate once; never regenerate on update. See [database.md](database.md).

## Code (application)

Short business identifier for an application (e.g. `EAC`, `HRM`, `AP`). Distinct from `UniqueCode`. See [naming.md](naming.md), [database.md](database.md).

## EAC

Enterprise Administration Center — centralized hub for system configuration, business drop-down (DDL) / reference data, security access, and role assignments. Repository: `breezeon-system-admin-eac` (`BreezeOn.Eac`). Owns the SQL schema **`System`** (application registry and related platform tables). UniqueCode `BREEZEON-breezeon-system-admin-eac` ([naming.md](naming.md)).

Related:
- [architecture/applications/eac.md](../architecture/applications/eac.md)
- [architecture/landscape.md](../architecture/landscape.md)
- [database.md](database.md)

Related:
- [application-model.md](application-model.md)
- [architecture/landscape.md](../architecture/landscape.md)

## Breeze On

Organization display name. GitHub org login: `Breeze-On`. Code / namespaces: `BreezeOn`.

Related:
- [naming.md](naming.md)
- [architecture/ecosystem.md](../architecture/ecosystem.md)

## BreezeOn.UI

Public shared UI library (`Bo*` components) in `breezeon-system-shared-ui`, including the **authentication framework** and platform Identity SQL definitions. Fluent UI Blazor is an internal implementation detail; product apps must not take a direct Fluent dependency. Auth SSOT: [Identity & Authentication](../architecture/identity-and-authentication/README.md).

## BreezeOn-LOCAL

Shared Microsoft Entra App Registration for **local development** of all BreezeOn applications (local instance of one registration shared by every product in an environment). Same OIDC flow as hosted; no auth bypass. See [local-development-standard.md](../architecture/identity-and-authentication/local-development-standard.md) and [cloud-architecture.md](../architecture/identity-and-authentication/cloud-architecture.md).

## Identity (SQL schema)

Platform schema for `Identity.Users`, `Identity.UsersLogins`, `Identity.Tenants`, and `Identity.UserPhotos`. Definitions owned by `breezeon-system-shared-ui`; physical tables in the **customer database** (shared by all products in that customer-environment). Authoritative Entra resolution key `(TenantId, ExternalObjectId)`. Canonical BreezeOn user identifier: **`UserGUID`** (`UsersId` is physical PK only). `Identity.Tenants` is a sync/metadata registry — not a login allowlist. See [identity-schema-standard.md](../architecture/identity-and-authentication/identity-schema-standard.md), [ADR-010](../decisions/ADR-010-platform-identity-schema.md), and [ADR-013](../decisions/ADR-013-microsoft-graph-directory-synchronization.md).

## UserGUID

Canonical BreezeOn platform user identifier (`Identity.Users.UserGUID`). Hierarchy: Entra `(TenantId, ExternalObjectId)` → `UserGUID` → physical `UsersId`. Used for authorization, relationships, and integrations.

## Security (SQL schema)

Platform authorization schema (`Security.Groups`, `Security.GroupsMembers`) owned by `breezeon-system-shared-ui`; physical tables in the customer database. Relationships use `GroupGUID` / `UserGUID`. See [architecture/authorization/](../architecture/authorization/README.md) and [ADR-014](../decisions/ADR-014-platform-authorization.md).

## Page security

Code-based product page catalog (`BoPageDefinition`) driving nav, Home cards, routes, and Access Denied via `IBoAuthorizationService`. Not database-configurable.

Related:
- [ui/overview.md](ui/overview.md)
- [ADR-004](../decisions/ADR-004-breezeon-ui-abstraction-layer.md)

## Business Entity

A node within the organizational hierarchy representing an operational context (corporate unit, geography, department, acquisition unit, and similar). Stored in EAC as `System.EACBusinessEntities`.

Related:
- [architecture/applications/eac.md](../architecture/applications/eac.md)
- [domain-modeling.md](domain-modeling.md)
- EAC [`docs/db-model.md`](https://github.com/Breeze-On/breezeon-system-admin-eac/blob/main/docs/db-model.md) (`breezeon-system-admin-eac`; )

## Enabled Application

An Application enabled for a specific Business Entity. Stored in `System.EACApplicationsEnabled`. Same as Application Context for that pair. Exclusivity: each Application + Business Entity combination exists at most once.

## Business Reference Data

Administrator-maintained **reference** lists (lookups) managed in EAC. Implemented as [Data Entities](#data-entity). Prefer “reference data” over “master data platform.” Distinct from [Variable](#variable) (one setting per context) and transactional tables.

Related:
- [architecture/applications/eac.md](../architecture/applications/eac.md)
- [Data Entity](#data-entity)
- [DDL](#ddl)

## Variable

One named, typed Application setting whose value may differ per Application Context (or be Unset). May hold business or environment configuration — **not** secrets. Distinct from [Data Entity](#data-entity) (many items) and [Process Framework](#process-framework) (routing). Permanent Codes `sequence-template` / `sequence-display` are runtime contracts for [Process Metadata Framework (runtime)](#process-metadata-framework-runtime) (missing → `""`). SSOT: [architecture/variables/](../architecture/variables/README.md) · [construct-selection.md](../architecture/app-configuration/construct-selection.md).

## Current Reality Only

Documentation philosophy: document implemented functionality, existing architecture, and standards actually in use. Do not document planned features, future architecture, or roadmaps as if they exist. Update docs in the same change set when reality changes.

Related:
- [documentation.md](documentation.md)
- [README.md](../README.md)

## Data Entity

EAC **reference-data** list: administrator-maintained named items (Code, Description, order, optional flat attributes). Definitions are Application-scoped; rows are Application Context–scoped. Distinct from [Business Entity](#business-entity) (org hierarchy). Not for Customer/Vendor/Employee/Project/Equipment/Vehicle until richer modelling exists. SSOT: [architecture/data-entities/](../architecture/data-entities/README.md).

Related:
- [architecture/data-entities/README.md](../architecture/data-entities/README.md)
- [ADR-016](../decisions/ADR-016-data-entity-ownership.md)
- [DDL](#ddl)
- [Business Reference Data](#business-reference-data)
- [Row (Data Entity)](#row-data-entity)
- [Column (Data Entity)](#column-data-entity)

## Row (Data Entity)

One item in a Data Entity list for an Application Context (Values). Portable via Excel on hosted environments; excluded from App Config JSON.

## Column (Data Entity)

One flat attribute on a Data Entity (Settings). Author-chosen kebab Code; types TEXT / DECIMAL / BOOLEAN / DATE / DATETIME. UI “Settings” = Columns; UI “Values” = Rows.

## DDL

Business drop-down list backed by a [Data Entity](#data-entity) (especially Process Framework metadata type `DDL`, which stores a row **Code**). Distinct from the UI control **Drop-Down List** (`BoDropDownList`).

Related:
- [architecture/applications/eac.md](../architecture/applications/eac.md)
- [Data Entity](#data-entity)
- [Drop-Down List](#drop-down-list)

## Domain

Informal term for an application’s business area or ownership boundary (e.g. EAC does not own Shared UI; Shared UI does not own EAC business domains). **Organization-wide domain-modeling standards are not yet formally defined.**

Related:
- [architecture/landscape.md](../architecture/landscape.md)
- [domain-modeling.md](domain-modeling.md)

## Drop-Down List

UI form control display name for `BoDropDownList` in `BreezeOn.UI` — selectable list with the same field chrome as Text Field. Must sit in a Row inside a Section.

Related:
- [ui/controls/forms.md](ui/controls/forms.md)
- [ui/layout/layout.md](ui/layout/layout.md)

## DTO

Typed data / working-model object used with form `@bind-Value` bindings. UI controls bind to DTO or entity properties; they do not own persistence. **Broader org DTO conventions are not yet formally defined** (see domain modeling placeholder).

Related:
- [ui/controls/forms.md](ui/controls/forms.md)
- [domain-modeling.md](domain-modeling.md)

## Default value (UI vs bound)

For percent fields, BD / plans / requirements and BD `defaultValue` use **UI percent** (`20` means 20%). The value bound to `BoNumberField` `IsPercent` and persisted is the **fraction** (`0.20`). Never write fractional percents in BD or requirements. SSOT: [percentage-standard.md](ui/controls/percentage-standard.md).

Related:
- [ui/controls/percentage-standard.md](ui/controls/percentage-standard.md)
- [business-definitions.md](business-definitions.md)

## Fractional value

Internal / persistence representation of a percent for `BoNumberField` `IsPercent` and Bo*-backed SQL: `0.20` means 20% UI. Not used in Business Definitions, plans, or `defaultValue`. Convert with `BoNumberDisplay.ToFraction` / `ToUiPercent`.

Related:
- [ui/controls/percentage-standard.md](ui/controls/percentage-standard.md)
- [ui/controls/forms.md](ui/controls/forms.md)

## Percent (UI)

Business/UI language for percentages: `20` means 20%, `100` means 100%. Required in BD, planning docs, requirements, and `defaultValue` (**Business Definition Rule**). Display/entry shows 0–100 with a culture `%` affix; bind/persist uses the [fractional value](#fractional-value).

Related:
- [ui/controls/percentage-standard.md](ui/controls/percentage-standard.md)
- [business-definitions.md](business-definitions.md)

## Environment Label

Lifecycle stage vocabulary used across seed rules, governance, and Azure resource tokens: **`DEV`**, **`UAT`**, **`PRD`** (plus **Local** for the workstation sandbox). An Environment Label is **not** one global Azure estate — many [Customer-Environments](#customer-environment) may share the same label. SSOT: [environments.md](environments.md).

Related:
- [environments.md](environments.md)
- [naming.md](naming.md)

## Customer-Environment

SaaS isolation unit for a customer at a given Environment Label. Auth/DB binding (Identity architecture): **one** App Registration (`{Customer}-{ENV}`), **one** shared customer database, and **N** product App Services — [cloud-architecture.md](../architecture/identity-and-authentication/cloud-architecture.md), [ADR-011](../decisions/ADR-011-app-registration-per-customer-environment.md). Full Azure estate cardinality (one subscription, resource group, App Service Plan, Key Vault, SQL Server, SQL Database, App Registration; Applications are the only 1..N): [ADR-035](../decisions/ADR-035-customer-environment-architecture.md) · Azure resource-model SSOT [`breezeon-system-infrastructure`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/architecture/customer-environment.md). Distinct from the Environment Label and from the [GitHub Environment](#github-environment) deploy binding.

Related:
- [environments.md](environments.md)
- [breezeon-system-infrastructure README_AI](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/README_AI.md)
- [Customer Onboarding Master Flow](../runbooks/customer-onboarding-master-flow.md)

## GitHub Environment

Product-repository deploy binding for GitHub Actions secrets and workflow `environment:` — exact names **`DEV`**, **`UAT`**, **`PRD`**. Spelling matches the Environment Label but the object is the repo’s credential/environment binding, not the Azure customer estate. SSOT: [hosted-deployment.md](hosted-deployment.md).

Related:
- [hosted-deployment.md](hosted-deployment.md)
- [environments.md](environments.md)

## DEV Environment

Hosted development **Environment Label** (**DEV**). Azure resource token: **`dev`** (not `dv`). GitHub Environment name for product deploy binding: `DEV`. The first implemented [Customer-Environment](#customer-environment) is `Customer - Breeze On - DEV`, with provisioned infrastructure `rg-customer-breeze-on-dev`, `app-customer-breezeon-system-admin-eac-dev`, `sql-bo-dev` / `BreezeOn`, and `kv-breezeon-bo-dev`. Hosted application deployment to those App Services remains pending. Legacy names `RG-BREEZEON-DEV` and `BreezeOnDV` are not current CE inventory. Keep Environment Label, GitHub Environment, and customer-environment distinct in docs ([environments.md](environments.md) § Current DEV inventory). Local seed scripts must not be applied to DEV / UAT / PRD by default.

Related:
- [environments.md](environments.md)
- [hosted-deployment.md](hosted-deployment.md)
- [architecture/applications/eac.md](../architecture/applications/eac.md)

## UAT Environment

Hosted user-acceptance / pre-production **Environment Label** (**UAT**). GitHub Environment name: `UAT`. Azure resource token: **`uat`**. Reserved in seed/governance language; separate UAT Azure resources / customer-environments are not documented as implemented yet.

Related:
- [environments.md](environments.md)
- [hosted-deployment.md](hosted-deployment.md)

## PRD Environment

Hosted production **Environment Label** (**PRD**). GitHub Environment name: `PRD`. Azure resource token: **`prd`**. Reserved in seed/governance language; separate PRD Azure resources / customer-environments are not documented as implemented yet.

Related:
- [environments.md](environments.md)
- [hosted-deployment.md](hosted-deployment.md)

## Local Environment

Developer / agent sandbox on the workstation (not an Environment Label for hosted Azure). All products on the machine share **one** SQL Server Docker catalog (`{Logical}Local`, e.g. `BreezeOnLocal`) — not a separate physical DB per app. **Dual-Host Runtime (mandatory):** EAC and each product run concurrently on distinct localhost URLs against that shared catalog ([local-development-scripts.md](local-development-scripts.md) § Dual-Host Runtime). Default path for routine local runs — not Azure SQL.

Related:
- [environments.md](environments.md)
- [local-database.md](local-database.md)
- [local-development-scripts.md](local-development-scripts.md)

## Main Section

UI layout display name for `BoSectionMain` — top-level, borderless content grouping with optional header. Form Rows live inside a Section.

Related:
- [ui/layout/sections.md](ui/layout/sections.md)
- [ui/layout/layout.md](ui/layout/layout.md)

## Process

Step in the organization principles chain: Objective → **Process** → Decision → Action → Outcome. Not a formal domain-modeling artifact in STANDARDS today.

**Disambiguation:** This organization-principles “Process” is **not** a [Process Framework](#process-framework) process definition, not [Global.Process](#globalprocess), and not an application `{UniqueCode}.Process` extension row. In PF v1, the process definition is the Application itself (see [Process (Process Framework)](#process-process-framework)).

Related:
- [architecture/ecosystem.md](../architecture/ecosystem.md)
- [domain-modeling.md](domain-modeling.md)

## Global.Process

Platform **runtime** process root table in schema `Global` (**Process Engine–owned**, including the schema container and `Global.P_GET_ProcessTable` — [ADR-031](../decisions/ADR-031-schema-ownership-and-current-model-ssot.md); EAC deploys PE SQL). Holds `ProcessGUID`, `ApplicationEnabledGUID`, and audit only — no workflow/lifecycle columns. Created only via Process Engine `CreateProcessAsync` → `Global.P_POST_Process`. Application business fields live in `{UniqueCode}.Process`. SSOT: [ADR-024](../decisions/ADR-024-platform-process-root.md) · [ADR-028](../decisions/ADR-028-process-runtime-ownership-process-engine.md) · [ADR-031](../decisions/ADR-031-schema-ownership-and-current-model-ssot.md) · [ownership-matrix.md](../architecture/process-runtime/ownership-matrix.md) · [process-runtime](../architecture/process-runtime/README.md) · [database.md](database.md) § Process table convention.

## Global.ProcessHistory

Platform **runtime** append-only ledger of business decisions and workflow actions for a `ProcessGUID` (**Process Engine–owned**). Not a field-level audit trail. Initiation row is written by `CreateProcessAsync` (`UserGuid`, `StepCode`, `OptionCode`, `Comments`). Later actions use standalone `RecordProcessHistoryAsync` → `Global.P_POST_ProcessHistory`. Apps must not call `RecordProcessHistoryAsync` on the normal CreateProcess path. Display-ready read via PE-owned `Global.P_GET_ProcessHistoryByProcessGUID` (projects Role, Name, Response Status, UserGUID; newest-first; consumes PF + Identity). SHARED-UI renders thin History presentation (Table + Feed) + display models only. Comments for an action live on the history row. SSOT: [ADR-025](../decisions/ADR-025-process-history.md) · [ADR-028](../decisions/ADR-028-process-runtime-ownership-process-engine.md) · [process-history.md](ui/patterns/process-history.md).

## ProcessGUID (platform)

Universal platform process identifier from `Global.Process` (SQL-generated; apps must not mint). Used in URLs (`PGUID`), FKs, and consumers. Distinct from internal `ProcessId` and from computed [Request Number](#request-number). See [ADR-024](../decisions/ADR-024-platform-process-root.md) · [ae-query-string.md](../architecture/app-context/ae-query-string.md).

## Request Number

Computed **business display identity** for a process instance: `SequenceDisplay` + zero-padded `Sequence` (or `SequenceDisplay` + `DRAFT` when sequence is null). Formatted with shared `IRequestNumberFormatter` semantics (`ProcessSequence:Digits`, default 4; **pad, never truncate**). Applications must not invent an alternate formatter. **Never persisted** as a column. The integer is allocated by the application per `SequenceTemplate` inside one `{UniqueCode}.Process` schema (no Global counter). Not required unique across applications. UI: left of Initiator; initiation resolves AE Variables via `IProcessMetadataResolver` then binds `IRequestNumberFormatter.FormatInitiationDisplay` (pending Placeholder until tokens are satisfied; otherwise configured `sequence-display` + `DRAFT` — bare `DRAFT` only when display resolves to `""`); Process View **App Title** = `[Request Number] - [Application Name]` (browser document title = Request Number only); Process Request section lives under **Process History** on Process View. SSOT: [ADR-027](../decisions/ADR-027-request-number-and-sequence-allocation.md) · [GenerateSequence](../architecture/process-runtime/contracts/generate-sequence.md) · [process-request-section.md](ui/patterns/process-request-section.md) · [process-view.md](ui/patterns/process-view.md).

## Process Engine

Shared library repository **`breezeon-system-process-engine`** / namespace **`BreezeOn.ProcessEngine`**. Owns Process and Process History (`Global.Process` / `ProcessHistory`), the entire `Global` schema including `Global.P_GET_ProcessTable` ([ADR-031](../decisions/ADR-031-schema-ownership-and-current-model-ssot.md)), `CreateProcessAsync` (includes the initiation history row), standalone `RecordProcessHistoryAsync`, token resolution, `ResolveSequenceMetadata`, the process context provider, `IProcessTableResolver`, Request Number formatter semantics, and the shared GenerateSequence implementation (`IProcessSequenceService`). The consumer decides when, whether, and triggers for GenerateSequence. Process Engine does **not** own a sequence counter. HTTP runtime is consumed via sibling `ProjectReference` to the ENGINE Client; GenerateSequence uses the library on the caller connection. **Not** a workflow engine in Current Implementation (designer / timers / bus / retries = Future / [DEV-001](deviations/DEV-001-process-framework-future-engine-vision.md)). SSOT: [ADR-026](../decisions/ADR-026-process-engine-and-metadata-framework.md) · [ADR-028](../decisions/ADR-028-process-runtime-ownership-process-engine.md) · [ADR-031](../decisions/ADR-031-schema-ownership-and-current-model-ssot.md) · [ownership-matrix.md](../architecture/process-runtime/ownership-matrix.md) · [architecture/process-engine/README.md](../architecture/process-engine/README.md) · [GenerateSequence](../architecture/process-runtime/contracts/generate-sequence.md).

## Process Metadata Framework (runtime)

Runtime path: AE Variable templates → [Token Resolution](#token-resolution) → persisted `SequenceTemplate` / `SequenceDisplay` on `{UniqueCode}.Process` → shared GenerateSequence implementation → [Request Number](#request-number). Resolution is owned by Process Engine. The consumer decides when, whether, and triggers; the shared platform implementation (`IProcessSequenceService`) stays authoritative. **Orthogonal** to [Process Framework](#process-framework) definition metadata ([ADR-019](../decisions/ADR-019-process-framework-metadata.md)). SSOT: [architecture/process-metadata/README.md](../architecture/process-metadata/README.md) · [GenerateSequence](../architecture/process-runtime/contracts/generate-sequence.md) · [ownership-matrix.md](../architecture/process-runtime/ownership-matrix.md) · [ADR-026](../decisions/ADR-026-process-engine-and-metadata-framework.md).

## SequenceTemplate

Persisted resolved allocation-stream key on every `{UniqueCode}.Process` extension (`NVARCHAR(600) NULL`). Derived from permanent Variable Code `sequence-template` after token resolution. The allocated integer is unique per this string **within one application's Process rows** (no Global counter; not shared across applications). Companion columns: `SequenceDisplay`, `Sequence`. Never store RequestNumber / SequenceDigits. See [ADR-027](../decisions/ADR-027-request-number-and-sequence-allocation.md).

## Token Resolution

Process Engine expansion of bracket tokens (`[Name]`) against process context (built-in + product contributors). Used when resolving `sequence-template` / `sequence-display` Variable TEXT into persisted SequenceTemplate / SequenceDisplay. SSOT: PE [token-resolution.md](https://github.com/Breeze-On/breezeon-system-process-engine/blob/main/docs/token-resolution.md) (`breezeon-system-process-engine`; GitHub legacy: `breezeon-system-process-engine`) · [ADR-026](../decisions/ADR-026-process-engine-and-metadata-framework.md).

## Process View

Terminal read-only process page after Save/Submit (`/process-view?AE=…&PGUID=…`). All fields display (not Disabled); no footer actions; hydrate failures use Application Error. App Title = `[Request Number] - [Application Name]`; stacked contextual SubTitle + Context Cards; browser document title = [Request Number](#request-number). SSOT: [process-view.md](ui/patterns/process-view.md) · [process-persistence.md](ui/patterns/process-persistence.md).

## Process Framework

EAC business capability for defining **one process definition per Application**: who acts ([Role](#role-process-framework)), what happens ([Step](#step-process-framework)), and how work moves ([Option](#option-process-framework) / [Route](#route-process-framework)). Not a platform workflow engine; workflow runtime remains Future Validation / [DEV-001](deviations/DEV-001-process-framework-future-engine-vision.md). Orthogonal to runtime [Global.Process](#globalprocess) and to [Process Metadata Framework (runtime)](#process-metadata-framework-runtime) (Request Number / sequences). **Do not conflate** PF definition metadata with runtime Process Metadata. SSOT: [architecture/process-framework/README.md](../architecture/process-framework/README.md).

## Process (Process Framework)

In Process Framework v1: the **Application** is the single process definition. There is no separate Process entity. Multiple business processes require multiple Applications. Distinct from organization-principles [Process](#process) and from runtime [Global.Process](#globalprocess).

## Step (Process Framework)

Business activity or state (unit of work / stage) in a Process Framework definition. Valid shapes: Actionable (Role + Options), Terminal (no Options), Informational (no Role). See [architecture/process-framework/README.md](../architecture/process-framework/README.md).

## Option (Process Framework)

Business decision or response on a Step; routes to a Next Step ([Route](#route-process-framework)). Platform happy-path Option Code is **`va`** unless a documented application exception exists.

## Role (Process Framework)

Business actor group — who performs / is expected to act. **Not** an authorization permission grant. Soft-links to an App Config Security Group via Attribute Code.

## Route (Process Framework)

Directed edge from an Option to its Next Step (explicit routing).

## Entry Step

In Process Framework: the Step with the **lowest `sortOrder`**. Start of the authored flow. For Process History–capable apps, Entry code must be **`00`** ([ADR-025](../decisions/ADR-025-process-history.md)).

## Terminal Step

Process Framework Step with **no outgoing Options** — an outcome / end state.

## Unreachable Step (Process Framework)

A Step for which **no Option** points to it through `nextStepCode`, **excluding the [Entry Step](#entry-step)**. Distinct from [not on the happy path](#happy-path-process-framework) / alternate-path-only. SSOT: [architecture/process-framework/README.md](../architecture/process-framework/README.md).

## Happy path (Process Framework)

Platform convention: recursively follow Option Code **`va`** from the [Entry Step](#entry-step) via each Option’s `nextStepCode` until a [Terminal Step](#terminal-step). Applications that diverge must document an exception. Algorithm SSOT: [architecture/process-framework/README.md](../architecture/process-framework/README.md). AI analysis: [ai-analysis-contract.md](../architecture/process-framework/ai-analysis-contract.md).

## Initiation Step (`00`)

Process History Entry / PanelInitiation Step code **`00`** (must also be lowest `sortOrder`). On this Step: Option **`va`** = Submit (and happy-path leave-Entry); Option **`va1`** = Save (optional; Save meaning **only** on `00`; not happy path). [ADR-025](../decisions/ADR-025-process-history.md).

## Informational Step

Process Framework Step with **no Role** and no action required (state / notice).

## Outcome (Process Framework)

Reaching a [Terminal Step](#terminal-step) in a Process Framework definition (business end state).

## Alternate route (Process Framework)

Any Option that is **not** the happy-path Option Code `va` (including initiation Save `va1` on Step `00`). Still a reachable [Route](#route-process-framework) when chosen; not the same as [Unreachable Step](#unreachable-step-process-framework).

## Row

UI layout display name for `BoRow` — one horizontal band of proportional field slots inside a Section (default equal shares via `Weight=1`). Every form field must be a direct child of a Row. See **Weight**.

Related:
- [ui/layout/layout.md](ui/layout/layout.md)
- [ui/layout/sections.md](ui/layout/sections.md)

## Weight

Relative `BoRow` width share for a field (default **1**). Share = Weight ÷ sum of layout-participating Weights. Not a 12-column grid. SSOT: [ui/layout/layout.md](ui/layout/layout.md).

## PreserveLayoutWhenHidden

When `IsHidden` is true on a form field, keep the field's Weight share (`visibility: hidden`) so siblings do not reflow. Default **false** (hidden fields collapse). **Unrelated** to Nested View `PreserveNestedExpansionOnCacheReset`. SSOT: [ui/layout/layout.md](ui/layout/layout.md).

## PreserveNestedExpansionOnCacheReset

`BoGrid` Nested View flag: when true, expand/collapse survives cache `ReplaceAll`. Used with keyword search (`false` while searching) and `NestedExpandedSeedKeys`. **Unrelated** to `PreserveLayoutWhenHidden`. SSOT: [ui/controls/grids.md](ui/controls/grids.md).

## Query-driven retrieval

Org standard: one queryable dataset = one primary retrieval contract; Filter → Sort → Page; typed `BoQuery*`; latest-wins; Top-N dropdowns via `ItemsProvider` when large. [ADR-008](../decisions/ADR-008-query-driven-data-retrieval.md) · [ui/controls/query-driven-retrieval.md](ui/controls/query-driven-retrieval.md).

## FilterCatalog

Preferred name for host EF / app-service distinct filter dropdown sources. Avoid `*FilterOptions` type names (echoes the forbidden companion FilterOptions SP anti-pattern). SSOT: [ui/controls/query-driven-retrieval.md](ui/controls/query-driven-retrieval.md).

## Server QueryMode

`BoGrid` mode where the host loads only the current page into cache and re-queries on filter/sort/page. Select-all = current page only. Default remains Client mode. SSOT: [ui/controls/grids.md](ui/controls/grids.md#server-querymode).

## Example Governance

A UI / query standard is fully implemented only when normative STANDARDS + AI guidance + Gallery working example all exist. SSOT: [ui/example-governance.md](ui/example-governance.md).

## Global (SQL schema)

Process Engine–owned SQL **schema** for all platform Global objects. Process Engine owns the container script and every Global object, including Process Runtime tables and stored procedures and `Global.P_GET_ProcessTable` ([ADR-031](../decisions/ADR-031-schema-ownership-and-current-model-ssot.md) · [ADR-028](../decisions/ADR-028-process-runtime-ownership-process-engine.md)). EAC local reset deploys the Process Engine pack and must not author Global DDL. There is no sequence counter. Distinct from [System (SQL schema)](#system-sql-schema) (catalog / PF metadata). See [ADR-024](../decisions/ADR-024-platform-process-root.md), [ownership-matrix.md](../architecture/process-runtime/ownership-matrix.md), [database.md](database.md).

## System (SQL schema)

EAC-owned SQL schema for platform administration / shared catalog tables (for example `System.EACApplications`). Other apps consume; they do not fork duplicate catalogs. See [database.md](database.md), [architecture/applications/eac.md](../architecture/applications/eac.md).

## UniqueCode

Application technical identifier in the EAC registry; `repositoryName.ToUpperInvariant()` (e.g. repo `breezeon-corp-fin-inv` → `BREEZEON-CORP-FIN-INV`; EAC repo `breezeon-system-admin-eac` → `BREEZEON-breezeon-system-admin-eac`). Distinct from short `Code`. See [naming.md](naming.md), [application-definition.schema.json](ai/application-definition.schema.json), [database.md](database.md).

## Repository naming

Org-owned GitHub repository names are **lowercase kebab-case** only (e.g. `breezeon-system-admin-eac`, `standards`). A leading `breezeon-` prefix is branding/ownership, not required by the naming standard. SSOT: [naming.md](naming.md) § Repositories.

## Runtime Session

Runtime state associated with an actor’s interaction with a BreezeOn application. Distinct from the auth cookie session and from EAC Configuration Session. Approved ownership scopes: Platform, Application, Browser, Browser Tab, Page. SSOT: [session-and-cache/](../architecture/session-and-cache/README.md) · [ADR-033](../decisions/ADR-033-session-and-cache-architecture.md).

## Shared Library

Repository kind that ships reusable code without being a full application (today: `breezeon-system-shared-ui` / `BreezeOn.UI` — RCL + local gallery; no business database; and `breezeon-system-process-engine` / `BreezeOn.ProcessEngine` — Process Runtime + metadata services).

Related:
- [application-model.md](application-model.md)
- [architecture/landscape.md](../architecture/landscape.md)

## STANDARDS

Organization single source of truth repository — standard name `standards` (GitHub legacy: `STANDARDS` / `Breeze-On/standards`): how we work (`docs/`), what exists (`architecture/`), why decisions were made (`decisions/`).

Related:
- [README.md](../README.md)
- [README_AI.md](../README_AI.md)
- [naming.md](naming.md) § Repositories

## Sub Section

UI layout display name for `BoSectionSub` — nested grouping inside a Main Section (different label size and outside margins than Main).

Related:
- [ui/layout/sections.md](ui/layout/sections.md)

## Text Field

UI form control display name for `BoTextField` in `BreezeOn.UI`. Must sit in a Row inside a Section.

Related:
- [ui/controls/forms.md](ui/controls/forms.md)
- [ui/layout/layout.md](ui/layout/layout.md)

## Active (business exclusion)

Content that is in the active business context and may participate in UI, validation, domain state, and persistable state as applicable. Opposite of [Business-excluded](#business-excluded). SSOT: [ADR-030](../decisions/ADR-030-business-exclusion-state-lifecycle.md) · [forms.md](ui/controls/forms.md).

## Business-excluded

Out of the active business context: non-participating in validation; working/domain/cache contributions removed immediately; validation session state (chrome, host `ErrorText`, anchors, failure badges, failed-group indicators) cleared immediately; must not appear in the next Save persistable payload. Storage is unchanged until Save. Not the same as UI-presentation keep-alive hide. SSOT: [ADR-030](../decisions/ADR-030-business-exclusion-state-lifecycle.md) · [forms.md](ui/controls/forms.md).

## Validation session state

Attempt-scoped validation UI and host state for the current edit session: host `ErrorText`, invalid chrome, validation anchors as navigable targets, failure badges, and failed-group / failed-section membership. Cleared immediately when content becomes [Business-excluded](#business-excluded); reactivation starts clean. SSOT: [ADR-030](../decisions/ADR-030-business-exclusion-state-lifecycle.md) · [forms.md](ui/controls/forms.md#business-exclusion-state-lifecycle-locked).

## Reinitialized

Returned to [Active](#active-business-exclusion) after [Business-excluded](#business-excluded) via [Default initialization](#default-initialization) only — never by restoring prior user-entered, loaded, or cached excluded values; validation session state starts clean. SSOT: [ADR-030](../decisions/ADR-030-business-exclusion-state-lifecycle.md).

## Default initialization

Empty values, BD `defaultValue`, generated values, Business Definition defaults, or factory-created defaults applied as if first-time activation. Required path when content is [Reinitialized](#reinitialized). SSOT: [ADR-030](../decisions/ADR-030-business-exclusion-state-lifecycle.md) · [business-definitions.md](business-definitions.md).

## User-entered state

Values produced by user interaction during the current activation of content. Discarded on business exclusion; never auto-restored on same-session reactivation. SSOT: [ADR-030](../decisions/ADR-030-business-exclusion-state-lifecycle.md).

## Domain state

Working-model / domain representation used by validators and orchestration for the active edit session. Business-excluded content must be absent from domain state. SSOT: [ADR-030](../decisions/ADR-030-business-exclusion-state-lifecycle.md).

## Persistable state

Payload written on Save. Must exclude [Business-excluded](#business-excluded) content. Exclusion without Save does not rewrite storage. SSOT: [ADR-030](../decisions/ADR-030-business-exclusion-state-lifecycle.md).

## Business Definitions

Umbrella documentation category for authoritative business artifacts. **Version 1** is UI Business Definitions; future families (workflow, DB mapping, reporting) may be added later under the same umbrella.

Related:
- [business-definitions.md](business-definitions.md)

## UI Business Definition

Permanent JSON artifact defining panel → tab → section → sub-section → row → field hierarchy with semantic stable Codes. Governed content includes **labels**, **display behavior**, **validation rules**, and **user-facing validation messages**. Authoritative SSOT for business-panel UI structure and those concerns. File naming: `{ApplicationCode}.panel-{PanelCode}.ui-business-definition.json`. Changes require **same-change-set** UI BD updates (**Completion Gating** / **Definition of Done**).

Related:
- [business-definitions.md](business-definitions.md)
- [business-definitions/ui-business-definition.schema.json](business-definitions/ui-business-definition.schema.json)

## Working Data State

Browser Tab–scoped in-progress user work prior to persistence (dirty forms, drafts, multi-step workflows, runtime validation). Distinct from data caching. UX expression often via Dirty State. See [state-categories.md](../architecture/session-and-cache/state-categories.md) · [dirty-state.md](ui/patterns/dirty-state.md) · [ADR-033](../decisions/ADR-033-session-and-cache-architecture.md).

## Workflow

Term used informally for application procedures and listed for future domain-modeling coverage. **No organization-wide workflow modeling standard exists yet.** Distinct from future Workflow Business Definitions (not implemented in V1).

Related:
- [architecture/landscape.md](../architecture/landscape.md)
- [domain-modeling.md](domain-modeling.md)
- [business-definitions.md](business-definitions.md)
