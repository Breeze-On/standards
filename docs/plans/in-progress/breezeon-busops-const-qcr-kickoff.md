<!-- Classification: P; Scope: application; Domain: Engineering; Capability: ApplicationKickoff -->
# QCR Development Kickoff

Status: in-progress
Repository: breezeon-busops-const-qcr
UniqueCode: BREEZEON-BUSOPS-CONST-QCR

## Step 1 application definition (locked)

| Input | Value |
| --- | --- |
| `repositoryName` | `breezeon-busops-const-qcr` |
| `uniqueCode` | `BREEZEON-BUSOPS-CONST-QCR` |
| `code` | `QCR` |
| `applicationDisplayName` | Quality Construction Report |
| `hostedAppRegistrationName` | `BreezeOn-DEV` |
| `localAppRegistrationName` | `BreezeOn-LOCAL` |
| `pages` | Home, New Request, Status Report, My Tasks |
| `customerName` | SF 49ers |
| `primaryColor` / `secondaryColor` / `tertiaryColor` | `#AA0000` / `#FFFFFF` / `#B3995D` |
| `applicationLogo` / `customerLogo` | `app-logo.svg` / `customer-logo.svg` |

Source: Onboarding Pack + choices (1B UniqueCode; Secondary white). Brand SVGs: `C:\Users\david\OneDrive\Documents\QCR\application-logo.svg` and `customer-logo.svg` (rename to locked filenames on copy).

Authority: [application-definition.schema.json](docs/ai/application-definition.schema.json) · [application-development-process.md](docs/ai/application-development-process.md).

## Inputs received (gate cleared)

PanelInitiation requirements (this prompt) and seed artefacts under `C:\Users\david\OneDrive\Documents\QCR\`:

| Artefact | Kind / role |
| --- | --- |
| `EAC Applications.json` | `breezeon.eac.applications` — QCR registry row, `BusinessEntitiesEnabled: ["BREEZEON"]` |
| `Application Configuration.json` | `breezeon.eac.application-configuration` schemaVersion 3 — DE defs (`projects`, `disciplines`, `topics`, `ratings`), PF (`00`/`va`/`end01`, role0→INITIATE), variables (`sequence-template`=`QCR`, `sequence-display`=`QCR-`), security groups INITIATE/REPORT/ADMIN, language en-CA |
| `Data Entities.xlsx` | Values sheets Projects / Disciplines / Topics / Ratings (authoritative row data) |
| `EAC Business Entities.json` | ROOT `BREEZEON` only — **not QCR-owned** (see Seed Ownership) |
| `EAC Business Entity types.json` | ROOT type only — **not QCR-owned** (see Seed Ownership) |

## Process sequence

```mermaid
flowchart LR
  s1[Step1 Definition]
  s2[Step2 Plan in STANDARDS]
  s3[Step3 Create repo and move workspace]
  s4[Step4 Build Locally]
  s5[Step5 Platform bootstrap gate]
  s1 --> s2 --> s3 --> s4 --> s5
```

### Step 2 — Plan file (STANDARDS first)

On execute: write roadmap to [`docs/plans/in-progress/breezeon-busops-const-qcr-kickoff.md`](docs/plans/in-progress/breezeon-busops-const-qcr-kickoff.md) including UX Standards Compliance + UI Business Definition Review below. Validate against [`application-bootstrap-checklist.md`](docs/application-bootstrap-checklist.md).

### Step 3 — Repository transition

1. Create GitHub repo `Breeze-On/breezeon-busops-const-qcr` and local clone at `C:\Users\david\Projects\breezeon-busops-const-qcr`.
2. Move agent workspace to that repo; continue plan under its `docs/plans/in-progress/`.
3. Do not implement inside STANDARDS after this checkpoint.

### Step 4 — Scaffold and implement (INV pattern)

Mirror `breezeon-corp-fin-inv`:

- Solution / host: `BreezeOn.BusOpsConstQcr.sln` · `src/BreezeOn.BusOpsConstQcr/`
- ProjectReferences: Shared UI + Process Engine
- Product Host Contract ([page-development.md](docs/ui/page-development.md))
- Branding: copy QCR SVGs → `wwwroot/brand/app-logo.svg` + `customer-logo.svg`; generate `nav-logo.svg` + `favicon.svg`; `CustomerDisplayName` = `SF 49ers`
- Theme: `BoThemePaletteGenerator.FromBrandColors` `#AA0000` / `#FFFFFF` / `#B3995D`
- Scripts: `dev-reset.ps1` (EAC subprocess → app SQL/seed → launch) + `dev-run.ps1`
- Thin ENT + Dependabot + Deploy DEV workflow metadata; STANDARDS AA `architecture/applications/qcr.md` when registered

