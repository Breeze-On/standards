<!-- Classification: AA; Scope: application:eac; Domain: Platform; Capability: ProcessFramework -->
# Process Framework — Authoring Guide

Owner: Architecture (EAC)

For Application Administrators and Business Analysts who need to author a process definition **without** reading schema or Razor. Normative semantics (mental model, traversal, happy path): [README.md](README.md). Worked examples: [worked-examples.md](worked-examples.md). AI authoring: [ai-authoring-contract.md](ai-authoring-contract.md). AI analysis: [ai-analysis-contract.md](ai-analysis-contract.md).

---

## Before you start

1. Confirm you need a **new process** → that means a **new Application** (PF v1 = one process definition per Application).
2. You must be Global System Administrator or an Application administrator (`APP_*`).
3. Open EAC → `/app-configuration` → select Application + Business Entity context → **Process Framework** tab.

**UI card order (authoring order in the product):** Steps → Options → Roles.  
**Recommended design order (think first, then click):** Roles → Steps → Options → Metadata columns → validate → export/import.

**Mental model (read once):** **Role** = who acts; **Step** = unit of work / stage; **Option** = routing outcome from a Step; **`nextStepCode`** = where flow continues. The process starts at the **Entry Step** (lowest `sortOrder`). Option Code **`va`** is the platform **happy-path** route on every Actionable Step — follow `va` recursively until a Terminal Step. Details: [README.md](README.md).

---

## Step-by-step

### 1. Create Roles

On **Roles** (Entity view):

1. Add a Role for each **business actor group** (who is expected to act).
2. Set **Code** (kebab-case), **Type** = `Group`, optional **Security Group** (Attribute Code for the selected context).
3. Add metadata columns **`name`** and **`description`** under Settings (conventions — see README).
4. Save.

Role is **not** a permission grant — it names who should receive work.

### 2. Create Steps

On **Steps** (Entity view):

1. Add Steps for each activity or state.
2. Set **Code**, optional **Role**, **sortOrder** (the **lowest sortOrder is the Entry Step**).
3. Use metadata `name` / `description`.
4. Shape check:
   - Actionable → Role + later Options  
   - Terminal → no Options  
   - Informational → no Role  
   - Do **not** create Role-less Steps that still have Options (undefined in v1)

### Process History initiation (when the app uses Process History)

| Requirement | Detail |
| --- | --- |
| Entry Step code | **`00`** (lowest `sortOrder`) |
| Submit | Option **`va`** on step `00` (required) — also the happy-path Option leaving Entry |
| Save | Option **`va1`** on step `00` (optional). **Save meaning only on step `00`** — do not reuse `va1` elsewhere to mean Save. **`va1` is not the happy path** |
| Response Status | Option metadata **`response-status`** required on every option that can generate Process History |

See [ADR-025](../../decisions/ADR-025-process-history.md).

### 3. Create Options

On **Options** (Entity view):

1. For each Actionable Step, add one Option per business decision.
2. Set **Step**, **Code**, **Next Step**, sort order.
3. **Happy-path convention:** use Option Code **`va`** for the primary continue/approve/default route on **every** Actionable Step (including Entry). Alternate routes use other Codes (`return`, `reject`, `rj`, …).
4. Use metadata `name` / `description` and **`response-status`** (required for Process History).
5. Loops are allowed (Next Step can point earlier in the flow).

**Exception duty:** if this Application does **not** use `va` for the primary route, document the alternative rule in the application’s AA docs. Silent divergence is not allowed — AI agents and future apps rely on `va`.

### 4. Create Metadata (Settings)

For each of Steps / Options / Roles → **Settings**:

1. Prefer convention columns `name` and `description` first; on Options also add **`response-status`** (`isRequired`).
2. Add other business attributes (TEXT, NUMBER, DATE, BOOLEAN, Data Entity DDL, People Picker) as needed.
3. TEXT values are authored in **`en-CA`** (authoritative).
4. Save sends the full Application catalog.

### 5. Validation expectations

Import Analysis / planning may **warn** (never block) when:

- No terminal Step exists  
- Some Steps are unreachable (no inbound Option `nextStepCode`, excluding Entry)  
- A Step has a Role but zero Options  
- A Role’s Security Group Attribute Code is missing from the import file’s Security Groups (when that section participates)

Also self-check: every Actionable Step has a **`va`** happy-path Option unless you documented an exception.

Fix warnings before promoting to hosted environments when possible.

### 6. Import / export lifecycle

1. Export Application Configuration JSON from a known-good Application.  
2. Edit only the `processFramework` subtree (see AI contract hazards for `dataEntities`).  
3. Import → review Import Summary (creates/updates/removes + warnings) → confirm.  
4. Sync is replace semantics for participating sections.

Local seed JSON under EAC `sql/seed/` is a **technical fixture**, not business modelling guidance — prefer [worked-examples.md](worked-examples.md).
