<!-- Classification: AA; Scope: platform; Domain: UI; Capability: ShellNavigation -->
# Overlays

Shared UI overlays hosted once in `BoProviders` (under `BoThemeProvider`, beside `BoAppShell`). Product apps must not mount these hosts themselves.

Related: [shell.md](shell.md), [tokens.md](../foundations/tokens.md), [i18n.md](../foundations/i18n.md), [page-development.md](../page-development.md), [forms.md](../controls/forms.md).

## Hosting (locked)

| Concern | Standard |
| --- | --- |
| Mount | `BoProviders` renders `BoMessageDialogHost`, `BoSettingsDialogHost`, `BoToastHost`, `BoPageFreezeHost` |
| Lifetime | All overlay services are **scoped** (Blazor Server circuit-local) |
| Theme | Under `BoThemeProvider` so Light/Dark tokens apply |
| Stack | profile `900/901` → dialog `1000` → popup `9998/10000` → toast `11000` → **page freeze `12000`** |

## Dialog (`BoDialog`) — platform product dialogs (locked)

Presentational shell for Create / Edit / Confirm / management dialogs. Product apps **must** compose `BoDialog` — do **not** copy local host/backdrop/footer chrome.

| Concern | Standard |
| --- | --- |
| Ownership | `BreezeOn.UI` (`Overlays/BoDialog`); keyboard + focus lifecycle owned by the shell |
| Host JS | `_content/BreezeOn.UI/js/bo-dialog.js` required (initial focus + focus restore + Enter suppress checks) |
| Size | `BoDialogSize.Default` (~52rem form/management), `Compact` (~28rem message/confirm), or `Large` (~76rem analysis / wide summary; Import Summary uses Large via `BoImportSummaryDialog` — [import-summary.md](../patterns/import-summary.md)) |
| Close (X) | Place `BoDialogCloseButton` in `BoSectionMain` `HeaderActions` so X shares `OnClose` with Escape / backdrop |
| Primary / Secondary | Footer buttons via `PrimaryActionLabel` / `PrimaryAction` and optional Secondary; no duplicate business paths for keyboard |
| Error | `ErrorText` (or `FooterError`) under actions |

### Keyboard

| Key | Behavior |
| --- | --- |
| **Enter** / **NumpadEnter** | Invokes `PrimaryAction` when configured, enabled, and not suppressed |
| **Escape** | Invokes the **same** `OnClose` path as Close (X) and backdrop (when `CloseOnBackdropClick`) |
| Nested popups | Open `BoDropDownList` / Date / People Picker consume Escape first |
| `SuppressEnterPrimary` | Required when there is no meaningful primary (members / view-only) |
| Multiline / editors | `textarea`, `contenteditable`, and `[data-bo-suppress-enter]` never submit on Enter |

### Initial focus (`InitialFocusFieldKey`)

| Concern | Standard |
| --- | --- |
| Purpose | Immediate typing on Create/Edit (e.g. New Data Entity → Code) |
| API | Optional `InitialFocusFieldKey` matching a child field `FieldKey` (`[data-bo-field-key]`) |
| Lifecycle | Applied after open render (Blazor `OnAfterRender`); retries for Fluent upgrade timing |
| Fallback | Missing / non-focusable key → focus dialog panel; never throw |
| When unset | Focus moves to the dialog panel (a11y baseline); no silent “first field” heuristic |
| Anti-pattern | Product-local autofocus JS (e.g. former EAC `eacFocusFieldByKey`) |

### Focus restoration

| Concern | Standard |
| --- | --- |
| Default | `RestoreFocusOnClose=true` — capture opener on open; restore on any close path |
| Rationale | Keyboard round-trip: trigger → dialog → back to trigger |
| Soft fail | Opener detached / not focusable → no-op |
| Escape hatch | `RestoreFocusOnClose=false` only when a consumer proves need |

### Gallery validation (gate)

Before adopting `BoDialog` in a product app, Gallery **Components → Other → Dialog** must demonstrate: Enter primary, Escape close, disabled primary, confirm Proceed, `SuppressEnterPrimary`, `InitialFocusFieldKey`, and focus restoration.

### Message dialog (`BoDialogService`)

