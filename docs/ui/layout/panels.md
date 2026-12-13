<!-- Classification: AA; Scope: platform; Domain: UI; Capability: Layout -->
# UI — Workspace panels (`BoPanelHost` / `BoPanel` / `BoPanelNavigation`)

Owner: UI

Reusable workspace layout and navigator-only section navigation for large multi-section configuration experiences. Related: [shell.md](../shell/shell.md) (header tabs), [layout.md](layout.md), [forms.md](../controls/forms.md) (validation), [page-development.md](../page-development.md).

Implementation: [breezeon-system-shared-ui](https://github.com/Breeze-On/breezeon-system-shared-ui) (`BreezeOn.UI`). Complete parameter lists: [`public-component-api.md`](https://github.com/Breeze-On/breezeon-system-shared-ui/blob/main/docs/public-component-api.md) ([BoPanelNavigation](https://github.com/Breeze-On/breezeon-system-shared-ui/blob/main/docs/public-component-api.md#bopanelnavigation), [BoPanel](https://github.com/Breeze-On/breezeon-system-shared-ui/blob/main/docs/public-component-api.md#bopanel), [BoKeepAlivePanels](https://github.com/Breeze-On/breezeon-system-shared-ui/blob/main/docs/public-component-api.md#bokeepalivepanels)); tables below are informative. Choosing between Tabs / Toggle / Panel Navigation, selection authority, and keyboard contract: [selection-and-navigation.md](../controls/selection-and-navigation.md). "Actions" is defined in [actions-area.md](../patterns/actions-area.md).

## Strategic purpose (design target)

This is BreezeOn’s primary **workspace-navigation** pattern — not a gallery-only feature.

**Primary design targets:**

- Application Configuration (EAC and future apps)
- Customer Onboarding experiences
- Future administrative workspaces
- Large multi-section configuration experiences

The Gallery Components Library **Other** tab (Grid, Page Freeze, Dialog, Toggle, …) is a **demonstration and validation vehicle only**.

**Optimize for:**

| Concern | Implication |
| --- | --- |
| 10–30 navigation items | Vertical card list; ellipsis labels; scroll inside left panel |
| Large forms | Independent panel scrolling; Section→Row→Field inside Fill |
| Validation across hidden sections | Keep-alive regions; `Validate(null)`; fail badges on every nav group; UI-presentation hide **must** still validate ([forms.md](../controls/forms.md#validation-participation--business-vs-ui-hidden-locked) · [ADR-029](../../../decisions/ADR-029-validation-participation-and-navigate-to-first-failure.md)); Submit fail → `IBoValidationNavigator` activates failing panel |
| Business-excluded (N/A) content | Not keep-alive presentation: clear working/domain/session state on exclude; Save omits from persistable payload; reactivation = default init only ([forms.md](../controls/forms.md#business-exclusion-state-lifecycle-locked) · [ADR-030](../../../decisions/ADR-030-business-exclusion-state-lifecycle.md)) |
| Long-lived form state | Never unmount inactive **presentation** sections (keep-alive). Business-excluded content follows ADR-030 clear/reinit — do not retain excluded values for “long-lived” convenience |
| Future deep linking | Stable bindable `SelectedItem` string keys |
| Future panel collapse | Reserved `IsCollapsible` / `IsCollapsed` on `BoPanel` |
| Future workspace layouts | Host/panel not coupled to `BoAppBody`; Left/Fill/Right (Top/Bottom later) |

## Relationship to `BoTabs`

`BoTabs` and `BoPanelNavigation` solve **different problems**. Do not treat them as interchangeable skins.

| | `BoTabs` / `BoTabPanels` | `BoPanelNavigation` + `BoKeepAlivePanels` |
| --- | --- | --- |
| Problem | Header-oriented **page segmentation** | **Workspace navigation** inside body layout |
| Ownership | Navigation **and** content pairing | **Navigator-only**; app owns content composition |
| Placement | `BoAppHeader.TabsContent` + body panels | Typically left `BoPanel` + Fill content |
| Scale | Small set of page sections | 10–30 workspace / config sections |
| Visual | Compact header pills | Vertical cards (Home card language + selected state) |

**When to use `BoTabs`:** Components-style page sections; Error Message scenarios; short page-level mode switches.

**When to use `BoPanelNavigation`:** App Config; onboarding/admin workspaces; long-lived multi-section forms.

Shared **contracts** (not a duplicated Tabs product API): `BoValidationContext` groups, `BoValidationFailBadge`, keep-alive/hide (not unmount), bindable selected key.

## `BoPanelHost` + `BoPanel`

Generic independently scrolling regions. **Not** owned by `BoAppBody` — reusable in sections and custom layouts.

```razor
<BoPanelHost>
  <BoPanel Dock="BoPanelDock.Left">…</BoPanel>
  <BoPanel Dock="BoPanelDock.Fill">…</BoPanel>
  <BoPanel Dock="BoPanelDock.Right" Width="15%">…</BoPanel>
</BoPanelHost>
```

| Parameter | Component | Notes |
| --- | --- | --- |
| `Dock` | `BoPanel` | `Left` / `Right` / `Fill` (`BoPanelDock`). Top/Bottom reserved for future additive enum values |
| `Width` | `BoPanel` | Default `15%`; Left/Right only (override when needed — short nav labels favor the default) |
| `MinWidth` | `BoPanel` | Default `10rem`; Left/Right only |
| `IsCollapsible` / `IsCollapsed` | `BoPanel` | **Reserved** — no collapse chrome in current release; CSS modifiers ready |
| `ChildContent` | both | Panel / host body |
| `Layout` | `BoPanelHost` | `Workspace` (default) or `Content` — see [Content-sized host](#content-sized-host-locked) |
| `Class` / `Style` | both | Escape hatches |

**Scrolling (Workspace):** each panel scrolls in `.bo-panel__scroll`, a **primary scrollport** that applies Shared UI **`.bo-scroll`** (scrollbar chrome SSOT — same metrics as `BoAppBody` / New Request). Host does not scroll. Product apps must not style panel scrollbars. When a **visible** Workspace host is under `BoAppBody`, body scroll is suppressed (same exception class as Home hub). Hosts inside **hidden** keep-alive tab panels must not disable body scroll for other tabs. Scrollbar ownership: [shell.md § Scrollbar chrome](../shell/shell.md#scrollbar-chrome-locked--boscroll-ssot).

### Content-sized host (locked)

Use `BoPanelHost Layout="Content"` (`bo-panel-host--content`) when the host is **nested under stacked Process View / form sections** (not the sole root of a tab):

| Concern | Rule |
| --- | --- |
| Height | Host sizes to **`max(left, fill)`** (`height: auto`; `align-items: stretch`) |
| Body scroll | Does **not** suppress `BoAppBody` scroll — page scrolls for tall Fill content |
| Fill | Fill `.bo-panel__scroll` is `overflow: visible` so content is not clipped in a short viewport slot |
| Left / Right | Side panels keep independent `.bo-panel__scroll` (`overflow: auto`) for long navigators |
| Process View | Required for Topic Details / equivalent nested nav+content — [process-view.md](../patterns/process-view.md#nested-panel-navigation-topic-details--equivalent) |
| Anti-pattern | Nesting default **Workspace** host under Project Details + grids on Process View (clips Fill; fights body scroll) |

Full-viewport App Config / onboarding workspaces continue to use default `Layout=Workspace`.

**Separation:** vertical divider on the Left dock is the **same color/weight** as [`.bo-section__header-rule`](sections.md) — `1px` `--bo-color-card-container-border`. It starts **below** the first dock section header rule plus that section’s body top padding, including `BoSectionSub`’s `margin-top` when Left opens with a Sub (does not cut through Navigation / peer Sub or Main title chrome). Soft fade at both ends uses the same mask pattern as the Process History feed rail (`--bo-panel-divider-fade`, default 28px). Stacked: full-width horizontal under Left with L/R fade. Host gap defaults to **16px** (`--bo-panel-host-gap`); the hairline is **centered** in that channel between Left and Fill. Panel **shell** uses `overflow: visible`; clipping/scroll remain on `.bo-panel__scroll`.

**Responsive:** below `48rem`, host stacks column (Left → Fill → Right); side panels use `max-height: 40vh`.

### Pinned chrome inside Fill (EAC reference composition)

> **EAC reference composition** — a product composition for **Actions** above workspace scroll. For fill workspaces with **scroll + discrete paging / pinned footer**, use the Shared UI [scroll-workspace](scroll-workspace.md) CSS contract (proven by Status Report Cards). Do **not** invent a second product flex recipe for that case.

When Fill content needs a stable [Actions area](../patterns/actions-area.md) / toolbar row **and** a scrollable body (so Save/Discard never leave the viewport while grids grow), compose a **product flex column** inside the Fill panel — do **not** add fill/scroll APIs to `BoSectionMain` / `BoSectionSub`. New fill workspaces that need an external pinned footer/pager should prefer [`.bo-scroll-workspace*`](scroll-workspace.md) instead of forking EAC class names.

```text
.bo-panel__scroll
  └─ fill column (height: 100%; overflow: hidden; flex column)
       ├─ pinned chrome (flex: 0 0 auto) — e.g. Actions BoSectionSub
       └─ workspace scroll (flex: 1; min-height: 0; overflow: auto) — Values/Settings grids
```

**Rules:**

| Concern | Ownership |
| --- | --- |
| Viewport / footer | `BoAppShell` (unchanged) |
| Panel height slot | `BoPanelHost` / `.bo-panel__scroll` |
| Anchored Actions | Non-scrolling sibling above the workspace scroll region |
| Workspace overflow | Inner product scroll container only (compose `.bo-scroll`) |
| Section chrome | `BoSectionSub` remains grouping only |
| Scroll + discrete paging | [scroll-workspace.md](scroll-workspace.md) — Status Report is the validation host |

**EAC reference:** App Configuration → Data Entities Fill (`.eac-data-entities-fill` / `.eac-data-entities-workspace-scroll`). Values grids that keep content-flow pagers **inside** the workspace scroll remain a documented [anchored-paging exception](scroll-workspace.md#documented-exceptions-challenged) until that host becomes a fill workspace with external pinned chrome.

## `BoPanelNavigation` (navigator only)

```razor
<BoPanelNavigation Items="_items"
                   @bind-SelectedItem="_key"
                   PanelItemRequested="OnPanelItemRequested" />
```

| Parameter | Notes |
| --- | --- |
| `Items` | `IEnumerable<BoPanelNavigationItem>` (`Key`, `Label`, optional `IconContent`) |
| `AutoHideWhenSingleItem` | `bool` (default **true**) — when fewer than two items, hide navigator chrome; CSS collapses the owning Left/Right `BoPanel` (including Navigation section) so Fill is full-width. Selection still defaults to the sole item. Set `false` only when a single card must remain visible |
| `SelectedItem` / `SelectedItemChanged` | Bindable key; defaults to first item; deep-link-ready; commit event after selection is allowed |
| `PanelItemRequested` | Intent before commit (`BoPanelItemRequestedEventArgs` + `Cancel`); required for Dirty State / permission guards |
| `Class` / `Style` | Escape hatches |

Does **not** render section content. Item DOM ids: `bo-panel-nav-{key}`.

**Visual:** compact administrative cards (not landing-page density); subtle hover; selected outline keeps the normal card border (not primary-tinted). Selected fill / text / left accent:

| Mode | Left accent (~2px inset rail, slight less-than-full corner wrap) | Background | Font |
| --- | --- | --- | --- |
| Light | Primary | Theme-derived Tertiary (`--bo-color-tertiary`) | `--bo-color-on-tertiary` (dark FG) |
| Dark | White | Theme-derived Tertiary (`--bo-color-tertiary`) | `--bo-color-on-tertiary` (light FG) |

Light selected Tertiary is a **soft surface tint** (slightly stronger than Header Card icon soft surfaces — not accent-strong). Dark uses theme-derived Tertiary + OnTertiary. Do **not** use Primary as the Dark selected fill. Foreground is OnTertiary (BestOnColor of Tertiary), not hardcoded black/white by theme mode alone — [application-theme-palette.md](../foundations/application-theme-palette.md).

Single-line label ellipsis (~13px).

**Hosting chrome (locked — EAC parity):**

| Fill peer | Left navigator host |
| --- | --- |
| `BoSectionMain` content | Prefer `BoSectionMain` titled **Navigation** |
| `BoSectionSub` content (incl. Process View Topic Details) | **Must** use `BoSectionSub` titled **Navigation** |

Always: icon Fluent **ArrowSplit** Regular **16**, rotated −90° via `bo-icon--rotate-90` so forks point right — on the **Navigation** section, **not** on an outer wrapping Main. Bare `BoPanelNavigation` without Navigation section chrome is refused when Fill uses section peers. Process View nested layout: [process-view.md](../patterns/process-view.md#nested-panel-navigation-topic-details--equivalent).

**A11y:** `role="tablist"` + `aria-orientation="vertical"`; items `role="tab"`; Arrow Up/Down / Home/End; `:focus-visible` primary outline. Full keyboard / ARIA contract: [selection-and-navigation.md](../controls/selection-and-navigation.md#panel-navigation-bopanelnavigation).

**Selection authority:** `PanelItemRequested` (intent + `Cancel`) then `SelectedItemChanged` (commit) — same model as `BoTabs`. See [selection-and-navigation.md § Shipped authority per control](../controls/selection-and-navigation.md#shipped-authority-per-control-current).

**Validation:** `Key` ≡ field `ValidationGroup`. After Submit (`Validate(null)`), failed groups show `BoValidationFailBadge` in the left icon slot (same contract as header tabs).

**Selected chrome:** locked Light/Dark table above — Tertiary fill + OnTertiary foreground in both modes. Outline = `--bo-color-card-container-border` (not primary-tinted). Left accent is `inset` box-shadow (follows radius) with a slight negative spread so corner wrap is a touch less than a full rail. Selected fill layers upper-left **ambient** at **0.4×** nav intensity (same scale as selected `BoTabs`) — platform-owned; apps must not override — [navigation.md § Ambient material-depth philosophy](../shell/navigation.md#ambient-material-depth-philosophy-locked) · [tokens.md](../foundations/tokens.md).

## Keep-alive content — `BoKeepAlivePanels` / `BoKeepAlivePanel`

Layout primitive (not a second Tabs framework; not owned by Navigation).

```razor
<BoKeepAlivePanels SelectedKey="_key">
  <BoKeepAlivePanel Key="general" AriaLabelledBy="bo-panel-nav-general">…</BoKeepAlivePanel>
  <BoKeepAlivePanel Key="permissions" AriaLabelledBy="bo-panel-nav-permissions">…</BoKeepAlivePanel>
</BoKeepAlivePanels>
```

Inactive panels stay mounted (`hidden` / `--inactive`). **Hard rule:** do **not** use `@if (SelectedItem == …)` for validated or long-lived workspace sections — unmounting drops fields from `BoValidationContext` and loses form state.

**Why not `BoPanelNavigationPanels`?** Keep-alive cannot be internal to navigator-only navigation without taking content ownership. Navigation-named public panels would duplicate Tabs concepts. A generic Layout primitive keeps the public API lean and preserves validation/state.

**Why not reuse `BoTabPanels`?** Header-tab ARIA ids (`bo-tab-*`) and product semantics differ. Workspace pages compose navigator + keep-alive explicitly.

## Design rationale (for agents)

1. Generic host/panel — reusable outside `BoAppBody`.
2. Navigator-only — apps own content composition for App Config–scale forms.
3. Keep-alive Layout primitive — validation + long-lived state without a second Tabs API.
4. Collapse params reserved — avoid breaking changes when collapse ships.
5. Gallery Other is demo-only — do not under-scope the pattern to gallery chrome.

## Gallery

breezeon-system-shared-ui Components Library → header tab **Other** → left `BoPanelNavigation` (Grid, Page Freeze, Dialog, Toggle, Import Summary, Validation Summary, Button) + Fill `BoKeepAlivePanels`. Index: [gallery-index.md](../gallery-index.md).
