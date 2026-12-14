<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: ProcessRuntime -->
# Status Report (Request Number parity)

## Purpose

Require Status Report Request Number display, keyword search, sort, filter, and export to match shared `IRequestNumberFormatter`.

## Business Purpose

The Request Number a person sees on Status Report is the same value they see on initiation and Process View, including `DRAFT` and digit padding.

## Owner

Architecture owns the parity rule and the formatter semantics ([generate-sequence.md](generate-sequence.md) · [ADR-027](../../../decisions/ADR-027-request-number-and-sequence-allocation.md)).

The product owns `{AppSchema}.P_GET_StatusReport` and must implement that rule. SHARED-UI owns Status Report page behavior ([status-report.md](../../../docs/ui/patterns/status-report.md)). This contract does not redefine the page.

## Execution Owner

The product stored procedure computes `RequestNumberDisplay` at query time. SHARED-UI submits semantic FieldKey `RequestNumber` and renders the procedure result. The formatter implementation remains `IRequestNumberFormatter` in Process Engine; SQL duplicates its semantics.

## Storage

No Request Number column. `RequestNumberDisplay` is a query projection alias and result field only. It is not a Process column, not an extension column, and not a persisted business value.

Source columns are `{UniqueCode}.Process.SequenceDisplay` and `Sequence`, plus the product digit width (`ProcessSequenceOptions` / `ProcessSequence:Digits`).

## Inputs

- `SequenceDisplay` and `Sequence` from the application Process row
- Digit width from product `ProcessSequenceOptions` (default **4** when unset). Digit width is not a Status Report standard
- Status Report query parameters from [database.md](../../../docs/database.md) § Status Report stored procedure implementation, including `@Keyword` and `@SortColumn = N'RequestNumber'`

## Outputs

One composed value per row, aliased `RequestNumberDisplay`, reused for the result, Keyword, sort, filter, and export:

- `Sequence` null → `SequenceDisplay + "DRAFT"` (bare `DRAFT` when display is empty)
- `Sequence` set → `SequenceDisplay + Sequence` padded to the digit width, never truncated

`@SortColumn = N'RequestNumber'` maps to `RequestNumberDisplay`. Semantic FieldKey remains `RequestNumber`.

## Extension Points

Product columns, filters, and card fields stay in the product Status Report definition. The Request Number expression is not a product formula. Product `docs/db-model.md` may record the app's current digit configuration as an implementation note.

Prefer the host passing the live digit width into the procedure when the product must change width without editing the procedure body.

## Required Dependencies

- [generate-sequence.md](generate-sequence.md) formatter semantics (`IRequestNumberFormatter`)
- `{AppSchema}.P_GET_StatusReport` — [database.md](../../../docs/database.md)
- Sequence columns on `{UniqueCode}.Process`

## Consumer Must

- Compute the composed Request Number once per row (for example `CROSS APPLY`) and reuse that expression for Keyword, `ORDER BY`, filters, export, and the result column.
- Name the alias `RequestNumberDisplay`.
- Match `IRequestNumberFormatter`: pad, never truncate; `DRAFT` when `Sequence` is null; empty display allowed.
- Include `RequestNumberDisplay` on every page and export result set, with `ProcessGUID`, `ApplicationEnabledGUID`, and `RequestedDate`.
- Search, sort, filter, and export the composed value the user sees.

## Consumer Must Not

- Persist `RequestNumber` or `RequestNumberDisplay`.
- Search or sort `SequenceDisplay` alone, or raw `Sequence`, as a substitute for the composed Request Number.
- Invent a second formatter, a SQL function with different rules, or an application prefix that `IRequestNumberFormatter` does not apply.
- Treat drift between Status Report SQL and `IRequestNumberFormatter` as acceptable. **Drift is a defect.**

## Platform Must

- Keep `IRequestNumberFormatter` as the semantic source of truth (default digits 4; pad, never truncate; `DRAFT` rule above).
- Document the `RequestNumber` FieldKey and `RequestNumberDisplay` alias in the Status Report procedure standard.
- Treat a Status Report expression that disagrees with the formatter as a defect to fix in the product procedure.

## Platform Must Not

- Add a persisted Request Number column to satisfy Status Report.
- Define digit width inside the Status Report UI standard.
- Provide a different Request Number rule for Cards, Table, Keyword, or export.

## Reference Implementation

No product is the definition of Status Report. Formatter semantics in [generate-sequence.md](generate-sequence.md) and the procedure rules in [database.md](../../../docs/database.md) are the standard. INV may illustrate a conforming `RequestNumberDisplay` expression; it does not replace this contract.

## Current Implementation

Shared formatter behavior (`IRequestNumberFormatter`):

- Null `Sequence` → `sequenceDisplay + "DRAFT"`.
- Otherwise → `sequenceDisplay` plus `Sequence` formatted to `D{digits}`.
- Null or empty display is allowed (`DRAFT` or `0001` at the default width).
- Digits come from `ProcessSequence:Digits`, default 4. Changing digits re-pads on read. Values are never truncated.

Status Report SQL must stay semantically identical to that formatter. There is no separate SQL function. The procedure computes `RequestNumberDisplay` once and uses it for Keyword, sort, and the result. Unknown `@SortColumn` values fall back to `RequestedDate DESC`. Map `@SortColumn = N'RequestNumber'` to `RequestNumberDisplay`.

Page behavior (cards, table, export sentinel, open Process View) remains [docs/ui/patterns/status-report.md](../../../docs/ui/patterns/status-report.md).

## Future Direction

No approved future change to Request Number parity.

## Related Standards

- [generate-sequence.md](generate-sequence.md)
- [ADR-027](../../../decisions/ADR-027-request-number-and-sequence-allocation.md)
- [database.md](../../../docs/database.md) § Status Report stored procedure implementation
- [docs/ui/patterns/status-report.md](../../../docs/ui/patterns/status-report.md)
- [ADR-008](../../../decisions/ADR-008-query-driven-data-retrieval.md)
