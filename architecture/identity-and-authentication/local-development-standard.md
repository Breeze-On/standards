<!-- Classification: AA; Scope: platform; Domain: Security; Capability: Authentication -->
# Local development standard — authentication

Owner: Architecture

## Principles

- **`BreezeOn-LOCAL`** is the shared local-development App Registration for **all** BreezeOn applications. It is the local instance of the platform rule: **one App Registration shared by every product** in an environment ([cloud-architecture.md](cloud-architecture.md), [ADR-011](../../decisions/ADR-011-app-registration-per-customer-environment.md)).
- Local development uses the **same OIDC Authorization Code Flow** as hosted environments.
- **No authentication bypass** and no fake/local-only login that skips Entra for **interactive** local development.
- **Sole approved exception:** SHARED-UI **smoke-harness TestAuth** (`AddBreezeOnSmokeTestAuthentication`) for UI Smoke Layer 1 automation only — EnvironmentName `SmokeTest`, multi-guardrail fail-fast, never hosted DEV/UAT/PRD, never product `Program.cs`. Uses the platform **Smoke Test User** (`BoSmokeTestUserDefaults`) which replaces interactive Entra only (no AuthZ/RLS/AE/page-security bypass) and is seeded local/test-only with ADMIN/GSA membership. See [ADR-034](../../decisions/ADR-034-smoke-test-auth-harness.md) · [testing.md](../../docs/testing.md) § UI Smoke Layer 1.

## Required local configuration

| Variable | Local value | Where authored |
| --- | --- | --- |
| `AUTHENTICATION__AUTHORITY` | `https://login.microsoftonline.com/organizations/v2.0` | **Each** app’s gitignored `.env` |
| `AUTHENTICATION__CLIENTID` | BreezeOn-LOCAL application (client) ID | **Each** app’s gitignored `.env` |
| `AUTHENTICATION__CLIENTSECRET` | BreezeOn-LOCAL client secret | **Each** app’s gitignored `.env` |

**Failure mode to prevent:** putting AUTH only in EAC `.env` / EAC User Secrets while the product host has none. Product `dotnet run` then fails with `AUTHENTICATION__AUTHORITY, CLIENTID, and CLIENTSECRET are required` and Dual-Host appears as “only EAC launched.” App #N must follow [`.env.example`](../../templates/local-sql/.env.example) + sync-on-reset — not tribal copy of secrets into User Secrets by hand.

## Secrets storage

- **Authoring (local):** each repo’s gitignored **`.env`** holds `AUTHENTICATION__AUTHORITY` / `CLIENTID` / `CLIENTSECRET` (see that repo’s `.env.example`). EAC and each product use **their own** `.env` — no cross-repo `.env` discovery.
- **Runtime:** `dev-reset` / `dev-run` sync those keys into .NET **User Secrets** on that repo’s host project (values never echoed). The ASP.NET host continues to bind `AUTHENTICATION` from User Secrets + environment.
- Optional EAC-only `.env` `IDENTITY__SEEDTENANTIDS` stays in **EAC** `.env` only (not product repos).
- Do not commit ClientId/Secret to `appsettings*.json`, committed seed, or source control. Gitignored `.env` is the approved local authoring file.

## Redirect URIs

On **BreezeOn-LOCAL**, register HTTPS localhost callbacks for **each** concurrent local host (from the STANDARDS [localhost port registry](../../docs/local-development-scripts.md#localhost-port-registry-permanent) / `launchSettings.json`) on the **same** App Registration — required for **Dual-Host Runtime** (EAC + product simultaneously). Same multi-URI pattern as hosted customer-environment registrations.

| Owner | Example redirect pair |
| --- | --- |
| EAC | `https://localhost:7261/signin-oidc` · `https://localhost:7261/signout-callback-oidc` |
| ENGINE | `https://localhost:7281/signin-oidc` · `https://localhost:7281/signout-callback-oidc` |
| INV | `https://localhost:7271/signin-oidc` · `https://localhost:7271/signout-callback-oidc` |
| QCR | `https://localhost:7272/signin-oidc` · `https://localhost:7272/signout-callback-oidc` |

Claim new product ports in the registry and register matching redirects in the **same change set** as application creation. Trust the ASP.NET Core HTTPS development certificate (`dotnet dev-certs https --trust`). Cookies are **not** shared across localhost hosts (aligns with hosted separate App Services).

## Verification workflow

1. Apply local SQL (`dev-reset.ps1`) including platform Identity **schema** from breezeon-system-shared-ui and optional tenant seed (`IDENTITY__SEEDTENANTIDS` → `Identity.Tenants` only; **no** `Identity.Users` seed).
2. Set the three `AUTHENTICATION__*` values in **each** repo’s `.env` (EAC and the product); `dev-reset` / `dev-run` sync them to User Secrets.
3. Confirm BreezeOn-LOCAL redirect URIs match EAC + product HTTPS URLs (Dual-Host). Process Runtime apps also register **ENGINE** `7281` redirects (Triple-Host).
4. Run Dual-Host: EAC `dev-run.ps1` + product `dev-run.ps1` (or after product `dev-reset`). Process Runtime apps: EAC → ENGINE (`/health`) → product. Browse a protected route on the product → Entra challenge → callback.
5. Confirm `Identity.Users` upsert, `Identity.Tenants` discovery (without auto-enabling sync unless seeded), `LastLoginUtc`, and `Identity.UsersLogins` success row in local SQL.
6. Sign out via profile menu → cookie cleared + Entra end-session → re-challenge on next request.

Customer-environment (hosted) onboarding is **not** this document — use [customer-onboarding-authentication.md](../../runbooks/customer-onboarding-authentication.md).

### Directory sync (local)

- Optional `.env` `IDENTITY__SEEDTENANTIDS=<guid>[,<guid>…]` — comma-separated **real** Entra tids. EAC `local-db-seed` / `dev-reset` upserts one `Identity.Tenants` row per id with **`IsSyncEnabled = 1` for every configured id**. **No** `Identity.Users` seed.
- Users grid fills from login and/or Graph Sync Now (avoids fake ObjectIds / duplicate rows).
- **Sync Now** remains visible; without a sync-enabled real tenant, app-only `User.Read.All` consent, or reachable Graph it fails with a clear toast.
- Never set `IDENTITY__SEEDTENANTIDS` for hosted environments; never default-apply Identity seed to Azure SQL.

No Azure App Service and no Azure SQL are required for routine local auth testing.

## Related

- [Configuration standard](configuration-standard.md)
- [Cloud architecture](cloud-architecture.md)
