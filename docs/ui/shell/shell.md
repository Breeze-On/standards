<!-- Classification: AA; Scope: platform; Domain: UI; Capability: ShellNavigation -->
# UI — App shell

Owner: UI

App chrome standards for applications using `BreezeOn.UI`. Related: [navigation.md](navigation.md), [navigation-motion.md](navigation-motion.md), [tokens.md](../foundations/tokens.md), [overview.md](../overview.md).

## `BoAppShell` (required)

`BoAppShell` is required for apps using this library (Option B: floating nav + header + body + optional footer cards). Product apps compose pages inside the shell; they do not invent alternate chrome.

| Region | Component | Role |
| --- | --- | --- |
| Left nav | `BoNavPane` / `BoNavLink` | Platform navigation chrome on the `BoAppShell` nav card (Primary surface + locked architectural wireframe + ambient material depth; true-crop collapse) — see [navigation.md](navigation.md) § Nav surface treatment |
| Header | `BoAppHeader` | Top header card; **per-page** `AppTitle` / `Subtitle` (host-localized); trailing actions; optional `TabsContent`; Process View may use `TitleLayout=Stacked` + `ContextCardsContent` — [process-view.md](../patterns/process-view.md) |
| Body | `BoAppBody` | Body region inside a floating card; card **fills the available shell body slot** by default (capped to the slot with shell margins). Minimal validated Shared UI recipe: `flex: 1 1 auto` + `min-height: 0` on `.bo-app-shell__body .bo-shell-card` — **no** default `height: 100%` (unnecessary `height: 100%` in nested flex can regress Process View Summary, Workspace panel host, keep-alive tabs, or responsive layouts). When `ShowFooter` is true, the card fills down to the footer with the standard shell-margin gap; when false, it fills to the bottom shell margin / viewport inset. When content exceeds the slot, scroll **inside** the body (`overflow: auto` on `BoAppBody`). **Platform rule:** containers must provide scrollbars when content exceeds their bounds — do not use `overflow: hidden` on `BoAppBody` except intentional exceptions (e.g. Home / nav hub; **visible** workspace `BoPanelHost` — see [panels.md](../layout/panels.md); Process View Summary — see [process-view.md](../patterns/process-view.md)). Those exceptions keep fill + **no** body scrollbar (panels / region shells scroll independently). Hosts inside **hidden** keep-alive tab panels must not disable body scroll for other tabs. **Owns shell navigation motion** (pathname / `AE` enter) — [navigation-motion.md](navigation-motion.md); product apps must not fork route transitions |
| Footer | `BoAppFooter` | Optional per page (`ShowFooter`); when shown, fixed bottom footer card |

### Navigation motion (shell-owned)

**Platform page arrival** (pathname / `AE` / initial attach — fade + scale `0.98`→`1`, `160ms` `ease-out`) is injected automatically through `BoAppShell` → `BoAppBody` on the body transition root **and** the header `BoShellCard` (same `bo-route-enter` tokens; header is not relocated into the body transition). Product applications inherit it by consuming SHARED-UI; they must not create competing route-transition implementations. Suppressed when Home Hub or Workflow Success Arrival owns reveal. Full standard: [navigation-motion.md](navigation-motion.md).

`BoShellCard` provides floating card chrome (border, shadow, `card-container-background`); margin density Shell/Content/None. Token names: [tokens.md](../foundations/tokens.md). Shell floating cards use `--bo-space-shell-margin` (**4px**) for outer and inter-region gaps; nav right, header bottom, and footer top stay **0** so gaps are not doubled. When `ShowFooter` is false, the body card still keeps a full shell margin below it.

### Scrollbar chrome (locked) — `.bo-scroll` SSOT

Shared UI owns platform scrollbar chrome exclusively. **Shared metric custom properties** on **`.bo-theme-root`** (same host as theme color tokens) backing **`.bo-scroll`** are the sole visual SSOT (size, thumb, thumb-hover, track, radius / theme behavior — thin track, card-border thumb, full pill + padding-box clip, hover → text-muted). Metrics must resolve against theme tokens per Light/Dark — do **not** bake Light fallbacks on `:root`. **No product redesign**, **no product-local** `::-webkit-scrollbar` / `scrollbar-width` / `scrollbar-color`, and **no second hard-coded visual recipe** beside those metrics. Future appearance changes update the shared metric source only; all consumers inherit automatically.

