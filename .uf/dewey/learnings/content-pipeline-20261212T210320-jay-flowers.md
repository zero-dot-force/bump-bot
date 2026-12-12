---
tag: content-pipeline
author: jay-flowers
category: pattern
created_at: 2026-12-12T21:03:20Z
identity: content-pipeline-20261212T210320-jay-flowers
tier: draft
as_of: "bump-bot@c28fcf10cbc91f0196a485085e034577c6c6e6bf"
---

A Curator's satisfied-state verification recipe for a docs-tracked multi-PR OpenSpec change, observed passing on bump-bot gate-app-token round 7 (PR zero-dot-force/bump-bot#116, head cd176d51, 2026-12-12): three checks, three different reads. (1) Holder existence and scope: `gh issue list --repo unbound-force/website --search <change-id> --state open` must show the per-change docs/blog/tutorial holders open and titled for this change-id (here #660 docs, #661 blog, #662 tutorial). (2) The docs task's "link the implementing PRs from the tracker before they merge" clause: only `gh issue view <tracker> --comments` reveals the links — the list view does not. website#660's task-3.2 status comment listed every implementing PR with its state (#66, #67, #115, unbound-force/dependency-ops#6 merged; #116 open), so the clause round 6 had violated ("#66 and #67 merged before this comment linked them. The change asks for that link before merge, and it came late.") was satisfied in round 7 by linking #116 while still open. (3) Routing: the docs-pass task's rewritten text carries parenthetical citations of the routed issue numbers (task 3.1 gained "(#92, #99)" and "(#97)"), making routing checks mechanical across re-review rounds. The same tracker comment's "What to document" digest lets website work proceed in parallel with the change's remaining tail (4.3/4.4), and task 3.2 correctly stays unchecked until the change archives — "keep current" is an ongoing obligation, not a one-time file.
