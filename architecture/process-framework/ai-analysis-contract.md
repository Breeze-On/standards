<!-- Classification: AA; Scope: application:eac; Domain: Platform; Capability: ProcessFramework -->
# Process Framework — AI Analysis Contract

Owner: Architecture (EAC)

Machine-oriented contract so agents can **analyze, review, visualize, and document** a Process Framework definition **from configuration alone** (Application Configuration JSON or equivalent Code graph). Semantics SSOT: [README.md](README.md). Authoring (generate JSON): [ai-authoring-contract.md](ai-authoring-contract.md). Examples: [worked-examples.md](worked-examples.md).

Do **not** invent tribal rules beyond this document and the README. Do **not** assume a runtime workflow engine exists — PF is a **definition graph** only.

---

## Objective

Given PF configuration, an AI agent must confidently answer:

- Who performs each Step?
- What is the happy path?
- What are the alternate routes?
- Which Steps are unreachable?
- Which Steps are terminal?
- How does the process flow from initiation / Entry to completion?

without undocumented platform knowledge.

---

## Inputs

Prefer Application Configuration JSON `processFramework.{roles|steps|options}.{metadataColumns|values}` (schemaVersion **2**). Equivalent Code graphs from EAC exports or DB Code projections are acceptable when Codes and `nextStepCode` edges are complete.

---

## Mandatory analysis capabilities

| Capability | How to derive |
| --- | --- |
| **Reconstruct the complete process graph** | Nodes = Steps (`code`, `sortOrder`, optional `roleCode`, metadata). Directed edges = Options (`stepCode` → `nextStepCode`, labeled by Option `code` + display `name` when present). |
| **Identify Entry Step** | Step with the **lowest `sortOrder`**. For History-capable processes, that Step’s code **must** be `00`. |
| **Identify Terminal Steps** | Steps with **zero** outgoing Options. |
| **Follow the happy path** | [Happy-path algorithm](#happy-path-algorithm) — recursively follow Option Code **`va`**. |
| **Explain all alternate routes** | Every Option whose `code` is **not** `va` (and `va1` on Step `00` when present): state source Step, Option code/name, destination Step. |
| **Detect unreachable Steps** | Per [normative definition](#unreachable-step): no Option’s `nextStepCode` equals the Step’s `code`, **excluding Entry**. |
| **Detect orphaned routing targets** | `nextStepCode` that does not match any Step `code`. |
| **Detect missing NextStep references** | Option missing `nextStepCode`, or `nextStepCode` empty / unresolved. |
| **Detect cycles** | Directed cycles in the full graph. Note intentional loops (for example return-for-correction). Separately flag if the **happy-path `va` walk** revisits a Step before a Terminal (accidental happy-path cycle). |
| **Explain Role ownership per Step** | Resolve `roleCode` → Role (`code`, metadata `name`/`description`, optional `securityGroupAttributeCode`). Actionable Steps should have a Role; Terminal / Informational typically do not. |
| **Generate process documentation and diagrams** | Narrative (Entry → happy path → terminals → alternates → warnings) plus a mermaid (or equivalent) flowchart from the reconstructed graph. |

---

## Happy-path algorithm

Platform convention (README): Option Code **`va`** is the primary / default / happy-path route on each Actionable Step.

1. Start at the **Entry Step** (History-capable: Step **`00`**).
2. If the current Step is **Terminal**, stop — happy path complete.
3. Select the Option on the current Step whose Code is **`va`**.
4. If none exists → report **broken / non-conformant happy path** (unless the application AA docs document an exception).
5. Advance to that Option’s **`nextStepCode`**.
6. Repeat from step 2.

**Initiation overlay (History-capable):** on Step `00`, `va` = Submit **and** happy-path leave-Entry; `va1` = Save only on `00` and is **not** part of the happy-path walk ([ADR-025](../../decisions/ADR-025-process-history.md)).

**Exception duty:** if the application does not use `va` for the primary route, read the application’s documented alternative; do not invent one.

---

## Unreachable Step

> **Unreachable Step:** a Step for which **no Option** in the process points to it through `nextStepCode`, **excluding the Entry Step**.

| Concept | Not the same as |
| --- | --- |
| Unreachable | Not on the happy path; alternate-path-only; Terminal |
| Not on the happy path | Still reachable via some non-`va` Option |
| Alternate path only | Reachable; simply off the recursive `va` walk |
| Terminal | Zero **outgoing** Options (inbound may exist) |

---

## Required analysis output shape

When asked to analyze or review a PF definition, produce at least:

1. **Summary** — Application/process intent in one short paragraph when metadata supports it.
2. **Roles** — table of Role code → who performs work.
3. **Entry / Terminals** — Entry Step code; list of Terminal Step codes.
4. **Happy path** — ordered Step codes from Entry to Terminal via `va`, or an explicit non-conformance / exception note.
5. **Alternate routes** — list of non-`va` (and initiation `va1`) Options with destinations.
6. **Graph findings** — unreachable Steps; orphaned targets; missing NextStep; cycles (full graph + happy-path).
7. **Role ownership** — Step → Role mapping for Actionable Steps.
8. **Diagram** — mermaid flowchart (Steps as nodes; Options as edge labels). Prefer highlighting happy-path edges (for example bold or a note listing `va` edges).

---

## Mini-example (analysis)

Configuration (abbreviated): Steps `00` (Entry, role initiator), `01` (manager), `approved` / `rejected` (terminals). Options: `00/va` → `01`, `00/va1` → `00`, `01/va` → `approved`, `01/rj` → `rejected`.

| Finding | Result |
| --- | --- |
| Entry | `00` |
| Terminals | `approved`, `rejected` |
| Happy path | `00` —`va`→ `01` —`va`→ `approved` |
| Alternate routes | `00/va1` → `00` (Save; not happy path); `01/rj` → `rejected` |
| Unreachable | none |
| Role ownership | `00` → initiator; `01` → manager; terminals → none |

```mermaid
flowchart LR
  s00["00 Entry"] -->|va| s01["01 Review"]
  s00 -->|va1 Save| s00
  s01 -->|va| approved["approved"]
  s01 -->|rj| rejected["rejected"]
```

---

## Anti-patterns (do not do)

| Anti-pattern | Correct behavior |
| --- | --- |
| Treat `va1` as happy path | `va1` on `00` is Save only; skip in happy-path walk |
| Call a Step “unreachable” because it is off the happy path | Use the inbound-edge definition |
| Assume runtime execution / task assignment from PF alone | Report definition-graph facts only |
| Invent a different default Option Code | Use `va` unless a documented application exception exists |
| Fail analysis because Import graph-lint is warnings-only | Still **report** unreachable / missing terminal / role-without-options as findings |

---

## Related

- Mental model + algorithm SSOT: [README.md](README.md)
- Generate conforming JSON: [ai-authoring-contract.md](ai-authoring-contract.md)
- Human authoring: [authoring-guide.md](authoring-guide.md)
- History initiation: [ADR-025](../../decisions/ADR-025-process-history.md)
