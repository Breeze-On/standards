<!-- Classification: AN; Scope: platform; Domain: Engineering; Capability: AiOnboarding -->
# BreezeOn AI — Standards summary

Owner: Documentation

Concise map of org standards for AI agents. **SSOT remains the linked documents** — this file only orients. Read after [`BREEZEON-AI-QUICKSTART.md`](BREEZEON-AI-QUICKSTART.md).

---

## Architecture standards

| Topic | Rule (short) | SSOT |
| --- | --- | --- |
| Multi-repo | One app or shared concern per repository | [ADR-001](../../decisions/ADR-001-multi-repository-model.md) |
| UI host | Blazor Interactive Server, .NET 10 | [ADR-002](../../decisions/ADR-002-blazor-interactive-server.md) |
| Data locality | Azure SQL hosted; local Docker SQL for Development | [ADR-003](../../decisions/ADR-003-azure-sql-with-local-docker-sql.md), [local-database.md](../local-database.md) |
| UI contract | Product → `BreezeOn.UI` → Fluent (internal) | [ADR-004](../../decisions/ADR-004-breezeon-ui-abstraction-layer.md) |
| Shared backend runtime | STANDARDS owns contracts; `BreezeOn.Runtime` implements Topic 2 Key Vault consumption and hosted credential acquisition; current shipped auth/backend remains SHARED-UI until Topic 3 | [shared-runtime](../../architecture/shared-runtime/README.md) · [ownership-matrix.md](../../architecture/shared-runtime/ownership-matrix.md) · [secret-catalog.md](../../architecture/shared-runtime/secret-catalog.md) · [ADR-036](../../decisions/ADR-036-shared-runtime-repository-ownership.md) · [ADR-037](../../decisions/ADR-037-key-vault-consumption-and-authentication-credential-modernization.md) |
| What exists | Describe implemented systems only | [`architecture/`](../../architecture/), [landscape.md](../../architecture/landscape.md) |
| Process runtime | Two-tier: `Global.Process` (PE) + `{UniqueCode}.Process` extension; `Global.ProcessHistory` decision ledger (PE; CreateProcess writes initiation history — do not also `RecordProcessHistory`); create via `CreateProcessAsync`; no app-minted `ProcessGUID`; GenerateSequence is library `IProcessSequenceService` (`AddBreezeOnProcessEngine`); consumer owns when/whether/triggers only; do not reimplement; no GenerateSequence HTTP API; no Global counter; Request Number apps `ProjectReference` Client **and** library; INV reference | [process-runtime](../../architecture/process-runtime/README.md) · [generate-sequence.md](../../architecture/process-runtime/contracts/generate-sequence.md) · [ownership-matrix.md](../../architecture/process-runtime/ownership-matrix.md) · [ADR-024](../../decisions/ADR-024-platform-process-root.md) · [ADR-025](../../decisions/ADR-025-process-history.md) · [ADR-027](../../decisions/ADR-027-request-number-and-sequence-allocation.md) · [ADR-028](../../decisions/ADR-028-process-runtime-ownership-process-engine.md) · [process-persistence.md](../ui/patterns/process-persistence.md) |
| App shape | Expected application repo contents | [application-model.md](../application-model.md) |
| Environments | Org environment vocabulary | [environments.md](../environments.md) |
| Hosted deployment | App Service DEV baseline (Basic B1, Always On post-create) / publish profile / GitHub Environment deploy | [hosted-deployment.md](../hosted-deployment.md) |
| Azure infra / deploy / infra identity / automation architecture | Authoritative owner: `breezeon-system-infrastructure` (discover via that repo’s README_AI); CE boundary: [ADR-035](../../decisions/ADR-035-customer-environment-architecture.md); provisioning target V2 GENERATE/DROP (Approved, not implemented) / V1 current: [ADR-038](../../decisions/ADR-038-infrastructure-v2-provisioning-operations.md) | [infra README_AI](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/README_AI.md) |
| Azure naming enforcement | Shared fail-closed tools in infra `tools/naming`; consumers must invoke via manifest + CI (omission detection); no local pattern forks | [tools/naming](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/tools/naming/README.md) · [naming.md](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/architecture/naming.md) |
| Hosted SQL MI (SqlClient 7+) | **MUST** add `Microsoft.Data.SqlClient.Extensions.Azure` + register `ActiveDirectoryAuthenticationProvider` before SQL open — not optional if using Managed Identity | [hosted-deployment.md](../hosted-deployment.md), [architecture/security.md](../../architecture/security.md) |
| SQL / MI warmup | **MUST** use SHARED-UI `AddBreezeOnSqlIdentityConnection` (background Identity open at process start) so first `/signin-oidc` does not pay cold MI open | [authentication-standard.md](../../architecture/identity-and-authentication/authentication-standard.md), [hosted-deployment.md](../hosted-deployment.md) |

