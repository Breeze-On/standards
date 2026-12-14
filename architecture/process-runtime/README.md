<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: ProcessRuntime -->
# Process runtime (platform)

Owner: Architecture · `breezeon-system-process-engine` (Process Runtime and the entire `Global` schema, including `P_GET_ProcessTable`) · product apps (`{UniqueCode}.Process`; GenerateSequence when / whether / triggers) · SHARED-UI (presentation). EAC **deploys** PE Global SQL and does not author it.

SSOT for the **two-tier** runtime Process model. **Ownership SSOT:** [ownership-matrix.md](ownership-matrix.md). **Capability contracts:** [contracts/README.md](contracts/README.md). GenerateSequence behavior: [GenerateSequence](contracts/generate-sequence.md). Decision records: [ADR-024](../../decisions/ADR-024-platform-process-root.md) · [ADR-025](../../decisions/ADR-025-process-history.md) · [ADR-026](../../decisions/ADR-026-process-engine-and-metadata-framework.md) · [ADR-027](../../decisions/ADR-027-request-number-and-sequence-allocation.md) · [ADR-028](../../decisions/ADR-028-process-runtime-ownership-process-engine.md) · [ADR-031](../../decisions/ADR-031-schema-ownership-and-current-model-ssot.md).

## Capability contracts

[contracts/README.md](contracts/README.md) indexes the authoritative contracts. [generate-sequence-capability.md](generate-sequence-capability.md) is a pointer to the GenerateSequence contract.

| Contract | Document |
| --- | --- |
| GenerateSequence | [contracts/generate-sequence.md](contracts/generate-sequence.md) |
| CreateProcess | [contracts/create-process.md](contracts/create-process.md) |
| Process History | [contracts/process-history.md](contracts/process-history.md) |
| Application Context (AE GUID) | [contracts/application-context.md](contracts/application-context.md) |
| Status Report Request Number | [contracts/status-report.md](contracts/status-report.md) |
| Smoke test / Triple-Host | [contracts/smoke-test-triple-host.md](contracts/smoke-test-triple-host.md) |

## Model

| Tier | Qualified name | Role |
| --- | --- | --- |
| Platform root | `Global.Process` | Universal process identity (`ProcessGUID`) + Application Context binding |
| Platform history | `Global.ProcessHistory` | Append-only decision / workflow-action ledger keyed by `ProcessGUID` |
| Application extension | `{UniqueCode}.Process` | Application-specific flat business fields + required **Sequence\*** columns (`SequenceTemplate`, `SequenceDisplay`, `Sequence`) |

`ProcessGUID` is the platform identity. Application processes **consume** it; they do **not** generate it. **Request Number** is a computed business display id (never persisted) — [ADR-027](../../decisions/ADR-027-request-number-and-sequence-allocation.md).

### Ownership

Agent-facing SSOT: [ownership-matrix.md](ownership-matrix.md). Do not keep a second ownership table on this page.

**Hard rule:** no repository owns a SQL object whose authoritative source lives in another repository. EAC may **deploy** PE SQL; Process Engine remains the sole authoritative owner of the entire `Global` schema, including `Global.P_GET_ProcessTable` ([ADR-031](../../decisions/ADR-031-schema-ownership-and-current-model-ssot.md) · [ADR-028](../../decisions/ADR-028-process-runtime-ownership-process-engine.md)).

GenerateSequence: the shared platform implementation (`IProcessSequenceService`) is authoritative. The consumer owns **when**, **whether**, and **triggers** only. [GenerateSequence](contracts/generate-sequence.md) · [ownership-matrix.md](ownership-matrix.md).

### Process table resolution and Process Engine

- Authoritative SP: **`Global.P_GET_ProcessTable`** (Process Engine — [ADR-031](../../decisions/ADR-031-schema-ownership-and-current-model-ssot.md)). Resolves which `{UniqueCode}.Process` extension a `ProcessGUID` belongs to. EAC deploys the PE pack and must not author this procedure. The procedure soft-reads EAC-owned `System.EACApplications`.
- Process Engine `IProcessTableResolver` is the foundational caller ([ADR-026](../../decisions/ADR-026-process-engine-and-metadata-framework.md) · [process-engine/README.md](../process-engine/README.md)).
- Runtime Process Metadata (Variables → tokens → Sequence\* → Request Number formatting): [process-metadata/README.md](../process-metadata/README.md).
- GenerateSequence uses the shared platform implementation (`IProcessSequenceService`) inside the application transaction. The consumer chooses when, whether, and triggers. No `Global.ProcessSequenceCounter`. [GenerateSequence](contracts/generate-sequence.md) · [ownership-matrix.md](ownership-matrix.md).
- The entire `Global` schema ships in PE and is applied via EAC local reset discovery. EAC does not author Global DDL.

