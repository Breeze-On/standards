<!-- Classification: AA; Scope: platform; Domain: Engineering; Capability: PlanningDevelopmentAgents -->
# Planning Agent and Development Agent rules

Owner: Documentation

**Scope:** GitHub org **Breeze-On** / namespaces **BreezeOn** — **all** repositories.

**Precedence:** These organization rules **supersede** any repository-specific planning or plan-output behavior unless the current prompt **explicitly** overrides them for that turn.

Related: [documentation.md](../documentation.md) · [ai-agent-governance.md](ai-agent-governance.md) · [ADR-007](../../decisions/ADR-007-ai-agent-operational-boundaries.md)

---

## BreezeOn organization standard

Breeze On follows a **Current-State Documentation** philosophy.

| Artifact | Role |
| --- | --- |
| Permanent documentation (`README*`, `docs/`, `architecture/`, ADRs, standards) | Describes **what currently exists** |
| Implementation plans (`docs/plans/in-progress/`, `docs/plans/implemented/`) | **Temporary** working artifacts |

Repository documentation must describe what currently exists.

Documentation must **not** describe planned, future, speculative, partially implemented, or aspirational behavior as if it were shipped.

Implementation plans are temporary working artifacts.

Standards and documentation are permanent artifacts.

---

## Plan lifecycle folders

The parent folder `docs/plans/` holds lifecycle subfolders only:

| Folder | Holds |
| --- | --- |
| `docs/plans/in-progress/` | New and active plans |
| `docs/plans/implemented/` | Retained completed plans only when retention is justified (`Classification: H`) |

- **New** plans are created under `docs/plans/in-progress/`.
- **Active** plans remain under `docs/plans/in-progress/`.
- **Successfully completed** plans: after knowledge transfer, **prefer delete**. Keep under `docs/plans/implemented/` only when retention is explicitly justified (audit/legal). Do not accumulate closed review corpora or fully transferred feature plans.

Do **not** store plan markdown files directly in the flat parent `docs/plans/` folder.

---

## Planning Agent

The Planning Agent is responsible for:

- Feature planning
- Architecture planning
- Refactoring plans
- Technical design plans
- Migration plans
- Performance plans

### Never render plans in chat

When creating a new implementation plan:

- Write the plan **directly** to a markdown file.
- **Never** render the plan content in chat.
- **Never** provide section previews.
- **Never** provide architecture summaries.
- **Never** provide implementation summaries.
- **Never** provide executive summaries.
- **Never** duplicate the markdown content in chat.

The markdown file itself is the deliverable.

### Chat response format

When a plan is **created**, return **ONLY**:

- Full file path
- File name
- Build Locally action/button (if supported)

Example:

```text
docs/plans/in-progress/security-group-members.md

[Build Locally]
```

No additional content.

When a plan is **updated**, return **ONLY**:

```text
docs/plans/in-progress/security-group-members.md

[Build Locally]
```

### Plan storage

| Lifecycle | Path |
| --- | --- |
| New / active | `docs/plans/in-progress/` |
| Retained after close (exception) | `docs/plans/implemented/` |

Examples:

```text
docs/plans/in-progress/security-group-members.md
docs/plans/in-progress/security-group-members-excel.md
docs/plans/in-progress/data-entity-ordering.md
```

After knowledge transfer, **prefer delete**. Use `docs/plans/implemented/` only when retention is justified.

File names should be descriptive and stable.

### Delta updates only (mandatory)

When updating an existing plan, the Planning Agent **must**:

- Update the existing markdown file **directly**.
- Apply **delta changes only**.
- Preserve existing approved content whenever possible.
- **Not** regenerate the entire plan.
- **Not** rewrite unchanged sections.
- **Not** create V2 plans.
- **Not** create duplicate plan files.

A feature should have a **single** authoritative active plan under `docs/plans/in-progress/`.

This is a **first-class** Planning Agent rule (not optional guidance). Its purpose is to minimize token consumption, plan duplication, Cursor chat verbosity, and large plan rewrites.

