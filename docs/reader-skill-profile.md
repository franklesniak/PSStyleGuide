<!-- markdownlint-disable MD013 -->

# Expected Reader Skills

## Metadata

- **Status:** Active
- **Owner:** Repository Maintainers
- **Last Updated:** 2026-12-10
- **Scope:** Typical human readers who use this guide to write or review PowerShell scripts.

## Purpose

This profile describes a typical reader of the [PowerShell writing style guide](../STYLE_GUIDE.md). The expected level is **Level 2 (Capable)**: the reader can complete routine work independently and asks for guidance on complex or unfamiliar challenges. A Level 1 reader can use the guide with supervision. A Level 3 reader can handle unfamiliar challenges independently and critically assess their work. These ratings describe expected recurring work, not entry requirements. Configuring or administering project checks and CI is outside this baseline.

A typical reader writes or reviews recurring routine changes to existing `.ps1` scripts in a project that uses the guide, including functions packaged in modules where relevant. The guide covers all `.ps1` files in its stated scope.

## Skills and Levels

| Skill | Expected level | Typical capability |
| --- | --- | --- |
| [PowerShell fundamentals](../STYLE_GUIDE.md#functions-and-parameter-blocks) | Level 2 (Capable) | Read and edit routine functions that use parameters, pipelines, objects, and errors. Seek help when unfamiliar language behavior affects the change. |
| [Applying the style guide](../STYLE_GUIDE.md#quick-reference-checklist) | Level 2 (Capable) | Find a relevant rule, check its `[All]`, `[Modern]`, or `[v1.0]` scope and stated conditions, and distinguish **MUST** from **SHOULD** using the guide's [keyword definitions](../STYLE_GUIDE.md#keywords). Follow applicable requirements and justify a departure from a **SHOULD** practice. |
| [Behavior verification](../STYLE_GUIDE.md#testing-with-pester) | Level 2 (Capable) | Use a representative input to check the expected output object and exercise a known failure case. Read existing [PSScriptAnalyzer guidance](../STYLE_GUIDE.md#editor-and-analyzer-settings) when the project uses it; configuring project checks is outside this baseline. |
| [Runtime compatibility](../STYLE_GUIDE.md#language-interop-versioning-and-net) | Level 2 (Capable) | Identify the script's minimum supported PowerShell version and check that a feature is available for that target. The reader's installed runtime may differ from the script's target. |
| [Safe scripting](../STYLE_GUIDE.md#prefer--literalpath-over--path-for-concrete-paths) | Level 2 (Capable) | Follow the guide's routine safety rules for input, files, and paths. For example, treat `report[1].csv` as a literal filename and use `-LiteralPath` when the cmdlet supports it. Seek expert help for unfamiliar security boundaries or high-risk changes. |
| [Script help and examples](../STYLE_GUIDE.md#comment-based-help-structure-and-format) | Level 2 (Capable) | Maintain full comment-based help for functions and script entry points, including applicable parameter descriptions, examples, inputs, and outputs. |

## AI-Assisted Work

AI tools are optional. A human who reviews hand-written or AI-generated PowerShell code uses the same language, guide-application, compatibility, behavior-checking, safety, and documentation skills. Expertise with AI tools is not a prerequisite for using this guide.
