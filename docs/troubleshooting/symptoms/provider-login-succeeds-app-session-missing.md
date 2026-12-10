<!-- Classification: OPS; Scope: platform; Domain: Operations; Capability: Troubleshooting -->
# Provider login succeeds but app session is missing

Owner: Operations

| Field | Value |
| --- | --- |
| **Title** | Provider login succeeds but app session is missing |
| **Status** | Active |
| **Related root causes** | [SQLAzureConnection missing or empty](../root-causes/sqlazureconnection-missing-or-empty.md) |

## What users / operators observe

- Apparent MFA / account-picker loop after return from the identity provider
- Provider authentication appears to succeed
- Browser returns to the app
- App auth session cookie never established (or does not stick)
- User is bounced back into sign-in

## Distinguishing signals

- Provider round-trip occurs (Entra or other IdP completes; browser returns to the app)
- No durable app auth cookie in the browser
- App Service (or host) log activity during post-login persistence and/or cookie / `Set-Cookie` evidence on the provider callback

## Diagnostic Workflow

Ordered decision tree. Narrow candidate root causes via evidence — not a flat dump of possibles.

1. **Confirm symptom class** — Provider round-trip occurred; user returns to the app; session does not stick / sign-in restarts (not a raw AADSTS reply-URL failure page).
2. **Host logs first** — For the sign-in window, search App Service (or host) logs for `connectionString is empty` / `SqlIdentityConnectionFactory` / failures in `OnTokenValidated`.
3. **If empty-connection exception present** → [SQLAzureConnection missing or empty](../root-causes/sqlazureconnection-missing-or-empty.md). Stop.
4. **If exception absent** — Verify App Service Connection strings show non-empty `SQLAzureConnection` (rules out that root cause quickly).
5. **Client-state fork (diagnostic only — not a documented root cause)** — Retry the same URL in a fresh profile / InPrivate / after clearing site data.
   - If the loop **clears only** in the clean browser: do **not** select an undocumented root cause. See [Known But Undiagnosed Branches](#known-but-undiagnosed-branches). Capture missing evidence (cookie jar before/after; `/signin-oidc` status; `Set-Cookie`) **outside** the KB until a root cause can pass the evidence-first gate.
   - If the loop **persists** in the clean browser: continue host-side diagnosis.
6. **Callback / cookie branch** — Inspect whether the provider callback response sets the app auth cookie and whether subsequent requests send it.
7. **Other post-login exceptions** — Identity disabled user, SQL permission, session-gate errors, etc.: follow only when a matching evidence-qualified root-cause article exists; otherwise treat as unresolved (record/reference a Known But Undiagnosed Branch when the observation fits, or capture evidence outside the KB — do not invent an RC).
8. **Unknown** — Do not invent causes; do not force a new symptom or root-cause article; capture evidence until the evidence-first gate is met.

## Candidate root causes

- [SQLAzureConnection missing or empty](../root-causes/sqlazureconnection-missing-or-empty.md) — first branch when the empty-connection-string exception is present

Additional root causes may be linked later only when the evidence-first gate is met.

## What this is not

- Pure Entra AADSTS reply-URL failures
- Consent denial
- True Entra MFA misconfiguration (provider-side)

(Those belong in their own articles or runbooks when documented.)

## Known But Undiagnosed Branches

Documented, operationally useful observations that are **not** evidence-qualified root causes, **not** a workaround catalogue, and **not** a place for theories. See hub governance.

### Loop clears after fresh browser / InPrivate / clearing site data

- **Observed behavior:** Similar symptom class appears while hosted `SQLAzureConnection` is already present; the loop clears after a fresh browser profile, InPrivate/private browsing, or clearing site data.
- **What was tried / what changed the symptom:** Fresh profile, InPrivate, or clearing site data cleared the loop in the observed case(s).
- **Missing evidence (required to promote a root cause):** Cookie jar before/after; `/signin-oidc` Network outcome; whether `Set-Cookie` appears; host logs proving no server exception during the failing session.
- **Route:** Evidence collection only — do **not** create a browser-session root-cause article from this observation alone.

## Known Limitations

Informational only. Must **not** duplicate root-cause causal analysis.

- Similar bounce-back can arise from unrelated failure mechanisms
- Not every possible root cause is documented
- Cookie-vs-log ambiguity may require additional evidence before selecting a root cause
- A symptom may exist with zero or partial candidate root causes; undiagnosed branches may be present

## Related standards

- Hosting / App Service configuration: [`../../hosted-deployment.md`](../../hosted-deployment.md) § Hosted database connection
- SQL connection access model: [`../../../architecture/security.md`](../../../architecture/security.md)
