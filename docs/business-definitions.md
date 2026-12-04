<!-- Classification: AA; Scope: platform; Domain: Engineering; Capability: BusinessDefinitions -->
# Business Definitions

Owner: Documentation

**Umbrella category** for authoritative business artifacts that define product structure and rules independent of temporary plans. **Version 1** of this initiative is **UI Business Definitions** only.

Related: [documentation.md](documentation.md) · [planning-and-development-agents.md](ai/planning-and-development-agents.md) · [review-governance.md](review-governance.md) · [domain-modeling.md](domain-modeling.md) · [percentage-standard.md](ui/controls/percentage-standard.md) · schema [`business-definitions/ui-business-definition.schema.json`](business-definitions/ui-business-definition.schema.json)

---

## Compliance and navigation

| Question | Answer |
| --- | --- |
| What is a UI Business Definition? | Permanent JSON artifact that is the **authoritative source of truth** for business-panel **hierarchy/structure**, **display behavior**, **labels**, **validation rules**, and **user-facing validation messages** ([Source of truth](#source-of-truth-ui-business-definitions)) |
| Where is the schema? | [`business-definitions/ui-business-definition.schema.json`](business-definitions/ui-business-definition.schema.json) |
| Who owns it? | STANDARDS owns this AA + schema; **product repos** own per-panel instances under `docs/business-definitions/`; SHARED-UI owns [platform-reserved process Codes](#platform-reserved-process-codes) |
| When required? | **New or changed hierarchy, structure, display behavior, labels, validation rules, or validation messages.** Hierarchy = Panel, Tab, Section, SubSection, Row, Field |
| Planning Agent responsibilities | [Agent responsibilities](#agent-responsibilities) · peer gate in [planning-and-development-agents.md](ai/planning-and-development-agents.md) |
| Development Agent responsibilities | Same-change-set updates; **Definition of Done** / **Completion Gating** — implementation is **not Done** until UI BD updates are complete ([Agent responsibilities](#agent-responsibilities)) |
| Review responsibilities | [Review](#agent-responsibilities) · [review-governance.md](review-governance.md) § UI Business Definition verification |
| Completion gating | [Completion gating](#completion-gating-hard-standard) · [documentation.md](documentation.md) § Definition of Done |

Thin index: [`business-definitions/README.md`](business-definitions/README.md).

---

## Source of truth (UI Business Definitions)

**UI Business Definitions are the authoritative source of truth for panel structure, hierarchy, field definitions, display behavior, labels, UI validation requirements, and user-facing validation messages.**

Plans, technical designs, and implementation must align to the UI Business Definition. If discrepancies are identified they must be treated as **findings** and resolved ([review-governance.md](review-governance.md)).

### Authority hierarchy

```text
UI Business Definition
→ Planning Documents
→ Technical Design
→ Implementation
```

| Artifact | Role |
| --- | --- |
| UI Business Definition | **Permanent** authoritative artifact |
| Planning documents | Temporary working artifacts |
| Technical design / implementation | Must follow the UI Business Definition |

Business decisions that affect UI hierarchy/structure, display behavior, labels, validation rules, or user-facing validation messages must ultimately reside in UI Business Definitions — not only in plans.

### Labels and messages vs resource libraries

UI BD `label` maps and domain `userFacingMessages` are the **business content SSOT** for business-panel hierarchy. Host application `.resx` / localizer libraries remain the **runtime localization transport** and **must match** the UI BD in the **same change set**. Do not treat Business Definitions as an i18n system, and do not leave BD and resources divergent.

Platform-universal validation chrome (e.g. generic `Validation_FieldRequired`) stays under UI standards ([page-development.md](ui/page-development.md)). **Domain-specific** user-facing validation messages for business panels are documented in the UI BD.

---

## Artifact types

| Type | Status |
| --- | --- |
| **UI Business Definition** | **V1 — implemented** (this document + schema) |
| Workflow Business Definitions | Future — not in scope |
| DB Mapping Business Definitions | Future — not in scope |
| Reporting Business Definitions | Future — not in scope |

No future artifact type is assumed or implemented as part of V1. Keep **Business Definitions** as the umbrella so later families can organize under the same governance without redesign.

---

## UI Business Definition — scope boundary

Do **not** use vague phrases such as “UI-facing business rules.” Use the lists below.

### Included

- Panels, Tabs, Sections, SubSections, Rows, Fields (hierarchy)
- Labels (mutable; mapped to Codes)
- Display behavior (visibility; hidden/displayed; editable/read-only; mandatory state; conditional visibility/editability; business display rules)
- Display formatting and display order
- Lookup configuration
- UI validation rules
- User-facing validation messages

### Excluded

- Workflow behavior
- Persistence
- Database mappings
- Status transitions
- Business stamps
- Approval routing
- Notifications
- Automation

UI BD JSON must **not** carry `persistence`, `autoPopulation` / stamp cascades, or other excluded concerns. Optional `businessNotes` and `crossFieldValidation` descriptions may state **UI/business validation requirements** (what must be true for Save/Submit validity). They must **not** document who owns stamping, persistence columns, or workflow. Saying a resolution mechanism is “outside UI BD scope” is allowed without naming stamp/persist as BD concerns.

**Not** UI chrome `BoPanelHost` / workspace panels ([ui/layout/panels.md](ui/layout/panels.md)). Business panels are process/application structure panels (e.g. `PanelInitiation`).

---

## Hierarchy (hard standard)

```text
Panel
→ Tab
→ Section
→ SubSection
→ Row
→ Field
```

Omit a level only when that level is not used structurally. Do **not** invent alternate hierarchies.

### Stable hierarchy Codes (hard standard)

Every hierarchy node **must** have a stable Code:

| Level | Code property |
| --- | --- |
| Panel | `panelCode` |
| Tab | `tabCode` |
| Section | `sectionCode` |
| SubSection | `subSectionCode` |
| Row | `rowCode` |
| Field | `fieldCode` |

Codes are **authoritative identity**. Labels are **presentation only** and **must never** be used as identity. Future label changes must **not** require Code changes.

### Semantic Code convention (hard standard)

Do **not** derive Codes from labels.

**Forbidden** (examples of label-shaped identity): `GeneralInformation`, `RequestDetails`, `AdditionalInformation`, `InvoiceDetails`, and kebab equivalents used as identity (`general-information`, `request-details`, …).

**Required** pattern (prefixes may be refined here; principles are mandatory):

| Level | Pattern | Example |
| --- | --- | --- |
| Tab | `TAB-{nnn}` | `TAB-001` |
| Section | `SEC-{nnn}` | `SEC-001` |
| SubSection | `SUBSEC-{nnn}` | `SUBSEC-001` |
| Row | `ROW-{nnn}` | `ROW-001` |
| Field | `FIELD-{nnn}` | `FIELD-001` |

Principles: **stable**, **label-independent**, **implementation-independent**, **never renamed because a label changes**.

**Panel codes** use locked process-panel identities where applicable (e.g. `PanelInitiation`, `PanelBase`, `Panel1`…) — these are panel identities, not display labels. The New Request label may change; `PanelInitiation` does not.

### Platform-reserved process Codes

SHARED-UI owns these stable strings for cross-app process chrome (implementation keys **must** match):

| Code | Label (current) | Constant |
| --- | --- | --- |
| `TAB-001` | Request Details | `BoProcessViewRoute.RequestDetailsTabKey` (alias `GeneralInformationTabKey`) |
| `TAB-002` | Process History | `BoProcessViewRoute.ProcessHistoryTabKey` |
| `TAB-003` | Additional Information | `BoProcessHistoryCommentsDefaults.TabKey` |
| `TAB-004` | Summary | `BoProcessViewRoute.SummaryTabKey` (first + default tab) |
| `SEC-001` | Process Request | `BoProcessRequestDefaults.SectionKey` |
| `SEC-002` | Additional Information (comments section) | `BoProcessHistoryCommentsDefaults.SectionKey` |
| `SEC-SUMMARY-TASKS` | Open Tasks | `BoProcessViewSummaryDefaults.OpenTasksSectionKey` (platform-owned) |
| `SEC-SUMMARY-HISTORY` | Process History (Summary Mode) | `BoProcessViewSummaryDefaults.ProcessHistorySectionKey` (platform-owned) |
| `FIELD-PHC-001` | Comments (process history action comments) | `BoProcessHistoryCommentsDefaults.FieldKey` |

Application panels assign further `SEC-*` / `ROW-*` / `FIELD-*` Codes within their UI BD without colliding with the reserved set above where those nodes are shared. Apps must not reuse `SEC-SUMMARY-TASKS` / `SEC-SUMMARY-HISTORY` for app content.

### Process View Summary composition compliance

Every application **Process View** UI BD **must define the Summary composition** (`TAB-004`) — [process-view.md § Summary tab](ui/patterns/process-view.md#summary-tab-locked). A Process View UI BD without it is **incomplete** (not Done).

The Summary definition must:

- Identify **app-specific content** in the LEFT slot (section Codes + labels), including **key fields** and any **KPI / score sections**.
- Reference the platform-reserved regions `SEC-SUMMARY-TASKS` (Open Tasks) and `SEC-SUMMARY-HISTORY` (Process History, Summary Mode) without renaming or repurposing them.
- **Declare empty regions intentionally** (e.g. an app slot with no content yet) — never omit them silently.
- Keep mandatory tab order Summary (`TAB-004`) → Request Details (`TAB-001`) → Process History (`TAB-002`).

### Label mapping (hard standard)

Every hierarchy node contains **both**:

- Stable Code (identity)
- Current Label (mutable metadata; `en-CA` required)

Example: Code `SEC-003` + Label `Request Details`. If the label later becomes `Invoice Information`, the Code remains `SEC-003`.

### Label Governance (hard standard)

Any **user-visible label** change for Panels, Tabs, Sections, SubSections, Rows, or Fields **must** update the corresponding UI BD `label` map in the **same change set**. Codes must **not** change because a label changed.

**Completion Gating / Definition of Done:** implementation is **not Done** until the UI Business Definition label update is complete in the **same change set**. Review verifies BD labels match implemented UI ([review-governance.md](review-governance.md)).

### Display Behavior Governance (hard standard)

Display behavior is **first-class governed UI BD content** (same standing as labels and validation messages). It includes visibility; hidden/displayed state; editable/read-only state; mandatory state; conditional visibility; conditional editability; and business display rules — expressed via `displayRules` and related UI BD fields (no separate governance framework).

Any change to display behavior for business-panel hierarchy **must** update the corresponding UI BD in the **same change set**.

**Completion Gating / Definition of Done:** implementation is **not Done** until UI Business Definition display-behavior updates are complete in the **same change set**.

---

## Display rules vs validation rules (hard standard)

Represent **separately**. Do not conflate.

### `displayRules`

- `visible` / hidden via `visible: false`
- `readOnly`
- `disabled`
- `displayFormat` (e.g. `description`, `code-description`) — lookup formats only
- `displayOrder`
- `hideControlLabel` (when the section/subsection title carries the label)
- `isPercent` / `numberOfDecimals` / `isInteger` — number / percent / currency display metadata (see [Percentage fields](#percentage-fields-hard-standard))

### `validationRules`

- `required`
- `maxLength` / `minLength`
- `allowedValues`
- `completeRow` (grid)
- `crossFieldValidation` (describe UI/business validity requirements only — not stamp/persist/workflow ownership). For percent totals, word as **UI percents sum to 100** (never “sum to 1.0” in BD text). Cross-field / aggregate blockers prefer a navigable **`ValidationAnchorKey`** at runtime; use `FieldKey` only when a specific editable field owns the failure — never invent fake field ownership ([ADR-029](../decisions/ADR-029-validation-participation-and-navigate-to-first-failure.md) · [forms.md § Navigable blocking validation](ui/controls/forms.md#navigable-blocking-validation-locked)). Runtime hosts run these as **Phase B** only after mandatory/structural Phase A — [forms.md § Multi-layer validation](ui/controls/forms.md#multi-layer-validation--shared-ui--domain-locked)
- `userFacingMessages` (stable message keys and/or default text; aggregate / Phase B messages are first-class toast/chrome copy when the domain result is exclusively those keys)

### Visibility × required (runtime mapping)

`validationRules.required: true` with business `displayRules.visible: false` means the field is **non-participating while hidden** (map to field `IsHidden` or unmount + prune) — not “required but invisible.” UI-presentation hide (inactive tab/panel) must **not** use field `IsHidden`; keep-alive fields still validate. SSOT: [forms.md](ui/controls/forms.md#validation-participation--business-vs-ui-hidden-locked).

### Visibility × business exclusion lifecycle (runtime mapping)

Business `displayRules.visible: false` (or equivalent conditional applicability) maps to the **Business Exclusion Lifecycle** ([ADR-030](../decisions/ADR-030-business-exclusion-state-lifecycle.md) · [forms.md](ui/controls/forms.md#business-exclusion-state-lifecycle-locked)):

- Not “hide but keep.” Clear working/domain/session-cache state for that content immediately.
- On same-session reactivation, apply **default initialization** only (`defaultValue` / factory / empty) — never restore prior user-entered, loaded, or cached excluded values.
- Applications **declare** applicability and defaults here; they must not invent alternate exclusion semantics. Platform owns the lifecycle rules; hosts may execute transitions in working-model services until shared orchestration exists.
- Save is when storage updates: excluded content must be absent from the persistable payload; exclusion alone does not rewrite the database.

No new BD schema properties for this lifecycle.

### Percentage fields (hard standard)

**Business Definition Rule:** Business Definitions, planning documents, business requirements, and `defaultValue` definitions **must always** express percentages using **business/UI language**.

| Correct in BD / plans / requirements / `defaultValue` | Meaning |
| --- | --- |
| `20` | 20% |
| `100` | 100% |
| `5` | 5% |

**Forbidden** in those layers: `0.20`, `1.00`, `0.05` (implementation/persistence only).

Use `controlIntent: "number-percent"` (and/or `displayRules.isPercent: true`). Persistence remains **out of** BD JSON; the **bind contract** is mandatory for implementation: convert UI percent → fraction before `BoNumberField` `IsPercent` / SQL (`20` → `0.20`). SSOT: [percentage-standard.md](ui/controls/percentage-standard.md).

### Validation Message Governance (hard standard)

`userFacingMessages` are **first-class business documentation** in the UI BD.

Any change to user-facing validation message text or keys for business-panel validation **must** update the UI BD in the **same change set**. Align implementation resources to the BD messages in that same change set.

Domain messages belong in the UI BD. Platform-universal chrome messages do not, unless the application overrode them as domain copy.

**Completion Gating / Definition of Done:** implementation is **not Done** until UI Business Definition validation-message updates are complete in the **same change set**.

---

## File location and naming

| Concern | Rule |
| --- | --- |
| Owner | Product application repository |
| Folder | `docs/business-definitions/` |
| File name | `{ApplicationCode}.panel-{PanelCode}.ui-business-definition.json` |
| Example | `INV.panel-PanelInitiation.ui-business-definition.json` |

`ApplicationCode` = short app `Code` (e.g. `INV`), not `UniqueCode`.

STANDARDS owns this AA and [`business-definitions/ui-business-definition.schema.json`](business-definitions/ui-business-definition.schema.json). Instances live in product repos.

### Tagging

Artifacts in this area are **Business Definitions**. UI BD instances use:

```json
"kind": "breezeon.ui-business-definition",
"schemaVersion": "1.1"
```

Instances authored against schema **1.0** remain valid for additive 1.1 properties when they omit the new optional fields. Prefer **`1.1`** for new or percent-bearing panels.

---

## Schema versioning

`schemaVersion` is **mandatory** (string semver).

| Change | Version bump |
| --- | --- |
| Incompatible shape / meaning | **major** |
| Additive optional properties | **minor** |
| Clarifications / descriptions only | **patch** |

Current schema version: **`1.1`** (adds `number-percent` `controlIntent`, percent-oriented `defaultValue` documentation, and `displayRules.isPercent` / `numberOfDecimals` / `isInteger`).

---

## JSON shape (normative)

See [`business-definitions/ui-business-definition.schema.json`](business-definitions/ui-business-definition.schema.json). Every node: Code + `label`. Fields carry `controlIntent` (including **`number-percent`**), optional `lookup`, `defaultValue` (**UI percent** for percent fields — never fractional), `displayRules`, `validationRules`, optional `businessNotes`. Optional `binding.fieldKey` records the Bo component `FieldKey` when it must match a typed model property name for validation wiring — that binding key is **not** hierarchy identity; hierarchy identity is always `fieldCode`.

---

## Agent responsibilities

### Planning Agents

- Create a UI Business Definition when a new business panel is introduced.
- Update the UI Business Definition when hierarchy/structure, display behavior, labels, validation rules, or validation messages change.
- Assign **semantic** Codes (never label-derived).
- Identify UI BD impacts in plans and include UI BD work in implementation plans.
- For UI-structure plans: peer gate — Codes + label maps + display behavior + `displayRules` / `validationRules` (including `userFacingMessages`) documented before Build Locally.

### Implementation (Development) Agents

- Update UI Business Definitions in the **same change set** as implementation.
- Keep implemented UI aligned with the UI BD (hierarchy, Codes, labels, display behavior, validation rules, validation messages).
- **Definition of Done / Completion Gating:** implementation is **not Done** when required UI BDs are missing or outdated, or when hierarchy/labels/display behavior/validation rules/validation messages drift from the BD.

### Review

Verify:

- UI implementation matches the UI Business Definition.
- UI Business Definition reflects current implemented behavior.
- Missing or outdated UI BDs → findings.
- Label text ≠ BD label; display behavior ≠ BD `displayRules`; validation messages ≠ BD `userFacingMessages` → findings.
- Label-derived Codes, or Codes renamed because a label changed → findings.
- Display rules conflated with validation rules → findings.

SSOT finding shape: [review-governance.md](review-governance.md).

---

## Completion gating (hard standard)

Any change affecting **hierarchy** (panels, tabs, sections, sub-sections, rows, fields), **structure**, **labels**, **display behavior**, **validation rules**, or **user-facing validation messages** is incomplete until the corresponding UI Business Definition artifact is updated in the **same change set**.

**Definition of Done:** implementation is **not Done** if required UI Business Definitions are missing or outdated.

Also listed under [documentation.md](documentation.md) § Definition of Done.

---

## Retroactive adoption

Existing implementations must use the semantic hierarchy Code standard. Label-derived TabKey / SectionKey (and BD Codes) are not permitted to coexist as a second strategy.

Minimum remediation scope for V1 adoption: **EAC**, **INV**, **SYSTEM-SHARED-UI** (process platform keys + product panel keys), plus STANDARDS examples/docs that taught label-shaped hierarchy identity.

---

## Ownership

| Artifact | Owner |
| --- | --- |
| This AA + JSON Schema | STANDARDS (Documentation) |
| Per-panel UI BD JSON | Owning product application repository |
| Platform-reserved process Codes | SHARED-UI (`BreezeOn.UI.Process`) |
