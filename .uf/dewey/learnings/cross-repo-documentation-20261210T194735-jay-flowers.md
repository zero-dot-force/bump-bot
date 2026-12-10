---
tag: cross-repo-documentation
author: jay-flowers
category: gotcha
created_at: 2026-12-10T19:47:35Z
identity: cross-repo-documentation-20261210T194735-jay-flowers
tier: draft
as_of: "bump-bot@7b710480965cd1e551e241eb5baa0397f75a7006"
---

Key per-change website-tracker coverage by change-id binding, not topic words. reviewer-approval-counts (zero-dot-force/bump-bot#56, a reviewer-capability modification extending live mode) shipped with the unbound-force/website tracker recorded nowhere, while its predecessor holder #589 — the reviewer-live tracker, cited at reviewer-live/proposal.md:86 and reviewer-live/tasks.md:17, closed per verified review evidence — is topically adjacent ('verdicts that count' vs 'approvals that count') but scope-bound to the reviewer-live change. The house title convention 'docs: <tool> <feature> — <details> (<change-id>)' embeds the change-id, making the binding checkable without reading the body: when verifying Cross-Repo Documentation coverage for a follow-on capability change, match the tracker's change-id and open/closed state, and treat closed or different-change-id trackers as non-coverage even when their topics sound adjacent. Fourth occurrence of the alignment-audits-principles-only trap (after reviewer-shadow, reviewer-evals, reviewer-live — see learning constitution-compliance-20261210T152112-jay-flowers) and the first where the false cover was a closed, adjacent-scope predecessor.
