<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: ProcessRuntime -->
# CreateProcess

## Purpose

Create the platform process identity and its initiation Process History row in one ENGINE transaction.

## Business Purpose

A process receives one authoritative `ProcessGUID`, bound to an Application Context, with the initiation decision already on the ledger (`UserGuid`, `StepCode`, `OptionCode`, `Comments`).

## Owner

Process Engine (`breezeon-system-process-engine`). SQL definitions are owned by Process Engine. EAC deploys the pack on local reset. Applications consume the ENGINE Client.

## Execution Owner

ENGINE host, called by `IEngineProcessRuntimeClient.CreateProcessAsync` (`ProcessEngine:BaseUrl`).

The ENGINE host opens its own SQL connection. `CreateProcessAsync` writes `Global.Process` (`Global.P_POST_Process`) and the initiation `Global.ProcessHistory` row (`Global.P_POST_ProcessHistory`) in that connection's transaction, then commits. There is no ambient application transaction across the HTTP boundary.

## Storage

| Object | Role |
| --- | --- |
| `Global.Process` | Platform root. SQL generates `ProcessGUID`. Stores `ApplicationEnabledGUID` and audit columns. No Sequence columns. |
| `Global.ProcessHistory` | Initiation ledger row created in the same ENGINE transaction. |

Application business fields live in `{UniqueCode}.Process`, inserted by the consumer after `ProcessGUID` returns. That insert is not part of the ENGINE transaction.

## Inputs

`CreateProcessRequest`:

| Input | Required | Role |
| --- | --- | --- |
| `ApplicationEnabledGuid` | Yes | Application Context binding. See [application-context.md](application-context.md). |
| `Actor` | Audit; blank becomes `LOCAL` | `CreatedBy` / history actor |
| `UserGuid` | Yes (not empty) | Initiation history actor |
| `StepCode` | Yes | Initiation step. Shipped initiation convention: `00` |
| `OptionCode` | Yes | Completed option. Shipped initiation convention: `va` Submit, `va1` Save |
| `Comments` | Optional | Initiation history comments (`NVARCHAR(4000)`) |

## Outputs

`CreateProcessResponse`:

- `ProcessGuid`
- `ProcessHistoryGuid` (the initiation row)

## Extension Points

After ENGINE commits, the consumer inserts `{UniqueCode}.Process` (and other business rows) in an application transaction, using the returned `ProcessGUID`.

GenerateSequence is a separate capability. CreateProcess does not allocate `Sequence`. See [generate-sequence.md](generate-sequence.md).

There is no `InitiateProcessAsync` that writes the extension or runs GenerateSequence.

## Required Dependencies

- `BreezeOn.ProcessEngine.Client` and `ProcessEngine:BaseUrl`
- Healthy ENGINE — [smoke-test-triple-host.md](smoke-test-triple-host.md)
- Established Application Enabled GUID — [application-context.md](application-context.md)
- Authenticated `UserGuid`
- Process Framework initiation codes the product completes (`00` / `va` or `00` / `va1`)

## Consumer Must

- Call `CreateProcessAsync` through the Client.
- Pass `UserGuid`, `StepCode`, `OptionCode`, and `Comments` (comments may be empty).
- Insert `{UniqueCode}.Process` only after `ProcessGuid` returns, in the application transaction.
- Treat `ProcessHistoryGuid` as the initiation ledger row.
- Compensate explicitly when the extension insert, or any later local work, fails after CreateProcess has committed. The application transaction rollback leaves the committed `Global.Process` row and initiation history row in place.

## Consumer Must Not

- Mint `ProcessGUID`.
- `INSERT` into `Global.Process` or `Global.ProcessHistory`.
- Call `Global.P_POST_Process`, `Global.P_POST_ProcessHistory`, or other runtime persistence procedures directly.
- Call `RecordProcessHistoryAsync` on the CreateProcess path. That duplicates the initiation row.
- Allocate `Sequence`, write Sequence columns, or run GenerateSequence inside the ENGINE create call.
- Call in-proc `IProcessRuntimeService.CreateProcessAsync` from a cut-over consumer. The Client is the create path.
- Assume the application transaction enlists the ENGINE commit.

## Platform Must

- Generate `ProcessGUID` in SQL.
- Write the initiation history row in the same ENGINE transaction as `Global.Process`, then commit that transaction before returning.
- Return both `ProcessGuid` and `ProcessHistoryGuid`.
- Validate `ApplicationEnabledGuid` against EAC Application Enabled (fail closed when missing).
- Require `UserGuid`, `StepCode`, and `OptionCode`.

## Platform Must Not

- Allocate `Sequence` or write Request Number data during CreateProcess.
- Require a follow-up `RecordProcessHistoryAsync` to record initiation.
- Expose `InitiateProcessAsync` (or another orchestration API) that also inserts `{UniqueCode}.Process` or executes GenerateSequence.
- Share the caller's SQL transaction across the HTTP boundary.

## Reference Implementation

**INV** (`breezeon-corp-fin-inv`).

INV calls Client `CreateProcessAsync` with the Application Enabled GUID, actor, `UserGuid`, initiation step `00`, option `va` (Submit) or `va1` (Save), and comments. It then resolves sequence metadata and inserts the INV extension in an INV transaction. Submit calls `IProcessSequenceService` inside that transaction. INV rolls back the INV transaction on failure. That rollback does not undo the ENGINE commit. The compensation duty in [Consumer Must](#consumer-must) still applies to INV and to every other consumer.

## Current Implementation

ENGINE `SqlProcessRuntimeService.CreateProcessAsync` begins a transaction when the caller does not supply one, executes `Global.P_POST_Process`, then `Global.P_POST_ProcessHistory` on that same transaction, then commits. The HTTP host invokes this on ENGINE's connection. The Client returns `CreateProcessResponse` (`ProcessGuid`, `ProcessHistoryGuid`).

`Global.P_POST_Process` inserts only `Global.Process`. The history insert is the service's second call inside the same transaction, not a second consumer call.

Shipped initiation codes written by consumers: step `00` with option `va` (Submit) or `va1` (Save).

Order after a successful return:

1. ENGINE has committed `Global.Process` and the initiation history row.
2. Consumer persists `{UniqueCode}.Process` with that `ProcessGUID`.
3. Consumer runs GenerateSequence only under [generate-sequence.md](generate-sequence.md), in the application transaction, at the application-chosen time.
4. Consumer commits the application transaction.
5. If step 2 or 3 fails, the consumer compensates the committed ENGINE rows.

UI orchestration: [process-persistence.md](../../../docs/ui/patterns/process-persistence.md).

## Future Direction

No approved future change to CreateProcess.

## Related Standards

- [process-history.md](process-history.md)
- [application-context.md](application-context.md)
- [generate-sequence.md](generate-sequence.md)
- [smoke-test-triple-host.md](smoke-test-triple-host.md)
- [ADR-024](../../../decisions/ADR-024-platform-process-root.md)
- [ADR-025](../../../decisions/ADR-025-process-history.md)
- [ADR-028](../../../decisions/ADR-028-process-runtime-ownership-process-engine.md)
- [process-runtime/README.md](../README.md)
- [process-engine/README.md](../../process-engine/README.md)
- [process-persistence.md](../../../docs/ui/patterns/process-persistence.md)
- [architecture/applications/inv.md](../../applications/inv.md)
