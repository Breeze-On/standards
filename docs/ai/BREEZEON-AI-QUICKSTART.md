<!-- Classification: AN; Scope: platform; Domain: Engineering; Capability: AiOnboarding -->
# BreezeOn AI Quickstart

Owner: Documentation

**Mandatory first read** for every AI agent (Cursor, planning, build, documentation, generation) before any analysis, planning, design, or implementation in a Breeze-On repository.

Goal: understand Breeze On in minutes. Then open **detailed** STANDARDS docs only as needed. Do not re-ingest the entire org corpus by default.

**After this reading order:** route with [`ai-catalog.json`](ai-catalog.json) — Domain → Entry Point → Capability → selected docs (see [`README.md`](README.md) § Catalog-first retrieval).

Current reality only. Summaries point to SSOT — do not invent rules here.

---

## BreezeOn Overview

### Vision

**Purpose-driven software. Process-driven intelligence.**  
One ecosystem, multiple specialized applications, shared platform capability without diluted purpose.

### Goals

- Encode clear objectives in each product (not generic toolkits).
- Share foundations (UI contract, environments, hosted deployment, documentation, ADRs) across apps.
- Keep docs and code synchronized with **what exists today**.

### Architectural philosophy

| Principle | Meaning |
| --- | --- |
| Multi-repo | One repo per application or shared concern ([ADR-001](../../decisions/ADR-001-multi-repository-model.md)) |
| Current reality | Document and build only what is implemented ([documentation.md](../documentation.md)) |
| Decisions recorded | Significant architecture choices are ADRs ([adr.md](../adr.md)) |
| Thin product docs | Product `README_AI` links here; does not duplicate org standards |

### Platform mindset

```text
Application (e.g. EAC)
    -> BreezeOn.UI   (public Bo* API)
        -> Fluent UI Blazor  (internal only)
```

Product pages consume **`Bo*`** only. Fluent is an implementation detail of Shared UI ([ADR-004](../../decisions/ADR-004-breezeon-ui-abstraction-layer.md)). Hosting: Blazor Interactive Server, .NET 10 ([ADR-002](../../decisions/ADR-002-blazor-interactive-server.md)).

---

## Core Rules

