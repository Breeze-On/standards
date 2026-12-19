<!-- Classification: AA; Scope: platform; Domain: Engineering; Capability: ApplicationModel -->
# New Application Checklist

Owner: Architecture / Standards

**Authoritative bootstrap checklist** for every new BreezeOn **product application**. This is the primary validation artifact for platform compliance at application onboarding — for developers, planning agents, and AI implementation agents.

Related process: [application-development-process.md](ai/application-development-process.md) · Step 1 schema: [application-definition.schema.json](ai/application-definition.schema.json) · Adoption: [BREEZEON-AI-APPLICATION-ADOPTION.md](ai/BREEZEON-AI-APPLICATION-ADOPTION.md) · Host contract: [page-development.md](ui/page-development.md) · Initiation: [initiation-experience.md](ui/patterns/initiation-experience.md) · Process Request: [process-request-section.md](ui/patterns/process-request-section.md) · Footer: [page-footer-actions.md](ui/patterns/page-footer-actions.md) · Process View / persistence / history: [process-view.md](ui/patterns/process-view.md) · [process-persistence.md](ui/patterns/process-persistence.md) · [process-history.md](ui/patterns/process-history.md) · Process table: [database.md](database.md) § Process table convention · [ADR-024](../decisions/ADR-024-platform-process-root.md) · [ADR-025](../decisions/ADR-025-process-history.md).

Detail remains in the linked SSOTs. This checklist consolidates **mandatory application-level** requirements into one gate artifact. It does **not** replace Product Host Contract tables, Must-consume rows, or schema Step 1 inputs.

---

## Governance (mandatory)

### Living document

Whenever a new or changed standard introduces a **mandatory application-level** requirement for new BreezeOn applications, the author **must** evaluate whether that requirement belongs in this checklist.

| Outcome | Same-change-set duty |
| --- | --- |
| Belongs on the checklist | Update **this file** in the **same change set** as the owning AA / process gate |
| Does not belong (library-only, Future Validation, single-app) | Document why in the owning AA; do not inflate this checklist |

A standards change that adds a mandatory new-app requirement is **incomplete** until this checklist review has occurred (update or explicit “not applicable” in the owning AA / PR description).

Also update [application-development-process.md](ai/application-development-process.md) § **Platform bootstrap completion** when the gate categories change — [documentation.md](documentation.md) § Anti-drift (Platform bootstrap completion / New Application Checklist).

### Authority for agents

| Audience | Use |
| --- | --- |
| Planning agents | First review before / while drafting new-app roadmaps |
| Development / Build Locally agents | Validate Step 4–5 work against this checklist |
| New developers | Onboarding map into linked SSOTs |
| PR / completion review | Evidence that bootstrap compliance was considered |

**Platform bootstrap completion** (process Step 5) is not satisfied until the applicable rows below are complete (or formally excepted in an approved plan).

---

## Application Foundation

