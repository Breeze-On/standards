<!-- Classification: DEC; Scope: platform; Domain: Platform; Capability: AppConfiguration -->
# ADR-020: Application Configuration Session Cache

Status: Accepted

## Context

EAC Application Configuration (`/app-configuration`) hosts multiple modules (Data Entities, Security Groups, Process Framework Roles / Steps / Options) behind a shared Application + Business Entity selection. KeepAlive keeps panels mounted, but modules historically reloaded catalogs on every activation (especially Process Framework), causing repeated Page Freeze, backend round-trips, and hydration cost.

Dirty State already matured from “do we need a guard?” to “what is the Dirty State model?” Configuration loading needed the same maturity: not ad hoc “cache or reload,” but a formal session model with classification and invalidation.

## Decision

### EAC-owned Configuration Session

Introduce a circuit-scoped **`EacConfigurationSession`** in breezeon-system-admin-eac (not SHARED-UI, not Redis / `IMemoryCache`). Session key = `(ApplicationGUID, ApplicationEnabledGUID)`. Host opens / rebuilds / closes the session; modules fill **baseline** segments via `GetOrLoadAsync` and keep **working copies** locally.

### Selection-time warm; `GetOrLoadAsync` remains the fill primitive

After a **new-key** `Open` (and after `Rebuild`), DI-discovered **`IEacConfigurationSessionWarmer`** implementations sequentially warm **Cache Always** baselines required for Configuration tab readiness, plus Process Framework DDL option maps (**Cache Conditionally**) when that module ships a warmer. Warmers call `GetOrLoadAsync` only — they are not a second cache. Same-key `Open` is a no-op and **must not** re-warm.

Data Entity Values pages, Security Group member lists, import/export envelopes, and Translations grid rows remain **Never Cache**. Per-visited Data Entity Settings columns (`de-settings:{guid}`) stay lazy until Settings is opened. Tabs retain `GetOrLoadAsync` as a cold fallback when a segment is missing.

### Dirty State and Page Freeze

Session owns baselines; the active workspace owns the working copy; `EacDirtyStateGuard` remains single-registration. Save updates the baseline from the server response; Discard restores from the baseline when warm. Page Freeze applies to host selection/rebuild warm, residual cold segment fills, and writes; **warm navigation must not freeze**.

### Mandatory Configuration Session Review

Future configuration-heavy BreezeOn applications and modules **must** complete a Configuration Session Review (session key, lifetime, segments, Always/Conditional/Never classification, working copy vs baseline, Dirty State, invalidation matrix, Save/Discard/Import/Export, Page Freeze, rebuild events) before implementation. Outcome may be “no session cache” only with a documented matrix — skipping the review is non-compliant. SSOT: [configuration-session-cache.md](../architecture/app-configuration/configuration-session-cache.md) · [planning-and-development-agents.md](../docs/ai/planning-and-development-agents.md).

## Consequences

- Selecting Application + Business Entity warms Configuration tab baselines once under a single host Page Freeze; subsequent card/tab navigation is session-backed without reload or freeze when warm.
- Future Configuration modules participate by registering an `IEacConfigurationSessionWarmer` in their DI extension — the host must not hardcode a tab list for preload.
- Import sync and selection key changes rebuild the session (full invalidation); rebuild re-runs warmers before mounted working-copy refresh.
- SHARED-UI remains domain-free; promote a generic primitive only if a second product needs it.
- Planning and Development agents treat Configuration Session Review as a peer gate to Dirty State and Page Freeze.

## Related

- [ADR-017](ADR-017-application-configuration-deployment.md) — Application Configuration deployment
- [ADR-019](ADR-019-process-framework-metadata.md) — Process Framework metadata
- [ADR-008](ADR-008-query-driven-data-retrieval.md) — Values remain server-paged (Never Cache)
- [ADR-033](ADR-033-session-and-cache-architecture.md) — Session & Cache Architecture (**Working Data State**, Browser Tab; Topic 9 for product EAC consumption remains unweakened; validation disposition **RECLASSIFY**)
- Architecture: [configuration-session-cache.md](../architecture/app-configuration/configuration-session-cache.md)
