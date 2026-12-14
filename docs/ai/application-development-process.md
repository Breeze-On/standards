<!-- Classification: AA; Scope: platform; Domain: Engineering; Capability: AiOnboarding -->
# BreezeOn application-development process

Owner: Documentation

Workflow for creating a new BreezeOn **product application**. This is distinct from **customer-environment onboarding** ([Master Flow](../../runbooks/customer-onboarding-master-flow.md)).

Detail for host wiring, UI, auth, and local SQL lives in the linked standards — this file defines the process order and explains the application-definition schema.

Related: [application-bootstrap-checklist.md](../application-bootstrap-checklist.md) (**authoritative New Application Checklist**) · [application-definition.schema.json](application-definition.schema.json) · [BREEZEON-AI-APPLICATION-ADOPTION.md](BREEZEON-AI-APPLICATION-ADOPTION.md) · [application-model.md](../application-model.md) · [page-development.md](../ui/page-development.md) · [application-branding.md](../ui/shell/application-branding.md) · [application-theme-palette.md](../ui/foundations/application-theme-palette.md) · [local-development-scripts.md](../local-development-scripts.md) · [planning-and-development-agents.md](planning-and-development-agents.md)

**Process narrative SSOT:** this file (`STANDARDS/docs/ai/application-development-process.md`).

**Step 1 input authority:** [application-definition.schema.json](application-definition.schema.json) is authoritative for required inputs, optional inputs, default values, and omission behavior. This markdown is the human-readable explanation. If schema and markdown conflict, **the schema wins**. Markdown must never introduce inputs, defaults, or behaviors absent from the schema.

**UI / composition authority:** New applications are designed from **STANDARDS first** (`docs/ui/`, Product Host Contract), then implemented by **reusing SHARED-UI** `Bo*` components and services. Gallery pages are **illustrative examples only** — useful after SSOT confirmation; they do **not** define standards. If Gallery and STANDARDS disagree, **STANDARDS win** and Gallery must be fixed ([example-governance.md](../ui/example-governance.md)).

---

## Required and optional application inputs

**Agents:** consume [application-definition.schema.json](application-definition.schema.json) **first**. Use the tables below as supporting explanation only.

### Required

| Input | Rule |
| --- | --- |
| Repository Name | GitHub repository name; technical identifier (case as created) |
| UniqueCode | `repositoryName.ToUpperInvariant()` for EAC registry storage — must not diverge from the repository name ([naming.md](../naming.md)) |
| Code | Short business identifier |
| Hosted App Registration Name | Shared customer-environment / BreezeOn-operated registration for hosted hosts (no platform default) |
| Local App Registration Name | Always `BreezeOn-LOCAL` for local development (fixed) |
| Pages | Initial IA (schema default: Home + New Request + Status Report + My Tasks unless overridden) |
| Application Display Name | Human-readable product name — [application-branding.md](../ui/shell/application-branding.md) |

Do not invent alternate technical ids that diverge from the repository name ([naming.md](../naming.md)).

### Optional

| Input | Default when omitted | Package |
| --- | --- | --- |
| Application Logo | `app-logo.svg` (platform/default or product asset) | Application Branding (sole member) |
| Customer Name | `BreezeOn` | Customer Branding |
| Customer Logo | `customer-logo.svg` → generates `nav-logo.svg` + `favicon.svg` | Customer Branding |
| Primary / Secondary / Tertiary Color | All omitted → complete platform-default Light/Dark palettes; if any supplied, all three required (`#RRGGBB`) | Customer Branding |

When optional inputs are omitted (schema `x-breezeon.omissionBehavior`):

- Standard default pages and **standard subtitles** are used ([application-branding.md](../ui/shell/application-branding.md))
- Customer Name defaults to **`BreezeOn`**; expanded nav shows Customer Logo + Customer Name; minimized nav shows Customer Logo only
- Customer Logo defaults to **`customer-logo.svg`**; placement assets `nav-logo.svg` and `favicon.svg` are **generated** from that source (never separate Step 1 inputs)
- Brand colors omitted → complete platform-default Light and Dark palettes; derived roles (hover, pressed, selected, borders, foregrounds, **FocusIndicator**, **OnPrimary**, dark/accessibility variants) are implementation outputs only and are never application-definition fields — [application-theme-palette.md](../ui/foundations/application-theme-palette.md) · [application-theme-palette-governance-checklist.md](../ui/foundations/application-theme-palette-governance-checklist.md)
- Application Branding is **`app-logo.svg` only**; Application Display Name remains a required application-definition field outside both branding packages
- Browser title uses `<Page Title> - <Application Display Name>`

