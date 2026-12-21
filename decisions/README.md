<!-- Classification: DEC; Scope: platform; Domain: Engineering; Capability: AdrProcess -->
# Architecture Decision Records

Owner: Architecture

ADRs document **why** significant architectural decisions were made. Process and template: [`docs/adr.md`](../docs/adr.md).

## Index metadata

| Column | Meaning |
| --- | --- |
| **ADR** | Identifier and link to the decision record |
| **Title** | Short human-readable name |
| **Status** | Lifecycle: Proposed, Accepted, Amended, or Superseded |
| **Category** | Primary concern (e.g. Governance, Platform, UI, Data, Hosting, Architecture) |
| **Impact Area** | Where the decision binds practice today |

Categories are discoverability labels for the index; they do not replace reading the ADR. When adding an ADR, update this table in the **same change set**.

## Index (current)

| ADR | Title | Status | Category | Impact Area |
| --- | --- | --- | --- | --- |
| [ADR-001](ADR-001-multi-repository-model.md) | Multi-repository model | Amended | Governance | Organization / all repositories |
| [ADR-002](ADR-002-blazor-interactive-server.md) | Blazor Interactive Server | Accepted | Platform | Applications, Shared UI gallery |
| [ADR-003](ADR-003-azure-sql-with-local-docker-sql.md) | Azure SQL with local Docker SQL | Accepted | Data | Applications with databases, Hosting |
| [ADR-004](ADR-004-breezeon-ui-abstraction-layer.md) | BreezeOn.UI abstraction layer | Amended | UI | Shared UI, Product applications |
| [ADR-005](ADR-005-mandatory-transactional-audit-columns.md) | Mandatory transactional audit columns | Accepted | Data | Applications with databases, Transactional business tables |
| [ADR-006](ADR-006-application-context-ownership.md) | Application Context ownership and lifecycle | Accepted | Data | EAC Application Enablement, entity-specific application configuration |
| [ADR-007](ADR-007-ai-agent-operational-boundaries.md) | AI agent operational boundaries | Accepted | Governance | Organization / all repositories / AI agents |
| [ADR-008](ADR-008-query-driven-data-retrieval.md) | Query-driven data retrieval | Accepted | UI + Data | Product applications, Shared UI grids / filters, Applications with databases, Planning Agents |
| [ADR-009](ADR-009-entra-oidc-cookie-authentication.md) | Entra OIDC cookie authentication | Amended | Authentication | All product applications, current SHARED-UI implementation, approved `BreezeOn.Runtime` target |
| [ADR-010](ADR-010-platform-identity-schema.md) | Platform Identity schema | Amended | Identity / Data | Customer databases, EAC Identity DDL (ADR-031), current SHARED-UI Identity services, approved `BreezeOn.Runtime` target |
| [ADR-011](ADR-011-app-registration-per-customer-environment.md) | One shared App Registration per customer-environment | Amended | Hosting / Identity | Azure App Service, Entra, local development; hosted secret in CE Key Vault |
| [ADR-012](ADR-012-cookie-session-management.md) | Cookie and session management | Amended | Authentication | All product applications, current SHARED-UI helpers, approved `BreezeOn.Runtime` target |
| [ADR-013](ADR-013-microsoft-graph-directory-synchronization.md) | Microsoft Graph directory synchronization | Amended | Identity / Authentication | Customer databases, current SHARED-UI implementation, approved `BreezeOn.Runtime` target, EAC Users admin |
| [ADR-014](ADR-014-platform-authorization.md) | Platform authorization | Amended | Authorization | All product applications, EAC Security DDL (ADR-031), current SHARED-UI authorization services, approved `BreezeOn.Runtime` target, customer databases |
| [ADR-015](ADR-015-object-owned-administrator-groups.md) | Object-owned administrator groups (Applications & Business Entities) | Accepted | Authorization | EAC Applications / Business Entities, breezeon-system-shared-ui Security schema, customer databases |
| [ADR-016](ADR-016-data-entity-ownership.md) | Data Entity ownership and scope | Accepted | Data | EAC Data Entities, Application vs Application Context configuration, consumer apps |
| [ADR-017](ADR-017-application-configuration-deployment.md) | Application Configuration deployment (synchronize-by-Code) | Accepted | Data | EAC Application Configuration import/export, environment promotion |
| [ADR-018](ADR-018-data-entity-values-excel-portability.md) | Data Entity Values Excel portability | Accepted | Data | EAC Data Entities Values import/export (Excel Tool), environment data movement, bulk maintenance |
| [ADR-019](ADR-019-process-framework-metadata.md) | Process Framework metadata | Accepted | Data | EAC Application Configuration Process Framework (Roles / Steps / Options), Application Configuration JSON, PeoplePicker identity portability |
| [ADR-020](ADR-020-configuration-session-cache.md) | Application Configuration Session Cache | Accepted | UI + Architecture | EAC Application Configuration workspace cache, Planning / Development agents, Dirty State / Page Freeze interplay |
| [ADR-021](ADR-021-validation-summary-experience.md) | Validation Summary experience (live editors) | Accepted | UI | Shared UI Validation Summary, Grid Family / Shuffle hosts, Planning / Development agents, multi-row Save validation |
| [ADR-022](ADR-022-consumer-application-context-bootstrap.md) | Consumer Application Context Bootstrap | Accepted | Architecture | Product apps, breezeon-system-shared-ui AppContext, EAC `P_GET_EACApplicationAccessContext`, AE query / visibility / Error vs Access Denied |
| [ADR-023](ADR-023-consumer-data-entity-lookup.md) | Consumer Data Entity Lookup | Amended | Data | Product Process apps, breezeon-system-shared-ui `IBoDataEntityLookupQueries`, EAC Search/Resolve + `F_GET_EACDataEntityLookupProjection`, DE Code persistence |
| [ADR-024](ADR-024-platform-process-root.md) | Platform Process Root (two-tier Process model) | Amended | Data / Architecture | `Global.Process`, `Global.P_POST_Process`, `{UniqueCode}.Process` extension, Process View, AE delete fail-closed (Global container and `P_GET_ProcessTable` → PE per ADR-031; Process/History → PE per ADR-028) |
| [ADR-025](ADR-025-process-history.md) | Process History runtime ledger | Amended | Data / Architecture | `Global.ProcessHistory`, initiation `00`/`va`/`va1`, `response-status`, Process View History (ownership → PE per ADR-028) |
| [ADR-026](ADR-026-process-engine-and-metadata-framework.md) | Process Engine and Process Metadata Framework (runtime) | Amended | Architecture | `breezeon-system-process-engine`, Process/History + metadata resolution + formatter semantics; Request Number apps `ProjectReference` Client and library (`AddBreezeOnProcessEngine` / `IProcessSequenceService`); do not reimplement GenerateSequence (2026-12-13) |
| [ADR-027](ADR-027-request-number-and-sequence-allocation.md) | Request Number and sequence allocation | Amended | Data / Architecture | Sequence* columns, `sequence-template`/`sequence-display`, shared `IProcessSequenceService`; consumer when/whether/triggers only; no forks (2026-12-13) |
| [ADR-028](ADR-028-process-runtime-ownership-process-engine.md) | Process Runtime ownership (Process Engine) | Amended | Architecture | PE owns Process/History (`ProcessGUID` authoritative; CreateProcess writes initiation history); GenerateSequence is library `IProcessSequenceService`, not an ENGINE HTTP service; consumer when/whether/triggers (2026-12-13); EAC deploys; SHARED-UI presentation-only |
| [ADR-031](ADR-031-schema-ownership-and-current-model-ssot.md) | Schema ownership and current-model SSOT | Accepted | Data / Governance | EAC Identity+Security+System; PE Global; apps UniqueCode; `sql/current_model.sql` only rebuild artifact; soft-ref across owners |
| [ADR-029](ADR-029-validation-participation-and-navigate-to-first-failure.md) | Validation participation, navigable blockers, navigate-to-first-failure | Accepted | UI | Shared UI navigator/anchors, form Submit auto-nav, business-vs-UI hidden participation, Validation UX Audit, product Process initiation forms |
| [ADR-030](ADR-030-business-exclusion-state-lifecycle.md) | Business exclusion state lifecycle and rehydration | Accepted | UI / Architecture | Platform-owned clear-on-exclude, Save-time persist prune, default reinit (never restore user/loaded/cache), Business Exclusion Lifecycle Audit |
| [ADR-032](ADR-032-stability-first-loading.md) | Stability-First Loading | Accepted | UI / Architecture | Shared-UI page lifecycle, Freeze visibility, overlays / page-states / process-persistence |
| [ADR-033](ADR-033-session-and-cache-architecture.md) | Session and Cache Architecture | Accepted | Architecture | Runtime state ownership, scopes, startup phases, browser behavior, cache governance; Topic 9 product EAC query rule |
| [ADR-034](ADR-034-smoke-test-auth-harness.md) | Smoke-harness TestAuth (UI Smoke Layer 1) | Amended | Security / Testing | Current SHARED-UI TestAuth; approved `BreezeOn.Runtime` handler target; never hosted DEV/UAT/PRD |
| [ADR-036](ADR-036-shared-runtime-repository-ownership.md) | Shared runtime repository ownership | Amended | Architecture | `breezeon-system-runtime` / `BreezeOn.Runtime`; SHARED-UI presentation; ENGINE Process Runtime; Topic 3 five-application alignment |
| [ADR-037](ADR-037-key-vault-consumption-and-authentication-credential-modernization.md) | Key Vault consumption and authentication credential modernization | Accepted | Security / Hosting | Runtime KV cache; CE vault-scope access; hosted CE client secret; Topic 3 host alignment pending |
| [ADR-038](ADR-038-infrastructure-v2-provisioning-operations.md) | Infrastructure V2 provisioning operations | Accepted | Hosting / Architecture | GENERATE/DROP target ops; KV purge protection disabled on GENERATE; V1 preserved during transition; agent live-infra execution freeze; living AA in breezeon-system-infrastructure |
| [ADR-035](ADR-035-customer-environment-architecture.md) | Customer Environment architecture | Accepted | Hosting / Architecture | Customer-environment as primary Azure isolation boundary; shared CE infrastructure; Applications 1..N; living AA in breezeon-system-infrastructure |
