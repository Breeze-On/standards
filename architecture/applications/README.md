<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: Applications -->
# Architecture — Applications

Owner: Architecture

Application reference documentation for mature BreezeOn applications that **consume** the platform. These documents are **not** platform-wide standards. **QCR and INV are not Status Report reference implementations** — implement Status Report from [status-report.md](../../docs/ui/patterns/status-report.md) and [database.md](../../docs/database.md).

| Application | Docs | Role |
| --- | --- | --- |
| EAC (Enterprise Administration Center) | [`eac.md`](eac.md) · [`eac-authorization-matrix.md`](eac-authorization-matrix.md) | Mature administration application and platform consumer within its defined completed scope |
| INV (Invoice Approval Request) | [`inv.md`](inv.md) | Product application consumer; **illustrative** of the application-development process — not the required shape of future apps and not Status Report SSOT |
| QCR (Quality Construction Report) | [`qcr.md`](qcr.md) | Product application consumer — not Status Report SSOT |

Rules:

- Do not promote application-specific behavior into platform standards merely because EAC, INV, or QCR implements it.
- Future apps add a row and dedicated files here; they consume STANDARDS by link and keep app AA in their own repos.
