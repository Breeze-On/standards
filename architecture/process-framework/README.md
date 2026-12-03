<!-- Classification: AA; Scope: application:eac; Domain: Platform; Capability: ProcessFramework -->
# Architecture — Process Framework

Owner: Architecture (EAC domain)

**Process Framework is an EAC business capability and metadata model** — not a platform workflow engine. Multi-application consumption of PF is **Future Validation**. Implementation lives in breezeon-system-admin-eac.

The Process Framework lets Application Administrators define **one process definition per Application**: who acts (**Roles**), what happens (**Steps**), and how work moves (**Options** / routes), plus optional business attributes (metadata). PF stores and governs that definition only; it does not execute process instances. A future Process Automation Workflow Engine may consume this metadata; the engine itself is **not implemented**.

## Application adoption boundary

- PF is **metadata only**. It does not provide runtime instances, task assignment, state transitions, or execution services.
- An application may own and implement its own runtime against PF metadata. That application-owned runtime is an approved architecture boundary; it does not make the runtime part of PF or the platform.
- A platform workflow engine is **not a prerequisite for Application #2** or another BreezeOn product application. Do not block application adoption on an unshipped engine.
- If an application does not need PF metadata, it is not required to adopt the EAC PF capability. Multi-application PF consumption remains Future Validation.

