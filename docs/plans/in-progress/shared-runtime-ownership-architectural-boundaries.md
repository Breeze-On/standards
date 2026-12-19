<!-- Classification: AN; Scope: platform; Domain: Engineering; Capability: PlanningDevelopmentAgents -->

# Shared Runtime Ownership and Architectural Boundaries

**Status:** Planning finalized. Approved ownership, foundation, governance, and Topic 3 rules. No code, authoritative docs, Azure, or GitHub changes in this planning task.
**Repository:** STANDARDS
**Supersedes in this plan:** the prior recommendation to place new non-UI runtime code inside `breezeon-system-shared-ui`.

This is the Topic 1 plan. Repository creation is authorized for the **subsequent Topic 1 implementation task**, not this planning task.

Topic 1 implementation establishes ownership architecture, runtime-repo foundation, ADR, matrix, AI routing, enforcement ownership, and a migration roadmap. It does **not** migrate runtime capabilities and does **not** implement Key Vault consumption, authentication modernization, SQL centralization, service discovery, or HTTP resilience. Application alignment with Topic 1 ownership decisions and Topic 2 modernization is Topic 3 and covers EAC, ENGINE, SHARED-UI/Gallery, INV, and QCR.

---

## 0. Decision classes

- **Approved (do not reopen):** STANDARDS owns cross-application runtime architecture and contracts. Application repos own application-specific business behavior. Shared capabilities have one implementation owner and are reused. Repository `breezeon-system-runtime` and library/namespace `BreezeOn.Runtime` own reusable backend runtime implementations. Migration boundaries in §4 are approved. UI may reference runtime. PE Client may reference `BreezeOn.Runtime` in Topic 5 and must never depend on `BreezeOn.UI`. Page Scope migration must preserve ADR-033. Topic 1 implementation is authorized to create the runtime GitHub repository foundation. Topic 3 aligns all five applications with Topic 1 and Topic 2. Approved ADRs govern architectural decisions. Infrastructure naming, Customer Environment isolation, and mandatory System-Assigned Managed Identity remain unchanged ([ADR-035](decisions/ADR-035-customer-environment-architecture.md), infra [infrastructure-identity.md](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/architecture/infrastructure-identity.md)).
- **Evidence-backed findings:** current owners, coupling inside `BreezeOn.UI`, host duplication, absent capabilities, ADR conflicts, and documentation contradictions.
- **Still unresolved / later-topic decisions:** KV secret classification and consumption mechanism; Graph credential mode; ENGINE App Registration audience; NuGet vs ProjectReference; exact Topic 2 credential details. These are not Topic 1 reopenings of ownership.
- **Future implementation (not Topic 1):** Topics 2–6 code and the actual capability migrations. Topic 1 application migration is **not** deferred indefinitely; Topic 3 owns that alignment.

The dedicated runtime repository is approved. Feasibility costs are listed in §10 and are not grounds to revert ownership of new backend runtime to SHARED-UI.

---

## 1. Current-state findings (repository evidence)

### 1.1 Repository map (implemented)

Local clones present: `standards`, `breezeon-system-infrastructure`, `breezeon-system-shared-ui`, `breezeon-system-admin-eac`, `breezeon-system-process-engine`, `breezeon-corp-fin-inv`, `breezeon-busops-const-qcr`.

`breezeon-system-runtime` does **not** exist locally. `breezeon-system-deployment` does **not** exist locally or on GitHub; infra marks it Planned.

Current compile graph is acyclic:

- Apps and ENGINE host → `BreezeOn.UI`
- INV/QCR → `BreezeOn.ProcessEngine` + `BreezeOn.ProcessEngine.Client`
- `BreezeOn.UI`, ProcessEngine, and Client have **no** outbound ProjectReference
- Gallery → `BreezeOn.UI` only; no auth/SQL

### 1.2 What each repo owns today

