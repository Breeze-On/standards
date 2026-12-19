<!-- Classification: DEC; Scope: platform; Domain: Engineering; Capability: AdrProcess -->
# ADR-035: Customer Environment architecture

Status: Accepted

## Context

BreezeOn hosts multiple product applications for customers across environment labels. Without a single Azure isolation boundary, subscription sprawl, shared-resource ambiguity, and per-product infrastructure forks are likely. Organizational ADRs already cover App Registration sharing ([ADR-011](ADR-011-app-registration-per-customer-environment.md)) and related hosting concerns; the broader Azure resource isolation model needs an explicit org decision.

Living architecture (**what**): [`breezeon-system-infrastructure` `architecture/customer-environment.md`](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/architecture/customer-environment.md).

## Decision

**Customer Environment is the primary Azure isolation boundary.**

The following decisions derive from that boundary:

- One subscription per customer-environment
- One resource group per customer-environment
- One App Service Plan per customer-environment
- One Key Vault per customer-environment
- One SQL Server per customer-environment
- One SQL Database per customer-environment
- One App Registration per customer-environment
- Applications are the only 1..N object within a customer-environment

Applications consume shared environment infrastructure. The model is reusable for all customers, environment labels, and applications.

## Consequences

- Living Azure resource-model documentation is owned by `breezeon-system-infrastructure`, not duplicated as SSOT in product repos.
- App Registration cardinality aligns with [ADR-011](ADR-011-app-registration-per-customer-environment.md); detailed Entra/auth behavior remains in Identity & Authentication architecture.
- Infrastructure identity, deployment architecture, and naming process live in `breezeon-system-infrastructure` ([README_AI.md](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/README_AI.md)).
- Concrete Azure naming conventions are owned by [`breezeon-system-infrastructure` naming architecture](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/architecture/naming.md). Region and network strategies remain open until separately approved.
- Changing this isolation boundary requires updating this ADR (or superseding it) and the living customer-environment architecture in the same change set.
