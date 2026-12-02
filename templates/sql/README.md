<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: Database -->
# SQL templates (current-model governance)

| Artifact | Role |
| --- | --- |
| [`owned-schema-cleanup.sql`](owned-schema-cleanup.sql) | Metadata-driven owned-schema cleanup body (ADR-031) |
| [`New-OwnedSchemaCleanupSql.ps1`](New-OwnedSchemaCleanupSql.ps1) | PowerShell generator copied into schema-owner `scripts/` |
| [`validate-current-model-idempotency.ps1`](validate-current-model-idempotency.ps1) | Triple-apply + schema assert harness |

Every schema owner consolidates `sql/current_model.sql` with cleanup prologue + allowlisted creates. Zero seed in model scripts.
