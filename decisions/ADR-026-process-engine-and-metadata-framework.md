<!-- Classification: DEC; Scope: platform; Domain: Platform; Capability: ProcessEngine -->
# ADR-026 — Process Engine and Process Metadata Framework (runtime)

## Status

Amended — Process Engine owns Process, Process History, table-resolution consumption, token/context, and sequence **metadata** resolution ([ADR-028](ADR-028-process-runtime-ownership-process-engine.md)).

**Amendment (2026-12-13):** Cut-over apps that expose Request Numbers `ProjectReference` both `BreezeOn.ProcessEngine.Client` and `BreezeOn.ProcessEngine`. GenerateSequence is library `IProcessSequenceService` via `AddBreezeOnProcessEngine`. The library is not host-only for those shared types. Apps must not reimplement it. Contract: [generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md) · [ownership-matrix.md](../architecture/process-runtime/ownership-matrix.md).

Earlier (2026-04-13): no Global sequence counter, and allocation is not an ENGINE HTTP API. Pointer: [generate-sequence-capability.md](../architecture/process-runtime/generate-sequence-capability.md).

## Context

[ADR-024](ADR-024-platform-process-root.md) established the two-tier Process runtime (`Global.Process` + `{UniqueCode}.Process`). Product applications need reusable platform services for:

- Resolving which application Process extension table a `ProcessGUID` belongs to
- Resolving bracket tokens against process context
- Reading Application Context Variable TEXT values into sequence templates
- Standardizing **Request Number** formatting

GenerateSequence is the shared library implementation (`IProcessSequenceService` via `AddBreezeOnProcessEngine`). The consumer owns **when**, **whether**, and **triggers** only and must not reimplement it ([ADR-027](ADR-027-request-number-and-sequence-allocation.md) · [generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md)). Metadata resolution and formatter semantics must not be reimplemented inside product apps or inside `breezeon-system-shared-ui`. These capabilities are **orthogonal** to Process Framework **definition** metadata ([ADR-019](ADR-019-process-framework-metadata.md)) — PF remains Roles / Steps / Options authoring; this decision covers **runtime** Process Metadata. Sequence allocation execution does not.

A dedicated shared library repository is required so product apps consume the same foundation via sibling `ProjectReference` (same interim model as `BreezeOn.UI`).

## Decision

### Repository and namespace

| Item | Value |
| --- | --- |
| Repository | **`breezeon-system-process-engine`** (GitHub legacy until rename: `breezeon-system-process-engine`) |
| Namespace / assembly | **`BreezeOn.ProcessEngine`** |
| Kind | Shared library (not a hosted business application) |

Approved repository-name form is lowercase kebab-case `breezeon-system-process-engine` ([naming.md](../docs/naming.md)). A leading `breezeon-` segment is branding/ownership, not a naming-standard requirement for every future repo.

### Process Metadata Framework (runtime) — disambiguation

| Term | Meaning | SSOT |
| --- | --- | --- |
| **Process Framework metadata (PF)** | Definition-time Roles / Steps / Options + EAV column/value catalog | [ADR-019](ADR-019-process-framework-metadata.md) |
| **Process Metadata Framework (runtime)** | Variable templates → token resolution → persisted `SequenceTemplate` / `SequenceDisplay` / `Sequence` → Request Number | This ADR · [architecture/process-metadata](../architecture/process-metadata/README.md) |

Agents and authors must not conflate the two. ADR-019 does not own Request Number or GenerateSequence.

### Foundational resolution

| Asset | Owner / role |
| --- | --- |
| `Global.P_GET_ProcessTable` | `breezeon-system-process-engine` — authoritative Process table resolution by `ProcessGUID` ([ADR-031](ADR-031-schema-ownership-and-current-model-ssot.md)). EAC deploys and must not author it |
| `IProcessTableResolver` / `SqlProcessTableResolver` | Process Engine — foundational consumer of `P_GET_ProcessTable` |

All Process Engine SQL that touches an application extension table **must** use the schema name returned by the resolver (quoted via PE helpers). Products must not hard-code schema names inside PE call paths.

### Shipped Current Implementation (Process Engine V1)

