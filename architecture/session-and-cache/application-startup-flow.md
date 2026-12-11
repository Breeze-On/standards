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

**Authenticated page arrival (platform-wide):** Every authenticated page arrival MUST participate in the ADR-032 lifecycle via Shared-UI `IBoPageLifecycle` (or the approved equivalent entry point such as `CompleteHandoffOrRunAsync` when AE/handoff applies). Op-scoped `IBoPageFreezeService.RunAsync` does **not** replace page-arrival lifecycle. This requirement is **not** limited to specific product pages — it binds all BreezeOn authenticated hosts (EAC, INV, QCR, future apps).

**Sole authenticated exemption:** `/application-error` (Application Error) is exempt from the page-arrival lifecycle requirement because of its recursion-safe error-surface responsibilities. This exemption does **not** apply to Select Context, stubs, catalog pages, or any other authenticated page.

## Authentication vs authorization placement

| Concern | Phase | Principle |
| --- | --- | --- |
| Authentication | Platform Initialization | Authentication grants access to BreezeOn (IdP-owned; BreezeOn consumes identity) |
| Platform Code / route authorization | Router-time navigation (with Page Initialization peer family) | Page-catalog / Security group **Code** checks via `BoAuthorizeRouteView` / `IBoAuthorizationService` run at **router navigation** — **intentional**. Do **not** move platform Code authorization after Application Context (AE) resolution. |
| Application Context (AE) resolution | Navigation Resolution | URL-derived AE metadata when present; establish valid AE for AE-enabled apps |
| AE-dependent AttributeCode authorization | Page Initialization (post-AE) | Product AttributeCode / capability policy runs **after** AE is resolved |

Login-time authorization warm and service-boundary re-checks remain allowed under [ADR-014](../../decisions/ADR-014-platform-authorization.md) / [authorization-standard.md](../authorization/authorization-standard.md).

**Architecture Authority clarification (Phase 3 Shared-UI alignment):** Current ordering — router-time platform Code authz → AE Navigation Resolution → post-AE AttributeCode Page Initialization — is **intentional architecture**, not a defect. AE-enabled apps layer AttributeCode authorization after AE; non-AE hosts (e.g. EAC) use router-time Code authz and page business rules only.

## Product host contract

Host wiring checklists remain in [page-development.md](../../docs/ui/page-development.md) § Product Host Contract. This document defines phase placement only.

## Instrumentation

Major startup milestones MUST be instrumented before performance targets are established — [diagnostics-and-performance.md](diagnostics-and-performance.md).
