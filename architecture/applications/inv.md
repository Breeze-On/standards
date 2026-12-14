<!-- Classification: AA; Scope: application:inv; Domain: Platform; Capability: Applications -->
# INV — Invoice Approval Request

Owner: Architecture

Current-reality description of **`breezeon-corp-fin-inv`** (UniqueCode `BREEZEON-CORP-FIN-INV`, Code `INV`).

## Role

BreezeOn product host for invoice approval. Consumes `BreezeOn.UI` (AuthN, AuthZ, shell) and Process Runtime via **ENGINE Client** (`BreezeOn.ProcessEngine.Client` + `ProcessEngine:BaseUrl` → `BreezeOn.Engine`) — full ENGINE dependency model / Triple-Host. Owns application Process **extension** `[BREEZEON-CORP-FIN-INV].[Process]`; **consumes** platform `Global.Process` / `ProcessGUID` (PE-owned). **Reference implementation** of GenerateSequence ([generate-sequence-capability.md](../process-runtime/generate-sequence-capability.md)). Does **not** own EAC `System` schema or the `Global` schema container.

## Implemented surfaces

| Surface | Behavior |
| --- | --- |
| Home | `BoNavHub` with cards: New Request, Status Report, My Tasks (listed when AE resolved; entry still AttributeCode-gated); links preserve `AE` via `IBoApplicationContextNavigation` |
| `/new-request` | Header tabs **Request Details** + **Additional Information**; **Process Request** then **Request Details** then **Invoice Details** (`BoGrid` Inline Edit, DE `products`, historical `UnitCost` snapshot, UI-only Total Cost + `BoGrid` aggregate footer; currency ISO from process Budget `CurrencyCode`); shell footer **Save** / **Submit** → Process Engine `CreateProcessAsync` then `[BREEZEON-CORP-FIN-INV].[Process]` + meaningful `[InvoiceDetails]` rows → Process View ([process-persistence.md](../../docs/ui/patterns/process-persistence.md)); DE lookup via SHARED-UI `IBoDataEntityLookupQueries`; AttributeCode gate after AE |
| `/process-view` | Terminal read-only Process View (`AE` + `PGUID`); App Title = `[Request Number] - [Application Name]`; stacked contextual SubTitle + Context Cards (**INV accent choice:** Blue / Turquoise / Purple / Green — application decision, not a Process-View color mandate); tabs **Summary** (`TAB-004`, first/default; LEFT Invoice / Purpose of Service / Invoice Details + platform Open Tasks + History Summary Mode) → **Request Details** → **Process History** (Process Request first + full history) — [process-view.md](../../docs/ui/patterns/process-view.md) |
| `/status-report` | SHARED-UI `BoStatusReportPage` + INV definition. Product consumer of [status-report.md](../../docs/ui/patterns/status-report.md) — **not** the platform reference. Invoice Total is SQL-expressible in INV's procedure. |
| `/my-tasks` | Empty `BoCard` (`MarginDensity=Content`); footer off; AttributeCode gates **after** AE establishment |
| `/select-context` | Multi-visible-context picker (`BoContextSelection`): Home-style AppTitle + brand panel; informational header card; compact icon/label BE cards |
| `/application-error` | Generic `BoApplicationError` — outside AE bootstrap chain; no title/message query transport |
| AuthN | Platform Entra OIDC (`AddBreezeOnAuthentication`); local **BreezeOn-LOCAL**; hosted registration input **BreezeOn-DEV** (process **Step 6** when requested) |
| AuthZ | Page catalog + `IBoAuthorizationService` (empty `RequiredGroupCodes`); Application Context Bootstrap + INV AttributeCode policy (`ADMIN` / `INITIATE` / `REPORT`; My Tasks = any authenticated) |
| App context | `AddBreezeOnApplicationAccess` with required AttributeCodes `ADMIN`/`INITIATE`/`REPORT` + `BoApplicationContextGate` |
| Local DB | `scripts/dev-reset.ps1` invokes sibling EAC reset, applies INV `sql/current_model/` (`[Process]` + `[InvoiceDetails]` + `P_GET_StatusReport`), installs `seed/eac`, then `sql/seed/` Process samples (18 FIN rows, history, Invoice Details — local only); day-to-day relaunch is `scripts/dev-run.ps1` — [`docs/local-database.md`](../../docs/local-database.md) · product [`docs/db-model.md`](https://github.com/Breeze-On/breezeon-corp-fin-inv/blob/main/docs/db-model.md) |

## UI Business Definitions

Panel structure / display / UI validation SSOT:
- New Request (`PanelInitiation`): product [`docs/business-definitions/INV.panel-PanelInitiation.ui-business-definition.json`](https://github.com/Breeze-On/breezeon-corp-fin-inv/blob/main/docs/business-definitions/INV.panel-PanelInitiation.ui-business-definition.json)
- Process View (`PanelProcessView`, includes Summary composition): product [`docs/business-definitions/INV.panel-PanelProcessView.ui-business-definition.json`](https://github.com/Breeze-On/breezeon-corp-fin-inv/blob/main/docs/business-definitions/INV.panel-PanelProcessView.ui-business-definition.json)
- Status Report (`PanelStatusReport`): product [`docs/business-definitions/INV.panel-PanelStatusReport.ui-business-definition.json`](https://github.com/Breeze-On/breezeon-corp-fin-inv/blob/main/docs/business-definitions/INV.panel-PanelStatusReport.ui-business-definition.json)

Org standard: [`docs/business-definitions.md`](../../docs/business-definitions.md).

## Related

- Process runtime: [`../process-runtime/README.md`](../process-runtime/README.md) · [generate-sequence-capability.md](../process-runtime/generate-sequence-capability.md) · [ADR-024](../../decisions/ADR-024-platform-process-root.md) · [ADR-028](../../decisions/ADR-028-process-runtime-ownership-process-engine.md)
- Process (worked example, not defaults): [`docs/ai/application-development-process.md`](../../docs/ai/application-development-process.md)
- Illustrative Step 1 instance: [`docs/ai/examples/application-definition.inv.json`](../../docs/ai/examples/application-definition.inv.json)
- EAC local configuration for INV: `breezeon-corp-fin-inv/seed/eac/` (imported by EAC `scripts/dev-reset.ps1`; not `breezeon-system-admin-eac/sql/seed/`) — [`docs/data-portability.md`](../../docs/data-portability.md) § Per-application `seed/eac`
- Landscape: [`../landscape.md`](../landscape.md)
