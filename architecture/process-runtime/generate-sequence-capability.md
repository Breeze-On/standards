<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: ProcessSequence -->
# GenerateSequence (mandatory application capability)

Owner: Architecture · product applications (execution) · Process Engine (ResolveSequenceMetadata + `IRequestNumberFormatter` semantics) · INV (reference implementation)

**SSOT for GenerateSequence.** Decision: [ADR-027](../../decisions/ADR-027-request-number-and-sequence-allocation.md). Runtime model: [process-runtime/README.md](README.md). Metadata resolution: [process-metadata/README.md](../process-metadata/README.md).

Consumer ownership of **execution** is not freedom to invent a numbering architecture. Behavior below is platform law.

## Ownership

| Concern | Owner |
| --- | --- |
| **GenerateSequence execution** | Consumer application |
| **Algorithm, columns, Variable Codes, formatting, fail message** | Platform (this document · [ADR-027](../../decisions/ADR-027-request-number-and-sequence-allocation.md)) |
| **`ResolveSequenceMetadata`** | Process Engine (centralized). Consumers call it. Do not reimplement. |
| **`IRequestNumberFormatter` semantics** | Platform-standardized. Applications must not invent an alternate formatter. |
| **`ProcessGUID`** | Process Engine `CreateProcessAsync` → `Global.Process`. Authoritative. Apps must not mint. |
| **Process History** | Process Engine. `CreateProcess` writes the initiation row. Standalone `RecordProcessHistoryAsync` remains for later actions. |
| **Reference implementation** | INV (`breezeon-corp-fin-inv`) |

## Standards (do not vary)

| Rule | Contract |
| --- | --- |
| Columns | Every `{UniqueCode}.Process` has `SequenceTemplate` `NVARCHAR(600) NULL`, `SequenceDisplay` `NVARCHAR(600) NULL`, `Sequence` `INT NULL`, immediately after `ProcessGUID`. |
| Never persist | `RequestNumber`, `SequenceDigits`. No sequence columns on `Global.Process`. |
| Variable Codes | Permanent `sequence-template` and `sequence-display`. Missing / unset → `""`. Generation remains allowed. |
| Digits | `ProcessSequence:Digits`, default **4**. **Pad, never truncate.** Changing digits re-pads on read. |
| `Sequence` null | Request Number = `SequenceDisplay + "DRAFT"`. Bare `DRAFT` only when display resolves to `""`. |
| `Sequence` set | Request Number = `SequenceDisplay + Sequence` formatted to `D{digits}`. |
| Already generated | Fail with the exact message **`Sequence was already generated for this ProcessGUID`**. |
| Save vs generate | Save while `Sequence IS NULL` re-resolves and overwrites Template + Display. Save does **not** allocate. After `Sequence` is set, Template + Display are frozen. |
| Timing | Application-chosen. Typical: after Initiation **Submit**, not on Save. |
| Uniqueness | Allocated integer is unique per resolved `SequenceTemplate` **inside one application schema**. Request Numbers are **not** required unique across applications. |

## Algorithm

The application executes this algorithm against its own `{UniqueCode}.Process`. Do not replace steps with a different design.