> **DEV-001:** Only the [Business vision (future engine)](#business-vision-future-engine) section is non-normative. All **authoring semantics** (Role, Step, Option, Terminal, Informational, Routing, Outcome, Entry Step, happy path, graph rules) in this document are **normative current reality**.

Decision: [ADR-019](../../decisions/ADR-019-process-framework-metadata.md). Authoring: [authoring-guide.md](authoring-guide.md). AI authoring: [ai-authoring-contract.md](ai-authoring-contract.md). AI analysis: [ai-analysis-contract.md](ai-analysis-contract.md). Examples: [worked-examples.md](worked-examples.md). Construct selection: [construct-selection.md](../app-configuration/construct-selection.md). JSON: [`docs/data-portability.md`](../../docs/data-portability.md). Product: [eac.md](../applications/eac.md). Schema: EAC [`docs/db-model.md`](https://github.com/Breeze-On/breezeon-system-admin-eac/blob/main/docs/db-model.md) · thin pointer [`docs/process-framework.md`](https://github.com/Breeze-On/breezeon-system-admin-eac/blob/main/docs/process-framework.md).

**Configuration-alone objective:** administrators, Business Analysts, developers, and AI agents must be able to explain who acts, how the process routes, what the happy path is, which Steps are terminal or unreachable, and how flow runs from Entry to completion **from PF configuration alone** — without tribal knowledge. Analysis contract: [ai-analysis-contract.md](ai-analysis-contract.md).

---

## Business meaning (normative)

### What problem PF solves

Organizations need a **governed definition** of how work moves through approvals, reviews, and operational hand-offs — who is expected to act, what states exist, and which decisions take the process where next — **without** writing code or inventing per-app workflow tables.

### One Application = one Process Definition (PF v1)

| Rule | Meaning |
| --- | --- |
| **Application** | Exactly **one** Process Framework process definition |
| **Multiple business processes** | Require **multiple Applications** |
| **Process entity** | **Not** a separate table in PF v1 |
| **Process vs Step** | The Application *is* the process; Steps are activities/states *inside* that one definition |
| **Future Process grouping** | Future Validation (do not invent multi-process Applications now) |

Administrators and AI agents: if requirements describe a second distinct process (for example Purchase Approval **and** Vendor Review as separate flows), create a **new Application** — do not overload one Application’s Step/Option graph.

### Conceptual mental model (normative)

| Concept | Business meaning | Is / is not |
| --- | --- | --- |
| **Role** | Business actor group — **who performs / is expected to act** | **Not** an authorization artifact or security permission grant. Soft-links to an App Config Security Group via `securityGroupAttributeCode` for assignment context. |
| **Step** | Unit of work or stage — a business activity or state | A place in the process where work happens or a state is recorded |
| **Option** | Routing outcome / action available from a Step | How an actor responds; routes to a **Next Step** via `nextStepCode` |
| **Route** | The directed edge Option → Next Step | Explicit routing decision |
| **Outcome** | Reaching a **Terminal Step** | End of the flow for that instance (when an engine / app runtime exists) |

```mermaid
flowchart LR
  Role["Role: who"] --> Step["Step: what"]
  Step --> Option["Option: how"]
  Option --> NextStep["Next Step"]
  NextStep --> Option
```

PF stores a **definition graph** only. It does **not** execute process instances, assign tasks, or advance state at runtime. Application-owned runtimes or a future engine may consume this graph; that consumption is outside PF itself.

### Valid Step shapes (normative)

| Shape | Requirements | Meaning |
| --- | --- | --- |
| **Actionable Step** | Has a **Role** and **one or more Options** | Someone is expected to act and choose a response |
| **Terminal Step** | **No Options** (outgoing) | End state / outcome (for example Approved, Rejected) |
| **Informational Step** | **No Role** and no action required | State / notice; typically also no Options when used as a pure state |
| **Role-less Step with Options** | — | **Undefined in PF v1** — do not author this shape |

### Process traversal model (normative)

Walk the definition graph — not a runtime engine:

1. **Entry Step** = process starting point = Step with the **lowest `sortOrder`**. For History-capable processes, that Step’s code must be **`00`**.
2. At an **Actionable Step**, each Option is a legal route to its **`nextStepCode`** (Next Step).
3. **Route determination (when work is performed):** the acting user or host chooses an Option; the edge is that Option’s `nextStepCode`. PF v1 has no conditions, timers, or dynamic routing.
4. **Terminal Step** = zero outgoing Options — the walk ends (**Outcome**).
5. **Loops / cycles** are allowed (for example return-for-correction).

### Happy-path platform convention (normative)

**Option Code `va`** is the platform convention for the **primary / default / happy-path** route on every Actionable Step.

| Rule | Detail |
| --- | --- |
| **Convention** | On each Actionable Step, the Option with Code **`va`** is the intended primary continue/approve/happy-path route |
| **Audience** | Humans and AI agents rely on this when analyzing, visualizing, documenting, reviewing, or generating PF configurations |
| **Future apps** | Must follow this convention |
| **Exceptions** | Applications that do not use `va` for the primary route **must explicitly document** their alternative in application AA docs — never silent divergence |
| **Not a schema field** | There is no `IsDefault` column; the convention is Code-based documentation/governance only — **no** runtime engine change |

#### Happy-path algorithm

1. Start at the **Entry Step** (History-capable: Step **`00`**).
2. On the current Step, select the Option whose Code is **`va`**.
3. Advance to that Option’s **`nextStepCode`** (Next Step).
4. Repeat until a **Terminal Step** is reached.
5. If an Actionable Step has no Option `va`, the happy path is **broken / non-conformant** unless the application documents an exception.

**Illustration:** Entry `00` —`va`→ `manager-review` —`va`→ `finance-review` —`va`→ `approved` (terminal). Alternate Options (for example `return`, `reject`) are **not** on the happy path but remain reachable routes.

### Unreachable Step and related terms (normative)

> **Unreachable Step:** a Step for which **no Option** in the process points to it through `nextStepCode`, **excluding the Entry Step** (Entry needs no inbound edge).

| Concept | Meaning |
| --- | --- |
| **Unreachable Step** | No inbound Option edge (except Entry, which needs none) |
| **Not on the happy path** | Reachable via some Option(s), but not via the recursive `va` walk |
| **Alternate path only** | On one or more non-`va` routes; still reachable |
| **Terminal Step** | Zero outgoing Options (may or may not lie on the happy path) |

Do **not** treat “not on the happy path” as unreachable.

### Entry Step, loops, graph lint (normative)

| Rule | Detail |
| --- | --- |
| **Entry Step** | The Step with the **lowest `sortOrder`** |
| **Loops / cycles** | **Allowed** and supported (for example return-for-correction) |
| **Graph lint** | Import Analysis emits **warnings only** (never fails import): no terminal Step; unreachable Step(s); Step with a Role and zero Options |

### What PF v1 can express

- Sequential workflows  
- Approval workflows  
- Review workflows  
- Explicit routing decisions (actor picks an Option)

### What PF v1 cannot express

- Conditions / rules engines  
- Parallel branches  
- Escalations / timers  
- Quorum approvals  
- Delegation  
- Dynamic routing  
- Step data capture (forms/fields collected at a Step)

Register advanced workflow capabilities as **Future Validation** only — do not invent engine design here.

### Ownership (business)

| Role | Reality today |
| --- | --- |
| **Application Administrators** (GSA or Application `APP_*`) | Own and change PF definitions |
| **Process Owners** | **Not modelled** |
| **Formal change control / versioning** | **Future Validation** |

### Display name conventions (metadata)

Reserved **conventions** (not first-class columns): metadata Codes **`name`** and **`description`** on Roles, Steps, and Options. UI reference dropdowns prefer `name`, then `description`, then Code. Keep seed, examples, and authoring guidance consistent with these Codes. Do **not** invent first-class Name/Description fields in PF v1.

### Process History conventions (normative when the app uses Process History)

Decision: [ADR-025](../../decisions/ADR-025-process-history.md). UI: [process-history.md](../../docs/ui/patterns/process-history.md).

| Rule | Detail |
| --- | --- |
| **Entry / Initiation Step** | Lowest `sortOrder` Step **must** have code **`00`** (PanelInitiation ≡ step `00`) |
| **Submit** | Option **`va`** on step `00` is **required** — also the **happy-path** Option leaving Entry ([happy-path convention](#happy-path-platform-convention-normative)) |
| **Save** | Option **`va1`** on step `00` is **optional**; absence → hide initiation Save. **`va1` is not part of the happy-path walk** |
| **`va1` scope** | Save meaning applies **only** on step `00`. Never infer Save from `va1` on any other step |
| **`response-status`** | Mandatory conventional Option metadata Code on **every** option that can generate a Process History record. Missing / empty = invalid PF configuration |

**Dual role of `va`:** on Step `00`, initiation **Submit**; on every Actionable Step (including `00`), platform **happy-path / primary route** convention. These meanings are complementary. Runtime History write triggers and initiation gating are unchanged.

Runtime ledger is `Global.ProcessHistory` (Process Engine — [ADR-028](../../decisions/ADR-028-process-runtime-ownership-process-engine.md)). PF tables remain definition-only.

### Operating envelope

- Designed for **moderate** catalogs (tens of Steps/Options/columns).  
- Limits are **not fully tested**.  
- Scalability validation remains **Future Validation**.  
- Do not claim unproven large-catalog performance.

---

## Business vision (future engine)

Non-normative under [DEV-001](../../docs/deviations/DEV-001-process-framework-future-engine-vision.md). Describes how a **future** Process Automation Workflow Engine might consume the metadata above (instances, task assignment, runtime state machine). **Not implemented** — no instance tables, assignment APIs, or runtime engine.

**Future home:** workflow execution may later live in [breezeon-system-process-engine](https://github.com/Breeze-On/breezeon-system-process-engine), reusing its shipped Process table resolution / context / metadata foundations ([ADR-026](../../decisions/ADR-026-process-engine-and-metadata-framework.md) · [process-engine/README.md](../process-engine/README.md)). That does **not** make workflow designer, timers, bus, or retries Current Implementation — PE today is Request Number / sequence / runtime Process Metadata only.

---

## Current reality (technical)

### Scope and surface

- **Application-scoped** (`ApplicationGUID`). Not owned by Application Context; Context delete does not touch PF; Application delete removes it.
- UI: `/app-configuration` → **Process Framework** tab. Card order matches UI: **Steps**, **Options**, **Roles**. Each card has **Entity | Settings**. See [authoring-guide.md](authoring-guide.md).
- Authorization: Global System Administrator or Application `APP_*` ([eac-authorization-matrix.md](../applications/eac-authorization-matrix.md)).
- Portability: Application Configuration JSON only.

### Entities

| Entity | Portable fields | Notes |
| --- | --- | --- |
| Role (`EACStepRoles`) | `code`, `type`, `securityGroupAttributeCode`, `sortOrder`, `metadata` | `type` is `Group` only (required). Soft ref to Security Group `AttributeCode` — **no FK**; AttributeCode may be renamed without cascading. Runtime resolution = Future Validation. Delete blocked while Steps reference the Role. |
| Step (`EACSteps`) | `code`, `roleCode?`, `sortOrder`, `metadata` | Optional Role. Delete blocked while Options reference it as Step or Next Step. |
| Option (`EACStepOptions`) | `stepCode`, `code`, `nextStepCode`, `sortOrder`, `metadata` | Code unique per Step. `nextStepCode` required. |

Codes are lowercase kebab-case, unique within the Application (Options within their Step).

### Metadata engine

One catalog (`EACProcessMetadataColumns`) per Application; each row owned by exactly one entity (`ROLE` | `STEP` | `OPTION`). Values sparse (`EACProcessMetadataValues`); `TEXT` translatable (`EACProcessMetadataTranslations`).

| `DataType` | Stored value | Editor |
| --- | --- | --- |
| `TEXT` | Translations; **authoritative language `en-CA`** | `BoTextField` |
| `NUMBER` | Decimal, rounded to column `Decimals` (0..10, default 2) | `BoNumberField` |
| `DATE` / `DATETIME` | Date-time | `BoDateField` |
| `BOOLEAN` | Bit | `BoCheckbox` |
| `DDL` (labeled **Data Entity**) | Data Entity **row Code** | `BoDropDownList` of rows in selected Application Context |
| `PEOPLEPICKER` | **`Identity.Users.ExternalObjectId`** (never `UserGUID`) | `BoPeoplePicker` + EAC adapter |

- `DDL` / `PEOPLEPICKER` are PF-only; Data Entity column types unchanged ([ADR-019](../../decisions/ADR-019-process-framework-metadata.md)).
- Type immutable after create. Column `Description` required and localized (`DescriptionTranslations`); portable fallback prefers en-CA.
- Column delete always cascades.

### Soft references and import warnings

- When `roles` and `securityGroups` both participate in an import file, Import Analysis **warns** if a Role’s `securityGroupAttributeCode` is not among the file’s Security Groups (dangling soft ref). Does not fail import.
- Runtime resolution of AttributeCode / DDL / PEOPLEPICKER per Application Context remains **Future Validation**.

### Code vs GUID

Database relationships use GUID FKs; UI, JSON, and soft references use **Codes**. Application Configuration JSON never contains GUIDs.

### Application Configuration JSON

Nested `processFramework.{steps|options|roles}.{metadataColumns|values}` (schemaVersion **2**; dual-read schemaVersion **1** flat keys). Sync order: metadata columns → roles → steps → options (removals reverse). Field tables: [`docs/data-portability.md`](../../docs/data-portability.md#process-framework-sections). AI field contract: [ai-authoring-contract.md](ai-authoring-contract.md).

### ERD

```mermaid
erDiagram
  EACApplications ||--o{ EACStepRoles : owns
  EACApplications ||--o{ EACSteps : owns
  EACApplications ||--o{ EACStepOptions : owns
  EACApplications ||--o{ EACProcessMetadataColumns : owns
  EACStepRoles ||--o{ EACSteps : "RoleGUID (optional)"
  EACSteps ||--o{ EACStepOptions : "StepGUID"
  EACSteps ||--o{ EACStepOptions : "NextStepGUID"
  EACProcessMetadataColumns ||--o{ EACProcessMetadataValues : defines
  EACProcessMetadataColumns ||--o{ EACProcessMetadataTranslations : "TEXT only"
```

Logical Code graph: `Role.code` ← `Step.roleCode`; `Step.code` ← `Option.stepCode` / `Option.nextStepCode`; `Role.securityGroupAttributeCode` ↔ Security Group `AttributeCode` (per Application Context, runtime FV).

---

## Ownership (technical)

| Concern | Owner |
| --- | --- |
| Tables, SPs, UI, validation, JSON sync | breezeon-system-admin-eac |
| EAC-domain architecture, authoring semantics, examples | STANDARDS (`architecture/process-framework/`, ADR-019) |

## Definition of Done

Any change affecting Process Framework **schema**, **metadata types**, **JSON contract**, **authoring semantics**, **happy-path convention**, or **rules** is incomplete until this tree (including [ai-analysis-contract.md](ai-analysis-contract.md)), [ADR-019](../../decisions/ADR-019-process-framework-metadata.md), [ADR-025](../../decisions/ADR-025-process-history.md) when initiation/`va` meanings change, [`docs/data-portability.md`](../../docs/data-portability.md), app-configuration deployment, EAC [`docs/db-model.md`](https://github.com/Breeze-On/breezeon-system-admin-eac/blob/main/docs/db-model.md), and thin product pointers are updated in the **same change set**. Keep the vision section clearly separate from normative authoring reality.
