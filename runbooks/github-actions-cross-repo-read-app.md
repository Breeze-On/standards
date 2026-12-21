<!-- Classification: OPS; Scope: platform; Domain: Operations; Capability: CatalogCi -->
# Runbook — GitHub App for Breeze-On cross-repository read

Owner: Operations

STANDARDS `docs-catalog` must read private catalog sources. `breezeon-system-infrastructure` `Provision - Customer-Environment` must read private application `infrastructure.json`. Default `GITHUB_TOKEN` cannot do that. This runbook is the operational procedure for the organization-owned GitHub App `breezeon-ci-read`. Catalog contract: [`docs/documentation.md`](../docs/documentation.md) § Catalog CI (`docs-catalog`). Infrastructure provisioning procedure: [`breezeon-system-infrastructure` customer-environment-provisioning](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/docs/customer-environment-provisioning.md).

Do not create a Personal Access Token for this workflow. Do not store App credentials in source control, plans, chat, or logs.

## Current contract

| Item | Value |
| --- | --- |
| App name | `breezeon-ci-read` |
| Owner | `Breeze-On` |
| Visibility | Only on this account (private) |
| Repository permissions | Contents: Read; Metadata: Read |
| Installation | All repositories on `Breeze-On` |
| Workflow token scope | Private repositories checked out by the job. Catalog CI scopes `breezeon-system-admin-eac` and `breezeon-system-shared-ui`. Infrastructure provisioning scopes the requested application repository or repositories. |
| STANDARDS variable | `BREEZEON_CI_APP_CLIENT_ID` |
| STANDARDS secret | `BREEZEON_CI_APP_PRIVATE_KEY` |
| Infrastructure variable | `BREEZEON_CI_APP_CLIENT_ID` |
| Infrastructure secret | `BREEZEON_CI_APP_PRIVATE_KEY` |
| Infrastructure checkout | Same App token. V1 ENSURE/RECREATE use `actions/checkout`. Multi-repository V1 RECREATE_CE uses `actions/checkout` authentication. V2 GENERATE/DROP checkout surfaces are not implemented ([ADR-038](../decisions/ADR-038-infrastructure-v2-provisioning-operations.md)). |

GitHub Free notes: store the credentials as **repository** variable/secret on each consuming repository. Organization secrets are not usable for private repositories on GitHub Free. Do not use Environment secrets for these workflows. Reuse the same App. Do not register a second CI read App.

## Prerequisites

- GitHub organization administrator session for `Breeze-On`
- STANDARDS repository admin rights to set Actions variables and secrets
- `breezeon-system-infrastructure` repository admin rights to set the same Actions variable and secret names
- No PAT

## Setup

Reuse `breezeon-ci-read` when it already exists with the contract above. Do not register a second CI read App.

1. Confirm the current `gh` session is an org administrator. If CLI scopes cannot manage the App or STANDARDS Actions credentials, complete interactive `gh auth refresh`. Do not mint a PAT.
2. If the App does not exist, register it with the GitHub App Manifest flow:
   - Manifest name `breezeon-ci-read`, homepage `https://github.com/Breeze-On/standards`, `public: false`, Contents Read, Metadata Read, webhooks inactive
   - POST the manifest to `https://github.com/organizations/Breeze-On/settings/apps/new`
   - GitHub requires the administrator to confirm **Create GitHub App**
   - Exchange the temporary callback `code` within one hour at `POST /app-manifests/{code}/conversions`
   - The conversion response includes the PEM once. Pipe the PEM to `gh secret set` stdin. Do not print conversion JSON, the PEM, client secret, or webhook secret
3. Install the App on `Breeze-On` for **All repositories**. GitHub Free requires the administrator to confirm **Install**. There is no supported Free-org API for this organization-wide install.
4. Set STANDARDS Actions variable `BREEZEON_CI_APP_CLIENT_ID` to the App client ID.
5. Set STANDARDS Actions secret `BREEZEON_CI_APP_PRIVATE_KEY` to the full PEM, including BEGIN/END lines.
6. Set the same variable and secret names on `breezeon-system-infrastructure`. Those credential names are present on that repository. GitHub cannot return an existing PEM. If the infrastructure secret is missing, generate a new private key only when the original PEM is unavailable, store it on both consuming repositories, and retire unused keys.
7. Verify by name and metadata only:
   - App owner `Breeze-On`
   - Permissions Contents Read + Metadata Read
   - Installation `repository_selection` = `all`
   - STANDARDS and infrastructure variable and secret **names** exist
   - Do not read secret values back from GitHub

If the App already exists but the STANDARDS private-key secret is missing, GitHub cannot return the original PEM. Generate a new private key in the App settings UI, then store that PEM with the same no-log handling.

## Workflow behavior

[`.github/workflows/docs-catalog.yml`](../.github/workflows/docs-catalog.yml):

1. Checks out STANDARDS with `GITHUB_TOKEN`
2. Mints an installation token with `actions/create-github-app-token`
3. Checks out private `breezeon-system-admin-eac` and `breezeon-system-shared-ui` with that token into the generator folder names
4. Checks out public `.github` into `Breeze-On-github`
5. Runs `Test-AiCatalog.ps1`, which fails if any catalog source root is missing or the catalog drifted

Fork `pull_request` runs do not receive repository secrets. Catalog validation fails closed rather than skipping private siblings.

## Rotation

GitHub has no REST API to generate a replacement private key for an existing App. To rotate:

1. Generate a new private key in the App settings UI
2. Replace STANDARDS and `breezeon-system-infrastructure` secret `BREEZEON_CI_APP_PRIVATE_KEY` without printing the PEM
3. Confirm `docs-catalog` can still mint a token and check out the private siblings
4. Confirm infrastructure provisioning can mint a repository-scoped token and check out the requested private application repository with `actions/checkout` authentication
5. Delete the retired key in the App settings UI

## Verification

- Local: `scripts/docs/Test-AiCatalog.ps1` with the four sibling clones present
- Hosted: `docs-catalog` on STANDARDS checks out the private siblings and reports catalog validation OK
