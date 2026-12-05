<!-- Classification: AA; Scope: platform; Domain: UI; Capability: Foundations -->
# UI — Application Theme Palette

Owner: UI

Reusable theming model for per-application visual identity. Does **not** finalize product hex values — it defines which tokens applications may customize, how Light/Dark are structured, how Step 1 brand colors derive the full palette, and how every color is classified for review.

Related: [tokens.md](tokens.md) · [application-theme-palette-governance-checklist.md](application-theme-palette-governance-checklist.md) · [application-branding.md](../shell/application-branding.md) · [application-development-process.md](../../ai/application-development-process.md) · [application-definition.schema.json](../../ai/application-definition.schema.json) · [accessibility.md](accessibility.md) · [shell.md](../shell/shell.md)

**Mandatory:** every BreezeOn application supports **Light** and **Dark** themes (`BoThemeMode` / `IBoThemeModeService`). Applications **cannot** add or remove theme modes through Step 1 configuration.

---

## Goals

1. Stable Theme Palette model before App #2
2. Applications customize identity without Shared UI code changes
3. Platform retains control of structural, text, field, and locked-nav chrome tokens
4. Step 1 collects at most three brand colors; all other palette roles are derived
5. Every color is classifiable, traceable, and exportable for external review

---

## Step 1 theme inputs (application-definition only)

Customer Branding may optionally supply this **all-or-nothing** group:

| Input | Format | Rule |
| --- | --- | --- |
| `primaryColor` | `#RRGGBB` | Six-digit hex only |
| `secondaryColor` | `#RRGGBB` | Six-digit hex only |
| `tertiaryColor` | `#RRGGBB` | Six-digit hex only |

| Omission / validation | Behavior |
| --- | --- |
| All three omitted | Use the complete platform-default Light and Dark palettes from [tokens.md](tokens.md) |
| Any one supplied | Schema requires **all three** — no partial custom palette |
| Modes | Not Step 1 inputs — always Light + Dark |

### Theme persistence protection (locked)

The **only** user-configurable theme inputs that may **ever** be persisted in application-definition are:

- `primaryColor`
- `secondaryColor`
- `tertiaryColor`

Derived values — including hover, pressed, selected, subtle surfaces, borders, foregrounds, **FocusIndicator**, **OnPrimary**, **OnTertiary**, dark-mode counterparts, accessibility variants, and any other generated colors — are **implementation outputs only**. They must **never** become application-definition fields, onboarding inputs, customer-branding fields, or host-configurable triad peers. Future requests to customize generated colors must be handled by changing **palette-generation logic**, not by expanding the schema.

**Agents must not** introduce a `FocusIndicator` (or any Generated Runtime Role) Step 1 / schema / `BoThemePaletteModeConfiguration` field to compensate for palette-generation gaps.

---

## Palette classification matrix (A / B / C)

Every palette-related value belongs to **exactly one** bucket. This matrix is the SSOT catalog for color inventory / export review (“show me all colors used by application X”).

| Bucket | Meaning | Application-configurable? | Generated? | Platform-owned? |
| --- | --- | --- | --- | --- |
| **A. Authoritative Brand Roles** | Step 1 Customer Branding triad when supplied; otherwise platform default accents | Yes (triad only) | No (exact inputs) | Defaults only when triad omitted |
| **B. Generated Runtime Roles** | Deterministic generator / runtime outputs | **Never** | Yes | No (derived from A or platform accents) |
| **C. Platform Standard Roles** | Shared UI structural / system colors apps normally inherit | No (default) | No | **Yes** |

Applications should **default to Platform Standard Roles** unless a documented need exists. Agents must know which colors stay platform-owned vs application-owned.

### A. Authoritative Brand Roles

