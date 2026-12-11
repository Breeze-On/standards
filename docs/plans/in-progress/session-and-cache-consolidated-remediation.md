<!-- Classification: H; Scope: platform; Domain: Platform; Capability: SessionCache -->
# Session & Cache Architecture Consolidated Remediation

Owner: Architecture

**Status:** Consolidated remediation roadmap only. **Not** authorization to implement code. **No** numbered remediation delivery phases/waves.

**Upstream reviews (closed):**
- Phase 2 validation — [session-and-cache-architecture-validation-review.md](session-and-cache-architecture-validation-review.md)
- Phase 3 Shared-UI — [shared-ui-session-and-cache-alignment-review.md](shared-ui-session-and-cache-alignment-review.md)
- Phase 4 EAC — [eac-session-and-cache-alignment-review.md](eac-session-and-cache-alignment-review.md)
- Phase 5 INV/QCR — [inv-qcr-session-and-cache-alignment-review.md](inv-qcr-session-and-cache-alignment-review.md)

**Outcomes SSOT:** [cache-governance.md](../../../architecture/session-and-cache/cache-governance.md) § Architecture Validation Outcomes · [application-startup-flow.md](../../../architecture/session-and-cache/application-startup-flow.md) · [ADR-032](../../../decisions/ADR-032-stability-first-loading.md)

---

## Remediation backlog (Implement only)

Exclude Reject / Accept-only / Future Validation / already-closed architecture clarifications from active code/doc remediation.

| ID | Source | Work | Primary repo |
| --- | --- | --- | --- |
| A2 | P3 | ADR-012: REMOVE process Identity Gate TTL; Page Scope gate result | Shared-UI |
| A3 | P3 | ADR-014: REMOVE AuthZ Codes TTL; Page Scope authz state; privileged paths re-query DB | Shared-UI |
| A4 | P3 | ADR-022: REFACTOR AE bootstrap process TTL → circuit/Tab snapshot + event-driven invalidate | Shared-UI |
| B8 | P3 | Six startup milestone diagnostics (host-consumable) | Shared-UI |
| E2 | P4 | ADR-020 Working Data vocabulary in EAC docs/comments (segment Always/Conditional/Never retained) | EAC |
| E5 | P4 | All authenticated EAC page arrivals use `IBoPageLifecycle` | EAC |
| E8 | P4 | Consume/emit startup milestones | EAC |
| E11 | P4 | Re-validate `EacPageAccess` after A3 | EAC |
| C4 | P5 | Select Context lifecycle (INV + QCR); Application Error **exempt** (sole authenticated exemption) | INV, QCR |
| I1 | P5 | INV Status Report + My Tasks lifecycle | INV |
| C5 | P5 | Consume platform diagnostics | INV, QCR |
| C6 | P5 | PageAccess lifecycle alignment after A3; Home card AttributeCode consistency | INV, QCR |

Folded into the above (not separate backlog rows): B2/B3/B6/B7 (satisfied by A2–A4 + B8), B5 (superseded by E5 platform mandate).

Out of active remediation: A1, A5, B1, B4, B9, E1, E3, E4, E6, E7, E9, E10, C1–C3, C7 (Future Validation Dirty UX), I2, Q1, Q2.

---

## Workstreams (logical groups)

### WS-S1 — Shared-UI Page Scope platform (ADR-012 + ADR-014 together)

Implement A2 and A3 **in one Shared-UI change set** where practical:

- Shared page-entry / navigation-termination hooks for Page Scope state.
- Identity Gate result + AuthZ membership/Codes projection both Page Scope.
- Avoid two successive Page Scope infrastructure passes.

Depends on: none (foundation).
Blocks: E11, C6.

### WS-S2 — Shared-UI AE bootstrap lifecycle store (ADR-022)

Implement A4: circuit/Browser Tab snapshot; wire `Invalidate`; keep gate/resolver/URL AE.

**No hard dependency on WS-S1.** ADR-022 remediates Application Context bootstrap fact storage (circuit/Tab lifecycle). ADR-012/014 remediate Authentication Gate and Authorization Code Page Scope state. Different state categories, scopes, and code paths (`SqlBoApplicationAccessBootstrap` vs `SqlIdentitySessionGate` / `SqlBoAuthorizationService`). WS-S1 Page Scope hooks are **optional implementation convenience** for later cross-clearing of projections on membership events — not an architectural prerequisite for shipping A4.

Depends on: **none** (parallel with WS-S1).
Blocks: consumer F5/bootstrap correctness expectations.

### WS-S3 — Startup & Bootstrap remediation (dedicated)

