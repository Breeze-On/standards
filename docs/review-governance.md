<!-- Classification: AA; Scope: platform; Domain: Engineering; Capability: ReviewGovernance -->
# Review governance — owner-oriented findings

Owner: Architecture

**Mandatory** format when a BreezeOn review raises findings (ad-hoc architecture, domain, code, or application reviews). This is a finding-shape SSOT — **not** authorization for recurring documentation review programs, standing roadmaps, or permanent review corpora.

**Objective:** Optimize reviews for **owner decision-making and implementation clarity**, not audit-style evidence collection alone. The product owner must never have to interpret reviewer intent.

---

## What every review must answer

For each finding, the report must make these questions unnecessary for the owner to reverse-engineer:

1. What exactly should be done?
2. Is implementation required?
3. Is a documentation-only change sufficient?
4. Is an architectural decision required?
5. Can the implementation proceed autonomously?
6. Should the finding be deferred as Future Validation?
7. Should the finding be rejected?

Every finding therefore states an explicit **Recommended Action** and **Expected Outcome**.

---

## Mandatory finding fields

Every finding (all severities) **must** include:

| Field | Requirement |
| --- | --- |
| **Problem** | Plain-English explanation suitable for a solution owner |
| **Evidence** | Concise supporting evidence (paths + short claims) |
| **Recommended Action** | **One** concrete recommendation — not vague |
| **Scope** | Exactly one value from the Scope list below |
| **Owner Decision Required?** | **Yes** (with the exact approval question) or **No** (why the team may proceed) |
| **Reviewer Recommendation** | Exactly one: Implement · Defer · Future Validation · Reject |
| **Expected Outcome** | What the ecosystem looks like after the recommendation is completed |

### Scope (exactly one)

- Documentation Only
- Documentation + Minor Implementation
- Documentation + Major Implementation
- Architecture Decision Required
- Future Validation Only
- Reject Finding

### Recommended Action examples

Correct contradictory documentation · Add explicit exception documentation · Clarify platform versus application ownership · Update an ADR · Implement validation · Future validation only · Architecture decision required · No action required

---

## Completeness gate

A review report is **not complete** unless:

- Every finding includes all mandatory fields above.
- The report ends with an **Executive Summary** (below).

Evidence-only tables without Recommended Action / Scope / Owner Decision / Reviewer Recommendation / Expected Outcome are **incomplete**.

---

## Session & Cache Audit verification

When the change set introduces or changes runtime state containers, caches, TTL, storage location, or scope ownership; Application Context bootstrap / AE usage as state; Working Data / dirty / multi-tab / F5 / logout runtime behavior; or startup phase ordering relative to auth / authz / AE, verify:

| Check | If missing → |
| --- | --- |
| State ownership declared; cache treated as owned state (not a parallel architecture) | Session & Cache finding |
| Scope closed-set only (Platform / Application / Browser / Browser Tab / Page); AE not a scope | Session & Cache finding |
| Storage closed-set only (URL / Browser Memory / Session Storage / Local Storage / Database) | Session & Cache finding |
| Working Data is Browser Tab–scoped; not a data cache; lost on F5/logout | Session & Cache finding |
| Application Context is Browser Tab metadata — not Session Scope / layer / security boundary | Session & Cache finding |
| URL state survives refresh; non-URL page state does not unless explicitly designed | Session & Cache finding |
| Tabs independent (auth cookie shared at Browser Scope is the exception) | Session & Cache finding |
| Logout clears session/working state; does not clear User Preferences | Session & Cache finding |
| Every cache has approved-scope owner; expiration lifecycle-driven; invalidation event-driven (challenge time-only) | Session & Cache finding |
| Topic 9: no product EAC query-result caches; ADR-020 is not a Topic 9 waiver | Session & Cache finding |
| Auth at Platform Init; authz at Page Init (beyond peer-allowed warm/recheck) | Session & Cache finding |
| Startup milestones instrumented before numeric performance targets | Session & Cache finding |

SSOT: [session-and-cache/](../architecture/session-and-cache/README.md) · [ADR-033](../decisions/ADR-033-session-and-cache-architecture.md) · [application-bootstrap-checklist.md](application-bootstrap-checklist.md) § Session & Cache Audit.

## Validation UX Audit verification

When the change set touches form Submit, mandatory fields, domain validators, or initiation/progression flows, verify:

| Check | If missing → |
| --- | --- |
| Business-hidden fields do not participate in validation | Validation UX finding |
| UI-hidden fields continue to participate in validation | Validation UX finding |
| Failed submit navigates to the first blocking error (smooth scroll) | Validation UX finding |
| Mandatory progression test exists / updated | Validation UX finding |
| All blocking domain errors resolve to navigable `FieldKey` or `ValidationAnchorKey` | Validation UX finding |
| Empty-required uses universal `Validation_FieldRequired` (no label-specific required `ErrorText`) | Validation UX finding |
| Validation chrome clears live after correction | Validation UX finding |
| `ReadOnly` fields do not show field-level validation messages | Validation UX finding |
| Aggregate / cross-field failures prefer `ValidationAnchorKey` (no fake FieldKey) | Validation UX finding |

SSOT: [forms.md](ui/controls/forms.md) · [ADR-029](../decisions/ADR-029-validation-participation-and-navigate-to-first-failure.md) · [application-bootstrap-checklist.md](application-bootstrap-checklist.md) § Validation UX Audit.

## Validation Lifecycle Audit verification

When the change set touches form Submit, domain validators, business exclusion, or initiation/progression flows, verify:

| Check | If missing → |
| --- | --- |
| Error appears when validation fails | Validation Lifecycle finding |
| Error clears immediately when the condition is resolved | Validation Lifecycle finding |
| Business exclusion removes validation state (chrome / ErrorText / anchors / badges) | Validation Lifecycle finding |
| Reinitialization starts from a clean validation state | Validation Lifecycle finding |
| Read-only controls never display validation messages | Validation Lifecycle finding |
| All blocking validation errors are navigable | Validation Lifecycle finding |
| Required-field validation uses platform generic “This field is required” | Validation Lifecycle finding |
| No field-label-specific required messages | Validation Lifecycle finding |

SSOT: [forms.md](ui/controls/forms.md) § Platform standards · [application-bootstrap-checklist.md](application-bootstrap-checklist.md) § Validation Lifecycle Audit · [ADR-029](../decisions/ADR-029-validation-participation-and-navigate-to-first-failure.md) · [ADR-030](../decisions/ADR-030-business-exclusion-state-lifecycle.md).

## Business Exclusion Lifecycle Audit verification

When the change set touches conditional business exclusion / N/A applicability, hide-driven domain state, or Save mapping for excluded content, verify:

| Check | If missing → |
| --- | --- |
| Platform exclusion semantics followed (no app-invented alternate lifecycle) | Business exclusion finding |
| Working/domain/session state cleared immediately on exclude | Business exclusion finding |
| Validation session state cleared immediately on exclude | Business exclusion finding / Validation Lifecycle finding |
| Same-session reactivation uses default initialization only (no user/loaded/cache restore) | Business exclusion finding |
| Mid-edit exclusion does not rewrite storage before Save | Business exclusion finding |
| Save omit/clear/null excluded content from persistable payload | Business exclusion finding |
| Loaded-record mid-session exclude clears working model; reactivation does not restore loaded values | Business exclusion finding |
| Exclusion lifecycle tests exist / updated | Business exclusion finding |

