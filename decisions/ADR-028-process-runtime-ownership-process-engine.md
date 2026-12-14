<!-- Classification: DEC; Scope: platform; Domain: Platform; Capability: ProcessRuntime -->
# ADR-028 — Process Runtime ownership (Process Engine)

## Status

Amended

Global schema container ownership and `Global.P_GET_ProcessTable` are consolidated under Process Engine by [ADR-031](ADR-031-schema-ownership-and-current-model-ssot.md). Process, Process History, and `ProcessGUID` ownership in this ADR remain in force.

**Amendment (2026-04-13):** Process Engine does not own a sequence counter. CreateProcess writes the initiation Process History row.

**Amendment (2026-12-13):** `IProcessSequenceService.GenerateProcessSequenceAsync` is the shared library implementation (`AddBreezeOnProcessEngine` on the caller connection). It is not an ENGINE HTTP service. ENGINE HTTP remains CreateProcess (writes initiation history), standalone History, and `ResolveSequenceMetadata`. The consumer owns when, whether, and triggers only. Contract: [generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md) · [ownership-matrix.md](../architecture/process-runtime/ownership-matrix.md).

## Context

[ADR-024](ADR-024-platform-process-root.md) and [ADR-025](ADR-025-process-history.md) established the two-tier Process Runtime (`Global.Process` + `Global.ProcessHistory`) with EAC as SQL owner and SHARED-UI shipping create/list clients. [ADR-026](ADR-026-process-engine-and-metadata-framework.md) placed Process Metadata resolution in Process Engine. GenerateSequence is the shared library implementation; the consumer owns when, whether, and triggers (amendment 2026-12-13). The 2026-04-13 amendment removed the Global sequence counter.

That split left Process Runtime fragmented: root/history SQL in EAC, persistence clients in SHARED-UI. SHARED-UI documented as presentation-only while owning runtime persistence clients. This decision consolidates Process and Process History ownership in Process Engine. It does not place GenerateSequence on the ENGINE HTTP API. The shared implementation is library `IProcessSequenceService`.

## Decision

### Owner

**`breezeon-system-process-engine` (`BreezeOn.ProcessEngine`) owns the Process Runtime capability**, including:

| Asset | Owner |
| --- | --- |
| `Global.Process` | Process Engine |
| `Global.ProcessHistory` | Process Engine |
| `Global.P_POST_Process` / `Global.P_GET_Process` | Process Engine |
| `Global.P_POST_ProcessHistory` / `Global.P_GET_ProcessHistoryByProcessGUID` | Process Engine |
| Runtime command/query services and **runtime** contracts/models for Process and History | Process Engine |

`Global.ProcessSequenceCounter` and `Global.P_POST_ProcessSequenceAllocate` are **removed** (2026-04-13). There is no replacement counter table. GenerateSequence is library `IProcessSequenceService.GenerateProcessSequenceAsync` on the caller connection. It is not an ENGINE HTTP capability. The consumer owns when, whether, and triggers ([ADR-027](ADR-027-request-number-and-sequence-allocation.md) · [generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md)).

### Authoritative create / history path

Product applications **must not**:

- `INSERT` directly into `Global.Process` or `Global.ProcessHistory`
- Call runtime persistence stored procedures directly

Applications consume Process Engine on two surfaces:

- **ENGINE HTTP** (`BreezeOn.ProcessEngine.Client`, `ProcessEngine:BaseUrl`): `CreateProcessAsync` writes `Global.Process` and the initiation `Global.ProcessHistory` row. Inputs include `UserGuid`, `StepCode`, `OptionCode`, and `Comments`. Applications **must not** also call `RecordProcessHistoryAsync` on the normal CreateProcess path. `RecordProcessHistoryAsync` remains for later workflow actions only (still ENGINE HTTP). `ResolveSequenceMetadata` is ENGINE HTTP. Apps must not INSERT or call runtime stored procedures directly.
- **Library** (`BreezeOn.ProcessEngine`, `AddBreezeOnProcessEngine`): `IProcessSequenceService.GenerateProcessSequenceAsync` is the shared GenerateSequence implementation on the caller connection. It is **not** an ENGINE HTTP service. The consumer owns **when**, **whether**, and **triggers** only and must not reimplement it ([generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md) · [ownership-matrix.md](../architecture/process-runtime/ownership-matrix.md) · [ADR-027](ADR-027-request-number-and-sequence-allocation.md)).