| Capability | Status |
| --- | --- |
| Process table resolution (`IProcessTableResolver`) | Shipped |
| Token resolution (`[Name]` bracket tokens) | Shipped |
| Process context provider + contributor model | Shipped |
| Sequence metadata resolve (`sequence-template` / `sequence-display` Variable Codes) | Shipped (ENGINE). Consumers call it; do not reimplement. |
| Request Number formatting (`IRequestNumberFormatter`, `ProcessSequence:Digits`) | Shipped semantics (platform-standardized). Apps must not invent an alternate formatter. |
| GenerateSequence execution | Shared library `IProcessSequenceService` via `AddBreezeOnProcessEngine` (2026-12-13). Not an ENGINE HTTP route. Not a PE SQL object. Consumer owns when / whether / triggers only. [generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md) |
| Counter DDL/SP (`Global.ProcessSequenceCounter`, `Global.P_POST_ProcessSequenceAllocate`) | **Removed** (2026-04-13). No replacement counter table. |
| Process create (`CreateProcessAsync` → `Global.P_POST_Process`) | Shipped. Also writes initiation Process History (`UserGuid`, `StepCode`, `OptionCode`, `Comments`). Apps must not also `RecordProcessHistory` on that path. ([ADR-028](ADR-028-process-runtime-ownership-process-engine.md)) |
| Process History record/query (`RecordProcessHistoryAsync` + projection SP) | Shipped for **later** actions and display-ready read ([ADR-028](ADR-028-process-runtime-ownership-process-engine.md)) |
| Process Runtime SQL pack (`Global.Process`, `Global.ProcessHistory`, runtime SPs) | Shipped (authoritative in PE; EAC deploys on local reset). No sequence counter. |

Detail and algorithms: [ADR-027](ADR-027-request-number-and-sequence-allocation.md).

### `Global.Process` remains ADR-024-minimal

`Global.Process` holds only platform identity + Application Context binding + audit. **Sequence columns live on every `{UniqueCode}.Process` extension only.** Do not add `SequenceTemplate`, `SequenceDisplay`, `Sequence`, `RequestNumber`, or digit-width columns to `Global.Process`.

### Consumption

Product applications that consume Process Runtime use the **full ENGINE dependency model** (no subset bypass): sibling checkout of `breezeon-system-process-engine`, Triple-Host local DX, and ENGINE health/startup checks. No NuGet package pin in V1.

**Amendment (2026-12-13):** Cut-over apps that expose Request Numbers **must** `ProjectReference` **both**:

- `BreezeOn.ProcessEngine.Client` — CreateProcess (writes initiation history), standalone History, and `ResolveSequenceMetadata` over HTTP. `ProcessEngine:BaseUrl` → ENGINE host (`BreezeOn.Engine`).
- `BreezeOn.ProcessEngine` — `IProcessSequenceService` and `IRequestNumberFormatter` via `AddBreezeOnProcessEngine` on the application connection.

The library is **not** host-only for those shared types. Apps **must not** reimplement GenerateSequence. The consumer owns **when**, **whether**, and **triggers** only. Contract: [generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md) · [ownership-matrix.md](../architecture/process-runtime/ownership-matrix.md).

```xml
<ProjectReference Include="..\..\breezeon-system-process-engine\src\BreezeOn.ProcessEngine.Client\BreezeOn.ProcessEngine.Client.csproj" />
<ProjectReference Include="..\..\breezeon-system-process-engine\src\BreezeOn.ProcessEngine\BreezeOn.ProcessEngine.csproj" />
```

### Explicit non-goals (V1) / Future Direction

Process Engine V1 is **not** a workflow engine. Out of scope for Current Implementation:

- Visual workflow designer
- Timers / schedulers
- Service bus / message orchestration
- Retry policies as a platform product
- Cross-process state machines / workflow execution runtime

Those capabilities remain **Future Direction**, aligned with [DEV-001](../docs/deviations/DEV-001-process-framework-future-engine-vision.md). PE may later host workflow execution that **reuses** table resolution, context, and metadata foundations — without claiming that work as shipped today.

Hard-coded permanent “generate on Submit” as a platform trigger is also a non-goal: applications choose when to execute GenerateSequence.

### Ownership boundaries

| Concern | Owner |
| --- | --- |
| Process, Process History, CreateProcess, standalone History, `ResolveSequenceMetadata`, formatter semantics | `breezeon-system-process-engine` |
| Schema `Global` container and `Global.P_GET_ProcessTable` | `breezeon-system-process-engine` ([ADR-031](ADR-031-schema-ownership-and-current-model-ssot.md)). EAC deploys |
| Variable SQL; local reset **deployment** of PE SQL | `breezeon-system-admin-eac` |
| GenerateSequence shared implementation (`IProcessSequenceService`, `IRequestNumberFormatter`) | `breezeon-system-process-engine` library via `AddBreezeOnProcessEngine`. Not host-only for these types |
| GenerateSequence when / whether / triggers, extension Sequence* columns, context contributors, Request Number UI | Product application (standards-governed; INV is the reference). Must not fork the algorithm |
| Org AA / ADRs / UX patterns | `standards` |
| Shared UI presentation (`Bo*`, History grid display models) — not runtime persistence clients | `breezeon-system-shared-ui` |

