<!-- Classification: AA; Scope: platform; Domain: Security; Capability: Authentication -->
# Configuration standard — authentication

Owner: Architecture

## Required environment variables

Use **uppercase** names for consistency across Azure App Service, local development, containers, and CI/CD. ASP.NET Core maps `__` to nested configuration.

| Variable | Required | Expected / source |
| --- | --- | --- |
| `AUTHENTICATION__AUTHORITY` | Yes | `https://login.microsoftonline.com/organizations/v2.0` |
| `AUTHENTICATION__CLIENTID` | Yes | App Registration application (client) ID |
| `AUTHENTICATION__CLIENTSECRET` | Local yes; hosted until Topic 3 | Local: `BreezeOn-LOCAL` client secret in User Secrets. Hosted approved store: CE Key Vault `ce-authentication-clientsecret` via runtime ([ADR-037](../../decisions/ADR-037-key-vault-consumption-and-authentication-credential-modernization.md)). Current SHARED-UI hosts still bind this setting until Topic 3. |
| `KEYVAULT__URI` | Hosted consuming hosts | Non-secret Customer Environment Key Vault URI injected by infrastructure. Gallery does not receive this setting. |

- Authority is **required configuration**. Do **not** hard-code authority URLs in breezeon-system-shared-ui or product applications.
- Use the **`/v2.0`** Authority form. Multi-tenant Authority (`organizations` / `common`) publishes issuer `.../{tenantid}/v2.0`; the shared framework validates the concrete tenant GUID issuer from the ID token (IDX10205 otherwise).
- There is **no** `AUTHENTICATION__TENANTID`. Sync target selection uses `Identity.Tenants.IsSyncEnabled`, not an authentication env var ([directory-synchronization-standard.md](directory-synchronization-standard.md)).
- All product hosts in the **same customer-environment** **must** use the **same** `AUTHENTICATION__AUTHORITY`, `AUTHENTICATION__CLIENTID`, and the same App Registration client secret (one App Registration per customer-environment — [cloud-architecture.md](cloud-architecture.md), [ADR-011](../../decisions/ADR-011-app-registration-per-customer-environment.md)).
- The same ClientId/Secret are used for **app-only** Microsoft Graph tokens (`https://login.microsoftonline.com/{enabledTenantId}/.default`) for directory sync and login-time profile photos. Grant application permission `User.Read.All` and obtain admin consent.
- Never commit secrets to source control.
- Never log secret values (or full connection strings that embed secrets).

Configuration section binding: `AUTHENTICATION` → `Authority`, `ClientId`, `ClientSecret`.

### Local-only Identity seed (not authentication)

| Variable | Scope | Format | Behavior |
| --- | --- | --- | --- |
| `IDENTITY__SEEDTENANTIDS` | Local `.env` / process env only | Comma-separated Entra tenant GUIDs | EAC seed upserts `Identity.Tenants` only; **every** id `IsSyncEnabled = 1`; no users seeded |

Do **not** set `IDENTITY__SEEDTENANTIDS` on hosted App Services. It is not a login allowlist.

## Hosted storage (approved)

**Local authoring:** gitignored repo `.env` (synced to User Secrets by `dev-reset` / `dev-run`). **Hosted ordinary configuration:** App Service application settings store `AUTHENTICATION__AUTHORITY`, `AUTHENTICATION__CLIENTID`, and consuming-host `KEYVAULT__URI`. **Hosted secret:** CE Key Vault `ce-authentication-clientsecret` ([ADR-037](../../decisions/ADR-037-key-vault-consumption-and-authentication-credential-modernization.md)). Infrastructure V1 ENSURE creates the initial hosted value and reuses it (current). Infrastructure V2 GENERATE is the Approved target owner of that create/reuse path when implemented ([ADR-038](../../decisions/ADR-038-infrastructure-v2-provisioning-operations.md)). Never commit ClientId or secret values. Never store the hosted client secret in App Service settings, GitHub, or application repositories.

Until Topic 3, current SHARED-UI hosts still bind `AUTHENTICATION__CLIENTSECRET`. Live Customer Environment hosts receive `KEYVAULT__URI` only after a later authorized provisioning apply.

## Client secret lifecycle

Preserve client-secret credentials for hosted DEV confidential-client authentication. Certificate-based client credentials must be evaluated before PRD ([ADR-037](../../decisions/ADR-037-key-vault-consumption-and-authentication-credential-modernization.md)); do not migrate as part of routine auth work.

| Concern | Practice |
| --- | --- |
| Initial create | Infrastructure provisioning creates the initial hosted Entra credential and vault secret with a 2-year lifetime, then reuses a verified pair (V1 ENSURE today; V2 GENERATE when implemented — [ADR-038](../../decisions/ADR-038-infrastructure-v2-provisioning-operations.md)) |
| Expiration monitoring | Track App Registration secret expiry in Entra and Key Vault secret expiry; alert operators before the 2-year end. Successful V1 ENSURE reports non-secret `keyId` and expiry. Monitoring does not authorize ordinary provisioning to rotate |
| Rotation responsibility | BreezeOn platform operators own rotation for BreezeOn-managed registrations. Ordinary V1 ENSURE never rotates a valid secret |
| Rotation procedure | Controlled rotation is future work and is not performed by ordinary provisioning create/reuse. Until that capability ships, a separately authorized operator procedure creates a **new** secret on the App Registration; writes the new value once to the CE Key Vault `ce-authentication-clientsecret`; keeps the old Entra secret valid during overlap; updates local User Secrets when applicable; verifies login; revokes the old Entra secret after hosts refresh. Until Topic 3, current SHARED-UI hosts still read `AUTHENTICATION__CLIENTSECRET`. |
| Overlapping credentials | Keep old and new secrets valid during cutover so in-flight instances are not interrupted |
| Emergency revocation | Delete/disable the compromised secret in Entra; replace the CE Key Vault value; force users to re-authenticate as needed. Cached secrets must not be used past the 24-hour maximum age. |
| Log exposure | Do not write `ClientSecret` to logs, diagnostics dumps, or source control |

## Redirect URIs

Register **all** product host base URLs on the **single** customer-environment App Registration (exact paths match the shared endpoint mapper). Entra allows many redirect URIs on one registration.

For each product base URL `{base}`:

- `{base}/signin-oidc`
- `{base}/signout-callback-oidc`

Example (Customer A DEV with EAC + VMR):

- `https://eac-customer-a-dev.example/signin-oidc`
- `https://eac-customer-a-dev.example/signout-callback-oidc`
- `https://vmr-customer-a-dev.example/signin-oidc`
- `https://vmr-customer-a-dev.example/signout-callback-oidc`

Local multi-app redirects on `BreezeOn-LOCAL` follow the same pattern (one registration, many localhost bases) — see [local-development-standard.md](local-development-standard.md).

## Related

- [Customer Onboarding Master Flow](../../runbooks/customer-onboarding-master-flow.md) (end-to-end cutover)
- [Customer authentication onboarding](../../runbooks/customer-onboarding-authentication.md) (Workflows A–F detail)
- [Cloud architecture](cloud-architecture.md)
- [Local development standard](local-development-standard.md)
- [Session management standard](session-management-standard.md)
- [hosted-deployment.md](../../docs/hosted-deployment.md)
