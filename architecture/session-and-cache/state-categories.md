<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: SessionCache -->
# State categories

Owner: Architecture

Related: [README.md](README.md) · [ADR-033](../../decisions/ADR-033-session-and-cache-architecture.md) · [cache-governance.md](cache-governance.md)

These are **state** categories. They are not merely caches. Cache behavior, when present, is governed under [cache-governance.md](cache-governance.md) as a subset of state ownership.

## Authentication State

| | |
| --- | --- |
| Scope | Platform |
| Owner | Identity Provider |
| Current IdP | Microsoft Entra ID |
| BreezeOn responsibility | Consume authenticated identity information |

BreezeOn remains identity-provider agnostic at the business layer while standardizing on Microsoft Entra ID as the current platform identity provider.

Mechanics: [authentication-standard.md](../identity-and-authentication/authentication-standard.md) · [ADR-009](../../decisions/ADR-009-entra-oidc-cookie-authentication.md).

## Authorization State

| | |
| --- | --- |
| Scope | Page |
| Owner | Application |
| Purpose | Determine whether an actor can access business capabilities |
| Evaluation | Through page business rules |
| Result | Which UI is rendered — normal page content or Access Denied |

**Principle:** Authentication grants access to BreezeOn. Authorization determines access to business capabilities.

Evaluated at **Page Initialization** for startup sequencing — [application-startup-flow.md](application-startup-flow.md). Mechanics: [authorization-standard.md](../authorization/authorization-standard.md) · [page-security-standard.md](../authorization/page-security-standard.md) · [ADR-014](../../decisions/ADR-014-platform-authorization.md).

## Application Context State

| | |
| --- | --- |
| Scope | Browser Tab |
| Owner | Application |
| Purpose | Metadata identifier used to consume EAC-managed data |
| Representation | Application Context GUID (`ApplicationEnabledGUID` / AE) |
| Source | URL query string when present; otherwise application resolves an appropriate default |

**Application Context is application metadata.** It is **NOT**:

- A Session Scope
- An Architecture Layer
- A Security Boundary

Mechanics: [app-context/](../app-context/README.md) · [ADR-006](../../decisions/ADR-006-application-context-ownership.md) · [ADR-022](../../decisions/ADR-022-consumer-application-context-bootstrap.md).

AE Bootstrap uses a lifecycle-aligned Browser Tab / circuit-scoped snapshot (process TTL **removed**) — [cache-governance.md](cache-governance.md) § Architecture Validation Outcomes. Application Context remains Browser Tab metadata / URL-derived state.

## User Preferences State

| | |
| --- | --- |
| Scope | Platform |
| Purpose | Personalize the user experience |
| Characteristics | Persistent across sessions; **not** Session State |
| Storage | Implementation detail (browser storage, cookies, IdP data, or platform persistence depending on the preference) |

Logout clears Session State and does **not** clear User Preferences — [browser-runtime-behavior.md](browser-runtime-behavior.md).

Current preference cookies: [i18n.md](../../docs/ui/foundations/i18n.md) · [tokens.md](../../docs/ui/foundations/tokens.md) · Cards ↔ Table (`bo-cards-table-mode`) — [status-report.md](../../docs/ui/patterns/status-report.md) § Display modes.

## Reference data and product EAC-managed data (Topic 9)

### Product applications — query-driven (do not weaken)

Product applications (**INV**, **QCR**, future products) consume EAC-managed data through **queries, not caches**.

Must remain query-driven (examples):

- DDL option retrieval
- Values retrieval
- Member retrieval
- Search results
- Business / transactional data retrieval

Aligns with [ADR-008](../../decisions/ADR-008-query-driven-data-retrieval.md) and Never Cache surfaces under Configuration Session classification. Caching EAC-managed **product** data is a standards deviation and requires explicit architectural justification and approval.

### Caching candidates (Application Scope)

Code-defined metadata and static application resources **may** be cached, for example:

- Timezones
- Application metadata
- Page metadata
- Static resources
- Localized resource files

### EAC Configuration Session (not a Topic 9 waiver)

[ADR-020](../../decisions/ADR-020-configuration-session-cache.md) `EacConfigurationSession` is **EAC’s own** **Working Data State** (Browser Tab): configuration workspace baselines + dirty working copies. It is **not** a general-purpose product cache of EAC-managed data and does **not** authorize INV/QCR to cache EAC query results. Do not invent a separate ADR-033 category named Configuration Workspace State — [cache-governance.md](cache-governance.md) § Architecture Validation Outcomes.

## Working Data State

| | |
| --- | --- |
| Scope | Browser Tab |
| Owner | Application |
| Purpose | Maintain in-progress user work prior to persistence |
| Persistence | Business data is committed only through explicit business actions |

Examples: Dirty State, form data, unsaved changes, draft processes, multi-step workflows, runtime validation state, EAC Configuration Session (`EacConfigurationSession` baselines + working copies).

**Principle:** Working Data State is required and **distinct** from data caching.

UX mechanics: [dirty-state.md](../../docs/ui/patterns/dirty-state.md) · process-persistence patterns · [configuration-session-cache.md](../app-configuration/configuration-session-cache.md).
