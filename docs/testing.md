<!-- Classification: AN; Scope: platform; Domain: Engineering; Capability: DocStandards -->
# Testing

Owner: Documentation

**Status:** Partially defined — EAC framework sync slice **and** mandatory validation progression / navigability (ADR-029). Broader org-wide testing standards remain otherwise not yet formalized.

## EAC framework deploy validation (current)

For EAC framework SQL / allowlist synchronization ([database.md](database.md) § EAC Framework Synchronization):

| Layer | Role |
| --- | --- |
| **Local consolidator fail-fast** | **Primary** — `dev-reset`, `export-current-model`, and consolidation generation fail when a `sql/current_model` source is not allowlisted or an allowlist entry is missing. |
| **Post-reset required-object smoke** | Defense in depth — `OBJECT_ID` checks from `sql/framework-required-objects.json` before seed. |
| **EAC CI (`framework-sync` workflow)** | **Secondary safety net** — allowlist ↔ folder parity, committed `current_model.sql` source coverage, manifest coverage (`scripts/validate-framework-sync.ps1`). |

CI does not replace local fail-fast. Consumer bootstrap must not be the first detector of missing framework objects.

## Mandatory validation progression (current)

Authority: [ADR-029](../decisions/ADR-029-validation-participation-and-navigate-to-first-failure.md) · [forms.md](ui/controls/forms.md) · [application-bootstrap-checklist.md](application-bootstrap-checklist.md) § Validation UX Audit.

Every product application with initiation / progression Submit **must** ship at least:

| Layer | Required coverage |
| --- | --- |
| Domain unit | Complete mandatory fixture → initiation/submit validator **passes** |
| Domain unit | Incomplete required field → fails with expected navigable `FieldKey` (or documented `ValidationAnchorKey`) |
| Domain unit | Business-excluded / N/A keys **absent** from failures |
| Domain unit | Every blocking error in negative fixtures has `FieldKey` or `ValidationAnchorKey` |
| Shared UI unit | `BoFieldChromeRules`: universal required message preferred; ReadOnly suppresses DisplayError / invalid chrome; host ErrorText participation excludes ReadOnly |
| Host / Shared UI | Failed Submit triggers navigate-to-first (Shared UI owns reusable navigator tests; apps prove wiring on Process/initiation forms) |
| Host | Empty-required domain keys are gated so they are **not** bound as field-label-specific `ErrorText` |

Shared UI: `BoValidationContext.GetFirstFailure`, presentation reveal, Gallery Submit auto-nav (including anchor-based cross-field demo), smooth scroll navigate helpers.

**Out of current org bar:** full Playwright matrix per app; CI analyzer proving every Submit path invokes `IBoValidationNavigator` (Future Validation until a low-false-positive detector exists — see ADR-029).

## Scope of future standards

When conventions are established more broadly, this document may also cover:

- Unit testing
- Integration testing
- Smoke testing
- Naming conventions
- Coverage expectations
- Automated Submit→navigator architectural tests

## Current practice (other areas)

Until organization-wide standards exist for those areas, repositories may implement testing approaches independently. Local test scripts and CI checks in a given repo are that repo’s practice, not org standards, unless documented here.

## For contributors

When testing conventions become agreed and implemented across the organization, update this document to describe **current reality only**. Do not invent testing requirements ahead of adoption.
