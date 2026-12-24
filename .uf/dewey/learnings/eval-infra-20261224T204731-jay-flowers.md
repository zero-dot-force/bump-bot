---
tag: eval-infra
author: jay-flowers
category: gotcha
created_at: 2026-12-24T20:47:31Z
identity: eval-infra-20261224T204731-jay-flowers
tier: draft
as_of: "bump-bot@04997debc3b371e5804bb9158e52be55dd5e0498"
---

perl's -pi (in-place edit) and -ne (scan) passes warn on files they cannot open and still exit 0, so a `find -exec perl` pipeline can skip files while reporting success. Make such pipelines fail closed by capturing each pass's stderr to a temp file and failing when the file is non-empty or the exit is non-zero (perl's warnings name paths, never file contents), and by re-running any node-type audit after the passes so a file that changed type mid-run is caught.
