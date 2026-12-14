<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: ProcessHistory -->
# Process History

## Purpose

Define the ENGINE-owned decision ledger: who completed which Process Framework option, with comments, for a `ProcessGUID`.

## Business Purpose

Operators and auditors see an append-only record of business decisions and workflow actions. This ledger is not a field-level audit trail.

## Owner

Process Engine (`breezeon-system-process-engine`) owns the ledger, write and list services, and the display-ready projection. SHARED-UI owns presentation only (`BoProcessHistory`, Table / Feed, `BoProcessHistoryDisplayRow`). EAC owns Process Framework definition metadata that the projection reads. Product applications host the UI and call the Client.

## Execution Owner

ENGINE, via `IEngineProcessRuntimeClient`:

- Initiation row: written inside [CreateProcess](create-process.md) (same ENGINE transaction as `Global.Process`).
- Later actions: standalone `RecordProcessHistoryAsync`.
- Read: `ListProcessHistoryAsync`.

## Storage

`Global.ProcessHistory` (append-only). Process Engine owns the table and `Global.P_POST_ProcessHistory` / `Global.P_GET_ProcessHistoryByProcessGUID`. EAC deploys the pack. Consumers use `ProcessHistoryGUID` (SQL `NEWSEQUENTIALID`). `ProcessHistoryId` is internal.

Columns include `ProcessHistoryGUID`, `ProcessGUID`, `StepCode`, `OptionCode`, `UserGUID`, `CompletedDate`, `Comments` (`NVARCHAR(4000)`), and audit columns. Comments belong on this table. They are not stored on `{UniqueCode}.Process`.

Photo bytes are not stored and are not part of the list projection. SHARED-UI resolves avatars from Identity using `UserGUID`.

## Inputs

Initiation (through CreateProcess, not a second history call):

- `UserGuid`, `StepCode`, `OptionCode`, `Comments`, plus the actor and new `ProcessGUID` from that create.

Standalone record (`RecordProcessHistoryRequest` plus route `ProcessGUID`):

- `StepCode`, `OptionCode`, `UserGuid`, `Comments` (optional), `Actor`

List:

- `ProcessGUID`
- Optional `LanguageCode` for projection labels

## Outputs

Record: `ProcessHistoryGuid`.

List (`ProcessHistoryEntryResponse`), newest first (`CompletedDate DESC`, `ProcessHistoryGUID DESC`):

- `ProcessHistoryGuid`, `Role`, `Name`, `ResponseStatus`, `CompletedDate`, `Comments`, `UserGuid`

The list is the PE projection (`Global.P_GET_ProcessHistoryByProcessGUID`). It consumes Process Framework and Identity. SHARED-UI does not re-sort and does not project Role, Name, or Response Status.

## Extension Points

Consumers choose later workflow actions and call standalone `RecordProcessHistoryAsync` for those actions.

Presentation extension (placement of Comments, Summary Mode) is the UI standard [process-history.md](../../../docs/ui/patterns/process-history.md), not a second ledger.

## Required Dependencies

- [CreateProcess](create-process.md) for the initiation row
- `BreezeOn.ProcessEngine.Client` and `ProcessEngine:BaseUrl`
- Healthy ENGINE — [smoke-test-triple-host.md](smoke-test-triple-host.md)
- Process Framework option metadata (`response-status` and codes the projection displays)

## Consumer Must

- Use the initiation row returned by CreateProcess (`ProcessHistoryGuid`).
- Record later completed options with standalone `RecordProcessHistoryAsync`.
- Pass `UserGuid`, `StepCode`, `OptionCode`, and `Comments` on that call.
- List history through `ListProcessHistoryAsync` and render with SHARED-UI presentation components.
- Keep Comments on the history row.

## Consumer Must Not

- Call `RecordProcessHistoryAsync` on the CreateProcess path.
- `INSERT` into `Global.ProcessHistory` or call `Global.P_POST_ProcessHistory` / `Global.P_GET_ProcessHistoryByProcessGUID` directly.
- Call in-proc `IProcessRuntimeService` history methods from a cut-over consumer.
- Store Comments on `{UniqueCode}.Process`.
- Re-sort the projection or rebuild Role / Name / Response Status in the application.
- Put photo bytes into the history query.

## Platform Must

- Write the initiation row inside the CreateProcess ENGINE transaction.
- Keep standalone record and list on ENGINE.
- Return the display-ready projection in newest-first order.
- Own the ledger SQL in the Process Engine pack.

## Platform Must Not

- Require the consumer to record initiation history as a second call.
- Move ledger SQL or list projection into SHARED-UI or the product database.
- Treat SHARED-UI display models as the runtime contract.

## Reference Implementation

**INV** (`breezeon-corp-fin-inv`) for initiation: CreateProcess writes the history row (`00` / `va` or `00` / `va1`). INV does not call `RecordProcessHistoryAsync` on that path.

Presentation reference for Table and Feed is SHARED-UI `BoProcessHistory`, specified in [process-history.md](../../../docs/ui/patterns/process-history.md).

## Current Implementation

Two write paths exist:

| Path | Who calls it | What it writes |
| --- | --- | --- |
| CreateProcess | Consumer Client, once per new process | Initiation `Global.ProcessHistory` row in the ENGINE transaction with `Global.Process` |
| `RecordProcessHistoryAsync` | Consumer Client for a later completed option | One additional ledger row via `Global.P_POST_ProcessHistory` on ENGINE's connection |

Shipped initiation codes: step `00`, option `va` (Submit) or `va1` (Save), with `UserGuid` and `Comments`.

List is `ListProcessHistoryAsync` → `Global.P_GET_ProcessHistoryByProcessGUID`. Order is `CompletedDate DESC`, `ProcessHistoryGUID DESC`. Projection columns are Role, Name, Response Status, CompletedDate, Comments, and UserGUID, plus `ProcessHistoryGUID`.

SHARED-UI maps that list to `BoProcessHistoryDisplayRow` and renders Table and Feed. It does not own create or list SQL clients.

## Future Direction

Not implemented. Do not design it. Do not implement it. Do not treat it as current behavior.

CompleteTask may later write Process History automatically when a workflow task option is completed. Do not design or implement that write. Do not treat automatic CompleteTask history as a shipped API.

## Related Standards

- [create-process.md](create-process.md)
- [ADR-025](../../../decisions/ADR-025-process-history.md)
- [ADR-028](../../../decisions/ADR-028-process-runtime-ownership-process-engine.md)
- [ADR-019](../../../decisions/ADR-019-process-framework-metadata.md)
- [process-runtime/README.md](../README.md)
- [process-engine/README.md](../../process-engine/README.md)
- [docs/ui/patterns/process-history.md](../../../docs/ui/patterns/process-history.md)
- [process-view.md](../../../docs/ui/patterns/process-view.md)
- [process-persistence.md](../../../docs/ui/patterns/process-persistence.md)
