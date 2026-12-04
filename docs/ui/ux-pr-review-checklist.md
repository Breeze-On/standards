<!-- Classification: AA; Scope: platform; Domain: UI; Capability: Patterns -->
# UI — UX pull request review checklist

Owner: UI

Short human / agent checklist for UI-bearing PRs. Normative detail: [ux-conventions.md](patterns/ux-conventions.md), [page-development.md](page-development.md), [overlays.md](shell/overlays.md).

## Before review

- [ ] Plan included a **UX Standards Compliance Review** (or this PR is pure non-UI)
- [ ] Plan included a **UI Business Definition Review** when business panel structure/display/UI validation changes (or N/A)
- [ ] Gallery / Shared UI / documented pattern was checked before any custom UX

## UI Business Definitions

SSOT: [business-definitions.md](../business-definitions.md). **Completion Gating / Definition of Done:** not Done until UI BD updates are complete in the **same change set**.

- [ ] Corresponding `docs/business-definitions/*.ui-business-definition.json` updated in the same change set (when applicable)
- [ ] Hierarchy Codes are semantic — not label-derived; Labels map to Codes
- [ ] Label, display-behavior, and validation-message changes updated in the UI BD when those change
- [ ] Implementation matches UI BD (`displayRules` / `validationRules` / `userFacingMessages`)
- [ ] Percent fields: BD/plan/`defaultValue` use **UI percent** (`20` not `0.20`); `IsPercent` / aggregates bind **fractions**; no ad-hoc `%` / double-conversion — [percentage-standard.md](controls/percentage-standard.md)

## Reuse and chrome

