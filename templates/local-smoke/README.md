<!-- Classification: AA; Scope: platform; Domain: Engineering; Capability: DocStandards -->
# Template: local smoke — Smoke Test User

Canonical apply path: EAC `sql/seed/UpsertSmokeTestUser.sql` (invoked automatically by EAC local seed after LocalDirectoryBootstrap).

- Values must stay aligned with SHARED-UI `BoSmokeTestUserDefaults`.
- Product apps include UPN `smoke.test@breezeon.local` on AttributeCode `ADMIN` in `seed/eac/*.security-group-members.json` (see `templates/seed-eac/`).
- **Never** apply from hosted DEV / UAT / PRD deployment pipelines.

SSOT: STANDARDS [testing.md](../../docs/testing.md) § Smoke Test User · [ADR-034](../../decisions/ADR-034-smoke-test-auth-harness.md).
