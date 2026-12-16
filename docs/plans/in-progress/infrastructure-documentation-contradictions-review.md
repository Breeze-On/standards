<!-- Classification: AN; Scope: platform; Domain: Engineering; Capability: PlanningDevelopmentAgents -->
# Infrastructure documentation contradictions review (Phase 2)

Temporary decision-ready findings artifact. **Not** authoritative for shipped behavior. **No remediations applied in this phase.**

Approval state (document): **Approved** (2026-12-15) — remediations authorized for planning/implementation except INFRA-DOC-014 (architecture decision track)  
Implementation state (document): **Routine remediations complete** (2026-12-15) — INFRA-DOC-014 remains Not Started on architecture decision track

**Approval notes**

- Overall findings approved for carry-forward into remediation planning.
- **INFRA-DOC-014** (Process Engine App Registration / ENGINE audience) is **not** a routine documentation correction. It must be explicitly validated as an architectural decision before any PE wording change that asserts CE App Registration shape for ENGINE API exposure.
- Valid-keep findings (INFRA-DOC-017–024): approved as **no remediation**.

---

## 1. Executive summary

This review compared the current BreezeOn documentation corpus to the locked Customer Environment / infrastructure ownership baseline and the living SSOT in `breezeon-system-infrastructure`.

**Balanced review statement:** A document may remain authoritative in its current repository if the content falls within that repository's approved ownership boundaries. Content is not wrong merely because it lives outside `breezeon-system-infrastructure`.

**Expected outcome framing:** Findings primarily concern ownership wording, agent routing, missing authoritative references, and current-state vs target-state clarification. Major document relocation is **not** assumed and is recommended only with explicit justification (none of the primary findings require wholesale relocation).

**Highest-impact themes:**

1. STANDARDS `hosted-deployment.md` still claims STANDARDS owns deployment standards and that OIDC mechanism changes “land here first,” while also pointing architecture SSOT to infrastructure (ownership conflict + current vs target).
2. Product/platform `README` / `README_AI` deploy rows still route only to STANDARDS `hosted-deployment.md` (missing infra architecture routing).
3. Process Engine docs imply a separate App Registration for ENGINE and own hosted MI guidance without infra SSOT links.
4. Several STANDARDS CE definitions still describe only App Registration + database + N App Services, omitting the full ADR-035 Azure resource set (incomplete vs locked model; fix with thin references, not relocation).
5. STANDARDS `naming.md` presents concrete Azure name patterns as generative standards while infra naming conventions remain open questions.

**Preservation:** MI SQL procedure/templates, business Identity/App Registration auth docs (ADR-011), onboarding business slices, product deploy metadata, and ADR-035 itself should remain in place.

---

## 2. Review scope and method

| Repo | Local path |
| --- | --- |
| STANDARDS | `C:\Users\david\Projects\standards` |
| breezeon-system-infrastructure | `C:\Users\david\Projects\breezeon-system-infrastructure` |
| EAC | `C:\Users\david\Projects\breezeon-system-admin-eac` |
| SHARED-UI | `C:\Users\david\Projects\breezeon-system-shared-ui` |
| Process Engine | `C:\Users\david\Projects\breezeon-system-process-engine` |
| INV | `C:\Users\david\Projects\breezeon-corp-fin-inv` |
| Org profile | `C:\Users\david\Projects\Breeze-On-github` |

**Method:** Content-based review (not filename-limited). Priority hotspot read-through plus targeted searches for deploy ownership, Managed Identity, SQL passwords, App Registration cardinality, subscription/RG/ASP, publish profile, OIDC, naming, and agent routing. Compared evidence to locked baseline and infra [`README_AI.md`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/README_AI.md).

**Principles applied:** balanced review; preservation bias; minimum durable remediation order (fix statement → ownership reference → thin banner → replace duplication with reference → split → relocate → delete).

---

## 3. Approved architecture baseline

Locked (not reconsidered):

- Customer Environment is the primary Azure isolation boundary ([ADR-035](../../decisions/ADR-035-customer-environment-architecture.md); living AA: infra `architecture/customer-environment.md`).
- One subscription, resource group, App Service Plan, Key Vault, SQL Server, SQL Database, and App Registration per customer-environment; Applications are the only 1..N object.
- System-assigned Managed Identity per App Service; MI required; SQL passwords prohibited; app→Azure SQL via MI.
- Infrastructure provisioning, application deployment, and runtime identity are separate concerns.
- GitHub OIDC / Workload Identity Federation is the **target** deployment model (not necessarily current implementation).
- Naming must be deterministic and generated; **concrete Azure naming conventions remain unresolved**.
- Living Azure infrastructure / deployment / infrastructure identity / automation architecture SSOT: `breezeon-system-infrastructure`.
- STANDARDS owns organizational ADRs (including ADR-035), business Identity, authorization, and org engineering standards.
- Other repositories reference infrastructure architecture rather than duplicating it.

---

## 4. Findings summary by severity and type

### By severity

| Severity | Count | IDs |
| --- | --- | --- |
| Critical | 0 | — |
| High | 5 | INFRA-DOC-001, 002, 003, 014, 015 |
| Medium | 10 | INFRA-DOC-004, 005, 006, 007, 008, 009, 010, 013, 016, 011 |
| Low | 2 | INFRA-DOC-012, 025 |
| Valid keep (no change) | 8 | INFRA-DOC-017–024 |

### By type

| Type | Count |
| --- | --- |
| Ownership conflict | 2 |
| Current-state versus target-state confusion | 3 |
| Incorrect agent routing | 3 |
| Missing authoritative reference | 4 |
| Architectural contradiction | 3 |
| ADR overlap | 1 |
| Valid content requiring no change | 8 |

No Critical findings: nothing in the corpus was assessed as likely to cause agents to invent a second subscription/RG per app or restore SQL passwords for hosted apps. High findings are competing ownership/routing that could cause agents to treat STANDARDS or Process Engine as living Azure architecture SSOT, or invent a second App Registration.

---

## 5. Detailed findings

