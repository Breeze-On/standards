<!-- Classification: OPS; Scope: platform; Domain: Operations; Capability: CustomerOnboarding -->
# Customer authentication onboarding

Owner: Architecture

**Audience:** BreezeOn platform operators onboarding a **customer-environment** (DEV / UAT / PRD).

This is the **detailed procedure SSOT for Workflows A–F** (App Registration through optional Graph sync). For the end-to-end sequence (intake → provisioning → A–G → go-live), **Customer Information Required**, and the **go-live checklist**, use the **[Customer Onboarding Master Flow](customer-onboarding-master-flow.md)** — that document owns those SSOTs. This slice must not maintain a competing intake table or go-live checklist.

Architecture and policy remain in the linked standards and ADRs — do not treat this document as a second SSOT for those topics.

**Out of scope**

- Local developer setup with `BreezeOn-LOCAL` → [local-development-standard.md](../architecture/identity-and-authentication/local-development-standard.md)
- Azure SQL Managed Identity / App Service deploy **procedure** → [hosted-deployment.md](../docs/hosted-deployment.md); deploy / infrastructure-identity **architecture** → [`breezeon-system-infrastructure` README_AI](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/README_AI.md)
- Authorization bootstrap (Workflow G) → [customer-onboarding-authorization.md](customer-onboarding-authorization.md) (Master Flow Step 7)
- Manual `Identity.Tenants` insert as normal onboarding (login discovery only; exceptional troubleshooting is Master Flow Recovery appendix)

## Intake and go-live

Complete **Customer Information Required** and the go-live checklist only on the [Customer Onboarding Master Flow](customer-onboarding-master-flow.md). Before Workflow A, confirm intake is complete there (customer name, env, tid, admin contact, product URLs, Graph Yes/No, secret-expiry owner, Identity + Security schema readiness).

**Identity schema readiness** is Master Flow Step 1 (provisioning) — distinct from tenant **discovery** on first login (Workflow E / Master Flow Step 6). Security schema is also required before Workflow G.

## Ownership boundaries

| Role | Owns |
| --- | --- |
| BreezeOn platform ops | Confirm infrastructure-provisioned Topic 12 App Registration and `ce-authentication-clientsecret` presence (V1 ENSURE today; V2 GENERATE when implemented — [ADR-038](../decisions/ADR-038-infrastructure-v2-provisioning-operations.md)); App Service `AUTHENTICATION__AUTHORITY` / `CLIENTID` and consuming-host `KEYVAULT__URI`; hosted `IsSyncEnabled` via Step 7 bootstrap (listed tids) and/or Step 8 / Workflow F; secret-expiry monitoring; future rotation |
| Customer Entra administrator | Admin consent; Enterprise Application in customer tenant |
| Product deployer | Product base URLs; redirect URI registration requests; deploy that uses shared ClientId/Secret |

Model summary (do not restate tables here): one App Registration per `{Customer}-{ENV}`, shared auth settings, shared Identity DB, separate product cookies — [cloud-architecture.md](../architecture/identity-and-authentication/cloud-architecture.md), [ADR-011](../decisions/ADR-011-app-registration-per-customer-environment.md).

Secret handling (approved storage, prohibited channels, evidence): Master Flow Step 4 § Secret handling and [configuration-standard.md](../architecture/identity-and-authentication/configuration-standard.md).

---

## Workflow A — Create App Registration

1. Confirm Customer Environment provisioning created the App Registration with Topic 12 display name **`Customer - [ClientName] - [ENV] - Authentication`** and its home-tenant service principal. New registrations receive `github-breezeon-infrastructure` as owner at create time. An existing registration that lacks that owner still requires administrator assignment. Do not create a second registration. Customer admin consent still creates the Enterprise Application in the customer tenant. Provisioning ownership details: [`breezeon-system-infrastructure` infrastructure-identity](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/architecture/infrastructure-identity.md).
2. Configure supported account types / home tenants so the customer (and optional BreezeOn support) tid(s) may sign in — **in Entra**, not in application code ([cloud-architecture.md](../architecture/identity-and-authentication/cloud-architecture.md)).
3. Confirm infrastructure provisioning created the initial client secret and stored it as `ce-authentication-clientsecret` (V1 ENSURE today; V2 GENERATE when implemented). Record secret `keyId` and expiry from the provisioning report for monitoring. Do not create the initial hosted secret by hand. Never retain or transmit the secret value.
4. Note the **Application (client) ID** for App Service settings.

**Checkpoint A:** Topic 12 registration exists; ClientId is available to operators; provisioning secret `keyId`/expiry/owner are tracked (value not retained as evidence).

## Workflow B — Redirect URIs

On the **same** App Registration, for **each** product base URL `{base}` in this customer-environment, register:

- `{base}/signin-oidc`
- `{base}/signout-callback-oidc`

Details and examples: [configuration-standard.md](../architecture/identity-and-authentication/configuration-standard.md) § Redirect URIs.

