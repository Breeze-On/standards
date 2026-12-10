<!-- Classification: P; Scope: platform; Domain: Engineering; Capability: ReviewGovernance -->
# Stability-First Loading — implementation plan

Owner: Architecture · UI · Shared-UI · product apps (INV, QCR)

Status: **implementing** — owner approved plan; Stability-First Loading landing in STANDARDS + Shared-UI + INV/QCR  
Authority: temporary plan — lasting knowledge promoted into AA / ADR-032 / Shared-UI docs  
Approved direction: owner approved Architecture Decision findings + Stability-First Loading philosophy

Related AA (to be updated in this work): [overlays.md](../../ui/shell/overlays.md) · [page-states.md](../../ui/patterns/page-states.md) · [process-persistence.md](../../ui/patterns/process-persistence.md) · [process-view.md](../../ui/patterns/process-view.md) · [motion.md](../../ui/foundations/motion.md) · [navigation-motion.md](../../ui/shell/navigation-motion.md) · [shell.md](../../ui/shell/shell.md) · [ux-conventions.md](../../ui/patterns/ux-conventions.md) · [page-development.md](../../ui/page-development.md) · [review-governance.md](../../review-governance.md)

**Do not begin Shared-UI / STANDARDS / product code changes until this implementation plan is explicitly approved.**

---

## Approved architectural direction

**STABILITY-FIRST LOADING** (not immediacy-first, not skeleton-first):

```text
Prepare until stable enough for reveal
  → Reveal stable composition
  → Enhance when non-disruptive
  → Optional motion after stability
```

### Binding principles

1. Users never see instability (no theme flash, layout jumps, appear→disappear→reappear, competing loaders).
2. Honest waiting only for meaningful work (persist, import/export, sync, critical handoffs) — never artificial presentation delays after stable-enough.
3. Motion is decorative, not structural — must not own, delay, or gate readiness/reveal.
4. Same product personality across ~100ms–5000ms+ (duration changes preparation time, not ceremony stack).
5. Reveal threshold = **stable enough**, not **fully complete**. Secondary/non-disruptive enhancement must not keep the page hidden.

### Preserve (non-negotiable)

- No theme flash
- No layout jumps / fit-before-reveal geometry correctness
- No interactive intermediate states on persist→navigate
- Persist→navigate freeze continuity (`RunHandoffAsync` → destination `CompleteHandoffOrRunAsync`)
- Single reveal ownership (Workflow Success → Home Hub → standard page arrival hierarchy)

### Remove / redesign (philosophy + policy targets only)

- Artificial waiting **after meaningful work is complete** (normative Process Persist ≥1500ms success floor / `BoPageFreezeMinimums.ProcessPersist` **product policy**)
- Motion-owned readiness (TryReveal / Home entrance arming under freeze before Hide)
- Post-stable presentation ceremonies that extend loading personality
- Loading patterns that create appear→disappear→reappear

### Capability vs policy (mandatory constraint)

| Layer | Examples | This plan |
| --- | --- | --- |
| **Shared-UI platform capabilities** | `RunAsync(..., TimeSpan minimumDuration, ...)`; generic freeze Show/Hide/handoff APIs | **Preserve** — do **not** remove generic `minimumDuration` overloads or other legitimate framework primitives solely because Process Persist used a presentation floor |
| **Product / STANDARDS policies** using those capabilities | Normative ≥1500ms Process Save/Submit success floor; INV/QCR `Delay(ProcessPersist)` inside handoff | **Retire / redesign** — artificial presentation delay after meaningful work violates Stability-First |

**Objective is NOT** “remove all minimumDuration capabilities from Shared-UI.”  
**Objective is ONLY** remove or redesign artificial presentation delays (and motion/post-stable ceremony coupling) that violate Stability-First.

### Wording that must not be misread

| Misread | Correct reading |
| --- | --- |
| “Remove minimumDuration from Shared-UI” | Keep the API; stop using it (and stop documenting it) as a Process Persist **presentation floor** |
| “Freeze duration = work duration only” as an API deletion | Product persist handoff awaits meaningful work only; the framework may still expose optional `minimumDuration` for other legitimate cases |
| “No floors” in UX Compliance | Means **no artificial presentation floors after stable-enough / after work complete** in loading philosophy — not “Shared-UI must not offer duration parameters” |
| Delete `BoPageFreezeMinimums` + delete `minimumDuration` overloads together | Retire the **ProcessPersist policy constant** (and AA/product usage); leave generic duration capability unless a separate justified cleanup proves it unused *and* unwanted |

---

## Owner disposition (recorded)

