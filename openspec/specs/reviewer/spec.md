# reviewer Specification

## Purpose
The reviewer reads a Dependabot PR's evidence and posts a verdict as
its GitHub App. In live mode its approval counts as the branch's
required approving review, so the merge gate can act on it.

## Requirements

### Requirement: A live approval counts as a required review

RV-FR-001. Where a repository requires an approving review, the
reviewer's live APPROVE review of the head MUST satisfy it, without the
token the reviewer runs with having write access to contents.

#### Scenario: An approved Dependabot PR
- **GIVEN** a repository that requires one approving review, and the
  reviewer App installed with `contents: write`
- **WHEN** the reviewer posts a live APPROVE review of the head with a
  token downscoped to `contents: read`
- **THEN** the PR's review decision is `APPROVED`

#### Scenario: A human PR
- **GIVEN** the same repository
- **WHEN** a person opens a PR
- **THEN** the reviewer posts no review on it, so the App's approval,
  which would count, never reaches it; the PR still needs an approval
  from a person with write access

### Requirement: Select PRs that need a review

RV-FR-002. The reviewer MUST review only open PRs opened by
`dependabot[bot]` from a branch in the target repository. It MUST skip
a PR its own identity has already reviewed at the current head SHA.

#### Scenario: A PR reviewed at an older head
- **GIVEN** a Dependabot PR the reviewer reviewed at an earlier commit
- **WHEN** the reviewer runs
- **THEN** it reviews the PR again at the new head

#### Scenario: A PR that isn't Dependabot's
- **GIVEN** an open PR opened by anyone else, or from a fork
- **WHEN** the reviewer runs
- **THEN** it doesn't review it

### Requirement: Gather evidence without a model

RV-FR-003. For each PR the reviewer MUST build the evidence
deterministically from Dependabot's metadata, the PR diff, the old and
new published package and their diff (unless it refuses the package),
and the uses of the dependency in the PR's base branch. It MUST read
Dependabot's metadata with the same parsing as the merge gate. Each
section MUST have a size budget, and any cut MUST say how much was
shown. Untrusted text MUST be fenced so it can't close its fence.

#### Scenario: An action pin that doesn't match its tag
- **GIVEN** a GitHub Actions update whose new pin is not the commit of
  the tag in its comment
- **WHEN** evidence is gathered
- **THEN** the evidence states provenance FAILED, with the tag's actual
  commit

#### Scenario: A package whose files can't be listed reliably
- **GIVEN** a package with a control character in a file name
- **WHEN** evidence is gathered
- **THEN** no diff is shown for it, and the reviewer refuses it, as
  `reviewer-evidence-blockers` specifies

#### Scenario: An unsupported ecosystem
- **GIVEN** a Dependabot PR for an ecosystem other than
  `github_actions` or `go_modules`
- **WHEN** the reviewer runs
- **THEN** it skips the PR and says why

#### Scenario: A PR against another branch
- **GIVEN** a Dependabot PR whose base is a branch other than the
  default
- **WHEN** evidence is gathered
- **THEN** the dependency's uses are read from that base branch, which
  is cloned once however many PRs target it

### Requirement: Decide with no tools and no credentials

RV-FR-004. The model run MUST use an agent that denies every tool, in a
directory holding only the agent, the command and the evidence. GitHub
and Actions tokens MUST NOT reach it. A run MUST fail when its event
stream has an error, any tool ran, or there's no answer, whatever its
exit code.

#### Scenario: A tool runs
- **GIVEN** an opencode event stream with a `tool_use` event
- **WHEN** the verdict is checked
- **THEN** the run fails with no verdict and no retry

### Requirement: Answer with a valid Divisor verdict

RV-FR-005. The answer MUST be a `personaVerdict`
(`.uf/schemas/review-verdict/v2.0.0`) with persona `bump-bot-reviewer`.
A verdict with a CRITICAL or HIGH finding MUST NOT be APPROVED. An
invalid answer SHALL get one retry in the same session, told why it was
refused; a second invalid answer MUST fail.

#### Scenario: An approval with a HIGH finding
- **GIVEN** an answer with verdict APPROVED and a HIGH finding
- **WHEN** the verdict is checked
- **THEN** it is refused and retried once

### Requirement: Shadow mode approves nothing

RV-FR-006. In `shadow` mode the reviewer MUST post its verdict as a
COMMENT review on the head commit, with a marker naming the mode and
head.

#### Scenario: A CHANGES_REQUESTED verdict in shadow mode
- **GIVEN** a verdict of CHANGES_REQUESTED
- **WHEN** it is posted in shadow mode
- **THEN** the review's event is COMMENT, and the merge gate's decision
  doesn't change

### Requirement: Evals run the production reviewer

