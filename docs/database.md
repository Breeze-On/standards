<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: Database -->
# Database standards

Owner: Engineering

Current conventions for relational databases in Breeze On applications.

## Platform

- **Engine:** Microsoft **SQL Server** / **Azure SQL** (Transact-SQL).
- Application `sql/current_model` scripts are authored in **T-SQL** for Azure SQL Database / SQL Server.
- Do not introduce a second relational engine for the same application without an explicit org decision and STANDARDS update.

## Local development

Routine local work uses a **SQL Server Docker sandbox** (not Azure SQL). Pattern, templates, and init expectations: [local-database.md](local-database.md). Starter files: [`templates/local-sql/`](../templates/local-sql/). Environment names: [environments.md](environments.md). Decision: [ADR-003](../decisions/ADR-003-azure-sql-with-local-docker-sql.md).

## Hosted Azure SQL (Managed Identity)

Data-owning apps on App Service use connection string **`SQLAzureConnection`** with `Authentication=Active Directory Managed Identity` ([architecture/security.md](../architecture/security.md), [hosted-deployment.md](hosted-deployment.md)). SHARED-UI `AddBreezeOnSqlIdentityConnection` background-warms that Identity SQL path at process start so interactive `/signin-oidc` does not pay cold first-open / MI latency ([authentication-standard.md](../architecture/identity-and-authentication/authentication-standard.md) § SQL / Managed Identity connection warmup).

**Required (SqlClient 7+ — do not skip):**

1. NuGet **`Microsoft.Data.SqlClient.Extensions.Azure`** (same major/minor as `Microsoft.Data.SqlClient`)
2. Register `ActiveDirectoryAuthenticationProvider` **before** any SQL open (including EF `Database.Migrate()`)

MI grant + connection string alone are **not** sufficient. Missing the extension crash-loops container startup and commonly surfaces as Free F1 **QuotaExceeded**.

## String columns (NVARCHAR)

- Use **NVARCHAR** for variable-length Unicode strings on all standard business columns.
- Do **not** use `VARCHAR` for those columns unless an explicit exception is documented for that column.
- Do **not** use `NVARCHAR(MAX)` as the default for ordinary business columns unless explicitly decided for that column.

### Default lengths

| Column kind | Default length | Rule |
| --- | --- | --- |
| **Code** (column named `Code`, or explicitly designated a code) | **30** | Unless a different length is specified for that column |
| **Non-Code** strings | **600** | Unless a different length is specified for that column |

**Documented Code length exceptions** (record also in the product `docs/db-model.md`):

| Table / column | Length | Reason |
| --- | --- | --- |
| `System.EACBusinessEntitiesTypes.Code` | **250** | Business entity type codes may be longer descriptive identifiers |
| `System.EACBusinessEntities.Code` | **250** | Hierarchy codes may include geographic / multi-segment business keys |

## Nullability (NOT NULL)

Apply `NOT NULL` when the **model requires a value** — not only for primary keys and GUID columns.

| Rule | Guidance |
| --- | --- |
| **Required by model** | Columns the application always writes and reads as present (flags, status, sort order, required codes, audit columns, most Identity/Security attributes) are **`NOT NULL`**. |
| **New natural / business keys** | New tables: natural keys that carry a **UNIQUE** constraint (e.g. `Code`, `UniqueCode`) should generally be **`NOT NULL`**. Prefer this over “nullable UNIQUE” (which allows a single NULL). |
| **Optional attributes** | Columns that are truly optional remain **NULL**-allowed; document intentional optionality in `docs/db-model.md`. |
| **Do not** | Do **not** use the obsolete rule “NOT NULL only on PK / GUID / audit.” That rule did not match platform practice. |