---

## New Application Checklist (authoritative bootstrap artifact)

**SSOT:** [application-bootstrap-checklist.md](../application-bootstrap-checklist.md).

Use this checklist as the **first** validation artifact when creating a new BreezeOn application (planning, Build Locally, and Platform bootstrap completion). It consolidates mandatory application-level requirements; linked SSOTs remain authoritative for detail.

### Checklist governance (mandatory)

Whenever a new or changed standard introduces a **mandatory application-level** requirement for new apps, the author **must** evaluate whether it belongs on the New Application Checklist. If yes, update [application-bootstrap-checklist.md](../application-bootstrap-checklist.md) in the **same change set**. Standards changes that add such requirements are incomplete until that checklist review occurs. Also update **Platform bootstrap completion** below when gate categories change.

---

## Default UX rules (all new apps)

Unless a plan explicitly overrides (encoded in schema defaults / omission behavior; detail in branding SSOT). Checklist rows: [application-bootstrap-checklist.md](../application-bootstrap-checklist.md).

| Rule | Standard |
| --- | --- |
| Home subtitle | **None** (omit header subtitle on Home) |
| Default pages | New Request, Status Report, My Tasks (+ Home) |
| Default page icons | New Request → `AddSquareMultiple`; Status Report → `Dashboard`; My Tasks → `AppsListDetail` (all `BoIcon` Regular / outlined) — [application-branding.md](../ui/shell/application-branding.md) |
| Default subtitles | Reusable platform copy in [application-branding.md](../ui/shell/application-branding.md) |
| Home card description | **Equals** the destination page subtitle (same string / resource key) |
| Home / nav visibility | Show Home cards and left-nav destinations **only** when page-entry authorization would **Allow**; never advertise a denied capability — [page-security-standard.md](../../architecture/authorization/page-security-standard.md) § Visibility parity |
| Browser title | `<Page Title> - <Application Display Name>` via `BoDocumentTitle` |
| Customer Logo assets | Source `customer-logo.svg`; generated `nav-logo.svg` + `favicon.svg` — rename customer uploads to the source name |
| Application Logo | `app-logo.svg` — Application Branding package only |
| Themes | Light and Dark both mandatory; not Step 1–configurable; only `primaryColor` / `secondaryColor` / `tertiaryColor` may be persisted as theme inputs; Primary exact in both modes by default; Tertiary seed → OKLCH theme-derived Light/Dark fills + OnTertiary (never exact dual-mode Tertiary unless platform defaults); FocusIndicator generated from Primary (never an input); Theme-Invariant Brand Surfaces (Home icons) use Primary + OnPrimary in both modes — [application-theme-palette.md](../ui/foundations/application-theme-palette.md) |
| Branding packages | Customer Branding (`customerName`, `customerLogo`, three colors) decoupled from Application Branding (`applicationLogo` only); `applicationDisplayName` outside both |
| Platform display name | **`Breeze On`** for org/Gallery chrome (distinct from Customer Name default `BreezeOn`) |
| Process Request section | **Mandatory baseline** on New Request (and later process Detail/Edit): first tab **Request Details**, first section **Process Request** (Request Number + Initiator + Requested Date) — [process-request-section.md](../ui/patterns/process-request-section.md). Request Number initiation path: `IProcessMetadataResolver` → `IRequestNumberFormatter.FormatInitiationDisplay` (no unset-model / hardcoded prefix). Implementation is **application-owned** (no SHARED-UI package). |
| Initiation experience | **Default**: header Request Details Form (outlined) icon; shell footer Save (`BoButtonVariant.Save` Filled icon) + Submit Primary via `BoPageFooterActions`; no top Actions Save\|Discard — [initiation-experience.md](../ui/patterns/initiation-experience.md) · [page-footer-actions.md](../ui/patterns/page-footer-actions.md) |
| People display | Editable/Disabled: `DisplayText` (`DisplayName (Email)`); Process View fields + header Context Cards + other read-only: `BoFieldReadOnly` / `BoPeopleDisplay` **DisplayName only** (no email) unless requirements **explicitly** deviate; never raw GUID as primary; no People Picker on Process View — [forms.md](../ui/controls/forms.md) |
| Process table | **Mandatory** primary table `{UniqueCode}.Process` with `ProcessId`, `ProcessGUID`, flat fields, and audit columns — [database.md](../database.md) § Process table convention |

