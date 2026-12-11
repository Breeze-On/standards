<!-- Classification: DEC; Scope: platform; Domain: Engineering; Capability: AdrProcess -->
# ADR-032: Stability-First Loading

Status: Accepted

## Context

Process View forensics and platform review showed perceived latency dominated by loading orchestration (presentation floors, freeze-held motion arming, complete-before-reveal practice), not by query cost alone. Premium UX requires a consistent personality whether work takes ~100ms or multi-seconds — without theme flash, layout jumps, or appear→disappear→reappear.

Earlier interpretations (immediacy-first / skeleton-first) conflicted with product intent. The approved philosophy is **Stability-First Loading**.

Runtime comparison of EAC Home vs INV Home / Process View showed applications diverging on Freeze acquisition timing (including same-tick Show→Hide without a visible paint, and destination layout chrome before Freeze). Page lifecycle sequencing must not be product-owned.

## Decision

### Philosophy

Canonical sequence:

1. Prepare until **stable enough** for reveal  
2. Reveal stable composition  
3. Enhance when non-disruptive  
4. Optional motion after stability  

**Stable enough** (not fully complete): theme/shell/major layout correct; no appear→disappear→reappear; no visible instability. Secondary/non-disruptive work must not keep the page hidden. Products own **only** the binary definition of StableEnough (`MarkStableEnough`). Products must not inject frame waits, reveal callbacks, or motion sequencing hooks.

**Honest waiting:** Page Freeze for meaningful work and stable-enough withhold — not artificial presentation pads after work is complete.

**Motion is decorative:** must not own, delay, or gate readiness/reveal. Profiles change intensity only — never sequencing.

### Freeze visibility is a platform guarantee

Calling `Show()` is not sufficient. Freeze must be **visibly established** before destination-specific page content, destination layout chrome, or prior-route replacement may become user-visible.

### One platform page lifecycle

Shared-UI `IBoPageLifecycle` owns:

Freeze Show → visible paint → StableEnough → arm profile while withheld → Hide → settle.

Applications supply `BoRevealProfile` + stabilize (`MarkStableEnough` only). Applications do not Hide Freeze, trigger reveals/arrivals, or coordinate motion/reveal timing.

**Platform-wide mandate (Architecture Authority):** Every **authenticated page arrival** MUST use `IBoPageLifecycle` (or the approved equivalent entry point such as `CompleteHandoffOrRunAsync` when AE/handoff applies). The requirement is not limited to Home, Process View, or any named product page set — it binds all authenticated arrivals on all BreezeOn hosts.

**Sole authenticated exemption:** Application Error (`/application-error`) is exempt due to recursion-safe error-surface responsibilities. The exemption does **not** extend to Select Context or any other authenticated page.

Work-scope Freeze (`RunAsync` / `RunHandoffAsync`) remains for explicit ops (import, save, sync) — not a second page reveal engine and **not** a substitute for page-arrival lifecycle.

### Page Freeze responsibilities

| In scope | Out of scope |
| --- | --- |
| Meaningful-work lock / interaction denial | Process Persist presentation floors (e.g. former ≥1500ms success policy) |
| Stable-enough / geometry withhold (via lifecycle) | Holding freeze for decorative motion duration |
| Persist→navigate continuity (`RunHandoffAsync` → destination `IBoPageLifecycle.CompleteHandoffOrRunAsync`) | Complete-before-reveal for every secondary enrichment |
| Visible Freeze paint before uncovered destination UI | Product-owned Show/Hide/TryReveal sequencing |

### Capability vs policy

Shared-UI may retain generic `RunAsync(..., minimumDuration, ...)` as an optional framework **capability**. STANDARDS and products must **not** mandate Process Persist presentation floors that misuse that capability.

### Preserved strengths

No theme flash; fit-before-reveal geometry (HomeEntrance adapter); no interactive intermediate on persist→navigate; single reveal ownership (`IBoPageLifecycle`).

### Not decided here

Skeleton-first platform primitives (rejected). INV hydrate waterfall optimization (Future Validation).

## Consequences

- STANDARDS overlays / page-states / process-persistence / process-view / motion / shell / UX checklists adopt Stability-First + `IBoPageLifecycle` as current AA.
- Shared-UI retires `BoPageFreezeMinimums.ProcessPersist`; keeps `minimumDuration` overloads.
- Product pages use `IBoPageLifecycle` (not `CompleteHandoffOrRunAsync` / `TryRevealAsync` on freeze/arrival services).
- App-facing `Show` / `Hide` / `TryRevealAsync` are obsolete; fault paths use `ClearAll()`.
- Permanent Shared-UI regression tests cover same-tick Show→Hide without visible Freeze paint.

## Links

- [overlays.md § Stability-First Loading](../docs/ui/shell/overlays.md#stability-first-loading)
- [page-states.md](../docs/ui/patterns/page-states.md)
- [process-persistence.md](../docs/ui/patterns/process-persistence.md)
- [motion.md](../docs/ui/foundations/motion.md)
- [ADR-033](ADR-033-session-and-cache-architecture.md) · [application-startup-flow.md](../architecture/session-and-cache/application-startup-flow.md) — startup phases **5–7** (Page Stabilization → Reveal → Interactive) map here; phases 1–4 live under Session & Cache Architecture
