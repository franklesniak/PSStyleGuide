<!-- markdownlint-disable MD013 -->
# PSStyleGuide Decision 0002: Keep historical baseline verification outside the offline validator

## Metadata

- **Status:** Accepted
- **Owner:** PSStyleGuide Repository Maintainers
- **Date:** 2026-08-01
- **Last Updated:** 2026-11-29
- **Scope:** PSStyleGuide’s separation of historical baseline verification from the current offline validator.
- **Related:** [Original decision](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/docs/decisions/0002-accept-unverifiable-baseline-provenance.md)

<!-- markdownlint-disable-next-line MD033 -->
<a name="decision-0002-keep-historical-baseline-verification-outside-the-offline-validator"></a>

This record applies to PSStyleGuide. The original decision linked above retains the
complete analysis, review triggers, and evidence.

## Context

The original supply-freeze manifest recorded a Git commit, blob identities, byte lengths, and
digests. Review of [PSStyleGuide PR #150](https://github.com/franklesniak/PSStyleGuide/pull/150)
found that the recorded lockfile values matched CRLF-converted bytes. The named Git blob
used LF. The accepted record corrected the length and digest to those of the Git blob.
[Original defect and correction](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/docs/decisions/0002-accept-unverifiable-baseline-provenance.md#the-defect-that-prompted-this-and-its-correction).
The offline validator lacked the Git objects needed to prove consistency. [PSStyleGuide issue #158](https://github.com/franklesniak/PSStyleGuide/issues/158)
added separate historical Git verification. The September 30 cleanup moved the historical
assertions to a dedicated profile and removed historical equality from active workflow and
ordinary dependency-update requirements.

## Decision

Frank Lesniak accepted the original separation. Keep the offline validator Git-free. Use the
[maintained PSStyleGuide P1 procedure](https://github.com/franklesniak/PSStyleGuide/blob/main/docs/P1-SUPPLY-FREEZE-v1.md#verify-historical-git-provenance-separately)
to verify historical commit and path membership and compare raw Git bytes when that evidence
is needed. It refuses missing or mismatched evidence. It uses the
[maintained PSStyleGuide historical supply profile](https://github.com/franklesniak/PSStyleGuide/blob/main/.github/workflows/historical-supply-profile.json).
The current installer relies on its reviewed lockfiles and authenticated runtime and parser.

## Consequences

### Positive

The offline validator and ordinary dependency updates can use the current reviewed inputs.

### Negative

Historical provenance requires separate manual Git verification and retained evidence. That
verification does not reconstruct historical producer signatures, original audit bytes, or
unknown canonical installed-tree recipes.

## Alternatives Considered

The original decision retained the baseline fields as documented provenance. Adding Git
verification to the offline validator would have expanded its execution boundary and
required historical objects. Removing the fields would have discarded audit evidence
that [PSStyleGuide issue #145](https://github.com/franklesniak/PSStyleGuide/issues/145) required in the frozen supply tuple.
[PSStyleGuide issue #158](https://github.com/franklesniak/PSStyleGuide/issues/158) later added separate manual verification.
[Original alternatives](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/docs/decisions/0002-accept-unverifiable-baseline-provenance.md#alternatives-considered).

## When this decision must be revisited

- A workflow or automatic gate starts relying on `supplyFreeze.baseline`. The new manual method does not authorize that integration.
- The baseline is regenerated for a new supply freeze, at which point the values should be
  produced from `git cat-file` output rather than from a working tree, so the platform
  line-ending difference cannot recur.
- A new Git-aware verification capability changes the tradeoff between a separate manual step and automatic enforcement.

[Original reconsideration triggers](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/docs/decisions/0002-accept-unverifiable-baseline-provenance.md#when-this-decision-must-be-revisited).

## Canonical guides

- [Host repository style guide](../../STYLE_GUIDE.md)
- [Host repository style guide rationale](../../STYLE_GUIDE_RATIONALE.md)

## References

- [P1 procedure at the archived revision](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/docs/P1-SUPPLY-FREEZE-v1.md#verify-historical-git-provenance-separately)
- [P1 profile at the archived revision](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/.github/workflows/historical-supply-profile.json)
- [PSStyleGuide issue #158](https://github.com/franklesniak/PSStyleGuide/issues/158)
- [Originating style guide](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/STYLE_GUIDE.md)
- [Originating style guide rationale](https://github.com/franklesniak/PSStyleGuide/blob/948445f0425c9c689549c30a2797e3019170871e/STYLE_GUIDE_RATIONALE.md)
