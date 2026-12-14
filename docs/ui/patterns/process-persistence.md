<!-- Classification: AA; Scope: platform; Domain: UI; Capability: ProcessPersistence -->
# Process persistence (Save / Submit)

Owner: Architecture · product application services · Process Engine runtime services · [ADR-024](../../../decisions/ADR-024-platform-process-root.md) · [ADR-028](../../../decisions/ADR-028-process-runtime-ownership-process-engine.md)

Related: [process-view.md](process-view.md) · [process-history.md](process-history.md) · [process-runtime](../../../architecture/process-runtime/README.md) · [ADR-025](../../../decisions/ADR-025-process-history.md) · [ADR-027](../../../decisions/ADR-027-request-number-and-sequence-allocation.md) · [ADR-028](../../../decisions/ADR-028-process-runtime-ownership-process-engine.md) · [page-footer-actions.md](page-footer-actions.md) · [overlays.md](../shell/overlays.md) · [initiation-experience.md](initiation-experience.md)

## Single persistence path

Save and Submit share the same persistence behavior:

| Operation | Persist | Create process records | Redirect to Process View | Mandatory validation |
| --- | --- | --- | --- | --- |
| **Save** | Yes | Yes | Yes | No |
| **Submit** | Yes | Yes | Yes | Yes |

Submit mandatory validation is **multi-layer** (Shared UI `Validate` + domain Submit validate, Phase A then Phase B cross-field). See [forms.md § Multi-layer validation](../controls/forms.md#multi-layer-validation--shared-ui--domain-locked). Save still skips that gate.

No workflow engine / step-transition execution in v1. Initiation Save/Submit **do** write a Process History row for the completed option (`00`/`va` or `00`/`va1`) inside `CreateProcessAsync` — [ADR-025](../../../decisions/ADR-025-process-history.md). Do not also call `RecordProcessHistoryAsync`.

## Layering

```text
UI → Application Service → Persistence Orchestration → Database
```

The UI must not persist Process tables directly.

## Mandatory create order

1. Create `Global.Process` **and** the initiation history row via Process Engine **`CreateProcessAsync`** → `Global.P_POST_Process` + `Global.P_POST_ProcessHistory`. Pass `UserGuid`, `StepCode`, `OptionCode`, and `Comments` (`00` + `va` for Submit, `00` + `va1` for Save).
2. Database generates `ProcessGUID`.
3. Do **not** call `RecordProcessHistoryAsync` on this path. Standalone history remains for later workflow actions only.
4. Create `{UniqueCode}.Process` with that `ProcessGUID` (including Sequence\* columns as null initially).
5. Resolve and persist `SequenceTemplate` / `SequenceDisplay` from AE Variables (`sequence-template` / `sequence-display`) via Process Engine `ResolveSequenceMetadata` while `Sequence IS NULL` (Save overwrites until sequence is set — [ADR-027](../../../decisions/ADR-027-request-number-and-sequence-allocation.md)). Do not reimplement resolution.
6. **GenerateSequence** (application) — **application-chosen timing**. Typical: after Initiation **Submit** (not on Save). Next integer per `SequenceTemplate` on this `{UniqueCode}.Process` (`UPDLOCK` / `HOLDLOCK`; start at 1). No counter table. Fail if already generated with the exact message in ADR-027; on failure roll back so **no number is reserved**. [generate-sequence-capability.md](../../../architecture/process-runtime/generate-sequence-capability.md). INV is the reference.
7. Commit the **application** transaction (extension + sequence + business data). ENGINE Client calls use ENGINE’s own SQL connection — there is **no** ambient app transaction across the HTTP API boundary ([ADR-028](../../../decisions/ADR-028-process-runtime-ownership-process-engine.md)). CreateProcess (root + initiation history) has already committed on that connection.
8. Return `ProcessGUID`.
9. Redirect to Process View (terminal).

Application repositories **must not** mint `ProcessGUID` values, **must not** `INSERT` into `Global.Process` / `Global.ProcessHistory`, and **must not** call runtime persistence SPs directly. GenerateSequence does not use a Global counter; never persist `RequestNumber` / `SequenceDigits`. Process Runtime apps use the **full ENGINE dependency model** (Client + `ProcessEngine:BaseUrl` + Triple-Host + health/startup checks) for CreateProcess, History, and `ResolveSequenceMetadata` — application ownership of GenerateSequence does not waive that model.

## Page Freeze

On Save or Submit ([Stability-First Loading](../shell/overlays.md#stability-first-loading)):

- Freeze the page **immediately** (`IBoPageFreezeService.RunHandoffAsync`) with message **“Processing...”** (`PageFreeze_PleaseWait` / `message: null`) — [overlays.md](../shell/overlays.md).
- `RunHandoffAsync` paints the overlay **before** mandatory/domain validation and persistence (no intentional delay). Validation may run under the freeze; on validation failure **Hide immediately** and show the Alert toast.
- Prevent all interaction and duplicate actions.
- On **successful** persistence, keep the page frozen for **honest persist work only** (no presentation floor), then **navigate while the freeze remains visible**. Do **not** Hide between persist completion and `NavigateTo` — that creates a brief interactive flash before Process View.
- After the application transaction commits, navigate with `IBoApplicationContextNavigation.NavigateToProcessViewAfterWorkflowSuccess(ae, processGuid, CreateProcess)` so Shared UI arms the one-shot workflow-success arrival intent. Do **not** arm inside Engine `CreateProcessAsync` (too early — extension, GenerateSequence, and the application commit can still fail).
- Process View completes the same freeze via `IBoPageLifecycle.CompleteHandoffOrRunAsync` (`BoRevealProfile.WorkflowSuccess`) at **stable-enough** hydrate; platform arms decorative arrival while withheld when intent matches — [process-view.md](process-view.md) · [motion.md](../foundations/motion.md#workflow-success-arrival-process-view-only). Outcome toasts only **after** Hide — [overlays.md](../shell/overlays.md).

## Post-persist

Navigate to `/process-view?AE=…&PGUID=…` via **`NavigateToProcessViewAfterWorkflowSuccess`** (arms arrival + preserves `AE`). Process View is terminal in v1 — see [process-view.md](process-view.md).
