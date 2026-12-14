<!-- Classification: AA; Scope: platform; Domain: UI; Capability: Patterns -->
# UI — Process Request section

Owner: UI

Mandatory baseline section for every BreezeOn product application that creates or edits a process instance. Related: [page-development.md](../page-development.md), [page-archetypes.md](page-archetypes.md), [ux-conventions.md](ux-conventions.md), [forms.md](../controls/forms.md), [initiation-experience.md](initiation-experience.md), [page-footer-actions.md](page-footer-actions.md), [process-persistence.md](process-persistence.md), [process-view.md](process-view.md), [actions-area.md](actions-area.md), [database.md](../../database.md) § Process table convention, **[application-bootstrap-checklist.md](../../application-bootstrap-checklist.md)** (New Application Checklist), **[business-definitions.md](../../business-definitions.md)** (UI BD hierarchy Codes).

Current reality: contract + naming + layout + field definitions. **Implementation is application-owned** — do **not** ship a SHARED-UI reusable Process Request package/component. Each app owns its Razor, typed model, and persistence so future apps may extend fields, visibility, or editability without breaking other applications.

**Hierarchy identity (hard):** SectionCode `SEC-001` (`BoProcessRequestDefaults.SectionKey`); tab Codes `TAB-001` Request Details / `TAB-002` Process History. Labels are presentation only — do **not** use label-shaped keys as identity.

## Mandatory placement (Tier 2 — STANDARD)

### Initiation (New Request / editable process)

| Layer | Required value |
| --- | --- |
| First tab | **Request Details** |
| First section within that tab | **Process Request** |

Future applications may add additional tabs and additional sections **below** Process Request inside Request Details. They must not move Process Request out of this position on initiation.

Typical host: the product **New Request** page (and later open-process Detail/Edit). Composition follows the **default initiation experience**: header `BoTabs` (Request Details, Form outlined icon) → `BoTabPanels` → sections → rows → fields; shell **footer** Save+Submit via `BoPageFooterActions` — [initiation-experience.md](initiation-experience.md) · [page-footer-actions.md](page-footer-actions.md). Do **not** place an Actions-area Save|Discard on default initiation.

### Process View (locked — do not deviate)

| Layer | Required value |
| --- | --- |
| Tab | **Process History** |
| First section within that tab | **Process Request** (Request Number, Initiator, Requested Date) |
| Below Process Request | Process History grid — [process-history.md](process-history.md) |

**Do not** place Process Request under the **Request Details** tab or the **Summary** tab on Process View. Request Details mirrors initiation Request Details (and other business sections) only. SSOT: [process-view.md](process-view.md) · [process-history.md](process-history.md).

## Required layout

**Row 1** (inside section Process Request):

| Position | Field |
| --- | --- |
| Left | Request Number |
| Middle | Initiator |
| Right | Requested Date |

Use `BoRow` with **exactly three** field children (equal `Weight` / default **1** unless a documented exception). Request Number is **left of** Initiator. Do not invent free-floating fields. Do **not** add `BoEmptyField` siblings to compress or left-align fields — that shrinks each field’s share ([layout.md](../layout/layout.md) § Weight). Same three-field rule applies on Process View (read-only) — [process-view.md](process-view.md).

## Field definitions

### Request Number

| Aspect | Contract |
| --- | --- |
| Label | Request Number |
| Control (initiation) | `BoTextField` with **`Disabled="true"`** (not `ReadOnly`, not `BoFieldReadOnly`) |
| Control (Process View) | `BoFieldReadOnly` (read-only display parity with other Process View scalars) |
| Source | Computed via shared `IRequestNumberFormatter` from `SequenceDisplay` + `Sequence` (or `DRAFT` when sequence is null) — **never** a persisted column. Applications must not invent an alternate formatter. |
| Digits | Host `ProcessSequence:Digits` (default 4) — [ADR-027](../../../decisions/ADR-027-request-number-and-sequence-allocation.md) |
| Initiation resolve (required) | Call `IProcessMetadataResolver.ResolveSequenceMetadataAsync` with a `ProcessContextSnapshot`, then bind Value via `IRequestNumberFormatter.FormatInitiationDisplay(metadata)`. **Do not** format from an unset model `SequenceDisplay` — that silently yields bare `DRAFT` and ignores configured `sequence-display`. |
| Pending (initiation) | Until **every** bracket token in Variables `sequence-template` **and** `sequence-display` has a non-whitespace process-context value (`ResolvedProcessMetadata.AllTokensSatisfied`), leave **Value empty** (`FormatInitiationDisplay` returns `null`) and show Placeholder **`Pending below selections...`** (app resource; fr-CA localized). Do **not** show a partial/token-stripped Request Number. |
| Satisfied draft (initiation) | When tokens are satisfied and `Sequence` is null → resolved `SequenceDisplay` + `DRAFT` (e.g. `QCR-DRAFT`). Bare `DRAFT` is valid **only** when the AE Variable resolves to `""`. |
| Disabled / Required | Initiation: `Disabled=true`, `Required=false`. Process View: read-only display. |
| Placement | **Left** of Initiator |

