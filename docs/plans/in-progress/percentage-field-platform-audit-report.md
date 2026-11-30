<!-- Classification: AA; Scope: platform; Domain: UI; Capability: Controls -->
# Percentage field platform audit report

One-time audit per Percentage Platform Standard §9.2. Scope: `breezeon-system-shared-ui`, `breezeon-system-admin-eac`, `breezeon-busops-const-qcr`, STANDARDS docs. Date: 2026-11-30.

No `P`/`P0`/`P2` format strings found. Excluded: layout `WidthPercent`, `BoRow`/`BoNumberField.Weight` layout shares, CSS colour `%`, SQL `LIKE '%'`, Shared UI internal ×100/÷100.

## Findings

| Repo | Path | Class | Notes | Remediation |
| --- | --- | --- | --- | --- |
| QCR | `NewRequest.razor` Weight `@bind-Value` + `IsPercent` | **DEFECT** | UI `WeightPercent` (20) bound as fraction → **2000%** | Convert at bind with `BoNumberDisplay.ToFraction` / `ToUiPercent` |
| QCR | `ProcessView.razor` `Value="@(row.Weight * 100m)"` + `IsPercent` | **DEFECT** | Double conversion on stored fraction | Pass `row.Weight` unchanged |
| QCR | `QcrTopicCatalog` default `20m` via NewRequest | **DEFECT** | Cascade of bind defect | Fixed with NewRequest bind conversion |
| QCR | `NewRequest.razor` `{total:0}%` literal | **DEFECT** | Ad-hoc `%`; bypasses Shared UI | `BoNumberDisplay.Format` / ReadOnly `BoNumberField` IsPercent |
| QCR | `QcrReviewTopicsGrid` | **OK** | Correct `ToFraction` at boundary | Prefer platform `BoNumberDisplay.ToFraction` / `ToUiPercent` |
| QCR | UI-scale `WeightPercent` + sum==100 validation | **LATENT** | Correct only while model is UI-scale | Prefer fractional model long-term; short-term keep convert-at-bind |
| EAC | `TranslationSettingsWorkspace` `PercentOfDefault…%` | **LATENT** | Integer 0–100 + literal `%`; fragile if moved to `IsPercent` | Format via `BoNumberDisplay` + `ToFraction` |
| Shared UI | `BoNumberDisplay` / `BoNumberField` / aggregates / Gallery | **OK** | Reference implementation + default-20% Gallery seed | None |
| STANDARDS | `percentage-standard.md` and linked docs | **OK** | SSOT after this workstream | None |

## Naming traps (not defects)

- `BoGridColumn.WidthPercent`, Flex column width math
- `BoNumberField.Weight` / `BoRow` layout Weight vs business Weight

## Remediation status

Executed in the same change set as the Percentage Platform Standard implementation:

- QCR `NewRequest` assessment Weight: `ToFraction` / `ToUiPercent` at bind
- QCR `ProcessView`: pass stored fraction (removed `* 100m`)
- QCR Weight total: ReadOnly `BoNumberField` `IsPercent` (no literal `%`)
- QCR grid: uses platform `BoNumberDisplay.ToFraction` / `ToUiPercent`
- QCR format regression tests added
- EAC `PercentOfDefault`: `BoNumberDisplay.Format(ToFraction(...))`
- Shared UI helpers + Gallery default-20% seed already in place
