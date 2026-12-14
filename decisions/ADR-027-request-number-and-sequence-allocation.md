<!-- Classification: DEC; Scope: platform; Domain: Platform; Capability: ProcessSequence -->
# ADR-027 — Request Number and sequence allocation

## Status

Amended — 2026-12-13

GenerateSequence **execution** binds to library `IProcessSequenceService` (`AddBreezeOnProcessEngine`). The consumer owns **when**, **whether**, and **triggers** only and must not fork the implementation. The behavioral rules in this ADR remain platform law. `Global.ProcessSequenceCounter` and `Global.P_POST_ProcessSequenceAllocate` are removed. Contract: [generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md) · [ownership-matrix.md](../architecture/process-runtime/ownership-matrix.md).

## Context

Process instances need a **business display identity** (Request Number) in addition to the immutable technical `ProcessGUID` from [ADR-024](ADR-024-platform-process-root.md). Administrators configure templates per Application Context via Variables. Allocation must be concurrency-safe and identical across product applications. Process Engine resolves sequence metadata and standardizes Request Number formatting ([ADR-026](ADR-026-process-engine-and-metadata-framework.md)). Applications call library `IProcessSequenceService`. They own **when**, **whether**, and **triggers** only. They must not invent a numbering architecture or fork the implementation.

This decision freezes the persistence contract, Variable Codes, digit formatting, save/generate lifecycle, uniqueness policy, and UI placement for Request Number.

## Decision

### Identities

| Identity | Role |
| --- | --- |
| **`ProcessGUID`** | Immutable technical platform id (`Global.Process`). Apps must not mint. |
| **Request Number** | **Computed** business display id — never a persisted column. Formatted from `SequenceDisplay` + `Sequence` (or `DRAFT` when sequence is null) using shared `IRequestNumberFormatter` semantics. |

### Persistence columns (every `{UniqueCode}.Process`)

Required on every application Process **extension** table:

| Column | Type | Role |
| --- | --- | --- |
| `SequenceTemplate` | `NVARCHAR(600) NULL` | Resolved allocation-stream key (after token resolution) |
| `SequenceDisplay` | `NVARCHAR(600) NULL` | Resolved display prefix (after token resolution) |
| `Sequence` | `INT NULL` | Allocated integer; null until generated |

**Never persist** `RequestNumber` or `SequenceDigits` on the extension (or on `Global.Process`). Digit width is host app configuration only.

`Global.Process` stays ADR-024-minimal — no sequence columns there.

### Variable Codes (permanent contracts)

| Variable Code | Role |
| --- | --- |
| `sequence-template` | Source template for allocation stream key |
| `sequence-display` | Source template for display prefix |

Rules:

- Codes are **permanent contracts** — not localization keys or user-facing labels. Do not rename or alias.
- Missing / unset Variable at the Application Context → resolved raw string **`""`** (no error, no platform fallback default).
- **Generation remains allowed** when either or both Variables are missing (empty template stream is valid).

### Digits

- App configuration section: **`ProcessSequence:Digits`**
- Default: **4**
- Applied using shared `IRequestNumberFormatter` / `ProcessSequenceOptions` semantics (platform-standardized) on Process View / initiation display. Applications must not invent an alternate formatter.
- **Pad, never truncate.**
- Status Report SQL **must duplicate those semantics** in `{AppSchema}.P_GET_StatusReport` (`RequestNumberDisplay` projection). There is no separate SQL function; drift from the formatter is a defect ([database.md](../docs/database.md) § Request Number / `RequestNumberDisplay`)
- Not stored per row; changing digits re-pads on read (e.g. 4→6 ⇒ `PREFIX-001234`)

Formatting:

| `Sequence` | Request Number |
| --- | --- |
| `null` | `SequenceDisplay + "DRAFT"` |
| integer | `SequenceDisplay + Sequence.ToString(D{digits})` |

### Save vs generate lifecycle

| Moment | Behavior |
| --- | --- |
| **Save** (while `Sequence IS NULL`) | Re-resolve Variables + tokens; **overwrite** `SequenceTemplate` / `SequenceDisplay` |
| **After `Sequence` is set** | Template + Display are **frozen** (immutable); save refresh no-ops |
| **Generate** | Consumer calls `IProcessSequenceService`: the shared implementation allocates the next integer for the template stream inside this application's `{UniqueCode}.Process` rows; sets `Sequence`; rejects if already set |

Save does **not** allocate a sequence. Applications choose when to call `IProcessSequenceService` (typical: after Initiation **Submit**).

### GenerateSequence

Authoritative algorithm, implemented only by `IProcessSequenceService` (platform law — [generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md)). Consumers must not copy it:

1. Load extension `Sequence` / `SequenceTemplate` / `SequenceDisplay` on the application's `{UniqueCode}.Process`.
2. If `Sequence IS NOT NULL` → fail with exact message:  
   **`Sequence was already generated for this ProcessGUID`**
3. Re-resolve metadata via Process Engine `ResolveSequenceMetadata` when refresh is required (missing Variables → `""`); generation still proceeds. Do not reimplement resolution.
4. Refresh Template/Display while `Sequence IS NULL`.
5. Allocate the next integer for that `SequenceTemplate` **within this application schema**: `1` when none exists, otherwise `MAX(Sequence) + 1`. Concurrency: **`UPDLOCK` / `HOLDLOCK`** on the application's Process rows for that template. No counter table.
6. Assign `Sequence` with optimistic `WHERE Sequence IS NULL`.
7. Format Request Number with current `ProcessSequence:Digits` using shared `IRequestNumberFormatter` semantics. Never persist Request Number.

