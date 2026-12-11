<!-- Classification: H; Scope: platform; Domain: Platform; Capability: SessionCache -->
# INV / QCR Consumer Applications Session & Cache Architecture Alignment Review

Owner: Architecture

**Status:** **Phase 5 closed.** Findings recorded; Architecture Authority decisions applied (including Finding C4: Select Context must use page-arrival lifecycle; Application Error sole authenticated exemption). **Do not** treat this document as authorization to implement product code, as a remediation plan, or as a phased delivery schedule. Next: [session-and-cache-consolidated-remediation.md](session-and-cache-consolidated-remediation.md).

**Upstream:**
- Phase 2 validation — [session-and-cache-architecture-validation-review.md](session-and-cache-architecture-validation-review.md)
- Phase 3 Shared-UI — **closed** — [shared-ui-session-and-cache-alignment-review.md](shared-ui-session-and-cache-alignment-review.md)
- Phase 4 EAC — **closed** — [eac-session-and-cache-alignment-review.md](eac-session-and-cache-alignment-review.md) (platform-wide authenticated page-arrival `IBoPageLifecycle` mandate)
- SSOT — [cache-governance.md](../../../architecture/session-and-cache/cache-governance.md) · [application-startup-flow.md](../../../architecture/session-and-cache/application-startup-flow.md) · [ADR-032](../../../decisions/ADR-032-stability-first-loading.md)

**Repos under review:**
- `breezeon-corp-fin-inv` (INV)
- `breezeon-busops-const-qcr` (QCR)

Finding shape: [review-governance.md](../../review-governance.md).

---

## Combined startup pattern (both apps)

```text
Cookie/OIDC (Shared-UI)
  → BoAuthorizeRouteView (router-time platform Code authz; catalogs use empty RequiredGroupCodes)
    → MainLayout / BoAppShell / BoProviders
      → BoApplicationContextGate (URL AE resolve + Shared-UI bootstrap snapshot)
        → InvAttributeAuthorization / QcrAttributeAuthorization (post-AE AttributeCode)
          → Page OnInitialized* / IBoPageLifecycle
```

Aligned with Phase 3 Architecture Authority ordering (router-time Code → AE Navigation Resolution → post-AE AttributeCode).

---

## Part A — Shared consumer findings (INV + QCR)

### Finding C1 — No product-local process TTL caches

| Field | |
| --- | --- |
| **Problem** | Confirm INV/QCR do not host ADR-012/014/022-class process TTL caches. |
| **Evidence** | Neither product registers `IMemoryCache` / process TTL for identity, authz Codes, or AE bootstrap. Both use Shared-UI `AddBreezeOnApplicationAccess` + Scoped product services only. |
| **Recommended Action** | **Accept.** ADR-012/014/022 TTL remediation remains Shared-UI-owned (Phase 3 A2–A4). Products must not add local process TTL caches. |
| **Scope** | Documentation Only |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Consumer TTL inventory closed empty; Shared-UI remains remediation owner. |

---

### Finding C2 — AE model and Topic 9 compliance

| Field | |
| --- | --- |
| **Problem** | Confirm AE is metadata/URL state (not Session Scope / security boundary / cache scope) and Topic 9 holds. |
| **Evidence** | Both wrap body in `BoApplicationContextGate` + product AttributeAuthorization after `IsResolved`. Nav uses `WithAeFromCurrent`. EAC-managed lookups via `IBoDataEntityLookupQueries` / people queries per interaction — no product EAC result `IMemoryCache`. Page-local display maps / `BoGridCache` are component Working Data (die with page/circuit). ADR-020 Configuration Session absent (correct). |
| **Recommended Action** | **Accept** AE-as-metadata and Topic 9 query-driven posture. Preserve gate → AttributeCode order. |
| **Scope** | Documentation Only |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Consumer AE/Topic 9 posture recorded compliant. |

---

### Finding C3 — F5 / multi-tab / Working Data storage

| Field | |
| --- | --- |
| **Problem** | Confirm F5 and multi-tab match ADR-033 for consumer Working Data. |
| **Evidence** | **Survives F5:** route, `AE=`, Process View `PGUID`/`pguid`, auth cookie, preference cookies. **Lost:** form models, `BoGridCache`, hydration maps, circuit chrome bridges (`*NewRequestActions`, `*ProcessViewChrome`). Multi-tab = independent circuits; no product `localStorage`/`sessionStorage` Working Data. |
| **Recommended Action** | **Accept** F5/multi-tab storage behavior as ADR-033-compliant. |
| **Scope** | Documentation Only |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Consumer refresh/tab independence recorded compliant. |

---

### Finding C4 — Platform-wide page-arrival lifecycle gaps — **CLOSED (Architecture Authority)**

