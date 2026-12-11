<!-- Classification: AA; Scope: platform; Domain: UI; Capability: Foundations -->
# UI — Design tokens

Owner: UI

Shell and accent tokens currently shipped by `BreezeOn.UI`. Related: [shell.md](../shell/shell.md), [navigation.md](../shell/navigation.md), [typography.md](typography.md), [motion.md](motion.md), [forms.md](../controls/forms.md), [sections.md](../layout/sections.md), [overview.md](../overview.md).

Configured via `BoThemeOptions` / `BoThemeProvider` / `IBoThemeModeService`. Font family: [typography.md](typography.md).

**Per-application Theme Palette** (classification A/B/C, FocusIndicator, Theme-Invariant Brand Surfaces): [application-theme-palette.md](application-theme-palette.md) · Governance gate: [application-theme-palette-governance-checklist.md](application-theme-palette-governance-checklist.md).

## Theme mode (locked)

- **Dual palettes, one semantic name per role.** CSS variables stay `--bo-color-primary` (etc.). Do **not** use `*-light` / `*-dark` suffixes on token names or markup.
- `BoThemeMode` = `Light` | `Dark`. `IBoThemeModeService` applies `BoThemePalettes.Light` / `.Dark` onto the active `BoThemeOptions`.
- **Cookie persistence (shipped):** name `bo-theme-mode`; values `light` \| `dark` (lowercase); `Path=/`; `Max-Age≈31536000` (1 year); `SameSite=Lax`; `Secure` when the page is HTTPS; `HttpOnly=false` (JS-readable for Interactive Server restore). Invalid/missing → **Light**. `BoThemeModeService` eagerly restores from the HTTP request cookie when `HttpContext` is available (SSR/prerender) so `BoThemeProvider` first paint matches the saved mode. `BoProviders` hosts `BoThemeModeBootstrap` which calls `InitializeAsync()` once per circuit (JS fallback when the request cookie was unavailable). Hosts must load `_content/BreezeOn.UI/js/bo-theme-mode.js` early (before first paint) so `document.documentElement.dataset.boThemeMode` is set from the cookie; `breezeon-ui.css` paints `html`/`body` canvas backgrounds from that dataset (`#E6EBF0` Light / `#141414` Dark) and hides a mismatched `.bo-theme-root` until mode sync completes — eliminating white-flash / Light FOIT on refresh. **Logout does not clear** `bo-theme-mode` (User Preferences State) — [browser-runtime-behavior.md](../../../architecture/session-and-cache/browser-runtime-behavior.md) · [ADR-033](../../../decisions/ADR-033-session-and-cache-architecture.md).
- Gallery Theme (`/theme`) shows **both** Light and Dark palette values as read-only fields (`BoFieldReadOnly`) under separate Main Sections (Primary, Secondary, Tertiary, Background/Canvas, Card, Field Fill, Border, Field Label). It does not live-recolor the shell; the header theme switch does.

## Palette rules (locked)

1. **Canonical white / black** exist once: `color-semantic-white` (`#FFFFFF`) and `color-semantic-black` (`#000000`) in both modes.
2. Light mode: roles that need pure white or black (**field fill**, **nav text**, **section labels**, etc.) match semantic white/black. **Card fill is not required to be semantic white** — it sits between canvas and field on the Platform Standard surface ladder (see below).
3. Dark mode: surfaces and labels that are not pure white/black use **independent** palette values (e.g. dark card fill, light section labels). Do not invent parallel pure `#FFFFFF` / `#000000` tokens. Dark **neutral surfaces** are brand-neutral charcoal (near-zero chroma) — not brand-hue-tinted and not derived from each app triad.
4. **Any color not listed in this document** must **not** be introduced as a new hex requirement. Update this file in the same change set when a new independent token is intentional.

### Platform Standard surface ladder (Canvas → Card → Field)

Shared UI owns structural surfaces as Class C Platform Standard Roles ([application-theme-palette.md](application-theme-palette.md)). Applications do **not** configure canvas, card, field fill, border, or elevation via brand triad.

| Step | Role | Intent |
| --- | --- | --- |
| Canvas | `color-background` | Recessed page behind shell cards |
| Card | `color-card-container-background` | Content containers / panels / dialogs |
| Field | `color-field-background` | Editable input fill |

**Light hierarchy:** perceptible but **subtle** (anti-sticker). Adjacent fill ΔL\* stays in a **0.02–0.06** band; borders carry more separation than large fill jumps. Reject palettes where fields read as disconnected white tiles on cards. **Dark hierarchy:** three charcoal steps with the same semantic order; accents (Primary / Focus) stay brand- or platform-green independently of neutrals.

