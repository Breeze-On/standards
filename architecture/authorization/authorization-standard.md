<!-- Classification: AA; Scope: platform; Domain: Security; Capability: Authorization -->
# Authorization standard

Owner: Architecture

## Model

Platform authorization is based on **Security Groups** stored in `Security.Groups` / `Security.GroupsMembers`. Membership is keyed by **`UserGUID`** ([identity-schema-standard.md](../identity-and-authentication/identity-schema-standard.md)).

### Group Codes and ownership boundary

**Platform** owns the `Security` schema (DDL: EAC), evaluation/mutation APIs (**current:** SHARED-UI; **approved target:** `BreezeOn.Runtime`), and the seed group `GLOBAL-SYSTEM-ADMINISTRATORS`.

**EAC** owns object-administrator naming and lifecycle for Applications, Business Entities, and Application Enabled (`APP_*` / `BUSENT_*` / `APPENA_*`), plus App Config Security Groups (`APPSG_*`). Other products are **not** required to adopt those Codes. Multi-app reuse of object-owned groups is undefined ([ADR-015](../../decisions/ADR-015-object-owned-administrator-groups.md); Future Validation).

| Code / pattern | Purpose | Category | Naming owner |
| --- | --- | --- | --- |
| `GLOBAL-SYSTEM-ADMINISTRATORS` | Users Security, Sync Now, platform admin surfaces | Automatically created (`IsManuallyCreated = 0`) | Platform |
| `APP_{UniqueCode}` | Application administrator group (one per Application) | Automatically created | EAC |
| `BUSENT_{Code}` | Business Entity administrator group (one per Business Entity) | Automatically created | EAC |
| `APPENA_{UniqueCode}_{BusinessEntityCode}` | Application Enabled administrator group (lifecycle; App Configuration selector visibility Path C; not used by Applications/BE page filters) | Automatically created | EAC |
| `APPSG_{…}` | EAC Application Configuration Security Group (linked via `EACSecurityGroups`) | **Configuration-owned** (`IsManuallyCreated = 0`); reserved Code prefix; deleted only with App Config | EAC |
| `EACSG_{…}` | Legacy reserved prefix (collision defense only) | Reserved | EAC (legacy) |
| (user-chosen) | Operator-created groups via Groups UI | Manually created | Product / operator |

**Do not confuse** platform `Security.Groups` administration (Users → Groups) with **App Config Security Groups** (`EACSecurityGroups` / `APPSG_*` under Application Configuration). The latter is an EAC business capability that still stores membership rows in `Security.GroupsMembers` but does **not** replace platform Groups administration ([eac-authorization-matrix.md](../applications/eac-authorization-matrix.md), EAC `db-model.md`).

**Automatically created / configuration-owned groups** use `Security.Groups.IsManuallyCreated = 0`. They cannot be deleted from the Groups UI/API. Object-owned admin groups (`APP_*` / `BUSENT_*` / `APPENA_*`) are deleted only with their Application / Business Entity / Application Enabled; **`GLOBAL-SYSTEM-ADMINISTRATORS` is never deleted**. **APPSG** is configuration-owned (`IsManuallyCreated = 0`) and follows **delete-with-config**: removing the `EACSecurityGroups` row (Save, sync, or Application Context delete) also removes linked memberships and the APPSG group. Code and Name are immutable via Groups UI for `IsManuallyCreated = 0` groups; Description/Metadata remain GSA-editable there. Manually created groups (`IsManuallyCreated = 1`) may be deleted by GSA. **Exceptions — APPSG via App Config:** (1) App Config may rewrite `Security.Groups.Code` when AttributeCode changes and may set portable **Name**; (2) Application Administrators may mutate APPSG membership **interactively and via bulk** (same `EnsureCanManageContextAsync` grant as members portability). Ownership is assigned explicitly on create (`CreateGroupAsync(..., isManuallyCreated: …)`); it is not inferred from reserved-Code allowance. Object-scoped Application / Business Entity / Application Enabled ownership: [ADR-015](../../decisions/ADR-015-object-owned-administrator-groups.md), [eac-authorization-matrix.md](../applications/eac-authorization-matrix.md). APPENA membership does not affect Applications/BE page filters; it contributes to Application Configuration context selector visibility (Path C) only.

## `IBoAuthorizationService`

**Current implementation:** SHARED-UI owns **`IBoAuthorizationService`** for **Code-based** membership and **page catalog** evaluation. **Approved target:** `BreezeOn.Runtime`. Products must not invent parallel helpers for those concerns.