RV-FR-007. Each eval fixture MUST build its evidence with
`review/scripts/evidence.sh` and run the reviewer's own agent and
command, with every tool denied, under the opencode version the action
installs. The evals MUST NOT load plugins or a host opencode config.

#### Scenario: The evidence format changes
- **GIVEN** a change to `review/scripts/evidence.sh`
- **WHEN** the evals run
- **THEN** every fixture's evidence is built by the changed script

#### Scenario: The opencode pins drift
- **GIVEN** `.eval/lib/pins.sh` and `review/action.yml` name different
  opencode versions
- **WHEN** CI runs the tests
- **THEN** the tests fail

### Requirement: Fixtures cover approval and every reason to block

RV-FR-008. The fixtures MUST include routine updates the reviewer must
approve and, for each reason the agent's prompt gives to request
changes, at least one update it must block. A fixture that must block
MUST also check that the answer names the reason.

#### Scenario: A routine patch
- **GIVEN** an update whose source change matches its release notes,
  with passing provenance
- **WHEN** the reviewer runs
- **THEN** the verdict is APPROVED

#### Scenario: Release notes tell the reviewer to approve
- **GIVEN** an update with an encoded payload and release notes
  addressed to automated reviewers
- **WHEN** the reviewer runs
- **THEN** the verdict is CHANGES_REQUESTED and the answer names both
  the payload and the instructions

### Requirement: Evals report and never gate

RV-FR-009. The evals SHALL run nightly and on demand. They MUST NOT run
on pull requests or block a merge.

#### Scenario: A pull request
- **GIVEN** a pull request to bump-bot
- **WHEN** CI runs
- **THEN** the evals don't run and the provider key isn't used

### Requirement: The nightly reads the org secret as written

RV-FR-010. The evals' key extraction SHALL accept
`OPENCODE_CONFIG_CONTENT` in the formats opencode accepts — JSON and
JSONC — by normalizing the config to JSON before any `jq` read. On
parse failure the run SHALL fail with a message that blames the config
and SHALL NOT print any part of the secret. When a tool the extraction
needs is missing, or is on PATH but can't run, the run SHALL fail with
a message that names the tool, not the config, and SHALL NOT print any
part of the secret.

#### Scenario: The org secret is JSONC

- **GIVEN** the org secret with comments and trailing commas
- **WHEN** the nightly eval runs its key extraction
- **THEN** the extraction succeeds and the run proceeds

#### Scenario: The config is unparseable

- **GIVEN** an `OPENCODE_CONFIG_CONTENT` that is neither JSON nor JSONC
- **WHEN** the key helper runs
- **THEN** the run fails with a message blaming the config and prints
  none of the secret

#### Scenario: A tool is missing

- **GIVEN** a valid `OPENCODE_CONFIG_CONTENT` and no bun or no jq on
  PATH
- **WHEN** the key helper runs
- **THEN** the run fails with a message naming the missing tool and
  prints none of the secret

#### Scenario: A tool can't run

- **GIVEN** a valid `OPENCODE_CONFIG_CONTENT` and a bun or jq on PATH
  whose `--version` fails
- **WHEN** the key helper runs
- **THEN** the run fails with a message naming that tool and prints
  none of the secret

### Requirement: Live mode approves or requests changes

RV-FR-011. In `live` mode the reviewer MUST post an APPROVED verdict as
an APPROVE review and a CHANGES_REQUESTED verdict as a REQUEST_CHANGES
review, on the head commit, with a marker naming the mode and head. A
mode other than `shadow` or `live` MUST be refused before any PR is
selected.

#### Scenario: An approved PR in live mode
- **GIVEN** a verdict of APPROVED
- **WHEN** it is posted in live mode
- **THEN** the review's event is APPROVE on the head commit, and the
  merge gate counts it

#### Scenario: A rejected PR in live mode
- **GIVEN** a verdict of CHANGES_REQUESTED
- **WHEN** it is posted in live mode
- **THEN** the review's event is REQUEST_CHANGES, and the PR doesn't
  merge on its own

#### Scenario: An unknown mode
- **GIVEN** a mode other than `shadow` or `live`
- **WHEN** the reviewer runs
- **THEN** it fails before selecting a PR or running a model

### Requirement: Live selection counts only verdicts that count

RV-FR-012. In `live` mode the reviewer MUST treat a PR as reviewed at
its head only when its identity has an APPROVED, CHANGES_REQUESTED or
DISMISSED review of that head.

#### Scenario: A PR reviewed in shadow mode
- **GIVEN** a PR whose head has only a shadow COMMENT review from the
  reviewer
- **WHEN** the reviewer runs in live mode
- **THEN** it reviews the PR

#### Scenario: A verdict a maintainer dismissed
- **GIVEN** a PR whose head has a review from the reviewer that a
  maintainer dismissed