| Field | |
| --- | --- |
| **Problem** | Architecture Authority (Phase 4 E5): every authenticated page arrival MUST use `IBoPageLifecycle` (or approved equivalent). INV and QCR still miss lifecycle on some authenticated routes. |
| **Evidence** | **INV compliant:** Home, New Request, Process View. **INV non-compliant:** Status Report, My Tasks (stubs; no lifecycle). **QCR compliant:** Home, New Request, Process View, Status Report, My Tasks. **Both:** Select Context authenticated without page-arrival lifecycle. Application Error authenticated; clears freeze by design (recursion-safe). `/Error` exception handler — typically non-catalog arrival. |
| **Recommended Action** | **Architecture Decision (Approved):** (1) **Select Context** is an authenticated page arrival and **MUST** participate in `IBoPageLifecycle` (or approved equivalent) on INV and QCR. (2) **Application Error** is **explicitly exempt** from the page-arrival lifecycle requirement due to its recursion-safe error-surface responsibilities. (3) Do **not** treat the Application Error exemption as applying to any other authenticated page. (4) INV must still adopt lifecycle on Status Report and My Tasks (Finding I1). Reflect Application Error as the sole authenticated lifecycle exemption in STANDARDS. |
| **Scope** | Documentation + Major Implementation |
| **Owner Decision Required?** | No — Architecture Authority decided Select Context required; Application Error sole exemption. |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Select Context uses page-arrival lifecycle; Application Error remains the only authenticated exemption; INV Status Report / My Tasks adopt lifecycle; no other exemptions implied. |

---

### Finding C5 — Startup / lifecycle diagnostics missing

| Field | |
| --- | --- |
| **Problem** | ADR-033 requires startup milestone diagnostics before SLOs. INV/QCR emit none. |
| **Evidence** | No product milestone instrumentation for Authentication / Application Initialization / Page Initialization / Stabilization / Reveal / Interactive. Lifecycle used on several pages without reconstructible diagnostics. |
| **Recommended Action** | Consume Shared-UI platform milestone diagnostics when delivered (Phase 3 B8); add thin host complements only if required to reconstruct consumer-specific AE/AttributeCode ordering. Do not publish numeric SLOs until instrumentation exists. |
| **Scope** | Documentation + Major Implementation |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Consumer startup order explainable from diagnostics (platform-first). |

---

### Finding C6 — Circuit-scoped PageAccess helpers vs Page Scope authz successor

| Field | |
| --- | --- |
| **Problem** | `InvPageAccess` / `QcrPageAccess` hold allowed page keys for the circuit. After Shared-UI ADR-014 Page Scope successor, these helpers must not become de-facto Application/circuit authz caches that outlive Page Scope. |
| **Evidence** | Both Scoped; warm from `IBoAuthorizationService` (today process TTL); used for nav/Home card filtering; AttributeCode re-evaluates in AttributeAuthorization. `CanShowHomeCard` often returns `IsResolved` only (cards may show routes AttributeAuthorization will deny) — UX inconsistency, both apps. |
| **Recommended Action** | Keep as chrome projection for now; after Shared-UI AuthZ Page Scope lands, re-seed/clear PageAccess on Page Scope boundaries. Separately align Home card visibility with AttributeCode policy (product UX consistency). |
| **Scope** | Documentation + Minor Implementation |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | PageAccess remains lifecycle-aligned chrome helper; Home cards do not advertise denied capabilities. |

---

### Finding C7 — Working Data without Dirty State abandon guards

| Field | |
| --- | --- |
| **Problem** | New Request (and similar) holds real Working Data without Dirty State leave/F5 abandon UX. |
| **Evidence** | INV `InvProcessEditModel` + grids; QCR New Request model + topic grids. No product Dirty Guard / beforeunload / LocationChanging abandon dialog (EAC Dirty Guard is App Config–scoped reference, not a Shared-UI product Dirty API). |
| **Recommended Action** | Record as Working Data **UX** gap (not a Session & Cache storage deviation). Future product Dirty State adoption when platform/product Dirty patterns are authorized — do not invent ad-hoc leave guards that fork EAC Dirty Guard. |
| **Scope** | Future Validation Only |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Future Validation |
| **Expected Outcome** | Storage compliance unchanged; Dirty UX tracked for later product work. |

---

## Part B — INV-specific findings

### Finding I1 — INV Status Report / My Tasks skip lifecycle

| Field | |
| --- | --- |
| **Problem** | INV authenticated Status Report and My Tasks do not use `IBoPageLifecycle`, violating the platform-wide mandate. QCR already adopted lifecycle on both. |
| **Evidence** | `breezeon-corp-fin-inv` `StatusReport.razor`, `MyTasks.razor` — locale/`OnInitialized` stubs only. QCR counterparts use `CompleteHandoffOrRunAsync`. |
| **Recommended Action** | Adopt `IBoPageLifecycle` on INV Status Report and My Tasks page arrival (same class as QCR). Covered under C4; called out for INV lag. |
| **Scope** | Documentation + Major Implementation |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | INV matches platform-wide lifecycle mandate on those routes. |

