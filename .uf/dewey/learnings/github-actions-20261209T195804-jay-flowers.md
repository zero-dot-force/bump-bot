---
tag: github-actions
author: jay-flowers
category: gotcha
created_at: 2026-12-09T19:58:04Z
identity: github-actions-20261209T195804-jay-flowers
tier: draft
as_of: "bump-bot@a73c7e6b8dc6123b9dc5def4b76212eb70820596"
---

GitHub Actions ::add-mask:: redacts values from the *step log stream* only. Bytes written to a file and uploaded via actions/upload-artifact are not masked — masking is log post-processing, not content redaction. So `cmd 2>&1 | tee out.log` feeding an artifact bypasses masking entirely for whatever the command printed, including secrets third-party tools may emit (HTTP headers, crash-dumped environments). When a workflow holds a provider key and captures full output into a retained artifact, scrub the key from the captured file before upload or verify every component in the capture path never prints it. Observed in bump-bot's eval.yml (safe in first-party code, but the structural gap is real).