**Checkpoint B:** Every product in the env has both URIs; no product uses a separate registration.

## Workflow C — Product App Service configuration

On **every** product App Service in this customer-environment, set the **same** ordinary configuration:

| Setting | Value |
| --- | --- |
| `AUTHENTICATION__AUTHORITY` | `https://login.microsoftonline.com/organizations/v2.0` |
| `AUTHENTICATION__CLIENTID` | Shared App Registration client ID |
| `KEYVAULT__URI` | Customer Environment Key Vault URI on consuming hosts. Gallery does not receive this setting. |

Confirm the CE Key Vault contains `ce-authentication-clientsecret` from infrastructure provisioning (V1 ENSURE today; V2 GENERATE when implemented — [ADR-037](../decisions/ADR-037-key-vault-consumption-and-authentication-credential-modernization.md), [ADR-038](../decisions/ADR-038-infrastructure-v2-provisioning-operations.md)). Do not write the initial hosted secret by hand. Never commit secrets. Never write `AUTHENTICATION__CLIENTSECRET` to App Service settings. Do not use a different ClientId per product. Follow Master Flow secret handling.

Until Topic 3, applications have not switched and current SHARED-UI hosts still bind `AUTHENTICATION__CLIENTSECRET`. Hosted application deployment remains pending.

**Checkpoint C:** All products share identical authority/client ID; consuming hosts have `KEYVAULT__URI`; the vault secret exists; no client secret is stored in App Service settings.

## Workflow D — Customer admin consent (interactive / Phase 1)

**Purpose:** Establish the customer trust relationship so interactive OIDC sign-in works. The **Enterprise Application** appears in the **customer** tenant as a **result of customer admin consent** — BreezeOn does not create the EA object directly.

1. Send the customer Entra administrator the admin consent request for this App Registration.

   **Admin consent URL template** (replace placeholders; `redirect_uri` must be registered on the App Registration — typically a product `{base}/signin-oidc` until a dedicated consent-complete page exists):

   ```text
   https://login.microsoftonline.com/{customer-tid}/v2.0/adminconsent?client_id={application-client-id}&redirect_uri={url-encoded-redirect-uri}&scope=.default
   ```

2. Confirm an **Enterprise Application** appears in the **customer** tenant after consent ([business-vision.md](../architecture/identity-and-authentication/business-vision.md), [cloud-architecture.md](../architecture/identity-and-authentication/cloud-architecture.md)). Record consent timestamp and EA evidence for audit (Master Flow Step 5).
3. Attempt interactive sign-in to one product host; complete Entra challenge and OIDC callback.

**Phase 1 vs Phase 2:** This workflow covers interactive / delegated consent for sign-in. Application permission `User.Read.All` consent for Graph is **Workflow F** (Phase 2 / Master Flow Step 8) and requires **customer** Entra admin consent for app-only tokens against the customer tid.

**Checkpoint D:** Login reaches the product host callback without redirect/consent errors; EA present in customer tenant.

## Workflow E — First login validation

After a successful interactive login by the designated customer admin, verify in the **customer** database:

| Check | Expectation |
| --- | --- |
| `Identity.Users` | Row for `(TenantId, ExternalObjectId)` from claims; new insert has `IsEnabled = 1` |
| `Identity.UsersLogins` | Successful login row (`IsSuccessful = 1`) |
| `Identity.Tenants` | Row for claim `tid` (**discovered automatically** with `IsSyncEnabled = 0`); Step 7 bootstrap sets `IsSyncEnabled = 1` for listed tids |
| Application cookie | Session established; protected routes work |

`Identity.Tenants` registration is a platform registry + sync flag — **not** a login allowlist (Entra App Registration owns allowlisting).

**Normative path:** the platform creates the `Identity.Tenants` row on first login. If the row is missing, **stop** and complete a successful login — do **not** manually insert a tenant row as part of hosted onboarding. Manual insert is exceptional only (troubleshooting / local seed / future exception) — Master Flow Recovery appendix.

Login behaviour SSOT: [authentication-standard.md](../architecture/identity-and-authentication/authentication-standard.md). Session policy: [session-management-standard.md](../architecture/identity-and-authentication/session-management-standard.md), [ADR-012](../decisions/ADR-012-cookie-session-management.md).

**Checkpoint E:** User, login history, and tenant discovery rows exist; cookie session works.

Continue to [Workflow G](customer-onboarding-authorization.md) (Master Flow Step 7) **before** Workflow F / Sync Now.

## Workflow F — Optional Graph enablement (Phase 2)

**Authoritative sync enablement:** Step 7 / Workflow G bootstrap sets `IsSyncEnabled = 1` for **listed** `tid|upn` tenants. Workflow F / Master Flow Step 8 remains the control point for additional hosted tenant enablement and first **Sync Now**.

Run **only** when Master Flow intake lists Graph synchronization = **Yes**. If Graph = No, skip this workflow and record **Checkpoint F-N/A** on the Master Flow go-live sheet.

