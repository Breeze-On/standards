<!-- Classification: AA; Scope: platform; Domain: Security; Capability: Authentication -->
# Session management standard

Owner: Architecture

Platform cookie authentication and application session policy for BreezeOn product hosts. Implementation lives in breezeon-system-shared-ui (`BoCookieAuthenticationDefaults` / `AddBreezeOnAuthentication`). Products must **not** independently reconfigure authentication cookies.

Related: [authentication-standard.md](authentication-standard.md), [ADR-012](../../decisions/ADR-012-cookie-session-management.md), [ADR-009](../../decisions/ADR-009-entra-oidc-cookie-authentication.md), [Session & Cache Architecture](../session-and-cache/README.md) ([ADR-033](../../decisions/ADR-033-session-and-cache-architecture.md)).

**Scope mapping:** The `BreezeOn.Auth` cookie is Platform/Browser–scoped authentication state. Cookie idle/absolute lifetimes below are authentication-ticket policy — **not** the Runtime Session scope lifecycle vocabulary (Created/Active/Idle/Expired/Terminated) in [runtime-scopes-and-lifecycle.md](../session-and-cache/runtime-scopes-and-lifecycle.md).

## Operational experience direction

High-level direction only. Does **not** change cookie timeouts, authentication wiring, or require implementation work in this document.

| Concern | Direction |
| --- | --- |
| Security | Remains **fail-closed** |
| Session recovery | Prefer a **friendly** user experience when the session can be restored or the user can continue safely |
| Session invalidation | Guide the user through **re-authentication** clearly |
| Dependency failures (SQL / Managed Identity) | Surface a **controlled application error** experience — not a raw host failure |

Do not redesign authentication here. Concrete UX and error-type work remains with the error-message / product hosts standards when those surfaces ship.

## Cookie policy (application session)

| Setting | Platform value | Notes |
| --- | --- | --- |
| Cookie name | `BreezeOn.Auth` (default) | Host-only; not shared across product apps on distinct hostnames. Override via `AUTHENTICATION__COOKIENAME` / `BoAuthenticationOptions.CookieName`. **Local Development:** product hosts MUST use distinct names (e.g. `BreezeOn.Auth.Eac`, `BreezeOn.Auth.Inv`, `BreezeOn.Auth.Qcr`) because browsers share host-only cookies across `localhost` ports |
| HttpOnly | `true` | |
| Secure | `Always` | HTTPS required (including local `https://localhost`) |
| SameSite | `Lax` | Compatible with top-level OIDC redirects. Do **not** set the session cookie to `None`. OIDC correlation/nonce cookies remain framework defaults (`SameSite=None; Secure`) |
| Path | `/` | |
| Domain | unset | No cross-subdomain / cross-customer / cross-app domain sharing |
| Sliding expiration | `true` | |
| Idle timeout (`ExpireTimeSpan`) | 8 hours | Sliding ticket lifetime |
| Absolute lifetime | 24 hours from ticket issue | Enforced in `OnValidatePrincipal`; sliding cannot extend past this |
| Persistent browser cookie | No (`IsPersistent` left false) | Browser session cookie; ticket still carries idle/absolute lifetimes |
| Ticket store | Cookie (ASP.NET Core default) | No server-side session store |
| Login / logout paths | `/Account/Login`, `/Account/Logout` | Mapped by `MapBreezeOnAuthentication` |

Cookie **name** may be set via `BoAuthenticationOptions.CookieName` (config or `AddBreezeOnAuthentication` configure callback). Other security attributes (HttpOnly, Secure, SameSite, Path, lifetimes) remain Shared-UI-owned — change them only in breezeon-system-shared-ui.

## Session lifecycle

