<!-- Classification: DEC; Scope: platform; Domain: Platform; Capability: ProcessEngine -->
# ADR-026 — Process Engine and Process Metadata Framework (runtime)

## Status

Amended — Process Engine owns Process, Process History, table-resolution consumption, token/context, and sequence **metadata** resolution ([ADR-028](ADR-028-process-runtime-ownership-process-engine.md)). GenerateSequence **execution** is application-owned (2026-04-13). SSOT: [generate-sequence-capability.md](../architecture/process-runtime/generate-sequence-capability.md).

## Context

[ADR-024](ADR-024-platform-process-root.md) established the two-tier Process runtime (`Global.Process` + `{UniqueCode}.Process`). Product applications need reusable platform services for:

- Resolving which application Process extension table a `ProcessGUID` belongs to
- Resolving bracket tokens against process context
- Reading Application Context Variable TEXT values into sequence templates
- Standardizing **Request Number** formatting

GenerateSequence **execution** is an application capability under platform rules ([ADR-027](ADR-027-request-number-and-sequence-allocation.md)). Metadata resolution and formatter semantics must not be reimplemented inside product apps or inside `breezeon-system-shared-ui`. These capabilities are **orthogonal** to Process Framework **definition** metadata ([ADR-019](ADR-019-process-framework-metadata.md)) — PF remains Roles / Steps / Options authoring; this decision covers **runtime** Process Metadata. Sequence allocation execution does not.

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
| `Global.P_GET_ProcessTable` | `breezeon-system-admin-eac` — authoritative Process table resolution by `ProcessGUID` |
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
| GenerateSequence execution | Application capability (2026-04-13). Not a PE SQL object. [generate-sequence-capability.md](../architecture/process-runtime/generate-sequence-capability.md) |
| Counter DDL/SP (`Global.ProcessSequenceCounter`, `Global.P_POST_ProcessSequenceAllocate`) | **Removed** (2026-04-13). No replacement counter table. |
| Process create (`CreateProcessAsync` → `Global.P_POST_Process`) | Shipped. Also writes initiation Process History (`UserGuid`, `StepCode`, `OptionCode`, `Comments`). Apps must not also `RecordProcessHistory` on that path. ([ADR-028](ADR-028-process-runtime-ownership-process-engine.md)) |
| Process History record/query (`RecordProcessHistoryAsync` + projection SP) | Shipped for **later** actions and display-ready read ([ADR-028](ADR-028-process-runtime-ownership-process-engine.md)) |
| Process Runtime SQL pack (`Global.Process`, `Global.ProcessHistory`, runtime SPs) | Shipped (authoritative in PE; EAC deploys on local reset). No sequence counter. |

Detail and algorithms: [ADR-027](ADR-027-request-number-and-sequence-allocation.md).

### `Global.Process` remains ADR-024-minimal

`Global.Process` holds only platform identity + Application Context binding + audit. **Sequence columns live on every `{UniqueCode}.Process` extension only.** Do not add `SequenceTemplate`, `SequenceDisplay`, `Sequence`, `RequestNumber`, or digit-width columns to `Global.Process`.

### Consumption

Product applications that consume Process Runtime use the **full ENGINE dependency model** (no subset bypass): sibling checkout of `breezeon-system-process-engine`, **`ProjectReference`** to `BreezeOn.ProcessEngine.Client`, `ProcessEngine:BaseUrl` → ENGINE host (`BreezeOn.Engine`), Triple-Host local DX, and ENGINE health/startup checks. The internal library `BreezeOn.ProcessEngine` is used **by the ENGINE host**, not as in-proc SQL runtime DI in cut-over product apps. No NuGet package pin in V1.

```xml
<ProjectReference Include="..\..\breezeon-system-process-engine\src\BreezeOn.ProcessEngine.Client\BreezeOn.ProcessEngine.Client.csproj" />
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
| `Global.P_GET_ProcessTable`, Variable SQL; schema `Global` container; local reset **deployment** of PE SQL | `breezeon-system-admin-eac` |
| GenerateSequence execution, extension Sequence* columns, context contributors, Request Number UI | Product application (standards-governed; INV is the reference) |
| Org AA / ADRs / UX patterns | `standards` |
| Shared UI presentation (`Bo*`, History grid display models) — not runtime persistence clients | `breezeon-system-shared-ui` |

EAC **deploys** PE runtime SQL via local reset discovery; EAC does **not** own those authoritative definitions ([ADR-028](ADR-028-process-runtime-ownership-process-engine.md)).

## Consequences

- `standards` documents ENGINE (`BreezeOn.Engine`) + Client + internal library in naming, landscape, application model, and process-runtime docs.
- Product bootstrap requires Sequence* columns, the **full ENGINE dependency model** (Client + BaseUrl + Triple-Host + health/startup), and Request Number UI placement.
- Local EAC reset discovers and applies the sibling PE Process and History SQL pack. It does not apply a sequence counter.
- PF authoring and Process Metadata Framework (runtime) remain separately documented; glossary disambiguates both terms.
- Workflow designer / timers / bus / retries stay Future / DEV-001 — agents must not treat them as shipped PE capability.
- **Amended by [ADR-028](ADR-028-process-runtime-ownership-process-engine.md):** PE owns Process and Process History, not sequence-only metadata.
- **Amended 2026-04-13:** GenerateSequence execution is the application. `ResolveSequenceMetadata` and `IRequestNumberFormatter` semantics stay centralized. `ProcessGUID` and Process History stay ENGINE-owned.

## Amendment — GenerateSequence execution ownership (2026-04-13)

| Topic | Current platform behaviour |
| --- | --- |
| Execution | Consumer application. INV is the reference. |
| Standards | [ADR-027](ADR-027-request-number-and-sequence-allocation.md) · [generate-sequence-capability.md](../architecture/process-runtime/generate-sequence-capability.md). No private numbering architectures. |
| Counter | Removed. No replacement table. Allocate on `{UniqueCode}.Process` rows for that `SequenceTemplate`. |
| Still ENGINE | `ResolveSequenceMetadata`, token/context, CreateProcess (includes initiation history), standalone History, `ProcessGUID`. |
| Formatter | Shared `IRequestNumberFormatter`. Apps must not invent another. |

## Related

- [ADR-024](ADR-024-platform-process-root.md)
- [ADR-027](ADR-027-request-number-and-sequence-allocation.md)
- [generate-sequence-capability.md](../architecture/process-runtime/generate-sequence-capability.md)
- [ADR-019](ADR-019-process-framework-metadata.md)
- [ADR-028](ADR-028-process-runtime-ownership-process-engine.md)
- [architecture/process-engine/README.md](../architecture/process-engine/README.md)
- [architecture/process-metadata/README.md](../architecture/process-metadata/README.md)
- [architecture/process-runtime/README.md](../architecture/process-runtime/README.md)
- [DEV-001](../docs/deviations/DEV-001-process-framework-future-engine-vision.md)
- PE repo: [`Breeze-On/breezeon-system-process-engine`](https://github.com/Breeze-On/breezeon-system-process-engine)
