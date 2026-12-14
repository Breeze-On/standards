<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: ProcessSequence -->
# GenerateSequence

**Source of truth** for GenerateSequence. [generate-sequence-capability.md](../generate-sequence-capability.md) points here.

## Purpose

Allocate the next `Sequence` for a process and format its Request Number with the shared platform implementation.

## Business Purpose

Each process receives a human Request Number. The number is a computed display id. After generation it stays stable for that process. The allocated integer is unique per resolved `SequenceTemplate` inside one application schema.

## Owner

Architecture owns this contract. Process Engine owns the shared implementation (`IProcessSequenceService`, `IRequestNumberFormatter`) and centralized `ResolveSequenceMetadata`. The consumer owns **when**, **whether**, and the process-specific **triggers** only.

Ownership of execution is not permission to invent a numbering architecture.

## Execution Owner

The consumer application executes GenerateSequence by calling library `IProcessSequenceService` on the consumer's open SQL connection and transaction.

There is no GenerateSequence HTTP API. ENGINE does not execute allocation.

## Storage

Every `{UniqueCode}.Process` table has these columns immediately after `ProcessGUID`:

| Column | Type |
| --- | --- |
| `SequenceTemplate` | `NVARCHAR(600) NULL` |
| `SequenceDisplay` | `NVARCHAR(600) NULL` |
| `Sequence` | `INT NULL` |

`RequestNumber` and `SequenceDigits` are never persisted. `Global.Process` has no sequence columns.

`Global.ProcessSequenceCounter` and `Global.P_POST_ProcessSequenceAllocate` are removed. There is no replacement counter in `Global` or in the application schema.

Stream key = resolved `SequenceTemplate` string. Scope = that application's Process rows. The same template string in another application is a different stream. Next integer starts at **1**, otherwise `MAX(Sequence) + 1` for that template in this schema. The integer is monotonic. A committed value is not renumbered or reused. Concurrency uses `UPDLOCK` / `HOLDLOCK` on the application's Process rows for that `SequenceTemplate` while the next integer is computed and assigned. Because the integer lives only on the Process row, a rolled-back application transaction does not reserve a number.

## Inputs

