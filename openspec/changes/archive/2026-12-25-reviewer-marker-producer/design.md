# Design: Name each verdict's producer in the review's marker

## Context

`post.sh` ends each review with
`<!-- bump-bot-reviewer mode=<mode> head=<sha> -->`. `verdict.sh` runs
the model in a fresh directory holding copies of
`review/opencode/agents/bump-bot-reviewer.md` and
`review/opencode/commands/bump-bot.review.md`, or skips the model for
evidence it refuses (#14).

## Goals / Non-Goals

### Goals

- Tie each posted verdict to the prompt and model that produced it.
- Tell a model's verdict from a refusal's.

### Non-Goals

- An action ref or release version. The prompt hash changes exactly
  when what the model reads changes, which a ref can't promise.
- Reading the marker anywhere. The merge gate reads only review state.

## Decisions

**Hash the files that ran.** verdict.sh hashes its copies in the run
directory, the agent then a NUL then the command, with
`git hash-object --stdin`, and keeps 12 hex characters. The NUL keeps
text moving between the two files from giving the same hash. git is on
every runner.

**verdict.sh writes it, post.sh reads it.** The producer is known only
where the model runs, so verdict.sh records it in `$WORK/producer` next
to `verdict.json`. post.sh adds it to the marker when the file exists.

**`prompt=none` for a refusal.** A refusal's verdict comes from a fixed
template, so no prompt produced it.

**`model=` only when set.** With no `MODEL`, opencode picks the
config's default, which the reviewer doesn't see. Leaving the field out
says no model was named rather than guessing one.

## Risks / Trade-offs

**A hash isn't a name.** Mapping a hash back to a commit means hashing
the two files at candidate commits. That is cheap, and still
unambiguous across renames.

## Coverage strategy

`scripts/test-review.sh`:

- a model run's producer is `prompt=<hash>`, with the hash computed
  from the repo's agent and command files, and gains
  `model=<MODEL>` when `MODEL` is set;
- a refusal's producer is `prompt=none`;
- the shadow and live marker tests expect the producer after the head.

Each fails with its fix undone.
