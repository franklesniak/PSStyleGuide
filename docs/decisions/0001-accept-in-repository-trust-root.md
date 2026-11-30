<!-- markdownlint-disable MD013 -->
# PSStyleGuide Decision 0001: Accept the in-repository trust root for pull-request policy checks

## Metadata

- **Status:** Accepted
- **Owner:** PSStyleGuide Repository Maintainers
- **Date:** 2026-08-01
- **Last Updated:** 2026-11-30
- **Scope:** PSStyleGuide’s dated acceptance of repository-owned policy checks and its compensating controls.
- **Related:** [Original decision](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/docs/decisions/0001-accept-in-repository-trust-root.md)

<!-- markdownlint-disable-next-line MD033 -->
<a name="decision-0001-accept-the-in-repository-trust-root-for-pull-request-policy-checks"></a>

This record applies to PSStyleGuide. The original decision linked above retains the
complete analysis, review triggers, and evidence.

## Context

The original integrity checks lived in the repository’s own CI workflow. The maintainer
accepted the limits of that trust boundary on 2026-08-01. This record retains the decision as
made at the time. See the original decision for the complete analysis.

## Decision

Frank Lesniak accepted the residual and required approval for workflow runs from all
outside contributors. The original acceptance relied on the owner's review of each
pull-request diff, workflows with read access and without write authority, secrets or
deployment credentials, and the ruleset proposed in [PSStyleGuide issue #152](https://github.com/franklesniak/PSStyleGuide/issues/152).
That proposal required a pull request and resolution of its review conversations before merge.

## Consequences

### Positive

The owner could keep the existing integrity checks and review workflow changes in context.

### Negative

At the 2026-08-01 acceptance, a passing lint result from a workflow defined by the proposed change
could mislead a reviewer about whether the stated checks ran. Read-only access and the public-fork
credential limits confined the exposure to the CI merge signal. Reviewers needed to confirm that
the stated validation ran. [Original impact](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/docs/decisions/0001-accept-in-repository-trust-root.md#2-what-an-attacker-actually-gains-and-what-they-do-not).

The significance of an in-repository required check depends on the workflow definition used
for its run. When reviewing workflow changes, confirm that the applicable validation ran.

Option B required one manual workflow-run approval per outside-fork pull request. The owner's
own branches and pull requests kept their existing workflow.
[Original operating cost](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/docs/decisions/0001-accept-in-repository-trust-root.md#7-what-to-do-about-it-step-by-step).

## Later PSStyleGuide context

On 2026-09-30, PSStyleGuide added an accepted-base job that classifies instruction-maintenance
changes. The August 1 decision relied on the four original controls above. The later classifier
covers instruction maintenance. [Introducing PSStyleGuide revision](https://github.com/franklesniak/PSStyleGuide/commit/63819fd39142a946272293801bc592cb9a00e114).

## Alternatives Considered

The original decision compared six options:

- A. Accept and document the limitation.
- B. Accept and document it, and require approval for workflow runs from all outside contributors.
- C. Move the repository to a GitHub organization and require a workflow maintained outside the repository.
- D. Gate the job behind a GitHub Environment that requires reviewer approval before the job runs.
- E. Move enforcement to a `pull_request_target` workflow.
- F. Require code-owner review of changes under `.github/workflows/`.

Frank Lesniak selected option B. The original analysis gave an organization transfer (C)
high scores for closing the gap and limiting its impact. It scored C poorly for implementation
effort and operation by one maintainer. The analysis favored C if the repository moved to an
organization for unrelated reasons. Environment approval (D) would have paused the job
for a decision by the same sole reviewer. The original scored enforced code-owner approval (F)
20.25 and selected option B with 26.00. It gave no separate prose reason for rejecting F.
The original analysis rejected option E because
the proposed enforcement workflow would run with a write-capable token. The potential
impact of a mistake in that workflow outweighed the integrity benefit.
[Original alternatives](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/docs/decisions/0001-accept-in-repository-trust-root.md#3-options-considered) and [original decision](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/docs/decisions/0001-accept-in-repository-trust-root.md#6-decision).

## When this decision must be revisited

The original decision names a transfer to an organization, a move to private visibility,
additional contributors, new workflow write authority, secrets or deployment credentials,
and automated merging without human diff review. It names [PSStyleGuide issue #147](https://github.com/franklesniak/PSStyleGuide/issues/147) as a specific
trigger for a new write-enabled publication job. [Original reconsideration triggers](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/docs/decisions/0001-accept-in-repository-trust-root.md#8-when-this-decision-must-be-revisited).

## Canonical guides

- [Host repository style guide](../../STYLE_GUIDE.md)
- [Host repository style guide rationale](../../STYLE_GUIDE_RATIONALE.md)

## References

- [PSStyleGuide issue #145](https://github.com/franklesniak/PSStyleGuide/issues/145)
- [PSStyleGuide issue #147](https://github.com/franklesniak/PSStyleGuide/issues/147)
- [PSStyleGuide issue #152](https://github.com/franklesniak/PSStyleGuide/issues/152)
- [Originating style guide](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/STYLE_GUIDE.md)
- [Originating style guide rationale](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/STYLE_GUIDE_RATIONALE.md)