**Audit columns:** the four [mandatory audit columns](#mandatory-audit-columns) are always **`NOT NULL`**.

Tightening existing nullable natural keys on shipped tables is a **separate migration decision** (not automatic).

## Mandatory audit columns

Every **transactional business table** (tables that hold business records created and changed by users or application processes) must include these four columns:

| Column | Type | Nullability |
| --- | --- | --- |
| `CreatedBy` | `NVARCHAR(600)` | `NOT NULL` |
| `CreatedDate` | `DATETIME2` | `NOT NULL` |
| `LastUpdatedBy` | `NVARCHAR(600)` | `NOT NULL` |
| `LastUpdatedDate` | `DATETIME2` | `NOT NULL` |

Rules:

1. **Always `NOT NULL`.** These four columns follow the [Nullability](#nullability-not-null) “required by model” rule.
2. **Create** populates **all four** columns (`LastUpdatedBy` / `LastUpdatedDate` equal the created values on insert).
3. **Update** refreshes **only** `LastUpdatedBy` and `LastUpdatedDate`. `CreatedBy` and `CreatedDate` are never changed after insert.
4. **Actor** (`CreatedBy` / `LastUpdatedBy`) is the **logged-in user** (or other authenticated principal) when authentication exists.
5. **`LOCAL` actor stamp — intentional vs accidental:**
   - **Intentional:** Local Docker seed tools, App Configuration sync seed, and other **local-sandbox** callers may pass `@Actor = N'LOCAL'` (or rely on documented SP fallback) when no interactive user exists.
   - **Accidental:** Hosted / authenticated product paths must pass a real actor. Long-term direction is to **eliminate silent `LOCAL` fallback** in write SPs (reject null/blank `@Actor`) once callers are audited.
   - **Current EAC write SPs with silent fallback:** `P_POST_EACApplicationConfigurationSync`, `P_POST_EACBusinessEntity`, `P_POST_EACBusinessEntityType`, `P_POST_EACDataEntities*`, `P_POST_EACDataEntity`, `P_POST_EACProcessMetadata*`, `P_POST_EACSecurityGroupsSave`, `P_POST_EACStep*`, `P_POST_EACVariablesSave`, `P_POST_EACVariableValuesSave`. Do not redesign these SPs in this change set; track removal of fallback as a follow-on.
6. **Migrations** that add these columns to an existing table must **backfill** existing rows first, then enforce `NOT NULL`.
7. **No exceptions** unless formally documented and approved for that table (record the exception in the product `docs/db-model.md` and, if it sets a pattern, an ADR).
8. Audit values are **system-managed**. They are not part of user-facing import/export file formats ([data-portability.md](data-portability.md)).

Decision record: [ADR-005](../decisions/ADR-005-mandatory-transactional-audit-columns.md). Product `sql/current_model/`, `docs/db-model.md`, and `sql/seed/` must reflect these columns in the same change set.

## Application data access

Platform doctrine reflects **shipped practice** (not “EF only”):

| Pattern | Use when |
| --- | --- |
| **EF Core `SaveChanges`** | Straightforward CRUD and simple filter catalogs; audit stamped by the application layer before save |
| **Stored procedures** | Bulk / JSON-set operations, multi-statement cascades, hierarchy retrieval, cycle checks, paging contracts (`@FiltersJson`), synchronizers, and other advanced business operations |

- Prefer EF for simple single-entity writes when no multi-statement or set logic is required.
- Prefer SPs when the operation is multi-statement, set-oriented, JSON-driven, hierarchical, or already established as the module’s write path (EAC `System.P_*` is the reference).
- Product `docs/db-model.md` should state which surfaces use EF vs SP and why for non-obvious cases.
- **Platform library SQL:** `breezeon-system-shared-ui` identity/authorization framework executes **parameterized** SQL against `Identity` / `Security` (and related platform tables). UI controls in `BreezeOn.UI` do **not** talk to SQL ([ADR-004](../decisions/ADR-004-breezeon-ui-abstraction-layer.md), [ADR-008](../decisions/ADR-008-query-driven-data-retrieval.md)).

### Stored procedure naming (when used)

When a product introduces stored procedures under the EAC-owned **`System`** schema (or another app schema), use:

**Pattern:** `P_GET_<AppCode><PascalName>` or `P_POST_<AppCode><PascalName>`

| Part | Rule |
| --- | --- |
| Prefix | `P_GET_` (read) or `P_POST_` (write / delete) — underscore only after `GET` / `POST` |
| App code | Friendly application code in capitals with no separators (e.g. **`EAC`**, **`HRM`**) immediately after the prefix |
| Name | PascalCase: capital letter on every word; **no spaces and no underscores** |
| Delete | Append **`Delete`** to the PascalCase name (not `_Delete`). Example: upsert `P_POST_EACBusinessEntity`, delete `P_POST_EACBusinessEntityDelete` |

| Kind | Example |
| --- | --- |
| **Read** | `System.P_GET_EACBusinessEntitiesHierarchy` |
| **Write (upsert)** | `System.P_POST_EACBusinessEntity` |
| **Delete** (when separate from upsert) | `System.P_POST_EACBusinessEntityDelete` |
| **Delete (types)** | `System.P_POST_EACBusinessEntityTypeDelete` |

Prefer one upsert POST plus a dedicated delete procedure when delete semantics differ (for example recursive hierarchy delete). Pass the audit actor as a parameter (for example `@Actor`) so procedures can stamp mandatory audit columns. Document each procedure in the product `docs/db-model.md`. Script file names should match the procedure name (e.g. `System.P_POST_EACBusinessEntityDelete.sql`).

**Status Report exception:** product-owned `{AppSchema}.P_GET_StatusReport` is the locked name (no app-code infix). Do **not** rename it to `P_GET_<AppCode>StatusReport`. Implementation: [Status Report stored procedure implementation](#status-report-stored-procedure-implementation) · [status-report.md](ui/patterns/status-report.md).

### Platform Identity procedure (People Picker — one-off)

`Identity.P_GET_UsersComponentValues` (`breezeon-system-shared-ui` `sql/identity/current_model/`) is a **documented one-off** exception for the platform `BoPeoplePicker` control:

- Active users only (`IsEnabled = 1`); result projection does **not** include `IsEnabled`.
- Hard **TOP 100** (`@MaxItems` clamped 1..100).
- `@ExcludeUserGuids` / `@ResolveUserGuids`: **JSON array of GUID strings only** (no CSV / dual formats).
- Returns `UserGUID`, `DisplayName`, `Email`, `UserPrincipalName`, `DisplayText` — never `UsersId` as a selectable key.

Do **not** treat this name as the start of a `P_GET_*ComponentValues` family across schemas. Any future lookup procedure requires its own justified need (this section / [query-driven-retrieval.md](ui/controls/query-driven-retrieval.md)).

### Consumer Data Entity lookup

`System.P_GET_EACDataEntityLookupValues` (`breezeon-system-admin-eac` `sql/current_model/`) is a **justified lookup procedure** for product apps consuming Data Entity rows. It is **not** a `*ComponentValues` family member and not a template for per-app lookup SPs. Decision: [ADR-023](../decisions/ADR-023-consumer-data-entity-lookup.md); contract: [using-data-entities.md](../architecture/data-entities/using-data-entities.md).

**Lookup Projection (third EAC capability):** `System.F_GET_EACDataEntityLookupProjection` is the joinable, set-based contract for query-driven lists and export. It returns raw **Code**, **Description**, and **`MetadataJson`** (same sparse `{ code, value }` array as Search/Resolve). It is **not** a Status Report feature (Status Report is the first consumer). Product SPs `LEFT JOIN` / `CROSS APPLY` this function by name. They **must not** join `System.EACDataEntities*` tables. Do **not** use Search/Resolve procedures as projection. Display formatting stays in the consumer query.

- `@Mode` = `Search` (**TOP 100**, `@MaxItems` clamped 1..100; `@SearchText` on Code or display Description) or `Resolve` (`@ResolveCodesJson` — JSON string array, first 100 exact Codes).
- Keyed by `@ApplicationEnabledGUID` + `@DataEntityCode` (Code, not GUID) + `@LanguageCode` + `@UserGUID`.
- `@SortField` (Search only): `SortOrder` default (`SortOrder` ASC, then Code); `Code` / `Description` are explicit caller overrides (INV Supplier / `suppliers` → Description). Null/empty/unknown → SortOrder. Resolve always orders by Code.
- Returns `Code`, `Description` (language → `en-CA` → Code; never blank), and **`MetadataJson`** (`[{ "code", "value" }]` by column Code; `'[]'` when none).
- Authorization fails closed to an empty set.
- Consumed only through SHARED-UI `IBoDataEntityLookupQueries`. Product apps do **not** query `System.EACDataEntities*` or reuse `P_GET_EACDataEntitiesRows` for typeahead.

**Batch hydrate (Process View / multi-field):** `System.P_GET_EACDataEntityValuesBatch` resolves many Data Entity Codes × many row Codes in one round-trip under one AE. Caps and contract: [using-data-entities.md](../architecture/data-entities/using-data-entities.md). Consumed via SHARED-UI `ResolveBatchAsync` only. Not a projection contract.

## Query-driven paged list stored procedures

Standard: [query-driven-retrieval.md](ui/controls/query-driven-retrieval.md) · [ADR-008](../decisions/ADR-008-query-driven-data-retrieval.md).

When a dataset is a filterable / sortable / paged list **and** a stored procedure is justified (a documented need, per [Application data access](#application-data-access)):

- **One primary retrieval contract per dataset.** The procedure returns the page of rows, `TotalCount`, Nested View children when hierarchical, and optional metadata.
- **Parameter pattern:**

| Parameter | Role |
| --- | --- |
| `@Keyword` | Free-text keyword filter. For **Status Report** `{AppSchema}.P_GET_StatusReport`, Keyword **must** match user-visible searchable fields (composed Request Number per ADR-027, people DisplayName, etc.) — [status-report.md § Keyword](ui/patterns/status-report.md#keyword-locked--server-contract) |
| `@FiltersJson` | Typed filters (`In` / `Equals` / `Contains`) as JSON — see [FiltersJson schema](#filtersjson-schema) |
| `@PageNumber` / `@PageSize` | Pagination (applied **after** filter and sort) |
| `@SortColumn` / `@SortDirection` | Sort request |
| `@TotalCount` `OUTPUT` | Rows matching the filter before pagination |
| `@IncludeFilterMetadata` (optional / reserved) | Advanced only — filter metadata on **initial load**; most pages use EF FilterCatalog instead |

- **Pipeline:** Filter → Sort → Pagination.
- **Sort whitelist:** only known columns sort; an unknown `@SortColumn` / `@SortDirection` falls back to a **safe default** (never concatenated into SQL).
- **Status Report default sort (scoped):** when the UI submits no explicit user sort, SHARED-UI sends `RequestedDate` / `DESC` and the product `{AppSchema}.P_GET_StatusReport` orders accordingly. Do **not** broaden this default to unrelated list SPs — [status-report.md](ui/patterns/status-report.md).
- **Status Report Keyword / materialization (scoped):** Keyword display-parity + Searchable-column coverage + no multi-statement CTE for Count+page — [status-report.md § Keyword](ui/patterns/status-report.md#keyword-locked--server-contract). Document field list in product `docs/db-model.md`. Body rules: [Status Report stored procedure implementation](#status-report-stored-procedure-implementation).
- **Do not default to a companion FilterOptions procedure.** Prefer EF Core / app-service **FilterCatalog** queries for simple distinct catalogs; `@IncludeFilterMetadata` only for advanced primary contracts.
- **Forbidden:** generic distinct-values procedures that take schema / table / column names.
- A documented need is still required to introduce **any** procedure; document it in the product `docs/db-model.md` (secondary contracts and exceptions need a recorded rationale).

### FiltersJson schema

Canonical JSON for `@FiltersJson`, aligned with `BoQueryFilter` / `BoQueryFilterOperator` in `BreezeOn.UI.Query`. **Host owns** serialization; the SP owns whitelist of `Field` values and safe SQL composition.

**Shape:** JSON array of objects:

| Property | Type | Meaning |
| --- | --- | --- |
| `Field` | string | Whitelisted filter field name (product-defined) |
| `Operator` | string | `In` \| `Equals` \| `Contains` (enum name) |
| `Values` | string array | One or more values; empty clauses are omitted by the host |

**Single filter (Equals):**

```json
[{ "Field": "Status", "Operator": "Equals", "Values": ["Active"] }]
```

**Multi-select (In):**

```json
[{ "Field": "Code", "Operator": "In", "Values": ["APP1", "APP2"] }]
```

**Multiple filters:**

```json
[
  { "Field": "Code", "Operator": "In", "Values": ["APP1", "APP2"] },
  { "Field": "Description", "Operator": "Contains", "Values": ["pay"] }
]
```

**SP expectations:** ignore or reject unknown `Field` / `Operator` per product contract (document in `docs/db-model.md`); never concatenate unchecked values into SQL. Keyword (`@Keyword`) is separate from `@FiltersJson`.

### Status Report stored procedure implementation

Authoring rules for product `{AppSchema}.P_GET_StatusReport`. UI behavior stays in [status-report.md](ui/patterns/status-report.md). This subsection does **not** replace ADR-008 or ADR-027; it states how the procedure body must implement them.

**Required parameters (universal — every product, always)**

| Parameter | Role |
| --- | --- |
| `@Keyword` | Visible-value contains-match (see Keyword) |
| `@FiltersJson` | Typed filters applied **before** sort and page (Table column filters). May be unused until enabled; still present. Status filter is a UI placeholder until enabled |
| `@PageNumber` | 1-based; invalid / `< 1` → `1` |
| `@PageSize` | Applied after filter and sort. Interactive clamp is product-documented. Invalid / `< 1` → safe default |
| `@SortColumn` / `@SortDirection` | **Semantic** FieldKey whitelist (below) — not UI BD `fieldCode` |
| `@ApplicationEnabledGUID` | Current Application Context scope |
| `@UserGUID` | Caller for Lookup Projection authorization. **Always present** — not added only when the app currently has lookup columns |
| `@LanguageCode` | Caller language for Lookup Projection Description. **Always present** |
| `@TotalCount` `OUTPUT` | Count **after filter, before pagination** |

Rationale for `@UserGUID` / `@LanguageCode` on every Status Report SP: almost all applications consume Data Entities; projection authorization depends on user context; projection language depends on language context; one platform signature; no per-app drift.

Optional product parameters (for example a live formatter digit width) are allowed when they are **query inputs**, not persisted Process fields. Document them in product `docs/db-model.md`.

**Paging**

Pipeline: **Filter → Sort → Pagination**. Count after filter, before page. SHARED-UI table default before viewport attach is `15`; Cards page size is a UI concern (platform 5), not an SP default change.

**Sorting**

- `@SortColumn` is the **semantic FieldKey** of a sortable Status Report column (for example `RequestNumber`, `Project`), plus locked hidden `RequestedDate`. It is **not** a UI BD `fieldCode` (`FIELD-001`) and **not** a storage column name when display differs.
- Map FieldKey → visible expression in a static `CASE` (for example `@SortColumn = N'RequestNumber'` → `RequestNumberDisplay`). `@SortDirection` is `ASC`/`DESC`, not a FieldKey.
- Unknown column or direction → `RequestedDate DESC`.
- Never concatenate `@SortColumn` into SQL. Use a static `CASE` (or equivalent) whitelist.
- After the requested sort, apply secondary `RequestedDate DESC` when it is not the primary key, then tie-break on `ProcessGUID`.
- `ORDER BY` uses the **same visible expressions** the user sees (composed Request Number, people DisplayName, composed lookup text, numeric aggregates).

**Calculated fields (generic)**

If a calculated value is SQL-expressible, is displayed on Status Report, and participates in Keyword searching, sorting, filtering, export, or paging, **it belongs in this procedure** (`RequestNumberDisplay`, aggregated monetary values, counts, other SQL-expressible projections). Product formulas stay in product `docs/db-model.md`. Host-side calculation is allowed **only** when the value cannot reasonably be expressed in SQL; the exception must be documented and must preserve Filter → Sort → Page and export parity (full filtered set before page — never current-page sort).

**Lookup Projection (consume EAC contract)**

**LEFT JOIN** / `CROSS APPLY` `System.F_GET_EACDataEntityLookupProjection(@ApplicationEnabledGUID, @DataEntityCode, @LanguageCode, @UserGUID)` by **contract name** for each lookup column. Use **LEFT JOIN** so an empty projection (unauthorized, unknown entity) does **not** drop process rows — fall back to stored Code. Compose application `displayFormat` in this procedure from raw `Code` and `Description` using the same rules as `BoDropDownSelection.FormatDisplay` (`description` / `code` / `code-description` as `"{Code} - {Description}"`). Do **not** join EAC implementation tables. Do **not** search, sort, or filter stored Code when the UI shows Description or `Code - Description`.

**Table `@FiltersJson`**

Apply typed filters **before** sort and pagination (same pipeline as Keyword). `Field` is the semantic FieldKey. Lookup Equals/Contains and text Contains match the **formatted visible string** the user sees — not persisted Code. Do not filter the already-paged page in the host.

**Keyword / visible-value search**

Contains-match on **user-visible** searchable fields only (composed Request Number, people `DisplayName`, **formatted** lookup text). Do **not** search raw `Sequence` or treat prefix-only `SequenceDisplay` as a substitute for the composed Request Number. Do **not** search persisted lookup Code when the column displays Description or `Code - Description`. Fallback (EF / in-process) must use the **same** field set and the SHARED-UI Lookup Projection API (not Search/Resolve).

**Visible-value sort parity**

`ORDER BY` uses the same projected display expressions the user sees (composed Request Number, people DisplayName, visible dates / lookup text). Do not sort Request Number by storage `Sequence` or `SequenceDisplay` alone.

**Request Number / `RequestNumberDisplay`**

- Semantic SSOT is shared `IRequestNumberFormatter` ([ADR-027](../decisions/ADR-027-request-number-and-sequence-allocation.md) · [generate-sequence-capability.md](../architecture/process-runtime/generate-sequence-capability.md)): null `Sequence` → `SequenceDisplay + "DRAFT"`; otherwise `SequenceDisplay + Sequence` formatted with `ProcessSequenceOptions.Digits` (**pad, never truncate**); empty display allowed. Applications must not invent an alternate formatter.
- Status Report SQL **must remain semantically identical** to that formatter. Drift is a defect.
- Compute the composed value **once** per row (for example `CROSS APPLY`) and reuse it for Keyword, sort, and the result. Name the alias `RequestNumberDisplay`.
- `RequestNumberDisplay` is a **query projection alias and result field only**. It is **not** a persisted column, **not** a Process/extension field, and **not** a business-owned stored value. No persistence model changes.
- Digit width is **not** a Status Report standard. It is product `ProcessSequenceOptions` (formatter configuration). Product `docs/db-model.md` may record the app’s current configuration as an implementation note. Prefer the host passing the live digit width into the procedure when the product needs configurability without an SP edit.

**Deterministic paging**

After the requested sort (and Status Report secondary `RequestedDate DESC` when it is not the primary key), tie-break on unique `ProcessGUID` so `OFFSET/FETCH` cannot skip or duplicate rows between executions.

**Required result columns**

Every page and export result set includes `ProcessGUID`, `ApplicationEnabledGUID`, `RequestNumberDisplay`, `RequestedDate`, plus product semantic FieldKey projections.

**Export**

SHARED-UI `BoStatusReportPage` export sends `PageNumber = 1` and `PageSize = 2147483647` (`int.MaxValue`). Treat that sentinel as **all filtered rows**: skip the interactive page-size clamp; do **not** apply a silent `FETCH` cap. Distinct from [data-portability.md](data-portability.md). Export cells use the **same visible values** as Cards/Table (formatted lookup text, composed Request Number).

**Query-driven architecture**

One primary retrieval contract per Status Report. No companion FilterOptions SP. No generic distinct-by-schema/table/column procedures. UI controls do not call SQL ([ADR-004](../decisions/ADR-004-breezeon-ui-abstraction-layer.md) · [ADR-008](../decisions/ADR-008-query-driven-data-retrieval.md)).

**Allowed**

- `#temp` / table variable / a single statement for count + page
- Static `CASE` sort whitelist with a safe default
- EF / in-process fallback with **identical** Keyword coverage and semantic FieldKey sort names, using Lookup Projection (not Search/Resolve)
- Host-side sort **only** for documented non-SQL-expressible calculated columns (full filtered set, then page)

**Disallowed**

- Multi-statement CTE reused for count + page
- Dynamic SQL concatenation of `@SortColumn` / `@SortDirection`
- Keyword, sort, or `@FiltersJson` on storage-only names while the UI shows composed values
- Product joins to `System.EACDataEntities*`
- Repurposing Search/Resolve as list projection
- Omitting `@UserGUID` or `@LanguageCode` because the app “has no lookups yet”
- Using UI BD `fieldCode` values as `@SortColumn`
- Persisting Request Number / `RequestNumberDisplay`
- Client-side sort of the current page
- Filtering the already-paged page in the host
- A Status Report–standard fixed digit width (digits belong to the formatter)

## Shared System schema ownership

- The SQL schema **`System`** holds platform administration / shared catalog tables owned by **EAC** (Enterprise Administration Center).
- Other applications **consume** those registry values (for example via `ApplicationGUID`); they must **not** fork duplicate application-catalog tables.
- Concrete table inventory lives in the EAC product [`docs/db-model.md`](https://github.com/Breeze-On/breezeon-system-admin-eac/blob/main/docs/db-model.md) (`breezeon-system-admin-eac`; ) and `sql/current_model/` — not in this file.
- **Consumer Application Context Bootstrap:** product apps call EAC-owned `System.P_GET_EACApplicationAccessContext` through SHARED-UI `IBoApplicationAccessBootstrap` — they do not author parallel System SPs or fork registry tables ([architecture/app-context/](../architecture/app-context/README.md), [ADR-022](../decisions/ADR-022-consumer-application-context-bootstrap.md)).

## Primary keys, GUID columns, and relationships

Standing platform rules (also summarized in [naming.md](naming.md)):

| Concept | Rule |
| --- | --- |
| **Primary key** | `TableName` + `Id` (e.g. `UsersId`, `GroupsMembersId`). Physical clustered key only. |
| **GUID column** | Singular entity + `GUID` (e.g. `UserGUID`, `GroupMemberGUID`). Never plural table stem (`UsersGuid` is forbidden). |
| **Logical relationships** | Use immutable GUID columns only (`UserGUID`, `GroupGUID`, `ApplicationGUID`, `BusinessEntityGUID`, `ApplicationEnabledGUID`, …). Integer `*Id` columns must not be used for logical relationships, cross-product contracts, authorization, or integrations. |
| **Canonical user id** | **`UserGUID`**. Hierarchy: Entra `(TenantId, ExternalObjectId)` → `UserGUID` → physical `UsersId`. |
| **User references — relational vs portable** | **Within a customer database:** authorization, FKs, and in-app contracts use **`UserGUID`**. **Cross-environment portable payloads** (import/export, seed JSON): do **not** require environment-local `UserGUID`; use Codes and, when a user reference is unavoidable, environment-stable Entra keys such as **`ExternalObjectId`** (and `TenantId` when needed). See [ADR-010](../decisions/ADR-010-platform-identity-schema.md), [data-portability.md](data-portability.md). |
| **Identity / Security GUID type** | `UNIQUEIDENTIFIER` (typically `NEWSEQUENTIALID()` default). |
| **EAC catalog GUID type (temporary)** | `NVARCHAR(600)` on EAC `System` catalog keys today. **Long-term direction:** converge to `UNIQUEIDENTIFIER` (same as Identity/Security). Do not invent a large migration program in day-to-day work; schedule convergence deliberately. Until then, treat values as **36-character upper-case `D` format** GUID strings (`XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX`) as generated by app/SP conventions. |
| **Canonical GUID string format (interim)** | When stored as `NVARCHAR`, use uppercase `Guid.ToString("D")` / `UPPER(CONVERT(NVARCHAR(36), …))`. Format CHECKs are optional Future Validation. |

## Schema ownership matrix (ADR-031)

| Schema / objects | Authoritative owner | Rebuild artifact |
| --- | --- | --- |
| `Identity` | `breezeon-system-admin-eac` | EAC `sql/current_model.sql` |
| `Security` | `breezeon-system-admin-eac` | EAC `sql/current_model.sql` |
| `System` | `breezeon-system-admin-eac` | EAC `sql/current_model.sql` |
| `dbo.BreezeOnSchemaVersions` | `breezeon-system-admin-eac` | EAC `sql/current_model.sql` |
| `Global` (all objects) | `breezeon-system-process-engine` | PE `sql/current_model.sql` |
| `{UniqueCode}` | Product application repo | App `sql/current_model.sql` |

**Hard FKs** are allowed only within one owner. Cross-owner references are **soft references** (GUID/Code, no FK). **`sql/current-state.sql` is forbidden.** Migrations are hosted deltas only — never the reconstruct path.

Local / clean apply order: **EAC → Process Engine → application**.

## Platform Identity schema ownership

- The SQL schema **`Identity`** (`Identity.Users`, `Identity.UsersLogins`, `Identity.Tenants`, `Identity.UserPhotos`) is a **BreezeOn platform** directory model — not ASP.NET Core Identity / `AspNet*`.
- **Definitions** (T-SQL `sql/current_model/`) are owned by **`breezeon-system-admin-eac`**. SHARED-UI owns Identity **services** only and does not host a database.
- **Physical tables** live in the **customer database** (one catalog per customer-environment). Products must not fork competing user masters.
- Authoritative rebuild: EAC **`sql/current_model.sql`** (metadata-driven owned-schema cleanup for Identity/Security/System, then create). Hosted evolution uses **migration scripts** + [schema-version tracking](#platform-schema-evolution-hosted); do not reconstruct via migrations.
- Authoritative Entra resolution key: `(TenantId, ExternalObjectId)`. Canonical BreezeOn user identifier: **`UserGUID`**. SSOT: [identity-schema-standard.md](../architecture/identity-and-authentication/identity-schema-standard.md), [ADR-010](../decisions/ADR-010-platform-identity-schema.md), [ADR-031](../decisions/ADR-031-schema-ownership-and-current-model-ssot.md), [ADR-013](../decisions/ADR-013-microsoft-graph-directory-synchronization.md).

## Platform Security schema ownership

- The SQL schema **`Security`** (`Security.Groups`, `Security.GroupsMembers`) is the **BreezeOn platform** authorization store.
- **Definitions** are owned by **`breezeon-system-admin-eac`** (`sql/current_model/`). SHARED-UI owns authorization **services**. Physical tables live in the customer database beside `Identity`.
- Relationships use `GroupGUID` and `UserGUID` only. SSOT: [architecture/authorization/](../architecture/authorization/README.md), [ADR-014](../decisions/ADR-014-platform-authorization.md), [ADR-015](../decisions/ADR-015-object-owned-administrator-groups.md), [ADR-031](../decisions/ADR-031-schema-ownership-and-current-model-ssot.md).
- **`Security.Groups.Code`** is **`NVARCHAR(700)`** (documented column exception to the org Code default of 30) so system-generated Codes such as `APP_{UniqueCode}` fit without capping business UniqueCode fields; uniqueness is on Code only.

## Process table convention (two-tier)

Runtime process identity is a **two-tier** model ([ADR-024](../decisions/ADR-024-platform-process-root.md) · [ADR-028](../decisions/ADR-028-process-runtime-ownership-process-engine.md) · [process-runtime](../architecture/process-runtime/README.md)):

| Tier | Qualified name | Owner | Role |
| --- | --- | --- | --- |
| Platform root | `Global.Process` | `breezeon-system-process-engine` | Universal `ProcessGUID` + `ApplicationEnabledGUID` + audit only |
| Platform history | `Global.ProcessHistory` | `breezeon-system-process-engine` | Append-only decision / workflow-action ledger keyed by `ProcessGUID` ([ADR-025](../decisions/ADR-025-process-history.md)) |
| Application extension | `{UniqueCode}.Process` | Product application | Application-specific flat business fields |

### Global schema ownership

- Schema **`Global`** (container **and** all Global objects, including Process Runtime and `Global.P_GET_ProcessTable`) is owned by **`breezeon-system-process-engine`** ([ADR-028](../decisions/ADR-028-process-runtime-ownership-process-engine.md) · [ADR-031](../decisions/ADR-031-schema-ownership-and-current-model-ssot.md)).
- **Single authoritative SQL rule:** no repository may own a SQL object whose authoritative source file exists in another repository. EAC may **deploy** PE SQL; PE remains the sole authoritative owner of those definitions.
- Authoritative create path: Process Engine **`CreateProcessAsync`** → **`Global.P_POST_Process`**. Products must not `INSERT` into `Global.Process` or call the SP directly.
- `ProcessGUID` is SQL-generated (`DEFAULT NEWSEQUENTIALID()`). **Application repositories must not mint `ProcessGUID` values.**
- Consumers use `ProcessGUID` only; `ProcessId` is internal.
- No workflow, lifecycle, or status columns on `Global.Process`.
- **Process History:** Process Engine owns `Global.ProcessHistory` + `Global.P_POST_ProcessHistory` + `Global.P_GET_ProcessHistoryByProcessGUID` (**display-ready projection** — PE consumes PF + Identity for Role / Name / Response Status / UserGUID; newest-first). `CreateProcessAsync` writes the initiation row (`UserGuid`, `StepCode`, `OptionCode`, `Comments`). Standalone `RecordProcessHistoryAsync` remains for later actions. Products must not `INSERT` into `Global.ProcessHistory`, call runtime SPs directly, or call `RecordProcessHistoryAsync` on the normal CreateProcess path.
- **AE delete fail-closed:** Application Enabled deletion **must fail** when dependent `Global.Process` rows exist. Never silent cascade of runtime process records ([ADR-006](../decisions/ADR-006-application-context-ownership.md)).

### Application `{UniqueCode}.Process`

| Rule | Contract |
| --- | --- |
| **Schema name** | Application `UniqueCode` (e.g. `BREEZEON-CORP-FIN-INV`). Hyphenated names require bracketed identifiers: `[BREEZEON-CORP-FIN-INV]`. |
| **Table name** | `Process` |
| **Qualified name** | `{UniqueCode}.Process` |
| **Role** | Application-specific **extension** for process-level flat fields. Related child tables may exist; they do not replace the Process extension table. |
| **Ownership** | Application repository `sql/current_model/` + `docs/db-model.md` — not EAC Process Framework metadata tables. |
| **ProcessGUID** | `UNIQUEIDENTIFIER NOT NULL` UNIQUE — value from Process Engine `CreateProcessAsync` / `Global.Process`; never app-minted; never regenerated on update. Soft-reference to `Global.Process` (**no cross-owner FK** — ADR-031). |

### Required columns (`{UniqueCode}.Process`)

**CREATE column ordinal (locked):** `ProcessId`, `ProcessGUID`, then **immediately** `SequenceTemplate`, `SequenceDisplay`, `Sequence`, then application flat fields, then the audit quartet. Do not place Sequence\* after business columns on new tables.

| Column | Type | Rules |
| --- | --- | --- |
| `ProcessId` | `INT IDENTITY` | Primary key (`TableName` + `Id`). |
| `ProcessGUID` | `UNIQUEIDENTIFIER NOT NULL` | UNIQUE. Consumed from platform root; never minted by the app. |
| `SequenceTemplate` | `NVARCHAR(600) NULL` | Resolved allocation-stream key (Process Metadata Framework runtime). Required column on every extension. **Immediately after** `ProcessGUID`. |
| `SequenceDisplay` | `NVARCHAR(600) NULL` | Resolved Request Number display prefix. Required column on every extension. |
| `Sequence` | `INT NULL` | Allocated integer; null until the consumer calls `IProcessSequenceService`. Required column on every extension. |
| *(flat fields)* | Per field | One column per flat field the application persists (e.g. `InitiatorUserGUID`, `RequestedDate`). |
| Audit quartet | See [Mandatory audit columns](#mandatory-audit-columns) | Always present on `Process`. |

**Never persist** `RequestNumber` or `SequenceDigits` on the extension or on `Global.Process`. Request Number is computed with shared `IRequestNumberFormatter` semantics (`ProcessSequence:Digits`, default 4; pad, never truncate). Sequence columns must **not** be added to `Global.Process` ([ADR-024](../decisions/ADR-024-platform-process-root.md) · [ADR-027](../decisions/ADR-027-request-number-and-sequence-allocation.md)).

### Process table resolution and sequence allocation

| Artifact | Owner | Role |
| --- | --- | --- |
| `Global.P_GET_ProcessTable` | `breezeon-system-process-engine` | Resolves `ProcessGUID` → application Process extension schema/table. Process Engine owns it ([ADR-031](../decisions/ADR-031-schema-ownership-and-current-model-ssot.md)); EAC deploys and must not author it. |
| `IProcessTableResolver` | Process Engine | Foundational consumer of `P_GET_ProcessTable` |
| `Global.Process` / `P_POST_Process` / History pack | Process Engine (authoritative); EAC deploys | Process Runtime root + ledger ([ADR-028](../decisions/ADR-028-process-runtime-ownership-process-engine.md)) |
| `ResolveSequenceMetadata` | Process Engine (ENGINE HTTP) | Centralized template resolution. Applications call it via the Client. |
| GenerateSequence | Process Engine library (`IProcessSequenceService`); consumer owns when / whether / triggers | Next integer per `SequenceTemplate` on `{UniqueCode}.Process` (`UPDLOCK`/`HOLDLOCK`; start at 1). No counter table. Not an ENGINE HTTP route. Apps must not reimplement it. |

`Global.ProcessSequenceCounter` and `Global.P_POST_ProcessSequenceAllocate` are **removed**. Do not add a replacement counter. Stream scope is one application schema, not cross-app Global.

SSOT: [ADR-026](../decisions/ADR-026-process-engine-and-metadata-framework.md) · [ADR-027](../decisions/ADR-027-request-number-and-sequence-allocation.md) · [ADR-028](../decisions/ADR-028-process-runtime-ownership-process-engine.md) · [ADR-031](../decisions/ADR-031-schema-ownership-and-current-model-ssot.md) · [generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md) · [ownership-matrix.md](../architecture/process-runtime/ownership-matrix.md) · [process-engine](../architecture/process-engine/README.md) · [process-metadata](../architecture/process-metadata/README.md).

### Mandatory create order

1. Process Engine `CreateProcessAsync` → `Global.P_POST_Process` and the initiation history row (`UserGuid`, `StepCode`, `OptionCode`, `Comments`; `00`/`va` or `00`/`va1`) → SQL generates `ProcessGUID`. Do not also call `RecordProcessHistoryAsync`.
2. Insert `{UniqueCode}.Process` with that `ProcessGUID` (Sequence\* null initially)
3. Resolve/persist `SequenceTemplate` / `SequenceDisplay` via ENGINE `ResolveSequenceMetadata` (Save while `Sequence IS NULL`)
4. Call library `IProcessSequenceService` at app-chosen timing (when / whether / triggers only; typically after Initiation Submit) — `UPDLOCK`/`HOLDLOCK` on that template's Process rows; no counter table; do not reimplement
5. Commit the application transaction (extension + sequence + business data). CreateProcess already committed on ENGINE's connection.
6. Return `ProcessGUID` → redirect to Process View

See [process-persistence.md](ui/patterns/process-persistence.md) · [process-history.md](ui/patterns/process-history.md) · [ADR-027](../decisions/ADR-027-request-number-and-sequence-allocation.md) · [ADR-028](../decisions/ADR-028-process-runtime-ownership-process-engine.md).

### Flat field identity and reference persistence

| Rule | Contract |
| --- | --- |
| Identity | A flat Process field's typed property name = `FieldKey` = database column name (no mapping layer or alias). |
| Data Entity reference | Persist the row **Code** in a **`*Code`** column (e.g. `SupplierCode`) — never Description, never `DataEntityRowGUID`. Lookup: [Consumer Data Entity lookup](#consumer-data-entity-lookup). |
| People reference | Persist **`UserGUID`** in a **`*UserGUID`** column (e.g. `InitiatorUserGUID`) — never UPN / display name. |

Baseline Process Request fields (`InitiatorUserGUID`, `RequestedDate`) and UI placement (Request Number left of Initiator): [process-request-section.md](ui/patterns/process-request-section.md). New-app checklist rows: [application-bootstrap-checklist.md](application-bootstrap-checklist.md). Applications may add columns; they must keep `ProcessId` / `ProcessGUID` / Sequence\* / audit columns on the extension table.

**Distinct from EAC Process Framework:** PF tables under `System` hold process **definition** metadata only. Runtime platform root is `Global.Process`; decision ledger is `Global.ProcessHistory`; app business fields and Sequence\* columns live in `{UniqueCode}.Process`. Runtime Process Metadata resolution and Request Number formatting semantics = Process Engine ([ADR-026](../decisions/ADR-026-process-engine-and-metadata-framework.md)). GenerateSequence = library `IProcessSequenceService`; the consumer owns when, whether, and triggers ([generate-sequence.md](../architecture/process-runtime/contracts/generate-sequence.md)) — orthogonal to ADR-019 PF metadata.

## Application registry identity columns

Conventions for registering applications in the EAC-owned catalog (column semantics are org-wide; physical table is EAC-owned):

| Column | Role |
| --- | --- |
| **ApplicationGUID** | Immutable relationship key between entities and across apps. Column name contains `GUID` → **NOT NULL**. Generate once on insert; **never** regenerate or overwrite on update. Prefer a **UNIQUE** constraint/index. |
| **UniqueCode** | Application **technical** identifier. Value is `repositoryName.ToUpperInvariant()` for the **lowercase kebab-case** GitHub repository name (e.g. repo `breezeon-system-admin-eac` → `BREEZEON-SYSTEM-ADMIN-EAC`; repo `breezeon-corp-fin-inv` → `BREEZEON-CORP-FIN-INV`). Prefer a **UNIQUE** constraint/index. Length follows non-Code string defaults unless the product documents an exception. |
| **Code** | Short **business** identifier (e.g. `EAC`, `HRM`, `AP`). Length follows the **Code** default (**30**) unless documented otherwise. |

### Application Context identity

| Column / rule | Role |
| --- | --- |
| **ApplicationEnabledGUID** | Immutable canonical key for an Application Context (Application enabled for a Business Entity). `GUID` → **NOT NULL**. Generate once; never regenerate, reassign, or modify. Re-create after delete → new GUID; never reuse prior values. Prefer **UNIQUE**. |
| **Exclusivity** | Unique `(ApplicationGUID, BusinessEntityGUID)` is a **business rule**: many-to-many overall; a specific pair exists at most once. |
| **Ownership / deletion** | `ApplicationEnabledGUID` owns entity-specific application configuration. Delete via one centralized workflow that removes configuration dependents then the enablement row (clean-data). **Runtime** `Global.Process` dependents cause the delete to **fail closed** (never silent cascade). See [ADR-006](../decisions/ADR-006-application-context-ownership.md) · [ADR-024](../decisions/ADR-024-platform-process-root.md). |

Repository ↔ identifier mapping: [naming.md](naming.md) § Application technical identifiers.

## Script layout (application repos)

Each application repository that owns database objects maintains SQL under:

```text
sql/
  current_model/          # Editable sources (executable T-SQL; one file per object)
  current_model.sql       # ONLY supported rebuild/execution artifact (regenerated; never hand-edit; zero seed)
  seed/                   # Local-only seed (never mixed into current_model)
  migration_scripts/      # Hosted deltas only — not reconstruct path; not SSOT
seed/
  eac/                    # EAC-consuming apps: portable EAC configuration (JSON / xlsx)
generated/                # Temporary local deploy copies (gitignored)
docs/
  db-model.md             # Human/agent-readable current DB model (required when the app owns SQL objects)
```

Forbidden: `sql/current-state.sql`, schema snapshots as rebuild sources, migration-only schema reconstruction, duplicate DDL outside `current_model`.

New applications must scaffold `sql/current_model/` + regenerated `sql/current_model.sql` on day one.

## Database Deployment Standard

Org rule for every schema owner (ADR-031):

1. **Source stays separated.** Tables, procedures, functions, views, schemas, etc. remain individual files under `sql/current_model/` for maintainability.
2. **`sql/current_model.sql` is the only rebuild artifact.** Regenerated from allowlisted sources with a **metadata-driven owned-schema cleanup prologue** ([templates/sql/owned-schema-cleanup.sql](../templates/sql/owned-schema-cleanup.sql)); never hand-edit; zero seed data.
3. **Deploy through one consolidated script.** Local init / `dev-reset` applies each owner’s consolidated script (EAC, then PE, then app). Committed `sql/current_model.sql` is refreshed via export in the same change set as source/allowlist edits.
4. **Ordering is explicit (first-class allowlist).** Maintain a deterministic CREATE-order list. A source file is not deployable until intentionally listed. Cleanup is metadata-driven (no hardcoded drop object lists). Cleanup also drops **inbound FKs from non-owned schemas** that still reference owned tables (heals obsolete cross-owner hard FKs so owned tables can drop).
5. **Logging lists sources.** Generation must print (and embed in the consolidated header) cleanup schemas and included sources. Header metadata must be **deterministic** (no timestamps, machine/user-specific, or other volatile content).
6. **Local fail-fast + Schema Rebuild governance.** Consolidation must **fail** on orphan/missing allowlist entries. Currency is enforced by export + mandatory pre-push; rebuildability/rerunnability by local `test-schema-rebuild` when schema rebuild behavior changes ([testing.md](testing.md)). **GitHub Actions are not part of schema rebuild governance.**
7. **Hosted populated DBs** evolve via `migration_scripts/` only — never by replaying migrations to reconstruct, and never treat migrations as SSOT. See [Platform schema evolution (hosted)](#platform-schema-evolution-hosted).

### Schema Rebuild governance (Layers 1–3)

| Layer | Command / mechanism | Guarantee |
| --- | --- | --- |
| **1 Export (primary)** | `.\scripts\export-schema-rebuild.ps1` | `sql/current_model.sql` stays current and deterministic |
| **2 Pre-push (mandatory)** | `.\scripts\install-schema-governance-hooks.ps1` → `.githooks/pre-push` | Stale rebuild script cannot be pushed |
| **3 Local rebuild** | `.\scripts\test-schema-rebuild.ps1` | Clean multi-apply + smoke objects (when schema-affecting) |

Shared harness: [templates/sql/](../templates/sql/README.md). Every schema-owning repository consumes the **same** STANDARDS implementation; EAC allowlist/manifest are **inputs**, not a separate governance product. Bootstrap/setup **must** run `install-schema-governance-hooks.ps1` by default.

### Definition of Done (schema change)

A database-object change is incomplete unless:

1. The object is implemented under `sql/current_model/` (and `docs/db-model.md` updated).
2. **Deployment allowlist / aggregation order is updated** (object absent from the allowlist = incomplete — not “if required”).
3. **`sql/current_model.sql` is regenerated** via `export-schema-rebuild` (never hand-patched) and included in the same change set.
4. **Layer 3** `test-schema-rebuild` has been run when the change affects schema rebuild behavior (see [testing.md](testing.md)).
5. Seed aggregation is updated if required (see Seed Maintenance Standard).
6. Product and STANDARDS documentation reflect current reality.
7. Schema governance hooks are installed (platform standard; not optional).

## EAC Framework Synchronization

Platform standard for EAC-owned `Identity` + `Security` + `System` (ADR-031). Enforced by the same Schema Rebuild governance layers (export + pre-push + local rebuild) with EAC-specific allowlist and `sql/framework-required-objects.json` inputs ([testing.md](testing.md)).

### Deployment chain

```text
Source File (sql/current_model/)
    → Allowlist (Get-EacCurrentModelScriptNames)
    → Consolidation with owned-schema cleanup → sql/current_model.sql / generated/current-model.sql
    → Database Deployment (local sqlcmd / reset)
    → Process Engine Global current_model.sql
    → Application UniqueCode current_model.sql
```

Committed **`sql/current_model.sql`** is regenerated from the allowlist via export. **`sql/current-state.sql` must not exist.** Hosted populated databases evolve via `sql/migration_scripts/` (not by re-applying `current_model`, and not by migration replay as reconstruct).

### Allowlist is first-class

`Get-EacCurrentModelScriptNames` is a **first-class deployment artifact**. A SQL object is deployable only after the allowlist is intentionally updated.

Any addition, removal, rename, or modification of an EAC SQL object must include review of:

1. `sql/current_model/`
2. Deploy allowlist (`Get-EacCurrentModelScriptNames`)
3. Regenerated `sql/current_model.sql` (cleanup + sources)
4. `sql/migration_scripts/` (hosted evolution deltas only)
5. Framework-required-object manifest (EAC `sql/framework-required-objects.json`)

`seed/eac/` and product `sql/seed/` are **not** vehicles for framework DDL.

After EAC framework DDL lands, consumer apps must run **`dev-reset`** (not `dev-run`) so `BreezeOnLocal` is rebuilt from authoritative `current_model.sql` artifacts.

## Database Seed Maintenance Standard

1. **Seed sources may stay separated** under `sql/seed/` (T-SQL and/or portable JSON that local scripts compile to T-SQL).
2. **Seed deploy uses one consolidated script** (e.g. `generated/seed.sql`) executed once via `sqlcmd`.
3. **Any feature that introduces or changes seed data** must update seed sources **and** keep consolidated seed deployment valid in the **same change set**.

### `sql/current_model/` and `sql/current_model.sql`

- `sql/current_model/` holds editable per-object sources; **`sql/current_model.sql` is the only supported rebuild/execution SSOT artifact** (ADR-031).
- One script per table or discrete object; **zero seed data** in model scripts.
- Consolidated scripts begin with **metadata-driven owned-schema cleanup**, then create the latest model. Re-apply must be idempotent (validated by local `test-schema-rebuild` when schema rebuild behavior changes).
- **Do not** DROP+CREATE re-apply `current_model` (platform Identity/Security or product) against a **populated** hosted / customer database that already has cross-schema application FKs — that is **not** safe and is **not** idempotent in multi-schema reality.
- Include schema-creation scripts as needed (e.g. `00_schema_*.sql`).
- Use Transact-SQL idioms appropriate for Azure SQL (`IF OBJECT_ID` / `sys.schemas`, `IDENTITY`, `GO` batches as needed).
- Nullability must follow the rules above.
- **`sql/current_model.sql`** is the **committed** single-file **reset** script regenerated from those sources (see Database Deployment Standard). Local apply may also write a gitignored `generated/current-model.sql` copy for `sqlcmd`.

### Data categories: bootstrap, required reference, sample seed

| Category | Meaning | Where |
| --- | --- | --- |
| **Bootstrap data** | Operator/onboarding scripts required to stand up platform admin (e.g. Workflow G GSA grant) | **SSOT:** STANDARDS [`templates/onboarding/bootstrap-global-system-administrators.sql`](../templates/onboarding/bootstrap-global-system-administrators.sql). Product copies under `sql/seed/` are apply convenience only and must stay byte-aligned with the SSOT. |
| **Required reference data** | Rows every environment needs (e.g. SHARED-UI Security seed `GLOBAL-SYSTEM-ADMINISTRATORS` group **without** memberships) | SHARED-UI `sql/security/seed/`; may also be created by bootstrap if missing |
| **Sample / local seed data** | Fake/demo rows for Docker local testing | Product `sql/seed/` (app business / non-EAC data) — **local only**; do **not** apply to hosted DEV / UAT / PRD by default |
| **EAC configuration (local)** | Portable EAC registry / Application Configuration / Values / members for one app | That app's `seed/eac/` (JSON / xlsx) — applied by **that** app's reset via EAC `seed-product-owned.ps1`; see [`seed/eac/`](#seedeac-eac-consuming-apps) |

### `sql/seed/` (required for apps with owned business schema)

Every application that owns business tables must keep a **local-ready** sample seed so developers and agents can exercise the app without Azure SQL or empty tables.

`sql/seed/` holds **application business and non-EAC** data only. It must **not** contain `System.EAC*` SQL configuration or current-state seeds (inserts/updates into EAC tables, `P_POST_EAC*` calls, EAC Application/Business Entity/Data Entity/Security Group rows) — those are expressed as portable payloads under `seed/eac/`.

- **Sample/fake data** for **local Docker SQL** only (see category table above).
- Not the schema source of truth; keep scripts **idempotent** when practical.
- Do **not** apply sample seed to hosted **DEV / UAT / PRD** by default.
- Bootstrap scripts stored under `sql/seed/` for local tooling convenience remain **bootstrap**, not sample data — see category table.
- **Keep in sync:** when `sql/current_model/` or `docs/db-model.md` changes, update `sql/seed/` in the **same change set** so local testing still works.
- Seed assets are usually T-SQL under `sql/seed/`. Portable JSON payloads (same envelopes as import/export; [data-portability.md](data-portability.md)) are allowed when the app’s local seed scripts apply them to Docker SQL.
- Local apply path: build consolidated `generated/seed.sql` → single `sqlcmd` (see Database Seed Maintenance Standard).
- Ship a seed script (e.g. `scripts/local-db-seed.ps1`) and document it in the app README / README_AI.
- **Status Report / Process View:** when the product hosts Status Report, `sql/seed/` **must** include meaningful Process samples (15–20 rows, 3–8 History rows each, 3–5 child-grid rows each, lookup and calculated-field variety). Apply on `dev-reset` after `seed/eac`. Create via `Global.P_POST_Process` / `Global.P_POST_ProcessHistory` — never direct inserts into those tables. Empty local Process data is not Status Report Done — [status-report.md](ui/patterns/status-report.md) § Local process sample seed.
- Local sandbox workflow: [local-database.md](local-database.md).

### `seed/eac/` (EAC-consuming apps)

Every application that consumes EAC keeps its own local EAC configuration in a top-level **`seed/eac/`** folder (portable JSON / xlsx per [data-portability.md](data-portability.md) § Per-application `seed/eac`). It is **not** SQL, is distinct from `sql/seed/`, and has no per-app `README.md`.

**Execution-context ownership (hard AA):** each repository owns and executes its own seed. No sibling discovery, no cross-repo merge, no `*.merged.json` aggregates, no EAC business-data fallback on product reset.

- **EAC-direct** `scripts/dev-reset.ps1` (no `-PlatformOnly`) may apply EAC-owned `sql/seed/` business/reference data as EAC chooses.
- **Product** `scripts/dev-reset.ps1` invokes EAC with **`-SkipLaunch -PlatformOnly`** (platform installer only — schema, Identity/Security residual, GSA bootstrap; **no** BE Types/Entities/Applications/business seed from EAC), then applies **this** repo's complete `seed/eac/` via EAC `scripts/seed-product-owned.ps1 -ProductSeedEacDirectory <explicit path>` ([local-development-scripts.md](local-development-scripts.md)).
- **Required product triad (fail-fast):** non-empty `Applications.json`, `BusinessEntityTypes.json`, `BusinessEntities.json`. New-app templates under [`templates/seed-eac/`](../templates/seed-eac/) generate these by default.
- **Mandatory:** product `seed/eac` Security Group Members seed grants AttributeCode `ADMIN` to `david.brisson@davidbrisson1997outlook.onmicrosoft.com` ([data-portability.md](data-portability.md) § Local Docker seed · [`templates/seed-eac/`](../templates/seed-eac/)).
- **Forbidden:** sibling seed discovery / repository scanning; aggregate merge artifacts; precedence/resolution/inheritance from EAC business seed; app-owned EAC SQL configuration or current-state seeds in product `sql/seed/`; EAC inserting product business data during `-PlatformOnly`.
- Local only; never applied to hosted DEV / UAT / PRD.

### `sql/migration_scripts/`

- Holds **hosted / populated** incremental migration SQL (the authoritative evolution path for existing databases).
- Not the source of truth for the full model (`current_model/` remains the model SSOT).
- Platform Identity/Security/platform ledger migrations are owned by **`breezeon-system-shared-ui`** under `sql/*/migration_scripts/`.
- Record applied versions in [`dbo.BreezeOnSchemaVersions`](#platform-schema-evolution-hosted).

### `docs/db-model.md` (required for apps with owned schema)

Each application that owns business database objects must maintain a **current** database model document (path convention: `docs/db-model.md`).

- Describe schemas and tables that exist **now** (columns, types, nullability, keys).
- Keep it in sync with `sql/current_model/` in the **same change set**.
- Do not document planned tables as if they exist.
- Point agents and humans to this file for the readable model; scripts remain the executable SSOT.

Database objects for EAC live in [`Breeze-On/breezeon-system-admin-eac`](https://github.com/Breeze-On/breezeon-system-admin-eac) under `sql/` and [`docs/db-model.md`](https://github.com/Breeze-On/breezeon-system-admin-eac/blob/main/docs/db-model.md).

**Seed vs current model (reminder):** `sql/current_model/` is **current-state schema only**. Sample and development data belong only under `sql/seed/` (app business / non-EAC) or `seed/eac/` (portable EAC configuration) (except bootstrap copies that mirror STANDARDS templates). Do not mix seed inserts into current-model scripts.

## Platform schema evolution (hosted)

Lightweight V1 rules for shared platform schemas (`Identity`, `Security`, and platform ledger objects):

| Concern | Rule |
| --- | --- |
| **Bootstrap / reset** | Apply owner `sql/current_model.sql` artifacts in order (EAC → PE → app) on a **new** catalog or after a **full database drop/recreate** (local `dev-reset`). |
| **Hosted / populated** | Evolve with owner **`migration_scripts/`** only (non-SSOT). **Never** reconstruct by replaying migrations; **never** treat migrations as the model source of truth. |
| **Ownership** | `breezeon-system-shared-ui` owns platform definitions and migrations. Adopting apps apply them in documented order; they must not fork competing Identity/Security models. |
| **Schema-version table** | Authoritative applied-state mechanism is **`dbo.BreezeOnSchemaVersions`** (`SchemaName`, `Version`, `ScriptName`, `AppliedUtc`). Definition: EAC `sql/current_model/dbo.BreezeOnSchemaVersions.sql` (ADR-031). |
| **Operator evidence logs** | Optional for tickets; **not** the authoritative applied-state record. |
| **Product schemas** | Same bootstrap vs migration split applies to EAC `System` (and future app schemas): `current_model` for reset; `migration_scripts/` for populated hosted. |

Master Flow Step 1 must apply platform schemas via bootstrap on empty catalogs, or migrations when schemas already exist — see [customer-onboarding-master-flow.md](../runbooks/customer-onboarding-master-flow.md).

## Runtime database permissions (v1 posture)

Hosted App Service Managed Identities currently share a DDL-capable runtime role (`breezeon_app` ∈ `db_datareader` / `db_datawriter` / `db_ddladmin` + `EXECUTE`) per [templates/azure-sql/README.md](../templates/azure-sql/README.md).

**Accepted v1 posture:** schema ownership (`Identity` / `Security` / `System`) is **convention-based** — docs and ADRs state ownership; the database does **not** yet enforce per-schema grants. Runtime identities are intentionally DDL-capable for current ops maturity.

**Future Validation:** more restrictive per-app / per-schema security before multiple product identities share a customer database at scale.