**Known gaps (recorded, not rules):** `breezeon-ui.css` still contains some literal hex values that are not named tokens (new work must derive from tokens per rule 4; migration is Minor Implementation). **FV-002:** platform-default Dark FocusIndicator (`#3A6F56`) vs charcoal field fill remains below the 3:1 non-text target; custom Primaries still derive FocusIndicator against `DarkFieldSurface`. Broader Dark UI chrome (toast, field borders) residual audit — [accessibility.md](accessibility.md).

## Color tokens (current)

| Internal code | CSS variable | Light default | Dark default | Description |
| --- | --- | --- | --- | --- |
| `color-semantic-white` | `--bo-color-semantic-white` | `#FFFFFF` | `#FFFFFF` | Canonical white |
| `color-semantic-black` | `--bo-color-semantic-black` | `#000000` | `#000000` | Canonical black |
| `color-section-tab-label` | `--bo-color-section-tab-label` | `#000000` | `#F5F5F5` | Section headers; header-tab default text/icon |
| `color-text-field-label` | `--bo-color-text-field-label` | `#757575` | `#A8A8A8` | Text Field label (10px bold uppercase) |
| `color-field-background` | `--bo-color-field-background` | `#FFFFFF` | `#282828` | Text Field input fill (Platform Standard ladder) |
| `color-caret` | `--bo-color-caret` | `#224D3A` | `#F0F0F0` | Native input `caret-color` (Text / Number / Date) |
| `color-selection-bg` | `--bo-color-selection-bg` | `color-mix(… primary 22%, white)` | `color-mix(… primary-hover 45%, field-bg)` | Native `::selection` background |
| `color-selection-fg` | `--bo-color-selection-fg` | `#242424` | `#F0F0F0` | Native `::selection` foreground |
| `color-field-border-hover` | `--bo-color-field-border-hover` | `color-mix(… primary 40%, border)` | `color-mix(… primary-hover 35%, border)` | Editable field border on hover |
| `color-field-border-focus` | `--bo-color-field-border-focus` | `#224D3A` | `#3A6F56` | Editable field **full** border on focus. Platform defaults shown. With a **custom Primary**, value is the generated **FocusIndicator** (from Primary; ≥3:1 vs field fill) — not left on platform green |
| `color-on-primary` | `--bo-color-on-primary` | `#FFFFFF` | `#FFFFFF` | Generated OnPrimary foreground on Primary fills (buttons, Theme-Invariant Brand Surfaces). Runtime token — not a Step 1 / host accent input |
| `color-background` | `--bo-color-background` | `#E6EBF0` | `#141414` | Page/canvas behind shell cards (Platform Standard) |
| `color-card-container-background` | `--bo-color-card-container-background` | `#F4F6F8` | `#1F1F1F` | Shell and content card fill (Platform Standard; Light near-white, not semantic white) |
| `color-card-container-border` | `--bo-color-card-container-border` | `#B0B8C0` | `#505050` | Card / divider borders (Platform Standard; Light softened after surface-ladder ship — still stronger than pre-hierarchy `#E8EDF1`) |
| `color-primary` | `--bo-color-primary` | `#224D3A` | `#224D3A` | Accent: nav panel fill, primary buttons, Theme-Invariant Brand Surface backgrounds. **Exact dual-mode Primary** (platform Light = Dark `#224D3A`). Custom triad: **exact** supplied Primary in Light **and** Dark by default (AccessibleVariant only when a documented a11y rule requires it — never an automatic Dark lighten) |
| `color-primary-hover` | `--bo-color-primary-hover` | `#1A3A2C` | `#327055` | Primary button hover (Generated Runtime when triad supplied; platform Dark default matches Shared UI `BoThemePalettes.Dark`) |
| `color-secondary` | `--bo-color-secondary` | `#7CF76C` | `#7CF76C` | Secondary accent |
| `color-tertiary` | `--bo-color-tertiary` | `#D8F3DC` | `#3D5C4A` | Soft / selected surface: secondary buttons, tab fills, BoPanelNavigation selected, Process-View selected cards. Platform defaults shown. Custom triad: Light = soft tint ≈3% darker than Header Card icon soft (same tertiary seed; no saturation boost; not from Primary); Dark = OKLCH deepen — [application-theme-palette.md](application-theme-palette.md) |
| `color-nav-selected` | `--bo-color-nav-selected` | `#D8F3DC` | `#D8F3DC` | Selected left-nav item fill — **same as Light tertiary in both modes** |
| `color-nav-logo-divider` | `--bo-color-nav-logo-divider` | `#B0B8C0` | `#B0B8C0` | Horizontal rule under nav brand logos — **same as Light card-container-border in both modes** |
| `color-text` | `--bo-color-text` | `#242424` | `#F0F0F0` | Default body text |
| `color-text-muted` | `--bo-color-text-muted` | `#616161` | `#A8A8A8` | Muted text (e.g. character count) |
| `color-danger` | `--bo-color-danger` | `#C50F1F` | `#E35D6A` | Danger / mandatory asterisk / invalid chrome (SHARED-UI `BoThemePalettes`; Dark must not be overwritten by Light `BoThemeOptions.ColorDanger` — use `ColorDangerDark` for Dark host overrides) |
| `color-success` | `--bo-color-success` | `#0E700E` | `#4ADE80` | Success |
| `color-save-button-background` | `--bo-color-save-button-background` | `#D9F0FF` | `#10354A` | Soft positive Save action fill (Data Entities Actions today) |
| `color-save-button-border` | `--bo-color-save-button-border` | `#7CC7F5` | `#2A89C9` | Save action border |
| `color-save-button-foreground` | `--bo-color-save-button-foreground` | `#0B5F8A` | `#BFE8FF` | Save action label/icon (WCAG AA on fill) |
| `color-save-button-background-hover` | `--bo-color-save-button-background-hover` | `#C5E7FC` | `#154560` | Save action fill on hover |
| `color-save-button-background-pressed` | `--bo-color-save-button-background-pressed` | `#B0DCF8` | `#1A5575` | Save action fill when pressed |
| `color-discard-button-background` | `--bo-color-discard-button-background` | `#FDE2E2` | `#4A1818` | Soft revert Discard action fill (Data Entities Actions today) |
| `color-discard-button-border` | `--bo-color-discard-button-border` | `#F2A4A4` | `#C75D5D` | Discard action border |
| `color-discard-button-foreground` | `--bo-color-discard-button-foreground` | `#A12626` | `#FFD2D2` | Discard action label/icon (WCAG AA on fill) |
| `color-discard-button-background-hover` | `--bo-color-discard-button-background-hover` | `#FBD0D0` | `#5C1E1E` | Discard action fill on hover |
| `color-discard-button-background-pressed` | `--bo-color-discard-button-background-pressed` | `#F8BEBE` | `#6E2424` | Discard action fill when pressed |
| `color-warning` | `--bo-color-warning` | `#C19C00` | `#C19C00` | Alert toast accent / badge gradient |
| `color-info` | `--bo-color-info` | `#0078D4` | `#0078D4` | Information accent (Information toasts) |
| `color-process-context-blue` | `--bo-color-process-context-blue` | `#0078D4` | `#4AA3DF` | Context Card cool starter accent (Blue) — SHARED-UI-shipped; planner default sequence |
| `color-process-context-blue-soft` | `--bo-color-process-context-blue-soft` | `#E5F3FB` | `#16324A` | Context Card soft fill for Blue |
| `color-process-context-turquoise` | `--bo-color-process-context-turquoise` | `#038387` | `#3DB8BC` | Context Card cool starter accent (Turquoise) |
| `color-process-context-turquoise-soft` | `--bo-color-process-context-turquoise-soft` | `#D9F5F5` | `#143838` | Context Card soft fill for Turquoise |
| `color-process-context-purple` | `--bo-color-process-context-purple` | `#5C2D91` | `#A67CDE` | Context Card cool starter accent (Purple) |
| `color-process-context-purple-soft` | `--bo-color-process-context-purple-soft` | `#F0E8F8` | `#2E1A45` | Context Card soft fill for Purple |
| `color-process-context-green` | `--bo-color-process-context-green` | `#0E700E` | `#4ADE80` | Context Card cool starter accent (Green) |
| `color-process-context-green-soft` | `--bo-color-process-context-green-soft` | `#E0F5E0` | `#14351A` | Context Card soft fill for Green |
| `color-process-context-gold` | `--bo-color-process-context-gold` | `#B07E08` | `#F0C94A` | Context Card warm accent (Gold) — vibrant; e.g. QCR Status |
| `color-process-context-gold-soft` | `--bo-color-process-context-gold-soft` | `#FFF6D0` | `#3D3010` | Soft fill for Gold (≥3:1 with accent) |
| `color-process-context-bronze` | `--bo-color-process-context-bronze` | `#C96E28` | `#F0A050` | Context Card warm accent (Bronze / tan) |
| `color-process-context-bronze-soft` | `--bo-color-process-context-bronze-soft` | `#FFE6CC` | `#3A2010` | Soft fill for Bronze |
| `color-process-context-burgundy` | `--bo-color-process-context-burgundy` | `#C41230` | `#FF6B82` | Context Card warm accent (Burgundy — distinct from Primary red) |
| `color-process-context-burgundy-soft` | `--bo-color-process-context-burgundy-soft` | `#FFE5EA` | `#3A1018` | Soft fill for Burgundy |
| `color-process-context-warmbrown` | `--bo-color-process-context-warmbrown` | `#A68620` | `#E0C050` | Context Card warm accent (WarmBrown / olive-gold) |
| `color-process-context-warmbrown-soft` | `--bo-color-process-context-warmbrown-soft` | `#F7F0C8` | `#2E2810` | Soft fill for WarmBrown |
| `color-on-tertiary` | `--bo-color-on-tertiary` | `#000000` | `#FFFFFF` | Generated BestOnColor on emitted Tertiary — selected tab / panel-nav / Process-View selected / secondary-button foreground. Light Tertiary ⇒ dark FG; Dark Tertiary ⇒ light FG (contrast vs fill, not theme mode alone) |
| `color-overlay-scrim` | `--bo-color-overlay-scrim` | `rgba(0,0,0,0.35)` | `rgba(0,0,0,0.35)` | Modal / profile-menu scrim |
| `page-freeze-scrim` | `--bo-page-freeze-scrim` | `rgba(0,0,0,0.28)` | `rgba(0,0,0,0.28)` | Page freeze backdrop tint (`BoThemeOptions.ColorPageFreezeScrim`) |
| `color-nav-text` | `--bo-color-nav-text` | `#FFFFFF` | `#FFFFFF` | Unselected nav text/icon |
| `color-nav-text-selected` | `--bo-color-nav-text-selected` | `#000000` | `#000000` | Selected nav text/icon (black on light selected fill) |
| `color-nav-text-hover` | `--bo-color-nav-text-hover` | `#FFFFFF` | `#FFFFFF` | Unselected nav text on hover |
| `color-nav-hover-background` | `--bo-color-nav-hover-background` | `rgba(255,255,255,0.16)` | `rgba(255,255,255,0.12)` | Unselected nav hover fill |
| `nav-pattern-stroke-opacity` | `--bo-nav-pattern-stroke-opacity` | `0.08` | `0.08` | Peak opacity for locked left-nav A1 wireframe stroke ramp (platform chrome; same Light/Dark) |
| `nav-ambient-light-peak` | `--bo-nav-ambient-light-peak` | `0.28` | `0.28` | Upper-left ambient material light peak (left-nav surface depth) |
| `nav-ambient-light-mid` | `--bo-nav-ambient-light-mid` | `0.12` | `0.12` | Upper-left ambient material light mid stop |
| `nav-ambient-dark-peak` | `--bo-nav-ambient-dark-peak` | `0.187` | `0.187` | Soft lower-right ambient dark peak (UL-biased; not a spotlight) |
| `nav-ambient-dark-mid` | `--bo-nav-ambient-dark-mid` | `0.068` | `0.068` | Soft lower-right ambient dark mid stop |