| Event | Behaviour |
| --- | --- |
| Successful authentication | OIDC ID token validated → Identity directory upsert (when enabled) → application cookie issued |
| Idle renewal | Sliding expiration renews the ticket while requests arrive within the idle window |
| Absolute expiry | Ticket older than 24 hours from issue is rejected; user is challenged again |
| Explicit logout | Clear application cookie, then OIDC sign-out (Entra end-session / `signout-callback-oidc`). Clears Session State across BreezeOn runtime scopes for that host flow; does **not** clear User Preferences ([browser-runtime-behavior.md](../session-and-cache/browser-runtime-behavior.md)). F5 / hard refresh does **not** clear the auth cookie or rebuild auth from the URL |
| Expired / invalid ticket | Challenge → login |
| `Identity.Users.IsEnabled = 0` | Blocks **new** sessions at login **and** ongoing sessions: `OnValidatePrincipal` calls `IBoIdentitySessionGate`. Missing Identity row or `IsEnabled = 0` → reject principal and clear cookie. Gate result held in **Page Scope** (`IBoPageScopeRuntimeState`; cleared on navigation; no process TTL). Fail closed on recheck errors. No security stamp / server session store ([ADR-012](../../decisions/ADR-012-cookie-session-management.md)) — [cache-governance.md](../session-and-cache/cache-governance.md) § Architecture Validation Outcomes |
| `breezeon_userguid` reconciliation | When the gate returns Valid, it includes the current `Identity.Users.UserGUID` for `(tid, oid)`. If the cookie claim is missing or differs, middleware heals the principal and renews the ticket (`ShouldRenew`). Heal failure rejects the session (challenge). Prevents Access Denied after Identity rebuilds that mint a new `UserGUID` while Entra `(tid, oid)` is unchanged. |
| Application restart | Depends on Data Protection key persistence (see below) |
| Multiple App Service instances (same slot) | Cookies remain decryptable via the shared App Service key folder |
| Separate product apps (e.g. EAC vs VMR) | Separate cookies and key rings — expected. Same customer-environment App Registration and shared Identity directory ≠ shared SSO cookie |
| Blazor Interactive Server circuit | Auth state follows the cookie on HTTP. A long-lived circuit may briefly outlive a rejected cookie until the next HTTP/circuit reconnect |

### Local application session vs Entra session

- Clearing `BreezeOn.Auth` ends the **application** session only.
- OIDC sign-out ends the Entra session for that sign-out flow.
- Other BreezeOn product apps (different hosts; typically the **same** customer-environment App Registration) keep their own cookies unless the user signs out of those apps or Entra SSO state no longer satisfies a new challenge.

## Data Protection (hosting requirements)

Cookie tickets are protected by ASP.NET Core Data Protection.

| Hosting | Requirement |
| --- | --- |
| Azure App Service (current) | Default key ring at `%HOME%\ASP.NET\DataProtection-Keys` is shared across instances **within the same deployment slot**. Approved for current hosting. No Blob / Redis / Key Vault dependency. |
| Deployment slots | Slots do **not** share key rings. Slot swap can invalidate cookies (users re-authenticate). External key rings require a future ADR. |
| Separate App Services | Separate key rings — correct for per-app cookies. |
| Local Development | User-profile or ephemeral keys; restart may invalidate cookies — acceptable. |

Product hosts should call `AddDataProtection().SetApplicationName("BreezeOn.<Product>")` so purpose strings stay product-scoped if a shared key store is introduced later.

## OIDC middleware (platform requirements)

Rely on supported ASP.NET Core OpenIdConnect middleware:

- Do not disable built-in security validation.
- Do not implement custom protocol validation without an ADR.
- Do not override security-sensitive defaults without justification documented here or in an ADR.
- Keep `Microsoft.AspNetCore.Authentication.OpenIdConnect` on a supported version aligned with the host TFM.

## Related

- [Customer authentication onboarding](../../runbooks/customer-onboarding-authentication.md)
- [Configuration standard](configuration-standard.md)
- [Identity schema standard](identity-schema-standard.md)
- [Future roadmap](future-roadmap.md)