Before new patterns: read relevant ADRs ([adr.md](../adr.md), [decisions/README.md](../../decisions/README.md)).

---

## Coding / engineering standards

| Topic | Rule (short) | SSOT |
| --- | --- | --- |
| Naming | Breeze On (display), `Breeze-On` (GitHub), `BreezeOn` (code) | [naming.md](../naming.md) |
| Stack | Follow implemented engineering conventions | [engineering.md](../engineering.md) |
| Database | Schema scripts + product `docs/db-model.md`; seed with schema changes | [database.md](../database.md) |
| Local SQL | Do not default Development to Azure SQL | [local-database.md](../local-database.md) |
| Local scripts | Every runnable host: `scripts/dev-reset.ps1` (fresh/destructive) + `scripts/dev-run.ps1` (day-to-day); script config via `.env`, OIDC via User Secrets; keep scripts + README aligned when local needs change | [local-development-scripts.md](../local-development-scripts.md), [application-model.md](../application-model.md) |
| Dual-Host Runtime | **Mandatory:** concurrent EAC + product on distinct registered localhost URLs against shared `BreezeOnLocal`; permanent port registry; no mutual exclusion / separate local DBs | [local-development-scripts.md](../local-development-scripts.md) § Dual-Host Runtime, [local-database.md](../local-database.md) |
| Triple-Host / ENGINE | Process Runtime apps: **full** ENGINE dependency model (Client + `ProcessEngine:BaseUrl` + Triple-Host + health + startup checks); Request Numbers also `AddBreezeOnProcessEngine`. Library sequence execution does not waive ENGINE HTTP for Create/History/metadata. No subset bypass | [local-development-scripts.md](../local-development-scripts.md) § Triple-Host Runtime |
| Dependencies / vulns | NuGet audit, Dependabot, severity policy, remediation order — Phase 1 gates | [security-governance.md](../security-governance.md) |
| Placeholders | testing / observability (deferred logging/telemetry/monitoring) / versioning / domain-modeling — **not formally defined**; do not invent | Placeholder files under `docs/` |
| Review findings | Owner-oriented finding shape; severity; Closed reports → `docs/plans/implemented/` (H) | [review-governance.md](../review-governance.md) |
| Runbooks / Templates | OPS procedures index; operator/agent/SQL/Dependabot starters | [runbooks/README.md](../../runbooks/README.md) · [templates/](../../templates/) |
| Construct selection (**EAC-scoped**, not platform-promoted) | Variable vs DE vs PF vs BE vs SG; envelope `[]` hazards | [construct-selection.md](../../architecture/app-configuration/construct-selection.md) |
| AI authoring contracts (**EAC-scoped**) | Field contracts + hazards for Variables / DE / PF | [variables](../../architecture/variables/ai-authoring-contract.md) · [data-entities](../../architecture/data-entities/ai-authoring-contract.md) · [process-framework](../../architecture/process-framework/ai-authoring-contract.md) |
| AI analysis contract (**EAC-scoped PF**) | Graph rebuild, happy path (`va`), alternate routes, unreachable/orphan/cycle findings, docs/diagrams from config | [ai-analysis-contract.md](../../architecture/process-framework/ai-analysis-contract.md) · [PF README](../../architecture/process-framework/README.md) |

---

## Agent operational governance

| Topic | Rule (short) | SSOT |
| --- | --- | --- |
| Agent role | Development assistant — not release manager / cloud / repo admin | [ai-agent-governance.md](ai-agent-governance.md), [ADR-007](../../decisions/ADR-007-ai-agent-operational-boundaries.md) |
| Default deny | No push, PR lifecycle, CI/CD trigger, deploy, cloud, secrets, or repo-admin without **current-prompt** authorization | Same |
| Stop condition | After local work, recommend next steps and return control to the human | Same |
| Debugging | Local diagnostics only; debug does not authorize publish/deploy | Same |
| Planning Agent | Plans only in `docs/plans/in-progress/`; **in-place delta updates only** (no V2/duplicates); never render plan bodies in chat; reply with path + Build Locally only; UI BD peer gate for panel structure | [planning-and-development-agents.md](planning-and-development-agents.md) |
| Development Agent | Build Locally from `docs/plans/in-progress/`; update permanent docs; knowledge transfer; move completed plans to `docs/plans/implemented/`; same-change-set UI Business Definitions | Same |
| UI Business Definitions | SSOT for hierarchy, labels, display behavior, validation rules, validation messages; Completion Gating same-change-set; matrix in AA | [business-definitions.md](../business-definitions.md) · [schema](../business-definitions/ui-business-definition.schema.json) |
| Percentage fields | BD/plans/`defaultValue` = UI percent (`20`); bind/persist = fraction (`0.20`); never bind UI percent to `IsPercent` | [percentage-standard.md](../ui/controls/percentage-standard.md) |
| Precedence | Org planning/output rules supersede repo-specific plan chat behavior unless current prompt overrides | Same |

