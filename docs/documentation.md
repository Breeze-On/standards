<!-- Classification: AA; Scope: platform; Domain: Engineering; Capability: DocStandards -->
# Documentation standards

Owner: Documentation

Applies to every Breeze On repository, including STANDARDS itself.

## Philosophy (highest priority)

Documentation must represent **CURRENT REALITY ONLY**.

### Rules

1. Document **implemented** functionality only.
2. Document **existing** architecture only.
3. Document **actual** standards currently in use.
4. Do **not** document planned features **as if they are shipped**.
5. Do **not** document future architecture **as current**.
6. Do **not** document roadmap items or intended behavior as if they exist.
7. **Exception (structure only):** a clearly labeled **Planned / not shipped** section may reserve headings for an upcoming capability (example: a future control mode under [`docs/ui/controls/`](ui/controls/) while Nested View itself is **shipped**). It must not imply API availability or product usage.
8. Whenever code, architecture, standards, ADRs, or behavior change, update documentation in the **same change set**.
9. `README.md`, `README_AI.md`, and Architecture Decision Records (ADRs) are living documents and must remain synchronized with the current implementation state.
10. Do **not** put new technical contracts in `README.md` / `README_AI.md` / `AGENTS.md` — those files are entry points only (see [README contracts](#readmemd-humans)).

## Glossary

Shared vocabulary for humans and agents: [`glossary.md`](glossary.md). Prefer linking to glossary entries instead of inventing alternate definitions in product docs.

## Classification model (mandatory)

Every applicable markdown document in the BreezeOn documentation ecosystem (STANDARDS, breezeon-system-shared-ui, breezeon-system-admin-eac, breezeon-system-process-engine, breezeon-system-infrastructure, breezeon-system-runtime, product apps including INV and QCR, `.github` profile) must carry a **lightweight classification banner** near the top of the file (immediately after any YAML frontmatter if present; otherwise as the first line). Full repository inventory: [`architecture/landscape.md`](../architecture/landscape.md).

### Banner format (standardized)

```text
<!-- Classification: <CLASS>; Scope: <SCOPE>; Domain: <DOMAIN>; Capability: <CAPABILITY> -->
```

| Token | Values |
| --- | --- |
| `<CLASS>` | `AA` · `AN` · `H` · `OPS` · `DEC` · `ENT` · `TPL` |
| `<SCOPE>` | `platform` · `shared-ui` · `application:<app>` (e.g. `application:eac`) · `org` |
| `<DOMAIN>` | Closed enum — see [AI documentation catalog](#ai-documentation-catalog) |
| `<CAPABILITY>` | Seed list under that Domain — see [AI documentation catalog](#ai-documentation-catalog) |

### Classification meanings

| Class | Meaning |
| --- | --- |
| **AA** | Active authoritative — current-state source of truth for its scope |
| **AN** | Active non-authoritative — indexes, stubs, placeholders, AI orientation summaries, labeled vision |
| **H** | Historical / frozen — implemented plans after knowledge promotion; superseded ADR bodies retained |
| **OPS** | Operational procedure (runbooks) |
| **DEC** | Decision rationale (ADRs) |
| **ENT** | Entry point (`README.md`, `README_AI.md`, `AGENTS.md`, org profile) |
| **TPL** | Template / copy-starter |

Do **not** omit banners for “small” or “obvious” files. Consistency is required for maintainability, scalability, discoverability, and governance. Keep the banner to one line — never remove or weaken the classification approach.

Implemented plans that have completed knowledge promotion use `Classification: H` and a visible **Historical — not authoritative** note in the body.

## Document-category contracts

| Category | Responsibility |
| --- | --- |
| **Standards** (`docs/` engineering/process/UI; excluding AI orientation summaries, plans, and deviation *entries* as defined below) | Normative how-we-work / how-we-build rules for all BreezeOn apps. Current state only. |
| **Architecture** (`architecture/`) | Describes systems that exist. Not procedures. Not plans. |
| **Application references** (`architecture/applications/`) | Current-reality notes for mature platform **consumers**. Never auto-promote to platform standards. **Not** Status Report (or other pattern) reference implementations — QCR and INV are optional illustrations. EAC lives here as a completed-scope admin consumer — not the definition of product Status Report. |
| **Reference documentation** | Scope-bound contracts shared by humans and agents (e.g. SHARED-UI public `Bo*` API; EAC `docs/db-model.md`; seed READMEs). |
| **Decisions** (`decisions/`) | Why a choice was made; not the living how-to. |
| **Runbooks** (`runbooks/`) | Ordered operational procedures. May reference standards; must not redefine them. |
| **Troubleshooting** (`docs/troubleshooting/`) | Symptom-driven diagnostic knowledge (symptoms, root causes, recovery pointers, prevention links). OPS; must not redefine AA contracts. |
| **Plans** (`docs/plans/in-progress/`) | Temporary design/implementation artifacts. Never AA for shipped behavior. |
| **History** (`docs/plans/implemented/` + superseded ADRs) | Frozen record. Readable; not SSOT. |
| **Deviations** (`docs/deviations/`) | **Only** place an approved exception to a standard may be authoritative. First-class permanent governance (expected to grow). |
| **Entry points** | Navigation, precedence, required-reading routing, repo identity — never long technical contracts. |
| **Templates** | Copy-starters; not runtime SSOT. |
| **AI onboarding summaries** (`docs/ai` Quickstart / Summary / Adoption) | Orientation; must link to AA docs rather than restate contracts. |

## Source-of-truth and precedence

Highest wins on conflict:

1. Implemented code / `sql/` in the owning repository
2. STANDARDS **AA** (platform standards, platform architecture, UI behavioral standards, org process)
3. Approved **deviation** entry in [`docs/deviations/`](deviations/README.md) (must cite the standard it excepts)
4. Shared-library **AA** (SHARED-UI public component API; identity/security schema ownership docs for SQL owned by SHARED-UI)
5. Application **AA** (e.g. EAC `docs/db-model.md`, seed README; STANDARDS `architecture/applications/eac*` as application reference only)
6. Runbooks / troubleshooting KB (procedure sequencing and diagnosis only; must not redefine AA)
7. ADRs (rationale / constraints when standards are silent)
8. Entry files (`README` / `README_AI` / `AGENTS`) — routing only
9. AI orientation summaries — non-authoritative
10. Active plans — non-authoritative for current state
11. Implemented plans / history — non-authoritative

**Conflict rule:** if two AA docs at the same layer disagree, fix the docs in the same change set; do not paper over in `README_AI`.

**Shell / UI split:**

- STANDARDS [`docs/ui/`](ui/overview.md) = UX / behavior / page-construction SSOT
- SHARED-UI `docs/public-component-api.md` = public `Bo*` parameters / host-integration API SSOT
- Product READMEs must not claim authority for either

**Design / composition authority (Gallery vs STANDARDS):** when deciding *how* to compose pages or which layout is correct, authority is STANDARDS → ADRs → architecture → product AA → SHARED-UI implementation → **Gallery last**. Gallery and sample pages are **illustrative only**; they must conform to STANDARDS and **never** override them. If Gallery and STANDARDS disagree, STANDARDS win and Gallery must be fixed — [example-governance.md](ui/example-governance.md).

**Future BreezeOn applications:** consume STANDARDS by link; hold only app AA (schema, seed, app-specific runbooks); never copy platform standards into the app repo. Design from STANDARDS first; implement with SHARED-UI components/services; use Gallery as a verified copy aid only after SSOT confirmation.

## Approved deviations (first-class)

Deviations are first-class citizens of documentation governance. Even when the initial inventory is small, [`docs/deviations/`](deviations/README.md) is a **permanent** home from day one and is expected to grow as the platform matures.

- Index + rules: [`deviations/README.md`](deviations/README.md)
- Entry template: [`deviations/TEMPLATE.md`](deviations/TEMPLATE.md)
- Sparse index at launch is acceptable; absence of the folder is not
- Exceptions must not live only inside plans or `README_AI`
- Application-specific behavior that never claimed to be a platform standard belongs under `architecture/applications/`, not as a deviation

## Document ownership metadata

Major STANDARDS documents may include a single lightweight line near the top (below the classification banner):

```text
Owner: <area>
```

Allowed values (documentation ownership areas only):

| Value | Typical documents |
| --- | --- |
| `Architecture` | `architecture/*`, ADR process / decision index |
| `Engineering` | Stack, database, environments, application model, security governance |
| `UI` | `docs/ui/*` |
| `Documentation` | Documentation standards, glossary, naming, placeholders for undeclared areas |
| `Operations` | `runbooks/`, `docs/troubleshooting/` |
| `Product` | Product-facing application descriptions when ownership is product-scoped |

**What this is:** a discoverability hint for maintainers about which organizational **area** a document belongs to.

**What this is not:** an approval workflow, a permission model, a review board, named individuals or teams, or a gate before merging.

Do not invent additional owner labels or assign personal names. Omit the Owner line on trivial stubs/redirects when it adds no value; **do not** omit the classification banner.

## AI documentation catalog

**Purpose:** machine-readable inventory for AI routing (Domain → Entry Point → Capability → docs). Not a human handbook.

| Artifact | Role |
| --- | --- |
| Banner `Domain` + `Capability` | Metadata SSOT on each catalog-eligible `.md` |
| [`ai/ai-catalog.json`](ai/ai-catalog.json) | **Generated** org inventory — do **not** hand-edit |
| [`ai/ai-catalog.schema.json`](ai/ai-catalog.schema.json) | JSON Schema |
| [`scripts/docs/Generate-AiCatalog.ps1`](../scripts/docs/Generate-AiCatalog.ps1) | Generator (+ optional banner migrate) |
| [`scripts/docs/Test-AiCatalog.ps1`](../scripts/docs/Test-AiCatalog.ps1) | Validator (CI-friendly) |

**Domains (closed — 6 only):** `Security` · `Platform` · `UI` · `Engineering` · `Operations` · `Org`

### Catalog CI (`docs-catalog`)

STANDARDS workflow [`.github/workflows/docs-catalog.yml`](../.github/workflows/docs-catalog.yml) checks out the four catalog sources (`standards`, `breezeon-system-admin-eac`, `breezeon-system-shared-ui`, `.github`) and runs [`Test-AiCatalog.ps1`](../scripts/docs/Test-AiCatalog.ps1). The validator fails if any required catalog source root is missing. [`Generate-AiCatalog.ps1`](../scripts/docs/Generate-AiCatalog.ps1) walks each source in ordinal directory and file name order so Windows PowerShell 5.1 and PowerShell 7 emit the same document sequence.

Default `GITHUB_TOKEN` is scoped to the workflow repository and cannot read other private Breeze-On repositories (GitHub returns **Not Found**). Private sibling checkouts therefore use a short-lived installation token from the organization-owned GitHub App `breezeon-ci-read` (**Contents: Read**). The job mints that token with `actions/create-github-app-token`, scoped to the private catalog siblings being checked out. STANDARDS itself continues to check out with `GITHUB_TOKEN`. Public `.github` does not need the App token.

App credentials live on the STANDARDS repository as Actions variable `BREEZEON_CI_APP_CLIENT_ID` and secret `BREEZEON_CI_APP_PRIVATE_KEY`. The same App and credential names are reused by `breezeon-system-infrastructure` provisioning, which checks out private application repositories with that token and `actions/checkout` authentication. Do not use a Personal Access Token. Setup, installation, and rotation: [`runbooks/github-actions-cross-repo-read-app.md`](../runbooks/github-actions-cross-repo-read-app.md).

Adding/renaming/removing a Domain requires an explicit delta to this section + schema/generator and is rare.

### Capability seed lists (machine-readable)

Prefer an existing Capability. Add a new Capability only when no current token fits and the concept needs durable multi-doc routing. Same change set as first banner use: add the PascalCase token below (one line — no RFC/board). CI rejects banners whose Capability is not listed under its Domain. Do not create a Capability for a single stub.

```text
<!-- AI-CATALOG-TAXONOMY-BEGIN -->
Domains: Security, Platform, UI, Engineering, Operations, Org
Security: Authentication, Authorization, DependencyGovernance, SqlAccessSecrets
Platform: Hosting, Environments, Applications, AppConfiguration, Database, DataPortability, DataEntities, ProcessFramework, ProcessRuntime, ProcessHistory, ProcessEngine, ProcessMetadata, ProcessSequence, Variables, SessionCache, SharedRuntime
UI: ShellNavigation, ShellBranding, Foundations, Layout, Controls, Patterns, PageDevelopment, PublicComponentApi, Gallery, ProcessHistory, ProcessPersistence, ProcessView, NavigationMotion
Engineering: ApplicationModel, Naming, Stack, DocStandards, Deviations, ReviewGovernance, AdrProcess, Glossary, AgentGovernance, PlanningDevelopmentAgents, AiOnboarding, BusinessDefinitions
Operations: CustomerOnboarding, ConfigPromote, Troubleshooting, CatalogCi
Org: OrgProfile
<!-- AI-CATALOG-TAXONOMY-END -->
```

### Entry points

`isEntryPoint` / `entryPointPriority` are **generator-derived** from a path allow-list (e.g. Security: `architecture/identity-and-authentication/README.md` + authz README; Platform: `architecture/landscape.md`; UI: `docs/ui/overview.md`; Engineering: this file + `docs/ai/README.md`; Operations: `runbooks/README.md` (primary) + `docs/troubleshooting/README.md` (secondary); Org: `.github` profile README). Do **not** put EntryPoint tokens on banners. Every Domain must have ≥1 entry point after generation.

### Same-change-set catalog duty

When adding, moving, renaming, or deleting catalog-eligible markdown: update the banner (Domain/Capability) as needed, then run `Generate-AiCatalog.ps1` and commit the regenerated [`ai/ai-catalog.json`](ai/ai-catalog.json). The catalog is a projection of banners + path rules — never a hand-curated parallel inventory.

## Review governance (mandatory finding format)

When a finding-bearing review is run (ad-hoc architecture, domain, or similar — **not** a recurring documentation program), reports **must** follow [`review-governance.md`](review-governance.md): Problem, Evidence, Recommended Action, Scope, Owner Decision Required?, Reviewer Recommendation, Expected Outcome, plus Executive Summary. Optimize for owner decision-making — not evidence-only audit notes. Do not create standing review roadmaps or retain closed review corpora after knowledge promotion.

## Periodic review (advisory)

Documentation should be **reviewed periodically** so it continues to reflect **current reality**.

When reviewing (or when drift is noticed during normal work):

- Confirm content still matches implemented systems and standards in use
- **Remove** obsolete content when discovered
- **Correct** broken references when discovered
- Update related indexes in the same change set when structure or links change
- Confirm classification banners remain present and accurate

This guidance is **advisory and pragmatic**. It does **not** create mandatory review cycles, compliance checklists, scheduled governance meetings, or formal sign-off processes. Same-change-set updates when reality changes remain the primary duty ([Definition of Done](#definition-of-done)).

## STANDARDS repo layout

| Tree | Holds |
| --- | --- |
| `docs/` | Standards and governance (how we work); glossary: [`glossary.md`](glossary.md) |
| `docs/ai/` | AI onboarding + AI process SSOT (mandatory quickstart first); index: [`ai/README.md`](ai/README.md) — includes agent governance and Planning/Development Agent rules |
| `docs/deviations/` | Approved exceptions to standards (first-class); index: [`deviations/README.md`](deviations/README.md) |
| `docs/local-development-scripts.md` | Org Local Development Script Standard (`dev-reset.ps1` + `dev-run.ps1`) + Dual-Host Runtime + localhost port registry |
| `docs/data-portability.md` | File-format standard for JSON import/export (Applications JSON today) |
| `docs/hosted-deployment.md` | Current hosted deploy **procedure** (App Service B1 + Always On DEV baseline, publish profile, GitHub Environments). Azure deploy/provision/infra-identity **architecture**: [`breezeon-system-infrastructure`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/README_AI.md) |
| `docs/ui/` | Hierarchical UI standards (entry: [`ui/overview.md`](ui/overview.md); page checklist: [`ui/page-development.md`](ui/page-development.md); Example Governance: [`ui/example-governance.md`](ui/example-governance.md)); folders: `foundations/`, `shell/`, `layout/`, `controls/`, `patterns/` |
| `docs/plans/` | Plan lifecycle only (`in-progress/`, `implemented/`); see [plans/README.md](plans/README.md) |
| `docs/troubleshooting/` | Symptom / root-cause diagnostic knowledge base; index: [`troubleshooting/README.md`](troubleshooting/README.md) — templates, symptoms, evidence-qualified root causes; Known But Undiagnosed Branches may appear on symptoms until evidence-first |}}
| `runbooks/` | Operational procedures; index: [`../runbooks/README.md`](../runbooks/README.md) — includes Customer Onboarding Master Flow and slice procedures; current deploy **procedure** lives in `hosted-deployment.md`; deploy **architecture** lives in `breezeon-system-infrastructure` |
| `architecture/` | Descriptions of systems that exist now (what exists); landscape map: [`../architecture/landscape.md`](../architecture/landscape.md) |
| `architecture/applications/` | Application references (mature consumers; not pattern SSOT); not platform definitions — index: [`../architecture/applications/README.md`](../architecture/applications/README.md) |
| `decisions/` | Architecture Decision Records (why decisions were made); index with Category / Impact Area: [`../decisions/README.md`](../decisions/README.md) |
| `templates/` | Copy-into-product starters |

Do not place unimplemented designs in AA trees.

### Placeholder standards (undeclared governance areas)

Some `docs/` files exist only to record that an area is **not yet formally defined** (e.g. [`domain-modeling.md`](domain-modeling.md), [`testing.md`](testing.md), [`observability.md`](observability.md), [`versioning.md`](versioning.md)). Those placeholders:

- Classification: **AN**
- State the **current reality** that no org-wide standard exists yet
- May list topics expected to be covered **later**, without defining rules
- Must not invent requirements, strategies, or implementation mandates

Update a placeholder into a real standard only when conventions are agreed and in use.

## Architecture Decision Records

ADRs are part of the official Breeze-On documentation set. Process, lifecycle, naming, and template: [`adr.md`](adr.md). Index: [`../decisions/README.md`](../decisions/README.md).

### ADR rules

1. Significant architectural decisions must be recorded as ADRs.
2. New architectural decisions require a **new** ADR (or an update to an existing ADR when the same decision evolves).
3. Changes that replace an accepted decision require the prior ADR to be marked **Superseded** (retain the file) and a new Accepted ADR when applicable.
4. ADRs follow **Current Reality Only** — do not use them to document speculative or unimplemented futures as present.
5. Agents must **review existing ADRs** before introducing new architecture patterns.
6. ADR creates/updates/supersessions must occur in the **same change set** as the implementation change.

## README.md (humans)

Entry point only (`Classification: ENT`). Allow-list:

- Purpose / Responsibilities (short)
- Relationship to Breeze On + link to STANDARDS
- Stack (bullets)
- Repository layout (short)
- How to run locally (`dev-reset.ps1` / `dev-run.ps1` + Dual-Host URLs for EAC + product + shared `BreezeOnLocal` — [`local-database.md`](local-database.md) / [`local-development-scripts.md`](local-development-scripts.md) § Dual-Host Runtime)
- Deploy metadata (names/URLs + link to [`hosted-deployment.md`](hosted-deployment.md) for procedure and [`breezeon-system-infrastructure` README_AI](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/README_AI.md) for architecture)
- Related docs (links)

Do **not** include: long UI inventories, auth essays, seed policy restatements, public component API tables, route encyclopedias, roadmaps, or speculative architecture.

## README_AI.md (agents)

Required in every product/platform repo. Entry point only (`Classification: ENT`). Allow-list:

1. Pointer to mandatory AI reading order: [`docs/ai/README.md`](ai/README.md) (single chain)
2. Short document-precedence ladder (matching [precedence](#source-of-truth-and-precedence) above)
3. Repo role + boundaries (what this repo owns)
4. Task → doc routing table (links only)
5. Autonomous local validation / smoke unique to this repo
6. Documentation duty one-liner (same-change-set; no technical contracts here)

### Organization-wide content

Belongs in **STANDARDS**. Product files must **reference** STANDARDS rather than duplicating it.

### Product README_AI.md must

1. Point agents to [`docs/ai/README.md`](https://github.com/Breeze-On/standards/blob/main/docs/ai/README.md) first (Quickstart is step 1 of that order).
2. Hold **repository-specific** context only.
3. Require agents to follow STANDARDS and to **update documentation** (including ADRs when architecture changes) when a task changes reality.
4. Enforce **current state only**.
5. Treat documentation maintenance as part of completion criteria.

Keep product `README_AI.md` high-level and thin. Not a tutorial or full org handbook.

### AGENTS.md

Ultra-thin pointer chain only: [`docs/ai/README.md`](ai/README.md) order → repo `README_AI.md` → stop.

## Org profile

The organization landing README lives in `Breeze-On/.github` → `profile/README.md`. Same current-reality rule and classification banner apply (`Scope: org`).

## External review export (agents)

**Scope:** Breeze-On organization documentation only.

When a human asks an agent to **extract all `.md` documentation for external review** (or equivalent), produce a **single Markdown file** suitable for tools that do not accept zip uploads (e.g. Copilot).

| Item | Requirement |
| --- | --- |
| Sources | `STANDARDS`, `breezeon-system-admin-eac`, `breezeon-system-shared-ui`, `.github` (local `Projects` clones preferred; shallow `gh` clone to temp if needed) |
| Output | One `.md` under the user’s `Downloads` folder (timestamped name) |
| Format | Each source file wrapped with `DOC BEGIN` / `DOC END` plus Repository, File name, Path, and Full GitHub-style path |
| Not allowed | Zip-only delivery; creating or pushing GitHub repositories |

This is an agent workflow for the Breeze-On org, not a product feature. Cursor encodes the same procedure in a user/project rule so agents recognize the request phrase.

## Implementation plans (temporary)

Org-wide Planning Agent and Development Agent rules: [`ai/planning-and-development-agents.md`](ai/planning-and-development-agents.md).

### Plan lifecycle

**proposed → approved → implemented → durable outcomes promoted → delete (preferred) or historical/frozen**

- New and active plans live under `docs/plans/in-progress/` (temporary working artifacts; never AA for shipped behavior).
- Chat must **not** store or re-render plan bodies; the markdown file is the deliverable.
- Plan updates are **in-place and delta-only** — edit the existing file; do not regenerate unchanged sections or create V2/duplicate plans.
- Before closing a plan: verify each durable claim has an AA/OPS/DEC/ENT home; if missing, move/extract existing text into that home (no stylistic rewrite).
- After successful implementation, validation, documentation updates, and knowledge transfer: **prefer delete** the plan. Keep under `docs/plans/implemented/` (`Classification: H`) only when retention is explicitly justified (e.g. audit/legal). Do not accumulate closed review corpora or transferred feature plans as long-term inventory.
- Permanent documentation remains **current reality only** — do not embed planned/future behavior or dangling plan references into standards.
- Remediation backlogs and “future phases” left inside retained H plans are **not** authoritative.

These org rules **supersede** repository-specific planning/output behavior unless the current prompt explicitly overrides them.

## Anti-sprawl (lean footprint)

Prefer fewer living artifacts. Do **not**:

- Copy platform standards into product repos (link to STANDARDS)
- Create a second AI reading order or parallel onboarding/governance handbook
- Put technical contracts in `README` / `README_AI` / `AGENTS` (routing only; product `README_AI` task maps stay **app-local**)
- Keep historical review reports, roadmaps, or fully transferred plans once knowledge is in permanent docs
- Add meta-documentation whose primary purpose is maintaining documentation process (extend this file or existing AI SSOTs instead)
- Hand-edit [`ai/ai-catalog.json`](ai/ai-catalog.json) (always regenerate)

Create a new markdown file only when no existing AA/AN/ENT/OPS/DEC covers the need. Prefer link over new file. Prefer delete over archive when reasonable.

## Definition of Done

A change is incomplete until **all affected documentation reflects current reality**, including:

- Product `README` / `README_AI` / `AGENTS` as applicable (entry allow-lists; no new technical contracts)
- STANDARDS `docs/` (including modular `docs/ui/` when UI standards change) and/or `architecture/` as applicable
- Classification banners present and accurate on new/moved docs (including Domain + Capability)
- **ADRs** created, updated, or superseded when architectural decisions are affected (update [`decisions/README.md`](../decisions/README.md) Category / Impact Area columns)
- Indexes and cross-references kept accurate
- AI catalog regenerated when catalog-eligible docs change ([`ai/ai-catalog.json`](ai/ai-catalog.json))

Updates must occur in the **same change set** as the implementation change. Documentation maintenance is part of **Definition of Done**.

### Change-class documentation checklist

Use this as a lightweight reminder (not a review program). Map the change to the living surface that must update in the same change set:

| Change class | Update in same change set |
| --- | --- |
| New feature / behavior | Owning app or library AA + thin `README_AI` route **only if** discovery changes |
| New architecture decision | New/updated ADR (+ owning `architecture/` AA) |
| New BreezeOn application | [`application-bootstrap-checklist.md`](application-bootstrap-checklist.md) + [`application-development-process.md`](ai/application-development-process.md) Steps 1–6 + [`application-definition.schema.json`](ai/application-definition.schema.json) (Step 1) + [`BREEZEON-AI-APPLICATION-ADOPTION.md`](ai/BREEZEON-AI-APPLICATION-ADOPTION.md) pattern + landscape/applications + thin ENT trio (`README` / `README_AI` / `AGENTS`) |
| Step 1 inputs / defaults / omission | **[`application-definition.schema.json`](ai/application-definition.schema.json) first**, then sync explanatory tables in [`application-development-process.md`](ai/application-development-process.md) — same change set; schema wins on conflict; markdown must not invent inputs/defaults/behaviors absent from the schema |
| Mandatory new-app platform / onboarding requirement | Owning AA (typically [`application-model.md`](application-model.md) § Must consume and/or [`page-development.md`](ui/page-development.md) § Product Host Contract) **and** [`application-development-process.md`](ai/application-development-process.md) § **Platform bootstrap completion** **and** evaluate / update [`application-bootstrap-checklist.md`](application-bootstrap-checklist.md) in the same change set — Future Validation stays out of the gate until promoted |
| New deployment **procedure** requirement | [`hosted-deployment.md`](hosted-deployment.md) and/or owning runbook |
| New Azure deploy / provision / infrastructure-identity **architecture** | [`breezeon-system-infrastructure`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/README_AI.md) (then update procedure docs if current procedure changes) |
| Azure / GitHub infra **naming** patterns or executable validators | [`breezeon-system-infrastructure` architecture/naming.md](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/architecture/naming.md) + [`tools/naming`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/tools/naming/README.md) — do not duplicate patterns in STANDARDS or product repos |
| EAC / platform framework SQL object | [`database.md`](database.md) § EAC Framework Synchronization + EAC allowlist / manifest / `docs/db-model.md` (+ app-context / ADR-022 when bootstrap contract changes) |
| New dependency / vulnerability policy | [`security-governance.md`](security-governance.md) (+ Dependabot template under `templates/` if needed) |
| New / moved / deleted catalog-eligible doc | Banner Domain+Capability + regenerate [`ai/ai-catalog.json`](ai/ai-catalog.json) |
| New Capability token | Seed list in this file (under Domain) + first banner use + catalog regenerate |
| Business panel hierarchy / structure / labels / display behavior / validation rules / user-facing validation messages | Owning app UI Business Definition under `docs/business-definitions/` (`*.ui-business-definition.json`) + [business-definitions.md](business-definitions.md) — semantic Codes required; **same change set** / Completion Gating |

Do **not** invent mandatory review cycles, ownership matrices, or committees to enforce this. Agent Development DoD + same-change-set habit + catalog CI validator are the enforcement model.

### UI Business Definitions DoD (platform)

**Completion Gating:** any change affecting **hierarchy** (panels, tabs, sections, sub-sections, rows, fields), **structure**, **labels**, **display behavior** (visibility, hidden/displayed, editable/read-only, mandatory, conditional visibility/editability, business display rules), **validation rules**, or **user-facing validation messages** is incomplete until the corresponding **UI Business Definition** artifact is created or updated in the **same change set** ([business-definitions.md](business-definitions.md)). **Definition of Done:** implementation is **not Done** when required UI Business Definitions are missing or outdated. Hierarchy Codes must be semantic (`TAB-*` / `SEC-*` / `FIELD-*`, …) — never label-derived.

### Application-development change classifier

When a newly approved decision might affect new-app process docs, **classify before writing**. If class is unclear, **ask the user** — do not guess-promote INV (or any single app) into platform defaults, and do not bury a shared standard only in an app AA.

| Class | Meaning | Owns the update |
| --- | --- | --- |
| `inv-specific` | True only for INV product reality | [`architecture/applications/inv.md`](../architecture/applications/inv.md) (+ INV ENT trio if discovery changes); **not** schema defaults or process input tables |
| `application-specific` | One product’s inputs/decisions | That app’s AA / ENT; optional illustrative instance under [`ai/examples/`](ai/examples/) only when used as an example |
| `shared-app-dev-standard` | Reusable new-app process / input / default / gate | **Inputs/defaults/omission →** [`application-definition.schema.json`](ai/application-definition.schema.json) **first**, then sync [`application-development-process.md`](ai/application-development-process.md); process-order / **Platform bootstrap completion** gate → process markdown; **mandatory app-level rows →** [`application-bootstrap-checklist.md`](application-bootstrap-checklist.md); branding/theme only if those SSOTs own the rule |
| `shared-platform-standard` | Cross-product platform contract | Owning AA under `architecture/` / `docs/` / ADR — **not** the process file or application-definition schema |

**When process/schema updates are required:** only when class is `shared-app-dev-standard` **and** a new app (or explicit approval) validates the change ([application-development-process.md](ai/application-development-process.md) Distinctions).

**When process/schema updates are forbidden:** INV-only facts, single-app overrides, platform contracts owned elsewhere (identity, authz, hosted deploy, Shared UI).

**Anti-drift (Step 1 contract):**

```text
IF touches inputs/defaults/omission:
  patch application-definition.schema.json FIRST
  patch application-development-process.md to MATCH schema (explanation only)
  SAME change set — never schema-only or markdown-only for input contracts
  IF conflict: schema wins; fix markdown
  Markdown MUST NOT add inputs/defaults/behaviors absent from schema
```

**Anti-drift (Platform bootstrap completion / New Application Checklist):**

```text
IF a capability becomes mandatory for new BreezeOn applications:
  update owning AA (Must consume / Product Host Contract / etc.)
  AND update application-development-process.md Platform bootstrap completion
  AND evaluate application-bootstrap-checklist.md (update if the requirement belongs)
  SAME change set — detail stays in owning SSOTs; checklist + gate are categories + links only
  Standards change is incomplete until checklist review occurs
  Future Validation stays OUT of the gate / checklist until promoted
```

### Session & Cache Architecture DoD (platform)

Any change affecting **runtime state ownership**, **approved ownership scopes**, **approved storage locations**, **Working Data State**, **Application Context placement as state**, **browser/tab/F5/logout runtime behavior**, **cache ownership / expiration / invalidation**, **Topic 9 product EAC query-driven rules**, **startup phase placement** (auth / authz / AE relative to Session & Cache phases), or **lifecycle/startup diagnostics** required by Session & Cache Architecture is incomplete until [`architecture/session-and-cache/`](../architecture/session-and-cache/README.md) and related ADR(s) (ADR-033 or successors) are updated in the **same change set**. When the change introduces a **mandatory new-app** Session & Cache requirement, also evaluate [`application-bootstrap-checklist.md`](application-bootstrap-checklist.md) § Session & Cache Audit and [`application-development-process.md`](ai/application-development-process.md) § Platform bootstrap completion (category 2b) in the **same change set**. Pending Architecture Validation inventory items remain Future Validation until dispositioned — they do not belong in the new-app gate until promoted. This is a mandatory BreezeOn platform standard.

### Identity & Authentication DoD (platform)

Any change affecting **authentication architecture**, **Identity schema**, **App Registration strategy**, **tenant strategy**, **authentication environment variables**, **local development authentication**, **cookie/session policy**, or **customer onboarding authentication** is incomplete until [`architecture/identity-and-authentication/`](../architecture/identity-and-authentication/README.md) (including the mandatory [customer-onboarding-authentication.md](../runbooks/customer-onboarding-authentication.md) runbook when A–F steps change) and related ADR(s) (ADR-009 / ADR-010 / ADR-011 / ADR-012 / ADR-013 or successors) are updated in the **same change set**. When the **end-to-end** onboarding sequence or checkpoints change, also update [`runbooks/customer-onboarding-master-flow.md`](../runbooks/customer-onboarding-master-flow.md) (owns intake + go-live checklist SSOT; slices must not maintain competing checklists). This is a mandatory BreezeOn platform standard.

### Authorization DoD (platform)

Any change affecting **authorization architecture**, **Security schema**, **page security**, **`IBoAuthorizationService`**, or **authorization onboarding (Workflow G)** is incomplete until [`architecture/authorization/`](../architecture/authorization/README.md) and related ADR(s) (ADR-014 or successors) are updated in the **same change set**. When Workflow G or end-to-end onboarding checkpoints change, also update [`runbooks/customer-onboarding-master-flow.md`](../runbooks/customer-onboarding-master-flow.md). Workflow G procedure: [`runbooks/customer-onboarding-authorization.md`](../runbooks/customer-onboarding-authorization.md).

### Data Entities DoD (platform)

Any change affecting Data Entity **schema**, **stored procedures**, **API contracts**, **business rules**, **CRUD flows**, or **platform standards** is incomplete until [`architecture/data-entities/`](../architecture/data-entities/README.md), related ADR(s) (ADR-016 or successors), and EAC [`docs/db-model.md`](https://github.com/Breeze-On/breezeon-system-admin-eac/blob/main/docs/db-model.md) (plus thin product `README` / `README_AI` pointers) are updated in the **same change set**.

UI / query-driven standards also follow **[Example Governance](ui/example-governance.md)**: normative standard + AI guidance + **STANDARDS-compliant** Gallery working example (unless an approved exception applies — record in [`docs/deviations/`](deviations/README.md)). Gallery never outranks STANDARDS; drift is a defect.

### EAC Framework Synchronization / Application Context DoD (platform)

Any change affecting EAC **framework SQL objects** (`System` tables, procedures, functions, views, security objects), **consumer Application Context bootstrap** (`System.P_GET_EACApplicationAccessContext` / SHARED-UI `IBoApplicationAccessBootstrap`), or **local/hosted deploy aggregation** for those objects is incomplete until:

1. [`docs/database.md`](database.md) § **EAC Framework Synchronization** requirements are satisfied (source → **allowlist** → generated consolidation → database; allowlist is first-class).
2. EAC deploy allowlist (`Get-EacCurrentModelScriptNames`), committed consolidated scripts, hosted `migration_scripts/` when needed, and the framework-required-object manifest are updated in the **same change set**.
3. [`architecture/app-context/`](../architecture/app-context/README.md) and related ADR(s) (ADR-022 or successors) are updated when the consumer bootstrap contract changes.

Local consolidator fail-fast is the primary technical gate; CI is a secondary safety net. `seed/eac` / `sql/seed` must not be used to ship framework DDL.

### UI / shared component DoD (BreezeOn.UI)

For work on public `Bo*` components, tokens, or gallery standards, also treat these as incomplete without a docs update in the same change set:

| Change | Documentation update |
| --- | --- |
| New feature / mode | STANDARDS `docs/ui/` SSOT + thin product README / README_AI pointers |
| New public parameter | Parameter tables in SHARED-UI `docs/public-component-api.md` and/or the owning STANDARDS control doc as applicable |
| UX / visual standard change | UX section of the owning STANDARDS `docs/ui/` doc (+ tokens/sections/shell as needed) |
| Design standard change | STANDARDS `docs/ui/` + overview cross-links |
| Refactor that changes behavior | Same docs as a feature change; remove obsolete statements |

Examples must match the latest component behavior. Remove documentation that no longer matches implementation.
