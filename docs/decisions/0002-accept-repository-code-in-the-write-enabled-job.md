<!-- markdownlint-disable MD013 -->
# TerraformStyleGuide Decision 0002: Accept repository-controlled code running in the write-enabled job

## Metadata

- **Status:** Superseded
- **Owner:** TerraformStyleGuide Repository Maintainers
- **Date:** 2026-08-01
- **Last Updated:** 2026-11-29
- **Scope:** TerraformStyleGuide’s retired writer-job acceptance and the requirement recorded for any successor design.
- **Related:** [Original decision](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0002-accept-repository-code-in-the-write-enabled-job.md)

<!-- markdownlint-disable-next-line MD033 -->
<a name="decision-0002-accept-repository-controlled-code-running-in-the-write-enabled-job"></a>

This record applies to TerraformStyleGuide. The original decision linked above retains the
complete analysis, review triggers, and evidence.

## Context

The former writer job ran repository-controlled code in the same job that could write to the
repository. Review showed that in-process checks did not provide a reliable trust boundary.
The T1 work removed the temporary writer on 2026-08-02 and superseded this acceptance.

## Decision

Frank Lesniak accepted the temporary residual and recorded a requirement for [TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22).
Removing the temporary job left that requirement in force for the proposed successor.
The original criterion required the successor to isolate
repository-controlled execution from the job holding write authority, or independently prove
that the privileged job starts from state that earlier repository-controlled execution
could not influence. [Original successor criterion](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0002-accept-repository-code-in-the-write-enabled-job.md#7-what-to-do-about-it-step-by-step).

## Consequences

### Positive

Removal retired the risk associated with the temporary job. On 2026-10-01, [TerraformStyleGuide PR #63](https://github.com/franklesniak/TerraformStyleGuide/pull/63)
completed [TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22) by retiring the unused writer framework. Contributors commit generated
artifacts with their source changes.

### Negative

A future writer would need an independent review of its authority and execution design
against the original isolation criterion.

## Alternatives Considered

Documenting the risk alone (A) left the successor design unrestricted. The owner also
required an isolation criterion for the successor (B). The original analysis considered
separating the jobs (C). The review environment could not verify the split before merge.
Splitting the temporary writer would not constrain the successor design. Later analysis
reconsidered C and selected retirement instead of reconstruction. The narrower safeguards (D and E) did not establish
independent state for the privileged job. Option F would have widened credential exposure.
[Original alternatives](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0002-accept-repository-code-in-the-write-enabled-job.md#3-alternatives-considered).

## When this decision must be revisited

The original criterion required reconsideration if [TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22)
closed, deferred, or changed scope without fulfilling the isolation criterion. The issue changed
scope on 2026-09-30. [TerraformStyleGuide PR #63](https://github.com/franklesniak/TerraformStyleGuide/pull/63)
retired the writer framework on 2026-10-01. The criterion remains relevant to a future writer.

During review, further ways for repository code to affect the privileged job met the original
reconsideration condition. The analysis reconsidered the job split (C) and selected removal.
T1 removed the temporary writer on 2026-08-02.
[Original reconsideration and outcome](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0002-accept-repository-code-in-the-write-enabled-job.md#1-context).

The remaining historical triggers cover a writer becoming permanent, new repository-controlled
execution, an event other than a main push, changed secret or credential scope, additional
contributors, and adoption or relaxation of a branch rule requiring reviewed pull requests.
The 2026-08-10 ruleset required pull requests with zero general approving reviews. That rule alone
did not establish the original reviewed-pull-request condition.
[Branch controls at acceptance](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0003-accept-required-check-workflow-edit-residual.md#2-controls-that-are-in-force).
[Original reconsideration triggers](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0002-accept-repository-code-in-the-write-enabled-job.md#8-when-this-decision-must-be-revisited).

## Canonical guides

- [Host repository style guide](../../STYLE_GUIDE.md)
- [Host repository style guide rationale](../../STYLE_GUIDE_RATIONALE.md)

## References

- [Terraform T1 supply-freeze record](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/T1-SUPPLY-FREEZE-v1.md)
- [TerraformStyleGuide issue #20](https://github.com/franklesniak/TerraformStyleGuide/issues/20)
- [TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22)
- [Originating style guide](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/STYLE_GUIDE.md)
- [Originating style guide rationale](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/STYLE_GUIDE_RATIONALE.md)