| Code | Name | Description | Source | App-configurable | Generated | Platform-owned | Typical surfaces |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `Primary` | Primary | Authoritative brand accent | Step 1 `primaryColor` or platform default | Yes (triad) | No | Default only | Nav rail, primary buttons, Theme-Invariant Brand Surfaces |
| `Secondary` | Secondary | Authoritative secondary accent | Step 1 `secondaryColor` or platform default | Yes (triad) | No | Default only | Secondary accent usages |
| `Tertiary` | Tertiary (seed) | Authoritative soft-accent **seed** | Step 1 `tertiaryColor` or platform default | Yes (triad) | No (seed exact) | Default only | Input to theme-derived Light/Dark Tertiary fills |

**Primary identity rule (locked):** the supplied Primary hex is authoritative in **both** Light and Dark by default. Do **not** modify Dark Primary merely because Dark mode is active. Emit a role-specific accessible runtime variant only when exact Primary fails a documented accessibility requirement for a specific role/background pair; retain the supplied hex as authoritative brand value.

**Tertiary theme-derivation rule (locked):** Step 1 `tertiaryColor` is the authoritative **seed** only. Emitted Light and Dark `--bo-color-tertiary` are **Generated Runtime Roles** derived in **OKLCH** from that seed (not exact dual-mode hex; not simplistic HSL lighten/darken). Tertiary is **intentionally** theme-derived.

**Secondary Dark rule (locked):** Secondary uses **role-specific Dark derivation** (not exact Light=Dark). **Primary** is the only exact dual-mode brand identity color. Do **not** expand exact-hex dual-mode preservation to Secondary.

**Tertiary color-identity rule (locked):** Theme-derived Tertiary colors must remain recognizably part of the **same color family** as the configured tertiary seed. Preserve hue identity, visual character, and vibrancy. Reject muddy, grayish, desaturated, beige-washed, or brand-detached results. **Color identity takes precedence over reaching a theoretical lightness target.**

### B. Generated Runtime Roles

| Code | Name | Description | Source / origin | App-configurable | Generated | Platform-owned | Typical surfaces |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `PrimaryHover` | Primary hover | Interaction hover companion | Darken/lighten Primary | Never | Yes | No | Primary button / control hover |
| `Pressed` | Pressed | Pressed companion | Darken Primary (when mapped) | Never | Yes | No | Pressed chrome |
| `TertiaryLight` / `TertiaryDark` | Tertiary (emitted) | Theme-derived soft accent fills | OKLCH derivation from Tertiary seed — Light pale/accessible band optimizer; Dark rich deepen | Never | Yes | No | Selected tabs, BoPanelNavigation, Process-View selected cards, secondary buttons, soft washes |
| `Selected` | Selected | Selected / subtle brand mixes | Tertiary mixes (when mapped) | Never | Yes | No | Soft selected fills |
| `Subtle` | Subtle | Subtle brand wash | Tertiary / canvas mixes | Never | Yes | No | Soft washes |
| `FocusIndicator` | Focus indicator | **Always derived from Primary**; mapped to `--bo-color-field-border-focus` / `--bo-focus-ring` | Exact Primary if ≥3:1 vs adjacent surface; else closest accessible variant | **Never** | Yes | No | Field focus borders, keyboard rings |
| `OnPrimary` | On Primary | Accessible foreground on Primary fills | Best AA on-color (`#FFFFFF` / `#000000`) | Never | Yes | No | Primary buttons, Theme-Invariant Brand Surface glyphs |
| `OnTertiary` | On Tertiary | Accessible foreground on Tertiary fills | BestOnColor(emitted Tertiary) — **contrast vs tertiary background**, not theme mode alone. Light Tertiary ⇒ dark FG; Dark Tertiary ⇒ light FG | Never | Yes | No | Selected header tabs, panel-nav selected, Process-View selected cards, secondary button labels |
| `BorderAccent` | Border accent | Brand-tinted borders when mapped | Primary mix toward card border | Never | Yes | No | Derived border accents |
| `AccessibleVariants` | Accessible variants | Documented substitutions when exact role fails contrast | Generator `AccessibleVariants` list | Never | Yes | No | Review / inventory export |

**FocusIndicator (locked architectural decision):** generated runtime role only. Not an onboarding field, application-definition field, host-configurable palette role, customer-branding field, or peer of Primary / Secondary / Tertiary. Applications never configure it; hosts never register it; agents must not invent an input for it.

