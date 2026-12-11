<!-- Classification: H; Scope: platform; Domain: Platform; Capability: SessionCache -->
# EAC Session & Cache Architecture Alignment Review (Phase 4)

Owner: Architecture

**Status:** **Phase 4 closed.** Findings recorded; Architecture Authority decisions applied (including Finding E5 platform-wide page-arrival lifecycle). **Do not** treat this document as authorization to implement EAC code, as a remediation plan, or as a phased delivery schedule. Next sequence step: INV / QCR consumer alignment review.

**Upstream:**
- Phase 2 validation — [session-and-cache-architecture-validation-review.md](session-and-cache-architecture-validation-review.md)
- Phase 3 Shared-UI — **closed** — [shared-ui-session-and-cache-alignment-review.md](shared-ui-session-and-cache-alignment-review.md)
- Outcomes SSOT — [cache-governance.md](../../../architecture/session-and-cache/cache-governance.md) § Architecture Validation Outcomes
- Startup ordering — [application-startup-flow.md](../../../architecture/session-and-cache/application-startup-flow.md)

**Repo under review:** `breezeon-system-admin-eac` (primary). Shared-UI cited only as dependency.

Finding shape: [review-governance.md](../../review-governance.md).

---

## Part A — ADR-020 alignment

### Finding E1 — ADR-020 mechanism aligns with Working Data State

| Field | |
| --- | --- |
| **Problem** | Confirm EAC `EacConfigurationSession` matches Phase 2 **RECLASSIFY** (Working Data State, Browser Tab) rather than a process/product cache. |
| **Evidence** | `AddScoped<EacConfigurationSession>()` (`EacServiceCollectionExtensions.cs`). Host `AppConfiguration.razor`: `Open` / `Close` / `Rebuild` + DI warmers; modules use `GetOrLoadAsync` / baselines / `Invalidate`. Generation fence on Open/Rebuild/Close/Invalidate. Coupled to `EacDirtyStateGuard` for selection/tab/nav/leave. No `IMemoryCache` / browser storage persistence of baselines. F5 / new circuit drops session (scoped). DE Values and SG member lists are not session baselines; Translations non–first-page values Never Cache. |
| **Recommended Action** | **Accept mechanism as ADR-033 Working Data State compliant.** Keep host-owned Open/Rebuild/Close; keep Never Cache surfaces; keep Dirty State coupling. No redesign of session lifetime or keying required for alignment. |
| **Scope** | Documentation Only |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | ADR-020 EAC mechanics recorded as compliant Working Data; follow-on work is classification wording (E2), not architecture rewrite. |

---

### Finding E2 — ADR-020 classification wording still says “cache”

| Field | |
| --- | --- |
| **Problem** | Phase 2 reclassified Configuration Session as Working Data State; EAC code/docs still primarily call it a “Session Cache,” which conflicts with ADR-033 vocabulary and invites Topic 9 misreading. |
| **Evidence** | `EacConfigurationSession.cs` XML: “Circuit-scoped Application Configuration Session Cache.” `README_AI.md` task routing: “Session cache” → ADR-020. Warmer/segment “Cache Always / Conditionally / Never Cache” labels remain operational segment classes (acceptable as **segment** taxonomy) but sit next to type-level “Session Cache” naming. No local “Working Data” / ADR-033 peer-gate language in `README_AI.md`. |
| **Recommended Action** | Update EAC product docs and type-level commentary to **Working Data State / configuration workspace** primary classification; retain Always/Conditional/Never as **segment** fill rules only; point README_AI at STANDARDS Working Data mapping + session-and-cache peer gate. Do not invent a Configuration Workspace State category. |
| **Scope** | Documentation Only |
| **Owner Decision Required?** | No — Phase 2 disposition already decided. |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | EAC language matches STANDARDS: Working Data State, not product/process cache. |

---

### Finding E3 — Topic 9 / Never Cache surfaces remain sound

