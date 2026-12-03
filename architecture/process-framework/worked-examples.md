<!-- Classification: AA; Scope: application:eac; Domain: Platform; Capability: ProcessFramework -->
# Process Framework — Worked Examples

Owner: Architecture (EAC)

Business narratives → Roles / Steps / Options → routing → JSON. Normative rules (mental model, **`va` happy path**): [README.md](README.md). Analysis: [ai-analysis-contract.md](ai-analysis-contract.md).

**Seed / sample configs** under EAC `sql/seed/` are **technical fixtures**, not modelling guidance. Prefer these examples.

Each example assumes **one Application = one process definition**.

**Platform convention in every example:** Option Code **`va`** is the happy-path / primary route on each Actionable Step. Alternate routes use other Codes. History-capable examples also use Entry Step **`00`**, optional Save **`va1`** on `00` only, and Option metadata **`response-status`**.

---

## 1. Purchase Approval (History-capable)

### Business narrative

Finance needs a purchase request flow: an initiator submits; a manager reviews; if returned, the initiator corrects; otherwise finance approves or rejects. Outcomes are Approved or Rejected. The application uses Process History.

### Roles

| Code | Name | Meaning |
| --- | --- | --- |
| `initiator` | Initiator | Person who submits / corrects the request |
| `manager` | Manager | First-line review |
| `finance` | Finance Approver | Final approval |

### Steps and Options

| Sort | Step | Role | Options → Next |
| --- | --- | --- | --- |
| 1 | `00` (Entry / Initiation) | initiator | **`va`** (Submit) → `manager-review`; `va1` (Save) → `00` |
| 2 | `manager-review` | manager | **`va`** → `finance-review`; `return` → `00` |
| 3 | `finance-review` | finance | **`va`** → `approved`; `reject` → `rejected` |
| 4 | `approved` | — | *(terminal)* |
| 5 | `rejected` | — | *(terminal)* |

**Happy path:** `00` —`va`→ `manager-review` —`va`→ `finance-review` —`va`→ `approved`.

Loops: `manager-review` / `return` → `00` is valid (alternate path; not happy path).

### JSON (excerpt)

