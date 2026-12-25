---
tag: review-markup
author: jay-flowers
category: pattern
created_at: 2026-12-25T18:00:32Z
identity: review-markup-20261225T180032-jay-flowers
tier: draft
as_of: "bump-bot@8d15c4a693934000eff074d3004651266bc5b1a8"
---

When a template interpolates a field whose safety rests on validation performed in another script, state that cross-file dependency where the field enters the markup, next to the per-field escaping rationale — not only in the change's spec artifacts. bump-bot's post.sh renders $WORK/producer raw into the review's HTML-comment marker (PR #229); it cannot close the comment only because verdict.sh restricts MODEL to [A-Za-z0-9._/:-] and the prompt field is 12 hex characters. post.sh's own safety comment documents an escaping story for every model-text field in that shared marker line, yet omits the producer's, so a reader of the template alone cannot verify the marker's integrity. Schema-constrained fields need no escaping (the review-markup pattern), but the constraint itself must travel with the interpolation site or the next field added inherits an unverifiable trust chain.