| Field | |
| --- | --- |
| **Problem** | Confirm EAC does not use Configuration Session as a Topic 9 waiver or incorrectly session-cache Values/members. |
| **Evidence** | DE Values: page query + changeset, not session baseline. SG members: dialog/query, not warmed definitions-only session. Translations: first-page conditional warm only; other pages/changesets re-query. Import/export envelopes not session-cached. |
| **Recommended Action** | **No action required** beyond preserving Never Cache matrices when modules change (existing Configuration Session Review gate). |
| **Scope** | Reject Finding |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Reject |
| **Expected Outcome** | Topic 9 posture for EAC workspace remains compliant. |

---

## Part B — Startup & Bootstrap Architecture Review

### Observed EAC execution order

```text
Program: AddBreezeOnUI + Auth + Authorization(EacPageCatalog) + AddEacApplicationServices
  → App.razor (preference FOUC scripts) + InteractiveServer Routes
    → BoAuthorizeRouteView (router-time platform Code / route authz)
      → MainLayout + BoAppShell + BoProviders
        → MainLayout PageAccess.EnsureLoadedAsync (circuit UI allow-list warm)
          → Page OnInitialized* 
            → Home only: IBoPageLifecycle.RunAsync → MarkStableEnough
            → Catalog pages: direct load + later op-scoped PageFreeze
```

**No** `BoApplicationContextGate` / `AddBreezeOnApplicationAccess` (intentional non-AE admin host).

---

### Finding E4 — Phases 1–4 placement (EAC)

| Field | |
| --- | --- |
| **Problem** | Assess EAC startup against ADR-033 phases and Phase 3 authz ordering clarification. |
| **Evidence** | Auth via Shared-UI cookie/OIDC (Phase 1). Shell via MainLayout/`BoProviders` (Phase 2). Navigation is route-only — no AE (Phase 3 intentional). Platform Code/route authz via `BoAuthorizeRouteView` at router-time (Phase 3 clarification — compliant). Page business Access Denied for Apps/BE/App Config visibility; Users requires GSA group in catalog. Layout warms `EacPageAccess` allow keys (peer warm pattern). |
| **Recommended Action** | **Accept Phases 1–4 EAC placement as compliant** with intentional no-AE host. Do not add AE gate to EAC. Preserve router-time Code authz. |
| **Scope** | Documentation Only |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | EAC recorded as compliant non-AE host under clarified startup rules. |

---

### Finding E5 — Authenticated page-arrival lifecycle — **CLOSED (Architecture Authority)**

| Field | |
| --- | --- |
| **Problem** | ADR-032 / startup Phases 5–7 expect Stability-First page arrival. EAC uses `IBoPageLifecycle` only on Home; catalog pages skip stabilize/reveal handoff. |
| **Evidence** | `Home.razor`: `PageLifecycle.RunAsync(HomeEntrance)` + `MarkStableEnough`. **Zero** `CompleteHandoffOrRunAsync` in EAC. `Applications`, `BusinessEntities`, `Users`, `AppConfiguration` arrive via `OnInitializedAsync` and use `IBoPageFreezeService.RunAsync` for **work scopes** only. |
| **Recommended Action** | **Architecture Decision (Approved) — platform-wide, not EAC-catalog-only:** All **authenticated page arrivals** MUST participate in the ADR-032 lifecycle using `IBoPageLifecycle` (or the approved equivalent lifecycle entry point, e.g. `CompleteHandoffOrRunAsync` where AE handoff applies). Do **not** scope this requirement only to Applications, Business Entities, Users, or App Configuration — the requirement binds every authenticated page arrival across BreezeOn hosts. Op-scoped `IBoPageFreezeService.RunAsync` remains valid for discrete work; it does **not** replace page-arrival lifecycle. Reflect in STANDARDS; EAC (and all product hosts) must align. |
| **Scope** | Documentation + Major Implementation |
| **Owner Decision Required?** | No — Architecture Authority approved platform-wide page-arrival lifecycle. |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | STANDARDS mandate platform-wide authenticated page-arrival lifecycle; every authenticated page (EAC and all products) enters Stabilization → Reveal → Interactive via `IBoPageLifecycle` (or approved equivalent); Home-only adoption is non-compliant current practice. |

---

### Finding E6 — F5 / refresh behavior

