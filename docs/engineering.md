<!-- Classification: AA; Scope: platform; Domain: Engineering; Capability: Stack -->
# Engineering standards

Owner: Engineering

Current technical defaults for Breeze On application work.

## Stack

| Layer | Standard |
| --- | --- |
| UI | Blazor Web App, Interactive Server (global interactivity); [ADR-002](../decisions/ADR-002-blazor-interactive-server.md) |
| Shared UI | `BreezeOn.UI` in [breezeon-system-shared-ui](https://github.com/Breeze-On/breezeon-system-shared-ui); see [ui/overview.md](ui/overview.md), page checklist [ui/page-development.md](ui/page-development.md); [ADR-004](../decisions/ADR-004-breezeon-ui-abstraction-layer.md) |
| Typography | **Calibri** default UI font (hard standard via `BreezeOn.UI` / `--bo-font-family`); see [ui/foundations/typography.md](ui/foundations/typography.md) |
| Runtime | ASP.NET Core / C# / .NET 10 |
| Auth | Entra OIDC + cookies via breezeon-system-shared-ui; platform `Identity.*` / `Security.*` in the shared customer database ([Identity & Authentication](../architecture/identity-and-authentication/README.md), [ADR-009](../decisions/ADR-009-entra-oidc-cookie-authentication.md), [ADR-010](../decisions/ADR-010-platform-identity-schema.md)) — **not** ASP.NET Core Identity / `AspNet*` |
| Database | Azure SQL / SQL Server (T-SQL) + local Docker; see [database.md](database.md), [local-database.md](local-database.md); [ADR-003](../decisions/ADR-003-azure-sql-with-local-docker-sql.md) |

## Repository model

- **Multi-repo:** one repository per application or shared concern (e.g. STANDARDS, EAC). See [ADR-001](../decisions/ADR-001-multi-repository-model.md).
- Do not merge unrelated products into a single app repo.

## Local development

- Solution + `src/<Project>` layout as used in EAC.
- Ignore local databases and secrets; never commit credentials.
- **Database sandbox:** SQL Server in Docker for routine local runs (no Azure SQL / Entra tokens). Follow [local-database.md](local-database.md); copy [`templates/local-sql/`](../templates/local-sql/) into each app repo.

## Database

Relational column, nullability, SQL script, and per-app DB model conventions: [database.md](database.md).

Applications that own schema must keep `sql/current_model/` and `docs/db-model.md` current in the same change set as schema changes.

## Application shape and environments

- What a Breeze On application repository includes: [application-model.md](application-model.md).
- Environment names (Local, DEV, UAT, PRD) and hosted seed labels: [environments.md](environments.md).
- Significant architectural decisions: [adr.md](adr.md) and [`decisions/`](../decisions/).

## Dependencies and vulnerabilities

NuGet / Actions dependency hygiene, severity policy, remediation order, and Dependabot expectations: [security-governance.md](security-governance.md). Product repos keep thin pointers; do not duplicate the policy.

When restore/build reports **NU1510** (redundant framework-provided `PackageReference`), follow **Framework Package Review** in [security-governance.md](security-governance.md#framework-package-review) — remove only NU1510-proven references; Shared UI first, then verify consumers.

## Documentation

Engineering changes that affect how others run or understand the app must update that repo’s README / README_AI per [documentation standards](documentation.md). Cross-cutting or new implemented systems must update STANDARDS `architecture/` in the same change set when applicable. Architectural decision changes must update or supersede ADRs in the same change set.

Shared vocabulary: [glossary.md](glossary.md). Document ownership metadata and advisory review guidance: [documentation.md](documentation.md).
