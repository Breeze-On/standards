<!-- Classification: DEC; Scope: platform; Domain: Engineering; Capability: AdrProcess -->
# ADR-001: Multi-repository model

Status: Amended

Shared reusable backend runtime ownership is amended by [ADR-036](ADR-036-shared-runtime-repository-ownership.md): approved target implementations live in `breezeon-system-runtime` (`BreezeOn.Runtime`). Current shipped authentication and related backend services remain in SHARED-UI until a later migration topic.

## Context

Breeze On builds multiple purpose-built products and shared concerns (administration, shared UI, organization standards). Combining unrelated products into a single application repository would blur ownership, release cadence, and documentation boundaries. The organization already operates separate GitHub repositories under `Breeze-On` for standards, the administration app, the shared UI library, and the org profile.

## Decision

Use a **multi-repository** model: one repository per application or shared concern. Do not merge unrelated products into a single application repository. Cross-cutting conventions live in `Breeze-On/standards`; product and library repos stay thin and link to `standards`. Repository names are **lowercase kebab-case** ([naming.md](../docs/naming.md) § Repositories).

## Consequences

- Clear ownership and boundaries per repository (e.g. EAC vs Shared UI vs `standards`).
- **Interim cross-repo consumption of SHARED-UI (current reality):** product apps use a **sibling repository checkout** and a **`ProjectReference`** to `breezeon-system-shared-ui` sources (local/GitHub folder still `breezeon-system-shared-ui` until rename); CI typically checks out the **unpinned default branch HEAD**. This is **not** a NuGet/versioned package graph yet. Package versioning, pinning, and compatibility policy are **Future Validation** at application #2 kickoff — see [application-model.md](../docs/application-model.md) § Cross-repo consumption.
- Documentation and ADRs for org-wide decisions belong in `standards`; product `README_AI` remains repo-specific.
- Agents must respect repository boundaries and not add unrelated domains into an existing product repo.
- Every BreezeOn application **must consume** `BreezeOn.UI` (shell, `Bo*`, login/logout navigation, page catalog) — mandatory, not optional ([application-model.md](../docs/application-model.md) § Platform consumption requirements).
- Approved target for reusable backend runtime is `BreezeOn.Runtime` ([ADR-036](ADR-036-shared-runtime-repository-ownership.md)). Until Topic 3 migration ships, authenticated hosts still consume the **current** SHARED-UI authentication and authorization framework. Applications must not independently redesign those capabilities.
- Process Runtime remains in `breezeon-system-process-engine`. `BreezeOn.Runtime` must not absorb Process Runtime contracts or ENGINE-specific SQL.
