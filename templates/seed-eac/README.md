<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: Database -->
# Template: `seed/eac/`

Copy this folder into an EAC-consuming application repository as **`seed/eac/`**.

- Do **not** copy this README into the application repo (apps must not add `seed/eac/README.md`).
- **Required by default (fail-fast on product reset):** `Applications.json`, `BusinessEntityTypes.json`, `BusinessEntities.json` — replace `REPLACE-*` placeholders. New-app scaffolding must emit these three files.
- Replace `REPLACE-UNIQUECODE` / `REPLACE-BE` in filenames and JSON with the app UniqueCode and enabled Business Entity Code.
- Place additional portable EAC artifacts (App Config catalogs + JSON, Values, Translations, **Security Group Members**) under the app’s `seed/eac/`.
- **Mandatory local ADMIN membership:** every new product app must seed AttributeCode `ADMIN` with:
  - UPN `david.brisson@davidbrisson1997outlook.onmicrosoft.com` (interactive local admin)
  - UPN `smoke.test@breezeon.local` (platform **Smoke Test User** for UI Smoke Layer 1 — automatic; no manual developer action)
  Template files `SecurityGroupMembersSeeds.json` + `*.security-group-members.json` are the starting point — rename and fill UniqueCode / BE Code. Do not omit either UPN for App #N.
- **Smoke Test User Identity row:** provisioned automatically by EAC local seed `sql/seed/UpsertSmokeTestUser.sql` (after LocalDirectoryBootstrap; before Security Group Members). Never by hosted DEV/UAT/PRD pipelines. Values must match SHARED-UI `BoSmokeTestUserDefaults`.
- **Execution model:** product `dev-reset` → EAC `-SkipLaunch -PlatformOnly` (platform install only) → product `seed/eac` install. EAC does not supply business/reference data on product reset. No fallback, precedence, inheritance, or merge.
- Ownership / apply rules: STANDARDS [`database.md`](../../docs/database.md) § `seed/eac/` · [`data-portability.md`](../../docs/data-portability.md) · [`application-development-process.md`](../../docs/ai/application-development-process.md).
