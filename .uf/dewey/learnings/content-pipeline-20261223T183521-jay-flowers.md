---
tag: content-pipeline
author: jay-flowers
category: gotcha
created_at: 2026-12-23T18:35:21Z
identity: content-pipeline-20261223T183521-jay-flowers
tier: draft
as_of: "bump-bot@5eadc2da2cbcd69358cc84aafae3ac63937b1d4b"
---

Eighth recurrence of the missing per-change Constitution Alignment section in bump-bot, and the first in the mirror-sync lineage. eval-key-helper-sync (PR #196), the deferred-fix carrier for mirror defects #43/#44, faithfully carries both filed fixes — the command -v bun/jq preflight and the repo-qualified canonical-copy citation — yet its proposal ends at ## Impact with no ## Constitution Alignment section, dropping what both same-lineage predecessors carried (eval-jsonc-key proposal.md:76-114, eval-scrub-key proposal.md:77-115) and what the repo's proposal template mandates (openspec/schemas/unbound-force/templates/proposal.md:28). The mirror-sync carrier check (verify the re-sync carries the filed items' fixes instead of reviewing it as a fresh change) is content-only by design and passes here; it cannot catch a dropped record section, because sync changes get authored as minimal deltas around the filed defects rather than from the template. Curator reviews of a re-sync PR must run both checks — the fix-carrier verification and the section-set diff against the immediately preceding same-capability change (the seventh-recurrence detection upgrade from reviewer-evidence-order, PR #164) — a carrier that passes the first can fail the second. Fix shape for CI-only carriers: restore the section and record the Cross-Repo Documentation assessment in it — the internal-only exemption, matching eval-jsonc-key and eval-scrub-key, which opened no website tracker because the eval harness is report-only CI; a website tracker is required only when the Modified capability changes adopter-visible behavior, as reviewer-evidence-order's fix created one.
