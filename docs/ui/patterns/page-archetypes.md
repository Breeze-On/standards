<!-- Classification: AA; Scope: platform; Domain: UI; Capability: Patterns -->
# UI — Page archetypes

Owner: UI

Catalog of the **page shapes** a Breeze On application is built from. Planning and development agents choose an archetype first, then follow its composition. Related: [page-development.md](../page-development.md), [layout.md](../layout/layout.md), [shell.md](../shell/shell.md), [panels.md](../layout/panels.md), [grids.md](../controls/grids.md), [actions-area.md](actions-area.md), [page-states.md](page-states.md), [selection-and-navigation.md](../controls/selection-and-navigation.md), [normative-tiers.md](../foundations/normative-tiers.md).

Current reality only. Every archetype lives inside `BoAppShell` (Option B) with a localized per-page `AppTitle` ([shell.md](../shell/shell.md#header-titles-per-page)); the route equals the page name ([navigation.md](../shell/navigation.md#route--url-hard-standard)).

## Choose an archetype

| If the page is… | Archetype |
| --- | --- |
| The landing hub of the application | [Home](#home) |
| Browse / search / maintain a dataset | [List](#list) |
| Cross-app Process status browse (Default-IA Product Applications) | [Status Report](#status-report) (locked List specialization) |
| View or edit one record or one set of settings | [Detail / Edit](#detail--edit) |
| Read-only terminal process after Save/Submit | [Process View](#process-view) |
| A large multi-section configuration experience (10–30 sections) | [Workspace](#workspace) |
| A standardized failure state | [Error](#error) / [Access Denied](#access-denied) |

## Summary matrix

| Archetype | Layout core | Footer (`ShowFooter`) | Body scroll | Header tabs | Planning JSON schemaVersion 1 |
| --- | --- | --- | --- | --- | --- |
| Home | `BoNavHub` + `BoNavCardStyleHyperlink` | **false** | None (hub fills the slot) | No | Not expressible |
| List | Filters section + `BoGrid` section | Per page | Body scrolls | Optional | **Partial** — Filters section only |
| Status Report | Locked `BoStatusReportPage` (Report → Filters + Data; Cards\|Table; footer Export) | **true** (Export only) | Body fills above footer; Cards scroll internally | No | **Partial** — BD + definition; not forms schema |
| Detail / Edit | Section → Row → Field | Per page | Body scrolls | Optional (page segmentation) | **Yes** — the forms-only schema is built for this |
| Process View | Section → Row → Field (read-only display) | **false** (must) | Body scrolls | Summary → Request Details → Process History (mandatory order; Summary first/default) | Partial — form content only |
| Workspace | `BoPanelHost` (Left nav + Fill keep-alive) | Per page | Panels scroll independently | No (use Panel Navigation) | **Partial** — field content inside a panel only |
| Error | Error Message framework | **false** (must) | Standard | No (single scenario on the Gallery showcase) | Not expressible |
| Access Denied | `BoAccessDenied` | **false** (must) | Standard | No | Not expressible |

## Home

Home is the cross-app **landing / destination IA** surface — not an ordinary form or workspace page. It differs from other archetypes: footer **must** be off, no body/panel/nested scroll within envelope **1–12**, platform-owned hub composition (distribution, density, equal-height, clamp, ambient, entrance, layout-readiness freeze), and apps supply destinations only. Purpose and locked-rule Intent: [shell.md § Home](../shell/shell.md#home--navigation-hub-locked-platform-pattern).

`BoNavHub` with one `BoNavCardStyleHyperlink` per application destination; `ShowFooter = false`; no body / panel / nested scrollbar within the supported envelope (1–12 cards); platform-owned distribution (**≤4 → 1 column in centered ~22rem band with ~33/67 panels**, **5+ → true 50/50 hub panels with 2 equal card columns in the left half**), density cascade, equal-height cards, two-line description clamp; **no Home subtitle**; card **Description** = destination page **Subtitle** (still authored when density hides it; soft guidance to fit ~two lines); right-panel asset is **Application Logo** (independent of Navigation Logo). Not a form layout — never Section → Row → Field. Do not invent custom Home grids or scroll wrappers. Per-app only: card count, routes, labels, icons, Application Logo, Theme Palette. Rules: [shell.md § Home](../shell/shell.md#home--navigation-hub-locked-platform-pattern) · [application-branding.md](../shell/application-branding.md). Checklist: [page-development.md § Home pages](../page-development.md#home-pages).

## List

Browse, search, and maintain a dataset.

```text
BoStack Gap="0"
├─ Filters  (BoSectionMain / BoSectionSub + BoRow; no Apply button)   <- optional
└─ Grid section (BoGrid owns Title + header actions [Add New | Save | Filters])
   └─ BoValidationSummary Errors band (opt-in / Adoption Matrix Required; after failed Save/Commit)
```

| Concern | Standard |
| --- | --- |
| Data surface | `BoGrid` section-level (ReadOnly default; RowEdit / InlineEdit for maintenance; NestedView for hierarchy). Not a `BoRow` child — [grids.md](../controls/grids.md) |
| Filtering | Dedicated Filters section above the grid, **no Apply**; **300 ms** text debounce; Client pipeline Filter → Sort → Page, or Server `QueryMode` with one primary retrieval contract — [query-driven-retrieval.md](../controls/query-driven-retrieval.md) |
| Row actions | `BoIconButton` / grid built-in actions; Add New at top + first-editable focus — [button.md](../controls/button.md) |
| Selection | `EnableSelection` when bulk actions exist — [selection-and-navigation.md](../controls/selection-and-navigation.md#grid-selection-brief) |
| Editable list with Save/Discard | [Actions area](actions-area.md) above the grid; grids set `ShowSave="false"`; Dirty State guards abandon points |
| States | Empty body, Page Freeze on load / save, Alert toast on validation fail — [page-states.md](page-states.md) |
| Reorderable cards | Use `BoShuffleCardGrid` instead of `BoGrid` — [shuffle-card-grid.md](../controls/shuffle-card-grid.md) |

Gallery: Components → Other → Grid. EAC reference: Applications, Users Security.

## Status Report

Locked List specialization for **Process** browse/search/open on **Default-IA Product Applications**. Host SHARED-UI `BoStatusReportPage` + `BoStatusReportDefinition`. Apps customize columns, card FieldKeys, and extra section filters only.

```text
BoStatusReportPage + shell footer
└─ Report
   ├─ Filters (collapsible Expanded default: Keyword | Status | Toggle)
   └─ Data (Cards XOR Table + pager)
└─ Footer Export (left; Export-specific)
```

| Concern | Standard |
| --- | --- |
| Display mode | Restore platform **CardsTablePreference**; else **Cards** (Table via toggle) |
| Cards page size | Fixed **5** (not app-configurable); Cards uses platform [scroll-workspace](../layout/scroll-workspace.md) (Status Report = validation host); cards scroll only; pager anchored |
| Table | Fill-mode `BoGrid` ReadOnly + Server; Filters button on; dynamic page size; pager anchored (no dead band under pager) |
| Footer | **On** — left Export only (`BoStatusReportFooterExport`; not `BoPageFooterActions`) |
| Open | Process View **new tab** (`AE` + `PGUID`) |
| Data | Product `{AppSchema}.P_GET_StatusReport` — [query-driven-retrieval.md](../controls/query-driven-retrieval.md) |

Full contract: [status-report.md](status-report.md).

## Detail / Edit

View or edit one record or one settings set.

```text
Page → Body → [Actions area] → BoSectionMain → [BoSectionSub] → BoRow → Field
```

| Concern | Standard |
| --- | --- |
| Composition | Page → Section → Row → Field; every field a direct child of a `BoRow`; every `BoRow` inside a Section — [layout.md](../layout/layout.md#page-composition-locked--hard-standard) |
| Page segmentation | Optional header `BoTabs` (≈2–7 sections) with keep-alive `BoTabPanels`; `SectionKey` + `ValidationGroup` for fail badges — [selection-and-navigation.md](../controls/selection-and-navigation.md) |
| Process instances | New Request / open-process Detail-Edit **must** start with tab **Request Details** (Form outlined icon) and section **Process Request** — [process-request-section.md](process-request-section.md) · [initiation-experience.md](initiation-experience.md) |
| Initiation footer | Default initiation uses shell footer Save+Submit ([page-footer-actions.md](page-footer-actions.md)), not top Actions Save\|Discard; success → Process View ([process-persistence.md](process-persistence.md)) |
| Working copy (workspaces) | [Actions area](actions-area.md) (Save | Discard) at the top; Save runs `Validate(null)`; Dirty State guards navigation and tab/toggle abandon points |
| Small edits | A `BoDialog` (Create / Edit / Confirm) instead of a new page; footer actions, not an Actions area — [overlays.md](../shell/overlays.md) |
| Validation | Deferred required chrome, Alert toast, fail badges; Validation Summary opt-in for multi-row editors — [forms.md](../controls/forms.md#deferred-mandatory-validation-locked) · [validation-summary.md](validation-summary.md) |
| Footer | Per page (Gallery Components / Theme keep the Submit footer) |

Gallery: Components field tabs (Text Field … Number Field) and Theme. Planning JSON: [layout.md § Page composition JSON](../layout/layout.md#page-composition-json-planning-agent-input).

## Process View

Terminal read-only process surface after Create → Save/Submit. Route `/process-view?AE=…&PGUID=…`. Contract: [process-view.md](process-view.md) · persistence: [process-persistence.md](process-persistence.md) · [ADR-024](../../../decisions/ADR-024-platform-process-root.md).

| Concern | Standard |
| --- | --- |
| Fields | Read-only **display** (not Disabled editors) |
| Footer | **Off** (`ShowFooter = false`) — no sticky Save/Submit |
| Tabs | Mandatory order: **Summary** (`TAB-004`, first + default) → Request Details (`TAB-001`) → Process History (`TAB-002`) — [process-view.md § Summary tab](process-view.md#summary-tab-locked) |
| Sections | Every `BoSectionMain` / `BoSectionSub` (including grids) **`IsCollapsible="true"`** (default Expanded) |
| Nested panel nav | Outer Main + `BoPanelHost Layout=Content`; Left `BoSectionSub` Navigation + ArrowSplit; Fill topic Subs (EAC parity) — [process-view.md](process-view.md#nested-panel-navigation-topic-details--equivalent) |
| Terminal | No Edit / Resume / Reopen / Withdraw / Delete in v1 |
| Failures | Application Error framework — no custom Process error page |

## Workspace

A large multi-section configuration experience (App Configuration, onboarding, admin).

```text
BoPanelHost Layout=Workspace   ← sole tab root (default)
├─ BoPanel Dock=Left   BoSectionMain "Navigation" → BoPanelNavigation (10–30 items)
└─ BoPanel Dock=Fill   [pinned Actions area]
                       BoKeepAlivePanels → BoKeepAlivePanel per Key (always mounted)
```

Do **not** use this Workspace tree as a nested host under stacked Process View sections — use `Layout=Content` inside one Process View Main instead.

| Concern | Standard |
| --- | --- |
| Navigator | `BoPanelNavigation` — **not** header tabs; nav `Key` ≡ field `ValidationGroup` ≡ keep-alive `Key` — [panels.md](../layout/panels.md) |
| Content | `BoKeepAlivePanels` (never `@if` unmount validated sections); Section → Row → Field inside each panel |
| Scrolling | Each panel scrolls independently; body scroll suppressed while the **Workspace** host is visible; Actions pinned above the Fill scroll region ([panels.md § Pinned chrome](../layout/panels.md#pinned-chrome-inside-fill-eac-reference-composition)) |
| Abandon guard | Panel Navigation `PanelItemRequested` + Dirty State `Cancel` — [selection-and-navigation.md](../controls/selection-and-navigation.md#selection-authority-model-tier-1--locked) |
| States | Page Freeze on cold hydration / panel activation that reloads data — [page-states.md](page-states.md) |

Gallery: Components → Other (demo vehicle). EAC reference: App Configuration.

## Error

Standardized failure state using the Error Message framework ([error-messages.md](../shell/error-messages.md)): shared `Bo*` + foundation CSS, application-agnostic copy, `ShowFooter = false`, showcase ≡ production. **Only Access Denied ships**; Not Found, Session Expired, and Maintenance are deferred and must reuse the framework design language.

## Access Denied

`BoAccessDenied` hosted by `BoAuthorizeRouteView` (route deny) or in-page; Access Details and Support Details in `BoExpandableSection`; `ShowFooter = false` on the product host. Gallery: Golden Harnesses → Error Message scenario.

## Planning JSON scope

The Planning JSON (`schemaVersion "1"`) describes **form content only** (Sections → Rows → Fields). It does not express `BoGrid`, `BoShuffleCardGrid`, `BoToggle`, `BoTabs`, `BoButton`, panels, or page archetypes. For List and Workspace pages, planning agents describe the archetype and its parts in prose plus the JSON for any form sections. Details and limits: [layout.md § Schema scope](../layout/layout.md#schema-scope-forms-only).

## Adding an archetype

New shared page shapes are added here with composition, footer / scroll rules, planning-JSON support, a Gallery path (or a [DEV-002](../../deviations/DEV-002-example-governance-approved-exceptions.md) row), and a [page-development.md](../page-development.md) checklist entry in the same change set.
