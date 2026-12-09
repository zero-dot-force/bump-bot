---
tag: eval-infrastructure
author: jay-flowers
category: pattern
created_at: 2026-12-09T19:58:04Z
identity: eval-infrastructure-20261209T195804-jay-flowers
tier: draft
as_of: "bump-bot@a73c7e6b8dc6123b9dc5def4b76212eb70820596"
---

In eval harnesses whose purpose is to pin the runtime under test, single-source the pinned identity constants — model id, cache location, driver cache-path scheme — in the pins file that every consumer already sources. bump-bot's .eval keeps EVAL_MODEL and EVAL_CACHE defaults plus the eval-infra-$SHA driver-path scheme duplicated in run.sh, prepare-eval-env.sh, and eval.yml's cache step; run.sh passes its copy via --model while prepare-eval-env.sh bakes the other copy into the eval opencode config, so a one-sided edit silently changes what the evals measure with no test failing. The pins lib (already sourced by all consumers) is the natural home; its own header says changing a pin is a reviewed change.