- [ ] GitHub default / ongoing development branch is **`main`** (not `master`) — org `default_repository_branch` is `main`; create with `git init -b main` / `git branch -M main` before first push — [security-governance.md](security-governance.md) § Repository expectations
- [ ] Application registered in EAC (registry / portable `seed/eac/` config as applicable)
- [ ] `UniqueCode` defined (`repositoryName.ToUpperInvariant()` — [naming.md](naming.md) · schema)
- [ ] Navigation entry configured (page catalog + left nav / Home cards)
- [ ] **Visibility parity:** Home cards and left-nav destinations shown **only** when page-entry authorization would **Allow**; denied destinations are hidden (not advertised then Access Denied) — [page-security-standard.md](../architecture/authorization/page-security-standard.md) § Visibility parity · product policy tests lock both sides
- [ ] Security groups configured (app AttributeCodes / membership seeds as required)
- [ ] Seed data configured (`seed/eac/` for EAC config; `sql/seed/` for app business data when needed)
- [ ] **Status Report local process samples (mandatory when Status Report ships):** `sql/seed/` applied by `dev-reset` after `seed/eac` — 15–20 processes, 3–8 Process History rows each, 3–5 child-grid rows each, lookup/calculated variety; not hosted DEV/UAT/PRD — [status-report.md](ui/patterns/status-report.md) § Local process sample seed
- [ ] **Product `seed/eac` triad (mandatory):** non-empty `Applications.json`, `BusinessEntityTypes.json`, `BusinessEntities.json` — product recreates full business state after EAC `-PlatformOnly` with **no** EAC business-data fallback ([data-portability.md](data-portability.md) · [`templates/seed-eac/`](../templates/seed-eac/))
- [ ] **Local ADMIN seed (mandatory):** `seed/eac/SecurityGroupMembersSeeds.json` + `*.security-group-members.json` grants AttributeCode `ADMIN` to `david.brisson@davidbrisson1997outlook.onmicrosoft.com` for each enabled BE (Add Missing) — [data-portability.md](data-portability.md) § Local Docker seed · [`templates/seed-eac/`](../templates/seed-eac/)
- [ ] Local scripts present: `dev-reset.ps1` (orchestrates sibling EAC `-SkipLaunch -PlatformOnly`, product schema, product `seed/eac`, **`sql/seed/` Process samples when Status Report ships**, Dual-Host launch) + `dev-run.ps1` — [local-development-scripts.md](local-development-scripts.md)
- [ ] **`.env` / AUTH contract (mandatory):** gitignored `.env` from [`.env.example`](../templates/local-sql/.env.example) includes `MSSQL_SA_PASSWORD` + `AUTHENTICATION__AUTHORITY` / `CLIENTID` / `CLIENTSECRET`; `dev-reset` and `dev-run` **sync AUTH from this repo’s `.env` into User Secrets** before launch; product does **not** rely on EAC’s `.env` or EAC User Secrets for OIDC — [local-development-standard.md](../architecture/identity-and-authentication/local-development-standard.md)
- [ ] Sibling `breezeon-system-admin-eac` + `breezeon-system-shared-ui` (+ `breezeon-system-process-engine` when Request Number / sequences are in scope) prerequisites documented in product README / README_AI — standard names per [naming.md](naming.md); local folders may still use GitHub legacy names until rename
- [ ] **Dual-Host Runtime (mandatory):** unique localhost ports claimed in the STANDARDS [port registry](local-development-scripts.md#localhost-port-registry-permanent); `launchSettings.json` matches; README + README_AI document concurrent EAC + product URLs and shared `BreezeOnLocal`
- [ ] BreezeOn-LOCAL redirect URIs documented for **EAC and this product** HTTPS ports ([local-development-standard.md](../architecture/identity-and-authentication/local-development-standard.md))
- [ ] Concurrent EAC + product execution demonstrated using only documented `dev-reset` / `dev-run` (no ad-hoc scripts); ports assertable via `standards/scripts/assert-localhost-ports.ps1`
- [ ] Forbidden designs absent: stop-EAC-to-run-product, stop-product-to-run-EAC, separate local DBs, manual config switching between apps, AUTH only in EAC while product `.env` omits `AUTHENTICATION__*`

## Theme / palette

Authority: [application-theme-palette.md](ui/foundations/application-theme-palette.md) · [application-theme-palette-governance-checklist.md](ui/foundations/application-theme-palette-governance-checklist.md)

- [ ] Brand triad registered via Shared UI `BoThemePaletteGenerator` / `BoThemePaletteConfiguration` (or platform defaults when omitted) — **no** app-local palette CSS forks
- [ ] [Color Palette Governance Checklist](ui/foundations/application-theme-palette-governance-checklist.md) completed (identity, focus, consistency, a11y, documentation, agent gates)
- [ ] Custom palette: Primary exact in Light and Dark unless documented AccessibleVariant; FocusIndicator from Primary (no residual platform green focus); Home `BoNavCardStyleHyperlink` Theme-Invariant Brand Surfaces use Primary + OnPrimary in both modes
- [ ] FocusIndicator / OnPrimary / other Generated Runtime Roles were **not** added as Step 1 or host-config inputs

## Pages

- [ ] Home page implemented (`BoNavHub` / Product Host Contract)
- [ ] New Request page implemented
- [ ] Status Report page implemented via SHARED-UI `BoStatusReportPage` + definition; footer **on** with left Export; Filters collapsible Expanded default (default IA unless plan overrides); `{AppSchema}.P_GET_StatusReport` universal signature (`@UserGUID`, `@LanguageCode`) + Keyword contract (display-parity Request Number + Searchable columns + people + formatted lookups via EAC Lookup Projection; no multi-statement CTE) documented in `docs/db-model.md`; **local `sql/seed/` Process samples** (15–20 / history / child grids) — [status-report.md](ui/patterns/status-report.md)
- [ ] My Tasks page implemented (default IA unless plan overrides)
- [ ] Error / Application Error page implemented
- [ ] Access Denied page implemented (`ShowFooter=false` on error surfaces)

## New Request Experience

Authority: [initiation-experience.md](ui/patterns/initiation-experience.md) · [page-footer-actions.md](ui/patterns/page-footer-actions.md) · [shell.md](ui/shell/shell.md)

- [ ] **Request Details** tab (`TAB-001`) exists
- [ ] Request Details is the **first** tab on initiation
- [ ] Request Details uses Fluent **Form** Regular (outlined) icon, Size 16
- [ ] Tabs live in header `BoAppHeader.TabsContent`; body uses matching `BoTabPanels`
- [ ] **Process Request** section exists
- [ ] Initiation: Process Request is the **first** section under Request Details
- [ ] Process View: Process Request is the **first** section under **Process History** (not under Request Details)
- [ ] Shell footer **enabled** on New Request (`BoAppShell.ShowFooter`)
- [ ] **`BoPageFooterActions`** implemented in `BoAppFooter` (no Actions-area Save\|Discard on default initiation)
- [ ] Save uses platform **Save** pattern (`BoButtonVariant.Save`, Filled Save icon, AriaLabel)
- [ ] Submit uses **Primary** pattern
- [ ] PF initiation: Entry Step code **`00`** with option **`va`** (Submit); option **`va1`** (Save) only on step `00` — hide Save when `va1` absent; never infer Save from non-00 `va1`
- [ ] Missing step `00` or `va` → New Request does **not** render (Application Error configuration)
- [ ] Default **Additional Information** tab with Comments (`BoTextArea` 4000) unless app overrides placement — Comments persist on Process History only
- [ ] Option metadata **`response-status`** required on every history-capable PF option

## Process Request Fields

Authority: [process-request-section.md](ui/patterns/process-request-section.md) · [forms.md](ui/controls/forms.md) · [ADR-027](../decisions/ADR-027-request-number-and-sequence-allocation.md)

- [ ] **Request Number** field implemented (**left** of Initiator) — initiation: Disabled `BoTextField`; Process View: `BoFieldReadOnly`; computed; never a persisted column
- [ ] Initiation Request Number calls `IProcessMetadataResolver.ResolveSequenceMetadataAsync` then `IRequestNumberFormatter.FormatInitiationDisplay` (pending Placeholder until `AllTokensSatisfied`; otherwise resolved `sequence-display` + `DRAFT`) — **never** format from unset model `SequenceDisplay` / hardcode an app prefix
- [ ] Initiator field implemented (`BoPeoplePicker`, single, Disabled, not Required)
- [ ] `InitiatorUserGUID` field mapped (persist UserGUID only; Value `"D"` format)
- [ ] Requested Date field implemented (`BoDateField`, Date mode, `DateTime?`, Disabled)
- [ ] `RequestedDate` field mapped
- [ ] Row uses **exactly three** field children (Request Number, Initiator, Requested Date)
- [ ] Initiator auto-population implemented (authenticated user)
- [ ] Requested Date auto-population implemented (current **local** calendar date)
- [ ] People display: editable/Disabled **`DisplayText`** (`DisplayName (Email)`); Process View fields **and** header Context Cards use **`BoPeopleDisplay`** DisplayName only (no email) via **`BoFieldReadOnly`** + batch resolve unless requirements explicitly deviate (never raw GUID as primary label; never `BoPeoplePicker` on Process View) — [forms.md](ui/controls/forms.md) · [process-view.md](ui/patterns/process-view.md)
- [ ] Process View is **in scope** unless requirements explicitly exclude it (mandatory platform pattern)
- [ ] Process View **App Title = `[Request Number] - [Application Name]`**; stacked SubTitle; browser document title = Request Number only — [process-view.md](ui/patterns/process-view.md)
- [ ] Process View Context Cards: **non-empty** (zero cards = fail); **Status first** (`Globe`); preferred Status + 3 business cards; accents via SHARED-UI palette derivation — [process-view.md](ui/patterns/process-view.md)
- [ ] Process View people/lookup hydrate: lookups use BD `displayFormat` parity; people use **`BoPeopleDisplay` DisplayName only** (fields + Context Cards) into `BoFieldReadOnly` — not editable `DisplayText`
- [ ] Architecture review covers Process View Header, Subtitle, Context Cards, Summary, Request Details, Process History
- [ ] Process View tab order **Summary (`TAB-004`) → Request Details (`TAB-001`) → Process History (`TAB-002`)**; Summary is **required, first, and the default landing tab**
- [ ] Process View Summary: three-region layout (LEFT app slot; TOP RIGHT platform **Open Tasks** `SEC-SUMMARY-TASKS`; BOTTOM RIGHT Process History Summary Mode `SEC-SUMMARY-HISTORY`)
- [ ] **Open Tasks is mandatory** and platform-owned — not removed, renamed, replaced, or repurposed (v1: empty ReadOnly grid, page size 2, fixed height, "No items to display", counter 0)
- [ ] Reserved SECs `SEC-SUMMARY-TASKS` / `SEC-SUMMARY-HISTORY` not reused for app content; any deviation documented, justified, and approved before implementation
- [ ] Process View UI BD is **incomplete without the Summary composition** (app content, key fields, KPI/score sections; empty regions declared) — [business-definitions.md](business-definitions.md#process-view-summary-composition-compliance)
- [ ] Read-only empty/null/whitespace values display `-` — [forms.md](ui/controls/forms.md#read-only-empty-values-locked)
- [ ] Process View sections: every `BoSectionMain` / `BoSectionSub` (including grids) is `IsCollapsible="true"` (default Expanded) — [process-view.md](ui/patterns/process-view.md)
- [ ] Process View nested panel workspaces: outer Main + `Layout=Content` + Left `BoSectionSub` **Navigation** (ArrowSplit) + Fill topic Subs (EAC parity; not peer Mains; not bare nav; not ArrowSplit on outer Main) — [process-view.md](ui/patterns/process-view.md) · [panels.md](ui/layout/panels.md)

## Database

Authority: [database.md](database.md) § Process table convention (two-tier) · [ADR-024](../decisions/ADR-024-platform-process-root.md) · [ADR-027](../decisions/ADR-027-request-number-and-sequence-allocation.md) · [ADR-028](../decisions/ADR-028-process-runtime-ownership-process-engine.md) · [ADR-031](../decisions/ADR-031-schema-ownership-and-current-model-ssot.md) · [ownership-matrix.md](../architecture/process-runtime/ownership-matrix.md) · [generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md) · [process-runtime](../architecture/process-runtime/README.md)

- [ ] Platform root: Process Engine owns entire `Global` including `Global.Process` + `Global.P_POST_Process` + `Global.P_GET_ProcessTable` ([ADR-031](../decisions/ADR-031-schema-ownership-and-current-model-ssot.md)); EAC **deploys** the PE pack (consumer does **not** invent these)
- [ ] Process History: Process Engine owns `Global.ProcessHistory` + `P_POST_ProcessHistory` + display-ready `P_GET_ProcessHistoryByProcessGUID` (consumer does **not** invent projection). `CreateProcess` writes the initiation row (`UserGuid`, `StepCode`, `OptionCode`, `Comments`). Do **not** also call `RecordProcessHistory` on that path. Standalone `RecordProcessHistory` remains for later actions.
- [ ] `{UniqueCode}.Process` **extension** table created under product `sql/current_model/`
- [ ] `ProcessId` implemented (`INT IDENTITY` PK) on the extension table
- [ ] `ProcessGUID` on extension is `UNIQUEIDENTIFIER NOT NULL` UNIQUE — value from Process Engine `CreateProcessAsync` / `Global.Process`
- [ ] Required Sequence columns on extension: `SequenceTemplate`, `SequenceDisplay`, `Sequence` — **never** persist `RequestNumber` / `SequenceDigits`
- [ ] GenerateSequence governance: consumer owns **when**, **whether**, and **triggers** only. Call library `IProcessSequenceService` from `AddBreezeOnProcessEngine` (do not reimplement or fork the algorithm, fail message, `DRAFT` rule, or formatter). No `Global.ProcessSequenceCounter`. Call ENGINE `ResolveSequenceMetadata` via the Client. INV is the reference. [generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md) · [ownership-matrix.md](../architecture/process-runtime/ownership-matrix.md)
- [ ] Application **must not mint** `ProcessGUID` (SQL generates on Global create via PE)
- [ ] Create order: ENGINE Client `CreateProcess` (includes initiation history inputs `UserGuid`, `StepCode`, `OptionCode`, `Comments`; do not also `RecordProcessHistory`) → insert `{UniqueCode}.Process` → resolve SequenceTemplate/Display on Save via `ResolveSequenceMetadata` → call `IProcessSequenceService` (when / whether / triggers are the app's; typically after Submit) → commit app work → redirect to Process View (ENGINE opens its own SQL connection — no ambient TX across the HTTP boundary; see [process-persistence.md](ui/patterns/process-persistence.md))
- [ ] Flat fields mapped to extension Process table (baseline: `InitiatorUserGUID`, `RequestedDate`) — **no** Comments column on extension
- [ ] Mandatory audit columns present
- [ ] App scaffolds `sql/current_model/` + regenerated `sql/current_model.sql` on day one (ADR-031; no `current-state.sql`)
- [ ] Consumer `dev-reset.ps1` applies app `sql/current_model.sql` **after** EAC + Process Engine (soft-ref `ProcessGUID` to Global — no cross-owner FK)
- [ ] Process View History tab: Process Request (three fields) + SHARED-UI `BoProcessHistory` (Keyword + Feed|Table) consuming PE-projected columns including `UserGUID` (SHARED-UI display models only; newest-first)

## Architecture

- [ ] Process Request remains **application-owned** (no SHARED-UI `BoProcessRequest` package)
- [ ] **When Request Numbers are in scope — Client + library** (no subset bypass): sibling **`ProjectReference`** to `BreezeOn.ProcessEngine.Client` **and** `BreezeOn.ProcessEngine`; `AddBreezeOnProcessEngine`; `ProcessEngine:BaseUrl` → ENGINE; Triple-Host local DX; ENGINE `/health` validation; ENGINE startup dependency checks. Library GenerateSequence does **not** waive ENGINE for CreateProcess, standalone History, or `ResolveSequenceMetadata` — [local-development-scripts.md](local-development-scripts.md) § Triple-Host · [ADR-026](../decisions/ADR-026-process-engine-and-metadata-framework.md) · [generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md) · [ownership-matrix.md](../architecture/process-runtime/ownership-matrix.md)
- [ ] Sibling checkout `breezeon-system-process-engine`; BreezeOn-LOCAL redirects for ENGINE `https://localhost:7281/signin-oidc` · `signout-callback-oidc` (ENGINE UI / App Registration)
- [ ] `ProcessSequence:Digits` host config (default 4); permanent Variable Codes `sequence-template` / `sequence-display` in AE config (missing → `""`)
- [ ] Save/Submit persistence per [process-persistence.md](ui/patterns/process-persistence.md); Process View is **terminal** ([process-view.md](ui/patterns/process-view.md))
- [ ] No application forks of shared UI controls / chrome (use `Bo*` + tokens)
- [ ] Shared UI standards followed ([ui/overview.md](ui/overview.md) · Product Host Contract)
- [ ] Editable multi-row tabular collections use **`BoGrid` Grid Family** (`InlineEdit` / `RowEdit` + `BoGridCache`) — not custom `@for` + `BoRow` hosts ([grids.md § Product adoption](ui/controls/grids.md#product-adoption-locked))
- [ ] [page-development.md](ui/page-development.md) reviewed for the pages shipped
- [ ] UI designed from **STANDARDS first**, then SHARED-UI; Gallery treated as illustrative only ([example-governance.md](ui/example-governance.md))
- [ ] Must-consume platform capabilities satisfied — [application-model.md](application-model.md)

## Session & Cache Audit

SSOT: [session-and-cache/](../architecture/session-and-cache/README.md) · [ADR-033](../decisions/ADR-033-session-and-cache-architecture.md). Required for every new product app (Platform bootstrap). Checklist rows are challenge prompts — normative rules stay in the AA.

- [ ] State ownership declared (category mapped; cache treated as owned state, not a parallel architecture)
- [ ] Scope closed-set only (Platform / Application / Browser / Browser Tab / Page); Application Context is **not** a scope
- [ ] Storage closed-set only (URL / Browser Memory / Session Storage / Local Storage / Database)
- [ ] Working Data State is Browser Tab–scoped; not a data cache; lost on F5/logout; persist only via explicit business actions
- [ ] Application Context is Browser Tab metadata (URL-derived when present); not Session Scope / architecture layer / security boundary
- [ ] Refresh: URL state survives; non-URL page state does not unless explicitly designed
- [ ] Multi-tab: tabs independent (auth cookie shared at Browser Scope is the exception)
- [ ] Logout clears session/working state; does **not** clear User Preferences
- [ ] Every cache has an approved-scope owner; expiration lifecycle-driven; invalidation event-driven (challenge time-only TTL)
- [ ] Topic 9: product EAC data is query-driven (no product EAC result caches); ADR-020 is not a Topic 9 waiver
- [ ] Startup: auth at Platform Init; authz at Page Init; phases 5–7 defer to ADR-032
- [ ] Diagnostics: major startup milestones instrumented before performance targets

## UI Business Definitions

SSOT: [business-definitions.md](business-definitions.md) · schema [ui-business-definition.schema.json](business-definitions/ui-business-definition.schema.json). **Completion Gating:** not Done until UI BD updates are complete in the **same change set**.

- [ ] UI Business Definition JSON exists under `docs/business-definitions/` for each business panel (at minimum `PanelInitiation` / New Request)
- [ ] File naming: `{ApplicationCode}.panel-{PanelCode}.ui-business-definition.json`
- [ ] Semantic hierarchy Codes (`TAB-*` / `SEC-*` / `ROW-*` / `FIELD-*`) — not label-derived
- [ ] Every node has Code + Label; `displayRules` and `validationRules` separated; `schemaVersion` present
- [ ] Labels, display behavior, and user-facing validation messages are documented in the UI BD
- [ ] Percent / weight fields: `controlIntent` `number-percent` (or `displayRules.isPercent`); BD/`defaultValue` use **UI percent** (`20` not `0.20`); implementation binds **fraction** to `BoNumberField` `IsPercent` — [percentage-standard.md](ui/controls/percentage-standard.md)

## Documentation

- [ ] `docs/db-model.md` updated (Process table current reality)
- [ ] Application `README.md` / `README_AI.md` / `AGENTS.md` updated (thin ENT trio)
- [ ] **Infrastructure naming (when Azure/GitHub infra names are in scope):** `infrastructure-names.manifest.json` present; CI invokes shared infra `tools/naming` validator (declared + omission detection); no local naming forks; never invent Customer Codes — [infra tools/naming](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/tools/naming/README.md)
- [ ] **Application infrastructure configuration:** repo-root `infrastructure.json` present with `customerCode`, `environment`, `applicationUniqueCode`, and `dataOwning` only; validate against the shared infra schema; `dataOwning` means direct SQL access to the shared Customer Environment database — infra [`architecture/deployment.md`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/architecture/deployment.md)
- [ ] Architecture / landscape application AA updated when the app is registered in STANDARDS
- [ ] Standards compliance reviewed (this checklist + Platform bootstrap completion)

## Validation UX Audit

SSOT: [forms.md](ui/controls/forms.md) · [ADR-029](../decisions/ADR-029-validation-participation-and-navigate-to-first-failure.md) · [testing.md](testing.md). Required for every new product app with initiation/progression Submit.

- [ ] Business-hidden fields do not participate in validation (`IsHidden` / unmount + domain prune — not presentation hide)
- [ ] UI-hidden fields continue to participate in validation (keep-alive tabs/panels/collapsed disclosure — never field `IsHidden` for presentation)
- [ ] Failed submit navigates to the first blocking error (`IBoValidationNavigator`) with subtle smooth scroll
- [ ] Mandatory progression test exists (complete mandatory fixture → validator/Submit gate passes)
- [ ] All blocking domain validation errors resolve to a navigable `FieldKey` or `ValidationAnchorKey`
- [ ] Empty-required messages use Shared UI universal `Validation_FieldRequired` (“This field is required”) — never field-label-specific host `ErrorText`
- [ ] Validation chrome clears live when the user corrects the value (UI + domain `ErrorText` recompute after attempt)
- [ ] `ReadOnly` / computed fields never show field-level validation messages; editable sources are painted instead
- [ ] Multi-layer Submit sound: clear domain chrome + re-render before `Validate`; do not gate domain chrome on `fieldsOk`; Phase B cross-field (aggregates) only after Phase A; no `IsPercent` NumberField for aggregates that can exceed 100%; Phase B-only failures toast domain messages not Mandatory Fields — [forms.md § Multi-layer validation](ui/controls/forms.md#multi-layer-validation--shared-ui--domain-locked)
- [ ] Aggregate / cross-field failures prefer `ValidationAnchorKey` (not fake FieldKey ownership) — [forms.md § Navigable blocking validation](ui/controls/forms.md#navigable-blocking-validation-locked)

## Validation Lifecycle Audit

SSOT: [forms.md](ui/controls/forms.md) § Platform standards · Business exclusion lifecycle · [ADR-029](../decisions/ADR-029-validation-participation-and-navigate-to-first-failure.md) · [ADR-030](../decisions/ADR-030-business-exclusion-state-lifecycle.md) · [testing.md](testing.md). Required for every new product app with initiation/progression Submit (peer to Validation UX Audit).

- [ ] Error appears when validation fails
- [ ] Error clears immediately when the condition is resolved
- [ ] Business exclusion removes validation state (chrome, host `ErrorText`, anchors, failure badges, failed-group indicators)
- [ ] Reinitialization starts from a clean validation state
- [ ] Read-only controls never display validation messages
- [ ] All blocking validation errors are navigable (`FieldKey` and/or `ValidationAnchorKey`)
- [ ] Required-field validation uses the platform-standard generic required message (“This field is required” / `Validation_FieldRequired`)
- [ ] No field-label-specific required messages are permitted

See also: [Validation UX Audit](#validation-ux-audit) (participation / navigate-to-first / progression tests) · [Business Exclusion Lifecycle Audit](#business-exclusion-lifecycle-audit) (value clear / Save prune).

## Business Exclusion Lifecycle Audit

SSOT: [forms.md](ui/controls/forms.md#business-exclusion-state-lifecycle-locked) · [ADR-030](../decisions/ADR-030-business-exclusion-state-lifecycle.md) · [testing.md](testing.md) · [business-definitions.md](business-definitions.md). Required for every product app (or change set) with conditional business exclusion / N/A applicability.

Platform owns lifecycle **rules**; applications declare applicability + defaults and may execute transitions in host working-model services (future shared orchestration approved). Applications must not invent alternate exclusion semantics.

- [ ] Business exclusion clears working/domain/session-cache state immediately (not hide-but-retain)
- [ ] Business exclusion clears validation session state immediately (chrome / ErrorText / anchors / badges) — [Validation Lifecycle Audit](#validation-lifecycle-audit)
- [ ] Shared UI `IsHidden` used for business N/A only; host mutates working model (fields do not auto-clear binds)
- [ ] Same-session reactivation uses default initialization only — never restores prior user-entered, loaded, or cached excluded values
- [ ] Before Save: storage unchanged when content becomes excluded mid-edit
- [ ] On Save: business-excluded content absent from persistable payload (cleared/nulled/removed per persistence model)
- [ ] Loaded-record mid-session exclude clears working model immediately; reactivation does not restore previously loaded values
- [ ] Mandatory exclusion lifecycle tests exist ([testing.md](testing.md) § Business exclusion lifecycle)

## UI Smoke Layer 1 (mandatory for product applications that ship UI)

SSOT: [testing.md](testing.md) § UI Smoke Layer 1 · [ADR-034](../decisions/ADR-034-smoke-test-auth-harness.md). Established platform standard — **mandatory for every BreezeOn product application that ships UI**. This checklist is the **product application** readiness path (TestAuth + Smoke Test User). The **SHARED-UI Gallery Host** is required under the same Layer 1 standard but uses the separate Gallery readiness checklist in [testing.md](testing.md) (unauthenticated route list; no TestAuth / Smoke Test User).

- [ ] UI Smoke Layer 1 suite exists (`WebApplicationFactory` + EnvironmentName `SmokeTest` + SHARED-UI TestAuth)
- [ ] Page-catalog routes covered (documented exclusions only for parameterized fixtures / heavy-init pages awaiting stubs)
- [ ] Pass criteria: host starts; route returns success; no unhandled render/`blazor-error` chrome in response
- [ ] TestAuth only via `AddBreezeOnSmokeTestAuthentication` (never hosted DEV/UAT/PRD; never product non-smoke `Program` path)
- [ ] Platform **Smoke Test User** provisioned automatically via local/test seed (`UpsertSmokeTestUser.sql` + ADMIN membership UPN `smoke.test@breezeon.local`) — no manual developer action; never hosted DEV/UAT/PRD
- [ ] Smoke Test User assigned to application **ADMIN** group (AttributeCode `ADMIN`; EAC: `GLOBAL-SYSTEM-ADMINISTRATORS`)
- [ ] Product readiness checklist complete ([testing.md](testing.md) § Readiness checklist — product applications): Smoke Test User, ADMIN membership, TestAuth, seed data, Application Context/setup, route coverage, suite green
- [ ] Local `dotnet test` includes the smoke suite (mandatory enforcement; CI PR gates remain optional per app after stability)

---

## Completion

Mark the application bootstrap **complete** only when all applicable items above are checked (or an approved plan documents an explicit, justified exception). Business feature work beyond the IA / Process Request baseline should wait until [Platform bootstrap completion](ai/application-development-process.md#platform-bootstrap-completion-mandatory-gate) passes.
