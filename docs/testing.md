<!-- Classification: AN; Scope: platform; Domain: Engineering; Capability: DocStandards -->
# Testing

Owner: Documentation

**Status:** Partially defined for broader org testing (unit / integration / coverage conventions). **Established and enforced today:** Schema Rebuild governance (ADR-031), mandatory validation progression / navigability (ADR-029), business exclusion lifecycle (ADR-030), and **UI Smoke Layer 1** ([ADR-034](../decisions/ADR-034-smoke-test-auth-harness.md)).

## Schema Rebuild governance (current)

Authority: [database.md](database.md) § Schema Rebuild governance · [ADR-031](../decisions/ADR-031-schema-ownership-and-current-model-ssot.md) · [templates/sql/README.md](../templates/sql/README.md).

Official three-layer model (**local-first**; GitHub Actions are **not** part of this governance):

| Layer | Role |
| --- | --- |
| **1 — Export validation (primary)** | `export-schema-rebuild` — deterministic regeneration of `sql/current_model.sql`; fail-fast on allowlist / source / forbidden `current-state.sql` / missing framework inputs. |
| **2 — Mandatory pre-push** | Platform hook via `install-schema-governance-hooks.ps1` — regenerates and compares; blocks push if the rebuild script is stale. No SQL Server / Docker / network / GitHub. |
| **3 — Local rebuild validation** | `test-schema-rebuild` — multi-apply on local SQL + smoke objects when schema rebuild behavior changes. |

**Layer 3 required when:** DDL / table / view / procedure / function / ownership / allowlist / owned-schema cleanup / export or generation logic changes.

**Layer 3 not required when:** README / docs-only / UI / unrelated app code / unrelated maintenance.

EAC post-reset required-object smoke (`sql/framework-required-objects.json`) remains defense in depth before seed. Consumer bootstrap must not be the first detector of missing framework objects.

## Mandatory validation progression (current)

Authority: [ADR-029](../decisions/ADR-029-validation-participation-and-navigate-to-first-failure.md) · [forms.md](ui/controls/forms.md) · [application-bootstrap-checklist.md](application-bootstrap-checklist.md) § Validation UX Audit.

Every product application with initiation / progression Submit **must** ship at least:

| Layer | Required coverage |
| --- | --- |
| Domain unit | Complete mandatory fixture → initiation/submit validator **passes** |
| Domain unit | Incomplete required field → fails with expected navigable `FieldKey` (or documented `ValidationAnchorKey`) |
| Domain unit | Business-excluded / N/A keys **absent** from failures |
| Domain unit | Every blocking error in negative fixtures has `FieldKey` or `ValidationAnchorKey` |
| Domain unit | Cross-field / aggregate Phase B **suppressed** while Phase A mandatory/structural domain failures exist |
| Domain unit | Aggregate / cross-field fails with navigable **`ValidationAnchorKey`** (preferred) when Phase A passes — not fake FieldKey ownership |
| Shared UI unit | `BoFieldChromeRules`: universal required message preferred; ReadOnly suppresses DisplayError / invalid chrome; host ErrorText participation excludes ReadOnly |
| Host / Shared UI | Failed Submit triggers navigate-to-first Phase 1 (Shared UI owns reusable navigator tests; apps prove wiring on Process/initiation forms) |
| Host | Empty-required domain keys are gated so they are **not** bound as field-label-specific `ErrorText` |
| Host | Multi-layer: domain chrome still applies on second Submit after a prior domain `ErrorText` attempt (no `fieldsOk` suppress); Phase B-only toast uses domain messages — [forms.md § Multi-layer validation](ui/controls/forms.md#multi-layer-validation--shared-ui--domain-locked) |
| Host | Validation Lifecycle: errors clear on resolve; business exclusion clears validation session state; reactivation starts with clean validation state — [forms.md](ui/controls/forms.md) § Platform standards · [application-bootstrap-checklist.md](application-bootstrap-checklist.md) § Validation Lifecycle Audit |

Shared UI: `BoValidationContext.GetFirstFailure`, presentation reveal, Gallery Submit auto-nav (including anchor-based cross-field demo), smooth scroll navigate helpers.

**Out of current org bar:** full Playwright matrix per app; CI analyzer proving every Submit path invokes `IBoValidationNavigator` (Future Validation until a low-false-positive detector exists — see ADR-029).

## Business exclusion lifecycle (current)

Authority: [ADR-030](../decisions/ADR-030-business-exclusion-state-lifecycle.md) · [forms.md](ui/controls/forms.md#business-exclusion-state-lifecycle-locked) · [application-bootstrap-checklist.md](application-bootstrap-checklist.md) § Business Exclusion Lifecycle Audit.

Every product application with conditional business exclusion / N/A applicability **must** ship at least:

| Layer | Required coverage |
| --- | --- |
| Domain unit | Values cleared from working/domain state when business-excluded |
| Domain / host | Validation session state cleared on exclude (chrome / ErrorText / anchors / badges / failed-group membership) |
| Domain unit | Excluded content does not participate in validation |
| Domain unit | Excluded content does not contribute domain state |
| Domain / persist unit | Excluded content absent from persistable Save payload |
| Domain unit | Reactivation creates fresh state via default initialization only (no prior user-entered restore) |
| Domain unit | Defaults restored only through standard initialization |
| Domain / persist unit | **Loaded record:** persisted value loaded → content becomes business-excluded → working model cleared immediately (no cache retain) |
| Domain / persist unit | **Loaded record:** Save removes excluded content from persistable payload (storage unchanged until Save) |
| Domain unit | **Loaded record:** reactivation does **not** restore previously loaded values |

Shared UI: `IsHidden` does not auto-clear binds — hosts execute platform lifecycle; Gallery demonstrates compliant host pattern.

**Out of current org bar:** automated CI detector for missing clear-on-exclude (Future Validation — see ADR-030).

## UI Smoke Layer 1 (current)

**Name:** UI Smoke Layer 1 (page-open). Do **not** confuse with Schema Rebuild Layer 1 (export validation) above, SQL required-object smoke, or operator hosted/onboarding smoke.

**Authority (SSOT):** this section · [ADR-034](../decisions/ADR-034-smoke-test-auth-harness.md) · [application-bootstrap-checklist.md](application-bootstrap-checklist.md) § UI Smoke Layer 1 · [planning-and-development-agents.md](ai/planning-and-development-agents.md).

**Status:** **Established platform standard.** Implemented, documented, and enforced. **Mandatory for every new BreezeOn product application.** Existing apps that ship UI must complete adoption (QCR, INV, and EAC local suites are in place). Reference implementations: product `tests/.../Smoke/` (e.g. QCR).

**Layer boundary (locked):** UI Smoke Layer 1 answers only — *Can the application page successfully open and render through normal BreezeOn security paths?* It does **not** cover workflows, Submit, business-process validation, role/security permutations, full Playwright matrices, or E2E testing. Broader automated testing layers (if defined later) are separate standards.

### Objective

Validate that major application pages can successfully open/render. Detect page-load regressions from invalid component parameters, DI failures, render exceptions, missing registrations, routing issues, and startup failures — without E2E / workflow / Submit coverage.

### Pass criteria (each covered route)

1. Application test host starts.
2. Navigation to the route completes.
3. Page renders successfully (stable marker defined per app — shell / page root / circuit-ready).
4. No unhandled browser `pageerror` (when a browser harness is used).
5. `#blazor-error-ui` is not visible (or equivalent error chrome absent in TestServer responses).

### Coverage

- **Primary source:** product `BoPageDefinition` page catalog routes.
- **Minimum for normal default-IA apps:** `/`, `/new-request`, `/status-report`, `/my-tasks`, plus Process View when in IA; Select Context / Application Error when catalogued.
- **Parameterized routes:** one fixture deep-link per family, or documented exclusion until a fixture exists.
- **EAC / Gallery:** catalog-driven (EAC) or explicit Gallery route list (Gallery has no page catalog). Gallery unauthenticated route-list smoke remains an adoption item where not yet present.

### Tooling and auth

- Test-hosted Blazor Interactive Server app via `WebApplicationFactory` (EnvironmentName `SmokeTest`). Authenticated TestServer page-open asserts are the implemented default; browser Playwright against Kestrel remains optional hardening within the same Layer 1 pass criteria — not a separate product testing layer.
- Platform **TestAuth** (`AddBreezeOnSmokeTestAuthentication`, SHARED-UI-owned) for authenticated product smoke — smoke-harness only; interactive local login remains real OIDC. Product `Program.cs` must not enable TestAuth for normal hosts; SmokeTest host skips OIDC registration.
- **TestAuth hardening (critical):** impossible to accidentally enable in hosted DEV/UAT/PRD — multi-guardrail (`SmokeTest` env name, no `WEBSITE_*`, deny `BREEZEON_HOSTED_ENVIRONMENT` DEV/UAT/PRD, code `ConfirmSmokeHarnessOnly`, separate API, startup fail-fast). Guard unit tests in SHARED-UI `BoSmokeTestAuthGuardTests`.

### Smoke Test User (platform-standard)

Platform **Smoke Test User** (`BoSmokeTestUserDefaults` / UPN `smoke.test@breezeon.local`) is used exclusively by UI Smoke Layer 1 automation.

| Rule | Requirement |
| --- | --- |
| Auth replacement | Replaces **interactive Entra authentication only** (via TestAuth) |
| Non-bypass | Does **not** bypass authorization, RLS, Application Context resolution, or page security — uses normal BreezeOn security paths |
| ADMIN | Automatically assigned to the application **ADMIN** group (AttributeCode `ADMIN` on product apps; EAC uses `GLOBAL-SYSTEM-ADMINISTRATORS` for admin-page coverage) |
| Seed | Provisioned automatically: EAC local `UpsertSmokeTestUser.sql` (Identity + GSA) + product `seed/eac` ADMIN membership JSON — no manual developer action; new apps inherit via templates |
| Hosted | **Never** provisioned by normal deployment pipelines into hosted DEV, UAT, or PRD |

Layer 1 validates page-open behavior, not role permutations — ADMIN/GSA membership avoids false failures from incomplete permissions while keeping AuthZ/RLS/AE on the normal path.

### Readiness checklist (required before claiming UI Smoke Layer 1 compliance)

- [ ] Smoke Test User exists (`Identity.Users` for `smoke.test@breezeon.local` / `BoSmokeTestUserDefaults`)
- [ ] Smoke Test User is assigned to the application ADMIN group (AttributeCode `ADMIN`; EAC: `GLOBAL-SYSTEM-ADMINISTRATORS`)
- [ ] TestAuth configuration is operational (`SmokeTest` host + `AddBreezeOnSmokeTestAuthentication`)
- [ ] Required seed data exists (local/test smoke seed pack applied)
- [ ] Required Application Context / setup exists for catalog destinations that need AE
- [ ] Route coverage configuration exists (page catalog / documented exclusions)
- [ ] Smoke suite executes successfully (`dotnet test` smoke project)

### Enforcement (locked)

| Stage | Rule |
| --- | --- |
| Local | UI Smoke Layer 1 must pass via `dotnet test` for merge readiness on apps that include the suite (required for all new product apps). |
| CI PR gate | Optional per app after the local suite is stable; not a substitute for the local suite requirement. |
| Bootstrap | Required for **new** product apps — [application-bootstrap-checklist.md](application-bootstrap-checklist.md) § UI Smoke Layer 1 (includes Smoke Test User readiness). |
| Planning / Development agents | Plans and Build Locally must include Smoke Test User + ADMIN seed + readiness checklist — [planning-and-development-agents.md](ai/planning-and-development-agents.md). |

**Fail reporting:** failing route + URL + exception/console snippet + screenshot (when browser harness used); non-zero `dotnet test` exit.

**Out of current org bar (not Layer 1):** full Playwright matrix per app (workflows, Submit, business assertions); security role permutation matrices; E2E business-process tests.

**Disambiguation:**

| Term | Meaning |
| --- | --- |
| UI Smoke Layer 1 | Automated page-open suite (this section) — typically `WebApplicationFactory` + TestAuth |
| Schema Rebuild Layer 1–3 | SQL export / pre-push / local rebuild governance |
| Required-object smoke | SQL `OBJECT_ID` checks after EAC reset |
| Operator smoke | Manual hit App Service URL after deploy / onboarding go-live |

## Scope of future standards

When conventions are established more broadly, this document may also cover:

- Unit testing
- Integration testing
- Naming conventions
- Coverage expectations beyond UI Smoke Layer 1
- Automated Submit→navigator architectural tests
- Automated clear-on-exclude architectural tests

UI Smoke Layer 1 itself is **not** future-state — it is current platform standard (above).

## Current practice (other areas)

Until organization-wide standards exist for unit/integration/coverage areas above, repositories may implement those approaches independently. Local test scripts and CI checks in a given repo are that repo’s practice, not org standards, unless documented here. **UI Smoke Layer 1** follows this document’s UI Smoke Layer 1 section — not an Emerging / optional program.

## For contributors

Update this document to describe **current reality only**. Do not reintroduce rollout-era wording (Emerging, pilot-only, Future Validation, “when adopted”) for capabilities that are already established and enforced.
