<!-- Classification: DEC; Scope: platform; Domain: Engineering; Capability: AdrProcess -->
# ADR-038: Infrastructure V2 provisioning operations

Status: Accepted

## Context

Customer Environment provisioning in `breezeon-system-infrastructure` shipped as Infrastructure V1 with three operations: `ENSURE`, `RECREATE`, and `RECREATE_CE`. Combined recreation paths and soft-delete residue created operational complexity and made the long-term target harder to reason about.

BreezeOn needs a locked target architecture that:

- Replaces V1 as the approved provisioning model
- Keeps V1 intact and operational during transition
- Preserves V1 historical knowledge so solved problems are not repeated
- Separates create/reconcile from permanent deletion
- Makes Key Vault purge-protection posture explicit
- Freezes Cursor-agent live infrastructure execution by default, with documented exceptions that David alone may authorize

Living architecture (**what**): [`breezeon-system-infrastructure` `architecture/deployment.md`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/architecture/deployment.md) § Infrastructure provisioning V2. This ADR records **why**.

**Implementation status:** APPROVED and LOCKED. **Not implemented.** Current implementation remains V1 (`ENSURE` / `RECREATE` / `RECREATE_CE`).

## Decision

**Infrastructure V2 replaces V1 as the authoritative target provisioning architecture.**

### Version strategy

- V2 is the approved target for all active architecture documentation.
- V1 remains intact and operational during the transition and must not be presented as the long-term target.
- V1 implementation and historical knowledge are preserved until V2 is implemented and successfully tested; only then is V1 removed.
- Do not invent unnecessary parallel documentation structures; living contracts stay in `breezeon-system-infrastructure` `architecture/deployment.md`.

### Provisioning operations (exactly two)

**GENERATE**

- Create missing expected resources
- Reuse existing compliant resources
- Update existing resources when configuration changes are supported
- Never delete or replace existing resources
- Fail when an existing resource has an incompatible configuration requiring replacement
- Fail when resource identity or naming violates approved architecture
- Never silently accept architectural violations

**DROP**

- Permanently delete all expected resources within the explicitly authorized scope
- Never delete resources outside that scope
- Hard deletion is mandatory
- Purge resources where Azure requires a separate purge operation
- No soft-deleted resources may remain within the targeted deletion scope
- DROP must fail rather than report success if permanent deletion cannot be completed and verified

### Key Vault configuration (GENERATE)

When GENERATE creates an Azure Key Vault:

- Purge protection **MUST be DISABLED** (approved, locked, non-negotiable)
- Existing Key Vaults must be validated against this requirement
- A noncompliant existing Key Vault must cause GENERATE to fail rather than silently accept the configuration
- Purge protection is **not** a DROP configuration responsibility

### Removed operations

`ENSURE`, `RECREATE`, and `RECREATE_CE` are **not** part of V2.

Recreation is performed only as two separately triggered operations:

1. `DROP`
2. `GENERATE`

No automatic chaining or combined recreation workflow.

### Execution and testing governance

The default freeze remains in force. Cursor agents must **not**:

- execute any infrastructure provisioning workflows
- trigger `GENERATE` or `DROP`
- execute legacy V1 provisioning workflows
- initiate Azure infrastructure changes
- automatically execute infrastructure tests that create, modify, or delete Azure resources

unless a documented exception applies. David is the sole authority for freeze exceptions. Agents must not authorize their own executions. Agents may prepare implementations and report readiness. Live verification remains with David.

Documented exceptions, defined in living infra `architecture/deployment.md` § Live execution boundaries:

- Explicit one-run chat authorization by David for one named Infrastructure V2 workflow and its required inputs. One authorization permits one attempt. DROP requires separate explicit destructive-operation authorization. The authorization expires after execution or failure.
- A temporary four-run window covering `Customer-Environment - Generate`, `Customer-Environment - Drop`, `Application - Generate`, and `Application - Drop`. That window authorization does not itself dispatch any workflow. Each run still requires explicit current-prompt authorization. The window ends after four consumed runs, any failure, or cancellation.

Ordinary current-prompt cloud authorization in [ai-agent-governance.md](../docs/ai/ai-agent-governance.md) does **not** override this freeze unless it also satisfies a documented exception. Detailed live-execution rules, including freeze-restoration enforcement, remain in infra `architecture/deployment.md` § Live execution boundaries.

### Architectural continuity

Previously approved BreezeOn architecture remains in force unless explicitly superseded here, including Customer Environment ownership and boundaries ([ADR-035](ADR-035-customer-environment-architecture.md)), Landing Zone / Management Groups, subscription creation and association, infrastructure identity and OIDC, naming standards, and application configuration ownership. Document V2 without assuming its implementation already exists.

## Consequences

- Active architecture documentation must describe V2 as the approved target and clearly distinguish it from currently implemented V1 behavior.
- Org and product entry points route provisioning-target questions to infra `architecture/deployment.md` and this ADR.
- V1 runbooks and operational inventory remain valid for current execution until V2 ships.
- Hosted secret create/reuse language that names V1 ENSURE remains current reality; V2 GENERATE will own the equivalent path when implemented ([ADR-037](ADR-037-key-vault-consumption-and-authentication-credential-modernization.md)).
- Changing or lifting these locked V2 decisions requires updating this ADR (or superseding it) and the living infra deployment architecture in the same change set.