| Finding | Disposition |
| --- | --- |
| F1–F2, F4–F7, F9, F12–F13 | **Approved** — proceed via this implementation plan |
| F3, F11 (skeleton-first / FV-010 as defect) | **Rejected** — no skeleton-first work |
| F8 (north-star label) | **Done** in assessment artifact; continue in AA docs |
| F10 (INV hydrate waterfall) | **Future Validation** after platform lifecycle lands — out of critical path for this plan |

---

## Non-goals

- Immediacy-first or skeleton-first platform primitives
- Process View query optimization / INV sequential hydrate rewrite (F10)
- Inventing page-local competing overlays
- Changing persist→navigate continuity or AE cold-resolve handoff continuity intent
- Documenting future behavior as shipped before Shared-UI matches
- **Removing Shared-UI `RunAsync` `minimumDuration` overloads** (or other generic freeze duration primitives) as part of this philosophy work
- Broad freeze API surface area reduction unrelated to artificial presentation delay, motion-owned readiness, or post-stable ceremonies

---

## Work package A — STANDARDS (AA first)

Codify Stability-First as current normative policy in the same change set as Shared-UI behavior (or immediately after Shared-UI merges if split PRs — STANDARDS must not claim shipped APIs that do not exist yet). Prefer **one coordinated promotion**: Shared-UI + STANDARDS + consumer call-site updates.

### A1. New normative subsection (SSOT home)

Add **Stability-First Loading** as the loading philosophy SSOT section in [overlays.md](../../ui/shell/overlays.md) (or a short peer under `docs/ui/patterns/` linked from overlays + page-states). Must define:

- Canonical sequence Stable → Reveal → Enhance → Optional motion
- Stable-enough reveal threshold vs fully-complete (blockers vs non-blockers)
- Honest waiting rule + reciprocal “no presentation wait after stable-enough”
- Motion decorative-only rule
- Duration-invariant personality
- What Page Freeze is for (meaningful-work lock / interaction denial / stable-enough withhold) vs not for (artificial presentation waits after work/stable-enough, motion release gates, secondary holds)
- Capability vs policy: optional framework `minimumDuration` may exist; STANDARDS must not mandate Process Persist presentation floors

### A2. AA file edits (mandatory)

| File | Changes |
| --- | --- |
| [overlays.md](../../ui/shell/overlays.md) | Retire normative ≥1500ms / `Task.Delay(ProcessPersist)` **policy** pattern (not a ban on framework `minimumDuration`); redefine ready = stable-enough; Home MUST = geometry gate; reveal sequencing locked to arm-before-Hide ([platform-reveal-lifecycle.md](platform-reveal-lifecycle.md)); split freeze responsibilities in Principle |
| [process-persistence.md](../../ui/patterns/process-persistence.md) | Retire success **presentation** minimum; keep immediate `RunHandoffAsync`, navigate while frozen, destination completes handoff at stable-enough |
| [page-states.md](../../ui/patterns/page-states.md) | Loading rows: stable-enough not “init completes”; Process Save/Submit row drop ≥1500ms **policy**; reframe FV-010 (freeze not sole metaphor for all loading UX; no skeleton-first mandate) |
| [process-view.md](../../ui/patterns/process-view.md) | Hydrate under handoff to stable-enough; platform `BoRevealRequest.ForWorkflowSuccess` arm-before-Hide (B3 superseded); allow non-disruptive enhance after reveal |
| [motion.md](../../ui/foundations/motion.md) | Workflow Success + Home entrance: motion after stable reveal; update sequence diagrams/tables |
| [shell.md](../../ui/shell/shell.md) | Home layout-readiness: fit-before-reveal under withhold; entrance armed while withheld (platform reveal) |
| [navigation-motion.md](../../ui/shell/navigation-motion.md) | Reveal hierarchy stays; motion does not own loading |
| [ux-conventions.md](../../ui/patterns/ux-conventions.md) | Page Freeze summary + UX Compliance Review field: stable-enough / honest wait; remove 1500ms |
| [page-development.md](../../ui/page-development.md) | Checklists: drop ≥1500ms; Home fit vs entrance; platform `BoRevealRequest` arm-before-Hide |
| [ux-pr-review-checklist.md](../../ui/ux-pr-review-checklist.md) / [example-governance.md](../../ui/example-governance.md) | Compliance language → stability-first criteria |
| [overview.md](../../ui/overview.md) | Index/blurb if it states freeze-only / min duration |

### A3. ADR

