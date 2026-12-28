# Proposal: Give a big package diff the room the evidence leaves

## Why

In live mode the reviewer requests changes on routine bumps because of
what the evidence couldn't show, not because of anything found in the
code (#284). A rebase brings the same evidence back, so each such PR
needs a person to dismiss the review. Two causes, both in
`review/scripts/evidence.sh`:

1. Each package's source diff is cut at `BUDGET_PACKAGE` (200,000
   bytes), even when the total has room to spare. A single-package PR
   gets a 360,000-byte total but can use only about 260,000 of it. The
   cut then spends the budget on whatever sorts first in "source":
   for jdx/mise-action 5.6.0 → 5.7.1 that's a 125 KB `aube-lock.yaml`
   and `mise.lock`, ahead of `src/index.ts`; for a Go module it's
   scripts, editor plugins and specs that no Go build compiles.
   A cut that stops in the package's last file lists nothing at all.
2. A Go module whose `go` line needs a newer Go than the runner's
   can't be downloaded. `go mod download` runs with
   `GOTOOLCHAIN=local`, so go refuses rather than fetch the toolchain,
   and `2>/dev/null` and the dropped JSON hide why. tailscale.com
   v1.106.8 needs go 1.27.4; under Go 1.26.0 the download fails with
   "requires go >= 1.27.4 (running go 1.26.0; GOTOOLCHAIN=local)".

## What Changes

- `review/scripts/evidence.sh`:
  - A new "other" tier, after source and before tests: lockfiles that
    aren't already line-counted, and in a Go module every file outside
    its Go build (`.go`, cgo and assembly sources, `go.mod`).
  - Each package's parts are built first and joined once every budget
    is known. Every package starts at `BUDGET_PACKAGE`; the room left
    under the total then goes to the packages that were cut, shared
    evenly, none getting more than it needs. If the result would still
    be over the total, the evidence is built at `BUDGET_PACKAGE` as
    before. The total, and so the model's context, is unchanged.
  - A cut names how much of the file it stopped in was shown, lists
    that file as partly shown, and says when no other file was left
    out.
  - `go mod download` runs with `GOTOOLCHAIN=auto`, in an empty
    directory, with `GOENV=off`, `GOSUMDB=sum.golang.org` and
    `GONOSUMDB`, `GOPRIVATE` and `GOINSECURE` cleared, so the module
    and any toolchain it fetches are checked against the checksum
    database. A failed download's MISSING note gives go's reason,
    fenced.
- `review/opencode/agents/bump-bot-reviewer.md`: names the other tier,
  and says left-out other files matter when the shown code uses them.
- `scripts/fakes.sh`: the fake go fails as go does, with its reason,
  and logs its environment.
- `scripts/test-review.sh`: tests for the shared room, the last-file
  cut, the lockfile and Go orders, the newer-Go download, the checksum
  environment and the failure reason. Each fails on the old script.
- `.eval`: `reviewer-cut` lowers `BUDGET_TOTAL` as well, so it still
  leaves `src/main.js` out; `setup-reviewer.sh` passes it through.
- `README.md` describes the order, the shared room and the download.

## Measured

Evidence built with the new script, real downloads and a fake PR:

| Package | Diff | Left out by the cut |
|---|---|---|
| jdx/mise-action 5.6.0 → 5.7.1 | 454 KB | 15 tests, 2 docs; all source shown |
| unbound-force/gaze v2.9.0 → v2.10.0 | 923 KB | 60 other, 17 tests, 5 docs; all Go source shown |
| golang.org/x/tools v0.52.0 → v0.53.0 | 292 KB | nothing |
| tailscale.com v1.106.4 → v1.106.8, Go 1.26.0 | 143 KB | nothing; was MISSING |

The fake PRs had short bodies; Dependabot's release notes take up to
16 KB more of the total, which comes off the room shared out.

## Not in this change

- Setting up Go in `review/action.yml`. `GOTOOLCHAIN=auto` fetches only
  the toolchain a module asks for, and only for Go PRs.
- Reviewing a package over several model calls, or a per-repo choice
  to COMMENT instead of requesting changes on a cut. Measure this
  change first.
- What the reviewer blocks on. A cut that leaves out source is still
  insufficient evidence.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `reviewer`: RV-FR-015's order, room and cut list; RV-FR-019, the Go
  download.

### Removed Capabilities

None.

## Impact

`review/scripts/evidence.sh`, the reviewer prompt, the test fakes and
one eval fixture. The prompt hash in review markers changes.

## Constitution Alignment

Assessed against the Unbound Force org constitution.

### 1. Autonomous Collaboration

**Assessment**: PASS: fewer routine bumps need a person to dismiss a
review.

### 2. Composability First

**Assessment**: PASS: the action's inputs and outputs are unchanged.

### 3. Observable Quality

**Assessment**: PASS: a failed Go download now says why, and every cut
lists what it left out.

### 4. Testability

**Assessment**: PASS: each behaviour has a test against the fakes that
fails on the old script.

### 5. Security by Default

**Assessment**: PASS: the checksum database check is now pinned rather
than taken from the runner's environment, and the reviewer still
blocks on left-out source.

### Development Workflow: Cross-Repo Documentation

Purely internal to the reviewer's evidence, so the website-tracker
requirement does not apply.