**Do not** introduce a higher-level `InitiateProcessAsync` orchestration service. Applications continue to orchestrate their own business persistence, including when to call `IProcessSequenceService`, while delegating Process create, History, and sequence metadata resolution to ENGINE HTTP.

### Transaction rule

**In-proc library (ENGINE host / non-cut-over):** runtime write operations must participate in the caller’s existing SQL transaction when one is supplied. Process Engine services must not create independent commits that can leave orphaned runtime data in that mode.

**ENGINE HTTP / Client cut-over (current Process Runtime consumers):** ENGINE opens **its own** SQL connection. There is **no** ambient application transaction across the HTTP boundary. Applications orchestrate: call ENGINE HTTP capabilities, then persist the extension, call library `IProcessSequenceService` on the application connection, and persist other business data in the app transaction, handling compensation/failure explicitly when ENGINE succeeded and local work fails.

```text
ENGINE HTTP (own connection/commit per capability)
    Client → CreateProcess (Global.Process + initiation ProcessHistory)
    Client → standalone History (later actions only)
    Client → ResolveSequenceMetadata
Application Transaction
    Persist {UniqueCode}.Process extension
    IProcessSequenceService.GenerateProcessSequenceAsync (library; caller connection; UPDLOCK/HOLDLOCK on that template's Process rows)
    Persist other business data
Commit
```

### Global schema ownership (amended by ADR-031)

**`breezeon-system-process-engine` owns the entire `Global` schema**, including the container script (`00_schema_Global.sql`), Process Runtime objects, and `Global.P_GET_ProcessTable`. EAC must not author Global DDL.

### Single authoritative SQL source (hard rule)

**No repository may own a SQL object whose authoritative source file exists in another repository.**

Clarifications:

- Every SQL object has exactly one authoritative source repository.
- Consuming repositories may **deploy**, invoke, validate, reference, or depend on SQL objects owned elsewhere.
- Consuming repositories must not maintain duplicate authoritative definitions.
- EAC may **deploy** Process Engine SQL during local reset orchestration; Process Engine remains the sole authoritative owner of those definitions.
- Ownership, deployment, and consumption must be documented distinctly.

### What EAC retains

- Application registration and Application Context
- Process Framework definitions and configuration
- Administrative capabilities and configuration contracts consumed by Process Engine
- AE delete fail-closed when `Global.Process` dependents exist
- Local DB lifecycle orchestration (drop/recreate, seed import), including **deployment** of PE Global `current_model.sql` from the PE repo path
- `Global.P_GET_ProcessTable` is owned by Process Engine (ADR-031); EAC retains the `System.EACApplications` registry that the procedure soft-reads

### What SHARED-UI retains / must not own

**Principle:** Process Engine owns runtime behavior and runtime contracts. SHARED-UI owns presentation behavior and presentation models.

SHARED-UI owns UI abstractions, routes, view/grid/presentation models, and reusable presentation components (e.g. `BoProcessHistoryGrid`). SHARED-UI must **not** be the architectural owner of runtime persistence clients or authoritative SQL.

Runtime contracts, runtime DTOs, persistence models, query contracts, and Process Runtime business models belong in Process Engine. UI-specific display/view/grid/presentation/route models remain in SHARED-UI. Types are classified before relocation — do not move a type to PE solely because a runtime query currently returns it.

### Process History

Process Engine owns runtime history persistence, query APIs, and services (including the display-ready projection SP). Process Engine may **consume** Process Framework definition metadata from EAC. Process Framework **ownership** remains with EAC ([ADR-019](ADR-019-process-framework-metadata.md)).

`CreateProcessAsync` writes the initiation history row (`UserGuid`, `StepCode`, `OptionCode`, `Comments`). Standalone `RecordProcessHistoryAsync` remains for later actions. Applications must not call `RecordProcessHistoryAsync` on the normal CreateProcess path, and must not INSERT into `Global.ProcessHistory`.

