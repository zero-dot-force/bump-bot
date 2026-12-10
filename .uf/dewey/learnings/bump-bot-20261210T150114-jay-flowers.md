---
tag: bump-bot
author: jay-flowers
category: pattern
created_at: 2026-12-10T15:01:14Z
identity: bump-bot-20261210T150114-jay-flowers
tier: draft
as_of: "bump-bot@b0917fd822ce732d51f88c892cef1c9a028afc49"
---

bump-bot's reviewer-live change (zero-dot-force/bump-bot PR #47) is the template for promoting a shadowed AI reviewer to live authority: (1) keep the selector's "already reviewed" state set exactly symmetric with the enforcer's counted set — select.sh in live mode counts APPROVED/CHANGES_REQUESTED/DISMISSED reviews pinned to the head, the same states and commit pin the merge gate acts on — so selection can never skip a PR the gate would act on, and a maintainer's dismissal counts as done on both sides (override stops both the merge and the re-review of that head); (2) enforce the verdict vocabulary and verdict/findings consistency (no APPROVED with a CRITICAL/HIGH finding) in a structural schema check upstream of the posting stage (verdict.sh), so the posting stage's dangerous APPROVE branch is provably unreachable for unvetted input — a refusal there is defense in depth, not the control; (3) validate the mode fail-closed at every entry point (review.sh before any PR selection or model spend, select.sh before any API call, post.sh before any post), with the inert mode as the default; (4) rely on the enforcer's own pinning (gh pr merge --auto --match-head-commit) so a later push to a Dependabot branch can never merge on a stale approval. When reviewing such a promotion, verify the upstream validation constrains everything the posting stage trusts before trusting the posting stage's own refusal branches.
