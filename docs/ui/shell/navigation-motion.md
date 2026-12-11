<!-- Classification: AA; Scope: platform; Domain: UI; Capability: NavigationMotion -->
# UI — Navigation Motion Standard

Owner: UI

Platform route / Application Context navigation motion for applications using `BreezeOn.UI`. Current reality. Implementation: [breezeon-system-shared-ui](https://github.com/Breeze-On/breezeon-system-shared-ui) (`BoAppShell` / `BoAppBody`, `BoNavCardStyleHyperlink`, `breezeon-ui.css`). Related: [motion.md](../foundations/motion.md), [shell.md](shell.md), [navigation.md](navigation.md), [context-selection.md](../patterns/context-selection.md), [overview.md](../overview.md).

## Design principle (locked)

**Users should perceive smoother navigation, not animation.**

Use this as the decision filter for future enhancements. If users actively notice or comment on the animation, it is too strong for the BreezeOn platform — reduce intensity; do not add spectacle.

Motion character: ~95% professional / ~5% delight. Enterprise polish only.

## Shell ownership (locked)

Navigation motion is a **SHARED-UI shell capability**, owned by **`BoAppShell` / `BoAppBody`**.

| Rule | Standard |
| --- | --- |
| Injection | Applied automatically when the host uses `BoAppShell` (`BoAppBody` wraps `BodyContent`) |
| Inheritance | Product apps (EAC, INV, future) receive motion with **no** per-app wiring |
| Forbidden | Product apps must **not** implement competing route-transition systems, custom page-transition CSS/JS, or parallel animation hosts |
| Exceptions | **Home / Navigation Hub premium entrance** — `BoNavHub` owns logo/card scale+fade (Home default grid after fit settle; Context Selection / `MainContent` shares the same entrance without density fit); body page arrival is **suppressed while `.bo-nav-hub` is present** ([motion.md](../foundations/motion.md) § Home hub entrance · [shell.md](shell.md)). **Workflow-success Process View arrival** — Shared UI owns card scale+fade after a one-shot success intent; body page arrival is suppressed while arrival is `pending` / `running` ([motion.md](../foundations/motion.md) § Workflow success arrival). No other product/page forks. |

## When motion applies

Application-level navigation only:

- Pathname changes (e.g. Home → Status Report, Detail → Edit, Error → Home)
- Application Context (`AE` query) changes on the same or different path (e.g. `/status-report?AE=Finance` → `/status-report?AE=HumanResources`)
- Context Selection → selected return URL with `AE=`

## When motion does **not** apply

Do **not** animate:

- Grid refreshes, searches, filtering, sorting, pagination
- Form saves, component refreshes, data reloads, table updates
- Toast notifications, expand/collapse
- Query-string updates that are **not** Application Context (`AE`) transitions
- Fragment-only changes
- Full page loads (`forceLoad` / browser navigation)

## Route transition behavior (locked)

**Platform page arrival** — enter-focused transition on body content (`.bo-app-body__transition`) **and** the header `BoShellCard` (`.bo-app-shell-header-card`), using the same `bo-route-enter` keyframes / `--bo-route-transition-*` tokens. Nav and footer chrome stay put. Header is **not** moved under the body transition node; shell `:has(.bo-app-body__transition--enter)` targets the header card (Workflow-style card targeting).

| Property | Value |
| --- | --- |
| Effect | Fade-in + subtle scale settle |
| From scale | `0.98` (`--bo-route-transition-from-scale`) → `1` |
| Duration | `160ms` (`--bo-route-transition-duration`) — Micro band (120–180ms) |
| Easing | `ease-out` (`--bo-route-transition-easing`) |
| Stagger | **None** |
| Transform origin | `center center` |
| Properties | `opacity` + `transform` only |
| Navigation delay | **None** — do not hold `NavigateTo` for the page transition |
| Class cleanup | `BoAppBody` clears the enter class ~210ms after start (buffer past CSS duration) |
| Surfaces | Body transition root + header `.bo-app-shell-header-card` (same animation) |

**Reveal hierarchy (only one owns reveal):** Workflow Success Arrival (suppress body enter **and** generic header enter while arrival `pending`/`running` — including Process View **cold open / F5**, which sets `pending` without decorative arm when no submit `Arm` intent exists) → Home Hub entrance (suppress while `.bo-nav-hub` present) → standard page arrival. Generic page arrival may complete under Page Freeze and is **not** replayed on freeze Hide (`BoAppBody` clears in-flight `--enter` when Freeze becomes visible).

### Motion trigger logic

`BoAppBody` listens to `NavigationManager.LocationChanged` and compares a prior snapshot of `(pathname, AE)`:

| Condition | Animate? |
| --- | --- |
| Pathname differs | **Yes** |
| Pathname same; query param **`AE`** value differs (add / remove / change). Param name = `BoApplicationContextResolver.AeQueryParameter` (`"AE"`) | **Yes** |
| Pathname same; only non-`AE` query and/or fragment differ | **No** |
| Initial circuit attach / hard refresh | **Yes** — same page-arrival system (`BoAppBody` arms `--enter` before first paint; Home / Workflow suppressions still apply) |

`AE` is compared as a single query key (case-insensitive value). Other query keys are ignored for the trigger decision.

## Application Context (AE) selection press (locked)

Compact Context Selection cards (`BoNavCardStyleHyperlink` with `bo-nav-card--compact`):

| Step | Behavior |
| --- | --- |
| Flow | Hover → click → short pressed state (~**90ms**) → `NavigateTo` → destination page arrival / hub entrance |
| Purpose | Confirm BE / AE selection was accepted before navigation |
| Reduced motion | Skip press delay; navigate immediately |
| Loading | The **press step** adds no loading UI, overlays, or spinners. Destination **Application Context cold resolve** / hydrate Page Freeze (when required) follows [overlays.md](overlays.md) — not this row |

Home hub (non-compact) cards navigate immediately. Navigating **to** Home or Context Selection (`BoNavHub` present) uses the hub-owned premium entrance; body page arrival is **suppressed while `.bo-nav-hub` is present**. Navigating **from** a hub page to an ordinary page still uses standard shell page arrival on the destination.

## Accessibility (locked)

| Concern | Standard |
| --- | --- |
| `prefers-reduced-motion: reduce` | No page arrival animation (no fade / scale); no compact-card press delay or press transform |
| Usability | Motion must not block or slow task completion |
| Precedence | Accessibility takes precedence over visual effects |

## Performance (locked)

| Concern | Standard |
| --- | --- |
| Feel | Instantaneous; no perceived slowdown |
| Priority | Navigation speed > animation |
| Complexity | Shell-owned CSS + lightweight location compare only |

## Anti-patterns (locked)

- Dramatic zooms, slides, wipes, fly-ins, or marketing splash on ordinary pages (standard page arrival is the locked Micro-band `0.98` settle only — do not invent stronger body scales)
- Moving the header into `.bo-app-body__transition` or inventing a second header-only keyframe family for generic page arrival
- Full-page loading overlays or spinner-based navigation (Home / Navigation Hub layout-readiness Page Freeze is required hydrate gating, not a navigation spinner — [overlays.md](overlays.md) · [shell.md § Home](shell.md#home--navigation-hub-locked-platform-pattern))
- Consumer-app / playful motion
- Per-application route-transition forks or parallel page-arrival hosts
- Animating non-navigation surfaces listed under “does not apply”
- Stacking body page arrival with Home hub entrance on the same reveal
- Stacking body page arrival with Process View workflow-success arrival on the same reveal
- Inferring Process View success arrival from pathname, `PGUID`, freeze depth, or ordinary opens (search / grid / bookmark / deep link / refresh)
- Wrapping page content for arrival (breaks Process View Summary fill child combinators)

## Tokens

Defined on `.bo-theme-root` in `breezeon-ui.css`. Index: [tokens.md](../foundations/tokens.md). Approved system: [motion.md](../foundations/motion.md).

| CSS variable | Value |
| --- | --- |
| `--bo-route-transition-duration` | `160ms` |
| `--bo-route-transition-easing` | `ease-out` |
| `--bo-route-transition-from-scale` | `0.98` |

## Guidance for future BreezeOn applications

1. Use `BoAppShell` (required) — navigation motion is automatic.
2. Do not add product CSS/JS for page transitions.
3. Use Shared UI Context Selection (`BoContextSelection` / compact nav cards) for multi-AE flows — press feedback is automatic.
4. Keep filter/sort/page/search state out of pathname when possible; non-`AE` query changes stay silent by design.

## Future Consideration (not shipped)

A future shell-level **diagnostic / testing mode** or **motion disable switch** may be useful for UI testing, screenshot generation, automated regression validation, and support/troubleshooting. **Not implemented.** If built later, it remains a SHARED-UI shell concern — not a per-app fork.