| Field | |
| --- | --- |
| **Problem** | Confirm F5 matches ADR-033 Working Data / URL / auth rules for EAC. |
| **Evidence** | **Survives:** route; `BreezeOn.Auth`; theme/locale preference cookies. **Lost:** `EacConfigurationSession`, `EacDirtyStateGuard`, KeepAlive working copies, page UI state — new circuit. No sessionStorage persistence of configuration baselines. Shared-UI process AuthZ TTL may remain warm on same instance (Shared-UI Phase 3 Finding A3 — not EAC-local). |
| **Recommended Action** | **Accept EAC Working Data F5 loss as compliant.** Note Shared-UI AuthZ TTL cross-refresh warmth as dependency on Phase 3 Shared-UI implementation, not an EAC-local cache. |
| **Scope** | Documentation Only |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | EAC F5 story recorded compliant for Working Data; Shared-UI TTL dependency tracked upstream. |

---

### Finding E7 — Working Data State compliance (broader than ADR-020)

| Field | |
| --- | --- |
| **Problem** | Confirm EAC Working Data containers obey Browser Tab scope, Dirty State, and multi-tab independence. |
| **Evidence** | Configuration Session + dirty guard scoped per circuit. App Config modules register Dirty Save/Discard when active. PF KeepAlive retains working copies **within** circuit only. Applications/Users/BE pages do not use `EacDirtyStateGuard` (different surfaces). Multi-tab = independent circuits. |
| **Recommended Action** | **Accept Working Data compliance** for App Configuration workspace. No change to Dirty Guard ownership model required for ADR-033 alignment. |
| **Scope** | Documentation Only |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Working Data compliance recorded; Dirty State remains App Config–scoped by design. |

---

### Finding E8 — Diagnostics instrumentation missing

| Field | |
| --- | --- |
| **Problem** | ADR-033 requires startup milestone diagnostics before SLOs. EAC has none for Authentication / Application Initialization / Page Initialization / Stabilization / Reveal / Interactive. |
| **Evidence** | No milestone ActivitySource/events in EAC host. Existing logs (e.g. Users `ILogger`, Excel analyze debug timings in README_AI) are not startup-phase instrumentation. Shared-UI also lacks milestones (Phase 3 Finding B8) — EAC should consume platform milestones when Shared-UI provides them and/or emit host milestones for EAC-specific phases. |
| **Recommended Action** | Add EAC-consumable startup milestone diagnostics aligned to the six required milestones (prefer Shared-UI platform events + thin EAC host complements). Do not publish numeric SLOs until instrumentation exists. |
| **Scope** | Documentation + Major Implementation |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | EAC startup order explainable from diagnostics; coordinates with Shared-UI B8. |

---

## Part C — ADR-033 compliance and EAC-specific deviations

### Finding E9 — Intentional no-AE host (not a deviation)

| Field | |
| --- | --- |
| **Problem** | EAC has no Application Context gate; confirm this is intentional vs ADR-033 AE rules. |
| **Evidence** | MainLayout documents no product AE session on left nav. No `AddBreezeOnApplicationAccess`. EAC owns `P_GET_EACApplicationAccessContext` for **consumer** apps. App Config uses `VisibleContexts` / grant checks for chrome and writes — AE is not elevated to a security boundary. |
| **Recommended Action** | **No action required.** Record intentional non-AE admin host. Do not force ADR-022 bootstrap into EAC. |
| **Scope** | Reject Finding |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Reject |
| **Expected Outcome** | No-AE EAC host remains approved. |

---

### Finding E10 — No EAC-local process TTL caches

| Field | |
| --- | --- |
| **Problem** | Detect EAC-local time-based process caches conflicting with ADR-033. |
| **Evidence** | No `IMemoryCache` / `AddMemoryCache` in EAC `src`. Domain services Scoped. `BoGridCache` is component UI working set, not process TTL. AuthZ/AE process TTLs live in Shared-UI only; EAC consumes AuthZ Codes cache indirectly; AE bootstrap unused. |
| **Recommended Action** | **No EAC-local TTL removal.** Continue to refuse new EAC process TTL caches; rely on Shared-UI Phase 3 for ADR-012/014/022 code alignment. |
| **Scope** | Documentation Only |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | EAC TTL inventory closed empty; Shared-UI remains owner of process TTL remediation. |

---

### Finding E11 — Circuit-local `EacPageAccess` allow-list

