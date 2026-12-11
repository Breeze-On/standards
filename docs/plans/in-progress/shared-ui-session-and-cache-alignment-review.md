<!-- Classification: H; Scope: platform; Domain: Platform; Capability: SessionCache -->
# Shared-UI Session & Cache Architecture Alignment Review (Phase 3)

Owner: Architecture

**Status:** **Phase 3 closed.** Findings recorded; Architecture Authority decisions applied (including Finding B4). **Do not** treat this document as authorization to implement Shared-UI code, as a remediation plan, or as a phased delivery schedule. Next sequence step: EAC alignment review.

**Upstream:** Phase 2 validation complete — [session-and-cache-architecture-validation-review.md](session-and-cache-architecture-validation-review.md) · [cache-governance.md](../../../architecture/session-and-cache/cache-governance.md) § Architecture Validation Outcomes.

**Repos under review:** `breezeon-system-shared-ui` (primary). Product hosts (EAC / INV / QCR) cited only as execution-order evidence for startup/bootstrap.

**Out of scope for this review:** Code changes; remediation phases; EAC Configuration Session implementation work (Phase 4); INV/QCR consumer remediation (later sequence).

Finding shape: [review-governance.md](../../review-governance.md).

---

## Part A — Alignment findings (ADR-020 / 012 / 014 / 022)

### Finding A1 — ADR-020 Configuration Session (Shared-UI validation)

| Field | |
| --- | --- |
| **Problem** | Phase 2 reclassified EAC `EacConfigurationSession` as Working Data State. Shared-UI must not host a parallel configuration-session cache or weaken Topic 9. |
| **Evidence** | No `EacConfigurationSession` (or equivalent) in Shared-UI `src/`. Configuration Session remains EAC-local (`breezeon-system-admin-eac` `AddScoped<EacConfigurationSession>`). Shared-UI has no product EAC query-result cache surfaces in the session/auth/app-context family beyond ADR-022 bootstrap facts. |
| **Recommended Action** | **Validate as compliant for Shared-UI** — no Shared-UI ADR-020 implementation work. Keep Configuration Session EAC-owned Working Data State; refuse any Shared-UI promotion of EAC workspace caching. |
| **Scope** | Documentation Only |
| **Owner Decision Required?** | No — absence confirms Phase 2 mapping. |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Phase 3 records ADR-020 Shared-UI validation **pass**; EAC alignment (next sequence step) owns any ADR-020 wording/mechanics follow-through. |

---

### Finding A2 — ADR-012 Identity Gate TTL still shipped

| Field | |
| --- | --- |
| **Problem** | Shared-UI still implements the process ~60s Identity Gate TTL cache that Phase 2 disposition **REMOVE** rejected. Gate policy is correct; cache is not. |
| **Evidence** | `SqlIdentitySessionGate` + `IMemoryCache` with `BoCookieAuthenticationDefaults.SessionRevalidationCacheTtl` (60s); DI `AddSingleton<IBoIdentitySessionGate, SqlIdentitySessionGate>`; `OnValidatePrincipal` in `BoCookieAuthenticationDefaults`; caches Valid and Invalid; tests assert cache skip on second read (`BoIdentitySessionGateTests`). **No** Page Scope gate-result holder exists. |
| **Recommended Action** | Align Shared-UI to Phase 2 target: **remove** process TTL/`IMemoryCache` from the Identity Gate path; **keep** gate policy (fail-closed, UserGUID heal); introduce **Page Scope** lifecycle-scoped gate result seeded from Database at page entry and terminated on navigation (no process/Application Scope cache). |
| **Scope** | Documentation + Major Implementation |
| **Owner Decision Required?** | No — Architecture Authority already approved Page Scope successor in Phase 2. |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Identity Gate policy remains; process TTL cache gone; Page Scope gate projection is the Shared-UI architecture of record. |

---

### Finding A3 — ADR-014 Authorization Code TTL still shipped

