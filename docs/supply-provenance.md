<!-- markdownlint-disable MD013 -->
# Supply provenance documents

## Metadata

- **Status:** Active
- **Owner:** Repository Maintainers
- **Last Updated:** 2026-12-02
- **Scope:** Navigation and source attribution for this repository's supply provenance documentation.
- **Related:** [Workflow scripts](../.github/workflows/scripts-README.md)

## Local documents

| Role | Source |
| --- | --- |
| Current procedure | [Prepare and record on Linux/x64](P1-SUPPLY-FREEZE-v1.md#prepare-and-record-on-linuxx64) |
| Historical verification | [Verify historical Git provenance separately](P1-SUPPLY-FREEZE-v1.md#verify-historical-git-provenance-separately) |
| Retained historical assertions | [Historical supply profile](../.github/workflows/historical-supply-profile.json) |

## Source attribution

This repository maintains the provenance documents for its own supply inputs. The current procedure directs recorder output outside the checkout. When a local method adapts source from another Git repository, the method identifies that repository and its immutable commit. The method gives paths and Git blob IDs for specific files used in the adaptation. Package and runtime inputs use the identities defined in the local method. See [Immutable source and adaptation](P1-SUPPLY-FREEZE-v1.md#immutable-source-and-adaptation).