**Allocation stream key** = resolved `SequenceTemplate` string **only** (not AE, not Application). **Stream scope is one application schema.** The same resolved template in another application is a different stream.

On failure, the **caller** rolls back the application transaction → **no number reserved**. The integer exists only on the Process row.

### Uniqueness

Request Numbers are **not** required to be unique across applications. The allocated integer is unique only within a resolved `SequenceTemplate` inside one application's `{UniqueCode}.Process` rows. Do not add standards, tests, or validations that require cross-app Request Number uniqueness.

### UI placement

| Surface | Contract |
| --- | --- |
| Process Request section | **Three** fields: **Request Number** (left), **Initiator**, **Requested Date** |
| Request Number control (initiation) | Disabled `BoTextField`; resolve AE Variables via `IProcessMetadataResolver`, then `IRequestNumberFormatter.FormatInitiationDisplay` — never format from unset model `SequenceDisplay` |
| Request Number control (Process View) | `BoFieldReadOnly` (computed display; not an editable scalar column) |
| Process View | Same Request Number display in Process Request; **App Title = `[Request Number] - [Application Name]`**; browser document title = Request Number only — [process-view.md](../docs/ui/patterns/process-view.md) |
| Status Report Keyword | When Request Number is searchable / shown, `{AppSchema}.P_GET_StatusReport` `@Keyword` **must** match the **formatted** Request Number (not `SequenceDisplay` alone) — [status-report.md § Keyword](../docs/ui/patterns/status-report.md#keyword-locked--server-contract) |

SSOT patterns: [process-request-section.md](../docs/ui/patterns/process-request-section.md) · [process-view.md](../docs/ui/patterns/process-view.md).

## Consequences

- Every product Process extension schema includes `SequenceTemplate` / `SequenceDisplay` / `Sequence`.
- Product apps that expose Request Numbers `ProjectReference` both `BreezeOn.ProcessEngine.Client` (CreateProcess, History, `ResolveSequenceMetadata`) and `BreezeOn.ProcessEngine` (`AddBreezeOnProcessEngine` for `IProcessSequenceService` and `IRequestNumberFormatter`), and bind `ProcessSequence:Digits`.
- Initiation Save refreshes templates until sequence generation; Submit (or the app-chosen moment) calls `IProcessSequenceService`. The consumer owns when, whether, and triggers only.
- UI shows Request Number left of Initiator; Process View App Title uses `[Request Number] - [Application Name]`; browser document title uses Request Number only.
- Cross-app duplicate display strings (e.g. two apps both showing `INV-0001`) are allowed. Each application stream starts at 1.
- INV (`breezeon-corp-fin-inv`) is the reference implementation. Other applications follow this ADR; they do not fork a numbering design.
- **Amended 2026-04-13:** no `Global.ProcessSequenceCounter` and no `P_POST_ProcessSequenceAllocate`. No replacement counter table. Stream scope narrowed from cross-app Global to per-application schema.
- **Amended 2026-12-13:** execution binds to `IProcessSequenceService`. No forks. See the amendment below.

## Amendment — GenerateSequence execution ownership (2026-04-13)

| Topic | Platform behaviour at that amendment |
| --- | --- |
| Execution | Moved off ENGINE HTTP and off the Global counter. Timing stays with the consumer. |
| Standards | This ADR · [generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md). Execution ownership is not freedom to invent numbering architectures. |
| Storage | `Global.ProcessSequenceCounter` and `Global.P_POST_ProcessSequenceAllocate` are removed. No replacement counter table. Next integer from `{UniqueCode}.Process` rows for that `SequenceTemplate`, under `UPDLOCK` / `HOLDLOCK`, starting at 1. |
| Stream | Per application schema. The former Global counter was one stream per template across applications. |
| Resolution | `ResolveSequenceMetadata` remains Process Engine. Consumers call it. |
| Formatter | Shared `IRequestNumberFormatter` semantics. No alternate formatters. |
| Unchanged | `ProcessGUID` authority; Sequence\* columns; Variable Codes; fail message; `DRAFT`; Digits default 4; pad-not-truncate; never persist RequestNumber. |

## Amendment — bind execution to IProcessSequenceService (2026-12-13)

This supersedes any reading of the 2026-04-13 execution row as permission to copy the algorithm or to ship a private GenerateSequence.

| Topic | Current platform behaviour |
| --- | --- |
| Implementation | Library `IProcessSequenceService` via `AddBreezeOnProcessEngine` on the caller connection. Not an ENGINE HTTP route. |
| Consumer | Owns **when**, **whether**, and **triggers** only. |
| Must not | Fork the algorithm, the fail message, the `DRAFT` rule, the formatter, or metadata resolution. |
| Contract | [generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md) · [ownership-matrix.md](../architecture/process-runtime/ownership-matrix.md) |

## Related

- [ADR-026](ADR-026-process-engine-and-metadata-framework.md)
- [ADR-024](ADR-024-platform-process-root.md)
- [ADR-028](ADR-028-process-runtime-ownership-process-engine.md) — PE owns Process / History / `ProcessGUID`; GenerateSequence is library `IProcessSequenceService`, not ENGINE HTTP
- [generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md)
- [ownership-matrix.md](../architecture/process-runtime/ownership-matrix.md)
- [generate-sequence-capability.md](../architecture/process-runtime/generate-sequence-capability.md)
- [architecture/process-metadata/README.md](../architecture/process-metadata/README.md)
- [architecture/process-engine/README.md](../architecture/process-engine/README.md)
- [architecture/variables/variables-standard.md](../architecture/variables/variables-standard.md)
- [docs/database.md](../docs/database.md) § Process table convention
- [architecture/applications/inv.md](../architecture/applications/inv.md) — reference implementation
