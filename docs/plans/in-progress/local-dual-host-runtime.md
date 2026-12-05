<!-- Classification: P; Scope: platform; Domain: Engineering; Capability: LocalDevelopment -->
# Local Dual-Host Runtime (EAC + product)

Status: open — remaining Future Validation only  
Authority: STANDARDS `docs/local-development-scripts.md` § Dual-Host Runtime · `docs/local-database.md`

## Delivered (permanent SSOT)

Dual-Host mandate, ports registry, `dev-reset` / `dev-run` responsibilities, EAC-consumer bootstrap, and product README routing are codified in STANDARDS + EAC/INV/QCR entry docs. QCR ports remapped; `assert-localhost-ports.ps1` automated.

Do **not** restate the full Dual-Host standard here — read the permanent docs above.

## Remaining open work

| Item | Notes |
| --- | --- |
| Further reduce visible sibling-EAC coupling | Future Validation only — product `dev-reset` still locates sibling EAC checkout; keep documenting “clone EAC next to app” until a tighter bootstrap lands |

## Validation (current)

- Assert ports for EAC, INV, QCR via `standards/scripts/assert-localhost-ports.ps1`.
- Concurrent EAC+INV and EAC+QCR using documented Dual-Host process only.
