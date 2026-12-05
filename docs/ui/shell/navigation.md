<!-- Classification: AA; Scope: platform; Domain: UI; Capability: ShellNavigation -->
# UI — Navigation and routes

Owner: UI

Left navigation and URL path standards. Related: [shell.md](shell.md), [navigation-motion.md](navigation-motion.md) (shell route / AE motion), [tokens.md](../foundations/tokens.md), [overview.md](../overview.md).

## Left navigation standard (locked)

`BoAppShell` is required for apps using this library (Option B). The **left navigation bar is a platform standard**. Product apps compose pages inside it; they do not redesign nav chrome.

**Required structure (top to bottom):** brand logos (expanded + minimized) → horizontal divider → nav pages with Fluent icons via `BoIcon` → fixed collapse control.

**Fixed (not per-app):** Fluent icons through `BoIcon` for page items; logo divider; page hover (lift); selected fill using **`color-nav-selected`** (`#D8F3DC` Light tertiary — **same hex in Light and Dark**) with **black bold** text/icon; unselected **white** text/icon on **primary** nav panel; brand logo divider using **`color-nav-logo-divider`** (`#B0B8C0` Light card border — **same hex in both modes**); collapse control (transparent background, **white** icon, hover like unselected nav; `PanelRightExpand` when expanded, `PanelLeftExpand` when collapsed). Hover/selected patterns are **left-nav only**. Platform nav **surface treatment** (architectural wireframe + ambient material depth) is also fixed — see [Nav surface treatment (locked)](#nav-surface-treatment-locked).

**Fixed values (Tier 2):** *Default expanded width* `192px` (`BoThemeOptions.SizeNavExpanded` / `--bo-size-nav-expanded`); *collapsed icon rail* `56px` (`SizeNavCollapsed` / `--bo-size-nav-collapsed`); default logos ship in `_content/BreezeOn.UI/brand/`. Collapse label: none (no "Minimize" text). Page URL = page name (below).

**Per-application customization:** **Customer Name** (`BrandText`, default `BreezeOn`) and **Customer Logo** (source `customer-logo.svg` → generated `nav-logo.svg` / `favicon.svg` bindings); number of pages, routes, and labels; page icons (except collapse) via `BoNavLink.IconContent` + `BoIcon`; Customer Branding brand colors ([application-theme-palette.md](../foundations/application-theme-palette.md)). **Application Logo** (Home) is a **separate** Application Branding package member — [application-branding.md](application-branding.md). Product apps do **not** supply nav wireframe artwork, ambient treatments, or alternate nav surface compositions.

### Nav surface treatment (locked)

BreezeOn platform identity for the left rail (EAC, INV, QCR, and future hosts). Implemented in SHARED-UI on the `BoAppShell` nav card — not an application customization and not a Home-hub pattern.

| Layer (bottom → top) | Standard |
| --- | --- |
| Primary surface | Fill from **`color-primary`** with a subtle vertical darken toward the bottom (~8% via `color-mix` with black — Primary-derived, not a triad input) |
| Ambient material depth | See [Ambient material-depth philosophy (locked)](#ambient-material-depth-philosophy-locked) — nav scale **1.0×** |
| Architectural wireframe | Single locked stroke-only SVG artboard (A1 scaffold): angular / diagonal open forms only; **no** horizontal structural datum; **no** fills, circles, blobs, logos, watermarks, animation, or per-app artwork. Opacity ramps stronger toward the base (peak ~8%). Decorative: `aria-hidden`, non-interactive. **Nav-exclusive** — [Exclusive navigation geometry (locked)](#exclusive-navigation-geometry-locked) |
| Navigation content | Brand, links, collapse — unchanged stacking above the artboard |

#### Crop-only navigation artwork (locked — regression-sensitive)

**One** SVG artboard sized to the expanded nav width. Expanded shows the full artboard; collapsed **crops** the same artboard through the narrower viewport (same SVG, same coordinates, same composition).

| Must | Must not |
| --- | --- |
| Collapsed = **crop** of the expanded artwork | Reposition, regenerate, simplify, or mirror for collapsed |
| Same geometry Light and Dark | Alternate collapsed-only SVG or second composition |
| Fixed expanded-width artboard + overflow crop | Per-app or per-theme path sets |

Treat crop-only as a **regression gate** for any nav chrome change. Tokens: [tokens.md](../foundations/tokens.md). Platform constants: SHARED-UI `BoNavChromeTokens` (not `BoThemeOptions` / `configureTheme`).

#### Exclusive navigation geometry (locked)

Architectural **wireframe geometry** is exclusive to left-navigation platform chrome (`BoAppShell` nav artboard).

**Prohibit** wireframe / scaffold / stroke-mesh geometry on:

- headers (`BoAppHeader` and regions)
- Process-View context cards
- forms and fields
- sections
- grids / shuffle cards
- dialogs / overlays
- Home hub / nav cards
- content containers / body cards

**Material-depth ambient** may be reused on approved surfaces at the locked scales below. **Wireframe may not.**

#### Ambient material-depth philosophy (locked)

Platform material shading (not decoration):

| Rule | Standard |
| --- | --- |
| Origin | **Upper-left** soft lift; soft complementary darken toward lower-right |
| Intent | Richer material depth — crafted surface, not lighting FX |
| Forbidden | Visible light source, spotlight, bloom, glow, neon, gaming aesthetics, decorative gradient motifs |
| Theme | Same ambient **structure** in Light and Dark (intensity tokens identical; Primary surface carries mode) |
| Ownership | Classification **C** platform chrome — never Step 1, never branding onboarding, never `configureTheme` |

**Approved ambient scale hierarchy** (multipliers of left-nav ambient stop opacities):

| Surface | Scale | Notes |
| --- | --- | --- |
| Left navigation | **1.0×** | Baseline platform chrome |
| Home hub background | **1.5×** | Ambient only — **no** wireframe; locked Home material-depth strength (Intent: [shell.md § Home Background](shell.md#home--navigation-hub-locked-platform-pattern)) |
| Selected tab fill (all `BoTabs`) | **0.4×** | Layered on Tertiary indicator |
| Selected `BoPanelNavigation` card | **0.4×** | Layered on Tertiary selected fill — [panels.md](../layout/panels.md) |
| Process History Feed time stamp | **0.4×** | Layered on Primary time tag — [process-history.md](../patterns/process-history.md) |
| Process-View context cards | **0.25×** | `.bo-card-context` only |

Any future ambient usage **must** justify deviation from this table in STANDARDS in the same change set. Shell / Process View / History: [shell.md](shell.md) · [process-view.md](../patterns/process-view.md) · [process-history.md](../patterns/process-history.md).

### Branding ownership (current)

| Concern | Standard |
| --- | --- |
| Customer Name | Expanded nav `BrandText` ← `customerName` (default **`BreezeOn`**); minimized nav shows logo only (name visually hidden) — Customer Branding |
| Customer Logo | Source **`customer-logo.svg`**; generated **`nav-logo.svg`** bound on **`BoNavPane`** (`NavigationLogoExpandedSrc` / `NavigationLogoMinimizedSrc`) |
| Application Logo | Set on **Home** from **`app-logo.svg`** (`BoNavHub` `ApplicationLogoSrc`) — Application Branding package only; **independent** of Customer Logo |
| Browser Favicon | Generated **`favicon.svg`** from Customer Logo via `IBoBrandingService.BrowserFaviconSrc` (not a separate Step 1 input) |
| Shared state | `BoNavPane` publishes derived nav logos; `BoBrandingBootstrap` applies `BoBrandingOptions` |
| Defaults | Null/whitespace → `BoBrandingDefaults` (`app-logo.svg` / `customer-logo.svg` → `nav-logo.svg` / `favicon.svg`; Customer Name `BreezeOn`) |
| Platform display name | Default org chrome label **`Breeze On`** — [application-branding.md](application-branding.md) |
| Page freeze | Consumes **Customer** minimized nav logo only — [overlays.md](overlays.md) |
| Do not | Configure a freeze-specific logo URL; use Application Logo for page freeze; collect favicon or nav-logo as independent Step 1 inputs; merge Application Logo and Customer Logo into one setting |

**Decoupling (locked):** Application Logo and Customer Logo remain separate packages even when visuals are similar. Nav and favicon placement files are **generated** from `customer-logo.svg`, not independently user-configured Step 1 assets.

### Collapsed nav, tooltips, and accessibility (current)

| Concern | Standard |
| --- | --- |
| Collapsed labels | Link labels and brand text are **visually hidden** (1px clip pattern), **not** `display: none` — they stay in the accessibility tree |
| `BoNavLink.Title` | Optional localized text used as the `title` tooltip **only while the nav is collapsed** (label is visually hidden). Hosts should set it to the localized page label |
| Landmark label | `<nav>` `aria-label` = `Chrome_Aria_Nav` (expanded) / `Chrome_Aria_NavCollapsed` (collapsed) |
| Collapse control | `title` + `aria-label` = `Chrome_Aria_NavCollapse` / `Chrome_Aria_NavExpand`; `aria-expanded` reflects the expanded state |
| Validation badge | `BoValidationFailBadge` `title` = `Chrome_Aria_ValidationFailed` (icon itself `aria-hidden`) |
| Localization | All of the above resolve through `IBoUiLocalizer` (`Chrome_Aria_*` keys in `BoUi.resx` / `BoUi.fr.resx`); product apps with their own resource library supply equivalent strings — [i18n.md](../foundations/i18n.md) |

Accent tokens: [tokens.md](../foundations/tokens.md). Shell regions: [shell.md](shell.md).

**This document is the UX SSOT for left navigation** (structure, fixed behavior, per-app customization, branding, collapsed a11y). The SHARED-UI README no longer carries a left-nav section, and [`public-component-api.md`](https://github.com/Breeze-On/breezeon-system-shared-ui/blob/main/docs/public-component-api.md) holds only the API ([BoNavPane](https://github.com/Breeze-On/breezeon-system-shared-ui/blob/main/docs/public-component-api.md#bonavpane) / [BoNavLink](https://github.com/Breeze-On/breezeon-system-shared-ui/blob/main/docs/public-component-api.md#bonavlink) parameters). Left navigation is **not** a tab / panel-navigation control — see [selection-and-navigation.md](../controls/selection-and-navigation.md).

## Route / URL (hard standard)

Nav page URLs **must match the page name** (lowercase, hyphenated if multi-word). Example: **Components** → `/components`. Do not keep a mismatched demo slug after renaming a nav page.

### AE on left nav (host-built)

When the product registers Application Context, every left-nav `BoNavLink.Href` **must** be AE-preserving via SHARED-UI **`IBoApplicationContextNavigation`** (`WithAeFromCurrent` / `WithAe`). Do not hand-append `AE`. `BoNavLink` does **not** auto-propagate AE — [ae-query-string.md](../../../architecture/app-context/ae-query-string.md) § Propagation. Reference sample: INV `MainLayout`.