| Rule | Expectation |
| --- | --- |
| SSOT | Shared scrollbar metrics + `.bo-scroll` are the Single Source of Truth for scrollbar **appearance** — not an optional utility |
| Primary scrollport | Any Shared UI–owned surface whose primary overflow scrollbar is part of shell/card/panel chrome |
| Ownership | Shared UI **identifies and owns** primary scrollports; when a new surface becomes primary, it adopts `.bo-scroll` (directly or via a Shared UI host) in the **same change set** |
| Consumer | Every primary scrollport must **directly use `.bo-scroll`** or **consume a Shared UI scroll host** that applies `.bo-scroll` |
| New overflow host | Introducing `overflow: auto` / `overflow-y: auto` on a Shared UI surface that owns a visible vertical bar **is** creating a primary scrollport — compose **`.bo-scroll` on the same node** as overflow. Layout-only classes (`__cards-scroll`, `__card-scroll`, etc.) are **not** a substitute for `.bo-scroll` |
| Control-internal consumer | When a Shared UI control scrolls inside engine shadow DOM (editable **`BoTextArea`** → Fluent `::part(control)`), Shared UI applies the **same shared metrics** via scoped selectors — **consumer of the SSOT**, not a second implementation. Do **not** duplicate hard-coded scrollbar pixel/color/radius values |
| Product ban | QCR, INV, EAC, Gallery, and future apps must not implement scrollbar CSS |
| Card-edge placement | When the bar must sit at the floating-card edge, **padding lives on the scroll container** (same node as `overflow: auto`) — do not pad a parent while scrolling a child |
| Stable gutter | `.bo-scroll` sets **`scrollbar-gutter: stable`** so classic vertical bars reserve width up front — overflow must not shrink `clientWidth` or horizontally shift fields/controls when the bar appears. **Omit** stable gutter on control-internal scrollports (e.g. editable Text Area) so typed text does not shift |

**Secondary overflow** (DDL lists, dialogs, nav link lists, grid horizontal scroll, etc.) remains deferred until Shared UI promotes them to primary; products still must not invent chrome for them.

### Scroll overflow affordance (locked) — `.bo-scroll` edge

Primary scrollports also carry a **subtle edge fade/shadow** owned with `.bo-scroll` (same Shared UI ownership as scrollbar chrome). Products must not invent edge fades in `app.css`.

| Rule | Expectation |
| --- | --- |
| Default | On for every primary `.bo-scroll` port |
| Behavior | Content clipped below → bottom edge visible; clipped above → top edge visible; at absolute top/bottom (or no overflow) → that edge off |
| Implementation | Shared UI tokens + soft edge chrome. **Generic** ports: subtle inset on `.bo-scroll`. **Scroll-workspace** ports: metrics stay on `__body.bo-scroll`; visual overlays are owned by `.bo-scroll-workspace__viewport` (workspace chrome), with `data-bo-scroll-edge` mirrored onto `.bo-scroll-workspace` by `bo-scroll-affordance.js` |
| Intensity | Premium / subtle — Light barely noticed consciously; Dark discoverable without drawing attention |
| Opt-out | Documented exceptions only (`data-bo-scroll-edge="off"`); control-internal TextArea metrics consumers stay out |
| Accessibility | Decorative overlays (non-interactive); scrollbar remains the a11y cue; disable under `prefers-reduced-transparency` only (not reduced-motion — edge cues are static) |
| Secondary | Deferred with secondary overflow |

Cross-links: [panels.md](../layout/panels.md) (`.bo-panel__scroll`) · [process-view.md](../patterns/process-view.md) (Summary region scroll hosts) · [status-report.md](../patterns/status-report.md) (Cards scroll workspace — validation host) · [scroll-workspace.md](../layout/scroll-workspace.md) (fill host + anchored footer) · [forms.md](../controls/forms.md) (editable `BoTextArea` control-internal consumer) · [page-development.md](../page-development.md) (checklist) · Shared UI `BoScrollbarChromeAssetsTests` (primary-scrollport inventory + affordance).

**Left-nav card exception (locked):** the nav `BoShellCard` paints platform surface depth on a fixed expanded-width **artboard** (Primary→darkened Primary gradient, upper-left ambient shading, A1 wireframe SVG) behind nav content. Collapsed width **crops** that artboard (same artwork — never a second composition). Home hub uses a flat tertiary-tinted surface (no L→R gradient), the **same ambient origin** at **1.5×** left-nav strength (**locked**), and a quieter dot matrix — **no** architectural wireframe on the hub — [navigation.md](navigation.md) § Nav surface treatment · Home Background below.

