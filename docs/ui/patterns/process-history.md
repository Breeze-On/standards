<!-- Classification: AA; Scope: platform; Domain: UI; Capability: ProcessHistory -->
# Process History

Owner: breezeon-system-process-engine (ledger + display-ready projection) · breezeon-system-shared-ui (thin History presentation — `BoProcessHistory`, Table/Feed, `BoProcessHistoryDisplayRow`) · product apps (host composition)

Related: [ADR-025](../../../decisions/ADR-025-process-history.md) · [ADR-028](../../../decisions/ADR-028-process-runtime-ownership-process-engine.md) · [process-view.md](process-view.md) · [process-persistence.md](process-persistence.md) · [initiation-experience.md](initiation-experience.md) · [process-runtime](../../../architecture/process-runtime/README.md) · [grids.md](../controls/grids.md) · [toggle.md](../controls/toggle.md)

## Purpose

Cross-application, read-only history of **business decisions and workflow actions** for a process (`ProcessGUID`). Not a field-level audit trail.

## Write triggers

A history row is created only when a Process Framework option is completed:

| Trigger | StepCode | OptionCode |
| --- | --- | --- |
| Initiation Submit | `00` | `va` |
| Initiation Save | `00` | `va1` |
| Workflow task action | task step | chosen option |

Authoritative initiation create: Process Engine `CreateProcessAsync` writes the history row (`UserGuid`, `StepCode`, `OptionCode`, `Comments`). Apps must not also call `RecordProcessHistoryAsync` on that path. Later actions: standalone `RecordProcessHistoryAsync` → `Global.P_POST_ProcessHistory`. Apps must not INSERT or call the SP directly. SHARED-UI owns presentation only (no create/list SQL clients).

## Comments

- Belong to the action; persist on `Global.ProcessHistory.Comments` (`NVARCHAR(4000)`).
- Control: `BoTextArea`, MaxLength 4000.
- Default placement when the app does not override: tab **Additional Information** → section **Additional Information** → Row 1 **Comments** (`BoProcessHistoryCommentsDefaults`).
- Apps may move, hide, or reposition; must not store Comments on `{UniqueCode}.Process`.

## Process View tab content (locked)

```text
Process History tab
  └─ Process Request (Request Number + Initiator + Requested Date) — first section
  └─ BoProcessHistory (SHARED-UI) — section Title "Process History"
        Row: Keyword (BoTextField, left) | Display mode BoToggle Feed|Table (end-aligned)
        Body: Table → BoProcessHistoryGrid  OR  Feed → BoProcessHistoryFeed
```

**Do not** place Process Request under Request Details on Process View. Initiation keeps Process Request on the first tab (Request Details); Process View keeps it on Process History — [process-request-section.md](process-request-section.md) · [process-view.md](process-view.md).

### Summary Mode (locked)

