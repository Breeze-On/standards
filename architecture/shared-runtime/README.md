<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: SharedRuntime -->
# Shared runtime ownership

Owner: Architecture

Agent-facing architecture for reusable backend runtime ownership. Decision: [ADR-036](../../decisions/ADR-036-shared-runtime-repository-ownership.md) · [ADR-037](../../decisions/ADR-037-key-vault-consumption-and-authentication-credential-modernization.md). Capability owners: [ownership-matrix.md](ownership-matrix.md). Secret catalog: [secret-catalog.md](secret-catalog.md).

Approved ADRs govern architectural decisions. This tree and the ownership matrix **reflect** those ADRs. They do **not** outrank them. If an ADR and this matrix conflict: identify the contradiction, resolve it through STANDARDS governance, and update the affected authoritative documents together. Never silently select one over the other.

Existing implementation code is evidence of current behavior, not automatic authorization for architectural deviations.

Keep these four labels distinct:

| Label | Meaning |
| --- | --- |
| **Approved architecture** | Governing ADR decision (architecture owner + approved target owner) |
| **Current implementation** | What ships today |
| **Target implementation** | Approved owner after the assigned future topic |
| **Planned future capability** | Not implemented; do not treat as shipped |

## Current implementation

- STANDARDS owns architecture, contracts, and ADRs. STANDARDS does not host C# runtime.
- `breezeon-system-runtime` / `BreezeOn.Runtime` is the approved reusable backend runtime repository and library. Topic 2 implements Key Vault retrieval, process-local secret cache, refresh/freshness, system-assigned Managed Identity helpers, and hosted confidential-client credential acquisition ([ADR-037](../../decisions/ADR-037-key-vault-consumption-and-authentication-credential-modernization.md), [secret-catalog.md](secret-catalog.md)). Authentication, authorization, Graph, SQL Identity, Page Scope, discovery, and HTTP capabilities are not yet migrated into runtime.
- SHARED-UI `BreezeOn.UI` currently ships UI chrome **and** backend runtime (OIDC/cookie helpers, Identity SQL services, Graph, authorization services, Page Scope store, smoke TestAuth). Hosts register those APIs. `AddBreezeOnUI` registers UI only.
- ENGINE owns Process Runtime, Client SDK, `Global` SQL, and ENGINE-specific SQL. Process Runtime is not a `BreezeOn.Runtime` capability.
- Identity / Security / System **DDL** is owned by EAC ([ADR-031](../../decisions/ADR-031-schema-ownership-and-current-model-ssot.md)).
- Data-owning hosts currently duplicate SqlClient Azure `SetProvider` registration.
- Key Vault exists in the Customer Environment. Runtime can retrieve and cache classified secrets. Applications have not yet switched to runtime consumption (Topic 3).
- ENGINE `/api/v1` is currently anonymous.

## Approved target

- Reusable backend runtime implementations belong in `BreezeOn.Runtime`.
- SHARED-UI keeps presentation, login/logout navigation, UI-specific session/browser behavior, and Page Scope navigation integration.
- ENGINE keeps Process Runtime and ENGINE-specific SQL.
- Applications keep page catalogs, business SQL, and host composition.
- After Topic 3, SHARED-UI depends on runtime contracts. Runtime never depends on UI.

## Dependency direction

```text
standards          (docs only; no ProjectReference)

runtime            (no refs to UI, PE, ENGINE host, apps, infra code)
   ^
UI --------------- refs runtime     (chrome injects runtime contracts)
   ^
apps / ENGINE host refs UI + runtime (+ PE Client/library where required)
PE library/Client  refs neither UI nor runtime today
                   Topic 5: Client MAY ref BreezeOn.Runtime for HTTP/MI helpers
                   Client MUST NOT ref BreezeOn.UI
Gallery            refs UI; after Topic 3 UI may ref runtime
                   Gallery host still does not register SQL/auth/KV
                   unless Topic 2 explicitly requires it
infra              no app ProjectReference
```

Prohibited: runtime → UI/PE/apps; UI → PE/ENGINE; ProcessEngine library → UI or runtime; PE Client → UI; runtime ↔ UI cycle; a second application copy of a runtime capability.

## Migration sequencing

Topic 1 does not migrate application code.

| Topic | Owns |
| --- | --- |
| **1** | ADR, matrix, AI routing, runtime foundation. No capability migration. |
| **2** | Key Vault consumption and authentication modernization **in runtime**. |
| **3** | Align EAC, ENGINE, SHARED-UI/Gallery, INV, and QCR with Topic 1 **and** Topic 2. |
| **4** | Centralize SQL MI registration and cold-start handling in runtime. |
| **5** | HTTP resilience, discovery, ENGINE `/api/v1` authentication. PE Client may reference runtime. |
| **6** | Enforcement checkers against this matrix. |

Do not pull Topic 4–5 capabilities into Topic 3. Do not postpone Topic 1 application migration past Topic 3.

## Topic 3 five-application checklist

Topic 3 is mandatory. All five are required:

- EAC (`breezeon-system-admin-eac`)
- ENGINE (`breezeon-system-process-engine` host `BreezeOn.Engine`)
- SHARED-UI / Gallery (`breezeon-system-shared-ui`)
- INV (`breezeon-corp-fin-inv`)
- QCR (`breezeon-busops-const-qcr`)

Each in-scope host or shared library must:

- Adopt approved shared runtime dependencies from Topics 1–2
- Complete applicable capability migrations
- Remove superseded implementations and temporary wrappers
- Preserve existing application behavior
- Validate against this matrix and Topic 1/2 contracts
- Update AI-friendly routing; do not copy runtime contracts into product docs

Per-application:

- **EAC, ENGINE, INV, QCR:** consume runtime authentication, authorization, Identity/Graph services as extracted, and Topic 2 KV/auth modernization. Keep current SQL MI `SetProvider` until Topic 4 unless Topic 2 already required a runtime SQL-options dependency that does not itself implement Topic 4 cold-start centralization.
- **SHARED-UI library:** depend on runtime contracts; stop owning migrated backend implementations; keep presentation.
- **Gallery:** remain UI-only for SQL/auth unless Topic 2 explicitly requires Gallery secret/MI consumption. Gallery stays in the five-application set.

Topic 3 must **not** implement Topic 4 SQL MI centralization / ENGINE Process SQL cold starts, or Topic 5 HTTP resilience, discovery, ENGINE JWT, or PE Client runtime HTTP helpers.

Completion: no application in the five-application set remains on a superseded Topic 1/2 implementation. Future applications consume the same runtime contracts.

## Later-topic gates

- Topic 3 application alignment to Topic 2 runtime Key Vault and credential APIs
- ENGINE App Registration audience (INFRA-DOC-014)
- NuGet vs ProjectReference
- SQL MI centralization (Topic 4)
- Service discovery and HTTP resilience (Topic 5)
- Enforcement checkers (Topic 6)

Do not reopen Customer Environment isolation, infrastructure naming, or mandatory System-Assigned Managed Identity.

## Enforcement ownership (Topic 1 assigns; Topic 6 implements)

- Architecture compliance rules: STANDARDS
- Azure MI/KV RBAC at provision: infrastructure
- Runtime library contract tests: `breezeon-system-runtime`
- UI contract tests: SHARED-UI
- Process Runtime contract tests: Process Engine
- Consumer CI wiring: each application repo
- Human review: STANDARDS architecture authority

GitHub Free: fail closed for naming/docs checks as already documented; merge-required protection remains Deferred. Do not claim merge-block enforcement that is not implemented.
