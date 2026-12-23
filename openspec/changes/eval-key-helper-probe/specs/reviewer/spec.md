# Reviewer Capability Delta — eval-key-helper-probe

## MODIFIED Requirements

### Requirement: The nightly reads the org secret as written

The evals' key extraction SHALL accept `OPENCODE_CONFIG_CONTENT` in the
formats opencode accepts — JSON and JSONC — by normalizing the config to
JSON before any `jq` read. On parse failure the run SHALL fail with a
message that blames the config and SHALL NOT print any part of the secret.
When a tool the extraction needs is missing, or is on PATH but can't run,
the run SHALL fail with a message that names the tool, not the config, and
SHALL NOT print any part of the secret.

Previously: the requirement's last sentence read "When a tool the
extraction needs is missing, the run SHALL fail with a message that names
the tool, not the config, and SHALL NOT print any part of the secret." A
tool on PATH that couldn't run was not covered, and failed with the
parse-failure message. The "A tool can't run" scenario is new; the other
three are unchanged.

#### Scenario: The org secret is JSONC

- **GIVEN** the org secret with comments and trailing commas
- **WHEN** the nightly eval runs its key extraction
- **THEN** the extraction succeeds and the run proceeds

#### Scenario: The config is unparseable

- **GIVEN** an `OPENCODE_CONFIG_CONTENT` that is neither JSON nor JSONC
- **WHEN** the key helper runs
- **THEN** the run fails with a message blaming the config and prints none of the secret

#### Scenario: A tool is missing

- **GIVEN** a valid `OPENCODE_CONFIG_CONTENT` and no bun or no jq on PATH
- **WHEN** the key helper runs
- **THEN** the run fails with a message naming the missing tool and prints none of the secret

#### Scenario: A tool can't run

- **GIVEN** a valid `OPENCODE_CONFIG_CONTENT` and a bun or jq on PATH whose `--version` fails
- **WHEN** the key helper runs
- **THEN** the run fails with a message naming that tool and prints none of the secret
