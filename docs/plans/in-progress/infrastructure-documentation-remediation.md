<!-- Classification: AN; Scope: platform; Domain: Engineering; Capability: PlanningDevelopmentAgents -->
# Infrastructure documentation remediation

Temporary implementation plan. Source findings: [`infrastructure-documentation-contradictions-review.md`](infrastructure-documentation-contradictions-review.md) (Approved 2026-12-15).

**Status:** Workstreams A–H implemented locally (2026-12-15). Workstream J / INFRA-DOC-014 remains gated.

**Not** authoritative for shipped behavior until changes land in AA docs (and are committed/pushed by humans as appropriate).

---

## Goal

Apply the **smallest durable** documentation remediations for approved findings so ownership, routing, and current-vs-target framing align with `breezeon-system-infrastructure` — without wholesale relocation, IaC, workflows, or invented naming.

## Explicit exclusion

| Finding | Treatment in this plan |
| --- | --- |
| **INFRA-DOC-014** | **Out of routine remediation.** Carry forward only as an **architectural decision validation** workstream (separate gate). Do **not** “fix PE App Registration wording” until a decision is recorded (shared CE App Registration Application ID URI/audience vs approved exception ADR). |

INFRA-DOC-015 (PE infra routing) **is in scope**, but must **not** assert a resolved ENGINE App Registration shape while INFRA-DOC-014 remains undecided.

## Principles (mandatory)

- Preservation bias: keep OPS, business onboarding, Identity, authorization, product metadata in place.
- Minimum remediation order: fix statement → ownership reference → thin banner → replace duplication with reference → split → relocate → delete.
- No whole-document moves into infra in this plan.
- Do not invent Azure naming conventions, RBAC catalogs, KV secret inventories, Bicep, or OIDC workflows.
- Same-change-set: update finding Implementation state when remediations land.

## Workstreams

### A — STANDARDS ownership / current-vs-target (INFRA-DOC-001, 002)

**Files:** `docs/hosted-deployment.md`

1. Keep publish-profile procedure body as **current reality**.
2. Rewrite ownership principles so:
   - Azure deploy / provision / infra-identity **architecture** SSOT = `breezeon-system-infrastructure`.
   - This file = **current hosted deploy procedure** (temporary procedure home).
3. Soften “mechanism changes land here first” / OIDC absorption: target OIDC/WIF architecture lands in infra first; this file updates only when **current procedure** changes.
4. Retain existing ownership pointer; make body consistent with it.

**Done when:** No sentence claims STANDARDS owns living deploy architecture or OIDC architecture SSOT.

### B — STANDARDS routing surfaces (INFRA-DOC-003, 004)

**Files:** `docs/documentation.md`, `docs/application-model.md`

1. Dual-route: procedure → `hosted-deployment.md`; architecture → infra `README_AI.md`.
2. Update “New deployment requirement” checklist to include infra architecture when architecture changes.

**Done when:** Agents following documentation.md / application-model.md discover infra SSOT.

### C — CE definition alignment (INFRA-DOC-005, 006, 007)

**Files:** `docs/environments.md`, `docs/glossary.md`, `architecture/identity-and-authentication/cloud-architecture.md`

1. Keep each file’s primary ownership (vocabulary / glossary / Entra+DB auth model).
2. Align CE one-liners with ADR-035 cardinality **or** explicitly defer full Azure set to ADR-035 + infra `customer-environment.md` in one sentence (prefer thin reference over duplicating tables).
3. Add ADR-035/infra pointers where missing.

**Done when:** No CE definition silently equals “App Reg + DB + N App Services” without pointing at full Azure estate SSOT.

### D — Naming clarity (INFRA-DOC-008, 009)

**Files:** STANDARDS `docs/naming.md`; infra `architecture/naming.md`; optionally infra `README_AI.md` maturity row

1. STANDARDS: keep org/repo/code naming and `dev`/`uat`/`prd` **label tokens**; reframe concrete Azure resource examples as **current inventory examples**, not generative standards; link Azure naming process to infra.
2. Infra: mark App Registration **logical/Entra name** as decided by ADR-011; leave other Azure resource names open.
3. Do **not** invent new Azure naming patterns.

**Done when:** No doc claims unapproved Azure resource naming is mandatory generative standard; ADR-011 naming not listed as open.