### Local reset

EAC-driven reset remains the orchestrator. After EAC baseline, reset **deploys** the PE Process Runtime SQL pack (Process and Process History; no sequence counter) from the sibling PE repository. PE is the authoritative source; EAC is the deploy orchestrator only.

## Consequences

- ADR-024 / ADR-025 / ADR-026 ownership tables are amended to name Process Engine as Process Runtime owner where applicable.
- SHARED-UI removes runtime SQL client registrations; Process Runtime product apps use `BreezeOn.ProcessEngine.Client` + ENGINE (`ProcessEngine:BaseUrl`) for HTTP capabilities, and `BreezeOn.ProcessEngine` (`AddBreezeOnProcessEngine`) when they expose Request Numbers — full ENGINE dependency model. Library GenerateSequence does not waive ENGINE HTTP.
- EAC `current_model` no longer ships duplicate Process/History authoritative scripts; `Invoke-EacProcessEngineDeployment` applies the PE Process and History pack. It does not deploy a sequence counter.
- STANDARDS process-runtime, database, glossary, bootstrap, and local-dev docs distinguish ownership vs deployment vs consumption.
- **Amended 2026-04-13:** No Global sequence counter. `ProcessGUID` and Process History stay ENGINE-owned. CreateProcess writes initiation history; apps must not also record history on that path.
- **Amended 2026-12-13:** GenerateSequence is library `IProcessSequenceService`, not an ENGINE HTTP service. See the amendment below.

## Amendment — GenerateSequence execution and CreateProcess history (2026-04-13)

| Topic | Platform behaviour at that amendment |
| --- | --- |
| GenerateSequence | Removed from the Global counter and from any allocate HTTP API. Standards remain [ADR-027](ADR-027-request-number-and-sequence-allocation.md). |
| Counter | `Global.ProcessSequenceCounter` and `Global.P_POST_ProcessSequenceAllocate` removed. No replacement. |
| Stream | Per `SequenceTemplate` within one application's `{UniqueCode}.Process` rows. |
| CreateProcess | Writes `Global.Process` and the initiation history row (`UserGuid`, `StepCode`, `OptionCode`, `Comments`). |
| Standalone History | `RecordProcessHistoryAsync` remains for later actions. Not used on the normal CreateProcess path. |
| Unchanged | `ProcessGUID` is authoritative. Apps must not mint it or INSERT into `Global.Process` / `Global.ProcessHistory`. |

## Amendment — HTTP runtime vs library GenerateSequence (2026-12-13)

| Topic | Current platform behaviour |
| --- | --- |
| ENGINE HTTP | `CreateProcessAsync` writes `Global.Process` and the initiation history row (`UserGuid`, `StepCode`, `OptionCode`, `Comments`). Standalone `RecordProcessHistoryAsync` and `ResolveSequenceMetadata` stay ENGINE HTTP via `BreezeOn.ProcessEngine.Client` and `ProcessEngine:BaseUrl`. |
| Library | `IProcessSequenceService.GenerateProcessSequenceAsync` is the shared implementation via `AddBreezeOnProcessEngine` on the caller connection. Not an ENGINE HTTP route. |
| Consumer | Owns when, whether, and triggers only. Must not reimplement GenerateSequence. |
| Contract | [generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md) · [ownership-matrix.md](../architecture/process-runtime/ownership-matrix.md) |

## Related

- [ADR-024](ADR-024-platform-process-root.md)
- [ADR-025](ADR-025-process-history.md)
- [ADR-026](ADR-026-process-engine-and-metadata-framework.md)
- [ADR-027](ADR-027-request-number-and-sequence-allocation.md)
- [generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md)
- [ownership-matrix.md](../architecture/process-runtime/ownership-matrix.md)
- [generate-sequence-capability.md](../architecture/process-runtime/generate-sequence-capability.md)
- [ADR-019](ADR-019-process-framework-metadata.md)
- [architecture/process-runtime/README.md](../architecture/process-runtime/README.md)
- [architecture/process-engine/README.md](../architecture/process-engine/README.md)
