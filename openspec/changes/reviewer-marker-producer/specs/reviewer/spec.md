# Reviewer Capability Delta — reviewer-marker-producer

Requirement numbering: this change allocates RV-FR-018 for the
`reviewer` capability. RV-FR-019 onward is reserved for later reviewer
changes. The `merge-gate` capability's requirements live in
`openspec/specs/merge-gate/` (MG-FR-NNN).

## ADDED Requirements

### Requirement: The review's marker names its producer

RV-FR-018. In either mode, the review's marker MUST name what produced
the verdict, after the mode and head: `prompt=` with a hash of the
agent and command the model ran, or `prompt=none` when the reviewer
refused the evidence without asking a model, and `model=` with the
model when one was set. Its fields MUST NOT be able to close the marker.

#### Scenario: A verdict from the model
- **GIVEN** a reviewer run with a model set
- **WHEN** its verdict is posted
- **THEN** the marker names the hash of the agent and command that
  ran, and the model

#### Scenario: A refusal
- **GIVEN** evidence the reviewer refuses without asking a model
- **WHEN** its verdict is posted
- **THEN** the marker says `prompt=none`

#### Scenario: A prompt change
- **GIVEN** two runs whose agent or command files differ
- **WHEN** their verdicts are posted
- **THEN** their markers name different prompt hashes