| Concern | Standard |
| --- | --- |
| API | `ShowMessageAsync(message, closeLabel?)` — awaits until Close; default close label `Dialog_Close` |
| UI | Implemented via `BoDialog` (`Compact`); backdrop + Primary Close; Enter/Escape → `Close()` |
| A11y | `role="dialog"` + `aria-modal="true"` + `Chrome_Aria_Message`; focus restore to opener |

### Settings dialog (`BoSettingsDialogService`)

Centered Language / Timezone dialog opened from header Settings — hosted via `BoDialog` (`Compact`, `InitialFocusFieldKey=Language`). Details: [shell.md](shell.md), [i18n.md](../foundations/i18n.md).

## Toasts (`IBoToastService`)

Top-right toast stack (`BoToastHost`). Full rules: [shell.md § Toasts](shell.md#toasts-ibotoastservice).

## Stability-First Loading

Platform loading philosophy (SSOT). Canonical sequence:

```text
Prepare until stable enough for reveal
  → Reveal stable composition
  → Enhance when non-disruptive
  → Optional motion after stability
```

| Rule | Meaning |
| --- | --- |
| Stable enough (not fully complete) | Theme, shell, major layout geometry correct; no appear→disappear→reappear; no visible instability. Secondary/non-disruptive enrichment must **not** keep the page hidden |
| Honest waiting | Freeze for meaningful work (writes, import/export, sync, critical handoffs) and stable-enough withhold — **not** artificial presentation pads after work is complete |
| Motion decorative | Motion must not own, delay, or gate readiness/reveal; play after the user-facing state is visually stable |
| Duration-invariant personality | ~100ms and ~5000ms differ in preparation time, not ceremony stack |
| Capability vs policy | Shared-UI may expose optional `minimumDuration`; STANDARDS must **not** mandate Process Persist presentation floors |

Not goals: immediacy-first, skeleton-first.

Decision record: [ADR-032](../../../decisions/ADR-032-stability-first-loading.md).

### Page freeze (`IBoPageFreezeService`)

Full-viewport busy overlay for meaningful work and stable-enough withhold (import/export, bulk save, hydrate gates). **Not** page-local and **not** embedded in `BoButton`.

### API

| Member | Behavior |
| --- | --- |
| `Show(message?)` | Pushes a freeze level; null/whitespace → `PageFreeze_PleaseWait` (“Processing...”) |
| `Hide()` | Pops one level; no-op when clear |
| `HideAll()` | Clears the stack (fault handlers) |
| `IsVisible` / `CurrentMessage` / `Depth` | Observable state |
| `Changed` | `event Action?` — host re-renders |
| `RunAsync(message, operation)` | `Show` → **await paint flush** → try/finally `Hide` (preferred for same-page work). Ensures the overlay paints before work/validation — **no** intentional delay token |
| `RunAsync` / `RunAsync<T>` with `minimumDuration` | Optional framework capability to keep freeze visible at least that long. **Not** a Process Persist presentation floor — do not use to pad after meaningful work is already complete ([Stability-First Loading](#stability-first-loading)) |
| `RunAsync<T>(...)` | Same with result |
| `RunHandoffAsync` / `RunHandoffAsync<T>` | Same Show + paint flush; **leaves freeze visible on success** (Hide on exception). Use for persist→navigate so the user never regains interaction before the destination page |
| `CompleteHandoffOrRunAsync` | If already frozen, run work then Hide (no nested Show); otherwise equivalent to `RunAsync`. Destination **stable-enough** hydrate after a handoff — **not** for nested long-ops; decorative motion runs **after** Hide |

Nesting is **reference-counted**: nested Import→Save keeps the overlay until `Depth` returns to zero.

### Visual

| Element | Standard |
| --- | --- |
| Backdrop | `--bo-page-freeze-scrim` + `backdrop-filter: blur(var(--bo-page-freeze-blur))` (default `6px`) |
| Indicator | Application **minimized** logo from `IBoBrandingService.LogoMinimizedSrc` (same URL as `BoNavPane.LogoMinimizedSrc`; falls back to BreezeOn default icon) with soft primary/tertiary glow + opacity/scale pulse (~1.6s). Does **not** use `LogoExpandedSrc`. |
| Message | Optional; centered under icon; `--bo-color-text`; Calibri |
| Reduced motion | Pulse/glow disabled under `prefers-reduced-motion: reduce` |
| Z-index | `--bo-z-page-freeze: 12000` (above toast) |

### Branding

| Concern | Standard |
| --- | --- |
| Ownership | App supplies Customer Logo source once; derived nav bindings on `BoNavPane`; service is SSOT for other chrome |
| Freeze logo | Always `IBoBrandingService.LogoMinimizedSrc` (generated customer nav minimized icon) |
| Expanded logo | Customer nav expanded binding only — never used by page freeze |
| Fallback | If nav logos unset → `BoBrandingDefaults.LogoMinimizedSrc` (from customer-logo defaults) |
| Themes | Customer logo asset is app-supplied or platform default; freeze chrome (scrim/glow) follows Light/Dark tokens |

See also [navigation.md § Branding ownership](navigation.md#branding-ownership-current).

### Interaction / a11y

| Concern | Standard |
| --- | --- |
| Blocking | Blocks clicks, scroll, dialogs, popups, and toasts while visible |
| Dismiss | **Not** user-dismissible (no Escape, no backdrop click) |
| Focus | Panel `tabindex="-1"`; focus moved on show; focus restored on focusout |
| Announce | `role="alertdialog"` + `aria-modal="true"` + `aria-busy="true"`; message `aria-live="assertive"` |
| Scroll lock | `html` / `body` / `.bo-theme-root` overflow hidden via `:has(.bo-page-freeze-host:not([hidden]))` |

### When to use (MUST)

`IBoPageFreezeService` **MUST** be used when:

- Database writes occur (create, update, delete)
- **Process Save / Submit persistence** ([process-persistence.md](../patterns/process-persistence.md)) — freeze immediately (`RunHandoffAsync`), prevent duplicate actions, keep frozen for **honest persist work only** (no presentation floor), navigate **while still frozen**, Process View completes via `CompleteHandoffOrRunAsync` at stable-enough
- Import or export operations occur
- Bulk operations occur
- Synchronization or other background processing is expected to take noticeable time
- Users might otherwise attempt duplicate actions
- User interaction should be prevented until completion
- Loading lookups that hit the backend at a scale users can perceive (e.g. full hierarchy fetch before an edit dialog)
- Process View hydrate ([process-view.md](../patterns/process-view.md))
- **New Request / initiation hydrate** — `CompleteHandoffOrRunAsync` around required init; **do not render** required page content until **stable enough** (gate with a ready flag — not “every secondary concern finished”). Soft navigation keeps shell page-arrival motion ([navigation-motion.md](navigation-motion.md)); freeze covers the hydrate gap (generic arrival is **not** replayed on Hide).
- **Application Context cold resolve** (`BoApplicationContextGate` when blanking `ChildContent`) — `RunHandoffAsync` so the body is not left empty without freeze; destination pages finish via `CompleteHandoffOrRunAsync` at stable-enough
- **Workspace or configuration hydration** that performs one or more backend round-trips expected to be user-perceptible — including panel/tab **activation that reloads data** (not chrome-only flips)
- **Home / Navigation Hub first fit** (`BoNavHub`) — **documented layout-readiness / geometry gate** (not a navigation spinner): default card grid holds freeze until fit geometry is stable enough; entrance may be armed while withheld so the first visible frame is final geometry (or entrance-from on that geometry) without a post-reveal snap. Entrance **settle** is decorative after reveal — freeze must not wait on entrance duration. Context Selection / `MainContent`: withhold until first entrance frame can paint (no density fit). Soft chrome-only route changes without hub reveal remain exempt. Do **not** invent a second veil for entrance. Messaging: `Show(null)` → platform default `PageFreeze_PleaseWait` (“Processing...”) is acceptable; no product-specific Home freeze copy required. Ownership + sequencing: [shell.md § Home Ownership / First reveal](shell.md#home--navigation-hub-locked-platform-pattern) · body arrival suppress: [navigation-motion.md](navigation-motion.md) · [motion.md](../foundations/motion.md).

Cross-control summary: [ux-conventions.md](../patterns/ux-conventions.md) § Page Freeze.

### When not to use (MUST NOT)

`IBoPageFreezeService` **MUST NOT** be used for:

- Grid filtering, sorting, paging, or searching
- **Chrome-only** tab changes (no backend reload)
- Accordion expand/collapse
- Dialog open/close chrome alone (without backend work)
- Validation-only actions (e.g. field blur format checks)
- Local UI state changes
- Fast in-memory / sub-second operations
- Ordinary route navigation that paints page chrome before optional secondary fetches (initial route mount **without** required init/hydrate). Required page init (New Request, Process View, cold AE resolve) remains a MUST above — never flash empty editable content while awaiting those loads

### Optional

- A single fast lookup when perceived latency is unlikely — prefer freeze if unsure and the operation is multi-second class

### Principle

Page freeze is for **meaningful backend work**, interaction denial, **or documented Shared UI stable-enough / geometry gates** (Home / Navigation Hub fit; Context Selection first-frame prep — see MUST above). It improves confidence, prevents duplicate actions, and prevents flashing intermediate hub geometry. It must **not** pad presentation after work is complete, own decorative motion, or hold for secondary non-disruptive enhancement. It must **not** be used so aggressively that the application feels blocked during normal chrome-only interaction. “Tab changes” in the MUST NOT list means chrome-only flips; tab/panel activation that reloads workspace data is a MUST.

**Configuration Session Cache:** host selection / rebuild warmer pass (new key) → MUST freeze once; residual cold segment hydrate → MUST freeze; warm segment navigation (cache hit) → MUST NOT freeze. See [configuration-session-cache.md](../../../architecture/app-configuration/configuration-session-cache.md).

### Messaging

- **Submission / completion (locked):** Save, Submit, Process persist, and similar completion work use the platform default `PageFreeze_PleaseWait` — **“Processing...”** (FR: “Traitement en cours...”). Pass `message: null` (or the resource) — do **not** invent app-specific “Saving…” copy for these ops.
- **Home / Navigation Hub layout-readiness gate:** `Show(null)` → same platform default **“Processing...”** is acceptable; do **not** invent product-specific Home freeze copy.
- **Optional specific gerunds** remain allowed for Import / Export / Delete / Sync when a more precise label helps (e.g. “Importing Applications...”).
- Keep copy concise; one line under the minimized logo.

### Usage pattern

```csharp
await PageFreeze.RunAsync(L["Import_Busy"], async () =>
{
    await ImportAsync();
});
await Toasts.ShowAsync(BoToastVariant.Success, L["Import_Done"]);
```

Prefer `RunAsync` so `Hide` always runs in `finally` for same-page work. Nesting is reference-counted when one long op starts another.

**Persist → Process View handoff** (do not Hide before navigate):

```csharp
var processGuid = await PageFreeze.RunHandoffAsync(message: null, async () =>
{
    // validate (on soft fail: return; caller Hide + toast — no presentation floor)
    // await persist only (honest wait)
    return guid;
});
if (validationFailed)
{
    PageFreeze.Hide();
    await Toasts.ShowAsync(...);
    return;
}
ContextNavigation.NavigateToProcessViewAfterWorkflowSuccess(
    ae, processGuid, BoWorkflowSuccessActionKind.CreateProcess);
// Destination: stable-enough hydrate under handoff; decorative arrival after Hide
// once meaningful loaded composition has painted (not empty shells).
await PageFreeze.CompleteHandoffOrRunAsync(message: null, async () =>
{
    await LoadAsync();
    await InvokeAsync(StateHasChanged);
});
// await paint of loaded AppTitle / Summary composition, then:
await WorkflowSuccessArrival.TryRevealAsync(processGuid, async () => await InvokeAsync(StateHasChanged));
```

Workflow-success arrival: do **not** invent a second veil. `Arm` may leave arrival `pending` before navigate; run `TryRevealAsync` **after** freeze Hide **and** after meaningful content paint so motion does not own readiness and does not animate empty shells — [motion.md § Workflow success arrival](../foundations/motion.md#workflow-success-arrival-process-view-only).

### Anti-patterns

- Do **not** raise toasts while freeze is active — show outcome toasts **after** `Hide`
- Do **not** add `IsBusy` / spinner chrome to `BoButton` for long ops — keep the button thin
- Do **not** mount a second freeze host in product layouts
- Do **not** use freeze for sub-second work or the “when not to use” cases above
- Do **not** invent page-local loading overlays — use this shared service only
- Do **not** `Hide` between successful Process persist and `NavigateTo` — that flashes an interactive initiation page before Process View
- Do **not** Hide Process View freeze before workflow-success arrival is armed (when intent is present) — that flashes final layout then animates, or runs the animation invisibly

### Gallery

Components **Page Freeze** tab: Parameters (message + duration) → Preview trigger (`RunAsync` then Success toast) → Documentation.