---

## Process steps

### Step 1 — Application definition

1. Load [application-definition.schema.json](application-definition.schema.json) for required / optional / defaults / omission behavior.
2. Fill an instance from the user prompt; apply schema defaults for omitted optionals; derive `uniqueCode` from `repositoryName` via `ToUpperInvariant` when not supplied.
3. Ask only for missing **non-defaulted required** fields (`repositoryName`, `uniqueCode`, `code`, `hostedAppRegistrationName`, `applicationDisplayName`).
4. Do not require the user to read this markdown to discover inputs.

Capture the completed instance before planning or coding.

### Step 2 — Implementation planning

Generate a **local-development** roadmap from the inputs and existing standards ([planning-and-development-agents.md](planning-and-development-agents.md)). Anchor validation against [application-bootstrap-checklist.md](../application-bootstrap-checklist.md).

Default plan scope stops when the application can be **built and run locally** and **Platform bootstrap completion** (Step 5) passes, unless the current prompt expands scope.

Include UX Standards Compliance covering Home subtitle omission, card description = page subtitle, Customer vs Application Branding packages, and three-color theme derivation.

**Palette compliance (mandatory during Step 2 design — not bootstrap-only):** verify Focus derives from Primary; Dark Primary equals Light Primary unless a documented AccessibleVariant exists; Theme-Invariant Brand Surfaces preserve identity; no new onboarding fields; no Generated Runtime Roles promoted to inputs; classification A/B/C compliant — [application-theme-palette-governance-checklist.md](../ui/foundations/application-theme-palette-governance-checklist.md).

Plans may be authored under STANDARDS or another planning workspace while the target application repository does not yet exist. Planning does **not** continue as the implementation workspace after Step 3.

### Step 3 — Repository transition (mandatory checkpoint)

**Transition checkpoint:** immediately after the implementation roadmap is **approved**, and **before** local development (**Build Locally**) begins.

Once the roadmap is approved:

1. Create the target application repository if it does not already exist (implementation agent; not a manual prerequisite). Default / ongoing development branch **must** be **`main`** (org `default_repository_branch` is `main`; never `master`) — [security-governance.md](../security-governance.md) § Repository expectations.
2. Move the **implementation conversation / agent workspace** to the **target application repository**.
3. Place or continue the active roadmap under that repository’s `docs/plans/in-progress/` when further plan deltas are needed.
4. Perform all subsequent local-development execution from the application repository context.

**Ownership after transition**

| Concern | Owner |
| --- | --- |
| Process authority (this document + linked standards) | **`standards`** |
| Step 1 input contract | **[application-definition.schema.json](application-definition.schema.json)** |
| Platform host reference | **`breezeon-system-admin-eac`** (EAC; ) |
| Execution workspace (code, local reset, Build Locally) | **Target application repository** (lowercase kebab-case — [naming.md](../naming.md)) |

**Do not** continue application implementation inside STANDARDS or EAC planning conversations after repository ownership is established. Future applications must follow the same transition pattern unless explicitly overridden.

**Validation for Step 3**

- Target repository exists
- Default branch is **`main`**
- Repository ownership for implementation is established
- Implementation context is transferred to that repository
- Further development is expected from the application repository

After Step 3 succeeds, the next expected command is **Build Locally**.

### Step 4 — Local development implementation

The implementation agent, working **in the application repository**, implements the product host so a developer can:

1. Clone the repository (sibling `breezeon-system-shared-ui` for interim `ProjectReference`; legacy folder `breezeon-system-shared-ui` until rename)
2. Copy `.env.example` → `.env` in **this** repo and in EAC; set shared `MSSQL_SA_PASSWORD` and **this** repo’s `AUTHENTICATION__AUTHORITY` / `CLIENTID` / `CLIENTSECRET` (BreezeOn-LOCAL — same values as EAC `.env`, but authored per repo)
3. Run `.\scripts\dev-reset.ps1` (fresh environment): syncs `.env` AUTH → User Secrets, applies product `seed/eac` (including mandatory ADMIN membership), Dual-Host launch
4. Dual-Host day-to-day: EAC `.\scripts\dev-run.ps1` + product `.\scripts\dev-run.ps1` (both stay up; distinct localhost URLs; shared `BreezeOnLocal`)
5. Sign in
6. Navigate the defined pages