Owns:

- B8 Shared-UI milestone diagnostics (Authentication → Interactive).
- Startup/bootstrap instrumentation contract products consume (E8, C5).
- Cross-check router-time Code → AE → AttributeCode ordering remains intact (already AA-approved).
- Coordinate with WS-S2 so AE bootstrap store changes do not land without reconstructible Navigation Resolution diagnostics.

Depends on: can start in parallel with WS-S1 and WS-S2 (diagnostics orthogonal to TTL removal).
Blocks: E8/C5 product consumption; numeric SLOs remain forbidden until B8 exists.

### WS-P1 — Platform-wide page-arrival lifecycle adoption

Owns E5, C4 (Select Context), I1:

- EAC: all authenticated pages (not Home-only); Application Error exempt.
- INV: Status Report, My Tasks, Select Context.
- QCR: Select Context (My Tasks / Status Report already compliant).
- Application Error is the **sole** authenticated lifecycle exemption (STANDARDS + product hosts).

Depends on: none (uses existing `IBoPageLifecycle` API).
Co-implement: INV Select Context + Status Report + My Tasks together; QCR Select Context with same pattern; EAC catalog pages as one EAC package.
Does **not** wait for WS-S1.

### WS-P2 — EAC ADR-020 documentation alignment

Owns E2 only (Working Data vocabulary). Independent; can run anytime.

### WS-P3 — Product PageAccess / Home card follow-through

Owns E11 + C6 after WS-S1 (A3). Re-seed/clear on Page Scope boundaries; align Home card visibility with AttributeCode.

---

## Dependency and sequencing (optimized for minimal rework)

```mermaid
flowchart TD
  closeP5[Close_P5_C4_and_STANDARDS_exemption]
  wsP2[WS_P2_EAC_ADR020_docs]
  wsS1[WS_S1_SharedUI_PageScope_012_014]
  wsS3[WS_S3_Startup_Bootstrap_diagnostics]
  wsS2[WS_S2_SharedUI_AE_022]
  wsP1[WS_P1_PageArrival_lifecycle]
  wsP3[WS_P3_PageAccess_followthrough]
  closeP5 --> wsP2
  closeP5 --> wsS1
  closeP5 --> wsS3
  closeP5 --> wsS2
  closeP5 --> wsP1
  wsS1 --> wsP3
  wsS3 --> wsP3
  wsS3 -->|"products consume milestones"| wsP1
```

**Recommended order of attack (not formal delivery phases):**

1. Close P5 + STANDARDS Application Error exemption + publish this roadmap (done in Phase 6 planning execution).
2. **Parallel:** WS-P2 (docs), WS-S1 (012+014), WS-S2 (022), WS-S3 (diagnostics), WS-P1 (lifecycle adoption).
3. **Then:** WS-P3 (PageAccess) after A3 shipped; product diagnostics hooks once B8 exists (may attach to WS-P1 tail or WS-P3).

**Do together to avoid duplicate work:**

- A2 + A3 (one Page Scope platform).
- INV lifecycle pages (Status Report + My Tasks + Select Context) in one INV change set.
- QCR Select Context alone (or with any residual QCR lifecycle polish).
- EAC all missing authenticated arrivals in one EAC lifecycle change set.
- B8 API once; EAC/INV/QCR only consume (no three bespoke milestone systems).

---

## Repo ownership matrix

| Workstream | Shared-UI | STANDARDS | EAC | INV | QCR |
| --- | --- | --- | --- | --- | --- |
| WS-S1 | Implement | Current-reality + target docs | — | — | — |
| WS-S2 | Implement | Docs | — | smoke AE hosts | smoke AE hosts |
| WS-S3 | Implement milestones | diagnostics SSOT | Consume | Consume | Consume |
| WS-P1 | — | Exemption docs (done) | All auth pages | I1 + Select Context | Select Context |
| WS-P2 | — | Already largely done | E2 wording | — | — |
| WS-P3 | — | — | E11 | C6 | C6 |

---

## Explicit non-goals

- No product/Shared-UI code implementation from this roadmap alone.
- No remediation “Phase 6.1 / Wave 1” delivery schedule.
- No Dirty State product UX (C7 Future Validation).
- No numeric SLOs.
- No moving platform Code authz after AE (B4 closed).
- No broadening Application Error lifecycle exemption.

## Next human step

Authorize implementation per workstream (action-specific). Prefer starting parallel WS-S1, WS-S2, WS-S3, WS-P1, and WS-P2 under separate explicit Build Locally / implementation prompts as desired.