Add **ADR-0xx Stability-First Loading** under `decisions/` recording: approved philosophy, reveal threshold, freeze responsibility split, retirement of Process Persist **presentation-floor policy**, motion post-reveal, preserved handoff/fit strengths, and explicit note that Shared-UI may retain generic `minimumDuration` capability. Link from overlays + page-states.

### A4. Catalog

Run `scripts/docs/Generate-AiCatalog.ps1` after markdown adds/moves.

---

## Work package B — Shared-UI (framework)

### B1. Retire Process Persist presentation-floor **policy** — preserve duration **capability**

| Item | Action |
| --- | --- |
| `BoPageFreezeMinimums.cs` / `ProcessPersist` | Retire the **named Process Persist presentation-floor constant** and its STANDARDS/product coupling (delete or stop exporting as loading policy SSOT) |
| `IBoPageFreezeService` / `BoPageFreezeService` `minimumDuration` overloads | **Preserve** as a generic Shared-UI platform capability for any remaining legitimate framework use cases |
| XML / `public-component-api.md` | Remove guidance that Save/Submit **must** use a 1500ms floor; do **not** delete `minimumDuration` API docs — clarify it is optional capability, not a Stability-First presentation requirement |
| Product misuse | Callers must not pad persist handoff with artificial delay after work complete (see package C) |

### B2. Home / NavHub — split geometry gate from motion

| Item | Action |
| --- | --- |
| `BoNavHub.razor` | Hold freeze/withhold until **fit geometry stable** (`settleBeforeReveal` geometry portion); **Hide**; then arm/run entrance |
| `bo-nav-hub-fit.js` | Split fit settle from `armEntrance()` so entrance is not a pre-Hide readiness step |
| `breezeon-ui.css` | Keep `data-bo-nav-fit="pending"` FOUC protection; entrance runs post-reveal without geometry flash |
| Tests | Update `BoHomeEntranceAssetsTests` (+ any hub sequencing tests) |

**Keep:** sync first fit, `data-bo-nav-cols` / density / insets, no intermediate one-column flash.

### B3. Workflow Success arrival — motion after Hide

