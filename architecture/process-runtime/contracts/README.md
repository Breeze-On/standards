<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: ProcessRuntime -->
# Process runtime capability contracts

Owner: Architecture

Authoritative contracts for Process Runtime capabilities. Runtime model: [process-runtime/README.md](../README.md). Ownership: [ownership-matrix.md](../ownership-matrix.md). Decisions: [ADR-024](../../../decisions/ADR-024-platform-process-root.md) · [ADR-025](../../../decisions/ADR-025-process-history.md) · [ADR-026](../../../decisions/ADR-026-process-engine-and-metadata-framework.md) · [ADR-027](../../../decisions/ADR-027-request-number-and-sequence-allocation.md) · [ADR-028](../../../decisions/ADR-028-process-runtime-ownership-process-engine.md).

Each contract below is incomplete if any mandatory field is missing.

## Mandatory fields

Purpose · Business Purpose · Owner · Execution Owner · Storage · Inputs · Outputs · Extension Points · Required Dependencies · Consumer Must · Consumer Must Not · Platform Must · Platform Must Not · Reference Implementation · Current Implementation · Future Direction · Related Standards.

**Current Implementation** describes shipped behavior only. **Future Direction** describes unshipped direction only. Those two fields never share content.

## Index

| Contract | What it governs |
| --- | --- |
| [GenerateSequence](generate-sequence.md) | Shared `IProcessSequenceService` / `AddBreezeOnProcessEngine` execution; Request Number formatting; ENGINE `ResolveSequenceMetadata` |
| [CreateProcess](create-process.md) | ENGINE create of `Global.Process` plus the initiation history row |
| [Process History](process-history.md) | ENGINE ledger: initiation via CreateProcess; standalone record and list |
| [Application Context](application-context.md) | AE GUID passed to CreateProcess (pointer to the EAC Application Context standard) |
| [Status Report](status-report.md) | Request Number parity with `IRequestNumberFormatter` |
| [Smoke test / Triple-Host](smoke-test-triple-host.md) | ENGINE health, `ProcessEngine:BaseUrl`, Client, and GenerateSequence library DI |

GenerateSequence SSOT is [generate-sequence.md](generate-sequence.md). [generate-sequence-capability.md](../generate-sequence-capability.md) is a stable pointer to that contract.