EAC **deploys** PE runtime SQL via local reset discovery; EAC does **not** own those authoritative definitions ([ADR-028](ADR-028-process-runtime-ownership-process-engine.md)).

## Consequences

- `standards` documents ENGINE (`BreezeOn.Engine`) + Client + internal library in naming, landscape, application model, and process-runtime docs.
- Product bootstrap requires Sequence* columns, the **full ENGINE dependency model** (Client + library `AddBreezeOnProcessEngine` when Request Numbers are in scope + BaseUrl + Triple-Host + health/startup), and Request Number UI placement.
- Local EAC reset discovers and applies the sibling PE Process and History SQL pack. It does not apply a sequence counter.
- PF authoring and Process Metadata Framework (runtime) remain separately documented; glossary disambiguates both terms.
- Workflow designer / timers / bus / retries stay Future / DEV-001 — agents must not treat them as shipped PE capability.
- **Amended by [ADR-028](ADR-028-process-runtime-ownership-process-engine.md):** PE owns Process and Process History, not sequence-only metadata.
- **Amended 2026-04-13:** No Global sequence counter. Allocation is not an ENGINE HTTP API. `ResolveSequenceMetadata` and `IRequestNumberFormatter` semantics stay centralized. `ProcessGUID` and Process History stay ENGINE-owned.
- **Amended 2026-12-13:** Request Number apps consume Client and library. GenerateSequence binds to `IProcessSequenceService`. See the amendment below.

## Amendment — GenerateSequence execution ownership (2026-04-13)

| Topic | Platform behaviour at that amendment |
| --- | --- |
| Execution | Moved off ENGINE HTTP and off the Global counter. INV is the reference for timing. |
| Standards | [ADR-027](ADR-027-request-number-and-sequence-allocation.md) · [generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md). No private numbering architectures. |
| Counter | Removed. No replacement table. Allocate on `{UniqueCode}.Process` rows for that `SequenceTemplate`. |
| Still ENGINE HTTP | `ResolveSequenceMetadata`, token/context, CreateProcess (includes initiation history), standalone History, `ProcessGUID`. |
| Formatter | Shared `IRequestNumberFormatter`. Apps must not invent another. |

## Amendment — Client and library consumption (2026-12-13)

This supersedes any reading of the 2026-04-13 execution row as permission to copy the algorithm, to omit the library `ProjectReference`, or to treat `BreezeOn.ProcessEngine` as host-only for these types.

| Topic | Current platform behaviour |
| --- | --- |
| Client | `ProjectReference` `BreezeOn.ProcessEngine.Client`. CreateProcess (writes initiation history), standalone History, and `ResolveSequenceMetadata` are ENGINE HTTP. `ProcessEngine:BaseUrl` required. |
| Library | `ProjectReference` `BreezeOn.ProcessEngine`. `IProcessSequenceService` and `IRequestNumberFormatter` via `AddBreezeOnProcessEngine` on the application connection. Not host-only. |
| Consumer | Owns **when**, **whether**, and **triggers** only. Must not reimplement GenerateSequence. |
| Contract | [generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md) · [ownership-matrix.md](../architecture/process-runtime/ownership-matrix.md) |

## Related

- [ADR-024](ADR-024-platform-process-root.md)
- [ADR-027](ADR-027-request-number-and-sequence-allocation.md)
- [generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md)
- [ownership-matrix.md](../architecture/process-runtime/ownership-matrix.md)
- [generate-sequence-capability.md](../architecture/process-runtime/generate-sequence-capability.md)
- [ADR-019](ADR-019-process-framework-metadata.md)
- [ADR-028](ADR-028-process-runtime-ownership-process-engine.md)
- [architecture/process-engine/README.md](../architecture/process-engine/README.md)
- [architecture/process-metadata/README.md](../architecture/process-metadata/README.md)
- [architecture/process-runtime/README.md](../architecture/process-runtime/README.md)
- [DEV-001](../docs/deviations/DEV-001-process-framework-future-engine-vision.md)
- PE repo: [`Breeze-On/breezeon-system-process-engine`](https://github.com/Breeze-On/breezeon-system-process-engine)
