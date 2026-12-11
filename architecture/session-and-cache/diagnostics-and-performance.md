<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: SessionCache -->
# Diagnostics and performance

Owner: Architecture

Related: [README.md](README.md) · [ADR-033](../../decisions/ADR-033-session-and-cache-architecture.md) · [application-startup-flow.md](application-startup-flow.md) · [observability.md](../../docs/observability.md)

## Performance targets

Performance targets must be **measurable and observable**.

Major startup milestones MUST be instrumented **before** performance targets are established.

Metrics to measure (align with startup phases):

- Authentication Complete
- Application Initialization Complete
- Page Initialization Complete
- Page Stabilization Complete
- Page Reveal
- Interactive State

Performance optimization requires measurable evidence rather than perceived slowness. Do not publish numeric SLOs in STANDARDS until instrumentation exists and evidence is available.

## Monitoring and diagnostics

Major lifecycle events MUST be observable.

Applications, Shared-UI, and the platform MUST expose sufficient diagnostics to reconstruct runtime execution order.

Purpose: evidence-based troubleshooting and performance analysis. Runtime behavior should be explainable through diagnostics rather than inferred from symptoms.

## Relationship to org observability

Organization-wide logging, telemetry, Application Insights, dashboards, and alerting remain **Deferred** — [observability.md](../../docs/observability.md).

This document requires **lifecycle / startup diagnostics** for Session & Cache Architecture only. Shared-UI exposes `IBoStartupDiagnostics` / `BoStartupMilestone` (Authentication → Interactive). Products consume the platform sink; numeric SLOs remain forbidden until evidence exists. Organization-wide observability remains **Deferred** — [observability.md](../../docs/observability.md).
