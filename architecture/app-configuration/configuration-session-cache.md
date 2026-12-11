<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: AppConfiguration -->
# Application Configuration — Configuration Session Cache

Owner: Architecture / EAC

Circuit-scoped **EAC Working Data State** for Application Configuration (baselines + dirty working copies). Decision: [ADR-020](../../decisions/ADR-020-configuration-session-cache.md). Product implementation: breezeon-system-admin-eac `EacConfigurationSession`.

**Session & Cache mapping:** **Working Data State** under Browser Tab Scope — EAC’s own workspace (baselines + dirty working copies). **Not** a Topic 9 waiver for product apps (INV/QCR/future) to cache EAC-managed query data ([state-categories.md](../session-and-cache/state-categories.md)). Primary classification is **not** “cache”; do not invent a Configuration Workspace State category ([cache-governance.md](../session-and-cache/cache-governance.md) § Architecture Validation Outcomes · [ADR-033](../../decisions/ADR-033-session-and-cache-architecture.md)).

## What exists

When the user selects **Application + Business Entity** on `/app-configuration`, the host opens an **Application Configuration Session** keyed by `(ApplicationGUID, ApplicationEnabledGUID)`.

- After a **new-key** `Open` (and after Import `Rebuild`), the host runs DI-discovered **`IEacConfigurationSessionWarmer`** implementations **sequentially** under one Page Freeze. Each warmer fills that module’s tab-readiness **baseline** segments via `GetOrLoadAsync` only.
- Same-key `Open` is a no-op: baselines stay warm and warmers **must not** re-run.
- Tabs still call `GetOrLoadAsync` on activation as a cold fallback; warm navigation **consumes** baselines (no backend reload, no Page Freeze).
- Tabs own **working copies**; Dirty State remains the single-active-workspace guard (`EacDirtyStateGuard`).
- Session **rebuilds** on selection key change, reset, Import sync apply, auth/permission loss, route leave / circuit drop.

This is **not** Redis, ASP.NET session, `IMemoryCache`, or a SHARED-UI domain cache.

### Selection-time warmers

| Rule | Requirement |
| --- | --- |
| Discovery | One `IEacConfigurationSessionWarmer` per Configuration module, registered in that module’s `AddEac*` DI extension; host injects `IEnumerable<IEacConfigurationSessionWarmer>` — **no hardcoded tab list** |
| Fill primitive | `EacConfigurationSession.GetOrLoadAsync` only (single-flight + generation fence) |
| Scope | **Cache Always** tab-initial baselines; plus **Cache Conditionally** first-viewport pages required for instant first activation of inactive tabs (PF DDL maps; Translations Values first page). Warmers must cover first paint of each module’s default workspace. |
| Tab activation | When required segments are warm for the current session key, tabs/workspaces **must bind without Page Freeze** — including first activation after mounting inactive (`IsActive` false → true). Do not treat “context/app local field never initialized while inactive” as cold hydrate when the session baselines are already warm. |
| Exclusions | Remaining **Never Cache** surfaces (arbitrary Values pages, Changesets, member lists, envelopes); per-visited `de-settings:{guid}`; UI activation side effects (dirty-guard ownership, toggles, observers, people-picker working-copy hydration) |
| Concurrency | Sequential warmer execution only (shared scoped `ApplicationDbContext`) |
| Rebuild | After `Rebuild()`, host re-runs warmers before mounted working-copy refresh |

## Segment classification (current)

| Classification | Examples |
| --- | --- |
| Cache Always | PF Roles / Steps / Options rows; PF metadata columns; Security Group definitions; Data Entity definitions; Data Entity Settings columns (per visited entity); **Variables definitions** (`variables-definitions`); **Variables values** for the session context (`variables-values:{ApplicationEnabledGUID}`) — current implemented behavior; CanManage flags; **Translations enabled languages** (`translations-languages:{ApplicationEnabledGUID}`) |
| Cache Conditionally | People-picker label map; **Process Framework DDL option maps** (`pf-ddl-options:{ApplicationEnabledGUID}`); **Translations Values first viewport** (`translations-values-first-page:{ApplicationEnabledGUID}`) — selection-time warm only so inactive-tab first open binds without freeze; VisibleContexts (page-level) |
| Never Cache | Data Entity Values pages / Changesets (beyond any first-viewport warm); Security Group member lists; Import/Export envelopes; locale strings; **Translations grid pages after the first viewport / Changesets / Excel envelopes** |