```json
{
  "schemaVersion": 2,
  "processFramework": {
    "roles": {
      "metadataColumns": [
        { "code": "name", "dataType": "TEXT", "description": "Display name", "displayOrder": 1, "isRequired": true },
        { "code": "description", "dataType": "TEXT", "description": "Purpose", "displayOrder": 2, "isRequired": false }
      ],
      "values": [
        { "code": "initiator", "type": "Group", "sortOrder": 1, "securityGroupAttributeCode": "INITIATE", "metadata": { "name": { "en-CA": "Initiator" }, "description": { "en-CA": "Submits and corrects purchase requests" } } },
        { "code": "manager", "type": "Group", "sortOrder": 2, "securityGroupAttributeCode": "REPORT", "metadata": { "name": { "en-CA": "Manager" }, "description": { "en-CA": "First-line review" } } },
        { "code": "finance", "type": "Group", "sortOrder": 3, "securityGroupAttributeCode": "ADMIN", "metadata": { "name": { "en-CA": "Finance Approver" }, "description": { "en-CA": "Final approval" } } }
      ]
    },
    "steps": {
      "metadataColumns": [
        { "code": "name", "dataType": "TEXT", "description": "Display name", "displayOrder": 1, "isRequired": true },
        { "code": "description", "dataType": "TEXT", "description": "What happens", "displayOrder": 2, "isRequired": false }
      ],
      "values": [
        { "code": "00", "roleCode": "initiator", "sortOrder": 1, "metadata": { "name": { "en-CA": "Submit request" }, "description": { "en-CA": "Create or correct the purchase request" } } },
        { "code": "manager-review", "roleCode": "manager", "sortOrder": 2, "metadata": { "name": { "en-CA": "Manager review" }, "description": { "en-CA": "Review and approve or return" } } },
        { "code": "finance-review", "roleCode": "finance", "sortOrder": 3, "metadata": { "name": { "en-CA": "Finance review" }, "description": { "en-CA": "Final finance decision" } } },
        { "code": "approved", "sortOrder": 4, "metadata": { "name": { "en-CA": "Approved" }, "description": { "en-CA": "Purchase approved" } } },
        { "code": "rejected", "sortOrder": 5, "metadata": { "name": { "en-CA": "Rejected" }, "description": { "en-CA": "Purchase rejected" } } }
      ]
    },
    "options": {
      "metadataColumns": [
        { "code": "name", "dataType": "TEXT", "description": "Display name", "displayOrder": 1, "isRequired": true },
        { "code": "description", "dataType": "TEXT", "description": "Decision meaning", "displayOrder": 2, "isRequired": false },
        { "code": "response-status", "dataType": "TEXT", "description": "Process History response status", "displayOrder": 3, "isRequired": true }
      ],
      "values": [
        { "stepCode": "00", "code": "va", "nextStepCode": "manager-review", "sortOrder": 1, "metadata": { "name": { "en-CA": "Submit" }, "response-status": { "en-CA": "Submitted" } } },
        { "stepCode": "00", "code": "va1", "nextStepCode": "00", "sortOrder": 2, "metadata": { "name": { "en-CA": "Save" }, "response-status": { "en-CA": "Saved" } } },
        { "stepCode": "manager-review", "code": "va", "nextStepCode": "finance-review", "sortOrder": 1, "metadata": { "name": { "en-CA": "Approve to finance" }, "response-status": { "en-CA": "Manager approved" } } },
        { "stepCode": "manager-review", "code": "return", "nextStepCode": "00", "sortOrder": 2, "metadata": { "name": { "en-CA": "Return to initiator" }, "response-status": { "en-CA": "Returned" } } },
        { "stepCode": "finance-review", "code": "va", "nextStepCode": "approved", "sortOrder": 1, "metadata": { "name": { "en-CA": "Approve" }, "response-status": { "en-CA": "Approved" } } },
        { "stepCode": "finance-review", "code": "reject", "nextStepCode": "rejected", "sortOrder": 2, "metadata": { "name": { "en-CA": "Reject" }, "response-status": { "en-CA": "Rejected" } } }
      ]
    }
  }
}
```

**Not expressible in v1:** amount-based auto-routing (conditions) — every request follows explicit Options.

---

## 2. Employee Onboarding (definition graph + `va` happy path)

### Business narrative

HR starts onboarding; IT provisions access; facilities assigns a desk; HR closes. v1 can only model this as a **sequence** (not parallel HR/IT/Facilities).

**Label:** demonstrates the platform **`va` happy-path** convention on a linear flow. This sample is **not** History-initiation complete (Entry is not `00`; no `va1` / `response-status`). If the app uses Process History, remap Entry to `00`, add initiation Save as needed, and add `response-status` per [ADR-025](../../decisions/ADR-025-process-history.md).

### Roles

| Code | Name |
| --- | --- |
| `hr` | HR Coordinator |
| `it` | IT Provisioner |
| `facilities` | Facilities |

### Steps and Options (sequential)

| Sort | Step | Role | Options → Next |
| --- | --- | --- | --- |
| 1 | `hr-start` (Entry) | hr | **`va`** → `it-provision` |
| 2 | `it-provision` | it | **`va`** → `facilities-desk` |
| 3 | `facilities-desk` | facilities | **`va`** → `hr-close` |
| 4 | `hr-close` | hr | **`va`** → `completed` |
| 5 | `completed` | — | *(terminal)* |

**Happy path:** `hr-start` —`va`→ `it-provision` —`va`→ `facilities-desk` —`va`→ `hr-close` —`va`→ `completed`.

### JSON (excerpt)

