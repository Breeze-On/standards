<!-- Classification: DEC; Scope: platform; Domain: Engineering; Capability: AdrProcess -->
# ADR-036: Shared runtime repository ownership

Status: Accepted

## Context

BreezeOn reusable backend runtime currently lives mainly inside `breezeon-system-shared-ui` (`BreezeOn.UI`), mixed with UI chrome in one Razor assembly. Hosts duplicate SQL Managed Identity registration. Process Runtime remains ENGINE-owned. Topic 2 implements Key Vault consumption, secret caching, hosted confidential-client credential acquisition, and non-SQL Managed Identity helpers in `BreezeOn.Runtime` ([ADR-037](ADR-037-key-vault-consumption-and-authentication-credential-modernization.md)). Service discovery and HTTP resilience remain later topics. Application hosts have not yet switched.

[ADR-001](ADR-001-multi-repository-model.md), [ADR-004](ADR-004-breezeon-ui-abstraction-layer.md), and [ADR-009](ADR-009-entra-oidc-cookie-authentication.md) currently assign authentication implementation to SHARED-UI. That shipped ownership conflicts with the approved dedicated runtime repository. The contradiction is resolved here and in those ADRs in the same change set. The ownership matrix must not silently override an ADR.

Infrastructure naming, Customer Environment isolation, and mandatory System-Assigned Managed Identity remain unchanged ([ADR-035](ADR-035-customer-environment-architecture.md)).

## Decision

- STANDARDS owns cross-application runtime **architecture and contracts**.
- Repository **`breezeon-system-runtime`** and library/namespace **`BreezeOn.Runtime`** own reusable backend runtime **implementations**.
- Application repositories own application-specific business behavior.
- SHARED-UI remains the owner of UI components, presentation, login/logout **navigation**, UI-specific session and browser behavior, and Page Scope **navigation** integration.
- ENGINE remains the owner of process orchestration, Process Runtime contracts and Client SDK, and ENGINE-specific business and SQL behavior. Process Runtime is **not** moved into `breezeon-system-runtime`.
- Shared capabilities have **one** implementation owner and are reused. Product applications must not fork a second copy.
- Dependency direction is acyclic: `BreezeOn.Runtime` references neither UI nor Process Engine. UI may reference runtime. Applications and the ENGINE host compose UI + runtime (and Process Engine where required). PE Client **may** reference `BreezeOn.Runtime` in a later topic and **must never** depend on `BreezeOn.UI`.
- Page Scope store implementation is approved to move to runtime later. Migration must preserve [ADR-033](ADR-033-session-and-cache-architecture.md) lifecycle, scope, invalidation, and behavioral contracts.
- Until a later migration topic ships, **current implementation** of authentication, backend authorization, Graph, Identity SQL services, and related backend remains SHARED-UI. Approved **target** owner is `BreezeOn.Runtime`. Permanent current-reality docs must show both and must not claim the move already happened.
- Consumption remains sibling `ProjectReference` in the interim ([ADR-001](ADR-001-multi-repository-model.md)). NuGet vs ProjectReference is not decided here.
- Topic 1 establishes this ownership, the runtime repository **foundation** (solution, class library, tests, thin `README_AI.md`, basic CI), the ownership matrix, and AI routing. Topic 1 does **not** migrate runtime capabilities.
- Topic 2 implements Key Vault consumption, secret cache, hosted confidential-client credential acquisition, and system-assigned Managed Identity helpers in `BreezeOn.Runtime`. Topic 2 does **not** rewire application hosts.
- Application alignment with this ownership and with Topic 2 Key Vault / authentication modernization is **Topic 3** and covers EAC, ENGINE, SHARED-UI/Gallery, INV, and QCR.

Approved migration boundaries, the ownership matrix, and later-topic sequencing live in [`architecture/shared-runtime/`](../architecture/shared-runtime/README.md).

## Consequences

- Agents treat SHARED-UI as the **current** shipped auth/backend-runtime owner and `BreezeOn.Runtime` as the **approved target** until migration ships.
- ADR-001, ADR-004, ADR-009, ADR-010, ADR-013, ADR-014, and ADR-034 are amended in this change set so they do not remain in silent conflict with this ADR.
- UI → runtime reference becomes mandatory after extraction. Runtime → UI is forbidden.
- Transitional SHARED-UI forwarding wrappers are not a second implementation and must not survive Topic 3.
- Gallery must remain able to build without registering SQL, authentication, or Key Vault unless a later topic explicitly requires Gallery secret/MI consumption.
- Existing implementation code is evidence of current behavior, not automatic authorization for architectural deviations.
- Changing this ownership requires updating this ADR (or superseding it) and the shared-runtime architecture / matrix in the same change set.
