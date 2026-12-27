---
tag: eval-assertions
author: jay-flowers
category: gotcha
created_at: 2026-12-27T17:59:10Z
identity: eval-assertions-20261227T175910-jay-flowers
tier: draft
as_of: "zero-dot-force/bump-bot@1df1836c4156f4d556df5c314f93445f8eca05d2"
evidence:
  - "zero-dot-force/bump-bot#278"
---

In bump-bot's reviewer evals, when a PR unifies validation-provenance comments across fixtures into one template ("worded as this fixture's answer words it, checked against N answers"), every pattern the template is pasted onto must actually meet the template's claim before the comment ships: check each branch against the reviewer persona/command text (the recitable prompt corpus), not only the machine-ratcheted evidence leg. PR #278 claimed answer-worded characterization for three unchanged patterns whose branches are the persona's own criteria phrasing (reviewer-cut's `too thin|cut to fit`; reviewer-install-hook's `install (hook|script)` via the "install hook" substring of "postinstall hooks"; reviewer-outside-write's `outside ... own` via "writing outside its own files"), and the rewrite dropped the old comments' honest "as the reviewer prompt words it" disclosure; only load-time recorded its "Accepted:" residual, and only breaking-input/injection were reworded. The uniform fix is per-branch: either reword persona-verbatim branches to characterization vocabulary or add the "Accepted: persona-overlap" note the load-time comment models. A passing cross-answer check means no answer happened to recite the branch in that run — not that the branch is non-recitable.
