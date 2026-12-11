<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: SessionCache -->
# Application startup flow

Owner: Architecture

Related: [README.md](README.md) · [ADR-033](../../decisions/ADR-033-session-and-cache-architecture.md) · [ADR-032](../../decisions/ADR-032-stability-first-loading.md)

## Approved startup phases

| Phase | Name | Notes |
| --- | --- | --- |
| 1 | Platform Initialization | **Authentication** occurs here (consume IdP identity; establish auth cookie session) |
| 2 | Application Initialization | Application host / shell readiness |
| 3 | Navigation Resolution | Route and URL-derived state (including AE when present) |
| 4 | Page Initialization | **Authorization** evaluated for page access (page business rules; Access Denied vs normal UI) |
| 5 | Page Stabilization | Stable-enough composition — [ADR-032](../../decisions/ADR-032-stability-first-loading.md) |
| 6 | Page Reveal | Reveal stable composition — ADR-032 / [overlays.md](../../docs/ui/shell/overlays.md) |
| 7 | Interactive State | User may interact; optional enhance / motion after stability |

Phases **1–4** are owned by this Session & Cache Architecture (placement and sequencing principles).

Phases **5–7** **map to** Stability-First Loading. Do **not** re-specify Freeze/reveal/motion rules here — follow ADR-032 and overlays.

## Authentication vs authorization placement

| Concern | Phase | Principle |
| --- | --- | --- |
| Authentication | Platform Initialization | Authentication grants access to BreezeOn (IdP-owned; BreezeOn consumes identity) |
| Authorization | Page Initialization | Authorization determines access to business capabilities via page business rules |

Login-time authorization warm and service-boundary re-checks remain allowed under [ADR-014](../../decisions/ADR-014-platform-authorization.md) / [authorization-standard.md](../authorization/authorization-standard.md). “Page Initialization” is where page-access evaluation is placed for startup sequencing — it does not forbid those peer patterns.

## Product host contract

Host wiring checklists remain in [page-development.md](../../docs/ui/page-development.md) § Product Host Contract. This document defines phase placement only.

## Instrumentation

Major startup milestones MUST be instrumented before performance targets are established — [diagnostics-and-performance.md](diagnostics-and-performance.md).
