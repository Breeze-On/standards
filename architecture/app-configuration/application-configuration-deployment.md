<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: AppConfiguration -->
# Application Configuration deployment

Owner: Architecture

Standard mechanism for promoting Application Configuration between environments (Local → DEV → TEST → PP → PROD).

Decision: [ADR-017](../../decisions/ADR-017-application-configuration-deployment.md). Portable JSON: [`docs/data-portability.md`](../../docs/data-portability.md) § Application Configuration JSON.

## Purpose

Exported JSON is **Application Configuration State**. Import **synchronizes** the selected Application so participating sections match the file.

This is **not** backup/restore and **not** merge. Applications and Business Entities JSON remain merge/upsert; Application Configuration is a separate semantic family.

Synchronize is **section-participation based** ([ADR-017](../../decisions/ADR-017-application-configuration-deployment.md)):

| | Meaning |
| --- | --- |
| **Participating section** (JSON key present, including empty) | Synchronizes **completely** — create / update / remove by Code for that section |
| **Omitted section** (JSON key absent) | Does **not** participate — intentionally skipped; target left unchanged |
| **“No partial imports”** | No subset-of-Codes and no merge-style behavior **inside** a participating section. Omitted sections are allowed and expected. |

**Examples (allowed):** `dataEntities` present while `variables` omitted; `variables` present while `securityGroups` omitted; `processFramework` present while other optional sections omitted.

**Not allowed:** importing only some Codes within a present `securityGroups` / `variables` / `processFramework` / `dataEntities` section.

## Principles

| Principle | Rule |
| --- | --- |
| Synchronize | Create Codes in file not in target; update matched Codes; remove Codes in target not in file |
| Code is identity | Match configuration objects by `Code` within the Application |
| Application identity | Envelope uses `applicationUniqueCode` (`UniqueCode`); never Application GUID |
| GUIDs stay local | Never export environment GUIDs; resolve Codes → target GUIDs on import |
| No deployment-target identity in payload | **Portable Application Configuration artifacts must not contain deployment-target identity. Deployment-target selection belongs to the import context and not to the portable payload.** Do not put Business Entity Code, ApplicationEnabledGUID, or other target keys in portable JSON to decide where rows land. |
| No rename detection | In portable JSON, a Code change = remove old + create new. EAC **Edit Data Entities** can rename `Code` in place (GUID stable); update deployment/seed JSON deliberately after such renames so sync still matches |
| SortOrder | Exported and synchronized |
| Transactional | Validate → plan → confirm → apply all-or-nothing |

### Portable identity vs deployment target vs persistence ownership

| Concept | Meaning | Examples |
| --- | --- | --- |
| Portable configuration identity | Stable Codes that identify objects inside the Application payload | Variable `code`; SG `attributeCode`; Data Entity / PF Codes |
| Deployment target identity | Which Application Enabled / Business Entity receives materialization at import/export time | Operator-selected AE on `/app-configuration`; seed require-BE → AE GUID; sync SP `@ApplicationEnabledGUID` |
| Persistence ownership | Database owner columns after materialization | Variable definitions → `ApplicationGUID`; Variable values → `ApplicationEnabledGUID`; SG physical rows → `ApplicationEnabledGUID` |

## Portable unit (current)

- Envelope deployment identity is the **Application** (`UniqueCode`).
- Business Entity / Application Enabled selection on `/app-configuration` is the **deployment target** for context-owned sections (Variable **values** export/import). It is **not** part of portable Variable value identity and must not appear in the Variable payload.
- Definitions owned by `ApplicationGUID` (Data Entities + Columns, Process Framework Roles / Steps / Options + metadata columns, Variable **definitions**) remain Application-scoped synchronize ([ADR-016](../../decisions/ADR-016-data-entity-ownership.md), [ADR-019](../../decisions/ADR-019-process-framework-metadata.md)).

### Operator hazards — sync scope by section

- When `variables` participates: **definitions** synchronize Application-wide; **values** full-replace **only** for the selected Application Enabled context. Sibling enablement values are not updated. Definition removal still cascades values for removed Codes across all enablements (Application-scoped definition ownership).
- When `securityGroups` participates, portable definitions (by `attributeCode`) materialize onto **every enabled** Business Entity for that Application (intentional fan-out; source BE is not in the payload).
- `languages` still embeds `businessEntityCode` in the portable payload today (**follow-up** under the no-deployment-target-in-payload rule; not yet remodeled).

Import Summary must surface Variable selected-context scope, SG fan-out, and definition-remove cascade when those apply.

## Included / Excluded / Separate deployment