Mandatory host contract: [page-development.md](../ui/page-development.md) § Product Host Contract. Branding: [application-branding.md](../ui/shell/application-branding.md). Theme palette: [application-theme-palette.md](../ui/foundations/application-theme-palette.md). Reference host: `breezeon-system-admin-eac`. Shared UI: `BreezeOn.UI`. Local entry: [local-development-scripts.md](../local-development-scripts.md) (`dev-reset.ps1` + `dev-run.ps1` required).

**Palette compliance (mandatory during Step 4 implementation):** before accepting palette-related work, verify Focus derives from Primary; Dark Primary equals Light Primary unless documented AccessibleVariant; Theme-Invariant Brand Surfaces preserve identity; no new onboarding fields; no Generated Runtime Roles promoted to inputs — complete [application-theme-palette-governance-checklist.md](../ui/foundations/application-theme-palette-governance-checklist.md).

Do not fork Identity/Security schemas.

**Mandatory business baseline (all new apps)** — in addition to the IA shell. Full rows: [application-bootstrap-checklist.md](../application-bootstrap-checklist.md).

- [ ] **Process Request** section on New Request: tab **Request Details** (first), section **Process Request** (first), Row 1 Initiator + Requested Date per [process-request-section.md](../ui/patterns/process-request-section.md) (application-owned implementation); initiation footer Save+Submit per [initiation-experience.md](../ui/patterns/initiation-experience.md).
- [ ] **Process View** included unless requirements explicitly exclude it; Status-first non-empty Context Cards (prefer Status+3); Header/Subtitle/Summary/Request Details/History reviewed (Summary first/default; Open Tasks mandatory) — [process-view.md](../ui/patterns/process-view.md).
- [ ] Primary process table `{UniqueCode}.Process` under product `sql/current_model/` with `ProcessId`, `ProcessGUID`, baseline flat fields, and audit columns — [database.md](../database.md) § Process table convention; `docs/db-model.md` in the same change set.
- [ ] Consumer `dev-reset.ps1` applies the app’s own `sql/current_model/` (and `sql/seed/` when present) **after** the EAC subprocess.

**New App Development checklist (EAC-consuming apps)** — all items required:

- [ ] Sibling **`breezeon-system-admin-eac`** checkout is required locally (same parent folder; legacy folder `breezeon-system-admin-eac` until rename); `scripts/dev-reset.ps1` fails fast with a clear error when it is missing.
- [ ] `scripts/dev-reset.ps1` **invokes EAC `scripts\dev-reset.ps1 -SkipLaunch -PlatformOnly` as a subprocess** (EAC owns database drop/recreate, **allowlisted** System + platform schema, required-object smoke, Identity/Security residual, GSA bootstrap — **no** EAC business/reference seed), then applies the app's own business schema if any, then installs **this** repo's complete `seed/eac/` via EAC `seed-product-owned.ps1` (explicit path; required Applications + BusinessEntityTypes + BusinessEntities; fail-fast; no EAC fallback), then launches **EAC + the app** (Dual-Host). It does **not** reimplement EAC platform install/bootstrap ([local-development-scripts.md](../local-development-scripts.md) § Consumer apps and EAC reset). Platform objects come only from EAC platform install after allowlisted deploy — not from app `sql/seed/` or `seed/eac/` ([database.md](../database.md) § EAC Framework Synchronization).
- [ ] `scripts/dev-run.ps1` is present: non-destructive application-only launch; syncs AUTH from **this** repo `.env` → User Secrets; verifies User Secrets / local SQL; does **not** invoke EAC reset, recreate databases, reset Docker, re-apply seed, or stop EAC ([local-development-scripts.md](../local-development-scripts.md)).
- [ ] `.env.example` documents `MSSQL_SA_PASSWORD` + `AUTHENTICATION__AUTHORITY` / `CLIENTID` / `CLIENTSECRET`; `dev-reset` / `dev-run` sync AUTH from this repo’s `.env` into User Secrets before launch ([local-development-standard.md](../architecture/identity-and-authentication/local-development-standard.md) · [`templates/local-sql/.env.example`](../../templates/local-sql/.env.example)).
- [ ] The app repo has a top-level **`seed/eac/`** folder (scaffold creates the folder — **no** `seed/eac/README.md`) holding the app's complete portable EAC configuration (JSON / xlsx) that **this** app's reset installs after `-PlatformOnly` ([data-portability.md](../data-portability.md) § Per-application `seed/eac`; no sibling discovery/merge; no EAC business-data fallback).
- [ ] `seed/eac` includes **required** non-empty `Applications.json`, `BusinessEntityTypes.json`, and `BusinessEntities.json` (templates generate these by default — [`templates/seed-eac/`](../../templates/seed-eac/)).
- [ ] `seed/eac` includes Security Group Members seed granting AttributeCode `ADMIN` to `david.brisson@davidbrisson1997outlook.onmicrosoft.com` ([data-portability.md](../data-portability.md) · [`templates/seed-eac/`](../../templates/seed-eac/)).
- [ ] After platform-only install, the app can recreate its full business state from its own repository alone (no reliance on EAC Business Entity Types, Business Entities, or Applications).
- [ ] No `System.EAC*` SQL configuration or current-state seeds in the app repo (`sql/seed/` is app business / non-EAC data only — [database.md](../database.md) § `seed/eac/`); product reset never consumes EAC business seed.
- [ ] Shared local SQL instance (`breezeon-sql-local` / `BreezeOnLocal`) is used — [local-database.md](../local-database.md).
- [ ] **Dual-Host Runtime (mandatory):** unique ports claimed in the STANDARDS [port registry](../local-development-scripts.md#localhost-port-registry-permanent); concurrent EAC + product documented and demonstrable; no separate local DB / mutual exclusion.
- [ ] **Process Runtime → full ENGINE dependency model:** Client + `ProcessEngine:BaseUrl` + Triple-Host + ENGINE health validation + startup checks; Request Numbers also `ProjectReference` `BreezeOn.ProcessEngine` + `AddBreezeOnProcessEngine` (when/whether/triggers only — do not reimplement GenerateSequence). Library sequence execution does not waive ENGINE for Create, History, or metadata (no subset bypass) — [local-development-scripts.md](../local-development-scripts.md) § Triple-Host Runtime · [generate-sequence.md](../../architecture/process-runtime/contracts/generate-sequence.md).
- [ ] Product `README.md` / `README_AI.md` document the sibling EAC prerequisite, per-repo `.env` AUTH, `seed/eac/` (product-owned apply + default ADMIN UPN), both local scripts, Dual-Host URLs, and shared `BreezeOnLocal`. Process Runtime apps also document ENGINE (`7281`) + BaseUrl.

### Step 5 — Local validation

Verify locally:

- Build (and repo tests if present)
- Authentication against the Local App Registration
- Authorization (page catalog + shared Security)
- Navigation (Home cards + destination routes; card descriptions match page subtitles; Home has no subtitle; **visibility parity** — cards/nav only when page-entry Allow)
- Branding bindings (Application Logo independent; Customer Logo source generates nav + favicon; expanded nav shows Customer Name; browser title format)
- Local bootstrap (including `GLOBAL-SYSTEM-ADMINISTRATORS` when seed tids / bootstrap UPNs are configured)
- Seeding / reset for the product local database path documented in the product README (EAC consumers: EAC platform reset via sibling checkout, then this repo's `seed/eac/` applied explicitly)

Agents stop at the Entra interactive boundary; humans complete authenticated smoke ([ai-agent-governance.md](ai-agent-governance.md)).

**Platform bootstrap completion** (mandatory gate)

This gate is **new-app platform foundation readiness** — distinct from **Application Context Bootstrap** (one Must-consume capability verified inside the gate).

Default Step 2 / Step 4 scope ends when the host can be **built and run locally** **and** this gate passes. **Business feature development must not begin** until the gate passes. Step 6 (hosted) remains separate and authorization-gated.

Platform foundation is complete only when **all** of the following are true (detail stays in the linked SSOTs — do not restate full tables here):

| # | Category | Authority |
| --- | --- | --- |
| 0 | **New Application Checklist** — all applicable rows complete | [application-bootstrap-checklist.md](../application-bootstrap-checklist.md) |
| 1 | **Product Host Contract** satisfied | [page-development.md](../ui/page-development.md) § Product Host Contract |
| 2 | **Platform consumption** — every row in Must consume | [application-model.md](../application-model.md) § Must consume (SHARED-UI, auth, AuthZ, page catalog, Identity/Security schemas, Application Context Bootstrap, Session & Cache Architecture, registry expectation) |
| 2b | **Session & Cache Audit** — approved scopes/storage; Topic 9; Working Data / AE / F5 / multi-tab / logout; cache ownership; lifecycle/event invalidation; startup placement; diagnostics before SLOs | [application-bootstrap-checklist.md](../application-bootstrap-checklist.md) § Session & Cache Audit · [session-and-cache/](../../architecture/session-and-cache/README.md) · [ADR-033](../../decisions/ADR-033-session-and-cache-architecture.md) |
| 3 | **Local host contract** — New App Development checklist complete (per-repo `.env` AUTH sync, Dual-Host, `seed/eac` + mandatory ADMIN UPN) | Step 4 checklist above ([local-development-scripts.md](../local-development-scripts.md), [local-development-standard.md](../../architecture/identity-and-authentication/local-development-standard.md), `seed/eac/`, shared local SQL) |
| 4 | **Local validation** — Step 5 smoke list passed | This step (agents stop at Entra interactive boundary) |
| 5 | **Repo baselines** — thin `README` / `README_AI` / `AGENTS`, Dependabot from templates, **Automatically delete head branches** on (`delete_branch_on_merge`), deploy workflow metadata present | [BREEZEON-AI-APPLICATION-ADOPTION.md](BREEZEON-AI-APPLICATION-ADOPTION.md) Must · [security-governance.md](../security-governance.md); procedures stay in [hosted-deployment.md](../hosted-deployment.md) (Step 6 execution still separate) |
| 6 | **IA shell** — Home + defined destination routes exist as standards-compliant shell pages | [application-branding.md](../ui/shell/application-branding.md) |
| 7 | **Process Request baseline** — Request Details / Process Request section + `{UniqueCode}.Process` table present when the app creates process instances (mandatory for new apps per Default UX rules) | [process-request-section.md](../ui/patterns/process-request-section.md) · [database.md](../database.md) § Process table convention |
| 8 | **Validation UX Audit** — participation, navigate-to-first, navigable blockers, mandatory progression test | [application-bootstrap-checklist.md](../application-bootstrap-checklist.md) § Validation UX Audit · [forms.md](../ui/controls/forms.md) · [ADR-029](../../decisions/ADR-029-validation-participation-and-navigate-to-first-failure.md) · [testing.md](../testing.md) |
| 8b | **Validation Lifecycle Audit** — appear/clear, exclusion validation-state cleanup, clean reinit, ReadOnly prohibition, navigable blockers, generic required message only | [application-bootstrap-checklist.md](../application-bootstrap-checklist.md) § Validation Lifecycle Audit · [forms.md](../ui/controls/forms.md) § Platform standards · [ADR-029](../../decisions/ADR-029-validation-participation-and-navigate-to-first-failure.md) · [ADR-030](../../decisions/ADR-030-business-exclusion-state-lifecycle.md) · [testing.md](../testing.md) |
| 9 | **Business Exclusion Lifecycle Audit** — when the app has conditional business exclusion / N/A: platform clear-on-exclude (values + validation session state), Save-time persist prune, default reinit, lifecycle tests | [application-bootstrap-checklist.md](../application-bootstrap-checklist.md) § Business Exclusion Lifecycle Audit · [forms.md](../ui/controls/forms.md#business-exclusion-state-lifecycle-locked) · [ADR-030](../../decisions/ADR-030-business-exclusion-state-lifecycle.md) · [testing.md](../testing.md) |
| 10 | **UI Smoke Layer 1** — page-catalog page-open smoke under SmokeTest + TestAuth + platform Smoke Test User (ADMIN/GSA seeded local/test-only; product readiness checklist green; local `dotnet test` mandatory) | [application-bootstrap-checklist.md](../application-bootstrap-checklist.md) § UI Smoke Layer 1 · [testing.md](../testing.md) § UI Smoke Layer 1 · [ADR-034](../../decisions/ADR-034-smoke-test-auth-harness.md) |

**Future Validation** items stay **out** of this gate until they are promoted into Must consume or other mandatory product-application rules (including automated CI detection that every Submit path invokes `IBoValidationNavigator` — see ADR-029; automated clear-on-exclude detection — see ADR-030). **UI Smoke Layer 1** is an established, enforced platform standard — mandatory for every product application that ships UI ([testing.md](../testing.md) § UI Smoke Layer 1 · checklist § UI Smoke Layer 1).

### Step 6 — Manual and deployment activities (separate request)

Hosted App Registration validation for the new host, App Service provisioning, redirect URIs, Managed Identity grants, Deploy DEV, and hosted promote are **out of the default Build Locally path**.

Perform Step 6 only when the current prompt explicitly requests it. Procedures: [hosted-deployment.md](../hosted-deployment.md), identity runbooks, [customer-onboarding-authentication.md](../../runbooks/customer-onboarding-authentication.md).

---

## Distinctions for agents

### Classification legend (example vs standard)

| Class | Meaning | Where it lives |
| --- | --- | --- |
| **Reusable BreezeOn standard** | Process order, schema inputs/defaults, linked platform AA | This process + [application-definition.schema.json](application-definition.schema.json) + linked standards |
| **Application-specific input/decision** | One product’s Step 1 instance values | That app’s AA / ENT; schema instance for that app |
| **Illustrative example** | Worked example only — **not** defaults | [examples/application-definition.inv.json](examples/application-definition.inv.json) + section below |

1. **Existing platform standards** — follow; do not restate or redesign (STANDARDS remains process authority)
2. **Application-specific inputs** — authoritative shape in [application-definition.schema.json](application-definition.schema.json); tables above explain
3. **Planning vs execution** — planning may start outside the app repo; after Step 3, execution is only in the application repository
4. **Local agent work** — Steps 4–5 in the application repository; business features only after **Platform bootstrap completion**
5. **Manual / hosted work** — Step 6, only when authorized in the current prompt
6. **Reusable process** — this document + schema; refine only when a new app validates a change. Classify newly approved decisions (`inv-specific` / `application-specific` / `shared-app-dev-standard` / `shared-platform-standard`) per [documentation.md](../documentation.md) § Application-development change classifier; **ask** when class is ambiguous
7. **Schema-first Step 1** — consume the schema first; markdown is supporting documentation only

### Auto-update (anti-drift)

When Step 1 inputs, defaults, or omission behavior change: update **schema first**, then sync this markdown in the **same change set**. Schema wins on conflict. Markdown must not invent inputs/defaults/behaviors absent from the schema.

When a capability becomes **mandatory for new BreezeOn applications**, update **Platform bootstrap completion** (Step 5) **and** evaluate [application-bootstrap-checklist.md](../application-bootstrap-checklist.md) in the **same change set** as the owning AA — typically [application-model.md](../application-model.md) § Must consume and/or [page-development.md](../ui/page-development.md) § Product Host Contract. Detail remains in those SSOTs; the checklist and this gate list categories and links only. **Future Validation** stays out of the gate until promoted. Standards changes that add mandatory new-app requirements are incomplete until the checklist review occurs.

---

## Worked example: INV (illustrative instance)

**Agent banner:** INV values are **not** platform defaults. Do **not** copy `BreezeOn-DEV`, display name, Code, repo ids, or other INV fields into new apps. Durable INV current reality: [`architecture/applications/inv.md`](../../architecture/applications/inv.md). Machine instance: [examples/application-definition.inv.json](examples/application-definition.inv.json).

| Input | Value (INV only) |
| --- | --- |
| Repository Name | `breezeon-corp-fin-inv` |
| UniqueCode | `BREEZEON-CORP-FIN-INV` |
| Code | `INV` |
| Hosted App Registration | `BreezeOn-DEV` |
| Local App Registration | `BreezeOn-LOCAL` |
| Pages | Home, New Request, Status Report, My Tasks |
| Default page icons | `AddSquareMultiple` / `Dashboard` / `AppsListDetail` (Regular) |
| Application Display Name | Invoice Approval Request |
| Customer Name | `BreezeOn` (omitted → schema default) |
| Application Logo / Customer Logo | `app-logo.svg` / `customer-logo.svg` (generates `nav-logo.svg` + `favicon.svg`) |
| Brand colors | Omitted → platform default Light/Dark palettes |

**Repository transition:** execution workspace is [`breezeon-corp-fin-inv`](https://github.com/Breeze-On/breezeon-corp-fin-inv). STANDARDS remains process SSOT; EAC remains the platform reference host.

INV's EAC configuration lives in the INV repo under `seed/eac/` and is applied by INV's local reset (per-repo seed ownership). Active roadmap: application repo `docs/plans/in-progress/`.