### Step 5 — Local validation / Platform bootstrap

Pass checklist + Step 5 gate. Agents stop at Entra interactive boundary.

**Out of default scope:** hosted Deploy DEV / Master Flow cutover (Step 6).

---

## Seed ownership

Authority: [data-portability.md](docs/data-portability.md) § Per-application `seed/eac` (per-repo seed ownership AA) · [database.md](docs/database.md) § `seed/eac/`.

**Hard AA:** each repo owns and executes its own seed. No sibling discovery, no merge, no `*.merged.json`. QCR `dev-reset` applies `seed/eac` via EAC `seed-product-owned.ps1` after platform ready.

| Owned by QCR repo (`seed/eac/`) — QCR applies | Owned by EAC (do not duplicate in QCR) |
| --- | --- |
| `Applications.json` ← supplied `EAC Applications.json` | Platform Identity/Security/System schema + residual platform seed (`sql/seed`; empty Applications) |
| `BREEZEON-BUSOPS-CONST-QCR.application-configuration.json` ← supplied Application Configuration | Platform ROOT Business Entity / Business Entity Type baseline |
| Data Entity Values for `projects`, `disciplines`, `topics`, `ratings` ← supplied `Data Entities.xlsx` (catalog + Values JSON) | Reusable Local*Seed tools (invoked against QCR's explicit seed directory) |
| App catalog index files (`ApplicationConfigurationSeeds.json`, `DataEntityValuesSeeds.json`, `SecurityGroupMembersSeeds.json`, …) | GSA bootstrap SSOT (`templates/onboarding/…`) |
| `BREEZEON-BUSOPS-CONST-QCR.BREEZEON.security-group-members.json` — AttributeCode `ADMIN` includes `david.brisson@davidbrisson1997outlook.onmicrosoft.com` (mandatory platform default) | |
| Future QCR-only Translations if added | |

**Challenge (standards):** Supplied `EAC Business Entities.json` / `EAC Business Entity types.json` contain only platform ROOT `BREEZEON` / `ROOT`. Per data-portability, consumer BE/BET JSON is only for hierarchy rows EAC baseline does not provide. **Do not place these two files in QCR `seed/eac/`.** Application enablement `BusinessEntitiesEnabled: ["BREEZEON"]` relies on EAC baseline ROOT.

**Required DE values (QCR):** projects (18 sample rows with PM/PD UPNs, dates, budget), disciplines (`DIS_0001`–`DIS_0013`), topics (`TPC_0001`–`TPC_0007` + `additional-details`), ratings (`RAT_0001`–`RAT_0005` + `score`). Structure from Application Configuration is authoritative.

**PF implication:** step `00` has option `va` only (no `va1`) → footer **Submit only**; hide Save per [initiation-experience.md](docs/ui/patterns/initiation-experience.md).

---

## Standards challenges (only)

1. **Tabless PanelInitiation (approved exception).** Default initiation uses header tabs (General Information + Additional Information for Comments). QCR **intentionally** renders a **single continuous PanelInitiation with no tabs**. Document in UX Standards Compliance + UI BD. Process Request remains the first section; platform Comments remain mandatory at the **very bottom** of the continuous panel (`BoTextArea` MaxLength 4000 → Process History, not Process extension).
2. **Process-View still uses standard header tabs** (General Information + Process History) per [process-view.md](docs/ui/patterns/process-view.md). Tabless exception applies to **initiation only**. Process-View GI mirrors initiation business sections (read-only parity); Process Request lives on History tab; Comments via History — no separate Process-View field definitions.
3. **Budget decimals:** App Config column `budget` is DECIMAL `decimals: 2`; UI Budget field is CAD / **no decimals**. Keep seed column as supplied; initiation/Process-View Number Field uses `IsCurrency=CAD`, integer display (0 decimals) as specified.
4. **BE/BET files:** excluded from QCR ownership (above).

No other contradictions challenged — remaining requirements are intentional.

---

## UX Standards Compliance (PanelInitiation)

- Shared UI: `BoAppShell` / header / footer `BoPageFooterActions`, `BoSection`, `BoRow` / `BoRowItem`, Data Entity dropdowns, `BoPeoplePicker`, `BoDateField`, `BoNumberField`, `BoTextField` / `BoTextArea`, grid for Review Topics, mandatory-failure field chrome (no custom weight visuals).
- **Exception:** no `BoTabs` / `BoTabPanels` on New Request; continuous scroll of sections.
- Process Request first ([process-request-section.md](docs/ui/patterns/process-request-section.md)); footer Submit only (`va`); Page Freeze on hydrate/submit.
- People display: editable/Disabled `DisplayName (Email)`; Process-View fields + header Context Cards use `BoPeopleDisplay` DisplayName only (no email) via `BoFieldReadOnly` — not People Picker chrome; Disabled for auto-populated people/dates/budget on initiation.
- Percent weights: `BoNumberField` `IsPercent` + integer; persist fractional (UI 20 → `0.20`); sum UI totals must equal **100**.
- Gallery illustrative only; STANDARDS win.

---

## UI Business Definition Review

**Path:** `docs/business-definitions/QCR.panel-PanelInitiation.ui-business-definition.json`

**Panel:** `PanelInitiation` — **no TAB nodes** (tabless exception). Semantic Codes only (not label-derived).

| Code | Label | Notes |
| --- | --- | --- |
| `SEC-001` | Process Request | First; Request Number / Initiator / Requested Date |
| `SEC-002` | Project Details | Rows 1–4 below |
| `SEC-003` | Review Topics | Grid + footer weight total = 100%; ≥1 row |
| `SEC-TPC-0001` … `SEC-TPC-0007` | Topic assessment sections | Conditional on Review Topics selection by **Topic Code**; labels = topic Descriptions |
| `SEC-COMMENTS` | Comments | Last; platform Comments `BoTextArea` 4000 |

### SEC-002 Project Details

| Row | Fields |
| --- | --- |
| `ROW-001` | Project (`FIELD-PROJECT`, DE `projects`, single-select, mandatory, display Code + Description) · Project Manager (`FIELD-PM`, PeoplePicker, Disabled, from `project-manager`) · Project Director (`FIELD-PD`, PeoplePicker, Disabled, from `project-director`) |
| `ROW-002` | Start Date (`FIELD-START`, Date, Disabled, `start-date`) · End Date (`FIELD-END`, Date, Disabled, `end-date`) · Budget (`FIELD-BUDGET`, Number CAD 0 decimals, Disabled, `budget`) |
| `ROW-003` | Discipline (`FIELD-DISCIPLINE`, DE `disciplines`, single-select, mandatory, Description only) · Quality Review Start Date (mandatory Date) · Quality Review End Date (mandatory Date) |
| `ROW-004` | Auditor (PeoplePicker single) · Auditee (PeoplePicker single) · Interview Date (mandatory Date) |

### SEC-003 Review Topics (grid)

| Column | Rules |
| --- | --- |
| Topic | DE `topics`, single-select, mandatory, Description only |
| Additional Details | `BoTextField`, Disabled, from topic metadata `additional-details` |
| Weight | Number percent, 0 decimals, validation 0–100 |

Additional: ≥1 row; footer weight total; sum of topic weights **exactly 100%**; failure uses standard mandatory chrome on those Weight cells.

### Topic assessment sections (`SEC-TPC-*`)

Visibility: `displayRules` keyed by **Topic Code** (`TPC_0001`…`TPC_0007`) present in Review Topics — never by label. Process-View uses the **same** topic/question metadata (no duplicate config).

Each section: five question rows (labels from Topic Definitions below). Per row:

| Field | Spec |
| --- | --- |
| Rating | Custom question label; DE `ratings`; mandatory; single-select; Description only; `BoRowItem` Weight = 2 |
| Weight | Label Weight; Number percent; 0 decimals; mandatory; default UI 20; 0–100; `BoRowItem` Weight = 2 |
| Comments | Label Comments; `BoTextField`; optional; `BoRowItem` Weight = 3 |

### Weight validation (every topic section)

- Sum of question Weights in that section = **exactly 100%**.
- Participates in mandatory completion; section incomplete if total ≠ 100%.
- On failure: highlight **all** Weight fields in that section with standard mandatory-failure styling — no custom visuals.

### Topic Definitions (question labels)

- **TPC_0001 Financial Compliance** — expenditures documented/approved; budget monitoring; cost overruns addressed; vendor payments align with contract/work; financial records auditable
- **TPC_0002 Contract Management** — deliverables clear; obligations met; performance monitored; amendments approved; contract risks managed
- **TPC_0003 Schedule Performance** — milestones achieved; delays communicated; recovery plans; accurate progress reporting; effective schedule management
- **TPC_0004 Safety & Regulatory Compliance** — safety procedures; training; permits current; incidents investigated; overall compliance satisfactory
- **TPC_0005 Procurement & Vendor Management** — policy followed; fair vendor selection; suppliers deliver; value for money; vendor performance monitored
- **TPC_0006 Quality Assurance & Workmanship** — quality requirements met; inspections done; deficiencies corrected; materials meet specs; workmanship meets expectations
- **TPC_0007 Change Management** — scope changes documented; approvals before implement; cost impacts evaluated; schedule impacts assessed; change process followed

Excluded from UI BD: workflow routing, persistence/DB mappings, stamps, notifications (live in SQL / PF / app services).

---

## Persistence model

Schema `[BREEZEON-BUSOPS-CONST-QCR]`:

1. **`Process`** extension — ProcessId, ProcessGUID, Sequence*, InitiatorUserGUID, RequestedDate, audit + Project Details scalars (ProjectCode, DisciplineCode, QR start/end, Auditor/Auditee UserGUIDs, InterviewDate, and snapshots of auto-populated PM/PD/Start/End/Budget so Process-View does not re-query mutable DE rows).
2. **`ProcessReviewTopic`** — child rows: ProcessGUID, TopicCode, AdditionalDetails snapshot, Weight (fractional), SortOrder, audit. Enforce ≥1 row and sum(Weight)=1.0 on Submit.
3. **`ProcessTopicAssessment`** — child rows: ProcessGUID, TopicCode, QuestionCode (stable `Q01`–`Q05` per topic), RatingCode, Weight (fractional), Comments (nullable), audit. One set per selected topic; section weight sum=1.0 on Submit.
4. Platform Comments → Process History only (not extension Comments column).

Create order per process-persistence / ADR-024/027: PE `CreateProcessAsync` → extension + children → history (`00`/`va`) → sequence → redirect Process View.

`docs/db-model.md` in same change set.

---

## Process-View mapping

- Derive layout from the same PanelInitiation BD + topic metadata (no PV-specific field catalog).
- Header tabs: General Information (mirrored business sections, Process Request excluded) + Process History (Process Request + `BoProcessHistory`).
- Read-only formatting parity; persisted auto-populated and assessment/grid/totals/comments all visible via standard generation.
- Footer off on Process View.

---

## UI structure (New Request continuous order)

1. SEC-001 Process Request  
2. SEC-002 Project Details  
3. SEC-003 Review Topics (+ weight footer total)  
4. SEC-TPC-* for each selected Topic Code (order by topic SortOrder / grid order)  
5. SEC-COMMENTS platform Comments  

Shell footer: Submit (`va`) only.

---

## Key reference paths

- Process SSOT: [docs/ai/application-development-process.md](docs/ai/application-development-process.md)
- Checklist: [docs/application-bootstrap-checklist.md](docs/application-bootstrap-checklist.md)
- Seed ownership: [docs/data-portability.md](docs/data-portability.md)
- Consumer template: `C:\Users\david\Projects\breezeon-corp-fin-inv`
- Platform host: `C:\Users\david\Projects\breezeon-system-admin-eac`
- Onboarding + seeds + logos: `C:\Users\david\OneDrive\Documents\QCR\`

