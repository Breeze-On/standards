<!-- Classification: DEC; Scope: platform; Domain: Engineering; Capability: AdrProcess -->
# ADR-034: Smoke-harness TestAuth (UI Smoke Layer 1)

Status: Amended

Harness implementation ownership is amended by [ADR-036](ADR-036-shared-runtime-repository-ownership.md). **Current implementation** remains SHARED-UI. **Approved target** for the TestAuth handler is `BreezeOn.Runtime`. Product tests keep calling the smoke API. Gallery remains unauthenticated. Guardrails in this ADR remain in force.

## Context

UI Smoke Layer 1 needs authenticated page-open automation without interactive Entra login. Interactive local development must remain real OIDC ([ADR-009](ADR-009-entra-oidc-cookie-authentication.md), [local-development-standard.md](../architecture/identity-and-authentication/local-development-standard.md)). A single configuration flag that could be flipped on hosted App Services is unacceptable.

## Decision

- **Current implementation:** SHARED-UI owns **`AddBreezeOnSmokeTestAuthentication`** — a **separate** API from `AddBreezeOnAuthentication`.
- **Approved target:** the TestAuth handler moves to **`BreezeOn.Runtime`** ([ADR-036](ADR-036-shared-runtime-repository-ownership.md)). Until migration ships, smoke hosts keep using the current SHARED-UI API.
- Product `Program.cs` **must not** call the smoke API. Only smoke/test hosts (e.g. `WebApplicationFactory` / Playwright harness) may register TestAuth.
- TestAuth is allowed only when **all** guardrails pass (fail-fast otherwise):
  1. Separate API (not auto-enabled from normal auth)
  2. `IHostEnvironment.EnvironmentName == SmokeTest`
  3. No Azure App Service signals (`WEBSITE_SITE_NAME` / `WEBSITE_INSTANCE_ID`)
  4. `BREEZEON_HOSTED_ENVIRONMENT` is not DEV/UAT/PRD
  5. `ConfirmSmokeHarnessOnly = true` via **code** callback (not configuration alone)
  6. Startup throws on any violation
- Interactive Development and hosted DEV/UAT/PRD continue to use Entra OIDC + cookies only.
- The local-development “no bypass” rule is amended: **smoke-harness TestAuth is the sole approved exception**, scoped as above.
- Platform **Smoke Test User** (`BoSmokeTestUserDefaults`, UPN `smoke.test@breezeon.local`) is the canonical TestAuth principal:
  - Replaces interactive Entra **only**; does **not** bypass authorization, RLS, Application Context, or page security.
  - Automatically assigned to application **ADMIN** (AttributeCode `ADMIN`; EAC: `GLOBAL-SYSTEM-ADMINISTRATORS`).
  - Provisioned automatically by local/test seed (`UpsertSmokeTestUser.sql` + product `seed/eac` ADMIN membership) — never by hosted DEV/UAT/PRD pipelines.

## Consequences

- UI Smoke Layer 1 is an established, enforced platform standard that authenticates catalog page-open routes in automation via this TestAuth model.
- Accidental hosted enablement is treated as a critical security defect; multi-guardrail design is mandatory.
- Smoke Test User + ADMIN seed is part of UI Smoke Layer 1 readiness ([testing.md](../docs/testing.md) § Smoke Test User / Readiness checklist).
- Identity tree docs and [testing.md](../docs/testing.md) § UI Smoke Layer 1 describe the exception and ownership.
- Superseding this model requires updating this ADR in the same change set as SHARED-UI code.
