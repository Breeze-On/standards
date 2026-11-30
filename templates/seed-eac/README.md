<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: Database -->
# Template: `seed/eac/`

Copy this folder into an EAC-consuming application repository as **`seed/eac/`**.

- Do **not** copy this README into the application repo (apps must not add `seed/eac/README.md`).
- Replace `REPLACE-UNIQUECODE` / `REPLACE-BE` in filenames and JSON with the app UniqueCode and enabled Business Entity Code.
- Place portable EAC artifacts (Applications, optional BE delta, App Config catalogs + JSON, Values, Translations, **Security Group Members**) under the app’s `seed/eac/`.
- **Mandatory local ADMIN membership:** every new product app must seed AttributeCode `ADMIN` with UPN `david.brisson@davidbrisson1997outlook.onmicrosoft.com` (Add Missing). Template files `SecurityGroupMembersSeeds.json` + `*.security-group-members.json` are the starting point — rename and fill UniqueCode / BE Code. Do not omit this for App #N.
- Ownership / apply rules: each repo owns and executes its own `seed/eac` (no sibling discovery/merge) — STANDARDS [`database.md`](../../docs/database.md) § `seed/eac/` · [`data-portability.md`](../../docs/data-portability.md) · [`application-development-process.md`](../../docs/ai/application-development-process.md).
