<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: ProcessEngine -->
# Architecture — Process Engine

Owner: Architecture · repository [`breezeon-system-process-engine`](https://github.com/Breeze-On/breezeon-system-process-engine) (GitHub legacy: `breezeon-system-process-engine`; `BreezeOn.ProcessEngine`)

SSOT index for the **Process Engine** shared library. **Ownership SSOT:** [ownership-matrix.md](../process-runtime/ownership-matrix.md). Decisions: [ADR-026](../../decisions/ADR-026-process-engine-and-metadata-framework.md) · [ADR-027](../../decisions/ADR-027-request-number-and-sequence-allocation.md) · [ADR-028](../../decisions/ADR-028-process-runtime-ownership-process-engine.md) · [ADR-031](../../decisions/ADR-031-schema-ownership-and-current-model-ssot.md). Runtime Process Metadata detail: [process-metadata/README.md](../process-metadata/README.md). Two-tier Process root: [process-runtime/README.md](../process-runtime/README.md). GenerateSequence behavior: [GenerateSequence](../process-runtime/contracts/generate-sequence.md).

## Current Implementation

Process Engine owns **Process, Process History, sequence metadata resolution, the entire `Global` schema (including `Global.P_GET_ProcessTable`), and the shared GenerateSequence implementation** (`IProcessSequenceService`). The consumer owns **when, whether, and triggers** for GenerateSequence and calls that implementation. Detail: [ownership-matrix.md](../process-runtime/ownership-matrix.md) · [GenerateSequence](../process-runtime/contracts/generate-sequence.md).

| Capability | Notes |
| --- | --- |
| Process create | `CreateProcessAsync` → `Global.P_POST_Process` **and** the initiation Process History row (`UserGuid`, `StepCode`, `OptionCode`, `Comments`). Apps must not INSERT, call the SP directly, or also call `RecordProcessHistoryAsync` on this path. |
| Process History | Standalone `RecordProcessHistoryAsync` for later actions + query APIs; PE-owned projection SP. Not the normal CreateProcess path. |
| Process table resolution | Owns `Global.P_GET_ProcessTable` ([ADR-031](../../decisions/ADR-031-schema-ownership-and-current-model-ssot.md)) and calls it via `IProcessTableResolver` |
| Token resolution | Bracket `[Name]` tokens against process context |
| Process context provider | Snapshot + product `IProcessContextContributor` model |
| Sequence metadata | Permanent Variable Codes `sequence-template` / `sequence-display` via `ResolveSequenceMetadata`. Consumers call it; do not reimplement. |
| Request Number formatting | Shared `IRequestNumberFormatter`; `ProcessSequence:Digits` (default 4); pad, never truncate; never persist RequestNumber / SequenceDigits. Apps must not invent an alternate formatter. |
| GenerateSequence | Shared platform implementation (`IProcessSequenceService`) lives here. Not an ENGINE HTTP capability. Consumer owns when, whether, and triggers only. No `Global.ProcessSequenceCounter`. No allocate SP. |
| Runtime SQL pack | Entire `Global` schema (container, Process, History, `P_GET_ProcessTable`) is authored in PE. EAC **deploys** it on local reset ([ADR-031](../../decisions/ADR-031-schema-ownership-and-current-model-ssot.md) · [ADR-028](../../decisions/ADR-028-process-runtime-ownership-process-engine.md)). No sequence counter. |

**ENGINE host:** `BreezeOn.Engine` is a **platform application** (admin UI + Process Runtime HTTP), not a Default-IA business app. It complies with platform standards by default (Product Host, smoke, AuthN/AuthZ); deviations require documented approval. PE repo compliance note: product `docs/engine-ui-host-compliance.md`.

**Consumption (ENGINE cut-over apps):** sibling `ProjectReference` to `BreezeOn.ProcessEngine.Client` with `ProcessEngine:BaseUrl` pointing at ENGINE (`BreezeOn.Engine`). CreateProcess (includes initiation history), standalone History, and `ResolveSequenceMetadata` run as ENGINE HTTP capabilities. GenerateSequence is the shared library implementation (`IProcessSequenceService` on the application connection), not an ENGINE HTTP capability. Local Triple-Host: EAC + ENGINE (`7281`/`5226`) + consumer.

**Internal library:** `BreezeOn.ProcessEngine` is the SQL runtime the ENGINE host uses for Process, History, and metadata resolution. Cut-over product apps use that same library for GenerateSequence (`AddBreezeOnProcessEngine` / `IProcessSequenceService`). They use the Client for CreateProcess, History, and `ResolveSequenceMetadata`.

**Persist location:** Sequence columns on `{UniqueCode}.Process` only. `Global.Process` remains [ADR-024](../../decisions/ADR-024-platform-process-root.md)-minimal.

**Transaction note:** ENGINE opens its own SQL connection (no caller ambient TX across the API boundary). CreateProcess commits `Global.Process` and the initiation history row on that connection. GenerateSequence runs in the application transaction against `{UniqueCode}.Process` via `IProcessSequenceService` (caller connection). Apps continue business persistence after `ProcessGUID` returns and compensate if local work fails.

Product PE documentation (algorithms, examples, local seeding): [`breezeon-system-process-engine`/docs](https://github.com/Breeze-On/breezeon-system-process-engine/tree/main/docs).

## Future Direction

Process Engine may later host **workflow execution** services that reuse table resolution, context, and metadata foundations. That expansion is **not shipped**. Align with [DEV-001](../../docs/deviations/DEV-001-process-framework-future-engine-vision.md) and the Process Framework [Business vision (future engine)](../process-framework/README.md#business-vision-future-engine) section.

Explicit non-goals today (must not be treated as Current Implementation):

- Visual workflow designer
- Timers / schedulers
- Service bus / message orchestration
- Platform retry-policy product
- Hard-coded permanent generate-on-Submit platform trigger (consumers choose when to invoke the shared GenerateSequence implementation)
- Higher-level `InitiateProcessAsync` orchestration (apps orchestrate business persistence; PE provides runtime operations)

## Related

| Document | Covers |
| --- | --- |
| [process-metadata/README.md](../process-metadata/README.md) | Runtime Process Metadata Framework (disambiguate ADR-019) |
| [process-runtime/ownership-matrix.md](../process-runtime/ownership-matrix.md) | Agent-facing ownership SSOT |
| [process-runtime/README.md](../process-runtime/README.md) | Two-tier `Global.Process` + extension |
| [process-framework/README.md](../process-framework/README.md) | PF **definition** metadata only |
| [docs/database.md](../../docs/database.md) § Process table convention | Required Sequence* columns + ownership vs deploy |
| [docs/ui/patterns/process-request-section.md](../../docs/ui/patterns/process-request-section.md) | Request Number UI |
| [GenerateSequence](../process-runtime/contracts/generate-sequence.md) | Shared GenerateSequence implementation; consumer when/whether/triggers; no counter table |
| [docs/ui/patterns/process-persistence.md](../../docs/ui/patterns/process-persistence.md) | Save resolve + shared GenerateSequence + PE CreateProcess (includes history) |