| Field | |
| --- | --- |
| **Problem** | Shared-UI still implements process ~60s Authorization Code `IMemoryCache` that Phase 2 disposition **REMOVE** rejected. Page Initialization route evaluation exists; Page Scope authz runtime state does not. |
| **Evidence** | `SqlBoAuthorizationService.CacheTtl` (60s); key `bo-authz-groups:{userGuid}`; service `TryAddScoped` but cache is process `IMemoryCache`. Primary UI evaluation: `BoAuthorizeRouteView.OnNavigateAsync` → `CanAccessRouteAsync`. `_routeAllowed` is per-navigation bool only — not Page Scope membership state. `InvalidateUser` used from membership mutations and UserGUID heal. `EnsureInGroupAsync` / `CanAccessPageAsync` have no Shared-UI `src/` callers (product API). |
| **Recommended Action** | Align Shared-UI to Phase 2 target: **remove** Authorization Code process TTL cache; **keep** `IBoAuthorizationService` + catalog fail-closed + `BoAuthorizeRouteView` Page Initialization placement; seed **Page Scope** authorization runtime state from Database at Page Initialization; terminate on navigation; no cross-tab retention; privileged-write paths re-query Database. |
| **Scope** | Documentation + Major Implementation |
| **Owner Decision Required?** | No — Page Scope successor already approved. |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Route/page authorization remains; process TTL Codes cache gone; Page Scope authz state is the Shared-UI architecture of record. |

---

### Finding A4 — ADR-022 AE Bootstrap process TTL still architecture of record

| Field | |
| --- | --- |
| **Problem** | Shared-UI still uses absolute 60s process `IMemoryCache` for AE access snapshots. Circuit-scoped resolved AE exists, but the bootstrap fact store remains the non-compliant process TTL Phase 2 marked **REFACTOR**. |
| **Evidence** | `SqlBoApplicationAccessBootstrap.CacheTtl` (60s); key `bo-app-access:{uniqueCode}:{userGuid}`; service Scoped but backs process cache. `Invalidate(userGuid)` has **no callers** in Shared-UI. Callers of `GetSnapshotAsync`: `BoApplicationContextResolver`, `BoApplicationContextGate`, `BoContextSelection`. Circuit-aligned pieces already present: Scoped `BoApplicationContextState`, URL `AE=` via `BoApplicationContextGate` / resolver, same-AE mount short-circuit. |
| **Recommended Action** | Align Shared-UI to Phase 2 target: **keep** bootstrap SP + resolver + gate + URL AE; **replace** process absolute TTL snapshot store with lifecycle-aligned **Browser Tab / circuit-scoped** snapshot plus event-driven refresh (wire invalidation on membership/config events). Do not treat process TTL as Application Context architecture. |
| **Scope** | Documentation + Major Implementation |
| **Owner Decision Required?** | No — REFACTOR disposition already approved. |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Application Context remains Browser Tab metadata/URL state; bootstrap facts live with circuit/tab lifecycle, not process TTL. |

---

### Finding A5 — Only three session-family process TTL caches in Shared-UI

| Field | |
| --- | --- |
| **Problem** | Confirm whether Shared-UI has additional session/auth/authz/app-context process TTL caches beyond the Phase 2 inventory. |
| **Evidence** | All `IMemoryCache` usages under Shared-UI `src/` are Identity Gate, Authorization Codes, and AE Bootstrap. Cookie idle 8h / absolute 24h remain auth-ticket policy. Profile photo memoization is Scoped `ConcurrentDictionary` (no TTL). Unrelated: grid caches, sync stale thresholds, theme/locale. |
| **Recommended Action** | Close Shared-UI session-family TTL inventory as **exactly** the three Phase 2 items (A2–A4). Do not expand Phase 3 into unrelated caches. |
| **Scope** | Documentation Only |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Phase 3 scope stays bound to ADR-012/014/022 replacements + startup review. |

---

## Part B — Startup & Bootstrap Architecture Review

### Observed execution order (product hosts using Shared-UI)

