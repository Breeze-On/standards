<!-- Classification: AA; Scope: platform; Domain: UI; Capability: Patterns -->
# Status Report

Owner: breezeon-system-shared-ui (platform page pattern) · product apps supply definition + data contract

Related: [page-archetypes.md](page-archetypes.md) · [query-driven-retrieval.md](../controls/query-driven-retrieval.md) · [grids.md](../controls/grids.md) · [toggle.md](../controls/toggle.md) · [icons.md](../foundations/icons.md) · [process-view.md](process-view.md) · [ADR-008](../../../decisions/ADR-008-query-driven-data-retrieval.md) · [ADR-024](../../../decisions/ADR-024-platform-process-root.md) · [ADR-027](../../../decisions/ADR-027-request-number-and-sequence-allocation.md) · [database.md](../../database.md) · [application-branding.md](../shell/application-branding.md) · [business-definitions.md](../../business-definitions.md)

## Purpose

Cross-application **browse / search / open** surface for Process records. Status Report is a **locked specialization of the List archetype** for **Default-IA Product Applications** (QCR, INV, future App #N with default process IA). It does **not** apply to the Platform Admin Application (EAC), the SHARED-UI Gallery Host, Shared Libraries, or Process Engine hosts.

## Mandatory platform pattern

Status Report is a **mandatory BreezeOn platform pattern** for **Default-IA Product Applications** (unless requirements explicitly exclude it). Status Report standards apply to all in-scope Default-IA Product Applications by default.

Applications **must** host SHARED-UI `BoStatusReportPage` with a `BoStatusReportDefinition`. Applications **must not** invent alternate Status Report page hierarchies, action placement, toggle design, pagination behavior, export behavior, Open Process behavior, card styling, typography, spacing, colors, read-only field rendering, or table styling.

### Customization matrix (locked)

| Apps may customize | Apps must not customize |
| --- | --- |
| Columns (via definition) | Page hierarchy / section structure |
| Card field selection (`PrimaryFields` / `SecondaryFields` FieldKeys only) | Action placement, Cards/Table toggle design |
| Additional section-level filters (via definition) | Pagination behavior, export behavior, Open Process behavior |
| | Card container styling, typography, spacing, colors |
| | Read-only field rendering, table styling |
| | Custom filter dialogs |
| | Section collapsibility (all sections non-collapsible) |
| | Filter / Actions row weights |

## Route and IA

| Concern | Contract |
| --- | --- |
| Route | `/status-report` ([navigation.md](../shell/navigation.md)) |
| Subtitle / icon | [application-branding.md](../shell/application-branding.md) — page icon `Dashboard` (**not** the Report section icon) |
| AuthZ | Typical `REPORT` (or `ADMIN`) page capability; Home/nav/page visibility parity |
| Footer | **Off** (`ShowFooter=false`) |
| Header | AppTitle + SubTitle only (no Status Report header cards in V1) |
| Lifecycle | `IBoPageLifecycle` on page arrival ([page-states.md](page-states.md)) |

## Composition (locked)

```text
BoStatusReportPage (SHARED-UI)
├─ BoSectionMain Filters
│   Icon: BoIcon Name="Filter" Variant=Regular Size=16
│   IsCollapsible=false (platform rule — no collapse chrome)
│   └─ BoRow (target total weight 6):
│       Keyword (Weight = 6 − count(section filters)) |
│       Status Weight=1 (disabled empty placeholder) |
│       app extra filters each Weight=1
└─ BoSectionMain Report
    Icon: BoIcon Name="DataBarVertical" Variant=Filled Size=16
    IsCollapsible=false
    ├─ BoSectionSub Actions (no icon; IsCollapsible=false)
    │   └─ BoRow (compact same-line Actions):
    │       Export to Excel (compact slot / Weight≈1; icon DocumentTable Regular) |
    │       spacer empty slots |
    │       Cards/Table BoToggle in compact weighted slot (bo-toggle--comfortable OK only inside that slot)
    └─ Data (no icon; IsCollapsible=false)
           Cards: BoSectionSub Data
           Table: BoGrid owns Data section (Title + Filters HeaderActions)
        └─ Cards XOR Table + shared internal pagination chrome
```

Host pages pass definition + query/export delegates. **No** app Razor slots for Data/Actions structure or card markup.

**Icon registration DoD:** When this pattern (or any STANDARDS doc) names a `BoIcon` Name/Variant, SHARED-UI `BoIconResolver` **must** register that glyph in the same change set. Pattern docs use exact resolver tokens — not prose-only icon names.

**Mode toggle copy-source:** `SelectedToggleKey` + `ToggleRequested` only — [toggle.md](../controls/toggle.md). Mandatory references: Process History (`BoProcessHistory`) and Gallery Toggle demo. **Never** bind `Value` / `ValueChanged` on `BoToggle`.

## Display modes

| Mode | Default | Behavior |
| --- | --- | --- |
| **Cards** | **Fallback when no preference** | Definition-driven `BoStatusReportCardList`; PrimaryFields (no labels, bold) + SecondaryFields (standard read-only with labels); Open icon left |
| **Table** | Toggle | `BoGrid` ReadOnly + Server `QueryMode` owns Data section (`Title` / `SectionKey` / non-collapsible) so Filters sits beside Data above the header rule; named **`Columns`** fragment; leading Open column `FilterKind=Action` (empty filter cell) |

**CardsTablePreference (locked):** SHARED-UI persists the user’s Cards ↔ Table choice as User Preferences State cookie `bo-cards-table-mode` (`cards` \| `table`; host-only; Path=/; Max-Age≈1y; SameSite=Lax; Secure on HTTPS; HttpOnly=false). Owned by platform `IBoCardsTablePreferenceService` inside `BoStatusReportPage` — **not** product-local storage. Restore order: valid preference → else `Definition.DefaultMode` when `cards`\|`table` → else **Cards**. Logout does **not** clear the cookie. Multi-tab: shared artifact on next load; do **not** live-push mode into other open tabs. Production hosts are independent (no cross-app Domain cookie). Apps must **not** invent alternate keys, product cookies, or bindable storage parameters. Do **not** reuse for Process History Feed\|Table (that mode stays non-persistent — [process-history.md](process-history.md)).

**Table composition DoD:** Cards→Table must mount without circuit exception. Table mode must be **fully operational** (initial render, pagination, dynamic page size, Filters, sort, Open, empty state, Cards↔Table transitions, Export while in Table). Copy-source for `Columns`: Gallery Grid / EAC Server grids.

**Cards-first rationale:** primary job is find-and-open Process records; card layout centers Open + Request Number; aligns with Process History’s non-table default for process-centric browsing when no preference is stored.

### Card definition (locked)

Only `PrimaryFields[]` and `SecondaryFields[]` (FieldKeys into Columns[]). No additional card customization. Platform owns layout, Open icon strip, typography, spacing, colors.

### Pagination (locked)

| Mode | Page size |
| --- | --- |
| **Cards** | Platform-fixed **5** — **not** app-configurable |
| **Table** | Host-driven dynamic `PaginationSize` (fill vertical space; clamp 5–40) |

Always show the pager (including zero results / one page). Changing keyword, Status, any column filter, sort, or app section filter **resets to page 1** and refreshes.

#### Pagination chrome (locked — parity with grids)

Cards and Table **must** use the **same shared internal pagination chrome** as `BoGrid` ([grids.md](../controls/grids.md) § Pagination):

- Summary: **Showing {from}–{to} of {total}** (`Grid_Pagination_Showing`) with `IBoLocaleService.FormatCulture`
- Controls: first / previous / **windowed page numbers (max 5)** / next / last — **chevron icons** (no text «‹› on buttons)
- Always visible; aria labels from grid pagination resources

Implementation: platform-internal shared pager fragment/helper consumed by `BoGrid` and Status Report Cards. **Do not** invent a product-public / app-customizable `BoPager`. **Do not** ship a private minimal Cards-only pager that diverges visually.

## Filtering

### Section filters (both modes)

- Keyword (300 ms debounce; no Apply)
- Status (always visible; V1 **disabled** empty placeholder — future platform standard)
- Future app-specific filters via definition only

### Filters row weights (locked)

Row target total weight = **6**.

| Slot | Weight |
| --- | --- |
| Each non-keyword section filter (Status + app extras from definition) | **1** |
| Keyword | **`6 − count(non-keyword section filters)`** (minimum **1**) |

Examples: Keyword **5** + Status **1**; Keyword **4** + Status **1** + Project **1**. Apps must not override these weights. Host `AdditionalFilters` children must use Weight **1** and match definition filter count.

Keyword searches **only** definition-searchable displayed columns: text, read-only dropdown display values, read-only people display values. Excludes dates, numbers, hidden fields, action columns.

### Table column filters

- **Table:** `ShowFiltersButton=true` — Filters in Data section `HeaderActions` (grid owns section). Filter-row chrome follows [grids.md § Filtering](../controls/grids.md#filtering-lightweight--locked): Open/`Action` empty cell; Date/Number **disabled** typed chrome (not live); Text/People/Lookup interactive **blank** (no `Search...`).
- **Cards:** **no** Filters button; Keyword / Status / app section filters only.

Column filtering is a **BoGrid** platform capability. Status Report **consumes** it; do **not** invent Status Report–specific filter dialogs.

Live column filters (Text/People/Lookup) map into `BoQueryRequest.Filters` / `@FiltersJson` with Keyword and section filters. Changing any live column filter refreshes and resets to page 1.

## Definition model

`BoStatusReportDefinition` (SHARED-UI):

```text
Columns[] — FieldKey, Label, DataType, Visible, Searchable, Exportable, Sortable, Filterable, IsAction, IsCalculated, DisplayControl
Filters[] — section-level (Status reserved disabled)
CardDefinition — PrimaryFields[] / SecondaryFields[]
```

Define columns **once**. Platform derives table rendering, card rendering, keyword participation, export behavior, and column-filter behavior. Prefer deriving `Filterable` from `DataType` + visibility + `IsAction`.

**Calculated / report fields** use `IsCalculated` (or equivalent). Values come from the app query/projection layer (e.g. QCR Overall Score, same family as Process View score calculations). No separate customization model. Same Visible/Searchable/Exportable/Filterable flags apply.

Hidden infra fields (`ProcessGUID`, `ApplicationEnabledGUID` as required) may exist with Visible/Searchable/Exportable/Filterable false.

## Data and server query

- Purpose: access **Process** records for the current Application Context (`ApplicationEnabledGUID`).
- Product-owned primary contract: `{AppSchema}.P_GET_StatusReport` — [database.md](../../database.md) § Query-driven paged list · [ADR-008](../../../decisions/ADR-008-query-driven-data-retrieval.md).
- **Do not** load all rows into the browser. Pipeline: **Filter → Sort → Pagination**.
- Parameters: `@Keyword`, `@FiltersJson`, `@PageNumber`/`@PageSize`, `@SortColumn`/`@SortDirection`, `@ApplicationEnabledGUID`, `@TotalCount OUTPUT`.
- Process Engine remains single-GUID; Status Report does **not** add a PE list API.
- Request Number is **computed display** ([ADR-027](../../../decisions/ADR-027-request-number-and-sequence-allocation.md)); never persist `RequestNumber`.
- Host: `BoLatestWinsQuery` + `BoQueryRequest`; cache = current page only.

## Open Process (locked)

Open action (table first column + card Open icon):

- Opens Process View in a **new browser tab**
- URL: `/process-view?AE={ApplicationEnabledGUID}&PGUID={ProcessGUID}` — [process-view.md](process-view.md)
- Use SHARED-UI open helper (user-gesture click only)

Action column: not searchable, not exportable, no header label.

## Export to Excel (locked)

Platform capability via SHARED-UI `BoExcelExport` (not app-specific Excel forks).

| Rule | Contract |
| --- | --- |
| Scope | **All** rows matching active filters (including column filters) — not current page only |
| Columns | Visible + Exportable (exclude action / hidden) |
| Filename | `Status Report - {AppName} - {UserLocalDate}.xlsx` |
| Worksheet | `Data` |
| Types | Preserve dates/numbers where applicable |
| Button icon | `BoIcon Name="DocumentTable" Variant=Regular Size=16` (Excel Tool glyph; same family as EAC Data Entity Excel Quick Actions) |

Full-load export is an approved ADR-008 exception (same family as EAC Excel tools). **Distinct from** EAC data-portability Excel ([data-portability.md](../../data-portability.md) / ADR-018).

## Enforcement

| Mechanism | Effect |
| --- | --- |
| Locked `BoStatusReportPage` | No structural forks |
| `BoStatusReportDefinition` + validators | Columns/cards/filters only variance path |
| Definition-driven cards only | No app Razor card templates |
| BoGrid Filters only | No custom filter dialogs |
| Shared internal pagination chrome | Cards/Table visual parity; no public `BoPager` |
| This standard + bootstrap checklist | Review gate |
| Gallery golden harness | Copy-source aligned to STANDARDS (mode switch + pager parity) |
| UI Business Definition Completion Gating | Same-change-set labels/hierarchy |
| Agent rules | Refuse custom Status Report pages outside the shell |

## UI Business Definitions

When Status Report panel hierarchy, labels, display behavior, or related messages change, product repos maintain a UI BD under `docs/business-definitions/` (e.g. `PanelStatusReport`) — [business-definitions.md](../../business-definitions.md). Keep BD concise and business-oriented; SP/query detail stays in product `docs/db-model.md`.

## Non-goals (V1)

- Header KPI cards
- Enabled Status filter options (control reserved disabled)
- Dynamic card page size / card height fill
- App-configurable Cards page size
- Product-local Cards/Table persistence (platform `CardsTablePreference` only)
- Generic user-preferences framework / preference registry
- Editable maintenance on Status Report
- PE platform process-list API
- Status Report–specific typed filter UI (belongs on BoGrid)
- Public / app-customizable `BoPager` component
- Collapsible Status Report sections

## Gallery / examples

Gallery Status Report golden harness (SHARED-UI) demonstrates definition + mocked server page + Table Filters on / Cards Filters off / 5 cards per page + Cards↔Table mode switch (Table must mount without circuit exception; `BoGrid` uses named `Columns`) + shared pagination chrome parity. STANDARDS win on conflict — [example-governance.md](../example-governance.md).

## Lesson learned — UI Smoke Layer 1 (informational)

Invalid `BoGrid` composition (bare `BoGridColumn` as ChildContent) caused a Cards→Table circuit termination that compile-time checks missed. That class of failure (route open, mode switch, render/startup exception) is what **UI Smoke Layer 1** is intended to detect. Do **not** expand Layer 1 into Status Report workflow assertions — record the connection as a lesson learned only.