1. **Development assistant only** — Analyze, implement locally, document, test locally, recommend. Do **not** push, manage PRs, trigger CI/CD, deploy, change Azure/cloud, manage secrets, or administer repos unless the **current prompt** explicitly authorizes that action. SSOT: [ai-agent-governance.md](ai-agent-governance.md) ([ADR-007](../../decisions/ADR-007-ai-agent-operational-boundaries.md)).
1a. **Planning Agent — plans are files, not chat** — Write new plans only to `docs/plans/in-progress/*.md`. **Never** render plan content, previews, or summaries in chat. After create/update, return **only** the path and `[Build Locally]`. Update existing plans **in place** with **delta updates only** (no full regenerations, no V2/duplicates). SSOT: [planning-and-development-agents.md](planning-and-development-agents.md).
1b. **Development Agent — Build Locally from the plan** — Locate `docs/plans/in-progress/…`, implement from that file, update affected permanent docs, transfer lasting knowledge out of the plan, then move to `docs/plans/implemented/` (or delete if fully transferred). Implementation alone is not Done. Same SSOT.
2. **Reuse before create** — Prefer existing `Bo*` components, tokens, and STANDARDS patterns.
3. **Common UI first** — Layout, shell, nav, home hub, forms: use `BreezeOn.UI`, not ad-hoc chrome. **`BreezeOn.UI` is mandatory** for applications (shell + `Bo*` + auth + authZ + page catalog). Do **not** defer Identity/Auth/AuthZ for new apps ([application-model.md](../application-model.md)).
4. **ADR compliance** — Review `decisions/` before new architecture patterns; update/supersede ADRs in the same change set when decisions change.
5. **Localization required** — No hardcoded user-visible strings; each app owns its `.resx` library ([i18n.md](../ui/foundations/i18n.md)).
6. **Accessibility** — Use shipped `Bo*` chrome and controls; do not invent inaccessible custom widgets when a `Bo*` exists.
7. **Documentation must stay current** — Same change set as code when behavior, setup, schema, or architecture changes.
8. **No direct Fluent UI in applications** — Never import or use `Microsoft.FluentUI.*` on product pages.
8a. **Planning Agent default for queryable datasets** — **One primary retrieval contract per dataset** (rows / `TotalCount` / Nested View children / optional metadata). **Challenge** companion FilterOptions SPs and any secondary contract; require documented rationale; prefer EF / app services for simple catalogs. SSOT: [query-driven-retrieval.md](../ui/controls/query-driven-retrieval.md) · [ADR-008](../../decisions/ADR-008-query-driven-data-retrieval.md).
8b. **Planning Agent default for BoRow sizing / hidden fields** — Assume **`Weight=1`** (equal shares). Use proportional **`Weight`** when a field should be wider/narrower (not a 12-column grid). **`IsHidden` collapses** by default (Weight ignored); set **`PreserveLayoutWhenHidden`** only when alignment / dynamic visibility / multi-row stability requires reserved space. Challenge custom width CSS and unnecessary preserve. SSOT: [layout.md](../ui/layout/layout.md). **Do not confuse** with Nested View **`PreserveNestedExpansionOnCacheReset`** ([grids.md](../ui/controls/grids.md)).
8c. **Example Governance / authority** — **STANDARDS win.** Gallery is illustrative only; it must conform to STANDARDS and never overrides them. A UI / query standard is fully implemented only when **normative STANDARDS + AI guidance + STANDARDS-compliant Gallery example** all exist and **agree**. Challenge docs-only standards. Prefer Gallery as the **copy source after** confirming the SSOT; if Gallery and STANDARDS disagree, follow STANDARDS and fix Gallery. Design apps from STANDARDS first, then reuse SHARED-UI `Bo*` / services. SSOT: [example-governance.md](../ui/example-governance.md).
8d. **Host helpers** — Use **`BoLatestWinsQuery`** for query / FilterCatalog concurrency; **`BoNestedViewKeywordFilter`** for client Nested View keyword Rules 1–3; large dropdowns use **`ItemsProvider`**.
8e. **UX Standards Compliance Review (before development)** — Normative in [planning-and-development-agents.md](planning-and-development-agents.md); detail [ux-conventions.md](../ui/patterns/ux-conventions.md) · [page-development.md](../ui/page-development.md).
8f. **Configuration Session Review (configuration-heavy work)** — Normative in [planning-and-development-agents.md](planning-and-development-agents.md); SSOT [configuration-session-cache.md](../../architecture/app-configuration/configuration-session-cache.md) · [ADR-020](../../decisions/ADR-020-configuration-session-cache.md).
8g. **Validation Summary Adoption Matrix (Save/Commit validation UX)** — Before inventing validation messaging, evaluate Required / Optional / Not Recommended. Field chrome + toast are always required on editable Save/Commit failure; `BoValidationSummary` is **opt-in** (`BoGrid` `ShowValidationSummary` default false) except Adoption Matrix **Required** admin/EAC catalogs. Not host `<ul>` lists; not Import Summary. SSOT: [validation-summary.md](../ui/patterns/validation-summary.md) · [ADR-021](../../decisions/ADR-021-validation-summary-experience.md).
8h. **Validation participation + navigate-to-first + navigable blockers (ADR-029) + multi-layer Submit + Validation Lifecycle** — Business-hidden (`IsHidden` / unmount) must **not** validate; UI-presentation-hidden (keep-alive) **must** still validate — never field `IsHidden` for tabs/panels. Every blocking error needs `FieldKey` or `ValidationAnchorKey` (aggregates prefer **Anchor**; no fake FieldKey ownership). Empty-required message is always Shared UI `Validation_FieldRequired` (“This field is required”) — never field-label-specific host `ErrorText`. Recompute domain chrome on edit so messages clear live; never paint `ReadOnly` fields. **Multi-layer:** Shared UI `Validate` + domain Submit validate; Phase B cross-field only after Phase A; clear domain `ErrorText` + re-render before `Validate` (do not gate domain chrome on `fieldsOk`); display-only percent totals that can exceed 100% use `BoFieldReadOnly` not `IsPercent` NumberField; Phase B-only failures toast domain `userFacingMessages` not Mandatory Fields. **Lifecycle:** business exclusion clears validation session state immediately; reinit starts clean. Navigate-to-first is **Phase 1** (active validation context). Platform non-negotiables: [forms.md § Platform standards](../ui/controls/forms.md#platform-standards-not-application-choices). Plans/PRs include **Validation UX Audit** + **Validation Lifecycle Audit**; mandatory progression tests required. CI navigator / clear-on-exclude detectors remain Future Validation. SSOT: [forms.md](../ui/controls/forms.md) · [ADR-029](../../decisions/ADR-029-validation-participation-and-navigate-to-first-failure.md) · [ADR-030](../../decisions/ADR-030-business-exclusion-state-lifecycle.md) · [percentage-standard.md](../ui/controls/percentage-standard.md) · [application-bootstrap-checklist.md](../application-bootstrap-checklist.md) · [testing.md](../testing.md).
8h. **Dev Agent — reuse before custom UX** — Normative in [planning-and-development-agents.md](planning-and-development-agents.md) § Before custom UX.
8i. **Percentage fields (hard)** — BD / plans / requirements / `defaultValue` use **UI percent only** (`20` = 20%; never `0.20`). `BoNumberField` `IsPercent` binds/persists **fraction**. Convert defaults before bind; no ad-hoc `%` / double `×100`. SSOT: [percentage-standard.md](../ui/controls/percentage-standard.md) · [business-definitions.md](../business-definitions.md) § Percentage fields.
8j. **Business exclusion lifecycle (ADR-030)** — Platform-owned: exclude clears working/domain/session state immediately; Save omits excluded content from persistable payload (storage unchanged until Save); same-session reactivation = default initialization only (never restore user-entered, loaded, or cached excluded values). Apps declare applicability + defaults; may execute transitions in host working-model services; must not invent alternate semantics. Shared UI `IsHidden` does not auto-clear binds. Plans/PRs include **Business Exclusion Lifecycle Audit** when conditional N/A applies. SSOT: [forms.md](../ui/controls/forms.md#business-exclusion-state-lifecycle-locked) · [ADR-030](../../decisions/ADR-030-business-exclusion-state-lifecycle.md) · [application-bootstrap-checklist.md](../application-bootstrap-checklist.md) · [testing.md](../testing.md).
8k. **Process View sections + nested panel host (hard)** — Every Process View `BoSectionMain`/`BoSectionSub` (including `BoGrid` wrappers) must be `IsCollapsible="true"` (default Expanded). Nested Topic Details: outer Main (no ArrowSplit) → `BoPanelHost Layout=Content` → Left `BoSectionSub` **Navigation** + ArrowSplit + `BoPanelNavigation` → Fill keep-alive topic Subs (EAC parity). Refuse peer Navigation/topic Mains, bare nav without Navigation Sub, ArrowSplit on outer Main, or Workspace host under stacked PV sections. SSOT: [process-view.md](../ui/patterns/process-view.md) · [panels.md](../ui/layout/panels.md#bopanelnavigation-navigator-only) · [sections.md](../ui/layout/sections.md#process-view-collapse-locked).
8l. **Status Report (hard for Default-IA Product Applications)** — Host SHARED-UI `BoStatusReportPage` + definition only. Cards default (page size **5**); Table uses BoGrid Filters; no custom Status Report chrome/filter dialogs. `{AppSchema}.P_GET_StatusReport` always includes `@UserGUID` / `@LanguageCode`. Keyword, sort, `@FiltersJson`, and export use **visible** values (composed Request Number FieldKey `RequestNumber` / alias `RequestNumberDisplay`, formatted lookups via EAC Lookup Projection LEFT JOIN, people DisplayName) — never storage `*Code` / `Sequence` while the UI shows composed text. Do not use Search/Resolve as list projection. Do not filter or sort the already-paged page. QCR and INV are **not** the reference. Does **not** apply to EAC, Gallery Host, or Process Engine. SSOT: [status-report.md](../ui/patterns/status-report.md) · [database.md](../database.md) § Status Report stored procedure implementation.
8m. **UI Smoke Layer 1 (hard for every product application that ships UI)** — Established platform standard. Product apps: page-open suite under EnvironmentName `SmokeTest` + SHARED-UI TestAuth + platform Smoke Test User (ADMIN/GSA seeded local/test-only; product readiness checklist). Gallery Host: required unauthenticated explicit route-list suite (no TestAuth) — see [testing.md](../testing.md). Local `dotnet test` is mandatory enforcement; CI PR gates optional per app after stability. Does **not** expand into workflow / Submit / E2E / role-permutation testing. SSOT: [testing.md](../testing.md) § UI Smoke Layer 1 · [ADR-034](../../decisions/ADR-034-smoke-test-auth-harness.md) · [application-bootstrap-checklist.md](../application-bootstrap-checklist.md) § UI Smoke Layer 1.
9. **Hosted Azure SQL MI (data-owning apps) — required packages + warmup** — If the app uses App Service → Azure SQL with `Authentication=Active Directory Managed Identity`, you **MUST** add NuGet **`Microsoft.Data.SqlClient.Extensions.Azure`** (same major/minor as `Microsoft.Data.SqlClient`) **and** register `ActiveDirectoryAuthenticationProvider` before any SQL open (including EF `Database.Migrate()`). Connection string + MI grant alone are **not** enough on SqlClient 7+. Register Identity SQL via SHARED-UI **`AddBreezeOnSqlIdentityConnection`** so platform background SQL/MI warmup runs at process start (do not invent product-specific warmup). SSOT: [hosted-deployment.md](../hosted-deployment.md) § Hosted database connection, [authentication-standard.md](../../architecture/identity-and-authentication/authentication-standard.md) § SQL / Managed Identity connection warmup.
9a. **Infrastructure contracts (hard)** — When the task touches Azure naming, provisioning, or infrastructure identity: follow [`breezeon-system-infrastructure` README_AI](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/README_AI.md) Critical AI enforcement + [`architecture/naming.md`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/architecture/naming.md). Use shared [`tools/naming`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/tools/naming/README.md) (fail-closed). Never invent Customer Codes (explicit provision ≠ admin-approval verification). Never auto-create Azure subscriptions. System-Assigned MI only for app runtime Azure access. **Infrastructure V2** (`GENERATE`/`DROP`) is the Approved target and is **not implemented**; V1 (`ENSURE`/`RECREATE`/`RECREATE_CE`) is current — [ADR-038](../../decisions/ADR-038-infrastructure-v2-provisioning-operations.md) · infra [`architecture/deployment.md`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/architecture/deployment.md). Live Azure infrastructure execution follows infra `architecture/deployment.md` § Live execution boundaries, including the **Cursor agent infrastructure execution freeze** (agents must not run provisioning or live infra-mutating tests until that freeze is explicitly lifted; David triggers live execution). Applicable repos **must** maintain `infrastructure-names.manifest.json` and CI that invokes the shared validator (declared names **and** omission detection). Do not fork naming implementations. Naming CI must **run** and **fail closed**. Mandatory branch protection / required merge checks on private repositories are **Deferred** while BreezeOn operates on GitHub Free — see infra [`docs/enforcement-gaps.md`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/docs/enforcement-gaps.md). Do not claim naming checks are required for merge.

Also: do not invent standards for placeholder areas (broader unit/integration coverage conventions, versioning, domain modeling, observability) that are not yet defined. **UI Smoke Layer 1** and other sections in [testing.md](../testing.md) that are marked established are current standards — do not treat them as Emerging. Dependency vulnerability policy is defined: [security-governance.md](../security-governance.md).

---

## BreezeOn Architecture

High level only. Detail: [`architecture/landscape.md`](../../architecture/landscape.md).

| Kind | Repo (standard name) | Owns |
| --- | --- | --- |
| Governance SSOT | `standards` (legacy GitHub: `STANDARDS`) | Docs, architecture descriptions, ADRs |
| Shared UI | `breezeon-system-shared-ui` (legacy: `breezeon-system-shared-ui`) | `BreezeOn.UI` (UI + **current** auth/authZ services) + Gallery — **mandatory** for apps. Identity/Security **DDL** is EAC. Approved backend-runtime target: `breezeon-system-runtime` / `BreezeOn.Runtime` |
| Shared runtime | `breezeon-system-runtime` | `BreezeOn.Runtime` — approved reusable backend runtime; Topic 2 Key Vault and hosted credential APIs implemented; Topic 3 host alignment pending ([ADR-036](../../decisions/ADR-036-shared-runtime-repository-ownership.md) · [ADR-037](../../decisions/ADR-037-key-vault-consumption-and-authentication-credential-modernization.md)) |
| Application | `breezeon-system-admin-eac` (legacy: `breezeon-system-admin-eac`) | EAC product, SYSADM SQL, DEV deploy metadata (procedures → STANDARDS) |

Repository names are **lowercase kebab-case**; a `breezeon-` prefix is branding, not required ([naming.md](../naming.md)).

**Dependency direction (must preserve):**

```text
Product apps  -->  BreezeOn.UI  -->  Fluent (internal)
standards     <--  link / follow  --  product & Shared UI
```

SHARED-UI does not own EAC business domains or business databases. Identity/Security **DDL** is EAC ([ADR-031](../../decisions/ADR-031-schema-ownership-and-current-model-ssot.md)). SHARED-UI currently ships auth/authZ **services**; approved target for those backend services is `BreezeOn.Runtime`. Apps **must** consume `BreezeOn.UI` and do not own the design-system implementation ([application-model.md](../application-model.md) · [shared-runtime](../../architecture/shared-runtime/README.md)).

---

## Common UI Library

| | |
| --- | --- |
| Repo | `breezeon-system-shared-ui` (GitHub legacy: `Breeze-On/breezeon-system-shared-ui`) |
| Package / project | `BreezeOn.UI` |
| Decision | [ADR-004](../../decisions/ADR-004-breezeon-ui-abstraction-layer.md) |
| UI standards entry | [`docs/ui/overview.md`](../ui/overview.md) |
| Page checklist | [`docs/ui/page-development.md`](../ui/page-development.md) |

**Purpose:** Single public Blazor design-system contract (`Bo*`, tokens, `AddBreezeOnUI`) for all product apps.

**Responsibilities:** Shell chrome, theming, locale/theme cookies, navigation hub, form field chrome, layout primitives (Section / Row / Stack), dialogs/toasts — not EAC business domains or databases.

**Design philosophy:** Option B+ floating cards; locked left nav / header actions / Home hub patterns; dual Light/Dark semantic tokens; Calibri default; Fluent stays internal.

**Approved usage:** `services.AddBreezeOnUI()`; host renders `BoThemeProvider` + `BoProviders`; pages use `Bo*` only; Gallery (`BreezeOn.UI.Gallery`) is the component host reference, not a product glossary (`BoUi` resources are not for EAC).

---

## Application Adoption Pattern

**Canonical reference:** `breezeon-system-admin-eac` (EAC). See also [`BREEZEON-AI-APPLICATION-ADOPTION.md`](BREEZEON-AI-APPLICATION-ADOPTION.md) and [`architecture/applications/eac.md`](../../architecture/applications/eac.md).

| Topic | What to understand |
| --- | --- |
| Why | Prove a product app can adopt Shared UI for shell + nav without Fluent or custom chrome |
| Integration | Sibling `ProjectReference` to `BreezeOn.UI`; `AddBreezeOnUI()`; Fluent + `breezeon-ui.css` + early theme/locale JS in host `App.razor` |
| Layout | `MainLayout` = `BoThemeProvider` → `BoAppShell` → `BoProviders`; per-route `BoAppHeader` titles; footer optional (`ShowFooter`) |
| Home | Locked `BoNavHub` + `BoNavCardStyleHyperlink` (≤4 one-col / 5+ 50/50; equal-height; 2-line desc; density cascade; no custom Home grids/scroll) |
| Localization | App-owned resources (EAC: `EacResources` + `IEacLocalizer`); subscribe to `IBoLocaleService.Changed` |
| Navigation | Left `BoNavPane` / `BoNavLink` + `BoIcon`; URLs match page name (lowercase, hyphenated) |
| Branding | Library logos `_content/BreezeOn.UI/brand/*` (`app-logo.svg`, `customer-logo.svg` → generated `nav-logo.svg` / `favicon.svg`); per-app Home hero under `wwwroot/brand/` |

End-user auth / platform Identity: **[architecture/identity-and-authentication/](../../architecture/identity-and-authentication/README.md)** (ADR-009–011). Shared runtime ownership (current vs target): **[architecture/shared-runtime/](../../architecture/shared-runtime/README.md)**. EAC consumes the **current** Shared UI auth framework; business schema and platform `Identity.*` scripts remain EAC `sql/current_model/`.

---

## Required Components

| Component | Purpose |
| --- | --- |
| `BoThemeProvider` | Emits active theme CSS variables |
| `BoProviders` | Fluent providers + theme/locale bootstrap + dialog/toast hosts |
| `BoAppShell` | Required app chrome: nav + header + body (+ optional footer) |
| `BoNavPane` | Left nav: logos, divider, page links, collapse |
| `BoNavLink` | One nav destination (`Href`, `IconContent`, label) |
| `BoAppHeader` | Per-page `AppTitle` / `Subtitle` + standard header actions |
| `BoThemeSwitch` | Light/Dark toggle (part of locked `BoHeaderActions` order) |
| `BoProfileMenu` | Profile / sign-out chrome (wired through platform authentication framework) |
| `BoNavHub` | Locked Home landing: cards + brand panel; owns distribution/density/fit |

Default header actions order: Theme → Settings → Profile. Details: [`docs/ui/shell/shell.md`](../ui/shell/shell.md).

---

## Local development scripts (agents)

Org standard: [`docs/local-development-scripts.md`](../local-development-scripts.md).

When creating or modifying a BreezeOn application:

1. Ship both `scripts/dev-reset.ps1` and `scripts/dev-run.ps1` (required layout).  
2. Do not invent a custom developer startup workflow (`dev-up` / `dev-down` / one-off start scripts).  
3. Keep README instructions aligned with both scripts.  
4. Keep both scripts updated as development requirements evolve.  
5. Prefer `.\scripts\dev-run.ps1` for routine relaunch; use `.\scripts\dev-reset.ps1` only for destructive recreate.  
6. Dual-Host Runtime (mandatory): claim ports in the STANDARDS registry; EAC + product concurrent on distinct localhost URLs against shared `BreezeOnLocal` — [local-development-scripts.md](../local-development-scripts.md) § Dual-Host Runtime.  
6b. Process Runtime apps: **full ENGINE dependency model** (Client + `ProcessEngine:BaseUrl` + Triple-Host + ENGINE `/health` + startup checks; Request Numbers also `ProjectReference` `BreezeOn.ProcessEngine` + `AddBreezeOnProcessEngine`). Library GenerateSequence does not waive ENGINE for Create, History, or metadata. No subset bypass — [local-development-scripts.md](../local-development-scripts.md) § Triple-Host Runtime · [generate-sequence.md](../../architecture/process-runtime/contracts/generate-sequence.md).  

Autonomous local verification: prefer Dual-Host `dev-run` (EAC + product) when the environment already exists; Process Runtime apps also require ENGINE healthy (`7281`); use product `.\scripts\dev-reset.ps1` for a fresh environment (requires `.env` from `.env.example`).

## Things AI Agents Must Never Do

### Operational boundaries (deny unless current prompt explicitly authorizes)

Full matrix: [ai-agent-governance.md](ai-agent-governance.md).

- Push commits, force push, create/delete branches (except Dependabot merged-head hygiene — [ai-agent-governance.md](ai-agent-governance.md) § Standing exception)
- Create, approve, merge, or close pull requests
- Trigger GitHub Actions, Azure DevOps pipelines, deploy/release workflows, or modify release definitions
- Deploy to any environment or modify Azure / cloud / infrastructure resources
- Create, modify, delete, or rotate secrets, PATs, or permissions
- Modify repository/organization settings, branch protections, CODEOWNERS, or access controls (except enabling `delete_branch_on_merge` under that standing exception)
- Treat prior chats, docs, or inferred urgency as approval for the above (standing Dependabot hygiene exception still applies)
- Continue into publish/deploy after local debugging — diagnostics stay local; then **stop**

### Product / standards boundaries

- Create new architectural or UI patterns without checking STANDARDS / ADRs first
- Use `Microsoft.FluentUI.*` types on product pages
- Duplicate shell, home hub, form chrome, or tokens already in `BreezeOn.UI`
- Hardcode user-visible strings or reuse Gallery `BoUi` as another app’s glossary
- Ignore accepted ADRs or invent conflicting hosting/UI stacks
- Duplicate hosted deploy procedures into product repos (use [`hosted-deployment.md`](../hosted-deployment.md))
- Leave documentation stale after changing behavior, setup, schema, or architecture
- Document planned/future work as if it were current reality
- Dump implementation plans into chat instead of `docs/plans/in-progress/*.md`, create V2/duplicate plans, regenerate entire plans instead of in-place delta updates, or leave completed plans in `docs/plans/in-progress/` after knowledge transfer
- Point routine Development at Azure SQL when local Docker SQL is the org pattern
- Ship a data-owning App Service with MI SQL auth **without** `Microsoft.Data.SqlClient.Extensions.Azure` + `ActiveDirectoryAuthenticationProvider` registration (SqlClient 7+); that crash-loops startup and burns Free F1 into **QuotaExceeded**
- Skip the org local script standard (`scripts/dev-reset.ps1` + `scripts/dev-run.ps1`) or invent alternate startup scripts (`dev-up` / `dev-down` / one-off `start.ps1` / `run-local.ps1`)
- Violate Dual-Host Runtime (stop EAC to run product, reuse another app’s localhost ports, or invent a separate local database)
- For Process Runtime apps: skip ENGINE Client/BaseUrl/Triple-Host/health, stop ENGINE to run the product, claim a capability subset waives the full ENGINE dependency model, `ProjectReference` the Client only when Request Numbers require the library, reimplement GenerateSequence, or treat library sequence execution as a waiver of ENGINE Create/History/metadata
- Hardcode secrets; use `.env` for script config and User Secrets for OIDC credentials ([application-model.md](../application-model.md))
- Add EAC business features into Shared UI (or UI library concerns into EAC)

---

## Quick References

| Topic | Document |
| --- | --- |
| This AI path index | [`docs/ai/README.md`](README.md) |
| AI agent operational boundaries | [`ai-agent-governance.md`](ai-agent-governance.md) · [ADR-007](../../decisions/ADR-007-ai-agent-operational-boundaries.md) |
| Planning / Development Agents | [`planning-and-development-agents.md`](planning-and-development-agents.md) |
| Standards summary (AI) | [`BREEZEON-AI-STANDARDS-SUMMARY.md`](BREEZEON-AI-STANDARDS-SUMMARY.md) |
| App adoption (AI) | [`BREEZEON-AI-APPLICATION-ADOPTION.md`](BREEZEON-AI-APPLICATION-ADOPTION.md) |
| Org agent entry (full) | [`README_AI.md`](../../README_AI.md) |
| Documentation rules | [`docs/documentation.md`](../documentation.md) |
| Landscape | [`architecture/landscape.md`](../../architecture/landscape.md) |
| EAC | [`architecture/applications/eac.md`](../../architecture/applications/eac.md) |
| UI overview | [`docs/ui/overview.md`](../ui/overview.md) |
| Page checklist | [`docs/ui/page-development.md`](../ui/page-development.md) |
| Shell / nav | [`docs/ui/shell/shell.md`](../ui/shell/shell.md), [`navigation.md`](../ui/shell/navigation.md) |
| i18n | [`docs/ui/foundations/i18n.md`](../ui/foundations/i18n.md) |
| Local scripts | [`docs/local-development-scripts.md`](../local-development-scripts.md) |
| Environments | [`docs/environments.md`](../environments.md) |
| Hosted deployment | [`docs/hosted-deployment.md`](../hosted-deployment.md) |
| Review governance / severity | [`review-governance.md`](../review-governance.md) |
| Construct selection (**EAC-scoped**) | [`construct-selection.md`](../../architecture/app-configuration/construct-selection.md) |
| AI authoring contracts (**EAC-scoped**) | [Variables](../../architecture/variables/ai-authoring-contract.md) · [DE](../../architecture/data-entities/ai-authoring-contract.md) · [PF](../../architecture/process-framework/ai-authoring-contract.md) |
| AI analysis contract (**EAC-scoped PF**) | [PF analysis](../../architecture/process-framework/ai-analysis-contract.md) · happy-path Option Code `va` ([PF README](../../architecture/process-framework/README.md)) |
| Dependency / vulns (Phase 1) | [`security-governance.md`](../security-governance.md) |
| Runbooks (OPS index) | [`runbooks/README.md`](../../runbooks/README.md) |
| Templates index | [`templates/`](../../templates/) |
| ADR index | [`decisions/README.md`](../../decisions/README.md) |
| ADR-002 / ADR-004 | Blazor Interactive Server · BreezeOn.UI abstraction |
| Query-driven retrieval | [`query-driven-retrieval.md`](../ui/controls/query-driven-retrieval.md) · [ADR-008](../../decisions/ADR-008-query-driven-data-retrieval.md) |
| Shuffle Card Grid | [`shuffle-card-grid.md`](../ui/controls/shuffle-card-grid.md) |
| Example Governance | [`example-governance.md`](../ui/example-governance.md) |
| BoRow Weight / hidden layout | [`layout.md`](../ui/layout/layout.md) |
| `@FiltersJson` schema | [`database.md`](../database.md#filtersjson-schema) |
| Shared UI agents | [breezeon-system-shared-ui `README_AI.md`](https://github.com/Breeze-On/breezeon-system-shared-ui/blob/main/README_AI.md) |
| EAC agents | [breezeon-system-admin-eac `README_AI.md`](https://github.com/Breeze-On/breezeon-system-admin-eac/blob/main/README_AI.md) |

**Next:** Open [`BREEZEON-AI-STANDARDS-SUMMARY.md`](BREEZEON-AI-STANDARDS-SUMMARY.md) if the task touches standards; open [`BREEZEON-AI-APPLICATION-ADOPTION.md`](BREEZEON-AI-APPLICATION-ADOPTION.md) for UI adoption work; then the product repo’s `README_AI.md`.
