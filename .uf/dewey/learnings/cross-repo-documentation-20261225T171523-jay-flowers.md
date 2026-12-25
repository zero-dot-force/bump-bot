---
tag: cross-repo-documentation
author: jay-flowers
category: gotcha
created_at: 2026-12-25T17:15:23Z
identity: cross-repo-documentation-20261225T171523-jay-flowers
tier: draft
as_of: "bump-bot@51ce1787adad428c8e8d0082d5753d3248077931"
---

In bump-bot's first post-merge backfill of the reviewer-live three-place website-tracker shape (reviewer-evidence-blockers PR #223, closing #160/#162), all three added places compressed the merge event and the gap-tracking issues into one parenthetical: "after this change merged (#160)" (Impact bullet and Docs task 3.1) and "after #157 merged (#160, #162)" (alignment entry). GitHub idiom reads "merged (#N)" as "merged as PR #N" or "merged, closing #N", but #160/#162 are bump-bot issues that flag the gap and were closed by the backfill PR itself; the merge PR is #157. The house style keeps the two apart — PRs are named inline ("PR #149 added two reviewer behaviors", evidence-blockers proposal:5) and parenthetical bare numbers are issues, and reviewer-live's precedent Impact bullet (proposal:31) carries a clause, not a bare number, inside its parentheses. Rule for future post-merge backfills: name the merge PR inline wherever the merge is referenced, and attach issue references to the gap they track, so each of the three artifacts decodes without cross-checking the others. Related first: the retroactive alignment label "PASS, late" stretches the house "PASS" (which until this entry always meant pre-merge compliance, reviewer-live:84; the exempt case uses plain prose with no PASS label, eval-key-helper-sync:88-93) to a remediated MUST violation; an unambiguous alternative is "Violated at merge; remediated <date> (unbound-force/website#<tracker>)".