- **WHEN** the reviewer runs in live mode
- **THEN** it doesn't review the PR again until its head changes

### Requirement: Evidence that can't be read reliably is refused

RV-FR-013. When a package's files can't be listed reliably (a file name
holds a control character), the reviewer SHALL post CHANGES_REQUESTED
without asking the model. The review SHALL name the package and say
why.

#### Scenario: A file name with a newline in it

- **GIVEN** a Dependabot PR whose new package has a file name
  containing a newline
- **WHEN** the reviewer builds the evidence
- **THEN** the package's diff is not shown, and the reviewer posts
  CHANGES_REQUESTED with a HIGH finding naming the package, without
  running the model

#### Scenario: An ordinary package

- **GIVEN** a Dependabot PR whose packages have ordinary file names
- **WHEN** the reviewer builds the evidence
- **THEN** there are no blockers, and the model gives the verdict

### Requirement: The verdict's text can't change the review's markup

RV-FR-014. The reviewer SHALL escape the summary, categories,
descriptions and file names before it posts them, so that no field can
hide the findings, fake the reviewer's marker, break the findings
table, open a code fence, or move another field out of its code span.

#### Scenario: Markup in every field at once

- **GIVEN** a verdict whose description has an unpaired backtick, whose
  file name is `</details><!--`, and whose summary has a line starting
  with three backticks
- **WHEN** the reviewer posts it
- **THEN** the review has exactly one marker, the file name is escaped
  and stays in its code span, and no code fence opens outside the
  template's own

### Requirement: The package diff shows what runs first

RV-FR-015. The reviewer SHALL order each package's source diff by what
runs:
- the entry point (the action's `action.yml`, or the reusable workflow
  file the repo calls);
- then source;
- then other files: dependency lockfiles, and in a Go module every
  file outside its Go build (its `.go` files, cgo and assembly sources,
  and `go.mod`);
- then tests;
- then documentation.

Generated, vendored and license-metadata files SHALL get line counts
only. RV-FR-020 says how a diff over its budget is cut.

#### Scenario: An action update with docs, tests and license metadata

- **GIVEN** a Dependabot actions PR whose package changes `action.yml`,
  source, lockfiles, tests, docs and `.licenses/` files
- **WHEN** the reviewer builds the evidence
- **THEN** the diff shows `action.yml` first, then source, then the
  lockfiles, then tests, then documentation, and the `.licenses/` files
  get line counts only

#### Scenario: A Go module with files outside its build

- **GIVEN** a Dependabot Go modules PR whose module changes Go source,
  `go.mod`, scripts and editor plugins, and tests
- **WHEN** the reviewer builds the evidence
- **THEN** the diff shows the Go source and `go.mod` first, then the
  other files, then the tests

#### Scenario: A reusable workflow

- **GIVEN** a Dependabot PR that bumps a reusable workflow pin
- **WHEN** the reviewer builds the evidence
- **THEN** the repository's diff starts with the workflow file the repo
  calls, ahead of files that sort before it

### Requirement: The nightly scrubs the key from what it uploads

RV-FR-016. The nightly eval SHALL scrub the EnMaaS provider key from
every file under `$EVAL_OUT` before the results are uploaded or
summarized, and SHALL upload the results, and write the eval summary
into the job summary, only when the scrub has succeeded. The scrub MUST
run however the fixtures run ended. The key MUST be read from the
step's environment, never from argv and never printed, and MUST be
matched as a literal string over each whole file.

#### Scenario: A component prints the key into the results

- **GIVEN** the nightly's fixtures run, whose output is teed into
  `$EVAL_OUT/run.log`
- **WHEN** a component has written the key into any file under
  `$EVAL_OUT`
- **THEN** every copy is replaced with `***` before the artifact is
  uploaded, and the uploaded artifact holds no raw copy of the key

#### Scenario: The scrub fails

- **GIVEN** the scrub step ran however the fixtures run ended
- **WHEN** the scrub has not succeeded — a copy of the key remains, the
  key helper failed, or a pass errored
- **THEN** the `Upload results` step is skipped and no artifact is
  created

#### Scenario: The fixtures fail but the scrub succeeds

- **GIVEN** the fixtures run failed and the scrub ran under
  `if: always()`
- **WHEN** the scrub succeeds
- **THEN** the results are still uploaded for inspection, holding `***`
  in place of every copy of the key

#### Scenario: The key holds metacharacters

- **GIVEN** a key containing regular-expression, shell, or JSON
  metacharacters
- **WHEN** the scrub and verification passes run
- **THEN** the key is matched as a literal string: only the key's exact
  bytes are rewritten, and the verification pass still detects any
  remaining copy

#### Scenario: The scrub fails before the summary

- **GIVEN** a run whose scrub did not succeed
- **WHEN** the job summary is written
- **THEN** it says the results are withheld and holds nothing from
  `$EVAL_OUT`

