<!-- Classification: AA; Scope: platform; Domain: UI; Capability: PageDevelopment -->
# UI — Page development checklist

Owner: UI

Single-page **implementation checklist** for developers and AI agents creating or modifying Breeze On pages that use `BreezeOn.UI`.

This document does **not** replace detailed standards. It is the authoritative **page-construction checklist** that points to the responsibility docs under `docs/ui/`. Current reality only.

**Authority:** Design from **STANDARDS first**, then implement with SHARED-UI `Bo*` components and services. Gallery demos accelerate composition only after SSOT confirmation; Gallery never overrides STANDARDS ([example-governance.md](example-governance.md)).

**Business panel SSOT:** [business-definitions.md](../business-definitions.md) — UI Business Definitions own hierarchy (semantic Codes), **labels**, **display behavior**, **validation rules**, and **user-facing validation messages**. Host `.resx` is the runtime localization transport and must match the UI BD in the **same change set**. **Completion Gating:** implementation is **not Done** until UI BD updates are complete.

**New application bootstrap** (mandatory app-level gate, distinct from this page checklist): [application-bootstrap-checklist.md](../application-bootstrap-checklist.md).

**Entry / inventory:** [overview.md](overview.md). **Library:** [breezeon-system-shared-ui](https://github.com/Breeze-On/breezeon-system-shared-ui) (`BreezeOn.UI`). **Decision:** [ADR-004](../../decisions/ADR-004-breezeon-ui-abstraction-layer.md).

**Before you build:** pick the page shape in [page-archetypes.md](patterns/page-archetypes.md) (Home / List / Detail-Edit / Workspace / Error / Access Denied). **Parameters, events, and types** come from SHARED-UI [`public-component-api.md`](https://github.com/Breeze-On/breezeon-system-shared-ui/blob/main/docs/public-component-api.md) — do **not** read Razor for API ([parameter-reference.md](controls/parameter-reference.md)). **Working examples (non-authoritative):** [gallery-index.md](gallery-index.md) — confirm against STANDARDS before copying. **How strongly a rule binds:** [normative-tiers.md](foundations/normative-tiers.md) (Tier 1 LOCKED / 2 STANDARD / 3 GUIDANCE).

## Goals

- Improve consistency across applications.
- Reduce AI agent mistakes.
- Centralize page creation guidance.
- Ensure new pages follow Breeze On UI standards.
- Stay useful for both humans and AI agents.

## Product Host Contract (required)

**This section is the AA Product Host Contract** for every BreezeOn application that consumes `BreezeOn.UI`. Do not leave host onboarding spread only across architecture trees — wire the checklist here, then follow deep links for Identity/Auth/AuthZ detail.

### Reference model

| Reference | Role |
| --- | --- |
| **Gallery** (`breezeon-system-shared-ui` `App.razor` + `MainLayout`) | **UI chrome / asset reference only** — providers, shell, CSS/JS inventory. Does **not** demonstrate product authentication or authorization. |
| **EAC** (`breezeon-system-admin-eac` `Program.cs`, `App.razor`, `MainLayout`, `Routes`, page catalog) | **Complete product host reference** — UI + auth + AuthZ + page catalog + Data Protection + Error Message options + app-owned resources. |

### UI host requirements

| Concern | Requirement |
| --- | --- |
| Services | `services.AddBreezeOnUI()` or `AddBreezeOnUI(opts => …)` — registers Fluent internally; `configureTheme` via `IOptions<BoThemeOptions>` ([tokens.md](foundations/tokens.md#theme-options-addbreezeonuiconfiguretheme)); sets Interactive Server `CircuitOptions.DisconnectedCircuitRetentionPeriod` to **10 minutes** |
| Layout | **`BoThemeProvider`** → **`BoAppShell`** (hosts **`BoPageFreezeHost`** before nav/body for Freeze-first first paint, then nav + header + body + optional footer) → **`BoProviders`** (Fluent providers, theme/locale bootstrap, dialog + toast) |
| CSS (in `<head>`) | Fluent bundle CSS + `_content/BreezeOn.UI/breezeon-ui.css` |
| JS (in `<head>`) | **Eight** core scripts in the host-script inventory below; Shuffle optionals when used |

### Host-script inventory (SSOT)

**This table is the single authoritative host-script inventory.** Summaries elsewhere must match it. Do **not** load `bo-toggle.js` (retired).

| Script | Needed for |
| --- | --- |
| `bo-theme-mode.js` | Theme-mode cookie helpers; sets `document.documentElement.dataset.boThemeMode` (+ `color-scheme`) before first paint so `breezeon-ui.css` can paint the correct canvas |
| `bo-branding.js` | Browser Favicon sync (`boBranding.setFavicon`); also applies `<meta name="bo-favicon">` immediately when present |
| `bo-locale.js` | Locale cookie helpers for `bo-culture` / `bo-timezone` |
| `bo-popup.js` | Fixed-position panels for `BoDropDownList`, `BoPeoplePicker`, and `BoDateField` |
| `bo-number-field.js` | **Required for `BoNumberField`** (key filter, focus/blur bridge, display sync) |
| `bo-grid.js` | `BoGrid` truncated-cell hover titles + Add New first-editable focus |
| `bo-dialog.js` | **Required for `BoDialog`** |
| `bo-sliding-selection.js` | **Required for sliding `BoToggle` / `BoTabs` selection** (shared `boSlidingSelection`) |
| `js/lib/sortable.min.js` + `bo-sortable.js` | **Required for `BoShuffleCardGrid`** only |
| `bo-download.js` | **Required for Status Report / `BoExcelDownload`** stream file download |
| `bo-viewport-page-size.js` | **Required for Status Report Table** dynamic page size (`boViewportPageSize`) |

Include **all eight** core `bo-*.js` scripts even if a page does not use every control. Paths: `_content/BreezeOn.UI/js/…`. Load `bo-download.js` + `bo-viewport-page-size.js` when hosting Status Report.

**Component-imported modules are not host scripts.** Shared UI also ships JS under `wwwroot/js/` that components load on demand (for example `bo-nav-hub-fit.js`, `bo-nav-hub-validate.js`, `bo-workflow-success-arrival.js`, `bo-motion-prefs.js`, `bo-clamped-plain-text.js`, `bo-cards-table-mode.js`, `bo-scroll-affordance.js` via `BoScrollAffordanceHost`). Completeness of shipped library JS ≠ this host inventory. Do **not** add those modules to App.razor `<head>`. Inventory: SHARED-UI [`public-component-api.md`](https://github.com/Breeze-On/breezeon-system-shared-ui/blob/main/docs/public-component-api.md) (On-demand / component-imported).

**Cache-busting:** Do **not** append `?v=` (or similar) query strings to Shared UI host scripts in product/Gallery `App.razor`. Script identity is the library file path; cache invalidation follows Shared UI package / ProjectReference updates. Remove any legacy `?v=` attributes when touching host markup.

**Maintenance DoD (same change set):** any host script **addition, removal, or rename** must update:

1. This section (`page-development.md` — SSOT)
2. [`overview.md`](overview.md) Host requirements summary
3. SHARED-UI [`public-component-api.md`](https://github.com/Breeze-On/breezeon-system-shared-ui/blob/main/docs/public-component-api.md) host assets list
4. Gallery `Components/App.razor`
5. EAC `Components/App.razor`
6. ENGINE `Components/App.razor` (`breezeon-system-process-engine` / `BreezeOn.Engine`) when ENGINE UI host is in scope

### Authentication requirements

| Concern | Requirement | Deep SSOT |
| --- | --- | --- |
| Registration | `AddBreezeOnAuthentication(configuration, …)` | [Identity & Authentication](../../architecture/identity-and-authentication/README.md) |
| Config | `AUTHENTICATION__AUTHORITY` / `CLIENTID`; local `CLIENTSECRET` in User Secrets; hosted `KEYVAULT__URI` and CE Key Vault secret | [configuration-standard.md](../../architecture/identity-and-authentication/configuration-standard.md) |
| Identity DB | Register `IBoIdentityConnectionFactory` (e.g. `AddBreezeOnSqlIdentityConnection`) against the shared customer database | [identity-schema-standard.md](../../architecture/identity-and-authentication/identity-schema-standard.md) |
| Middleware | `UseAuthentication()` then `UseAuthorization()` in the host HTTP pipeline (required with Shared UI auth registration) | [authentication-standard.md](../../architecture/identity-and-authentication/authentication-standard.md) |
| Endpoints | `MapBreezeOnAuthentication()` | [authentication-standard.md](../../architecture/identity-and-authentication/authentication-standard.md) |

### Authorization requirements

| Concern | Requirement | Deep SSOT |
| --- | --- | --- |
| Registration | `AddBreezeOnAuthorization(pageCatalog)` with the app’s page definitions | [Authorization](../../architecture/authorization/README.md) |
| Page catalog | Register **every** authenticated route; fail closed on miss | [page-security-standard.md](../../architecture/authorization/page-security-standard.md) |
| Home / nav visibility | Show Home cards and left-nav destinations **only** when page-entry authorization would **Allow**; never advertise a denied capability | [page-security-standard.md](../../architecture/authorization/page-security-standard.md) § Visibility parity |
| Route view | Host authenticated routing through **`BoAuthorizeRouteView`** | Same |
| Required groups | `RequiredGroupCodes` use platform Codes; empty = any authenticated user | Same |

### Product host requirements

| Concern | Requirement | Deep SSOT |
| --- | --- | --- |
| Data Protection | `AddDataProtection().SetApplicationName("<Product>")` (isolate purpose strings per app) | [session-management-standard.md](../../architecture/identity-and-authentication/session-management-standard.md) |
| Startup phases | Auth in Platform Initialization; authz at Page Initialization; Stabilization→Reveal→Interactive per ADR-032 | [application-startup-flow.md](../../architecture/session-and-cache/application-startup-flow.md) · [ADR-033](../../decisions/ADR-033-session-and-cache-architecture.md) |
| Branding options | `Configure<BoBrandingOptions>(…)` — Application Display Name (application-definition), Application Logo, Customer Name, Customer Logo source (generates nav + favicon) | [application-branding.md](shell/application-branding.md) |
| Theme Palette | Optional three brand colors → `BoThemePaletteGenerator` → `Configure<BoThemePaletteConfiguration>(…)` accents; FocusIndicator/OnPrimary generated internally; Theme-Invariant Brand Surfaces on Home icons — [application-theme-palette.md](foundations/application-theme-palette.md) · [application-theme-palette-governance-checklist.md](foundations/application-theme-palette-governance-checklist.md) |
| Error Message options | `Configure<BoErrorMessageOptions>(o => o.ApplicationDisplayName = "…")` after `AddBreezeOnUI` (same Display Name as branding) | [error-messages.md](shell/error-messages.md) |
| Browser title | Each page uses `<BoDocumentTitle PageTitle="…" />` → `<Page Title> - <Application Display Name>` | [application-branding.md](shell/application-branding.md) |
| Browser Favicon | Static `<link rel="icon" … data-bo-favicon="true">` (and optional `<meta name="bo-favicon" content="…">`) in host `App.razor` must use the same URL as `BoBrandingOptions.BrowserFaviconSrc` — do **not** default to `_content/BreezeOn.UI/brand/favicon.svg` unless that is the app’s brand. Include `_content/BreezeOn.UI/js/bo-branding.js` | [application-branding.md](shell/application-branding.md) |
| Access Denied footer | Whenever `BoAccessDenied` is shown (route deny or in-page), **`BoAppShell.ShowFooter = false`** — MUST means implemented on the product host | [error-messages.md](shell/error-messages.md) |
| Localization | Supported cultures `en` / `fr` + `UseRequestLocalization()` | [i18n.md](foundations/i18n.md) |
| App-owned resources | Product `.resx` + locale-aware localizer for **business/glossary** copy; `BoUi` / `IBoUiLocalizer` is the Shared UI **platform chrome** pack (not Gallery-only) — do not duplicate platform chrome keys in the product glossary | [i18n.md](foundations/i18n.md) |

Platform consumption summary: [application-model.md](../application-model.md). Theme-mode early paint: `bo-theme-mode.js` + `breezeon-ui.css` html dataset backgrounds; HTTP cookie restore in `BoThemeModeService` (see [tokens.md](foundations/tokens.md)).

### UI Smoke Layer 1 (required for every product application that ships UI)

Established platform standard. Page-open coverage is driven by the product page catalog (and documented fixtures/exclusions for parameterized or heavy-init routes). Pass criteria, TestAuth, Smoke Test User, and product readiness checklist: [testing.md](../testing.md) § UI Smoke Layer 1 · [ADR-034](../../decisions/ADR-034-smoke-test-auth-harness.md). Catalog route changes update the smoke suite in the same change set. Local `dotnet test` is mandatory enforcement; CI PR gates remain optional per app after stability. The SHARED-UI Gallery Host uses a separate unauthenticated route-list readiness path in the same SSOT (not a product application).

## New page development checklist

Every new or changed Breeze On page should validate the following.

### General

- [ ] Route follows Breeze On route naming: URL path **matches the page name** (lowercase, hyphenated if multi-word) — [navigation.md](shell/navigation.md#route--url-hard-standard).
- [ ] User-visible text uses the **host app’s resource library** — [i18n.md](foundations/i18n.md).
- [ ] No hardcoded labels, titles, toasts, or dialog copy.
- [ ] Uses **`BreezeOn.UI` (`Bo*`)** components only — [overview.md](overview.md).
- [ ] Does **not** import or use `Microsoft.FluentUI.*` types on product pages — [ADR-004](../../decisions/ADR-004-breezeon-ui-abstraction-layer.md).

### Shell

- [ ] Page is hosted within **`BoAppShell`** (Option B floating cards) — [shell.md](shell/shell.md).
- [ ] **Per-page** localized `AppTitle` provided — [shell.md § Header titles](shell/shell.md#header-titles-per-page).
- [ ] `Subtitle` provided when appropriate; empty/whitespace subtitle **omits** the title dash. **Home:** omit subtitle — [application-branding.md](shell/application-branding.md).
- [ ] Header actions remain platform-standard (`BoHeaderActions`: Theme → Settings → Profile) unless the host intentionally overrides `ActionsContent`.
- [ ] Footer behavior follows standards (`ShowFooter`; Home **must** be **false**; Error Message Pages **must** be **false**) — [shell.md](shell/shell.md), [error-messages.md](shell/error-messages.md).
- [ ] Any new **primary scrollport** (`overflow: auto` / `overflow-y: auto` owning a visible vertical bar in shell/card/panel chrome) applies **`.bo-scroll`** on the **same node** as overflow — inherit platform edge affordance; do not invent product or feature-local scrollbar or edge-fade CSS — [shell.md § Scrollbar chrome](shell/shell.md#scrollbar-chrome-locked--boscroll-ssot) · [shell.md § Scroll overflow affordance](shell/shell.md#scroll-overflow-affordance-locked--boscroll-edge).
- [ ] Fill workspaces with scroll + discrete paging use [`.bo-scroll-workspace*`](layout/scroll-workspace.md) (or fill-mode `BoGrid`); pager anchored; footer owns spacing — Status Report is the validation host.
- [ ] Error Message Pages follow the Error Message framework (shared `Bo*` + foundation CSS; no product-specific remediation in shared components; showcase ≡ production) — [error-messages.md](shell/error-messages.md).
- [ ] Branding: Application Branding (`applicationLogo` only) decoupled from Customer Branding (`customerName`, `customerLogo`, three colors); Application Display Name outside both packages; theme inputs only the three brand colors — [application-branding.md](shell/application-branding.md), [application-theme-palette.md](foundations/application-theme-palette.md).
- [ ] Browser title via `BoDocumentTitle` (no hardcoded app name in page-title resources).

### Home pages

When the page is a **Home** (or equivalent landing hub):

- [ ] Uses **`BoNavHub`** (mandatory platform Home standard — consume Shared UI behavior; no app-level layout/density/scroll workarounds).
- [ ] Home cards / destination links appear **only** when page-entry authorization for that destination would **Allow** (no “advertise then Access Denied”) — [page-security-standard.md](../../architecture/authorization/page-security-standard.md) § Visibility parity.
- [ ] Uses **`BoNavCardStyleHyperlink`** for destinations.
- [ ] One card per application destination (internal SPA or external as required).
- [ ] Home **`AppTitle`** = Application Display Name; Home **`Subtitle` omitted**.
- [ ] Each card **Description** equals that destination page’s header **Subtitle** (same resource key / string) — still authored when Ultra Compact / Emergency hide it visually; platform displays max **two lines** (ellipsis); soft guidance: write to fit roughly two lines (no character-count validation).
- [ ] Right-panel asset is **Application Logo** (independent of Customer Logo configuration).
- [ ] Follows the locked Home / navigation hub pattern (≤4 single column ~33/67 panels / 5+ true 50/50 hub panels with 2 card columns, equal-height cards, density cascade, no page/panel/nested scrolling within envelope 1–12) — [shell.md § Home](shell/shell.md#home--navigation-hub-locked-platform-pattern) · [application-branding.md](shell/application-branding.md).
- [ ] Does **not** invent custom dashboard / markdown / Fluent / ad-hoc grid / scroll-wrapper Home layouts unless an approved deviation exists.
- [ ] Does **not** use Section → Row → Field as the Home layout (that composition is for forms).
- [ ] **Automatic via `BoNavHub` — do not reimplement:** layout-readiness Page Freeze + fit-before-reveal, premium entrance, body page-arrival suppress while `.bo-nav-hub` is present — [shell.md § Home Ownership](shell/shell.md#home--navigation-hub-locked-platform-pattern) · [overlays.md](shell/overlays.md) · [motion.md](foundations/motion.md).
- [ ] **Theme-Invariant** Home icon tiles (Primary + OnPrimary in Light and Dark) — do **not** theme-fork icon branding — [application-theme-palette.md](foundations/application-theme-palette.md).

**Per-app only on Home:** card count/routes, localized labels (descriptions tied to page subtitles), card icons (apps pass `BoIcon` Size **32** **Filled**; platform forces Filled if Regular is passed; defaults: New Request `AddSquareMultiple`, Status Report `Dashboard`, My Tasks `AppsListDetail` — [application-branding.md](shell/application-branding.md) · [icons.md](foundations/icons.md)), Application Logo asset, Customer Branding brand colors (derived Theme Palette).

### Status Report (mandatory on Default-IA Product Applications)

Contract: [status-report.md](patterns/status-report.md) · [page-archetypes.md](patterns/page-archetypes.md) · [query-driven-retrieval.md](controls/query-driven-retrieval.md) · [grids.md](controls/grids.md).

- [ ] Host SHARED-UI **`BoStatusReportPage`** with **`BoStatusReportDefinition`** — do **not** fork hierarchy, Filters/Data structure, toggle, pagination, Export footer, Open, or card/table chrome.
- [ ] Arrival readiness owned by SHARED-UI `BoStatusReportPage` (`CompleteHandoffOrRunAsync`): ready **only after** the initial query result is applied to the view model (not chrome-only); exactly one startup query for the resolved Cards/Table mode; hosts do **not** MarkStableEnough around an empty shell; footer **on** with left-aligned Export (`BoStatusReportFooterExport` / `BoStatusReportExportHost` — not `BoPageFooterActions`); Filters Sub **collapsible** Expanded default; Data non-collapsible; route `/status-report`; AuthZ/`REPORT` visibility parity with Home/nav; default sort contract RequestedDate DESC.
- [ ] Report Main hosts Filters Sub + Data Sub (no Actions section); Filters icon `Filter` Regular; Data icon `DataBarVertical` Filled; page nav icon remains `Dashboard`.
- [ ] Filters row: Keyword | Status (disabled V1) | AdditionalFilters* | Cards/Table `BoToggle` (trailing Weight=1); `BoToggle` uses `SelectedToggleKey`/`ToggleRequested` only (never `Value`).
- [ ] Display mode restores platform **CardsTablePreference** (`bo-cards-table-mode`); else **Cards**; Cards page size fixed **5** + [scroll-workspace](layout/scroll-workspace.md) (`.bo-scroll-workspace*` + bottom pager fixed; card region scrolls; footer-owned spacing); Table fill-mode `BoGrid` owns Data section + `ShowFiltersButton` + named **`Columns`**; apps must **not** persist mode locally. Status Report is the platform validation host for scroll workspace.
- [ ] Table mode **fully operational** after host: render, pagination, dynamic page size, Filters beside Data title, sort, Open, empty, Cards↔Table, footer Export in Table — not merely “no crash.”
- [ ] Product `{AppSchema}.P_GET_StatusReport` (Filter → Sort → Page) with **universal** parameters including `@UserGUID` and `@LanguageCode`; Keyword matches **user-visible** searchable fields (composed Request Number per ADR-027, people DisplayName, **formatted** lookup text from EAC Lookup Projection — not `SequenceDisplay` alone, not persisted Code when Description is shown); SQL-expressible calculated columns in the SP; `@FiltersJson` before page; semantic `@SortColumn` FieldKeys; no multi-statement CTE for Count+page; any SP fallback has **same** Keyword coverage via Lookup Projection API (not Search/Resolve); Open Process View in **new tab** (`AE` + `PGUID`) — [status-report.md](patterns/status-report.md) · [database.md § Status Report stored procedure implementation](../database.md#status-report-stored-procedure-implementation). Do **not** treat Gallery or another product as required reading.
- [ ] Excel export via SHARED-UI shell footer — all filtered rows; `DocumentTable` icon; `IBoPageFreezeService.RunAsync`; filename `Status Report - {AppName} - {UserLocalDate}.xlsx`; worksheet `Data`.
- [ ] Local `sql/seed/` Process samples on `dev-reset` (15–20 processes, 3–8 history rows each, 3–5 child-grid rows each) so Keyword/sort/page/export/Process View are exercisable — [status-report.md](patterns/status-report.md) § Local process sample seed. Empty local data is not Done.
- [ ] UI BD under `docs/business-definitions/` when hierarchy/labels/display change — [business-definitions.md](../business-definitions.md).

### Process Request / initiation (mandatory on New Request / process Detail-Edit)

Contract: [process-request-section.md](patterns/process-request-section.md) · [initiation-experience.md](patterns/initiation-experience.md) · [page-footer-actions.md](patterns/page-footer-actions.md) · [process-persistence.md](patterns/process-persistence.md) · [process-view.md](patterns/process-view.md). Schema: [database.md](../database.md) § Process table convention (two-tier / `Global.Process`) · [ADR-024](../../decisions/ADR-024-platform-process-root.md). New-app validation: [application-bootstrap-checklist.md](../application-bootstrap-checklist.md).

- [ ] **Initiation** first tab is **Request Details** (`TAB-001`) with Fluent **Form** Regular (outlined) icon; first section is **Process Request**. (Process View is different: **Summary** (`TAB-004`) first/default — see Process View items below.)
- [ ] Header `TabsContent`: Request Details Form outlined icon; body `BoTabPanels` bound to the same tab key.
- [ ] Row 1: **Initiator** (`BoPeoplePicker`, single, Disabled, not Required, auto-populated; display `DisplayName (Email)`) + **Requested Date** (`BoDateField` Date mode, Disabled, auto-populated).
- [ ] Shell footer **on** with `BoPageFooterActions` (Save `BoButtonVariant.Save` Filled icon + Submit Primary); no top Actions Save\|Discard on default initiation.
- [ ] Implementation of the Process Request **section** is **application-owned** (no SHARED-UI Process Request package).
- [ ] Persistence: Process Engine `CreateProcessAsync` (includes initiation history — do not also `RecordProcessHistory`) then `{UniqueCode}.Process` extension (no app-minted `ProcessGUID`); application GenerateSequence per [generate-sequence-capability.md](../../architecture/process-runtime/generate-sequence-capability.md); honest handoff freeze (no presentation floor); redirect via `NavigateToProcessViewAfterWorkflowSuccess` — [process-persistence.md](patterns/process-persistence.md) · [ADR-028](../../decisions/ADR-028-process-runtime-ownership-process-engine.md) · [ADR-032](../../decisions/ADR-032-stability-first-loading.md).
- [ ] Process View is in scope unless requirements explicitly exclude it; hydrate / terminal rules followed; host `BoProcessViewArrival` + `IBoPageLifecycle` (`BoRevealProfile.WorkflowSuccess`) for workflow-success arrival — [process-view.md](patterns/process-view.md) · [motion.md](foundations/motion.md#workflow-success-arrival-process-view-only).
- [ ] Process View header: `TitleLayout=Stacked`; AppTitle = `[Request Number] - [Application Name]`; contextual SubTitle; **non-empty** Context Cards (Status first + preferred Status+3) via SHARED-UI (`BoContextCards` / `BoCardContext`); browser document title = Request Number only — [process-view.md](patterns/process-view.md) · [shell.md](shell/shell.md#header-titles-per-page).
- [ ] Process View people/lookups use `BoFieldReadOnly` with shared resolve; lookups = BD `displayFormat` parity; people = `BoPeopleDisplay` DisplayName only (including Context Cards; no email unless requirements explicitly deviate; no People Picker on Process View) — [forms.md](controls/forms.md#read-only-formatting-parity-locked).
- [ ] Process View tab order **Summary (`TAB-004`, `SlideTextSparkle` Regular 16, first + default landing) → Request Details (`TAB-001`, `Form`) → Process History (`TAB-002`, `Flowchart`)**; Summary = LEFT app slot + platform Open Tasks (`SEC-SUMMARY-TASKS`, mandatory, not app-removable) + Process History Summary Mode (`SEC-SUMMARY-HISTORY`); deviations documented/justified/approved before implementation — [process-view.md § Summary tab](patterns/process-view.md#summary-tab-locked) · [process-history.md § Summary Mode](patterns/process-history.md#summary-mode-locked).
- [ ] Process View tabs live in **header** `BoAppHeader.TabsContent` (not body card); body has `BoTabPanels` only; Process History icon = **`Flowchart` Regular 16** (`BoProcessViewRoute.ProcessHistoryIconName`); Process Request is **three** equal-`Weight` fields (no `BoEmptyField` pad); History tab also hosts SHARED-UI `BoProcessHistory` (Table + Feed) — [process-view.md](patterns/process-view.md) · [process-history.md](patterns/process-history.md) · [icons.md](foundations/icons.md) · [process-request-section.md](patterns/process-request-section.md) · [shell.md](shell/shell.md#header-tabs-optional-page-sections).
- [ ] Process View **Request Details** and **Process History** `BoSectionMain` / `BoSectionSub` (including grid wrappers) are `IsCollapsible="true"` (default Expanded); **Summary** tab sections are `IsCollapsible="false"` — [process-view.md](patterns/process-view.md) · [sections.md](layout/sections.md#process-view-collapse-locked).
- [ ] Process View nested panel nav: single outer Main (e.g. Topic Details, **no** ArrowSplit on Main) → `BoPanelHost Layout=Content` → Left `BoSectionSub` **Navigation** + ArrowSplit + `BoPanelNavigation` → Fill keep-alive topic `BoSectionSub`s (EAC parity) — **not** peer Mains; **not** bare nav without Navigation Sub; Fill must not clip — [process-view.md](patterns/process-view.md#nested-panel-navigation-topic-details--equivalent) · [panels.md](layout/panels.md#bopanelnavigation-navigator-only).

### Layout (forms and structured content)

- [ ] Uses **`BoSectionMain`** for top-level groupings — [sections.md](layout/sections.md).
- [ ] Uses **`BoSectionSub`** for nested groupings (Sub is **not** the same as Main — different label size/case and margins).
- [ ] Uses **`BoRow`** for field layouts — [layout.md](layout/layout.md).
- [ ] Every **`BoRow` is inside a Section**.
- [ ] Every form field is a **direct child of a `BoRow`**.
- [ ] Stack Sections/Rows with **`BoStack Gap="0"`** so outside margins are not doubled.
- [ ] Do not invent free-floating fields or custom width CSS. Use **`Weight`** for proportional sizing; **`IsHidden`** collapses by default; **`PreserveLayoutWhenHidden`** only when reserved space is justified; **`BoEmptyField`** for permanent alignment holes — [layout.md](layout/layout.md).

Planning agents: emit **`schemaVersion "1"`** JSON per [layout.md](layout/layout.md#page-composition-json-planning-agent-input) (optional `weight` / `preserveLayoutWhenHidden`). The schema is **forms-only** ([layout.md § Schema scope](layout/layout.md#schema-scope-forms-only)): a `"sub"` section nests under the nearest preceding `"main"` section in Razor. Grids, Shuffle, Toggle, Tabs, Buttons, and panels are described in prose per [page-archetypes.md](patterns/page-archetypes.md), not in the JSON.

### Selection and navigation controls

Contract: [selection-and-navigation.md](controls/selection-and-navigation.md) (decision matrix, Selection Authority Model, keyboard / ARIA).

- [ ] Control chosen with the **decision matrix** — Left nav (routes) vs Drop-Down (record value) vs Toggle (2–4 modes) vs Tabs (page sections) vs Panel Navigation (10–30 workspace sections). Do **not** use Toggle as navigation or Tabs for field values.
- [ ] **Host owns selected state** (`SelectedToggleKey` / `SelectedTab` / `SelectedItem`); no optimistic UI.
- [ ] Guarded abandon points (Dirty State, permissions) use the **intent event** — `ToggleRequested` / `TabRequested` (`Cancel`) / `PanelItemRequested` (`Cancel`) — **not** change-then-revert.
- [ ] Tabs: `SelectedTab` bound on `BoTabs` **and** `BoTabPanels`; `TabKey` ≡ `ValidationGroup`; optional `AriaLabel`; keep `RenderAriaControls` on when panels exist.
- [ ] Toggle: **≥ 2** items, each with icon + label.
- [ ] Keyboard and ARIA behavior is the platform default — do not re-implement key handling in product code ([accessibility.md](foundations/accessibility.md)).

### Buttons and actions

Contract: [button.md](controls/button.md). Page-level Save / Discard: [actions-area.md](patterns/actions-area.md).

- [ ] Actions use `BoButton` / **`BoIconButton`** only — no raw `<button>`, no hex `BackgroundColor` for semantic roles.
- [ ] **One Primary per action group**; Secondary / Stealth for the rest; **Danger** (`BoButtonVariant.Danger`) for destructive actions; icon-only controls set `AriaLabel`.
- [ ] Order per [button.md § Ordering](controls/button.md#ordering-tier-2--standard) (dialog footer: Secondary then Primary; section / Actions area: Primary first).
- [ ] Editable working copy: **Actions area** with Save (Primary) + Discard (Secondary) above any Validation Summary; grids on that page set `ShowSave="false"`.
- [ ] Immediate irreversible deletes confirm in a `BoDialog` with a Danger confirm.

### Page states

- [ ] Empty / loading / error / toast mechanism per [page-states.md](patterns/page-states.md) — Page Freeze for perceptible work, Alert toast for validation failure, Error toast for system failure, no page-local overlays.

### Workspace panels (App Config / onboarding / admin)

When the page is a large multi-section **workspace** (not short header-tab page sections) — [panels.md](layout/panels.md):

- [ ] Chooses **`BoPanelNavigation`** (not header `BoTabs`) for 10–30 workspace sections.
- [ ] Uses **`BoPanelHost`** + **`BoPanel`** (`Dock` Left/Fill/Right) for independently scrolling regions.
- [ ] Pairs navigator with **`BoKeepAlivePanels` / `BoKeepAlivePanel`** (always mounted). **Do not** use `@if (SelectedItem == …)` for validated / long-lived sections.
- [ ] Sets nav item `Key` ≡ field `ValidationGroup` ≡ keep-alive `Key`.
- [ ] Does **not** invent a second Tabs framework or put content ownership on `BoPanelNavigation`.

### Grid Family (Planning / Dev — read first)

- [ ] Follow **[Grid Family Standards](controls/grids.md#grid-family-standards-locked)** for any Grid-family surface (`BoGrid`, `BoShuffleCardGrid`, future): reuse-first, Add New at top + first-editable focus, deferred validation, sort vs uncommitted precedence, accessibility.
- [ ] Do **not** invent a parallel Add New / focus / placement UX when a shipped helper already exists.

### Grid (section-level)

When the page includes a data grid:

- [ ] **Anti-pattern (refuse):** do **not** implement editable multi-row tabular collections as `@for` + `BoRow` (+ Add/Remove-last / host total strips). That is not Grid Family — use `BoGrid` InlineEdit or RowEdit ([grids.md § Product adoption](controls/grids.md#product-adoption-locked)).
- [ ] Uses **`BoGrid`** / **`BoGridColumn`** / **`BoGridCache`** — [grids.md](controls/grids.md).
- [ ] Column definitions use the named **`Columns`** fragment only (never bare children / implicit `ChildContent`). Same for `BoShuffleCardGrid`.
- [ ] Lightweight column filters (optional): `ShowFiltersButton` only when the grid **owns** the section (`Title` / `IconContent`); filter-row chrome matrix (Action empty; Date/Number disabled blank; interactive blank); Client Filter → Sort → Page; Server bind `ColumnFilters` → live kinds only — [grids.md § Filtering](controls/grids.md#filtering-lightweight--locked).
- [ ] Treats the grid as a **section-level** surface (not a `BoRow` child; not Section → Row → Field for the grid body).
- [ ] If multi-select is needed: `EnableSelection` (flat: Select All on the **column-header** row; scope = the **filtered working set** when column filters are active, otherwise all cache rows; Server mode = current page; Nested Scenario 1: `SelectedNodeKeys` + cascade select/expand) — [grids.md](controls/grids.md#row-selection), [selection-and-navigation.md](controls/selection-and-navigation.md#grid-selection-brief).
- [ ] Binds a typed cache with **`CacheId`**; rows expose **`CacheRowId`** + nullable **`PrimaryKey`**.
- [ ] Chooses **`Mode`**: ReadOnly (default), RowEdit, InlineEdit, or NestedView per requirements.
- [ ] **`IsPagination`** only when required (default false); sort is over the full cache; display order stays frozen while editing; uncommitted Add New stays at **top** — [grids.md § Sort](controls/grids.md#sort-locked).
- [ ] Column **`Align`**: text/date Left; number/currency Right unless the design requires otherwise. Headers always left.
- [ ] Column **`Width`**: leave default **Flex** unless Compact/Hug is intentional; do not invent custom table layouts.
- [ ] **Action / icon columns** (`Hug` row actions): `Title=""` — never a header label; keep `title` / `aria-label` on icon buttons — [grids.md](controls/grids.md).
- [ ] **`EnableHorizontalScroll`** only when many columns truly need a horizontal scrollbar (default false).
- [ ] Host loads **`_content/BreezeOn.UI/js/bo-grid.js`** when using `BoGrid` (truncated-cell hover titles + Add New first-editable focus).
- [ ] Cell editors reuse existing **`Bo*`** fields (inherit browser autocomplete **off**); do **not** put raw `<input>` in `Edit` — [grids.md](controls/grids.md), [forms.md § Browser autocomplete](controls/forms.md#browser-autocomplete-locked); column / grid **`Required`** follow [grids.md](controls/grids.md).
- [ ] Column footer aggregates (when needed): configure `BoGridColumn` `Aggregate` / `AggregateValue` (+ currency formatting params); do **not** host-compose a sum strip under the grid — [grids.md](controls/grids.md) Aggregate footer.
- [ ] Nested View: set `NodeKey`; same columns → `ChildrenSelector`; different columns → `ChildRowsHaveDifferentColumns` + `ChildGridTemplate` (nested `BoGrid`, not a new component). Optional `DefaultExpansionState`. Same-column Nested View may use `EnableSelection` with cascade. Keyword filters: follow [Nested View keyword filtering](controls/grids.md#nested-view-keyword-filtering-org-standard) unless a documented exception. See [grids.md Nested View](controls/grids.md#nested-view-locked--shipped).

### Shuffle Card Grid (section-level)

When the page needs **header + editable card rows + optional reorder** (not a table `BoGrid`):

- [ ] Uses **`BoShuffleCardGrid`** / **`BoShuffleCardGridColumn`** — [shuffle-card-grid.md](controls/shuffle-card-grid.md); inherits [Grid Family Standards](controls/grids.md#grid-family-standards-locked).
- [ ] Shuffle filtering (optional): `ShowFiltersButton` + `FieldKey`/`FilterText`; place Filters in section `HeaderActions` (rightmost after Add New) with `@bind-FiltersVisible` / `ToggleFiltersAsync()`; filter **card** chrome; reorder handle disabled while filters are active — [shuffle-card-grid.md § Filtering](controls/shuffle-card-grid.md#filtering-lightweight--locked).
- [ ] Treats it as a **section-level** surface (page-first; dialog hosts compose the same control).
- [ ] **Add New** (if any) lives in section **`HeaderActions`** and calls **`InsertNewAtTopAsync`** (not `_items.Add`) — [shuffle-card-grid.md](controls/shuffle-card-grid.md).
- [ ] Column headers: uppercase (CSS) + required `*` when needed; shared `WidthTrack` aligns header and fields; column `Align` applies to header **and** cell ([shuffle-card-grid.md](controls/shuffle-card-grid.md)).
- [ ] Reorder handle + row-action icons are **always leading** (first track) — no end-of-row / `ActionsPlacement` override ([shuffle-card-grid.md](controls/shuffle-card-grid.md)).
- [ ] Reorder motion follows platform tokens (`--bo-reorder-*`) — live FLIP while dragging; do not CSS-transition `transform` on rows; honor reduced-motion ([motion.md](foundations/motion.md)).
- [ ] Prefer `minmax(0, …)` tracks; cell editors reuse **`Bo*`** fields with **platform default placeholders** (not column titles); host owns validation and Dirty State.
- [ ] Host loads **`sortable.min.js`** + **`bo-sortable.js`** for reorder and **`bo-grid.js`** for Add New focus.

### Filters and query-driven datasets

When the page filters, sorts, or pages a dataset — [query-driven-retrieval.md](controls/query-driven-retrieval.md) · [ADR-008](../../decisions/ADR-008-query-driven-data-retrieval.md):

**Canonical host pattern** (STANDARDS-first; Gallery is a non-authoritative copy aid after SSOT confirmation):

Filters section → build `BoQueryRequest` → `BoLatestWinsQuery.RunAsync` → primary retrieval contract → `BoGridCache.ReplaceAll` + `TotalCount` → `StateHasChanged`. Nested View keyword: contract or `BoNestedViewKeywordFilter` → `NestedExpandedSeedKeys` / shallow `DefaultExpansionState` (not `PreserveLayoutWhenHidden`).

- [ ] Filters live in a dedicated **Filters** section (`BoSectionMain` / `BoSectionSub` + `BoRow`) above the grid; **no Apply button**.
- [ ] **One primary retrieval contract** per dataset (rows / `TotalCount` / Nested View children / optional metadata); host-owned, never called from `BreezeOn.UI`.
- [ ] **Challenge secondary contracts** (especially a companion FilterOptions SP); require documented rationale; no generic schema/table/column distinct SPs.
- [ ] Simple distinct catalogs use **EF / app services** (`*FilterCatalog`); large drop-downs use `ItemsProvider` Top-N + server search; small sets may preload `Items`.
- [ ] Uses `BoQuery*` types (`BoQueryFilterOperator`: `In`, `Equals`, `Contains`); sort column **whitelist**; Filter → Sort → Pagination; `@FiltersJson` per [database.md](../database.md#filtersjson-schema).
- [ ] Text filters: **300 ms** debounce / Enter / blur (skip unchanged); dropdown filters apply on change — [forms.md](controls/forms.md#filter-execution-query-driven).
- [ ] **`BoLatestWinsQuery`** (or equivalent) for grid queries **and** FilterCatalog loads; stale responses never update the UI.
- [ ] Server query grids: Server `QueryMode`, cache = current page, `TotalCount` from the primary contract, select-all = current page only — [grids.md](controls/grids.md#server-querymode). Client mode remains the default.
- [ ] Any exception (full-tree load, secondary contract) is documented.
- [ ] Gallery working example exists or is explicitly pending ([example-governance.md](example-governance.md)).

### UX conventions (Planning / Dev — read first)

Cross-control SSOT: [ux-conventions.md](patterns/ux-conventions.md). UI plans require a **UX Standards Compliance Review** before development.

- [ ] **Placeholders:** platform defaults only; do **not** echo labels/column titles; omit when Disabled — [ux-conventions.md](patterns/ux-conventions.md).
- [ ] **Truncation / width:** long closed values **and** form read-only scalars (`IsWrapping` default false) truncate (ellipsis + `title` only when truncated); selected values must not resize controls or skew columns; set `IsWrapping=true` only when intentional wrap is required.
- [ ] **Disabled vs read-only vs N/A:** Disabled = temporary; prefer `BoFieldReadOnly` / Display for inherent read-only; hide N/A with `IsHidden`.
- [ ] **Navigation state:** major workspace / context change opens documented primary view; no inherited sub-state unless documented keep-alive.
- [ ] **Admin language:** no implementation identifiers in admin-facing copy.
- [ ] Before custom UX: confirm no existing Shared UI component or STANDARDS pattern already solves the problem; prefer Gallery copy only after SSOT confirmation ([example-governance.md](example-governance.md)).

### Controls

- [ ] **`BoTextField`** for single-line text entry — [forms.md](controls/forms.md#text-field-botextfield).
- [ ] **`BoTextArea`** for multiline plain-text entry; read-only + `ShowLabel` shows section-header-matching label divider — [forms.md](controls/forms.md#text-area-botextarea).
- [ ] **`BoDropDownList`** for Code/Description selection (panel search; `DisplayCode` / `AllowMultiple` as needed) — [forms.md](controls/forms.md#drop-down-list-bodropdownlist).
- [ ] **`BoPeoplePicker`** for BreezeOn **user** selection (Value = `UserGUID` / `;`-joined; active users only; Top-N 100) — [forms.md](controls/forms.md#people-picker-bopeoplepicker).
- [ ] **`BoCheckbox`** for boolean values (`Required` / `ReadOnly` Yes-No) — [forms.md](controls/forms.md#checkbox-bocheckbox).
- [ ] **`BoDateField`** for date / date-time — bind **`DateTime?` only** (never `DateOnly`); `Mode` Date or DateTime is UI-only; Date mode still persists midnight — [forms.md](controls/forms.md#date-field-bodatefield).
- [ ] **`BoNumberField`** for numbers — bind **`decimal?` only**; integer/decimals; `IsCurrency` / `IsPercent` mutually exclusive; percent UI 0–100 → bind **fraction** (÷100); BD/plans/`defaultValue` use **UI percent only** (`20` not `0.20`); defaults/pre-pop convert before bind; alignment **Left outside grids** / **Right inside grid columns**; Process View / read surfaces use **`ReadOnly=true` with the same formatting parameters** (not ad-hoc `ToString` / literal `%`) — [percentage-standard.md](controls/percentage-standard.md) · [forms.md](controls/forms.md#number-field-bonumberfield) · [read-only formatting parity](controls/forms.md#read-only-formatting-parity-locked).
- [ ] **`BoFieldReadOnly`** for display-only scalars (host formats `Value`); numbers/dates prefer typed `ReadOnly` controls — [forms.md](controls/forms.md#read-only-field-bofieldreadonly).
- [ ] Browser autocomplete stays **off** by default on editable `Bo*` fields (`AutoComplete` opt-in only when needed) — [forms.md § Browser autocomplete](controls/forms.md#browser-autocomplete-locked).
- [ ] **`Weight`** when a field should be wider/narrower than neighbors (default 1) — [layout.md](layout/layout.md).
- [ ] **`BoEmptyField`** for permanent empty slots; **`IsHidden`** + optional **`PreserveLayoutWhenHidden`** for temporary hide — [layout.md](layout/layout.md). Do **not** confuse with Nested View **`PreserveNestedExpansionOnCacheReset`** ([grids.md](controls/grids.md)).
- [ ] Sections that participate in Submit validation set **`SectionKey`** — [sections.md](layout/sections.md).
- [ ] Planning JSON: shipped control names only (`TextField`, `ReadOnlyField`, `EmptyField`, `DateField`, `NumberField`, …; optional `weight` / `hidden` / `preserveLayoutWhenHidden` / `mode` / number flags) — [layout.md](layout/layout.md).

### Validation

- [ ] Deferred mandatory validation pattern respected (asterisk immediately; error chrome **after** attempt) — [forms.md § Deferred mandatory validation](controls/forms.md#deferred-mandatory-validation-locked).
- [ ] Multi-row editable Save failures always use field chrome + Alert toast. Use [Validation Summary](patterns/validation-summary.md) only when the **Adoption Matrix** says Required or the product opts in (`ShowValidationSummary` / composed summary + navigate-to-error). BoGrid default is summary **off**. Do not invent host `<ul>` error lists.
- [ ] Required fields use standard behavior; **Disabled** / business-**`IsHidden`** fields skip required validation. UI-presentation hide (keep-alive) must **not** use field `IsHidden` — [forms.md § Validation participation](controls/forms.md#validation-participation--business-vs-ui-hidden-locked).
- [ ] Business exclusion clears working/domain/session state immediately; Save omits excluded content from the persistable payload; same-session reactivation uses default initialization only (never restore user/loaded/cache) — [forms.md § Business exclusion state lifecycle](controls/forms.md#business-exclusion-state-lifecycle-locked) · [ADR-030](../../decisions/ADR-030-business-exclusion-state-lifecycle.md).
- [ ] Universal required message (`Validation_FieldRequired`); never field-label-specific.
- [ ] Fields expose `FieldKey` + `ValidationGroup` (header tab **or** workspace panel-nav key); sections set `SectionKey` so failures report Field → Sub → Main → Tab/Panel.
- [ ] Every blocking domain error resolves to a navigable `FieldKey` or `ValidationAnchorKey` — [forms.md § Navigable blocking validation](controls/forms.md#navigable-blocking-validation-locked) · [ADR-029](../../decisions/ADR-029-validation-participation-and-navigate-to-first-failure.md).
- [ ] Empty-required messages use universal `Validation_FieldRequired` (“This field is required”); do **not** bind field-label-specific “* is required.” host `ErrorText`.
- [ ] After attempt, domain `ErrorText` recomputes on value change so chrome clears live; `ReadOnly` fields never show field-level validation messages.
- [ ] Multi-layer Submit: clear domain `ErrorText` + flush render before `Validate(null)`; do **not** gate domain chrome on Shared UI `fieldsOk`; domain Phase B (aggregates) only after Phase A; display-only percent totals that can exceed 100% use `BoFieldReadOnly` (not `IsPercent` NumberField) — [forms.md § Multi-layer validation](controls/forms.md#multi-layer-validation--shared-ui--domain-locked).
- [ ] Aggregate / cross-field failures prefer `ValidationAnchorKey`; no fake FieldKey ownership — [forms.md § Navigable blocking validation](controls/forms.md#navigable-blocking-validation-locked).
- [ ] Submit integrates with **`BoValidationContext`** / **`IBoSubmitInterceptor`**. Prefer `Validate(null)` (all keep-alive groups, including inactive panel-nav sections). On fail call **`IBoValidationNavigator`** Phase 1 (smooth scroll; active validation context).
- [ ] `Validate(group)` attempts only that group (unrelated groups show no required chrome); `Validate(null)` attempts all — [forms.md](controls/forms.md#deferred-mandatory-validation-locked). Host `ErrorText` marks an **editable** field invalid.
- [ ] Format numbers/dates with `IBoLocaleService.FormatCulture`, not ambient `CurrentCulture` — [i18n.md](foundations/i18n.md).
- [ ] Fail badges (`BoValidationFailBadge`) on failed tabs **or** `BoPanelNavigation` items + Main/Sub headers in the **left icon slot** (replaces normal icon while failed); clear live when fields are fixed; clear on business exclusion.
- [ ] Validation fail → **Alert** toast **and** navigate-to-first-failure; use Mandatory Fields toast for Phase A / mixed failures; use domain `userFacingMessages` when the domain result is exclusively Phase B cross-field — [forms.md § Multi-layer validation](controls/forms.md#multi-layer-validation--shared-ui--domain-locked).
- [ ] Platform non-negotiables respected (generic required message, live clear, ReadOnly prohibition, navigable blockers, exclusion validation cleanup, navigate-to-first) — [forms.md § Platform standards](controls/forms.md#platform-standards-not-application-choices).
- [ ] Validation UX Audit + Validation Lifecycle Audit complete for initiation/progression forms — [application-bootstrap-checklist.md](../application-bootstrap-checklist.md) · [ux-pr-review-checklist.md](ux-pr-review-checklist.md).
- [ ] Business Exclusion Lifecycle Audit complete when the page has conditional business exclusion — [application-bootstrap-checklist.md](../application-bootstrap-checklist.md) · [ADR-030](../../decisions/ADR-030-business-exclusion-state-lifecycle.md).
- [ ] New/changed field controls: follow [forms.md § Field component checklist](controls/forms.md#field-component-checklist).

### Localization

- [ ] Labels resolved through the **app’s own** `.resx` (Gallery `BoUi` is **not** a shared glossary for EAC or other apps) — [i18n.md](foundations/i18n.md).
- [ ] `AppTitle` and `Subtitle` localized.
- [ ] Dialog and toast text localized.
- [ ] Product Create/Edit/Confirm/management dialogs use **`BoDialog`** (Enter = primary, Escape = `OnClose`, optional `InitialFocusFieldKey`, default focus restore). No local dialog chrome or autofocus JS — [overlays.md](shell/overlays.md) § Dialog.
- [ ] Long-running ops and **perceptible workspace/config hydrations** (including tab/panel activation that reloads data) use **`IBoPageFreezeService`** (`RunAsync` preferred); pass already-localized freeze messages; show outcome toasts **after** Hide; follow MUST / MUST NOT rules — [overlays.md](shell/overlays.md) § Page freeze; [ux-conventions.md](patterns/ux-conventions.md).
- [ ] Do **not** invent page-local loading overlays.
- [ ] New user-visible strings added to resources in the **same change set**.

### Theming

- [ ] Uses design tokens / CSS variables — [tokens.md](foundations/tokens.md).
- [ ] No ad-hoc hardcoded colors (derive from tokens; update `tokens.md` if a new independent token is intentional).
- [ ] Supports Light and Dark mode via **`IBoThemeModeService`** (dual palettes; same semantic names).
- [ ] Uses semantic Breeze On colors; nav-stable tokens (`nav-selected`, `nav-logo-divider`) stay Light values in both modes.
- [ ] **Button corner radius:** use Shared UI default (`--bo-button-radius`); do **not** override `border-radius` on `.bo-button` in product/page CSS — SSOT [button.md § Corner radius](controls/button.md#corner-radius--single-authority-tier-2).
- [ ] Default typeface **Calibri**; sizes from the type scale — [typography.md](foundations/typography.md). Spacing from `--bo-space-*` — [tokens.md § Spacing scale](foundations/tokens.md#spacing-scale). Motion from approved duration tokens — [motion.md](foundations/motion.md#approved-motion-tokens-tier-2).
- [ ] Icons through `BoIcon` at an approved size (16 / 20 / 24 / 32 / 48) — [icons.md](foundations/icons.md).
- [ ] Accessibility baseline (WCAG 2.2 AA; visible focus; accessible names; reduced motion) — [accessibility.md](foundations/accessibility.md).

### Documentation

When page structure introduces or changes **org** standards:

- [ ] Update STANDARDS documentation under `docs/ui/` (and ADRs when architecture changes).
- [ ] Update gallery / product examples where appropriate, and the [gallery-index.md](gallery-index.md) row (or [DEV-002](../deviations/DEV-002-example-governance-approved-exceptions.md) exception).
- [ ] Public API change → update SHARED-UI `public-component-api.md` in the same change set ([parameter-reference.md](controls/parameter-reference.md)).
- [ ] Update UI overview indexes when new documentation files are added — [overview.md](overview.md).
- [ ] Same change set as code — [documentation.md](../documentation.md).
- [ ] UI-bearing PRs: run [ux-pr-review-checklist.md](ux-pr-review-checklist.md).

## Living document rule

This checklist is expected to evolve.

Whenever a new Breeze On page standard becomes established and is expected to be followed by future pages:

1. Update **this** checklist.
2. Keep it synchronized with implementation and the detailed responsibility docs.
3. Treat updates as part of **Definition of Done**.

This document should remain the quickest way for a human or AI agent to understand what constitutes a **compliant Breeze On page**.
