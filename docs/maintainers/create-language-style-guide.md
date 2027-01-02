<!-- markdownlint-disable MD013 -->
# Create a language style guide repository

## Metadata

- **Status:** Active
- **Owner:** Repository Maintainers
- **Last Updated:** 2027-01-02
- **Scope:** Build and publish a public language style guide from either source repository.
- **Related:** [Contributing to the Style Guide](../../CONTRIBUTING.md) and [Install and check repository dependencies](../dependency-maintenance.md).

A style guide sets rules for writing code in a language. A GitHub repository holds those rules and the tools that build the guide. GitHub shows who changed each file and when. Begin with a local copy on Windows. By the end, your new repository will have checks you can see on GitHub.

A developer or a coding agent can write the new rules and test the examples. A coding agent is an AI tool that can read and edit files in a folder you open. [Codex](https://openai.com/codex/) is one option. You review the files on your computer before publishing them.

## 1. Choose the language and the repository owner

- [ ] Open Notepad and save a notes file in your Documents folder. You will add details to the notes as you go.
- [ ] Record the language, the versions you plan to support, and the filename extensions the guide should cover. Also record a file selector for each extension so a code editor knows which files the guide applies to. For `.py`, use `**/*.py` to match Python files, including those in subfolders.
- [ ] Sign in to GitHub in Edge. [Create an account](https://github.com/signup) if you need one. Choose the account or organization that will own the new repository. If you use an organization, confirm with its GitHub owner that you can create a public repository and publish workflow files, which tell GitHub how to run automated jobs.
- [ ] Pick a name such as `PythonStyleGuide` and write a one-sentence description. GitHub displays the account and repository together as `owner/name`. Write down that pair. This checklist calls your new repository the destination.
- [ ] Name the person or team who will maintain the guide. Record the people and sources to credit.
- [ ] Leave secrets and private examples out of the material you plan to publish. The copied jobs download files from your new repository without signing in. This procedure uses a public repository for that reason. For a private guide, stop after step 5 and have your organization's GitHub owner arrange and test private downloads before publishing.
- [ ] Install a text editor such as [Visual Studio Code](https://code.visualstudio.com/). If you plan to use Codex, install it from the link above and sign in. You can also arrange for a developer to help with step 4.
- [ ] Choose [PSStyleGuide](https://github.com/franklesniak/PSStyleGuide) or [TerraformStyleGuide](https://github.com/franklesniak/TerraformStyleGuide) as your source. Either choice gives you the same build approach. Pick the one whose examples are easier for you to read. You will replace its language-specific examples and checks.

## 2. Copy one source version and install the tools

Git records versions of files. It calls each saved version a commit and assigns it a long ID. A branch is a named line of work. Both source repositories keep their current files on a branch named `main`. The commands below copy the files from one commit on `main` and make an inventory, a separate text file that records the paths and Git file IDs.

- [ ] Install [Git for Windows](https://git-scm.com/install/windows) and a supported [PowerShell 7 release](https://learn.microsoft.com/en-us/powershell/scripting/install/installing-powershell-on-windows). Open Windows Terminal from the Start menu and choose the PowerShell 7 profile. Run `git --version` and check that Git prints a version. Run `tar.exe --version` and check that the Windows archive tool prints a version too.
- [ ] Paste the whole block below into the PowerShell 7 tab and press Enter. Type `1` for PowerShell or `2` for Terraform when asked. Copy the four labeled lines that print into your notes. The source tree is Git's ID for the full set of files and their contents.

```powershell
& {
    $source = switch (Read-Host 'Source repository: enter 1 for PowerShell or 2 for Terraform') {
        '1' { 'franklesniak/PSStyleGuide' }
        '2' { 'franklesniak/TerraformStyleGuide' }
        default { throw 'Enter 1 or 2 when you rerun this block.' }
    }
    $parent = Join-Path $env:LOCALAPPDATA ('StyleGuideWork-' + [guid]::NewGuid().ToString('N'))
    $sourceFolder = Join-Path $parent 'source'
    $workFolder = Join-Path $parent 'new-guide'
    $archive = Join-Path $parent 'source.zip'
    $inventory = Join-Path $parent 'source-inventory.txt'

    New-Item -ItemType Directory -Path $parent -ErrorAction Stop | Out-Null
    New-Item -ItemType Directory -Path $workFolder -ErrorAction Stop | Out-Null
    git clone --single-branch --branch main -- "https://github.com/$source.git" $sourceFolder
    if ($LASTEXITCODE -ne 0) { throw 'Git could not fetch the source. Read its error above.' }

    $sourceCommit = git -C $sourceFolder rev-parse --verify HEAD
    if ($LASTEXITCODE -ne 0) { throw 'Git could not identify the source commit.' }
    $sourceTree = git -C $sourceFolder rev-parse "$sourceCommit^{tree}"
    if ($LASTEXITCODE -ne 0) { throw 'Git could not identify the source file inventory.' }
    git -C $sourceFolder ls-tree -r $sourceCommit | Set-Content -LiteralPath $inventory -Encoding utf8
    if ($LASTEXITCODE -ne 0) { throw 'Git could not record the source file inventory.' }
    git -C $sourceFolder archive --format=zip --output=$archive $sourceCommit
    if ($LASTEXITCODE -ne 0) { throw 'Git could not export the recorded commit.' }

    tar.exe -xf $archive -C $workFolder
    if ($LASTEXITCODE -ne 0) { throw 'Windows could not extract the source files.' }
    git -C $workFolder init --initial-branch=main
    if ($LASTEXITCODE -ne 0) { throw 'Git could not initialize the working folder.' }
    git -C $workFolder add --all
    if ($LASTEXITCODE -ne 0) { throw 'Git could not read the extracted files.' }
    $exportedTree = git -C $workFolder write-tree
    if ($LASTEXITCODE -ne 0 -or $exportedTree -cne $sourceTree) {
        throw 'The exported files differ from the recorded source. Keep the folder for diagnosis.'
    }

    Write-Output "Source commit: $sourceCommit"
    Write-Output "Source tree: $sourceTree"
    Write-Output "Source inventory: $inventory"
    Write-Output "Working folder: $workFolder"
}
```

Before it prints those lines, the block compares your copy with the source commit. It compares names and contents, including files within `.github` and other folders that start with a dot. It also checks Git file modes, which record whether a file is marked executable. If a command stops, read the last error, fix the tool or connection it names, and rerun the block. Each run creates a fresh folder. If you still see `The exported files differ from the recorded source`, open `%LOCALAPPDATA%` in File Explorer and find the newest `StyleGuideWork-*` folder. Ask a developer who uses Git to look at the error and `source-inventory.txt` in that folder.

- [ ] Write the source repository name beside its commit in your notes. Open the printed `new-guide` folder in your editor and, if you use Codex, open that same folder there. Git will record your changes in `new-guide`. The `source` folder beside `new-guide` is the copy you can compare with. [How Git exports a commit](https://git-scm.com/docs/git-archive)
- [ ] Open `package.json` at the top of `new-guide`. Under `engines`, find the `node` and `npm` versions and write them down.
- [ ] Install that Node.js version. It runs the repository's JavaScript tools. Its Windows installer includes npm, which installs the packages the tools use. For the exact version, put its number after `https://nodejs.org/en/download/archive/v` in Edge. Follow the blog post link on that page to the Windows installers. To choose between x64 and ARM64, look under Settings, System, About for System type.
- [ ] Install [Python 3.12 for Windows](https://www.python.org/downloads/windows/) with the `py` launcher for the repository checks.
- [ ] Install the tools needed to run examples in your chosen language. Get the installers from the language's official site. Record the versions.
- [ ] Open a fresh PowerShell 7 tab. Enter `Set-Location -LiteralPath (Read-Host 'Working folder from step 2') -ErrorAction Stop` and paste the folder path from your notes. Run `Get-Location` and check that it prints that path.
- [ ] Run `node --version` and `npm.cmd --version`. Compare both results with `engines`. Node prints a `v` before its number. If they differ, install the matching Node version, including its bundled npm, and check again in a fresh tab. Run `py -3.12 --version` and check that it prints a Python 3.12 version.
- [ ] From `new-guide`, run `node .github/workflows/NpmTools.mjs install` and then the [Windows command for installing the repository's Python packages](../dependency-maintenance.md#install-python-hooks). Run `$LASTEXITCODE` after each command. A result of `0` means that command succeeded. If a command fails, use its error output to fix the installation or show the error to a developer. You will run the full repository checks in step 5 and the package audit in step 6.

## 3. Remove files and links tied to the source's history

The guides use software packages called dependencies. Each source keeps a record of some past dependency reviews. Its optional recorder compares packages with one of those records. The new repository starts with the current package lists and needs the normal installation, audit and build tools. The table below lists the files tied to the sources' dependency history and decisions.

Delete the files and edit `.github/workflows/scripts-README.md` yourself. In step 4, the developer or agent updates the remaining references.

- [ ] In File Explorer or your editor, delete the files in the rows marked Either, plus the row for the source you chose. The paths start at the top of `new-guide`. Two decision filenames start with `0001` and two start with `0002`. If you cannot find a listed file, open the `Source inventory` path from your notes and look for the full filename. If the inventory lists that path, look in the matching folder under `new-guide`. Check for its deletion in the step 5 comparison. If the inventory has no entry, skip that file and add its name to your notes for step 4. Both sources had every Either file when this checklist was written.

| Source | Paths to delete |
| --- | --- |
| Either | `.github/workflows/Get-SupplyFreezeDigest.mjs`, `.github/workflows/Get-SupplyFreezeDigest.test.mjs`, and `.github/workflows/Get-SupplyFreezeDigest.test.expectations.json`. These are the recorder, its test, and the expected results for the source. |
| Either | `.github/workflows/historical-supply-profile.json` and `docs/supply-provenance.md`. These hold the old package record and its index of links. |
| Either | `docs/decisions/0002-accept-unverifiable-baseline-provenance.md`. This decision records what the source accepted about incomplete evidence. |
| Either | `docs/decisions/0001-accept-generated-artifact-lint-lag.md`, `docs/decisions/0002-accept-repository-code-in-the-write-enabled-job.md`, and `docs/decisions/0003-accept-required-check-workflow-edit-residual.md`. These three decisions link to Terraform's historical record. |
| Either | `docs/decisions/0001-accept-in-repository-trust-root.md`. This is the source's decision about who may write the files the build script reads. |
| PowerShell | `docs/P1-SUPPLY-FREEZE-v1.md`, the PowerShell recorder manual and record. |
| Terraform | `docs/T1-SUPPLY-FREEZE-v1.md`, the Terraform record, and `docs/T1-SUPPLY-FREEZE-CURRENT-PROVENANCE-v1.md`, its recorder manual. |

- [ ] In `.github/workflows/scripts-README.md`, delete the row for `Get-SupplyFreezeDigest.mjs`. The row contains the `Prepare and record on Linux/x64` and `Supply provenance index` links. Delete the sentence that starts `Historical runtime-selector equality admission is retired`. It describes the source's Git history. Keep the commands beginning `node .github/workflows/Validate-WorkflowPolicy.mjs` and the other helper rows.
- [ ] Leave `docs/dependency-maintenance.md`, `.github/workflows/NpmTools.mjs`, `.github/workflows/Check-NpmAudit.mjs`, and the normal build and test tools in the folder. Keep the package lists and lockfiles, which record the exact package versions. Leave `.github/workflows/npm-risk-exceptions.json` as it is. It lists no audit exceptions.
- [ ] Search `new-guide` in your editor for `Get-SupplyFreezeDigest`, `historical-supply-profile`, `supply-provenance`, `P1-SUPPLY-FREEZE`, `T1-SUPPLY-FREEZE`, and the decision filenames in the table. Include hidden folders such as `.github`. Hits in this checklist are expected. Add other hits to your notes for step 4. Look for a comment in `.github/workflows/Generate-StyleGuideArtifacts.ps1` and a link example in `.github/instructions/docs.instructions.md`.

## 4. Adapt the guide and its tools

The developer or coding agent makes the changes in the table below. A script called the generator builds copies of the guide. GitHub calls a build's downloadable files artifacts. The scoped file is the copy an editor applies to files matched by your selector. An example checker verifies the guide's code examples. A pull request is how someone proposes a change to `main` on GitHub.

- [ ] Give the developer or agent your `new-guide` folder path and the notes from steps 1 through 3. Include the source repository and full commit from step 2, the tools and versions you installed, the search hits from step 3, and any listed files you could not find. If this checklist was absent from your source copy, save it at `docs/maintainers/create-language-style-guide.md` in `new-guide` so the developer or agent can read the same instructions.

The new repository's owner or maintainer must approve edits to the protected files listed in `AGENTS.md` before a coding agent starts. For this work, the affected files include `AGENTS.md`, `CLAUDE.md`, `.github/copilot-instructions.md`, files under `.github/instructions/`, `STYLE_GUIDE.md` and `STYLE_GUIDE_RATIONALE.md`.

- [ ] Give this request to the developer or type it in the agent's message box. "Read `docs/maintainers/create-language-style-guide.md` and list the protected files you need to edit. Tell me what you would change in each file. Wait for my approval before editing those files."
- [ ] Check that list against the table below and the Protected Instruction Files section in `AGENTS.md`. Send the following request with the approved file list and your notes from steps 1 through 3 pasted below it. Give the same instructions to a developer if you are working with one.

```text
Work in the new-guide folder. Follow docs/maintainers/create-language-style-guide.md.
Make the edits in step 4. Below this message are my notes from steps 1 through 3 and the protected files I approve, with the change allowed in each one. Use the source repository and full commit in my notes for any source citation. Use the cleanup notes to check for links or references to the files we removed. Ask before expanding the approved list.
Use Git to rename the scoped file. Leave the final staging, commits and publishing to me.
If you cite an old decision as background, use its address at the source commit. Record the new repository's decision separately.
Tell me which paths changed and list the four generated output paths. Give me the Windows command that accepts a correct example and rejects an incorrect one, and show both results. Add or update the Linux test that checks whether artifact verification fails if the checker file is missing. Give me the name of that test so I can find it in the first GitHub run.
```

| Where to look | What the developer or agent checks or changes |
| --- | --- |
| `README.md`, `CONTRIBUTING.md`, `STYLE_GUIDE.md`, and `STYLE_GUIDE_RATIONALE.md` | Write the new guide's name, audience and supported versions. Write the rules and short examples in `STYLE_GUIDE.md`. Put explanations in `STYLE_GUIDE_RATIONALE.md`. Use the summary and appendix instructions in `CONTRIBUTING.md`. In `CONTRIBUTING.md`, replace the scoped filename in the generated-file list, the paragraph after the generator command, and the list of files readers can use outside the repository. [Full guide assembly](../../CONTRIBUTING.md#full-guide-assembly) |
| `docs/reader-skill-profile.md` | Use the shared Reader Capability Rubric for Technical Style Guides from `docs/reader-skill-rating-scale.md` (Version 1.0.20270102.0; canonical path `PSStyleGuide/docs/reader-skill-rating-scale.md`; SHA-256 `9A0970EDC140E652CCDFBA5CDCCD32437B032346A52427F44D06B9D7E4C379DF`; Git blob `bfdfad6cd23bfe2712c308fad1d3ebc7dd281dd5`). Verify the canonical bytes from the committed blob or raw download before checkout line-ending conversion; copy the rubric byte for byte and confirm its SHA-256. **Rubric verification for steps 5–7 and later fixes.** After each staging or restaging step and before each commit or amend attempt, compare the output of `git rev-parse :docs/reader-skill-rating-scale.md` with the canonical Git blob above. Immediately after each successful commit or amend and immediately before each push attempt, compare the output of `git rev-parse HEAD:docs/reader-skill-rating-scale.md` with that same blob. Apply these checks after hook failures and automatic repairs and before retries, including pushes with different credentials. This single verification checkpoint applies to every normal and recovery path in steps 5–7, including each restaging or retry. For the README-only web edit in step 7, fetch the pull request branch and compare its rubric blob with the canonical blob before merging; after the merge, fetch the default branch and repeat the comparison. Stop if either comparison fails. If a command fails or its output differs, stop and fix the rubric before continuing. **Profile evidence.** Derive the profile for the new repository’s intended human reader from that repository’s current guide, reader-responsibility instructions, and relevant CI. Record the assessed revision of those files. For the reader profile, this citation rule takes precedence over the general instruction in the step 4 request. Cite the assessed sources from the new repository as evidence. Use the template repository and commit only to cite inherited material and historical decisions. Record the canonical rubric identity separately. Define the audience and applicability conditions. Complete the task inventory and initial skill grouping from current guide and relevant CI evidence before consulting a prior profile or historical labels; keep task assignment distinct from the substantive criteria used to judge its result. For a Mixed basis, record which criteria come from the guide and which from CI; see rubric §§3.3 and 3.5. Then rate the full task set in a source-based working record before preparing the profile. Publish each repository-specific skill with its rating, determining tasks, evidence gaps, and unresolved task-set effects; cite the evidence and remaining reader contribution for those rating-setting items. A compact profile may omit lower-level tasks that do not affect any skill outcome. Include CI-only evidence only when an authoritative source assigns the check to work this audience performs. Keep skill names, tasks, examples, and ratings specific to this repository; do not align or aggregate ratings across skills or repositories. Keep rubric bytes and shared profile fields identical across repositories, justify content differences with source evidence, and verify profile navigation and citations. Include the complete Section 8.3 derivation in the profile’s Interpretation Notes, including the no-numeric-member, Level 4, and partition cases. Do not use a shorter paraphrase that omits a case or changes the upper-bound rule. Link the profile from the README Documentation section. |
| `AGENTS.md`, `CLAUDE.md`, `.github/copilot-instructions.md`, and `.github/instructions/docs.instructions.md` | Update scope, examples, generated filenames and owner wherever they refer to the source. In `AGENTS.md` and `CLAUDE.md`, cite the local `STYLE_GUIDE.md` for the shared PowerShell scripts if the new guide teaches PowerShell. For a different language, cite the [PowerShell writing guide](https://github.com/franklesniak/PSStyleGuide/blob/main/STYLE_GUIDE.md) for those scripts. In `docs.instructions.md`, replace the relative link example for the deleted `0001-accept-in-repository-trust-root.md` with a path that exists. Update the link rule to `https://github.com/owner/name/` with your own account and repository name. `.github/instructions/yaml.instructions.md` already covers the shared workflow format. |
| `.claude/commands/review-loop.md` | Replace the maintainer, and use the new `owner/name` in the target check, error text and examples. Remove the Related link to the original implementation issue if the new repository has no equivalent. Update the date. If you use Claude Code, test that it refuses pull request links for both source repositories. |
| `ACKNOWLEDGMENTS.md`, `LICENSE`, `.github/workflows/scripts-README.md`, and `docs/dependency-maintenance.md` | Read the copied license before editing. The MIT license requires keeping the applicable copyright and permission notices for material you reuse. Credit the people and material used. In `.github/workflows/scripts-README.md`, update the project row, project and Issues links, and the language-checker row. Set Owner in `docs/dependency-maintenance.md` to the new maintainer. Where an edited file has `Last Updated`, use the current UTC date and update the version if the file has one. [Copied license](../../LICENSE) |
| `.vscode/settings.json`, `.github/workflows/CiToolchainDownloadFixtures.mjs`, and the workflow definitions | The existing editor setting uses `rootName`, which gives the editor the folder name. The fixture names are invented inputs for tests, so they stay as written. On GitHub the workflows read the repository name from GitHub and check it with `-ExpectedRepository`. Use the new `owner/name` when running a helper that asks for it. On a pull request, the job that sorts changes for review in `.github/workflows/agent-instructions.yml` continues to read the approved branch without credentials. |
| `.github/workflows/Generate-StyleGuideArtifacts.ps1` | The language descriptor is the block that names the guide's outputs. Set `ScopedId`, `ScopedPath`, `Selector`, `Description`, `ChatTitle`, and `GuideAnchor`. Use the new filename, such as `python.instructions.md`. Match the anchor to the heading in the new guide that readers should reach. In the comment that cites the deleted trust decision, credit the source's decision at the GitHub address for its recorded commit. Use the source's `owner/name`, `/blob/`, the full commit ID and `/docs/decisions/0001-accept-in-repository-trust-root.md`. The code near the comment stays as written. |
| `.github/workflows/Test-StyleGuideArtifacts.ps1` and `.github/workflows/Test-CiHelpers.test.mjs` | Update the scoped ID and filename. In the verifier, add a role, the setting used to select a checker, and a checker for examples in the new language. Preserve the tests for stale generated files and changes to the working folder. Test a correct example and an incorrect one on Windows. Add the role to the `artifactSemanticRoles` pattern in `Test-CiHelpers.test.mjs`. Update the branches that choose examples by role so they run the new language cases on Linux. In the test that removes the checker from a temporary copy, confirm that the verifier rejects the missing file. |
| `.github/workflows/build.yml`, `.github/workflows/workflow-policy-contract.json`, and `.github/document-metadata-classification.json` | Set the scoped filename in the uploaded file list, the matching list in the workflow contract that describes the expected settings, and `generatedPaths`. Leave the other three output names in place. In `.github/workflows/Test-AgentInstructions.SelfTest.ps1`, include the new file in the current test that reports `A generated consumer entered the governed document catalog`. The exact `a71f16a8` initialization case in `.github/workflows/Test-AgentInstructions.ps1` and its self-test still checks its recorded file, `powershell.instructions.md`, in both sources. The sample filenames in `.github/workflows/Check-NpmAudit.test.mjs` still test general filename handling. |
| Language runtime in GitHub Actions | Use the versions you chose in step 1 when running the new checker. If those tools are missing, add setup to `verify_generated_artifacts` in `.github/workflows/build.yml` and `candidate-tests` in `.github/workflows/agent-instructions.yml`. Follow `.github/instructions/yaml.instructions.md` for the workflow edits. If the verifier job's steps change, update `.github/workflows/Validate-WorkflowPolicy.mjs` and its tests in `.github/workflows/Validate-WorkflowPolicy.test.mjs` to match. Retain the credential-free checkout and artifact checks. Update `.github/workflows/workflow-policy-contract.json` if its values change. Have both jobs report the language version they use so you can check it on the first GitHub run. |
| `.github/workflows/Classify-InstructionMaintenance.mjs` and `.github/workflows/Classify-InstructionMaintenance.test.mjs` | The classifier decides whether a pull request changes the instructions or code behind a check. Add the checker's path to `selectorPaths`, along with every local script or data file it uses to make its decision. Add the same paths to the test lists. A change to each must be classified as `maintenance_required`. An ordinary README edit must still be `ordinary`. |
| Files for the source language | From PowerShell, replace `.github/workflows/Test-BlankLineExamples.ps1` and delete `.github/workflows/pester-update.yml`. That workflow watches Pester for the source and needs its own setup for a new repository. From Terraform, replace `.github/workflows/Test-StateRecoveryExamples.mjs`. Update tests that call the removed checker. The general generator, instruction and workflow tests remain in use. |
| `.github/dependabot.yml` and the tool versions | Dependabot proposes updates to tools listed in this file. Keep entries for tools the new repository uses. A tool change can require an update to package or runtime settings. Run the dependency checks for any lockfile you change. |

The developer or agent runs `git mv` to rename the old scoped file before they run the generator, which accepts only paths Git tracks. For Python, the command is `git mv -- powershell.instructions.md python.instructions.md` from a PowerShell source or `git mv -- terraform.instructions.md python.instructions.md` from a Terraform source. For another language, use its `ScopedPath` instead of `python.instructions.md`. If the old path already matches `ScopedPath`, leave it in place and verify it is tracked using the command below.

- [ ] After the developer or agent finishes the edits, confirm `Get-Location` in PowerShell 7 shows `new-guide`. If you opened a new tab, return to your working folder using the `Set-Location` command in step 2. Run `git ls-files -- powershell.instructions.md terraform.instructions.md python.instructions.md`. Substitute your new filename for `python.instructions.md` if needed. The output should show only the new filename.
- [ ] Check their report for both Windows example results, the name of the Linux test for the missing checker and all four generator outputs. The generator writes `./copilot-instructions.md`, the scoped file, `./STYLE_GUIDE_CHAT.md` and `./STYLE_GUIDE_FULL.md`. The similarly named `./.github/copilot-instructions.md` contains the maintained instructions for agents working inside the repository. Save the command and test name in your notes. Ask the developer or agent to correct missing edits or failures before you make the first commit.
- [ ] Repeat the search from step 3 to check the cleanup. Hits in this checklist and citations to a file at the recorded source commit can stay. For each citation you keep, open the link in Edge and check its repository and commit against your step 2 notes. For other hits, check that each reference still belongs in the new repository. Ask the developer or agent to remove or fix any reference that points to a deleted file before you make the first commit.
- [ ] Search the working folder in your editor for `PSStyleGuide`, `TerraformStyleGuide` and `franklesniak`. For a PowerShell source, add `powershell.instructions.md` and `Test-BlankLineExamples.ps1` to the search. For Terraform, add `terraform.instructions.md` and `Test-StateRecoveryExamples.mjs`. Check each hit. A notice or citation can still name an author or source, and this checklist lists both sources. Maintainer fields need the new maintainer's name. A workflow's repository settings and links to the new repository need its `owner/name`. Keep the sample values that the table identifies.

## 5. Check the files and record a local commit

Edits to `STYLE_GUIDE.md`, `STYLE_GUIDE_RATIONALE.md`, or `Generate-StyleGuideArtifacts.ps1` can change the generated guide files. That includes edits to the language settings inside the generator. Changing a generated filename can also affect its contents. After an edit or automatic repair that can affect the generated files, run the generator and Markdown block below and the Windows example tests before selecting files for a commit. Use these checks whenever you are unsure whether an edit affects the outputs.

- [ ] After the edits, paste the block below into PowerShell 7. Enter the working folder path from step 2. The block checks that path before it runs any repository scripts. It runs the generator and its tests, then checks the Markdown formatting. The formatting checks are called lint checks.

```powershell
& {
    $folder = Get-Item -LiteralPath (Read-Host 'Working folder from step 2') -ErrorAction Stop
    if ($folder.Name -cne 'new-guide' -or $folder.Parent.Name -cnotlike 'StyleGuideWork-*' -or
        -not (Test-Path -LiteralPath (Join-Path $folder.FullName '.git') -PathType Container)) {
        throw 'Choose the new-guide folder printed in step 2.'
    }
    Set-Location -LiteralPath $folder.FullName -ErrorAction Stop
    pwsh -NoProfile -File ./.github/workflows/Generate-StyleGuideArtifacts.ps1
    if ($LASTEXITCODE -ne 0) { throw 'Guide generation failed.' }
    pwsh -NoProfile -File ./.github/workflows/Test-StyleGuideGenerator.ps1 -ExpectedHost WindowsPowerShell7
    if ($LASTEXITCODE -ne 0) { throw 'The generator tests failed.' }
    npm.cmd run lint:md
    if ($LASTEXITCODE -ne 0) { throw 'Read and fix the Markdown lint errors.' }
    npm.cmd run lint:md:nested
    if ($LASTEXITCODE -ne 0) { throw 'Read and fix the lint errors inside Markdown examples.' }
}
```

Look for `Generator tests passed` and a count. Both Markdown commands should finish without errors. If a command stops, read its error and give it to the developer or agent who made the edit.

- [ ] Run the Windows example tests from your notes in `new-guide`. Look for a pass on the correct example and a failure on the incorrect one. Run the missing-checker test locally only if you have a separate Linux test environment. Step 7 checks its result on GitHub either way.
- [ ] From `new-guide`, select the changed files for your first commit with `git add --all`. The comparison commands below need the source tree ID from your notes. Paste it in place of `SOURCE_TREE_ID` in both commands. Run the first command for the summary and the second for the detailed comparison. A scrolling display closes when you press `q`.

```powershell
git diff --cached --stat --find-renames SOURCE_TREE_ID --
git diff --cached --find-renames SOURCE_TREE_ID --
```

- [ ] Verify the comparison shows the files you removed in step 3 as deleted. Check that it shows the regenerated files, the new checker and the changes to `ACKNOWLEDGMENTS.md`. Look for passwords, access tokens and private keys. Replace any real credentials with made-up example values. If you correct anything that can affect generated files, repeat the generator, Markdown and example checks first. Then run `git add --all` again and use the detailed comparison to check the correction before committing.
- [ ] In your notes, record that you approve running the full repository checks after the first local commit and before publishing. This is an exception to the usual order in `AGENTS.md`. The instruction checker in `.github/workflows/Test-AgentInstructions.ps1` needs a commit to read.
- [ ] Set the name and email for new commits in this repository. Use your GitHub email or the private address GitHub supplies. Run each of these commands separately and answer its prompt. [GitHub's commit email instructions](https://docs.github.com/en/account-and-profile/how-tos/email-preferences/setting-your-commit-email-address)

  1. `git config user.name (Read-Host 'Name to record on the commit')`
  2. `git config user.email (Read-Host 'GitHub commit email')`

- [ ] Run `git commit -m "Start the language style guide"`. Git runs a script called a hook during the commit. This hook checks Markdown formatting in documents and examples. If the hook stops the commit, fix the file it names. Repeat the generator, Markdown and example checks if your fix can affect generated files. After a correction, run `git add --all` and retry the commit. Once it succeeds, run `git log -1 --oneline`. You should see a short ID followed by `Start the language style guide`.
- [ ] Run the full repository checks and confirm the working folder is ready to publish.

  1. Run `py -3.12 -m pre_commit run --all-files`. Look for `Passed` beside each check.
  2. For a failure or automatic repair, inspect the output and review the affected files. If a correction or automatic repair can affect generated files, run the generator and Markdown block above and the Windows example tests again. After correcting the files, run `git add --all` and repeat the full checks.
  3. If you added fixes, run `git commit --amend --no-edit` to include them in the first commit. Run the full checks once more.
  4. Run `git status --short`. It should print nothing.

If Git reports a missing `GIT_CONFIG_VALUE_0` during these checks, open a PowerShell 7 tab from the Windows Start menu, return to the saved working folder, and retry. If the same error appears, show the first error to a developer who can check the Git environment on that computer.

## 6. Publish to an empty GitHub repository

- [ ] In Edge, open [Create a new repository](https://github.com/new). Select the account from your notes. Enter the name and description you chose. Select `Public`. Leave the template, README, ignore file and license options unselected so GitHub creates an empty repository. Click `Create repository`. Keep the setup page open so you can copy the repository name. [GitHub's repository creation instructions](https://docs.github.com/en/repositories/creating-and-managing-repositories/creating-a-new-repository)
- [ ] Paste the block below into PowerShell 7. Enter the saved working folder and the new `owner/name` from GitHub. Git calls a saved destination a remote. The block saves yours as `origin` and prints two lines that start with `origin`.

```powershell
& {
    $folder = Get-Item -LiteralPath (Read-Host 'Working folder from step 2') -ErrorAction Stop
    if ($folder.Name -cne 'new-guide' -or $folder.Parent.Name -cnotlike 'StyleGuideWork-*' -or
        -not (Test-Path -LiteralPath (Join-Path $folder.FullName '.git') -PathType Container)) {
        throw 'Choose the new-guide folder printed in step 2.'
    }
    $destination = Read-Host 'New GitHub owner/name'
    if ($destination -notmatch '^[A-Za-z0-9-]+/[A-Za-z0-9_.-]+$' -or
        $destination -match '^franklesniak/(PSStyleGuide|TerraformStyleGuide)$') {
        throw 'Enter the owner/name of your new GitHub repository.'
    }
    $address = "https://github.com/$destination.git"
    $branch = git -C $folder.FullName branch --show-current
    if ($LASTEXITCODE -ne 0 -or $branch -cne 'main') { throw 'The working folder must be on main.' }
    $changes = git -C $folder.FullName status --porcelain
    if ($LASTEXITCODE -ne 0 -or $changes) { throw 'Finish reviewing and committing changes first.' }
    $remote = git -C $folder.FullName remote
    if ($LASTEXITCODE -ne 0 -or $remote) { throw 'A remote already exists. Read the recovery below.' }
    git -C $folder.FullName remote add origin $address
    if ($LASTEXITCODE -ne 0) { throw 'Git could not save the destination.' }
    Set-Location -LiteralPath $folder.FullName -ErrorAction Stop
    git remote -v
}
```

- [ ] Compare both lines with the HTTPS address of your new repository. If an address differs, use the recovery item below before pushing. When both addresses match, run `git push -u origin main` in the same tab. This publishes your local `main` branch. Git Credential Manager, which comes with Git for Windows, may open a browser to sign you in. Use the account that has permission to write to the repository. Enter a password only in the browser sign-in window. [GitHub's Windows sign-in instructions](https://docs.github.com/en/get-started/git-basics/caching-your-github-credentials-in-git?platform=windows)
- [ ] Look at the push result. A successful push reports `main -> main` and sets up `origin/main`, Git's local name for the branch on GitHub. On GitHub's Code page, compare the displayed commit with `git log -1 --oneline`.
- [ ] If the block reports `A remote already exists`, run `git remote -v` from the working folder to see what is saved. If the push fails, read the first `remote:` or `fatal:` error.

  - Before your first successful push, if both `origin` lines show the right address, run `git push -u origin main` from the working folder.
  - Before your first successful push, if `git remote -v` shows the wrong address, run `git remote set-url origin https://github.com/owner/name.git` with your new owner and repository name. After `git remote -v` shows the right address on both lines, run `git push -u origin main`.
  - If Git refuses the workflow files, retry with the account that can publish them.

    1. Run `git credential-manager github list` to see the saved account names. Replace `MY-GITHUB-LOGIN` in the following commands with the username of the account that can write to the repository. For a repository owned by an organization, use the login of your authorized user account.
    2. To add a missing account, run `git credential-manager github login --browser --username MY-GITHUB-LOGIN`. Choose that account in the browser.
    3. Back in PowerShell in the working folder, run `git -c credential.https://github.com.username=MY-GITHUB-LOGIN push -u origin main`. This uses that login for the push. For a remaining permission or workflow access error, show the message to the owner who controls workflow access. [Git credential configuration](https://git-scm.com/docs/gitcredentials#_configuration_options)
  - If GitHub already has a commit in that repository, use an empty destination or have a developer reconcile the two copies. Keep the original push command. Adding `--force` can overwrite work.

- [ ] In the same folder, run `git fetch origin main` to give the audit the version on GitHub for comparison. Then run `node .github/workflows/Check-NpmAudit.mjs` followed by `$LASTEXITCODE`. A `0` means the audit succeeded. If the output names a package with a security advisory, give the package and advisory names to the maintainer.

## 7. Set up checks for future changes

GitHub Actions runs the jobs described in workflow files. A branch ruleset tells GitHub which checks must pass before it lets someone merge a pull request. Merging adds the approved change to the branch.

- [ ] In the Actions tab, open `Build Style Guide Artifacts` and `Markdown Lint` for the commit you pushed. Job names appear alongside each run. Check that `policy`, `markdownlint` and `verify_generated_artifacts` passed. In the verifier job log, check the published version of the language tools against your notes. In the `Build Style Guide Artifacts` run's summary, under `Artifacts`, download the archive whose name begins `style-guide-committed-`. Check for `copilot-instructions.md`, the scoped file, `STYLE_GUIDE_CHAT.md` and `STYLE_GUIDE_FULL.md`.
- [ ] Open the `Agent instruction validation` run for the same commit. Open the `Test proposed instruction and workflow behavior` job and look for the Linux test name in its log. Check that the job used the planned language version. The test must run and pass, which shows that the verifier rejected a missing checker. Treat a skipped test as a failure to validate.
- [ ] Handle failing first-run checks before enabling the ruleset.

  - For a file problem, have the developer or agent make the correction on local `main`. Run step 5's generator and Markdown block and the applicable example tests. Run `git add --all` and `py -3.12 -m pre_commit run --all-files`. After a check repairs a file or you fix an error, start this check sequence again from the generator block. Once the checks pass, run `git commit -m "Fix first-run checks"` and `git push origin main`. Verify the checks on that commit.
  - If a GitHub setting prevented the checks from starting, correct the setting first. The new setting does not start the missing runs. Follow the file correction steps above with a small README improvement. The push starts fresh checks on the new commit.
  - If the log identifies a temporary service error unrelated to the files, use the run page's `Re-run jobs` menu and choose `Re-run all jobs`. Verify the rerun on the same commit.

- [ ] Open `Settings`, then `Actions`, then `Policies`. An event, such as a push or a pull request, starts a workflow. GitHub's default for new public repositories blocks `pull_request_target`, which allows the approved code on `main` to inspect a pull request. Verify that a policy allows `pull_request_target`, `pull_request`, `push` and `workflow_dispatch` for `.github/workflows/agent-instructions.yml`. If no policy on this GitHub page covers the workflow, create one named `Agent instruction workflow events`, target that one file, allow those four events, and set enforcement to `Active`. Reopen the saved policy to check the path, event list and enforcement. If an organization policy blocks the event, give your organization's GitHub owner the exact workflow path and event list. [GitHub event policy setup](https://docs.github.com/en/actions/how-tos/administer/control-workflow-execution#creating-a-workflow-execution-policy)
- [ ] Create a branch ruleset to protect `main`.

  1. Open `Settings`, `Rules`, then `Rulesets`. Select `New ruleset`, then `New branch ruleset`. Name it `Protect main`. Under target branches, choose the default branch.
  2. Turn on `Require a pull request before merging` and `Require conversation resolution before merging`. For a one-person repository, set required approvals to 0 because GitHub only counts approvals from other people. If your organization requires an approval, confirm that someone else with write access can review.
  3. Select `Require status checks to pass`. Require `policy`, `markdownlint` and `verify_generated_artifacts` from GitHub Actions. Turn on the option to require branches to be up to date.
  4. Restrict deletion and block force pushes. An empty bypass list applies the rules to everyone. Keep the list empty, set enforcement to `Active` and save. [GitHub ruleset setup](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/creating-rulesets-for-a-repository)
- [ ] In the Code tab, open `README.md` and click the edit pencil. Fix a typo or improve a sentence. When saving, choose to create a new branch and start a pull request. Give the pull request a title. Check that `policy`, `markdownlint` and `verify_generated_artifacts` appear as `Required`. If a required check is stuck waiting, compare the configured name and source with the passing runs. Correct any mismatch and leave the other rules active. [GitHub file editing steps](https://docs.github.com/en/repositories/working-with-files/managing-files/editing-files)
- [ ] In the Actions tab, open `Agent instruction validation` for that pull request. The event must be `pull_request_target` and `Classify maintenance and validate ordinary instructions` must pass. For a missing run, check the event policy again. If the job ran and failed, open its log and fix the first reported error before merging.
- [ ] If you use GitHub Copilot's cloud agent or pull request reviewer, test it now. GitHub loads their setup from the default branch. Ask the cloud agent to list the checks it can run and tell it to leave the files alone. In the task details, confirm its setup succeeded and it made no changes. Request a Copilot review on the README pull request and look for its result there. [Cloud agent setup](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-cloud-agent/customize-the-agent-environment) and [Code review setup](https://docs.github.com/en/copilot/how-tos/use-copilot-agents/use-code-review#customizing-copilot-code-reviews-environment)
- [ ] Before merging the README pull request, add a setup record in a comment. Include the destination URL, source repository and commit, maintainer, supported versions and the link to the passing build. Confirm `ACKNOWLEDGMENTS.md` contains the credits from your notes.
- [ ] Merge the README pull request when the checks and any required review pass. Check the Actions results on `main`. Save the pull request link in your notes and keep `new-guide` as your working folder. Point the maintainer to [Contributing to the Style Guide](../../CONTRIBUTING.md) and [Install and check repository dependencies](../dependency-maintenance.md).

### Correct files after the ruleset is active

Use these steps for later fixes. The ruleset requires a pull request for changes to `main`.

1. In your working folder, run `git switch main` and `git pull --ff-only origin main`. The pull command updates your local branch. It stops if Git cannot update it without merging separate changes. If it stops, show the message to a developer who can reconcile the two versions.
2. Run `git switch -c fix-guide-checks` to start a branch. For later fixes, choose an unused name and substitute it in this command and the push command below.
3. Make your edits. If they can affect the generated files as described in step 5, run that step's generator and Markdown block and the Windows example tests. Run any other tests that cover your changes.
4. Run `git add --all` and `py -3.12 -m pre_commit run --all-files`. If a check fails or repairs a file, review the affected files and fix any errors. If a correction or repair can affect the generated files, run the generator, Markdown and example checks from the previous item again. Run `git add --all` and repeat the full checks after corrections. Wait for them to pass before committing.
5. Run `git commit -m "Fix guide checks"`, then `git push -u origin fix-guide-checks`.
6. On GitHub, choose `Compare & pull request` when the banner appears. If the banner is absent, open Pull requests, select `New pull request`, and set `main` as the base and your fix branch as the comparison. Wait for the checks and any required review before merging.
