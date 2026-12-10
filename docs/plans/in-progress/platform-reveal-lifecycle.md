# Platform Reveal Lifecycle Standardization

Authoritative working copy (after approval): [docs/plans/in-progress/platform-reveal-lifecycle.md](docs/plans/in-progress/platform-reveal-lifecycle.md)

Supersedes reveal-sequencing guidance in [docs/plans/in-progress/platform-loading-philosophy-assessment.md](docs/plans/in-progress/platform-loading-philosophy-assessment.md) § B3 (hide-then-`TryRevealAsync`). Stability-First Loading (ADR-032) remains: freeze gates **stable-enough**, not motion **duration**. This plan amends ADR-032’s consequence that workflow-success motion runs after Hide.

## Decision locked

**Framing (mandatory):** This is **platform reveal infrastructure**, not Process View reveal infrastructure. Process View workflow-success is one **profile** on the shared lifecycle. Future apps/pages must consume the same reveal lifecycle; they must not invent page-specific reveal engines, arrival services, or sequencing forks.

**Canonical lifecycle (all scenarios):** Freeze → stable-enough composition → arm reveal/motion while withheld → Freeze Hide → user sees meaningful content already animating (or instantly final if profile = None) → Settled.

**Ownership boundaries (locked):**

| Owner | Owns | Does not own |
| --- | --- | --- |
| **Product page** | Definition of **stable enough** for that surface (what must be loaded/painted before reveal is honest) | Reveal sequencing; freeze Hide timing relative to motion; motion lifecycle; profile execution |
| **Platform (SHARED-UI + STANDARDS)** | Reveal sequencing; freeze/reveal coordination; motion lifecycle; profile execution | Deciding when a page’s composition is stable enough |

**Rule:** Pages determine stability. Platform determines reveal behavior.

**Allowed to vary:** motion profile / intensity only (`None`, shell subtle, Home entrance, workflow-success, future **platform-approved** profiles).

**Forbidden:** product-defined sequencing; page-local reveal engines/arrival services; Hide-before-arm; visible pending/pre-motion; empty arriving shells; appear→disappear→reappear from reveal prep; platform heuristics that infer “stable enough” for a product page.

**Non-goals:** coupling pages to `BoNavHub`; INV-only patches; performance work; loading-philosophy re-litigation beyond reveal sequencing; platform-owned stability detection for arbitrary pages.

```mermaid
sequenceDiagram
  participant Freeze as IBoPageFreezeService
  participant Page as DestinationPage
  participant Reveal as PlatformRevealInfra
  participant User as User

  Freeze->>Freeze: Show_or_handoffHeld
  Page->>Page: Stabilize_pageDefined_stableEnough
  Note over Page: Page owns stability only
  Reveal->>Reveal: Arm_selected_profile_under_withhold
  Note over Reveal: Platform owns sequencing_motion_profiles
  Freeze->>Freeze: Hide
  User->>User: FirstVisibleFrame_already_animating
  Reveal->>Reveal: Settle_decorative
```

## Architecture changes

### 1. Platform reveal infrastructure (new SSOT concept)

Introduce Shared-UI **platform reveal infrastructure** — a sequencing + profile-execution layer for **any** freeze-gated destination (Home, Process View, future pages). It is **not** a Process View subsystem and **not** a Home subsystem.

Contract split:

- **Stabilize** (**product page**): page-defined “stable enough” under withhold/freeze — hydrate/paint until *this page* considers the composition honest to reveal. Platform does **not** inspect page content to decide readiness.
- **Arm** (**platform** profile adapter): promote selected profile to `running` (or no-op for `None`) while freeze still held; commit frames
- **Release** (**platform**): `PageFreeze.Hide()` only after arm/frame commit
- **Settle** (**platform**): decorative; must not re-extend freeze

Intensity is a **`BoRevealProfile`** (name finalizable in Shared-UI), not a sequencing fork. New profiles are **platform-approved** additions to Shared-UI/STANDARDS — products do not ship private reveal engines.

| Profile | Motion | Example consumer (not exclusive owner) |
| --- | --- | --- |
| `None` | No decorative motion; Hide reveals final layout | Ordinary cold hydrate / pages that only need stable reveal |
| `ShellSubtle` | Existing route-enter tokens when shell owns enter | Ordinary soft nav (already shell-owned; no product sequencing) |
| `HomeEntrance` | `--bo-home-entrance-*` | `BoNavHub` as a **consumer** of platform reveal + this profile |
| `WorkflowSuccess` | `--bo-workflow-arrival-*` | Process View as a **consumer** after navigate `Arm` + matching PGUID |

Products: (1) implement `stabilizeAsync` = page stable-enough, (2) select **profile intent** (or receive it from platform helpers). Products do **not** call post-Hide reveal APIs and do **not** author page-local arrival/reveal services.