### Source of truth

All planning content must live in markdown files.

Chat output is **not** a source of truth.

Planning decisions should persist in files.

### Token optimization

Planning Agents must minimize token consumption.

Requirements:

- Never render large plans in chat.
- Always persist plans directly to files under `docs/plans/in-progress/` (delete after knowledge transfer; retain under `implemented/` only when justified).
- Update existing plans whenever possible.
- **Delta updates only** — see above (mandatory).
- Avoid repeating unchanged sections.
- Avoid regenerating plans that already exist.
- Prefer small targeted updates.

### Current-state documentation rule

Permanent documentation must represent **implemented reality**.

- Do **not** document future behavior.
- Do **not** document planned features.
- Do **not** leave implementation plans referenced inside standards documentation.
- Do **not** leave speculative content in permanent documentation.

### Theme palette compliance (mandatory when branding/theme is in scope)

Before accepting palette-related design, Planning Agents **must** verify ([application-theme-palette.md](../ui/foundations/application-theme-palette.md) · [application-theme-palette-governance-checklist.md](../ui/foundations/application-theme-palette-governance-checklist.md)):

1. Focus derives from Primary (generated FocusIndicator) — never an onboarding/schema/host-config input
2. Dark Primary equals Light Primary unless a documented accessibility exception / AccessibleVariant exists
3. Theme-Invariant Brand Surfaces (Home `BoNavCardStyleHyperlink` icons first) preserve authoritative branding across modes
4. No new onboarding / application-definition fields were introduced for generated roles
5. No Generated Runtime Roles were promoted into configuration inputs or triad peers
6. Palette classification (A/B/C) remains compliant

Anti-patterns that fail the gate: platform-default focus with a custom palette; automatic Dark Primary lighten; theme-specific Home icon branding; expanding onboarding to close generator gaps.

### UX Standards Compliance Review (mandatory peer gate)

For every **UI-bearing** plan, Planning Agents **must** complete a **UX Standards Compliance Review** before development — peer gate to architecture, data, and security. Architecture approval is **not** UX approval.

**Document in the plan (required):**

