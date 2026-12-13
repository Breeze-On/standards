<!-- Classification: AA; Scope: application:qcr; Domain: Platform; Capability: Applications -->
# Quality Construction Report (QCR)

Owner: Product

Current-reality registration for the QCR product application.

| Field | Value |
| --- | --- |
| Repository | [`breezeon-busops-const-qcr`](https://github.com/Breeze-On/breezeon-busops-const-qcr) |
| UniqueCode | `BREEZEON-BUSOPS-CONST-QCR` |
| Code | `QCR` |
| Display name | Quality Construction Report |
| Hosted App Registration | `BreezeOn-DEV` |
| Local App Registration | `BreezeOn-LOCAL` |
| Customer branding | SF 49ers — primary `#AA0000`, secondary `#FFFFFF`, tertiary seed `#B3995D` (Light/Dark `--bo-color-tertiary` OKLCH theme-derived; OnTertiary for selected chrome) |
| EAC config | Consumer `seed/eac/` (not EAC `sql/seed`) |

Local development: sibling EAC + Shared UI + Process Engine; `scripts/dev-reset.ps1` / `dev-run.ps1`.

Status Report: SHARED-UI `BoStatusReportPage` consumer of [status-report.md](../../docs/ui/patterns/status-report.md) — **not** the platform reference. Product deltas live in the QCR repo (`docs/db-model.md`, six-field card CSS, Overall Score).