`BoProcessHistory` supports a **Summary Mode** used **only** in the Process View **Summary** tab (`TAB-004`, bottom-right region) — [process-view.md § Summary tab](process-view.md#summary-tab-locked).

| Concern | Summary Mode |
| --- | --- |
| Section Code | `SEC-SUMMARY-HISTORY` (platform-reserved) |
| Comments | **Hidden** (Feed row shows `Role–Name` + Response Status only; no Comments column/slot) |
| Keyword filter | **Hidden** |
| Feed\|Table toggle | **Hidden** |
| Display mode | **Feed locked** (Table not reachable) |
| Status card width | **Full remaining Feed width** via `BoProcessHistoryFeed.FullWidthStatusCard=true` (collapses the Comments grid track). History tab keeps card∶Comments ≈ **1∶3** even when a row omits Comments |
| Section title | **`Process History ({N})`** — **N** = count of already-loaded PE rows (`Items`); no separate count SP / round-trip. Same default title format when `Title` is not overridden (History tab included) |
| Dataset / sort | Unchanged — same PE-projected list, newest-first |
| Section collapse | **Non-collapsible** (`IsCollapsible=false`) when hosted on the Summary tab — [process-view.md § Summary tab exception](process-view.md#summary-tab-non-collapsible-exception-locked). The Process History tab keeps `IsCollapsible="true"` |
| Layout | Fills the **full width** of the Summary **History card** (4px-gap card container; owns its internal scroll; takes **remaining** right-column height after content-sized Open Tasks) — [process-view.md § Summary layout exception](process-view.md#process-view-summary-only-layout-exception-locked) |
| Where used | Summary tab only |
| Default | **Off.** With Summary Mode off, behavior is unchanged: the **Process History tab** keeps Keyword filter, Feed\|Table toggle, and Comments exactly as documented below |

### Display modes (locked)

| Mode | Component | Notes |
| --- | --- | --- |
| **Feed** (default) | `BoProcessHistoryFeed` | Continuous timeline with inline day labels (MMM-dd); Time tag \| vertical track \| avatar \| card; same dataset and filter as Table |
| **Table** | `BoProcessHistoryGrid` | Existing columns/UX unchanged: Role \| Name \| Response Status \| Date \| Comments |

- Mode switch is presentation-only (`BoToggle`); default **Feed** on each page load; no cross-session persistence. **Do not** reuse Status Report `CardsTablePreference` / `bo-cards-table-mode` for Feed\|Table. Feed toggle icon: outlined **Timeline**.
- Keyword, mode toggle, and section chrome keys are **SHARED-UI internal component concerns** — not Business Definitions / reserved business Codes.

### Keyword filter (locked)

- Client-side over the PE-projected list already loaded by the host.
- Match case-insensitive Contains on **Role**, **Name**, and **Response Status** only — **never** Comments.
- Debounce **300ms** (client-side; small datasets). Same filtered set drives Table and Feed.
- Filter **preserves relative order** of matching rows (no re-sort).

## Retrieval

- `Global.P_GET_ProcessHistoryByProcessGUID` returns **display-ready** rows (Process Engine projects Role, Name, Response Status, **UserGUID**; consumes PF + Identity).
- Projection columns: `ProcessHistoryGUID`, `Role`, `Name`, `ResponseStatus`, `CompletedDate`, `Comments`, `UserGUID`.
- **Sort (locked):** `ORDER BY CompletedDate DESC, ProcessHistoryGUID DESC` (**newest-first**). Table and Feed must present the same effective sequence. SHARED-UI must not re-sort.
- SHARED-UI maps to `BoProcessHistoryDisplayRow`. Preferred host: `BoProcessHistory` (Keyword + mode + Table|Feed). `BoProcessHistoryGrid` remains authoritative for Table columns.
- Date: PE returns UTC `CompletedDate`; UI formats with `BoDateDisplay.FormatUtc` (Table) / locale time `HH:mm` as a compact primary-fill / white-bold **time stamp** (`.bo-process-history-feed__time-tag`) left of the Feed timeline. The time stamp layers upper-left **ambient** at **0.4×** nav intensity (same scale as selected `BoTabs` / `BoPanelNavigation`) — platform-owned Shared UI chrome; apps must not restyle — [navigation.md § Ambient material-depth philosophy](../shell/navigation.md#ambient-material-depth-philosophy-locked). Feed inserts **inline day labels** (`MMM-dd` uppercase, e.g. `NOV-29`; same typography as `BoSectionMain` title — 13px / bold / uppercase / normal letter-spacing; Light black / Dark white; left-aligned with Keyword) when the local calendar day changes (`IBoLocaleService` timezone) — not `BoSectionSub` day containers. One continuous vertical rail (soft mask fade at feed top/bottom) with per-event nodes. Newest day first; within a day, latest time first (PE order). Feed row layout: Time tag \| rail + node \| avatar \| fixed status card \| comments (same row, vertically centered).
- Table pagination: **10** rows per page via `BoGrid` client pagination (`IsPagination`, `PaginationSize=10`). Feed is not paginated.
- Comments (Table): **2-line clamp** via shared `BoClampedPlainText` (History keeps end-of-line overlay). **Read more** overlays the end of line 2. **Show less** follows the full value after expand. Expanding grows the row height in place with the same subtle vertical height slide as read-only `BoTextArea` ([motion.md](../foundations/motion.md); reduced-motion is instant) — not BoGrid overlay expand. Short comments omit the toggle. Table columns: Flex; **Comments** `FlexWeight=2`, other columns default 1.
- Comments (Feed): **same horizontal row** as the event, **outside** the status card (`Role–Name` + Response Status only). Card∶Comments ≈ **1∶3** of remaining width (identical card track every row). `BoClampedPlainText` **2-line** clamp with OverlayLastLine Read more / Show less and the same height-slide motion — Comments use full column width before truncating. When Comments empty/whitespace: **omit** Comments (no label/placeholder); status card track width unchanged.
- Empty: standard empty copy for the active mode.
- Avatar (Feed only): hybrid — PE returns `UserGUID`; SHARED-UI `BoAvatar` resolves photo via `IBoUserProfilePhotoService` (scoped cache + in-flight coalescing; warm distinct UserGUIDs). Initials fallback from `Name`: **Tertiary** fill; Light **black** / Dark **white** initials (not Primary fill). Do **not** put photo bytes in the History projection. People Picker remains no-photos V1; History Feed is the documented avatar surface for process actors.
- Host section: `BoProcessHistory` wraps content in `BoSectionMain` with `IsCollapsible="true"` (unbound `Expanded` defaults **true**); **Summary Mode on the Summary tab is non-collapsible** (see Summary Mode table) — Process View collapse rule ([process-view.md](process-view.md) · [sections.md](../layout/sections.md#process-view-collapse-locked)).

## Initiation conventions

See [ADR-025](../../../decisions/ADR-025-process-history.md) and Process Framework authoring: step `00` / `va` / `va1` (Save only on `00`); required option metadata `response-status`.
