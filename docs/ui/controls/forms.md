<!-- Classification: AA; Scope: platform; Domain: UI; Capability: Controls -->
# UI — Forms

Owner: UI

Form control standards. Related: [layout.md](../layout/layout.md) (Row + page composition JSON), [sections.md](../layout/sections.md), [typography.md](../foundations/typography.md), [tokens.md](../foundations/tokens.md), [overview.md](../overview.md), [shell.md](../shell/shell.md) (toasts / Submit), [ux-conventions.md](../patterns/ux-conventions.md) (placeholders, disabled, truncation). **Percentages:** [percentage-standard.md](percentage-standard.md) (SSOT).

**Parameters:** complete parameter lists for every form control live in SHARED-UI [`public-component-api.md` § Form fields](https://github.com/Breeze-On/breezeon-system-shared-ui/blob/main/docs/public-component-api.md#form-fields); parameter mentions below explain behavior and may be incomplete ([parameter-reference.md](parameter-reference.md)). Buttons: [button.md](button.md). Choosing Drop-Down vs Tabs / Toggle / Panel Navigation: [selection-and-navigation.md](selection-and-navigation.md).

**Hard standard:** every Text Field, Text Area, Drop-Down List, Checkbox, Radio Buttons, Date Field, Number Field, Read-Only Field, Empty Field, and future form controls **must** be a direct child of a [`BoRow`](../layout/layout.md#row-borow), and that Row **must** sit inside a Section. See [layout.md — Page composition](../layout/layout.md#page-composition-locked--hard-standard).

## Reserved / empty row slots (locked)

| Surface | Standard |
| --- | --- |
| `Weight` | Proportional `BoRow` width share (default **1**). Not a 12-column span — see [layout.md](../layout/layout.md) |
| `IsHidden` | Chrome not shown; **default collapses** layout (Weight ignored). Skips required validation while hidden. |
| `PreserveLayoutWhenHidden` | When hidden, keep Weight share / reserved slot (`visibility: hidden`). Default **false**. |
| `BoEmptyField` | Empty alignment slot (no label/value); has `Weight` (default 1) |

See [layout.md — Hidden fields and layout preservation](../layout/layout.md#hidden-fields-and-layout-preservation-organization-standard).

## Validation Summary (cross-link)

Multi-row live editors always keep deferred field chrome + Alert toasts after a failed Save/Commit. [Validation Summary](../patterns/validation-summary.md) is **opt-in** (`BoGrid` `ShowValidationSummary`, default false; or host-composed `BoValidationSummary`) when the Adoption Matrix says Required (EAC/admin catalogs) or the product explicitly chooses Optional. When summary is used, cascade `BoFieldErrorMessageOptions.HighlightOnly` so chrome shows *where* while the Errors grid shows *what* ([ADR-021](../../../decisions/ADR-021-validation-summary-experience.md)).

## Deferred mandatory validation (locked)

| Concern | Standard |
| --- | --- |
| Asterisk | When `Required` is true **and the field is not `Disabled`**, show the red `*` immediately |
| Error chrome | **Only after a validation attempt** (e.g. shell Submit). Until then, empty required fields show no error text and no red border |
| Error text size | **10px** (shared `.bo-field__error`) — danger color; not body 14px |
| Required message | Universal resource string — English **"This field is required"** (`Validation_FieldRequired`). No field label. No trailing period. Same for every control and every app; never field-label-specific host `ErrorText` for empty-required |
| Invalid border | Danger color (`--bo-color-danger`) on the **control edge only** (same as Text Field input border) when the required-empty rule fails after attempt — **not** a wash/outline on the BoRow item container |
| Live clear | After an attempt, value changes call `NotifyFieldChanged()` and hosts **recompute** domain `ErrorText` when present so chrome clears as soon as the condition is resolved |
| Read-only | **`ReadOnly`** fields never show field-level validation messages or required/invalid chrome from host `ErrorText`. Paint editable source fields (or use toast / Validation Summary) instead |
| Disabled | A `Disabled` field **never** shows the mandatory asterisk, **never** shows character count, and **never** participates in required validation (Submit ignores it for mandatory checks) |
| Hidden (`IsHidden`) | Same as Disabled for mandatory participation — no asterisk / required fail while hidden; layout collapses unless `PreserveLayoutWhenHidden`. Use **only** for **business-excluded** / N/A fields — never for tab/panel/accordion presentation hide |
| Mechanism | Cascading `BoValidationContext`; fields register via `IBoValidatableField`; pages gate Submit with `IBoSubmitInterceptor`; failed Submit calls `IBoValidationNavigator` |
| Scope | Gallery Submit validates **all** registered groups (`Validate(null)`), not only the active tab |
| Group scoping | `BoValidationContext.IsAttempted(group)` drives field chrome. `Validate(group)` attempts **only** that group — fields in other groups do not show required chrome or fail badges. `Validate(null)` attempts all groups. Fields with no `ValidationGroup` participate only in a `Validate(null)` attempt |
| Host `ErrorText` | A non-empty `ErrorText` on a field sets `IsInvalid` (fails `BoValidationContext` validation / fail badges) **and** shows the red invalid chrome + error text, independent of `Required`. Required-empty after attempt still shows the universal required message instead |
| Live clear | After attempt, field value changes call `NotifyFieldChanged()` — one O(n) pass over registered fields; fail badges clear when that ancestor no longer has required-empty fields |
| Fail path (gallery / Process forms) | Toast **Alert** — Main `Validation_MandatoryFieldsToast`; Body `Validation_MandatoryFieldsToastBody` (“Required information is missing. Review and complete all required fields.”) **plus** navigate-to-first-failure — **except** when the blocking result is exclusively non-mandatory domain cross-field messages (see [Multi-layer validation](#multi-layer-validation--shared-ui--domain-locked)) |

See also: [Business exclusion state lifecycle](#business-exclusion-state-lifecycle-locked) (validation session cleanup on exclude) · [Platform standards](#platform-standards-not-application-choices).

### Multi-layer validation — Shared UI + domain (locked)

Process / initiation hosts typically run **two layers** on Submit (Save still skips mandatory / Submit-domain validation per [process-persistence.md](../patterns/process-persistence.md)):

| Layer | Mechanism | Owns |
| --- | --- | --- |
| Shared UI | `BoValidationContext.Validate(null)` (or scoped `Validate(group)`) | Required-empty + field `IsInvalid` (including host `ErrorText` participation on **editable** fields) |
| Domain | Host `ValidateForSubmit` (or equivalent) | Structural/mandatory business rules + cross-field aggregates (percent totals, uniqueness, date order, …) |

#### Priority (hard)

1. **Phase A — mandatory / structural** (Shared UI required-empty **and** domain required/structural rules) runs first.
2. **Phase B — cross-field aggregates** (e.g. percent/weight totals = **exactly 100%** UI) run **only when Phase A passes** at the domain layer.
3. Users must **not** see Phase B aggregate messages or aggregate chrome while Phase A failures still exist.
4. Every Phase B blocker remains navigable (`FieldKey` and/or `ValidationAnchorKey`) — [Navigable blocking validation](#navigable-blocking-validation-locked).

See also: [Business exclusion state lifecycle](#business-exclusion-state-lifecycle-locked) · [Platform standards](#platform-standards-not-application-choices).

#### Host `ErrorText` ↔ `Validate` interaction (hard)

A non-empty host `ErrorText` on an **editable** field sets `IBoValidatableField.IsInvalid` → the next `Validate(null)` **fails** even when required fields are filled.

| Rule | Detail |
| --- | --- |
| Do **not** gate applying domain chrome on Shared UI `fieldsOk` | After an aggregate failure paints `ErrorText`, the next Submit’s `Validate` fails because of that `IsInvalid`, and a `fieldsOk`-gated apply **suppresses** aggregate chrome (blank highlight + wrong toast) |
| Before Submit `Validate` | Clear domain `ErrorText` / aggregate flags, **flush render** (`StateHasChanged` or equivalent), then `NotifyFieldChanged()`, **then** `Validate(null)` + domain validate |
| Live recompute after attempt | Re-run domain validate and re-apply chrome; do **not** use `Failures.Count == 0` as “allow cross-field chrome” — aggregate `ErrorText` itself populates Failures |
| Domain emit gate | Prefer omitting Phase B errors from the domain result while Phase A domain errors exist (single authoritative list) |

#### Display-only percent totals (hard)

Do **not** bind a `BoNumberField` with `IsPercent=true` (including `ReadOnly`) to an **aggregate** that can exceed UI **100%** (fraction &gt; 1). Shared UI treats that as percent out-of-range → `IsInvalid`, often with **null `FieldKey`**, which falsely fails Shared UI `Validate` and steals the Mandatory Fields toast.

| Use | Avoid |
| --- | --- |
| `BoFieldReadOnly` + `BoNumberDisplay.Format(..., isPercent: true)` for computed totals | `BoNumberField` `IsPercent` ReadOnly bound to sum that can be 110%, 0%, etc. |
| Paint Phase B chrome on **editable** source contribution cells + navigate via `ValidationAnchorKey` | Putting `ErrorText` on the ReadOnly total (ReadOnly suppresses field-level messages) |

SSOT percent bind/persist: [percentage-standard.md](percentage-standard.md).

#### Submit fail toast (hard)

| Blocking result | Toast |
| --- | --- |
| Any Shared UI required-empty **or** domain Phase A / mixed failures | `Validation_MandatoryFieldsToast` + `Validation_MandatoryFieldsToastBody` |
| Domain result is **exclusively** Phase B cross-field messages (e.g. aggregate `userFacingMessages`) | Toast Main/Body = those domain messages (BD + `.resx` same change set) — **do not** mislabel as Mandatory Fields Missing |

Always pair toast with navigate-to-first-failure.

### Validation participation — business vs UI hidden (locked)

| Situation | Mechanism | Validation |
| --- | --- | --- |
| Business N/A / out of active context | Field `IsHidden` **or** conditional unmount + prune domain state | **Must not** participate |
| UI presentation only (inactive tab/panel, collapsed disclosure with DOM retention, virtualized keep-alive) | Container presentation — **never** field `IsHidden` | **Must** still participate on `Validate(null)` / group validate |

Hard rule: do **not** use `@if (SelectedItem == …)` for validated workspace regions ([panels.md](../layout/panels.md)). ADR: [ADR-029](../../../decisions/ADR-029-validation-participation-and-navigate-to-first-failure.md).

### Business exclusion state lifecycle (locked)

Business exclusion is a **state lifecycle transition**, not a visibility concern. Authority: [ADR-030](../../../decisions/ADR-030-business-exclusion-state-lifecycle.md) · [glossary.md](../../glossary.md).

**Platform ownership:** Business Exclusion Lifecycle is a platform-owned behavior. Current implementations may execute lifecycle transitions within host working-model services, but future shared lifecycle orchestration remains an approved evolution path. Applications declare applicability and default initialization; they must **not** invent alternate exclusion semantics. Shared UI `IsHidden` skips validation participation and collapses layout — it does **not** auto-clear bound values.

**On exclude** (same change set as applicability ends):

- End validation participation (ADR-029).
- Remove user-entered / domain / session-cache state for that content from the active working model immediately.
- Ensure the content does **not** contribute to persistable state for the next Save.
- Exclusion alone does **not** rewrite storage.
- **Validation session cleanup (hard):** immediately remove validation state, validation chrome, host `ErrorText`, validation anchors (no longer navigable for that content), failure badges, and failed-group / failed-section indicators for the excluded content. Excluded content must behave as though it **never participated** in the current validation attempt/session. Stale `ErrorText` / chrome after exclusion is a defect ([ADR-030](../../../decisions/ADR-030-business-exclusion-state-lifecycle.md); [Multi-layer validation](#multi-layer-validation--shared-ui--domain-locked)).

**On same-session reactivate:**

- Do **not** restore prior user-entered, prior loaded, or previously excluded cached values.
- Rebuild via default initialization only (empty, BD `defaultValue`, generated, factory) — first-time activation behavior.
- Start from a **clean validation state** (no residual chrome, `ErrorText`, anchors, or badges from prior exclusion).

**Persisted edit sessions:**

| Phase | Rule |
| --- | --- |
| Before Save | Storage unchanged; exclusion clears active session state only |
| On Save | Business-excluded content absent from persistable payload; Save clears/nulls/removes prior persisted values per the app persistence model |

**Loaded-record mid-session exclude:** clear working model immediately; no cache retain; reactivation never restores the previously loaded value.

Scenario coverage: single field, group/section, business-excluded tab content (not keep-alive), child collection item, dynamic grid row, conditional business object, BD `displayRules.visible: false`.

### Navigable blocking validation (locked)

Every **blocking** validation error **must** resolve to a navigable destination:

- a **`FieldKey`** (`data-bo-field-key`), and/or
- a **`ValidationAnchorKey`** (`BoValidationAnchor` / `data-bo-validation-anchor-key`) for cross-field / region failures. When the anchor wraps a section-owning `BoGrid` (or other Main) among stacked peers, Shared UI section bottom margin follows the **anchor’s** peer position so mid-stack gaps stay **16px** — [sections.md § Peer spacing for wrapper-owned Mains](../layout/sections.md#peer-spacing-for-wrapper-owned-mains-locked).

| Failure kind | Preferred destination |
| --- | --- |
| Specific **editable** field owns the rule | **`FieldKey`** |
| Aggregate, cross-field, section-level, or region-level | **`ValidationAnchorKey`** (preferred) |

Do **not** invent artificial / fake field ownership for aggregates (no surrogate editable field solely to carry aggregate `ErrorText`). Aggregate failures stay fully navigable: anchor for navigation + invalid chrome on contributing **editable** source fields.

Blocking errors that cannot be navigated to are **prohibited**. Generic blockers such as “Configuration invalid” are unacceptable unless they map to a navigable key. Toast alone is **not** a navigable destination. ADR: [ADR-029](../../../decisions/ADR-029-validation-participation-and-navigate-to-first-failure.md).

### Navigate-to-first-failure (forms — locked) — Phase 1

After a failed page/process Submit validation attempt, call `IBoValidationNavigator.NavigateToFirstFailureAsync`:

1. Resolve the first navigable failure within the **active validation context** (`GetFirstFailure`, optional `ActiveValidationGroup` / host `AdditionalFailures`).
2. Activate owning tab/panel; expand owning collapsible sections (presentation surfaces required by the current navigator contract).
3. Subtle smooth scroll (`behavior: smooth`, `block: center`; `auto` when `prefers-reduced-motion`) then focus field or validation anchor (`boGrid.focusFieldByKey` / `focusAnchorByKey` with `preventScroll` so focus does not jump again).

**Multi-tab Submit hosts (recommended):** pass `ActiveValidationGroup` = current tab key with `PreferActiveValidationGroup = true` so navigation stays on the current tab when it has failures (Priority 1), and only switches to another tab when the current tab is clean (Priority 2). Without the prefer flag, `ActiveValidationGroup` remains a hard filter (no fallback).

**Phase 1 (current bar):** no cross-context navigation requirement beyond today’s navigator contract.

**Future Considerations (non-normative):** nested navigation regions, multi-panel workspaces, and deeper validation hierarchies may eventually expand first-failure resolution — not Must-consume until STANDARDS promote them. See [ADR-029](../../../decisions/ADR-029-validation-participation-and-navigate-to-first-failure.md).

Complementary to [Validation Summary](../patterns/validation-summary.md) click-nav ([ADR-021](../../../decisions/ADR-021-validation-summary-experience.md)). Form Submit auto-nav is mandatory for Process initiation / progression forms.

### Platform standards (not application choices)

These are **platform standards**. Applications must not invent alternatives:

| Standard | Rule |
| --- | --- |
| Generic required message | English **“This field is required”** (`Validation_FieldRequired`) |
| No label-specific required messages | Never field-label-specific “* is required.” host `ErrorText` |
| Live validation clearing | Errors clear immediately when the condition is resolved (UI + domain `ErrorText` recompute) |
| Read-only validation prohibition | `ReadOnly` / computed fields never show field-level validation messages |
| Navigable validation | Every blocking error has `FieldKey` and/or `ValidationAnchorKey` |
| Business-exclusion validation cleanup | Exclusion removes validation session state immediately ([ADR-030](../../../decisions/ADR-030-business-exclusion-state-lifecycle.md)) |
| Navigate-to-first-failure | Phase 1 behavior after failed Submit ([ADR-029](../../../decisions/ADR-029-validation-participation-and-navigate-to-first-failure.md)) |

Governance: Validation UX Audit + **Validation Lifecycle Audit** ([application-bootstrap-checklist.md](../../application-bootstrap-checklist.md)).

### Value-source parity (locked)

Defaults, imports, calculations, stamps, and pre-populated values for a field **must** produce values that would pass the same validation as a successful manual entry. A value that is invalid for typed entry must not silently appear through another path.

For **percent** fields: BD/requirements express **UI percent**; the value applied to `BoNumberField` / persistence is the **fraction**. Do not leave a UI-scale `20` in a fractional bind. SSOT: [percentage-standard.md](percentage-standard.md).

### Failure ancestry (structured)

Each blocking failure is a `BoValidationFailure`:

| Identifier | Source |
| --- | --- |
| `FieldKey` | Field `FieldKey` (navigable when set) |
| `ValidationAnchorKey` | Region anchor when no single field applies (navigable when set) |
| `SectionSubKey` | Cascaded from `BoSectionSub.SectionKey` (if any) |
| `SectionMainKey` | Cascaded from `BoSectionMain.SectionKey` (if any) |
| `TabKey` | Field `ValidationGroup` (match `BoTab.TabKey` when using tabs) |

At least one of `FieldKey` / `ValidationAnchorKey` is required for navigability (`IsNavigable`). Context aggregates: `Failures`, `FailedGroups` (tabs), `FailedSectionMains`, `FailedSectionSubs`; `GetFirstFailure` / presentation participants support Submit auto-nav.

### Fail badges

`BoValidationFailBadge`: compact disc (~11px) + centered white “!” + soft shadow (CSS; Fluent ErrorCircle is single-tone). Color follows `--bo-color-danger` (Light `#C50F1F`, Dark `#E35D6A` — [tokens.md](../foundations/tokens.md)). Visible but not dominant.

**Placement (locked):** on `BoSectionMain` / `BoSectionSub` / `BoTab`, the badge appears **left of the label** in the **icon slot**. When validation fails it **replaces** the configured `IconContent`; when the failure clears, the original icon returns. Shown on:

- Matching **tab** label (`TabKey` ∈ `FailedGroups`) — left icon slot
- Matching **Main** / **Sub** section header (`SectionKey` ∈ failed section sets) — left icon slot (replaces `IconContent` while failed)

### Field component checklist

When shipping or changing a form `Bo*` control:

- [ ] Direct child of `BoRow` inside a Section
- [ ] `FieldKey` + `@bind-Value` to typed model; never hardcode user-visible labels
- [ ] `Required` / `Disabled` / deferred validation via `IBoValidatableField` (expose `FieldKey`, `ValidationGroup`, section keys from cascade)
- [ ] Call `BoValidationContext.NotifyFieldChanged()` after value changes (hosts with domain `ErrorText` must also recompute domain chrome so messages clear live)
- [ ] Invalid chrome = control edge only; universal `Validation_FieldRequired` (“This field is required”); host `ErrorText` only for non-required domain rules on **editable** fields (`BoFieldChromeRules.IsInvalidChrome` / `DisplayError` ignore ReadOnly)
- [ ] Root classes via `BoFieldChromeRules.RootClass` (invalid / disabled / hidden modifiers) — all editable controls, including Number Field
- [ ] `ReadOnly` (Text / Text Area / Number / Date): not editable, skips required validation, **never** shows field-level validation messages; `Disabled` / `IsHidden` unchanged
- [ ] Read-only scalars (`BoFieldReadOnly` / Text / DDL / People ReadOnly): `IsWrapping` default false = single-line ellipsis + `title` only when truncated; `true` = wrap without truncation
- [ ] `<label for>` points at the control id (`FieldKey` → `bo-field-{FieldKey}`, else an auto id)
- [ ] Unmatched attributes (`AdditionalAttributes`, captured) are forwarded by the control (root field chrome only — do **not** use them for `autocomplete`; use `AutoComplete` on Text/Text Area/Number)
- [ ] Browser autocomplete defaults to **off** on editable text surfaces (see [Browser autocomplete](#browser-autocomplete-locked))
- [ ] Default Placeholder from resources when applicable
- [ ] Update STANDARDS `forms.md` + gallery Preview (editable \| read-only \| Backend Value) in the same change set

## Browser autocomplete (locked)

Admin / enterprise workspaces (`Bo*` editable fields) **default autocomplete off**. Developers must not remember `autocomplete="off"` on every field. Opt in only when a field truly needs browser assistance.

| Control | Behavior |
| --- | --- |
| `BoTextField` / `BoTextArea` / `BoNumberField` | `AutoComplete` parameter **default `"off"`** → Fluent input (requires control `Id`; Bo already sets `FieldId`) |
| `BoDateField` | Main date input and DateTime hour/minute/`select` use `autocomplete="off"` |
| `BoDropDownList` / `BoPeoplePicker` | Panel search input uses `autocomplete="off"` |
| Checkbox / Toggle / Button / Read-Only | N/A (no typed-history surface) |

| Concern | Standard |
| --- | --- |
| Default | Literal token **`off`** — do **not** invent non-standard tokens (`nope`, random strings); Chromium treats invalid tokens as absent and can re-enable history |
| Opt-in | Set `AutoComplete` on `BoTextField` / `BoTextArea` / `BoNumberField` to a [standard HTML token](https://developer.mozilla.org/en-US/docs/Web/HTML/Reference/Attributes/autocomplete) (e.g. `email`) when needed |
| Unmatched attributes | Host `autocomplete=` via `AdditionalAttributes` lands on the **root field `<div>`**, not the real input — **ineffective** for Fluent-backed Text/Text Area/Number; use the `AutoComplete` parameter |
| Grid cell editors | Reuse shipped `Bo*` fields in `Edit` templates — inherit this default. Raw `<input>` in an Edit template is a standards violation ([grids.md](grids.md)) |
| Product apps (e.g. EAC) | No per-screen / form-shell fix — inherit via Shared UI |
| Ownership | breezeon-system-shared-ui (`BreezeOn.UI`); documented here (no separate ADR) |

**Browser expectations (Chrome / Edge — Chromium):**

| Behavior | Realistic effect of `autocomplete="off"` |
| --- | --- |
| Typed-history / previously entered suggestions | Generally **suppressed** (primary admin UX goal) |
| Profile / address / payment autofill | May still appear when name/id/label/placeholder look personal — prefer admin-oriented labels (Code, Description); do not chase CSS or fake-token hacks |
| Password manager on login-like fields | Intentionally ignores `off` — N/A until a password control exists; then prefer `new-password` patterns |

Success bar: routine saved-value / history suggestions stay off for admin text/number entry. Do not promise elimination of every Chromium profile heuristic.

## Read-only formatting parity (locked)

**Rule:** Read-only rendering must preserve the field’s **display semantics** (grouping, currency symbol, percent affix, date/locale pattern, etc.). A value must look the same whether the control is editable (unfocused) or read-only, unless a documented standard explicitly states otherwise.

| Field type | Preferred Process View / read surface | Formatting SSOT |
| --- | --- | --- |
| Number / currency / percent | **`BoNumberField` `ReadOnly=true`** with the **same** `IsCurrency` / `CurrencyIsoCode` / `IsPercent` / `IsInteger` / `NumberOfDecimals` / `Alignment` as initiation | `BoNumberDisplay.Format` (used by the control) |
| Date / DateTime | **`BoDateField` `ReadOnly=true`** with the same `Mode` | `BoDateDisplay.Format` |
| Multiline text | **`BoTextArea` `ReadOnly=true`** | Plain text + linkify |
| Lookup (DE / dropdown) | **`BoFieldReadOnly`** with host-resolved text using SHARED-UI `BoDropDownSelection.FormatDisplay` (or equivalent) for the field’s BD `displayRules.displayFormat` / initiation `DisplayCode` — **display-result parity**, not control parity | UI BD `displayFormat` + `BoDropDownSelection.FormatDisplay` |
| People | **`BoFieldReadOnly`** with host batch `IBoPeoplePickerQueries.ResolveAsync` → **`BoPeopleDisplay`** (**DisplayName only** — no parenthetical email; or SHARED-UI unavailable label). Same formatter for header Context Cards / other Process View people chrome. **Forbidden:** `BoPeoplePicker` (including ReadOnly/Disabled) on Process View. **Exception to display-result parity:** editable/Disabled closed value remains `DisplayText` = `DisplayName (Email)`; read-only omits email unless requirements **explicitly** deviate | `BoPeopleDisplay` (not editable `DisplayText`) |
| Simple scalars (codes, PO number) | `BoFieldReadOnly` | Host string as stored/displayed |

**Rule emphasis:** Process View is a **display surface**. Prefer **same displayed value** as initiation, not the same editable control. Do **not** introduce disabled-editor UX for people or lookups.

**Forbidden:** Ad-hoc `ToString("0")`, invariant raw decimals, dropping currency/grouping, raw `UserGUID` as the primary people label, or Description-only hydrate when BD `displayFormat` is `code-description`. If using `BoFieldReadOnly` for a number, the host **must** call `BoNumberDisplay.Format` with identical metadata — prefer the typed control instead.

### Read-only empty values (locked)

Read-only surfaces display **`-`** (ASCII hyphen-minus, U+002D) when the value is empty, null, or whitespace-only — **never blank**. Applies to `BoFieldReadOnly`, typed `ReadOnly` paths (`BoTextField`, `BoNumberField`, `BoDateField`, `BoDropDownList`, `BoPeoplePicker` read-only / people display), **`BoRadioButtons` ReadOnly** (null / whitespace / Unknown Code), and Process View header Context Card values. `BoTextArea` `ReadOnly` follows the same rule for empty values. **`BoCheckbox` is exempt** (typed `bool` always displays Yes or No). The placeholder is display-only (not stored, not part of `Value`, not a validation signal); no en/em dash, "N/A", or app-specific substitute. Overflow `title` is not emitted for the placeholder. Cross-links: [process-view.md](../patterns/process-view.md) · [ux-conventions.md § Read-only empty values](../patterns/ux-conventions.md#read-only-empty-values-locked).

## Read-Only Field (`BoFieldReadOnly`)

**Display name:** Read-Only Field.  
**Component:** `BoFieldReadOnly` in [breezeon-system-shared-ui](https://github.com/Breeze-On/breezeon-system-shared-ui).

Flat **display-only** companion for read views. Always shows **already-formatted text** (string, number, decimal, date, etc. share the same chrome). The host formats values **before** passing `Value` — the control does not own culture/type formatters. For numbers/dates, prefer the typed control’s `ReadOnly` mode ([Read-only formatting parity](#read-only-formatting-parity-locked)).

| Parameter | Role |
| --- | --- |
| `Label` | Field label text — **same chrome as Text Field** (10px bold uppercase, field-label color) |
| `Value` | Pre-formatted display string; null/whitespace → displays **`-`** ([Read-only empty values](#read-only-empty-values-locked)) |
| `FieldKey` | Stable typed DTO / entity property identifier (mapping metadata only) |
| `IsWrapping` | When **false** (default): single-line ellipsis; native `title` **only when truncated** (Shared UI `bo-popup.js` / `.bo-field__value--truncate`). When **true**: `pre-wrap` wrap, no truncation, no overflow title |
| `IsHidden` | Chrome hidden; layout collapses by default |
| `PreserveLayoutWhenHidden` | Keep Weight share while hidden (default false) |
| `Weight` | Proportional BoRow share (default 1) |
| `Alignment` | `BoNumberFieldAlignment` Left (default) / Center / Right — use Right/Center for numeric companions (same `bo-field--align-*` modifiers as Number Field) |
| `LinkifyUrls` | When true, detect `http`/`https` URLs in `Value` and render as safe external links. **Default false**. Plain-text security model — no HTML/Markdown/script execution. Prefer `IsWrapping=true` when hosts need fully interactive multi-line linkified text |
| `Class` / `Style` | Optional (use `bo-field--section-flush` in section rows like other fields) |

### Label and chrome

| Concern | Standard |
| --- | --- |
| Label font | **Same as Text Field** — 10px bold uppercase; `--bo-color-text-field-label` (identical editable / read-only label standard — no RO-specific label size or weight) |
| Label-to-value gap | **`--bo-field-readonly-label-gap`** (default **1px**) — platform RO density for all `BoFieldReadOnly` / typed `ReadOnly` surfaces (Status Report, Process View, Context Cards, forms). Editable fields keep **`--bo-field-label-gap`** (4px). Read-only value chrome does **not** reserve Fluent input height |
| Value text | **Calibri** **14px** **Semibold (600)**; body text color (`--bo-color-text`); no input border, fill, or focus ring. Same size as editable Body; weight alone emphasizes business data ([typography.md](../foundations/typography.md)). **Default** (`IsWrapping=false`): single-line ellipsis + conditional overflow `title`. **`IsWrapping=true`**: `pre-wrap` preserves newlines. Dense Grid / Shuffle cells stay Regular (400). **Status Report card SecondaryField values** are **12px Bold (700)** — scoped exception; labels unchanged ([status-report.md](../patterns/status-report.md)) |
| Linkify | Opt-in via `LinkifyUrls`; scheme allowlist `http`/`https` only; `target="_blank"` + `rel="noopener noreferrer"` |
| Validation | None — not required, no asterisk, no deferred validation |
| Placement | Direct child of `BoRow` inside a Section |

**Formatting (app-side):** document and apply date/number/boolean display formats in the product app (or page) before binding `Value`. Do not invent parallel typed read-only controls for flat scalars.

**Gallery reference:** Components Preview — editable | read-only | **Backend Value (Typed Entity & Database)** (`BoFieldReadOnly` showing the bound typed value).

These Read-Only Field rules are **org standards** for every `BoFieldReadOnly` usage, except Status Report card SecondaryField values (**12px Bold**; labels unchanged) — [status-report.md](../patterns/status-report.md).

## Text Field (`BoTextField`)

**Display name:** Text Field.  
**Component:** `BoTextField` in [breezeon-system-shared-ui](https://github.com/Breeze-On/breezeon-system-shared-ui).

Apps bind values with `@bind-Value` to a **typed DTO / working-model property**. The control does not own persistence or JSON transport.

| Parameter | Role |
| --- | --- |
| `Label` | Field label text |
| `FieldKey` | Stable typed DTO / entity property identifier (mapping metadata only; does **not** replace `@bind-Value`) |
| `Required` | **Mandatory** when editable — red asterisk after the label; suppressed when `Disabled` |
| `MaxLength` | Maximum characters (enforced on the input). **Default 600** |
| `AutoComplete` | HTML autocomplete token. **Default `"off"`** (admin workspace). Opt in with a standard token (e.g. `email`) — see [Browser autocomplete](#browser-autocomplete-locked) |
| `ShowCharacterCount` | When true **and not `Disabled`**, shows `current/max` inside the input. **Never shown when `Disabled`**. **Default false** |
| `ShowClearButton` | When true, shows an inline Clear × while the field has a value (same family as Drop-Down / Date clear). **Hidden when `Disabled` or `ReadOnly`**. Clear commits **immediately** (cancels pending debounce). **Default false**. Grid Family filter fields set this true |
| `Value` / `ValueChanged` | Two-way bind to the working model |
| `DebounceMilliseconds` | When &gt; 0, defers `ValueChanged` until the user stops typing for that many ms, presses Enter, or leaves the field (whichever first). Default **0** (immediate). Platform text-filter debounce is **300 ms** (query-driven Filters sections, Grid Family column filters, Process History Keyword) — see [Filter execution](#filter-execution-query-driven) / [grids.md § Filtering](grids.md#filtering-lightweight--locked) / [process-history.md](../patterns/process-history.md) · [ADR-008](../../../decisions/ADR-008-query-driven-data-retrieval.md) |
| `Placeholder` | Optional override. When null/whitespace, uses resource **`Field_Placeholder_Default`** ("Enter text..."). **Do not** echo the field label or column header — [ux-conventions.md](../patterns/ux-conventions.md) § Placeholders. **Omitted when `Disabled`** unless Value is empty **and** an **explicit** `Placeholder` was supplied (pending computed fields such as Request Number — [process-request-section.md](../patterns/process-request-section.md)). Always omitted when `ReadOnly` |
| `ValidationGroup` | Optional group for scoped Submit validation |
| `Disabled` | Standard disabled chrome |
| `ReadOnly` | Flat `.bo-field__value` display (parity with Number Field ReadOnly / `BoFieldReadOnly`) — not Fluent input chrome; no asterisk and no required validation |
| `IsWrapping` | ReadOnly path only (ignored when editable). **Default false** = single-line ellipsis + conditional overflow `title`; **true** = wrap without truncation/title |
| `ErrorText` | Host-supplied error: invalid chrome + validation failure (see Deferred mandatory validation); required-empty uses the universal string after attempt |

### Label and chrome

| Concern | Standard |
| --- | --- |
| Label font | **10px**, **bold**, **uppercase**; color `--bo-color-text-field-label` (`color-text-field-label`, default `#757575`) — see [tokens.md](../foundations/tokens.md). Same label standard when `ReadOnly` |
| Label-to-input gap | Editable: **`--bo-field-label-gap`** (default **4px**). Read-only (`BoFieldReadOnly` / typed `ReadOnly`): **`--bo-field-readonly-label-gap`** (default **1px**) for denser label→value |
| Input typed text | **Calibri** (`--bo-font-family`); **14px** Regular (400) when editable — see [typography.md](../foundations/typography.md). **`ReadOnly`**: flat `.bo-field__value` at **14px Semibold (600)** (parity with `BoFieldReadOnly`; not larger typography) |
| Mandatory mark | When `Required` and not `Disabled`: bold red `*` after the label; modest gap before the star (`margin-left` ~0.2em); color `--bo-color-danger` |
| Rest border / outline | Grey using `--bo-color-card-container-border`; rounded control corners via `--bo-radius-md` (same as Drop-Down List closed box) |
| Hover | Subtle border only (`--bo-color-field-border-hover`); **no** fill change, glow, or lift |
| Focus | **Full 1px border** in `--bo-color-field-border-focus`, backed by generated **FocusIndicator** (from Primary; ≥3:1 vs field fill). Platform-default apps keep platform greens; **custom palettes** must not retain platform-default green focus. Same geometry for Text / Number / Date / DDL closed box. Fluent Text/Number: paint the border on **`::part(root)` only** — never also on `::part(control)`; suppress Fluent’s `::part(root)::after` bottom accent (that pair doubles/misaligns chrome). Not Fluent bottom-edge-only; not Fluent blue; do **not** add a separate underline, glow, or focus-ring stroke |
| Caret | Themed via native CSS `caret-color` (`--bo-color-caret`) only — **no** custom caret widgets or JS caret rendering |
| Selection | Branded via native `::selection` / `::-moz-selection` (`--bo-color-selection-bg` / `--bo-color-selection-fg`) only — **no** custom selection engines |
| Character count | Optional (`ShowCharacterCount`, default false); format `current/max` (no brackets); **inside** the input (Fluent `EndTemplate`), trailing/right; italic **10px**; muted. Denominator = `MaxLength` (**default 600**). **Hidden when `Disabled`** |
| Clear × | Optional (`ShowClearButton`, default false); **inside** the input (Fluent `EndTemplate`); same visual family as Drop-Down / Date clear; label `Field_Text_Clear`. Appears only while there is a value. **Hidden when `Disabled` or `ReadOnly`** |
| Disabled | Hide Placeholder (except empty Value + explicit Placeholder for pending computed fields); hide character count; hide clear ×; hide mandatory asterisk; skip required validation; greyer fill (`--bo-color-background`) so the field reads as non-editable; muted text |

### Editing visuals and native interaction (locked)

Premium enterprise chrome (Concept A — Confident Outline): calm focus/hover/caret/selection tokens. **Preserve browser-native editing behavior** — do not replace with custom engines:

- Caret placement on click
- Drag selection
- Double-click / triple-click selection
- Ctrl+A / Cmd+A
- Keyboard navigation and platform accessibility behavior

Visual polish enhances presentation only. Tokens: [tokens.md](../foundations/tokens.md).

**Gallery reference:** Theme (`/theme`) Attributes rows (`BoFieldReadOnly` Light + Dark); Components Text Field — Parameters (Mandatory / Disabled / Show count / Hide editable / Is wrapping); Preview (editable `BoTextField` \| `BoTextField` ReadOnly \| Backend `BoFieldReadOnly`).

These Text Field rules are **org standards** for every `BoTextField` usage.

## Text Area (`BoTextArea`)

**Display name:** Text Area.  
**Component:** `BoTextArea` in [breezeon-system-shared-ui](https://github.com/Breeze-On/breezeon-system-shared-ui).

Multiline plain-text entry for long-form content. **Not** a mode of Text Field.

### Plain-text lock (architectural)

`BoTextArea` is permanently a plain-text control. It is intentionally limited to plain-text entry.

Out of scope (permanently): Rich Text, HTML editing, Markdown editing, WYSIWYG, mentions, embedded images/files/media, formatting toolbars, text styling (bold, italic, underline, colors, etc.).

Future requirements involving rich content, formatting, mentions, embedded media, attachments, HTML, Markdown, or WYSIWYG functionality **shall be implemented through a separate dedicated control** and must **not** extend `BoTextArea`.

| Parameter | Role |
| --- | --- |
| `Label` | Field label. Empty Label (and not required) → **no label spacer** |
| `ShowLabel` | **Default false**. Hides the visual label row (no vertical spacer) unless set true — including when `Required` with no label text. `Label` still supplies the accessible name when the row is hidden. Required validation unchanged. When the Text Area is the visible named field in a multi-field section (e.g. Request Details Purpose of Service), set **`ShowLabel=true`** so the field owns its label |
| `FieldKey` | Mapping metadata; does **not** replace `@bind-Value` |
| `Required` / `Disabled` / `ReadOnly` / `ErrorText` / `ValidationGroup` | Same deferred mandatory / chrome rules as Text Field |
| `MaxLength` | Enforced. **Default 4000** (differs from Text Field 600) |
| `ShowCharacterCount` | Format `current/max`. **Default true** (differs from Text Field false). Hidden when `Disabled` or `ReadOnly`. Rendered **inside** the control chrome (lower-right), matching Text Field count affordance |
| `AllowResize` | **Default true** — vertical resize only; never horizontal |
| `AutoComplete` | **Default `"off"`** — see [Browser autocomplete](#browser-autocomplete-locked) |
| `Placeholder` | Same resource default as Text Field; omitted when `Disabled` / `ReadOnly` |
| `Value` / `ValueChanged` | Two-way bind to working model |

### Geometry and layout

| Concern | Standard |
| --- | --- |
| Initial height | Always **6 visible rows** (implementation constant — **not** a public `Rows` parameter). User may then resize vertically when `AllowResize` |
| Width | **Mandatory** full width of the `BoRow` slot (no 28rem / Fluent 18rem caps) — editable and read-only |
| Chrome | Same Concept A outline as Text Field (equal 1px rest border, hover, full-border focus, field-background fill including Dark) |
| Intended usage | Sole field in its `BoRow` (full width). May live in its own Section **or** as an additional row inside a multi-field section (e.g. Request Details Row 4 — Purpose of Service) |
| Soft wrap | Editable and read-only wrap; single-line ellipsis does **not** apply. Read-only may clamp to the 6-row max with shared **Read more** (new left-aligned line below) when content exceeds that height ([Read-only height and Read more](#read-only-height-and-read-more-locked)) |
| Editable overflow scrollbar | When content exceeds the visible control height, scroll stays **inside** the Text Area. Appearance **consumes** the shared scrollbar metric SSOT that backs `.bo-scroll` (Fluent `::part(control)` selectors in Shared UI) — **not** a second hard-coded look. No `scrollbar-gutter: stable` on the control. Read-only does not own a scrollbar (clamp + Read more). SSOT: [shell.md § Scrollbar chrome](../shell/shell.md#scrollbar-chrome-locked--boscroll-ssot) |
| Tall row | `BoRow` keeps `align-items: start` for tall Text Area siblings ([layout.md](../layout/layout.md#row-borow)) |

### Value fidelity

`BoTextArea` must preserve the value **exactly as entered**. The control must **not** modify, normalize, transform, or reinterpret user-entered content (including newlines). Preservation across save/load is the responsibility of the consuming application and storage layer. Display uses `pre-wrap` so visual line breaks match the bound string.

### Character count

Shown **inside** the control chrome at the lower-right (same visual family as Text Field in-input count). Italic 10px muted `current/max`. Denominator = `MaxLength` (default **4000**). Hidden when `Disabled` or `ReadOnly`.

### Read-only

When `ReadOnly`: flat multiline display (not a non-editable Fluent textarea) with automatic safe `http`/`https` linkify (same security model as `BoFieldReadOnly` `LinkifyUrls`). No asterisk, count, or placeholder.

#### Read-only value typography (locked — permanent exception)

| Concern | Standard |
| --- | --- |
| Value weight | **Calibri** **14px** **Regular (400)** — permanent platform exception to flat Read-Only Semibold (600). Long-form multiline content (notes, comments, narratives) stays Regular for readability. Applies Light and Dark ([typography.md](../foundations/typography.md)) |
| Scope | Read-Only `BoTextArea` value body only (`.bo-field__value--textarea`). Labels stay 10px/700; Read more / Show less chrome unchanged |
| Other RO controls | `BoTextField`, `BoFieldReadOnly`, DDL / People ReadOnly, Number / Date ReadOnly remain Semibold (600), except Status Report card SecondaryField values (**12px Bold**) — [status-report.md](../patterns/status-report.md) |
| Governance | Future Read-Only typography changes must preserve this Regular (400) exception unless an explicit org decision removes it from STANDARDS in the same change set |

#### Read-only height and Read more (locked)

| Concern | Standard |
| --- | --- |
| Max height | Same as editable **initial** height (6 visible rows / `BoTextAreaRules.InitialHeightCss`) — this is the read-only **ceiling**, not a forced box |
| Shorter values | Height **adapts to content** (no empty 6-row hole) |
| Longer values | Clamp to the max height; shared **Read more** / **Show less** (`BoClampedPlainText`) on a **new line below** the clamped body, **left-aligned** (not end-of-line overlay); expand grows in place with a subtle vertical height slide ([motion.md](../foundations/motion.md)); `prefers-reduced-motion: reduce` changes state immediately |
| Truncation tooltip | **No** native `title` / hover tooltip when truncated — the toggle is the only expand affordance |
| Shared control | Same `BoClampedPlainText` as Process History Comments (not a product-local fork). Text Area uses `TogglePlacement=BlockBelow` and `ShowOverflowTitle=false`; History keeps end-of-line overlay + title defaults. Both placements share the same height-slide motion |

#### Read-only label divider (locked)

**Why:** Large blocks of read-only text need a clear visual separation between the field label and the value body — the same cue users already see under section headers.

**Applies only when all are true:**

- `ReadOnly` is true
- The visual label row is shown (`ShowLabel` true and label/required chrome present)

**Does not apply when:**

- Editable (`ReadOnly` false)
- `Disabled`
- Invalid / validation chrome states
- Label row hidden (`ShowLabel` false)

**Visual:** Label → horizontal rule → value. The rule uses the **same** color, thickness, and spacing treatment as `.bo-section__header-rule` (SHARED-UI: `.bo-field__label-rule` shares that CSS). Do not invent a second divider style.

Process View and other read-only surfaces that show multiline Purpose / narrative text must use `BoTextArea` `ReadOnly=true` (not a flat `BoFieldReadOnly`) so this divider is automatic.

### Security (linkify)

Plain-text model: never execute HTML/script; never `MarkupString` on raw input; only encoded text + allowlisted anchors; reject non-`http`/`https` schemes.

**Gallery reference:** Components → Text Area — Parameters (6 slots), Preview (editable sole-row + read-only / Backend with linkify), Documentation.

These Text Area rules are **org standards** for every `BoTextArea` usage.

## Drop-Down List (`BoDropDownList`)

**Display name:** Drop-Down List.  
**Component:** `BoDropDownList` in [breezeon-system-shared-ui](https://github.com/Breeze-On/breezeon-system-shared-ui).

Same field chrome as Text Field (label + **4px** label-to-control gap, mandatory asterisk, grey rest border, **`--bo-radius-md` rounded** closed box, hover border, **full-border** focus via `--bo-color-field-border-focus`, `--bo-color-field-background` fill — including Dark). Public API is `Bo*`; searchable list is owned by BreezeOn (Fluent is not the public surface).

| Parameter | Role |
| --- | --- |
| `Label` | Field label text |
| `FieldKey` | Stable typed DTO / entity property identifier (mapping metadata only) |
| `Required` | Mandatory asterisk when true **and not `Disabled`/`ReadOnly`**; no required validation when disabled/read-only |
| `Items` | `IEnumerable<BoDropDownListItem>` — prefer **`Code` + `Description`** (`Value`/`Text` remain aliases) |
| `Value` / `ValueChanged` | Two-way bind (`string?`) = **Code only** (single); when `AllowMultiple`, Codes joined by **`;`** (empty → null/`""`) |
| `DisplayCode` | When true, list/selection shows `"{Code} - {Description}"`; default false = Description only. Maps from UI BD `displayRules.displayFormat` (`code-description` ↔ true; `description` ↔ false). **Approved product exception (INV Currency):** disabled Currency shows **`{iso-code} - {Description}`** (currencies metadata `iso-code`, not row Code) by composing that text into `BoDropDownListItem.Description` with `DisplayCode=false`; bound `Value` remains the currencies row **Code** |
| `AllowMultiple` | Multi-select; closed control shows removable **chips** + control-level **Clear all**; open list toggles rows (no checkboxes in the list) |
| `KeepOpen` | Single-select only: when true, the panel stays open after a selection (repeated-add / picker flows). Multi-select already stays open; ignored when `AllowMultiple` is true |
| `ClearAfterSelect` | Single-select only: after raising `ValueChanged`, clears the bound Value so the closed control returns to placeholder. Typical with `KeepOpen` for add-pickers; ignored when `AllowMultiple` is true |
| `ReadOnly` | **Same display-format rules as editable closed value** via `BoDropDownSelection.FormatDisplay` / `DisplayCode` (not Description-only). Single: one formatted line. Multi: one formatted line **per Code** (`;` → line breaks for UI). Product Process View prefers `BoFieldReadOnly` + the same formatter for display-result parity |
| `IsWrapping` | ReadOnly path only (ignored when editable). **Default false** = single-line ellipsis + conditional overflow `title` (no unconditional `title`); **true** = wrap without truncation/title. Forwarded by `BoPeoplePicker` |
| `Placeholder` | Optional override. When null/whitespace, uses resource **`Field_DropDown_Placeholder_Default`** ("Select a value"). **Do not** echo the field label or column header — [ux-conventions.md](../patterns/ux-conventions.md) § Placeholders. **Always omitted when `Disabled`** |
| `ValidationGroup` | Optional group for scoped Submit validation |
| `Disabled`, `ErrorText` | Standard field chrome; Disabled hides chevron/clear, no open, greyer fill, **muted text (same color as a disabled Text Field)**, and **omits Placeholder** |
| Closed value overflow | Single-select closed value **truncates** with ellipsis; native `title` **only when truncated** (Shared UI `bo-popup.js`). Selected values must not widen the control — [ux-conventions.md](../patterns/ux-conventions.md) § Control width and truncation |

### Data Entity-backed lists (product Process forms)

DE-backed `BoDropDownList` on product `{UniqueCode}.Process` forms loads via SHARED-UI `IBoDataEntityLookupQueries` (`SearchAsync` for typeahead, `ResolveAsync` for saved Codes). `Value` = **Code** (persisted in a `*Code` column); Search sort defaults to **SortOrder** (Code / Description only by explicit `SortField` override — `BoDataEntityLookupSortFields`). Contract: [using-data-entities.md](../../../architecture/data-entities/using-data-entities.md) · [ADR-023](../../../decisions/ADR-023-consumer-data-entity-lookup.md).

### Search and list

- Search lives in the **expanded panel** as a **fixed first row** (always available — including `DisplayCode` and `AllowMultiple`).
- Expanded panel is a **fixed** popover via `boPopup` / `bo-popup.js` (same escape path as Date Field): overlays shell cards and dialogs with `overflow: auto` (e.g. Settings); width matches the closed control.
- Type filters where **Description contains** the query (case-insensitive). When **`DisplayCode`** is on (Code is shown in the list), also match **Code**.
- Static `Items` only: show at most **100** client-filtered matches in the panel (display cap — narrow with search). Large catalogs use **`ItemsProvider`** retrieval Top-N instead (see Drop-Down data retrieval).
- On open, focus moves to the search box (type without an extra click).
- Clear: single-select control **×** clears Value; multi-select keeps per-chip × plus a control **×** that clears all Codes.
- Selected rows: bold + soft elevated/shadow highlight; left accent bar **1.5px**, soft-rounded (not full corner wrap); no list checkboxes for multi.
- Gallery seed (code-local): `DDL_0001`…`DDL_0150` / `Drop-Down List Value 001`…`150` (`DDL_0002` uses a long Description for ellipsis / conditional-title demo).

### Popup height, option rows, and truncation (locked — single authority)

Shared UI owns popup/option layout for every Drop-Down List and every control that reuses its panel (including People Picker). There is **no** public `MaxHeight` / `ItemHeight` / `VisibleItemCount` API. Product CSS/API forks are **unsupported** unless approved as a Shared UI / STANDARDS framework enhancement.

| Concern | Standard |
| --- | --- |
| Option row height | Authoritative token **`--bo-ddl-option-row-height`** (`32px` pitch, including vertical margin contribution). All option rows share this height. |
| Options max height | **`--bo-ddl-options-max-height`**: `calc(var(--bo-ddl-option-row-height) * 8)` → approximately **8** visible rows, then scroll inside `.bo-ddl__options`. Tokens: [tokens.md](../foundations/tokens.md). |
| Viewport fit | `bo-popup.js` may **shrink** the options region further when space under/above the control is tight; it must **not** expand past the 8-row standard cap. |
| Option text | **Single line only** — `white-space: nowrap`, `overflow: hidden`, `text-overflow: ellipsis` on `.bo-ddl__option-text`. No word wrap; no multi-line option values. |
| Conditional tooltip | Native `title` on truncated option text **and** truncated closed value — set only when `scrollWidth > clientWidth` (`bo-popup.js` on hover/focus). Fully visible text has **no** tooltip. |
| Accessibility | Keyboard focus receives the same conditional `title` as pointer hover. Filtering, selection, and keyboard navigation behavior are unchanged. |
| Enforcement | Apps inherit via Shared UI package. Do **not** raise `.bo-ddl__options` max-height, re-enable wrap on option text, or add product-local popup forks. Future selectors must reuse `BoDropDownList` / `.bo-ddl__panel` + `boPopup`. |

### Label and chrome

Same as Text Field for editable chrome and deferred mandatory validation (invalid = input border only): shared label gap, md corner radius on the closed control. Multi-height fields: `BoRow` uses **`align-items: start`** when any child is multi/tall; single-line controls stay optically centered in their slot. See [layout.md — Row](../layout/layout.md#row-borow).

**Gallery reference:** Components Drop-Down List — Parameters: Mandatory / Disabled / DisplayCode / AllowMultiple / KeepOpen / ClearAfterSelect / Hide editable; Preview (editable + read-only + Backend Value); long-value option (`DDL_0002`) for ellipsis / conditional title; Settings dialog Language / Timezone rows. KeepOpen and ClearAfterSelect are disabled in Gallery when AllowMultiple is on.

These Drop-Down List rules are **org standards** for every `BoDropDownList` usage.

## People Picker (`BoPeoplePicker`)

**Display name:** People Picker.  
**Component:** `BoPeoplePicker` in [breezeon-system-shared-ui](https://github.com/Breeze-On/breezeon-system-shared-ui).

Platform-standard **user** selector for BreezeOn applications (group membership, ownership, approvers, assignees). Visually and behaviorally a specialized Drop-Down List (same sizing, label gap, mandatory asterisk, validation chrome, disabled/read-only, chips, popup, debounce). Composes `BoDropDownList`; public API remains `Bo*` only. **Inherits** Drop-Down List popup height, option row height, single-line ellipsis, and conditional truncation tooltips via that composition — no People Picker–local popup implementation.

| Parameter | Role |
| --- | --- |
| `Label` / `FieldKey` | Same as Drop-Down List |
| `Value` / `ValueChanged` | `string?` — **UserGUID** (`"D"` format) single; when `AllowMultiple`, UserGUIDs joined by **`;`**. No typed `Guid` / collection bind API in V1 |
| `Required` / `Disabled` / `ReadOnly` / `IsWrapping` / `AllowMultiple` | Same as Drop-Down List (`Required` = Mandatory; `AllowMultiple` = multi-select; `IsWrapping` forwarded on ReadOnly) |
| `Placeholder` | Default resource **`Field_PeoplePicker_Placeholder_Default`** ("Select a person"). Same override rules as Drop-Down List; **omitted when `Disabled`** — [ux-conventions.md](../patterns/ux-conventions.md) |
| `SearchDebounceMilliseconds` / `ProviderMaxItems` | Default 300 / **100** |
| `ItemsProvider` | Optional override (Gallery fake / host custom). When null, uses `IBoPeoplePickerQueries` |
| `ExcludeUserGuids` | Optional GUIDs excluded from search (serialized as JSON for the procedure) |
| `TenantId` | Optional Entra tenant filter for the default provider |
| `IsHidden` / `PreserveLayoutWhenHidden` / `Weight` / `ErrorText` / `ValidationGroup` | Standard field |

**Bound value rules**

- Persist **`UserGUID` only**. Never bind `UsersId`, Email, UPN, or `ExternalObjectId`. Do **not** denormalize DisplayName onto process tables.
- **Editable / Disabled** display text: **`DisplayText`** = **`DisplayName (Email)`** with null-safe fallback (DisplayName → Email → UPN). When resolve succeeds, the editable closed/disabled control **must** show that display text — never the raw GUID as the primary label.
- **Read-only / Process View / header Context Cards** (and any other people read surface): show **DisplayName only** (no parenthetical email) via SHARED-UI **`BoPeopleDisplay`** (fallback DisplayName → Email → UPN → Unavailable). Use **`BoFieldReadOnly`** with host batch `ResolveAsync` → `BoPeopleDisplay` (or unavailable label). **`BoPeoplePicker` `ReadOnly=true`** uses the same DisplayName-only rule. **Forbidden:** presenting people with `BoPeoplePicker` (including `ReadOnly` / `Disabled`) on Process View — prefer `BoFieldReadOnly`. Showing `DisplayName (Email)` on a read-only people surface is allowed **only** when product requirements **explicitly** state that deviation; silent “match editable” is non-compliant.
- Bound `Value` Codes are matched **case-insensitively** to hydrated item Codes (GUID casing must not break display).
- Search fields: DisplayName, Email, UserPrincipalName.
- **Search:** active users only (`Identity.Users.IsEnabled = 1`). **Display resolve** may include disabled users so Process View can still show a read-only people label. Missing / deleted: SHARED-UI localized **Unavailable** string as the primary label (GUID may appear only in diagnostic `title` if needed) — never raw GUID as normal user-facing chrome.
- **No photos / avatars** in V1.

**Data contract**

- Procedure: `Identity.P_GET_UsersComponentValues` in EAC `sql/current_model/` (applied into the customer database).
- This is a **documented one-off** platform exception for reusable user selection — **not** a `*ComponentValues` procedure family. Future lookup procedures are evaluated independently.
- Hard **TOP 100** at the database layer (`@MaxItems` clamped 1..100).
- `@ExcludeUserGuids` / `@ResolveUserGuids`: **JSON array of GUID strings only** (no CSV). Invalid JSON fails the call.
- C# adapter: `IBoPeoplePickerQueries` (`SearchAsync` / `ResolveAsync`) registered by `AddBreezeOnAuthentication`. Admin grid search (`IBoIdentityUserQueries`) remains separate.
- Gallery demos use an in-memory fake `ItemsProvider` (no database) — [example-governance.md](../example-governance.md).

**Gallery reference:** Components → People Picker — Parameters: Mandatory / Disabled / AllowMultiple / Hide editable / Is wrapping; Preview (editable \| read-only \| Backend Value); Loading Sub with delayed fake provider.

## Filter execution (query-driven)

When Text Fields and Drop-Down Lists act as **filters** for a queryable dataset (typically a Filters section above a grid). Retrieval standard: [query-driven-retrieval.md](query-driven-retrieval.md) · [ADR-008](../../../decisions/ADR-008-query-driven-data-retrieval.md).

**Grid Family column filters** (filter row under headers via `ShowFiltersButton` / `FilterText`) also use `BoTextField` with **no Apply button**, but debounce is **300** ms and the placeholder is **`Grid_Filter_Placeholder`** (`Search...`) — see [grids.md § Filtering](grids.md#filtering-lightweight--locked). Do not echo the column title as the placeholder. **Process History Keyword** (SHARED-UI `BoProcessHistory`, client-side over the already-loaded list) also uses **300** ms — [process-history.md](../patterns/process-history.md).

| Control | Execution |
| --- | --- |
| Text Field | Runs the query after **300 ms debounce**, on **Enter**, or on **blur**. **Skip** when the value is unchanged since the last executed query. |
| Drop-Down List | Applies **on change** (immediately) |
| Apply button | **None** |
| Concurrency | **Latest-wins:** a new execution cancels the in-flight one; a stale response never updates the UI |

### Drop-Down data retrieval

| Source size | Standard | `BoDropDownList` API |
| --- | --- | --- |
| Small | **Preload** the full item list | `Items` |
| Large | **Top-N** + **server search** as the user types | **`ItemsProvider`** (`BoDropDownItemsRequest.SearchText` / `MaxItems`; default MaxItems **100**, configurable via `ProviderMaxItems`) |

- When `ItemsProvider` is non-null, it **wins** over `Items` for panel options. Static `Items` remain available for **selection display hydration** (lookup of preselected Codes not in the last Top-N page). Panel search is debounced (`SearchDebounceMilliseconds`, default 300) and cancels in-flight provider calls (latest-wins). While a provider call is in flight, the panel shows **Loading…** (`Field_DropDown_Loading`).
- Static `Items` panel search remains **client-side** (display Take cap in `BoDropDownSelection` — separate from retrieval Top-N).
- Prefer **EF Core / app-service FilterCatalog** queries for simple distinct catalogs; do not add a companion FilterOptions procedure by default ([database.md](../../database.md#query-driven-paged-list-stored-procedures)).
- Filter catalog loads must use latest-wins (`BoLatestWinsQuery`) so stale responses never replace dropdown items.
- Optional `EmptyText` overrides the empty-panel message (default em dash).

## Checkbox (`BoCheckbox`)

**Display name:** Checkbox.  
**Component:** `BoCheckbox` in [breezeon-system-shared-ui](https://github.com/Breeze-On/breezeon-system-shared-ui).

Boolean control: `Label` + `FieldKey` + `@bind-Value` (`bool`). Place as a direct child of `BoRow` when used in form layouts.

**Alignment (locked):** same vertical structure as Text Field — an **invisible label-height spacer** (always reserved) + a **control row**. The checkbox control aligns with the **input area** of a sibling `BoTextField` (control row `min-height` ~32px, vertically centered), not with the top of the field container.

| Parameter | Role |
| --- | --- |
| `Label` | Text **beside** the checkbox (body text, not field-label chrome). Spacer still reserves Text Field label height for row alignment |
| `FieldKey` | Stable typed DTO / entity property identifier (mapping metadata) |
| `Value` / `ValueChanged` | Two-way bind to a **typed `bool`** property |
| `Required` | **Mandatory** when editable — red asterisk after the beside-checkbox label; after Submit attempt, fails when **unchecked** (`Value == false`). Suppressed when `Disabled` or `ReadOnly` |
| `ValidationGroup` | Optional group for Submit validation |
| `Disabled` | Standard disabled chrome (editable mode only) |
| `ReadOnly` | Single selected-value display with semantic icon (exception to flat `BoFieldReadOnly`) |
| `ErrorText` | Host-supplied error: invalid outline on the checkbox control + error text; fails validation (same rule as other fields) |

### Editable

Control box is compact (~12px) with the label immediately to its **right** (not in the field-label row). Asterisk after the beside-checkbox label when `Required`. Invalid after attempt: danger outline on the **checkbox control** only (not the BoRow item container).

### Read-only (`ReadOnly`)

Same spacer + control-row structure. Shows **only** the selected value (not dual Yes/No boxes). Localized **Yes** / **No** (`Field_Boolean_Yes` / `Field_Boolean_No`; FR Oui/Non). Not a plain text `BoFieldReadOnly`.

| Value | Icon (`BoIcon` Filled 16) | Icon color | Label |
| --- | --- | --- | --- |
| `true` | **`CheckmarkCircle`** | Success (`--bo-color-success`) | Yes — Semibold 600 |
| `false` | **`DismissCircle`** | Danger (`--bo-color-danger`) | No — Semibold 600 |

Non-interactive (`cursor: default`; no hover). Icon is decorative (`aria-hidden`); label carries the accessible name. Typed `bool` has no empty `-` path.

**Gallery:** Components Checkbox tab — Parameters (Mandatory/Disabled/Hide Editable) padded to **6** slots (`BoEmptyField`) + Preview (editable \| `ReadOnly` semantic Yes/No \| Backend Value `true`/`false`).

These Checkbox rules are **org standards** for every `BoCheckbox` usage.

## Radio Buttons (`BoRadioButtons`)

**Display name:** Radio Buttons.  
**Component:** `BoRadioButtons` in [breezeon-system-shared-ui](https://github.com/Breeze-On/breezeon-system-shared-ui).

Single-selection radio group for a persisted **Code** (`string?`). Place as a direct child of `BoRow`. Prefer this control when a small exclusive Code set must stay **always visible** on one row. Prefer **Checkbox** for typed `bool` consent/flags. Prefer **Drop-Down List** for searchable/clearable or large catalogs. Prefer **Toggle** only for mode/view presentation (not record data) — [selection-and-navigation.md](selection-and-navigation.md).

| Parameter | Role |
| --- | --- |
| `Label` | Field-label row (10px bold uppercase), same chrome family as Text Field |
| `FieldKey` | Stable typed DTO / entity property identifier (mapping metadata) |
| `Value` / `ValueChanged` | Bound **Code** (`string?`). Null/whitespace = empty (allowed). No UI clear to null after the user selects; host may set null programmatically |
| `Options` | `BoRadioButtonOption` list (`Code` + `Label`). Null/empty → platform Yes/No (`yes` / `no` with `Field_Boolean_Yes` / `Field_Boolean_No`). Custom catalogs prefer stable generic Codes (`extraValue1`…`extraValueN`) or domain Codes. Codes unique and non-whitespace within the instance. Dedicated option type (not `BoDropDownListItem`) |
| `Required` | Mandatory when editable — asterisk + deferred universal required message. Empty = null/whitespace **or Unknown Code**. Suppressed when `Disabled`, `ReadOnly`, or hidden |
| `Disabled` | Entire field only (no per-option Disabled); `bo-field--disabled` like Text Field |
| `ReadOnly` | Selected value only with semantic icon (exception to flat `BoFieldReadOnly`; Process View uses this path). Empty → `-` |
| `ErrorText` / `ValidationGroup` / `Weight` / `IsHidden` / `PreserveLayoutWhenHidden` | Same field chrome contracts as other editable `Bo*` fields |

### Editable selected state chrome (locked)

| Concern | Standard |
| --- | --- |
| Indicator | Fixed **16×16** circle (identical selected/unselected footprint — no layout shift) |
| Unselected | **2px** border `--bo-color-card-container-border`; transparent fill; hover → stronger border `--bo-color-text-muted` (no fill/glow/motion) |
| Selected (Light) | **2px** Primary border + solid Primary inner disk **~8px** |
| Selected (Dark) | **2px** white border + solid white inner disk (`--bo-color-semantic-white`) — intentional Dark contrast refinement; Light unchanged |
| Label | All options **14px Regular (400)**; `--bo-color-text` |
| Forbidden | Size changes on select; chips/badges/pills; Semibold labels in Editable |

### ReadOnly selected value chrome (locked)

Shows **only** the selected option (no catalog strip). Icon chrome keys off the **selected Code** (not whether the catalog is exactly the platform Yes/No pair). Platform default catalog = exactly Codes `yes` + `no` (order-independent); Gallery triad may add custom Codes.

| Case | Icon (`BoIcon` Filled 16) | Icon color | Label |
| --- | --- | --- | --- |
| Selected Code `yes` | **`CheckmarkCircle`** | Success (`--bo-color-success`) | Option Label — Semibold 600 |
| Selected Code `no` | **`DismissCircle`** | Danger (`--bo-color-danger`) | Option Label — Semibold 600 |
| Any other selected Code (e.g. `extraValue1`, TBD, Monthly) | **`ErrorCircle`** | Information blue (`--bo-color-info`) — color override, not danger | Selected Label — Semibold 600 |
| Null / empty / Unknown→null | *(none)* | — | **`-`** only |

Do **not** use the `Info` glyph for custom catalogs — the name is **`ErrorCircle`** with info-blue tint. Non-interactive; no hover.

### Unknown Code (Editable and ReadOnly — locked)

When `Value` is non-whitespace but **not** in the resolved option Codes:

- Treat **exactly as null** for UI and validation.
- **Editable:** no option selected (empty radio group).
- **No ghost/fallback option**; **no raw Code** shown in the control.
- **ReadOnly:** display **`-`** (no icon), same as null/empty.
- Required validation treats Unknown Code as empty.

### Layout / truncation (locked — primary visual-risk scenario)

- Editable: single horizontal row; **never wrap**; **never** horizontal scrollbar; **never** overflow outside the field boundary.
- Editable labels **shrink/truncate with ellipsis**; conditional native `title` only when truncated (`bo-popup.js` → `.bo-radio__option-label`).
- Selected state must **not** change option sizing or cause layout shifts.
- ReadOnly choice label truncates with ellipsis on the single-value line.
- Narrow multi-long-label Editable rows require Gallery proof before Done.

### Code ↔ Label documentation

Persist Codes only. Maintain Code↔Label maps in source control (product BD + matching `.resx` same change set). Platform defaults: `yes` / `no` ↔ Yes/No resources (immutable semantics). Host custom catalogs should prefer stable generic Codes (`extraValue1`…`extraValueN`) unless domain Codes already exist.

**Gallery:** Components Radio Buttons tab — Parameters (Mandatory / Disabled / Hide) + single Preview triad (Editable Weight 3 \| ReadOnly Weight 3 \| Backend Value Weight 1) with fixed Yes/No/long-label options.

These Radio Buttons rules are **org standards** for every `BoRadioButtons` usage.

## Date Field (`BoDateField`)

**Display name:** Date Field.  
**Component:** `BoDateField` in [breezeon-system-shared-ui](https://github.com/Breeze-On/breezeon-system-shared-ui).

Single-value date (or date+time) control. Public API is `Bo*` only; calendar popover is owned by BreezeOn.

| Parameter | Role |
| --- | --- |
| `Label` | Same chrome as Text Field (10px bold uppercase, field-label color) |
| `FieldKey` | Stable typed DTO / entity property identifier |
| `Value` / `ValueChanged` | `@bind-Value` to **`DateTime?` only** (see typed model hard standard below) |
| `Mode` | `BoDateFieldMode.Date` (default) or `DateTime` — **UI only**; does not change the bound CLR type |
| `Required` / `Disabled` / `IsHidden` | Same deferred mandatory rules as Text Field (Disabled / hidden skip participation) |
| `Placeholder` | Optional; default resource **`Field_Date_Placeholder_Default`** ("Select date") or **`Field_DateTime_Placeholder_Default`** ("Select date/time") when `Mode` is DateTime; **hidden when Disabled**; placeholder color matches Text/Number (Fluent `--colorNeutralForeground4`) |
| `ReadOnly` | Flat display (no input/calendar chrome); same `BoDateDisplay.Format` as closed editable; no asterisk / required validation |

### Typed model / persistence (hard standard)

| Concern | Standard |
| --- | --- |
| Bound type | Always **`DateTime?`** on the typed DTO / entity / working model |
| Forbidden | **`DateOnly`**, `DateOnly?`, or binding the field to a date-only string property as the model type |
| Why | One persistence shape end-to-end; converting **from** `DateTime` (strip/ignore time) is easier than promoting a date-only value to datetime later |
| Date mode storage | Still a `DateTime`; control **normalizes time to midnight** (`00:00:00`, `DateTimeKind.Unspecified`) on every write |
| DateTime mode storage | `DateTime` with hour + minute (seconds cleared); `DateTimeKind.Unspecified` |
| Database | Prefer a datetime / datetime2 (nullable) column that matches the entity — do not use a date-only column for `BoDateField` bindings |
| Read-only display | Host may format a **short date** string for `BoFieldReadOnly` when the UX is date-only; that is display-only. Prefer **`BoDateDisplay.Format`** / **`FormatUtc`** with `Locale.FormatCulture` (+ timezone for UTC instants) — see [i18n.md](../foundations/i18n.md) |
| Backend Value (gallery) | Always shown as **date + time** (culture short date + 24-hour `HH:mm`) to prove the typed value is `DateTime?` even when `Mode` is Date |

Planning JSON: `control: "DateField"`; optional `mode: "Date"` \| `"DateTime"`. The generated property remains `DateTime?`.

### Value and locale

| Concern | Standard |
| --- | --- |
| Date mode | Calendar / typing collect a **date**; bound value is `DateTime` at midnight |
| DateTime mode | Date + hour/minute. **Hard standard: 24-hour clock** (display and picker) — hours **0–23** (e.g. 12, 13, 14); **never AM/PM**. Display via `BoDateDisplay` = culture short date + `HH:mm`. Panel time row: digit **hh** (0–23) · digit **mm** (0–60, clamp overshoot to 60; stored minute 0–59). No AM/PM select. No native `<input type="time">`. |
| Autocomplete | Main text input and DateTime hour/minute/`select` use `autocomplete="off"` — [Browser autocomplete](#browser-autocomplete-locked) |
| Locale | Format + calendar month/weekday names from `IBoLocaleService` / `bo-culture` (**en-CA** / **fr-CA**) — same family as other i18n |
| Typing | Parse culture-formatted input on blur / Enter; invalid input reverts to last good value |

### Chrome and picker

| Concern | Standard |
| --- | --- |
| Label gap / corners / focus | Same as Text Field / DDL: **`--bo-field-label-gap`**, **`--bo-radius-md`**, hover + **full-border** focus (`--bo-color-field-border-focus`), themed caret/selection on the text input, field fill |
| Placeholder color | Same as Text Field / Number Field: Fluent **`--colorNeutralForeground4`** (not `--bo-color-text-muted`) |
| Invalid border | Control edge only after validation attempt |
| Picker | Modern popover calendar: **fixed** placement (`boPopup` / `bo-popup.js`) so it overlays shell card / section overflow; rounded panel, soft elevation, tertiary/primary accents, today ring, selected primary fill |
| Month nav (Dark) | Prev/next arrow glyphs are **white** (`--bo-color-semantic-white`) on the nav chip so they stay visible |
| Affordances | Clear × + calendar toggle (same family as Drop-Down List clear/chevron) |

**Placement:** Direct child of `BoRow` inside a Section; participates in `BoValidationContext` / fail badges.

**Gallery reference:** Components Date Field — Parameters (Mandatory / Disabled / Mode = DateTime / Hide Editable) padded to **6** slots (`BoEmptyField`) + Preview (editable \| host-formatted read-only \| **Backend Value** as date+time).

These Date Field rules are **org standards** for every `BoDateField` usage.

## Number Field (`BoNumberField`)

**Display name:** Number Field.  
**Component:** `BoNumberField` in [breezeon-system-shared-ui](https://github.com/Breeze-On/breezeon-system-shared-ui).

Numeric entry with Text Field chrome. Public API is `Bo*` only; input uses Fluent text under the hood. Locale separators and currency/% affix placement come from `IBoLocaleService`.

| Parameter | Role |
| --- | --- |
| `Label` | Same chrome as Text Field (10px bold uppercase, field-label color) |
| `FieldKey` | Stable typed DTO / entity property identifier |
| `Value` / `ValueChanged` | `@bind-Value` to **`decimal?` only** (never `int` / `double` / string) |
| `IsInteger` | When true, blocks decimal point; scale is 0 |
| `NumberOfDecimals` | `int?` — meaningful when `!IsInteger`; default **0** when unset |
| `IsCurrency` / `CurrencyIsoCode` | Currency mode; approved ISO codes **CAD** / **USD** / **GBP** (internal catalog). `IsCurrency` and `IsPercent` are **mutually exclusive** |
| `IsPercent` | UI shows **0–100**; bound value is **entered ÷ 100** (e.g. 90 → `0.90m`). SSOT: [percentage-standard.md](percentage-standard.md) |
| `Alignment` | `BoNumberFieldAlignment`: `Left` / `Center` / `Right`; **default Left** outside grids (number / percent / currency). **Inside a grid column** (incl. cell editors): default / expected **Right** — set `Alignment=Right` (and column `Align=Right`) explicitly. Explicit overrides always allowed. No dense-comparison or runtime control-counting rules |
| `Required` / `Disabled` / `IsHidden` | Same deferred mandatory rules as Text Field (Disabled / hidden skip participation) |
| `Placeholder` | Optional; default resource **`Field_Number_Placeholder_Default`** ("Enter value"); **hidden when Disabled or ReadOnly** |
| `ReadOnly` | Not editable; **flat** display (no Fluent input chrome); no asterisk / required validation. Still uses **`BoNumberDisplay.Format`** with the same `IsCurrency` / `CurrencyIsoCode` / `IsPercent` / `IsInteger` / `NumberOfDecimals` / locale as the editable unfocused value |
| `AutoComplete` | HTML autocomplete token. **Default `"off"`** — see [Browser autocomplete](#browser-autocomplete-locked) |

### Typed model / persistence (hard standard)

| Concern | Standard |
| --- | --- |
| Bound type | Always **`decimal?`** on the typed DTO / entity / working model |
| Forbidden | Binding to `int` / `double` / string as the model type |
| Database (non-percent) | Prefer `decimal(36, N)` where **N = max(2, NumberOfDecimals)** — host owns SQL; library does not |
| Database (percent) | Prefer `decimal(36, N)` where **N = max(2, NumberOfDecimals + 2)** (÷100 needs two extra scale digits) — host owns SQL |
| Percent storage | Persist the **fractional** value (UI 90 → `0.90`). Never bind a UI percent (`90`) to `IsPercent` |
| Percent defaults / pre-pop | BD/requirements use **UI percent** (`20`); applied bind/persist value is **fraction** (`0.20`). Use `BoNumberDisplay.ToFraction` / `ToUiPercent` at any UI-scale boundary |
| Read-only display | Prefer **`BoNumberField` `ReadOnly=true`** with the **same** formatting parameters as the editable field. If using `BoFieldReadOnly`, host **must** format via `BoNumberDisplay.Format` with identical metadata — never ad-hoc `ToString` / invariant `"0"` / literal `%` |
| Backend Value (gallery) | Shows persisted `decimal?` (percent as fractional) |

**Percent SSOT:** [percentage-standard.md](percentage-standard.md) (Business Definition Rule, value-source parity, anti-patterns).

Planning JSON: `control: "NumberField"`; optional `isInteger`, `numberOfDecimals`, `isCurrency`, `currencyIsoCode`, `isPercent`, `alignment`, `hidden`. Planning docs and BD use **UI percent** only (`20` not `0.20`).

### Focus, blur, and validation

| Concern | Standard |
| --- | --- |
| Focus | Raw digits (+ `.` when decimals allowed); no thousand separators / affixes while editing; **native caret / selection** (same as Text Field — click places caret; drag / double-click / triple-click / Ctrl+A unchanged). Do **not** select-all on focus |
| Blur / unfocused | Culture number format (group separators + scale); currency symbol or `%` before/after per culture / catalog |
| Keystrokes | Non-numeric rejected; `IsInteger` blocks `.`; decimals clamped to `NumberOfDecimals` |
| Required | Asterisk immediate; red border + 10px error **after** validation attempt; live clear via `NotifyFieldChanged` |
| Percent range | Outside 0–100 (UI) uses the same deferred invalid chrome; keys `Validation_NumberPercentRange` / `Validation_NumberInvalid` |
| Currency catalog | Extend the **internal** `BoCurrencyCatalog` table in BreezeOn.UI when adding ISO codes (not a product-page concern) |

**Placement:** Direct child of `BoRow` inside a Section; participates in `BoValidationContext` / fail badges (`IBoValidatableField` + `IsInvalid`).

**Gallery reference:** Components Number Field — Parameters (Mandatory / Disabled / Hide Editable / Is Integer / Number of Decimals / Is Currency / Currency IsoCode / Is Percent / Alignment; pad to **6** slots per row) + Preview (editable \| host-formatted read-only \| **Backend Value** as persisted `decimal?`).

These Number Field rules are **org standards** for every `BoNumberField` usage.

## Button (`BoButton`) — moved

Buttons have a single source of truth: **[button.md](button.md)** — hierarchy (Primary / Secondary / Danger / Stealth / Icon-only), ordering, destructive guidance, Save / Discard, `BoIconButton`, and the **corner radius authority** (`--bo-button-radius`; see also [tokens.md § Corner radius](../foundations/tokens.md#corner-radius-tokens-current)). Parameters: [`public-component-api.md` § BoButton](https://github.com/Breeze-On/breezeon-system-shared-ui/blob/main/docs/public-component-api.md#bobutton). This file no longer restates button rules.
