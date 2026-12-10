---
tag: cross-repo-documentation
author: jay-flowers
category: pattern
created_at: 2026-12-10T19:56:24Z
identity: cross-repo-documentation-20261210T195624-jay-flowers
tier: draft
as_of: "bump-bot@7b710480"
---

The complete fix for a missing per-change unbound-force/website tracker in a bump-bot OpenSpec change is the reviewer-live three-place pattern: three cross-citing references to one fresh tracker, so coverage is verifiable from any single artifact. (1) proposal.md's Impact section gains an entry naming unbound-force/website as the documentation holder for the change's own scope. (2) The proposal's Constitution Alignment section gains an explicit "Development Workflow: Cross-Repo Documentation — PASS" entry that names the tracker issue and states which prior trackers it extends and why their scope does not cover this change (reviewer-live's exemplar: "unbound-force/website#589 is that issue; it extends #516, whose scope stops at shadow mode"). (3) tasks.md's Docs phase gains the task that opens the tracker before the implementing PR merges, titled per the house convention "docs: <tool> <feature> — <details> (<change-id>)" so the binding is checkable from the title alone. Detection-side learnings already exist (constitution-compliance-20261210T152112, cross-repo-documentation-20261210T194730, cross-repo-documentation-20261210T194735); this records the fix shape that closes the gap in one pass instead of artifact-by-artifact.