---

### Finding I2 — INV AE host wiring compliant

| Field | |
| --- | --- |
| **Problem** | Confirm INV AE consumer host composition. |
| **Evidence** | `Program.cs` + `InvServiceCollectionExtensions` `AddBreezeOnApplicationAccess`; `Routes` → `BoAuthorizeRouteView`; `MainLayout` Gate → `InvAttributeAuthorization` → Body. |
| **Recommended Action** | **No action required** beyond Shared-UI TTL dependency and C4/C5/C6. |
| **Scope** | Reject Finding |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Reject |
| **Expected Outcome** | INV host composition recorded compliant. |

---

## Part C — QCR-specific findings

### Finding Q1 — QCR My Tasks / Status Report lifecycle ahead of INV

| Field | |
| --- | --- |
| **Problem** | Record QCR compliance on placeholder authenticated pages relative to INV. |
| **Evidence** | QCR `MyTasks.razor` / `StatusReport.razor` use `CompleteHandoffOrRunAsync` + `_pageReady` withhold. |
| **Recommended Action** | **Accept as compliant** for those routes; use as reference pattern for INV I1. |
| **Scope** | Documentation Only |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | QCR lifecycle lead recorded; INV closes gap via I1. |

---

### Finding Q2 — QCR AE host wiring compliant

| Field | |
| --- | --- |
| **Problem** | Confirm QCR AE consumer host composition. |
| **Evidence** | Twin of INV: `AddBreezeOnApplicationAccess("BREEZEON-BUSOPS-CONST-QCR")`; Gate → `QcrAttributeAuthorization`; Scoped services; no local TTL. |
| **Recommended Action** | **No action required** beyond Shared-UI TTL dependency and C4/C5/C6. |
| **Scope** | Reject Finding |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Reject |
| **Expected Outcome** | QCR host composition recorded compliant. |

---

## Part D — Compliance matrices

### Authenticated page-arrival lifecycle

| Page | INV | QCR |
| --- | --- | --- |
| Home | Compliant | Compliant |
| New Request | Compliant | Compliant |
| Process View | Compliant | Compliant |
| Status Report | **Gap** | Compliant |
| My Tasks | **Gap** | Compliant |
| Select Context | **Must adopt lifecycle (C4)** | **Must adopt lifecycle (C4)** |
| Application Error | **Exempt (C4 sole exemption)** | **Exempt (C4 sole exemption)** |

### ADR-033 theme summary

| Theme | INV | QCR |
| --- | --- | --- |
| Product process TTL | None | None |
| Topic 9 | Compliant | Compliant |
| AE metadata / post-AE AttributeCode | Compliant | Compliant |
| F5 / multi-tab Working Data | Compliant | Compliant |
| Page-arrival lifecycle (platform-wide) | Partial (I1 + Select Context); Application Error exempt | Select Context remaining; Application Error exempt |
| Diagnostics | Missing | Missing |
| Dirty UX on Working Data | Missing | Missing |
| Shared-UI TTL inheritance | Yes | Yes |

---

## Executive Summary

### Implement Now

- **C1–C3, I2, Q1–Q2:** Record compliant / reject items.
- **C4:** **Closed** — Select Context MUST use `IBoPageLifecycle`; Application Error is the **sole** authenticated exemption; STANDARDS updated. INV Status Report / My Tasks still required (I1).
- **I1:** INV Status Report + My Tasks lifecycle adoption.
- **C5:** Diagnostics via Shared-UI platform milestones (+ thin host complements if needed).
- **C6:** PageAccess lifecycle re-check after Shared-UI AuthZ Page Scope; Home card AttributeCode consistency.

### Future Validation

- **C7:** Product Dirty State abandon UX for New Request Working Data.
- Numeric SLOs (blocked on diagnostics).

### Owner Decision Required

- **None remaining.** C4 closed (Select Context required; Application Error sole exemption).

### Potentially Overstated / Recheck

- Page-local DE display memoization dictionaries are Working Data hydration, not Topic 9 caches — do not escalate unless they gain process/Application Scope or TTL.

### Recommended Disposition

**Phase 5 closed.** Approved findings recorded (including C4). Do not treat this document as a remediation plan or implementation schedule. Product/Shared-UI code changes proceed only under explicit Build Locally / implementation authorization. Sequence continues with [session-and-cache-consolidated-remediation.md](session-and-cache-consolidated-remediation.md).
