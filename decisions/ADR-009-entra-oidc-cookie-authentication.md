<!-- Classification: DEC; Scope: platform; Domain: Engineering; Capability: AdrProcess -->
# ADR-009: Entra OIDC cookie authentication

Status: Amended

Implementation ownership is amended by [ADR-036](ADR-036-shared-runtime-repository-ownership.md). Hosted confidential-client secret storage is amended by [ADR-037](ADR-037-key-vault-consumption-and-authentication-credential-modernization.md). **Current implementation** remains SHARED-UI `BreezeOn.UI` until Topic 3. **Approved target** for authentication/OIDC **host services** is `BreezeOn.Runtime`. Login/logout **navigation** stays SHARED-UI.

## Context

Breeze On applications need end-user authentication against Microsoft Entra ID. Product apps must not each redesign OIDC. Blazor Interactive Server ([ADR-002](ADR-002-blazor-interactive-server.md)) favors cookie sessions. Phase 1 does not call Microsoft Graph.

## Decision

- Interactive authentication is **OIDC Authorization Code Flow** with Microsoft Entra ID, then an application **cookie** session.
- **Current implementation** lives in **breezeon-system-shared-ui** (`BreezeOn.UI` authentication helpers). Product applications **consume** the shared framework; they must not independently redesign authentication.
- **Approved target:** authentication/OIDC host services move to **`BreezeOn.Runtime`** ([ADR-036](ADR-036-shared-runtime-repository-ownership.md)). Until that migration ships, hosts continue to call the current SHARED-UI registration APIs. Login/logout navigation and route-gate presentation remain SHARED-UI.
- Interactive authentication uses ASP.NET Core **OpenIdConnect + Cookies**, not Microsoft.Identity.Web. **App-only** Microsoft Graph (directory sync and login-time profile photo) uses the same App Registration client credentials **without** replacing the cookie login path ([ADR-013](ADR-013-microsoft-graph-directory-synchronization.md)).
- Configuration: `AUTHENTICATION__AUTHORITY` and `AUTHENTICATION__CLIENTID` (no hard-coded authority; no `AUTHENTICATION__TENANTID`). Local confidential-client secret remains `AUTHENTICATION__CLIENTSECRET` in User Secrets. Hosted confidential-client secret is the CE Key Vault value `ce-authentication-clientsecret`, retrieved by `BreezeOn.Runtime` ([ADR-037](ADR-037-key-vault-consumption-and-authentication-credential-modernization.md)). Until Topic 3, current SHARED-UI hosts still bind `AUTHENTICATION__CLIENTSECRET`.
- Tenant who may sign in is controlled by **Entra App Registration** configuration, not application allowlists.
- Cookie attributes, idle/absolute lifetimes, logout vs Entra sign-out, and Data Protection hosting assumptions are the platform session policy in [ADR-012](ADR-012-cookie-session-management.md) and [session-management-standard.md](../architecture/identity-and-authentication/session-management-standard.md).

## Consequences

- All apps share login/logout, claims mapping, and Identity directory write behaviour.
- Agents and developers follow [architecture/identity-and-authentication/](../architecture/identity-and-authentication/README.md).
- Changing this model requires updating or superseding this ADR in the same change set as code.
