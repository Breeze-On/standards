<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: SessionCache -->
# Runtime scopes and lifecycle

Owner: Architecture

Related: [README.md](README.md) · [ADR-033](../../decisions/ADR-033-session-and-cache-architecture.md)

## Runtime Session definition

A **Runtime Session** is the runtime state associated with an actor’s interaction with a BreezeOn application.

- Authentication and Session are **separate** concepts.
- Human users, AI agents, service accounts, and integrations may all participate in sessions.
- Session architecture must remain actor-agnostic and future-proof.

Auth cookie mechanics remain under [session-management-standard.md](../identity-and-authentication/session-management-standard.md).

## Approved ownership scopes (closed)

| Scope | Role (summary) |
| --- | --- |
| Platform Scope | Platform-wide runtime concerns (e.g. authentication state consumption, preference personalization at platform level) |
| Application Scope | Per-application runtime and approved application-owned state/caches |
| Browser Scope | Shared within the browser process for that host (e.g. auth cookie shared across tabs on the same host) |
| Browser Tab Scope | Independent per-tab runtime (circuit / tab working state, Application Context resolution instance) |
| Page Scope | Per-page runtime state |

These are the **only** approved ownership scopes. New ownership scopes are not permitted without explicit architectural approval (deviation or ADR).

**Agent responsibility:** Agents MUST challenge any cache or state container that does not clearly map to an approved scope.

Application Context (AE) is **not** an ownership scope — see [state-categories.md](state-categories.md).

## Common lifecycle model

A common lifecycle vocabulary applies across approved scopes:

| State | Meaning |
| --- | --- |
| Created | Scope instance exists but is not yet active for interaction |
| Active | Scope is in use |
| Idle | Scope remains valid but without recent interaction (where applicable) |
| Expired | Scope is no longer valid |
| Terminated | Scope ended deliberately (e.g. logout, navigation away, tab close) |

Cookie **idle timeout** and **absolute lifetime** ([ADR-012](../../decisions/ADR-012-cookie-session-management.md) / session-management-standard) are authentication-ticket policy. They are **not** the same vocabulary as this runtime scope lifecycle model.

Expiration of owned state is otherwise lifecycle-driven — see [cache-governance.md](cache-governance.md).
