<!-- markdownlint-disable MD013 -->
# TerraformStyleGuide Decision 0003: Accept that workflow edits can satisfy required checks by skipping them

## Metadata

- **Status:** Accepted
- **Owner:** Frank Lesniak, TerraformStyleGuide Repository Owner
- **Date:** 2026-08-10
- **Last Updated:** 2026-12-01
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

On 2026-08-10, Frank Lesniak accepted the workflow-edit residual with an empty interim bypass
list. The effective interim ruleset completed [TerraformStyleGuide issue #28](https://github.com/franklesniak/TerraformStyleGuide/issues/28).
[Owner's issue #28 disposition](https://github.com/franklesniak/TerraformStyleGuide/issues/28#issuecomment-5236374675).

Under the original 2026-08-10 decision,
[TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22) could introduce or activate its planned write-enabled
direct-push job only after a separate decision selected and tested one of three designs.

1. A supported, installed automation identity with a bounded credential and explicitly authorized bypass.
2. A write-enabled deploy key with an explicitly accepted credential lifecycle.
3. Promotion through a pull request without a direct-push exception.

The owner excluded a human bypass as a substitute for automation proof.
[TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22) had to report the `Build Style Guide Artifacts / approve` check successfully and
complete the temporary-ref test before it added that exact context to the required checks.
The context had to be required before [TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22) merged or activated its production writer.
[Original conditions and approval check](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0003-accept-required-check-workflow-edit-residual.md#5-decision).

## Consequences

### Positive

At acceptance, the required pull request made the workflow diff visible. The rules required
all review conversations to be resolved and the branch to be up to date with the three
required checks. Failed jobs and missing required check names blocked merging.
The configured required approving-review count was zero. The owner confirmed an empty
bypass list in GitHub's settings UI at acceptance. The August 10 ruleset rejected ordinary direct
updates, deletions, and non-fast-forward updates.
[Controls at acceptance](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0003-accept-required-check-workflow-edit-residual.md#2-controls-that-are-in-force) · [Original positive consequences](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0003-accept-required-check-workflow-edit-residual.md#7-consequences).

### Negative

GitHub counts a skipped job as successful for required checks. A pull request can change
the in-repository workflow definitions that determine whether a job runs. A passing
`policy`, `markdownlint`, or `verify` result alone does not prove that its validation ran.
[GitHub job conditions](https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/control-jobs-with-conditions).

Under the 2026-08-10 ruleset, an emergency direct fix had no administrator bypass. The owner
would have had to edit or disable the ruleset to make such a fix. The ruleset followed the default
branch, so changing the default branch would move its protection away from `main`.
The original issue #22 direct-writer design was blocked unless its authority design was replaced
or separately authorized and proven.
[Original accepted consequences](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0003-accept-required-check-workflow-edit-residual.md#7-consequences).

## Later TerraformStyleGuide context

On 2026-10-01, PR #63 retired the unused writer framework and issue #22 closed. The owner recorded
that the retirement superseded the former automatic-writer requirements without implementing them.
Contributors commit generated artifacts with their source changes.
[Merged implementation of issue #22](https://github.com/franklesniak/TerraformStyleGuide/pull/63) · [Owner disposition](https://github.com/franklesniak/TerraformStyleGuide/issues/22#issuecomment-5936953697).

An authenticated ruleset-detail read on 2026-11-29 at 11:10 UTC returned an explicit empty
bypass list for ruleset `20623677`.
[Earlier authenticated observation](https://github.com/franklesniak/TerraformStyleGuide/pull/98#issuecomment-7254924931).

The authenticated detail read at 12:11 UTC on 2026-11-29 showed an active ruleset that followed
the default branch, `main`. It required a pull request, review-thread resolution, and an up-to-date
branch that passed `policy`, `markdownlint`, and `verify` from GitHub Actions integration `15368`.
It required zero general approving reviews. It also required extra approval for unattributed changes.
It restricted branch deletion and non-fast-forward updates, and the bypass list was empty.
[Dated authenticated configuration](https://github.com/franklesniak/TerraformStyleGuide/pull/98#issuecomment-7255648371) · [GitHub ruleset-detail API](https://docs.github.com/en/rest/repos/rules#get-a-repository-ruleset).
[TerraformStyleGuide ruleset](https://github.com/franklesniak/TerraformStyleGuide/rules/20623677).

## Alternatives Considered

The owner protected the branch immediately with an empty interim bypass list. An owner
or administrator exception would also apply to ordinary human activity. On 2026-08-10,
the owner found that the GitHub settings picker for TerraformStyleGuide omitted the built-in
Actions identity. The owner declined the API-only option because effective eligibility
was unproven and the approved procedure used the web UI.
[Original UI observation](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0003-accept-required-check-workflow-edit-residual.md#3-why-the-bypass-list-is-empty) ·
[Owner's amendment](https://github.com/franklesniak/TerraformStyleGuide/issues/28#issuecomment-5236192578).

The owner declined a custom app and a deploy key for issue #28. Either required a separate
credential decision and test. Waiting for
[TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22)
would have left the branch unprotected.
[Original alternatives](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0003-accept-required-check-workflow-edit-residual.md#4-alternatives-considered).

## When this decision must be revisited

Revisit this decision when any of these conditions applies to TerraformStyleGuide.

- The repository's default branch changes or a change is proposed.
- The original decision also called for review if issue #22 began authentication or write-enabled implementation work. The issue closed on 2026-10-01 without implementing the writer.
- GitHub makes the built-in Actions app selectable as a bypass actor for TerraformStyleGuide.
- Someone proposes a custom GitHub App, deploy key, user, administrator, or repository role as a bypass actor.
- The repository moves to an organization or gains an independent required-workflow mechanism.
- Another maintainer joins the repository, making Code Owner review operationally viable.
- GitHub changes how skipped jobs satisfy required checks.
- A required check is renamed, moved, conditionally skipped, or removed.

An actual default-branch change requires revalidation of this decision and the live ruleset.
[Original reconsideration triggers](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0003-accept-required-check-workflow-edit-residual.md#8-when-this-decision-must-be-revisited).

## Canonical guides

- [Host repository style guide](../../STYLE_GUIDE.md)
- [Host repository style guide rationale](../../STYLE_GUIDE_RATIONALE.md)

## References

- [Terraform T1 supply-freeze record](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/T1-SUPPLY-FREEZE-v1.md)
- [TerraformStyleGuide issue #28](https://github.com/franklesniak/TerraformStyleGuide/issues/28)
- [TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22)
- [Originating style guide](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/STYLE_GUIDE.md)
- [Originating style guide rationale](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/STYLE_GUIDE_RATIONALE.md)
