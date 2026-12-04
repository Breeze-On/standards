<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: Database -->
# SQL templates (Schema Rebuild governance)

| Artifact | Role |
| --- | --- |
| [`SchemaRebuildCommon.ps1`](SchemaRebuildCommon.ps1) | Shared compare / forbidden-file helpers |
| [`Assert-SchemaRebuildCurrent.ps1`](Assert-SchemaRebuildCurrent.ps1) | Layer 2 deterministic currency assert |
| [`Test-SchemaRebuild.ps1`](Test-SchemaRebuild.ps1) | Layer 3 local multi-apply + smoke assert |
| [`install-schema-governance-hooks.ps1`](install-schema-governance-hooks.ps1) | Platform standard pre-push hook installer |
| [`hooks/pre-push`](hooks/pre-push) | Shared pre-push hook template |
| [`owned-schema-cleanup.sql`](owned-schema-cleanup.sql) | Metadata-driven owned-schema cleanup body (ADR-031) |
| [`New-OwnedSchemaCleanupSql.ps1`](New-OwnedSchemaCleanupSql.ps1) | PowerShell generator copied into schema-owner `scripts/` |
| [`validate-current-model-idempotency.ps1`](validate-current-model-idempotency.ps1) | Compatibility wrapper → `Test-SchemaRebuild.ps1` |

## Two-minute model

Editable SQL lives in `sql/current_model/`. The only rebuild file is `sql/current_model.sql`.

1. **Export** (`export-schema-rebuild`) — keep the rebuild script current (deterministic).
2. **Pre-push** (mandatory platform hook) — cannot push a stale rebuild script.
3. **Local rebuild test** (`test-schema-rebuild`) — when schema rebuild behavior changes, prove clean multi-apply on local SQL.

GitHub Actions are **not** part of schema rebuild governance. Hosted DBs use migrations — never replay the rebuild script on populated hosted databases.

Every schema owner consolidates `sql/current_model.sql` with cleanup prologue + allowlisted creates. Zero seed in model scripts.
