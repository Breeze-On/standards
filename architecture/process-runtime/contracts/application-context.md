<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: ProcessRuntime -->
# Application Context (CreateProcess binding)

## Purpose

Name the Application Context value CreateProcess requires, and point to the Application Context standard that owns that value.

## Business Purpose

Each runtime process binds to one Application Enabled context so process rows, variables, and access share the EAC join key `ApplicationEnabledGUID`.

## Owner

EAC owns Application Context (registration, Application Enabled rows, lifecycle). Process Engine stores the GUID it receives on `Global.Process`. This contract does not redefine Application Context.

## Execution Owner

The consumer reads the established Application Enabled GUID and passes it on CreateProcess. EAC remains the system of record for the Application Enabled row.

## Storage

EAC `System.EACApplicationsEnabled.ApplicationEnabledGUID`. Process Engine persists that value on `Global.Process.ApplicationEnabledGUID`. Canonical model: [app-context/README.md](../../app-context/README.md).

## Inputs

The established `IBoApplicationContext.ApplicationEnabledGUID` for the current Application Context.

## Outputs

`ApplicationEnabledGuid` on `CreateProcessRequest`, stored on the new `Global.Process` row. CreateProcess fails closed when that Application Context does not exist.

## Extension Points

None in this contract. Product AttributeCodes, AE query propagation, and bootstrap stay in the Application Context standard.

## Required Dependencies

- Application Context bootstrap before create — [ADR-022](../../../decisions/ADR-022-consumer-application-context-bootstrap.md) · [context-resolution.md](../../app-context/context-resolution.md)
- EAC Application Enabled row
- [CreateProcess](create-process.md)

## Consumer Must

- Establish a valid Application Enabled GUID before CreateProcess.
- Pass that GUID as `ApplicationEnabledGuid`.
- Read it from `IBoApplicationContext.ApplicationEnabledGUID`.

## Consumer Must Not

- Mint an Application Enabled GUID.
- Substitute Application Unique Code, a product code, or another ad-hoc context id for `ApplicationEnabledGuid`.
- Document a second context identifier for CreateProcess.

## Platform Must

- Require `ApplicationEnabledGuid` on CreateProcess.
- Persist it on `Global.Process`.
- Reject create when the Application Context row is missing.
- Leave Application Context ownership with EAC — [ADR-006](../../../decisions/ADR-006-application-context-ownership.md).

## Platform Must Not

- Define Application Enabled lifecycle, AE delete rules, or bootstrap inside Process Engine.
- Treat Application Context as a Process Engine-owned identifier.

## Reference Implementation

INV (`breezeon-corp-fin-inv`) passes the established Application Enabled GUID into Client `CreateProcessAsync`. The Application Context standard remains the definition; INV illustrates consumption.

## Current Implementation

CreateProcess HTTP input includes `ApplicationEnabledGuid` (`CreateProcessRequest`). `Global.P_POST_Process` validates the value against `System.EACApplicationsEnabled` and stores it on `Global.Process`.

Product hosts obtain the value from `IBoApplicationContext.ApplicationEnabledGUID` after Application Context bootstrap. AE is the join key. Session and cache placement of Application Context is [state-categories.md](../../session-and-cache/state-categories.md).

## Future Direction

No approved future change to this binding.

## Related Standards

- [app-context/README.md](../../app-context/README.md)
- [ae-query-string.md](../../app-context/ae-query-string.md)
- [bootstrap-and-cache.md](../../app-context/bootstrap-and-cache.md)
- [ADR-006](../../../decisions/ADR-006-application-context-ownership.md)
- [ADR-022](../../../decisions/ADR-022-consumer-application-context-bootstrap.md)
- [create-process.md](create-process.md)
- [ADR-024](../../../decisions/ADR-024-platform-process-root.md)
