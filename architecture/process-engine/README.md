<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: ProcessEngine -->
# Architecture — Process Engine

Owner: Architecture · repository [`breezeon-system-process-engine`](https://github.com/Breeze-On/breezeon-system-process-engine) (GitHub legacy: `breezeon-system-process-engine`; `BreezeOn.ProcessEngine`)

SSOT index for the **Process Engine** shared library. Decisions: [ADR-026](../../decisions/ADR-026-process-engine-and-metadata-framework.md) · [ADR-027](../../decisions/ADR-027-request-number-and-sequence-allocation.md) · [ADR-028](../../decisions/ADR-028-process-runtime-ownership-process-engine.md). Runtime Process Metadata detail: [process-metadata/README.md](../process-metadata/README.md). Two-tier Process root: [process-runtime/README.md](../process-runtime/README.md). GenerateSequence execution: [generate-sequence-capability.md](../process-runtime/generate-sequence-capability.md).

## Current Implementation

Process Engine owns **Process, Process History, and sequence metadata resolution**. GenerateSequence **execution** is the consumer application ([generate-sequence-capability.md](../process-runtime/generate-sequence-capability.md)).

| Capability | Notes |
| --- | --- |
| Process create | `CreateProcessAsync` → `Global.P_POST_Process` **and** the initiation Process History row (`UserGuid`, `StepCode`, `OptionCode`, `Comments`). Apps must not INSERT, call the SP directly, or also call `RecordProcessHistoryAsync` on this path. |
| Process History | Standalone `RecordProcessHistoryAsync` for later actions + query APIs; PE-owned projection SP. Not the normal CreateProcess path. |
| Process table resolution | Consumes `Global.P_GET_ProcessTable` via `IProcessTableResolver` |
| Token resolution | Bracket `[Name]` tokens against process context |
| Process context provider | Snapshot + product `IProcessContextContributor` model |
| Sequence metadata | Permanent Variable Codes `sequence-template` / `sequence-display` via `ResolveSequenceMetadata`. Consumers call it; do not reimplement. |
| Request Number formatting | Shared `IRequestNumberFormatter`; `ProcessSequence:Digits` (default 4); pad, never truncate; never persist RequestNumber / SequenceDigits. Apps must not invent an alternate formatter. |
| GenerateSequence | **Not owned here.** Application execution. No `Global.ProcessSequenceCounter`. No allocate SP. |
| Runtime SQL pack | Process + History defs in PE; EAC **deploys** on local reset ([ADR-028](../../decisions/ADR-028-process-runtime-ownership-process-engine.md)). No sequence counter. |

**ENGINE host:** `BreezeOn.Engine` is a **platform application** (admin UI + Process Runtime HTTP), not a Default-IA business app. It complies with platform standards by default (Product Host, smoke, AuthN/AuthZ); deviations require documented approval. PE repo compliance note: product `docs/engine-ui-host-compliance.md`.

**Consumption (ENGINE cut-over apps):** sibling `ProjectReference` to `BreezeOn.ProcessEngine.Client` with `ProcessEngine:BaseUrl` pointing at ENGINE (`BreezeOn.Engine`). CreateProcess (includes initiation history), standalone History, and `ResolveSequenceMetadata` run as ENGINE HTTP capabilities. GenerateSequence execution does not. Local Triple-Host: EAC + ENGINE (`7281`/`5226`) + consumer.

**Internal library:** `BreezeOn.ProcessEngine` remains the SQL runtime implementation used **by the ENGINE host** (not by cut-over product apps for those capabilities).

**Persist location:** Sequence columns on `{UniqueCode}.Process` only. `Global.Process` remains [ADR-024](../../decisions/ADR-024-platform-process-root.md)-minimal.

**Transaction note:** ENGINE opens its own SQL connection (no caller ambient TX across the API boundary). CreateProcess commits `Global.Process` and the initiation history row on that connection. GenerateSequence runs in the application transaction against `{UniqueCode}.Process`. Apps continue business persistence after `ProcessGUID` returns and compensate if local work fails.

Product PE documentation (algorithms, examples, local seeding): [`breezeon-system-process-engine`/docs](https://github.com/Breeze-On/breezeon-system-process-engine/tree/main/docs).

## Future Direction

Process Engine may later host **workflow execution** services that reuse table resolution, context, and metadata foundations. That expansion is **not shipped**. Align with [DEV-001](../../docs/deviations/DEV-001-process-framework-future-engine-vision.md) and the Process Framework [Business vision (future engine)](../process-framework/README.md#business-vision-future-engine) section.

Explicit non-goals today (must not be treated as Current Implementation):

- Visual workflow designer
- Timers / schedulers
- Service bus / message orchestration
- Platform retry-policy product
- Hard-coded permanent generate-on-Submit platform trigger (apps choose when to execute GenerateSequence)
- Higher-level `InitiateProcessAsync` orchestration (apps orchestrate business persistence; PE provides runtime operations)

## Related

| Document | Covers |
| --- | --- |
| [process-metadata/README.md](../process-metadata/README.md) | Runtime Process Metadata Framework (disambiguate ADR-019) |
| [process-runtime/README.md](../process-runtime/README.md) | Two-tier `Global.Process` + extension; PE ownership |
| [process-framework/README.md](../process-framework/README.md) | PF **definition** metadata only |
| [docs/database.md](../../docs/database.md) § Process table convention | Required Sequence* columns + ownership vs deploy |
| [docs/ui/patterns/process-request-section.md](../../docs/ui/patterns/process-request-section.md) | Request Number UI |
| [generate-sequence-capability.md](../process-runtime/generate-sequence-capability.md) | Application GenerateSequence execution; no counter table |
| [docs/ui/patterns/process-persistence.md](../../docs/ui/patterns/process-persistence.md) | Save resolve + application GenerateSequence + PE CreateProcess (includes history) |
