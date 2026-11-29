<!-- markdownlint-disable MD013 -->
# TerraformStyleGuide Decision 0001: Accept that regenerated artifacts are linted one cycle late

## Metadata

- **Status:** Superseded
- **Owner:** TerraformStyleGuide Repository Maintainers
- **Date:** 2026-08-01
- **Last Updated:** 2026-11-29
- **Scope:** TerraformStyleGuide’s retired acceptance of delayed linting for artifacts written by the former writer job.
- **Related:** [Original decision](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0001-accept-generated-artifact-lint-lag.md)

<!-- markdownlint-disable-next-line MD033 -->
<a name="decision-0001-accept-that-regenerated-artifacts-are-linted-one-cycle-late"></a>

This record applies to TerraformStyleGuide. The original decision linked above retains the
complete analysis, review triggers, and evidence.

## Context

The former writer job committed regenerated artifacts after lint had run on the triggering
commit. The original decision recorded the resulting validation delay. The T1 work removed
the temporary writer on 2026-08-02 and superseded this acceptance.

## Decision

Frank Lesniak accepted the short-lived lint delay and documented the available checks.
Removing the writer retired that delay.

The original decision required the writer planned for [TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22) to use a workflow without
workflow-level path filters or skip-commit conventions. When its normal publication trigger
would start no run, lint coverage had to reach the promoted bytes independently of that
trigger. [Original successor requirements](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0001-accept-generated-artifact-lint-lag.md#8-what-to-do-about-it-step-by-step).

[TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22) later retired the unused writer framework. Contributors commit generated artifacts
with source changes. The contributor workflow checks those artifacts for generator drift and
lints the committed bytes. [Merged implementation of issue #22](https://github.com/franklesniak/TerraformStyleGuide/pull/63).

## Consequences

### Positive

At acceptance, the generator produced the same bytes from the same inputs. The next human
push or pull request linted the generated artifacts.

### Negative

At the time, `main` could carry unlinted generated artifacts until the next human push or
pull request. The next lint run could report a defect introduced by the writer against that
later change.

## Alternatives Considered

The owner accepted the temporary delay (A). Changing the commit marker (B) or adding an
author condition (D) would have left lint coverage unchanged. Rejecting drift (C) would
have stopped the former writer from publishing. Linting inside the writer (E) fell
outside the scope of [TerraformStyleGuide PR #26](https://github.com/franklesniak/TerraformStyleGuide/pull/26). A separate workflow trigger (F) would
have added a second lint path for a job due for removal.
[Original alternatives](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0001-accept-generated-artifact-lint-lag.md#4-alternatives-considered).

## When this decision must be revisited

Reconsider the historical assumptions if automatic artifact publication returns or if artifact
determinism, contributor impact, or the way publication triggers checks changes. Reconsider
if the original [TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22) restriction on skip-commit conventions changes or if delayed
lint could let malformed generated Markdown harm a consumer.
[Original reconsideration triggers](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0001-accept-generated-artifact-lint-lag.md#9-when-this-decision-must-be-revisited).

## Canonical guides

- [Host repository style guide](../../STYLE_GUIDE.md)
- [Host repository style guide rationale](../../STYLE_GUIDE_RATIONALE.md)

## References

- [Terraform T1 supply-freeze record](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/T1-SUPPLY-FREEZE-v1.md)
- [TerraformStyleGuide issue #20](https://github.com/franklesniak/TerraformStyleGuide/issues/20)
- [TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22)
- [Originating style guide](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/STYLE_GUIDE.md)
- [Originating style guide rationale](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/STYLE_GUIDE_RATIONALE.md)