- `ProcessGUID`
- Open `DbConnection` and optional `DbTransaction` (the consumer's application transaction)
- Actor
- Resolved `SequenceTemplate` and `SequenceDisplay` from ENGINE `ResolveSequenceMetadata` (permanent Variable Codes `sequence-template` and `sequence-display`; missing or unset resolves to `""`; generation remains allowed)
- `ProcessSequence:Digits` (`ProcessSequenceOptions`), default **4**

Save while `Sequence IS NULL` refreshes template and display. It does not allocate. Typical generate trigger is after Initiation **Submit**. The application chooses the moment.

## Outputs

- `Sequence` assigned on `{UniqueCode}.Process` when generation succeeds
- Computed Request Number (not stored):
  - `Sequence` null → `SequenceDisplay + "DRAFT"` (bare `DRAFT` only when display resolves to `""`)
  - `Sequence` set → `SequenceDisplay + Sequence` formatted to `D{digits}`
- Already generated → failure with the exact message **`Sequence was already generated for this ProcessGUID`**

On failure the application transaction rolls back. No integer stays reserved.

## Extension Points

The consumer decides **when** generation occurs, **whether** it occurs, and which business **triggers** call it.

Shipped library entry points:

- `IProcessSequenceService.GenerateProcessSequenceAsync` — allocate and assign when `Sequence` is null
- `IProcessSequenceService.PersistSequenceFieldsForSaveAsync` — re-resolve and overwrite template and display while `Sequence IS NULL`

After `Sequence` is set, template and display are frozen. Save does not allocate.

## Required Dependencies

- `BreezeOn.ProcessEngine` registered with `AddBreezeOnProcessEngine` (required platform implementation of `IProcessSequenceService` and shared `IRequestNumberFormatter`)
- `BreezeOn.ProcessEngine.Client` and `ProcessEngine:BaseUrl` for `ResolveSequenceMetadata` (ENGINE-centralized; consumers call it)
- `{UniqueCode}.Process` Sequence columns
- [Smoke test / Triple-Host](smoke-test-triple-host.md) when the app consumes Process Runtime
- [CreateProcess](create-process.md) for `ProcessGUID` (this capability does not mint it)

## Consumer Must

- Decide only when generation occurs, whether it occurs, and the process-specific triggers.
- Call `IProcessSequenceService` from `AddBreezeOnProcessEngine`. The service implements the algorithm in [Current Implementation](#current-implementation).
- Call ENGINE `IEngineProcessRuntimeClient.ResolveSequenceMetadataAsync` (or the host's `IProcessMetadataResolver` inside ENGINE). Missing Variables yield `""`. Generation still proceeds.
- Format with shared `IRequestNumberFormatter` (`FormatRequestNumber`, and `FormatInitiationDisplay` for New Request).
- Run generate and save-field persistence inside the application transaction.
- Use the exact already-generated failure message.
- Roll back the application transaction on failure.

## Consumer Must Not

- Rewrite the algorithm.
- Create an alternate storage model, including any counter table.
- Create an alternate formatting model, a second formatter, a hardcoded application prefix, or formatting from an unset model `SequenceDisplay`.
- Create alternate metadata-resolution logic, copy the resolver, read Variable TEXT to build a private template, or skip the ENGINE call and hardcode a prefix.
- Fork the platform implementation.
- Recreate `Global.ProcessSequenceCounter` or `Global.P_POST_ProcessSequenceAllocate`.
- Key a stream by Application, Application Context, or year unless that value is already inside the resolved `SequenceTemplate`.
- Persist `RequestNumber` or `SequenceDigits`.
- Change the fail message, the `DRAFT` rule, the digit default, or pad-versus-truncate.
- Treat a second product as an alternate standard. QCR is not the reference.

## Platform Must

- Ship `IProcessSequenceService` and `IRequestNumberFormatter` through `AddBreezeOnProcessEngine`.
- Keep `ResolveSequenceMetadata` centralized on ENGINE.
- Implement the algorithm in [Current Implementation](#current-implementation) inside `IProcessSequenceService` (allocate from `{UniqueCode}.Process` only, `MAX(Sequence)+1`, `UPDLOCK` / `HOLDLOCK`, assign with `WHERE Sequence IS NULL`).
- Pad, never truncate. Changing digits re-pads on read.
- Default digits to **4** when `ProcessSequence:Digits` is unset.
- Keep initiation and Process View on `IRequestNumberFormatter`.

## Platform Must Not

- Expose GenerateSequence as an ENGINE HTTP route.
- Own a sequence counter.
- Take ownership of when, whether, or triggers.
- Ship a platform-wide generate-on-Submit trigger. Applications choose timing.
- Move `ProcessGUID` creation or Process History into this capability.

## Reference Implementation

**INV** (`breezeon-corp-fin-inv`).

INV registers `AddBreezeOnProcessEngineClient` and `AddBreezeOnProcessEngine`, calls ENGINE for CreateProcess and `ResolveSequenceMetadata`, and calls `IProcessSequenceService.GenerateProcessSequenceAsync` on Submit inside the application transaction. Other applications follow this contract the way INV does.

## Current Implementation

### Governance

The shared platform implementation is authoritative. Future applications consume `IProcessSequenceService` and `IRequestNumberFormatter`. They do not ship a private GenerateSequence.

Cut-over consumers use `AddBreezeOnProcessEngine` for `IProcessSequenceService` and `IRequestNumberFormatter`. CreateProcess, standalone History, and `ResolveSequenceMetadata` go through `BreezeOn.ProcessEngine.Client`. Consumers do not call in-proc `IProcessRuntimeService` for those HTTP capabilities. The ENGINE host uses `IProcessRuntimeService` on its own connection.

### Algorithm

`IProcessSequenceService` executes this algorithm against the caller's `{UniqueCode}.Process`. Consumers call the service. They do not replace steps with another design.

1. Load the extension row for the `ProcessGUID` (`Sequence`, `SequenceTemplate`, `SequenceDisplay`).
2. If `Sequence IS NOT NULL` → fail with **`Sequence was already generated for this ProcessGUID`**.
3. When template or display must be refreshed, call Process Engine `ResolveSequenceMetadata`. Missing Variables → `""`. Generation still proceeds.
4. While `Sequence IS NULL`, persist the resolved `SequenceTemplate` and `SequenceDisplay`.
5. Allocate the next integer for that `SequenceTemplate` inside this application schema ([Storage](#storage)).
6. Assign `Sequence` with `WHERE Sequence IS NULL` so a second generate for the same `ProcessGUID` cannot succeed.
7. Format the Request Number with shared `IRequestNumberFormatter` and current `ProcessSequence:Digits`. Do not persist the formatted value.

`PersistSequenceFieldsForSaveAsync` covers step 3–4 on Save while `Sequence IS NULL`. It does not allocate. After `Sequence` is set, template and display stay unchanged.

### ResolveSequenceMetadata

- Consumers call `ResolveSequenceMetadataAsync`.
- Token resolution and permanent Variable Code reads stay on Process Engine.
- Initiation display uses that result, then `IRequestNumberFormatter.FormatInitiationDisplay` (pending Placeholder until `AllTokensSatisfied`). UI: [process-request-section.md](../../../docs/ui/patterns/process-request-section.md). Metadata: [process-metadata/README.md](../../process-metadata/README.md).

### Request Number formatter

`IRequestNumberFormatter` is the only formatter (`ProcessSequence:Digits`, default 4; pad, never truncate; `DRAFT` when `Sequence` is null).

Status Report SQL must duplicate those semantics (`RequestNumberDisplay`). Drift is a defect. There is no separate SQL function. See [status-report.md](status-report.md).

### Transaction

ENGINE HTTP commits CreateProcess on ENGINE's connection before the application transaction runs. GenerateSequence enlists in the application transaction. If CreateProcess succeeded and local work fails, compensate on the CreateProcess contract — [create-process.md](create-process.md).

## Future Direction

Not implemented. Do not design it. Do not implement it. Do not treat it as current behavior.

- GenerateSequence may later become an ENGINE-managed asynchronous activity.
- Consumer applications remain the owners of trigger logic, business rules, and sequence semantics.
- ENGINE may later execute that activity asynchronously. ENGINE does not become the owner of GenerateSequence behavior.

## Related Standards

- [ADR-027](../../../decisions/ADR-027-request-number-and-sequence-allocation.md)
- [ADR-026](../../../decisions/ADR-026-process-engine-and-metadata-framework.md)
- [ADR-028](../../../decisions/ADR-028-process-runtime-ownership-process-engine.md)
- [process-runtime/README.md](../README.md)
- [process-metadata/README.md](../../process-metadata/README.md)
- [process-engine/README.md](../../process-engine/README.md)
- [create-process.md](create-process.md)
- [status-report.md](status-report.md)
- [smoke-test-triple-host.md](smoke-test-triple-host.md)
- [process-persistence.md](../../../docs/ui/patterns/process-persistence.md)
- [database.md](../../../docs/database.md) § Process table convention
- [architecture/applications/inv.md](../../applications/inv.md)
