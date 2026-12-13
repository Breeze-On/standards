<!-- Classification: AA; Scope: platform; Domain: UI; Capability: Layout -->
# UI — Scroll workspace (fill host + anchored footer / paging)

Owner: UI

Shared UI–owned composition for fill workspaces where **scrollable content** and a **pinned footer** (typically discrete paging) share one vertical slot. Related: [shell.md § Scrollbar chrome](../shell/shell.md#scrollbar-chrome-locked--boscroll-ssot) · [shell.md § Scroll overflow affordance](../shell/shell.md#scroll-overflow-affordance-locked--boscroll-edge) · [status-report.md](../patterns/status-report.md) · [grids.md](../controls/grids.md) · [panels.md](panels.md) · [ux-conventions.md](../patterns/ux-conventions.md).

**No `BoScrollWorkspace` component.** Compose Shared UI CSS classes. Re-open a component gate only with a second concrete consumer in the same change set.

**Validation host:** [Status Report](../patterns/status-report.md) (`BoStatusReportPage` Cards) is the **first consumer**, **validation host**, and **implementation vehicle** that proves this pattern. Gallery Golden Harnesses → Status Report is the proof surface. Future pages consume this proven pattern — do not reinvent scroll-body/footer compositions or footer spacing.

## Composition (locked)

```text
.bo-scroll-workspace          (flex column; flex 1; min-height 0; overflow hidden)
  ├─ [optional pinned header] (flex 0)
  ├─ .bo-scroll-workspace__viewport  (flex 1; min-height 0; position relative; owns edge overlays)
  │    └─ .bo-scroll-workspace__body.bo-scroll  (flex 1; min-height 0; overflow auto)
  └─ .bo-scroll-workspace__footer         (flex 0; bottom-anchored; owns its spacing)
```

| Rule | Expectation |
| --- | --- |
| Viewport | Wraps the scroll body; owns **workspace chrome** edge overlays (`::before` / `::after`) — not content inset |
| Scroll body | Owns leftover height; primary scrollport — compose **`.bo-scroll`** on `__body` |
| Edge state | JS reads body scroll metrics; mirrors `data-bo-scroll-edge` onto **`.bo-scroll-workspace`** so viewport overlays respond |
| Footer | Permanently visible; sibling of the viewport (not inside the scrollport) |
| Slack | Empty space lives in the scroll body (or fill-mode table wrap), **never** as a dead band under the footer |
| Shell footer | `BoAppFooter` / Export stay **outside** this workspace |
| Product ban | Apps must not invent alternate flex recipes, parent-padding footer gaps, or product-local edge fades |

## Anchored paging (platform default)

When a **fill workspace** contains scrollable content and **discrete paging controls**:

- Paging remains **visible**.
- Paging remains **anchored** (sibling of the scrollport).
- **Only content scrolls.**

Pages must **not** decide this independently. Exceptions require UX Standards Compliance justification (challenge-by-default).

### Documented exceptions (challenged)

| Case | Why anchored paging is inappropriate | Treatment |
| --- | --- | --- |
| Content-sized Open Tasks (Process View Summary) | Grid+pager hug content; no dead space below pager | Content-sized host — not a fill workspace |
| Default content-flow `BoGrid` in short/dialog surfaces | Host is content-sized; no workspace bottom to pin to | Content-flow pager after table wrap remains valid |
| EAC workspace-scroll containing a full `BoGrid` | Outer product scroll is the workspace; Values grids scroll with it today | Exception until that host becomes a fill workspace with external pinned chrome |
| Infinite / virtual scroll / Load more | No discrete pager | Separate pattern if introduced — not an excuse to skip this default for discrete pagers |

Fill-mode `BoGrid` (table wrap absorbs height; pager `flex: 0`) satisfies the same outcome without an external `.bo-scroll-workspace` wrapper.

## Footer spacing ownership (locked)

**Footer region owns its spacing.** Vertical air above/below the pinned footer is defined on `.bo-scroll-workspace__footer` (Shared UI tokens such as `--bo-scroll-workspace-footer-padding-block-start` / `-end`), not on ancestors.

| Rule | Expectation |
| --- | --- |
| Ownership | Footer tokens + `__footer` rules — not parent section/app padding |
| Parent padding | When a section body hosts a scroll workspace with a pinned footer, **padding-bottom is 0** on that body **and** on enclosing fill Report/Main bodies that wrap the Data workspace (Status Report). Lateral/top inset may remain |
| Tokens | `--bo-scroll-workspace-footer-padding-block-start` (default **4px**) · `--bo-scroll-workspace-footer-padding-block-end` (default **2px**) — intentional air owned by the footer region |
| Stability | Footer metrics do not change with content volume or viewport size; only the scroll body height changes |
| Regression | Status Report / asset tests guard footer ownership; future parent padding changes must not move the footer |

Do **not** use `.bo-section__body` bottom padding as the lever for pager-to-edge spacing.

## Shared UI CSS

| Class | Role |
| --- | --- |
| `.bo-scroll-workspace` | Flex column fill host; carries mirrored `data-bo-scroll-edge` for chrome overlays |
| `.bo-scroll-workspace__viewport` | Relative fill slot over the scroll body; paints top/bottom edge overlays |
| `.bo-scroll-workspace__body` | Scroll region — must also carry `.bo-scroll` (metrics source; inset shadow suppressed here) |
| `.bo-scroll-workspace__footer` | Pinned footer / pager host — owns spacing tokens |

Opt out of edge affordance only with a documented exception (`data-bo-scroll-edge="off"` on the scrollport) — [shell.md § Scroll overflow affordance](../shell/shell.md#scroll-overflow-affordance-locked--boscroll-edge).

## Gallery

- Golden Harnesses → Status Report — pattern proof (shared workspace CSS, anchored pager, footer-owned spacing, edge affordance).
- Components → Other → Scroll workspace — CSS composition demo (not a new `Bo*` component).

## Enforcement

| Layer | Mechanism |
| --- | --- |
| STANDARDS | This file + UX Compliance rows |
| Shared UI | CSS tokens/classes; Status Report adopts them |
| Tests | Status Report asset asserts; scrollbar/affordance inventory |
| Dev Agent | Refuse fill workspaces that put discrete pagers inside the scrollport or leave dead band under the pager without an approved exception; refuse product-local scroll/footer/edge-fade forks |
