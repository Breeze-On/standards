<!-- Classification: TPL; Scope: platform; Domain: Operations; Capability: Troubleshooting -->
# Root-cause article template

Owner: Operations

Copy this file to `docs/troubleshooting/root-causes/<kebab-causal-mechanism>.md` and fill every section. Add a row to the Root causes index in [`../README.md`](../README.md).

**Evidence-first:** Create a root-cause article only when there is (a) an observable symptom, (b) confirming evidence, and (c) at least one reproducible diagnostic signal. No folklore-only or purely theoretical articles.

**Separation:** A root-cause article documents **why it occurs**. Do not rely on symptom articles for causal depth.

```text
```

| Field | Value |
| --- | --- |
| **Title** | |
| **Status** | Active |
| **Related symptoms** | links to `../symptoms/…` |
| **First Confirmed** | YYYY-MM-DD — date of first evidence-qualified confirmation (set once; immutable except correction) |
| **Last Validated** | YYYY-MM-DD — date last re-confirmed against current platform architecture |
| **Id** | (optional — stable metadata only; must not drive the filename) |

Set **First Confirmed** once when the article first passes the evidence-first gate. Update **Last Validated** when the root cause is re-confirmed. Do **not** bump **Last Validated** solely because prose or formatting was edited. The two dates remain distinct fields even when equal.

## Summary

(one short causal statement)

## Failure mechanism

(where in the stack it breaks)

## Diagnostic evidence

(exact signals that confirm this root cause — exception text, missing App Setting, etc.)

## Recovery

Numbered steps **or** link to an existing runbook / AA procedure (prefer link when SSOT already exists).

1. …

## Prevention

Links to AA checklists / adoption steps. Call out any AA gap fixed in the same change set. Do not redefine AA contracts inline.

- …

## Related symptoms

- [title](../symptoms/kebab-name.md)

## Illustrative occurrences

Optional and sparse. Each entry may include **date**, **application**, **environment**, plus **2–5 concise context lines**. Not a postmortem and not a dedicated incident document. Only under the root cause that evidence confirmed.

### YYYY-MM-DD · application · environment

- …
- …

---

**Forbidden:** dumping every historical ticket; redefining AA contracts inline; creating articles from suspicion alone; incident-named files.
