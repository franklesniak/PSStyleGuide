<!-- markdownlint-disable MD013 -->
# TerraformStyleGuide Decision 0002: Accept repository-controlled code running in the write-enabled job

## Metadata

- **Status:** Superseded
- **Owner:** TerraformStyleGuide Repository Maintainers
- **Date:** 2026-08-01
- **Last Updated:** 2026-11-30
- **Scope:** TerraformStyleGuide’s acceptance of the temporary writer’s risk and the isolation requirement for the successor writer then proposed in issue #22.
- **Related:** [Original decision](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0002-accept-repository-code-in-the-write-enabled-job.md)

<!-- markdownlint-disable-next-line MD033 -->
<a name="decision-0002-accept-repository-controlled-code-running-in-the-write-enabled-job"></a>

This record applies to TerraformStyleGuide. The original decision linked above retains the
complete analysis, review triggers, and evidence.

## Context

The proposed temporary writer would run repository-controlled code in a job with repository
write authority. Review found that in-process checks left the privileged job exposed to
repository-controlled state. T1 removed the temporary writer during review before it landed on
`main`. The original record dates the supersession to 2026-08-02.

## Decision

Frank Lesniak accepted the temporary residual and recorded a requirement for [TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22).
Section 7 of the original decision barred repository-controlled
code from the job holding write authority. Regeneration and revalidation had to run in a
separate job whose result the writer consumed, or the writer had to be proven to start from
state that earlier repository-controlled execution could not influence. [Original successor criterion](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0002-accept-repository-code-in-the-write-enabled-job.md#7-what-to-do-about-it-step-by-step).

## Consequences

### Positive

On 2026-08-01, the record identified Frank Lesniak as the owner of the accepted temporary risk.
Option B made isolation a requirement for the proposed issue #22 successor. Its design would have
had to change to meet that criterion.
[Original decision](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0002-accept-repository-code-in-the-write-enabled-job.md#6-decision).

### Negative

On 2026-08-01, the owner accepted that repository-controlled execution on `main` could use
the temporary writer's token to write arbitrary content to TerraformStyleGuide during the token's
lifetime. The writer would run only on pushes to `main`. Prior review depended on the maintainer's
practice. The token was the job's only repository credential. The emptiness check applied at one point
in time and left later writes and persisted runner state outside its proof.
[Original consequences](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0002-accept-repository-code-in-the-write-enabled-job.md#2-consequences) · [Original controls](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0002-accept-repository-code-in-the-write-enabled-job.md#6-decision).

The then-planned writer needed a design that met the original isolation criterion.

## Later TerraformStyleGuide context

On 2026-08-02, T1 removed the temporary writer and retired its write-permission exposure.
The isolation requirement still applied to the then-proposed successor at that point.
On 2026-10-01, PR #63 retired the unused framework. The replacement approach commits generated
artifacts with their source changes. [Original removal](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0002-accept-repository-code-in-the-write-enabled-job.md#1-context) ·
[Framework retirement](https://github.com/franklesniak/TerraformStyleGuide/pull/63).

## Alternatives Considered

Documenting the risk alone (A) left the successor design unrestricted. The owner also
required an isolation criterion for the successor (B). The original analysis considered
separating the jobs (C). The review environment could not verify the split before merge.
Splitting the temporary writer would not constrain the successor design. During review, the analysis
reconsidered C and chose to remove the temporary writer. T1 removed it on 2026-08-02.
Option D addressed the loading of PowerShell startup
profiles, one named source of on-disk state. The owner declined that proposal. The hardened emptiness check (E) was already in place.
The owner kept it as a compensating control under B. Its evidence applied to the runner state
at the point of the check. Option F would have widened credential exposure.
[Original alternatives](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0002-accept-repository-code-in-the-write-enabled-job.md#3-alternatives-considered).

## When this decision must be revisited

Section 8 of the original decision called for reconsideration if issue #22 closed, was
deferred, or changed scope without satisfying the section 7 isolation criterion.
T1 removed the temporary writer and superseded this acceptance on 2026-08-02. On 2026-09-30,
issue #22 changed scope to committing generated artifacts with source changes and retiring the
unused writer framework. On 2026-10-01, PR #63 retired the framework and issue #22 closed
without a successor writer. Frank Lesniak recorded in the issue that the retirement superseded
the former automatic-writer requirements without implementing them.
[Original reconsideration triggers](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0002-accept-repository-code-in-the-write-enabled-job.md#8-when-this-decision-must-be-revisited) · [Merged retirement](https://github.com/franklesniak/TerraformStyleGuide/pull/63) · [Issue #22 disposition](https://github.com/franklesniak/TerraformStyleGuide/issues/22#issuecomment-5936953697).

During review, further ways for repository code to affect the privileged job met the original
reconsideration condition. The analysis reconsidered the job split (C) and selected removal.
T1 removed the temporary writer on 2026-08-02.
[Original reconsideration and outcome](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0002-accept-repository-code-in-the-write-enabled-job.md#1-context).

The original decision separately called for reconsideration if the repository adopted
or later relaxed a branch ruleset requiring reviewed pull requests to `main`. At acceptance,
the repository relied on the sole maintainer's discipline pending the separately
authorized branch-ruleset task scheduled ahead of the proposed successor.
[Original reconsideration triggers](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0002-accept-repository-code-in-the-write-enabled-job.md#8-when-this-decision-must-be-revisited) · [Compensating controls at acceptance](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0002-accept-repository-code-in-the-write-enabled-job.md#6-decision).

After the 2026-08-02 supersession, TerraformStyleGuide decision 0003 recorded on 2026-08-10
that ruleset `20623677` completed issue #28, the branch-settings prerequisite for the
then-planned writer.
The ruleset required pull requests with zero required approvals.
[TerraformStyleGuide issue #28](https://github.com/franklesniak/TerraformStyleGuide/issues/28) · [Ruleset decision](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0003-accept-required-check-workflow-edit-residual.md#5-decision) · [Ruleset controls at adoption](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0003-accept-required-check-workflow-edit-residual.md#2-controls-that-are-in-force).

The remaining historical triggers covered a writer becoming permanent, new repository-controlled
execution, an event other than a push to `main`, changed secret or credential scope, and
additional contributors.

## Canonical guides

- [Host repository style guide](../../STYLE_GUIDE.md)
- [Host repository style guide rationale](../../STYLE_GUIDE_RATIONALE.md)

## References

- [Terraform T1 supply-freeze record](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/T1-SUPPLY-FREEZE-v1.md)
- [TerraformStyleGuide issue #20](https://github.com/franklesniak/TerraformStyleGuide/issues/20)
- [TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22)
- [Originating style guide](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/STYLE_GUIDE.md)
- [Originating style guide rationale](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/STYLE_GUIDE_RATIONALE.md)