| Capability | Behavior |
| --- | --- |
| Resolve group Codes for a `UserGUID` | SQL read held in **Page Scope** via `IBoPageScopeRuntimeState` (seeded at Page Initialization / first check; cleared on navigation; no process/Application Scope / cross-tab TTL cache; privileged writes re-query Database via `InvalidateUser`) — [cache-governance.md](../session-and-cache/cache-governance.md) § Architecture Validation Outcomes |
| `IsInGroupAsync` | Membership test by Code |
| `CanAccessPageAsync` / `CanAccessRouteAsync` | Page catalog `RequiredGroupCodes` vs membership (empty ⇒ any authenticated; **unknown catalog key/route ⇒ deny**, subject to longest-prefix route inheritance — [page-security-standard.md](page-security-standard.md)) |
| `EnsureInGroupAsync` | Privileged-write guard: invalidate cache, require group, throw `BoAuthorizationDeniedException` if denied |
| Invalidation | `InvalidateUser(UserGUID)` after membership add/remove |

### Dual evaluation paths (current)

| Path | Mechanism | Consistency |
| --- | --- | --- |
| Page security / Code membership | `IBoAuthorizationService` | Page Scope authz state; `InvalidateUser` clears Page Scope projection on the circuit |
| Object-admin data security (Application / Business Entity `GroupGUID`) | Product data-layer membership checks (e.g. EAC `EnsureCanManageObjectAsync` / SQL `IsMemberAsync` by `GroupGUID`) | Immediate SQL read — **not** the Code Page Scope projection |

Passing page security does not imply unrestricted data access. A platform GroupGUID evaluation API on SHARED-UI is **not** shipped (Future Validation).

### Application Context Bootstrap (consumer apps)

SHARED-UI **`IBoApplicationAccessBootstrap`** loads EAC Application Enabled facts and AttributeCode memberships for a product `ApplicationUniqueCode` ([app-context/](../app-context/README.md), [ADR-022](../../decisions/ADR-022-consumer-application-context-bootstrap.md)). It is **not** a second authorization system and must not replace `IBoAuthorizationService` for Code/route/catalog evaluation.

Product AttributeCode page policy (for example INV `ADMIN` / `INITIATE` / `REPORT`) consumes bootstrap facts after AE resolution. Missing configured AttributeCodes for a required policy set is a **configuration Error**; missing membership in configured groups is **Access Denied**. AttributeCodes are unique per Application Enabled context (`UQ_EACSecurityGroups_ApplicationEnabled_AttributeCode`).

**Visibility parity:** Home cards and left-nav destinations that depend on AttributeCode policy **must** use the same Allow outcome as page entry. Do **not** show a Home card or nav link for a destination the user cannot enter. SSOT: [page-security-standard.md](page-security-standard.md) § Visibility parity.

## Service-boundary read authorization

Page composition, hidden controls, selector filtering, and route authorization are **not** data-access controls. An application service or DataService that reads grant-scoped data **must enforce the applicable grant again at the service boundary** before querying or returning data.

For EAC Application Configuration, every DataService read must require one of:

- membership in the grant-driven **`VisibleContexts`** projection for the requested Application or Application Enabled context;
- Application object-administrator membership for the owning Application; or
- Global System Administrator access.

Application-scoped reads may succeed when any `VisibleContexts` row belongs to that Application. Context-scoped reads require the requested `ApplicationEnabledGUID` itself to be visible. A caller-controlled GUID must never bypass these checks merely because the App Configuration page previously filtered its selectors.

This is the secure-default pattern for future BreezeOn applications: **enforce authorization at the service boundary and use page composition only as an additional UX layer**. The equivalent grant model may differ by product, but route or component visibility alone is never sufficient.

## Privileged writes (defense in depth)

### Convention-based mutation APIs (accepted)

SHARED-UI **`IBoSecurityGroupQueries`** mutation methods (`CreateGroupAsync`, `UpdateGroupAsync`, `DeleteGroupAsync`, `AddMemberAsync`, `RemoveMemberAsync`, …) **do not** take an actor or enforce group membership. **Authorization enforcement is the responsibility of consuming applications.** Products must call `EnsureInGroupAsync` (or an equivalent product check) **before** invoking those APIs. This is an accepted platform design ([ADR-014](../../decisions/ADR-014-platform-authorization.md)) — SHARED-UI will **not** add actor-based enforcement to these APIs.

### Default platform rule

Navigation / route checks (`BoAuthorizeRouteView`, nav filtering) are **necessary but not sufficient** for security-sensitive mutations. Before Sync Now, security-group create/update, membership add/remove on automatically created groups (`GLOBAL-SYSTEM-ADMINISTRATORS`, `APP_*` / `BUSENT_*` / `APPENA_*`), Application/Business Entity create/delete, Application Enabled mutations, and Entity Types mutations, products must call **`EnsureInGroupAsync`** for the actor `UserGUID` and **`GLOBAL-SYSTEM-ADMINISTRATORS`**.