```json
{
  "schemaVersion": 2,
  "processFramework": {
    "roles": {
      "metadataColumns": [
        { "code": "name", "dataType": "TEXT", "description": "Display name", "displayOrder": 1, "isRequired": true },
        { "code": "description", "dataType": "TEXT", "description": "Purpose", "displayOrder": 2, "isRequired": false }
      ],
      "values": [
        { "code": "hr", "type": "Group", "sortOrder": 1, "metadata": { "name": { "en-CA": "HR Coordinator" } } },
        { "code": "it", "type": "Group", "sortOrder": 2, "metadata": { "name": { "en-CA": "IT Provisioner" } } },
        { "code": "facilities", "type": "Group", "sortOrder": 3, "metadata": { "name": { "en-CA": "Facilities" } } }
      ]
    },
    "steps": {
      "metadataColumns": [
        { "code": "name", "dataType": "TEXT", "description": "Display name", "displayOrder": 1, "isRequired": true },
        { "code": "description", "dataType": "TEXT", "description": "What happens", "displayOrder": 2, "isRequired": false }
      ],
      "values": [
        { "code": "hr-start", "roleCode": "hr", "sortOrder": 1, "metadata": { "name": { "en-CA": "Start onboarding" } } },
        { "code": "it-provision", "roleCode": "it", "sortOrder": 2, "metadata": { "name": { "en-CA": "Provision access" } } },
        { "code": "facilities-desk", "roleCode": "facilities", "sortOrder": 3, "metadata": { "name": { "en-CA": "Assign desk" } } },
        { "code": "hr-close", "roleCode": "hr", "sortOrder": 4, "metadata": { "name": { "en-CA": "Close onboarding" } } },
        { "code": "completed", "sortOrder": 5, "metadata": { "name": { "en-CA": "Completed" } } }
      ]
    },
    "options": {
      "metadataColumns": [
        { "code": "name", "dataType": "TEXT", "description": "Display name", "displayOrder": 1, "isRequired": true },
        { "code": "description", "dataType": "TEXT", "description": "Decision meaning", "displayOrder": 2, "isRequired": false }
      ],
      "values": [
        { "stepCode": "hr-start", "code": "va", "nextStepCode": "it-provision", "sortOrder": 1, "metadata": { "name": { "en-CA": "Ready for IT" } } },
        { "stepCode": "it-provision", "code": "va", "nextStepCode": "facilities-desk", "sortOrder": 1, "metadata": { "name": { "en-CA": "Access ready" } } },
        { "stepCode": "facilities-desk", "code": "va", "nextStepCode": "hr-close", "sortOrder": 1, "metadata": { "name": { "en-CA": "Desk ready" } } },
        { "stepCode": "hr-close", "code": "va", "nextStepCode": "completed", "sortOrder": 1, "metadata": { "name": { "en-CA": "Mark complete" } } }
      ]
    }
  }
}
```

**Not expressible in v1:** parallel IT + Facilities tasks.

---

## 3. Vendor Review (recommended pattern)

**Narrative:** Procurement submits a vendor; compliance reviews; risk can return or approve; terminal Approved / Declined.

**Pattern:** Same as Purchase Approval (Actionable → Actionable → Terminals) with Roles `procurement`, `compliance`, `risk`. Happy-path Options use Code **`va`**; alternate Options use distinct Codes (`return`, `decline`). For History-capable apps, Entry = `00` with Submit `va` / optional Save `va1` and `response-status` on history-capable options. **Cannot** model risk-score branching without conditions (v1).

---

## 4. Change Request Routing (recommended pattern)

**Narrative:** Requester submits; change board chooses Standard vs Emergency path; both paths end at Implemented or Cancelled.

**Pattern:** Entry Step happy path uses **`va`** toward the default CAB path (for example standard). Alternate Entry Option (for example `emergency`) is **not** happy path. Each CAB Step uses **`va`** toward `implemented` and another Code toward `cancelled`. Routing is **manual Option choice**, not dynamic rules. History-capable apps: Entry code `00` + initiation rules as in example 1.