SSOT: [forms.md](ui/controls/forms.md#business-exclusion-state-lifecycle-locked) · [ADR-030](../decisions/ADR-030-business-exclusion-state-lifecycle.md) · [application-bootstrap-checklist.md](application-bootstrap-checklist.md) § Business Exclusion Lifecycle Audit · [testing.md](testing.md).

## UI Business Definition verification

When a review covers business panel UI (structure, display, or UI validation), verify:

| Check | Finding if failed |
| --- | --- |
| UI implementation matches the UI Business Definition | Drift finding |
| UI Business Definition reflects current implemented behavior | Outdated BD finding |
| Required UI BD artifact exists | Missing BD finding |
| Hierarchy Codes are semantic (`TAB-*` / `SEC-*` / `SUBSEC-*` / `ROW-*` / `FIELD-*`) — not label-derived | Label-derived Code finding |
| Codes were not renamed solely because a label changed | Identity churn finding |
| Implemented labels match BD `label` maps | Label drift finding |
| Display behavior matches BD `displayRules` (visibility, editability, mandatory/conditional rules) | Display behavior drift finding |
| User-facing validation messages match BD `userFacingMessages` | Validation message drift finding |
| `displayRules` and `validationRules` are separated (not conflated) | Schema conflation finding |
| Percent BD/plan/`defaultValue` figures use **UI percent** only (`20` not `0.20`) | Percent Business Definition Rule finding |
| Percent `BoNumberField` / aggregate binds use **fraction**; no UI-percent raw bind or `* 100` into `IsPercent`; no ad-hoc `%` formatting | Percent bind / formatting finding |

SSOT: [business-definitions.md](business-definitions.md) · [percentage-standard.md](ui/controls/percentage-standard.md). Discrepancies between plans/implementation and the UI BD are **findings** and must be resolved. **Completion Gating:** implementation is **not Done** until UI BD updates for hierarchy, labels, display behavior, validation rules, and validation messages are complete in the **same change set**.

## Process View compliance (architecture / UX review)

When a product application includes (or should include) Process View — **default unless requirements explicitly exclude it** — verify:

| Check | Finding if failed |
| --- | --- |
| Process View present (or explicit exclusion documented) | Missing mandatory Process View finding |
| Header, Subtitle, Context Cards, Summary, Request Details, Process History reviewed | Incomplete Process View review finding |
| Summary first/default; LEFT app slot + platform Open Tasks (`SEC-SUMMARY-TASKS`) + Process History Summary Mode (`SEC-SUMMARY-HISTORY`); Process View UI BD defines Summary composition | Missing/unapproved Summary deviation = platform compliance failure; BD without Summary = incomplete |
| Context Cards **non-empty**; Status first (`Globe`); preferred Status + 3 | Context Cards compliance failure (zero cards is not stylistic) |
| People / lookups use `BoFieldReadOnly` + shared resolve; lookups BD `displayFormat`; people DisplayName only via `BoPeopleDisplay` on fields + Context Cards (no email unless requirements explicitly deviate; no People Picker on Process View; no raw GUID as primary label) | Process View people/lookup display finding |
| Numeric fields Left outside grids / Right inside grid columns | Number alignment finding |
| Every Process View section (including grid wrappers) is `IsCollapsible="true"` (default Expanded) | Process View section collapse finding |
| Nested panel nav: outer Main (no ArrowSplit) + `Layout=Content` + Left `BoSectionSub` Navigation + ArrowSplit + Fill topic Subs; no peer Mains / bare nav; Fill not clipped | Process View panel workspace finding |

SSOT: [process-view.md](ui/patterns/process-view.md) · [panels.md](ui/layout/panels.md) · [forms.md](ui/controls/forms.md) · [application-bootstrap-checklist.md](application-bootstrap-checklist.md).

---

## Executive Summary (required)

Every review report must end with:

### Implement Now

Findings recommended for immediate implementation.

### Future Validation

Findings that are valid but must not trigger current work.

### Owner Decision Required

Findings requiring explicit architectural or business approval (include the decision question).

### Potentially Overstated / Recheck

Findings where remediation is unclear, impact is uncertain, or additional verification is recommended before implementation.

### Recommended Disposition

Exactly one concise recommendation:

- Close review and implement approved findings
- Close review and defer findings
- Re-review specific findings only
- Hold open pending owner decision

---

## Severity model

| Severity | Meaning |
| --- | --- |
| **Critical** | Blocks safe addition of another BreezeOn application or creates severe security/data-integrity risk if left unaddressed |
| **Major** | Material architectural or business-model weakness; high cost if a second app inherits it |
| **Medium** | Real risk or contradiction that should be fixed before scale, but not an immediate blocker |
| **Minor** / **Observation** | Record only; **no remediation recommendation** |

Only Critical, Major, and Medium produce remediation recommendations (Reviewer Recommendation **Implement**, or Architecture Decision Required via Scope). Minor / Observation still use the mandatory fields; Recommended Action is often **No action required**, and Reviewer Recommendation is typically **Defer**, **Future Validation**, or **Reject**.

### Approval decision values

Exactly one per review report when an approval decision is recorded:

| Decision | Meaning |
| --- | --- |
| **Approved** | No Critical/Major open; Medium items accepted as deferred with owners/dates or waived with rationale; Future Validation listed explicitly |
| **Approved with Improvements** | Critical none; Major/Medium remediations accepted and scheduled |
| **Needs Rework** | Critical open, or Major findings that invalidate proceeding until rewritten/re-decided |

Do **not** redefine severity or approval values in product plans.

---

## Closed review-report lifecycle

Review reports are temporary plan artifacts.

After a review reaches **Approved** or **Approved with Improvements** (with remediations closed or explicitly deferred):

1. Promote lasting decisions into permanent AA/OPS/DEC/ENT docs in the same remediation change sets.
2. **Prefer delete** the closed report once knowledge is transferred. Keep under `docs/plans/implemented/` (`Classification: H`) only when retention is explicitly justified.
3. Do **not** leave Closed review reports in `in-progress/` indefinitely.
4. Do **not** invent standing content-review roadmaps or retain closed review corpora as long-term inventory.
5. Re-open only with **new evidence** (code/schema change that breaks docs; later AA contradiction; material incident; new app scope change; Critical security finding).

---

## Templates

Finding-bearing reviews may use a short product-local draft under `docs/plans/in-progress/` while open. Any template **must** mirror this SSOT’s finding fields and Executive Summary buckets. Do not maintain a permanent org review-report template library for its own sake.
