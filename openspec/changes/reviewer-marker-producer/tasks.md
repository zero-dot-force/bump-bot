# Tasks: Name each verdict's producer in the review's marker

## 1. Reviewer

- [x] 1.1 `review/scripts/verdict.sh`: write `$WORK/producer`, with
  `prompt=none` for a refusal, otherwise the prompt hash and any model
  (#14).
- [x] 1.2 `review/scripts/post.sh`: put the producer in the marker.

## 2. Tests

- [x] 2.1 `scripts/test-review.sh`: the producer for a model run with
  and without `MODEL`, for a refusal, and in the posted marker; each
  fails with its fix undone.
