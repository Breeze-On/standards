<!-- Classification: AA; Scope: platform; Domain: UI; Capability: Patterns -->
# Status Report

Owner: breezeon-system-shared-ui (platform page pattern) · product apps supply definition + data contract

Related: [page-archetypes.md](page-archetypes.md) · [query-driven-retrieval.md](../controls/query-driven-retrieval.md) · [grids.md](../controls/grids.md) · [toggle.md](../controls/toggle.md) · [icons.md](../foundations/icons.md) · [process-view.md](process-view.md) · [page-footer-actions.md](page-footer-actions.md) · [page-states.md](page-states.md) · [shell.md](../shell/shell.md) · [ADR-008](../../../decisions/ADR-008-query-driven-data-retrieval.md) · [ADR-024](../../../decisions/ADR-024-platform-process-root.md) · [ADR-027](../../../decisions/ADR-027-request-number-and-sequence-allocation.md) · [database.md](../../database.md) · [application-branding.md](../shell/application-branding.md) · [business-definitions.md](../../business-definitions.md)

## Purpose

Cross-application **browse / search / open** surface for Process records. Status Report is a **locked specialization of the List archetype** for **Default-IA Product Applications**. It does **not** apply to the Platform Admin Application (EAC), the SHARED-UI Gallery Host, Shared Libraries, or Process Engine hosts.