**Left-nav surface depth (locked platform chrome — Classification C):** the nav card uses a Primary → Primary-darkened (~8% via CSS `color-mix` with black) vertical gradient plus the ambient tokens above, then the A1 architectural wireframe. Surface bottom color is **Primary-derived in CSS** (not a triad/onboarding input). Same geometry and ambient **structure** in Light and Dark — [navigation.md](../shell/navigation.md) § Nav surface treatment. Values are emitted from SHARED-UI **`BoNavChromeTokens`** via `BoThemeProvider` — **not** `BoThemeOptions`, **not** `AddBreezeOnUI(configureTheme)`, **not** Step 1. Do not invent per-app wireframes. Wireframe is **nav-exclusive** — [navigation.md § Exclusive navigation geometry](../shell/navigation.md#exclusive-navigation-geometry-locked).

**Ambient scale hierarchy (locked):** same upper-left ambient **structure**; intensity is surface-specific. Full philosophy: [navigation.md § Ambient material-depth philosophy](../shell/navigation.md#ambient-material-depth-philosophy-locked).

| Surface | Scale vs nav | Implementation |
| --- | --- | --- |
| Left navigation | **1.0×** | `--bo-nav-ambient-*` |
| Home hub | **1.5×** | `calc(var(--bo-nav-ambient-*) * 1.5)` — ambient only, no wireframe |
| Selected tab fill (all `BoTabs`) | **0.4×** | `.bo-tabs__indicator` / fallback `.bo-tab--selected` |
| Selected `BoPanelNavigation` card | **0.4×** | `.bo-panel-nav-item--selected` |
| Process History Feed time stamp | **0.4×** | `.bo-process-history-feed__time-tag` |
| Process-View context cards | **0.25×** | `.bo-card-context` |

No separate triad inputs for these scales. Future surfaces require STANDARDS justification in the same change set.

Legacy aliases still emitted: `--bo-color-surface` → card-container-background; `--bo-color-surface-muted` → background; `--bo-color-border` → card-container-border; `--bo-color-nav-background` → primary.

**Save / Discard action tokens:** soft blue (Save) and soft red (Discard) families for Dirty State Persist/Revert chrome. CSS names stay `--bo-color-*` (no `*-light` / `*-dark` suffixes; not `--semantic-*`). Rest foreground-on-background contrast is WCAG AA (≥4.5:1) in both themes; hover/pressed keep the same foreground on a deeper fill in the same family. The Save / Discard **pattern is platform** ([button.md § Save / Discard](../controls/button.md#save--discard-platform-pattern), [actions-area.md](../patterns/actions-area.md)); these tokens are the platform tokens for that pair. **Consumers today:** the **EAC reference** (Data Entities Actions, mapped onto `.bo-button` in EAC CSS) is the only consumer — do not reuse them for generic Primary / Secondary buttons.

**Nav-stable tokens:** `color-nav-selected` and `color-nav-logo-divider` do **not** follow Dark `color-tertiary` / `color-card-container-border`. They keep Light values so selected page fill and the brand logo divider match Light chrome in Dark mode.

### Context Card accent mechanism

Process View standardizes **accent placement and usage** on `BoCardContext` (**3px** left accent border + soft icon tile; other sides = standard card-container border). Hues are **SHARED-UI-owned** named families — [process-view.md](../patterns/process-view.md).

| Concern | Rule |
| --- | --- |
| Mechanism | SHARED-UI owns how accents render and ships named accent families. Apps may set `BoCardContextAccent` (including explicit **Neutral**) or omit Accent so `BoContextCardAccentPlanner` auto-assigns cool starters. |
| Cool starters | `--bo-color-process-context-{blue\|turquoise\|purple\|green}(-soft)` — planner default sequence. **INV** uses these explicitly as a product choice. |
| Warm families | `--bo-color-process-context-{gold\|bronze\|burgundy\|warmbrown}(-soft)` — brand-aligned overrides (e.g. **QCR** Status→Gold, Start Date→Bronze, Auditor→Burgundy, Budget→WarmBrown). **Vibrant** enterprise metals / earth tones for rapid scanning — not muted taupe and not sports chrome. Accent-on-soft ≥3:1. |
| Vibrancy | Context Card accents must be visually distinctive and intentionally vibrant. Avoid excessively muted palettes unless required for accessibility. Apps may ship unique families via SHARED-UI, but must follow the same placement / soft-tile / contrast principles. |
| Branding / themes | Align Context Card accents through SHARED-UI families (extend tokens/enum when new approved families are needed). Apps must **not** fork card CSS. |
| Default vs Neutral | Auto-assigned accents for mandatory card sets must **not** silently default everything to Neutral. Neutral is **opt-in**. |
| Quality / score bands | Context Card accents that express quality or score bands may derive from the **semantic** `danger` / `warning` / `info` / `success` token families (no hard-coded hex). Band → family mapping is documented in [process-view.md § Context Card quality / score bands](../patterns/process-view.md#context-card-quality--score-bands). |
| Reuse ban | Do **not** reuse `--bo-color-process-context-*` for unrelated badges, alerts, banners, pills, toasts, or buttons. |

## Non-color shell tokens (current)

| Token name | CSS variable | Where used |
| --- | --- | --- |
| `card-container-shadow` | `--bo-shadow-card-container` | Card elevation (palette may vary shadow by mode) |
| `shell-margin` | `--bo-space-shell-margin` | Slim margins on shell cards (default **4px**); **nav right / header bottom / footer top are 0** so adjacent gaps are not doubled |
| `content-card-margin` | `--bo-space-content-card-margin` | Larger margins for in-body content cards |
| `row-inset` | `--bo-space-row-inset` | Inside padding for `BoRow` and each field container (default `4px`) — see [layout.md](../layout/layout.md) |
| `row-gap` | `--bo-space-row-gap` | Gap between field containers in a `BoRow` (default `16px`) — see [layout.md](../layout/layout.md) |
| `page-freeze-blur` | `--bo-page-freeze-blur` | Page freeze backdrop blur radius (default `6px`; `BoThemeOptions.PageFreezeBlur`) |

### Spacing scale

Emitted by `BoThemeProvider` from `BoThemeOptions` (structural — same in Light and Dark). **Tier 2 — STANDARD:** use these tokens for padding, margin, and gap in custom CSS and new controls; do not hardcode other pixel spacing.

| CSS variable | `BoThemeOptions` | Default | Typical use |
| --- | --- | --- | --- |
| `--bo-space-xs` | `SpaceXs` | `4px` | Tight gaps: field label to control, header-tab vertical padding, filter field margin |
| `--bo-space-sm` | `SpaceSm` | `8px` | Tab horizontal padding, compact control padding |
| `--bo-space-md` | `SpaceMd` | `16px` | Gap between header tabs (`--bo-tabs-gap`), default stack / column gap, body padding |
| `--bo-space-lg` | `SpaceLg` | `24px` | Panel host gap (`--bo-panel-host-gap`), generous section separation |

Component spacing tokens built on the scale (change once, applies everywhere):

| CSS variable | Default | Defined as / where used |
| --- | --- | --- |
| `--bo-space-shell-margin` | `4px` | Outer / inter-region margin on shell cards (`SpaceShellMargin`); body uses full shell on all sides |
| `--bo-space-content-card-margin` | `16px` | In-body `BoCard` margin (`SpaceContentCardMargin`) |
| `--bo-space-row-inset` | `4px` | `BoRow` + field container inset (`SpaceRowInset`) — [layout.md](../layout/layout.md) |
| `--bo-space-row-gap` | `16px` | Gap between field containers (`SpaceRowGap`) — [layout.md](../layout/layout.md) |
| `--bo-tabs-gap` | `var(--bo-space-md)` | Gap between header tabs — [shell.md](../shell/shell.md) |
| `--bo-panel-host-gap` | `var(--bo-space-lg)` | `BoPanelHost` gap — [panels.md](../layout/panels.md) |
| `--bo-field-label-gap` | `4px` | Field label to control (fallback literal in CSS; equals `--bo-space-xs`) |
| `--bo-grid-action-col-width` | `4.75rem` (`5.5rem` in Shuffle Card scope) | Grid / action track width |

Section-specific margins (Main: bottom 16px; Sub: top 8px / sides 6px / bottom 4px; body padding 6px) are documented in [sections.md](../layout/sections.md) and follow this scale.

Known gap: some control CSS still carries literal `px` paddings that coincide with scale steps; token alignment is a Future Validation item (FV-013 alongside the type scale).

### Motion tokens

The complete **approved motion token system** (tokens, approved non-token durations, legacy tolerance, rules) is [motion.md § Approved motion tokens](motion.md#approved-motion-tokens-tier-2). Token index (all defined on `.bo-theme-root`):

| CSS variable | Value | Detail |
| --- | --- | --- |
| `--bo-selection-travel-duration` / `-easing` | `240ms` / `cubic-bezier(0.2, 0.8, 0.2, 1)` | [Selection travel tokens](#selection-travel-tokens-current) |
| `--bo-reorder-flip-duration` / `-easing` | `260ms` / `cubic-bezier(0.2, 0.8, 0.2, 1)` | [Reorder motion tokens](#reorder-motion-tokens-current) |
| `--bo-reorder-settle-duration` | `220ms` | [Reorder motion tokens](#reorder-motion-tokens-current) |
| `--bo-route-transition-duration` / `-easing` / `-from-scale` | `160ms` / `ease-out` / `0.98` | [Route transition tokens](#route-transition-tokens-current) |
| `--bo-home-entrance-*` | logo `560ms` / cards `450ms` / `ease-out` / scales `0.7`·`0.8` / stagger `40ms` capped `120ms` | [Home entrance tokens](#home-entrance-tokens-current) |
| `--bo-workflow-arrival-*` | `400ms` / `ease-out` / scale `0.85` / stagger `40ms` capped `120ms` | [Workflow arrival tokens](#workflow-arrival-tokens-current) |

### Corner radius tokens (current)

Emitted by `BoThemeProvider` from `BoThemeOptions` (structural — same in Light and Dark):

| CSS variable | `BoThemeOptions` | Default | Used for |
| --- | --- | --- | --- |
| `--bo-radius-sm` | `RadiusSm` | `4px` | Compact chrome (nav links, collapse hit, profile menu items, toggle segments) |
| `--bo-radius-md` | `RadiusMd` | `8px` | Fields, cards, dialogs, toasts, panels |
| `--bo-radius-full` | `RadiusFull` | `9999px` | Pill / circular **non-button** chrome (theme switch track, circular header icon hits) — **not** header tabs |
| `--bo-button-radius` | *(alias)* | `var(--bo-radius-md)` | **Hard standard for all `BoButton` / `BoIconButton` variants, Shared UI action chrome** (grid toolbar / icon / pager buttons, shuffle card action buttons), **and header / section `BoTabs` selected/hover/indicator chrome**. Not independently tunable — always aliases `--bo-radius-md`. |

**Button corner radius (locked) — token authority:** every `BoButton` / `BoIconButton` (Primary / Secondary / Stealth / Danger, including Dialog footer actions, toolbar actions, Import Summary footer, and product Save/Discard chrome that uses `.bo-button`) uses `--bo-button-radius`. This table is the **single value authority**; behavior rules (no product override of `border-radius` on `.bo-button`, scope) live in [button.md § Corner radius](../controls/button.md#corner-radius--single-authority-tier-2). Circular non-button hits (`.bo-header-actions__icon-btn`, avatars, theme switch thumb) keep `--bo-radius-full` / `50%`. Header tabs use `--bo-button-radius` (**not** `--bo-radius-full`) — [shell.md](../shell/shell.md).

### Reorder motion tokens (current)

Platform motion (not palette-mode-specific). Defined on `.bo-theme-root` in `breezeon-ui.css`. Full behavior: [motion.md](motion.md).

| CSS variable | Value | Used for |
| --- | --- | --- |
| `--bo-reorder-flip-duration` | `260ms` | Sibling FLIP duration; remount deferral |
| `--bo-reorder-flip-easing` | `cubic-bezier(0.2, 0.8, 0.2, 1)` | FLIP + settle easing (selection-travel-aligned) |
| `--bo-reorder-settle-duration` | `220ms` | Dragged-item scale/shadow settle |

### Selection travel tokens (current)

Shared by `BoToggle` / `BoTabs` (and future segmented controls). Defined on `.bo-theme-root`; geometry vars written on the control root by `bo-sliding-selection.js`. Full behavior: [motion.md](motion.md) § Selection travel.

| CSS variable | Value | Used for |
| --- | --- | --- |
| `--bo-selection-travel-duration` | `240ms` | Indicator / thumb travel |
| `--bo-selection-travel-easing` | `cubic-bezier(0.2, 0.8, 0.2, 1)` | Same family as reorder |
| `--bo-selection-travel-x` / `y` / `w` / `h` | JS-written | Indicator geometry |

### Route transition tokens (current)

Shell-owned **platform page arrival** / Application Context enter (`BoAppBody`). Defined on `.bo-theme-root`. Full behavior: [navigation-motion.md](../shell/navigation-motion.md) · [motion.md](motion.md). Subordinate to Home Hub entrance and Workflow Success Arrival when those own reveal.

| CSS variable | Value | Used for |
| --- | --- | --- |
| `--bo-route-transition-duration` | `160ms` | Body content page-arrival duration |
| `--bo-route-transition-easing` | `ease-out` | Body content page-arrival easing |
| `--bo-route-transition-from-scale` | `0.98` | Subtle body + header-card start scale (settle to `1`) |

### Home entrance tokens (current)

Landing-only Home / Navigation Hub entrance token values (`BoNavHub` — Home default card grid **and** Context Selection / `MainContent`). Defined on `.bo-theme-root`. **Behavior SSOT:** [motion.md](motion.md) § Home hub entrance · [shell.md](../shell/shell.md) (this table owns numeric values only).

| CSS variable | Value | Used for |
| --- | --- | --- |
| `--bo-home-entrance-logo-duration` | `560ms` | Application Logo / brand-surface scale + fade |
| `--bo-home-entrance-card-duration` | `450ms` | Destination card scale + fade |
| `--bo-home-entrance-easing` | `ease-out` | Entrance easing (no bounce / overshoot) |
| `--bo-home-entrance-logo-from-scale` | `0.7` | Logo start scale |
| `--bo-home-entrance-card-from-scale` | `0.8` | Card start scale |
| `--bo-home-entrance-stagger` | `40ms` | Preferred per-card delay step |
| `--bo-home-entrance-stagger-max` | `120ms` | Cap so last card starts ≤ 120ms after first |
| `--bo-home-entrance-stagger-step` | computed (fit JS) | Effective step = `min(40ms, 120ms / max(n−1, 1))` |

### Workflow arrival tokens (current)

Process View workflow-success arrival only (`IBoWorkflowSuccessArrivalService` / `BoProcessViewArrival`). Defined on `.bo-theme-root`. Full behavior: [motion.md](motion.md) § Workflow success arrival · [process-view.md](../patterns/process-view.md). Do **not** reuse Home entrance tokens.

| CSS variable | Value | Used for |
| --- | --- | --- |
| `--bo-workflow-arrival-duration` | `400ms` | Participating `BoShellCard` scale + fade |
| `--bo-workflow-arrival-easing` | `ease-out` | Arrival easing (no bounce / overshoot) |
| `--bo-workflow-arrival-from-scale` | `0.85` | Card start scale |
| `--bo-workflow-arrival-stagger` | `40ms` | Preferred per-card delay step |
| `--bo-workflow-arrival-stagger-max` | `120ms` | Cap so last card starts ≤ 120ms after first |
| `--bo-workflow-arrival-stagger-step` | `var(--bo-workflow-arrival-stagger)` | Effective stagger step |
| `--bo-workflow-arrival-card-index` | JS-written | Per-card stagger index |

### Layering and focus tokens (current)

Emitted by `BoThemeProvider` (z-index / focus are fixed values; freeze scrim/blur come from `BoThemeOptions`):

| CSS variable | Value | Used for |
| --- | --- | --- |
| `--bo-z-profile-scrim` | `900` | Profile menu scrim |
| `--bo-z-profile-menu` | `901` | Profile menu panel |
| `--bo-z-dialog` | `1000` | Dialog / Settings overlay |
| `--bo-z-popup-backdrop` | `9998` | `BoDropDownList` / `BoDateField` popup backdrop |
| `--bo-z-popup` | `10000` | Popup panel (above dialogs) |
| `--bo-z-toast` | `11000` | Toasts |
| `--bo-z-page-freeze` | `12000` | Page freeze (above toast) — [overlays.md](../shell/overlays.md) |
| `--bo-focus-ring` | `0 0 0 2px var(--bo-color-field-border-focus)` | Shared keyboard focus ring (buttons, tabs, nav). Uses generated **FocusIndicator** (same token as editable field focus) so custom palettes cannot diverge onto platform green |

### Drop-Down List popup tokens (current)

Emitted on `.bo-ddl__panel` in Shared UI `breezeon-ui.css` (single authority — not product-overridable). Behavior: [forms.md § Drop-Down List](../controls/forms.md#popup-height-option-rows-and-truncation-locked--single-authority).

| CSS variable | Value | Used for |
| --- | --- | --- |
| `--bo-ddl-option-row-height` | `32px` | Authoritative option row pitch (includes vertical margin contribution) |
| `--bo-ddl-options-max-height` | `calc(var(--bo-ddl-option-row-height) * 8)` | Options scroll region cap (~8 visible rows); `bo-popup.js` may shrink further for viewport fit, never expand past this standard |

**Editable field editing chrome (Concept A):** Text / Number / Date (and DDL closed box) use `--bo-color-field-border-hover` / `--bo-color-field-border-focus` for a **full 1px border** focus model, plus `--bo-color-caret` and `--bo-color-selection-*` for native caret/selection styling. Do not introduce custom caret or selection engines. See [forms.md](../controls/forms.md#editing-visuals-and-native-interaction-locked).

## Theme options (`AddBreezeOnUI(configureTheme)`)

`AddBreezeOnUI(opts => …)` registers `IOptions<BoThemeOptions>`; `IBoThemeModeService` reads it and re-applies it after every palette switch (Light ↔ Dark).

| Option group | Behavior |
| --- | --- |
| **Structural** (font family, radii, spacing, row inset/gap, shell/content margins, nav widths, card border width) | **Always applied** in both modes |
| `ColorWarning`, `ColorInfo` | Applied in both modes when non-empty |
| **Light accents** (`ColorPrimary`, `ColorPrimaryHover`, `ColorSecondary`, `ColorTertiary`) | Applied in **Light** only, and only when the value **differs** from the Light palette default (hex compare, case-insensitive). Setting a value equal to the default is a no-op. Step 1 supplies only Primary/Secondary/Tertiary brand colors; `ColorPrimaryHover` is **derived** (blank hover → falls back to `ColorPrimary`). Do not persist hover or other derived roles in application-definition — [application-theme-palette.md](application-theme-palette.md) |
| **Dark accents** (`ColorPrimaryDark`, `ColorPrimaryHoverDark`, `ColorSecondaryDark`, `ColorTertiaryDark`) | Applied in **Dark** only, when set (typically from the brand-color generator). `ColorPrimaryHoverDark` blank → hover uses `ColorPrimaryDark`. When unset, Dark keeps the Dark palette accents. Light accent options never leak into Dark |
| **Success / Danger** (`ColorSuccess` / `ColorDanger`, `ColorSuccessDark` / `ColorDangerDark`) | **Mode-split.** Light applies `ColorSuccess` / `ColorDanger` only in Light. Dark keeps `BoThemePalettes.Dark` (`color-danger` = `#E35D6A`) unless `ColorSuccessDark` / `ColorDangerDark` (or Theme Palette `Dark.Success` / `Dark.Error`) is set. **Never** apply Light `ColorDanger` / `ColorSuccess` in Dark — that wiped Dark danger historically |
| Other color properties (backgrounds, text, nav selected/hover/text, card, border, scrim, …) | Come from the Light/Dark **palette**, not from `configureTheme` |
| **Nav chrome depth** (wireframe stroke opacity, ambient stop opacities) | **Not** `BoThemeOptions`. Platform constants (`BoNavChromeTokens`) only — hosts **cannot** retune via `configureTheme` |

The `*Dark` names exist only as **option properties**; CSS variable names stay mode-agnostic (`--bo-color-primary`). Without `configureTheme`, the Light and Dark palettes apply unchanged.

Shared accents used by nav and buttons: `PrimaryColor` / `TertiaryColor`. Nav surface treatment / exclusive geometry / ambient scales: [navigation.md](../shell/navigation.md). Header tab fills: [shell.md](../shell/shell.md).

**Gallery:** Theme (`/theme`) tabs (order) — Primary, Secondary, Tertiary, Background, Card, Field Fill, Border, Field Label. Each tab stacks two Main Sections: `{Friendly Name} Color (Light Theme)` then `{Friendly Name} Color (Dark Theme)` (same tab icon on each). Each Main contains Sub **Attributes** (`BoFieldReadOnly` Hex / Internal Code / Description; FieldKeys suffixed `Light` / `Dark`) and Sub **Preview** (swatch). Values come from `BoThemePalettes.Light` / `.Dark` (not the active shell mode). Main icons: Primary `PaintBrushSparkle` (Regular); Secondary `ColorFill` (Regular); Tertiary `Eyedropper` (Regular); Background `ImageBorder` (Filled); Card `RectangleLandscape` (Regular); Field Fill `Textbox` (Regular); Border `BorderAll` (Regular — Fluent has no `Border` glyph); Field Label `TextCaseTitle` (Regular).
