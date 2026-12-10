<!-- Classification: DEC; Scope: platform; Domain: Engineering; Capability: AdrProcess -->
# ADR-032: Stability-First Loading

Status: Accepted

## Context

Process View forensics and platform review showed perceived latency dominated by loading orchestration (presentation floors, freeze-held motion arming, complete-before-reveal practice), not by query cost alone. Premium UX requires a consistent personality whether work takes ~100ms or multi-seconds — without theme flash, layout jumps, or appear→disappear→reappear.

Earlier interpretations (immediacy-first / skeleton-first) conflicted with product intent. The approved philosophy is **Stability-First Loading**.

## Decision

### Philosophy

Canonical sequence:

1. Prepare until **stable enough** for reveal (page-defined)  
2. Platform arms selected reveal profile **while withheld** (when motion applies)  
3. Reveal (Freeze Hide) — first visible frame is meaningful content already animating or final  
4. Enhance when non-disruptive; settle decorative  

**Stable enough** (not fully complete): theme/shell/major layout correct; no appear→disappear→reappear; no visible instability. Secondary/non-disruptive work must not keep the page hidden. **The product page defines stable-enough**; the platform does not infer it.

**Honest waiting:** Page Freeze for meaningful work and stable-enough withhold — not artificial presentation pads after work is complete.

**Motion is decorative:** must not own readiness or hold freeze for motion **duration**. Motion **arm** (promote to `running` + frame commits) happens **before** Hide so users never observe pending/pre-motion after reveal. Platform owns sequencing/profiles; pages own stability only.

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
- Product Save/Submit handoffs await persist only; destination uses platform reveal (`CompleteHandoffOrRunAsync` + `BoRevealRequest`) — arm-before-Hide; no product post-Hide reveal sequencing.
- Home geometry settle is the page/host stable-enough gate; `HomeEntrance` consumes platform reveal release; entrance settle remains decorative after reveal.
- **Platform reveal infrastructure** is org-wide (not Process View–specific): one lifecycle; profiles vary intensity; page-local reveal engines forbidden.

## Links

- [overlays.md § Stability-First Loading](../docs/ui/shell/overlays.md#stability-first-loading)
- [page-states.md](../docs/ui/patterns/page-states.md)
- [process-persistence.md](../docs/ui/patterns/process-persistence.md)
- [motion.md](../docs/ui/foundations/motion.md)