Shipped App Configuration modules represented above: Data Entities, Process Framework, Variables, Security Groups, Translations.

## Invalidation (summary)

| Action | Effect |
| --- | --- |
| Application or Business Entity selected / Reset | New key → `Open` clears baselines then selection-time warmers; same key → `Open` no-op (no re-warm); incomplete / Reset → `Close` |
| Import sync apply | `Rebuild()` then selection-time warmers then mounted module working-copy refresh |
| Export | No refresh |
| Catalog Save | Partial — update that segment baseline (+ dependents) |
| Catalog Discard | None — restore working copy from baseline |
| PF Settings Save | Update metadata baseline; invalidate PF entity segments and the context PF DDL option map |
| Variables definitions / values Save | Update `variables-definitions` / `variables-values:{guid}` baselines; **invalidate** `translations-languages:{guid}` (stats depend on Variable TEXT) |
| PF Settings / entity Save (metadata values, labels) | Update PF baselines; **invalidate** `translations-languages:{guid}` |
| Data Entity definition / Values Save | Update definitions when applicable; Values remain Never Cache; **invalidate** `pf-ddl-options:{guid}` and `translations-languages:{guid}` (DE row Code/Description options and stats) |
| Translations language add/reorder/delete | Invalidate `translations-languages:{guid}` (+ dependents when purge affects PF/Variables) |
| Translations Value Save / Excel import apply | Invalidate translation dependents (Variables values, PF metadata/entity segments, languages stats) |
| Warm tab / card navigation | None |
| Page refresh / new circuit | New session |

Full matrix: EAC plan history / product behavior must stay aligned with this document when modules change.

## Dirty State

- Baseline ownership: session segments
- Working copy ownership: active tab / workspace
- Save → persist → `SetBaseline` from response → clear dirty
- Discard (catalogs) → clone baseline → working copy (no server round-trip when warm)
- Discard (Values) → clear Changeset + reload server page (Never Cache)

## Page Freeze

| Situation | Freeze |
| --- | --- |
| Host selection / rebuild warmer pass (new key or after `Rebuild`) | MUST (single host freeze) |
| Residual cold segment hydrate (fallback when a segment is still cold) | MUST |
| Save / import / export / sync | MUST |
| Warm tab/card navigation | MUST NOT |
| Same-key `Open` (no warmer pass) | MUST NOT re-warm; brief host freeze only if the host still renders selection chrome |
| Discard from warm baseline | MUST NOT |

## Configuration Session Review (mandatory)

For every future **configuration-heavy** BreezeOn application or module, Planning Agents **must** complete a Configuration Session Review before implementation — peer to Dirty State and Page Freeze. Document:

- Session Key · Session Lifetime · Cache Segments
- Cache Classification (Always / Conditionally / Never)
- Working Copy vs Baseline ownership · Dirty State interaction
- Cache Invalidation Matrix
- Save · Discard · Import · Export behavior
- Page Freeze interaction · Session rebuild events

Governing question: **What should be cached, what should not be cached, and when must cache be invalidated?**

Outcome may be “no session cache” only when the matrix and Never Cache rationale are documented. Skipping the review is non-compliant.

SSOT for agent gates: [planning-and-development-agents.md](../../docs/ai/planning-and-development-agents.md).

## Related

- [app-configuration README](README.md)
- [dirty-state.md](../../docs/ui/patterns/dirty-state.md)
- [overlays.md](../../docs/ui/shell/overlays.md) (Page Freeze)
- [ADR-008](../../decisions/ADR-008-query-driven-data-retrieval.md) (Values Never Cache)
- [Session & Cache Architecture](../session-and-cache/README.md) · [ADR-033](../../decisions/ADR-033-session-and-cache-architecture.md)
