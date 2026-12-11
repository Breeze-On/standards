<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: SessionCache -->
# Browser runtime behavior

Owner: Architecture

Related: [README.md](README.md) · [ADR-033](../../decisions/ADR-033-session-and-cache-architecture.md) · [state-categories.md](state-categories.md)

## Navigation and page state

- **URL-derived state MUST survive refresh.**
- **Non-URL page state MUST NOT survive refresh** unless explicitly designed to do so.

The URL is the authoritative source of recoverable page state across refreshes, bookmarks, and deep links. AE propagation: [ae-query-string.md](../app-context/ae-query-string.md).

## Multi-tab behavior

Browser tabs are **independent runtime environments**.

State in one browser tab MUST NOT automatically modify state in another browser tab.

**Note:** The authentication cookie (`BreezeOn.Auth`) is shared at **Browser Scope** across tabs on the same host ([session-management-standard.md](../identity-and-authentication/session-management-standard.md)). Tab independence applies to Browser Tab– and Page–scoped runtime state (working data, circuit/workspace state, in-memory UI), not to inventing per-tab auth cookies.

## Refresh (F5) behavior

F5 creates a **new runtime instance** while preserving URL-derived state.

| Preserved | Not preserved |
| --- | --- |
| Route | Working Data State |
| Page parameters | Dirty State |
| Application Context (AE) when in URL | Unsaved forms |
| Other URL-derived state | Temporary UI state |
| Auth cookie (per ADR-012 — survives refresh until browser close / logout / expiry) | Navigation memory |

A refresh rebuilds the runtime from the URL (and surviving Browser/Platform artifacts such as the auth cookie), **not** from tab memory. Auth is **not** rebuilt from the URL.

EAC Configuration Session rebuilds on page refresh / new circuit per [configuration-session-cache.md](../app-configuration/configuration-session-cache.md).

## Logout behavior

Logout terminates all active BreezeOn runtime sessions for that application host flow.

Effects:

- Platform Session terminated (application auth cookie cleared; OIDC sign-out per session-management-standard)
- Application Session terminated
- Browser Session State cleared (session-scoped runtime)
- Browser Tab State cleared
- Page State cleared
- Working Data State lost

**User Preferences:** Logout clears Session State. Logout does **NOT** clear User Preferences.