Do not bind an editable text field to a `RequestNumber` column. Do **not** hardcode or concatenate an application prefix in product UI. SSOT: [process-metadata](../../../architecture/process-metadata/README.md) · [generate-sequence-capability.md](../../../architecture/process-runtime/generate-sequence-capability.md).

### Initiator

| Aspect | Contract |
| --- | --- |
| Label | Initiator |
| Control | `BoPeoplePicker` |
| Typed entity | `InitiatorUserGUID` |
| Database column | `InitiatorUserGUID` |
| Selection | Single (`AllowMultiple="false"`) |
| Disabled | **Yes** (baseline) |
| Required | **No** (`Required="false"`) |
| Auto-populate | Logged-in user (`UserGUID` from authenticated context) on new process |

Persist **UserGUID** only (string `"D"` format for the picker `Value`; case-insensitive match to hydrated Codes). Never UsersId / Email / UPN / ExternalObjectId. **Initiation (Disabled People Picker):** display **`DisplayName (Email)`** when the user resolves. **Process View (`BoFieldReadOnly`):** display **DisplayName only** via `BoPeopleDisplay` — never show a GUID to end users as the primary label when resolve succeeds ([forms.md](../controls/forms.md)).

### Requested Date

| Aspect | Contract |
| --- | --- |
| Label | Requested Date |
| Control | `BoDateField` |
| Typed entity | `RequestedDate` |
| Database column | `RequestedDate` |
| Mode | Date only (`Mode="BoDateFieldMode.Date"`) |
| Value type | `DateTime?` (never `DateOnly`) |
| Disabled | **Yes** (baseline) |
| Required | **No** |
| Auto-populate | Current **local** calendar date (host locale/timezone) on new process |

## Persistence rules

On **new process** creation:

1. Populate `InitiatorUserGUID` from authenticated user context.
2. Populate `RequestedDate` from the current local date.
3. Obtain `ProcessGUID` from Process Engine **`CreateProcessAsync`** → `Global.Process`. Pass `UserGuid`, `StepCode`, `OptionCode`, and `Comments` so CreateProcess writes the initiation history row. Applications **must not mint** GUIDs and **must not** also call `RecordProcessHistoryAsync` on this path.
4. Persist flat fields to the application’s `{UniqueCode}.Process` **extension** using that `ProcessGUID`. GenerateSequence, when the app runs it, updates `Sequence` on that extension ([generate-sequence-capability.md](../../../architecture/process-runtime/generate-sequence-capability.md)).

Full create order, freeze, and redirect: **[process-persistence.md](process-persistence.md)** · [database.md](../../database.md) § Process table convention · [ADR-024](../../../decisions/ADR-024-platform-process-root.md) · [ADR-028](../../../decisions/ADR-028-process-runtime-ownership-process-engine.md).

Baseline: **no manual user editing** of Request Number, Initiator, or Requested Date. Applications may later enable editing of Initiator / Requested Date or add fields in their own implementation without changing this contract’s required names or placement.

## Application ownership (locked)

| Own in the product app | Do not |
| --- | --- |
| Page / section Razor composition | A SHARED-UI `BoProcessRequest` (or equivalent) package |
| Typed edit model + save orchestration (calls PE `CreateProcessAsync` — includes initiation history — then extension insert and application GenerateSequence) | Cross-app binary coupling for this section; minting `ProcessGUID`; calling runtime SPs directly; a second history write on CreateProcess; a private numbering design or counter table; reimplementing `ResolveSequenceMetadata` or `IRequestNumberFormatter` |
| Product `sql/current_model` `{UniqueCode}.Process` extension | Placing process instance rows in EAC Process Framework metadata tables; owning `Global.Process` |

EAC Process Framework remains **definition metadata** only. Runtime platform root is `Global.Process` (Process Engine); application business fields are `{UniqueCode}.Process`.

## Gallery / copy-source

- `BoPeoplePicker` / `BoDateField`: breezeon-system-shared-ui Gallery `Components.razor` (people-picker, date-field tabs).
- Header tabs + initiation footer: [page-archetypes.md](page-archetypes.md), [shell.md](../shell/shell.md), [initiation-experience.md](initiation-experience.md), [page-footer-actions.md](page-footer-actions.md).

## New-app gate

Mandatory for all future BreezeOn applications — [application-bootstrap-checklist.md](../../application-bootstrap-checklist.md) · [application-development-process.md](../../ai/application-development-process.md) Default UX rules and Step 4/5. New mandatory Process Request / Process table requirements must update the New Application Checklist in the same change set.