---

## Documentation standards

| Rule | SSOT |
| --- | --- |
| Current reality only — no future-as-present | [documentation.md](../documentation.md) |
| Same change set as code when reality changes | Same |
| Product `README_AI` thin; link STANDARDS | [documentation.md](../documentation.md), [README_AI.md](../../README_AI.md) |
| ADRs for significant decisions; index Category / Impact Area | [adr.md](../adr.md) |
| Shared vocabulary | [glossary.md](../glossary.md) |
| AI onboarding path | [`docs/ai/README.md`](README.md) |
| AI operational boundaries | [ai-agent-governance.md](ai-agent-governance.md) |

---

## UI standards

| Topic | Rule (short) | SSOT |
| --- | --- | --- |
| Entry | Inventory + philosophy | [ui/overview.md](../ui/overview.md) |
| New product application | New Application Checklist first | [application-bootstrap-checklist.md](../application-bootstrap-checklist.md) · [application-development-process.md](application-development-process.md) |
| New/changed page | Page-construction checklist | [ui/page-development.md](../ui/page-development.md) |
| Shell | `BoAppShell` required; locked header actions | [ui/shell/shell.md](../ui/shell/shell.md) |
| Navigation | Left nav locked; URL = page name | [ui/shell/navigation.md](../ui/shell/navigation.md) |
| Home | `BoNavHub` + `BoNavCardStyleHyperlink` only (≤4/5+ 50/50; equal-height; 2-line desc; density/fit) | Shell Home section |
| Forms layout | Section → Row → Field; `BoStack Gap="0"`; `Weight` (default 1); `IsHidden` collapses unless `PreserveLayoutWhenHidden` | [ui/layout/](../ui/layout/) |
| Preserve* | `PreserveLayoutWhenHidden` = field layout; `PreserveNestedExpansionOnCacheReset` = Nested View expand — **unrelated** | [layout.md](../ui/layout/layout.md), [grids.md](../ui/controls/grids.md) |
| Query-driven retrieval | One primary contract per dataset; Filter → Sort → Page; `BoLatestWinsQuery`; FilterCatalog (not FilterOptions SP) | [query-driven-retrieval.md](../ui/controls/query-driven-retrieval.md) · [ADR-008](../../decisions/ADR-008-query-driven-data-retrieval.md) |
| Nested View keyword | Rules 1–3; client helper `BoNestedViewKeywordFilter` | [grids.md](../ui/controls/grids.md#nested-view-keyword-filtering-org-standard) |
| Drop-Down retrieval | Small → `Items`; large → `ItemsProvider` Top-N + search | [forms.md](../ui/controls/forms.md) |
| Consumer Data Entity lookup | EAC Search/Resolve (`P_GET_EACDataEntityLookupValues`, TOP 100) + batch hydrate + **Lookup Projection** (`F_GET_EACDataEntityLookupProjection`, joinable Code/Description/`MetadataJson`; not Search/Resolve; not a Status Report feature); persist `*Code`; Process View hydrate uses batch; lists join Projection | [using-data-entities.md](../../architecture/data-entities/using-data-entities.md) · [ADR-023](../../decisions/ADR-023-consumer-data-entity-lookup.md) · [database.md](../database.md) |
| Process View / persistence | **Mandatory** terminal read-only pattern (unless explicitly excluded); Status-first Context Cards (prefer Status+3; zero = fail); freeze ≥1500ms; `CreateProcessAsync` (includes initiation history) → extension → `IProcessSequenceService` (when/whether/triggers only; do not reimplement); do not also `RecordProcessHistory` on create; History grid from PE projection | [process-view.md](../ui/patterns/process-view.md) · [process-history.md](../ui/patterns/process-history.md) · [process-persistence.md](../ui/patterns/process-persistence.md) · [generate-sequence.md](../../architecture/process-runtime/contracts/generate-sequence.md) · [ADR-024](../../decisions/ADR-024-platform-process-root.md) · [ADR-025](../../decisions/ADR-025-process-history.md) · [ADR-027](../../decisions/ADR-027-request-number-and-sequence-allocation.md) · [ADR-028](../../decisions/ADR-028-process-runtime-ownership-process-engine.md) |
| People Picker | `BoPeoplePicker` (edit/Disabled = `DisplayName (Email)`); Value = `UserGUID` / `;`-joined; Process View / read-only / Context Cards = `BoFieldReadOnly` + `BoPeopleDisplay` DisplayName only (no email unless requirements explicitly deviate; no picker chrome); Top-N 100; no photos V1 | [forms.md](../ui/controls/forms.md#people-picker-bopeoplepicker) |
| Example Governance | Normative + AI + **STANDARDS-compliant** Gallery; **STANDARDS win** on conflict; Gallery illustrative only | [example-governance.md](../ui/example-governance.md) |
| UX conventions | Placeholders, truncation, disabled/read-only, nav state, freeze summary, Compliance Review | [ux-conventions.md](../ui/patterns/ux-conventions.md) |
| Page Freeze | MUST for saves/bulk/perceptible workspace hydrate (incl. tab reload); MUST NOT for filter/sort/chrome-only | [overlays.md](../ui/shell/overlays.md) |
| Platform reveal | One lifecycle: page stable-enough → arm-while-withheld → Hide; profiles vary intensity only; no page-local reveal engines | [motion.md § Platform reveal lifecycle](../ui/foundations/motion.md#platform-reveal-lifecycle-locked) |
| Placeholders | Platform defaults only; no label/header echo; omit when Disabled | [ux-conventions.md](../ui/patterns/ux-conventions.md) |
| Controls | Shipped `Bo*` field types only | [ui/controls/forms.md](../ui/controls/forms.md) |
| Shuffle Card Grid | Grid-family specialized renderer (`BoShuffleCardGrid`); Gallery Grid Type; header-only required `*`; page-first; host-owned Add | [shuffle-card-grid.md](../ui/controls/shuffle-card-grid.md) |
| Tokens / type | Semantic CSS vars; Calibri | [ui/foundations/tokens.md](../ui/foundations/tokens.md), [typography.md](../ui/foundations/typography.md) |
| Authority split | UX = STANDARDS `docs/ui`; API = SHARED-UI `public-component-api.md`; never read Razor for API | [ui/overview.md](../ui/overview.md#authority-split-ux-vs-api), [parameter-reference.md](../ui/controls/parameter-reference.md) |
| Normative tiers | Tier 1 LOCKED / 2 STANDARD / 3 GUIDANCE | [normative-tiers.md](../ui/foundations/normative-tiers.md) |
| Selection / navigation | Tabs vs Toggle vs Panel Nav vs Drop-Down; intent-based authority; keyboard | [selection-and-navigation.md](../ui/controls/selection-and-navigation.md) |
| Buttons / Actions | Hierarchy, Danger, `BoIconButton`, Save / Discard, Actions area | [button.md](../ui/controls/button.md), [actions-area.md](../ui/patterns/actions-area.md) |
| Page shape / states | Archetypes; empty / loading / error / toast | [page-archetypes.md](../ui/patterns/page-archetypes.md), [page-states.md](../ui/patterns/page-states.md) |
| Status Report | `BoStatusReportPage` only; semantic FieldKeys; `{AppSchema}.P_GET_StatusReport` universal `@UserGUID`/`@LanguageCode`; visible-value Keyword/sort/filter/export; Lookup Projection LEFT JOIN; QCR/INV are not the reference | [status-report.md](../ui/patterns/status-report.md) · [database.md](../database.md) § Status Report stored procedure implementation |
| Status Report local seed | 15–20 processes + 3–8 History + 3–5 child rows on `dev-reset`; empty Process table is not Done | [status-report.md](../ui/patterns/status-report.md) § Local process sample seed · [database.md](../database.md) § `sql/seed/` |
| Icons / a11y / motion | Icon sizes; WCAG 2.2 AA; approved motion tokens | [icons.md](../ui/foundations/icons.md), [accessibility.md](../ui/foundations/accessibility.md), [motion.md](../ui/foundations/motion.md) |
| Gallery coverage | Pattern → Gallery path (non-authoritative); confirm STANDARDS first; DEV-002 gaps | [gallery-index.md](../ui/gallery-index.md) |

---

## Localization standards

| Rule | SSOT |
| --- | --- |
| Each app owns its own `.resx` library — never reuse Gallery `BoUi` as a shared glossary | [ui/foundations/i18n.md](../ui/foundations/i18n.md) |
| Never hardcode user-visible labels | Same |
| Languages `en` / `fr`; cookies `bo-culture` / `bo-timezone` via `IBoLocaleService` | Same |
| Host: `AddBreezeOnUI()`, `UseRequestLocalization`, early `bo-locale.js`, `BoProviders` | Same |
| Re-render on `Locale.Changed` where localized text is shown | Same |

EAC example: `EacResources` + `IEacLocalizer` (locale-aware, not ambient-only).

---

## How to use this summary

1. Match the task to a row above.
2. Open the SSOT link for binding detail.
3. Do not treat this summary as a substitute for page checklist or ADRs when implementing UI or architecture.
