<!-- Classification: AA; Scope: platform; Domain: UI; Capability: Foundations -->
# UI — Color Palette Governance Checklist

Owner: UI

Reusable formal quality gate for application theme palettes. Elevates palette quality above informal visual review.

**SSOT model:** [application-theme-palette.md](application-theme-palette.md) · **Tokens:** [tokens.md](tokens.md) · **A11y:** [accessibility.md](accessibility.md)

**Use for:** new application onboarding · bootstrap validation · demo readiness · UX review · adoption review · future application audits · planning/development agent gates

---

## Identity

- [ ] Primary is preserved across Light and Dark unless a documented accessibility exception / `AccessibleVariants` entry exists
- [ ] Authoritative brand hex values are retained in documentation even when a runtime accessible variant is emitted
- [ ] Theme-Invariant Brand Surfaces (Home `BoNavCardStyleHyperlink` icon tiles first) use authoritative Primary background + OnPrimary foreground in **both** modes
- [ ] No theme-specific Home icon branding forks

## Focus

- [ ] FocusIndicator is generated from Primary (never an onboarding / schema / host-config input)
- [ ] No platform-default green focus colors remain when a custom palette exists (`--bo-color-field-border-focus` / `--bo-focus-ring`)
- [ ] Keyboard focus across representative forms, navigation, buttons, grids, and dialogs uses the generated focus token
- [ ] FocusIndicator was **not** added as a Step 1 or `BoThemePaletteModeConfiguration` field

## Primary / Secondary dual-mode

- [ ] Primary is exact Light=Dark by default (only exact dual-mode brand identity color)
- [ ] Secondary Dark uses role-specific derivation (not exact Light=Dark)

## Tertiary theme derivation

- [ ] Step 1 `tertiaryColor` is retained as the authoritative **seed**; emitted Light/Dark `--bo-color-tertiary` are OKLCH theme-derived (not exact dual-mode seed hex)
- [ ] Light Tertiary comes from the same tertiary-seed soft-surface source as Header Card icon backgrounds; ≈3% darker; same hue; nearly identical chroma; **no saturation increase**; **not from Primary**
- [ ] Light Tertiary behaves as a soft surface tint (not an accent); selected tabs do not resemble buttons, badges, warnings, or accent controls
- [ ] Theme-derived Tertiary remains recognizably in the seed’s color family
- [ ] Header Card / Context Card icon soft generation keeps existing algorithms/tokens; Light Tertiary aligns visually with that soft hierarchy

## Interactive-state foregrounds

- [ ] Selected header-tab / panel-nav / Process-View selected-card foreground uses `--bo-color-on-tertiary` (BestOnColor of emitted Tertiary), not theme-mode label color alone
- [ ] Light Tertiary fills expect dark FG; Dark Tertiary fills expect light FG (via OnTertiary)
- [ ] BoPanelNavigation selected fill is Tertiary in **both** Light and Dark (not Dark Primary)
- [ ] OnTertiary was **not** added as a Step 1 / host triad peer

## Subjective visual review (required for custom triad)

- [ ] Contrast and accessibility objective checks pass
- [ ] Color identity preserved; source tertiary remains recognizable in both themes
- [ ] Process-View cards / selected navigation surfaces feel vibrant and visually engaging
- [ ] Selected-state surfaces remain obvious and attractive in Light and Dark
- [ ] QCR reference (when applicable): Light selected Tertiary = soft gold tint slightly stronger than Header Card icon soft (not accent-heavy); Dark = rich gold selection that stays selectable

## Platform chrome (Classification C — never Step 1)