> **SUPERSEDED (reveal sequencing):** Hide-then-`TryRevealAsync` is **rejected**. Authoritative lifecycle is arm-while-withheld → Hide — [platform-reveal-lifecycle.md](platform-reveal-lifecycle.md) · [motion.md § Platform reveal lifecycle](../../ui/foundations/motion.md#platform-reveal-lifecycle-locked). Stability-First still applies: freeze gates page stable-enough, not motion **duration**.

| Item | Action |
| --- | --- |
| ~~`TryRevealAsync` after Hide~~ | **Superseded** — `ArmWhileWithheldAsync` via `CompleteHandoffOrRunAsync(..., BoRevealRequest)` **before** Hide |
| `BoProcessViewArrival.razor` | Marker only; platform freeze owns arm |
| CSS / `bo-workflow-success-arrival.js` | Pending under freeze only; never user-visible after Hide |
| Tests | `BoPageFreezeRevealTests` + arrival adapter tests |

**Keep:** Arm intent before navigate; single reveal owner; suppress competing body/header enters while WorkflowSuccess profile owns motion; page owns stable-enough.

### B4. Handoff APIs (behavior preserve, semantics clarify)

| Item | Action |
| --- | --- |
| `RunHandoffAsync` / `CompleteHandoffOrRunAsync` | **Keep** continuity semantics |
| Destination contract | Complete handoff when **stable enough** to reveal — not when decorative motion armed; not when every secondary enrichment finished |
| `BoApplicationContextGate` | Keep cold AE blank+handoff; destination completes at stable-enough; no artificial presentation pads |

### B5. Shared-UI docs

Update `docs/public-component-api.md`, `docs/security-model.md` (Gate handoff wording) to match.

---

## Work package C — Product consumers (policy + motion sequencing)

Retiring `BoPageFreezeMinimums.ProcessPersist` requires product callers to drop that constant. This is a **policy/call-site** change — not removal of `RunAsync` `minimumDuration`.

| App | File | Action |
| --- | --- | --- |
| INV | `NewRequest.razor` | Remove `Task.WhenAll(persist, Delay(ProcessPersist))` (and equivalent presentation pads) — await persist only; keep `RunHandoffAsync` + navigate while frozen |
| INV | `ProcessView.razor` | End `CompleteHandoffOrRunAsync` at stable-enough hydrate + paint; pass `BoRevealRequest.ForWorkflowSuccess` so platform arms **before** Hide ([platform-reveal-lifecycle.md](platform-reveal-lifecycle.md); B3 superseded); avoid full-waterfall-as-threshold if a clear stable-enough surface already exists without layout thrash (do **not** force skeleton; do **not** expand F10 parallelization unless needed for stable-enough) |
| INV | `README_AI.md` | Drop ≥1500ms **policy** documentation |
| QCR | `NewRequest.razor` | Same ProcessPersist Delay removal as INV |
| QCR | Process View / README if mirrored | Align sequencing + docs |

Other apps: repo-wide search for `BoPageFreezeMinimums` / `ProcessPersist` and for `TryRevealAsync` **inside** `CompleteHandoffOrRunAsync` before merge. Do **not** treat every `minimumDuration` call as in-scope — only artificial waiting after meaningful work / motion-owned readiness / post-stable ceremonies.

---

## Work package D — Validation

1. Shared-UI unit/asset tests green after B2/B3.
2. Manual / local Dual-Host: INV Submit → Process View — no 1500ms pad; no interactive flash; no theme/layout jump; motion (if any) after content visible and stable.
3. INV cold Process View reopen — freeze/withhold ends at stable-enough; no post-stable ceremony stack.
4. Home first load — geometry correct on first visible frame; entrance does not delay that frame.
5. Soft validation fail on New Request — Hide immediately (unchanged); no floor.
6. AE cold resolve handoff — continuity preserved; no empty interactive body.
7. Reduced motion — entrances respect `prefers-reduced-motion` (existing tokens).

---

## Sequencing

```text
1. Approve this implementation plan (stop point — no code before this)
2. Shared-UI B1 (policy constant + docs) + B2–B4 (motion/geometry) + tests
3. INV + QCR caller updates (C) when ProcessPersist constant / sequencing contracts change
4. STANDARDS A1–A3 + catalog (same change set as shipped behavior)
5. Validation D
6. Knowledge transfer; prefer delete plan after AA+ADR+Shared-UI docs absorb lasting knowledge
```

---

## UX Standards Compliance Review

| Field | Plan |
| --- | --- |
| Shared UI reused | `IBoPageFreezeService`, `BoNavHub`, `IBoWorkflowSuccessArrivalService`, `BoProcessViewArrival`, `BoApplicationContextGate`, `BoAppBody` arrival |
| Gallery | Page Freeze + Process View arrival demos — verify against updated STANDARDS after change; STANDARDS win on conflict |
| Applicable UX SSOT | overlays, page-states, process-persistence, process-view, motion, navigation-motion, shell Home, ux-conventions, page-development |
| Page Freeze | Meaningful-work lock + stable-enough withhold; no artificial presentation floors after work/stable-enough; no motion-owned release; generic `minimumDuration` capability may remain |
| Placeholders | No new skeleton-first platform; no page-local competing overlays |
| Navigation-state | Preserve single reveal owner; workflow/home suppress rules updated for post-reveal motion |
| Truncation / disabled | Unchanged |
| Intentional deviations | None — this plan removes prior Process Persist presentation-floor / motion-gate **policies** from stability-first |
| Selected Shared UI surface (grids) | N/A — not a multi-row edit surface change |

---

## UI Business Definition Review

N/A — no business panel hierarchy, labels, displayRules, or validation message changes.

---

## Definition of Done

- [x] This plan approved by owner
- [x] Process Persist presentation-floor **policy** retired (STANDARDS + `BoPageFreezeMinimums.ProcessPersist` + INV/QCR Delay pads); Shared-UI `minimumDuration` **capability** preserved
- [x] Home: geometry settle under freeze; entrance armed while withheld; settle decorative after reveal (no post-reveal scale snap)
- [x] Workflow Success: ~~`TryRevealAsync` after Hide~~ → **superseded** by platform reveal arm-before-Hide ([platform-reveal-lifecycle.md](platform-reveal-lifecycle.md))
- [x] Handoff continuity + fit-before-reveal + single reveal owner preserved
- [x] STANDARDS AA + ADR-032 describe Stability-First as current reality matching code (including capability vs policy)
- [x] Shared-UI related unit tests passed; INV/QCR build succeeded
- [x] AI catalog regenerated
- [ ] Plan closed per planning-agent lifecycle (prefer delete after knowledge transfer / owner closeout)

---

## Assessment baseline (approved; historical within this plan)

Prior review verdict: platform partially aligned (withhold/fit/handoff strengths) and misaligned on honest waiting, motion ownership, and complete-before-reveal practice. Forensic `ccbba8`: cold hydrate ~93ms; success path often floor-dominated — orchestration, not query, dominated perceived latency.

Finding register and ownership tables from the approved assessment remain authoritative for *why*; this document is authoritative for *what to implement*.