| Classification | Contents |
| --- | --- |
| **Included** (App Config JSON when section participates) | Data Entity **configuration** (definitions + columns); Process Framework Roles / Steps / Options + metadata columns + **metadata values** (incl. TEXT language maps); Variables **definitions** + **values** (incl. TEXT language maps); Security Groups **portable definitions** (AttributeCode / portable Name / Description / Metadata / SortOrder — materialized per enabled BE as configuration-owned APPSG); **Enabled languages** (`languages` — replace per context; `en-CA` required) |
| **Excluded** from App Config JSON | Data Entity **row** data; Security Group **memberships**; environment GUIDs; runtime / audit data |
| **Separate deployment path** | **Translations Excel** (DE row Descriptions; also PF labels / PF TEXT metadata / Variable TEXT — dual path with JSON language maps where those kinds also travel in App Config JSON). SG members: kind `breezeon.eac.security-group-members`. DE Values Excel: [ADR-018](../../decisions/ADR-018-data-entity-values-excel-portability.md). |

**Replace (not merge):** Participating sections replace target state. Target-only translator languages/values for participating PF/Variables/Languages sections are removed. Import Summary warns.

Contract detail: [`docs/data-portability.md`](../../docs/data-portability.md).

## Section participation (current)

| Section | In JSON | Synchronized |
| --- | --- | --- |
| `dataEntities` | Yes (required) | Always — complete section sync |
| `securityGroups` | Export always from the selected Application Enabled; import when present | Complete sync when key present (incl. `[]`) — AttributeCode definitions materialize to all enabled BEs; **skipped** when omitted. Export uses the selected context’s portable fields (convention Names may differ per BE; no cross-context drift fail). |
| `variables` | Export always as `{ definitions, values }` for the selected AE’s values; import when present | Definitions Application-wide + values for selected Application Enabled only when key present (both arrays required); **skipped** when omitted. Legacy `businessEntityCode` on values ignored. |
| `processFramework` | Export always as nested tree; import when present | Complete sync of participating nested owners when key present; **skipped** when omitted |
| `languages` | Export always; import when present | Complete replace of enabled languages for listed contexts when key present; **skipped** when omitted. Residual deployment-target-in-payload risk (follow-up). |

Legacy schemaVersion **1** flat keys (`processMetadataColumns` / `roles` / `steps` / `options`) are still accepted on import (dual-read). schemaVersion **2** nested PF with BE-keyed `securityGroups` is dual-read on import. Export writes schemaVersion **3** (nested PF + AttributeCode-only `securityGroups`). Non-empty legacy `systemConfiguration` is rejected (replaced by `variables`).

### Omitted-section warnings (Import Summary)

When an optional section key is **absent**, Import Summary shows a **Warning** (does not block Synchronize), for example:

- Variables section omitted → “Variables will not be updated.”
- Security Groups section omitted → “Security Groups will not be updated.”
- Process Framework section omitted → “Process Framework will not be updated.”

Translations are never part of App Config JSON participation (Excel / dual-path); omission of Translations is not an App Config JSON warning.

### Process Framework sections