- [ ] Product pages use `Bo*` only (no Fluent types)
- [ ] No page-local loading overlays (use `IBoPageFreezeService`)
- [ ] No product CSS forks of Shared UI header/track alignment or truncation
- [ ] No product CSS forks of Drop-Down / People Picker popup height, option row height, or option truncation (Shared UI `--bo-ddl-*` tokens / `.bo-ddl__option-text` — [forms.md](controls/forms.md#popup-height-option-rows-and-truncation-locked--single-authority))
- [ ] No product CSS `border-radius` overrides on `.bo-button` (hard standard: `--bo-button-radius` — [button.md](controls/button.md))
- [ ] Actions use `BoButton` / `BoIconButton` (no raw `<button>`); destructive = `Danger`; one Primary per group
- [ ] Selection / navigation control chosen per [selection-and-navigation.md](controls/selection-and-navigation.md); guards use the intent event, not change-then-revert
- [ ] Public API facts taken from `public-component-api.md` (no Razor spelunking); new/changed parameters documented there

## Conventions

- [ ] Placeholders are platform defaults (no label/header echo; semantic exceptions documented)
- [ ] Long closed values, form read-only scalars (`IsWrapping` default false), and open Drop-Down / People Picker option rows truncate with ellipsis; `title` only when truncated; selected values do not resize controls
- [ ] Disabled vs read-only vs N/A (`IsHidden`) used correctly; `IsWrapping=true` only when intentional wrap is required
- [ ] Admin-facing copy has no implementation identifiers
- [ ] Navigation / workspace primary view reset documented when context changes
- [ ] `BoNumberField` alignment: Left outside grids; Right inside grid columns (explicit override OK)

## Process View (when in scope — default for product apps)

SSOT: [process-view.md](patterns/process-view.md).

- [ ] Process View not silently omitted (explicit exclusion required to skip)
- [ ] Header / Subtitle / Context Cards / Summary / Request Details / Process History reviewed
- [ ] Tab order Summary (`TAB-004`, first + default) → Request Details (`TAB-001`) → Process History (`TAB-002`); Summary has LEFT app slot + platform Open Tasks (`SEC-SUMMARY-TASKS`) + Process History Summary Mode (`SEC-SUMMARY-HISTORY`); no unapproved deviation or silent omission
- [ ] Read-only empty/null/whitespace values display `-`
- [ ] Context Cards **non-empty**; Status first (`Globe`); preferred Status + 3
- [ ] People / lookups: `BoFieldReadOnly` + shared resolve; lookups BD `displayFormat`; people `BoPeopleDisplay` DisplayName only on fields + Context Cards (no email unless requirements explicitly deviate; no People Picker on Process View; no raw GUID as primary label)
- [ ] Context Card accents via SHARED-UI (no app card CSS forks)
- [ ] Every Process View `BoSectionMain` / `BoSectionSub` (including grids) is `IsCollapsible="true"` (default Expanded)
- [ ] Nested panel nav: outer Main (no ArrowSplit) + `BoPanelHost Layout=Content` + Left `BoSectionSub` Navigation + ArrowSplit + Fill topic Subs (EAC parity; no peer Mains; no bare nav; Fill not clipped)

## Page Freeze

- [ ] Saves / bulk / sync / import / export freeze
- [ ] Perceptible workspace/config hydrations freeze (including tab activation that reloads data)
- [ ] Filter / sort / page / chrome-only tabs do **not** freeze

## Validation UX Audit

SSOT: [forms.md](controls/forms.md) · [ADR-029](../../decisions/ADR-029-validation-participation-and-navigate-to-first-failure.md). Required when the PR touches initiation/progression Submit, mandatory fields, or domain validators.

- [ ] Business-hidden fields do not participate in validation
- [ ] UI-hidden fields continue to participate in validation
- [ ] Failed submit navigates to the first blocking error (smooth scroll)
- [ ] Mandatory progression test exists (or is updated when validation rules change)
- [ ] All blocking domain validation errors resolve to a navigable `FieldKey` or `ValidationAnchorKey`
- [ ] Empty-required uses universal `Validation_FieldRequired` (no field-label-specific required `ErrorText`)
- [ ] Validation chrome clears live after correction (including domain `ErrorText`)
- [ ] Multi-layer Submit: no `fieldsOk`-gated domain chrome; Phase B after Phase A; no `IsPercent` aggregate totals that can exceed 100%; Phase B-only toast ≠ Mandatory Fields — [forms.md § Multi-layer validation](controls/forms.md#multi-layer-validation--shared-ui--domain-locked)
- [ ] Aggregate / cross-field failures prefer `ValidationAnchorKey` (no fake FieldKey ownership)
- [ ] `ReadOnly` fields do not show field-level validation messages

## Validation Lifecycle Audit

SSOT: [forms.md](controls/forms.md) § Platform standards · [ADR-029](../../decisions/ADR-029-validation-participation-and-navigate-to-first-failure.md) · [ADR-030](../../decisions/ADR-030-business-exclusion-state-lifecycle.md). Required for initiation/progression Submit PRs (peer to Validation UX Audit).

- [ ] Error appears when validation fails
- [ ] Error clears immediately when the condition is resolved
- [ ] Business exclusion removes validation state
- [ ] Reinitialization starts from a clean validation state
- [ ] Read-only controls never display validation messages
- [ ] All blocking validation errors are navigable
- [ ] Required-field validation uses the platform-standard generic required message
- [ ] No field-label-specific required messages are permitted

## Business Exclusion Lifecycle Audit

SSOT: [forms.md](controls/forms.md#business-exclusion-state-lifecycle-locked) · [ADR-030](../../decisions/ADR-030-business-exclusion-state-lifecycle.md). Required when the PR touches conditional business exclusion / N/A applicability, hide-driven domain state, or Save mapping for excluded content.

- [ ] Exclusion clears working/domain/session state immediately (no hide-but-retain; no app-invented alternate semantics)
- [ ] Same-session reactivation uses default initialization only (never restore user/loaded/cache values)
- [ ] Before Save: storage unchanged on mid-edit exclusion
- [ ] On Save: excluded content absent from persistable payload
- [ ] Loaded-record mid-session exclude clears working model; reactivation does not restore previously loaded values
- [ ] Exclusion lifecycle tests updated when rules change

## Definition of Done (library standards)

If this PR changes a Shared UI / UX standard:

- [ ] Normative STANDARDS updated
- [ ] AI index / agent guidance updated
- [ ] Gallery working example updated (or labeled pending) — [example-governance.md](example-governance.md)