- [ ] Navigation **architectural wireframe** is platform-owned and **nav-exclusive** (not on headers, context cards, forms, sections, grids, dialogs, hubs, content containers) — [navigation.md](../shell/navigation.md#exclusive-navigation-geometry-locked)
- [ ] Navigation **ambient** treatment is platform-owned (upper-left material depth; not spotlight/glow/bloom)
- [ ] Ambient **scale table** honored: Nav **1.0×** · Home hub **1.5×** · Tabs / Panel-nav selected / Process-History time stamp **0.4×** · Process-View context cards **0.25×** — [navigation.md](../shell/navigation.md#ambient-material-depth-philosophy-locked) · [tokens.md](tokens.md)
- [ ] Nav wireframe opacity / ambient stop opacities are **not** Step 1, **not** branding onboarding, **not** `configureTheme` / `BoThemeOptions` knobs (`BoNavChromeTokens` only)
- [ ] Crop-only nav artwork: collapsed = crop of the same expanded artboard (no alternate composition)
- [ ] Chrome-exclusive visual treatments (wireframe + nav ambient baseline) were **not** opened as application branding inputs

## Consistency

- [ ] No application-local palette CSS forks (`breezeon-ui.css` remains authoritative)
- [ ] Host registers triad via Shared UI generator / `BoThemePaletteConfiguration` only
- [ ] Platform-default apps (no custom triad) retain platform Primary/focus greens
- [ ] Apps do **not** override Platform Standard surfaces (canvas, card, field fill, border, elevation)
- [ ] Apps do **not** retune nav wireframe, nav ambient, or ship alternate nav artwork |

## Surface hierarchy

- [ ] Light Canvas → Card → Field are distinct with **subtle** ΔL\* steps (documented 0.02–0.06 band); borders reinforce separation
- [ ] Anti-sticker: fields do **not** visually dominate cards or read as disconnected white tiles (forms, grids, dialogs, inline-edit)
- [ ] Dark neutrals are brand-neutral charcoal (near-zero chroma); no green-tinted Class C surfaces; accents remain independent of neutrals
- [ ] Card shadow remains soft; does not create sticker-like field elevation

## Accessibility

- [ ] WCAG validation documented (text/icons 4.5:1; focus/UI 3:1)
- [ ] Any generated accessible variants documented (`AccessibleVariants` with role, authoritative hex, accessible hex, reason)
- [ ] Text AA verified on Canvas, Card, and Field fills in both modes

## Documentation

- [ ] Palette classification matrix (A/B/C) consulted and roles correctly classified
- [ ] All generated variants explained for review
- [ ] Color inventory fields available without reverse-engineering code (identifier, name, value, origin, classification, description, generated relationship, a11y notes) — see [application-theme-palette.md](application-theme-palette.md) § Color inventory

## Agent enforcement

- [ ] Planning agent validated palette compliance during design
- [ ] Development agent validated palette compliance during implementation
- [ ] Bootstrap / adoption review validated palette compliance (this checklist)

---

## Anti-patterns (fail the gate)

- Leaving platform-default focus active when a custom palette exists
- Automatically altering Dark Primary merely because Dark mode is active
- Theme-specific Home icon branding
- Expanding onboarding / application-definition to add FocusIndicator, OnPrimary, hover, or other Generated Runtime Roles
- Promoting Generated Runtime Roles into host-configurable triad peers
- Deriving canvas/card/field/border from each application brand triad
- Application-local surface CSS forks or component hardcoded surface colors
- High-contrast Light field-on-card pairs that create a sticker / pasted-tile reading
- Reintroducing brand-hue tint into Platform Standard Dark neutrals
- Forcing selected-tab / panel-nav text white or black by theme mode when Tertiary contrast requires the opposite
- Using Dark Primary as BoPanelNavigation (or other selected-card) fill instead of theme-derived Tertiary
- Generating Light Tertiary from Primary, or increasing saturation above the Header Card soft surface
- Light Tertiary strong enough to read as a button, badge, warning, or accent control
- Muddy, grayish, or brand-detached theme-derived Tertiary fills
- Excessively muted Context Card accent families that defeat rapid scanning (unless required for a11y)
- Treating nav wireframe / nav ambient / stroke opacity as Step 1 or `configureTheme` branding knobs
- Shipping per-app nav wireframe artwork or a second collapsed-only composition
- Applying architectural wireframe geometry outside left-nav chrome
- Leaving platform chrome multipliers in provisional / “(test)” state in STANDARDS or CSS comments