- Canonical ownership: metadata columns live under `processFramework.{steps|options|roles}.metadataColumns`; row data under `.values`. Match keys after normalize: columns `(code, owner)`; roles/steps `code`; options `(stepCode, code)`. Cross references are Codes (`roleCode`, `stepCode`, `nextStepCode`, `dataEntityCode`); GUIDs are never in the file.
- Sync order in the single transaction: metadata columns → roles → steps → options; removals run in reverse. Removing a metadata column is **always allowed** and cascades translations → values → column (no in-use block). Removing a Step / Role is blocked while a remaining Option / Step references it. A `DDL` column's `dataEntityCode` must match a Data Entity of the Application, and that Data Entity cannot be removed while a `DDL` column references it.
- Metadata values travel in each Role / Step / Option `metadata` object keyed by column Code. `PEOPLEPICKER` values are `externalObjectId` strings (never `userGuid`); `DDL` values are Data Entity row Codes; `TEXT` is a language map. Decision: [ADR-019](../../decisions/ADR-019-process-framework-metadata.md). Field tables: [`docs/data-portability.md`](../../docs/data-portability.md#process-framework-sections).

## Removal safety

- Removing a Data Entity is blocked when any rows exist for that entity in **any** Application Context.
- Removing a Column is **always allowed**; associated row metadata is deleted, then the column (same cascade as Settings Save).
- Column `type` is immutable on update; a type change for an existing Code is a validation failure.
- Column `decimals` (0–10) applies to `DECIMAL` only (default 2 when omitted); `DATE` is a first-class type alongside `DATETIME`.

## Import UX (current)

1. Upload JSON (in memory; size-limited).
2. Validate file-level schema / application match (toasts on hard file failures — summary never opens).
3. Build sync plan; open standard **Import Summary** (`BoImportSummaryDialog`) with App Config **custom** Changes Summary (`ChangesSummaryContent`) + Errors and Warnings. See [Import Analysis Summary](#import-analysis-summary).
4. Administrator confirms **Synchronize** (disabled when Errors exist or there are no changes). Warnings do not block.

**Process Framework warnings (non-blocking):** when `processFramework` participates, Import Analysis may warn for graph lint (no terminal Step; unreachable Steps from Entry Step = lowest `sortOrder`; Step with Role and zero Options) and for Role `securityGroupAttributeCode` values missing from the file’s `securityGroups` when that section also participates. See [process-framework README](../process-framework/README.md).
5. Apply in one SQL transaction, or apply nothing.

Pattern: [import-summary.md](../../docs/ui/patterns/import-summary.md).

## Import Analysis Summary

Authoritative aggregation model for Application Configuration synchronize review. Implementation: EAC `ApplicationConfigurationSyncSummaryMapper`. Planner still tracks per-code create/update/remove for apply; the summary only rolls counts up. Object codes (`role0`, `step-description`, …) **never** appear as Item.

### Aggregation key

**Entity · Item · Type** — display columns: Entity · Item · Type · New · Updated · Deleted. Omit rows where all three measures are zero.

### Entity (fixed sort order)

1. Data Entity  
2. Process Framework  
3. Security Group  
4. Variables

### Item

| Entity | Item |
| --- | --- |
| Data Entity | Business name (`description` when non-empty, else `code`). One row per entity with entity-level changes. |
| Process Framework | Steps → Options → Roles (fixed order) |
| Security Group | always `Group` |
| Variables | always `Variable` |

### Type (sort: Values, then Settings)

| Entity | Values | Settings |
| --- | --- | --- |
| Process Framework | `values` arrays | `metadataColumns` for that owner |
| Data Entity | entity-level create/update/delete only (column counts omitted) | not used |
| Security Group | always Values | none today |
| Variables | `variables.values` | `variables.definitions` |

### Sort within Entity

1. Item order (PF: Steps → Options → Roles; Data Entity: file `sortOrder` then name)  
2. Within Item: Values before Settings  
3. Entity block order as above

### Example

```text
Process Framework | Steps   | Settings | 3 | 0 | 0
Process Framework | Options | Settings | 1 | 0 | 0
Process Framework | Roles   | Settings | 1 | 0 | 0
Process Framework | Roles   | Values   | 3 | 0 | 0
```

Shared dialog columns are **not** forced to Entity/Item/Type org-wide; App Config supplies custom content while retaining New / Updated / Deleted measures.

## Planned / not shipped — feature participation rule

Until every Application Configuration section is implemented, any **new** App Configuration feature introduced into EAC must define in the same design/change set:

1. Export behavior  
2. Import behavior  
3. Synchronization behavior  
4. Code matching rules  

and must extend the envelope, planner, apply path, and this documentation. Shrink or remove this subsection as sections become current reality. Normative decisions: [ADR-017](../../decisions/ADR-017-application-configuration-deployment.md), [ADR-006](../../decisions/ADR-006-application-context-ownership.md).

## Create-time platform defaults

Creating an Application Context (`P_POST_EACApplicationsEnabled`) atomically ensures a fixed platform baseline via `P_POST_EACApplicationsEnabledSeedDefaults` (insert-if-absent; never overwrite): Application-scoped Process Framework metadata columns + Variable definitions, AE-scoped Security Groups `INITIATE` / `REPORT` / `ADMIN`, and `en-CA`. This is **not** portable product configuration and does not invoke synchronize-by-Code. EAC AA: [`docs/db-model.md`](https://github.com/Breeze-On/breezeon-system-admin-eac/blob/main/docs/db-model.md) § Create-time platform default App Configuration.

## Local Docker seed

Product local `dev-reset` applies the same deployment JSON after Applications/BE/enablement for **this** product's `seed/eac/` via EAC `scripts/seed-product-owned.ps1` + `tools/BreezeOn.Eac.LocalAppConfigurationSeed` (validator + synchronizer + `P_POST_EACApplicationConfigurationSync`; enablement seed also calls `P_POST_EACApplicationsEnabledSeedDefaults` because it bypasses the create SP). The files live in each **consuming application's** `seed/eac/` folder (e.g. `breezeon-corp-fin-inv/seed/eac/`), not in EAC. **No sibling discovery/merge** — each product passes its own seed directory explicitly. Product apps must not carry EAC SQL configuration seeds. This is **local sandbox only** — never hosted **DEV / UAT / PRD**. Standards: [data-portability.md](../../docs/data-portability.md) § Per-application `seed/eac` · [local-database.md](../../docs/local-database.md). Product details: EAC [`sql/seed/README.md`](https://github.com/Breeze-On/breezeon-system-admin-eac/blob/main/sql/seed/README.md).

## Related

- Operations: [`runbooks/eac-application-configuration-deployment.md`](../../runbooks/eac-application-configuration-deployment.md)
- Product surface: [architecture/applications/eac.md](../applications/eac.md)
- Data Entities: [architecture/data-entities/README.md](../data-entities/README.md)
- Process Framework: [architecture/process-framework/README.md](../process-framework/README.md)
