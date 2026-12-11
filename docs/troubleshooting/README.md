<!-- Classification: OPS; Scope: platform; Domain: Operations; Capability: Troubleshooting -->
# Troubleshooting knowledge base

Owner: Operations

Symptom-driven diagnostic knowledge for BreezeOn platform operators and AI agents. Product repositories **link** here; they do not duplicate platform troubleshooting content.

## How to navigate

```text
Observation → Symptom article → Diagnostic Workflow → Root-cause article → Recovery / Prevention (AA or runbook)
```

1. Start at the **Symptoms index** (what you observe).
2. Follow the symptom’s **Diagnostic Workflow** (evidence narrows candidates).
3. Open the matching **root-cause** article for why / recovery / prevention links.
4. Or use the **Root causes index** when you already have an exception string or log signal (evidence text is greppable; there is no separate `signals/` tree).

**Separation:** Symptoms document **what is observed**. Root causes document **why it occurs**. Do not put causal deep-dives in symptom articles.

**Evidence-first:** A root-cause article requires an observable symptom, confirming evidence, and at least one reproducible diagnostic signal.

**Signals layer:** Deferred — see [Signals (deferred)](#signals-deferred). Do not add `signals/` without a later plan.

Related:

- Ordered operational procedures: [`../../runbooks/README.md`](../../runbooks/README.md)
- Hosting / App Service standards: [`../hosted-deployment.md`](../hosted-deployment.md)
- Documentation governance: [`../documentation.md`](../documentation.md)

## Symptoms index

| Article | Summary |
| --- | --- |
| [Provider login succeeds but app session is missing](symptoms/provider-login-succeeds-app-session-missing.md) | Provider completes; app session cookie never established |
| [Post-MFA `/signin-oidc` delayed before app loads](symptoms/post-mfa-signin-oidc-delayed.md) | MFA succeeds; browser stays on Microsoft redirect 5–10+s while AuthFlow `UserLoginUpdate` dominates |

## Root causes index

| Article | Summary | Last Validated |
| --- | --- | --- |
| [SQLAzureConnection missing or empty](root-causes/sqlazureconnection-missing-or-empty.md) | Missing or empty `SQLAzureConnection` aborts post-login Identity persistence | 2026-12-03 |
| [Identity SQL connection open blocks `/signin-oidc`](root-causes/identity-sql-connection-open-blocks-signin-oidc.md) | First Identity `SqlConnection.OpenAsync` (MI) dominates `UserLoginUpdate` | 2026-12-11 |

## Templates

| Template | Use |
| --- | --- |
| [Symptom template](templates/symptom-template.md) | Copy into `symptoms/<kebab-observable-summary>.md` |
| [Root-cause template](templates/root-cause-template.md) | Copy into `root-causes/<kebab-causal-mechanism>.md` |

## Governance summary

1. **Platform vs product** — reusable across apps → STANDARDS; app-unique quirks stay in the product until promotion criteria are met.
2. **No monolithic files** — one primary concern per article; no yearly incident dumps.
3. **Incidents enrich, they do not structure** — optional Illustrative occurrences (date / app / env / 2–5 context lines) only; no incident-named files.
4. **Evidence-first** — no folklore-only or theoretical root causes. **Known But Undiagnosed Branches** are **not** an evidence-first bypass.
5. **Symptom vs root-cause separation** — observe vs why; no duplicated causal prose in symptoms.
6. **Current reality** — confirmed knowledge only ([`../documentation.md`](../documentation.md)).
7. **Same-change-set** — new/renamed article ⇒ update this hub index (+ catalog/taxonomy when applicable).
8. **Precedence** — AA standards win; link prevention to AA; do not redefine contracts here.
9. **Naming** — human-readable kebab filenames; optional in-doc `Id` only; no `SYM-NNN` / `RC-NNN` prefixes.
10. **Candidate root causes** — workflow-ordered links; **no** confidence labels.
11. **First Confirmed / Last Validated** — root-cause articles record **First Confirmed** (set once at evidence-qualified creation; immutable except correction) and **Last Validated** (bump on re-confirm only, not on mere edits). Hub index shows **Last Validated** for scanability; First Confirmed remains in-article.
12. **Symptom ownership** — evolving a demonstration symptom to real usage **preserves** the article when it remains the best description of the observable. Retire fictional **examples/RCs**, not generic symptoms that still describe the class.
13. **Symptom without root cause** — always allowed. A symptom is an observable class; candidate RCs may be empty or partial; undiagnosed branches may be present.
14. **Known But Undiagnosed Branches** — approved concept; may appear inside symptom articles. See [Known But Undiagnosed Branches](#known-but-undiagnosed-branches).
15. **Unresolved investigations** — do **not** create premature symptom or root-cause articles. Prefer: continue an existing matching symptom’s Diagnostic Workflow; if an operational observation fits, record or reference a **Known But Undiagnosed Branch** on that symptom; otherwise keep work in tickets/chat/ops notes. Must **not** enter the KB: folklore RCs; incident-named files; theories; unresolved timelines; postmortems; “suspected” root-cause pages. No `investigations/` tree unless a later plan justifies it.
16. **Bootstrap history** — framework initially shipped with a fictional Contoso / `SampleCatalogConnection` root-cause example; that fictional RC was retired when the first real root-cause article landed. Generic symptoms that still describe observables were preserved.

## Known But Undiagnosed Branches

Approved troubleshooting concept. **Not** a document type, folder, or taxonomy. The section may appear **inside symptom articles**.

A Known But Undiagnosed Branch is:

- A **documented observation**
- **Operationally useful**
- **Not** an evidence-qualified root cause
- **Not** a workaround catalogue
- **Not** a place for theories

It does **not** bypass evidence-first. Promote to a root-cause article only when the evidence-first gate is met; then remove or narrow the undiagnosed entry.

**Allowed content**

- Observed behavior
- What was tried
- What changed the symptom (including what cleared it or did not)
- Missing evidence required to promote a root cause

**Forbidden content**

- Suspected causes
- Confidence ratings
- Root-cause speculation
- Recovery procedures that imply a diagnosis

**Short example**

| | |
| --- | --- |
| **Observation** | Issue clears in InPrivate. |
| **Acceptable** | Record the observation; record missing evidence (e.g. cookies, callback/`Set-Cookie`, host logs); route to evidence collection — do not invent a cause. |
| **Unacceptable** | Create a browser-session root-cause article from that observation alone. |

### Promotion criteria (product → STANDARDS)

Promote when **all** are true: applicable across products **or** caused by a shared platform component; expressible without product business rules; recovery/prevention is platform-operable; at least one durable distinguishing signal exists. After promotion, product docs keep a link only.

## Signals (deferred)

A `docs/troubleshooting/signals/` layer (exception / log / HTTP / browser message → RCs → symptoms) is **deferred**. Diagnostic Workflow + root-cause Diagnostic evidence + this hub’s root-cause index cover signal-first entry without a third article type. Revisit only if operators/AI still cannot find root causes from exception text after this model is in use.

## For contributors

1. Copy the appropriate template.
2. Use a self-describing kebab filename under `symptoms/` or `root-causes/`.
3. Satisfy evidence-first (root causes) and Diagnostic Workflow (symptoms).
4. Update both indexes on this page in the same change set.
5. Link prevention to AA docs; prefer runbook links for multi-step ops recovery already owned there.
6. When recording operator observations that are not yet root causes, use **Known But Undiagnosed Branches** on the matching symptom — do not invent RCs.
7. Unresolved investigations: reference or extend a Known But Undiagnosed Branch when appropriate; do not force premature symptom or root-cause creation; keep non-fitting work outside this tree until evidence-first is met.