### Process History

- Initiation create: Process Engine `CreateProcessAsync` writes the history row (`UserGuid`, `StepCode`, `OptionCode`, `Comments`). Apps must not also call `RecordProcessHistoryAsync` on that path.
- Later actions: standalone `RecordProcessHistoryAsync` → `Global.P_POST_ProcessHistory` (apps must not INSERT or call the SP directly).
- Read: `Global.P_GET_ProcessHistoryByProcessGUID` — **PE-owned display-ready projection** (consumes PF + Identity; Role, Name, Response Status, CompletedDate, Comments, UserGUID). Order: `CompletedDate DESC`, `ProcessHistoryGUID DESC` (newest-first). Photo bytes are **not** part of this projection — SHARED-UI resolves avatars via Identity photo APIs.
- SHARED-UI renders thin History presentation (Table + Feed) + display models only; it does not own create/list SQL clients or project Role / Name / Response Status.
- UI contract: [process-history.md](../../docs/ui/patterns/process-history.md).

## Create path

Authoritative application path: Process Engine **`CreateProcessAsync`** → `Global.P_POST_Process` plus the initiation history row (`UserGuid`, `StepCode`, `OptionCode`, `Comments` → returns `ProcessGUID`).

Products must not insert into `Global.Process` or `Global.ProcessHistory` via ad-hoc SQL/EF, must not call runtime persistence SPs directly, and must not call `RecordProcessHistoryAsync` on the normal CreateProcess path.

### Mandatory order

1. Process Engine `CreateProcessAsync` (ENGINE connection) — SQL generates `ProcessGUID` and the initiation Process History row. Do not also call `RecordProcessHistoryAsync`.
2. Insert `{UniqueCode}.Process` with that `ProcessGUID`.
3. Resolve SequenceTemplate / SequenceDisplay via ENGINE while `Sequence IS NULL`. Invoke the shared GenerateSequence implementation (`IProcessSequenceService`) in the application transaction at the app-chosen moment ([GenerateSequence](contracts/generate-sequence.md)).
4. Commit the application transaction (extension, sequence, business data). CreateProcess has already committed on ENGINE's connection; if local work fails, compensate explicitly ([ADR-028](../../decisions/ADR-028-process-runtime-ownership-process-engine.md)).
5. Return `ProcessGUID` and redirect to Process View.

UI → Application Service → Persistence Orchestration → Process Engine services → Database. The UI must not persist Process tables directly.

## AE delete

`Global.Process` rows are runtime records. Application Enabled deletion **fails** when dependents exist. Never silent cascade. See [ADR-006](../../decisions/ADR-006-application-context-ownership.md) and [ADR-024](../../decisions/ADR-024-platform-process-root.md).

## Related UI

- [process-persistence.md](../../docs/ui/patterns/process-persistence.md) — Save/Submit orchestration, Page Freeze ≥1500ms, history row in TX
- [process-view.md](../../docs/ui/patterns/process-view.md) — terminal read-only Process View
- [process-history.md](../../docs/ui/patterns/process-history.md) — History tab Table + Feed + Comments
- [process-request-section.md](../../docs/ui/patterns/process-request-section.md) — initiation Process Request fields

## Distinct from Process Framework

PF under `System` = definition metadata only ([ADR-019](../../decisions/ADR-019-process-framework-metadata.md)). Runtime root = `Global.Process`; decision ledger = `Global.ProcessHistory` ([ADR-025](../../decisions/ADR-025-process-history.md) · [ADR-028](../../decisions/ADR-028-process-runtime-ownership-process-engine.md)). Initiation codes (`00` / `va` / `va1`) and required `response-status` are PF authoring conventions consumed by the runtime ledger.

**Also distinct from Process Metadata Framework (runtime):** Variable resolution and Request Number formatting semantics live in Process Engine ([ADR-026](../../decisions/ADR-026-process-engine-and-metadata-framework.md)) — not in PF EAV tables. GenerateSequence timing and triggers are the consumer; the shared platform implementation remains authoritative ([GenerateSequence](contracts/generate-sequence.md) · [ownership-matrix.md](ownership-matrix.md)).
