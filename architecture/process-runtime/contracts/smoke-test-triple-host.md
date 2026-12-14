<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: ProcessRuntime -->
# Smoke test / Triple-Host (Process Runtime)

## Purpose

State the local and startup proof that a Process Runtime consumer reaches ENGINE and, when Request Numbers apply, executes GenerateSequence through the shared library.

This contract is the Process Runtime host dependency. It is distinct from UI Smoke Layer 1 ([testing.md](../../../docs/testing.md)).

## Business Purpose

A Process Runtime application starts only when catalog (EAC), process runtime (ENGINE), and the consumer are available together, so create, history, metadata resolution, and Request Numbers use the platform path.

## Owner

Architecture (this contract). Procedure detail: [local-development-scripts.md](../../../docs/local-development-scripts.md) § Triple-Host Runtime.

## Execution Owner

The consumer `dev-reset` / `dev-run` scripts assert ENGINE health and start the Triple-Host baseline. The consumer host registers the ENGINE Client. When the application exposes Request Numbers, the consumer host also registers library GenerateSequence services.

## Storage

No SQL object belongs to this contract. Configuration key: `ProcessEngine:BaseUrl`.

## Inputs

- Sibling `ProjectReference` to `BreezeOn.ProcessEngine.Client`
- `ProcessEngine:BaseUrl` (local: `https://localhost:7281`)
- ENGINE `GET /health`
- When Request Numbers apply: sibling `ProjectReference` to `BreezeOn.ProcessEngine` and `AddBreezeOnProcessEngine` (`IProcessSequenceService`, `IRequestNumberFormatter`)

## Outputs

- Consumer `dev-run` / `dev-reset` fail fast when ENGINE `/health` is down.
- Startup order completes as EAC (database ready) → ENGINE healthy → consumer.
- Local ports: ENGINE HTTPS `7281`, HTTP `5226`.

## Extension Points

Applications that do not consume Process Runtime stay Dual-Host (EAC + product). They do not adopt this contract.

Applications that consume any Process Runtime capability adopt the full ENGINE dependency. A single capability (CreateProcess only, History only, or `ResolveSequenceMetadata` only) does not narrow the dependency.

Library `AddBreezeOnProcessEngine` is required when Request Numbers apply. It is the GenerateSequence registration, in addition to the Client.

## Required Dependencies

- EAC host and shared database
- ENGINE host `BreezeOn.Engine` (`7281` / `5226`)
- [CreateProcess](create-process.md), [Process History](process-history.md), and ENGINE `ResolveSequenceMetadata` via the Client
- [GenerateSequence](generate-sequence.md) when Request Numbers apply

## Consumer Must

- Run Triple-Host: EAC + ENGINE + consumer, concurrently.
- Set `ProcessEngine:BaseUrl` to ENGINE.
- Reference `BreezeOn.ProcessEngine.Client`.
- Assert `GET {ProcessEngine:BaseUrl}/health` from `dev-run` and `dev-reset` (fail fast).
- Start ENGINE from consumer `dev-reset` when it is unhealthy, with the same sibling-start expectation as EAC.
- When Request Numbers apply, reference `BreezeOn.ProcessEngine` and call `AddBreezeOnProcessEngine` so `IProcessSequenceService` and `IRequestNumberFormatter` are registered.
- Leave EAC and ENGINE running when launching the product.

## Consumer Must Not

- Treat a capability subset as a waiver of Client, `ProcessEngine:BaseUrl`, Triple-Host, health validation, or startup checks.
- Point `ProcessEngine:BaseUrl` at the consumer.
- Hand-copy GenerateSequence or skip library DI when Request Numbers apply.
- Substitute UI Smoke Layer 1, schema required-object smoke, or operator URL checks for this host dependency.
- Call in-proc `IProcessRuntimeService` for CreateProcess, standalone History, or `ResolveSequenceMetadata`.

## Platform Must

- Expose ENGINE `GET /health`.
- Keep ENGINE ports `7281` / `5226` in the localhost port registry.
- Ship `AddBreezeOnProcessEngineClient` and `AddBreezeOnProcessEngine`.
- Document Triple-Host startup order in [local-development-scripts.md](../../../docs/local-development-scripts.md).

## Platform Must Not

- Publish a GenerateSequence HTTP API as a replacement for `IProcessSequenceService`.
- Document a Process Runtime consumer path that runs without ENGINE health.

## Reference Implementation

INV (`breezeon-corp-fin-inv`): Triple-Host, ports `7271` / `5216`, ENGINE `7281`, Client plus `AddBreezeOnProcessEngine`. **INV is the sole Process Runtime reference implementation.** QCR (`breezeon-busops-const-qcr`) is a Triple-Host consumer (ports `7272` / `5217`) and must not be cited as a Process Runtime reference.

## Current Implementation

Process Runtime consumers use the full ENGINE dependency model:

| Requirement | Current rule |
| --- | --- |
| Client | Sibling `ProjectReference` to `BreezeOn.ProcessEngine.Client` |
| `ProcessEngine:BaseUrl` | ENGINE (`https://localhost:7281` locally) |
| Baseline | EAC + ENGINE + consumer concurrently |
| Health | Consumer `dev-run` / `dev-reset` assert `GET …/health` and fail fast |
| Startup | EAC (database ready) → ENGINE `/health` → consumer. Product `dev-run` does not stop EAC or ENGINE |
| GenerateSequence | When Request Numbers apply, `AddBreezeOnProcessEngine` registers `IProcessSequenceService` and `IRequestNumberFormatter` in the consumer. There is no generate HTTP route |

ENGINE HTTP covers CreateProcess (initiation history included), standalone History, and `ResolveSequenceMetadata`. GenerateSequence execution stays in the consumer via the library service.

## Future Direction

No approved future change to Triple-Host or to this health and DI proof.

## Related Standards

- [local-development-scripts.md](../../../docs/local-development-scripts.md) § Triple-Host Runtime
- [generate-sequence.md](generate-sequence.md)
- [create-process.md](create-process.md)
- [process-history.md](process-history.md)
- [ADR-026](../../../decisions/ADR-026-process-engine-and-metadata-framework.md)
- [ADR-028](../../../decisions/ADR-028-process-runtime-ownership-process-engine.md)
- [testing.md](../../../docs/testing.md) § UI Smoke Layer 1 (separate standard)
- [application-bootstrap-checklist.md](../../../docs/application-bootstrap-checklist.md)