```text
HTTP cookie / OIDC validation (OnValidatePrincipal + Identity Gate)
  → App.razor (early preference JS) + InteractiveServer Routes
    → BoAuthorizeRouteView (CascadingAuthenticationState + Router.OnNavigateAsync:
         authenticate → page-catalog route authz)
      → MainLayout / BoAppShell / BoProviders (theme, locale, branding, PageFreeze host)
        → [AE apps: INV/QCR] BoApplicationContextGate (URL AE resolve + bootstrap snapshot)
          → [AE apps] product AttributeAuthorization
            → Page OnInitialized* + IBoPageLifecycle (stabilize → reveal → interactive)
```

EAC omits AE gate / AttributeAuthorization (correct for non-AE host). Gallery uses bare `Router` (not a product-host reference).

---

### Finding B1 — Phase 1 Platform Initialization (Authentication)

| Field | |
| --- | --- |
| **Problem** | Need to confirm authentication ownership and F5/cookie behavior under ADR-033 Phase 1. |
| **Evidence** | Shared-UI owns `AddBreezeOnAuthentication`, `BoCookieAuthenticationDefaults`, login/logout endpoints, fail-closed `BoAuthorizeRouteView` → `RedirectToLogin`. Products wire middleware in `Program.cs`. Auth cookie survives F5; not rebuilt from URL — compliant. Identity Gate TTL gap covered by Finding A2. |
| **Recommended Action** | **Accept Phase 1 ownership as compliant** aside from Identity Gate TTL (A2). No additional Platform Initialization redesign. |
| **Scope** | Documentation Only |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Phase 1 recorded compliant except A2 cache replacement. |

---

### Finding B2 — Phase 2 Application Initialization

| Field | |
| --- | --- |
| **Problem** | Application Initialization is implicit (layout + `BoProviders`) without a named completion milestone. |
| **Evidence** | Product `App.razor` early FOUC scripts; `AddBreezeOnUI` scoped shell services; `BoProviders` bootstraps theme/locale/branding + `BoPageFreezeHost`. Preference cookies re-applied per circuit — aligns with User Preferences vs Session State. No “Application Initialization Complete” diagnostic. |
| **Recommended Action** | Accept shell/`BoProviders` as Application Initialization mechanism; add startup milestone diagnostics under Finding B8 (do not invent a second shell architecture). |
| **Scope** | Documentation + Minor Implementation |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Phase 2 mechanism accepted; observability gap tracked in B8. |

---

### Finding B3 — Phase 3 Navigation Resolution (URL / AE)

| Field | |
| --- | --- |
| **Problem** | AE resolution is correctly URL/tab-oriented for AE apps, but sits **after** router group authz and still depends on process TTL bootstrap cache. |
| **Evidence** | `BoApplicationContextGate` + `BoApplicationContextResolver` (config-before-membership); INV/QCR wrap body with gate; EAC correctly has no AE session. Same-AE navigation keeps ChildContent mounted. F5 rebuilds AE from URL into new circuit scope. Bootstrap TTL: Finding A4. |
| **Recommended Action** | Accept URL-derived AE / gate / resolver as Navigation Resolution for AE apps; remediate bootstrap store via A4; document that EAC route-only Navigation Resolution is intentional. |
| **Scope** | Documentation + Major Implementation |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Phase 3 AE behavior remains URL/tab metadata; non-compliant bootstrap TTL removed per A4. |

---

### Finding B4 — Phase 4 Page Initialization (Authorization) sequencing — **CLOSED (Architecture Authority)**

| Field | |
| --- | --- |
| **Problem** | Platform group/route authorization runs in `Router.OnNavigateAsync` **before** AE resolution. Review asked whether that order was a defect vs ADR-033 Phase 3→4 narrative. |
| **Evidence** | `BoAuthorizeRouteView.OnNavigateAsync` → `CanAccessRouteAsync` before layout AE gate. INV/QCR AttributeCode authz runs only when `ApplicationContext.IsResolved`. |
| **Recommended Action** | **Accepted architecture clarification (do not reorder):** (1) Platform Code / route authorization remains at **router-time navigation**; (2) Application Context (AE) resolution remains **Navigation Resolution**; (3) AE-dependent AttributeCode authorization remains **post-AE during Page Initialization**. Do **not** move platform Code authorization after AE. Treat current ordering as **intentional architecture**, not a defect. Reflect in STANDARDS startup SSOT. AuthZ TTL replacement remains Finding A3 (separate). |
| **Scope** | Documentation Only |
| **Owner Decision Required?** | No — Architecture Authority approved the clarification above. |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | STANDARDS document intentional dual-layer authz ordering; Shared-UI keeps router-time Code authz; AE apps keep post-AE AttributeCode authz; A3 still addresses TTL cache. |

