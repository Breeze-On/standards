<!-- Classification: AA; Scope: platform; Domain: UI; Capability: Controls -->
# UI — Toggle (`BoToggle`)

Owner: UI

Presentation-only segmented toggle for mutually exclusive options. Related: [forms.md](forms.md), [motion.md](../foundations/motion.md) (selection travel + easing family shared with reorder), [overview.md](../overview.md), [dirty-state.md](../patterns/dirty-state.md).

**Library:** [breezeon-system-shared-ui](https://github.com/Breeze-On/breezeon-system-shared-ui) — `BoToggle`, `BoToggleItem` (`BreezeOn.UI.Inputs`). Gallery: Components → Other → Toggle.

**Choosing a control and the selection contract:** [selection-and-navigation.md](selection-and-navigation.md) — Tabs vs Toggle vs Panel Navigation vs Drop-Down decision matrix, Selection Authority Model (`ToggleRequested` is the platform intent pattern), keyboard / ARIA. **Complete parameter list:** [`public-component-api.md` § BoToggle](https://github.com/Breeze-On/breezeon-system-shared-ui/blob/main/docs/public-component-api.md#botoggle); the API table below is informative ([parameter-reference.md](parameter-reference.md)).

## Philosophy (locked)

`BoToggle` is a **pure UI component**.

| Does | Does not |
| --- | --- |
| Render options (required icon + label) | Know about Dirty State |
| Display host-provided `SelectedToggleKey` | Evaluate navigation / abandon rules |
| Raise **user intent** via `ToggleRequested` | Evaluate Save/Discard |
| Support keyboard Left/Right/Home/End | Commit selection internally |
| | Make business decisions |

This is **not** a Tab control and **not** a navigation control. Exactly one item is active as displayed by the host.

### Not a Value control (locked)

`BoToggle` is **not** a field control. **Do not** bind `Value` / `ValueChanged` / `@bind-Value` — those parameters do not exist and cause a **runtime** `InvalidOperationException`. Use **`SelectedToggleKey`** + **`ToggleRequested`** only.

**Mandatory copy-sources** for mode toggles: Process History (`BoProcessHistory`), Gallery → Components → Other → Toggle, and [Status Report](../patterns/status-report.md) Actions toggle. Field-like `Value` muscle memory is a known misuse — documentation alone is insufficient; Gallery + smoke + validation/analyzer guardrails apply for heavily reused shared components.

## API (locked)

| Parameter | Role |
| --- | --- |
| `Items` | `IReadOnlyList<BoToggleItem>` — **minimum 2**, unlimited maximum |
| `SelectedToggleKey` | Host-owned display of the active key (controlled; never mutated by BoToggle) |
| `ToggleRequested` | `EventCallback<string>` — intent when the user chooses a **different** key |
| `AriaLabel` | Optional radiogroup `aria-label` (omit when null/whitespace). **Not** mandatory — prefer setting when the group has no visible legend |
| `FieldKey`, `Class`, `Style` | Optional a11y / chrome |

### `BoToggleItem`

| Member | Role |
| --- | --- |
| `Key` | Stable id compared to `SelectedToggleKey` (ordinal ignore-case) |
| `Label` | Visible label (host-localized) |
| `IconContent` | **Required** leading icon (`BoIcon`) |

## Interaction

```text
User chooses Settings
  → BoToggle raises ToggleRequested("settings")
  → Host may run Dirty State / other guards
  → If allowed: host sets SelectedToggleKey = "settings"
  → If blocked: host leaves SelectedToggleKey unchanged
```

Gallery demos assign `SelectedToggleKey` directly in the handler. Product hosts with unsaved work **must** gate through Dirty State outside BoToggle.

Clicking the already-selected item is a no-op (no event).

## Visual

- Outer card container (border + elevation tokens)
- **Sliding selection pill** (`.bo-toggle__thumb`): primary fill + subtle elevation; geometry follows the host-owned selected item via shared **selection travel** (`bo-sliding-selection.js` / `boSlidingSelection` called directly from `BoToggle`). No optimistic movement on click — pill moves only after `SelectedToggleKey` updates. Duration / easing: shared `--bo-selection-travel-*` tokens (**240ms** / `cubic-bezier(0.2, 0.8, 0.2, 1)`); `--bo-toggle-thumb-duration` / `--bo-toggle-thumb-easing` are aliases — [motion.md](../foundations/motion.md)
- Selected label/icon: white foreground (`--bo-color-semantic-white`) for contrast on the pill; unselected hover/focus unchanged
- Icon + label vertically centered via flex (`align-items: center`); empty icon slot collapses
- Full-width friendly: equal flex segments
- Honor `prefers-reduced-motion` (pill relocates instantly)

## Host script

Hosts that render `BoToggle` (or `BoTabs`) must load `_content/BreezeOn.UI/js/bo-sliding-selection.js` (see [page-development.md](../page-development.md) § Host-script inventory). Without it, selected segments fall back to a static primary fill (no slide). Do **not** load a separate `bo-toggle.js`.

## Comfortable sizing

Optional root class **`bo-toggle--comfortable`**: increases per-option horizontal padding and minimum segment width so short labels (e.g. Feed / Table) are not compressed. Hosts apply via `Class="bo-toggle--comfortable"`. Default `BoToggle` sizing is unchanged.

Comfortable sets `width: 100%` of the **host slot**. Place the toggle in a **compact weighted `BoRow` slot** (EAC Translations / Process History pattern). Do **not** put a comfortable toggle inside a full-band flex wrapper that stretches it across an entire Actions section.

## Intended use

- Workspace mode switches (e.g. Values / Settings)
- Compact exclusive choices where Tabs would over-communicate navigation

Do **not** use for multi-page navigation (use `BoTabs` / `BoPanelNavigation`) — see the [decision matrix](selection-and-navigation.md#decision-matrix-tier-1-for-the-control-categories-tier-3-for-count-thresholds).
