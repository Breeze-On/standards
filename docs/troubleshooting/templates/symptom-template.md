<!-- Classification: TPL; Scope: platform; Domain: Operations; Capability: Troubleshooting -->
# Symptom article template

Owner: Operations

Copy this file to `docs/troubleshooting/symptoms/<kebab-observable-summary>.md` and fill every section. Add a row to the Symptoms index in [`../README.md`](../README.md).

**Separation:** A symptom article documents **what is observed**. Detailed causal analysis belongs only in root-cause articles.

A symptom may exist with **zero or partial** candidate root causes. Evolving a demonstration symptom to real usage **preserves** the article when it remains the best description of the observable.

```text
```

| Field | Value |
| --- | --- |
| **Title** | |
| **Status** | Active |
| **Related root causes** | links to `../root-causes/…` (workflow order; no confidence labels) |
| **Id** | (optional — stable metadata only; must not drive the filename) |

## What users / operators observe

- (bullet observables only)

## Distinguishing signals

- (logs, HTTP, cookie/session, or other evidence that confirm this symptom class)

## Diagnostic Workflow

Ordered decision tree. Primary mechanism for narrowing candidate root causes via evidence — not a flat dump of possibles.

1. …
2. …
3. …
4. Continue remaining branches until evidence selects a root cause, a **Known But Undiagnosed Branch** should be recorded/referenced, or the workflow ends in “unknown — capture new evidence” (see hub unresolved-investigation governance — do not force premature symptom or RC creation)

## Candidate root causes

Linked root-cause articles only. Order follows Diagnostic Workflow sequencing where appropriate. **Do not** attach High/Medium/Low (or any) confidence labels. May be empty when no evidence-qualified RC exists yet.

- [title](../root-causes/kebab-name.md)

## What this is not

- (nearby symptoms to avoid mis-routing)

## Known But Undiagnosed Branches

Optional section **inside this symptom article**. Approved concept — see hub [`../README.md`](../README.md) § Known But Undiagnosed Branches. A documented, operationally useful observation that is **not** an evidence-qualified root cause, **not** a workaround catalogue, and **not** a place for theories. **Not** an evidence-first bypass.

**Allowed:** observed behavior; what was tried; what changed the symptom; missing evidence required to promote a root cause.

**Forbidden:** suspected causes; confidence ratings; root-cause speculation; recovery procedures that imply a diagnosis.

**Example:** Observation — issue clears in InPrivate. Acceptable — record observation + missing evidence + route to evidence collection. Unacceptable — create a browser-session root-cause article from that alone.

When evidence later qualifies a root cause: add the RC article, link it under Candidate root causes, and remove or narrow the undiagnosed entry.

### (observation short title)

- …

## Known Limitations

Informational only. Must **not** duplicate root-cause causal analysis. Must **not** stock specific undiagnosed operator observations (those belong under Known But Undiagnosed Branches).

- Overlaps with other symptom classes (if any)
- Ambiguous diagnosis edges
- Undocumented root causes may still exist
- Additional evidence may be required

## Related standards

- (AA links for context only)

---

**Forbidden:** full recovery procedures; causal deep-dives; incident timelines/postmortems; product-only workarounds that belong in a product note until promoted; candidate lists without a Diagnostic Workflow; confidence labels on candidate root causes; folklore root causes disguised as undiagnosed branches.
