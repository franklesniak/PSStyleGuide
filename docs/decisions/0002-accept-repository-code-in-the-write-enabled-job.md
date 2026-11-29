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
The later decision removed the writer. The original criterion required the proposed successor to isolate
repository-controlled execution from the job holding write authority, or independently prove
that the privileged job starts from state that earlier repository-controlled execution
could not influence. [Original successor criterion](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/decisions/0002-accept-repository-code-in-the-write-enabled-job.md#7-what-to-do-about-it-step-by-step).

## Consequences

### Positive

Removal retired the risk associated with the old write-enabled job. The successor requirement remains recorded.

### Negative

A future artifact writer would require an independently reviewed authority and execution design.

## Alternatives Considered

The original analysis compared keeping or hardening the temporary writer and changing its
isolation boundary. Later review prompted a new decision to remove the job. The original
record preserves the scoring and the later removal decision.

## When this decision must be revisited

Reconsider if the writer returns, [TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22) changes scope, repository control or credentials
change, or the evaluation identifies a new way repository-controlled execution can influence a
privileged job. The original record retains all its dated review triggers and evidence.

## Canonical guides

- [Style guide](../../STYLE_GUIDE.md)
- [Style guide rationale](../../STYLE_GUIDE_RATIONALE.md)

## References

- [Terraform T1 supply-freeze record](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/docs/T1-SUPPLY-FREEZE-v1.md)
- [TerraformStyleGuide issue #20](https://github.com/franklesniak/TerraformStyleGuide/issues/20)
- [TerraformStyleGuide issue #22](https://github.com/franklesniak/TerraformStyleGuide/issues/22)
- [Originating style guide](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/STYLE_GUIDE.md)
- [Originating style guide rationale](https://github.com/franklesniak/TerraformStyleGuide/blob/fcbed1dfe7a035c03955f63ec9614eef7a673e69/STYLE_GUIDE_RATIONALE.md)
