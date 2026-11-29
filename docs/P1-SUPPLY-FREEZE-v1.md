<!-- markdownlint-disable MD013 -->
# Reproduce the P1 supply-freeze evidence

## Metadata

- **Status:** Active
- **Owner:** Repository Maintainers
- **Last Updated:** 2026-11-29
- **Scope:** Manual, read-only supply observation and separate historical provenance verification for issue 158. This method does not change the P1 schema or integrate a workflow gate.
- **Related:** [Issue 158](https://github.com/franklesniak/PSStyleGuide/issues/158), [historical profile](https://github.com/franklesniak/PSStyleGuide/blob/main/.github/workflows/historical-supply-profile.json), [recorder](https://github.com/franklesniak/PSStyleGuide/blob/main/.github/workflows/Get-SupplyFreezeDigest.mjs), [focused tests](https://github.com/franklesniak/PSStyleGuide/blob/main/.github/workflows/Get-SupplyFreezeDigest.test.mjs), [baseline decision](https://github.com/franklesniak/PSStyleGuide/blob/main/docs/decisions/0002-accept-unverifiable-baseline-provenance.md)

This document records the PowerShell supply provenance procedure. Use a checkout of the originating PowerShell repository for its steps. The source copy was last updated on 2026-10-15. [Immutable source](https://github.com/franklesniak/PSStyleGuide/blob/acaef3d18ea5df4be8add8cbbee42c6d9bf23232/docs/P1-SUPPLY-FREEZE-v1.md) [Originating repository](https://github.com/franklesniak/PSStyleGuide/tree/main)

## Meaning of a current run

The recorder is an optional manual diagnostic. It is not a routine CI, dependency-update, or merge requirement. Its unchanged historical assertions now reside in `historical-supply-profile.json`, copied from accepted commit `91fd587f53de228792cd65c46bbd2c4e871a580d`. The active workflow policy does not use this file. Strict mode compares with the named historical profile. Current package inputs normally differ from this frozen profile, so strict refusal is expected. `--no-audit` alone still requires the historical manifest match; it does not make changed current inputs admissible. Use `--any-toolchain` to bypass that comparison for an explicitly incomplete diagnostic. Add `--no-audit` when that diagnostic must omit advisory observation. Neither flag guarantees that the remaining guards will pass. A current dependency change does not require a new historical profile. Use current locked-install and parser-integrity checks for routine validation. Run the deep diagnostic only when an installed-byte or historical-provenance question needs it.

The recorder copies the existing `supplyFreeze` object without changing its `P1-SUPPLY-FREEZE-v1` schema, field names, values, or types. It emits new measurements under `currentObservation`. The historical producer is Windows/x64; the current recorder supports Linux/x64. These are different events. A current Linux installation cannot reconstruct the historical Windows installation.

`currentObservation.complete: true` means that the current measurement passed the recorder's toolchain, manifest, installed-tree, configuration, live-audit, and consistency guards. It does **not** verify every historical assertion, approve an advisory, extend an expiry, or replace a policy decision. The output states that policy authorization was not evaluated. A consumer must separately verify the historical evidence it needs and obtain an applicable advisory disposition. The recorded owner, issue 149 reopener, and `2026-10-29T23:59:59.000Z` expiry remain historical assertions. This diagnostic does not renew them or make them current update gates.

If a record is emitted, either `--no-audit` or `--any-toolchain` makes it explicitly incomplete. `--no-audit` skips the audit branch, including its registry check, but does not bypass the historical manifest comparison. `--any-toolchain` relaxes only the listed runtime/version/configuration/manifest/tree comparison guards; it never authorizes executing different npm bytes. Neither flag bypasses the cache boundary, authenticated npm-installation digest and census, installed/npm-tree safety refusals, or during-run consistency checks. Unsupported hosts refuse; there is no Windows emulation claim or BSD claim. The Windows refusal test proves that boundary, not a Windows supply measurement.

| Flags in addition to `--json` and the required cache directory | Manifest comparison | Audit and emitted-record meaning |
| --- | --- | --- |
| Neither diagnostic flag | Requires the historical match; changed current bytes normally refuse with exit 4 and empty stdout. | Runs the live audit if all preceding guards pass. An emitted record is complete. |
| `--no-audit` | Still requires the historical match; changed current bytes normally refuse with exit 4 and empty stdout. | Skips the audit. An emitted record is incomplete with null audit fields. |
| `--any-toolchain` | Permits a historical mismatch. | Retains the live audit. An emitted record is incomplete because comparison guards were bypassed. |
| `--any-toolchain --no-audit` | Permits a historical mismatch. | Skips the audit. An emitted record is incomplete for both reasons, with null audit fields and no audit process. |

An earlier host, environment, input or safety refusal can determine the exit instead. A refused run emits no observation; it does not reach a JSON-output check.

The recorder runs no install, Git command, lifecycle script, or workflow. It writes only stdout and stderr itself. Its npm children can write cache and diagnostic files in a caller-created private external directory. The caller must direct stdout outside the repository. Creating that directory, acquiring Git objects, and installing dependencies are separate preparation steps, outside the read-only measurement interval.

## Immutable source and adaptation

The source is [TerraformStyleGuide PR 27](https://github.com/franklesniak/TerraformStyleGuide/pull/27), merge commit `aae05282b57f093cec8b63e59138db72c982f10e`:

| Role | Immutable input |
| --- | --- |
| Recorder | [Get-SupplyFreezeDigest.mjs](https://github.com/franklesniak/TerraformStyleGuide/blob/aae05282b57f093cec8b63e59138db72c982f10e/.github/workflows/Get-SupplyFreezeDigest.mjs), Git blob `05778c0eda0273a9217f7dc953795c2240473a14` |
| Complete upstream method | [T1-SUPPLY-FREEZE-v1.md](https://github.com/franklesniak/TerraformStyleGuide/blob/aae05282b57f093cec8b63e59138db72c982f10e/docs/T1-SUPPLY-FREEZE-v1.md), Git blob `36010d2dac98631845d8e880689f7c315ccbcdb7` |
| P1 policy input | [PS commit 986a78cf](https://github.com/franklesniak/PSStyleGuide/tree/986a78cfad02abe9698ee258735d8451abeb9249), tree `9d97ac36c2c75916e17070ad8d22c9417a896722`, contract blob `7b45290c0aedfce01b1d156012afa06ca367a560` |

The installed-byte fold, npm-distribution authentication, configuration checks, JSON duplicate-key checks, advisory normalization, and quiescence checks derive from the upstream implementation. The port changes four current-manifest constants, adds the unchanged P1 assertion envelope and contract snapshot, requires external npm housekeeping authority, emits explicit null/empty fields for an intentionally skipped audit, preserves structured stderr diagnostic summaries without publishing child text, binds the checked audit registry in one canonical child-environment setting without putting it in argv, identifies npm wrapper failures only by fixed operation labels, withholds every unsupported argv token and filesystem path/name from public diagnostics, translates descriptor I/O failures through each caller's documented refusal, takes its first self snapshot through a nonblocking verified descriptor, admits the repository-internal input directory chain before reading project inputs, restricts audit failures to the documented native outcome, maps bounded child-response overflow to the owning response phase, exact-decodes every semantic npm stdout response, emits fixed JSON-response and npm-tree-check refusal categories without source content, rejects lossy UTF-8 JSON decoding, validates every present non-null advisory URL as a string, requires non-owner write bits to be clear on controlled inputs, makes installed-tree link containment and reviewed npm-installation identity unconditional, applies the same component-by-component resolver to links inside the npm installation, and publishes only fixed numeric audit-package summaries while keeping complete normalized response strings as inputs to the published normalized digest. These are explicit differences, not a claim of whole-recorder byte identity. Historical upstream review comments in the source describe T1; this method governs the P1 port.

The P1 assertion object is pinned by SHA-256 of recursive sorted-key JSON, without insignificant whitespace: `83c5138131de742734d22a818e21feb63d5ac11f8877adf52299809f04217362`. Changing an assertion requires a reviewed recorder change. Other historical-profile fields can change without changing that assertion tuple; the complete raw profile identity is still reported and checked for changes during the run. The existing output fields named `contractSha256` and `contractBlob` now identify this historical input. They do not identify the active workflow policy.

## Field provenance and output types

The JSON envelope has three objects: `supplyFreeze`, `provenance`, and `currentObservation`. It is not a replacement policy schema. In the table, **asserted** means copied from the pinned contract; **derived** means computed during this run; **external** means that the recorder does not perform the verification.

| Field or complete field family | Type | Provenance and verification |
| --- | --- | --- |
| `supplyFreeze.schema` | string | Asserted, exactly `P1-SUPPLY-FREEZE-v1`. |
| `supplyFreeze.reviewedCommit` | 40-character hexadecimal string | Asserted historical commit. External Git procedure below verifies its type and both path relationships. It is not today's HEAD. |
| `supplyFreeze.baseline.packageJson` and `.packageLockJson`: `blob`, `length`, `sha256` | string, nonnegative integer, string | Asserted historical raw Git blobs. External procedure verifies object ID, byte length, SHA-256, and commit/path membership. Working-tree line endings are not an input. |
| `supplyFreeze.reviewedWorkingBytes.packageJson` and `.packageLockJson`: `length`, `sha256` | nonnegative integer, string | Pinned assertions matched against actual current files in a strict run. The fixed SHA-256 and Git blob guards identify their exact bytes. A bypassed mismatch leaves `verifiedCurrentBytes` empty. |
| `supplyFreeze.producer`: `nodeVersion`, `npmVersion`, `platform`, `nodeArchive`, `nodeArchiveLength`, `nodeArchiveSha256`, `signedChecksums`, `signatureFingerprint`, `argv` | strings, integer length, string array argv | Asserted historical producer, archive, signature, and invocation. External archive/signature records must establish those claims. A current runtime cannot prove what command ran in the past. |
| `supplyFreeze.yaml`: `version`, `tarball`, `tarballLength`, `tarballSha256`, `integrity`, `enginesNode` | strings and integer length | Asserted package provenance. Tarball bytes and registry/signature evidence require external verification. Current installed payload bytes are measured separately. |
| `supplyFreeze.installedTree`: `packageCount`, `canonicalInstalledTreeLength`, `canonicalInstalledTreeSha256`, `canonicalLockTreeSha256` | two integers, two hexadecimal strings | Asserted historical values. No complete historical encoding recipe is established here. They are not regenerated, guessed, or equated to the new byte-fold digest. |
| `supplyFreeze.advisoryDecision`: `decisionOwner`, `recordedAtUtc`, `expiresAtUtc`, `expiresEarlierOn`, `policy`, `reason`, `compensatingControls` | strings and string array | Asserted historical authorization and its limits. The recorder does not approve findings or extend this decision. |
| `supplyFreeze.advisoryDecision.gateAudit` and `.producerAudit`: `observedAtUtc`, `command`, `nodeVersion`, `npmVersion`, `nativeExit`, `stdoutLength`, `stdoutSha256`, `vulnerabilities`; producer-only `findingKeys` | strings, integers, counts object, string array | Asserted historical raw audit evidence. External original response bytes are needed to verify their hashes. A new network response cannot prove those old hashes, timestamps, or dispositions. |
| `provenance.historicalAssertions`, `.verifiedCurrentBytes`, `.externalVerificationRequired` | string arrays | Explicit scope labels. They do not turn an asserted field into a measurement. |
| `provenance.historicalInstalledTreeRecipe` | string | States the unsupported reconstruction claim explicitly. |
| `provenance.contractSha256`, `.contractBlob` | hexadecimal strings | Derived from complete raw contract bytes, with before/after bytes, inode, and change-time checks. |
| `currentObservation.complete`, `.incompleteBecause`, `.policyAuthorization` | boolean, string array, string | Current measurement standing, reasons for incompleteness, and explicit absence of policy authorization. |
| `currentObservation.script.sha256` | hexadecimal string | Self-observed script bytes. Requires external verification before execution; it cannot authenticate itself. |
| `currentObservation.toolchain`: `node`, `npm`, `npmTree`, `platform`, `arch`, `umask` | strings | Observed runtime and authenticated npm-content fold. The npm tree digest and 1,916-file census are required in every mode. The raw npm version response is retained only for the strict equality check; the public `npm` field is the bounded numeric core plus fixed labels for withheld prerelease/build metadata, or a fixed length-only description for unrecognized output. Node itself must be authenticated externally. Strict host is Linux/x64, Node `v24.18.1`, npm `11.16.0`, umask `0022`. |
| `currentObservation.manifest`, `.manifestBlobs` | objects with `package.json` and `package-lock.json` string properties | Derived SHA-256 and Git blob IDs of current raw files. No Git subprocess is used. |
| `currentObservation.matchesReviewedManifest`, `.treeSatisfiesLockfile` | booleans | Exact current-file guard and actual `npm ls` result, including root path and complete declared top-level dependency set. |
| `currentObservation.installedTreeSha256`, `installedTreeFiles`, `installedTreeSymlinks`, `installedTreeDirectories`, `installedTreeSpecials`, `installedTreeModes`, `installedTreeDirectoryModes`, `installedTreeRootMode` | string, four integers, two mode-count objects, string | Derived from the entire installed tree, including ignored files. Two folds compare every returned field. These fields use the upstream byte recipe, not the historical P1 canonical recipe. |
| `currentObservation.registry`, `.auditSha256`, `.auditEnvironmentScrubbed`, `.auditCounts`, `.auditPackages` | string/null, string/null, array, counts object/null, fixed summary object/null | Public registry projection and normalized advisory recipe. Only the exact reviewed registry retains its authority; other HTTP(S) values retain a fixed scheme category, and other parseable or malformed values expose no caller-controlled protocol, authority, port, path, query, or fragment. The raw checked value is bound to each audit child through one canonical `NPM_CONFIG_REGISTRY` setting after all case-insensitive aliases are removed; it is not placed in argv. Package keys, advisory identities, and inherited `via` names remain inputs to the published normalized digest. The public `auditPackages.directAdvisory` and `.inheritedOnly` objects each contain only integer `info`, `low`, `moderate`, `high`, `critical`, and `unclassified` counts; direct-advisory means the normalized record has advisory entries, not npm's separate `isDirect` project-dependency flag. An intentionally skipped audit emits explicit null values and an empty scrub list. Raw historical audit digests use a different recipe. |
| `currentObservation.npmProcesses[]`: `operation`, `nativeExit`, `signal`, `stderrLength` | string, integer/null, string/null, integer | Actual child outcomes. In a successful complete observation, `nativeExit` is an integer, `signal` is null, and only audit may have native status 1. An incomplete diagnostic observation can retain a failed npm-ls outcome, including null `nativeExit` and the terminating signal name. Every semantic stdout byte stream is exact-decoded before parsing or comparison. Stderr remains diagnostic-only: its length counts decoded child characters and public diagnostics expose fixed categories and lengths, not child text or raw bytes. |

Audit counts use nonnegative safe integers for `info`, `low`, `moderate`, `high`, `critical`, and `total`; the buckets must sum to total. The complete upstream method specifies the byte-fold framing and advisory normalization. In brief: SHA-256 over sorted entries with single-byte kind tags and ASCII-decimal-length-prefixed UTF-8 paths, permission masks, raw link targets, and file bytes. The root, directories, and files include `mode & 0o555`; complete `mode & 0o777` histograms are separately compared. Link targets must resolve within the measured tree; undecodable names, special metadata, and mutable input shapes refuse under the documented guards.

## Prepare and record on Linux/x64

Use a trusted private checkout and verified Git/Node tools. Exclude concurrent changes by the same user to the checkout, Node distribution, cache directory, their parents, or the visible mount namespace. Before starting any Node process, clear `NODE_OPTIONS`, `NODE_COMPILE_CACHE`, `NODE_V8_COVERAGE`, `NODE_REDIRECT_WARNINGS`, `NODE_DEBUG`, and `NODE_DEBUG_NATIVE`, and set `NODE_DISABLE_COMPILE_CACHE=1`. Node can configure output before the first JavaScript statement and write it at exit; a JavaScript refusal cannot undo those effects. This caller protocol applies independently to the recorder, test runner, and historical verifier. Bare invocation under arbitrary startup settings is not a read-only claim. The script cannot defend against code injected before its first statement, a hostile runtime, filesystem snapshots that are not atomic, permissions available to privileged actors or the same UID, concurrent remounts, ACL models not represented by POSIX mode bits, opaque provider-level storage aliases, or a hostile parent of the checkout. It creates no claim of physical fault injection or Windows PowerShell execution.

After its earliest self-snapshot and before it reads project inputs or starts npm, the recorder admits the repository root, `.github`, and `.github/workflows` as real directories only when each is owned by root or the recording UID. A group- or other-writable repository root or `.github` must be sticky and its existing next component must have a trusted owner. The direct `.github/workflows` directory must grant no group or other write bits, even when sticky, because another UID could otherwise create an absent project input such as `.npmrc`. This admission stops at the repository root and retains the external-parent, same-UID, privileged-actor, non-POSIX ACL, and non-atomicity limits above.

Obtain the official Node `24.18.1` Linux/x64 archive and verify its SHA-256 **before extraction**. This binary recipe supports GNU/Linux x64 with kernel 4.18 or newer, glibc 2.28 or newer, and libstdc++ `GLIBCXX_3.4.25` or newer. It does not claim support for musl-based systems or vendor releases outside Node's supported binary platforms. The recipe requires Bash, `curl`, GNU Coreutils `env`, `id`, `mkdir`, `mktemp`, `sha256sum`, and `stat`, plus GNU `tar` with `xz` support. The separate historical procedure also requires a trusted Git executable. The pinned archive digest is `d6c664df3f3f61458e8c277585571328522d705166723a7c7823a9253a4d15a0`. The authenticated bundled npm tree must contain 1,916 files and have digest `f58556342f8abc9245e168904a6579b9b09e7dc10606df7a52fcd454ccec8231`; the recorder checks both. The archive checksum establishes the selected distribution bytes; signed release verification is separate provenance work when required.

The following commands run from the repository root in Bash. They prepare the current locked installation and request an incomplete current observation without an audit. They do not reproduce a historical installed tree or prove that current manifests match the historical profile. Set `strExpectedRecorder` to the exact SHA-256 from the independently reviewed candidate or its permanent handoff. A value copied from the script's own output is not independent verification. `SUPPLY_FREEZE_TEMP_BASE` can select an existing external base; otherwise the recipe checks `TMPDIR`, then `/tmp`. The selected base and every physical ancestor must be owned by root or the recording UID, and every group- or other-writable component must have the sticky bit. An unsafe selected value refuses rather than falling back. Physical checkout or base paths containing carriage returns or line feeds refuse before any file creation because the checksum-file syntax used below cannot represent those names safely. Save the final JSON outside the checkout.

```bash
set -eu
unset NODE_OPTIONS NODE_COMPILE_CACHE NODE_V8_COVERAGE NODE_REDIRECT_WARNINGS NODE_DEBUG NODE_DEBUG_NATIVE
export NODE_DISABLE_COMPILE_CACHE=1
strExpectedRecorder='PASTE_THE_INDEPENDENTLY_REVIEWED_RECORDER_SHA256'
for strCommand in curl env id mkdir mktemp sha256sum stat tar xz; do
  command -v "$strCommand" >/dev/null 2>&1 || {
    printf 'Required command is unavailable: %s\n' "$strCommand" >&2
    exit 1
  }
done
strCanonicalSuffix=$'\n.'
strCheckoutTagged="$(pwd -P && printf '.')" || {
  printf 'Checkout path could not be resolved physically.\n' >&2
  exit 1
}
case "$strCheckoutTagged" in
  *"$strCanonicalSuffix") strCheckout="${strCheckoutTagged%"$strCanonicalSuffix"}" ;;
  *) printf 'Checkout path could not be captured losslessly.\n' >&2; exit 1 ;;
esac
case "$strCheckout" in
  *$'\n'*|*$'\r'*) printf 'Checkout path contains an unsupported line break.\n' >&2; exit 1 ;;
esac
strSelectedBase="${SUPPLY_FREEZE_TEMP_BASE:-${TMPDIR:-/tmp}}"
case "$strSelectedBase" in
  /*) ;;
  *) printf 'Temporary base must be an absolute existing directory.\n' >&2; exit 1 ;;
esac
strExternalBaseTagged="$(cd -P -- "$strSelectedBase" 2>/dev/null && pwd -P && printf '.')" || {
  printf 'Temporary base must be an accessible existing directory.\n' >&2
  exit 1
}
case "$strExternalBaseTagged" in
  *"$strCanonicalSuffix") strExternalBase="${strExternalBaseTagged%"$strCanonicalSuffix"}" ;;
  *) printf 'Temporary base could not be captured losslessly.\n' >&2; exit 1 ;;
esac
case "$strExternalBase" in
  *$'\n'*|*$'\r'*) printf 'Temporary base contains an unsupported line break.\n' >&2; exit 1 ;;
esac
strCheckoutPrefix="${strCheckout%/}/"
case "$strExternalBase/" in
  "$strCheckoutPrefix"*) printf 'Temporary base must be outside the checkout.\n' >&2; exit 1 ;;
esac
strUid="$(id -u)"
strAt="$strExternalBase"
while :; do
  strStat="$(stat -Lc '%u %a' -- "$strAt")" || {
    printf 'Temporary base ancestry could not be inspected.\n' >&2
    exit 1
  }
  read -r strOwner strMode <<< "$strStat"
  intMode=$((8#$strMode))
  if { [ "$strOwner" != 0 ] && [ "$strOwner" != "$strUid" ]; } \
    || { (( (intMode & 0022) != 0 )) && (( (intMode & 01000) == 0 )); }; then
    printf 'Temporary base has an unsafe physical ancestor.\n' >&2
    exit 1
  fi
  [ "$strAt" = / ] && break
  strAt="${strAt%/*}"
  [ -n "$strAt" ] || strAt=/
done
umask 0022
strTools="$(mktemp -d "$strExternalBase/supply-freeze-tools.XXXXXXXXXX")"
curl -fsSLo "$strTools/node.tar.xz" \
  https://nodejs.org/dist/v24.18.1/node-v24.18.1-linux-x64.tar.xz
printf '%s  %s\n' \
  d6c664df3f3f61458e8c277585571328522d705166723a7c7823a9253a4d15a0 \
  "$strTools/node.tar.xz" | sha256sum -c -
mkdir "$strTools/node"
tar -xJf "$strTools/node.tar.xz" -C "$strTools/node" --strip-components=1
strNode="$strTools/node/bin/node"
strNpm="$strTools/node/bin/npm"
printf '%s  %s\n' "$strExpectedRecorder" \
  .github/workflows/Get-SupplyFreezeDigest.mjs | sha256sum -c -
# Preparation only: installs locked dependencies, with lifecycle scripts disabled.
# Run from a clean environment; user/global workspace or install settings can refuse.
env -u NPM_CONFIG_WORKSPACE -u npm_config_workspace \
  "$strNode" "$strNpm" --prefix .github/workflows ci \
  --ignore-scripts --no-audit --no-fund --workspaces=false
# The caller creates a fresh mode-0700 directory; do not reuse a populated one.
strCache="$(mktemp -d "$strExternalBase/supply-freeze-cache.XXXXXXXXXX")"
strOutput="$(mktemp "$strExternalBase/supply-freeze-observation.XXXXXXXXXX")"
env -u NODE_OPTIONS -u NODE_COMPILE_CACHE -u NODE_V8_COVERAGE \
  -u NODE_REDIRECT_WARNINGS -u NODE_DEBUG -u NODE_DEBUG_NATIVE \
  NODE_DISABLE_COMPILE_CACHE=1 "$strNode" .github/workflows/Get-SupplyFreezeDigest.mjs \
  --json --any-toolchain --no-audit "--cache-directory=$strCache" > "$strOutput"
"$strNode" --input-type=module - "$strOutput" <<'NODE'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const result = JSON.parse(readFileSync(process.argv[2]));
const observation = result.currentObservation;
assert.equal(observation.complete, false);
assert.deepEqual(observation.incompleteBecause, [
  'guards bypassed with --any-toolchain',
  'advisory posture not recorded (--no-audit)',
]);
assert.equal(observation.auditSha256, null);
assert.equal(observation.auditCounts, null);
assert.equal(observation.auditPackages, null);
assert.deepEqual(observation.auditEnvironmentScrubbed, []);
assert.equal(observation.npmProcesses.some((item) => item.operation === 'audit'), false);
console.log('Incomplete current observation; comparison guards bypassed and audit omitted.');
NODE
printf 'Observation saved outside the repository: %s\n' "$strOutput"
```

The emitted JSON reports the actual `matchesReviewedManifest` and `treeSatisfiesLockfile` values. A manifest mismatch leaves `provenance.verifiedCurrentBytes` empty. An exit 0 from this diagnostic does not approve current supplies, establish a complete freeze, or renew historical advisory authorization. Use the current locked-install and parser-integrity checks for routine validation.

For an optional **strict observation with historical manifest bytes**, prepare a separate trusted installation with independently verified bytes that match the historical `reviewedWorkingBytes` assertions. This is a new Linux observation; it does not reproduce the historical Windows installation. Do not replace current manifests with baseline Git blobs from the separate provenance procedure and assume that this recreates the historical installed tree. Every strict toolchain, configuration, installed-tree, cache, live-audit and consistency guard must also pass. Reuse the verified `strNode`, checked external base and caller startup protocol from above. Run the following invocation only for that separately prepared installation. It creates a fresh cache and output file; it is not an automatic continuation of the current-install recipe.

```bash
strCache="$(mktemp -d "$strExternalBase/supply-freeze-cache.XXXXXXXXXX")"
strOutput="$(mktemp "$strExternalBase/supply-freeze-observation.XXXXXXXXXX")"
env -u NODE_OPTIONS -u NODE_COMPILE_CACHE -u NODE_V8_COVERAGE \
  -u NODE_REDIRECT_WARNINGS -u NODE_DEBUG -u NODE_DEBUG_NATIVE \
  NODE_DISABLE_COMPILE_CACHE=1 "$strNode" .github/workflows/Get-SupplyFreezeDigest.mjs \
  --json "--cache-directory=$strCache" > "$strOutput"
```

With changed current manifests and otherwise admitted inputs, this strict invocation returns exit 4 and leaves the output file empty. Adding only `--no-audit` has the same manifest refusal. Do not parse that empty file as an observation. With all strict guards satisfied, the emitted record has `currentObservation.complete: true`; it still does not verify historical producer, installed-tree recipe, original audit or policy assertions. Historical baseline Git verification remains the separate procedure below.

The recorder's external cache directory must be absolute, canonical, empty, owned by the recording UID, and mode `0700`. Symlink cache aliases and repository/toolchain overlap refuse. Before npm starts, the recorder reads at most 4 MiB of `/proc/self/mountinfo` data with at most 16,384 entries and maps the cache, both repository identities, the Node distribution, and protected descendant mounts to filesystem device/root coordinates. The parser accepts canonical nonnegative mount and parent IDs because supported Linux kernels can allocate mount ID `0` and can report parent ID `0`; unsafe integers, duplicate IDs, and parent cycles still refuse. See the [mount namespace format](https://man7.org/linux/man-pages/man7/mount_namespaces.7.html), the [Linux v6.6 mount-ID allocation](https://github.com/torvalds/linux/blob/v6.6/fs/namespace.c#L119-L126), and the [Linux v6.6 ID allocator](https://github.com/torvalds/linux/blob/v6.6/include/linux/idr.h#L237-L252). A bind-mount alias, malformed or oversized mount table, relevant stacked mount, or hidden/ambiguous relevant mapping refuses. This guard covers the stable mount namespace visible to the process; the caller exclusions above remain for concurrent remounts and opaque storage-provider aliases. Both the measured checkout and the physical recorder source repository are excluded, including diagnostic invocation through a script alias. Ancestors must be owned by root or the recording UID; writable ancestors require the sticky bit. The caller must prevent same-UID interference during the run. The complete initial installed-tree fold and its root, special-entry, and link checks run before the first npm subprocess; both installed-tree folds refuse special entries unconditionally. npm cache and logs are forced beneath that directory before every npm subprocess, including version and configuration probes; timing and update notification are disabled. Ambient repository-local cache/log paths cannot override these flags. Each npm child also removes all six Node startup variables listed above and forces `NODE_DISABLE_COMPILE_CACHE=1`; warnings remain visible as fixed categories and decoded-character lengths, while arbitrary child stderr text is withheld from public recorder diagnostics. Each audit receives a fresh environment that removes every case-insensitive registry alias and binds the already-checked value as canonical `NPM_CONFIG_REGISTRY`; npm's environment precedence keeps that value above project, user, and global configuration without publishing it in the process argument vector. Wrapper failures name only a fixed allowlisted operation and withhold all arguments. Strict `npm ls` problem diagnostics expose only safe native status plus fixed `missing`, `invalid`, `extraneous`, and `other` counts; package identifiers, versions, paths, unknown kinds, and other problem payload text are withheld. Observable active compile-cache, coverage, warning-redirection, or Node debug settings refuse with exit 2 before npm, but this check cannot undo runtime effects before module entry. Strict mode also refuses when `NODE_OPTIONS` is present, including an empty value; `--any-toolchain` bypasses that observable hygiene check and marks the output as not a freeze record. The caller protocol above remains mandatory in every mode because pre-entry code can erase the variable before this check. Empty values of the five output/debug variables are inactive; compile caching is inactive when its disable flag is `1`. No existing directory permissions are changed. npm's private log files can still contain sensitive data; retain and inspect that caller-owned external directory accordingly.

## Verify historical Git provenance separately

Choose one of the two procedures below. **Acquire and verify** explicitly prepares or repairs the historical inputs and then verifies them. **Verify offline** reuses complete local inputs without network access. A present commit does not prove that its blobs are present in a partial clone. Neither procedure changes the historical assertions.

### Acquire and verify

From the expected PS clone, run the complete block below with the verified `strNode` from above. Acquisition writes the Git object database before the read-only verification interval. The first Git command resolves the effective URL without contacting the remote and refuses when configuration would rewrite the canonical literal; see [`git ls-remote --get-url`](https://git-scm.com/docs/git-ls-remote#Documentation/git-ls-remote.txt---get-url). Keep repository, included, global, and system Git configuration unchanged from that check through the fetch. Concurrent same-UID configuration changes remain a caller exclusion. This check does not disable authentication, proxy, helper, redirect, or other transport behavior. Acquisition then refetches the exact historical commit from the canonical explicit URL with `--no-tags --refetch` and no filter, including when the commit already exists. Do not replace the URL with a configured filtered remote. Each `&&` stops the block after a failed or mismatched URL check or a failed acquisition, before the verifier or its success marker can run. A failed fetch returns its native nonzero status, even when older local objects are complete. After successful acquisition, the verifier's native status is the block's status. There is no automatic local object probe or conditional-fetch interface.

```bash
strCanonicalRemote='https://github.com/franklesniak/PSStyleGuide.git'
strEffectiveRemote=$(git ls-remote --get-url "$strCanonicalRemote") && \
test "$strEffectiveRemote" = "$strCanonicalRemote" && \
git fetch --no-tags --refetch "$strCanonicalRemote" \
  4346310e7deebffb4159c75e30d9546263dfd649 && \
env -u NODE_OPTIONS -u NODE_COMPILE_CACHE -u NODE_V8_COVERAGE \
  -u NODE_REDIRECT_WARNINGS -u NODE_DEBUG -u NODE_DEBUG_NATIVE \
  NODE_DISABLE_COMPILE_CACHE=1 \
  GIT_NO_LAZY_FETCH=1 GIT_OPTIONAL_LOCKS=0 \
  GIT_NO_REPLACE_OBJECTS=1 "$strNode" --input-type=module <<'NODE'
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { execFileSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
const freeze = JSON.parse(readFileSync('.github/workflows/historical-supply-profile.json')).supplyFreeze;
assert.equal(freeze.reviewedCommit, '4346310e7deebffb4159c75e30d9546263dfd649');
assert.equal(typeof process.env.PATH, 'string');
const gitEnvironment = {
  PATH: process.env.PATH,
  LC_ALL: 'C',
  GIT_NO_LAZY_FETCH: '1',
  GIT_NO_REPLACE_OBJECTS: '1',
  GIT_OPTIONAL_LOCKS: '0',
  GIT_CONFIG_NOSYSTEM: '1',
  GIT_CONFIG_SYSTEM: '/dev/null',
  GIT_CONFIG_GLOBAL: '/dev/null',
  GIT_TRACE2: '0',
  GIT_TRACE2_EVENT: '0',
  GIT_TRACE2_PERF: '0',
};
const git = (...args) => execFileSync('git', ['--no-replace-objects', ...args],
  { encoding: 'buffer', maxBuffer: 1024 * 1024, stdio: ['ignore', 'pipe', 'pipe'],
    env: gitEnvironment });
assert.equal(git('cat-file', '-t', freeze.reviewedCommit).toString().trim(), 'commit');
for (const [key, path, blob] of [
  ['packageJson', '.github/workflows/package.json', '923106fc4ee5508b7a03930b3d8b774db9fcd009'],
  ['packageLockJson', '.github/workflows/package-lock.json', '7e96fd1fd41765ba31488762f60c2f74ba17d3a8'],
]) {
  const expected = freeze.baseline[key];
  assert.equal(expected.blob, blob);
  assert.equal(git('rev-parse', `${freeze.reviewedCommit}:${path}`).toString().trim(), blob);
  const bytes = git('cat-file', 'blob', blob);
  assert.equal(bytes.length, expected.length);
  assert.equal(createHash('sha256').update(bytes).digest('hex'), expected.sha256);
}
console.log('Historical packageJson and packageLockJson blob, path, length, and SHA-256 verification completed.');
NODE
```

### Verify offline

If all required objects are already local, use this independent block directly; no acquisition is required on each reverification. Missing objects refuse without lazy downloads. The verifier payload is identical to the acquisition recipe's payload; the focused test rejects drift between them.

The following independent procedure uses the verified `strNode` from above and a trusted Git executable on PATH. Every Git child receives a closed environment containing only that trusted PATH, the `C` locale, the fixed no-lazy-fetch/no-replacement/no-optional-lock settings, disabled system/global configuration, and disabled Trace2 targets. This prevents inherited object-routing or trace destinations from writing outside the measured repository during verification. Missing objects, a failed native command, an unexpected commit/path blob, or any length/hash mismatch terminate without a successful verification message. Only after both baseline objects pass does it print one fixed all-input verification marker. It hashes raw stdout buffers, never a shell text pipeline or checkout conversion. It does not install, fetch, or update an index.

The pinned [Node 24.18.1 environment-variable reference](https://nodejs.org/download/release/v24.18.1/docs/api/cli.html#environment-variables) and [module compile-cache reference](https://nodejs.org/download/release/v24.18.1/docs/api/module.html#module-compile-cache) describe these startup output controls. The [Linux kernel mountinfo reference](https://www.kernel.org/doc/html/latest/filesystems/proc.html#proc-pid-mountinfo-information-about-mounts) defines the device, filesystem-root, mount-point, and parent fields; the [`proc_pid_mountinfo(5)` reference](https://man7.org/linux/man-pages/man5/proc_pid_mountinfo.5.html) describes stacked mounts and hidden paths. The [Git environment-variable reference](https://git-scm.com/docs/git#_environment_variables) and [Trace2 target reference](https://git-scm.com/docs/api-trace2) define the Git controls. The [npm configuration reference](https://docs.npmjs.com/cli/v11/using-npm/config/) defines the separate cache, logs-dir, and timing settings. The pinned [npm 11.16.0 audit exit-code implementation](https://github.com/npm/cli/blob/v11.16.0/node_modules/npm-audit-report/lib/exit-code.js) returns 0 or 1; valid-looking stdout does not authorize another native outcome.

```bash
env -u NODE_OPTIONS -u NODE_COMPILE_CACHE -u NODE_V8_COVERAGE \
  -u NODE_REDIRECT_WARNINGS -u NODE_DEBUG -u NODE_DEBUG_NATIVE \
  NODE_DISABLE_COMPILE_CACHE=1 \
  GIT_NO_LAZY_FETCH=1 GIT_OPTIONAL_LOCKS=0 \
  GIT_NO_REPLACE_OBJECTS=1 "$strNode" --input-type=module <<'NODE'
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { execFileSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
const freeze = JSON.parse(readFileSync('.github/workflows/historical-supply-profile.json')).supplyFreeze;
assert.equal(freeze.reviewedCommit, '4346310e7deebffb4159c75e30d9546263dfd649');
assert.equal(typeof process.env.PATH, 'string');
const gitEnvironment = {
  PATH: process.env.PATH,
  LC_ALL: 'C',
  GIT_NO_LAZY_FETCH: '1',
  GIT_NO_REPLACE_OBJECTS: '1',
  GIT_OPTIONAL_LOCKS: '0',
  GIT_CONFIG_NOSYSTEM: '1',
  GIT_CONFIG_SYSTEM: '/dev/null',
  GIT_CONFIG_GLOBAL: '/dev/null',
  GIT_TRACE2: '0',
  GIT_TRACE2_EVENT: '0',
  GIT_TRACE2_PERF: '0',
};
const git = (...args) => execFileSync('git', ['--no-replace-objects', ...args],
  { encoding: 'buffer', maxBuffer: 1024 * 1024, stdio: ['ignore', 'pipe', 'pipe'],
    env: gitEnvironment });
assert.equal(git('cat-file', '-t', freeze.reviewedCommit).toString().trim(), 'commit');
for (const [key, path, blob] of [
  ['packageJson', '.github/workflows/package.json', '923106fc4ee5508b7a03930b3d8b774db9fcd009'],
  ['packageLockJson', '.github/workflows/package-lock.json', '7e96fd1fd41765ba31488762f60c2f74ba17d3a8'],
]) {
  const expected = freeze.baseline[key];
  assert.equal(expected.blob, blob);
  assert.equal(git('rev-parse', `${freeze.reviewedCommit}:${path}`).toString().trim(), blob);
  const bytes = git('cat-file', 'blob', blob);
  assert.equal(bytes.length, expected.length);
  assert.equal(createHash('sha256').update(bytes).digest('hex'), expected.sha256);
}
console.log('Historical packageJson and packageLockJson blob, path, length, and SHA-256 verification completed.');
NODE
```

This verifies baseline consistency and commit/path membership. It does not verify producer signatures, historical installed-tree recipes, original audit bytes, or policy authorization. [Decision 0002](https://github.com/franklesniak/PSStyleGuide/blob/main/docs/decisions/0002-accept-unverifiable-baseline-provenance.md) retains the offline validator's Git-free scope; this manual procedure changes the former blanket statement that no verification is available.

## Invocation and refusal contract

Arguments are `--json`, `--no-audit`, `--any-toolchain`, and one required `--cache-directory=<path>`. There are no positional arguments or `--help` option. Unknown arguments refuse without publishing any token bytes; the diagnostic gives each unsupported token's original argv position and Unicode code-point length plus the fixed supported list. `--json` is required for complete field consumption; the default text format is a summary of the current observation and explicitly states that historical assertions need separate verification.

| Exit | Meaning |
| --- | --- |
| 0 | A complete or explicitly incomplete observation was emitted. Check `currentObservation.complete`; status alone is insufficient. |
| 2 | Unsupported invocation, observable active startup-output/debug environment, host, toolchain (including failed Node-distribution resolution), npm identity (including the unconditional npm-tree digest/census), special npm-installation entry, subprocess launch failure, or bounded npm-version response overflow. |
| 3 | Initial script resolution/read/type failure, or script, manifest, or contract change during measurement. |
| 4 | Missing, unreadable, or invalid-UTF-8 current manifest; also an unreviewed current manifest in strict mode. |
| 5 | Malformed/inconsistent, invalid-UTF-8, or over-limit audit response, or a launched audit process with native status outside 0/1 or a signal. Subprocess launch failure remains exit 2. |
| 6 | Unreviewed npm install/transport configuration, including an invalid-UTF-8 or over-limit configuration response. |
| 7 | Missing, invalid, redirected, or incomplete installed tree, including an invalid-UTF-8 or over-limit npm-ls response. |
| 8 | Unreviewed process umask. |
| 9 | Unreviewed advisory registry, including an over-limit registry response. |
| 10 | During-run tree, npm, or watched-path consistency failure. npm-distribution consistency failures can use 2. |
| 11 | Special entry, escaping link, or unresolved link in the installed tree. Special-entry and link-containment refusals are never bypassed by `--any-toolchain`. |
| 12 | Undecodable filename. |
| 13 | Nonregular project npm configuration. |
| 14 | Unsafe installed-entry ownership, hard links, non-owner write bits, or special mode bits. |
| 15 | Nonregular or multiply writable manifest/configuration input, including non-owner write bits or an unsafe repository-internal containing directory. |
| 16 | Missing, repeated, unsafe, nonprivate, populated, overlapping, mount-aliased, or mount-topology-unverifiable external cache directory. Never bypassed. |
| 17 | Initial P1 contract missing, unreadable, nonregular, multiply writable, non-owner writable, invalid UTF-8, malformed, or different from the reviewed assertion tuple. Never bypassed. |

The immutable upstream method gives the original per-guard diagnostic-bypass distinctions for exits 2–15. This method's explicit tighter overrides apply: installed-tree special entries and escaping/unresolved links, npm-installation identity/link/special checks, cache safety, contract validation, exact UTF-8 decoding and bounded-response enforcement for semantic npm stdout, input UTF-8 validation, repository-internal input-directory admission, and non-owner write-mode checks are unconditional. The strict comparison against the reviewed current-manifest constants remains bypassable for a diagnostic record. Every refusal emits no JSON record. The internal directory guard stops at the repository root; the external parent-of-checkout, same-UID, privileged, concurrent-remount, opaque-storage-alias, and non-POSIX ACL exclusions above remain. A sequential userspace walk is not an atomic filesystem snapshot; the two content folds and inode/change-time sweep have the upstream timestamp-granularity and concurrent-write limitations. The new contract snapshot has the same sequential-read limitation.

## Validation and scope

Run the tests under the pinned Node distribution with the same startup protocol:

```bash
env -u NODE_OPTIONS -u NODE_COMPILE_CACHE -u NODE_V8_COVERAGE \
  -u NODE_REDIRECT_WARNINGS -u NODE_DEBUG -u NODE_DEBUG_NATIVE \
  NODE_DISABLE_COMPILE_CACHE=1 \
  "$strNode" --test .github/workflows/Get-SupplyFreezeDigest.test.mjs
```

The current Linux property test first requires the unmodified recorder to refuse current manifests with status 4 and empty stdout. It then changes only four manifest identity literals in a private synthetic recorder copy so later property cases can reach their guards. Successful property observations use `--no-audit` and require `currentObservation.complete: false`, explicit null audit fields, no audit process, successful npm-ls outcomes, real installed bytes, real mountinfo data, and unchanged checkout bytes. These synthetic controls do not prove historical installed-byte identity or policy acceptance. Audit response and native-result behavior are checked by controlled production-adapter fixtures. The deliberately wrong-registry process case enables the audit branch but refuses before an audit starts. Windows tests execute the unsupported-host refusal.

AUDIT-WHOLE-PROCESS adds a separate Linux/x64 complete-module process control. It copies the qualified Node/npm layout, proves that modified npm is refused under the original npm pins, and then binds only four manifest identities and two npm identities in a private recorder. The copied npm CLI returns a fixed nonempty audit response with native status 1; version, configuration, registry and npm-ls operations still use real npm. An exact command allowlist prevents malformed audit arguments from reaching a live service. Strict mode must return recorder status 0, the independently specified digest/count/package summary, one successful advisory-result audit process, unchanged protected fingerprints and no private response names. Two complete-module mutations prove that skipping audit or dropping its published fields fails the same semantic oracle. AUDIT-WHOLE-PROCESS-PINS checks independent original identities, zero/duplicate declarations, numeric count validation and inverse replacement. Each recorder invocation has a 60-second timeout and a 16 MiB output bound. Here, `complete: true` describes a synthetic strict observation with controlled audit bytes; it is not a live registry observation, historical reproduction or policy acceptance. The existing broad property successes remain incomplete no-audit observations.

CACHE-MOUNT-TOPOLOGY uses production parsing and coordinate functions to cover canonical zero IDs, ordinary external paths, cache-ancestor and protected-ancestor bind aliases, protected descendant mounts, unrelated filesystems, encoded paths, and stacked or hidden topology. It bounds indexed operations for an accepted parent chain and proves that rebuilding the topology index per descendant defeats the bound; focused mutations also prove the descendant and overlap decisions are causal. CACHE-MOUNTINFO-READ drives the production bounded reader through finite reads, read/open/close failure, invalid UTF-8, overflow, and single-close behavior without creating a mount or requiring privileges. CACHE-MOUNT-GUARD-CALL executes the complete recorder with a forced alias and a forced coordinate error, proves strict and diagnostic modes use the topology refusal before any npm launch, and proves removing or moving the production decision loses the required exit or diagnostic. Production audit-adapter fixtures exercise accepted 0/1 outcomes and refusal of status 2, signal termination, spawn error, and non-JSON failure; AUDIT-LAUNCH-FAILURE executes the production npm adapter in a child process and observes actual native exit 2 for an audit launch error before adapter classification. ARGUMENT-PRIVACY executes the complete recorder and verifies original argv positions and lengths without token disclosure, including a cache argument before the unsupported tokens. FILESYSTEM-DIAGNOSTIC-PRIVACY exercises the production errno formatter, a nonregular project `.npmrc`, and a missing adjacent npm launcher in a secret-bearing disposable path; diagnostics retain only fixed roles and safe categories. DESCRIPTOR-FAILURE executes the production reader with bounded injected open/fstat/read/close outcomes for manifest exit 4, during-run exit 3, and initial-contract exit 17; it also verifies a single close attempt, first-failure preservation, and unchanged intentional symlink/type/ownership/mode refusals. INITIAL-SELF-SNAPSHOT exercises production resolution/refusal wiring and the actual nonblocking descriptor reader, including a Linux FIFO, while preserving the first-observation position and script exit 3. INPUT-DIRECTORY-CONTROL verifies root/current-UID ownership, protective sticky internal ancestors, strict direct-workflow-directory permissions, fixed diagnostics, and whole-process no-record refusals. JSON-RESPONSE-PRIVACY executes the production shared parsers and audit shape/normalization adapters, verifying fixed categories and response lengths without parser excerpts, duplicate keys, endpoint fields, or contract content. RECURSIVE-COMPARISON-REFUSAL executes the unchanged production canonicalizer, the two owning-domain translators, and both strict configuration call sites; it covers deep array/object comparison, the recursive diagnostic formatter through a controlled getter fixture, shallow and extra-field controls, and strict/diagnostic whole-process contract refusals at exit 17. The getter is synthetic branch evidence, not a claim that authenticated npm emits a nested configuration value. UTF8-INPUT and whole-process manifest/contract cases verify valid Unicode and unconditional invalid-byte refusal. NPM-STDOUT-UTF8 drives the production npm adapter with valid, empty, invalid, missing, launch-failure, signal, and bounded-response-overflow outcomes across the owning phase exits; semantic stdout uses the supplied phase exit while partial stderr on failure retains its fixed category and character count. NPM-REGISTRY-TRANSPORT executes the production audit-call construction in strict and diagnostic modes, verifies case-insensitive alias removal and one canonical checked child setting, proves the registry is absent from argv, and exercises both wrapper diagnostics with fake private arguments. NODE-DISTRIBUTION-RESOLUTION, the production-fold fixture, and a Linux instrumented-copy process case exercise all three observation formulas, including the npm fold inside its general scan caller; injected native failures reach fixed exit 2 without a path or stack. AUDIT-PUBLIC-SUMMARY executes production normalization, canonicalization, fixed summary construction, and the text row renderer; raw package/`via` changes move the published normalized digest but never enter JSON or text display, absent/null advisory URLs remain compatible, and present non-string URLs reach the fixed normalization refusal. TREE-CHECK-PRIVACY drives production npm-ls validation categories with private path/name sentinels. LS-PROBLEM-PRIVACY verifies fixed categories with fake problem-version and path payloads; a whole-process case removes a transitive dependency in a disposable fake-path checkout and verifies exit 7, fixed counts, and no raw npm problem text. NODE-CHILD-ENV and whole-process fake debug settings verify child scrubbing and fixed startup refusal without retaining raw debug output. NPM-VERSION-PRIVACY verifies the production projection. A disposable copied npm installation with modified bytes now proves that `--any-toolchain` refuses before its controlled child marker; its observed private fold is admitted only in a separate test fixture to preserve the earlier first-child FIFO-order property. URL-PRIVACY verifies the production redactor, exact reviewed-registry exception, top-level initialization order, a strict whole-process registry refusal, and fixed custom-scheme handling. NPM-LINK-CONTAINMENT executes the production npm fold over a contained chain, a direct escape, an outside hop that returns inside, and a dangling target; its process-exit stub observes refusal 2 for the negative cases, while direct resolver cases also cover hop exhaustion, invalid UTF-8, and non-owner write modes. The same production-fold fixture verifies that a FIFO receives the fixed special-entry refusal without exposing its name; this is branch coverage, not a claim that a special-file payload was executed. A package-manifest FIFO in the complete Linux fixture proves strict and bypassed exit 11 before npm can open it, and the shared refusal is applied after both folds. Removing either npm enforcement branch or an installed-tree special refusal makes its focused expectation fail. HISTORICAL-ACQUISITION executes the exact authored shell recipes with a bounded Git transport fixture: real `insteadOf` expansion, effective-URL mismatch, a canonical-looking preflight that exits nonzero, missing commit, present commit with missing blobs, failed acquisition with complete old inputs, successful acquisition, and independent offline verification. It checks the exact canonical URL, pin, no-filter refetch arguments, native statuses, no-lazy Git environment, and identical verifier payloads; changing either acquisition connector or the effective-URL comparison makes its failure expectation fail. HISTORICAL-VERIFICATION executes the authored offline JavaScript block with explicit Node startup controls and a closed per-Git-child environment; inherited trace destinations, config-defined Trace2 targets, and object redirections have no effect, normal completion emits one marker, while a late second-blob length or hash mismatch and an injected later native Git failure emit none. The whole-process Linux fixture also proves that `--any-toolchain` cannot bypass installed-tree containment and that non-owner write bits refuse across manifests, the contract, project configuration, installed files/directories/root, and the npm fold. Production-function fixtures prove bounded control flow; the Linux process cases prove no-record refusals. The synthetic Linux startup-scrub success case starts with polluted parent startup settings, applies the documented launch protocol, reads the actual stable mount namespace before npm, and checks an incomplete no-audit observation, absent runtime output targets, and unchanged checkout bytes. Synthetic mount tables prove mapping decisions without claiming a privileged mount mutation. Injected descriptor and executable-resolution failures are not claims of physical filesystem fault injection or an atomic snapshot. A platform-specific skipped case is not a passing runtime cell.

For the read-only proof, capture before and after hashes and sizes of the manifest, lockfile, complete contract, and all four generated outputs; a deterministic digest and census of **every** installed-tree entry including ignored files; raw Git porcelain; and the raw staged-path set. Run `git status` with `GIT_OPTIONAL_LOCKS=0`. Keep the transcript, output, and snapshots outside the repository. All pairs must match. Record the recorder's exact Git blob and SHA-256, Node/npm identity, source commit, and observation digest in the permanent candidate handoff.

### Current common sync-back

[Issue 204](https://github.com/franklesniak/PSStyleGuide/issues/204) adapts the common corrections from Terraform commit `855580f008c8a27bc42f2cce426fc0d7459be9f5` to PS baseline `5a6f22f10dd244e5d4f0b0b9448ccaeeb18daaf0`. The [pinned comparison](https://github.com/franklesniak/PSStyleGuide/issues/159#issuecomment-5769973474) identifies the exact role blobs, all noncommon intervals, and the repository-specific identity, schema, history, provenance-object, and document-role differences. The current recorder transfers the bounded mount guard and its causal fixtures; the method and tests now state native launch exit 2 and nullable incomplete outcomes. Review repairs accept the documented zero mount IDs, precompute bounded topology relationships, classify coordinate failures as topology refusals, and refuse configured rewrites of the canonical acquisition URL. The historical acquisition recipe still uses the canonical explicit URL and no-filter refetch, gates its own verifier on native preflight and fetch success, and retains independent offline verification. These common parser, acquisition, and validation additions require reciprocal Terraform assessment in Task 152; they are not permanent repository-specific exceptions or a claim of full convergence. Neither recipe runs Terraform's archived recorder or changes PS's historical objects or advisory assertions. The candidate validation record must bind the exact final bytes and current 16-row matrix. Landing and a later reciprocal comparison remain separate requirements; this method does not assert their completion.

### Original-port comparison (historical)

The matrix and original follow-up allocation below retain the original port's comparison context; they do not classify the current sync-back or grant permanent exceptions. The unchanged cycle-3 foundation and its complete role map remain established by the [permanent closure](https://github.com/franklesniak/PSStyleGuide/issues/159#issuecomment-5751908399) and [full reciprocal evidence](https://github.com/franklesniak/TerraformStyleGuide/issues/31#issuecomment-5751829095). This recorder does not reopen those workflow or generator implementations. The original source was Terraform commit `aae05282b57f093cec8b63e59138db72c982f10e`; the original destination was the PS candidate based on `986a78cfad02abe9698ee258735d8451abeb9249`.

| Row | Status | Normative/implementation locator, observed behavior, and applicability proof |
| --- | --- | --- |
| GF-PARAMETERS | Intentional difference | This method's invocation contract; recorder argument/cache validation. Retains upstream diagnostic flags; adds one external housekeeping directory. Cache refusal cases apply even with bypass. Audit registry binding uses a child environment rather than a command-line argument. |
| GF-DESTINATION | Intentional difference | Recorder `strWorkflowDirectory` and `validateCacheDirectory`; source roots remain fixed, output is stdout, external npm effects are explicitly bounded. No caller-controlled repository destination. |
| GF-CONTENT | Intentional difference | Field-provenance table and `objOutput`; unchanged P1 assertions coexist with distinct Linux observations. Contract drift refuses and skipped audits retain an explicit null/empty envelope. Child stderr, unsupported argv, filesystem locations/names, malformed JSON, and npm-tree failures expose only fixed roles/categories/counts/lengths. Raw npm version labels remain only in the equality check, and unreviewed URL authorities/details are withheld from public fields and diagnostics. Raw audit package and `via` strings remain inputs to the published normalized digest, while public `auditPackages` is a fixed numeric summary; schema is not migrated to T1. |
| GF-SERIALIZATION | Same applicable behavior | Upstream `canonicalize`, `hashField`, and JSON renderer; BOM-less UTF-8 with final LF, byte-based manifest/tree folds, same installed/advisory recipes. Historical P1 digests are not equated. |
| GF-WRITE | Inapplicable | No generated-file writer, candidate publication, flush, replacement, or move is added. Child housekeeping is covered by GF-NODE-LOCK, not a generator transaction. |
| GF-FAILURE | Intentional difference | Upstream refusals plus cache 16 and assertion 17; initial self-snapshot and later open/fstat/read/close failures retain caller-specific exits, audit native failures are tightened, observable unsafe startup/debug settings refuse 2, input JSON and semantic npm stdout reject invalid UTF-8 at their owning phase, bounded npm response overflow refuses at its owning phase, present non-null non-string advisory URLs reach the fixed audit-normalization refusal, and project-tree special entries, escaping/unresolved links, or npm-installation special entries remain refusals under `--any-toolchain` (installed tree exit 11, npm installation exit 2). Focused adapters prove controlled refusal outcomes; Linux whole-process cases prove no-record refusals. No rollback or atomic snapshot claim. |
| GF-HOSTS | Intentional difference | Both recorders require Linux/x64 Node24.18.1/npm11.16.0 and POSIX metadata. HOST proves native Windows refusal. The port makes caller startup isolation explicit and isolates npm children; NODE-CHILD-ENV and polluted-launch fixtures cover this addition. Generator PowerShell cells are unchanged and inapplicable to this JavaScript capability. |
| GF-VERSION | Inapplicable | No PowerShell authoring/version marker changes. Exact recorder blob and SHA-256 identify this JavaScript tool. |
| GF-NODE-LOCK | Intentional difference | Existing P1 manifests, historical Windows producer, and unchanged lock. Current Linux/npm authentication is required in every mode; external cache/log routing, caller/child runtime-output and debug isolation, repository-internal input-directory admission, a complete project-tree fold before npm, unconditional project-tree special/link refusal, npm-installation identity/link/special refusal, and non-owner write-mode refusal are strengthened. The setup establishes umask `0022` after nonmutating base checks and before its first artifact. The original port's strict live success, bounded setup cases, and full read-only snapshots proved effects on their named historical inputs. The current synthetic no-audit property cases have the separate limits stated in Validation and scope. |
| GF-YAML | Inapplicable | Recorder uses built-in JSON parsing and upstream duplicate-key checks; it does not parse workflows or change yaml, its contract, or its installed payload. |
| GF-ACTION-PINS | Inapplicable | No action, workflow, or reviewed action manifest changes. |
| GF-ACTION-INPUTS | Inapplicable | No authored action input or action-default changes. |
| GF-GIT | Intentional difference | Separate raw-byte historical verification above; no internal Git. Missing/mismatched objects refuse. No push, refspec, lease, ancestry mutation, or raw path-set verifier change. |
| GF-GRAPH | Inapplicable | Manual capability only; no workflow trigger, permissions, needs, output graph, or writer integration. |
| GF-CREDENTIALS | Same applicable restriction | No GitHub token or push credential is requested. Upstream public-registry/transport checks remain; the checked audit registry is absent from argv, case-insensitive child aliases are replaced by one canonical setting, and wrapper diagnostics publish only fixed operation labels. Unsupported argv, filesystem paths/names, malformed JSON, npm-tree diagnostics, public npm-version labels, unreviewed URL authorities/details, and successful audit display publish no raw response/path/package strings, while private npm logs and same-UID or privileged process inspection remain sensitive. Cache authority grants no repository write authority. |
| GF-EVIDENCE | Intentional difference | Focused production-function and whole-recorder tests cover argument and filesystem-diagnostic privacy, initial self-snapshot and descriptor failure mapping, internal directory control, JSON and semantic-stdout UTF-8/size response privacy, advisory URL typing, fixed audit summaries, unconditional npm identity, pre-child special refusal, link containment, non-owner write modes, Node debug isolation, npm version/URL projection, npm-tree diagnostic privacy, closed Git-child environments, and setup order; retained mutation probes, the historical verification procedure, and full before/after snapshots bind the claims. No temporary workflow or review/merge is part of this implementation task. |

Issue 158 remains nonblocking for issues 147 and 152. There is no new dependency edge, advisory extension, protected instruction change, or workflow integration. Task 134 must explicitly assess the D1-D5 port differences and the later review repairs, including contract/descriptor refusal classification, recursive contract and strict-configuration comparison refusal, the nonblocking initial self-snapshot, structured npm diagnostics, skipped-audit field presence, setup prerequisites and external-base/early-umask handling, repository-internal input-directory admission, npm-installation and unconditional installed-tree symlink containment, complete unsupported-token and filesystem-location withholding, JSON-response and semantic-stdout UTF-8 refusal, bounded npm-response phase mapping, fixed audit display summaries, advisory URL type validation, unconditional npm executable identity, non-owner write-mode refusals, Node debug isolation, npm-tree diagnostic privacy, audit-registry environment binding with operation-only diagnostics, phase-specific Node-distribution resolution refusal, and the focused-test extraction boundary. These are explicit source differences, not a claim of whole-recorder convergence or a permanent PS-only exception. This narrow matrix does not assert a new whole-repository fixed point.
