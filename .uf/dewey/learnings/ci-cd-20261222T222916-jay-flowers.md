---
tag: ci-cd
author: jay-flowers
category: pattern
created_at: 2026-12-22T22:29:16Z
identity: ci-cd-20261222T222916-jay-flowers
tier: draft
as_of: "bump-bot@2555e51fee25a70a591361d9f1f674c681116b1c"
---

GitHub Actions' ::add-mask:: masks only the live job log; artifacts uploaded with actions/upload-artifact bypass masking entirely, so a secret printed into a tee'd run.log persists for the artifact's retention window. The structural fix pattern: a dedicated scrub step that rewrites the secret out of the artifact directory before upload, runs under if: always() so it fires however the job ended, re-derives and re-masks the key itself rather than depending on an earlier step's success, and gates the upload on steps.<scrub>.outcome == 'success' so a failed or skipped scrub uploads nothing (fail-closed).