- **STANDARDS:** docs, architecture, ADRs, current hosted procedure. No runtime libraries.
- **Infrastructure:** Azure estate, naming, provisioning, CE isolation, System-Assigned MI, Key Vault resource + RBAC. No C# runtime. Empty KV; Secrets User grants; injects `AUTHENTICATION__AUTHORITY`/`CLIENTID` and data-owning `SQLAzureConnection`. Does not inject vault URI, KV references, client secret, or sibling URLs. KV secret classification Deferred.
- **SHARED-UI:** one Razor assembly `BreezeOn.UI` mixes UI chrome with backend runtime. `AddBreezeOnUI` registers UI only and does **not** register authentication ([ServiceCollectionExtensions.cs](https://github.com/Breeze-On/breezeon-system-shared-ui/blob/main/src/BreezeOn.UI/Extensions/ServiceCollectionExtensions.cs)). Hosts separately call `AddBreezeOnAuthentication`, `AddBreezeOnSqlIdentityConnection`, `AddBreezeOnAuthorization`, `AddBreezeOnApplicationAccess`, `MapBreezeOnAuthentication`. Does not own Identity/Security DDL ([ADR-031](decisions/ADR-031-schema-ownership-and-current-model-ssot.md)). Gallery is chrome-only.
- **EAC:** EAC host; Identity/Security/System DDL; registry; AE/PF/DE/Variables. Deploys PE Global SQL. No ENGINE HTTP.
- **Process Engine repo:** library, Client, deployed `BreezeOn.Engine`. Owns `Global` and Process Runtime HTTP. Client is the only inter-app `HttpClient`. `/api/v1` is `AllowAnonymous`. `EngineAuthExtensions` is claimed in docs and absent in code.
- **INV / QCR:** product hosts. INV is Process Runtime reference.
- **Gallery:** fifth Topic 08 App Service; `dataOwning: false`.

### 1.3 SHARED-UI backend vs presentation (do not move whole components)

`BreezeOn.UI.csproj` is `Microsoft.NET.Sdk.Razor` and currently carries both backend packages (`Azure.Identity`, OpenIdConnect, SqlClient, Graph) and Fluent.

**Backend runtime already inside SHARED-UI (no Razor/Fluent dependency):**

- Identity SQL: `SqlIdentityDirectory`, session gate, user/onboarding queries, people-picker SQL, photo SQL store
- Graph: `MsGraphDirectoryClient` (`ClientSecretCredential`), `SqlDirectorySynchronizer`
- SQL: `SqlIdentityConnectionFactory`, warmup hosted service, `BoDiagnosticSqlAuthenticationProvider`
- AuthZ: `SqlBoAuthorizationService`, `SqlSecurityGroupQueries`, page catalog types
- AE/DE/process-initiation SQL: `SqlBoApplicationAccessBootstrap`, `SqlBoDataEntityLookupQueries`, `SqlBoProcessInitiationRules`
- Options: `BoAuthenticationOptions`
- Smoke TestAuth handler/guard
- Page Scope store used by session gate and AuthZ
- Auth-flow and SQL/MI token diagnostics

**Presentation / UI (stay SHARED-UI):**

- `Bo*` chrome, Fluent, theme/locale/cards-table cookies, freeze, validation UX
- `BoAuthorizeRouteView`, `RedirectToLogin`, `BoAccessDenied`, `BoProfileMenu`, `BoPeoplePicker`, `BoAvatar`, `BoApplicationContextGate`, `BoContextSelection`, Process History presentation
- Gallery fallbacks: `UnauthenticatedBoCurrentUser`, `NullBoUserProfilePhotoService`

**Host/UI glue (split, do not move as one blob):**

- Cookie/OIDC registration and `/Account/*` endpoints: ASP.NET host runtime, not Blazor chrome. **Approved to move to runtime** in the appropriate future topic. UI keeps login/logout navigation.
- `BoCurrentUser`: `IHttpContextAccessor`; consumed by chrome and AE bootstrap. Contract can live in runtime; UI injects it.
- Cookie `OnValidatePrincipal` calls session gate and AuthZ invalidate.
- `BoApplicationContextResolver` / `BoApplicationContextNavigation`: server logic plus `NavigationManager`. Navigation stays UI; bootstrap SQL is backend.
- `AddBreezeOnApplicationAccess` currently registers SQL services **and** Blazor-facing navigation/error state.
- `AddBreezeOnUI` currently registers Page Scope and startup diagnostics because they historically lived in the UI assembly.

UI components do not reference SqlClient, Graph, or Azure.Identity directly. They inject interfaces. A split is feasible **only if** those contracts remain available to UI and runtime does not reference UI.

### 1.4 Host duplication and absences

Duplicated on EAC, INV, QCR, ENGINE `Program.cs`: `Microsoft.Data.SqlClient.Extensions.Azure` + `SetProvider`; local `__FROM_ENV__` substitution; Data Protection application name; Development cookie isolation. [application-model.md](docs/application-model.md) currently assigns MI SqlClient registration to the application repo.

ENGINE has a second SQL factory (`IEngineSqlConnectionFactory`) not covered by Identity warmup.

Absent org-wide: Key Vault client, shared MI credential helper beyond SqlClient, service discovery, HTTP retry/circuit, secret-cache contract, async inter-app communication.

ENGINE `/api/v1` does not use SHARED-UI cookie auth.

### 1.5 Documented intention (not shipped)

Hosted app deploy to CE App Services; KV classification/consumption; hosted auth without client secret; ENGINE MI JWT / App Registration shape (INFRA-DOC-014); NuGet pinning; registry discovery; observability/retry product.

### 1.6 ADR conflict that Topic 1 must record, not silently ignore

Current accepted ADRs assign authentication implementation to SHARED-UI:

- [ADR-001](decisions/ADR-001-multi-repository-model.md): every app must consume `BreezeOn.UI` (shell, `Bo*`, auth, authZ, page catalog)
- [ADR-004](decisions/ADR-004-breezeon-ui-abstraction-layer.md): Shared UI repo owns authentication / Identity services (C#)
- [ADR-009](decisions/ADR-009-entra-oidc-cookie-authentication.md): implementation lives in SHARED-UI `BreezeOn.UI`

The approved runtime-repo direction **conflicts with those current ADRs**. Topic 1 implementation must resolve that through STANDARDS ADR governance: identify the contradiction, amend or supersede the affected ADRs, and update the ownership matrix and related AA docs in the **same change set**. The matrix must not silently override ADR-001/004/009. Until those ADRs are updated, current-reality docs still correctly say SHARED-UI owns the shipped auth framework. Approved target ownership is runtime; current implementation remains SHARED-UI until a later migration topic.

---

## 2. Ownership matrix

The matrix is an agent-facing projection of **approved ADRs** and current implementation evidence. It does **not** outrank ADRs.

If the matrix and an ADR conflict: identify the contradiction, resolve it through STANDARDS ADR/documentation governance, and update the affected authoritative documents together. Never silently select the matrix or the ADR.

Distinguish in every matrix row: approved architecture, current implementation, target implementation, and planned future capability.

Approved architecture is the architecture owner plus the approved target implementation owner. Current implementation is the shipped owner. Target implementation is the approved owner after the assigned future topic. Planned future capabilities are labeled as not implemented.

Columns: Architecture owner / Current implementation owner / Target implementation owner / Consumers / Enforcement owner / Status.

- **Cross-app runtime architecture and contracts:** STANDARDS / STANDARDS docs / STANDARDS / all repos / STANDARDS / Architecture owner unchanged.
- **End-user OIDC + cookie authentication framework:** STANDARDS Identity AA / SHARED-UI `BreezeOn.UI` / **`BreezeOn.Runtime`** / authenticated hosts / STANDARDS + runtime tests after move / **Approved architecture: runtime. Current implementation: SHARED-UI. Target not migrated in Topic 1.**
- **Login/logout navigation and route-gate presentation:** STANDARDS UI + Identity / SHARED-UI Razor / **SHARED-UI** / UI hosts / SHARED-UI / **Approved architecture and current implementation: SHARED-UI; stays**.
- **Backend authorization services and page catalog types:** STANDARDS Authorization AA / SHARED-UI / **`BreezeOn.Runtime`** / hosts + UI route view / STANDARDS + runtime / **Approved architecture: runtime. Current implementation: SHARED-UI. Target not migrated in Topic 1.** EAC keeps Security DDL.
- **Page catalogs, AttributeCode policy, Home/nav visibility composition:** STANDARDS page-security / each application / **application** / that app / app tests / **Approved architecture and current implementation; stays**.
- **Identity/Security/System DDL:** ADR-031 / EAC / **EAC** / all data-owning hosts / EAC schema governance / **Approved architecture and current implementation; stays**.
- **Microsoft Graph directory client, sync, photo SQL store:** STANDARDS ADR-013 / SHARED-UI / **`BreezeOn.Runtime`** / EAC Sync Now + login photo refresh / runtime tests / **Approved architecture: runtime. Current implementation: SHARED-UI. Target not migrated in Topic 1.** Graph credential mode (client secret vs later MI) is Topic 2.
- **People Picker / avatar presentation:** STANDARDS UI / SHARED-UI / **SHARED-UI** / product pages / SHARED-UI / **Approved architecture and current implementation; stays**. SQL queries move with runtime.
- **SQL Identity services, connection factory, warmup, MI token diagnostics, and Managed Identity helpers:** STANDARDS authentication-standard / SHARED-UI / **`BreezeOn.Runtime`** / data-owning hosts / Topic 4 then Topic 6 / **Approved architecture: runtime. Current implementation: SHARED-UI plus duplicated host `SetProvider`.**
- **Hosted SQL MI provider registration (`Extensions.Azure` + `SetProvider`):** STANDARDS hosted-deployment / each data-owning host / **`BreezeOn.Runtime`** (Topic 4) / EAC, ENGINE, INV, QCR / Topic 6 / **Current implementation duplicated. Target approved; Topic 4 implements.**
- **Product/ENGINE business SQL factories and EF:** application or ENGINE / same / **same** / that host / host tests / **Approved architecture and current implementation; stays**. ENGINE Process API factory stays ENGINE; it should consume shared MI registration from runtime after Topic 4.
- **Runtime Azure identity, MI, KV RBAC, CE resources:** infra identity architecture / infrastructure provisioning / **infrastructure** / all App Services / infra ENSURE / **Implemented grants**. Apps do not yet consume KV.
- **Key Vault consumption and secret caching:** STANDARDS future runtime contract; infra owns vault/classification / none / **`BreezeOn.Runtime`** / hosts that need classified secrets / Topic 2 then Topic 6 / **Planned future capability. Not implemented.** Do not build this in SHARED-UI, infra, STANDARDS, EAC, or PE.
- **Managed Identity credential helpers for Azure resources other than SqlClient internals:** infra for identity rules; STANDARDS for app contract / none as a shared helper / **`BreezeOn.Runtime`** / runtime consumers / Topic 2 / **Planned future capability. Not implemented.** System-Assigned MI only.
- **Shared backend configuration and diagnostics:** STANDARDS + infra injection / hosts bind keys; SHARED-UI owns option/diagnostic types / hosts bind; **`BreezeOn.Runtime`** owns shared option and diagnostic types / hosts / Topic 6 / **Current implementation mixed. Target approved.**
- **CE / `infrastructure.json` contracts:** infrastructure / infrastructure + app repos / **same** / apps / infra CI / **Approved architecture and current implementation; stays**.
- **Service discovery:** STANDARDS when designed / none; BaseUrl is static config / **`BreezeOn.Runtime`** for any shared resolver; hosts supply/consume values; PE keeps `ProcessEngine:BaseUrl` contract / PE consumers / Topic 5 / **Planned future capability. Future Validation.**
- **Process orchestration, Process Runtime HTTP, Client SDK, GenerateSequence library, `Global` schema, ENGINE-specific business and SQL behavior:** STANDARDS PE matrix / Process Engine repo / **ENGINE** / INV, QCR, future PE consumers / PE tests / **Approved architecture and current implementation: ENGINE; stays**. Do not move Process Runtime into `breezeon-system-runtime`.
- **ENGINE `/api/v1` authentication:** STANDARDS + infra identity; PE docs recommendation only / ENGINE host anonymous / **ENGINE host**, using runtime MI/JWT helpers when Topic 5 implements them / Client callers / Topic 5 / **Not implemented**.
- **Generic HTTP connection management and resilience:** STANDARDS once approved / none / **`BreezeOn.Runtime`** / PE Client and future HTTP callers / Topic 5–6 / **Planned future capability. Not implemented.** PE Client MAY reference `BreezeOn.Runtime` in Topic 5; must never depend on `BreezeOn.UI`.
- **Future asynchronous communication:** STANDARDS when approved / none / unassigned until a capability exists / none / architectural review / **Not implemented**.
- **UI-specific session and browser behavior, theme/locale cookies, ADR-033 browser scopes:** STANDARDS Session & Cache + UI / SHARED-UI + hosts / **SHARED-UI + hosts** / UI hosts / Session & Cache review / **Approved architecture and current implementation; stays**. Secret caches stay out of ADR-033 storage list and belong to runtime + security SSOTs.
- **Page Scope store implementation:** ADR-033 / SHARED-UI Session / **`BreezeOn.Runtime`** / UI hosts / Session & Cache / **Approved architecture: runtime store. Current implementation: SHARED-UI. Migration must preserve ADR-033 lifecycle, scope, invalidation, and behavioral contracts.**
- **Page Scope navigation integration:** ADR-033 / SHARED-UI router / **SHARED-UI** / UI hosts / Session & Cache / **Approved to remain in SHARED-UI.** UI continues to call `BeginPage`; runtime owns the store after migration.
- **Data Protection application name, Development cookie name isolation:** ADR-012 / each host / **each host** / that host / host review / **Approved architecture and current implementation; stays**.
- **Smoke TestAuth harness:** ADR-034 / SHARED-UI / **`BreezeOn.Runtime`** handler; product tests keep calling it; Gallery remains unauthenticated / product smoke hosts / testing SSOT / **Approved architecture: runtime. Current implementation: SHARED-UI.**
- **AE bootstrap SQL, DE lookup SQL, process-initiation config SQL:** STANDARDS AE/DE / SHARED-UI / **`BreezeOn.Runtime`** / INV, QCR, EAC pages / runtime + UI tests / **Approved architecture: runtime. Current implementation: SHARED-UI.** AE gate/selection UI stays SHARED-UI. EAC keeps System SPs.
- **Shared runtime validation and compliance:** STANDARDS / partial infra naming + `infrastructure.json` CI / STANDARDS rules; runtime/PE/UI/infra checkers / all consumer repos / Topic 6 / **Partial**.

Interactive Graph remains client-secret until Topic 2 decides otherwise.

---

## 3. Repository boundaries and dependency architecture

### 3.1 Intended responsibilities

- **STANDARDS:** authoritative architecture, contracts, ADRs, ownership matrix, AI routing. No executable runtime.
- **`breezeon-system-runtime` / `BreezeOn.Runtime`:** approved reusable backend runtime implementations. No Blazor components, no Fluent, no product business logic, no Process Runtime contracts, no Azure provisioning.
- **SHARED-UI:** UI components, presentation behavior, login/logout navigation, UI-specific session and browser behavior, Page Scope navigation integration, Gallery. Consumes runtime contracts. Does not remain the long-term owner of backend runtime.
- **ENGINE / Process Engine repo:** process orchestration, Process Runtime contracts and Client SDK, ENGINE-specific business and SQL behavior, ENGINE host. Host composes UI + runtime. Libraries stay free of UI.
- **Infrastructure:** Azure resources, identities, permissions, provisioning, naming. No app runtime code.
- **Application repositories:** business logic, page catalogs, business SQL, host composition, product deploy metadata.
- **EAC:** platform SQL definitions and administration product. Not the shared runtime library owner.

### 3.2 Allowed dependency direction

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

### 3.3 Prohibited dependencies

- runtime → UI, PE, ENGINE host, or any application
- UI → PE or ENGINE
- ProcessEngine library → UI or runtime
- PE Client → UI
- runtime ↔ UI cycle
- apps implementing a second copy of a runtime capability
- STANDARDS or infrastructure hosting C# app runtime

### 3.4 Consumption model

Keep sibling `ProjectReference` as the interim model, matching ADR-001. Do not invent NuGet in Topic 1. A new runtime repo adds a sibling checkout for authenticated hosts and CI. After Topic 3, SHARED-UI depends on runtime contracts; Gallery must continue to build without registering SQL, auth, or Key Vault.

### 3.5 Runtime repository foundation (Topic 1 implementation)

This planning task does **not** create the repository.

The subsequent Topic 1 implementation task **is authorized** to create GitHub repository `breezeon-system-runtime` with:

- Minimal .NET solution
- `BreezeOn.Runtime` class library with no UI, PE, ENGINE-host, app, or infra code references
- Test project
- Thin `README_AI.md` pointing to STANDARDS
- Basic CI validation

No runtime capability implementations or migrations in that foundation.

---

## 4. Approved migration boundaries

Do not migrate runtime capabilities during Topic 1. Do not move entire folders blindly. These boundaries are approved.

### 4.1 Move to `breezeon-system-runtime` / `BreezeOn.Runtime` during the appropriate future topics

- Authentication/OIDC host services
- Backend authorization services
- Microsoft Graph integration
- SQL Identity services and Managed Identity helpers
- Page Scope store implementation, preserving ADR-033 lifecycle, scope, invalidation, and behavioral contracts
- Shared backend configuration and diagnostics
- Related backend already identified as inseparable from those services: Identity SQL directory/queries/people-picker SQL/photo store, session gate, Smoke TestAuth handler, AE/DE/process-initiation SQL
- **New** Topic 2 capabilities: KV consumption, secret cache, MI credential helpers used by authentication modernization
- **New** Topic 5 capabilities: generic HTTP resilience, optional discovery resolver
- Topic 4 remains owner of SQL MI provider centralization, warmup relocation if not already required by auth extraction, and ENGINE Process SQL cold-start handling

### 4.2 Remain in SHARED-UI

- UI components and presentation behavior
- Login/logout navigation
- UI-specific session and browser behavior
- Page Scope navigation integration
- Auth/AE presentation: route view, access denied, profile menu, people picker, avatar, AE gate/selection/error UI, AE navigation
- Theme, locale, branding, freeze, validation UX, Process History presentation
- Gallery host and unauthenticated fallbacks
- UI public API docs for `Bo*`

During transition, SHARED-UI may keep **thin forwarding registration wrappers** that call runtime. Wrappers are not a second implementation. Topic 3 must delete them after EAC, ENGINE, INV, QCR, and SHARED-UI/Gallery consume the approved runtime contracts. Wrappers must not survive Topic 3.

### 4.3 Remain with ENGINE

- Process orchestration
- Process Runtime contracts and Client SDK
- ENGINE-specific business and SQL behavior
- `BreezeOn.ProcessEngine`, ENGINE host, `Global` SQL
- `/api/v1`
- ENGINE Process SQL factory (consume runtime MI registration later)
- Hosted ENGINE JWT validation stays an ENGINE host concern, using runtime helpers

### 4.4 Remain application-specific

- Page catalogs, AttributeCode policies, PageAccess helpers
- EF/business SQL, `{UniqueCode}` schema
- Data Protection app name, Development cookie names
- Branding, localization resources
- Host pipeline order, deploy metadata, `ProcessEngine:BaseUrl` values
- EAC admin pages that call Graph sync (they consume runtime; they do not own Graph)

### 4.5 Compatibility risks

- ADR-001/004/009 currently require consuming auth from `BreezeOn.UI`
- Namespaces today are `BreezeOn.UI.*`; hosts, smoke tests, and EAC `LocalDirectoryBootstrap` bind those types
- UI will not compile if runtime interfaces disappear without UI referencing runtime
- `InternalsVisibleTo` auth tests live in `BreezeOn.UI.Tests`
- Product UI Smoke Layer 1 factories stub Identity SQL via SHARED-UI auth types
- CI deploy workflows currently checkout SHARED-UI (and PE for INV/QCR); runtime adds another sibling
- Gallery must not be forced onto auth/SQL/KV
- Dual implementation during transition would violate “one implementation owner”

### 4.6 Tests required to preserve behavior (when migrations run, not Topic 1)

- Existing SHARED-UI auth/SQL/cookie/session-gate/MI diagnostic/smoke-guard tests move with the code
- Add missing coverage before moving untested slices: Graph client, people-picker SQL, AuthZ SQL, AE SQL bootstrap, photo SQL, directory sync
- Product UI Smoke Layer 1 suites for EAC, INV, QCR, ENGINE must stay green
- Gallery Layer 1 remains unauthenticated and must not gain a runtime requirement
- Host startup tests: MI provider registration still happens before first SQL open
- PE Client tests remain independent of UI
- Page Scope migration tests must prove ADR-033 lifecycle, scope, invalidation, and navigation-clear behavior are unchanged

---

## 5. Migration sequencing across Topics 2–5

Topic 1 does not migrate application code. Topic 1 application migration is **not** deferred indefinitely. Topic 3 is the mandatory application-alignment topic for both Topic 1 ownership/migration decisions and Topic 2 Key Vault/authentication modernization.

**Topic 1 — ownership foundation**

- ADR + matrix + AI routing
- Create `breezeon-system-runtime` foundation: minimal solution, `BreezeOn.Runtime` class library, test project, thin README_AI pointing to STANDARDS, basic CI validation
- No capability implementations or migrations
- Current implementation owners remain SHARED-UI / hosts / ENGINE until Topics 2–3
- Topic 1 must leave an explicit Topic 3 migration checklist; it must not leave application rewiring as an open-ended later cleanup

**Topic 2 — Key Vault consumption and authentication modernization**

- Implement new KV/MI secret consumption **in runtime**, never in SHARED-UI
- Implement authentication modernization **in runtime**, including extraction of the authentication/Graph/options framework when Topic 2 changes how hosts obtain secrets
- If Topic 2 changes credential mode, runtime is the only implementation
- Do not leave a SHARED-UI KV or modernized-auth fork
- Topic 2 delivers the shared implementations. Topic 3 aligns applications to them. Topic 2 must not leave five divergent host integrations as the lasting state

**Topic 3 — align all five applications with Topic 1 and Topic 2**

Topic 3 covers **both**:

- Topic 1 shared runtime ownership and migration decisions
- Topic 2 Key Vault consumption and authentication modernization

Topic 3 applications, all required:

- EAC (`breezeon-system-admin-eac`)
- ENGINE (`breezeon-system-process-engine` host `BreezeOn.Engine`)
- SHARED-UI / Gallery (`breezeon-system-shared-ui`)
- INV (`breezeon-corp-fin-inv`)
- QCR (`breezeon-busops-const-qcr`)

Topic 3 required work for each in-scope application or shared host:

- Adopt approved shared runtime dependencies from Topics 1–2
- Complete applicable capability migrations
- Remove superseded implementations and temporary wrappers, including SHARED-UI backend copies and host-local auth/KV forks
- Preserve existing application behavior
- Validate all five applications against the STANDARDS ownership matrix and Topic 1/2 contracts
- Update AI-friendly routing and documentation; do not copy runtime contracts into product docs
- Keep UI Smoke Layer 1 and existing auth/session behavior green for authenticated hosts

Per-application Topic 3 duties:

- **EAC, ENGINE, INV, QCR:** consume runtime authentication, authorization, Identity/Graph services as extracted, and Topic 2 KV/auth modernization. Stop calling superseded SHARED-UI backend APIs once wrappers are removed. Continue current SQL MI `SetProvider` registration until Topic 4 unless Topic 2 already required a runtime SQL-options dependency that does not itself implement Topic 4 cold-start centralization.
- **SHARED-UI library:** depend on runtime contracts; stop owning migrated backend implementations; keep presentation components.
- **Gallery:** remain UI-only for SQL/auth unless Topic 2 explicitly requires Gallery secret/MI consumption. Topic 3 still covers Gallery: it must build against the post-migration SHARED-UI → runtime split, must not regain a backend runtime fork, and must not be skipped from the five-application alignment set.

Topic 3 must **not** prematurely implement Topic 4–5 capabilities:

- Topic 4 remains owner of centralized SQL MI provider registration, Identity warmup relocation if still SHARED-UI after Topic 3, ENGINE Process SQL cold starts, and removal of duplicated host `SetProvider`
- Topic 5 remains owner of HTTP resilience, service discovery, ENGINE hosted JWT/`/api/v1` authentication, and PE Client runtime HTTP helpers
- Topic 3 hosts may keep current SQL MI registration and current PE Client HTTP behavior until those topics

Topic 3 completion rule: no application in the five-application set remains on a superseded Topic 1/2 implementation. Future applications must consume the same runtime contracts; they must not copy EAC/INV/QCR host-local leftovers.

**Topic 4 — SQL MI connectivity and cold starts**

- Move remaining Identity factory/warmup/MI diagnostics and host `SetProvider` behind runtime if Topic 3 left them in place
- Cover ENGINE Process API SQL cold start, not only Identity warmup
- Hosts stop duplicating SqlClient Azure registration
- Do not change `breezeon_app` grant model without separate approval
- Do not reopen Topic 3 auth/KV alignment except to consume the Topic 4 SQL APIs

**Topic 5 — inter-app communication, discovery, caching**

- PE keeps Client contract and ENGINE endpoints
- Runtime owns generic HTTP handler/resilience and any shared discovery helper
- PE Client MAY reference `BreezeOn.Runtime`; must never depend on `BreezeOn.UI`
- ENGINE host wires hosted JWT using runtime MI helpers
- Any cache requires ADR-033 Session & Cache review; product EAC query-result caches remain forbidden
- Topic 5 aligns INV/QCR/ENGINE Client callers after the HTTP contract exists; it does not redo Topic 3 auth/KV alignment

**Topic 6 — enforcement** implements checkers against the matrix, including Topic 3 alignment evidence for current and future applications. Not designed here.

Recommended extraction order: Topic 2 implements runtime auth/KV; Topic 3 rewires all five applications and deletes superseded implementations; Topic 4 then centralizes SQL MI/cold start; Topic 5 then adds HTTP/discovery/ENGINE API auth. Do not pull Topic 4–5 work forward into Topic 3. Do not postpone Topic 1 application migration past Topic 3.

---

## 6. Topic 1 implementation scope

After plan approval and Build Locally:

1. This plan is already persisted under `docs/plans/in-progress/`.
2. Add ADR for shared runtime repository ownership. Amend/supersede ADR-001, ADR-004, ADR-009 (and ADR-014/034 as needed) so auth implementation owner can change later without silent contradiction. Current-reality AA must still say SHARED-UI owns **shipped** auth until migration happens.
3. Add `architecture/shared-runtime/README.md` + `ownership-matrix.md` that reflect approved ADRs and label **approved architecture, current implementation, target implementation, and planned future capabilities**.
4. Update STANDARDS routing: README_AI, `docs/ai/README.md`, architecture index, landscape/naming established-repo tables. Include QCR, ENGINE host, infrastructure, and runtime as approved target repo. Do not claim runtime code exists until the foundation ships.
5. Correct owner-wrong contradictions that would mis-route Topics 2–6 (Identity DDL = EAC; PE host vs library; SHARED-UI currently owns shipped auth; runtime is target owner).
6. Thin-link consumer README_AI only where routing would miss the matrix.
7. Create GitHub repository `breezeon-system-runtime` with minimal .NET solution, `BreezeOn.Runtime` class library, test project, thin `README_AI.md` pointing to STANDARDS, and basic CI validation. This planning task does not create it; the subsequent implementation task is authorized to do so.
8. Foundation must contain no runtime capability implementations or migrations. No KV, auth move, SQL centralization, discovery, or HTTP resilience.
9. Regenerate AI catalog when catalog-eligible docs change.
10. Record the Topic 3 five-application migration checklist in the ownership matrix / Topic 1 closeout notes so Topic 3 cannot treat application alignment as optional.
11. Knowledge-transfer and close the plan per lifecycle rules.

Out of scope for Topic 1: migrating SHARED-UI code; host `Program.cs` rewires; KV client; ENGINE JWT; Topic 6 checkers; Azure changes. Those application migrations are Topic 3, not an unbounded later task. Topic 1 CI is limited to basic validation on the new runtime repo foundation.

Session & Cache Architecture Review for Topic 1: **N/A — no new state/cache.** Later Page Scope migration must preserve ADR-033 lifecycle, scope, invalidation, and behavioral contracts and must include Session & Cache review. Secret storage remains under security/hosting SSOTs.

UX / UI BD / Configuration Session: not triggered for Topic 1.

---

## 7. Documentation authority, AI discovery, and enforcement

### 7.0 Documentation authority

Approved ADRs govern architectural decisions.

The ownership matrix must reflect approved ADRs. It must not silently override them.

If an ADR and the ownership matrix conflict:

- Identify the contradiction
- Resolve it through established STANDARDS governance
- Update the affected authoritative documents together
- Never silently select one over the other

Existing implementation code is evidence of current behavior, not automatic authorization for architectural deviations.

Preserve the distinction between approved architecture, current implementation, target implementation, and planned future capabilities.

[documentation.md](docs/documentation.md) current-behavior precedence still uses owning-repo code as evidence of what exists today. That does not authorize leaving code that contradicts an approved ADR. When implementation and approved architecture diverge, record current implementation honestly and schedule the governed correction; do not rewrite architecture to match an unauthorized deviation.

### 7.1 Discovery path

1. STANDARDS `docs/ai/README.md`
2. Catalog Domain → SharedRuntime / Authentication / Hosting / ProcessEngine
3. `architecture/shared-runtime/ownership-matrix.md`
4. Deep SSOT (Identity, hosted-deployment, PE ownership matrix, infra identity)
5. Implementation repo public API only after the owner is identified

Runtime repo README_AI stays thin and points at STANDARDS. Product README_AI files link; they do not copy contracts. Infra README_AI remains the infra AI index.

For **architectural decisions**, approved ADRs govern. For **current shipped behavior**, owning-repo code/SQL is evidence. STANDARDS AA, including the ownership matrix, must stay aligned with approved ADRs. Deviations require an approved `docs/deviations/` entry. Plans and README_AI never override ADRs or AA.

Until migration ships, agents must treat SHARED-UI as **current** auth implementation owner and `BreezeOn.Runtime` as **approved target**. The matrix must show both. Permanent docs must not claim the move already happened. Topic 1 implementation must update ADR-001/004/009 and the matrix together so they do not remain in conflict.

### 7.2 Enforcement ownership

Topic 1 assigns owners. Topic 6 implements. Reuse infra consumer-CI pattern. GitHub Free: fail closed; merge-required protection Deferred.

- Architecture compliance rules: STANDARDS
- Azure MI/KV RBAC at provision: infrastructure
- Runtime library contract tests: `breezeon-system-runtime` after it exists
- UI contract tests: SHARED-UI
- Process Runtime contract tests: Process Engine
- Consumer CI wiring: each application repo
- Human review: STANDARDS architecture authority

Later automatic checks: hosts consume runtime auth/SQL APIs; no product OIDC fork; no second warmup; PE consumers use Client+library; naming + `infrastructure.json`; prohibited User-Assigned MI / hosted SQL passwords; after Topic 2 no host-local KV client; after Topic 3 no superseded SHARED-UI backend implementation and no Topic 3-expired forwarding wrapper.

Future applications inherit the Topic 3 aligned contracts. Bootstrap/checklist enforcement must require runtime consumption for Topic 1/2 capabilities once those migrations have shipped. Topic 6 owns the checkers; Topic 1 assigns that requirement.

Architectural review, not CI: new caches; ENGINE audience; new repos; MI/CE deviations; KV vs App Service settings (needs superseding ADR).

---

## 8. Confirmed gaps and contradictions

Topic 1 implementation should fix only contradictions that would send Topics 2–6 agents to the wrong owner.

- ADR-001/004/009 vs approved runtime-repo target
- Identity/Security DDL: ADR-031 = EAC; several STANDARDS AA pages still say SHARED-UI
- Landscape/ecosystem omit QCR; landscape App Service count stale vs [environments.md](docs/environments.md)
- PE kind library vs shipped ENGINE host
- `application-model.md` Must consume `BreezeOn.UI` including auth; MI registration assigned to apps
- Identity README still lists SHARED-UI `sql/identity/`
- Authorization README still lists SHARED-UI as Security DDL owner
- ENGINE MI docs claim `EngineAuthExtensions`; `/api/v1` anonymous
- Hosted client secret required by STANDARDS; infra refuses to write it; KV grant unused
- `documentation.md` / catalog repository lists incomplete
- ENGINE second SQL factory not warmed
- PE Client has no auth, timeout, or retry

Do not reopen CE isolation, naming, or System-Assigned MI.

---

## 9. Dependencies and decisions needed for Topics 2–6

**From Topic 1**

- `breezeon-system-runtime` / `BreezeOn.Runtime` is the approved backend implementation owner
- SHARED-UI is UI/presentation owner
- ENGINE keeps Process Runtime, Client SDK, and ENGINE-specific SQL
- PE Client may reference `BreezeOn.Runtime` in Topic 5 and must never depend on `BreezeOn.UI`
- Five Topic 3 applications = EAC, ENGINE, SHARED-UI/Gallery, INV, QCR
- Topic 3 aligns those five with **both** Topic 1 runtime ownership/migration decisions **and** Topic 2 KV/auth modernization
- Gallery must remain able to run without SQL/auth/KV unless Topic 2 proves otherwise; Gallery is still in the Topic 3 alignment set
- Topic 1 application migration is not deferred past Topic 3

**Topic 2:** KV classification; superseding ADR if secrets leave App Service settings; SDK vs App Service references; vault URI injection; Graph credential mode; deliver shared runtime implementations for KV and authentication modernization.

**Topic 3:** align all five applications to Topic 1 + Topic 2; adopt approved runtime dependencies; complete applicable capability migrations; remove superseded implementations and temporary wrappers; preserve existing application behavior; validate all five applications; update AI routing and documentation; do not implement Topic 4–5 capabilities; no per-app stacks.

**Topic 4:** centralize SQL MI registration in runtime; ENGINE Process SQL cold start. Do not use Topic 4 as a substitute for Topic 3 auth/KV alignment.

**Topic 5:** INFRA-DOC-014 ENGINE audience; discovery design; PE Client may reference runtime; ADR-033 for caches.

**Topic 6:** checkers against this matrix; no merge-block claims on GitHub Free.

---

## 10. Risks, unresolved decisions, and acceptance criteria

### 10.1 Risks (feasibility, not a revert)

- High-risk live auth migration; must be sequenced and test-gated
- UI → runtime reference is mandatory after extraction; reverse reference is forbidden
- Extra sibling checkout / Dual-Host local layout
- ADR lag: agents will follow current ADRs until Topic 1 implementation updates them
- GitHub repo create is authorized for Topic 1 implementation, not for this planning task
- Transitional wrappers could become permanent duplicates if Topic 3 does not delete them
- Deferring Topic 1 application migration past Topic 3 would leave five hosts on mixed owners
- Moving Page Scope without the Razor router and cookie defaults would split ADR-033 behavior

### 10.2 Remaining later-topic decisions

Approved and closed for Topic 1: `BreezeOn.Runtime` name; migration boundaries; PE Client may reference runtime in Topic 5 and never UI; Topic 1 implementation is authorized to create the runtime repo; Topic 3 aligns all five applications with Topic 1 and Topic 2.

Still later-topic, not Topic 1 reopenings:

- Keep ProjectReference; do not decide NuGet in Topic 1
- KV classification, consumption mechanism, vault URI injection
- Graph credential mode
- ENGINE App Registration audience (INFRA-DOC-014)

### 10.3 Acceptance criteria

Planning revision is acceptable when:

- Existing plan updated in place; no V2
- Dedicated runtime repo and `BreezeOn.Runtime` treated as approved
- Migration slices distinguish runtime / SHARED-UI / ENGINE / apps
- Dependency direction prohibits cycles; PE Client never depends on UI
- Topic 1 planning does not create the GitHub repository
- Topic 1 scope excludes capability implementation and code migration
- ADR authority and conflict-resolution rules are explicit; matrix does not override ADRs
- Topic 3 is explicitly required to align all five applications with Topic 1 and Topic 2
- Topic 1 application migration is not deferred indefinitely
- Topics 4–5 capabilities are not pulled into Topic 3
- One authoritative implementation per capability, including future applications
- Infra MI/CE/naming decisions unchanged
- No implementation occurred

Topic 1 implementation (later) is acceptable when:

- ADR + matrix agree and label approved architecture, current implementation, target implementation, and planned future capabilities
- ADRs that currently assign auth to SHARED-UI are amended or explicitly superseded in the same change set as the matrix
- No silent ADR/matrix conflict remains
- Routing/catalog/landscape point agents at the matrix
- `breezeon-system-runtime` exists with solution, `BreezeOn.Runtime`, tests, thin README_AI, and basic CI, and contains foundation only
- Topic 3 checklist exists for EAC, ENGINE, SHARED-UI/Gallery, INV, and QCR
- Permanent docs do not claim migrations or Topic 2–6 capabilities as shipped
- Plan closed per lifecycle rules