### Named EAC exception — App Config APPSG membership

EAC Application Configuration allows an **Application administrator** (`APP_*` / `EnsureCanManageContextAsync`) to add/remove members on **APPSG-linked** `Security.Groups` for that Application Enabled context — **both interactively** (Manage Members dialog) **and via bulk** members import/export (`P_POST_EACSecurityGroupMembersBulk`). Those paths do **not** use `EnsureInGroupAsync(…, GLOBAL-SYSTEM-ADMINISTRATORS)`. This is a **named exception** to the GSA-only Groups UI/API membership default; capability detail: [eac-authorization-matrix.md](../applications/eac-authorization-matrix.md), [data-portability.md](../../docs/data-portability.md).

Object metadata edits (Application / Business Entity allowed business fields) require GSA **or** membership in that object’s admin `GroupGUID` (product data-layer check)—not a substitute for inventing parallel page-security helpers. Business Entity metadata edits also succeed when the actor is a member of an **ancestor** entity’s admin group (descendant `CanManage` inheritance). Type, Parent, enablement relationships, and security assignments remain GSA-only. Capability detail: [eac-authorization-matrix.md](../applications/eac-authorization-matrix.md); architecture: [ADR-015](../../decisions/ADR-015-object-owned-administrator-groups.md).

Do **not** call `EnsureInGroupAsync` on every render or read path. Do **not** invent parallel product-local helpers for **Code-based page** evaluation outside `IBoAuthorizationService`.

### Last-GSA membership removal (coverage)

SHARED-UI `RemoveMemberAsync` rejects removing a membership when the target is an **enabled** user and they are the **last enabled** `GLOBAL-SYSTEM-ADMINISTRATORS` member (sequential in-app remove path). This is **not** a complete lockout-prevention system:

- Concurrent removals of two GSAs are not serialized.
- Directory sync / soft-disable can set the last GSA user’s `IsEnabled = 0` without this guard.
- Operator recovery: [Customer Onboarding Master Flow](../../runbooks/customer-onboarding-master-flow.md) Recovery appendix (break-glass / re-bootstrap).

## Evaluation

Load memberships by `UserGUID` (login and/or first check), hold Codes in **Page Scope** (`IBoPageScopeRuntimeState`), evaluate page access in memory for the active page. Process TTL Code caches are **removed**. Privileged-write paths re-query Database after `InvalidateUser` — [cache-governance.md](../session-and-cache/cache-governance.md) § Architecture Validation Outcomes.

**Startup placement:** Platform **Code / route** authorization runs at **router-time navigation** (`BoAuthorizeRouteView`); AE-dependent AttributeCode authorization runs **post-AE** at Page Initialization. That ordering is intentional — [application-startup-flow.md](../session-and-cache/application-startup-flow.md) · [ADR-033](../../decisions/ADR-033-session-and-cache-architecture.md). Login-time warm and service-boundary re-checks remain allowed under this standard.

## Membership changes and authorization state

When a user is added to or removed from a Security Group (for example via EAC **Manage Members**):

1. The membership row is **persisted immediately** to `Security.GroupsMembers`.
2. Invalidation runs through `IBoAuthorizationService.InvalidateUser` (and AE bootstrap `Invalidate` when registered) for the affected `UserGUID` so the next check on that circuit reloads from SQL.
3. **Existing authenticated sessions are not forcibly terminated.** Cookie/session validity is separate from authorization membership (session revocation follows Identity session-gate rules, not membership edits).
4. On the same circuit / Page Scope, permission changes take effect on the next evaluation after `InvalidateUser` (or on the next navigation when Page Scope reseeds).
5. Cross-server runtime replication of Page Scope state is not approved ([ADR-033](../../decisions/ADR-033-session-and-cache-architecture.md)); other circuits reseed from Database on their next page entry or invalidate event.
6. APPSG Code rewrites (AttributeCode sync) do not call `InvalidateUser` for all members; affected circuits reseed on next Page Scope boundary (APPSG Codes are not used in page catalogs today).

## Page vs data security

| Concern | Owner | Where |
| --- | --- | --- |
| Page security | Platform (`IBoAuthorizationService` + page catalog) | Nav, Home, route, Access Denied |
| Data security | Product / domain | Service-boundary read gates, stored procedures, retrieval contracts, EF filters, GroupGUID membership checks |

Passing page security does not imply unrestricted data access.

## Related

- [Security schema standard](security-schema-standard.md)
- [Page security standard](page-security-standard.md)
- [EAC authorization matrix](../applications/eac-authorization-matrix.md)
- [ADR-014](../../decisions/ADR-014-platform-authorization.md)
- [ADR-015](../../decisions/ADR-015-object-owned-administrator-groups.md)