**Preconditions:** Master Flow **Checkpoint G** complete (bootstrapped admin can open EAC `/users` under page security); Checkpoint E tenant row exists from login discovery.

1. On the App Registration, add application permission **`User.Read.All`**.
2. Obtain **admin consent in the customer tenant** for those application permissions (Customer Entra administrator). BreezeOn owns App Registration configuration; the customer grants app-only Graph access against their tid — [configuration-standard.md](../architecture/identity-and-authentication/configuration-standard.md), [directory-synchronization-standard.md](../architecture/identity-and-authentication/directory-synchronization-standard.md), [ADR-013](../decisions/ADR-013-microsoft-graph-directory-synchronization.md). Re-use the adminconsent URL pattern from Workflow D after the permission is added.
3. Confirm platform Identity schema (including `Identity.Tenants`) is present in the customer database (Master Flow Step 1).
4. Confirm the customer tid row exists from Workflow E discovery. If it does not, return to Workflow E — do not invent the row.
5. Enable sync for the discovered customer tid (hosted — explicit SQL only):

```sql
UPDATE [Identity].[Tenants]
SET [IsSyncEnabled] = 1
WHERE [TenantId] = '<entra-tid>';
```

6. In EAC, the bootstrapped admin runs **Sync Now**; confirm status Succeeded and users reflect Graph `accountEnabled` → `IsEnabled`. Also check logs for soft-disable skip (50% safety / zero upserts) — **Succeeded does not prove soft-disable ran**.
7. Do **not** set `IDENTITY__SEEDTENANTIDS` on hosted App Services.

**Checkpoint F:** Consent granted; enabled tenant syncs; Users grid shows directory users; SoftDisable / mid-session `IsEnabled` behaviour per [session-management-standard.md](../architecture/identity-and-authentication/session-management-standard.md) (observable: disabled user loses session within ~60s).

Go-live sign-off: [Customer Onboarding Master Flow](customer-onboarding-master-flow.md) § Go-live readiness checklist (includes Workflow G and F / F-N/A).

## Troubleshooting

| Symptom | Likely cause | Action |
| --- | --- | --- |
| AADSTS redirect / reply URL error | Missing or wrong `{base}/signin-oidc` | Fix Workflow B; match exact HTTPS base |
| Consent / access denied | Enterprise Application not consented | Repeat Workflow D; confirm admin role |
| IDX / authority / issuer errors | Wrong Authority or non-`/v2.0` form | Use `organizations/v2.0` per configuration-standard |
| Wrong tenant blocked at Entra | Home tenant not allowed on App Registration | Adjust Entra allowlisting (not app code) |
| Login fails: `IsEnabled = 0` | Soft-disable or disabled directory user | Check `Identity.Users`; re-sync or correct Graph `accountEnabled`; mid-session rejection within ~60s after disable |
| Sync Now Access Denied / cannot open `/users` | Workflow G not complete or authZ cache | Complete Master Flow Step 7; re-login or wait ~60s |
| Sync Now Graph 403 | Missing `User.Read.All` or customer app consent | Workflow F steps 1–2 |
| Sync Now “no sync-enabled tenant” | `IsSyncEnabled = 0` for all rows | Re-run Step 7 bootstrap for listed tids and/or Workflow F step 5 |
| Hosted seed confusion | `IDENTITY__SEEDTENANTIDS` on App Service | Remove; use SQL enablement only |

## Ongoing operations

- **Secret rotation / emergency revocation:** [configuration-standard.md](../architecture/identity-and-authentication/configuration-standard.md) § Client secret lifecycle (update **every** product App Service); Master Flow Recovery appendix.
- **Session revocation after disable:** within ≤ 60 seconds per instance — [session-management-standard.md](../architecture/identity-and-authentication/session-management-standard.md), [ADR-012](../decisions/ADR-012-cookie-session-management.md).
- **Local development:** not this runbook — [local-development-standard.md](../architecture/identity-and-authentication/local-development-standard.md).

## Related

- [Customer Onboarding Master Flow](customer-onboarding-master-flow.md) (end-to-end Steps 0–9; intake + go-live SSOT)
- [Customer onboarding — authorization](customer-onboarding-authorization.md) (Workflow G)
- [Business vision](../architecture/identity-and-authentication/business-vision.md)
- [Cloud architecture](../architecture/identity-and-authentication/cloud-architecture.md)
- [Configuration standard](../architecture/identity-and-authentication/configuration-standard.md)
- [Directory synchronization standard](../architecture/identity-and-authentication/directory-synchronization-standard.md)
- [Authentication standard](../architecture/identity-and-authentication/authentication-standard.md)
- [Session management standard](../architecture/identity-and-authentication/session-management-standard.md)
- [ADR-011](../decisions/ADR-011-app-registration-per-customer-environment.md)
- [ADR-012](../decisions/ADR-012-cookie-session-management.md)
- [ADR-013](../decisions/ADR-013-microsoft-graph-directory-synchronization.md)