Public `Bo*` API / host-integration parameters: [breezeon-system-shared-ui `docs/public-component-api.md`](https://github.com/Breeze-On/breezeon-system-shared-ui/blob/main/docs/public-component-api.md). UX/behavior SSOT remains this STANDARDS `docs/ui/` tree.

## Header actions (locked)

Title row is a flex row: **titles (left)** | **actions (right)**, vertically center-aligned. Default actions via `BoHeaderActions` (override with `BoAppHeader.ActionsContent` when needed).

Order left → right:

| Control | Component | Behavior (current) |
| --- | --- | --- |
| Light / Dark theme | `BoThemeSwitch` | Apple-style switch; `BrightnessLow` (Regular) icon left of track; toggles `IBoThemeModeService` (persists `bo-theme-mode` cookie; see [tokens.md](../foundations/tokens.md)) |
| Settings | Settings icon button in `BoHeaderActions` | Opens centered `BoSettingsDialogHost`: one Main Section **Settings**, two `BoRow`s with `BoDropDownList` (Language, Timezone); apply-on-change via `IBoLocaleService` |
| Profile | `BoProfileMenu` | Circular avatar (initials fallback; platform stores login-refreshed photos in `Identity.UserPhotos`); menu with **Sign out** via SHARED-UI Account endpoints |

Theme mode / dual palettes: [tokens.md](../foundations/tokens.md). Locale prefs: [i18n.md](../foundations/i18n.md).

## Header card padding (locked)

`BoAppHeader` inside padding (platform exception for breathing room):

| Side | Token expression | Approx (md=16 / lg=24) |
| --- | --- | --- |
| Vertical | `calc(var(--bo-space-md) * 0.80)` | ~12.8px |
| Horizontal | `calc(var(--bo-space-lg) * 0.85)` | ~20.4px |

Slight **horizontal emphasis** vs equal scaling. Preserve flex title/actions alignment and responsive wrap. Process View stacked rhythm: `--bo-process-view-header-gap` = **10px** between title block ↔ context cards ↔ tabs (AppTitle↔SubTitle stays **2px**) — [process-view.md](../patterns/process-view.md).

## Header titles (per-page)

`AppTitle` and `Subtitle` are **per page**, supplied by the host from that app’s resource library (Gallery: `BoUi` keys such as `Home_Header_AppTitle`). Do not hardcode user-visible strings.

| Concern | Standard |
| --- | --- |
| `AppTitle` | Required for normal pages; localized. On **Home**, use the **Application Display Name** — [application-branding.md](application-branding.md). On **Process View**, use `[Request Number] - [Application Name]` — [process-view.md](../patterns/process-view.md) |
| `Subtitle` | Optional on most pages. On **Home**, subtitle is **omitted** (**must not** supply a Home subtitle; null/whitespace so the dash hides) — [application-branding.md](application-branding.md). On **Process View**, subtitle is a **contextual** line stacked under AppTitle (no dash; regular weight; pipe fragments use `  |  `) — [process-view.md](../patterns/process-view.md) |
| `TitleLayout` | `Inline` (default): single-line title + subtitle. `Stacked`: AppTitle above Subtitle with **no** separator — required on Process View |
| Dash | **Inline layout only:** shown between a non-empty title and a non-empty subtitle. **Stacked layout:** never show the `  -  ` separator |
| `ContextCardsContent` | Optional full-width region between the title/actions row and tabs. **Process View requires** non-empty `BoContextCards` here (Status-first); collapse chevron sits on the **tabs row** (`ShowContextCardsCollapse`). Accents: SHARED-UI palette-derived generation with starter fallback; apps may override — [process-view.md](../patterns/process-view.md) |

## App shell footer (optional per page)

Footer is **optional per page** via `BoAppShell.ShowFooter` (default `true`). When `ShowFooter` is true, use the fixed bottom footer shell region (`BoAppFooter` / `FooterContent`) — same floating-card chrome family as the header. When false, omit the footer region (gallery: Home, Theme, and non–Status Report Golden Harnesses omit footer; Components keeps Save+Submit; Status Report golden harness uses Export footer).

**Status Report** pages **must** use `ShowFooter = true` with left-aligned Export (`BoStatusReportFooterExport`) — Export-specific; not initiation `BoPageFooterActions` — [status-report.md](../patterns/status-report.md) · [page-footer-actions.md](../patterns/page-footer-actions.md).

**Error Message Pages** (Access Denied and future standardized error states) **must** use `ShowFooter = false` to keep focus on the error experience. Product hosts that render `BoAccessDenied` (via `BoAuthorizeRouteView` or in-page) **must** suppress the footer — EAC implements this as the product host reference ([page-development.md](../page-development.md#product-host-contract-required)).

## Header tabs (optional page sections)

Pages **may omit** tabs. When present, use `BoAppHeader.TabsContent` with `BoTabs` / `BoTab` and body `BoTabPanels` / `BoTabPanel`. **Do not** put page-section `BoTabs` inside the shell body / main content card (including Process View) — header `TabsContent` is mandatory when the page uses section tabs. Tabs are page sections, not left-nav routes. Gallery may nest `BoTabs` inside a body demo **only** as a control/API showcase (e.g. Components → Other → Button for `TabRequested`) — that is **not** page composition guidance ([example-governance.md](../example-governance.md) · [gallery-index.md](../gallery-index.md)). **Choosing Tabs vs Toggle vs Panel Navigation, the selection authority model (`TabRequested` intent / `SelectedTabChanged`), and keyboard / ARIA:** [selection-and-navigation.md](../controls/selection-and-navigation.md). Parameters: [`public-component-api.md` § BoTabs](https://github.com/Breeze-On/breezeon-system-shared-ui/blob/main/docs/public-component-api.md#botabs). For large multi-section **workspace** navigation (App Config, onboarding, admin), use `BoPanelNavigation` + `BoKeepAlivePanels` instead — [panels.md](../layout/panels.md). Do not conflate header tabs with workspace panel navigation.

**Initiation pages:** default Request Details tab uses Fluent **Form** (Regular / outlined) in header `TabsContent`. (Process View opens on **Summary** — [process-view.md](../patterns/process-view.md#summary-tab-locked).) Footer Save+Submit: [page-footer-actions.md](../patterns/page-footer-actions.md) · [initiation-experience.md](../patterns/initiation-experience.md).

**Section-hosted tabs:** When `BoTabs` is placed inside a `BoSectionMain` / `BoSectionSub` body (e.g. EAC Application Configuration area segmentation), Shared UI applies `margin-bottom: var(--bo-space-md)` (~16px) under `.bo-section .bo-tabs` so content is not flush with the strip. Header `TabsContent` is unaffected. Selection chrome: exactly one `bo-tab--selected` at a time — `BoTabs` notifies all registered `BoTab` instances on change (fixed cascading owner + click re-render only the clicked tab otherwise).

**Gallery Error Message (Golden Harnesses):** uses the same tab architecture as Components / Theme **even when only one tab exists** (Access Denied today). This is intentional so future error scenarios are added as tabs in the Golden Harnesses Error Message scenario, not as separate showcase pages.

| Concern | Standard |
| --- | --- |
| Width | Dynamic / content-hug; label nowrap; strip `overflow-x: auto` when tabs exceed the header |
| Content | Icon (`BoIcon`, **16px**) + label (**13px**); vertically center-aligned |
| Default colors | Unselected: `--bo-color-section-tab-label`; transparent background |
| Corner radius | **`--bo-button-radius`** (aliases `--bo-radius-md` / **8px**) — aligned with button chrome; not `--bo-radius-full` |
| Hover (unselected) | Tertiary fill + **`--bo-color-on-tertiary`** foreground + button-radius chrome + lift; selected has no hover; honor `prefers-reduced-motion` (no lift) |
| Selected | Traveling tertiary **indicator** (`.bo-tabs__indicator`) via shared selection travel ([motion.md](../foundations/motion.md)); selected text/icon = **`--bo-color-on-tertiary`** (BestOnColor of theme-derived Tertiary — contrast vs selected fill, **not** theme mode alone). Light/Dark Tertiary fills may differ; OnTertiary follows each fill. **All** `BoTabs` selected fills layer upper-left **ambient** at **0.4×** nav intensity (tertiary remains the base) — same **0.4×** family as selected `BoPanelNavigation` cards and Process History Feed time stamps — [tokens.md](../foundations/tokens.md). |
| Host script | `_content/BreezeOn.UI/js/bo-sliding-selection.js` (same module as `BoToggle`; no tabs-specific script) |
| Vertical separator | Border-token rule centered in the gap between tabs (16px gap) |
| Horizontal divider under titles | **None** (tabs sit under the title row with no rule between) |
| Inside padding | Tab hit: 4px vertical / 8px horizontal |
| Outside spacing | 16px gap between tabs; inside header padding |
| Switch behavior | All panels load together and stay mounted; hide inactive with CSS (no remount/reload); indicator travels; panel content still switches instantly |
| `SelectedTab` | Bindable in-memory key (`@bind-SelectedTab`); defaults to first tab; persists across switches |
| Validation fail chrome | After Submit attempt, tabs whose `TabKey` is in `FailedGroups` show `BoValidationFailBadge` in the **left icon slot** (replaces `IconContent` while failed). Clears live when that group no longer fails (`NotifyFieldChanged`) |

Authoritative detail: this section + [motion.md](../foundations/motion.md) § Selection travel; host script SSOT: [page-development.md](../page-development.md#host-script-inventory-ssot). Library inventory: [public-component-api.md](https://github.com/Breeze-On/breezeon-system-shared-ui/blob/main/docs/public-component-api.md).

## Home / navigation hub (locked platform pattern)

### Purpose

Home is the cross-app **landing / destination IA** surface: a stable, recognizably shared entry point where users choose where to go next. It is **not** a form or workspace page (never Section → Row → Field — those remain [layout.md](../layout/layout.md)). Platform Shared UI owns hub composition, density, fit, equal-height cards, ambient, entrance, and layout-readiness freeze so every product Home feels like the same pattern; apps supply destinations only (routes, labels, Description = destination Subtitle, icon names, Application Logo, palette). Within the supported envelope the hub stays **premium and no-scroll**, with fit-before-reveal and a dedicated landing entrance so Home feels intentional relative to ordinary shell page arrival.

**Hard rule (mandatory BreezeOn Home-page standard):** every product app Home uses `BoNavHub` + one or more `BoNavCardStyleHyperlink` children. Do **not** invent alternate Home chrome (markdown dumps, ad-hoc card grids, Fluent types, custom density/scroll wrappers) unless an **approved deviation** exists.

**Visibility parity (mandatory):** a Home card must **not** advertise a destination the user cannot enter. Show a card only when page-entry authorization for that destination would **Allow**; if entry is denied, hide the card. Same rule for left-nav destinations that project the catalog. Auth SSOT: [page-security-standard.md](../../../architecture/authorization/page-security-standard.md) § Visibility parity.

**Rationale maintenance:** Intent for locked Home rules is maintained in this section (STANDARDS). Do not leave Home WHY only in implementation plans.

### Home documentation map

| Topic | SSOT |
| --- | --- |
| Purpose, layout, distribution, density, envelope, ambient, cards, ownership | **This section** |
| Home / nav visibility vs page-entry Allow | [page-security-standard.md](../../../architecture/authorization/page-security-standard.md) § Visibility parity |
| Archetype summary | [page-archetypes.md](../patterns/page-archetypes.md) § Home |
| Build checklist | [page-development.md](../page-development.md#home-pages) |
| Application Logo / Description = Subtitle / default icon **names** | [application-branding.md](application-branding.md) |
| Home icon Filled Size 32 | [icons.md](../foundations/icons.md) |
| Theme-Invariant icon tiles | [application-theme-palette.md](../foundations/application-theme-palette.md) |
| Entrance tokens / remount | [motion.md](../foundations/motion.md) § Home hub entrance · [tokens.md](../foundations/tokens.md) |
| Body page-arrival suppress vs hub entrance | [navigation-motion.md](navigation-motion.md) · [motion.md](../foundations/motion.md) |
| Page Freeze layout-readiness gate | [overlays.md](overlays.md) § Page freeze · [ux-conventions.md](../patterns/ux-conventions.md) |
| Ambient scale table | [navigation.md](navigation.md) § Ambient |
| Gallery composition example | [gallery-index.md](../gallery-index.md) · [overview.md](../overview.md) · route `/` |
| Local Golden Harnesses (developer tooling; not normative) | Gallery `/golden-harnesses` · Shared UI README |
| Shared UI API | [public-component-api.md](https://github.com/Breeze-On/breezeon-system-shared-ui/blob/main/docs/public-component-api.md) (`BoNavHub`) |

### Ownership (locked)

| Concern | Owner |
| --- | --- |
| Card count, routes, labels, Description (= destination Subtitle), icon **names**, Application Logo **asset**, theme palette, **which cards/nav links are visible** (Allow-only; never advertise denied entry) | **Product app** (policy + catalog; must match page-entry Allow) |
| Card distribution, density cascade, equal-height, margins/insets, viewport fit, first-reveal gate, premium entrance | **`BoNavHub`** (Shared UI) |
| Destination card chrome (non-compact Home); Filled force; Theme-Invariant icon tile | **`BoNavCardStyleHyperlink`** (Shared UI) |
| `ShowFooter = false`; body scroll suppress while `.bo-nav-hub` present | **`BoAppShell` / `BoAppBody`** (host wiring + Shared UI shell) |
| Body page-arrival suppress while `.bo-nav-hub` present | **`BoAppBody`** |
| Page Freeze veil host | **`IBoPageFreezeService`** / `BoProviders` |
| Holding/releasing freeze for hub fit / stable-enough geometry | **`IBoPageLifecycle`** + `BoRevealProfile.HomeEntrance`; **`BoNavHub`** is the platform geometry/entrance adapter (does not reimplement the veil) |
| Application Logo **placement/sizing** (`min(80cqh, 80%)`) | **`BoNavHub`** |
| Normative Home rules / Intent | **STANDARDS this section** — not Gallery, not in-progress plans |

**Layout-readiness sequence (default card grid):** `IBoPageLifecycle` + `HomeEntrance` → Freeze visibly established → product `MarkStableEnough` → hub geometry settle + entrance arming while withheld → freeze Hide → first visible frame is final geometry (or entrance from that geometry); entrance settle is decorative after reveal. Context Selection / `MainContent`: freeze until first entrance frame can paint (no density fit). Do not invent a second veil. Policy: [overlays.md § Stability-First Loading](overlays.md#stability-first-loading).

### Components

| Component | Role |
| --- | --- |
| `BoNavHub` | Full-height two-panel host: left cards + right brand logo; owns card distribution, density, viewport fit, centering |
| `BoNavCardStyleHyperlink` | Destination card (internal SPA or external URL) |

### Shell / body (Home)

| Concern | Standard | Intent |
| --- | --- | --- |
| Footer | `ShowFooter` = **false** on Home (**must**) | Landing is destination IA, not an edit/submit workspace — no sticky Save/Submit |
| Body card | Fills the available shell viewport slot; **no** body scrollbar while `.bo-nav-hub` is present | Hub owns the slot; ordinary body scroll would break the landing composition |
| Scrolling | Within the supported envelope: **no** page scrolling, **no** nav-panel scrolling, **no** nested scrolling. Density degradation is the only fit strategy. Do **not** introduce scroll fallbacks. | Scroll fallbacks invite product wrappers and destroy landing stability; density step-down is the fit strategy |
| Body padding | Hub host clears default body padding; panel padding lives on hub columns | |
| Typeface | Org default (**Calibri**) — no per-component override | |

### Hub layout (locked)

| Concern | Standard | Intent |
| --- | --- | --- |
| Desktop panels | **n ≤ 4:** **~33% · ~67%** (`1fr` / `2fr`); **n > 4:** **true 50% · 50%** (`1fr` / `1fr`) — left cards, right brand | Few destinations stay in a readable single-column band; at **5+** the hub splits so cards and brand share space without horizontal scroll |
| Mobile (`≤768px`) | **n ≤ 4:** hub stacks to one column — cards first, brand below. **n > 4:** hub panels remain **true 50/50** (cards | brand) with the same 2 card-column grid as desktop; density cascade still applies; hub `overflow: hidden` (no mobile scroll fallback). Do **not** restate desktop ~33/67 ratios as a stacked layout. | Matches shipped hub CSS: mobile `1fr` stack applies when 1-col; 5+ column selectors keep side-by-side panels |
| Left column | Transparent over hub background; navigation area **horizontally + vertically centered** in the column whenever possible | |
| Card distribution | Owned by `BoNavHub`: **n ≤ 4 → 1 column** (centered ~22rem band, ~33/67 panels); **n > 4 → hub panels true 50/50** with 2 equal card columns; **left card edge locked** to the 1-col inset (`(hub/3 − 22rem) / 2`, nav-collapsed reference width) so 4→5 expands right only; left-region right margin 0 so center gap cards→logo equals right outer margin; fill L→R/T→B; partial final rows centered | Left-edge lock keeps the left margin from jumping at 4→5; center gap matches the right outer margin for visual balance |
| Column geometry owner | **Runtime:** `data-bo-nav-cols` written by `bo-nav-hub-fit.js`. **First-paint FOUC only:** `:not([data-bo-nav-cols]):has(.bo-nav-hub__grid > .bo-nav-card:nth-child(5))` — must not compete after attach | One runtime owner; gated `:has` prevents 1-col→2-col flash before JS |
| Outer margins | **Left** inset uses the **same** Card distribution formula (`(hub/3 − 22rem) / 2`, nav-normalized) for both 1-col and 2-col — do not recompute from panel width | Same left-edge stability as card distribution |
| Gap between cards | Density-dependent fluid `clamp`; thin horizontal rule between cards **only** in single-column layouts | |
| Panel padding | Shared fluid inset on **both** left (cards) and right (brand) panels so logo centering and left/right visual weight stay balanced | |
| Equal-height cards | All destination cards in the default hub grid share one height (fit engine equalizes after density); description length must not make one card taller | Scan rhythm / grid alignment — one card’s copy must not dominate height |
| Description display | **Max two visible lines** with ellipsis truncation; longer text may still be authored (no character-limit validation). Soft guidance: write descriptions to fit roughly two lines at standard card width | Prefer **truncation + reserved two-line block** over variable-height cards; clamp preserves equal height at Comfortable while density step-down remains the viewport fit strategy |

### Density cascade (locked — platform-owned)

`BoNavHub` automatically selects density from available space. Evaluation order is **strictly downward** within a fitting cycle (no mid-pass oscillation):

| Mode | Content | Notes |
| --- | --- | --- |
| Comfortable | Icon + title + description | Baseline padding/gap |
| Compact | Icon + title + description | Reduced spacing/type |
| Ultra Compact | Icon + title | Description + in-card rule hidden |
| Emergency | Icon only | Tightest spacing; may further scale within Emergency; accessible name remains `Label` (and Description when authored) |

Fit engine (`bo-nav-hub-fit.js`): first fit runs **synchronously on attach** (no post-paint 1-col flash); later cycles use debounced ResizeObserver. Monotonic Comfortable → Compact → Ultra Compact → Emergency per cycle when **height** or **card count** changes. **Nav expand/collapse** (width-only) updates nav-normalized left inset + frozen pad/gap px (cqi evaluated against the collapsed-nav reference width) — it must **not** re-cascade density, re-equalize card heights, or glide the card region horizontally/vertically. A later distinct cycle (true viewport height / content change) may re-evaluate density from Comfortable.

**First reveal:** Under `BoRevealProfile.HomeEntrance`, `BoNavHub` (default card grid) participates as a platform adapter: `data-bo-nav-fit="pending"` (`visibility: hidden`) until sync first fit + geometry settle complete, arms entrance while withheld, then promotes `ready` + `data-bo-nav-enter="running"`; lifecycle releases freeze so the first **visible** frame is final geometry (or entrance from that geometry). Entrance settle after reveal is decorative. Observer-driven density refits stay queued until after reveal. Before JS sets `data-bo-nav-cols`, a gated `:has(...nth-child(5))` first-paint rule may apply 50/50; after attach, **only** `data-bo-nav-cols` owns column geometry. Users must not see an intermediate one-column structure that later becomes two-column. **Intent:** stable-enough geometry gating — not a navigation spinner and not a second visual veil. Policy SSOT: [overlays.md § Stability-First Loading](overlays.md#stability-first-loading) · [navigation-motion.md](navigation-motion.md).

**Premium entrance (landing-only):** Logo scales/fades ~70%→100% (`560ms` ease-out); cards ~80%→100% (`450ms` ease-out) with capped stagger (last card delay ≤ `120ms`). Tokens: `--bo-home-entrance-*` ([motion.md](../foundations/motion.md) · [tokens.md](../foundations/tokens.md)). Shell body page arrival (route-enter) is **suppressed while `.bo-nav-hub` is present** — Home default grid **and** Context Selection / `MainContent`. Remount (including soft nav back to Home or `/select-context`) replays entrance; resize / nav toggle / density re-fit must not. `prefers-reduced-motion: reduce` → freeze then instant final layout. Context Selection skips the density fit engine but **uses the same entrance** (logo + main-slot cards). **Intent:** remount replay keeps return-to-Home intentional; resize/density refit must not re-animate.

### Supported envelope

| Concern | Standard |
| --- | --- |
| Supported card counts | **1–12**. Algorithm may generalize; **1–12** is the platform **design contract** (guaranteed). |
| Within envelope | No page / nav-panel / nested scrolling. |
| Outside envelope | Behavior is **not guaranteed** and must **not** drive Home standard design decisions. No scroll fallback for outside-envelope cases. |

**Envelope authority:** The **1–12** contract is owned by this section — not by any Gallery route. Shared UI (`BoNavHub` + `bo-nav-hub-fit.js` + hub CSS) owns runtime behavior within the envelope. Gallery Home (`/`) is the **composition** working example ([example-governance.md](../example-governance.md)); it does **not** prove every count 1–12. Do not treat a Gallery density/count-matrix page as evidence SSOT.

### Background (locked — theme tokens only)

| Layer | Standard | Intent |
| --- | --- | --- |
| Base surface | Flat tertiary tint: `color-mix(tertiary 40%, card-container-background)` — **no** left→right multi-stop gradient | Hub is not a second left-nav artboard; no L→R multi-stop gradient on Home |
| Ambient material depth | Same upper-left origin / structure as left-nav ambient ([navigation.md](navigation.md) § Ambient material-depth philosophy); strength = nav ambient × **1.5** (**locked** Home hub scale). Material shading only — not spotlight, glow, bloom, wireframe, or decorative lighting | **1.5×** is the locked Home material-depth strength (richer than nav **1.0×**, not decoration); apps must not tune it |
| Dot texture | 18px dot matrix; soft mask ramps visibility **0% → 40%** of hub width (peak from 40%); opacity Light **0.36**, Dark **0.40** | Current values only |
| Card bloom | Quiet radial behind the card stack (card-container + low tertiary) so cards stay the focal point | |
| Dark mode | Same structure; palette via `IBoThemeModeService` / dual tokens | |

### Brand / right panel (locked structure; **Application Logo**)

| Concern | Standard |
| --- | --- |
| Concept | **Application Logo** — represents the **application**, not the customer/tenant — [application-branding.md](application-branding.md) |
| Host | `BoNavHub` **`ApplicationLogoSrc`** (preferred) **or** `BrandContent` (custom fragment wins when set). `LogoSrc` is a **legacy alias** of Application Logo — when both are set, `ApplicationLogoSrc` wins. Binding path: [application-branding.md](application-branding.md) |
| Logo cell | Square sized to **`min(80cqh, 80%)`** (height-led so nav width changes do not resize/recenter the logo); `object-fit: contain` |
| Alt text | `LogoAlt` required whenever an Application Logo src is set (localized) |
| Asset | Per-app Application Logo (`app-logo.svg`) under that app’s `wwwroot` — Application Branding package; independently configured from Customer Logo |
| Do not | Hardcode another app’s logo; invent a different right-panel layout; share a single config binding with Customer Logo; rely on branding options alone without passing `ApplicationLogoSrc` into `BoNavHub` |

### `BoNavCardStyleHyperlink` (locked chrome)

| Parameter | Required | Notes |
| --- | --- | --- |
| `Label` | Yes | Primary title — localized |
| `Description` | Yes | Supporting copy — localized; **must equal** the destination page header **Subtitle** (same string / resource key) — [application-branding.md](application-branding.md) |
| `Hyperlink` | Yes | Internal route or absolute URL |
| `IsExternal` | When external | Default `false` |
| `IconContent` | Yes (Home) | Prefer `BoIcon` (~Size **32**, **Filled**); platform forces Filled for Home destination cards even if author passes Regular; never Fluent types from product apps. **Intent:** stronger landing/destination affordance than outlined left-nav chrome; forcing Filled prevents app drift — variant SSOT [icons.md](../foundations/icons.md) |
| `Badge` / `Category` / `Footer` | Optional | Extensibility only |

| Concern | Standard |
| --- | --- |
| **Internal** (`IsExternal` false) | SPA: `NavigationManager.NavigateTo`; same-tab; no full browser refresh |
| **External** (`IsExternal` true) | New tab; `rel="noopener noreferrer"` |
| Card chrome | `--bo-color-card-container-*` fill/border/shadow; hover lift ~200ms + light tertiary wash |
| Header row | Icon tile + **large label** on one row, vertically centered |
| Icon tile | **Theme-Invariant Brand Surface** (first implementation): centered **Filled** glyph; fluid size via `clamp`/`cqi`; **Primary background + OnPrimary foreground in Light and Dark (identical identity)**; resting Primary ambient shadow at **~35%** (`color-mix`); hover may emphasize with motion/deeper ambient but keeps Primary + OnPrimary — [application-theme-palette.md](../foundations/application-theme-palette.md). Product alias: BoNavigationHyperlinks → this component |
| In-card rule | ~**90%** width horizontal rule under header |
| Description | Same chrome as Text Field label: **10px**, bold, **uppercase**, `--bo-color-text-field-label`; **two-line clamp + ellipsis**; reserved two-line block for equal-height alignment (see Hub layout Intent) |
| Description authoring | Soft recommendation only: keep copy within roughly two lines at standard Home card width — **no** character-count rule, **no** validation, **no** authoring enforcement |
| Equal height | Platform standard for Home hub destination cards (same height across the hub grid) — see Hub layout Intent |
| Fluid type | Label / icon / padding use `clamp` + container `cqi` so zoom/narrow columns stay inside the card |
| Focus | Visible primary focus ring |

### Per-app vs locked

| Locked (all apps) | Per-app only |
| --- | --- |
| `BoNavHub` + `BoNavCardStyleHyperlink` composition | **Number of cards** and destination routes |
| ≤4 ~33/67 / 5+ 50/50, full-height body, no Home footer | **Card labels**; descriptions **= destination page subtitles** (still required when Ultra Compact/Emergency hide them visually) |
| 1-col ≤4 (~33/67) / true 50/50 hub panels + 2-col cards (5+) + density cascade + no-scroll fit + equal-height cards + 2-line description clamp | **Application Logo** asset + alt text (independent of Customer Logo) |
| Home header: **no subtitle** | **Card icons** (`BoIcon` Name; apps pass Size **32** **Filled**) |
| Flat tertiary hub surface + **1.5×** ambient + dot texture + card bloom | **Application Display Name** as Home `AppTitle` |
| Card chrome, header/rule/description styles | Customer Branding brand colors → derived Theme Palette ([application-theme-palette.md](../foundations/application-theme-palette.md)) |
| Internal SPA vs external new-tab rules | Left-nav page set + Customer Logo / Customer Name |
| Dual Light/Dark via theme mode | |

**Not per-app:** inventing a different Home layout, custom Home grids/density/scroll wrappers, using Fluent UI types in product pages, hardcoding user-visible strings, or putting form Section→Row on Home instead of the hub.

### Gallery reference

breezeon-system-shared-ui Gallery Home (`/`): four cards (Components, Theme, Golden Harnesses, Google external); `ApplicationLogoSrc="brand/app-logo.svg"`; `ShowFooter` false. **Composition working example only** — not proof of every envelope count 1–12. Implementation SSOT: `breezeon-ui.css` (`.bo-nav-hub*`, `.bo-nav-card*`) + `bo-nav-hub-fit.js`.

## Error Message Pages

**SSOT:** [error-messages.md](error-messages.md) — framework purpose, enforceable rules (best-effort route metadata, minimal Support Details, application-agnostic shared components, footer off, showcase ≡ production), Access Denied content standard, Access/Support Details, lifecycle for new error types.

SHARED-UI owns `BoAccessDenied` + `.bo-error-message*` foundation; Gallery Golden Harnesses → Error Message scenario is the authoritative showcase. Do not invent speculative shared base components until a second scenario needs a shared Blazor API.

## Overlays

Dialogs, Settings, toasts, and **page freeze** (`IBoPageFreezeService`) are hosted once in `BoProviders`. Full overlay SSOT (including BoPageFreeze API, z-index, a11y, nesting): [overlays.md](overlays.md).

## Toasts (`IBoToastService`)

Top-right toast stack hosted in `BoProviders` (`BoToastHost`).

| Variant | Accent / icon |
| --- | --- |
| `Success` | Green + `CheckmarkCircle` |
| `Alert` | Amber + `Warning` |
| `Information` | Blue + `Info` |
| `Error` | Danger + `ErrorCircle` |

| Concern | Standard |
| --- | --- |
| API | `ShowAsync(variant, mainLabel, bodyLabel?, autoDismissMs?)` (default ~5s) |
| MainLabel | Bold; `--bo-color-text` (black in Light, near-white in Dark) |
| BodyLabel | Optional; line break under Main; ~13px; field-label grey (`--bo-color-text-field-label`) |
| Layout | Compact horizontal card (~300px max); wider icon column with soft 3D disc + filled glyph; labels right; icon centered on the disc |
| Motion | Slide+fade in/out from the right (~200–220ms) |
| Dismiss | Click toast (or Enter/Space/Escape) dismisses; auto-dismiss remains |

Gallery Submit uses **Alert** (not Error): Main `Validation_MandatoryFieldsToast` (“Mandatory fields are required”); Body `Validation_MandatoryFieldsToastBody` (“Required information is missing. Review and complete all required fields.”) — see [forms.md](../controls/forms.md).