### C. Platform Standard Roles (representative)

| Code | Name | Description | Source | App-configurable | Generated | Platform-owned | Typical surfaces |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `Canvas` / `Background` | Canvas | Page behind shell cards | Platform palette | No | No | Yes | Page background |
| `CardBorder` | Card border | Card container border | Platform palette | No | No | Yes | Cards, panels |
| `CardFill` | Card fill | Card container background | Platform palette | No | No | Yes | Cards |
| `NavText` | Nav text | Left-nav labels/icons | Platform palette | No | No | Yes | Nav pane |
| `NavSelected` | Nav selected | Locked Light-stable selected fill | Platform nav-stable | No | No | Yes | Selected nav item |
| `FieldChrome` | Field chrome (rest) | Rest borders, field fill (non-focus) | Platform palette | No | No | Yes | Editable fields |
| `Semantic*` | Semantic status | Success / warning / error / info defaults | Platform palette | Host exception only | No | Yes | Toasts, validation |
| `SaveDiscard` | Save / Discard | Soft action families | Platform palette | No | No | Yes | Footer persistence |
| `NavWireframe` | Nav architectural wireframe | Locked A1 stroke scaffold + stroke opacity | SHARED-UI `BoNavChromeTokens` / artboard SVG | **Never** | No | **Yes** | Left-nav artboard **only** (exclusive geometry) |
| `NavAmbient` | Nav ambient material depth | UL ambient stop opacities (baseline **1.0×**) | SHARED-UI `BoNavChromeTokens` | **Never** | No | **Yes** | Left-nav surface; scaled copies on hub / tabs / PV cards per [navigation.md](../shell/navigation.md#ambient-material-depth-philosophy-locked) |

**Platform chrome exclusivity (locked):** `NavWireframe` and baseline `NavAmbient` are Classification **C**. They are **never** Step 1 inputs, **never** application branding / theme-onboarding decisions, and **never** `BoThemeOptions` / `configureTheme` knobs. Wireframe geometry must not leave the left nav. Ambient structure may be reused only at the approved scale table. Checklist: [application-theme-palette-governance-checklist.md](application-theme-palette-governance-checklist.md).

**Surface ladder (locked):** Platform Standard Roles form a Canvas → Card → Field elevation system in both themes ([tokens.md](tokens.md) § Platform Standard surface ladder). Light steps are subtle (anti-sticker: fields must not read as pasted white tiles). Dark neutrals are **brand-neutral charcoal** (near-zero chroma) — not green-tinted and **not** generated from application brand triads. Brand triad continues to own navigation **Primary fill**, primary actions, FocusIndicator, and Theme-Invariant Brand Surfaces only — **not** wireframe artwork or ambient opacities.

Full structural inventory: [tokens.md](tokens.md). When a custom Primary is active, **field focus** leaves Platform Standard green and is re-derived as Generated Runtime `FocusIndicator` — rest field chrome remains platform-owned unless token architecture already derives it.

---

## Theme-Invariant Brand Surfaces

**Definition:** surfaces whose purpose is **application identity**, not theme expression. They preserve authoritative brand coloration across Light and Dark. Accessibility variants are introduced only when objectively required by documented accessibility rules (same authoritative-vs-variant model as the palette system).

**Initial examples:**

- Home navigation icon surfaces (`BoNavCardStyleHyperlink`; product alias BoNavigationHyperlinks) — **first implementation**
- Future application identity badges
- Future application-branded tiles
- Future application-marketing / showcase surfaces

**Home icon tiles (first implementation):**

| Concern | Standard |
| --- | --- |
| Background | Authoritative Primary (`--bo-color-primary`) — identical in Light and Dark |
| Foreground | Generated OnPrimary (`--bo-color-on-primary`) |
| Theme behavior | Theme-invariant — do **not** derive alternate icon backgrounds per theme; do **not** use platform-default icon treatments when a custom palette is supplied |
| Hover | May emphasize with motion; must not invent a second brand identity color |

This is a **platform category**, not a one-off special case for one control. Standards and agents teach the principle.

---

## Derived Theme Palette roles (summary)

From the three brand colors (or platform defaults), Shared UI (`BoThemePaletteGenerator`) produces matching Light and Dark palettes:

| Role | Classification | Notes |
| --- | --- | --- |
| Primary | A | Exact in Light **and** Dark by default |
| Primary hover | B | Never a Step 1 field |
| Secondary | A (Light exact); Dark may use role-specific derivation | |
| Tertiary seed | A | Step 1 `tertiaryColor` — authoritative brand seed only |
| Tertiary (emitted Light/Dark) | B | OKLCH theme-derived from seed; both modes |
| FocusIndicator | B | From Primary; never configurable |
| OnPrimary | B | AA on-color foreground |
| OnTertiary | B | BestOnColor(emitted Tertiary) — selected tab / panel-nav / Process-View selected FG |
| Pressed / selected / subtle / borders | B | When mapped |
| Success / Warning / Error / Info | C (defaults); optional host override outside Step 1 | Prefer platform defaults |

---

## Deterministic palette generation

Same three `#RRGGBB` inputs **always** produce the same Light and Dark palettes (no LLM improvisation). Implementation: Shared UI `BoThemePaletteGenerator.FromBrandColors`.

### Algorithm (normative)

Parse each input as sRGB 0–255. Primary / Secondary hover paths still use HSL with stable rounding. **Tertiary derivation uses OKLCH** (`BoColorMath.DeriveTertiaryForLight` / `DeriveTertiaryForDark`).

**Light mode:**

1. `Primary` = `primaryColor` (exact)
2. `Secondary` = `secondaryColor` (exact)
3. `Tertiary` (emitted) = **OKLCH soft surface tint** from `tertiaryColor` seed: Header Card icon soft surface, then ≈3% darker (not exact seed hex; not from Primary; no saturation increase)
4. `PrimaryHover` = darken Primary by **12%** relative lightness (clamp 0–100)
5. `Pressed` (when mapped) = darken Primary by **18%** relative lightness
6. `Selected` / subtle surfaces = mix emitted Tertiary toward canvas at fixed ratios (document in generator tests)
7. Border accents from Primary at fixed mixes toward card-border neutral when required
8. `OnPrimary` = `#FFFFFF` or `#000000`, whichever yields higher contrast (WCAG 2.2 AA ≥4.5:1)
9. `OnTertiary` = BestOnColor(emitted Light Tertiary) — expected **dark** FG
10. `FocusIndicator` = exact Primary when ≥**3:1** against the Light field surface; otherwise closest deterministic accessible variant (document in `AccessibleVariants`)

**Dark mode:**

1. `Primary` = **exact** Light / supplied Primary by default. Emit a Dark Primary **runtime accessible variant** only when exact Primary fails a documented accessibility requirement for a specific role/background pair (e.g. AA on-color). Do **not** lighten merely because Dark mode is active.
2. `Secondary` = Light Secondary with saturation preserved; lightness nudged toward **55%** if outside 40–70% (role-specific Dark derivation — not exact-hex dual-mode)
3. `Tertiary` (emitted) = **OKLCH theme-derived** from the same seed via Dark rich-accent deepen (not HSL `SetLightness`)
4. `PrimaryHover` = lighten Dark Primary (runtime) by **10%** relative lightness
5. `OnPrimary` = AA on-color against Dark Primary (runtime)
6. `OnTertiary` = BestOnColor(emitted Dark Tertiary) — expected **light** FG
7. `FocusIndicator` = exact Dark Primary when ≥**3:1** against the Dark field surface; otherwise closest deterministic accessible variant (document in `AccessibleVariants`)
8. Remaining interaction roles follow relative deltas applied to Dark base colors

### Tertiary OKLCH derivation (normative)

Hold seed **hue**. Deterministic clamp + stable hex rounding. Implementation: Shared UI `BoColorMath`. **Never** derive Tertiary from Primary.

**Light hierarchy (locked):**

| Role | Intent |
| --- | --- |
| Header Card icon soft surface | Palest colored surface from the tertiary **seed** (`DeriveHeaderCardIconSoftSurfaceForLight`) — reduced chroma, high lightness. Context Card named soft families keep their existing CSS algorithms/tokens. |
| Light Tertiary | Soft surface tint ≈ **3% darker** (OKLCH L − 0.03) than that Header Card icon soft surface; **same hue family**; **nearly identical chroma**; **do not increase saturation** |
| Secondary | Clear accent (Step 1 / role rules) |
| Primary | Dominant brand color |

**Light Tertiary rules:**

- Source = tertiary seed → Header Card icon soft surface → Tertiary (not Primary).
- Soft surface tint behavior — selected tabs / tertiary fills must feel only slightly more prominent than surrounding surfaces and align with Header Card icon soft backgrounds.
- **Validation:** if a selected tab visually resembles a button, badge, warning state, or accent control, Tertiary is too strong — regenerate with lower saturation and higher lightness.

**Dark Tertiary — rich deepen:**

- Deepen within a rich Dark-accent band; preserve hue; floor chroma to avoid mud/gray; require BestOnColor white ≥4.5:1; remain distinguishable from Dark canvas/card charcoal.

**Selected-state surfaces (Light):**

BoPanelNavigation / tabs / Process-View selected chrome use soft Tertiary tints — clearly selectable but **not** accent-strong. Future apps inherit via generator + Shared UI tokens.

**Anti-results (fail derivation / fail review):** muddy, grayish, brand-detached fills; Light Tertiary that reads as a button/badge/accent; saturation boosts above the Header Card soft surface.

**Authoritative vs accessible variant (locked):**

- Always retain each supplied brand hex as the **authoritative brand color** for documentation and brand identity.
- If that exact hex cannot safely serve a particular role (contrast failure), emit a **role-specific accessible variant** for runtime use and **document** the variant (`AccessibleVariants`).
- Do **not** silently replace or overwrite the supplied input in application-definition.

### Contrast validation

Validate generated foreground/background pairs to **WCAG 2.2 AA** ([accessibility.md](accessibility.md)): text/icons **4.5:1** (large text **3:1**); UI boundaries/focus **3:1**. Generator tests must include exact-Primary dual-mode vectors, FocusIndicator derivation, and failing-contrast cases that produce documented accessible variants.

---

## Representation in host configuration

Step 1 persists only the three brand colors. Host-configurable Theme Palette accents remain:

```text
ThemePalette
  Light:
    Primary, PrimaryHover, Secondary, Tertiary
    [optional] Success, Warning, Error, Info
  Dark:
    Primary, PrimaryHover, Secondary, Tertiary
    [optional] Success, Warning, Error, Info
```

**Not host-configurable:** FocusIndicator, OnPrimary, OnTertiary, hover/pressed/selected (except PrimaryHover as generator output already folded into accents), AccessibleVariants.

Rules:

- Light and Dark are **sibling** objects (dual palettes, one semantic name per role — [tokens.md](tokens.md) § Theme mode).
- Do **not** invent `*-light` / `*-dark` CSS variable name suffixes.
- Omitted brand-color triad → platform default palette for both modes (including platform Focus greens).
- Custom Primary → Shared UI **internally** re-derives FocusIndicator into `--bo-color-field-border-focus` and aligns `--bo-focus-ring`; emit `--bo-color-on-primary`.
- Product hosts apply the derived palette through Shared UI APIs — **no** per-app fork of `breezeon-ui.css`.
- Do **not** write derived roles back into the application-definition instance.

---

## Color inventory / export review

A reviewer must be able to request “show me all colors used by application X” and receive, **without reverse-engineering source code**:

| Field | Source |
| --- | --- |
| Identifier / code | Classification matrix Code |
| Name | Classification matrix Name |
| Current value | Runtime tokens / generator result for that app |
| Origin | Authoritative brand input, generated relationship, or platform default |
| Role classification | A / B / C |
| Description | Matrix Description |
| Generated relationship | e.g. FocusIndicator ← Primary; AccessibleVariants entries |
| Accessibility notes | Contrast rules + documented variants |

**Support in this change set:**

1. This classification matrix (SSOT catalog)
2. Generator `AccessibleVariants` + FocusIndicator / OnPrimary result fields
3. Gallery Theme page should surface authoritative vs generated vs platform values for the active palette (keyed by this matrix)
4. Future optional export of a per-app inventory file may key rows by matrix Codes — document the shape here; full exporter tooling may follow later

Governance gate: [application-theme-palette-governance-checklist.md](application-theme-palette-governance-checklist.md).

---

## Light and Dark structure

| Rule | Standard |
| --- | --- |
| Modes | Light and Dark both required; not Step 1–configurable |
| Switching | Existing `IBoThemeModeService` + cookie persistence |
| Per-mode values | Generated roles may differ between Light and Dark |
| Theme-Invariant Brand Surfaces | Authoritative Primary (+ OnPrimary) identical across modes |
| Derived relationships | Nav background follows Primary; Home wash follows Tertiary; Home **icon tiles** follow Theme-Invariant Brand Surfaces |

---

## Mandatory for every future application

1. Support Light and Dark theme switching
2. Accept three optional brand colors (all-or-nothing) or omit for platform defaults
3. Derive Primary hover, FocusIndicator, OnPrimary, and other Generated Runtime Roles — never collect them as Step 1 fields
4. Keep Application Branding (`applicationLogo`) and Customer Branding (`customerName`, `customerLogo`, three colors) as separate packages ([application-branding.md](../shell/application-branding.md))
5. Pass the [Color Palette Governance Checklist](application-theme-palette-governance-checklist.md)

---

## Agent enforcement (design and implementation)

Before accepting palette-related design or implementation, planning and development agents **must** verify:

1. Focus derives from Primary (generated FocusIndicator); no platform-default focus remains when a custom palette exists
2. Dark Primary equals Light Primary unless a documented accessibility exception / AccessibleVariant exists
3. Theme-Invariant Brand Surfaces preserve authoritative branding across modes
4. No new onboarding / application-definition / customer-branding fields were introduced
5. No Generated Runtime Roles were promoted into configuration inputs or triad peers
6. Palette classification (A/B/C) remains compliant
7. Custom-triad Tertiary is **theme-derived in OKLCH** (Light and Dark); seed remains authoritative; Light Tertiary is a soft tint ≈3% darker than Header Card icon soft surface (same source; no saturation increase; not from Primary)
8. Tertiary color-family identity is preserved (no muddy / gray / brand-detached fills)
9. Selected Tertiary consumers (tabs, BoPanelNavigation, Process-View selected cards) use `--bo-color-tertiary` + `--bo-color-on-tertiary` — never Dark Primary fill for panel-nav selected; never hardcoded FG by theme mode alone
10. Light selected Tertiary must not read as a button/badge/accent; stays aligned with Header Card icon soft surfaces

These gates apply during **plan and build**, not only at bootstrap.

---

## Implementation status

**Shipped configuration surface (Shared UI):**

- Brand-color triad → `BoThemePaletteGenerator.FromBrandColors` → `BoThemePaletteConfiguration` accents + internal FocusIndicator / OnPrimary / theme-derived Tertiary / OnTertiary runtime outputs
- Tertiary seed → OKLCH `DeriveTertiaryForLight` / `DeriveTertiaryForDark` (emitted `--bo-color-tertiary`); authoritative seed retained on the generation result
- Register accents via `Configure<BoThemePaletteConfiguration>(…)` after `AddBreezeOnUI`
- `BoThemeModeService` re-derives field focus / OnPrimary / OnTertiary when custom accents are active
- Theme-Invariant Brand Surfaces: Home `.bo-nav-card__icon` uses Primary + OnPrimary in both modes
- BoPanelNavigation selected: Tertiary + OnTertiary in both modes (not Dark Primary fill)
- Applied without per-app CSS forks

This file remains the model SSOT for classification, Step 1 persistence limits, generation rules, Tertiary theme derivation, and Theme-Invariant Brand Surfaces.