---

### Finding B5 — Phases 5–7 Stability-First uneven outside Home (host evidence)

| Field | |
| --- | --- |
| **Problem** | Shared-UI provides `IBoPageLifecycle` / Freeze / reveal, but product adoption is uneven — EAC catalog pages often skip page-arrival lifecycle (Home compliant; work-scope Freeze only elsewhere). This affects Stabilization → Reveal → Interactive consistency. |
| **Evidence** | Shared-UI: `BoPageLifecycle`, `BoPageFreezeService`, `BoPageFreezeHost`, `BoRevealProfile`. INV/QCR Home use `CompleteHandoffOrRunAsync`. EAC Home uses lifecycle; Applications/Users/BusinessEntities/AppConfiguration generally load in `OnInitializedAsync` without page-arrival lifecycle. No explicit Interactive State marker. |
| **Recommended Action** | Record Shared-UI platform lifecycle primitives as **compliant**. Require product hosts (starting EAC alignment review) to use `IBoPageLifecycle` for authenticated page arrival, not only Home — without changing ADR-032 philosophy in Shared-UI. |
| **Scope** | Documentation + Major Implementation |
| **Owner Decision Required?** | No — ADR-032 already requires stability-first page arrival; gap is host adoption. |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Shared-UI keeps lifecycle SSOT; EAC/product alignment closes page-arrival gaps. |

---

### Finding B6 — F5 and refresh experience

| Field | |
| --- | --- |
| **Problem** | F5 behavior is mostly ADR-033-aligned for URL/auth/preferences, but process TTL caches warm across refresh on the same app instance, masking lifecycle rebuild. |
| **Evidence** | **Survives F5:** route + `AE=` query; `BreezeOn.Auth`; theme/locale preference cookies. **Lost:** circuit-scoped services (`IBoApplicationContext`, Freeze/lifecycle state, EAC `EacConfigurationSession`, dirty/working UI). **Process `IMemoryCache` entries can remain warm** for Identity Gate / AuthZ / AE bootstrap on the same instance — so refresh may skip DB reads despite new circuit. |
| **Recommended Action** | Treat warm process TTL across F5 as further evidence for A2–A4 replacements. After replacements, F5 must rebuild Page Scope / circuit snapshot from Database + URL without process TTL survival. |
| **Scope** | Documentation + Major Implementation |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Refresh experience matches lifecycle ownership: URL + cookie + preferences survive; page/tab runtime and gate/authz/bootstrap projections rebuild without process TTL. |

---

### Finding B7 — Multi-tab behavior

| Field | |
| --- | --- |
| **Problem** | Tabs correctly isolate circuit/UI state, but process TTL caches are shared across circuits/tabs on one host process. |
| **Evidence** | Separate circuits → independent Working Data / context state / Freeze. Auth cookie shared at Browser Scope (expected). `IMemoryCache` for gate/authz/AE shared across tabs — not automatic cross-tab UI mutation, but not Browser Tab / Page Scope storage. |
| **Recommended Action** | Accept cookie sharing; eliminate cross-tab process memoization via A2–A4 Page Scope / circuit-scoped successors. |
| **Scope** | Documentation + Major Implementation |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Multi-tab independence extends to gate/authz/bootstrap projections. |

---

### Finding B8 — Startup milestone diagnostics missing

