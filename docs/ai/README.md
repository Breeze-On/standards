<!-- Classification: AN; Scope: platform; Domain: Engineering; Capability: AiOnboarding -->
# BreezeOn AI documentation

Owner: Documentation

Official **AI onboarding path** for agents working in any Breeze-On repository.

These documents summarize and point into STANDARDS. They do **not** replace detailed standards, architecture, or ADRs. Current reality only.

## Reading order (mandatory)

| Order | Document | When |
| --- | --- | --- |
| **1** | [`BREEZEON-AI-QUICKSTART.md`](BREEZEON-AI-QUICKSTART.md) | **Always first** — before analysis, planning, or code |
| **2** | [`ai-agent-governance.md`](ai-agent-governance.md) | **Operational boundaries** — agents are development assistants only (no push/PR/deploy/cloud/secrets/admin unless the current prompt explicitly authorizes) |
| **3** | [`planning-and-development-agents.md`](planning-and-development-agents.md) | **Planning / Development Agents** — plans in `docs/plans/in-progress/`; in-place delta updates only; never dump plans in chat; Build Locally + knowledge transfer |
| **4** | [`BREEZEON-AI-STANDARDS-SUMMARY.md`](BREEZEON-AI-STANDARDS-SUMMARY.md) | Before changing standards-sensitive behavior |
| **5** | [`BREEZEON-AI-APPLICATION-ADOPTION.md`](BREEZEON-AI-APPLICATION-ADOPTION.md) | Before adopting or extending `BreezeOn.UI` in an app |
| **5b** | [`application-development-process.md`](application-development-process.md) + [`application-definition.schema.json`](application-definition.schema.json) + [`application-bootstrap-checklist.md`](../application-bootstrap-checklist.md) | Before creating a **new** product application (Steps 1–6; **Step 1 inputs → schema first**; **New Application Checklist** as bootstrap validation SSOT; repo transition before Build Locally; **Platform bootstrap completion** after Steps 4–5 before business features; Step 6 hosted) |
| **6** | Repo `README_AI.md` + detailed STANDARDS links | Only after the above — drill into specifics |

## Catalog-first retrieval (after the reading order)

Do **not** ingest the full documentation corpus by default. Use [`ai-catalog.json`](ai-catalog.json):

1. Identify **Domain** (`Security` · `Platform` · `UI` · `Engineering` · `Operations` · `Org`)
2. Open the Domain **entry point** first (`indexes.entryPointsByDomain` — lowest `entryPointPriority`)
3. Identify **Capability**
4. Open only matching `documents` (prefer `documentType` AA, then OPS/DEC as needed)

Schema: [`ai-catalog.schema.json`](ai-catalog.schema.json). Taxonomy + banner rules: [`documentation.md`](../documentation.md) § AI documentation catalog.

## Purpose

| Goal | How this folder helps |
| --- | --- |
| Cut context burn | One short path instead of ingesting every STANDARDS file |
| Shared starting point | Same first document for Cursor, planning, build, and docs agents |
| Correct defaults | Core rules and “never do” list up front |
| Operational boundaries | Deny-by-default publish/deploy/admin — SSOT [`ai-agent-governance.md`](ai-agent-governance.md) ([ADR-007](../../decisions/ADR-007-ai-agent-operational-boundaries.md)) |
| Planning / Build Locally | Plans in `docs/plans/in-progress/`; in-place delta updates only; chat returns path + Build Locally — SSOT [`planning-and-development-agents.md`](planning-and-development-agents.md) |
| Pointers, not copies | Summaries + links to SSOT under `docs/`, `architecture/`, `decisions/` |

## After the quickstart

| Need | Go to |
| --- | --- |
| Agent push / PR / deploy / cloud limits | [`ai-agent-governance.md`](ai-agent-governance.md) |
| Live Azure infrastructure execution boundaries | Infra [`architecture/deployment.md`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/architecture/deployment.md) § Live execution boundaries (includes Cursor agent infrastructure execution freeze) · [ADR-038](../../decisions/ADR-038-infrastructure-v2-provisioning-operations.md) |
| Planning Agent / Development Agent / `docs/plans/in-progress/` | [`planning-and-development-agents.md`](planning-and-development-agents.md) |
| UI Business Definitions (hierarchy, labels, display behavior, validation messages; Completion Gating) | [`business-definitions.md`](../business-definitions.md) (Compliance and navigation) · [`ui-business-definition.schema.json`](../business-definitions/ui-business-definition.schema.json) |
| New product application (Step 1 inputs → schema first; Steps 1–6; New Application Checklist; Platform bootstrap completion before business features) | [`application-definition.schema.json`](application-definition.schema.json) · [`application-development-process.md`](application-development-process.md) · [`application-bootstrap-checklist.md`](../application-bootstrap-checklist.md) |
| How we work (full) | [STANDARDS `README_AI.md`](../../README_AI.md) |
| What exists | [`architecture/landscape.md`](../../architecture/landscape.md) |
| Shared backend runtime ownership (current vs approved target) | [`architecture/shared-runtime/`](../../architecture/shared-runtime/README.md) · [ownership matrix](../../architecture/shared-runtime/ownership-matrix.md) · [secret catalog](../../architecture/shared-runtime/secret-catalog.md) · [ADR-036](../../decisions/ADR-036-shared-runtime-repository-ownership.md) · [ADR-037](../../decisions/ADR-037-key-vault-consumption-and-authentication-credential-modernization.md) |
| New Application Checklist (bootstrap gate) | [`docs/application-bootstrap-checklist.md`](../application-bootstrap-checklist.md) |
| UI page checklist | [`docs/ui/page-development.md`](../ui/page-development.md) |
| Gallery vs STANDARDS authority | [`docs/ui/example-governance.md`](../ui/example-governance.md) — STANDARDS win; Gallery illustrative only |
| Why a decision exists | [`decisions/README.md`](../../decisions/README.md) |
| Azure infrastructure / deployment / infrastructure identity / automation architecture | [`breezeon-system-infrastructure` README_AI](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/README_AI.md) · [ADR-035](../../decisions/ADR-035-customer-environment-architecture.md) · [ADR-038](../../decisions/ADR-038-infrastructure-v2-provisioning-operations.md) (V2 GENERATE/DROP Approved not implemented; V1 current) · CE provisioning: infra [`architecture/deployment.md`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/architecture/deployment.md) · Landing Zone bootstrap: infra [`architecture/landing-zone.md`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/architecture/landing-zone.md) |
| Customer Environment and application infrastructure configuration | Infra [`architecture/deployment.md`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/architecture/deployment.md) · application repositories own `infrastructure.json`; do not invent Customer Codes, Subscription IDs, or resource names |
| Azure / GitHub infra naming enforcement (tools + mandatory consumer CI) | Infra [`tools/naming`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/tools/naming/README.md) · [`architecture/naming.md`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/architecture/naming.md) · [`docs/enforcement-gaps.md`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/docs/enforcement-gaps.md) |

Product repos stay thin: their `README_AI.md` / `AGENTS.md` should **link here first**, then add repo-local facts only.

| Approved deviations | [../deviations/README.md](../deviations/README.md) |
