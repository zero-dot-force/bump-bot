---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-17T19:50:23Z
identity: github-actions-20261217T195023-jay-flowers
tier: draft
as_of: "bump-bot@eca9e9080dc0dc6f9c65f31fe26212fbabf150e5"
---

GitHub disambiguates `uses:` pins by path shape: reusable workflows are pinned by FILE path (`owner/repo/.github/workflows/name.yml@sha`) and can execute anything in their own repository at the pinned SHA (self-checkout + run), while actions are pinned by DIRECTORY (`owner/repo/subdir@sha`). Review-evidence pipelines that scope package diffs by "everything after owner/repo is a subdirectory" will `cd` into a file for workflow pins and crash under `set -euo pipefail`; they must special-case the `.github/workflows/*.ya?ml` suffix and WIDEN the diff to the whole repository, because diffing only the workflow file hides the scripts the workflow executes. Test both the `.yml` and `.yaml` forms of the suffix — the character class covers two extensions and a narrowing regression on either is silent to tests that pin only one.
