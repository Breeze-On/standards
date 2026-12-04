<!-- Classification: TPL; Scope: platform; Domain: Engineering; Capability: Stack -->
# Dependabot template

Owner: Engineering

Baseline: [`dependabot.yml`](dependabot.yml) — weekly `nuget` + `github-actions` updates.

**Templates are baselines.** Product repositories **may extend** this file when justified (for example Dependabot `ignore` rules, supply-chain exceptions, or other product-specific policy). Extensions must remain greppable (owner + reason comments).

When refreshing a product `.github/dependabot.yml` from this template: **merge**, do not blindly overwrite — do not remove documented product extensions without owner review.

**Required companion GitHub setting (not in this YAML):** enable **Automatically delete head branches** (`delete_branch_on_merge: true`) on the repository. Dependabot merges must not leave orphaned `dependabot/*` branches. Policy: [`docs/security-governance.md`](../../docs/security-governance.md) § Repository expectations. Agent standing hygiene (no per-prompt auth): [`docs/ai/ai-agent-governance.md`](../../docs/ai/ai-agent-governance.md) § Standing exception — Dependabot / merged-head branch hygiene.

Policy SSOT: [`docs/security-governance.md`](../../docs/security-governance.md).