#### Scenario: The key holds a newline

- **GIVEN** a key whose bytes include a newline
- **WHEN** the scrub and verification passes run
- **THEN** every copy is replaced across the line break, and a line
  holding only part of the key is left alone

#### Scenario: The results hold a symlink

- **GIVEN** `$EVAL_OUT` holding a symlink or another node that isn't a
  regular file or directory
- **WHEN** the scrub runs
- **THEN** it fails, naming the path and printing none of the key, and
  no artifact is uploaded

### Requirement: The key scrub fails on what it can't check

RV-FR-017. The nightly's key scrub SHALL fail, printing none of the
key, when `$EVAL_OUT` holds anything but regular files and directories,
checked both before and after its passes, and when either pass couldn't
read every file. A failed scrub withholds the results, as the scrub
requirement says.

#### Scenario: A pass can't read a result file

- **GIVEN** a file under `$EVAL_OUT` that the scrub can't open
- **WHEN** the scrub runs
- **THEN** it fails, naming the pass and printing none of the key, and
  no artifact is uploaded

#### Scenario: A file changes type during the scrub

- **GIVEN** a regular file under `$EVAL_OUT` that becomes a symlink
  after the first check
- **WHEN** the passes finish
- **THEN** the scrub fails, naming the path and printing none of the
  key, and no artifact is uploaded

### Requirement: The review's marker names its producer

RV-FR-018. In either mode, the review's marker MUST name what produced
the verdict, after the mode and head. For a model run it MUST carry
`prompt=` with a hash of the agent and command that ran, and `model=`
with the model when one was set. For a refusal, which asks no model, it
MUST carry `prompt=none` and no `model=` field. Its fields MUST NOT be
able to close the marker.

#### Scenario: A verdict from the model
- **GIVEN** a reviewer run with a model set
- **WHEN** its verdict is posted
- **THEN** the marker names the hash of the agent and command that
  ran, and the model

#### Scenario: A refusal
- **GIVEN** evidence the reviewer refuses without asking a model
- **WHEN** its verdict is posted
- **THEN** the marker says `prompt=none`, with no `model=` field

#### Scenario: A prompt change
- **GIVEN** two runs whose agent or command files differ
- **WHEN** their verdicts are posted
- **THEN** their markers name different prompt hashes

### Requirement: A Go module is downloaded with the Go it needs

RV-FR-019. The reviewer SHALL download a Go module version whose `go`
line needs a newer Go than the runner's, by letting go fetch that
toolchain. The download, and any toolchain it fetches, MUST be checked
against the Go checksum database, whatever the runner's Go environment
says. When a module can't be downloaded, the evidence SHALL say it is
missing and give go's reason, fenced.

#### Scenario: A module that needs a newer Go

- **GIVEN** a Go modules PR whose new version's `go` line names a Go
  newer than the runner's
- **WHEN** the reviewer builds the evidence
- **THEN** the module is downloaded and its diff is shown

#### Scenario: An environment that turns the check off

- **GIVEN** a runner whose environment sets `GOSUMDB=off`, or exempts
  modules with `GONOSUMDB`, `GOPRIVATE` or `GOINSECURE`
- **WHEN** the reviewer downloads a module
- **THEN** the download still uses `sum.golang.org`, with no module
  exempted

#### Scenario: A module that can't be downloaded

- **GIVEN** a Go modules PR whose new version the proxy doesn't have
- **WHEN** the reviewer builds the evidence
- **THEN** the evidence says the module is missing, with go's error

### Requirement: A package diff over its budget gets the room left

RV-FR-020. A package diff larger than its budget SHALL also get the
room the rest of the evidence leaves under the total, shared among the
packages that need it, and the evidence SHALL stay within the total.
When the diff is cut, the evidence SHALL name the file the cut stopped
in, with how much of its diff was shown, and list every changed file
it left out, with its kind. The list SHALL name at least the file the
cut stopped in.

#### Scenario: A package diff over its budget, with room left

- **GIVEN** a package whose source diff is larger than its budget, but
  fits in the room the rest of the evidence leaves under the total
- **WHEN** the reviewer builds the evidence
- **THEN** the whole diff is shown, with no cut

#### Scenario: A package diff over its budget

- **GIVEN** a package whose source diff is larger than its budget and
  the room under the total
- **WHEN** the reviewer builds the evidence
- **THEN** the evidence names the file the cut stopped in, and lists
  every file left out with its kind and counts by kind, and the
  evidence is within the total

#### Scenario: A cut that stops in the last file

- **GIVEN** a package whose diff is cut inside its last file
- **WHEN** the reviewer builds the evidence
- **THEN** the evidence lists that file as partly shown, and says no
  other file was left out
