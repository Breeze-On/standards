<!-- Classification: DEC; Scope: platform; Domain: Engineering; Capability: AdrProcess -->
# ADR-030: Business exclusion state lifecycle and rehydration

Status: Accepted

## Context

[ADR-029](ADR-029-validation-participation-and-navigate-to-first-failure.md) locks **validation non-participation** for business N/A (`IsHidden` or unmount + prune domain state) versus UI-presentation keep-alive (still validates). It does not define what happens to user-entered, cached, domain, or persistable values when content becomes business-excluded, nor what happens when that content becomes applicable again in the same session.

Without a platform lifecycle:

- Hosts treat exclusion as visibility and retain bound values under `IsHidden`.
- Soft-ignore in validators and partial prune leave orphan domain/persistable state.
- Same-session reactivation can resurrect prior user-entered or loaded values from cache.

Business exclusion must be a **state lifecycle transition**, not a visibility concern.

## Decision

### Platform ownership

**Business Exclusion Lifecycle is a platform-owned behavior. Current implementations may execute lifecycle transitions within host working-model services, but future shared lifecycle orchestration remains an approved evolution path.**

- Lifecycle **rules and governance** are platform-owned (this ADR + STANDARDS). Applications must **not** invent alternate exclusion semantics.
- Applications **declare** applicability conditions and **default initialization** behavior (Business Definitions / host configuration).
- Host/domain working-model services may **execute** the mandated transitions today — execution placement is not ownership of the rules.
- Shared UI owns layout + validation participation only. Flipping `IsHidden` must **not** auto-clear `@bind-Value`.
- Process Engine does **not** redefine exclusion semantics ([ADR-028](ADR-028-process-runtime-ownership-process-engine.md)).

### Exclude transition

When a field, section, row, item, or business object becomes excluded from the active business context:

1. Validation participation ends ([ADR-029](ADR-029-validation-participation-and-navigate-to-first-failure.md)).
2. Remove user-entered values from the **active working model** immediately.
3. Remove cached session state and domain state for that content.
4. Ensure the content does **not** contribute to **persistable state** prepared for the next Save.
5. Active-session behavior matches “never completed.”
6. Exclusion alone does **not** perform an automatic database update.

**Validation session cleanup (hard — same change set as exclude):**

When content becomes business-excluded, validation lifecycle state for that content is cleared **immediately** so it behaves as though it **never participated** in the current validation attempt/session:

| Must remove immediately | Detail |
| --- | --- |
| Validation participation | Already ended (step 1); fields must not remain registered as required/invalid contributors |
| Validation state | Domain / host validation results, attempt flags, and failure lists for that content |
| Validation chrome | Invalid borders, fail styling, and related UI chrome |
| Host `ErrorText` | Non-empty host error strings cleared; do not leave stale `IsInvalid` from prior ErrorText |
| Validation anchors | Anchors for that content removed or no longer navigable targets |
| Failure badges | Section / tab / panel-nav fail badges for that content cleared |
| Failed-group / failed-section indicators | Aggregated failure sets must not retain keys for excluded content |

Leaving chrome, `ErrorText`, anchors, or badges after exclusion is a lifecycle defect (same class as hide-but-retain values).

### Reactivate transition (same session)

When previously excluded content becomes applicable again:

- Do **not** restore prior user-entered values, prior loaded values, or previously excluded cached values.
- Rebuild via **default initialization** only (empty, BD `defaultValue`, generated, BD defaults, or factory-created defaults).
- Behaves exactly as first-time activation (**Reinitialized**).
- Starts from a **clean validation state** — no residual chrome, `ErrorText`, anchors, badges, or failed-group membership from the prior exclusion.

### Persisted-data lifecycle (edit existing records)

**Before Save**

- Existing persisted values remain unchanged in storage.
- Exclusion affects the active editing session only.
- Nothing is automatically modified in the database merely because content became business-excluded during editing.

**On Save**

- Business-excluded content must be removed from the persistable payload.
- That Save is authoritative for persisted state.
- Previously persisted values for excluded content are cleared / removed / nulled according to the application’s persistence model.

Hard rules: business-excluded content must not contribute to persistable state; Save is the point where persisted state is updated for exclusion; exclusion alone does not rewrite storage.

### Loaded-record behavior (same session)

If a record is loaded containing a value and that content subsequently becomes business-excluded during the current editing session:

- Remove the value from the active working model **immediately**.
- Do not retain it in session cache.
- Do not restore it if the content becomes applicable again later in the same session.
- Reactivation follows standard initialization exactly as first-time activation.

### Scenario coverage

Clear synchronously in the same change set as the applicability transition; on reactivate, default-initialize only — for single fields, groups/sections, business-excluded tab content (not keep-alive presentation), child collection items, dynamic grid rows, conditional business objects, and BD-driven `displayRules.visible: false`.

### Terminology

Active · Business-excluded · Reinitialized · Default initialization · User-entered state · Domain state · Persistable state — [glossary.md](../docs/glossary.md).

### Enforcement posture

**Immediate:** Business Exclusion Lifecycle Audit **and** Validation Lifecycle Audit in application bootstrap, UX PR review, review-governance, and planning/development agent gates. Refuse app-invented exclusion semantics, hide-but-retain, Save-without-pruning excluded content, reactivate-from-cache / restore-loaded-value patterns, and exclusion that leaves validation chrome / `ErrorText` / badges / anchors behind.

**Deferred (Future Validation):** automated CI detector for missing clear-on-exclude. Promote only after a low-false-positive detector exists. Future shared lifecycle orchestration may strengthen enforcement without changing semantics.

## Consequences

- STANDARDS document exclusion lifecycle beside ADR-029 validation participation; BD maps `displayRules.visible: false` to clear + default reinit (no new BD schema properties).
- Shared UI fields do **not** auto-clear on `IsHidden` — hosts must clear working model / validation session state on exclude (STANDARDS + this ADR are SSOT). Gallery has **no** business-exclusion lifecycle demo today ([public-component-api.md](https://github.com/Breeze-On/breezeon-system-shared-ui/blob/main/docs/public-component-api.md)).
- Product apps adopt via bootstrap/audit gates; must clear working model on exclude, clear validation session state (chrome / ErrorText / anchors / badges), and prune excluded content from Save payloads.
- ADR-029 remains the participation / navigability / navigate-to-first decision; this ADR owns exclusion **state** lifecycle (including validation session cleanup) and rehydration.

## Related

- [ADR-029](ADR-029-validation-participation-and-navigate-to-first-failure.md) — validation participation + navigate-to-first-failure
- [ADR-028](ADR-028-process-runtime-ownership-process-engine.md) — Process Runtime ownership (non-owner of exclusion semantics)
- [ADR-004](ADR-004-breezeon-ui-abstraction-layer.md) — Bo* UI contract
- SSOT: [forms.md](../docs/ui/controls/forms.md), [business-definitions.md](../docs/business-definitions.md), [glossary.md](../docs/glossary.md), [testing.md](../docs/testing.md), [application-bootstrap-checklist.md](../docs/application-bootstrap-checklist.md)
