<!-- markdownlint-disable MD013 -->
# Decision 0003: Accept that workflow edits can satisfy required checks by skipping them

## Metadata

- **Status:** Accepted
- **Owner:** Frank Lesniak, TerraformStyleGuide Repository Owner
- **Date:** 2026-08-10
- **Last Updated:** 2026-11-29
- **Scope:** TerraformStyleGuide’s dated acceptance of the required-check trust limitation and its branch-ruleset constraints.
- **Related:** [Original decision](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0003-accept-required-check-workflow-edit-residual.md)

This record applies to TerraformStyleGuide. The original decision linked above retains the
complete analysis, review triggers, and evidence.

## Context

TerraformStyleGuide required checks named `policy`, `markdownlint`, and `verify`. The repository
owner evaluated the degree of protection those names provide when the workflow definition
itself is under review. The original record retains the observed rule and check evidence.

## Decision

Frank Lesniak accepted the workflow-edit residual with an empty interim bypass list.
The original decision bars activation of the issue #22 write-enabled job until a separate
decision selects and tests the successor's authority design. Issue #22 must also demonstrate
its approval check and make it a required context before merging or activating the production
writer. [Original conditions and approval check](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0003-accept-required-check-workflow-edit-residual.md#5-decision).

## Consequences

### Positive

At acceptance, the required contexts protected against failed jobs and absent required check names.

### Negative

The owner must evaluate changes to the workflow definition to keep those signals trustworthy.

## Alternatives Considered

The original evaluation compared immediate protection with potential automation actors,
credential options, and postponing protection until issue #22. The owner chose immediate PR
protection with an empty interim bypass list.

## When this decision must be revisited

Revisit when default-branch scope, protected writer design, bypass actors, organization
capabilities, maintainership, skipped-job behavior, or required-check definitions change.

## Canonical guides

- [Style guide](../../STYLE_GUIDE.md)
- [Style guide rationale](../../STYLE_GUIDE_RATIONALE.md)

## References

- [Terraform T1 supply-freeze record](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/T1-SUPPLY-FREEZE-v1.md)
- [TerraformStyleGuide issue #28](https://github.com/franklesniak/TerraformStyleGuide/issues/28)
- [TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22)
- [Originating style guide](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/STYLE_GUIDE.md)
- [Originating style guide rationale](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/STYLE_GUIDE_RATIONALE.md)