1. Load the extension row for the `ProcessGUID` (`Sequence`, `SequenceTemplate`, `SequenceDisplay`).
2. If `Sequence IS NOT NULL` → fail with **`Sequence was already generated for this ProcessGUID`**.
3. When Template or Display must be refreshed, call Process Engine `IProcessMetadataResolver.ResolveSequenceMetadataAsync`. Missing Variables → `""`. Generation still proceeds. Do not reimplement resolution.
4. While `Sequence IS NULL`, persist the resolved `SequenceTemplate` and `SequenceDisplay`.
5. Allocate the next integer for that `SequenceTemplate` **inside this application schema** (see [Storage and stream scope](#storage-and-stream-scope)).
6. Assign `Sequence` with `WHERE Sequence IS NULL` so a second generate for the same `ProcessGUID` cannot succeed.
7. Format the Request Number with shared `IRequestNumberFormatter` semantics and current `ProcessSequence:Digits`. Do not persist the formatted value.

On failure, roll back the application transaction. No integer stays reserved.

## Storage and stream scope

**No counter table.** `Global.ProcessSequenceCounter` and `Global.P_POST_ProcessSequenceAllocate` are **removed**. Do not add a replacement counter in `Global` or in the application schema.

Allocate from `{UniqueCode}.Process` rows only:

- Stream key = resolved `SequenceTemplate` string.
- Scope = **this application's** Process rows. The same template string in another application is a different stream.
- Next integer starts at **1**. Otherwise `MAX(Sequence) + 1` for that template in this schema.
- Monotonic. Do not renumber or reuse a committed value.
- Concurrency: `UPDLOCK` / `HOLDLOCK` on the application's Process rows for that `SequenceTemplate` while computing and assigning the next integer.

**Stream scope narrowed (2026-04-13).** The removed Global counter was one stream per resolved template **across applications**. A stream is now per application schema. Two applications that resolve the same template each start at 1.

Because the integer lives only on the Process row, a rolled-back application transaction does not reserve a number.

## ResolveSequenceMetadata

Process Metadata Framework resolution stays centralized on ENGINE:

- Consumers call `IProcessMetadataResolver.ResolveSequenceMetadataAsync`.
- Token resolution and permanent Variable Code reads stay Process Engine.
- Applications must not copy that resolver, read Variable TEXT themselves to build a private template, or skip the call and hardcode a prefix.

Initiation display still uses that resolve result, then `IRequestNumberFormatter.FormatInitiationDisplay` (pending Placeholder until `AllTokensSatisfied`). SSOT: [process-metadata/README.md](../process-metadata/README.md) · [process-request-section.md](../../docs/ui/patterns/process-request-section.md).

## Request Number formatter

`IRequestNumberFormatter` semantics are platform-standardized (`ProcessSequence:Digits`, default 4; pad, never truncate; `DRAFT` when `Sequence` is null).

- Initiation and Process View use that formatter.
- Status Report SQL must duplicate those semantics (`RequestNumberDisplay`). Drift is a defect. There is no separate SQL function.
- Applications must not ship a second formatter, concatenate an application prefix in UI, or format from an unset model `SequenceDisplay`.

## CreateProcess and Process History (locks)

These locks do not move with GenerateSequence.

| Lock | Rule |
| --- | --- |
| `ProcessGUID` | Authoritative. `CreateProcessAsync` → `Global.P_POST_Process`. Apps must not mint, `INSERT` into `Global.Process`, or call the SP directly. |
| Initiation history | `CreateProcessAsync` accepts `UserGuid`, `StepCode`, `OptionCode`, and `Comments` and writes the initiation `Global.ProcessHistory` row (`00` / `va` Submit or `00` / `va1` Save). |
| Normal create path | Do **not** also call `RecordProcessHistoryAsync` after `CreateProcessAsync`. That duplicates the initiation row. |
| Later actions | Standalone `RecordProcessHistoryAsync` remains ENGINE-owned for workflow actions that are not CreateProcess. Apps must not `INSERT` into `Global.ProcessHistory` or call history SPs directly. |

ENGINE HTTP commits CreateProcess (root + initiation history) on ENGINE's connection. GenerateSequence and the extension commit in the application transaction. If CreateProcess succeeded and local work fails, compensate explicitly ([ADR-028](../../decisions/ADR-028-process-runtime-ownership-process-engine.md)).

## Reference implementation

**INV** (`breezeon-corp-fin-inv`) is the reference implementation of this capability. Other applications follow this document the way INV does. QCR is not the reference. Do not fork a private numbering design and do not treat a second product as an alternate standard.

## Banned

- Recreating `Global.ProcessSequenceCounter` or `Global.P_POST_ProcessSequenceAllocate`
- Any replacement counter table
- A stream keyed by Application, Application Context, or year unless that value is already inside the resolved `SequenceTemplate`
- A different fail message, `DRAFT` rule, digit default, or truncate-instead-of-pad rule
- Reimplementing `ResolveSequenceMetadata` or token resolution
- An alternate Request Number formatter or a hardcoded application prefix
- Minting `ProcessGUID`
- Calling `RecordProcessHistoryAsync` on the normal CreateProcess path
- Persisting `RequestNumber` or `SequenceDigits`

## Related

- [ADR-027](../../decisions/ADR-027-request-number-and-sequence-allocation.md)
- [ADR-026](../../decisions/ADR-026-process-engine-and-metadata-framework.md)
- [ADR-028](../../decisions/ADR-028-process-runtime-ownership-process-engine.md)
- [process-persistence.md](../../docs/ui/patterns/process-persistence.md)
- [database.md](../../docs/database.md) § Process table convention
- [architecture/applications/inv.md](../applications/inv.md)
