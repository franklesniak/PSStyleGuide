<!-- markdownlint-disable MD013 -->
# PSStyleGuide Decision 0002: Keep historical baseline verification outside the offline validator

## Metadata

- **Status:** Accepted
- **Owner:** PSStyleGuide Repository Maintainers
- **Date:** 2026-08-01
- **Last Updated:** 2026-11-29
- **Scope:** PSStyleGuide’s separation of historical baseline verification from the current offline validator.
- **Related:** [Original 2026-08-01 decision](https://github.com/franklesniak/PSStyleGuide/blob/7567eb32cf757354d9abb03416cdcbbe568c1c8d/docs/decisions/0002-accept-unverifiable-baseline-provenance.md) · [Archived 2026-09-30 revision](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/docs/decisions/0002-accept-unverifiable-baseline-provenance.md)

<!-- markdownlint-disable-next-line MD033 -->
<a name="decision-0002-keep-historical-baseline-verification-outside-the-offline-validator"></a>

This record applies to PSStyleGuide. The original August decision and the archived September
revision retain the analysis, review triggers, and evidence.

## Context

The original supply-freeze manifest recorded a Git commit, blob identities, byte lengths, and
digests. Review of [PSStyleGuide PR #150](https://github.com/franklesniak/PSStyleGuide/pull/150)
found that the recorded lockfile values matched CRLF-converted bytes. The named Git blob
used LF. The accepted record corrected the length and digest to those of the Git blob.
[Original defect and correction](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/docs/decisions/0002-accept-unverifiable-baseline-provenance.md#the-defect-that-prompted-this-and-its-correction).
The offline validator deliberately ran without Git. The depth-one CI checkout could also
lack the historical objects needed to prove consistency.

## Decision

On 2026-08-01, Frank Lesniak accepted that the Git-free offline validator would check the
shape of the historical baseline fields. No automated check verified that the recorded Git blob
identities, byte lengths, and digests agreed. No automated test would detect a later edit that made these values inconsistent.
An auditor could check the values by inspecting the Git objects manually.
[Original acceptance](https://github.com/franklesniak/PSStyleGuide/blob/7567eb32cf757354d9abb03416cdcbbe568c1c8d/docs/decisions/0002-accept-unverifiable-baseline-provenance.md#3-what-is-accepted).

The 2026-09-20 amendment under issue #158 added separate manual Git verification. It checks
historical commit and path membership and compares raw Git bytes against the recorded
blob identities, byte lengths, and digests. It refuses missing objects or mismatched evidence.
[PSStyleGuide issue #158](https://github.com/franklesniak/PSStyleGuide/issues/158) · [September 20 amendment](https://github.com/franklesniak/PSStyleGuide/blob/0755c898739af49d75ded35ecf9e32600795a642/docs/decisions/0002-accept-unverifiable-baseline-provenance.md#decision).

The 2026-09-30 cleanup moved the unchanged historical assertions to a dedicated profile and
removed historical equality from active workflow and ordinary dependency-update requirements.
The cleanup recorded that the installer used reviewed lockfiles and authenticated its runtime
and parser before execution.
[September 30 cleanup](https://github.com/franklesniak/PSStyleGuide/blob/63819fd39142a946272293801bc592cb9a00e114/docs/decisions/0002-accept-unverifiable-baseline-provenance.md#current-application).

For historical verification, use the maintained procedure and supply profile.
[Maintained PSStyleGuide P1 procedure](https://github.com/franklesniak/PSStyleGuide/blob/main/docs/P1-SUPPLY-FREEZE-v1.md#verify-historical-git-provenance-separately) · [Maintained PSStyleGuide historical supply profile](https://github.com/franklesniak/PSStyleGuide/blob/main/.github/workflows/historical-supply-profile.json).

## Consequences

### Positive

The 2026-08-01 decision kept the offline validator Git-free. The 2026-09-20 procedure made baseline
consistency reproducible, kept the P1 schema unchanged, and refused verification when historical Git
objects were missing. After the 2026-09-30 cleanup, ordinary dependency updates no longer required
historical equality.

### Negative

Under the 2026-08-01 decision, an incorrect historical value could mislead a later auditor about
the starting state. The historical fields supplied audit evidence. Separately reviewed inputs
determined installation and policy outcomes. [Original audit consequence](https://github.com/franklesniak/PSStyleGuide/blob/7567eb32cf757354d9abb03416cdcbbe568c1c8d/docs/decisions/0002-accept-unverifiable-baseline-provenance.md#4-why-that-is-acceptable).

Under the 2026-09-20 amendment, verification of historical consistency remained outside the
offline validator and CI. It required a separate manual step and retained evidence. That
verification could not reconstruct historical producer signatures, original audit bytes,
or unknown canonical installed-tree recipes.

## Alternatives Considered

The original decision retained the baseline fields as documented provenance. Adding Git
verification to the offline validator would have expanded its execution boundary and
required historical objects. On 2026-08-01, the owner also considered a separate Git-aware
script to run manually before merge and rejected it at the time. The 2026-09-20 amendment
for issue #158 selected a documented manual procedure. It refuses missing Git objects
and runs outside CI. Removing the fields would have discarded audit evidence that
[PSStyleGuide issue #145](https://github.com/franklesniak/PSStyleGuide/issues/145) required in the frozen supply tuple.
[August options](https://github.com/franklesniak/PSStyleGuide/blob/7567eb32cf757354d9abb03416cdcbbe568c1c8d/docs/decisions/0002-accept-unverifiable-baseline-provenance.md#5-options-considered).
[Amended alternatives at the archived revision](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/docs/decisions/0002-accept-unverifiable-baseline-provenance.md#alternatives-considered).

## When this decision must be revisited

The 2026-08-01 decision called for reconsideration in three cases:

- A gate, script, or workflow started reading `supplyFreeze.baseline`. The fields would then
  need verification.
- A new supply freeze regenerated the baseline. The new values should come from the Git
  objects so platform line endings could not affect them.
- Another need introduced Git-aware pre-merge verification. That could make the rejected
  manual check nearly free.

[Original reconsideration triggers](https://github.com/franklesniak/PSStyleGuide/blob/7567eb32cf757354d9abb03416cdcbbe568c1c8d/docs/decisions/0002-accept-unverifiable-baseline-provenance.md#7-when-this-decision-must-be-revisited).

The 2026-09-20 amendment revised the triggers:

- A workflow or automatic gate starts relying on `supplyFreeze.baseline`. The new manual method does not authorize that integration.
- The baseline is regenerated for a new supply freeze, at which point the values should be
  produced from `git cat-file` output rather than from a working tree, so the platform
  line-ending difference cannot recur.
- A new Git-aware verification capability changes the tradeoff between a separate manual step and automatic enforcement.

[Amended reconsideration triggers at the archived revision](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/docs/decisions/0002-accept-unverifiable-baseline-provenance.md#when-this-decision-must-be-revisited).

## Canonical guides

- [Host repository style guide](../../STYLE_GUIDE.md)
- [Host repository style guide rationale](../../STYLE_GUIDE_RATIONALE.md)

## References

- [P1 procedure at the archived revision](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/docs/P1-SUPPLY-FREEZE-v1.md#verify-historical-git-provenance-separately)
- [P1 profile at the archived revision](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/.github/workflows/historical-supply-profile.json)
- [PSStyleGuide issue #158](https://github.com/franklesniak/PSStyleGuide/issues/158)
- [Originating style guide](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/STYLE_GUIDE.md)
- [Originating style guide rationale](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/STYLE_GUIDE_RATIONALE.md)
