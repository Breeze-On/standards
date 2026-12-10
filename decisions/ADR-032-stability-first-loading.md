<!-- Classification: DEC; Scope: platform; Domain: Engineering; Capability: AdrProcess -->
# ADR-032: Stability-First Loading

Status: Accepted

## Context

Process View forensics and platform review showed perceived latency dominated by loading orchestration (presentation floors, freeze-held motion arming, complete-before-reveal practice), not by query cost alone. Premium UX requires a consistent personality whether work takes ~100ms or multi-seconds — without theme flash, layout jumps, or appear→disappear→reappear.

Earlier interpretations (immediacy-first / skeleton-first) conflicted with product intent. The approved philosophy is **Stability-First Loading**.

## Decision

### Philosophy

Canonical sequence:

1. Prepare until **stable enough** for reveal  
2. Reveal stable composition  
3. Enhance when non-disruptive  
4. Optional motion after stability  

**Stable enough** (not fully complete): theme/shell/major layout correct; no appear→disappear→reappear; no visible instability. Secondary/non-disruptive work must not keep the page hidden.

**Honest waiting:** Page Freeze for meaningful work and stable-enough withhold — not artificial presentation pads after work is complete.

**Motion is decorative:** must not own, delay, or gate readiness/reveal.

### Page Freeze responsibilities

| In scope | Out of scope |
| --- | --- |
| Meaningful-work lock / interaction denial | Process Persist presentation floors (e.g. former ≥1500ms success policy) |
| Stable-enough / geometry withhold | Holding freeze for decorative motion duration |
| Persist→navigate continuity (`RunHandoffAsync` → destination `CompleteHandoffOrRunAsync`) | Complete-before-reveal for every secondary enrichment |

### Capability vs policy

Shared-UI may retain generic `RunAsync(..., minimumDuration, ...)` as an optional framework **capability**. STANDARDS and products must **not** mandate Process Persist presentation floors that misuse that capability.

### Preserved strengths

No theme flash; fit-before-reveal geometry; no interactive intermediate on persist→navigate; single reveal ownership.

### Not decided here

Skeleton-first platform primitives (rejected). INV hydrate waterfall optimization (Future Validation).

## Consequences

- STANDARDS overlays / page-states / process-persistence / process-view / motion / shell / UX checklists adopt Stability-First as current AA.
- Shared-UI retires `BoPageFreezeMinimums.ProcessPersist`; keeps `minimumDuration` overloads.
- Product Save/Submit handoffs await persist only; workflow-success `TryRevealAsync` runs after freeze Hide.
- Home geometry settle is the freeze gate; entrance settle remains decorative after reveal.

## Links

- [overlays.md § Stability-First Loading](../docs/ui/shell/overlays.md#stability-first-loading)
- [page-states.md](../docs/ui/patterns/page-states.md)
- [process-persistence.md](../docs/ui/patterns/process-persistence.md)
- [motion.md](../docs/ui/foundations/motion.md)
