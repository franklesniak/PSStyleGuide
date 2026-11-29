<!-- markdownlint-disable MD013 -->
# TerraformStyleGuide Decision 0003: Accept that workflow edits can satisfy required checks by skipping them

## Metadata

- **Status:** Accepted
- **Owner:** Frank Lesniak, TerraformStyleGuide Repository Owner
- **Date:** 2026-08-10
- **Last Updated:** 2026-11-29
- **Scope:** TerraformStyleGuide’s dated acceptance of the required-check trust limitation and its branch-ruleset constraints.
- **Related:** [Original decision](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0003-accept-required-check-workflow-edit-residual.md)

<!-- markdownlint-disable-next-line MD033 -->
<a name="decision-0003-accept-that-workflow-edits-can-satisfy-required-checks-by-skipping-them"></a>

This record applies to TerraformStyleGuide. The original decision linked above retains the
complete analysis, review triggers, and evidence.

## Context

TerraformStyleGuide required checks named `policy`, `markdownlint`, and `verify`. The repository
owner evaluated the degree of protection those names provide when the workflow definition
itself is under review. The original record retains the observed rule and check evidence.

## Decision

Frank Lesniak accepted the workflow-edit residual with an empty interim bypass list.
Under the original decision, [TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22) could introduce or activate its planned write-enabled
direct-push job only after a separate decision selected and tested its authority design.
[TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22) had to report the `Build Style Guide Artifacts / approve` check successfully and
complete the temporary-ref test before it added that exact context to the required checks.
The context had to be required before [TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22) merged or activated its production writer.
[Original conditions and approval check](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0003-accept-required-check-workflow-edit-residual.md#5-decision).

[TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22) later retired the unused writer framework and kept generated artifacts in
source-change PRs. [Merged implementation of issue #22](https://github.com/franklesniak/TerraformStyleGuide/pull/63).

## Consequences

### Positive

At acceptance, the required contexts protected against failed jobs and absent required check names.
Pull-request review made workflow changes visible.

### Negative

GitHub counts a skipped job as successful for required checks. A pull request can change
the in-repository workflow definitions that determine whether a job runs. A passing
`policy`, `markdownlint`, or `verify` result alone does not prove that its validation ran.
[GitHub job conditions](https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/control-jobs-with-conditions).

TerraformStyleGuide also accepted these conditions when it made this decision.

- An emergency direct update required a ruleset change because the bypass list was empty.
- The ruleset protected the default branch. Moving the default branch would move its protection away from `main`.
- The planned direct writer required a separate authority decision and successful test before introduction or activation.

## Alternatives Considered

The original evaluation compared immediate protection with potential automation actors,
credential options, and postponing protection until [TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22). The owner chose immediate PR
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