| Field | |
| --- | --- |
| **Problem** | `EacPageAccess` holds allowed page keys / GSA task for the circuit — assess vs Page Scope Authorization State and process-cache bans. |
| **Evidence** | Scoped service; warmed from `IBoAuthorizationService` (which today uses Shared-UI process TTL). Used for nav/Home filtering and layout; page route still gated by `BoAuthorizeRouteView`. Privileged writes re-check. |
| **Recommended Action** | Treat as **acceptable Browser Tab / circuit UI projection** of authorization outcomes for chrome, not as a replacement for route authz or a process TTL cache. When Shared-UI moves to Page Scope authz state (Phase 3 A3), re-check that `EacPageAccess` seeds from the compliant source and clears on appropriate lifecycle boundaries. |
| **Scope** | Documentation + Minor Implementation |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | `EacPageAccess` remains chrome warm projection; stays lifecycle-aligned after Shared-UI authz successor lands. |

---

### Finding E12 — ADR-033 overall EAC posture

| Field | |
| --- | --- |
| **Problem** | Summarize whether EAC is ADR-033-aligned aside from named gaps. |
| **Evidence** | Working Data session mechanics, F5 loss, multi-tab independence, no-AE intentional, router-time Code authz, no local process TTL, Topic 9 Never Cache surfaces — aligned. Gaps: classification wording (E2), catalog page lifecycle (E5), diagnostics (E8), Shared-UI TTL dependency (noted). |
| **Recommended Action** | Close Phase 4 with E1/E3/E4/E6/E7/E9/E10 accepted; schedule E2/E5/E8 (and E11 follow-through after Shared-UI) as approved findings without a remediation plan in this document. |
| **Scope** | Documentation Only |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Phase 4 closed as findings record; EAC implementation only under later explicit authorization. |

---

## Part D — Startup phase compliance matrix (EAC)

| Phase | EAC reality | Compliance |
| --- | --- | --- |
| 1 Platform Initialization | Shared-UI cookie/OIDC | Compliant (Shared-UI Identity Gate TTL is upstream) |
| 2 Application Initialization | MainLayout + BoProviders | Compliant mechanism; diagnostics gap E8 |
| 3 Navigation Resolution | Route-only; no AE | Compliant intentional non-AE host |
| 4 Page Initialization | Router-time Code authz + page business rules | Compliant per Phase 3 clarification |
| 5 Page Stabilization | Home only via lifecycle | **Non-compliant current practice** vs platform-wide E5 decision |
| 6 Page Reveal | Home only | **Non-compliant current practice** vs platform-wide E5 decision |
| 7 Interactive State | Implicit; no milestone | **Gap E8** |

---

## Executive Summary

### Implement Now

- **E1, E3, E4, E6, E7, E9, E10, E12:** Record compliant / rejected items as decided.
- **E2:** EAC docs/comments → Working Data State vocabulary (ADR-020 RECLASSIFY completion in product docs).
- **E5:** **Closed as Architecture Decision** — platform-wide authenticated page-arrival `IBoPageLifecycle` (or approved equivalent); STANDARDS updated; EAC Home-only practice is non-compliant current practice.
- **E8:** Startup milestone diagnostics (coordinate with Shared-UI B8).
- **E11:** Keep `EacPageAccess` as circuit chrome projection; re-validate after Shared-UI AuthZ Page Scope successor.

### Future Validation

- Numeric SLOs (blocked on diagnostics).
- Re-check `EacPageAccess` seeding after Shared-UI ADR-014 replacement.

### Owner Decision Required

- **None remaining.** E5 platform-wide lifecycle decision approved.

### Potentially Overstated / Recheck

- Segment labels “Cache Always / Conditionally / Never” are operational fill taxonomy — **not** automatically non-compliant if type-level classification is Working Data (E2). Do not force a rename of segment enums solely for vocabulary if docs make Working Data primary.

### Recommended Disposition

**Phase 4 closed.** Approved findings recorded (including platform-wide E5). Do not treat this document as a remediation plan or implementation schedule. EAC code/doc changes proceed only under explicit Build Locally / implementation authorization. Sequence continues with **INV / QCR Consumer Applications Session & Cache Architecture Alignment Review**.