**STANDARDS are self-sufficient.** Implement this pattern from this document plus [database.md § Status Report stored procedure implementation](../../database.md#status-report-stored-procedure-implementation) and [using-data-entities.md](../../../architecture/data-entities/using-data-entities.md) Lookup Projection. **QCR and INV are not reference implementations.** Gallery, product repositories, and `architecture/applications/` are **optional** consumer illustrations. They are **never required** to understand Mandatory platform pattern, Keyword, sort, export, or SP rules.

## Mandatory platform pattern

Status Report is a **mandatory BreezeOn platform pattern** for **Default-IA Product Applications** (unless requirements explicitly exclude it). Status Report standards apply to all in-scope Default-IA Product Applications by default.

Applications **must** host SHARED-UI `BoStatusReportPage` with a `BoStatusReportDefinition`. Applications **must not** invent alternate Status Report page hierarchies, Filters/Data structure, toggle design, pagination behavior, Export footer placement, Open Process behavior, card chrome (except documented product layout exceptions for SecondaryFields arrangement only), typography, spacing, colors, or table styling.

### Customization matrix (locked)

| Apps may customize | Apps must not customize |
| --- | --- |
| Columns (via definition) | Page hierarchy / section structure (Report → Filters + Data) |
| Card field selection (`PrimaryFields` / `SecondaryFields` FieldKeys only) | Cards/Table toggle design or Filters-row placement |
| Additional section-level filters (via definition) | Pagination behavior, Export footer behavior, Open Process behavior |
| SecondaryFields **arrangement** (e.g. how many per row) | Card container chrome, hover, icon tile recipe, truncation behavior |
| | Read-only value truncation rules, table styling |
| | Custom filter dialogs |
| | Data section collapsibility; Filters collapse defaults |
| | Filter row weights |

## Route and IA

| Concern | Contract |
| --- | --- |
| Route | `/status-report` ([navigation.md](../shell/navigation.md)) |
| Subtitle / icon | [application-branding.md](../shell/application-branding.md) — page icon `Dashboard` (**not** the Report section icon) |
| AuthZ | Typical `REPORT` (or `ADMIN`) page capability; Home/nav/page visibility parity |
| Footer | **On** (`ShowFooter=true`) — **Export to Excel only** (left-aligned). Not Save+Submit `BoPageFooterActions`. Future footer actions require separate design/governance approval |
| Header | AppTitle + SubTitle only (no Status Report header cards in V1) |
| Lifecycle | SHARED-UI `BoStatusReportPage` owns `IBoPageLifecycle.CompleteHandoffOrRunAsync` on arrival ([page-states.md](page-states.md)). **Ready only after the initial query result is applied to the rendered view model** (Cards/Table `_rows` / cache). Structural chrome alone does **not** qualify. Hosts supply query delegates only — do **not** MarkStableEnough around an empty shell. Zero-row apply is ready; query failure uses the standard failure path (Freeze must not stick). Later filter/sort/page/toggle/viewport/refresh use normal reload — **not** page-arrival lifecycle. Export remains op-scoped `IBoPageFreezeService.RunAsync`. |

## Composition (locked)

```text
BoStatusReportPage (SHARED-UI) + shell footer
└─ BoSectionMain Report SEC-STATUS-REPORT
   Icon: BoIcon Name="DataBarVertical" Variant=Filled Size=16
   IsCollapsible=false
   ├─ BoSectionSub Filters SEC-STATUS-FILTERS
   │   Icon: BoIcon Name="Filter" Variant=Regular Size=16
   │   IsCollapsible=true; Expanded=true default
   │   └─ BoRow (target total weight 6):
   │       Keyword | Status Weight=1 (disabled V1) | AdditionalFilters Weight=1 each | Cards/Table BoToggle Weight=1
   └─ Data (immediately below Filters)
        Cards: BoSectionSub Data — fixed workspace (header + scroll region + bottom pager)
        Table: BoGrid owns Data section (Title + Filters HeaderActions)
        └─ Cards XOR Table + shared internal pagination chrome

Shell page footer (BoAppFooter):
└─ BoStatusReportFooterExport — left-aligned Export to Excel (DocumentTable Regular)
   Bridged via scoped BoStatusReportExportHost (body/footer are siblings)
```

**No Actions section.** Hosts wire `ShowFooter=true` on Status Report routes and render `BoStatusReportFooterExport` in `FooterContent`.

**Icon registration DoD:** When this pattern names a `BoIcon` Name/Variant, SHARED-UI `BoIconResolver` **must** register that glyph in the same change set.

**Mode toggle copy-source:** `SelectedToggleKey` + `ToggleRequested` only — [toggle.md](../controls/toggle.md). **Never** bind `Value` / `ValueChanged` on `BoToggle`.

### Filters collapsibility (locked)

- Filters Sub is **collapsible**; default **Expanded**.
- Reuse `BoSectionSub` disclosure patterns.
- When collapsed, available height returns to the Data workspace.
- Future Status Report pages use collapsible Filters by default unless a documented exception exists.
- Data remains **non-collapsible**.

## Display modes

| Mode | Default | Behavior |
| --- | --- | --- |
| **Cards** | **Fallback when no preference** | Definition-driven cards; PrimaryFields (no labels, 14px bold) + SecondaryFields (`BoFieldReadOnly`; labels unchanged; values 12px bold — scoped exception); whole-card open |
| **Table** | Toggle | `BoGrid` ReadOnly + Server `QueryMode` owns Data section; named **`Columns`** fragment; leading Open column `FilterKind=Action` (not sortable). Visible data columns with definition `Sortable` (default **true**) use **`BoGrid` header sort** — click / Enter / Space cycles **Asc → Desc → Off** with `ArrowSortUp` / `ArrowSortDown` on the active column ([grids.md](../controls/grids.md)). Sort is **server query** (`SortColumn` / `SortDirection` on `BoQueryRequest` — **semantic FieldKeys**). Default unsorted contract remains RequestedDate DESC (that column is often hidden). Product `{AppSchema}.P_GET_StatusReport` must honor semantic FieldKeys of Sortable visible columns (formatted Request Number, people DisplayName, formatted lookup text, dates, SQL-expressible calculated columns). Host-side ordering of the **full filtered** set is allowed only for documented non-SQL-expressible calculated columns — never UI client-page sort. |

**CardsTablePreference (locked):** cookie `bo-cards-table-mode` via `IBoCardsTablePreferenceService` — unchanged contract (see prior AA). Do **not** reuse for Process History Feed\|Table.

### Card chrome (locked — independent of Home nav cards)

Status Report cards **must** look similar to Home destination cards but **must not** share Home components/classes (`BoNavCardStyle*`, `.bo-nav-card*`, `BoHomeNavCardIcon`).

| Element | Contract |
| --- | --- |
| Structure | Top: icon tile + PrimaryFields · horizontal rule · Bottom: SecondaryFields |
| Padding | **18px** top/bottom (`1.125rem`); **24px** left/right (`1.5rem` / `--bo-space-lg`) |
| PrimaryFields | No labels. Calibri **14px** (Body) **Bold 700**. Keep existing alignment and ellipsis. Icon tile and glyph size unchanged |
| Separator | Full content width (respects card left/right padding). **14.4px** (`0.9rem`) above and below |
| SecondaryFields | `BoFieldReadOnly`. Labels stay the platform **10px bold uppercase** field-label chrome. Values: Calibri **12px** (Meta) **Bold 700** — scoped Status Report card exception to global `BoFieldReadOnly` 14px Semibold. SHARED-UI CSS: `StatusReportCardFieldsFontStyle` under `.bo-status-report-card` only |
| Icon | Open/view glyph (`BoIcon Name="Open"` Filled — not page `Dashboard`) in Primary/OnPrimary rounded tile; **compact rem-based** size (not Home hub `clamp`); scales with browser zoom |
| Hover | Home-parity lift/shadow/border/gradient/icon motion under `.bo-status-report-card*` only |
| Open | Entire card is native `target=_blank` link when AE+PGUID known (Ctrl+Click stays on current tab); Table Open icon same; not EyeLines-only |
| Truncation | Platform standard: `BoFieldReadOnly` `IsWrapping=false` — single-line ellipsis; conditional overflow tooltip **only when truncated** |

SecondaryFields **layout** defaults to the platform auto-fit CSS grid (`repeat(auto-fit, minmax(12rem, 1fr))`) when row packing is omitted. Truncation behavior does **not** vary. Product CSS packing of all secondaries onto one row is a documented exception, not the default.

### Cards workspace (locked — Cards mode only)

Status Report is the **first consumer**, **validation host**, and **implementation vehicle** for the platform [scroll workspace](../layout/scroll-workspace.md) pattern (Shared UI CSS — no `BoScrollWorkspace` component). Future fill workspaces with scroll + discrete paging must reuse that proven pattern.

```text
Data section header — fixed / always visible
.bo-scroll-workspace
  ├─ .bo-scroll-workspace__viewport  (workspace chrome edge overlays)
  │    └─ .bo-scroll-workspace__body.bo-scroll  (+ Status Report card hover-lift padding as needed)
  └─ .bo-scroll-workspace__footer → BoPaginationChrome  (bottom-anchored even with 0/1/few cards)
```

- Cards scroll host is a **primary scrollport**: markup **must** compose `.bo-scroll-workspace__body` + **`.bo-scroll`** in the same change set. Do **not** invent Status Report–specific scrollbar or edge-fade CSS — [shell.md § Scrollbar chrome](../shell/shell.md#scrollbar-chrome-locked--boscroll-ssot) · [shell.md § Scroll overflow affordance](../shell/shell.md#scroll-overflow-affordance-locked--boscroll-edge).
- Page must **not** scroll due to card overflow.
- Footer spacing is **footer-owned** (`.bo-scroll-workspace__footer` tokens); Data section body **padding-bottom is 0** so parent padding does not create under-pager gap — [scroll-workspace.md § Footer spacing ownership](../layout/scroll-workspace.md#footer-spacing-ownership-locked).
- Export is **not** part of the Data workspace and must not affect pager placement.
- Table mode keeps fill-mode `BoGrid` + dynamic page size (anchored pager via grid flex-fill — not the Cards scroll host).

### Pagination (locked)

| Mode | Page size |
| --- | --- |
| **Cards** | Platform-fixed **5** — **not** app-configurable |
| **Table** | Host-driven dynamic `PaginationSize` via `boViewportPageSize` (fill vertical space; clamp 5–40). Filter disclosure show/hide **must** call `boViewportPageSize.notify` so chrome height is remeasured — do not fork a Status Report–only calculator |

Always show the pager. **Anchored paging** is the platform default for this fill workspace — pager remains visible and outside the scrollport; leftover height is absorbed by the Cards scroll body or Table wrap, never as a dead band under the pager — [scroll-workspace.md § Anchored paging](../layout/scroll-workspace.md#anchored-paging-platform-default). Changing keyword, Status, column filter, sort, or app section filter **resets to page 1**. Shared `BoPaginationChrome` parity with `BoGrid` — no public `BoPager`.

## Filtering

### Filters row (both modes)

- Keyword (300 ms debounce; no Apply)
- Status (always visible; V1 **disabled** empty placeholder)
- Cards/Table toggle on the **same row** (trailing Weight=1)
- Future app-specific filters via definition only (Weight=1 each)

### Keyword (locked — server contract)

`@Keyword` is product-owned in `{AppSchema}.P_GET_StatusReport` (and any EF/in-process fallback). It **must** match **user-visible** values for searchable Status Report fields — not only raw storage columns. Cards and Table use the same query contract.

| Rule | Expectation |
| --- | --- |
| Display parity | Keyword matches what the user sees on the card/table. If Request Number is computed (`SequenceDisplay` + `Sequence` / `DRAFT` via shared `IRequestNumberFormatter` semantics — [ADR-027](../../../decisions/ADR-027-request-number-and-sequence-allocation.md) · [generate-sequence-capability.md](../../../architecture/process-runtime/generate-sequence-capability.md)), the SP **must** search that **composed** Request Number. Searching `SequenceDisplay` alone is **insufficient** (stored prefix vs padded sequence / `DRAFT`) |
| Lookup parity | Data Entity columns search the **formatted** visible value (Description, Code, or `Code - Description` per definition). Raw projection comes from EAC Lookup Projection ([using-data-entities.md](../../../architecture/data-entities/using-data-entities.md)); the product SP composes displayFormat. Searching persisted Code while the UI shows Description is a **defect**. Do **not** use SearchAsync/ResolveAsync as the list Keyword engine |
| Searchable columns | Every column with effective `Searchable=true` (default for Text / Lookup / People when Visible and non-action) **must** be covered by the Keyword predicate. Dates / Numbers / Action / calculated fields are typically `Searchable=false` unless the product explicitly opts in |
| People | People columns match `Identity.Users.DisplayName` (same display family as Status Report / Process View `BoPeopleDisplay`) |
| Materialization | Do **not** reuse a SQL CTE across Count + page SELECT (SQL Server CTEs are **single-statement** — second use fails with `Invalid object name` and forces a narrower fallback). Prefer `#temp` / table variable / one statement |
| Fallback parity | If the host falls back when the SP is unavailable, the fallback **must** implement the **same** Keyword field set (including people + composed Request Number). A silent narrower Keyword is a **defect** |
| Documentation | Product `docs/db-model.md` lists Keyword target fields for `{AppSchema}.P_GET_StatusReport` |

**Anti-patterns:** Keyword only on `SequenceDisplay` / raw `Sequence` / `ProjectCode` while cards show people or formatted Request Numbers; multi-statement `;WITH Base … SELECT COUNT FROM Base; SELECT … FROM Base;`.

### Filters row weights (locked)

Row target total weight = **6**.

| Slot | Weight |
| --- | --- |
| Status + Toggle + each app extra filter | **1** each |
| Keyword | **`6 − count(non-keyword controls on the row)`** (minimum **1**) |

### Table column filters

- **Table:** `ShowFiltersButton=true` — BoGrid Filters in Data `HeaderActions`.
- **Cards:** no Filters button; Filters section controls only.
- **Visible-value parity (locked):** `@FiltersJson` predicates use the **same formatted values** the user sees (composed Request Number, people DisplayName, composed lookup text). Lookup Equals/Contains match that string — **not** persisted Code. This overrides [grids.md](../controls/grids.md) “Lookup Equals/In via Server mapping” **for Status Report only**. Apply filters **before** sort and page in `{AppSchema}.P_GET_StatusReport`. Do **not** filter the already-paged page in the host.

## Definition model

`BoStatusReportDefinition` (SHARED-UI):

```text
Columns[] — FieldKey (semantic report contract / SortColumn / Values key — not UI BD fieldCode, not storage *Code / Sequence / *UserGUID when display differs),
            Label, DataType, Visible, Searchable, Exportable, Sortable, Filterable,
            IsAction, IsCalculated, DisplayControl, DataEntityCode, LookupDisplayFormat
Filters[] — section-level (Status reserved disabled)
CardDefinition — PrimaryFields[] / SecondaryFields[]  (semantic FieldKeys)
```

UI BD `fieldCode` remains panel hierarchy identity. Product hosts map fieldCode → semantic FieldKey. Platform Filter/Report section Codes: `SEC-STATUS-REPORT`, `SEC-STATUS-FILTERS` (Data is the non-collapsible workspace below Filters).

## Data and server query

- Purpose: access **Process** records for the current Application Context (`ApplicationEnabledGUID`).
- Product-owned primary contract: `{AppSchema}.P_GET_StatusReport` — [database.md](../../database.md) · [ADR-008](../../../decisions/ADR-008-query-driven-data-retrieval.md). Procedure **body** (FieldKey sort, `RequestNumberDisplay` projection, deterministic paging, export sentinel): [database.md § Status Report stored procedure implementation](../../database.md#status-report-stored-procedure-implementation).
- Pipeline: **Filter → Sort → Pagination**. Do **not** load all rows into the browser (except Export exception).
- Parameters (universal): `@Keyword`, `@FiltersJson`, `@PageNumber`/`@PageSize`, `@SortColumn`/`@SortDirection`, `@ApplicationEnabledGUID`, `@UserGUID`, `@LanguageCode`, `@TotalCount OUTPUT`.
- `@Keyword` semantics: [Keyword (locked — server contract)](#keyword-locked--server-contract) above.
- `@SortColumn` is the **semantic** FieldKey (plus locked hidden `RequestedDate`). Unknown values fall back to RequestedDate DESC.
- Lookup columns: join EAC Lookup Projection; compose application displayFormat in the product SP; visible-value parity on that formatted string. Lookup Projection is an **EAC platform capability** — this page is a consumer, not the owner.
- SQL-expressible calculated values that participate in search/sort/filter/export/page belong in the SP ([database.md](../../database.md#status-report-stored-procedure-implementation)).
- Semantic FieldKey for the column is **`RequestNumber`**. `RequestNumberDisplay` is the SP **result alias** (and `ORDER BY` / Keyword expression) for display/search/sort/filter/export parity with [ADR-027](../../../decisions/ADR-027-request-number-and-sequence-allocation.md) `IRequestNumberFormatter`. Map `@SortColumn = N'RequestNumber'` → `RequestNumberDisplay`. It is **not** a persisted column. Digit width is product `ProcessSequenceOptions`, not a Status Report standard.
- Host: `BoLatestWinsQuery` + `BoQueryRequest`; cache = current page only.

### Default sort (locked — server query contract)

When no explicit user sort exists, SHARED-UI `BoStatusReportPage` **must** submit:

- `SortColumn = RequestedDate`
- `SortDirection = Descending`

Status Report stored procedures / query handlers perform the ordering. **No** client-side sorting of the current page. **No** post-query in-memory reordering of an already-paged result set. Pagination operates on already-sorted server-side results. Host-side ordering of a full filtered set is allowed only for documented non-SQL-expressible calculated columns. Scope is **Status Report only** — do not apply to unrelated pages/SPs/grids.

Table header sort uses the Grid Family cycle and chrome ([grids.md](../controls/grids.md) sortable headers). Action / hidden columns stay `Sortable=false`.

## Open Process (locked)

- Whole card (Cards) or Open column (Table) opens Process View in a **new browser tab**
- URL: `/process-view?AE={ApplicationEnabledGUID}&PGUID={ProcessGUID}` — [process-view.md](process-view.md)
- SHARED-UI open helper; user-gesture click only

## Export to Excel (locked)

| Rule | Contract |
| --- | --- |
| Placement | **Shell page footer**, left-aligned (`BoStatusReportFooterExport` + `BoStatusReportExportHost`) — **not** Filters, Data, or pagination |
| Governance | **Export-specific.** Future Status Report actions must **not** automatically go in the footer |
| Loading | `IBoPageFreezeService.RunAsync` until download triggers ([page-states.md](page-states.md)) |
| Visibility | Cards and Table; remains available when Filters are collapsed |
| Scope | **All** rows matching active filters — not current page only (ADR-008 exception). SHARED-UI sends `PageNumber = 1`, `PageSize = int.MaxValue` (`2147483647`); the product SP treats that sentinel as the full filtered set (no silent row cap) — [database.md § Status Report stored procedure implementation](../../database.md#status-report-stored-procedure-implementation) |
| Columns | Visible + Exportable |
| Filename | `Status Report - {AppName} - {UserLocalDate}.xlsx` |
| Worksheet | `Data` |
| Button icon | `BoIcon Name="DocumentTable" Variant=Regular Size=16` |

Do **not** use initiation `BoPageFooterActions` (Save+Submit) for Export.

## Local process sample seed (mandatory)

Status Report must not ship against an empty local Process table. Product `dev-reset` applies **`sql/seed/`** after `seed/eac` so a developer can exercise Cards, Table, Keyword, sort, pagination, export, Open → Process View, Process History, child grids, lookup display, and SQL-expressible calculated fields without creating requests by hand.

| Floor | Contract |
| --- | --- |
| Processes | **15–20** varied rows in the Application Context used for local Status Report (enough for Cards page size 5 and Table default 15) |
| Identity | Unique `ProcessGUID` from `Global.P_POST_Process` (never app-minted; never direct `INSERT` into `Global.Process`) |
| Variety | Multiple lookup Codes, people, dates, and calculated totals; draft **and** sequenced Request Numbers when the product supports drafts |
| History | **3–8** `Global.P_POST_ProcessHistory` rows per process (varied step/option, user, timestamp, comments) |
| Child grids | **3–5** realistic rows per child collection the process owns |
| Hosted | Local Docker only — do **not** apply to DEV / UAT / PRD by default |

Empty `sql/seed/` (or schema-only seed) is **not** Status Report Done. Document the seed in product `sql/seed/README.md` and `docs/db-model.md`. Platform apply rules: [database.md](../../database.md) § `sql/seed/`.

## Enforcement

| Mechanism | Effect |
| --- | --- |
| Locked `BoStatusReportPage` | No structural forks |
| `BoStatusReportDefinition` + validators | Columns/cards/filters only variance path |
| Definition-driven cards only | No app Razor card templates |
| `BoStatusReportExportHost` + footer helper | Export footer wiring without body/footer cascade |
| Shared internal pagination chrome | Cards/Table visual parity; no public `BoPager` |
| This standard + bootstrap checklist | Review gate |
| Gallery golden harness | Copy-source aligned to STANDARDS |
| UI Business Definition Completion Gating | Same-change-set labels/hierarchy |
| Agent rules | Refuse custom Status Report pages; Keyword/sort/filter on storage columns while the UI shows composed values; Search/Resolve as list projection; filtering or sorting the already-paged page; omitting `@UserGUID` / `@LanguageCode` |

## UI Business Definitions

When Status Report panel hierarchy, labels, display behavior, or related messages change, product repos maintain a UI BD under `docs/business-definitions/` (e.g. `PanelStatusReport`) — [business-definitions.md](../../business-definitions.md).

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
- Actions section on Status Report
- Automatic placement of non-Export actions in the footer

## Gallery / examples

Gallery (and any product page) is an **optional** illustration of chrome. Agents **must not** open Gallery, or any product repository, to learn Mandatory platform pattern, Keyword, sort, export, Lookup Projection, or SP rules. When Gallery is used as a copy-source **after** this SSOT, STANDARDS win on conflict — [example-governance.md](../example-governance.md). The Golden Harness may show: page-owned arrival; collapsible Filters; Keyword/Status/Toggle one row; Cards workspace + bottom pager; footer Export; default RequestedDate DESC; Cards↔Table preference; BoGrid named `Columns`. Sample data **must not** use a product application code as if it were the pattern.

## Lesson learned — UI Smoke Layer 1 (informational)

Invalid `BoGrid` composition (bare `BoGridColumn` as ChildContent) caused a Cards→Table circuit termination that compile-time checks missed. That class of failure is what **UI Smoke Layer 1** is intended to detect. Do **not** expand Layer 1 into Status Report workflow assertions.
