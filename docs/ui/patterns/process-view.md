<!-- Classification: AA; Scope: platform; Domain: UI; Capability: ProcessView -->
# Process View

Owner: breezeon-system-shared-ui (platform capability / shared pattern) · product apps supply field composition and header **values/configuration**

Related: [ADR-024](../../../decisions/ADR-024-platform-process-root.md) · [ADR-025](../../../decisions/ADR-025-process-history.md) · [ADR-027](../../../decisions/ADR-027-request-number-and-sequence-allocation.md) · [ADR-028](../../../decisions/ADR-028-process-runtime-ownership-process-engine.md) · [process-runtime](../../../architecture/process-runtime/README.md) · [process-persistence.md](process-persistence.md) · [process-history.md](process-history.md) · [error-messages.md](../shell/error-messages.md) · [ae-query-string.md](../../../architecture/app-context/ae-query-string.md) · [shell.md](../shell/shell.md) · [tokens.md](../foundations/tokens.md)

## Purpose

Standardized **read-only** viewing of a persisted process across applications.

## Mandatory platform pattern

Process View is a **mandatory BreezeOn platform pattern**. New applications include Process View by default unless requirements **explicitly exclude** it. Emerging Process View standards apply to all applications by default (inherit — do not opt in).

Architecture / planning review **must** cover:

1. Header (AppTitle / stacked layout)
2. Subtitle
3. Context Cards
4. **Summary** (`TAB-004`) — first tab and default landing tab; mandatory three-region composition (app slot + platform Open Tasks + Process History Summary Mode) — [§ Summary tab](#summary-tab-locked)
5. Request Details (`TAB-001`)
6. Process History (`TAB-002`)
7. Any future mandatory Process View sections

**Mandatory tab order:** Summary → Request Details → Process History.

**Composition model (locked):** Process View pages are **permanently host-composed**. Shared UI ships primitives, route constants, Summary/History helpers, and non-blocking validation helpers — **not** a platform Process View composition host. Compliance is enforced through this standard, page-development / UX checklists, UI Business Definitions, Gallery examples, and reviews.

**Enforcement:** any deviation from Summary-first, the mandatory Summary composition, the reserved Summary SECs (`SEC-SUMMARY-TASKS`, `SEC-SUMMARY-HISTORY`), or platform ownership of Open Tasks **must be explicitly documented, justified, and approved before implementation**. Silent omission of any mandatory capability is a **platform compliance failure**, not a stylistic choice.

## Route contract

```text
/process-view?AE={ApplicationEnabledGUID}&PGUID={ProcessGUID}
```

- Preserve `AE` via `IBoApplicationContextNavigation`.
- `PGUID` is the companion query parameter for platform process identity.

## Ownership

| Concern | Owner |
| --- | --- |
| Platform capability, shared pattern, route contract, loading/error/read-only rules | breezeon-system-shared-ui |
| Process-View **header** framework — rendering, layout, interactions, responsive behavior, collapse, accessibility, visual styling | breezeon-system-shared-ui |
| Context Card **presence** (non-empty, Status-first) — **mandatory platform compliance** | **Product application (host responsibility)** — Shared UI may offer non-blocking helpers (`BoProcessViewHeaderState.ValidateMandatoryContextCards`); Shared UI does **not** hard-block render for empty/invalid sets |
| Which **non-Status** Context Cards appear; Icon / Label / Value; optional Accent override | Product application |
| Accent **generation / families / tokens** (auto-assign when omitted; Neutral opt-in; palette-derived + starter fallback) | breezeon-system-shared-ui |
| Tabs / sections / fields / body layout composition for the application | Product application |

Applications provide **configuration and data only**. Applications must **not** customize Context Card visuals (fonts, colors, borders, shadows, radii, templates, or card CSS). Branding-aligned accents are delivered through SHARED-UI accent families / theme tokens — not app-level style forks.

## Behavioral contract

| Rule | Contract |
| --- | --- |
| App Title | **`[Request Number] - [Application Name]`** — Request Number via Process Engine formatter ([ADR-027](../../../decisions/ADR-027-request-number-and-sequence-allocation.md)); Application Name = Application Display Name. This is the **Process-View header standard** (exception to inline Home/other-page title patterns). |
| Browser document title | **Request Number only** (not the composite App Title) so branding does not emit `RN - App - App` — [application-branding.md](../shell/application-branding.md) |
| SubTitle | **SSOT for Process-View stacked SubTitle** (typography.md cross-links here — do not duplicate). Contextual line **stacked beneath** App Title (`BoAppHeader` `TitleLayout=Stacked`); **no** `  -  ` separator; **14px**; **font-weight 400** (not bold). Concise value summary without field labels. Fragment separators use **double space** around the pipe (e.g. `PO323409  \|  Supplier 001  \|  Budget A_0001`). `BoAppHeader` Stacked normalizes `|` spacing to that form. Truncate with ellipsis + native `title` when overflowing. |
| Context Cards | **Mandatory** SHARED-UI `BoContextCards` + `BoCardContext` under SubTitle, above header tabs. **Zero cards = invalid** (compliance failure). Card[0] = Status. Preferred: Status + 3 business-context cards — [§ Process-View header](#process-view-header-locked). |
| Footer | **No** page footer / sticky action footer (`ShowFooter=false`) |
| Fields | **Read-only display** — **not** `Disabled` and **not** editable-control chrome for people/lookups. Prefer **display-result parity** with initiation: Number → `BoNumberField` `ReadOnly=true` (same currency/%/decimals/alignment); Date → `BoDateField` `ReadOnly=true` (same `Mode`); multiline → `BoTextArea` `ReadOnly=true`. Lookups → `BoFieldReadOnly` with host-resolved text matching editable closed value (BD `displayFormat`). **People → `BoFieldReadOnly` + `BoPeopleDisplay` (DisplayName only — no email)**; same rule for people values on header Context Cards / SubTitle fragments. **Exception:** people intentionally do **not** mirror editable `DisplayText` (`DisplayName (Email)`) unless requirements explicitly deviate. **Not** `BoPeoplePicker` / `BoDropDownList` on Process View. Request Number uses `BoFieldReadOnly` ([process-request-section.md](process-request-section.md)). See [forms.md § Read-only formatting parity](../controls/forms.md#read-only-formatting-parity-locked). **Typography:** inherit SHARED-UI field chrome only — **same labels** as initiation (10px bold uppercase); flat read-only **values** are 14px Semibold (600) for scanability (not larger type; no app fonts) — [typography.md](../foundations/typography.md). **Truncation:** Process View inherits default non-wrapping read-only scalars (`IsWrapping=false`) via `BoFieldReadOnly` / typed ReadOnly — single-line ellipsis + title only when truncated; no app-local truncation CSS. Set `IsWrapping=true` only when a field intentionally wraps |
| Request Details layout (`TAB-001`) | Mirror initiation **business** sections (e.g. the initiation Request Details section) when the app has them — **same rows/fields and formatting**. Do **not** place **Process Request** on this tab. Do **not** keep a separate Purpose-of-Service section if initiation places Purpose as Request Details Row 4 |
| Section collapse | **Every** Process View `BoSectionMain` / `BoSectionSub` (including grid-owned Main/Sub wrappers) on **Request Details** and **Process History** **must** set `IsCollapsible="true"`. **Exception — Summary tab (`TAB-004`) only:** all Summary sections are **non-collapsible** (`IsCollapsible=false`) — [§ Summary tab exception](#summary-tab-non-collapsible-exception-locked). Unbound `Expanded` defaults **true** (Expanded). Do **not** leave Request Details / Process History sections non-collapsible. Collapse chrome inherits SHARED-UI left-chevron disclosure (`[Chevron] 8px [Icon|Validation] 8px [Label]`) — [sections.md](../layout/sections.md#collapsible-header-chrome-locked) · [process-view collapse](../layout/sections.md#process-view-collapse-locked). Stacked Main peers (including `BoValidationAnchor` + section-owning grids) keep **identical 16px** gaps via peer-position margin rules — [sections.md § Peer spacing](../layout/sections.md#peer-spacing-for-wrapper-owned-mains-locked) |
| Tabs | **Mandatory order:** **Summary** (`TAB-004`, first + default landing) → **Request Details** (`TAB-001`) → **Process History** (`TAB-002`). Process View opens on Summary — [§ Summary tab](#summary-tab-locked) |
| Tab icons | Summary: `SlideTextSparkle` Regular (outlined) 16 — same in every app (`BoProcessViewRoute.SummaryIconName`). Request Details: `Form` Regular 16. Process History: **`Flowchart` Regular (outlined) 16** — same in every app (`BoProcessViewRoute.ProcessHistoryIconName`). Do **not** use `History`. — [icons.md](../foundations/icons.md) |
| Read-only empty values | Empty / null / whitespace-only read-only values display **`-`** (ASCII hyphen-minus), not blank — fields (`BoFieldReadOnly`, typed `ReadOnly`) and Context Card values. — [forms.md § Read-only empty values](../controls/forms.md#read-only-empty-values-locked) |
| Tab placement | **Header only** — `BoAppHeader.TabsContent` → `BoTabs` / `BoTab`; body hosts **`BoTabPanels` only** (cascade selected key). Do **not** place `BoTabs` inside the shell body / main content card. Same rule as [shell.md](../shell/shell.md#header-tabs-optional-page-sections) · [initiation-experience.md](initiation-experience.md). Gallery copy-source: Golden Harnesses → Process View scenario. |
| Process History | **Locked composition:** (1) **Process Request** first (Request Number, Initiator, Requested Date) — **`BoRow` with exactly three field children**, equal default `Weight = 1` — [process-request-section.md](process-request-section.md). Do **not** pad with `BoEmptyField`. Do **not** move Process Request to Request Details. (2) SHARED-UI `BoProcessHistory` (Keyword filter + Feed\|Table mode; Table = `BoProcessHistoryGrid`, Feed = `BoProcessHistoryFeed`) — [process-history.md](process-history.md). The **History tab is unchanged** by the Summary tab (full mode; Summary Mode is Summary-tab only). Display values come from Process Engine `P_GET_ProcessHistoryByProcessGUID` (SHARED-UI display models only; newest-first). |
| AuthZ (v1) | **Locked current posture:** all authenticated users may open Process View pages. AttributeCode / page-catalog Process View AuthZ is deferred until a concrete product requirement exists. |

## Process-View header (locked)

Vertical order inside `BoAppHeader` on Process View:

1. **AppTitle** (stacked)
2. **SubTitle** (stacked, no dash)
3. **Context Cards** (`ContextCardsContent` → `BoContextCards` / `BoCardContext`) + collapse control
4. **Tabs** (`TabsContent`)
5. Header **actions** remain top-right (unchanged)

Use `BoAppHeader` `TitleLayout=Stacked` and `ContextCardsContent`. Hosts push titles and cards through SHARED-UI `BoProcessViewHeaderState` (or equivalent chrome bridge). Clear state when leaving Process View.

### AppTitle / SubTitle

| Concern | Standard |
| --- | --- |
| AppTitle format | `[Request Number] - [Application Name]` |
| SubTitle | Contextual line only; never Application Name (moved into AppTitle); never leading `-`; regular weight (not bold); pipe fragments separated with `  |  ` |
| Non–Process View pages | Keep shell **Inline** title layout (`AppTitle  -  Subtitle`) — [shell.md](../shell/shell.md#header-titles-per-page) |

### Context Cards (`BoCardContext` / `BoContextCards`)

Context Cards are a **lightweight contextual layer** (process identification facts). They are **not** KPI cards and **not** a dashboard.

**Zero Context Cards is invalid** — a platform compliance failure, not a stylistic choice.

**Framework standardizes (behavior / structure):** layout; hierarchy (label vs value); accent **placement** and **usage** (subtle left accent + icon tile soft fill — no large colored surfaces); responsive wrap; order stability; collapse; accessibility; SHARED-UI visual chrome; **palette-derived accent generation** with starter fallback — [tokens.md](../foundations/tokens.md#context-card-accent-mechanism).

**Header vertical rhythm (locked):** stacked Process View uses `--bo-process-view-header-gap` (**10px**) for title-block ↔ context-cards ↔ tabs separation. AppTitle ↔ SubTitle stays **2px**. Do **not** put architectural wireframe on context cards.

**Context Card surface (locked):** flat card-container fill plus upper-left **ambient material depth** at **0.25×** left-nav ambient intensity (same origin/structure as nav ambient tokens). Applies to **all** Process-View header context cards. Material shading only — no SVG wireframe, mesh, glow, or spotlight. Accents/icon tiles remain the primary chromatic cue. Selected tab fill ambient is a separate control standard (**0.4×**) — [shell.md](../shell/shell.md#header-tabs-optional-page-sections).

**Context Card borders (locked):** non-accent sides use standard `--bo-color-card-container-border` at **1px**. Decorative left accent border keeps the accent color at **3px** (1.5× the prior 2px weight). Do not tint the outline with accent.

| Concern | Standard |
| --- | --- |
| Presence | **Mandatory.** `SetCards` / equivalent must push a **non-empty** card list. Empty `Cards` = fail bootstrap / architecture review. |
| Status (first card) | Card **[0] is always Status**. Icon = Fluent `Globe` **Filled** 24. Value may be a **temporary hardcoded** localized string (e.g. `"Processing"`) until a real process-status source exists. |
| Card count | **Preferred:** Status + **3** business-context cards (4 total). **Acceptable:** **3 total** when valid requirements only justify three (still Status-first). |
| Silent requirements | Planning / scaffolding **must automatically propose** Status + at least 3 meaningful cards where possible: key dates, people/ownership, aggregates, monetary values, operational indicators. |
| People / ownership Values | When a card Value is a person, use **`BoPeopleDisplay`** (**DisplayName only** — no parenthetical email), same as Process View people fields. Do **not** bind editable `DisplayText`. Deviation only if requirements explicitly state it — [forms.md](../controls/forms.md#people-picker-bopeoplepicker) |
| Visual ownership | **SHARED-UI exclusively.** Apps may set **Icon**, **Label**, **Value**, and optional **Accent** only. Forbidden: font sizes, colors, borders, shadows, radii, layout variations, custom templates, custom card CSS. |
| Layout | Horizontal card: icon tile left; **LABEL** (all caps) + **Value** (bold, larger, primary focus) stacked right. Value uses standard theme text color. |
| Accent | SHARED-UI derives vibrant families from the application theme triad/palette and **auto-assigns by default** when Accent is omitted (`BoProcessViewHeaderState.SetCards` / `BoContextCards` + `BoCardContext`) — hosts must **not** be required to call the planner. Apps may **override**. Explicit **Neutral** is opt-in only — not the silent default for generated card sets. Starter Blue / Turquoise / Purple / Green remain fallback when brand colors are insufficient. Branding-aligned families are added through SHARED-UI — [tokens.md](../foundations/tokens.md#context-card-accent-mechanism). |
| Order | **Configured order is stable.** Responsive wrap onto additional rows is allowed; **never** reorder cards by viewport, importance, or density. |
| Collapse | SHARED-UI only. Chevron Up when expanded, Chevron Down when collapsed; control on the **tabs row** (far right, vertically centered with tabs). Expanded: titles + cards visible. Collapsed: titles visible, cards hidden. Do **not** collapse AppTitle or SubTitle. Keep children mounted (height/visibility only). Default expanded; bind survives in-page tab changes; resets on route remount (no session/cookie store in v1). |
| Icons | Fluent **Filled** via `BoIcon` at Size **24** by default (Status = `Globe` Filled). Apps supply `IconName`; Regular only when a documented exception applies — [icons.md](../foundations/icons.md) |

### Status card value — temporary boundary

Hardcoded Status **Value** (localized constant such as `"Processing"`) is allowed **temporarily**.

- Do **not** add a Status column to `Global.Process` ([ADR-024](../../../decisions/ADR-024-platform-process-root.md)).
- History `ResponseStatus` ([ADR-025](../../../decisions/ADR-025-process-history.md)) is **not** the Process View Status card source.
- When a product/platform status capability exists, replace the hardcoded string with hydrated text in `BoCardContextModel.Value` — still app/platform-owned Value, not a PE table-shape change under Process View remediation.

### Application accent notes

| App | Accent selection |
| --- | --- |
| **INV** | Explicit Blue / Turquoise / Purple / Green (cool starters) — INV product choice, not a platform mandate. |
| **QCR** | Explicit Gold / Bronze / Burgundy / WarmBrown — **vibrant** warm SHARED-UI families aligned to 49ers-inspired brand language without sports chrome or muted taupe. |

Default for new apps: `BoContextCardAccentPlanner` cool starters unless the app sets explicit accents.

### Context Card quality / score bands

Context Card accents that express quality or score bands (e.g. low/medium/high) derive from the **semantic** `danger` / `warning` / `info` / `success` token families — never hard-coded hex or app CSS. Apps pick a band → family mapping through the card `Accent` override and document it in the app UI BD — [tokens.md](../foundations/tokens.md#context-card-accent-mechanism).

| Band | Semantic family |
| --- | --- |
| Critical / failing | `danger` |
| At risk / needs attention | `warning` |
| Informational / neutral-progress | `info` |
| Healthy / passing | `success` |

### Context Cards vs Summary tab

Header Context Cards provide **process context** (identification facts). The **Summary tab** provides the process **overview** (app key fields / KPI / score sections, platform Open Tasks, and Process History in Summary Mode). They are intentionally separate responsibilities; the Context Card framework stays independent so both coexist without duplicating roles.

## Summary tab (locked)

**Identity:** tab Code `TAB-004`, label **Summary**. It is a **mandatory platform tab**, always the **first** tab and the **default landing tab** when Process View opens (including after Save/Submit handoff and cold open). Mandatory tab order: **Summary → Request Details → Process History**.

### Three-region layout

```text
┌──────────────────────────────┬──────────────────────────────────┐
│ LEFT — app slot              │ TOP RIGHT — Open Tasks           │
│ (application-owned content)  │ SEC-SUMMARY-TASKS (platform)     │
│                              ├──────────────────────────────────┤
│                              │ BOTTOM RIGHT — Process History   │
│                              │ (Summary Mode)                   │
│                              │ SEC-SUMMARY-HISTORY (platform)   │
└──────────────────────────────┴──────────────────────────────────┘
```

| Region | Owner | Content |
| --- | --- | --- |
| **LEFT** | Product application | App-specific summary content: key fields, KPI / score sections, other overview content. Section Codes are app-defined and must not reuse reserved Codes. An intentionally empty slot is **declared** in the app UI BD (never silently omitted) |
| **TOP RIGHT** | Platform | **Open Tasks** — SectionCode `SEC-SUMMARY-TASKS` |
| **BOTTOM RIGHT** | Platform | **Process History (Summary Mode)** — SectionCode `SEC-SUMMARY-HISTORY` — [process-history.md § Summary Mode](process-history.md#summary-mode-locked) |

Summary sections are **non-collapsible** — [§ Summary tab exception](#summary-tab-non-collapsible-exception-locked) (the mandatory collapse rule in [§ Collapsible sections](#collapsible-sections) does not apply on `TAB-004`).

#### Process View Summary-only layout exception (locked)

Applies **only** to the Process View Summary tab (not a general layout pattern):

- The three regions are three peer **`BoShellCard`** containers (`MarginDensity.None`): **left** (app slot), **Open Tasks**, and **History** — same shell primitive as Main Layout floating cards, not nested CSS card clones.
- Gaps between the shells are **4px** (horizontal and vertical) via the Summary grid — nested region shells keep **`margin: 0`** so they do not inherit the body-slot `.bo-app-shell__body .bo-shell-card` shell-margin rule (which would double gaps).
- **Outside** spacing to shell chrome matches other pages: the transparent body host keeps `--bo-space-shell-margin` (**4px**), including the header↔body gap.
- **Inside** padding on each region equals normal body-card content inset (`.bo-app-body` → `--bo-space-md`) and lives on the **region scroll host** (same node as `overflow: auto` / `.bo-scroll`) so the scrollbar sits at the region card edge — [shell.md § Scrollbar chrome](../shell/shell.md#scrollbar-chrome-locked--boscroll-ssot). Header card padding remains the documented Process View / header exception — [shell.md](../shell/shell.md#header-card-padding-locked).
- **Left** shell stretches to the full available Summary height; primary scrollport = left `__card-scroll` + `.bo-scroll`.
- **Open Tasks** (top-right) is **content-sized** (`auto` row) — hug grid + pager; do not force equal half-height with History. Host still uses `.bo-scroll` when it overflows.
- **History** (bottom-right) takes the **remaining** right-column height (`1fr`); primary scrollport = History `__card-scroll` + `.bo-scroll`.
- While Summary is the **active** tab, the outer body `BoShellCard` is a **transparent height host only** (no competing border / background / shadow); the three region shells are the only visible card peers. Other Process View tabs keep the normal body shell chrome.
- Prefer **no page-level scroll** on Summary; overflow is handled inside the shells (primary scrollports).
- The **History Summary shell** fills the **full width** of its (right/bottom) region.
- **Body-fill migration lock:** the normal-page body-card fill-available-slot default must **not** change Summary peer-card sizing, Open Tasks content-sized height, left/Process Details stretch, History remaining height, region-internal `.bo-scroll` ownership, 4px gaps / padding-on-scroll spacing, or the `@media (max-width: 960px)` stack/overflow fallback. Summary remains an explicit shell exception — [shell.md](../shell/shell.md).

#### Summary tab non-collapsible exception (locked)

On Summary (`TAB-004`) **only**, every `BoSectionMain` / `BoSectionSub` (including the platform Open Tasks and History sections and app-slot sections) sets **`IsCollapsible=false`**; content is **always visible**. **Request Details** and **Process History** tabs keep mandatory `IsCollapsible="true"` — [§ Collapsible sections](#collapsible-sections) · [sections.md](../layout/sections.md#process-view-collapse-locked).

### Open Tasks (`SEC-SUMMARY-TASKS`)

| Concern | Standard |
| --- | --- |
| Ownership | **Platform-owned and mandatory.** Apps **must not** remove, rename, replace, or repurpose it (no app content, no alternate label/Code) |
| Icon | `AppsListDetail` (same glyph as My Tasks on Home / navigation) — [icons.md](../foundations/icons.md) |
| v1 behavior | **ReadOnly** `BoGrid`, page size **2**, empty message **"No items to display"**, counter **0** when empty |
| Height | **Content-sized** (Summary right-column `auto` row). The grid + pager hug content; **no dead whitespace** below the grid/pager; History takes remaining height |
| Title | Counter in section title — `Open Tasks ({0})` (v1 stub **0**) |
| Scenarios | **Empty:** empty message + counter, card does not reserve extra row space. **Small** (≤ page size): rows + pager sit at the top of the card with no padding void beneath. **Large** (> page size): paged at 2 rows/page; any overflow scrolls inside the card, not the page |
| Future | Lists open tasks for the **process instance**; the region, Code, and position stay unchanged when data is added |

### Process History on Summary

Bottom-right region hosts `BoProcessHistory` in **Summary Mode** (Comments hidden; Keyword filter hidden; Feed\|Table toggle hidden; Feed locked; status card full remaining Feed width). Section title includes count — `Process History ({N})` — where **N** is the in-memory count of rows already loaded from `P_GET_ProcessHistoryByProcessGUID` (no extra round-trip). The **Process History tab** keeps the full experience (same component; Comments / filter / toggle unchanged) — [process-history.md](process-history.md).

### Summary enforcement

Any deviation from Summary-first, the mandatory Summary composition, the reserved SECs (`SEC-SUMMARY-TASKS`, `SEC-SUMMARY-HISTORY`), or platform ownership of Open Tasks **must be explicitly documented, justified, and approved before implementation**. Silent omission = **platform compliance failure**. Every app Process View UI Business Definition must define the Summary composition — [business-definitions.md](../../business-definitions.md#process-view-summary-composition-compliance).

## Body sections + panel workspaces (locked)

### Collapsible sections

On Process View **Request Details** and **Process History** tabs, **all** form sections are collapsible and default Expanded. **Exception:** the **Summary** tab (`TAB-004`) sections are non-collapsible (`IsCollapsible=false`) — [§ Summary tab exception](#summary-tab-non-collapsible-exception-locked).

- `BoSectionMain` / `BoSectionSub` with `IsCollapsible="true"`
- Grid-owned sections (`BoGrid` `OwnsSection`) must forward `IsCollapsible="true"` (SHARED-UI `BoGrid` exposes the parameter)
- Do not use constant `Expanded="true|false"` without `@bind-Expanded` on user-toggleable sections — [sections.md](../layout/sections.md)

Silent non-collapsible sections on Request Details / Process History are a **platform compliance failure**.

### Nested panel navigation (Topic Details / equivalent)

When Process View embeds `BoPanelNavigation` + keep-alive content under stacked business sections (not as the sole tab root):

```text
BoSectionMain "Topic Details" (IsCollapsible=true)     ← single Main; no ArrowSplit icon on Main
└─ BoPanelHost Layout=Content
   ├─ BoPanel Left
   │  └─ BoSectionSub "Navigation" (IsCollapsible=true)
   │     Icon = ArrowSplit Regular 16 + bo-icon--rotate-90
   │     └─ BoPanelNavigation
   └─ BoPanel Fill → BoKeepAlivePanels
      └─ BoSectionSub "{Selected topic/section title}"  ← content Sub peer to Navigation Sub
```

Match **EAC** feel: when Fill content uses `BoSectionSub`, Left hosts **`BoSectionSub` titled Navigation** with the ArrowSplit icon — never put that icon on the outer Main, and never leave the navigator bare without Navigation section chrome. SSOT hosting rule: [panels.md](../layout/panels.md#bopanelnavigation-navigator-only).

**Hard rules:**

| Concern | Rule |
| --- | --- |
| Single Main | One outer `BoSectionMain` owns the workspace (e.g. **Topic Details**). Do **not** render **Navigation** or the selected topic as separate peer `BoSectionMain`s |
| Navigation chrome | Left panel **must** wrap `BoPanelNavigation` in `BoSectionSub` **Navigation** + ArrowSplit (rotated) when Fill peers are Subs — same as EAC App Config Steps / Data Entities |
| Outer Main icon | Do **not** place ArrowSplit (or any nav icon) on the Topic Details / outer Main header |
| Content placement | Selected topic/section content is Fill keep-alive `BoSectionSub` — not a second Main |
| Host layout | **`BoPanelHostLayout.Content`** — host height = `max(left, fill)`; does **not** suppress `BoAppBody` scroll; Fill content must not be clipped |
| Left scroll | Left panel retains independent scroll for long navigators |
| Single nav item | `BoPanelNavigation.AutoHideWhenSingleItem` (default **true**) hides navigator chrome **and** collapses the Left Navigation panel so Fill is full-width when fewer than two cards — [panels.md](../layout/panels.md#bopanelnavigation-navigator-only) |
| Workspace layout | Full-viewport `BoPanelHostLayout.Workspace` (default) is for sole-tab workspaces (App Config). Do **not** nest Workspace hosts under stacked Process View sections |
| Selected chrome | Theme-derived Tertiary fill + OnTertiary foreground in **both** Light and Dark. Light Tertiary is a **soft surface tint** (aligned with Header Card icon soft hierarchy — only slightly more prominent than surrounding surfaces). Do **not** use Primary as Dark selected fill. — [application-theme-palette.md](../foundations/application-theme-palette.md) · [panels.md](../layout/panels.md#bopanelnavigation-navigator-only) |

Anti-patterns (refuse):

- Peer `BoSectionMain` “Navigation” + peer `BoSectionMain` “Financial Compliance” (or other topic) under a free-floating Workspace `BoPanelHost`
- Bare `BoPanelNavigation` with no **Navigation** `BoSectionSub` when Fill uses Subs
- ArrowSplit (or nav icon) on the outer Topic Details Main instead of the Navigation Sub
- Product CSS that fights body `overflow:hidden` instead of using `Layout=Content`
- Truncating Fill content in a tiny panel scroll region when the host should grow with content
- Dark selected BoPanelNavigation / Process-View topic cards filled with Primary instead of theme-derived Tertiary
- Light selected Tertiary strong enough to read as a button, badge, warning, or accent control

SSOT detail: [panels.md](../layout/panels.md#content-sized-host-locked).

## Validation

1. `PGUID` present and parseable.
2. Row exists in `Global.Process`.
3. `Global.Process.ApplicationEnabledGUID` equals current `AE`.
4. Application extension row exists for that `ProcessGUID`.

On failure: navigate to `/application-error` via `IBoApplicationErrorState` (existing Application Error framework). **Do not** invent custom Process error screens.

## Terminal in v1

Flow: **Create → Save/Submit → Process View**.

Process View is **terminal**. Out of scope: Edit, Resume, Reopen, Withdraw, Delete, return to editable state. Do not design around future editing in v1.

## Page Freeze

Hydrate under `IBoPageFreezeService` to **stable enough** (page-defined; [Stability-First Loading](../shell/overlays.md#stability-first-loading) · [Platform reveal lifecycle](../foundations/motion.md#platform-reveal-lifecycle-locked)). Prefer `CompleteHandoffOrRunAsync` so an initiation Save/Submit handoff stays frozen continuously through route enter, while cold Process View opens still get a fresh freeze. Pass `BoRevealRequest.ForWorkflowSuccess` when arrival intent may match; otherwise profile `None`. See [overlays.md](../shell/overlays.md) · [process-persistence.md](process-persistence.md).

## Workflow-success arrival (locked)

Platform **`WorkflowSuccess` profile** when Process View is reached from a **qualifying workflow-success** redirect (CreateProcess Save/Submit today; CompleteTask later). Profile adapter on platform reveal infrastructure — [motion.md § Platform reveal lifecycle](../foundations/motion.md#platform-reveal-lifecycle-locked) · [Workflow success arrival](../foundations/motion.md#workflow-success-arrival-process-view-only) · [navigation-motion.md](../shell/navigation-motion.md). Decorative motion must not own freeze Hide timing beyond arm-before-Hide frame commits.

| Rule | Contract |
| --- | --- |
| Trigger | Circuit-scoped one-shot intent via `IBoWorkflowSuccessArrivalService.Arm` + `NavigateToProcessViewAfterWorkflowSuccess` after **full commit**; destination `CompleteHandoffOrRunAsync(..., BoRevealRequest.ForWorkflowSuccess)` arms **before** Hide after page stable-enough |
| Host | Product Process View pages wrap content in `BoProcessViewArrival` (profile marker); page owns stable-enough hydrate/paint under freeze; platform owns reveal sequencing (never animate empty shells; never Hide-before-arm) |
| Participants | Header shell card; Summary peer `BoShellCard`s; non-Summary body shell card when Summary is absent. Exclude transparent Summary outer host, nav, footer |
| Ordinary opens | Search / grid / bookmark / deep link / refresh / direct URL — **no** arrival (no Arm) |
| Compose | Body route-enter suppressed while arrival `pending` / `running`; Home hub entrance unchanged |
| Reduced motion | Instant final layout; intent still consumed |
| Forbidden | Product CSS; query/`HistoryEntryState` flags; inferring success from route or freeze depth |
