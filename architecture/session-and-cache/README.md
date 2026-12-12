<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: SessionCache -->
# Session and Cache Architecture

Owner: Architecture

**State ownership first.** This tree is the unifying platform SSOT for runtime **state ownership**, approved scopes, lifecycle, startup placement, browser runtime rules, and cache governance. Cache behavior is a **subset** of state governance — not a parallel architecture.

Decision: [ADR-033](../../decisions/ADR-033-session-and-cache-architecture.md).

## Documents

| Doc | Covers |
| --- | --- |
| [runtime-scopes-and-lifecycle.md](runtime-scopes-and-lifecycle.md) | Runtime Session definition; approved scopes; common lifecycle; ownership challenge |
| [application-startup-flow.md](application-startup-flow.md) | Startup phases 1–7; auth/authz placement; ADR-032 mapping for 5–7 |
| [state-categories.md](state-categories.md) | Authentication, Authorization, AE, Preferences, Topic 9 product EAC rule, Working Data |
| [browser-runtime-behavior.md](browser-runtime-behavior.md) | URL survival, multi-tab, F5, logout vs preferences |
| [cache-governance.md](cache-governance.md) | Ownership, storage locations, expiration, invalidation, cross-boundary; Architecture Validation Outcomes |
| [diagnostics-and-performance.md](diagnostics-and-performance.md) | Startup milestones; lifecycle diagnostics |

## Term disambiguation

| Term | Meaning | Owning SSOT |
| --- | --- | --- |
| Auth / cookie session | `BreezeOn.Auth` ticket | [session-management-standard.md](../identity-and-authentication/session-management-standard.md) |
| Configuration Session | EAC Working Data State (Browser Tab; baselines + dirty working copies) | [configuration-session-cache.md](../app-configuration/configuration-session-cache.md) · [ADR-020](../../decisions/ADR-020-configuration-session-cache.md) |
| Runtime Session | Actor interaction state across approved scopes | This tree |
| Application Context (AE) | Metadata GUID for EAC-scoped data — **not** a Session Scope, architecture layer, or security boundary | [app-context/](../app-context/README.md) |

## Peer map (mechanics remain elsewhere)

| Concern | Peer SSOT |
| --- | --- |
| OIDC / cookie auth | [identity-and-authentication/](../identity-and-authentication/README.md) |
| Authorization | [authorization/](../authorization/README.md) |
| Application Context bootstrap | [app-context/](../app-context/README.md) |
| EAC Configuration workspace | [app-configuration/configuration-session-cache.md](../app-configuration/configuration-session-cache.md) |
| Query-driven retrieval | [ADR-008](../../decisions/ADR-008-query-driven-data-retrieval.md) · [query-driven-retrieval.md](../../docs/ui/controls/query-driven-retrieval.md) |
| Dirty / working copy UX | [dirty-state.md](../../docs/ui/patterns/dirty-state.md) |
| Page Stabilization → Reveal → Interactive | [ADR-032](../../decisions/ADR-032-stability-first-loading.md) · [overlays.md](../../docs/ui/shell/overlays.md) |
| Preference cookies | [i18n.md](../../docs/ui/foundations/i18n.md) · [tokens.md](../../docs/ui/foundations/tokens.md) · Cards ↔ Table [status-report.md](../../docs/ui/patterns/status-report.md) |

Do **not** duplicate those mechanics here.

## Post-documentation review sequence

1. **Session & Cache Architecture validation** — **Complete.** Dispositions: ADR-020 **RECLASSIFY** (Working Data State); ADR-012 / ADR-014 TTL caches **REMOVE** (Page Scope successors); ADR-022 AE Bootstrap TTL **REFACTOR**. See [cache-governance.md](cache-governance.md) § Architecture Validation Outcomes · [validation review](../../docs/plans/in-progress/session-and-cache-architecture-validation-review.md).
2. **Shared-UI** alignment review — **Complete (Phase 3 closed).** Findings: [shared-ui-session-and-cache-alignment-review.md](../../docs/plans/in-progress/shared-ui-session-and-cache-alignment-review.md). Authz ordering clarification recorded in [application-startup-flow.md](application-startup-flow.md). Shared-UI remediation (Page Scope Identity Gate + AuthZ, circuit AE bootstrap, startup milestones) is **implemented** — [implementation report](../../docs/plans/implemented/session-and-cache-consolidated-remediation-implementation-report.md).
3. **EAC** alignment review — **Complete (Phase 4 closed).** Findings: [eac-session-and-cache-alignment-review.md](../../docs/plans/in-progress/eac-session-and-cache-alignment-review.md). Platform-wide authenticated page-arrival `IBoPageLifecycle` mandate recorded in [application-startup-flow.md](application-startup-flow.md).
4. **INV / QCR** consumer alignment review — **Complete (Phase 5 closed).** Findings: [inv-qcr-session-and-cache-alignment-review.md](../../docs/plans/in-progress/inv-qcr-session-and-cache-alignment-review.md). Select Context must use page-arrival lifecycle; Application Error is the sole authenticated lifecycle exemption.
5. **Consolidated remediation** — Roadmap: [session-and-cache-consolidated-remediation.md](../../docs/plans/in-progress/session-and-cache-consolidated-remediation.md). Implementation (WS-S1–WS-P3): **complete** — [implementation report](../../docs/plans/implemented/session-and-cache-consolidated-remediation-implementation-report.md).

Findings shape: [review-governance.md](../../docs/review-governance.md).
