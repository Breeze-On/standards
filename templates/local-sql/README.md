<!-- Classification: TPL; Scope: platform; Domain: Engineering; Capability: Stack -->
# Template: local SQL Server (Docker)

Copy `docker-compose.yml` and `.env.example` into an application repository root. Create a gitignored `.env` from `.env.example`.

**Required in every product/EAC `.env` (from `.env.example`):**

| Key | Purpose |
| --- | --- |
| `MSSQL_SA_PASSWORD` | Shared `breezeon-sql-local` SA password (ASCII-only; match EAC on product apps) |
| `AUTHENTICATION__AUTHORITY` | BreezeOn-LOCAL OIDC authority |
| `AUTHENTICATION__CLIENTID` | BreezeOn-LOCAL client ID |
| `AUTHENTICATION__CLIENTSECRET` | BreezeOn-LOCAL client secret |

`dev-reset` / `dev-run` **must** sync `AUTHENTICATION__*` from **this** repo’s `.env` into that repo’s .NET User Secrets (runtime binds User Secrets). Putting AUTH only in EAC `.env` does **not** configure the product host — each app owns its own `.env`. Detail: [local-development-standard.md](../../architecture/identity-and-authentication/local-development-standard.md) · [local-development-scripts.md](../../docs/local-development-scripts.md).

Full SQL standard: [docs/local-database.md](../../docs/local-database.md).

Each app must add its own init / current_model apply path. EAC-consuming apps also need top-level `seed/eac/` (no app-level README): [`templates/seed-eac/`](../seed-eac/) · [`database.md`](../../docs/database.md) § `seed/eac/`. Shared `BreezeOnLocal` reset is owned by EAC.