### 2. Freeze API becomes the sequencing choke point

Extend [`IBoPageFreezeService`](C:/Users/david/Projects/breezeon-system-shared-ui/src/BreezeOn.UI/Overlays/IBoPageFreezeService.cs) / [`BoPageFreezeService`](C:/Users/david/Projects/breezeon-system-shared-ui/src/BreezeOn.UI/Overlays/BoPageFreezeService.cs):

- Keep existing `CompleteHandoffOrRunAsync(message, operation)` as page-stabilize-then-Hide with implicit profile `None`.
- Add overload (concrete chosen shape):

```csharp
Task CompleteHandoffOrRunAsync(
    string? message,
    Func<Task> stabilizeAsync, // PAGE: stable-enough only — platform must not reinterpret
    BoRevealRequest reveal);   // PLATFORM: profile + keys; sequencing owned here
```

`BoRevealRequest` carries profile + profile-specific keys (e.g. `processGuid` for WorkflowSuccess). Semantically:

- `stabilizeAsync` **completing** is the page’s declaration that the composition is stable enough — the platform treats that as the readiness signal and does **not** add its own stability heuristics.
- After `stabilizeAsync`, platform runs profile execution + Hide coordination exclusively.

Implementation order **locked**:

1. Show if needed (existing handoff/Run semantics)
2. `await stabilizeAsync()` — **page** stable-enough boundary
3. Platform invokes profile arm adapter **before** Hide (profile adapters live in Shared-UI — e.g. WorkflowSuccess adapter may use arrival intent service internally; pages never drive that sequencing)
4. Frame wait(s) under freeze when profile has motion
5. `Hide()` in `finally` after arm success/fail-open to final layout

Extract a small internal helper (e.g. `BoRevealRelease`) used by freeze completion and by profile consumers (`BoNavHub`, WorkflowSuccess adapter) so all surfaces share **platform lifecycle code**, not Home UI or Process View UI.

### 3. Workflow-success: profile adapter on platform reveal (not a page reveal engine)

[`IBoWorkflowSuccessArrivalService`](C:/Users/david/Projects/breezeon-system-shared-ui/src/BreezeOn.UI/Process/IBoWorkflowSuccessArrivalService.cs) / [`BoWorkflowSuccessArrivalService`](C:/Users/david/Projects/breezeon-system-shared-ui/src/BreezeOn.UI/Process/BoWorkflowSuccessArrivalService.cs) remain a **WorkflowSuccess profile adapter** (intent arm + motion phase), **not** a general page reveal framework and **not** something future pages should copy.

- Keep `Arm` before navigate (pending suppresses competing shell enter).
- Replace product-facing post-Hide `TryRevealAsync` with **`ArmWhileWithheldAsync`** (or equivalent) invoked **only** from platform reveal/freeze coordination: consume intent → `pending`→`running` + rAF → return **without** Hide. Meaningful composition readiness remains the page’s `stabilizeAsync` duty completed beforehand.
- Mark `TryRevealAsync` obsolete / remove after consumer migration; Gallery + tests updated.
- [`BoProcessViewArrival`](C:/Users/david/Projects/breezeon-system-shared-ui/src/BreezeOn.UI/Process/BoProcessViewArrival.razor): marker-only for this profile; arm is invoked by platform freeze reveal request, not after Hide and not by page-authored sequencing.
- CSS: `pending` = armed under freeze only; **must never be user-visible after Hide**.
- **Future pages** needing motion use a **platform-approved `BoRevealProfile`**, not a new per-page arrival service.

### 4. Home: consume shared platform reveal, keep hub-specific fit

[`BoNavHub`](C:/Users/david/Projects/breezeon-system-shared-ui/src/BreezeOn.UI/Navigation/BoNavHub.razor) remains the Home **fit / stable-enough** owner for hub geometry (page/host definition of stable enough for that surface), but `RevealAfterFitAsync` / `RevealEntranceOnlyAsync` call the shared platform arm→frames→Hide helper for **HomeEntrance** profile execution. No other page references `BoNavHub` for reveal. Hub fit logic is **not** generalized into platform stability detection for arbitrary pages.

## Shared-UI changes (file-level)

| Area | Change |
| --- | --- |
| Overlays | Platform reveal infra: `BoRevealProfile`, `BoRevealRequest`, freeze overload, internal release helper; docs state page=`stabilizeAsync`, platform=sequencing/profiles |
| Process | WorkflowSuccess **profile adapter** only; arm-while-withheld; obsolete post-Hide API; marker docs; do not present as general reveal engine |
| Navigation | `BoNavHub` consumes shared release helper for HomeEntrance; remains fit/stable-enough owner for hub only |
| CSS/JS | Preserve profile motion tokens; pending-under-freeze invariant; no product CSS forks / private reveal engines |
| Tests | Sequencing: Hide never precedes `running` when profile armed; Home arm-before-Hide; platform does not invent stability; fail-open paths |
| Gallery | Golden harness + Page Freeze docs: platform reveal lifecycle + profile examples |
| `docs/public-component-api.md` | Platform reveal freeze overload; ownership boundary; WorkflowSuccess as profile adapter |