### INFRA-DOC-001 — STANDARDS hosted-deployment claims ownership of deployment standards

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-001 |
| **Title** | `hosted-deployment.md` still asserts STANDARDS owns deployment standards |
| **Severity** | High |
| **Finding type** | Ownership conflict |
| **Current owner/repository** | STANDARDS |
| **Exact file path** | `docs/hosted-deployment.md` |
| **Exact section or heading** | Lead paragraph; § Hosted Deployment Principles |
| **Evidence** | Ownership pointer acknowledges infra SSOT, then: “Deployment standards are maintained centrally within STANDARDS”; Principle 1: “STANDARDS owns deployment standards — procedures, secret names, workflow conventions, App Service stack rules.” |
| **Conflicting or authoritative source** | infra `README_AI.md` (deployment architecture SSOT); `docs/documentation-governance.md` land-here-first for Azure architecture |
| **Detailed explanation** | The file correctly labels itself as current-reality procedure in places, but still claims org ownership of deployment standards and AI discovery via this file alone. That competes with the approved living architecture owner. |
| **Why it matters** | Agents resolving “who owns deploy architecture?” get contradictory answers in the same document. |
| **Recommended authoritative owner** | Architecture: `breezeon-system-infrastructure`. Current publish-profile **procedure**: may remain in STANDARDS until a later approved relocation of procedure only. |
| **Recommended remediation** | Fix ownership statements (preference order #1–#2): distinguish procedure (this file, temporary home) vs architecture (infra). Do **not** relocate the whole document. |
| **Files that would be affected** | `docs/hosted-deployment.md` |
| **Disposition** | Updated |
| **Dependencies / sequencing** | Do before or with INFRA-DOC-002, 003, 013 |
| **Approval state** | Approved |
| **Implementation state** | Done |

---

### INFRA-DOC-002 — OIDC mechanism “lands here first” vs OIDC as infra target architecture

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-002 |
| **Title** | Publish-profile current path conflated with OIDC target ownership |
| **Severity** | High |
| **Finding type** | Current-state versus target-state confusion |
| **Current owner/repository** | STANDARDS |
| **Exact file path** | `docs/hosted-deployment.md` |
| **Exact section or heading** | Lead “Current Reality Only”; Principle 4; Governance (mechanism changes) |
| **Evidence** | “Future mechanisms (OIDC federated credentials…) are absorbed here first”; Principle 4: “Mechanism changes land here first — OIDC…”. Document also describes today’s publish-profile path as current. |
| **Conflicting or authoritative source** | infra `architecture/deployment.md` / `infrastructure-identity.md` (OIDC/WIF target); locked baseline |
| **Detailed explanation** | Accurate current publish-profile procedure is valid. Claiming OIDC architecture must land in STANDARDS first contradicts infra ownership of deployment/identity architecture. |
| **Why it matters** | Future OIDC work may be designed in the wrong SSOT; agents may treat publish-profile as the permanent architecture. |
| **Recommended authoritative owner** | Target deploy identity/architecture: infra. Current procedure: STANDARDS `hosted-deployment.md` until procedure home is reconsidered. |
| **Recommended remediation** | Clarify dual representation (preference #1–#3): today = publish profile (procedure); target = OIDC/WIF (infra architecture). Soften “land here first” to procedure-only updates. |
| **Files that would be affected** | `docs/hosted-deployment.md` |
| **Disposition** | Updated |
| **Dependencies / sequencing** | With INFRA-DOC-001 |
| **Approval state** | Approved |
| **Implementation state** | Done |

---

### INFRA-DOC-003 — documentation.md treats hosted-deployment as sole deploy canonical home

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-003 |
| **Title** | Doc governance still routes all deployment authority to `hosted-deployment.md` |
| **Severity** | High |
| **Finding type** | Incorrect agent routing |
| **Current owner/repository** | STANDARDS |
| **Exact file path** | `docs/documentation.md` |
| **Exact section or heading** | STANDARDS layout table; runbooks note; Change-class checklist “New deployment requirement” |
| **Evidence** | “`docs/hosted-deployment.md` — Canonical hosted deploy standard…”; “deploy standard lives in `hosted-deployment.md`”; “New deployment requirement → hosted-deployment.md and/or owning runbook” — no infra architecture owner. |
| **Conflicting or authoritative source** | STANDARDS `README_AI.md` (already dual-routes Azure infra/deploy); infra `README_AI.md` |
| **Detailed explanation** | Entry/governance docs that omit infra cause agents who start from documentation.md to miss the living architecture SSOT. |
| **Why it matters** | Competing discovery paths: README_AI points to infra; documentation.md does not. |
| **Recommended authoritative owner** | Procedure: `hosted-deployment.md`. Architecture: infra. |
| **Recommended remediation** | Add dual-routing sentences (preference #2–#3). Do not move documentation.md. |
| **Files that would be affected** | `docs/documentation.md` |
| **Disposition** | Updated |
| **Dependencies / sequencing** | After INFRA-DOC-001 wording direction |
| **Approval state** | Approved |
| **Implementation state** | Done |

---

### INFRA-DOC-004 — application-model.md org deploy ownership points only to STANDARDS procedure

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-004 |
| **Title** | Application model deploy expectations omit infrastructure SSOT |
| **Severity** | Medium |
| **Finding type** | Missing authoritative reference |
| **Current owner/repository** | STANDARDS |
| **Exact file path** | `docs/application-model.md` |
| **Exact section or heading** | Must not own / Deployment expectations |
| **Evidence** | Org deploy standard cited as `hosted-deployment.md` for procedures, secrets, workflow conventions, App Service stack — no infra architecture link. |
| **Conflicting or authoritative source** | infra `README_AI.md` ownership map |
| **Detailed explanation** | Product-model guidance correctly keeps products thin but still presents STANDARDS procedure as the only org deploy home. |
| **Why it matters** | New apps bootstrap without discovering living deploy architecture. |
| **Recommended authoritative owner** | Unchanged product-model ownership in STANDARDS; add infra reference for architecture. |
| **Recommended remediation** | One-sentence architecture pointer (preference #2). |
| **Files that would be affected** | `docs/application-model.md` |
| **Disposition** | Updated |
| **Dependencies / sequencing** | With INFRA-DOC-003 |
| **Approval state** | Approved |
| **Implementation state** | Done |

---

### INFRA-DOC-005 — environments.md CE definition incomplete vs ADR-035

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-005 |
| **Title** | Environments CE layer omits full Azure resource cardinality |
| **Severity** | Medium |
| **Finding type** | Architectural contradiction |
| **Current owner/repository** | STANDARDS |
| **Exact file path** | `docs/environments.md` |
| **Exact section or heading** | Three layers (Customer-Environment row) |
| **Evidence** | CE described as “one App Registration + one customer database + N product App Services” with no subscription/RG/ASP/KV/SQL Server and no ADR-035/infra link. |
| **Conflicting or authoritative source** | ADR-035; infra `architecture/customer-environment.md` |
| **Detailed explanation** | Vocabulary doc remains the right home for Environment Label vs CE vs GitHub Environment. Incomplete CE Azure set risks agents treating App Reg+DB+App Services as the full isolation model. |
| **Why it matters** | Incomplete isolation model understates locked shared infrastructure. |
| **Recommended authoritative owner** | Environments vocabulary: STANDARDS. Azure resource model: infra + ADR-035. |
| **Recommended remediation** | Keep three-layer table; add thin ADR-035/infra reference and align CE one-liner (preference #1–#2). Do not relocate environments.md. |
| **Files that would be affected** | `docs/environments.md` |
| **Disposition** | Updated |
| **Dependencies / sequencing** | With INFRA-DOC-006, 007 |
| **Approval state** | Approved |
| **Implementation state** | Done |

---

### INFRA-DOC-006 — glossary Customer-Environment incomplete cardinality

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-006 |
| **Title** | Glossary CE entry incomplete despite infra SSOT pointer |
| **Severity** | Medium |
| **Finding type** | Architectural contradiction |
| **Current owner/repository** | STANDARDS |
| **Exact file path** | `docs/glossary.md` |
| **Exact section or heading** | Customer-Environment |
| **Evidence** | Still “one App Registration…, one shared customer database, and N product App Services”; already adds “Azure resource-model SSOT: breezeon-system-infrastructure (ADR-035).” |
| **Conflicting or authoritative source** | ADR-035 |
| **Detailed explanation** | Pointer is a valid keep; body still understates cardinality. |
| **Why it matters** | Agents may stop at the short definition and skip the SSOT link. |
| **Recommended authoritative owner** | Glossary: STANDARDS. Resource model: infra. |
| **Recommended remediation** | Align definition sentence with ADR-035; keep SSOT pointer (preference #1–#2). |
| **Files that would be affected** | `docs/glossary.md` |
| **Disposition** | Updated |
| **Dependencies / sequencing** | With INFRA-DOC-005 |
| **Approval state** | Approved |
| **Implementation state** | Done |

---

### INFRA-DOC-007 — cloud-architecture.md CE scoped to App Reg + DB + App Services only

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-007 |
| **Title** | Identity cloud architecture omits Azure estate SSOT pointer |
| **Severity** | Medium |
| **Finding type** | Missing authoritative reference |
| **Current owner/repository** | STANDARDS |
| **Exact file path** | `architecture/identity-and-authentication/cloud-architecture.md` |
| **Exact section or heading** | Customer environments |
| **Evidence** | Documents one App Registration, one customer database, N product deployments — appropriate for Entra/auth scope — without ADR-035/infra Azure estate pointer. |
| **Conflicting or authoritative source** | ADR-035; infra `customer-environment.md` |
| **Detailed explanation** | File should remain the business Identity / Entra hosting companion. It should not become Azure resource-model SSOT, nor silently redefine CE as App Reg+DB only. |
| **Why it matters** | Auth agents inherit incomplete CE Azure meaning. |
| **Recommended authoritative owner** | Entra/App Registration auth behavior: STANDARDS Identity tree. Azure estate: infra. |
| **Recommended remediation** | One-line pointer to ADR-035/infra (preference #2). Do not relocate. |
| **Files that would be affected** | `architecture/identity-and-authentication/cloud-architecture.md` |
| **Disposition** | Updated |
| **Dependencies / sequencing** | With INFRA-DOC-005 |
| **Approval state** | Approved |
| **Implementation state** | Done |

---

### INFRA-DOC-008 — naming.md presents concrete Azure patterns as generative standard

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-008 |
| **Title** | STANDARDS Azure naming examples conflict with open naming architecture |
| **Severity** | Medium |
| **Finding type** | Architectural contradiction |
| **Current owner/repository** | STANDARDS |
| **Exact file path** | `docs/naming.md` |
| **Exact section or heading** | Environments (labels and Azure suffixes) |
| **Evidence** | “Examples (pattern): App Service `breezeon-system-admin-eac-dev`; resource group `RG-BREEZEON-DEV`; SQL server hostname token `…-dev…`. New or recreated resources must follow this table.” |
| **Conflicting or authoritative source** | infra `architecture/naming.md` (no conventions defined; open questions for RG/SQL/App Service names) |
| **Detailed explanation** | Environment **label tokens** (`dev`/`uat`/`prd`) can remain STANDARDS vocabulary. Presenting full Azure resource name patterns as mandatory generative standards invents conventions the infra SSOT marks open. |
| **Why it matters** | Operators/agents may mint new resources using unapproved full naming patterns. |
| **Recommended authoritative owner** | Org/repo/code naming: STANDARDS. Azure resource naming process: infra. |
| **Recommended remediation** | Scope section to label tokens; mark concrete names as current inventory examples (or landscape); point Azure naming process to infra (preference #1–#4). Do not invent replacement patterns. Do not relocate whole naming.md. |
| **Files that would be affected** | `docs/naming.md` |
| **Disposition** | Updated |
| **Dependencies / sequencing** | Coordinate with INFRA-DOC-009 |
| **Approval state** | Approved |
| **Implementation state** | Done |

---

### INFRA-DOC-009 — ADR-011 App Registration display naming vs infra open naming list

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-009 |
| **Title** | Infra open naming list conflicts with accepted ADR-011 App Registration name |
| **Severity** | Medium |
| **Finding type** | ADR overlap |
| **Current owner/repository** | STANDARDS (ADR-011) / breezeon-system-infrastructure (`architecture/naming.md`) |
| **Exact file path** | `decisions/ADR-011-app-registration-per-customer-environment.md`; infra `architecture/naming.md` |
| **Exact section or heading** | ADR-011 Decision; infra Open naming questions |
| **Evidence** | ADR-011 Accepted: one App Registration per CE named `{Customer}-{ENV}`. Infra open table lists “App Registration name / display name” as Open Question. |
| **Conflicting or authoritative source** | ADR-011 (Accepted) vs infra naming open registry |
| **Detailed explanation** | Cardinality is aligned. Logical Entra App Registration naming is already decided in STANDARDS Identity/hosting ADR space. Infra open list should not reopen that decision for Azure resource naming of other types. |
| **Why it matters** | Agents may treat App Registration naming as undecided and invent alternatives. |
| **Recommended authoritative owner** | App Registration **Entra display/logical name**: STANDARDS ADR-011 / Identity architecture. Other Azure resource names: remain open in infra. |
| **Recommended remediation** | Update infra open table to mark App Registration logical name as decided by ADR-011 (preference #1). Do not reopen ADR-011. No STANDARDS relocation. |
| **Files that would be affected** | infra `architecture/naming.md`; optionally `README_AI.md` maturity row clarification |
| **Disposition** | Updated |
| **Dependencies / sequencing** | With INFRA-DOC-008 |
| **Approval state** | Approved |
| **Implementation state** | Done |

---

### INFRA-DOC-010 — Customer onboarding Master Flow Step 1 lacks infra architecture pointer

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-010 |
| **Title** | Master Flow provisioning step routes only to hosted-deployment / database |
| **Severity** | Medium |
| **Finding type** | Missing authoritative reference |
| **Current owner/repository** | STANDARDS |
| **Exact file path** | `runbooks/customer-onboarding-master-flow.md` |
| **Exact section or heading** | Scope; Step 1 — Customer-environment provisioning |
| **Evidence** | Scope includes Azure App Service, SQL catalog, Managed Identity provisioning; Step 1 actions provision App Services/SQL/MI and deploy per `hosted-deployment.md` without infra architecture links. |
| **Conflicting or authoritative source** | infra `architecture/deployment.md`, `customer-environment.md` |
| **Detailed explanation** | Master Flow correctly remains the business/ops sequencing SSOT. It should not own Azure estate architecture, but Step 1 should reference it. |
| **Why it matters** | Onboarding operators may treat the runbook as the Azure topology SSOT. |
| **Recommended authoritative owner** | Onboarding sequence: STANDARDS runbooks. Azure estate/provision architecture: infra. |
| **Recommended remediation** | Add thin Step 1 architecture pointers (preference #2–#3). Keep MI grant/schema apply ops detail. Do not relocate Master Flow. |
| **Files that would be affected** | `runbooks/customer-onboarding-master-flow.md` |
| **Disposition** | Updated |
| **Dependencies / sequencing** | With INFRA-DOC-011 |
| **Approval state** | Approved |
| **Implementation state** | Done |

---

### INFRA-DOC-011 — Auth onboarding out-of-scope routes MI/deploy only to hosted-deployment

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-011 |
| **Title** | Auth onboarding omits infra for MI/deploy architecture |
| **Severity** | Medium |
| **Finding type** | Incorrect agent routing |
| **Current owner/repository** | STANDARDS |
| **Exact file path** | `runbooks/customer-onboarding-authentication.md` |
| **Exact section or heading** | Out of scope |
| **Evidence** | Azure SQL MI / App Service deploy mechanics → `hosted-deployment.md` only. |
| **Conflicting or authoritative source** | infra `infrastructure-identity.md`, `deployment.md` |
| **Detailed explanation** | Correct to keep Entra/auth workflows in the auth slice. Dual-route procedure vs architecture. |
| **Why it matters** | Auth cutover agents miss living MI/deploy architecture. |
| **Recommended authoritative owner** | Auth cutover: STANDARDS runbook. Procedure: hosted-deployment. Architecture: infra. |
| **Recommended remediation** | Split out-of-scope pointer (preference #2). |
| **Files that would be affected** | `runbooks/customer-onboarding-authentication.md` |
| **Disposition** | Updated |
| **Dependencies / sequencing** | After INFRA-DOC-001 |
| **Approval state** | Approved |
| **Implementation state** | Done |

---

### INFRA-DOC-012 — Landscape labels App Service Plan as “(EAC)”

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-012 |
| **Title** | DEV inventory wording implies EAC-owned App Service Plan |
| **Severity** | Low |
| **Finding type** | Architectural contradiction |
| **Current owner/repository** | STANDARDS |
| **Exact file path** | `architecture/landscape.md` |
| **Exact section or heading** | Azure hosting (implemented — DEV) inventory table |
| **Evidence** | Row “App Service plan (EAC) — `asp-breezeon-dev`” while ADR-035 requires one ASP shared per CE. |
| **Conflicting or authoritative source** | ADR-035 |
| **Detailed explanation** | Physical inventory is valuable current-state documentation. Labeling the plan “(EAC)” suggests per-app ownership. |
| **Why it matters** | Mild misreading of shared CE infrastructure. |
| **Recommended authoritative owner** | Current inventory: STANDARDS landscape. CE model: infra/ADR-035. |
| **Recommended remediation** | Rename to shared DEV CE plan / current inventory wording (preference #1). Keep concrete names. |
| **Files that would be affected** | `architecture/landscape.md` |
| **Disposition** | Updated |
| **Dependencies / sequencing** | None |
| **Approval state** | Approved |
| **Implementation state** | Done |

---

### INFRA-DOC-013 — Product README_AI deploy rows omit infrastructure SSOT

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-013 |
| **Title** | EAC / SHARED-UI / INV deploy routing points only to STANDARDS procedure |
| **Severity** | Medium |
| **Finding type** | Incorrect agent routing |
| **Current owner/repository** | EAC, SHARED-UI, INV |
| **Exact file path** | `breezeon-system-admin-eac/README.md`, `README_AI.md`; `breezeon-system-shared-ui/README.md`, `README_AI.md`; `breezeon-corp-fin-inv/README_AI.md` |
| **Exact section or heading** | Deploy / Task routing Deploy |
| **Evidence** | Procedures/Deploy rows cite STANDARDS `hosted-deployment.md` only (product metadata correctly listed). |
| **Conflicting or authoritative source** | infra `README_AI.md` (products own metadata; architecture/procedures link to infra) |
| **Detailed explanation** | Product metadata is valid. Missing architecture link causes agents to treat STANDARDS procedure as the only deploy authority. |
| **Why it matters** | Cross-repo discovery never reaches living deploy architecture. |
| **Recommended authoritative owner** | Metadata: product repos. Procedure (current): STANDARDS. Architecture: infra. |
| **Recommended remediation** | Dual-link Deploy rows (preference #2–#3). Do not move product docs. |
| **Files that would be affected** | Listed product README / README_AI files |
| **Disposition** | Updated |
| **Dependencies / sequencing** | After INFRA-DOC-001 |
| **Approval state** | Approved |
| **Implementation state** | Done |

---

### INFRA-DOC-014 — Process Engine MI doc implies separate App Registration for ENGINE

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-014 |
| **Title** | ENGINE Managed Identity recommendation risks second App Registration per CE |
| **Severity** | High |
| **Finding type** | Architectural contradiction |
| **Current owner/repository** | breezeon-system-process-engine |
| **Exact file path** | `docs/managed-identity-recommendation.md` |
| **Exact section or heading** | Recommendation §2 |
| **Evidence** | “Expose an App Registration (or API URI) for ENGINE with an Application ID URI / audience.” Hosted JWT follow-up: “when DEV App Service + App Registration exist.” |
| **Conflicting or authoritative source** | ADR-035 / ADR-011 (one App Registration per CE); infra `customer-environment.md` |
| **Detailed explanation** | App↔ENGINE MI JWT may need an Application ID URI/audience. That must not be documented as a second product App Registration inside a CE. Ambiguous “App Registration for ENGINE” wording is the risk. |
| **Why it matters** | Could cause operators to create a second registration and break CE isolation/consent model. |
| **Recommended authoritative owner** | CE App Registration cardinality: ADR-035/011 + infra. Product-specific ENGINE HTTP auth mechanics: Process Engine (with infra/Identity references). |
| **Recommended remediation** | **Not a routine documentation correction.** Explicitly validate as an architectural decision (shared CE App Registration Application ID URI vs approved exception ADR) before any PE wording change. Do not invent. Link infra CE + identity docs only after decision. |
| **Files that would be affected** | Decision record (STANDARDS ADR and/or Identity/infra AA) then `docs/managed-identity-recommendation.md`; possibly `docs/engine-authentication.md` |
| **Disposition** | Requires owner decision (architecture validation track) |
| **Dependencies / sequencing** | Gate PE App Registration wording; INFRA-DOC-015 routing may proceed without asserting the App Registration shape |
| **Approval state** | Approved — architecture decision track (not routine remediation) |
| **Implementation state** | Not Started (gated — architecture decision validation) |

---

### INFRA-DOC-015 — Process Engine hosting docs/plans own Azure host guidance without infra SSOT

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-015 |
| **Title** | Process Engine Hosting / plans omit infrastructure architecture SSOT |
| **Severity** | High |
| **Finding type** | Ownership conflict |
| **Current owner/repository** | breezeon-system-process-engine |
| **Exact file path** | `README.md` (Hosting); `README_AI.md`; `docs/plans/in-progress/engine-deployed-service-implementation.md` |
| **Exact section or heading** | Hosting; Task routing; W5/W7 hosted deploy sections |
| **Evidence** | Hosting points to local MI recommendation and workflow; plans describe App Service publish-profile deploy via STANDARDS `hosted-deployment` only; README_AI lacks infra deploy/identity rows. |
| **Conflicting or authoritative source** | infra `README_AI.md` |
| **Detailed explanation** | ENGINE may retain App Service name/workflow metadata and app↔ENGINE product auth notes. Azure host/deploy/MI **architecture** must not be owned only inside PE. |
| **Why it matters** | Second informal Azure architecture home. |
| **Recommended authoritative owner** | Metadata + ENGINE product auth: PE. Azure deploy/identity architecture: infra. Current procedure: STANDARDS hosted-deployment. |
| **Recommended remediation** | Add infra routing; demote local MI doc to product note with infra links (preference #2–#4). Do not relocate PE product docs wholesale. |
| **Files that would be affected** | PE `README.md`, `README_AI.md`, MI recommendation, engine deploy plan |
| **Disposition** | Updated |
| **Dependencies / sequencing** | With INFRA-DOC-014 |
| **Approval state** | Approved |
| **Implementation state** | Done |

---

### INFRA-DOC-016 — INV README Deploy table missing Procedures row

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-016 |
| **Title** | INV human README Deploy section omits procedure/architecture links |
| **Severity** | Medium |
| **Finding type** | Missing authoritative reference |
| **Current owner/repository** | breezeon-corp-fin-inv |
| **Exact file path** | `README.md` |
| **Exact section or heading** | Deploy (DEV) |
| **Evidence** | Table lists App Service / RG / URL / Workflow metadata without Procedures row (unlike EAC). `README_AI.md` has STANDARDS procedure link only. |
| **Conflicting or authoritative source** | infra ownership map; EAC README pattern |
| **Detailed explanation** | Metadata is fine; humans lack procedure/architecture pointers on the main README. |
| **Why it matters** | Incomplete operator discovery. |
| **Recommended authoritative owner** | INV metadata; STANDARDS procedure; infra architecture |
| **Recommended remediation** | Add Procedures row with dual links (preference #2–#3). |
| **Files that would be affected** | `breezeon-corp-fin-inv/README.md` (and README_AI per INFRA-DOC-013) |
| **Disposition** | Updated |
| **Dependencies / sequencing** | With INFRA-DOC-013 |
| **Approval state** | Approved |
| **Implementation state** | Done |

---

### INFRA-DOC-025 — Key Vault resource exists vs secrets still in App Service settings

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-025 |
| **Title** | CE includes Key Vault while secret storage remains App Service settings |
| **Severity** | Low |
| **Finding type** | Current-state versus target-state confusion |
| **Current owner/repository** | STANDARDS / infra |
| **Exact file path** | ADR-035; Master Flow / configuration docs; infra `README_AI.md` maturity; ADR-011 consequences |
| **Exact section or heading** | Various secret-handling notes |
| **Evidence** | ADR-035: one Key Vault per CE. Master Flow / ADR-011: approved secret storage remains App Service application settings; KV secret use planned/not shipped. Infra maturity: Key Vault Secret Classification = Future Discussion. |
| **Conflicting or authoritative source** | Not a true architecture contradiction if framed as resource present vs secret classification undecided |
| **Detailed explanation** | Both truths can coexist: KV is in the CE resource model; secret placement classification is future. Risk is only if docs imply KV already holds app secrets. |
| **Why it matters** | Prevent false “move secrets to KV now” implementation. |
| **Recommended authoritative owner** | CE resource model: infra. Secret classification: future infra/STANDARDS ADR. Current secret store procedure: STANDARDS. |
| **Recommended remediation** | Optional clarifying sentence where secrets are discussed (preference #1). No relocation. |
| **Files that would be affected** | Master Flow and/or configuration-standard / hosted-deployment secret notes (minimal) |
| **Disposition** | Updated |
| **Dependencies / sequencing** | None |
| **Approval state** | Approved |
| **Implementation state** | Done |

---

### Valid content requiring no change

#### INFRA-DOC-017 — ADR-035 correctly splits why vs living what

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-017 |
| **Title** | ADR-035 ownership split is correct |
| **Severity** | Low |
| **Finding type** | Valid content requiring no change |
| **Current owner/repository** | STANDARDS |
| **Exact file path** | `decisions/ADR-035-customer-environment-architecture.md` |
| **Exact section or heading** | Context; Decision; Consequences |
| **Evidence** | Primary decision: CE is primary Azure isolation boundary; derived cardinalities; living architecture cited in infra `customer-environment.md`; naming remains open. |
| **Conflicting or authoritative source** | N/A — aligns with baseline |
| **Detailed explanation** | Org ADR governance correctly remains in STANDARDS; living Azure model correctly remains in infra. |
| **Why it matters** | Prevents relocating ADRs into infra or duplicating why into living docs. |
| **Recommended authoritative owner** | STANDARDS (ADR); infra (living AA) |
| **Recommended remediation** | None — keep |
| **Files that would be affected** | None |
| **Disposition** | Kept |
| **Dependencies / sequencing** | None |
| **Approval state** | Approved |
| **Implementation state** | N/A — keep confirmed |

#### INFRA-DOC-018 — STANDARDS README_AI / architecture index already discover infra SSOT

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-018 |
| **Title** | Primary STANDARDS AI routing already points to infrastructure |
| **Severity** | Low |
| **Finding type** | Valid content requiring no change |
| **Current owner/repository** | STANDARDS |
| **Exact file path** | `README_AI.md`; `architecture/README.md`; `docs/ai/README.md`; `architecture/ecosystem.md`; `architecture/landscape.md` (repo row) |
| **Exact section or heading** | Task → doc routing / Index / Repositories |
| **Evidence** | Explicit rows for Azure infrastructure, deployment architecture, infrastructure identity, automation → infra `README_AI`; landscape/ecosystem list infra as authoritative owner. |
| **Conflicting or authoritative source** | N/A |
| **Detailed explanation** | Bootstrap discoverability succeeded for primary agent entry points. Remaining gaps are secondary procedure docs (INFRA-DOC-001–004, 013). |
| **Why it matters** | Avoid ripping out correct pointers or relocating indexes. |
| **Recommended authoritative owner** | STANDARDS entry routing (keep) |
| **Recommended remediation** | None — keep; remediate competing procedure ownership separately |
| **Files that would be affected** | None |
| **Disposition** | Kept |
| **Dependencies / sequencing** | None |
| **Approval state** | Approved |
| **Implementation state** | Done |

#### INFRA-DOC-019 — Hosted MI SQL posture and templates remain correct in STANDARDS

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-019 |
| **Title** | MI-required / no SQL password hosted guidance is aligned |
| **Severity** | Low |
| **Finding type** | Valid content requiring no change |
| **Current owner/repository** | STANDARDS |
| **Exact file path** | `architecture/security.md`; `docs/database.md`; `docs/hosted-deployment.md` (SQL MI steps); `templates/azure-sql/` |
| **Exact section or heading** | Azure SQL / Hosted database connection |
| **Evidence** | Hosted apps use MI; connection strings do not embed SQL passwords; grant templates exist. |
| **Conflicting or authoritative source** | Aligns with infra `infrastructure-identity.md` |
| **Detailed explanation** | These are application/security **procedures and templates**, not competing Azure estate architecture. They should remain in STANDARDS (with optional thin infra architecture links later). |
| **Why it matters** | Prevents unnecessary relocation of SQL grant templates into infra. |
| **Recommended authoritative owner** | STANDARDS (procedure/templates); infra (identity architecture principles) |
| **Recommended remediation** | None required for alignment; optional future thin architecture pointer only |
| **Files that would be affected** | None for keep |
| **Disposition** | Kept |
| **Dependencies / sequencing** | None |
| **Approval state** | Approved |
| **Implementation state** | Done |

#### INFRA-DOC-020 — ADR-011 / Identity tree remain business Identity and App Registration auth SSOT

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-020 |
| **Title** | App Registration per CE auth model correctly remains in STANDARDS Identity |
| **Severity** | Low |
| **Finding type** | Valid content requiring no change |
| **Current owner/repository** | STANDARDS (+ SHARED-UI for implementation) |
| **Exact file path** | `decisions/ADR-011-…`; `architecture/identity-and-authentication/` |
| **Exact section or heading** | Decision / Cloud architecture |
| **Evidence** | One shared App Registration per CE for product hosts; product deploy ≠ product App Registration; shared AUTH settings; cookies per host. |
| **Conflicting or authoritative source** | Aligns with ADR-035 cardinality for App Registration; distinct from Azure resource-model living docs |
| **Detailed explanation** | Business/Entra Identity must not move to infra. Only add Azure estate pointer (INFRA-DOC-007)—do not relocate Identity tree. |
| **Why it matters** | Preserves Identity vs infrastructure Identity terminology boundary. |
| **Recommended authoritative owner** | STANDARDS / SHARED-UI |
| **Recommended remediation** | None beyond INFRA-DOC-007 pointer |
| **Files that would be affected** | None for keep |
| **Disposition** | Kept |
| **Dependencies / sequencing** | INFRA-DOC-007 |
| **Approval state** | Approved |
| **Implementation state** | Done |

#### INFRA-DOC-021 — Product deploy metadata correctly owned by product repos

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-021 |
| **Title** | Product App Service / RG / URL / workflow metadata is correctly placed |
| **Severity** | Low |
| **Finding type** | Valid content requiring no change |
| **Current owner/repository** | EAC, SHARED-UI, INV, PE |
| **Exact file path** | Product `README.md` Deploy tables / workflow paths |
| **Exact section or heading** | Deploy (DEV) |
| **Evidence** | Physical App Service names, resource groups, URLs, workflow file paths documented in product repos. |
| **Conflicting or authoritative source** | Aligns with infra ownership map (metadata vs architecture) |
| **Detailed explanation** | Do not relocate metadata into infra. Only add architecture/procedure dual links (INFRA-DOC-013/016). |
| **Why it matters** | Prevents centralizing product-specific names in infra. |
| **Recommended authoritative owner** | Product repositories |
| **Recommended remediation** | None for metadata itself |
| **Files that would be affected** | None for keep |
| **Disposition** | Kept |
| **Dependencies / sequencing** | INFRA-DOC-013 |
| **Approval state** | Approved |
| **Implementation state** | Done |

#### INFRA-DOC-022 — Infrastructure repo Identity terminology and CE model are consistent

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-022 |
| **Title** | breezeon-system-infrastructure docs correctly scope Identity and CE |
| **Severity** | Low |
| **Finding type** | Valid content requiring no change |
| **Current owner/repository** | breezeon-system-infrastructure |
| **Exact file path** | All eight bootstrap docs |
| **Exact section or heading** | Governance; customer-environment; infrastructure-identity; README_AI |
| **Evidence** | Identity = MI/deploy/OIDC/RBAC only; CE cardinality matches ADR-035; naming open questions; no IaC. |
| **Conflicting or authoritative source** | N/A (except INFRA-DOC-009 App Reg naming open-list tweak) |
| **Detailed explanation** | Living SSOT is internally consistent. Only INFRA-DOC-009 adjusts open naming registry vs ADR-011. |
| **Why it matters** | Avoid rewriting lean infra docs or expanding hierarchy. |
| **Recommended authoritative owner** | breezeon-system-infrastructure |
| **Recommended remediation** | Keep; apply INFRA-DOC-009 only |
| **Files that would be affected** | None for keep |
| **Disposition** | Kept |
| **Dependencies / sequencing** | INFRA-DOC-009 |
| **Approval state** | Approved |
| **Implementation state** | Done |

#### INFRA-DOC-023 — Current publish-profile procedure content is valid current-state

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-023 |
| **Title** | Publish-profile hosted procedure accurately describes today’s implementation |
| **Severity** | Low |
| **Finding type** | Valid content requiring no change |
| **Current owner/repository** | STANDARDS |
| **Exact file path** | `docs/hosted-deployment.md` |
| **Exact section or heading** | Azure Hosted Platform / secrets / workflow |
| **Evidence** | Documents publish-profile + `azure/webapps-deploy` as current; OIDC labeled not current reality. |
| **Conflicting or authoritative source** | Aligns with locked “OIDC is target, not necessarily current” |
| **Detailed explanation** | Do not delete publish-profile procedure as “outdated architecture.” Fix ownership claims (INFRA-DOC-001/002) instead of removing current-state truth. |
| **Why it matters** | Prevents false claim that OIDC is already implemented. |
| **Recommended authoritative owner** | STANDARDS (current procedure) until a later approved procedure move |
| **Recommended remediation** | None for procedure content; ownership wording via INFRA-DOC-001/002 |
| **Files that would be affected** | None for keep of procedure body |
| **Disposition** | Kept |
| **Dependencies / sequencing** | INFRA-DOC-001, 002 |
| **Approval state** | Approved |
| **Implementation state** | Done |

#### INFRA-DOC-024 — Customer onboarding auth/authz business slices correctly remain in STANDARDS

| Field | Value |
| --- | --- |
| **Finding ID** | INFRA-DOC-024 |
| **Title** | Auth and authorization onboarding runbooks are correctly owned |
| **Severity** | Low |
| **Finding type** | Valid content requiring no change |
| **Current owner/repository** | STANDARDS |
| **Exact file path** | `runbooks/customer-onboarding-authentication.md`; `runbooks/customer-onboarding-authorization.md` |
| **Exact section or heading** | Scope / workflows |
| **Evidence** | Entra/auth cutover and GSA/security-group bootstrap remain business/platform onboarding; Azure MI/deploy deferred out of scope. |
| **Conflicting or authoritative source** | Aligns with infra “does not own” business Identity / authorization / tenant onboarding business processes |
| **Detailed explanation** | Do not relocate these runbooks to infra. Only add architecture pointers where Azure MI/deploy is mentioned (INFRA-DOC-011). |
| **Why it matters** | Preserves business onboarding ownership. |
| **Recommended authoritative owner** | STANDARDS runbooks |
| **Recommended remediation** | None beyond INFRA-DOC-011 |
| **Files that would be affected** | None for keep |
| **Disposition** | Kept |
| **Dependencies / sequencing** | INFRA-DOC-011 |
| **Approval state** | Approved |
| **Implementation state** | Done |

---

## 6. Documents reviewed with no remediation required

Significant examples (non-exhaustive; not every untouched file is listed):

| Document | Why no remediation |
| --- | --- |
| STANDARDS `architecture/authorization/` | Authorization / security groups — not Azure infra architecture |
| SHARED-UI `docs/identity-model.md` and Identity SQL docs | Business Identity schema — correctly owned |
| EAC `docs/db-model.md` | Application/schema AA — not Azure estate |
| Org profile `Breeze-On-github/profile/README.md` | Mission/portfolio only |
| Local Docker SQL / `MSSQL_SA_PASSWORD` docs | Local-only; not Azure runtime |
| Process Engine Process Runtime / Global schema docs | Platform process ownership — not Azure estate |
| Infra eight bootstrap docs (except INFRA-DOC-009 tweak) | Living SSOT consistent |
| ADR-035, primary STANDARDS AI routing | Valid keep findings above |

---

## 7. Recommended remediation sequence

Apply only after explicit approval. Smallest durable fixes first; no wholesale moves.

1. **INFRA-DOC-001 + 002** — Fix `hosted-deployment.md` ownership / OIDC land-here-first wording; keep publish-profile procedure body.
2. **INFRA-DOC-003 + 004** — Dual-route `documentation.md` and `application-model.md`.
3. **INFRA-DOC-015** — Add PE infra routing (do not assert ENGINE App Registration shape).
4. **INFRA-DOC-014** — Architecture decision validation track (not routine remediation); then PE wording.
5. **INFRA-DOC-013 + 016** — Dual-link product Deploy rows (EAC, SHARED-UI, INV).
6. **INFRA-DOC-005 + 006 + 007** — Align CE one-liners + thin ADR-035/infra pointers.
7. **INFRA-DOC-008 + 009** — Scope STANDARDS Azure naming examples; clarify infra open list vs ADR-011.
8. **INFRA-DOC-010 + 011 + 025** — Onboarding/secret clarifying pointers.
9. **INFRA-DOC-012** — Landscape ASP label wording.

**Explicitly not recommended in remediation phase unless newly approved:** relocating entire `hosted-deployment.md`, Identity tree, Master Flow, SQL templates, or product READMEs into `breezeon-system-infrastructure`.

---

## 8. Proposed ownership disposition matrix

| Document / surface | Disposition |
| --- | --- |
| `docs/hosted-deployment.md` | Remain but reference infrastructure SSOT (ownership wording update; procedure stays) |
| `docs/documentation.md` | Remain but reference infrastructure SSOT |
| `docs/application-model.md` | Remain but reference infrastructure SSOT |
| `docs/environments.md` | Remain but reference infrastructure SSOT |
| `docs/glossary.md` (CE) | Remain but reference infrastructure SSOT (definition align) |
| `architecture/identity-and-authentication/cloud-architecture.md` | Remain but reference infrastructure SSOT |
| `docs/naming.md` (Azure examples subsection) | Remain authoritative for org/repo/label tokens; Azure generative patterns → remain but reference infra / treat as inventory |
| ADR-011 | Remain authoritative where it is |
| ADR-035 | Remain authoritative where it is |
| `architecture/security.md` + `templates/azure-sql/` | Remain authoritative where it is (procedure/templates) |
| `architecture/landscape.md` | Remain authoritative (inventory); minor wording update |
| Master Flow / auth onboarding runbooks | Remain authoritative where it is; thin infra references |
| STANDARDS `README_AI.md` / architecture indexes | Remain authoritative where it is |
| EAC / SHARED-UI / INV Deploy metadata | Remain authoritative where it is |
| EAC / SHARED-UI / INV Deploy routing rows | Remain but reference infrastructure SSOT |
| PE `managed-identity-recommendation.md` | Remain but update statements + reference infra (not relocate) |
| PE Hosting / README_AI / deploy plan | Remain but reference infrastructure SSOT |
| infra `architecture/naming.md` open App Reg row | Updated (ADR-011 decided) |
| Entire `hosted-deployment.md` → infra | **Not recommended** (Requires owner decision only if later phase chooses procedure relocation) |

---

## 9. Explicit decisions requiring approval

1. Approve treating STANDARDS `hosted-deployment.md` as **current-reality procedure** home for now (with corrected ownership wording), deferring any procedure relocation.
2. Approve dual-routing pattern for product Deploy rows: STANDARDS procedure + infra architecture.
3. Approve PE remediation that **shared CE App Registration** supplies ENGINE API audience/URI unless a superseding ADR is separately proposed.
4. Approve scoping STANDARDS `naming.md` Azure examples to inventory/label tokens without inventing new Azure naming conventions.
5. Approve infra open-naming adjustment: App Registration logical name decided by ADR-011; other Azure resource names remain open.
6. Approve that no whole-document relocation into `breezeon-system-infrastructure` is in scope for the next remediation phase unless newly listed and approved.

---

## 10. Deferred implementation section

The following are **out of scope** for Phase 2 and for any remediation that only implements approved findings above:

- Applying findings (documentation edits)
- Relocating `hosted-deployment.md` or SQL templates into infra
- Implementing GitHub OIDC/WIF
- Defining Azure naming conventions
- Key Vault secret classification / moving secrets into KV
- Bicep / Terraform / ARM / workflows
- Contradiction cleanup beyond approved finding remediations
- Updating code or cloud resources

---

## 11. Final stop gate

**STOP.**

- Findings file complete and pending approval.
- **Do not** implement findings.
- **Do not** modify authoritative documentation beyond this findings artifact and the bootstrap plan pointer.
- **Do not** move, delete, or rewrite living AA docs as part of this phase.
- **Do not** create infrastructure resources, Bicep, or workflows.

Next phase: a **separate remediation implementation plan** based only on **explicitly approved** findings.
