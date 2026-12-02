<!-- Classification: AA; Scope: platform; Domain: UI; Capability: Controls -->
# UI — Percentage standard

Owner: UI

**SSOT** for every BreezeOn percentage, weight, allocation, completion %, discount %, tax %, or ratio represented as a percent. Component details: [forms.md § Number Field](forms.md#number-field-bonumberfield). Grid footers: [grids.md](grids.md). Business Definitions: [business-definitions.md](../../business-definitions.md).

Related Shared UI: `BoNumberField` (`IsPercent`), `BoNumberDisplay` (`Format`, `ToFraction`, `ToUiPercent`), `BoGridColumn.AggregateIsPercent`.

---

## Canonical representations

One business fact **“Weight = 20%”**:

| Layer | Value | Rule |
| --- | --- | --- |
| Business requirement / BD / plans / docs | UI percent **20** (may say “20%”) | **Business Definition Rule** — never fractional (`0.20`) in these layers |
| BD `defaultValue` | number **20** | UI percent only; `0.20` forbidden; implementation converts |
| What user types / sees | **20** (0–100) | Culture `%` affix on blur / read-only |
| `BoNumberField` / `BoNumberDisplay` / grid aggregate bind | **0.20** | Fraction only — never bind `20` with `IsPercent` |
| SQL / persistence for Bo*-backed percent columns | **0.20** | Fraction; SQL scale supports ÷100 (below) |
| Single-field range | UI 0–100 ⇔ fraction 0–1 | Control enforces UI range |
| Sum-to-100% business rules | Express as UI total **100** | Implement against fraction sum **1.0** when the model is fractional (or convert at every Bo* boundary) |

---

## Business Definition Rule (hard standard)

Business Definitions, planning documents, business requirements, and `defaultValue` definitions **must always** express percentages using **business/UI language**.

| Correct | Meaning |
| --- | --- |
| `20` | 20% |
| `100` | 100% |
| `5` | 5% |

**Forbidden** in BD / plans / requirements / `defaultValue`: `0.20`, `1.00`, `0.05`. Those are implementation/persistence representations only.

The **implementation layer** alone converts UI/business percentages into the fractional bind/persistence representation (`20` → `0.20m`).

---

## Hard rules

1. **`IsPercent=true` ⇒ bound value is always fractional.** Binding a UI percent is a defect.
2. **Defaults are UI percent in BD/requirements; applied value to the control is fractional.** Example: BD `defaultValue: 20` → set `Value = 0.20m` (or convert at bind). Never write `defaultValue: 0.20`.
3. **Do not ad-hoc format** with `ToString` + `"%"`, .NET `P`/`P0` format, or `value * 100` into an `IsPercent` surface (double-conversion).
4. **All value sources** (typed, default, import, calculate, stamp) must end as a fraction before bind / persist for percent fields.
5. **Non-Bo\* stores** (Variables, Data Entity NUMBER): if the semantic is percent and the value will bind to `BoNumberField` `IsPercent`, store **fraction**. Author-facing / BD language remains UI percent per the Business Definition Rule. Otherwise do not call it a percent field that uses `IsPercent`.
6. **SQL scale:** for UI decimals `D`, persisted fraction needs scale at least `D + 2` (÷100). Prefer `decimal(36, N)` where **`N = max(2, NumberOfDecimals + 2)`** for percent columns (host owns SQL).
7. **Aggregate / computed totals that can exceed UI 100%** must **not** use `BoNumberField` `IsPercent` (including ReadOnly). Out-of-range fraction (&gt; 1) registers `IsInvalid` and can falsely fail Shared UI `Validate` (often with null `FieldKey`). Display with `BoFieldReadOnly` + `BoNumberDisplay.Format(..., isPercent: true)`; keep cross-field chrome on editable source percent fields. Multi-layer rules: [forms.md § Multi-layer validation](forms.md#multi-layer-validation--shared-ui--domain-locked).

---

## Preferred host pattern

Keep the **working/persisted model fractional** when using `IsPercent`, so `@bind-Value` is correct by construction.

If a host temporarily keeps UI-scale for business math, every Bo* read/write **must** use `BoNumberDisplay.ToFraction` / `ToUiPercent` — never raw bind of a 0–100 property to `IsPercent`.

---

## Value-source parity (hard standard)

A value that is invalid for manual entry must not silently appear via defaults, automation, imports, pre-population, or calculations.

- Defaults and imports for percent fields are expressed as **UI percent** in BD/requirements, then converted through the same fraction bind path (or stored as fraction and only formatted via `BoNumberDisplay` / `BoNumberField`).
- Do not leave a UI-scale `20` in a fractional field.

---

## Anti-patterns

| Anti-pattern | Why it fails |
| --- | --- |
| `@bind-Value` of a 0–100 property with `IsPercent` | Displays as N×100 (e.g. 20 → **2000%**) |
| `Value="@(fraction * 100m)"` with `IsPercent` | Double conversion → **2000%** |
| BD / plan `defaultValue: 0.20` for “20%” | Violates Business Definition Rule |
| Literal `{total:0}%` / ad-hoc `ToString` + `%` | Bypasses Shared UI formatting and locale affix rules |
| Excel/`P` format without a documented scale | Easy 0–1 vs 0–100 mismatch |
| `BoNumberField` `IsPercent` ReadOnly bound to a sum that can be &gt;100% UI | Percent out-of-range → `IsInvalid` / false Shared UI Submit fail |

---

## Cross-links

- [forms.md — Number Field](forms.md#number-field-bonumberfield)
- [grids.md — AggregateIsPercent](grids.md)
- [page-development.md](../page-development.md)
- [business-definitions.md](../../business-definitions.md)
- [glossary.md — Percent (UI)](../../glossary.md#percent-ui)