## STANDARDS changes

Single locked section (prefer [`docs/ui/foundations/motion.md`](docs/ui/foundations/motion.md) “Platform reveal lifecycle” + cross-link from overlays) — framed as **platform infrastructure**, not Process View or Home exclusive:

- One sequencing model for all freeze-gated reveals.
- **Ownership:** pages define stable-enough; platform owns sequencing, freeze/reveal coordination, motion lifecycle, profile execution.
- Profiles vary intensity; sequencing does not.
- Explicit anti-patterns: Hide-before-arm; product `TryReveal` after `CompleteHandoffOrRunAsync`; visible pending; page-local reveal engines / arrival services; platform inferring page stability.

Update all hide-before-reveal language in:

- [`docs/ui/shell/overlays.md`](docs/ui/shell/overlays.md) (API table, persist handoff sample, anti-patterns)
- [`docs/ui/patterns/process-view.md`](docs/ui/patterns/process-view.md)
- [`docs/ui/patterns/process-persistence.md`](docs/ui/patterns/process-persistence.md)
- [`docs/ui/patterns/page-states.md`](docs/ui/patterns/page-states.md)
- [`docs/ui/patterns/ux-conventions.md`](docs/ui/patterns/ux-conventions.md)
- [`docs/ui/page-development.md`](docs/ui/page-development.md) checklist
- [`docs/ui/shell/navigation-motion.md`](docs/ui/shell/navigation-motion.md) / shell Home cross-links (Home sequence already correct—cite as conforming instance of platform lifecycle, not the definition owner)
- [`decisions/ADR-032-stability-first-loading.md`](decisions/ADR-032-stability-first-loading.md): amend Consequences — motion **arm** under withhold; freeze must not wait for motion **duration**; remove “TryReveal after Hide”; record **page owns stable-enough / platform owns reveal behavior**
- New or amending ADR note (ADR-032 amendment preferred) recording platform reveal infrastructure lock (not PV-specific)
- Delta [`docs/plans/in-progress/platform-loading-philosophy-assessment.md`](docs/plans/in-progress/platform-loading-philosophy-assessment.md) § B3 as **superseded** for sequencing (do not leave contradictory active guidance)

Permanent docs remain current-reality: ship STANDARDS updates in the same change set as Shared-UI behavior.

## Application impact assessment

| Consumer | Impact |
| --- | --- |
| **SHARED-UI** | Owns platform reveal infrastructure + profile adapters + Gallery + tests |
| **STANDARDS** | Single platform sequencing model + ownership split; ADR-032 amendment |
| **INV** [`ProcessView.razor`](C:/Users/david/Projects/breezeon-corp-fin-inv/src/BreezeOn.CorpFinInv/Components/Pages/ProcessView.razor) | Page keeps stable-enough (`Load`/`_loaded`/paint under freeze); remove post-Hide reveal sequencing; pass `BoRevealRequest` so **platform** arms before Hide |
| **QCR** [`ProcessView.razor`](C:/Users/david/Projects/breezeon-busops-const-qcr/src/BreezeOn.BusOpsConstQcr/Components/Pages/ProcessView.razor) | Same as INV |
| **INV/QCR NewRequest** | Keep `NavigateToProcessViewAfterWorkflowSuccess` / `Arm`; no post-destination sequencing |
| **EAC Home** | No product change expected; hub remains stable-enough owner for fit; platform shared helper executes HomeEntrance |
| **INV Home / other BoNavHub hosts** | Same as EAC |
| **Future apps/pages** | Consume platform freeze+`BoRevealRequest` / approved profiles; define only their own stable-enough; **no** page-local reveal engines |

## Migration strategy

1. Ship Shared-UI platform reveal APIs + Home refactor + tests (Home behavior-compatible; WorkflowSuccess as profile adapter arm-before-Hide).
2. Migrate INV + QCR Process View in the same org rollout window (both still on hide-before-reveal today).
3. Obsolete old `TryRevealAsync` post-Hide call pattern; remove after both apps compile clean.
4. Update STANDARDS/ADR in the same merge train as Shared-UI behavior (no doc/code split that re-teaches the bad sequence).
5. Gallery golden harness validates arm-before-Hide visually/sequentially.

Product migration shape (illustrative) — page = stability; platform = reveal:

```csharp
await PageFreeze.CompleteHandoffOrRunAsync(
    message: null,
    stabilizeAsync: async () =>
    {
        // PAGE ownership: declare stable-enough for this surface
        await LoadAsync();
        await InvokeAsync(StateHasChanged);
        // any required paint waits stay UNDER freeze, still page stability work
    },
    reveal: BoRevealRequest.ForWorkflowSuccess(_processGuid)); // PLATFORM arms before Hide
// no product TryRevealAsync / reveal sequencing after this
```

## Enforcement strategy

| Mechanism | Purpose |
| --- | --- |
| **API surface** | Platform freeze+reveal overload owns sequencing; no supported post-Hide reveal entry point; no public “build your own arrival engine” path for ordinary pages |
| **Obsolete / removed API** | `TryRevealAsync` post-Hide contract gone after migration |
| **Ownership docs on API** | `stabilizeAsync` documented as page stable-enough only; platform must not add stability heuristics |
| **Unit/asset tests** | Assert phase `running` before freeze depth drops; Home arm-before-Hide preserved |
| **STANDARDS lock** | motion/overlays: one lifecycle; page vs platform ownership; forbid page-local reveal engines and alternate sequencing |
| **page-development.md + UX Compliance Review** | Checklist: page defines stable-enough; reveal uses platform `BoRevealRequest` / profile; no custom Hide→arm; no per-page reveal service |
| **Gallery harness** | Regression for platform reveal + profile examples (HomeEntrance, WorkflowSuccess) |
| **Planning peer gate** | UI plans that invent page-local reveal order/engines fail UX Standards Compliance |
| **Active plan hygiene** | Supersede contradictory B3 text in loading-philosophy plan |

## Rollout phases

1. **STANDARDS + ADR amend draft** aligned to locked lifecycle (land with code, not ahead as fake current-reality).
2. **SHARED-UI**: profiles/request types; freeze overload; arrival arm-while-withheld; extract shared release helper; `BoNavHub` adoption; tests; Gallery.
3. **Product migration**: INV Process View, QCR Process View; remove post-Hide waits/reveal.
4. **Cleanup**: remove obsolete APIs; public-component-api; AI summary cross-links; supersede loading-philosophy B3.
5. **Validation**: dual-host CreateProcess→Process View (no blank post-Hide gap); Home remount entrance unchanged; ordinary Process View `None` still stable.

## Risks

| Risk | Mitigation |
| --- | --- |
| Misread ADR-032 “motion decorative” as forbidding arm-under-freeze | Amend ADR: decorative = no duration gate; arm-before-Hide required |
| Freeze held too long if arm waits on motion duration | Frame waits only (rAF), never full animation duration |
| Product still calls old TryReveal after Hide during migration | Obsolete API + dual-app same-train migration + tests |
| Pending CSS visible if Hide races ahead of `running` paint | Arm + flush + frames inside freeze service before Hide |
| Contradictory in-progress loading-philosophy plan | Explicit supersession delta on B3 |
| Over-coupling to Home or Process View | Platform reveal infra is the SSOT; HomeEntrance / WorkflowSuccess are profile adapters/consumers only |
| Platform tries to detect “stable enough” for pages | Forbidden by contract: only `stabilizeAsync` completion signals readiness |
| Future app copies WorkflowSuccess arrival into a page-local reveal engine | STANDARDS + API + planning gate forbid; new motion requires platform-approved profile |

## UX Standards Compliance (plan gate)

- Shared UI: platform reveal infra (`IBoPageFreezeService` reveal overload, `BoRevealProfile`/`BoRevealRequest`, shared release helper); WorkflowSuccess/HomeEntrance as profile consumers/adapters only
- Gallery: Page Freeze + profile harnesses reviewed against STANDARDS after change
- Applicable SSOTs: `motion.md` (platform reveal lifecycle), `overlays.md`, `process-view.md`, `navigation-motion.md`, `shell.md` (Home as conforming consumer), `ux-conventions.md`, `page-development.md`
- Page Freeze: page-defined stable-enough withhold; platform arm while withheld; Hide then first visible animating; settle decorative
- Ownership: pages = stability; platform = sequencing / freeze-reveal coordination / motion / profiles
- Deviations: none approved for sequencing or page-local reveal engines

## Definition of Done

- Platform reveal infrastructure (not PV-specific) locked in STANDARDS + Shared-UI
- Ownership split documented and enforced: page stable-enough; platform reveal behavior
- No hide-before-reveal consumer path remains in INV/QCR
- Home still arm-before-Hide via shared platform helper
- Profiles vary intensity only; no page-local reveal engines
- Enforcement artifacts updated; contradictory B3 guidance superseded
- Knowledge transferred into permanent docs; this plan deletable after transfer unless retention justified
