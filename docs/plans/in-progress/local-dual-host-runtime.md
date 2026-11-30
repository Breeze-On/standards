<!-- Classification: P; Scope: platform; Domain: Engineering; Capability: LocalDevelopment -->
# Local Dual-Host Runtime (EAC + product)

Status: implementing
Authority: STANDARDS `docs/local-development-scripts.md` § Dual-Host Runtime · `docs/local-database.md`

## Mandatory standard (deliverable 20)

Every BreezeOn application **must** support concurrent execution of EAC and the product application using distinct localhost URLs while sharing `BreezeOnLocal`. Not optional.

Forbidden: stop-EAC-to-run-product; stop-product-to-run-EAC; separate local DBs; manual config switching.

## Launch-profile / ports (deliverable 21)

Permanent registry (STANDARDS review to retire):

| Owner | HTTPS | HTTP |
| --- | --- | --- |
| EAC | 7261 | 5206 |
| INV | 7271 | 5216 |
| QCR | 7272 | 5217 |

## Standards + docs (deliverables 22–23)

Codified across local-development-scripts, local-database, application-bootstrap-checklist, application-model, environments, glossary, documentation, identity local-development-standard, AI process/adoption/quickstart/summary, EAC/INV/QCR README + README_AI.

## Remediation (deliverable 24)

- QCR ports remapped to 7272/5217; scripts Dual-Host; Entra redirect docs for 7272 (human registers on BreezeOn-LOCAL).
- EAC `dev-reset.ps1 -SkipLaunch`; consumers invoke it then launch EAC + product.
- Automated: `standards/scripts/assert-localhost-ports.ps1`.
- Application-centric bootstrap: product `dev-reset` remains morning entry; sibling EAC minimized to “clone next to app”; Future Validation: further reduce visible sibling coupling.

## Validation

- Assert ports for EAC, INV, QCR via `assert-localhost-ports.ps1`.
- Concurrent EAC+INV and EAC+QCR using documented Dual-Host process only.
