<!-- Classification: DEC; Scope: platform; Domain: Engineering; Capability: AdrProcess -->
# ADR-029: Validation participation, navigable blockers, and navigate-to-first-failure

Status: Accepted

## Context

Product forms (starting with QCR New Request) can block Submit with mandatory and cross-field validation while giving users only a generic Alert toast. Users cannot tell which field or region is blocking progression.

STANDARDS already lock deferred required chrome, tab/panel fail badges, keep-alive `Validate(null)`, and ADR-021 Validation Summary click-to-navigate for multi-row editors. Gaps remain:

- No explicit vocabulary for **business-excluded** vs **UI-presentation-hidden** validation participation (field `IsHidden` skips required; keep-alive inactive panels still validate — but hosts misuse either path).
- No hard rule that every **blocking** error must resolve to a navigable destination.
- No platform form Submit **auto** navigate-to-first-failure (expand/select/focus).
- No Validation UX Audit or mandatory progression test gate for new apps.

## Decision

### Validation participation (business vs UI hidden)

Do not invent a second field hide flag.

| Situation | Mechanism | Validation |
| --- | --- | --- |
| Business N/A / out of active context | Field `IsHidden` **or** conditional unmount + prune domain state | **Must not** participate |
| UI presentation only (inactive tab/panel, collapsed disclosure with DOM retention, virtualized keep-alive) | Container presentation — **never** field `IsHidden` | **Must** still participate on `Validate(null)` / group validate |

`@if (SelectedItem == …)` remains forbidden for validated workspace regions ([panels.md](../docs/ui/layout/panels.md)).

BD: `validationRules.required: true` with business `displayRules.visible: false` means non-participating while hidden — not “required but invisible.”

### Navigable blocking validation

Every blocking validation error **must** be associated with:

- a **`FieldKey`**, or
- a **`ValidationAnchorKey`** (section/grid/composite region).

Blocking errors that cannot be navigated to are **prohibited**. Generic messages such as “Configuration invalid” are unacceptable unless they resolve to a navigable `FieldKey` or `ValidationAnchorKey`.

SHARED-UI provides anchor registration (`data-bo-validation-anchor-key`) parallel to `data-bo-field-key`. Host domain validators must emit navigable keys; toast alone is not a navigable destination.

### Form navigate-to-first-failure

After a failed page/process Submit validation attempt, applications call SHARED-UI `IBoValidationNavigator` to:

1. Take the first navigable failure (optionally scoped to the active item/`ValidationGroup`).
2. Activate the owning tab/panel.
3. Expand owning collapsible sections.
4. Scroll and focus the field or validation anchor.

This is **complementary** to [ADR-021](ADR-021-validation-summary-experience.md) (Validation Summary click-nav / Adoption Matrix). Grid Summary rules are unchanged. Form Submit auto-nav is mandatory for Process initiation / progression forms that use deferred validation.

### Enforcement posture

**Immediate:** Validation UX Audit in application bootstrap, UX PR review, review-governance, and planning/development agent gates (participation, navigate-to-first, progression test, navigable keys). Development Agent refuse undocumented deviations on intent review.

**Deferred (Future Validation):** automated CI/build failure solely because a Submit path does not invoke the navigator. Promote only after a low-false-positive detector exists; do not invent CI enforcement ahead of adoption.

## Consequences

- SHARED-UI ships `IBoValidationNavigator`, presentation participants (tabs/panels/sections), `GetFirstFailure`, and anchor focus helpers; Gallery demonstrates Submit fail → auto-nav including an anchor-based cross-field case.
- Product apps (QCR first) map **non-required** domain errors to navigable keys / editable-field chrome, and call the navigator on Submit fail. Empty-required chrome stays the universal Shared UI message (`Validation_FieldRequired` = “This field is required”) — hosts must **not** bind field-label-specific “* is required.” `ErrorText`.
- After an attempt, hosts recompute domain chrome on value change so messages clear immediately; `NotifyFieldChanged` alone is insufficient when host `ErrorText` is used.
- `ReadOnly` / computed fields never receive field-level validation messages; paint editable sources (anchors may still receive focus for navigation).
- Navigate-to-first uses subtle smooth scroll (respects `prefers-reduced-motion`).
- STANDARDS update forms/layout/panels/page-development/BD, Validation UX Audit checklists, testing mandatory-progression slice, and agent quickstart.
- ADR-021 remains the multi-row Summary decision; this ADR owns participation + navigability + form Submit auto-nav.

## Related

- [ADR-004](ADR-004-breezeon-ui-abstraction-layer.md) — Bo* UI contract
- [ADR-021](ADR-021-validation-summary-experience.md) — Validation Summary + click navigate-to-error
- SSOT: [forms.md](../docs/ui/controls/forms.md), [panels.md](../docs/ui/layout/panels.md), [page-development.md](../docs/ui/page-development.md), [business-definitions.md](../docs/business-definitions.md), [testing.md](../docs/testing.md), [application-bootstrap-checklist.md](../docs/application-bootstrap-checklist.md)
- Bootstrap / tests: [application-bootstrap-checklist.md](../docs/application-bootstrap-checklist.md) § Validation UX Audit · [testing.md](../docs/testing.md)
