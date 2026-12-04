<!-- Classification: AA; Scope: platform; Domain: UI; Capability: Foundations -->
# UI — Motion

Owner: UI

Platform motion language for BreezeOn shared UI. Current reality only. Implementation: [breezeon-system-shared-ui](https://github.com/Breeze-On/breezeon-system-shared-ui) (`breezeon-ui.css`, control JS). Related: [tokens.md](tokens.md), [toggle.md](../controls/toggle.md), [shell.md](../shell/shell.md) (header tabs), [navigation-motion.md](../shell/navigation-motion.md) (route / AE transitions), [shuffle-card-grid.md](../controls/shuffle-card-grid.md), [overview.md](../overview.md).

## Philosophy (locked)

- Prefer **CSS transitions** and existing engine FLIP (e.g. SortableJS) over new animation libraries.
- Motion should feel **premium and responsive** (Toggle-quality), never laggy or flashy.
- **Users should perceive smoother navigation, not animation** — route / AE shell motion SSOT: [navigation-motion.md](../shell/navigation-motion.md).
- Selection travel must feel **professional, responsive, and enterprise-grade** — it reinforces navigation (“you moved here”), not decorative flourish (no bounce, overshoot, elastic easing, or attention-stealing delays).
- Honor **`prefers-reduced-motion: reduce`** — instant state change; no lift / FLIP / settle / selection travel / route enter / AE press delay.
- Control SSOTs keep surface-specific rules and **cite** this document for shared reorder and selection-travel motion. Do not invent per-control duration dialects — use [approved motion tokens](#approved-motion-tokens-tier-2).

## Approved motion tokens (Tier 2)

**No arbitrary durations.** Every transition or animation in `BreezeOn.UI` and in product CSS uses a **token** or one of the **approved durations** below. Do not invent per-control timings or easings. Tier model: [normative-tiers.md](normative-tiers.md).

### Tokens (defined on `.bo-theme-root`)

| CSS variable | Value | Use |
| --- | --- | --- |
| `--bo-selection-travel-duration` | `240ms` | Indicator / thumb travel for Tabs, Toggle, future segmented controls ([Selection travel](#selection-travel-locked)) |
| `--bo-selection-travel-easing` | `cubic-bezier(0.2, 0.8, 0.2, 1)` | Selection travel easing (the platform easing family) |
| `--bo-reorder-flip-duration` | `260ms` | Reorder sibling FLIP ([Reorder motion](#reorder-motion-locked)) |
| `--bo-reorder-flip-easing` | `cubic-bezier(0.2, 0.8, 0.2, 1)` | Reorder FLIP + settle easing (same family) |
| `--bo-reorder-settle-duration` | `220ms` | Dragged-item shadow settle |
| `--bo-toggle-thumb-duration` / `--bo-toggle-thumb-easing` | alias of the selection-travel tokens | Toggle thumb (kept for compatibility; do not set independently) |
| `--bo-route-transition-duration` | `150ms` | Shell route / AE enter ([navigation-motion.md](../shell/navigation-motion.md)) |
| `--bo-route-transition-easing` | `ease-out` | Route enter easing |
| `--bo-route-transition-rise` | `4px` | Route enter upward rise |

Defaults for moving selection, reordering, and settle **must** consume these tokens (never a literal).

### Approved durations (non-token)

These durations are approved for other transitions. Pick the matching row; do not add new values.

| Name | Duration | Easing | Use |
| --- | --- | --- | --- |
| **Micro** | `150ms` | `ease` | Color / background / border / shadow changes on hover and focus |
| **Standard** | `200ms` | `ease` | Chevron rotate, switch thumb / track, nav width, card hover lift, toast out (`200ms` `ease-in`) |
| **Toast in** | `220ms` | `ease-out` | Toast entrance |
| **Disclosure** | `240ms` | `ease` | Expand / collapse height (`grid-template-rows`) + `200ms` content opacity |
| **Loop** | `1.6s` | `ease-in-out` | Page Freeze brand pulse / glow (infinite) |

**Legacy values tolerated until touched:** `120ms` (Drop-Down option), `140ms` (field border), `160ms` (toggle / tab fills), `180ms` (tree-toggle icon), `220ms` (Home card icon). Normalize to **Micro** or **Standard** when the rule is edited. The Home card icon's springy easing (`cubic-bezier(0.34, 1.4, 0.64, 1)`) is a documented exception **limited to Home nav cards** — selection travel and reorder never overshoot.

Token-izing the non-token durations (`--bo-motion-*`) and migrating legacy values is Future Validation (FV-014).

### Rules

1. Selection movement → `--bo-selection-travel-*`. Reorder → `--bo-reorder-*`. Route / AE shell enter → `--bo-route-transition-*`. Everything else → an approved duration above.
2. No bounce, overshoot, or elastic easing on navigation / selection motion (Home card icon exception above).
3. Every animation honors `prefers-reduced-motion: reduce` (instant / no animation).
4. Animate `transform` and `opacity` (and the approved `grid-template-rows` for disclosure); do not animate `left` / `top` / `width` of content for polish.

## Reorder motion (locked)

First consumer: `BoShuffleCardGrid` (SortableJS via `bo-sortable.js`). Future reorderable controls reuse the same tokens and behavior.

| Phase | Behavior |
| --- | --- |
| **While dragging** | Live sibling **FLIP** cascade as items vacate / fill slots (primary premium signal) |
| **After drop** | Drag chrome clears; shadow settle via CSS. Sortable FLIP for swaps already ran during drag |
| **Remount sync** | Host list mutates on drop; remount / engine re-init may follow immediately (FLIP is during-drag, already cleared by `onEnd`) |

### Tokens

Defined on `.bo-theme-root` in `breezeon-ui.css`:

| CSS variable | Value | Role |
| --- | --- | --- |
| `--bo-reorder-flip-duration` | `260ms` | Sibling FLIP duration (Sortable `animation`) |
| `--bo-reorder-flip-easing` | `cubic-bezier(0.2, 0.8, 0.2, 1)` | FLIP easing (aligned with Toggle thumb) |
| `--bo-reorder-settle-duration` | `220ms` | Drag chrome shadow settle |

JS / C# mirror the FLIP duration in milliseconds (**260**; **0** when reduced-motion) for the Sortable engine. Do **not** put a CSS `transition` on `transform` for reorderable rows — it fights Sortable’s FLIP (siblings jump instead of slide). Remount delay after drop is unnecessary when FLIP completes during drag.

### Reduced motion

- Sortable (or equivalent) `animation: 0`.
- CSS: no row lift / settle transitions.

### Anti-patterns (locked)

- Enabling Sortable **`forceFallback`** for chrome (paints ghost on source; washed flash).
- Transitioning **ghost opacity / background**.
- CSS **`transition` on `transform`** for reorderable items (fights Sortable FLIP → jumps, not slides).
- Applying a competing CSS **`transform`** (e.g. scale) on the dragged item while Sortable owns `transform`.
- Per-control forks of `--bo-reorder-*` durations/easing.
- Remounting / destroying the reorder engine **during** an in-progress FLIP swap.

### Identity and sync

- Stable item keys (`data-key` + framework `@key`) before any animated reorder.
- Host list mutation and order callbacks fire immediately on drop; remount may follow once drag-time FLIP has finished (typically already cleared at `onEnd`).
- Membership change (add/remove) may re-init the engine; **order-only** changes must not destroy the engine mid-drag.

## Selection travel (locked)

Shared foundation for segmented selection chrome (`BoToggle`, `BoTabs`, future controls). Implementation: `bo-sliding-selection.js` (`window.boSlidingSelection`) + CSS vars on the control root. Controls call **`boSlidingSelection.attach` / `sync` / `detach` directly** — no per-control wrapper scripts.

| Concern | Standard |
| --- | --- |
| Technique | Absolute indicator/thumb; **measure** selected item → write CSS vars → CSS `translate3d` + width/height transitions |
| Authority | Host-owned selection only (no optimistic travel on click intent) |
| Ready gate | Double-`rAF` then `data-bo-selection-ready`; first paint uses static selected fill until ready |
| Resize / scroll | `ResizeObserver` on root + items; optional scroll listener when the strip overflows |
| Character | Enterprise / navigation-reinforcing — crisp and restrained; fail review if playful or distracting |
| Reduced motion | `transition: none` — geometry jumps instantly |

### Tokens

Defined on `.bo-theme-root` in `breezeon-ui.css` (geometry vars written on the control root by JS):

| CSS variable | Value | Role |
| --- | --- | --- |
| `--bo-selection-travel-duration` | `240ms` | Indicator travel |
| `--bo-selection-travel-easing` | `cubic-bezier(0.2, 0.8, 0.2, 1)` | Same family as reorder |
| `--bo-selection-travel-x` / `y` / `w` / `h` | JS-written | Indicator geometry |

`BoToggle` keeps `--bo-toggle-thumb-duration` / `--bo-toggle-thumb-easing` as **aliases** of the shared duration/easing tokens.

### Host script

Hosts load `_content/BreezeOn.UI/js/bo-sliding-selection.js` once (covers Toggle + Tabs). See [page-development.md](../page-development.md) § Host-script inventory.

### Anti-patterns (locked)

- Per-control fork scripts (`bo-tabs.js`, thin `bo-toggle.js` wrappers) when the shared module already exists.
- Animating `left` / `top` instead of `transform` + size.
- Bounce / overshoot / elastic easing or multi-hop delays.
- Optimistic indicator movement before the host commits selection.
- Omitting a no-JS / not-ready static selected-fill fallback.

## Route / Application Context navigation (shell)

SSOT: [navigation-motion.md](../shell/navigation-motion.md). Owned by `BoAppShell` / `BoAppBody`. Enter-focused fade + **4px** rise (`150ms` `ease-out`) on pathname or `AE` query change. Compact AE cards use a ~90ms pressed state before `NavigateTo`. Product apps must not fork route transitions.

## Related control motion (reference)

| Control | Duration / easing | Notes |
| --- | --- | --- |
| `BoToggle` thumb | Shared selection travel (`240ms` / shared easing) | Direct `boSlidingSelection` — [toggle.md](../controls/toggle.md) |
| `BoTabs` indicator | Shared selection travel | Tertiary fill; button corner radius — [shell.md](../shell/shell.md) |
| Shell route / AE enter | `--bo-route-transition-*` (`150ms` / `ease-out` / `4px`) | [navigation-motion.md](../shell/navigation-motion.md) |
| Disclosure / expandable | **Disclosure** (`240ms` height + `200ms` opacity) | [expandable-section.md](../layout/expandable-section.md) |
| `BoClampedPlainText` Read more / Show less | **Disclosure** height timing (`240ms` `ease`); **no opacity** | Subtle vertical slide open/closed in place for both placements (`BlockBelow` read-only `BoTextArea`; `OverlayLastLine` Process History Comments). Reduced-motion: immediate expand/collapse. [forms.md](../controls/forms.md#text-area-botextarea) · [process-history.md](../patterns/process-history.md) |
| Toast in/out | **Toast in** `220ms` / **Standard** `200ms` out | [overlays.md](../shell/overlays.md) |

Reorder and selection travel share the same easing family so premium interactions feel like one platform.
