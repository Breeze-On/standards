<!-- Classification: DEC; Scope: platform; Domain: Engineering; Capability: AdrProcess -->
# ADR-029: Validation participation, navigable blockers, and navigate-to-first-failure

Status: Accepted

## Context

Product forms can block Submit with mandatory and cross-field validation while giving users only a generic Alert toast. Users cannot tell which field or region is blocking progression.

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

Business-exclusion also clears **validation session state** (chrome, host `ErrorText`, anchors, badges) in the same transition — [ADR-030](ADR-030-business-exclusion-state-lifecycle.md).

### Navigable blocking validation

Every blocking validation error **must** be associated with:

- a **`FieldKey`**, or
- a **`ValidationAnchorKey`** (section/grid/composite region).

| Failure kind | Preferred destination |
| --- | --- |
| Single editable field owns the rule | **`FieldKey`** on that editable field |
| Aggregate, cross-field, section-level, or region-level | **`ValidationAnchorKey`** (preferred) |

Do **not** invent artificial / fake field ownership for aggregates (no surrogate editable field solely to carry aggregate `ErrorText`). Aggregate failures remain fully navigable: anchor for navigation + chrome on the editable source fields that contribute to the aggregate, as locked in [forms.md](../docs/ui/controls/forms.md).

Blocking errors that cannot be navigated to are **prohibited**. Generic messages such as “Configuration invalid” are unacceptable unless they resolve to a navigable `FieldKey` or `ValidationAnchorKey`.

SHARED-UI provides anchor registration (`data-bo-validation-anchor-key`) parallel to `data-bo-field-key`. Host domain validators must emit navigable keys; toast alone is not a navigable destination.

### Form navigate-to-first-failure (Phase 1 — current bar)

After a failed page/process Submit validation attempt, applications call SHARED-UI `IBoValidationNavigator` to:

1. Take the first navigable failure within the **active validation context** (optionally scoped to the active item/`ValidationGroup` / host `AdditionalFailures`).
2. Activate the owning tab/panel (presentation surfaces required by the current navigator contract).
3. Expand owning collapsible sections.
4. Scroll and focus the field or validation anchor.

**Phase 1 scope (locked):** first failure is determined within the active validation context. There is **no** requirement for cross-context navigation beyond today’s navigator contract.

This is **complementary** to [ADR-021](ADR-021-validation-summary-experience.md) (Validation Summary click-nav / Adoption Matrix). Grid Summary rules are unchanged. Form Submit auto-nav is mandatory for Process initiation / progression forms that use deferred validation.

### Future Considerations (non-normative)

Not current Must-consume. Do not treat as implementation requirements until promoted:

- Nested navigation regions and deeper validation hierarchies.
- Multi-panel workspaces that may need coordinated first-failure resolution across contexts.
- Expanded cross-context navigation contracts.

Any future expansion must preserve a single consistent platform approach and remain gated behind STANDARDS + audit promotion.

### Enforcement posture

**Immediate:** Validation UX Audit **and** Validation Lifecycle Audit in application bootstrap, UX PR review, review-governance, and planning/development agent gates (participation, navigate-to-first, progression test, navigable keys, live clear, required-message purity, exclusion validation cleanup). Development Agent refuse undocumented deviations on intent review.

**Deferred (Future Validation):** automated CI/build failure solely because a Submit path does not invoke the navigator. Promote only after a low-false-positive detector exists; do not invent CI enforcement ahead of adoption.

## Consequences

- SHARED-UI ships `IBoValidationNavigator`, presentation participants (tabs/panels/sections), `GetFirstFailure`, and anchor focus helpers; Gallery demonstrates Submit fail → auto-nav including an anchor-based cross-field case.
- Product apps map **non-required** domain errors to navigable keys / editable-field chrome, and call the navigator on Submit fail. Empty-required chrome stays the universal Shared UI message (`Validation_FieldRequired` = “This field is required”) — hosts must **not** bind field-label-specific “* is required.” `ErrorText`.
- After an attempt, hosts recompute domain chrome on value change so messages clear immediately; `NotifyFieldChanged` alone is insufficient when host `ErrorText` is used.
- Multi-layer hosts (Shared UI `Validate` + domain Submit validate) must follow [forms.md § Multi-layer validation](../docs/ui/controls/forms.md#multi-layer-validation--shared-ui--domain-locked): clear domain `ErrorText` before re-`Validate`; do not gate domain chrome on Shared UI `fieldsOk`; Phase B cross-field only after Phase A; toast domain messages when the domain result is exclusively Phase B.
- `ReadOnly` / computed fields never receive field-level validation messages; paint editable sources (anchors may still receive focus for navigation).
- Navigate-to-first uses subtle smooth scroll (respects `prefers-reduced-motion`); Phase 1 = active validation context only.
- STANDARDS update forms/layout/panels/page-development/BD, Validation UX Audit + Validation Lifecycle Audit checklists, testing mandatory-progression slice, and agent quickstart.
- ADR-021 remains the multi-row Summary decision; this ADR owns participation + navigability + form Submit auto-nav (Phase 1).
- Clearing / rehydrating business-excluded **values** and **validation session state** is owned by [ADR-030](ADR-030-business-exclusion-state-lifecycle.md) (complementary; does not change participation rules here).

## Related

- [ADR-004](ADR-004-breezeon-ui-abstraction-layer.md) — Bo* UI contract
- [ADR-021](ADR-021-validation-summary-experience.md) — Validation Summary + click navigate-to-error
- [ADR-030](ADR-030-business-exclusion-state-lifecycle.md) — Business exclusion state lifecycle and rehydration
- SSOT: [forms.md](../docs/ui/controls/forms.md), [panels.md](../docs/ui/layout/panels.md), [page-development.md](../docs/ui/page-development.md), [business-definitions.md](../docs/business-definitions.md), [testing.md](../docs/testing.md), [application-bootstrap-checklist.md](../docs/application-bootstrap-checklist.md)
- Bootstrap / tests: [application-bootstrap-checklist.md](../docs/application-bootstrap-checklist.md) § Validation UX Audit · Validation Lifecycle Audit · [testing.md](../docs/testing.md)
