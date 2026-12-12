---
tag: error-handling
author: jay-flowers
category: gotcha
created_at: 2026-12-12T19:14:42Z
identity: error-handling-20261212T191442-jay-flowers
tier: draft
as_of: "bump-bot@b41b77ec17aa05c5784213a360af9331fa8ded11"
---

When a fail-closed rule fires on two distinct causes, the test task must name both fixtures, not one per rule. A read-back verification that mandates the same outcome — turn auto-merge off and fail the run — for an enabler mismatch and for an unreadable PR exercises two different code paths, and only the unreadable case exercises the containment action beyond erroring: the blind `gh pr merge --disable-auto` against a PR whose state could not be verified. A fixture list that names the mismatch and the merged-before-read-back cases but omits the unreadable case leaves the natural implementation — a failed read erroring the script before any disable — free to fail the run visibly while silently skipping the turn-off, leaving an armed PR outside the breaker's reach. Rule: enumerate a fail-closed requirement's failure CAUSES in the test task and give each its own fixture, because identical mandated outcomes hide unequal side effects. Observed: bump-bot PR #66 round 6, MG-FR-002's "no answer" clause vs task 2.4.
