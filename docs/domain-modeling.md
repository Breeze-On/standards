<!-- Classification: AN; Scope: platform; Domain: Engineering; Capability: DocStandards -->
# Domain modeling

Owner: Documentation

**Status:** Broader domain modeling is not yet formally defined.

## UI structure and UI validation

**UI Business Definitions** (Business Definitions V1) are the organizational standard for panel hierarchy, field definitions, display behavior, and UI validation. SSOT: [business-definitions.md](business-definitions.md) · schema [`business-definitions/ui-business-definition.schema.json`](business-definitions/ui-business-definition.schema.json).

Do not invent parallel panel/field identity schemes outside that standard.

## Scope of future domain-modeling standards

When conventions are established, this document is expected to cover areas such as:

- Business entities and naming (beyond UI BD)
- Process / workflow models (distinct from future Workflow Business Definitions)
- DTO conventions
- Domain boundaries

## Current practice

Until organization-wide domain-modeling standards exist beyond UI Business Definitions, repositories may document other modeling conventions locally. Do not treat local patterns in one repo as org standards unless they are written here or under [business-definitions.md](business-definitions.md).

## For contributors

When modeling conventions become agreed and implemented across the organization, update this document to describe **current reality only**. Do not invent modeling rules ahead of adoption.
