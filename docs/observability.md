<!-- Classification: AN; Scope: platform; Domain: Engineering; Capability: DocStandards -->
# Observability

Owner: Documentation

**Status: Deferred.**

Breeze On does not currently maintain organization-wide observability standards. Topics below are reserved for a future operational maturity phase. Intent only — no architecture decisions and no implementation plans in this document.

## Deferred topics

| Topic | Intent |
| --- | --- |
| Logging | Establish org-wide logging conventions when maturity justifies it |
| Telemetry | Establish shared telemetry expectations later |
| Monitoring | Establish how hosted environments are watched later |
| Application Insights | Consider platform use of Application Insights later |
| Operational Dashboards | Consider operator-facing dashboards later |
| Health checks | Future consideration for hosted hosts — no detailed standard yet |
| Metrics / Alerting | May accompany monitoring when formalized |

## Current practice

Until organization-wide standards exist, repositories may implement logging and related practices independently. Do not treat one repo’s approach as an org standard unless it is written here.

**Example (repository practice, not org-wide):** breezeon-system-admin-eac Excel Import Analyze emits opt-in **Debug** stage timings under logger category `BreezeOn.Eac.DataEntities.Excel.Analyze` (`OperationId` + stage milliseconds). See EAC `README_AI.md` § Excel Import Analyze — performance diagnostics and [ADR-018](../decisions/ADR-018-data-entity-values-excel-portability.md).

## Related

- Hosted DEV baseline (Always On, DEV restart): [hosted-deployment.md](hosted-deployment.md)
- Session operational experience direction: [session-management-standard.md](../architecture/identity-and-authentication/session-management-standard.md)
- **Lifecycle / startup diagnostics (narrow, in force):** Session & Cache Architecture requires instrumentation of major startup milestones before performance targets — [diagnostics-and-performance.md](../architecture/session-and-cache/diagnostics-and-performance.md) · [ADR-033](../decisions/ADR-033-session-and-cache-architecture.md). That requirement does **not** promote this document out of Deferred for org-wide logging, telemetry, dashboards, or alerting.

## For contributors

When observability conventions become agreed and implemented across the organization, update this document to describe **current reality only**. Do not create requirements or implementation mandates ahead of adoption.
