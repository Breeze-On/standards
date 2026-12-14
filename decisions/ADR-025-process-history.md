<!-- Classification: DEC; Scope: platform; Domain: Platform; Capability: ProcessHistory -->
# ADR-025 — Process History runtime ledger

## Status

Amended — ownership of Process History table / SPs / projection transferred to Process Engine per [ADR-028](ADR-028-process-runtime-ownership-process-engine.md). Ledger semantics and PF initiation conventions remain.

**Amendment (2026-04-13):** `CreateProcessAsync` writes the initiation history row (`UserGuid`, `StepCode`, `OptionCode`, `Comments`). Standalone `RecordProcessHistoryAsync` remains for later actions. Applications must not call it on the normal CreateProcess path.

## Context

[ADR-024](ADR-024-platform-process-root.md) established `Global.Process` so platform capabilities (shared history, comments, attachments, notifications) can relate to a process without application-specific keys. Product apps already expose a Process History **tab** chrome, but content was a stub (Process Request fields only). Business users need a history of **decisions and workflow actions** (Submit, Save, Approve, Reject, Return, Cancel) — not a field-level audit trail.

Process Framework ([ADR-019](ADR-019-process-framework-metadata.md)) remains definition metadata only. History must live in the **runtime** Global tier and be reusable across INV, QCR, and future applications.

## Decision

### Ledger

| Asset | Owner |
| --- | --- |
| `Global.ProcessHistory` | breezeon-system-process-engine |
| `Global.P_POST_ProcessHistory` | breezeon-system-process-engine (authoritative create; apps must not INSERT or call SP directly) |
| `Global.P_GET_ProcessHistoryByProcessGUID` | breezeon-system-process-engine (**display-ready projection**; consumes PF + Identity) |
| Thin History presentation (`BoProcessHistory` / Table + Feed) + display models (`BoProcessHistoryDisplayRow`) | breezeon-system-shared-ui |
| Action triggers + page composition | Product applications |

Rows are append-only business decision events keyed by `ProcessGUID`. **Not** field-level audit. Comments for an action persist on the history row only — not on `{UniqueCode}.Process`.

### Projection ownership

**Process Engine owns Process History persistence, query APIs, and the display-ready projection SP.** `P_GET_ProcessHistoryByProcessGUID` returns display-ready columns (`Role`, `Name`, `ResponseStatus`, `CompletedDate`, `Comments`, `UserGUID`) by joining the ledger to Process Framework metadata (EAC-owned) and `Identity.Users` (DisplayName → Name; `UserGUID` projected as opaque identity key for SHARED-UI avatar resolution — **not** photo bytes). Sort: `CompletedDate DESC`, `ProcessHistoryGUID DESC` (newest-first). SHARED-UI owns thin History presentation (Table + Feed) and display models only (`BoProcessHistoryDisplayRow`); it must **not** own create/list SQL clients or re-implement Role / Name / Response Status projection ([ADR-028](ADR-028-process-runtime-ownership-process-engine.md)).

### Process Framework conventions (normative for Process History)

**Initiation (PanelInitiation ≡ Step `00`):**

1. Entry Step (lowest `sortOrder`) must have code **`00`**.
2. On Step `00`: **`va`** = Submit (required); **`va1`** = Save (optional).
3. Missing step `00` or missing `va` → New Request must not render (configuration Application Error).
4. Missing `va1` on step `00` → do not render Save.
5. **`va1` has Save meaning only on Step `00`.** Presence of `va1` on any other step must never imply Save.

**Dual role of Option Code `va` (clarification — complementary, not conflicting):**

- On Step `00`: initiation **Submit** (this ADR; UX/runtime History write triggers unchanged).
- Across Actionable Steps (including `00`): platform **happy-path / primary route** convention (documentation/governance). Living SSOT: [architecture/process-framework/README.md](../architecture/process-framework/README.md) · analysis: [ai-analysis-contract.md](../architecture/process-framework/ai-analysis-contract.md).
- **`va1`** remains Save-only on Step `00` and is **not** part of the happy-path walk.
- No schema `IsDefault` field and no change to History persistence or initiation gating from this clarification.

**`response-status`:**

- Mandatory conventional Option metadata Code on every option that can generate a Process History record.
- Missing / empty value = invalid Process Framework configuration.
- Not an ADR-019 reserved system column code; enforced as a Process History platform rule.

### Persistence

Initiation Save/Submit writes history through Process Engine `CreateProcessAsync` (`UserGuid`, `StepCode`, `OptionCode`, `Comments`) → `P_POST_ProcessHistory`. Applications must not also call `RecordProcessHistoryAsync` on that path. Later workflow option completion uses standalone `RecordProcessHistoryAsync`. INSERT-only; ADR-005 audit quartet stamped on create; no UPDATE SP in v1. ENGINE HTTP commits CreateProcess (root + initiation history) on ENGINE's connection ([ADR-028](ADR-028-process-runtime-ownership-process-engine.md)).

## Consequences

- STANDARDS process-runtime, process-view, process-persistence, initiation, and PF authoring docs document these conventions as current reality.
- Process Engine ships table + SPs (including projection); EAC retains PF validation for required `response-status` and deploys PE SQL on local reset.
- SHARED-UI ships thin History presentation (Table + Feed) + display models, initiation rules (`va1` Save only on `00`), Comments default fragment — **not** runtime persistence clients.
- Product apps remap seeds (e.g. step-`00` `va1` = Save) and wire Save/Submit + Process View host via Process Engine services.
- **Amended by [ADR-028](ADR-028-process-runtime-ownership-process-engine.md):** PE owns Process History; SHARED-UI is presentation-only for history display.
- **Amended 2026-04-13:** CreateProcess includes the initiation history row. Standalone `RecordProcessHistoryAsync` remains. Apps must not record history again on the normal CreateProcess path.

## Amendment — CreateProcess writes initiation history (2026-04-13)

| Topic | Current platform behaviour |
| --- | --- |
| Initiation | `CreateProcessAsync` inputs `UserGuid`, `StepCode`, `OptionCode`, `Comments` write the `00` / `va` or `00` / `va1` row |
| Normal create path | Do not also call `RecordProcessHistoryAsync` |
| Later actions | Standalone `RecordProcessHistoryAsync` remains ENGINE-owned |
| Unchanged | Append-only ledger; apps must not INSERT or call history SPs directly; `ProcessGUID` stays authoritative |

## Related

- [ADR-024](ADR-024-platform-process-root.md)
- [ADR-019](ADR-019-process-framework-metadata.md)
- [architecture/process-framework/README.md](../architecture/process-framework/README.md) — happy-path / mental model SSOT
- [architecture/process-framework/ai-analysis-contract.md](../architecture/process-framework/ai-analysis-contract.md)
- [ADR-005](ADR-005-mandatory-transactional-audit-columns.md)
- [ADR-028](ADR-028-process-runtime-ownership-process-engine.md)
- [architecture/process-runtime/README.md](../architecture/process-runtime/README.md)
- [docs/ui/patterns/process-history.md](../docs/ui/patterns/process-history.md)