| Field | |
| --- | --- |
| **Problem** | ADR-033 / `diagnostics-and-performance.md` require instrumented milestones before numeric SLOs. Shared-UI and examined hosts lack Authentication / Application Initialization / Page Initialization / Stabilization / Reveal / Interactive milestone diagnostics. |
| **Evidence** | No ActivitySource / structured events matching required milestone names. Existing logs are fail-closed auth warnings and similar — insufficient to reconstruct startup order. |
| **Recommended Action** | Add Shared-UI (and host-consumable) lifecycle/startup milestone diagnostics for the six required milestones; do **not** publish numeric SLOs until evidence exists. |
| **Scope** | Documentation + Major Implementation |
| **Owner Decision Required?** | No — required by ADR-033 diagnostics decision. |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Runtime startup order is explainable from diagnostics; performance targets can be considered later with evidence. |

---

### Finding B9 — Application Context is not treated as security boundary (compliant)

| Field | |
| --- | --- |
| **Problem** | Confirm Shared-UI does not elevate AE to Session Scope / architecture layer / security boundary. |
| **Evidence** | AE is URL query + circuit `IBoApplicationContext` metadata. Platform Code authz is separate (`IBoAuthorizationService`). Bootstrap is facts loader, not second authZ system (resolver enforces config-before-membership). Product AttributeCode policy is product-owned after resolve. |
| **Recommended Action** | **No action required** beyond A4 store refactor. Preserve AE-as-metadata model. |
| **Scope** | Reject Finding |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Reject |
| **Expected Outcome** | AE model remains compliant; only bootstrap TTL store is non-compliant (A4). |

---

## Part C — Startup phase compliance matrix (summary)

| Phase | Shared-UI / host reality | Compliance |
| --- | --- | --- |
| 1 Platform Initialization | Cookie/OIDC + Identity Gate | Compliant except A2 TTL |
| 2 Application Initialization | Layout + `BoProviders` | Compliant mechanism; B8 diagnostics gap |
| 3 Navigation Resolution | Router + AE gate (AE apps) | Compliant AE/URL model; A4 TTL gap; EAC OK without AE |
| 4 Page Initialization | Router Code authz early; AttributeCode post-AE | **Compliant by Architecture Authority clarification (B4 closed)**; A3 TTL gap remains |
| 5 Page Stabilization | `IBoPageLifecycle` available | Platform OK; B5 host adoption uneven |
| 6 Page Reveal | Lifecycle reveal profiles | Platform OK when lifecycle used |
| 7 Interactive State | Implicit after Freeze hide | No marker/diagnostics (B8) |

---

## Executive Summary

### Implement Now

- **A1:** Record ADR-020 Shared-UI validation **pass** (no Shared-UI config-session implementation).
- **A2–A4:** Shared-UI alignment to Phase 2 targets (REMOVE Identity Gate TTL → Page Scope gate result; REMOVE AuthZ Codes TTL → Page Scope authz state; REFACTOR AE Bootstrap process TTL → circuit/tab snapshot + event-driven refresh).
- **A5:** Keep inventory closed at three caches.
- **B1–B3, B6–B7:** Accept compliant behaviors; ensure A2–A4 fix F5/multi-tab process-cache leakage.
- **B4:** **Closed** — STANDARDS updated ([application-startup-flow.md](../../../architecture/session-and-cache/application-startup-flow.md)); router-time Code authz intentional.
- **B5:** Product/EAC page-arrival lifecycle adoption (not Shared-UI redesign) — tracked into Phase 4 EAC review.
- **B8:** Startup milestone diagnostics in Shared-UI.
- **B9:** Reject (AE model compliant).

### Future Validation

- Numeric performance SLOs (blocked on B8 instrumentation).
- EAC / INV / QCR dedicated alignment reviews (sequence steps after Shared-UI).

### Owner Decision Required

- **None remaining.** Finding B4 closed: platform Code/route authz stays router-time; AE stays Navigation Resolution; AttributeCode stays post-AE Page Initialization.

### Potentially Overstated / Recheck

- None material. Process-cache “cross-tab mutation” risk is memoization sharing, not UI state push — still non-compliant vs lifecycle storage targets.

### Recommended Disposition

**Phase 3 closed.** Approved findings recorded (including B4 clarification). Do not treat this document as a remediation plan or implementation schedule. Shared-UI code alignment proceeds only under explicit Build Locally / implementation authorization. Sequence continues with **Phase 4 — EAC Session & Cache Architecture Alignment Review**.
