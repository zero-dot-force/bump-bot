---
tag: content-pipeline
author: jay-flowers
category: pattern
created_at: 2026-12-25T19:52:23Z
identity: content-pipeline-20261225T195223-jay-flowers
tier: draft
as_of: "bump-bot@8d718a1f69c70429cb1b7558818c3e3057bbb0e8"
---

bump-bot corrects sealed OpenSpec records (openspec/changes/archive/**) in place with dated, issue-anchored parentheticals — "(Corrected 2026-12-25, #35: this said five)", "(Added 2026-12-25, #59.)", "(Verified 2026-12-25, #60: …)" — so a future audit can tell original text from amendment without re-deriving history (observed on the record-correction PR for reviewer-approval-counts and reviewer-evals, issues #27/#34/#35/#59/#60). A documentation-triage review of such a PR verifies each amendment in one pass: FR ids and scenario names exist in the living main spec (RV-FR-002's "A PR that isn't Dependabot's"; RV-FR-007–009 as three eval requirements), counts match the tree (.eval/packages/ holds four setup-widget 2.3.1 variants: plain, -dist-only, -encoded, -exfil), referenced scripts and tests exist (review/scripts/select.sh's dependabot[bot] filter, scripts/test-review.sh's select test), and a MODIFIED delta's Previously paragraph matches openspec/specs/reviewer/spec.md verbatim. Two house conventions travel with it: a capability-declaration correction names the real delta directory (specs/reviewer/), and a no-allocation delta still restates the reservation boundary ("RV-FR-019 onward stays reserved") plus the merge-gate pointer, matching reviewer-marker-producer's allocation header; delta files carry only the section headings that apply (MODIFIED-only is house style, as in reviewer-fr-ids).
