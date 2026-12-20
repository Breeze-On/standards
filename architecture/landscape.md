<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: Applications -->
# Architecture — Ecosystem landscape

Owner: Architecture

High-level map of the **implemented** Breeze On ecosystem: repositories, dependency position, hosting, and data relationships as they exist today.

Current-reality only. For org identity and the repository table, see [ecosystem.md](ecosystem.md). For EAC and security detail, see [eac.md](eac.md) and [security.md](security.md).

## Organization

| | |
| --- | --- |
| Display name | Breeze On |
| GitHub org | [`Breeze-On`](https://github.com/Breeze-On) |
| Governance SSOT | [`standards`](https://github.com/Breeze-On/standards) (`docs/` · `architecture/` · `decisions/`) |
| Org profile | [`.github`](https://github.com/Breeze-On/.github) → `profile/README.md` |

```text
                    Breeze-On (GitHub org)
                              |
          +-------------------+-------------------+
          |                   |                   |
     standards            .github          Product / platform
   (SSOT: how we          (profile           repositories
    work, what exists,     README)
    why decisions)
```

## Repositories and boundaries (current)

| Repository | Kind | Owns |
| --- | --- | --- |
| [`standards`](https://github.com/Breeze-On/standards) | Org standards | Conventions, current architecture descriptions, ADRs |
| [.github](https://github.com/Breeze-On/.github) | Org profile | Vision / mission / ecosystem messaging only |
| [`breezeon-system-admin-eac`](https://github.com/Breeze-On/breezeon-system-admin-eac) | Application | EAC Blazor app (no ASP.NET Core Identity), business schema, local SQL sandbox, DEV deploy |
| [`breezeon-corp-fin-inv`](https://github.com/Breeze-On/breezeon-corp-fin-inv) | Application | INV (Invoice Approval Request) thin product host — AuthN/AuthZ + IA shell pages; UniqueCode `BREEZEON-CORP-FIN-INV` |
| [`breezeon-system-shared-ui`](https://github.com/Breeze-On/breezeon-system-shared-ui) | Shared library (mandatory for apps) | `BreezeOn.UI`: UI framework (`Bo*` / shell) + **current** authentication and authorization services + login/logout navigation + local component gallery. Identity/Security **DDL** is EAC, not SHARED-UI |
| [`breezeon-system-runtime`](https://github.com/Breeze-On/breezeon-system-runtime) | Shared library (approved backend runtime) | `BreezeOn.Runtime`: approved reusable backend runtime owner. Topic 2 implements Key Vault consumption, secret cache, and hosted confidential-client credential acquisition. Authentication, Graph, SQL Identity, and later capabilities are not migrated yet ([ADR-036](../decisions/ADR-036-shared-runtime-repository-ownership.md), [ADR-037](../decisions/ADR-037-key-vault-consumption-and-authentication-credential-modernization.md)) |
| [`breezeon-system-process-engine`](https://github.com/Breeze-On/breezeon-system-process-engine) | Platform application + libraries | Host `BreezeOn.Engine` (Process Runtime HTTP + admin UI). Libraries: `BreezeOn.ProcessEngine` and `BreezeOn.ProcessEngine.Client`. Owns entire `Global` schema (including `P_GET_ProcessTable`), token/context, Process Metadata resolution, Request Number formatter semantics, CreateProcess (includes initiation history), shared GenerateSequence implementation. Consumer owns GenerateSequence when/whether/triggers only — no sequence counter under `Global` |
| [`breezeon-system-infrastructure`](https://github.com/Breeze-On/breezeon-system-infrastructure) | Platform architecture | Authoritative owner for Azure infrastructure architecture, deployment architecture, infrastructure identity architecture, and infrastructure automation architecture ([README_AI.md](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/README_AI.md); [ADR-035](../decisions/ADR-035-customer-environment-architecture.md)) |
| [`breezeon-busops-const-qcr`](https://github.com/Breeze-On/breezeon-busops-const-qcr) | Application | QCR (Quality Construction Report) product host — UniqueCode `BREEZEON-BUSOPS-CONST-QCR`. **Not** the Process Runtime or Status Report reference; INV is the Process Runtime reference |

**Boundary rules in force today**

- One repository per application or shared concern ([ADR-001](../decisions/ADR-001-multi-repository-model.md)). Repository names: [naming.md](../docs/naming.md) § Repositories.
- Product repos stay thin and **link** to `standards`; they do not redefine org-wide rules.
- `breezeon-system-shared-ui` does not own EAC business domains, workflows, or business databases. Identity/Security SQL **definitions** are EAC ([ADR-031](../decisions/ADR-031-schema-ownership-and-current-model-ssot.md)). SHARED-UI **currently** owns auth/authZ runtime services; approved target is `BreezeOn.Runtime` ([ADR-036](../decisions/ADR-036-shared-runtime-repository-ownership.md)). EAC-named reserved group Code prefixes (`APP_*` / `BUSENT_*` / `APPENA_*` / `APPSG_*`) are EAC naming on the shared schema ([ADR-014](../decisions/ADR-014-platform-authorization.md), [ADR-015](../decisions/ADR-015-object-owned-administrator-groups.md)).
- Ownership matrix: [shared-runtime/ownership-matrix.md](shared-runtime/ownership-matrix.md). The matrix reflects ADRs and does not outrank them.
- EAC does not own the design-system implementation.
- Schema **`Global`** (container and all objects, including Process Runtime and `Global.P_GET_ProcessTable`) is **owned by Process Engine** ([ADR-031](../decisions/ADR-031-schema-ownership-and-current-model-ssot.md) · [ADR-028](../decisions/ADR-028-process-runtime-ownership-process-engine.md)). EAC local reset **deploys** the PE pack and must not author Global DDL. There is no sequence counter. Product apps (INV is the reference) own `{UniqueCode}.Process` **extension** tables (including required Sequence\* columns), decide when/whether/triggers for GenerateSequence, and invoke the shared platform implementation. They consume platform `ProcessGUID` via PE `CreateProcess` ([ADR-024](../decisions/ADR-024-platform-process-root.md) · [ownership-matrix.md](process-runtime/ownership-matrix.md) · [generate-sequence-capability.md](process-runtime/generate-sequence-capability.md)).
- Process Engine is consumed via sibling **`ProjectReference`** (interim, same model as SHARED-UI) — [ADR-026](../decisions/ADR-026-process-engine-and-metadata-framework.md) · [process-engine](process-engine/README.md). PE is **not** a workflow engine in Current Implementation.

```text
  standards  <---- link / follow ----  breezeon-system-admin-eac
      ^                                    |
      |                                    | ProjectReference → BreezeOn.UI
      +---- link / follow ----  breezeon-system-shared-ui
      |                                    |
      +---- link / follow ----  breezeon-system-process-engine
      |
      +---- link / follow ----  breezeon-system-runtime
      |                              |  (approved backend runtime; Topic 2 Key Vault capabilities implemented; host alignment pending)
      |
      +---- link / follow ----  breezeon-system-infrastructure
                                    |  (Azure infra / deploy / infra identity / automation SSOT)
                                    +-- ProjectReference → BreezeOn.ProcessEngine (product apps)
```

## UI dependency position (`BreezeOn.UI`)

Public UI contract: **`BreezeOn.UI`** in `breezeon-system-shared-ui` ([ADR-004](../decisions/ADR-004-breezeon-ui-abstraction-layer.md)). Fluent UI Blazor is an **internal** implementation detail of that library.

```text
  Product applications
      ->  BreezeOn.UI   (public Bo* API)
          ->  Fluent UI Blazor  (internal)
```

| Consumer | Current state |
| --- | --- |
| `BreezeOn.UI.Gallery` (in `breezeon-system-shared-ui`) | Interactive Server host; consumes `BreezeOn.UI` locally |
| EAC (`breezeon-system-admin-eac`) | Blazor Interactive Server; **ProjectReference** to `BreezeOn.UI` (`BoAppShell` shell, Home `BoNavHub`, Applications `BoGrid` + JSON import/export, Business Entities NestedView + types tabs, other destination shells); **no** ASP.NET Core Identity |
| INV (`breezeon-corp-fin-inv`) | Blazor Interactive Server; **ProjectReference** to `BreezeOn.UI` (`BoAppShell`, Home `BoNavHub`, empty Content Card destinations); platform AuthN/AuthZ; **no** ASP.NET Core Identity |
| QCR (`breezeon-busops-const-qcr`) | Blazor Interactive Server product host; **ProjectReference** to `BreezeOn.UI`; platform AuthN/AuthZ; Process Runtime consumer. INV remains the Process Runtime reference |

UI conventions: [`docs/ui/overview.md`](../docs/ui/overview.md).

## Azure hosting (implemented — DEV)

Provisioned **DEV** Customer Environment infrastructure for `Customer - Breeze On - DEV` (GitHub Environment name: **`DEV`**). Hosted application deployment to these App Services remains pending. Current operational status: [infra provisioning runbook](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/docs/customer-environment-provisioning.md) § Current operational status.

```text
  Provisioned CE hosts (application code not deployed)
           |
           +---> EAC App Service
           |     app-customer-breezeon-system-admin-eac-dev
           |     (Linux, Basic B1, Always On, .NET 10)
           |     plan: asp-customer-breeze-on-dev
           |     RG: rg-customer-breeze-on-dev
           |            |
           |            | Managed Identity
           |            v
           |     Azure SQL BreezeOn on sql-bo-dev
           |
           +---> INV App Service
           |     app-customer-breezeon-corp-fin-inv-dev
           |     (Linux, Basic B1, Always On, .NET 10)
           |     RG: rg-customer-breeze-on-dev
           |            |
           |            | Managed Identity
           |            v
           |     Azure SQL BreezeOn on sql-bo-dev
           |
           +---> Shared UI Gallery App Service
           |     app-customer-breezeon-system-shared-ui-dev
           |     (Linux, Basic B1, Always On, .NET 10; no database)
           |
           +---> ENGINE App Service
           |     app-customer-breezeon-system-process-engine-dev
           |
           +---> QCR App Service
                 app-customer-breezeon-busops-const-qcr-dev
```

| Resource | Value |
| --- | --- |
| Subscription | `Customer - Breeze On - DEV` |
| Resource group | `rg-customer-breeze-on-dev` |
| EAC App Service | `app-customer-breezeon-system-admin-eac-dev` (Basic B1, Always On) |
| INV App Service | `app-customer-breezeon-corp-fin-inv-dev` (Basic B1, Always On) |
| Gallery App Service | `app-customer-breezeon-system-shared-ui-dev` (Basic B1, Always On) |
| ENGINE App Service | `app-customer-breezeon-system-process-engine-dev` (Basic B1, Always On) |
| QCR App Service | `app-customer-breezeon-busops-const-qcr-dev` (Basic B1, Always On) |
| App Service plan | `asp-customer-breeze-on-dev` (Basic B1) — one plan per CE per [ADR-035](../decisions/ADR-035-customer-environment-architecture.md) |
| Key Vault | `kv-breezeon-bo-dev` |
| Azure SQL server | `sql-bo-dev.database.windows.net` |
| Azure SQL database (shared DEV catalog) | `BreezeOn` |
| EAC / INV App DB auth | System-assigned Managed Identity |
| Hosted application deployment | Pending |

`BreezeOn.UI` remains a library consumed by product apps; the Gallery Host is also hosted on DEV for shared UI operator/demo checks. That hosted URL check is **operator smoke**, not UI Smoke Layer 1 — [testing.md](../docs/testing.md) § UI Smoke Layer 1.

Detail: [eac.md](eac.md), [environments.md](../docs/environments.md).

## Azure SQL and local SQL relationship

```text
  Local (default for routine development)
  -----------------------------------------
  Docker SQL Server  -->  physical DB BreezeOnLocal
  Auth: SQL sa (gitignored .env / User Secrets)
  Schema: sql/current_model/   Seed: sql/seed/ (local only)

  Provisioned DEV Customer Environment SQL (EAC)
  -----------------------------------------
  Azure SQL BreezeOn on sql-bo-dev
  App: Managed Identity
  Operators: Microsoft Entra (as documented)
  Hosted application schema deployment: pending
```

| Concern | Local | DEV (EAC) |
| --- | --- | --- |
| Engine | SQL Server in Docker | Azure SQL |
| Database | `BreezeOnLocal` | `BreezeOn` |
| App auth | SQL `sa` | Managed Identity |
| Seed scripts | Applied locally | Not default-applied to Azure SQL |

Decision record: [ADR-003](../decisions/ADR-003-azure-sql-with-local-docker-sql.md). Security: [security.md](security.md). Local pattern: [local-database.md](../docs/local-database.md).

## Application runtime (current)

| Surface | Runtime |
| --- | --- |
| EAC | Blazor Web App, Interactive Server, .NET 10 ([ADR-002](../decisions/ADR-002-blazor-interactive-server.md)) |
| Shared UI gallery | Same Interactive Server pattern; no database |

## Related architecture docs

| Document | Covers |
| --- | --- |
| [ecosystem.md](ecosystem.md) | Org identity and repository list |
| [eac.md](eac.md) | Enterprise Administration Center |
| [process-runtime/README.md](process-runtime/README.md) | Two-tier Process runtime (`Global.Process`) |
| [process-runtime/ownership-matrix.md](process-runtime/ownership-matrix.md) | Agent-facing SSOT for Process Runtime ownership |
| [process-engine/README.md](process-engine/README.md) | Process Engine shared library (Current Implementation vs Future Direction) |
| [process-metadata/README.md](process-metadata/README.md) | Runtime Process Metadata Framework (disambiguate ADR-019) |
| [security.md](security.md) | Auth and access as implemented |
| [shared-runtime/README.md](shared-runtime/README.md) | Shared backend runtime ownership (current vs target) |
| [shared-runtime/ownership-matrix.md](shared-runtime/ownership-matrix.md) | Agent-facing shared runtime capability owners |
| [shared-runtime/secret-catalog.md](shared-runtime/secret-catalog.md) | Secret classification and logical ID catalog |
| [architecture/README.md](README.md) | Architecture index |
