# Reviewer Capability Delta — eval-key-helper-sync

## MODIFIED Requirements

### Requirement: The nightly reads the org secret as written

The evals' key extraction SHALL accept `OPENCODE_CONFIG_CONTENT` in the
formats opencode accepts — JSON and JSONC — by normalizing the config to
JSON before any `jq` read. On parse failure the run SHALL fail with a
message that blames the config and SHALL NOT print any part of the secret.
When a tool the extraction needs is missing, the run SHALL fail with a
message that names the tool, not the config, and SHALL NOT print any part
of the secret.

Previously: the requirement covered JSON, JSONC and a parse failure only,
and its last sentence was "On parse failure the run SHALL fail with a
message that blames the config and SHALL NOT print any part of the
secret." Nothing covered a missing tool, so a missing bun or jq failed
with the parse-failure message, blaming the config. The "A tool is
missing" scenario is new; the other two are unchanged.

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
