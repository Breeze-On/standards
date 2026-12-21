<!-- Classification: AA; Scope: platform; Domain: Security; Capability: SqlAccessSecrets -->
# Secret classification and catalog

Owner: Architecture

STANDARDS owns the secret-versus-configuration contract and the logical secret catalog. Decision: [ADR-037](../../decisions/ADR-037-key-vault-consumption-and-authentication-credential-modernization.md). Runtime consumption: [`README.md`](README.md). Azure names: infrastructure [`naming.md`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/architecture/naming.md) Topic 35.

Applications declare logical IDs only. They never declare values, vault names, or Customer Environment names.

## Secret versus ordinary configuration

| Class | Meaning | Examples |
| --- | --- | --- |
| Secret | Confidential value whose disclosure grants authentication or data access | App Registration client secret |
| Ordinary configuration | Non-confidential setting | `AUTHENTICATION__AUTHORITY`, `AUTHENTICATION__CLIENTID`, `KEYVAULT__URI`, SQL MI `SQLAzureConnection`, `dataOwning` |

Not Customer Environment Key Vault secrets: local `MSSQL_SA_PASSWORD`; local `BreezeOn-LOCAL` client secret; GitHub publish-profile or deployment credentials; smoke fake secret.

## Scope and ownership

- **Customer Environment secrets** are shared by more than one application in that CE, or required by the shared App Registration. Store once in the CE vault.
- **Application-specific secrets**, if later catalogued, still live in the same CE vault. Topic 35 names remain `[scope]-[configuration-name]`.
- Scope token `ce` means Customer Environment shared secrets.
- Infrastructure provisioning creates the initial `ce-authentication-clientsecret` value and reuses a verified pair (V1 ENSURE today; V2 GENERATE when implemented — [ADR-038](../../decisions/ADR-038-infrastructure-v2-provisioning-operations.md)). Operators monitor the 2-year expiry. Controlled rotation remains a future capability. Infrastructure still never writes secret values into Git, App Settings, or Runtime.
- Access is vault-scope Key Vault Secrets User on each approved CE App Service System-Assigned Managed Identity. The Customer Environment is the access boundary.
- Missing or unauthorized secrets fail closed for the capability that needs them. Diagnostics may name the logical ID, never the value.

## Initial catalog

| Logical ID | Topic 35 name | Scope | Consumers | Notes |
| --- | --- | --- | --- | --- |
| `ce-authentication-clientsecret` | `ce-authentication-clientsecret` | `ce` | Authenticated hosts for hosted OIDC confidential-client authentication and Graph | Gallery does not consume this secret. CE-shared requirements come from this catalog and host class; do not duplicate the ID in every `infrastructure.json`. |

Future secrets require a catalog addition here before any application declaration or vault write.

## Declaration contract

Optional `infrastructure.json` `secretRequirements` may list additional catalog IDs. Unknown IDs fail closed. Gallery must keep an empty declaration. Declarations drive runtime retrieval, not Key Vault RBAC.
