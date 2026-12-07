<!-- markdownlint-disable MD013 -->
# Scripts Directory

## Metadata

- **Status:** Active
- **Owner:** Repository Maintainers
- **Last Updated:** 2026-12-07
- **Scope:** Describes repository-owned workflow scripts, supported local entry points, setup, and Markdown lint behavior. It does not define repository-wide documentation policy.
- **Related:** [Nested Markdown Linting Implementation Summary](MARKDOWN-LINTING-IMPLEMENTATION.md), [Documentation Writing Style](../instructions/docs.instructions.md)

This directory contains utility scripts for the repository.

## Private npm projects

The root npm project runs agent-governance validation. The npm project in this directory provides the Markdown toolchain. Both are private.

| Repository | Workflow npm project credits | Project links |
| --- | --- | --- |
| [PSStyleGuide](https://github.com/franklesniak/PSStyleGuide/) | Frank Lesniak | [Readme](../../README.md) · [Issues](https://github.com/franklesniak/PSStyleGuide/issues) |

## Workflow tools and helpers

This table lists the workflow tools and helpers in this directory. It excludes `*.test.mjs` suites and `Test-AgentInstructions.SelfTest.ps1`; see [the directory listing](.) for those files. Selected test commands appear below.

| Script | Purpose | Supported command |
| --- | --- | --- |
| `Check-NpmAudit.mjs` | Checks the locked dependency graphs against current npm advisories. | Run `node .github/workflows/Check-NpmAudit.mjs` for a local audit. The workflow uses explicit `--ci` mode. |
| `Classify-InstructionMaintenance.mjs` | Classifies whether a change requires instruction maintenance. | Called from the accepted-base checkout by `agent-instructions.yml` with the checkout root and exact base/head revisions. It does not grant maintenance authority. |
| `Generate-StyleGuideArtifacts.ps1` | Regenerates consumer style-guide artifacts from the normative and rationale sources. | `pwsh -NoLogo -NoProfile -File .github/workflows/Generate-StyleGuideArtifacts.ps1` |
| `Get-SupplyFreezeDigest.mjs` | Optional manual diagnostic; no routine CI, update, or merge requirement. Reads `historical-supply-profile.json` for the retained historical tuple. Computes the reviewed workflow supply-freeze digest. | See [Prepare and record on Linux/x64](../../docs/P1-SUPPLY-FREEZE-v1.md#prepare-and-record-on-linuxx64) and the [Supply provenance index](../../docs/supply-provenance.md). Bare invocation is unsupported. |
| `Initialize-CiToolchain.ps1` | Acquires the reviewed Linux/Windows x64 preferred Node/npm runtime and selected locked dependency trees. | Pass `-ExpectedRepository` with the exact repository for the prepared checkout. Select `-WorkflowDependencies` and, for instruction jobs, `-InstructionDependencies`. Add `-IncludeRecoveryCompatibility` only on Linux x64 when an exact Node 22 executable is needed. |
| `install-husky.mjs` | Activates the retained Git hook during setup and prepare. | Called by `NpmTools.mjs install` and the workflow package's `prepare` script; no separate routine invocation is needed. |
| `lint-markdown.mjs` | Runs the bounded outer Markdown API. | `npm run lint:md` |
| `lint-nested-markdown.js` | Recursively lints `markdown` and `md` fenced content in repository `.md` and `.mdc` files. | `npm run lint:md:nested` |
| `lint-staged-markdown.mjs` | Selects and lints outer and nested staged `.md` and `.mdc` content without replacing worktree files. | `node .github/workflows/lint-staged-markdown.mjs` |
| `Invoke-LockedPythonHook.ps1` | Selects Python 3.12 for allowlisted locked hook modules. | Called by the configured pre-commit hooks. |
| `Invoke-MarkdownLint.ps1` | Runs outer and nested Markdown checks and preserves both native results. | Called by `markdownlint.yml` with `-ExpectedRepository` after preferred-runtime setup. Requires the prepared checkout and private configuration files. |
| `NpmTools.mjs` | Installs both locked dependency graphs with isolated npm configuration and activates the retained hook. | `node .github/workflows/NpmTools.mjs install` |
| `Test-AgentInstructions.ps1` | Validates governed instruction capacity, operative policy, final-state metadata, staged-input matching, and behavioral mutation controls. | `npm run test:agent-instructions` |
| `Test-CheckoutCredentials.ps1` | Verifies the anonymous checkout's origin and credential policy. | Pass `-ExpectedRepository` with the exact owner/name. Requires PowerShell 7.3 or later (exactly 7.6.5 on Windows) and a credential-free Linux or supported Windows x64 runner. |
| `Test-CiToolchainDownloads.mjs` | Runs the ten Windows or five Linux whole-initializer download cases with explicit official archive inputs. | `node .github/workflows/Test-CiToolchainDownloads.mjs --archive-directory ABSOLUTE_ARCHIVE_DIRECTORY --powershell ABSOLUTE_POWERSHELL_EXECUTABLE` |
| `CiToolchainDownloadFixtures.mjs` | Supplies a neutral synthetic repository, its HTTPS origin, and bounded archive, process, argument and result helpers. | Imported by the test entry points. |
| `Test-StyleGuideArtifacts.ps1` | Runs the language-selected example checks, deterministic generation, and committed-artifact checks. | Called by the build workflow; requires its Linux runner environment. |
| `Test-StyleGuideGenerator.ps1` | Exercises actual generation, golden bytes, publication, and focused composition and identity controls in disposable repositories. | Run directly in Windows PowerShell 5.1 or PowerShell 7. Hosted cells pass `-ExpectedHost WindowsPowerShell51`, `WindowsPowerShell7`, or `LinuxPowerShell7`; Linux requires native ext4 for source and scratch storage. |
| `Test-BlankLineExamples.ps1` | Checks the published PowerShell blank-line examples and their focused mutation controls. | `pwsh -NoLogo -NoProfile -File .github/workflows/Test-BlankLineExamples.ps1` (no parameters). |
| `Test-ExactGitPathSet.ps1` | Verifies an exact raw Git path set and optional worktree/index equality. | `Test-StyleGuideArtifacts.ps1` supplies the repository root, expected paths and mode; no argument-free invocation is supported. |
| `Validate-WorkflowPolicy.mjs` | Validates workflow structure, helper interfaces, and locked parser integrity; run `node --test .github/workflows/Validate-WorkflowPolicy.test.mjs` for negative fixtures. | `node .github/workflows/Validate-WorkflowPolicy.mjs .github/workflows/build.yml .github/workflows/markdownlint.yml` |

The active branch rules specify which checks are required. The build job identified by `roles.artifactVerifier` in the [workflow policy contract](workflow-policy-contract.json) runs deterministic generation and checks the stable result schemas and committed artifacts. `policy` validates the workflow structure, helper selection, and reviewed parser integrity. `markdownlint` runs both existing Markdown lint phases. Candidate instruction tests are separate from the accepted-base maintenance classification. Classification does not grant maintenance authority; the authenticated owner/executor review process still binds scope, current head/base/policy, candidate tests, findings, and independent final quality review.

For current manifest and lock validation before dependency installation, run `node .github/workflows/Validate-WorkflowPolicy.mjs --preflight`. After the locked workflow dependencies are installed, run `node .github/workflows/Validate-WorkflowPolicy.mjs .github/workflows/build.yml .github/workflows/markdownlint.yml`. Historical runtime-selector equality admission is retired; its old implementation remains in Git history.

The shared Linux CI helpers are `Initialize-CiToolchain.ps1`, `Test-CheckoutCredentials.ps1`, `Test-StyleGuideArtifacts.ps1`, and `Invoke-MarkdownLint.ps1`. The exact Node/npm versions are in root [package.json](../../package.json) `engines`. The Linux Node archive digest is in [ci-toolchain.json](ci-toolchain.json). Run helper behavior tests with `node --test .github/workflows/Test-CiHelpers.test.mjs .github/workflows/Test-LocalValidation.test.mjs`; Linux is required for the loader, runtime, and shell-hook cases. Run classifier tests with `node --test .github/workflows/Classify-InstructionMaintenance.test.mjs`.

Run installer and audit tests with `node --test .github/workflows/NpmTools.test.mjs .github/workflows/Check-NpmAudit.test.mjs`. See [dependency maintenance](../../docs/dependency-maintenance.md) for installation behavior, audit results and the `npm-risk-exceptions.json` record.

The ordinary audit uses the locally fetched `origin/main`. In explicit `--ci` mode, it uses the canonical GitHub run identity and validates the pull request base repository against that identity. For hosted JavaScript calls, `expectedRepository` requires an exact match with the run repository. In `acceptedBase()`, this option applies when `hosted: true`. The ordinary local audit continues to use its saved `origin/main`.

The instruction entry point loads `Test-AgentInstructions.SelfTest.ps1` for `-SelfTest` and preserves `-RequireStagedInputMatch` for local staged checks. It also supports the accepted-base metadata finalization and classification modes and the separate proposed-policy diagnostic. Follow [governed document finalization](../../CONTRIBUTING.md#finalize-governed-document-metadata) for exact base/head requirements; a proposed-code check does not grant accepted-policy authority.

## Native download tests

The explicit native CLI requires the preferred Node version from root `package.json`, native x64 Windows or Linux, an absolute PowerShell executable, and an ordinary archive directory. Windows uses exactly PowerShell 7.6.5 and the declared preferred official Node ZIP. Linux uses reviewed PowerShell 7 and the declared official recovery Node 22 archive. Archive names, versions and SHA256 identities come from `package.json` and `ci-toolchain.json`; missing, aliased or wrong archives fail. The CLI never downloads missing inputs and has no skip switch. It preserves the complete initializer and credential helper in private fixture copies, changing only the unique download invocation and bounded phase observations. The fixture module defines a neutral `repositorySlug` and derives the bare GitHub HTTPS origin from it. The native driver passes the synthetic target to the initializer through `-ExpectedRepository`. Workflow acquisition and checkout controls check the origin against the run repository after validating `GITHUB_SERVER_URL` and `GITHUB_REPOSITORY`. These checks use the run values independently of the native fixture target.

Windows exercises connection and attempt caps, both Retry-After forms, transient and exhausted retries, partial-body recovery, short EOF and digest refusal. Successful Windows cases execute the official extracted runtime. Linux completes a controlled preferred runtime first, then exercises five recovery outcomes. Its successful recovery executes the official Node 22 runtime; the preferred runtime is explicitly controlled. The wrong-version case uses a finite controlled recovery archive with a matching private digest. No controlled archive is represented as vendor proof.

`ci-toolchain-downloads.yml` provisions both platforms after an anonymous exact-revision checkout with empty permissions. Windows bootstraps the pinned official PowerShell 7.6.5 ZIP into private storage without changing the installed host or execution policy. The initializer acquires official Node archives; the workflow copies and rehashes the retained archive into a separate input directory. Both complete native platform results are required by `native_downloads`. Candidate execution uses ordinary push, pull-request and manual events. The existing policy command also validates this workflow, including the nine reviewed script identities in `workflow-policy-contract.json`. Changes to those scripts require a reviewed contract update.

Run the independent hermetic contracts without vendor archives using `node --test .github/workflows/Test-CiToolchainDownloads.test.mjs`. They also load with the existing `Test-CiHelpers.test.mjs` suite. These checks establish fixture contracts, not native platform qualification. Native failures preserve their private fixture for diagnosis; successful cases require natural child exits, complete witnesses, exact final channel bytes and owned fixture cleanup. A watchdog interruption or missing native exit is never an expected product refusal.

## Outer and staged Markdown

The root `npm run lint:md` command delegates to the workflow package and runs [lint-markdown.mjs](lint-markdown.mjs). The helper runs the existing `--outer` child with a two-minute deadline and a two-MiB output limit. That child uses the `markdownlint` named-string API on validated literal inputs. It includes hidden `.md`/`.mdc` files and excludes `node_modules`, `.git` and `.venv` directories. An empty discovered set succeeds explicitly. It reports file, line, column, rule and detail for lint findings and preserves native tool failure evidence.

[lint-staged-markdown.mjs](lint-staged-markdown.mjs) reads exact Git index contents. It checks outer rules through the shared library adapter, then checks recursive nested snippets. An invalid worktree does not change a clean staged input, and a clean worktree does not hide a staged error. When Markdown is staged, the Husky hook runs the staged checker first, then the full outer and full nested worktree checks. The pre-commit framework runs the staged checker directly. The native hook definitions remain [.husky/pre-commit](../../.husky/pre-commit) and [.pre-commit-config.yaml](../../.pre-commit-config.yaml).

Run the focused caller, configuration, path and hook controls with:

```text
node --test .github/workflows/lint-markdown.test.mjs
```

All wrappers return 0 for success, 1 for lint findings and 2 for tooling failure. Use the exact Node version in [package.json](../../package.json). Follow [dependency maintenance](../../docs/dependency-maintenance.md) for locked setup and audit checks.

## Python hooks

[Invoke-LockedPythonHook.ps1](Invoke-LockedPythonHook.ps1) selects Python 3.12 and runs only its allowlisted modules with `-E -P`. Follow [dependency maintenance](../../docs/dependency-maintenance.md#install-python-hooks) to install the hashed binary-only requirements closure into that interpreter. Module availability does not attest installed package bytes. The actionlint hook retains its exact reviewed Git revision.

Before running the Python hooks, verify PowerShell 7 with `pwsh -NoProfile -Command 'if ($PSVersionTable.PSVersion.Major -lt 7) { exit 1 }'`. Install the locked closure into Python 3.12 with `py -3.12 -m pip --isolated install --require-hashes --only-binary=:all: --index-url https://pypi.org/simple -r requirements-dev.txt` on Windows or `python3.12 -m pip --isolated install --require-hashes --only-binary=:all: --index-url https://pypi.org/simple -r requirements-dev.txt` on Linux. Run all configured hooks with `py -3.12 -m pre_commit run --all-files` on Windows or `python3.12 -m pre_commit run --all-files` on Linux. These install commands match the [dependency-maintenance procedure](../../docs/dependency-maintenance.md#install-python-hooks), suppress pip environment-option and user-configuration inputs, and explicitly select the primary package index. Global, interpreter-level and explicitly selected configuration files can still affect pip.

## [lint-nested-markdown.js](lint-nested-markdown.js)

This script extracts Markdown code blocks from Markdown files and validates them using markdownlint. It's used by the GitHub Actions workflow to ensure that nested Markdown content (inside code fences with language identifier `markdown` or `md`) follows the same linting rules as the outer Markdown files.

**This script supports recursive nesting** - it will extract and lint markdown at any depth level (markdown inside markdown inside markdown, etc.).

### Usage

```bash
npm run lint:md:nested
```

or

```bash
node .github/workflows/lint-nested-markdown.js
```

### How It Works

1. Scans all `.md` and `.mdc` files in the repository (excluding `node_modules`, `.git`, and `.venv` directories)
2. Parses each file using `markdown-it` to extract the AST
3. **Recursively** identifies code fences with language identifier `markdown` or `md` at all nesting depths
4. Runs markdownlint on each extracted block
5. Reports any violations with context (source file, line number, nesting depth, parent path)
6. Returns 1 for violations, 2 for tooling failure, or 0 when the applicable checks pass

### Configuration

The script uses the `.markdownlint.jsonc` (or `.markdownlint.json`) configuration file in the `.github/workflows` directory, with two modifications:

- **MD041** (first-line-heading) is disabled for nested markdown blocks, since code snippets may not start with a top-level heading
- **MD051** (link-fragments) is disabled for nested snippets, since example anchors can exist outside them

The shared config loader preserves JSONC comments and rejects malformed or missing rules. Alternate repository/CLI2 configs, ignore files and `extends` are explicitly refused. The API does not load ambient rc/environment selectors, so those inputs cannot override explicit rules. Put rule changes in the workflow rules file. See [dependency maintenance](../../docs/dependency-maintenance.md) for the exact supported boundary.

### Output Example

When issues are found in nested markdown:

```text
Nested Markdown Linting Issues:

File: CopilotAgentPrompts.md
  Code fence at line 9 (markdown block #1) (line 9):
    21:1 MD032/blanks-around-lists Lists should be surrounded by blank lines
    26:1 MD032/blanks-around-lists Lists should be surrounded by blank lines

File: samples/example.md
  Code fence at line 42 [depth 1] (markdown block #2) (line 15 > block at line 42):
    45:1 (nested line 3) MD022/blanks-around-headings Headings should be surrounded by blank lines
```

The output shows:

- **File**: Original source file
- **Line**: Actual line number in the outer file where the error occurs
- **Nested line indicator**: For nested blocks (depth > 0), shows the line within the nested content in parentheses
- **Depth**: Nesting level (0 = top-level, 1 = nested once, 2 = nested twice, etc.)
- **Path**: Full nesting path showing parent block locations

When no issues are found:

```text
✓ No issues found in nested Markdown code fences
✓ Nested Markdown linting passed
```

## Reviewed runtime acquisition

From the prepared checkout, pass the exact owner/name for its credential-free GitHub origin. Supply this value explicitly even when the process inherits GitHub Actions variables. Set `$strReviewedPowerShellPath` to the full path to the reviewed PowerShell executable. Replace `example-owner/example-guide` with the repository that matches the checkout.

```powershell
$arrInitializerArguments = @(
    '-NoLogo', '-NoProfile', '-NonInteractive',
    '-File', '.github/workflows/Initialize-CiToolchain.ps1',
    '-ExpectedRepository', 'example-owner/example-guide',
    '-WorkflowDependencies'
)
& $strReviewedPowerShellPath @arrInitializerArguments
```

Run `Initialize-CiToolchain.ps1` with an explicit reviewed PowerShell 7 executable and `-NoLogo -NoProfile -NonInteractive`. The syntax floor is 7.3; the selected Windows host is 7.6.5. Both platforms require curl and libcurl 8.5 or later, HTTPS/TLS and every selected download option, including `--max-filesize`. Linux uses fixed `/usr/bin/curl`. Windows retains the OS system curl in major version 8, plus Git for Windows 2.39+ in major version 2 at native Program Files `Git/cmd/git.exe`. No PATH fallback or host installation is used. Actual binaries and the runner must be qualified; version admission alone is not platform acceptance. The credential helper rejects any presence of `GIT_DIR`, `GIT_WORK_TREE`, `GIT_COMMON_DIR`, `GIT_CONFIG`, `GIT_ASKPASS` or `SSH_ASKPASS`, including empty values, before any Git probe or private staging. It also rejects any effective `core.askPass`, `credential.helper`, `credential.<URL>.helper`, `http.extraHeader` or `http.<URL>.extraHeader` key. This presence rule includes empty resets, repeated entries, unrelated URL contexts, and keys supplied by active includes or worktree configuration. The helper reads names and scopes in NUL-framed pairs and does not request values. It refuses malformed framing, unknown scopes and native query failures. Section and variable matching is ordinal and case-insensitive; URL subsections stay opaque. Omit the environment variables and remove prohibited keys from their supplying configuration, then run from the intended checkout. Benign includes and ordinary linked worktrees remain supported. The helper retains user/system isolation and does not clear refused selectors or modify supplied configuration.

Set `RUNNER_TEMP` to an ordinary local directory outside the checkout. Supply distinct existing ordinary `GITHUB_PATH` and `GITHUB_ENV` files as direct children of `RUNNER_TEMP/_runner_file_commands`. Each file must have exactly one hard link. The initializer verifies native file identity and link count before and after opening both exclusive streams, then rechecks the command directory, each path and each held handle before either append. It writes through the held streams and refuses missing, linked, aliased, replaced or uninspectable targets. Direct callers must create this runner layout before invocation; the helper does not create command files or add Docker-action path aliases. Windows checks the command directory, its full ancestor chain and both command files for reviewed owner/SYSTEM/administrator/OS-servicing write authority. The helper creates a private `styleguide-node` directory; an occupied destination is an error. It does not change parent permissions or execution policy. Run Linux extraction with a nonzero effective UID. The initializer reads the live effective UID through the ordinary exact `PSHOME/libSystem.Native.so` runtime library; account names and a cached privilege result do not establish this condition. Missing library or export access fails closed. Linux channel identity uses the same library handle to resolve `statx` through its native dependency closure and requires returned type, link-count and inode metadata. These bindings require qualification on the selected runner. Linux requires ordinary fixed `/usr/bin/tar` and `/usr/bin/xz` applications. Each archive child receives only a fixed system PATH, C locale and UTC timezone; inherited tar/xz options and native-loader selectors do not reach it.

For example, with `RUNNER_TEMP=/tmp/runner`, distinct ordinary single-link files `/tmp/runner/_runner_file_commands/add_path_example` and `/tmp/runner/_runner_file_commands/set_env_example` satisfy the channel location rule. A checkout file or a hard link from that directory to an unrelated file is refused before acquisition; its contents stay unchanged. A benign included Git setting remains eligible, but even an empty `http.extraHeader` entry is refused because this check requires key absence. Other host and toolchain prerequisites still apply.

The schema 2 declaration provides preferred Linux/Windows archive digests and the separate exact Linux compatibility tuple of Node 22.23.3 and npm 10.9.9. Root package engines remain the preferred version source. Each compressed archive has a fixed limit of 64 MiB (67,108,864 bytes), enforced during transfer even when the server omits its length. A completed-file size check runs before digest verification. The caller, runtime declaration and server cannot raise this limit. Every archive must also pass its digest, exact-root member validation and the limits of 50,000 entries and 1 GiB expanded data before execution. The official in-root npm/npx/corepack links are retained. Two selected archives can retain up to 128 MiB of compressed files; expanded trees, dependencies and process storage are separate.

Ordinary downloads use a 20-second connection timeout, a 180-second timeout per attempt, 2 retries and a 300-second retry-admission limit, with default curl configuration disabled. Native transient retry selection is retained. The nominal network envelope is 483 seconds per archive plus scheduling overhead; it is not a 300-second process deadline. Two requested archives have a 966-second nominal network envelope before installation. Copilot retains its separate policy: a 20-second connection timeout, a 120-second timeout per attempt, 3 retries, a 300-second retry-admission limit and retries for all errors. Its historical schema admission remains unchanged.

Only successful complete setup publishes preferred Node to the runner PATH. With `-IncludeRecoveryCompatibility`, setup also publishes the absolute `STYLEGUIDE_RECOVERY_NODE22` executable. Without that switch, successful setup publishes an empty recovery selection for later steps. A recovery consumer must require a nonempty verified path before use. Node 22 never enters PATH and never installs ordinary packages. Private npm config files remain under the owned directory for later steps; lint uses the exact preferred Node plus its bundled npm CLI. Setup performs a permission-limited preflight before each requested locked install, preserves both manifests/locks and does not activate hooks implicitly. Acquisition evidence does not replace future recovery-harness or Gate A/B acceptance.

The initializer clears Node startup selectors in its own process before it starts child commands. GitHub does not permit `NODE_OPTIONS` in `GITHUB_ENV`. Each later workflow step that calls Node directly clears `NODE_OPTIONS` in that step before starting Node. Dependency-command logs use the information stream; the initializer returns one completion string after successful publication.
