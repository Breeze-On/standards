<!-- Classification: DEC; Scope: platform; Domain: Engineering; Capability: AdrProcess -->
# ADR-004: BreezeOn.UI abstraction layer

Status: Amended

Backend runtime implementation ownership is amended by [ADR-036](ADR-036-shared-runtime-repository-ownership.md). SHARED-UI remains the UI contract owner. Current shipped authentication / Identity C# services remain in SHARED-UI until migration. Approved target owner for those backend services is `BreezeOn.Runtime`.

## Context

Multiple Breeze On Blazor applications need consistent branding, layout, and controls. Building each app directly on Fluent UI Blazor would couple product pages to a third-party component surface and make a future UI-stack change costly. The organization maintains `Breeze-On/breezeon-system-shared-ui` with a public `BreezeOn.UI` API (`Bo*` components) implemented on Fluent UI Blazor internally (Option B+).

## Decision

- **`BreezeOn.UI`** is the permanent public UI contract for the ecosystem (`Bo*` components, tokens, `AddBreezeOnUI`, theme/providers).
- **Fluent UI Blazor** is an **internal** implementation detail of `BreezeOn.UI`. Product application pages must not import or use `Microsoft.FluentUI.*` types.
- Shared UI capabilities are added or evolved through `BreezeOn.UI` and documented under [`docs/ui/`](../docs/ui/overview.md) (entry: [overview.md](../docs/ui/overview.md)).
- The Shared UI repository owns the library, gallery, UI presentation, login/logout **navigation**, and UI-specific session/browser behavior — not product business domains or a hosted database. **Identity and Security T-SQL DDL** are owned by **breezeon-system-admin-eac** under `sql/current_model/` ([ADR-031](ADR-031-schema-ownership-and-current-model-ssot.md)).
- **Current implementation:** SHARED-UI still ships authentication / Identity C# services. **Approved target:** those backend services move to `BreezeOn.Runtime` in a later topic ([ADR-036](ADR-036-shared-runtime-repository-ownership.md)). End-user auth: [ADR-009](ADR-009-entra-oidc-cookie-authentication.md), [ADR-010](ADR-010-platform-identity-schema.md).
- After extraction, `BreezeOn.UI` may reference `BreezeOn.Runtime`. Runtime must not reference UI.

## Consequences

- Product apps depend on `BreezeOn.UI`; Fluent can be upgraded or replaced behind `Bo*` without rewriting feature pages.
- Gallery in `breezeon-system-shared-ui` exercises components locally without a database.
- STANDARDS `docs/ui/` must stay current when `Bo*` components ship (modular docs; update the UI index when structure grows).
- Agents must not expose Fluent types in public APIs or reverse-depend Shared UI on application repos.
- Agents must not treat SHARED-UI as the long-term owner of backend runtime, and must not claim the runtime migration has already shipped.