### E — Onboarding / secrets framing (INFRA-DOC-010, 011, 025)

**Files:** `runbooks/customer-onboarding-master-flow.md`, `runbooks/customer-onboarding-authentication.md`, and one minimal secret-clarification site if needed (`hosted-deployment` / configuration-standard / Master Flow)

1. Master Flow Step 1: thin pointer to infra provision/deploy architecture; keep ops sequence.
2. Auth slice out-of-scope: procedure → hosted-deployment; architecture → infra identity/deployment.
3. INFRA-DOC-025: one clarifying sentence — CE includes KV resource (ADR-035); secret placement remains App Service settings until classification is decided.

**Done when:** Onboarding does not present itself as Azure estate SSOT; KV vs secrets not conflated.

### F — Landscape wording (INFRA-DOC-012)

**File:** `architecture/landscape.md`

1. Rename “App Service plan (EAC)” to shared DEV CE plan / current inventory wording.
2. Keep concrete resource names as inventory.

### G — Product deploy dual-routing (INFRA-DOC-013, 016)

**Files:**

- `breezeon-system-admin-eac/README.md`, `README_AI.md`
- `breezeon-system-shared-ui/README.md`, `README_AI.md`
- `breezeon-corp-fin-inv/README.md`, `README_AI.md`

1. Keep metadata tables.
2. Dual-link Deploy/Procedures: STANDARDS `hosted-deployment.md` + infra `README_AI.md` (or `architecture/deployment.md`).
3. INV README: add Procedures row matching EAC shape.

### H — Process Engine routing without App Registration decision (INFRA-DOC-015 only)

**Files:** `breezeon-system-process-engine/README.md`, `README_AI.md`, `docs/plans/in-progress/engine-deployed-service-implementation.md`; optional thin infra link on `docs/engine-authentication.md`

1. Add infra SSOT routing for Azure host / deploy / infrastructure identity architecture.
2. Keep product metadata and local procedure links.
3. **Do not** rewrite App Registration / ENGINE audience claims (blocked on INFRA-DOC-014 decision).
4. MI recommendation file: may add infra identity/CE links **without** resolving “App Registration for ENGINE” wording until the architecture decision lands.

### I — Valid keep (INFRA-DOC-017–024)

No edits. Confirm unchanged at closeout.

---

## Workstream J — INFRA-DOC-014 architecture decision validation (gated)

**Not part of routine doc remediation batches A–H.**

### Decision question

For hosted app↔ENGINE HTTPS auth using Managed Identity JWT:

1. **Preferred (aligns ADR-011/035):** Expose Application ID URI / API audience on the **one shared customer-environment App Registration**; consumers acquire tokens for that audience with system-assigned MI; **or**
2. **Exception path:** A separate App Registration (or other shape) is required — only via an explicit Accepted STANDARDS ADR that supersedes/amends ADR-011/035 consequences for ENGINE.

### Validation steps (before PE wording correction)

1. Record the decision in STANDARDS (ADR amend/new as required by `docs/adr.md`) and cite infra CE + infrastructure-identity living docs.
2. Only then update PE `managed-identity-recommendation.md` / related auth docs to match the decided shape.
3. Update INFRA-DOC-014 Implementation state after decision + docs.

Until then: PE remediations under Workstream H must remain silent on final App Registration cardinality for ENGINE API exposure.

---

## Implementation sequence

1. A → B (STANDARDS ownership then routing)
2. C → D → E → F (CE / naming / onboarding / landscape)
3. G (products)
4. H (PE routing only)
5. Closeout: mark finding Implementation states; leave INFRA-DOC-014 open on architecture track
6. J only when architecture decision is explicitly made

## Out of scope

- Relocating `hosted-deployment.md` or SQL templates into infra
- Implementing OIDC/WIF, Bicep, workflows, cloud changes
- Defining Azure naming conventions
- Resolving Key Vault secret classification beyond clarifying sentence
- Routine “fix” of INFRA-DOC-014 without architecture decision

## Done criteria

- Approved routine findings (all except 014 and valid-keeps) remediated with smallest durable edits
- No new documentation trees; no invented naming
- INFRA-DOC-014 remains gated on architecture decision validation
- Findings file Implementation states updated for completed items
- Stop after documentation remediations; no further phases invented in this plan