- Shared UI (`Bo*`) components / services reused
- Gallery examples reviewed **against STANDARDS** (STANDARDS win on conflict — [example-governance.md](../ui/example-governance.md))
- Applicable UX standards ([page-development.md](../ui/page-development.md), [ux-conventions.md](../ui/patterns/ux-conventions.md), control SSOTs)
- **Authorization visibility parity** (when the plan touches Home cards, left-nav destinations, page catalog, or AttributeCode / page-entry policy): Home cards and nav surfaces shown **only** when page-entry would **Allow**; challenge Home cards for denied pages, nav that exposes denied capabilities, and mismatches between entry authz and Home/nav visibility — [page-security-standard.md](../../architecture/authorization/page-security-standard.md) § Visibility parity
- Page Freeze / page lifecycle expectations (`IBoPageLifecycle` profile + binary `MarkStableEnough` ownership; Freeze visibility guarantee; no page Show/Hide/`TryRevealAsync` or “Hide then animate” designs)
- Placeholder strategy
- Navigation-state behavior
- Truncation strategy (prefer default non-wrapping read-only scalars / `IsWrapping=false`; set `IsWrapping=true` only when intentional wrap is required)
- Disabled / read-only behavior
- **Primary scrollports:** any new overflow host that owns a visible vertical scrollbar must adopt **`.bo-scroll`** (or a Shared UI host that applies it) in the same change set — no feature-local `::-webkit-scrollbar` / `scrollbar-*` CSS; inherit platform **edge affordance** — [shell.md § Scrollbar chrome](../ui/shell/shell.md#scrollbar-chrome-locked--boscroll-ssot) · [shell.md § Scroll overflow affordance](../ui/shell/shell.md#scroll-overflow-affordance-locked--boscroll-edge)
- **Scroll workspace / anchored paging / footer spacing:** fill workspaces with scroll + discrete paging use [`.bo-scroll-workspace*`](../ui/layout/scroll-workspace.md) (Status Report is the validation host); pager anchored outside the scrollport; footer owns spacing — exceptions challenged against the documented counterexample list
- **Status Report (when the plan hosts `/status-report`):** `BoStatusReportPage` only; semantic FieldKeys; visible-value Keyword/sort/`@FiltersJson`/export; Lookup Projection LEFT JOIN; universal `@UserGUID`/`@LanguageCode`; QCR/INV are not the reference — [status-report.md](../ui/patterns/status-report.md)
- Intentional deviations with justification
- For any editable multi-row table: a **Selected Shared UI surface** table (`Component`, `Mode`, `Gallery path`, `SSOT`, `Deviations`). Plans that say “grid” without naming `BoGrid` + mode are **incomplete** ([grids.md § Product adoption](../ui/controls/grids.md#product-adoption-locked)).
- **Validation UX Audit** (when the plan includes initiation/progression Submit or mandatory/domain validation): business-vs-UI hidden participation; Submit navigate-to-first (`IBoValidationNavigator`); every blocking error has `FieldKey` or `ValidationAnchorKey`; aggregate failures prefer `ValidationAnchorKey`; mandatory progression test. SSOT: [forms.md](../ui/controls/forms.md) · [ADR-029](../../decisions/ADR-029-validation-participation-and-navigate-to-first-failure.md) · [application-bootstrap-checklist.md](../application-bootstrap-checklist.md).
- **Validation Lifecycle Audit** (when the plan includes initiation/progression Submit or mandatory/domain validation): error appears on fail; clears immediately on resolve; business exclusion removes validation state; reinit starts clean; ReadOnly never shows validation messages; navigable blockers; generic required message only; no label-specific required messages. SSOT: [forms.md](../ui/controls/forms.md) § Platform standards · [application-bootstrap-checklist.md](../application-bootstrap-checklist.md) § Validation Lifecycle Audit · [ADR-029](../../decisions/ADR-029-validation-participation-and-navigate-to-first-failure.md) · [ADR-030](../../decisions/ADR-030-business-exclusion-state-lifecycle.md).
- **Business Exclusion Lifecycle Audit** (when the plan includes conditional business exclusion / N/A applicability): platform clear-on-exclude (values **and** validation session state); Save-time persist prune; default reinit (never restore user/loaded/cache); loaded-record mid-session rules; apps declare applicability/defaults only. SSOT: [forms.md](../ui/controls/forms.md#business-exclusion-state-lifecycle-locked) · [ADR-030](../../decisions/ADR-030-business-exclusion-state-lifecycle.md) · [application-bootstrap-checklist.md](../application-bootstrap-checklist.md).
- **Process View (mandatory unless requirements explicitly exclude it):** assume Process View exists; inherit emerging Process View standards by default; review Header, Subtitle, Context Cards, **Summary** (`TAB-004`; first/default tab; LEFT app slot + platform Open Tasks `SEC-SUMMARY-TASKS` + Process History Summary Mode `SEC-SUMMARY-HISTORY`; Process View UI BD incomplete without Summary composition), Request Details, Process History (+ future mandatory sections); undocumented/unapproved Summary deviation = compliance failure. When requirements are silent on header cards, **automatically propose Status + at least 3** meaningful Context Cards (dates, people/ownership, aggregates, monetary values, operational indicators). Zero Context Cards = **platform compliance failure**. Lookups on Process View use **display-result parity** into `BoFieldReadOnly`. **People** (fields + Context Cards + other read surfaces) use **`BoPeopleDisplay` DisplayName only** (no parenthetical email) unless requirements **explicitly** deviate — not editable `DisplayText`, not People Picker / disabled-editor chrome. Numeric fields: Left outside grids / Right inside grid columns — [process-view.md](../ui/patterns/process-view.md) · [forms.md](../ui/controls/forms.md).

SSOT detail: [ux-conventions.md](../ui/patterns/ux-conventions.md) · [page-development.md](../ui/page-development.md) · [example-governance.md](../ui/example-governance.md) · [process-view.md](../ui/patterns/process-view.md).

### Session & Cache Architecture Review (mandatory peer gate)

For every plan that introduces or changes **runtime state, caches, storage, scope ownership, Application Context usage as state, Working Data / dirty / multi-tab / F5 / logout behavior, or startup phase ordering** relative to auth / authz / AE, Planning Agents **must** complete a **Session & Cache Architecture Review** before development — peer to UX Standards Compliance and Configuration Session Review.

**Trigger (any one):** runtime state containers, caches, TTL, storage location, or scope ownership; Application Context bootstrap / AE as state; Working Data / dirty / multi-tab / F5 / logout runtime behavior; startup phase ordering relative to auth / authz / AE; configuration-session work (also keep Configuration Session Review — Session & Cache is the parent ownership model).

**Does not trigger** for pure UI chrome, labels, or BD-only changes with no state/cache/storage impact.

**Document in the plan (required fields):**

- State categories / containers touched
- Scope owner per container
- Storage location per container
- Working Data vs cache classification
- Application Context usage (if any)
- Refresh / multi-tab / logout behavior
- Cache ownership + invalidation matrix (lifecycle/event vs time-based justification)
- Startup-phase placement impact (if any)
- Diagnostics / milestone instrumentation (if startup path touched)
- Intentional deviations / Pending Validation references

**Governing question:** What state is owned where, what may be cached, and what must be invalidated or discarded on tab close / F5 / logout?

**Acceptable outcome — “no new state/cache”:** Allowed when the plan documents an explicit N/A rationale for the trigger surface. Skipping the review when triggered is non-compliant.

SSOT: [session-and-cache/](../../architecture/session-and-cache/README.md) · [ADR-033](../../decisions/ADR-033-session-and-cache-architecture.md) · [application-bootstrap-checklist.md](../application-bootstrap-checklist.md) § Session & Cache Audit.

Development Agents must refuse undocumented deviations from an approved Session & Cache Architecture Review when implementing triggered work.

### Configuration Session Review (mandatory peer gate)

For every **configuration-heavy** plan (Application Configuration modules, or any future product workspace with circuit-scoped configuration baselines), Planning Agents **must** complete a **Configuration Session Review** before development — peer to Dirty State, UX Standards Compliance, and Session & Cache Architecture Review.

**Trigger:** The plan introduces or changes configuration catalogs, values workspaces, import/export sync, or tabbed configuration surfaces that retain baselines across navigation.

**Document in the plan (required fields):**

- Session Key · Session Lifetime · Cache Segments
- Cache Classification (Always / Conditionally / Never)
- Working Copy vs Baseline ownership · Dirty State interaction
- Cache Invalidation Matrix
- Save · Discard · Import · Export behavior
- Page Freeze interaction · Session rebuild events

**Governing question:** What should be cached, what should not be cached, and when must cache be invalidated?

**Acceptable outcome — “no session cache”:** Allowed only when the plan documents the classification matrix and an explicit Never Cache rationale for every segment. Skipping the review entirely is non-compliant.

SSOT: [configuration-session-cache.md](../../architecture/app-configuration/configuration-session-cache.md) · [ADR-020](../../decisions/ADR-020-configuration-session-cache.md).

Development Agents must refuse undocumented deviations from an approved Configuration Session Review when implementing configuration-heavy work. When both Session & Cache and Configuration Session triggers fire, **both** reviews are required — Configuration Session does not replace Session & Cache, and Session & Cache does not restate ADR-020 field matrices.

### UI Business Definition Review (mandatory peer gate)

For every plan that introduces or changes **business panel** hierarchy, structure, display behavior, labels, validation rules, or user-facing validation messages (panels, tabs, sections, sub-sections, rows, fields), Planning Agents **must** complete a **UI Business Definition Review** before development — peer to UX Standards Compliance.

**Document in the plan (required):**

- UI Business Definition path(s) to create or update under `docs/business-definitions/`
- Semantic hierarchy Codes (`TAB-*` / `SEC-*` / `SUBSEC-*` / `ROW-*` / `FIELD-*`) — **never** label-derived
- Label maps (Code + current Label) for every new/changed node
- Display behavior impacts (`displayRules`: visibility, editability, mandatory/conditional rules)
- Separated `displayRules` and `validationRules` (including `userFacingMessages`)
- Explicit confirmation that excluded concerns (workflow, persistence, DB mappings, stamps, approvals, notifications, automation) are **not** placed in the UI BD
- When percent / weight / allocation / rate fields are in scope: **Business Definition Rule** — BD, plan, requirements, and `defaultValue` use **UI percent** (`20` = 20%; never `0.20` / `1.00`); note that implementation binds/persists **fraction** via `BoNumberField` `IsPercent` — [percentage-standard.md](../ui/controls/percentage-standard.md) · [business-definitions.md](../business-definitions.md) § Percentage fields

SSOT: [business-definitions.md](../business-definitions.md) · [ui-business-definition.schema.json](../business-definitions/ui-business-definition.schema.json).

**Planning Agent duties (UI BD):**

- Create UI Business Definitions when a new business panel is introduced.
- Update UI Business Definitions when hierarchy, structure, display behavior, labels, validation rules, or validation messages change.
- Identify UI Business Definition impacts in plans.
- Include UI Business Definition work in implementation plans.

### UI Smoke Layer 1 (mandatory for product applications that ship UI)

**Established platform standard** — not Emerging, not Future Validation, not pilot-only.

Planning Agents **must** include UI Smoke Layer 1 in product-application / bootstrap plans and refuse plans that omit any of:

- Page-catalog page-open smoke suite under EnvironmentName `SmokeTest`
- SHARED-UI TestAuth only (`AddBreezeOnSmokeTestAuthentication` — never hosted DEV/UAT/PRD; never product `Program.cs`)
- Platform **Smoke Test User** (`BoSmokeTestUserDefaults` / `smoke.test@breezeon.local`) replacing interactive Entra only (no AuthZ/RLS/AE/page-security bypass)
- Automatic local/test seed: Identity upsert + application **ADMIN** membership (EAC: `GLOBAL-SYSTEM-ADMINISTRATORS`) — no manual developer action; never hosted pipelines
- Product readiness checklist from [testing.md](../testing.md) § UI Smoke Layer 1

**SHARED-UI Gallery Host:** required under the same Layer 1 standard via the existing unauthenticated explicit route-list suite (no TestAuth / Smoke Test User). When Gallery left-nav destinations are added, removed, or renamed, plans and implementations must update `GalleryUiSmokeLayer1Tests` and the Gallery coverage/exclusions table in [testing.md](../testing.md) in the **same change set**. Do not treat Gallery as a product-application bootstrap or re-open Gallery as a new adoption initiative.

Do **not** expand Layer 1 into workflow, Submit, E2E, role-permutation testing, or Gallery tab/scenario matrices in plans.

SSOT: [testing.md](../testing.md) § UI Smoke Layer 1 · [ADR-034](../../decisions/ADR-034-smoke-test-auth-harness.md) · [application-bootstrap-checklist.md](../application-bootstrap-checklist.md) § UI Smoke Layer 1.

---

## Development Agent

The Development Agent must integrate with the Planning Agent workflow.

### New product applications — repository transition

For **new BreezeOn product applications**, follow [application-development-process.md](application-development-process.md). Step 1 inputs: consume [application-definition.schema.json](application-definition.schema.json) **first** (markdown is supporting).

**Checkpoint (Step 3):** after the implementation roadmap is approved and **before** Build Locally:

- Create the target application repository if needed
- Move the implementation conversation / agent workspace to that repository
- Continue active plan deltas under that repository’s `docs/plans/in-progress/`
- Do **not** continue application implementation inside STANDARDS or EAC planning conversations after ownership is established

STANDARDS remains process authority. EAC remains the platform reference host. The application repository is the execution workspace.

### Build Locally behavior

When **Build Locally** is executed:

1. Automatically locate the corresponding plan file under `docs/plans/in-progress/` (**in the application repository** after the repository-transition checkpoint for new product apps).
2. Use the plan file as the implementation source.
3. Do **not** request the plan again through chat.
4. Implement directly from the markdown plan.
5. Preserve architecture decisions documented in the plan.
6. For UI work: require the plan’s **UX Standards Compliance** subsection; follow [page-development.md](../ui/page-development.md) and [ux-conventions.md](../ui/patterns/ux-conventions.md).
6a. For Home / nav / page-catalog / AttributeCode work: enforce **visibility parity** — refuse Home cards or nav links that advertise destinations the user cannot enter; Home/nav visibility must match page-entry Allow — [page-security-standard.md](../../architecture/authorization/page-security-standard.md) § Visibility parity.
6b. For theme/branding work: re-validate theme palette compliance (Focus from Primary; exact Dark Primary unless AccessibleVariant; Theme-Invariant Brand Surfaces; triad-only inputs; A/B/C classification) using [application-theme-palette-governance-checklist.md](../ui/foundations/application-theme-palette-governance-checklist.md) before accepting the implementation.
7. For business-panel UI work: require the plan’s **UI Business Definition Review**; update `docs/business-definitions/*.ui-business-definition.json` in the **same change set**; follow [business-definitions.md](../business-definitions.md). **Definition of Done / Completion Gating:** implementation is **not Done** when required UI BDs are missing/outdated or hierarchy/labels/display behavior/validation rules/validation messages drift from the BD.
8. For percent fields: follow [percentage-standard.md](../ui/controls/percentage-standard.md) — convert UI-percent defaults to fraction before bind; never `@bind-Value` a 0–100 property with `IsPercent`; no ad-hoc `%` formatting.
9. Update the plan status throughout implementation if appropriate (delta updates only).

### Before custom UX (reuse first)

Before inventing placeholders, overlays, alignment CSS, Fluent usage, or other custom UX:

1. Confirm no existing Shared UI (`Bo*`) component or documented STANDARDS pattern already solves the problem.
2. Prefer Gallery as the **copy source for library patterns only after** confirming the composition matches STANDARDS ([example-governance.md](../ui/example-governance.md)).
3. If Gallery and STANDARDS disagree, **STANDARDS win** — correct Gallery; do not ship the drifted composition.
4. Refuse undocumented deviations (placeholders, overlays, alignment forks, direct Fluent on product pages).
5. **Editable multi-row tables:** refuse Build Locally on unnamed or custom hosts (`@for` + `BoRow`, Add/Remove-last, host total strips) when `BoGrid` InlineEdit/RowEdit satisfies the requirement. Soft plan wording (“grid”) without a Selected Shared UI surface naming `BoGrid` + mode is incomplete — send back to Planning.
6. **Validation UX:** refuse field `IsHidden` used for tab/panel presentation; non-navigable blocking domain errors; fake FieldKey ownership for aggregates; initiation/progression Submit fail without `IBoValidationNavigator`; missing Validation UX Audit / progression test evidence on new apps — [forms.md](../ui/controls/forms.md) · [ADR-029](../../decisions/ADR-029-validation-participation-and-navigate-to-first-failure.md). (Automated CI detection of navigator invocation remains Future Validation.)

6c. **UI Smoke Layer 1:** mandatory for every product application that ships UI — [testing.md](../testing.md) § UI Smoke Layer 1 · [ADR-034](../../decisions/ADR-034-smoke-test-auth-harness.md). Local `dotnet test` is the mandatory enforcement mechanism; CI PR gates remain optional per app after stability. Refuse product-app plans that omit page-open smoke; catalog route changes update the smoke list in the same change set. TestAuth is SHARED-UI-owned smoke-harness only (never hosted DEV/UAT/PRD). Refuse plans/implementations that omit the platform **Smoke Test User** (`smoke.test@breezeon.local` / `BoSmokeTestUserDefaults`), automatic ADMIN (or EAC GSA) membership seed, local-only Identity upsert, or the product readiness checklist. Never provision Smoke Test User via hosted DEV/UAT/PRD pipelines. Smoke Test User replaces interactive Entra only — no AuthZ/RLS/AE/page-security bypass. Gallery Host: unauthenticated route-list suite only — refuse TestAuth / Smoke Test User on Gallery; Gallery left-nav route changes update `GalleryUiSmokeLayer1Tests` + STANDARDS Gallery coverage in the same change set.
6d. **Validation Lifecycle:** refuse stale chrome / `ErrorText` / badges after business exclusion; refuse ReadOnly field-level validation messages; refuse field-label-specific required messages; refuse missing Validation Lifecycle Audit on new apps with Submit — [forms.md](../ui/controls/forms.md) § Platform standards · [application-bootstrap-checklist.md](../application-bootstrap-checklist.md) § Validation Lifecycle Audit.
7. **Business exclusion lifecycle:** refuse hide-but-retain, app-invented exclusion semantics, Save that persists excluded content, same-session reactivation that restores prior user-entered / loaded / cached excluded values, and exclusion that leaves validation session state behind — [forms.md](../ui/controls/forms.md#business-exclusion-state-lifecycle-locked) · [ADR-030](../../decisions/ADR-030-business-exclusion-state-lifecycle.md). (Automated CI clear-on-exclude detection remains Future Validation.)
8. **Status Report:** refuse custom Status Report pages outside `BoStatusReportPage`; Keyword/sort/`@FiltersJson` on storage columns while the UI shows composed values; Search/Resolve as list projection or people list hydrate; filtering or sorting an already-paged page; omitting `@UserGUID` / `@LanguageCode`; treating QCR or INV as the Status Report reference — [status-report.md](../ui/patterns/status-report.md) · [database.md](../database.md) § Status Report stored procedure implementation.
8a. **Process View layout:** refuse non-collapsible Process View sections; refuse peer `BoSectionMain` “Navigation” + topic/content Mains under a nested Workspace `BoPanelHost`; refuse bare `BoPanelNavigation` (missing `BoSectionSub` **Navigation** + ArrowSplit) or ArrowSplit on the outer Topic Details Main; require `BoPanelHostLayout.Content` + EAC-parity Navigation Sub — [process-view.md](../ui/patterns/process-view.md) · [panels.md](../ui/layout/panels.md#bopanelnavigation-navigator-only).
9. **Session & Cache Architecture:** refuse unapproved ownership scopes or storage locations; product-side EAC query-result caches (Topic 9); treating Application Context as Session Scope / architecture layer / security boundary; time-only invalidation / new TTL caches without approval; treating ADR-012/014/022 process TTL caches as ADR-033-native (validation dispositions **REMOVE** / **REMOVE** / **REFACTOR** — [cache-governance.md](../../architecture/session-and-cache/cache-governance.md) § Architecture Validation Outcomes); classifying ADR-020 as a product cache or non–Working Data category; cross-tab auto-mutation of Tab/Page state; non-URL page state surviving F5 without explicit design; logout that clears User Preferences or fails to clear session/working state; authz placement conflicting with Page Initialization (beyond peer-allowed warm/recheck); numeric SLOs before startup milestone instrumentation; missing Session & Cache Architecture Review / Session & Cache Audit evidence when triggered — [session-and-cache/](../../architecture/session-and-cache/README.md) · [ADR-033](../../decisions/ADR-033-session-and-cache-architecture.md) · [application-bootstrap-checklist.md](../application-bootstrap-checklist.md) § Session & Cache Audit.
9a. **Authorization visibility parity:** refuse Home cards visible for denied page entry; refuse navigation surfaces that expose denied capabilities; refuse mismatches between page-entry authorization and Home/nav visibility (including “show when AE resolved” while AttributeCode would deny) — [page-security-standard.md](../../architecture/authorization/page-security-standard.md) § Visibility parity · [ADR-014](../../decisions/ADR-014-platform-authorization.md).
9b. **Scroll workspace / edge affordance:** refuse new primary scrollports without `.bo-scroll` (chrome + edge affordance); refuse product-local scrollbar or edge-fade CSS; refuse fill workspaces that place discrete pagers inside the scrollport or leave a dead band under the pager without an approved exception; refuse parent padding used as under-footer spacing when [scroll-workspace](../ui/layout/scroll-workspace.md) footer ownership applies — [shell.md](../ui/shell/shell.md) · [scroll-workspace.md](../ui/layout/scroll-workspace.md).

Follow Page Freeze MUST / MUST NOT in [overlays.md](../ui/shell/overlays.md).

### Documentation responsibilities

During implementation, the Development Agent must update all affected documentation.

Examples:

- `README_AI.md`
- `data-portability.md`
- `db-model.md`
- architecture documentation
- standards documentation
- implementation guidance
- developer documentation
- UI Business Definitions (`docs/business-definitions/`) when hierarchy/structure, labels, display behavior, validation rules, or user-facing validation messages change

Documentation updates are part of feature completion.

When catalog-eligible markdown is added, moved, renamed, or deleted (or Domain/Capability banners change), regenerate [`ai-catalog.json`](ai-catalog.json) in the **same change set** via [`scripts/docs/Generate-AiCatalog.ps1`](../../scripts/docs/Generate-AiCatalog.ps1). Do not hand-edit the catalog. SSOT: [`documentation.md`](../documentation.md) § AI documentation catalog.

### Knowledge transfer

Any lasting knowledge discovered during implementation must be transferred from the temporary plan into **permanent** documentation.

Examples:

- New standards
- New architectural patterns
- New conventions
- Reusable implementation approaches
- Data portability standards
- Performance principles
- Security requirements

Permanent knowledge must **not** remain trapped inside plans.

### Plan completion

A plan is only considered completed when **ALL** of the following are true:

- Development completed
- Validation completed
- Documentation updated
- Standards updated where required
- Knowledge transfer completed
- Required UI Business Definitions present and aligned (when the change affects hierarchy, structure, labels, display behavior, validation rules, or user-facing validation messages) — **not Done** until UI BD updates are complete

Implementation alone is **not** sufficient.

### Failed or partial implementations

Never delete a plan merely because implementation started.

If implementation is:

- Failed
- Blocked
- Cancelled
- Partial
- Deferred

The plan must remain under `docs/plans/in-progress/`.

Update status appropriately (delta updates only).

### Implemented plan cleanup

After successful implementation and successful documentation updates, choose **ONE**:

**Option A (preferred)** — Delete the plan if all useful information has been transferred into permanent documentation.

**Option B (exception)** — Move the plan from `docs/plans/in-progress/` to `docs/plans/implemented/` (`Classification: H`) only when retention is explicitly justified (e.g. audit/legal). Example:

```text
docs/plans/in-progress/security-group-members.md
→ docs/plans/implemented/security-group-members.md
```

Do **not** leave implemented plans in `docs/plans/in-progress/`.

Do **not** accumulate stale plans, closed review reports, or transferred feature plans as long-term inventory.

---

## Success criteria

Planning workflow:

```text
Request
→ Plan File Created/Updated under docs/plans/in-progress/
→ Build Locally
→ Implementation
→ Documentation Updated
→ Knowledge Transfer
→ Plan Deleted (preferred) or Moved to docs/plans/implemented/ when retention justified
```

Chat should never become the storage location for implementation plans.

Markdown files are the source of truth for plans.

Documentation is the permanent record.

Plans are temporary working artifacts.

---

## Adoption in product repositories

This document is the **single source of truth**. Product repos must not redefine planning/output behavior.

1. Add a lightweight bootstrap Cursor rule from [`templates/cursor-rules/`](../../templates/cursor-rules/) that points agents here.
2. Create `docs/plans/in-progress/` and `docs/plans/implemented/` — see [`templates/docs-plans/`](../../templates/docs-plans/).
3. Point `README_AI.md` / `AGENTS.md` at this document (thin link only).
