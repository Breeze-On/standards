<!-- Classification: AA; Scope: platform; Domain: UI; Capability: Foundations -->
# UI — Icons

Owner: UI

Icon technology and the **approved icon sizes** for `BreezeOn.UI`. Related: [tokens.md](tokens.md), [typography.md](typography.md), [navigation.md](../shell/navigation.md), [button.md](../controls/button.md), [accessibility.md](accessibility.md), [normative-tiers.md](normative-tiers.md).

API: [`BoIcon`](https://github.com/Breeze-On/breezeon-system-shared-ui/blob/main/docs/public-component-api.md#boicon) (`Name`, `Variant`, `Size`, `Class`).

Current reality only.

## Technology (Tier 1 — LOCKED)

- **Fluent System Icons through `BoIcon` only.** Product pages never reference Fluent icon types ([ADR-004](../../../decisions/ADR-004-breezeon-ui-abstraction-layer.md)) and never use ad-hoc image icons for nav items, buttons, or controls.
- `Name` = Fluent System Icons name without variant/size (for example `Delete`, `Dismiss`, `Edit`). `Variant` = `Regular` (outlined, default) or `Filled`.
- Icon-only controls use `BoIconButton`, which **requires** an accessible name ([button.md](../controls/button.md), [accessibility.md](accessibility.md)).
- Decorative icons that sit next to a visible label are `aria-hidden`; an icon that carries meaning alone needs a text alternative.

## Size scale (Tier 2 — STANDARD)

`BoIcon.Size` is in px. Use **one** of these; do not invent others.

| Size | Use | Paired text |
| --- | --- | --- |
| **16** | In-control and inline icons: header / section tabs, section header icons, dense row actions, Import Summary severity glyphs, buttons with a leading icon | **13px** label (tabs) / field and body text |
| **20** | **`BoIcon` default**; left-nav page icons; `BoIconButton` default (`IconSize` 20) | Nav label |
| **24** | Larger standalone actions where 20 is too small (rare; `BoIconButton.IconSize` allows 16 / 20 / 24) | — |
| **32** | Home hub destination cards (`BoNavCardStyleHyperlink.IconContent`) — apps always pass Size **32** + **Filled** (platform forces Filled on Home destination cards); hub density may scale the platform icon **tile** | Large card label (Comfortable / Compact) |
| **48** | Error Message Page state badge ([error-messages.md](../shell/error-messages.md)) | Page-level message |

Rules:

1. **Tabs, section headers, buttons with leading icon, grid / card row actions:** 16.
2. **Left nav and default icon buttons:** 20.
3. **Home cards:** apps pass Size **32** and **Filled**. Shared UI forces Filled for Home destination cards (`BoNavCardStyleHyperlink`, non-compact) even if markup says Regular — consumers inherit automatically. **Intent:** stronger landing/destination affordance than outlined left-nav chrome; forcing Filled prevents app drift — [shell.md § Home](../shell/shell.md#home--navigation-hub-locked-platform-pattern). Platform-owned Home hub density may reduce the icon **tile** via hub CSS (Compact / Ultra Compact / Emergency) without product apps inventing off-scale `BoIcon.Size` values. **Error state badges:** 48.
4. Icon and label are **vertically center-aligned**; an empty icon slot collapses (no reserved gap).
5. Do not resize icons with CSS to hit an off-scale size — change `Size` to a scale value. **Exception:** Home hub density tile scaling is platform-owned ([shell.md § Home](../shell/shell.md#home--navigation-hub-locked-platform-pattern)).
6. Failed-validation badges replace the normal icon in the **left icon slot** ([forms.md](../controls/forms.md#fail-badges)).

## Color

Icons inherit `currentColor` from their control (nav: white / black-selected; buttons: variant foreground). Do not set per-icon hex ([tokens.md](tokens.md) palette rule).

## Variants

- Prefer `Regular` for most chrome (including **left nav**). Use `Filled` for Home hub destination cards (locked platform standard — not Regular), Context Cards, status glyphs where the Fluent filled form is the recognized symbol (for example Import Summary severity icons), and for selected / emphasized states defined by a control SSOT.
- Rotated glyphs use the shared modifier (`bo-icon--rotate-90`) rather than a different icon name (Panel Navigation title icon — [panels.md](../layout/panels.md)).

## Initiation chrome icons (Tier 2 — STANDARD)

| Surface | `Name` | `Variant` | Size | Notes |
| --- | --- | --- | --- | --- |
| Summary header tab (Process View) | `SlideTextSparkle` | **Regular** (outlined) | **16** | **Org-wide** Process View Summary tab (`TAB-004`, first/default) — [process-view.md](../patterns/process-view.md#summary-tab-locked) |
| Request Details header tab | `Form` | **Regular** (outlined) | **16** | Default initiation / Process View Request Details tab (`TAB-001`) — [initiation-experience.md](../patterns/initiation-experience.md) · [process-view.md](../patterns/process-view.md) |
| Process History header tab | `Flowchart` | **Regular** (outlined) | **16** | **Org-wide** for all apps — constant `BoProcessViewRoute.ProcessHistoryIconName` — [process-view.md](../patterns/process-view.md) |
| Page footer Save | `Save` | **Filled** | **20** (via `BoIconButton`) | Icon-only Save in `BoPageFooterActions` — [page-footer-actions.md](../patterns/page-footer-actions.md) |

Resolver: Fluent Size16 Form may be missing — `BoIconResolver` aliases Form Size 16 → Size 20. `SlideTextSparkle` Regular is mapped at 16/20/24. `Flowchart` Regular is mapped at 16/20/24/32. Save Filled must be mapped at 16/20/24. Do **not** use `History` for Process History.

## Process-View Context Card icons (Tier 2 — STANDARD)

Context Cards use Fluent **Filled** glyphs via `BoIcon` at Size **24** by default (SHARED-UI `BoCardContext`); Status = `Globe` Filled. Product apps supply the `IconName` only — [process-view.md](../patterns/process-view.md). Suggested names below are examples (INV-oriented); accents/hues are app-selected and are **not** Process-View-required colors.

| Typical fact | Suggested `Name` | Fallback |
| --- | --- | --- |
| Status (**mandatory first card**) | `Globe` | — |
| Date / receive date / start date | `CalendarClock` | `CalendarLtr` |
| People / ownership / auditor | `Person` | `PersonAccounts` |
| Budget / wallet amount | `Wallet` | — |
| Invoice / total amount | `Money` | — |
| Context Cards collapse | `ChevronUp` / `ChevronDown` | — |

Resolver must map Size **24** Filled (and **20** when used) for these names with nearest Fluent fallback when a size is missing.

## Process View Summary section icons (Tier 2 — STANDARD)

| Surface | `Name` | `Variant` | Size | Notes |
| --- | --- | --- | --- | --- |
| Open Tasks section (`SEC-SUMMARY-TASKS`) | `AppsListDetail` | **Regular** | **16** (section header) | Same glyph as My Tasks on Home / navigation — [process-view.md § Open Tasks](../patterns/process-view.md#open-tasks-sec-summary-tasks) |

## Default new-application page icons (Tier 2 — STANDARD)

Unless a plan explicitly overrides IA icons, new product catalogs use these `BoIcon` **Regular** names (see [application-branding.md](../shell/application-branding.md) · [application-development-process.md](../../ai/application-development-process.md)):

| Page | `Name` |
| --- | --- |
| New Request | `AddSquareMultiple` |
| Status Report | `Dashboard` |
| My Tasks | `AppsListDetail` |

**Status Report page vs section icons:** Home/nav/subtitle page icon is **`Dashboard`**. Locked **section** icons on `BoStatusReportPage` are different — Filters `Filter` Regular 16; Report `DataBarVertical` Filled 16 — [status-report.md](../patterns/status-report.md). Do not reuse the page glyph for the Report section.

**Icon registration DoD:** When STANDARDS name a `BoIcon` Name/Variant for a platform surface, SHARED-UI `BoIconResolver` must register that glyph (explicit size entries with nearest Fluent fallback) in the **same change set**. Pattern docs must use resolver tokens, not prose-only names.

Resolver note: Home cards request Size **32**. Many Fluent Regular glyphs ship only at 16/20/24 (Dashboard Regular in Icons 5.0.1 is Size **20** only). `BoIconResolver` must include explicit Size **32** (and nav Size **20**) entries that fall back to the nearest available Fluent size — convention reflection alone will not find a missing Size32 type and the icon will render blank.

## Status Report section icons (Tier 2 — STANDARD)

| Surface | `Name` | `Variant` | Size |
| --- | --- | --- | --- |
| Filters `BoSectionMain` | `Filter` | Regular | 16 |
| Report `BoSectionMain` | `DataBarVertical` | Filled | 16 |
| Export to Excel button | `DocumentTable` | Regular | 16 |

## Excel Tool icon (Tier 2 — STANDARD)

| Surface | `Name` | `Variant` | Notes |
| --- | --- | --- | --- |
| Excel / spreadsheet Quick Actions (EAC Data Entity; Status Report Export) | `DocumentTable` | Regular | ADR-018 Excel Tool family; not `DocumentArrowDown` |

## Future Validation

| Id | Item |
| --- | --- |
| FV-003 | Fluent coupling through icon names — upgrades may rename glyphs; consider an alias layer |
