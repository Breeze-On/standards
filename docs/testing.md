<!-- Classification: AN; Scope: platform; Domain: Engineering; Capability: DocStandards -->
# Testing

Owner: Documentation

**Status:** Partially defined — EAC framework sync slice, mandatory validation progression / navigability (ADR-029), **and** business exclusion lifecycle (ADR-030). Broader org-wide testing standards remain otherwise not yet formalized.

## EAC framework deploy validation (current)

For EAC framework SQL / allowlist synchronization ([database.md](database.md) § EAC Framework Synchronization):

| Layer | Role |
| --- | --- |
| **Local consolidator fail-fast** | **Primary** — `dev-reset`, `export-current-model`, and consolidation generation fail when a `sql/current_model` source is not allowlisted or an allowlist entry is missing. |
| **Post-reset required-object smoke** | Defense in depth — `OBJECT_ID` checks from `sql/framework-required-objects.json` before seed. |
| **EAC CI (`framework-sync` workflow)** | Drift gate (allowlist ↔ folder ↔ committed `current_model.sql`, no `current-state.sql`) + SQL triple-apply idempotency for EAC `current_model.sql` (ADR-031). |
| **Owner CI (`current-model` workflows)** | PE / INV / QCR: regenerate-diff drift gate + triple-apply idempotency against clean SQL. |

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
| Domain unit | Cross-field / aggregate Phase B **suppressed** while Phase A mandatory/structural domain failures exist |
| Domain unit | Aggregate / cross-field fails with navigable **`ValidationAnchorKey`** (preferred) when Phase A passes — not fake FieldKey ownership |
| Shared UI unit | `BoFieldChromeRules`: universal required message preferred; ReadOnly suppresses DisplayError / invalid chrome; host ErrorText participation excludes ReadOnly |
| Host / Shared UI | Failed Submit triggers navigate-to-first Phase 1 (Shared UI owns reusable navigator tests; apps prove wiring on Process/initiation forms) |
| Host | Empty-required domain keys are gated so they are **not** bound as field-label-specific `ErrorText` |
| Host | Multi-layer: domain chrome still applies on second Submit after a prior domain `ErrorText` attempt (no `fieldsOk` suppress); Phase B-only toast uses domain messages — [forms.md § Multi-layer validation](ui/controls/forms.md#multi-layer-validation--shared-ui--domain-locked) |
| Host | Validation Lifecycle: errors clear on resolve; business exclusion clears validation session state; reactivation starts with clean validation state — [forms.md](ui/controls/forms.md) § Platform standards · [application-bootstrap-checklist.md](application-bootstrap-checklist.md) § Validation Lifecycle Audit |

Shared UI: `BoValidationContext.GetFirstFailure`, presentation reveal, Gallery Submit auto-nav (including anchor-based cross-field demo), smooth scroll navigate helpers.

**Out of current org bar:** full Playwright matrix per app; CI analyzer proving every Submit path invokes `IBoValidationNavigator` (Future Validation until a low-false-positive detector exists — see ADR-029).

## Business exclusion lifecycle (current)

Authority: [ADR-030](../decisions/ADR-030-business-exclusion-state-lifecycle.md) · [forms.md](ui/controls/forms.md#business-exclusion-state-lifecycle-locked) · [application-bootstrap-checklist.md](application-bootstrap-checklist.md) § Business Exclusion Lifecycle Audit.

Every product application with conditional business exclusion / N/A applicability **must** ship at least:

| Layer | Required coverage |
| --- | --- |
| Domain unit | Values cleared from working/domain state when business-excluded |
| Domain / host | Validation session state cleared on exclude (chrome / ErrorText / anchors / badges / failed-group membership) |
| Domain unit | Excluded content does not participate in validation |
| Domain unit | Excluded content does not contribute domain state |
| Domain / persist unit | Excluded content absent from persistable Save payload |
| Domain unit | Reactivation creates fresh state via default initialization only (no prior user-entered restore) |
| Domain unit | Defaults restored only through standard initialization |
| Domain / persist unit | **Loaded record:** persisted value loaded → content becomes business-excluded → working model cleared immediately (no cache retain) |
| Domain / persist unit | **Loaded record:** Save removes excluded content from persistable payload (storage unchanged until Save) |
| Domain unit | **Loaded record:** reactivation does **not** restore previously loaded values |

Shared UI: `IsHidden` does not auto-clear binds — hosts execute platform lifecycle; Gallery demonstrates compliant host pattern.

**Out of current org bar:** automated CI detector for missing clear-on-exclude (Future Validation — see ADR-030).

## Scope of future standards

When conventions are established more broadly, this document may also cover:

- Unit testing
- Integration testing
- Smoke testing
- Naming conventions
- Coverage expectations
- Automated Submit→navigator architectural tests
- Automated clear-on-exclude architectural tests

## Current practice (other areas)

Until organization-wide standards exist for those areas, repositories may implement testing approaches independently. Local test scripts and CI checks in a given repo are that repo’s practice, not org standards, unless documented here.

## For contributors

When testing conventions become agreed and implemented across the organization, update this document to describe **current reality only**. Do not invent testing requirements ahead of adoption.
