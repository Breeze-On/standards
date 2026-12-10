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
| `--bo-route-transition-duration` | `160ms` | Shell page arrival / AE enter ([navigation-motion.md](../shell/navigation-motion.md)) |
| `--bo-route-transition-easing` | `ease-out` | Page arrival easing |
| `--bo-route-transition-from-scale` | `0.98` | Body + header-card start scale (subtle settle) |
| `--bo-home-entrance-logo-duration` | `560ms` | Home hub logo entrance ([Home hub entrance](#home-hub-entrance-landing-only)) |
| `--bo-home-entrance-card-duration` | `450ms` | Home hub card entrance |
| `--bo-home-entrance-easing` | `ease-out` | Home hub entrance easing (no bounce / overshoot) |
| `--bo-home-entrance-logo-from-scale` | `0.7` | Logo start scale |
| `--bo-home-entrance-card-from-scale` | `0.8` | Card start scale |
| `--bo-home-entrance-stagger` / `-max` / `-step` | `40ms` / `120ms` / computed | Card stagger step (capped so last card ≤ 120ms) |
| `--bo-workflow-arrival-duration` | `400ms` | Process View workflow-success card scale + fade ([Workflow success arrival](#workflow-success-arrival-process-view-only)) |
| `--bo-workflow-arrival-easing` | `ease-out` | Workflow-success arrival easing |
| `--bo-workflow-arrival-from-scale` | `0.85` | Card start scale |
| `--bo-workflow-arrival-stagger` / `-max` / `-step` | `40ms` / `120ms` / step | Light capped stagger across participating cards |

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

1. Selection movement → `--bo-selection-travel-*`. Reorder → `--bo-reorder-*`. Route / AE shell enter → `--bo-route-transition-*`. Home hub landing entrance → `--bo-home-entrance-*`. Process View workflow-success arrival → `--bo-workflow-arrival-*`. Everything else → an approved duration above.
2. No bounce, overshoot, or elastic easing on navigation / selection motion (Home card icon exception above). Shell page arrival, Home entrance, and workflow-success arrival use `ease-out` only — never the Home icon spring.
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

SSOT: [navigation-motion.md](../shell/navigation-motion.md). Owned by `BoAppShell` / `BoAppBody`. **Platform page arrival:** enter-focused fade + scale `--bo-route-transition-from-scale` (`0.98`) → `1` (`160ms` `ease-out`, no stagger) on pathname / `AE` change, initial attach / hard refresh, applying the same `bo-route-enter` animation to `.bo-app-body__transition` and the header `.bo-app-shell-header-card` (shell `:has` — header stays outside the body transition node). Compact AE cards use a ~90ms pressed state before `NavigateTo`. Product apps must not fork route transitions.

**Hierarchy (only one owns reveal):** Workflow Success Arrival (suppress body enter and generic header enter while `pending`/`running`) → Home Hub entrance (suppress while `.bo-nav-hub` present) → standard page arrival. Generic page arrival may complete under Page Freeze and is **not** replayed on freeze Hide.

## Platform reveal lifecycle (locked)

**Platform reveal infrastructure** — not Process View–specific and not Home-specific. One sequencing model for every freeze-gated destination. Profiles vary **intensity** only; products must not invent page-local reveal engines, arrival services, or sequencing forks.

**Canonical sequence:** Freeze → page-defined stable-enough composition → arm reveal/motion while withheld → Freeze Hide → first visible frame is meaningful content already animating (or final layout when profile is `None`) → Settled.

| Owner | Owns | Does not own |
| --- | --- | --- |
| **Product page** | Definition of **stable enough** for that surface (`stabilizeAsync`) | Reveal sequencing; freeze Hide vs motion order; motion lifecycle; profile execution |
| **Platform (SHARED-UI)** | Reveal sequencing; freeze/reveal coordination; motion lifecycle; profile execution (`BoRevealProfile` / `BoRevealRequest`) | Inferring when a page is stable enough |

**Rule:** Pages determine stability. Platform determines reveal behavior.

| Profile | Role |
| --- | --- |
| `None` | No decorative motion |
| `ShellSubtle` | Shell-owned route enter (not product-sequenced) |
| `HomeEntrance` | Home hub tokens — `BoNavHub` consumes platform release |
| `WorkflowSuccess` | Process View success tokens — profile **adapter**, not a general reveal engine |

**API:** `IBoPageFreezeService.CompleteHandoffOrRunAsync(message, stabilizeAsync, reveal)` arms the request **before** Hide. Freeze must not wait for motion **duration** (frame waits only).

**Forbidden:** Hide-before-arm; product post-Hide reveal calls; visible pending/pre-motion after Hide; empty arriving shells; appear→disappear→reappear from reveal prep; platform heuristics that decide page stability; copying WorkflowSuccess into a page-local reveal engine.

Policy: [overlays.md](../shell/overlays.md) · Stability-First [ADR-032](../../../decisions/ADR-032-stability-first-loading.md).

## Home hub entrance (landing-only)

Owned by `BoNavHub` (Shared UI) as a **conforming consumer** of the platform reveal lifecycle (`HomeEntrance` profile + hub fit as that surface’s stable-enough). Not a product-app animation host and not a replacement for shell route enter on ordinary pages.

| Property | Standard |
| --- | --- |
| When | `BoNavHub` mount (Home default grid **and** Context Selection / `MainContent`, including `/select-context`), after page-freeze; Home also waits on fit settle |
| Logo | Scale `--bo-home-entrance-logo-from-scale` → `1` + fade; `--bo-home-entrance-logo-duration` / `--bo-home-entrance-easing` |
| Cards | Scale `--bo-home-entrance-card-from-scale` → `1` + fade; `--bo-home-entrance-card-duration`; stagger step capped so last card delay ≤ `--bo-home-entrance-stagger-max` (Home grid cards **or** Context Selection main-slot cards) |
| Properties | `opacity` + `transform` only |
| Not when | Resize / nav toggle / density re-fit |
| Reduced motion | Instant final layout after freeze (no scale/fade/stagger) |
| Shell compose | Suppress `.bo-app-body__transition--enter` while `.bo-nav-hub` is present |
| Remount replay | Soft nav back to Home / Context Selection remounts the hub and **replays** entrance so the landing stays intentional; resize/density must not — Intent SSOT [shell.md § Home](../shell/shell.md#home--navigation-hub-locked-platform-pattern) |
| Phase settle | `running` → `settled` wait derives from `--bo-home-entrance-logo-duration` + `--bo-home-entrance-stagger-max` (Shared UI `getEntranceSettleMs`; same 700ms contract) |

## Workflow success arrival (Process View only)

**`WorkflowSuccess` profile adapter** on platform reveal infrastructure (`IBoWorkflowSuccessArrivalService`, `BoProcessViewArrival`, `--bo-workflow-arrival-*`). Stronger specialized motion above standard shell page arrival (`0.98` body + header settle) and distinct from Home hub — **not** a Home hub fork, **not** a second body route-enter, and **not** a general page reveal engine for other surfaces to copy.

Reinforces **workflow completed successfully** after a qualifying redirect into Process View. Enterprise / premium — no bounce, elastic, overshoot, or marketing splash.

| Property | Standard |
| --- | --- |
| When | One-shot circuit intent armed **after full persistence/workflow commit**, immediately before Process View navigation (`NavigateToProcessViewAfterWorkflowSuccess`); destination `CompleteHandoffOrRunAsync(..., BoRevealRequest.ForWorkflowSuccess)` arms via `ArmWhileWithheldAsync` **before** Hide |
| Qualifies today | CreateProcess Save **and** Submit handoffs (INV, QCR, future apps via the same helper) |
| Qualifies later | CompleteTask / other workflow-success redirects into Process View (same `Arm` API) |
| Never | Search, grid row, bookmark, deep link, direct URL, refresh, Back/Forward without a fresh `Arm`; do **not** infer from pathname, `PGUID`, or `PageFreeze.Depth` |
| Transport | Circuit-scoped `Arm` / `TryConsume` only — **not** query string, **not** `HistoryEntryState` |
| Participants | Visible Process View `BoShellCard`s: header `.bo-app-shell-header-card`; Summary peer region cards; non-Summary body shell card when Summary is not present. **Exclude** transparent Summary outer body host, left-nav card, footer card |
| Motion | Scale `--bo-workflow-arrival-from-scale` (`0.85`) → `1` + fade; `--bo-workflow-arrival-duration` / `--bo-workflow-arrival-easing`; light capped stagger |
| Properties | `opacity` + `transform` only |
| Sequence | Page Freeze → page stable-enough hydrate/paint → platform arm (`pending`→`running` + rAF) **while withheld** → freeze Hide → first visible frame already animating → settle. Do **not** start `running` on empty shells; do **not** Hide before arm |
| Reduced motion | Instant final layout; intent still consumed |
| Shell compose | Suppress `.bo-app-body__transition--enter` while arrival `pending` / `running`; never stack with Home hub entrance |
| Forbidden | Product CSS forks; coupling animation into Engine/persistence services; product post-Hide reveal sequencing; page-local reveal engines |

SSOT cross-links: [navigation-motion.md](../shell/navigation-motion.md) · [process-view.md](../patterns/process-view.md) · [process-persistence.md](../patterns/process-persistence.md) · [overlays.md](../shell/overlays.md).

## Related control motion (reference)

| Control | Duration / easing | Notes |
| --- | --- | --- |
| `BoToggle` thumb | Shared selection travel (`240ms` / shared easing) | Direct `boSlidingSelection` — [toggle.md](../controls/toggle.md) |
| `BoTabs` indicator | Shared selection travel | Tertiary fill; button corner radius — [shell.md](../shell/shell.md) |
| Shell page arrival / AE enter | `--bo-route-transition-*` (`160ms` / `ease-out` / scale `0.98`) | [navigation-motion.md](../shell/navigation-motion.md) |
| Home hub entrance | `--bo-home-entrance-*` (logo 560ms / cards 450ms / ease-out) | Landing-only — [shell.md](../shell/shell.md) |
| Workflow-success arrival | `--bo-workflow-arrival-*` (400ms / ease-out / scale 0.85) | Process View success redirects only — [process-view.md](../patterns/process-view.md) |
| Disclosure / expandable | **Disclosure** (`240ms` height + `200ms` opacity) | [expandable-section.md](../layout/expandable-section.md) |
| `BoClampedPlainText` Read more / Show less | **Disclosure** height timing (`240ms` `ease`); **no opacity** | Subtle vertical slide open/closed in place for both placements (`BlockBelow` read-only `BoTextArea`; `OverlayLastLine` Process History Comments). Reduced-motion: immediate expand/collapse. [forms.md](../controls/forms.md#text-area-botextarea) · [process-history.md](../patterns/process-history.md) |
| Toast in/out | **Toast in** `220ms` / **Standard** `200ms` out | [overlays.md](../shell/overlays.md) |

Reorder and selection travel share the same easing family so premium interactions feel like one platform.
