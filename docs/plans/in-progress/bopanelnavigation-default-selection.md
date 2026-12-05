<!-- Classification: P; Scope: platform; Domain: Engineering; Capability: SharedUiNavigation -->
# BoPanelNavigation — default selection (STANDARDS follow-up)

Status: recommendation (not yet enforced in Shared UI)
Origin: Identified during QCR Process-View Topic Details workspace review (application host implements first-item default locally; framework ownership remains open).

## Problem

Hosts that compose `BoPanelNavigation` + `BoKeepAlivePanels` can briefly or persistently show an empty Fill pane when:

- `SelectedItem` is null/empty while `Items` is non-empty
- The bound selected key is removed from `Items` (stale selection)

Partial mitigation already exists in Shared UI (`EnsureDefaultSelected` selects the first item once when `SelectedItem` is blank), but:

- It does not re-coerce when the current selection becomes unavailable (stale key still in `SelectedItem`)
- When the first pass has no items, `_defaultApplied` stays false so a later non-empty pass can still default — the remaining gap is stale/unavailable selection, not empty-first lockout
- Behavior is not documented as a platform contract in STANDARDS

## Required framework behavior (target)

When navigation items exist:

1. **No explicit selection** → automatically select the first available item and display the first associated keep-alive panel.
2. **Never** render an empty navigation workspace while valid items exist.
3. **Selected item unavailable** → automatically select the next available item (prefer next by list order; if none after, previous / first).
4. Behavior is **framework-driven** and consistent across all applications (not per-host inventiveness).

## UX rationale

- Predictable entry: users always land on concrete content.
- Avoids blank Fill panes that look like defects.
- Resilient when item sets change (filter, delete, async hydrate).
- Aligns with workspace navigation expectations in `panels.md` / `selection-and-navigation.md` / Gallery Other / EAC Steps.

## Recommended Shared UI implementation approach

1. Centralize coercion in `BoPanelNavigation` (and/or a shared helper used with `BoKeepAlivePanels`):
   - On `OnParametersSet` (and when `Items` identity/content changes): if `Items` non-empty and (`SelectedItem` null/whitespace **or** not in `Items`), set `SelectedItem` to the resolved fallback key and invoke `SelectedItemChanged`.
2. Define fallback order: first item when empty; when stale, next after prior index, else previous, else first.
3. Keep `TryActivateGroupAsync` authoritative for navigate-to-failure (do not fight explicit activation).
4. Document in STANDARDS (`selection-and-navigation.md`, `panels.md`) and Shared UI `public-component-api.md`.
5. Gallery Other: assert first item selected on load without host pre-seeding (regression).

## Backward compatibility

- Hosts that already bind the first item remain valid (no-op when selection already in `Items`).
- Hosts that intentionally relied on an empty Fill with non-empty nav are non-compliant and must migrate (document as breaking clarification).
- Two-way bind hosts must tolerate an extra `SelectedItemChanged` on first render / item-set change (same class of event as today’s `EnsureDefaultSelected`).

## Potential impacts to existing consumers

| Consumer | Impact |
| --- | --- |
| EAC App Configuration (Steps/Options/Roles) | Low if keys always seeded; verify async load race |
| EAC Data Entities | Verify entity list hydrate + selection |
| Shared UI Gallery Other | Should become the canonical demo of framework default |
| Future Process Views (e.g. QCR Topic Details) | Can drop host-only first-item seeding once framework enforces |

## Out of scope for originating QCR change set

- No Shared UI code changes in the QCR touch-up PR.
- QCR Process View hosts first Review Topic selection until this recommendation is implemented and released.

## Acceptance (when implemented)

- [ ] STANDARDS docs updated (current reality).
- [ ] Shared UI coerces default + unavailable fallback.
- [ ] Gallery / unit coverage for empty selection and stale selection.
- [ ] EAC smoke: App Config Steps + Data Entities still select correctly.
