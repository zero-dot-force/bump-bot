---
tag: content-pipeline
author: jay-flowers
category: pattern
created_at: 2026-12-24T17:50:38Z
identity: content-pipeline-20261224T175038-jay-flowers
tier: draft
as_of: "bump-bot@b92c984351e02a0588c27c7633be01738fd8870f"
---

When reviewing a bump-bot archive PR that moves openspec/changes/<name>/ to openspec/changes/archive/<date>-<name>/ at 100% similarity, the working tree sits at the PR base, so the head's archive paths do not exist locally — read the sealed records at their pre-rename openspec/changes/<name>/ paths, which carry the exact content being archived. Audit what the seal freezes: the proposal's Constitution Alignment section must state the Development Workflow Cross-Repo Documentation position (a website tracker owed, or the explicit CI-only exemption), and the delta's MODIFIED requirement text must match the PR's living-spec diff verbatim, while the delta's "Previously:" paragraph stays out of the living spec. Also confirm the broadened requirement describes behavior already on base (read the implementation file), so the living spec does not document an aspiration. Confirmed on PR #212 (eval-key-helper-probe): the exemption entry is stated, the sync is verbatim, and the probe exists in the merged helper.
