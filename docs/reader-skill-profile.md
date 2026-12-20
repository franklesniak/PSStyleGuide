<!-- markdownlint-disable MD013 -->

# Reader Profile: PowerShell Writing Style

## Metadata

- **Status:** Active
- **Owner:** Repository Maintainers
- **Last Updated:** 2026-12-20
- **Scope:** Expected reader contribution when authoring PowerShell code and applicable validation under PowerShell Writing Style.

## Profile Scope

- **Rubric:** [Reader Capability Rubric for Technical Style Guides](reader-skill-rating-scale.md), Version 1.0.20261220.0. Canonical path PSStyleGuide/docs/reader-skill-rating-scale.md. SHA-256 `6961D98089BBA10B1EB48F1DD618D1BB636F42A4D8DD1BC04CBB7D9A612F0133`.
- **Guide sources:** [PowerShell Writing Style](../STYLE_GUIDE.md). Task evidence cites section headings in the source revision below.
- **Incorporated external sources:** [RFC 2119](https://www.rfc-editor.org/rfc/rfc2119) supplies keyword meanings under `S`, **Keywords**, lines 22–26. [Approved Verbs for PowerShell Commands](https://learn.microsoft.com/en-us/powershell/scripting/developer/cmdlet/approved-verbs-for-windows-powershell-commands?view=powershell-7.5) is the reference list under **Script and Function Naming: Approved Verbs**, lines 525–531. Older-runtime OS checks use the PowerShell_Resources [Test-Windows](https://github.com/franklesniak/PowerShell_Resources/blob/master/Test-Windows.ps1), [Test-macOS](https://github.com/franklesniak/PowerShell_Resources/blob/master/Test-macOS.ps1), or [Test-Linux](https://github.com/franklesniak/PowerShell_Resources/blob/master/Test-Linux.ps1) helper under **Cross-Version OS Detection**, lines 2718–2734. The `.NET` file-writeability method uses the PowerShell_Resources [Test-FileWriteability](https://github.com/franklesniak/PowerShell_Resources/blob/master/Test-FileWriteability.ps1) implementation under **File Writeability Testing**, lines 2648–2699. **Error Detection: Reference-Based Comparison**, lines 2122–2150, directs readers running its examples to load [Get-ReferenceToLastError](https://github.com/franklesniak/PowerShell_Resources/blob/95f9348295ae04eae033b53598c53d2347d89f49/Get-ReferenceToLastError.ps1) and [Test-ErrorOccurred](https://github.com/franklesniak/PowerShell_Resources/blob/95f9348295ae04eae033b53598c53d2347d89f49/Test-ErrorOccurred.ps1).
- **Source revision:** Commit `f44def15e97cf76738615fce2bfb92cb79a3663e`, tree `3ff10b7b50a85d74cc0ddde8c97840c21676de26`.
- **Reader audience:** A human developer authoring PowerShell `.ps1` work within the guide's stated scope, including when the guide is vendored into an adopting repository. The guide states that it covers `.ps1` files and supports standalone or vendored use. See `S`, **Metadata**, **Scope**, and **Applicability and Portability**, lines 7–17.
- **Audience interpretations considered:** Minimal baseline only.
- **Applies:** Apply `[All]`, `[Modern]`, and `[v1.0]` according to the declared target and each rule's conditions. Requirements on optional toolchains, file types, and repository features apply when the project uses or intentionally adopts them. A script's runtime target and its test host each have their own requirements. See `S`, lines 14–32 and 3064–3108.
- **Shared baseline:** Minimal baseline. It covers reading the guide, editing covered files, running a spelled-out command and viewing its output, and following an explicit reference. The guide establishes no PowerShell or tool prerequisite for the whole audience.
- **Permitted lookups:** Default — guide sources available to this audience. Default — output of an assigned check or reader-visible workflow. Default — official public documentation and built-in help for named languages, formats, and tools. The guide names `Get-Verb` for approved verbs, official sources for acronym spellings, and `Get-ScriptAnalyzerRule` for rule severities. See `S`, lines 525–531, 756–760, and 3880–3926.
- **Lookups not permitted:** None stated.
- **Mandatory methods and workflow constraints:** Use the target-specific methods in the task rows. Actual conflicts follow documented adopting-repository precedence. Applicable Pester work uses the documented stable version, supported host, and assigned local or CI sequence. Analyzer integration work follows the guide's brace, filter, and diagnostic rules where adopted. See `S`, lines 14–20, 274–282, 3064–3108, and 3868–4010.

## Skills

**Notation:** L1–L4 are rubric levels; IE means Insufficient evidence; IE/— means no ceiling; IE/Ln means a ceiling of Level n. S = the local STYLE_GUIDE.md section named by the skill; G = guide-based, C = CI-only, M = mixed. G alone uses the Grouping basis; G: S/ names additional guide sections. T numbers are local to a skill. U numbers identify entries under Unresolved Tasks and Task Sets.

Task evidence below shows rating-determining tasks and tasks with evidence gaps. The complete in-scope task inventories remain in the private source assessments; routine lower-level tasks are not repeated here.

| Group | Skill | Applicability conditions | Grouping basis | Skill rating | Determining tasks | Evidence gaps |
| --- | --- | --- | --- | --- | --- | --- |
| General reader tasks | [Applicability and Portability](#skill-applicability-and-portability) | Profile scope | S | IE/— | T1–T2 | T1–T2 |
| General reader tasks | [Keywords](#skill-keywords) | Profile scope | S | IE/— | T1 | T1 |
| Code layout and formatting | [Indentation Rules](#skill-indentation-rules) | Profile scope | S | L2 | T1 | None |
| Code layout and formatting | [Brace Placement (OTBS)](#skill-brace-placement-otbs) | Profile scope | S | L2 | T1–T3 | None |
| Code layout and formatting | [Exception: catch, finally, and else Keywords](#skill-exception-catch-finally-and-else-keywords) | Profile scope | S | L2 | T1 | None |
| Code layout and formatting | [Operator Spacing and Alignment](#skill-operator-spacing-and-alignment) | Profile scope | S | IE/— | T1 | T1 |
| Code layout and formatting | [Editor and Analyzer Settings](#skill-editor-and-analyzer-settings) | PowerShell editor formatting or PSScriptAnalyzer is adopted | S | IE/— | T1 | T1 |
| Code layout and formatting | [Brace Enforcement with PSScriptAnalyzer](#skill-brace-enforcement-with-psscriptanalyzer) | project uses PSScriptAnalyzer for brace-style checking | S/Brace Enforcement with PSScriptAnalyzer. The settings merge, selection, execution and review are a stated checking workflow within that unit | IE/— | T1 | T1 |
| Code layout and formatting | [Line Length and Wrapping — general rule](#skill-line-length-and-wrapping--general-rule) | Profile scope | S/Line Length and Wrapping | IE/— | T1–T2 | T1–T2 |
| Code layout and formatting | [Line Length and Wrapping — PSScriptAnalyzer adopted](#skill-line-length-and-wrapping--psscriptanalyzer-adopted) | project adopts the PSScriptAnalyzer long-line check | S/Line Length and Wrapping, first paragraph | L2 | T1 | None |
| Code layout and formatting | [Multi-line Method Indentation](#skill-multi-line-method-indentation) | Profile scope | S | L2 | T1–T2 | None |
| Code layout and formatting | [Blank Line Usage](#skill-blank-line-usage) | Profile scope | S | IE/— | T1 | T1 |
| Code layout and formatting | [Trailing Whitespace — general rule](#skill-trailing-whitespace--general-rule) | Profile scope | S/Trailing Whitespace | L1 | T1 | None |
| Code layout and formatting | [Trailing Whitespace — automatic editor cleanup](#skill-trailing-whitespace--automatic-editor-cleanup) | an editor supporting automatic removal is used | S/Trailing Whitespace | L2 | T1 | None |
| Code layout and formatting | [Final Newline and Script Line Endings](#skill-final-newline-and-script-line-endings) | Profile scope | S | IE/— | T1 | T1 |
| Code layout and formatting | [Script line-ending convention](#skill-script-line-ending-convention) | adopting repository selects LF or CRLF for scripts | S/Final Newline and Script Line Endings, second paragraph | L2 | T1 | None |
| Code layout and formatting | [Byte-exact artifact conventions](#skill-byte-exact-artifact-conventions) | work produces artifacts governed by a separate byte-exact contract | S/Final Newline and Script Line Endings, second paragraph | IE/— | T1–T2 | T1–T2 |
| Code layout and formatting | [Variable Delimiting in Strings](#skill-variable-delimiting-in-strings) | Profile scope | S | L2 | T1 | None |
| Code layout and formatting | [String Formatting in Cmdlet Arguments](#skill-string-formatting-in-cmdlet-arguments) | Profile scope | S/String Formatting in Cmdlet Arguments (`-f` Scoping) | L2 | T1 | None |
| Code layout and formatting | [File Encoding](#skill-file-encoding) | Profile scope | S | L2 | T1–T3 | None |
| Code layout and formatting | [Programmatic File Writing Encoding](#skill-programmatic-file-writing-encoding) | work writes or generates text programmatically | S | L2 | T1–T2 | None |
| Code layout and formatting | [Line Endings for Byte-Exact Text Artifacts](#skill-line-endings-for-byte-exact-text-artifacts) | Work produces text output whose identity is its exact byte sequence | S | IE/— | T1 | T1 |
| File reading and comparison | [File Comparison Methods](#skill-file-comparison-methods) | Work compares text or bytes | S/Code Layout and Formatting (Quick Reference) | L2 | T1 | None |
| Capitalization and naming | [Capitalization and Naming Conventions](#skill-capitalization-and-naming-conventions) | Profile scope | S/Capitalization and Naming Conventions, introductory paragraph | L2 | T1–T3 | None |
| Capitalization and naming | [Script and Function Naming: Full Explicit Form](#skill-script-and-function-naming-full-explicit-form) | Profile scope | S | L2 | T1 | None |
| Capitalization and naming | [Script and Function Naming: Approved Verbs](#skill-script-and-function-naming-approved-verbs) | Profile scope | S/Script and Function Naming: Approved Verbs. The subordinate verb-pair headings and category tables supply complementary treatments of the same verb-selection property | IE/— | T1 | T1 |
| Capitalization and naming | [Script and Function Naming: Nouns](#skill-script-and-function-naming-nouns) | Profile scope | S | L3 | T1 | None |
| Capitalization and naming | [Module Naming: Noun-Based Containers](#skill-module-naming-noun-based-containers) | module-based work | S | L3 | T1 | None |
| Capitalization and naming | [Module manifest discoverability](#skill-module-manifest-discoverability) | modern module-based work with a manifest | S/Module Naming: Noun-Based Containers, final paragraph | IE/— | T1 | T1 |
| Capitalization and naming | [Do Not Use Aliases](#skill-do-not-use-aliases) | Profile scope | S | L2 | T1 | None |
| Capitalization and naming | [Module alias exports](#skill-module-alias-exports) | modern module exports | S/Do Not Use Aliases, compatibility-alias paragraph and Exceptions | IE/— | T1 | T1 |
| Capitalization and naming | [Parameter Naming — general applicability](#skill-parameter-naming--general-applicability) | Profile scope | S/Parameter Naming | IE/— | T1 | T1 |
| Capitalization and naming | [Parameter Naming — Legacy](#skill-parameter-naming--legacy) | Legacy | S/Parameter Naming, Reference parameter names, and the v1.0 reference-parameter checklist item | L2 | T1 | None |
| Capitalization and naming | [Local Variable Naming: Type-Prefixed camelCase](#skill-local-variable-naming-type-prefixed-camelcase) | Profile scope | S | IE/— | T1–T2 | T1–T2 |
| Capitalization and naming | [Established Technical Acronyms in Local Names](#skill-established-technical-acronyms-in-local-names) | Profile scope | S | L2 | T1–T3 | None |
| Path handling | [Path and Scope Handling](#skill-path-and-scope-handling) | Profile scope | S | L3 | T1 | None |
| Path handling | [Windows repository path components](#skill-windows-repository-path-components) | Original Git repository-relative path components on Windows | S/Path and Scope Handling, Windows paragraph | L3 | T1 | None |
| Path handling | [Windows directory-walk path handling](#skill-windows-directory-walk-path-handling) | Code walks a directory tree on Windows | S/Prefer `-LiteralPath` Over `-Path` for Concrete Paths, final Windows paragraph | L3 | T1–T3 | None |
| Path handling | [Resolving Paths for .NET Static Methods](#skill-resolving-paths-for-net-static-methods) | Profile scope | S | L2 | T1–T2 | None |
| Path handling | [Prefer `-LiteralPath` Over `-Path` for Concrete Paths](#skill-prefer--literalpath-over--path-for-concrete-paths) | Profile scope | S | L3 | T1–T2 | None |
| Path handling | [Original external repository names on Linux and macOS](#skill-original-external-repository-names-on-linux-and-macos) | Linux/macOS external repository-name processing | S/Prefer `-LiteralPath` Over `-Path` for Concrete Paths, original-name paragraph | L3 | T1 | None |
| Documentation and comments | [Comment-Based Help: Structure and Format](#skill-comment-based-help-structure-and-format) | Profile scope | S/Comment-Based Help: Structure and Format. The required-section paragraph and complete example define the help result | L3 | T1–T3 | None |
| Documentation and comments | [Script-Level Help Placement](#skill-script-level-help-placement) | Profile scope | S | L2 | T1–T4 | None |
| Documentation and comments | [Comment-Based Help Spacing](#skill-comment-based-help-spacing) | Profile scope | S | L2 | T1–T5 | None |
| Documentation and comments | [Inline Comments Within `.EXAMPLE` Blocks](#skill-inline-comments-within-example-blocks) | Profile scope | S | L2 | T1 | None |
| Documentation and comments | [Help Content Quality: High Standards](#skill-help-content-quality-high-standards) | Profile scope | S/Help Content Quality: High Standards. The detailed content list completes the related help obligations | L3 | T1–T4 | U3.1 |
| Documentation and comments | [Private/Internal Helper Function Documentation](#skill-privateinternal-helper-function-documentation) | Profile scope | S | L3 | T1 | None |
| Documentation and comments | [Private helpers omitted from module exports](#skill-private-helpers-omitted-from-module-exports) | Modern module-based work | S/Private/Internal Helper Function Documentation, modern paragraph | L2 | T1 | None |
| Documentation and comments | [Inline Comments: Purpose and Placement](#skill-inline-comments-purpose-and-placement) | Profile scope | S | IE/— | T1 | T1 |
| Documentation and comments | [Structural Documentation: Regions and Licensing](#skill-structural-documentation-regions-and-licensing) | Profile scope | S | IE/— | T1 | T1 |
| Documentation and comments | [Distributable helper licensing](#skill-distributable-helper-licensing) | distributable helper functions | S/Structural Documentation: Regions and Licensing, distributable-helper paragraph | L2 | T1 | None |
| Documentation and comments | [Function and Script Versioning](#skill-function-and-script-versioning) | distributable functions and scripts | S/Function and Script Versioning | L2 | T1–T6 | None |
| Documentation and comments | [Direct release publication records](#skill-direct-release-publication-records) | direct publication for consumer use without a repository target branch | S/Function and Script Versioning, direct-release baseline bullet | L1 | T1 | None |
| Documentation and comments | [Reporting direct-release outcomes](#skill-reporting-direct-release-outcomes) | the reader reports execution or consumer adoption of a directly supplied version | S/Function and Script Versioning, direct-release baseline bullet | L3 | T1 | None |
| Documentation and comments | [Parameter Documentation Placement: Strategic Choice](#skill-parameter-documentation-placement-strategic-choice) | Profile scope | S | L2 | T1 | None |
| Documentation and comments | [Help Format Options: Comparison](#skill-help-format-options-comparison) | Legacy | S | L2 | T1 | None |
| Functions and parameter blocks | [Function Declaration and Structure — general applicability](#skill-function-declaration-and-structure--general-applicability) | Profile scope | S/Function Declaration and Structure, supplemented by its directly linked checklist requirement | IE/— | T1 | T1, U2.1 |
| Functions and parameter blocks | [Function Declaration and Structure — Legacy](#skill-function-declaration-and-structure--legacy) | Legacy | S/Function Declaration and Structure | L2 | T1–T5 | None |
| Functions and parameter blocks | [Parameter Block Design: Detailed Analysis](#skill-parameter-block-design-detailed-analysis) | Profile scope | S | IE/— | T1–T2 | T1–T2 |
| Functions and parameter blocks | [Return Semantics: Explicit Status Codes](#skill-return-semantics-explicit-status-codes) | Legacy | S/Return Semantics: Explicit Status Codes. Primary Output: Integer Status Code via `return` repeats the ordinary result | IE/— | T1 | T1 |
| Functions and parameter blocks | [Input/Output Contract: Reference Parameters](#skill-inputoutput-contract-reference-parameters) | Profile scope | S/Input/Output Contract: Reference Parameters. The `[ref]` passages in Parameter Naming, Parameter Block Design and Complex Output repeat this contract | L2 | T1 | None |
| Functions and parameter blocks | [Caller-Owned Objects and Derived Metadata](#skill-caller-owned-objects-and-derived-metadata) | Profile scope | S | IE/— | T1 | T1 |
| Functions and parameter blocks | [Pipeline Behavior: Deliberately Disabled](#skill-pipeline-behavior-deliberately-disabled) | Legacy | S | L2 | T1–T2 | None |
| Functions and parameter blocks | [Modern pipeline input support](#skill-modern-pipeline-input-support) | Modern scripts whose contract requires pipeline input | S/Pipeline Behavior: Deliberately Disabled | IE/— | T1 | T1 |
| Functions and parameter blocks | [Positional Parameter Support — Legacy](#skill-positional-parameter-support--legacy) | Legacy | S/Positional Parameter Support, opening paragraphs | L2 | T1 | None |
| Functions and parameter blocks | [Positional Parameter Support — general applicability](#skill-positional-parameter-support--general-applicability) | Profile scope | S/Positional Parameter Support, Important distinction and following syntax-exception paragraphs | L2 | T1–T2 | U4.1 |
| Functions and parameter blocks | [Documenting Positional Parameters in `.NOTES`](#skill-documenting-positional-parameters-in-notes) | Profile scope | S | L2 | T1–T2 | None |
| Functions and parameter blocks | [Enforcing a Subset-Only Positional Contract](#skill-enforcing-a-subset-only-positional-contract) | Modern advanced work documenting only a positional subset | S/[Modern] Enforcing a Subset-Only Positional Contract | L2 | T1–T2 | None |
| Modern advanced functions and scripts | [Rule: "Modern Advanced" Function/Script Requirements — general applicability](#skill-rule-modern-advanced-functionscript-requirements--general-applicability) | Profile scope | S/Rule: "Modern Advanced" Function/Script Requirements (v2.0+), opening paragraphs and trigger list | IE/— | T1 | T1 |
| Modern advanced functions and scripts | [Rule: "Modern Advanced" Function/Script Requirements — Modern](#skill-rule-modern-advanced-functionscript-requirements--modern) | Modern | S/Rule: "Modern Advanced" Function/Script Requirements (v2.0+), numbered requirements. These are requirements within the same unit, not separate procedures. The collection-streaming section repeats and illustrates the required streaming result | IE/— | T1 | T1 |
| Modern advanced functions and scripts | [Exception for Suppressing Nested Verbose Streams](#skill-exception-for-suppressing-nested-verbose-streams) | Modern work using temporary nested-command suppression | S/"Modern Advanced" Functions/Scripts: Exception for Suppressing Nested Verbose Streams | IE/— | T1 | T1 |
| Modern advanced functions and scripts | [Singular `[OutputType()]`](#skill-singular-outputtype) | Modern streaming work | S/"Modern Advanced" Functions/Scripts: Singular `[OutputType()]` | L2 | T1 | None |
| Modern advanced functions and scripts | [Handling Multiple or Dynamic Output Types](#skill-handling-multiple-or-dynamic-output-types) | Modern work | S/"Modern Advanced" Functions/Scripts: Handling Multiple or Dynamic Output Types | IE/— | T1 | T1 |
| Modern advanced functions and scripts | [Prioritizing Primary Output Types](#skill-prioritizing-primary-output-types) | Modern work using multiple output-type attributes | S/"Modern Advanced" Functions/Scripts: Prioritizing Primary Output Types | IE/— | T1 | T1 |
| Modern advanced functions and scripts | [Parameter Validation and Attributes](#skill-parameter-validation-and-attributes) | Modern | S/"Modern Advanced" Functions/Scripts: Parameter Validation and Attributes (`[Parameter()]`) | L2 | T1–T3 | None |
| Modern advanced functions and scripts | [Consuming Streaming Functions](#skill-consuming-streaming-functions) | Profile scope | S/Consuming Streaming Functions (The `0-1-Many` Problem). The detailed opening expressly includes compatible legacy streaming calls | L2 | T1–T2 | None |
| Modern advanced functions and scripts | [JSON array exception](#skill-json-array-exception) | code supporting Windows PowerShell 5.1 and parsing top-level JSON arrays | S/Consuming Streaming Functions, JSON array exception | L2 | T1–T2 | None |
| Error handling | [Core Error Suppression Mechanism](#skill-core-error-suppression-mechanism) | Legacy | S | IE/— | U5.1 | U5.1 |
| Error handling | [Reference-Comparison Example Preparation](#skill-reference-comparison-example-preparation) | Readers who run the reference-comparison examples | S/Error Detection: Reference-Based Comparison | L2 | T1 | None |
| Error handling | [Anomaly Reporting: Write-Warning for Logical Impossibilities](#skill-anomaly-reporting-write-warning-for-logical-impossibilities) | Profile scope | S | IE/— | T1 | T1 |
| Error handling | [Modern `catch` Block Requirements](#skill-modern-catch-block-requirements) | Modern | S | L3 | T1–T2 | None |
| Error handling | [Architectural Context: Library/Helper Functions vs. Higher-Level Code](#skill-architectural-context-libraryhelper-functions-vs-higher-level-code) | work using the identified nonthrowing library/helper architecture or modern orchestration | S | L3 | T1–T2 | None |
| Error handling | [Set-StrictMode placement](#skill-set-strictmode-placement) | Modern files in the profile scope | S/Set-StrictMode Placement for Standalone Scripts; Set-StrictMode Placement for Dot-Sourced Files | L2 | T1 | None |
| Error handling | [Default Pattern: `Write-Debug` + `throw`](#skill-default-pattern-write-debug--throw) | Modern | S | L2 | T1 | None |
| Error handling | [Rethrow Anti-Pattern](#skill-rethrow-anti-pattern) | Modern | S | L2 | T1 | None |
| Error handling | [Adding Context Before Rethrowing](#skill-adding-context-before-rethrowing) | Modern work adding context before original-error propagation | S | L3 | T1 | None |
| Error handling | [Wrapping Exceptions with `$PSCmdlet.ThrowTerminatingError()`](#skill-wrapping-exceptions-with-pscmdletthrowterminatingerror) | Modern advanced work wrapping exceptions | S | IE/— | T1 | T1 |
| Error handling | [Documented Non-Throwing Exception](#skill-documented-non-throwing-exception) | Modern functions intentionally handling failures without rethrowing | S/Documented Non-Throwing Exception. The general architectural discussion states the requirement for the broader library pattern. This heading defines the modern exception | L3 | T1–T2 | None |
| Error handling | [Cause-Specific Results in Non-Throwing Catches](#skill-cause-specific-results-in-non-throwing-catches) | Modern documented nonthrowing catches reporting failures | S | L3 | T1–T3 | None |
| Error handling | [Set-StrictMode Considerations for `finally` Blocks](#skill-set-strictmode-considerations-for-finally-blocks) | Modern | S | L2 | T1 | None |
| File writeability and operating-system compatibility | [File Writeability Testing — Legacy scripts](#skill-file-writeability-testing--legacy-scripts) | Legacy scripts writing file output | S/File Writeability Testing, Approaches and .NET Approach. The preflight, required helper and probe sequence jointly establish the required pre-processing result | IE/— | T1–T2 | T1–T2 |
| File writeability and operating-system compatibility | [File Writeability Testing — Modern scripts](#skill-file-writeability-testing--modern-scripts) | Modern scripts writing file output | S/File Writeability Testing and Approaches, with the applicable .NET Approach or try/catch Approach. Both methods serve the same preflight result | IE/— | T1–T2 | T1–T2 |
| File writeability and operating-system compatibility | [Operating System Compatibility Checks — PowerShell Core 6+](#skill-operating-system-compatibility-checks--powershell-core-6) | platform-specific work targeting only PowerShell Core 6.0+ | S/Operating System Compatibility Checks and PowerShell Core 6.0+ OS Detection. The latter supplies the prescribed detection method for the required early check | L3 | T1 | None |
| File writeability and operating-system compatibility | [Operating System Compatibility Checks — PowerShell earlier than 6.0](#skill-operating-system-compatibility-checks--powershell-earlier-than-60) | platform-specific work supporting PowerShell earlier than 6.0, including versions 1.0–5.1 | S/Operating System Compatibility Checks and Cross-Version OS Detection. The explicit older-than-6.0 condition establishes the coverage | L3 | T1 | None |
| File writeability and operating-system compatibility | [Error Handling for Wrong OS](#skill-error-handling-for-wrong-os) | platform-specific scripts or functions | S | L3 | T1 | None |
| Language interoperability and .NET | [Conditional .NET Feature Usage: Progressive Enhancement](#skill-conditional-net-feature-usage-progressive-enhancement) | Profile scope | S/Conditional .NET Feature Usage: Progressive Enhancement. The .NET Type Usage Summary repeats the `BigInteger` restriction | L2 | T1 | None |
| Language interoperability and .NET | [.NET Interop Patterns: Safe and Documented](#skill-net-interop-patterns-safe-and-documented) | Profile scope | S/.NET Interop Patterns: Safe and Documented | L3 | T1–T2 | None |
| Language interoperability and .NET | [String Comparison for Keys and Identity](#skill-string-comparison-for-keys-and-identity) | Profile scope | S | L3 | T1–T2 | None |
| Language interoperability and .NET | [Ordering Distinct String Keys](#skill-ordering-distinct-string-keys) | Profile scope | S | L3 | T1–T3 | None |
| Output formatting and streams | [Stream Usage: Clear Mapping](#skill-stream-usage-clear-mapping) | Profile scope | S | L2 | T1 | None |
| Output formatting and streams | [Stream Usage: legacy success output](#skill-stream-usage-legacy-success-output) | Legacy | S/Stream Usage: Clear Mapping, final sentence | L2 | T1 | None |
| Output formatting and streams | [Choosing Between Warning and Debug Streams](#skill-choosing-between-warning-and-debug-streams) | Profile scope | S | L2 | T1 | None |
| Output formatting and streams | [Suppression of Method Output](#skill-suppression-of-method-output) | Profile scope | S | L2 | T1 | None |
| Output formatting and streams | [Sensitive Data in Verbose and Debug Streams](#skill-sensitive-data-in-verbose-and-debug-streams) | Profile scope | S | L3 | T1–T4 | None |
| Output formatting and streams | [Performance-Sensitive Verbose and Debug in Hot Paths](#skill-performance-sensitive-verbose-and-debug-in-hot-paths) | Modern work | S/Performance-Sensitive `Write-Verbose` / `Write-Debug` in Hot Paths | L2 | T1 | None |
| Testing with Pester | [Testing with Pester](#skill-testing-with-pester) | testability is a project requirement and new functions are introduced | S/Testing (Quick Reference) | L3 | T1 | None |
| Testing with Pester | [Pester 6.3.0 installation, host and release verification](#skill-pester-630-installation-host-and-release-verification) | preparing or running Pester tests | S/Testing with Pester, Pester 6.3.0 Syntax and Host Requirements, and Running Pester Tests, opening verification procedure. These units assign installation, selection and verification as an ordered prerequisite to execution | L2 | T1–T5 | None |
| Testing with Pester | [Pester 6.3.0 Syntax and Host Requirements](#skill-pester-630-syntax-and-host-requirements) | Pester test authoring | S/Pester 6.3.0 Syntax and Host Requirements, block table, discovery paragraphs and syntax list | IE/— | T1–T2 | T1–T2 |
| Testing with Pester | [Test File Naming and Location](#skill-test-file-naming-and-location) | Pester test files | S | L2 | T1–T3 | None |
| Testing with Pester | [Test File Dot-Sourcing Pattern](#skill-test-file-dot-sourcing-pattern) | Pester tests dot-sourcing scripts | S/Test File Dot-Sourcing Pattern. Pester 6.3.0 Syntax and Host Requirements supplies the setup location for the same required loading procedure | L2 | T1–T2 | None |
| Testing with Pester | [Module Identity in Tests](#skill-module-identity-in-tests) | Pester module tests | S/Module Identity in Tests. The result of independent artifact selection is an input to the subsequent import and identity checks | IE/— | T1 | T1 |
| Testing with Pester | [Test Structure: Arrange-Act-Assert](#skill-test-structure-arrange-act-assert) | Pester test authoring | S/Test Structure: Arrange-Act-Assert. Its numbered procedure specifies the ordered construction of each test | L3 | T1–T2 | None |
| Testing with Pester | [Behavioral and Structural Assertions](#skill-behavioral-and-structural-assertions) | Pester test authoring | S | IE/— | T1 | T1 |
| Testing with Pester | [Focused Pester Examples](#skill-focused-pester-examples) | using the specified capture-observation demonstration or adapting its fixture | S/Focused Pester Examples. These instructions are limited to that demonstration | L3 | T1–T3 | None |
| Testing with Pester | [Defensive Assertions Before Iteration and Indexing](#skill-defensive-assertions-before-iteration-and-indexing) | Pester test authoring | S/Defensive Assertions Before Iteration and Indexing. The numbered properties are separately assessable parts of the prescribed pre-assertion sequence | L2 | T1–T4 | None |
| Testing with Pester | [Checking Tests Against Deliberate Changes — bug-fix and external-input tests](#skill-checking-tests-against-deliberate-changes--bug-fix-and-external-input-tests) | tests for a bug fix or outside-input handling | S/Checking Tests Against Deliberate Changes. Baseline, mutation, alternative and retention checks are an expressly ordered workflow. The records and independently assessable outcomes remain separate tasks | IE/— | T1–T3 | T1–T3 |
| Testing with Pester | [Checking Tests Against Deliberate Changes — executable-input tests](#skill-checking-tests-against-deliberate-changes--executable-input-tests) | tests checking whether input executes | S/Checking Tests Against Deliberate Changes, marker paragraph and following fixture instructions | L3 | T1–T2 | None |
| Testing with Pester | [Asserting Successful Execution With Should -Not -Throw](#skill-asserting-successful-execution-with-should--not--throw) | Pester tests of successful execution or specific expected failure | S/Asserting Successful Execution With Should -Not -Throw. Success and specific failure are treatments of the requested exception assertion | L3 | T1 | None |
| Testing with Pester | [Testing Return Code Conventions](#skill-testing-return-code-conventions) | Pester tests for functions or scripts returning structured data instead of status codes | S/Testing Return Code Conventions, note for object returns | L3 | T1 | None |
| Testing with Pester | [Functions Returning Integer Status Codes](#skill-functions-returning-integer-status-codes) | Pester tests for integer-status functions and applicable scripts | S/Testing Return Code Conventions and Functions Returning Integer Status Codes. The former establishes coverage and the latter defines the case requirements | L3 | T1–T3 | None |
| Testing with Pester | [`Test-*` Functions Returning Boolean](#skill-test--functions-returning-boolean) | Pester tests of Boolean-returning `Test-*` functions | S | L3 | T1–T2 | None |
| Testing with Pester | [Testing Property Names on PSCustomObject](#skill-testing-property-names-on-pscustomobject) | Pester test authoring | S | L2 | T1 | None |
| Testing with Pester | [Testing Strongly-Typed Array Properties](#skill-testing-strongly-typed-array-properties) | Pester test authoring | S | L2 | T1–T3 | None |
| Testing with Pester | [Mocking External Dependencies](#skill-mocking-external-dependencies) | Pester tests with external dependencies or mock verification | S | L3 | T1–T3 | None |
| Testing with Pester | [Asserting Query and Command Strings Sent to Mocks](#skill-asserting-query-and-command-strings-sent-to-mocks) | tests of externally parsed or validated composed strings sent to mocks | S/Asserting Query and Command Strings Sent to Mocks. Capture and paired-count verification are alternative methods of establishing the emitted-string contract | L3 | T1–T5 | None |
| PSScriptAnalyzer and CI integration | [PSScriptAnalyzer CI Diagnostic Output — integration or local output](#skill-psscriptanalyzer-ci-diagnostic-output--integration-or-local-output) | PSScriptAnalyzer diagnostic integration or local diagnostic presentation | S/PSScriptAnalyzer CI Diagnostic Output | L2 | T1 | None |
| PSScriptAnalyzer and CI integration | [PSScriptAnalyzer CI Diagnostic Output — host-native CI diagnostics](#skill-psscriptanalyzer-ci-diagnostic-output--host-native-ci-diagnostics) | emitting host-native analyzer diagnostics in CI | S/PSScriptAnalyzer CI Diagnostic Output, first two paragraphs | L3 | T1–T2 | None |
| PSScriptAnalyzer and CI integration | [PSScriptAnalyzer CI Diagnostic Output — plain CI log output](#skill-psscriptanalyzer-ci-diagnostic-output--plain-ci-log-output) | plain analyzer diagnostics are written to CI logs, including fallback and supplementary output | S/PSScriptAnalyzer CI Diagnostic Output, third and fourth paragraphs | L3 | T1–T4 | None |
| PSScriptAnalyzer and CI integration | [PSScriptAnalyzer Severity Filters and Parse Errors — CI gating](#skill-psscriptanalyzer-severity-filters-and-parse-errors--ci-gating) | PSScriptAnalyzer CI gating | S/PSScriptAnalyzer Severity Filters and Parse Errors, first requirement group | L3 | T1–T2 | None |
| PSScriptAnalyzer and CI integration | [PSScriptAnalyzer Severity Filters and Parse Errors — PSScriptAnalyzer settings in use](#skill-psscriptanalyzer-severity-filters-and-parse-errors--psscriptanalyzer-settings-in-use) | PSScriptAnalyzer settings in use | S/PSScriptAnalyzer Severity Filters and Parse Errors, second requirement group | L3 | T1 | None |
| PSScriptAnalyzer and CI integration | [Running Pester Tests — project-owned CI](#skill-running-pester-tests--project-owned-ci) | project-owned Pester CI discovery and execution | S/Running Pester Tests. Discovery, skipping, container construction and execution use the same required file list. The explicit workflow and input dependency keep those properties together | L3 | T1–T6 | None |
| PSScriptAnalyzer and CI integration | [Running Pester Tests — interactive examples](#skill-running-pester-tests--interactive-examples) | interactive Pester examples | S/Running Pester Tests, CI failure-handling paragraph | L2 | T1 | None |
| PSScriptAnalyzer and CI integration | [Running Pester Tests — result or coverage reporting](#skill-running-pester-tests--result-or-coverage-reporting) | Pester result-reporting or coverage examples using these features | S/Running Pester Tests, final prose paragraph before the compliant CI example | L3 | T1 | None |
| Performance, security and other requirements | [Captured State in Long-Lived Closures](#skill-captured-state-in-long-lived-closures) | Modern work using long-lived closures | S | IE/— | T1 | T1 |
| Performance, security and other requirements | [Literal Non-Path Names](#skill-literal-non-path-names) | Profile scope | S | L3 | T1–T4 | None |
| Performance, security and other requirements | [Symlink Targets and Repository Containment](#skill-symlink-targets-and-repository-containment) | Modern Linux/macOS containment and link-target handling | S/Symlink Targets and Repository Containment, first and final paragraphs | L3 | T1–T4 | None |

## Task Evidence

### General reader tasks

#### Skill: Applicability and Portability

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Observe applicable repository-wide instructions** | IE/— | G | The adopting instructions and their substantive requirements are unknown. |
| **T2: Resolve actual conflicts using documented repository precedence** | IE/— | G | The precedence rules are unknown. The guide assigns no independent authority to set them. |

#### Skill: Keywords

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Justify departures from SHOULD or RECOMMENDED practices** | IE/— | G | Neither the required substance nor the acceptance standard for a justification is supplied. A separate written record is not expressly required. |

### Code layout and formatting

#### Skill: Indentation Rules

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Indent every logical block with four spaces per level, without tabs** | L2 | G | Recognize blocks and nesting depth. |

#### Skill: Brace Placement (OTBS)

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Place opening braces at statement ends** | L2 | G | Recognize applicable statements and script blocks, including switch clauses. |
| **T2: Start bodies and aligned closing braces on the prescribed lines, respecting the whitespace-only empty-block exception** | L2 | G | Distinguish empty, commented and nonempty blocks and apply the layout. |
| **T3: Place explanations for compact empty blocks before the block or after its closing brace** | L2 | G | Identify explanatory comments and apply the permitted positions. |

#### Skill: Exception: catch, finally, and else Keywords

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Keep `catch`, `finally`, `else` and `elseif` on the preceding closing-brace line** | L2 | G: S/Exception: catch, finally, and else Keywords, compliant clause example; Keywords Quick Reference | Recognize connected clauses. |

#### Skill: Operator Spacing and Alignment

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Avoid unnecessary interior spacing in parentheses, brackets and subexpressions** | IE/— | G | The guide does not settle which interior spaces are necessary in the full scope. |

#### Skill: Editor and Analyzer Settings

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Verify effective settings with supported versions** | IE/— | G | The actual configurations, supported version set and acceptance requirements for settings beyond the detailed rules are unknown. |

#### Skill: Brace Enforcement with PSScriptAnalyzer

**Note:** The severity-filter obligations are recorded under their own applicable conditions below.

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Check representative code for brace placement and alignment independently of running the rules** | IE/— | G | The source does not establish what constitutes representative coverage. |
| **T2: Use multiline form for empty blocks when the project requires zero brace diagnostics** | L2 | G: S/Editor and Analyzer Settings, Brace Enforcement with PSScriptAnalyzer | Identify the adopted zero-diagnostic project requirement and apply the specified empty-block form. |

#### Skill: Line Length and Wrapping — general rule

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Observe the 114-source-character recommendation and apply item-specific splitting exceptions** | IE/— | G | Counting is fixed. Whether splitting impairs use and when prose wrapping is practical are not fully established. |
| **T2: Keep fitting statements together or split them according to readability and logical grouping** | IE/— | G | The source gives considerations and examples without settling or delegating the clarity standard. |

#### Skill: Line Length and Wrapping — PSScriptAnalyzer adopted

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Enable and select `PSAvoidLongLines` with `MaximumLineLength = 114`** | L2 | G | Locate the effective settings and apply the fixed configuration. |

#### Skill: Multi-line Method Indentation

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Indent wrapped arguments one level inside the call** | L2 | G | Recognize nested call and cast parentheses. |
| **T2: Add the further level for multiline script-block and hashtable arguments** | L2 | G | Identify argument constructs and nesting. |

#### Skill: Blank Line Usage

**Note:** Region use is treated under the more complete structural-documentation requirement.

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Use single blank lines to group related logic sparingly within functions** | IE/— | G | The supplied examples do not settle relatedness or the standard for sparing use. |

#### Skill: Trailing Whitespace — general rule

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Remove spaces and tabs at line ends** | L1 | G | The literal characters and positions determine the edit. |

#### Skill: Trailing Whitespace — automatic editor cleanup

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Configure removal of trailing whitespace on save** | L2 | G | Find the corresponding editor setting. The guide supplies the desired behavior. |

#### Skill: Final Newline and Script Line Endings

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Apply the adopting repository's intentionally empty-file policy** | IE/— | G | That policy is unknown. |

#### Skill: Script line-ending convention

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Apply the selected script convention consistently** | L2 | G | Retrieve the selected convention and identify departures. |

#### Skill: Byte-exact artifact conventions

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Preserve the contract's final bytes and line-ending requirements** | IE/— | G | The external artifact contract is unknown. The profile limits its supported line-ending result to the guide's mandatory LF normalization. |
| **T2: Preserve the contract's encoding and BOM requirements** | IE/— | G | The artifact's encoding and BOM contract is unknown. |

#### Skill: Variable Delimiting in Strings

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Delimit variables in expandable strings using `${}` or the supplied formatting alternative** | L2 | G | Recognize interpolation boundaries and punctuation. The direct brace form supplies a sufficient treatment. |

#### Skill: String Formatting in Cmdlet Arguments

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Keep `-f` inside argument-expression parentheses or precompute the formatted argument** | L2 | G: S/String Formatting in Cmdlet Arguments (`-f` Scoping), compliant cmdlet-call example | Identify the expression boundary and move the operator into the prescribed scope. |

#### Skill: File Encoding

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Save `.ps1` files as BOM-less UTF-8, applying the Windows PowerShell/non-ASCII exception** | L2 | G | Identify non-ASCII content and target compatibility. The BOM-bearing treatment is fully specified for retained non-ASCII content. |
| **T2: Configure the editor's default `.ps1` encoding as BOM-less UTF-8** | L2 | G | Locate and set the relevant preference. |
| **T3: Present tool-specific examples as examples without assuming universal environment behavior** | L2 | G | Identify environment-specific examples and qualify their status. |

#### Skill: Programmatic File Writing Encoding

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Specify output encoding explicitly, including `-Encoding` on applicable cmdlets** | L2 | G | Locate output operations and supply the required encoding argument. |
| **T2: Use the .NET encoding-object pattern for cross-version BOM-less UTF-8 and restrict `utf8NoBOM` as specified** | L2 | G | Classify runtime support and substitute the supplied pattern. |

#### Skill: File Comparison Methods

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Select the text or byte reading API required by the comparison contract** | L2 | G: S/Code Layout and Formatting (Quick Reference); Line Endings for Byte-Exact Text Artifacts | Classify the comparison as text-level under a fixed encoding/BOM convention or true byte-for-byte identity, then use the prescribed API. |

#### Skill: Line Endings for Byte-Exact Text Artifacts

**Note:** The .NET path-conversion requirement remains applicable wherever those APIs are used

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Produce byte-exact text artifacts under LF-normalization and artifact-contract line-ending rules** | IE/— | G: S/Final Newline and Script Line Endings; Line Endings for Byte-Exact Text Artifacts | The guide requires LF normalization at serialization and says the separate artifact contract governs final bytes. It does not state how to comply when a contract requires incompatible line endings; no precedence or permitted transformation is supplied. |

### Capitalization and naming

#### Skill: Capitalization and Naming Conventions

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Use PascalCase for public identifiers** | L2 | G | Identify public functions, parameters and properties. |
| **T2: Use lowercase PowerShell keywords** | L2 | G | Recognize keyword uses. |
| **T3: Use lowercase operators** | L2 | G | Recognize operators. |

#### Skill: Script and Function Naming: Full Explicit Form

**Note:** No corresponding standalone script filename rule is stated in this section.

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Give functions the explicit PascalCase Verb-Noun form** | L2 | G | Identify function declarations and apply the prescribed structure. |

#### Skill: Script and Function Naming: Approved Verbs

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Choose an approved action verb, replacing an unapproved one with the closest approved alternative** | IE/— | G: S/Script and Function Naming: Approved Verbs; Similar Verbs for Different Actions | Run `Get-Verb`, classify the action and apply the supplied mappings. The guide does not settle selection among equally plausible unmapped alternatives or define the general closest-match criterion. |

#### Skill: Script and Function Naming: Nouns

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Name the type of object the function operates on** | L3 | G | Compose the noun or noun phrase corresponding to the operation's object type. |

#### Skill: Module Naming: Noun-Based Containers

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Construct a noun or noun-phrase container name without substituting a search-oriented action name** | L3 | G | Devise a container name representing the module. |

#### Skill: Module manifest discoverability

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Populate manifest `Tags` aggressively with relevant discovery keywords, including verbs** | IE/— | G | The guide supplies the purpose but leaves relevance and sufficient breadth undefined. |

#### Skill: Do Not Use Aliases

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Use full command names without code aliases or abbreviated forms** | L2 | G | Identify aliases and abbreviations and retrieve the full commands. |

#### Skill: Module alias exports

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Restrict exported aliases to genuine interactive shortcuts, excluding compatibility bridges and masked unapproved verbs** | IE/— | G | The prohibitions are explicit. The criterion for genuine interactive convenience is not established. |

#### Skill: Parameter Naming — general applicability

**Note:** The public PascalCase obligation is recorded under the general capitalization rule.

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Give parameters highly descriptive names** | IE/— | G | No standard for sufficient descriptiveness is supplied. |

#### Skill: Parameter Naming — Legacy

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Prefix reference parameters with `ReferenceTo`** | L2 | G | Identify `[ref]` parameters and apply the prescribed prefix. |

#### Skill: Local Variable Naming: Type-Prefixed camelCase

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Use additional descriptive prefixes only when they provide immediate type clarity** | IE/— | G | The examples do not establish the criterion for clarity of a new prefix. |
| **T2: Choose a descriptive, fully spelled-out name after the prefix** | IE/— | G | Spelling is constrained, but sufficient descriptive content is not defined. |

#### Skill: Established Technical Acronyms in Local Names

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Use only established technical acronyms for the intended meaning, spelling out ambiguous and team-only shorthand** | L2 | G | Retrieve the relevant specification, language or official API usage. |
| **T2: Apply the prescribed acronym casing while retaining the type prefix** | L2 | G | Classify genuine two-letter acronyms, longer acronyms, `Id`, `Ok` and ordinary word parts. |
| **T3: Preserve established command spelling** | L2 | G | Identify command references and retrieve the established spelling. |

### Path handling

#### Skill: Path and Scope Handling

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Avoid working-directory-dependent paths and `~`, retaining deterministic anchoring** | L3 | G | Determine the intended base and construct a deterministic path. |

#### Skill: Windows repository path components

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Validate original Git repository-relative path components before normalization or provider/.NET use** | L3 | G: S/Path and Scope Handling, Windows paragraph | Construct validation covering the supplied invalid characters, trailing periods/spaces, control characters and reserved device stems with extensions. |

#### Skill: Windows directory-walk path handling

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Build walked relative paths from original listed entry names** | L3 | G: S/Prefer `-LiteralPath` Over `-Path` for Concrete Paths, final Windows paragraph | Implement path construction that preserves each original listed name without normalization. |
| **T2: Validate every original listed name before provider or .NET use** | L3 | G: S/Path and Scope Handling, Windows paragraph; Prefer `-LiteralPath` Over `-Path` for Concrete Paths, final Windows paragraph | Implement the component checks and reject unsafe names before reuse. |
| **T3: Report each unsafe listed name using its original spelling** | L3 | G: S/Prefer `-LiteralPath` Over `-Path` for Concrete Paths, final Windows paragraph | Implement reporting that preserves each unsafe name's original spelling. |

#### Skill: Resolving Paths for .NET Static Methods

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Convert unresolved PowerShell paths to absolute filesystem paths before .NET file operations using `GetUnresolvedProviderPathFromPSPath()`** | L2 | G | Locate unresolved API arguments and apply the prescribed conversion. |
| **T2: Exclude non-FileSystem provider paths from `System.IO.*` operations** | L2 | G | Recognize the provider and apply the prohibition. |

#### Skill: Prefer `-LiteralPath` Over `-Path` for Concrete Paths

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Verify exact target resolution and fail closed where a skipped item can hide failure** | L3 | G: S | Construct an intended-item comparison and failure path using `Resolve-Path -Path`. |
| **T2: Handle untrusted literal wildcard characters during item creation** | L3 | G: S | Construct validation, rejection or a literal .NET creation operation. |

#### Skill: Original external repository names on Linux and macOS

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Check original external names before provider use and report literal-backslash names without reading them through the provider** | L3 | G: S | Implement the pre-resolution check and preserve the reported source spelling. |

### Documentation and comments

#### Skill: Comment-Based Help: Structure and Format

**Note:** The more specific example, output, positional, version and private-helper requirements are handled separately. The section does not establish an implementation requirement for the example conversion function.

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Compose the synopsis and behavioral description** | L3 | G | Describe the actual purpose and behavior of the covered code. |
| **T2: Document each declared parameter's contract** | L3 | G | Compose descriptions corresponding to the actual parameters. |
| **T3: Document accepted pipeline inputs or their absence** | L3 | G | Express the function's or script's input behavior. |

#### Skill: Script-Level Help Placement

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Place script help at the top, allowing only comments and empty lines before it** | L2 | G | Recognize header components. |
| **T2: Separate preceding non-help comments and following `#requires` directives by physically empty lines** | L2 | G | Distinguish empty lines from comment lines. |
| **T3: Place supported `using` statements after help and before parameter attributes and `param`** | L2 | G | Classify header ordering and target support. |
| **T4: Leave at least two empty lines before an immediately following function declaration** | L2 | G | Recognize the declaration and count physically empty lines. |

#### Skill: Comment-Based Help Spacing

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Use exactly one correctly indented comment blank line between top-level sections, including repeated parameter and example sections** | L2 | G | Identify section boundaries. |
| **T2: Avoid comment blanks before the first keyword and immediately after a keyword starting consecutive content** | L2 | G | Recognize the applicable positions. |
| **T3: Keep wrapped lines of one paragraph together** | L2 | G | Identify paragraph continuity. |
| **T4: Separate executable examples from rendered explanations with one comment blank line** | L2 | G: S/Comment-Based Help Spacing; .EXAMPLE | Distinguish code from explanations. |
| **T5: Separate distinct `.NOTES` groups with one comment blank line** | L2 | G | Identify note groups and apply the prescribed separator. |

#### Skill: Inline Comments Within `.EXAMPLE` Blocks

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Use exactly `# # <text>` for rendered explanatory and output-description lines** | L2 | G: S/Inline Comments Within `.EXAMPLE` Blocks, exact two-`#` requirement | Classify rendered comments within examples. |

#### Skill: Help Content Quality: High Standards

**Note:** The positional-ordering and version duties point to their more specific requirements below.

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Document every possible output or return value with its exact type and meaning in `.OUTPUTS`** | L3 | G | Determine the output contract and compose its description. |
| **T2: Supply the full integer-code-to-meaning mapping when applicable** | L3 | G | Establish the actual partial-success meanings and express the mapping. |
| **T3: Provide multiple `.EXAMPLE` blocks with input, output and explanation, covering the output behavior** | L3 | G | Construct examples and explanations for the documented behavior. |
| **T4: Cover applicable valid, invalid-segment, overflow and excess-part cases in examples** | L3 | G | Design examples exercising the applicable cases. |

#### Skill: Private/Internal Helper Function Documentation

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: When claiming distributability despite unclear reuse intent, document cross-project intent or apply the internal-helper treatment** | L3 | G | Construct the reuse statement when taking that exemption route. |
| **T2: Apply the supplied private-helper banner to internal-helper `.NOTES`** | L2 | G: S/Private/Internal Helper Function Documentation, compliant private-helper banner example | Identify internal helpers and apply the example's stated non-public status and change warning. |

#### Skill: Private helpers omitted from module exports

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Apply internal-helper documentation treatment to intentionally omitted `FunctionsToExport` entries unless the distributable exemption applies** | L2 | G | Compare function identity with manifest export selection and apply the explicit exception. |

#### Skill: Inline Comments: Purpose and Placement

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Restrict inline comments to non-obvious behavior** | IE/— | G | The standard for non-obvious behavior is unspecified. |

#### Skill: Structural Documentation: Regions and Licensing

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Use regions to group related elements where folding improves navigation** | IE/— | G: S/Structural Documentation: Regions and Licensing; Blank Line Usage | The threshold for beneficial folding or a sufficiently cohesive group is unspecified. |

#### Skill: Distributable helper licensing

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Provide a per-function license region in declaration, help, `param()`, license order** | L2 | G | Recognize the required elements and apply the order. Selection or drafting of a license is not assigned. |

#### Skill: Function and Script Versioning

**Condition:** Distributable functions and scripts. The separate scope question for nondistributable work is recorded in U3.

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Include a `[System.Version]`-compatible `Major.Minor.Build.Revision` value in `.NOTES`** | L2 | G: S/Function and Script Versioning, opening paragraph | Identify the applicable help and render the supplied format. |
| **T2: Determine the previous publication baseline, excluding drafts, backups and review-only copies** | L2 | G: S/Function and Script Versioning, publication-baseline bullets | Distinguish target-branch versions, deliberate consumer supply and work in progress. |
| **T3: Increment Major for breaking changes** | L2 | G: S/Function and Script Versioning, Major bullet | Classify the effect on existing interfaces and consumers. |
| **T4: Increment Minor for non-breaking features and function changes** | L2 | G: S/Function and Script Versioning, Minor bullet | Identify qualifying additions and behavior-preserving improvements. |
| **T5: Set Build to the current modification date in `YYYYMMDD`** | L2 | G: S/Function and Script Versioning, Build bullet and compliant example instruction | Obtain the current date and identify the modified version field. |
| **T6: Reset Revision for a changed prefix or new publication; otherwise increment the prior published revision** | L2 | G: S/Function and Script Versioning, Revision bullet and event table | Compare published version components and apply the stated branching rule. |

The guide does not establish a universal initial Major or Minor number.

#### Skill: Direct release publication records

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Record the identified version supplied for consumer use** | L1 | G | Copy the already determined supplied version. The record does not require a separate explanation. |

#### Skill: Reporting direct-release outcomes

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Verify the specific execution or adoption outcome separately from supply** | L3 | G | Establish evidence of the particular outcome. Publication alone does not establish it, and the verification method is open. |

#### Skill: Parameter Documentation Placement: Strategic Choice

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Centralize parameter help in the help block without duplicating it above individual parameters** | L2 | G | Identify parameter descriptions and their locations. |

#### Skill: Help Format Options: Comparison

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Use single-line comments for general comments as well as help, excluding block comments** | L2 | G | Recognize comment delimiters and convert applicable comments to the prescribed form. |

### Functions and parameter blocks

#### Skill: Function Declaration and Structure — general applicability

**Note:** The template's explicit-return and status-output scope is addressed in U2.

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Design atomic, reusable, single-purpose functions** | IE/— | G | The source does not settle the boundary for atomicity, adequate reuse or a single purpose. |

#### Skill: Function Declaration and Structure — Legacy

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Use the simple `function` declaration and `param()` block** | L2 | G | Recognize the applicable declaration form. |
| **T2: Exclude `[CmdletBinding()]`** | L2 | G | Identify the attribute. |
| **T3: Exclude `[OutputType()]`** | L2 | G | Identify the attribute. |
| **T4: Exclude `begin/process/end` layouts** | L2 | G | Recognize pipeline-block constructs. |
| **T5: Use an explicit `return` for each single-value function result** | L2 | G: S/Function Declaration and Structure, key characteristic 3; Functions and Parameter Blocks (Quick Reference), v1.0 explicit-return rule | Identify the single-value result and apply the required return form. Selection of an integer status code is assessed separately under *Return Semantics: Explicit Status Codes*. |

#### Skill: Parameter Block Design: Detailed Analysis

**Note:** Parameter documentation and reference-output obligations are recorded at their more specific homes.

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Supply defaults where appropriate** | IE/— | G | The source does not settle when a default is appropriate or what behavior is predictable enough. |
| **T2: Restrict incompatible-type polymorphism to sparing use required by the function's core purpose** | IE/— | G | The guide does not establish the sparing-use threshold. |

#### Skill: Return Semantics: Explicit Status Codes

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Return the required status or qualifying `Test-*` Boolean result** | IE/— | G | Success and failure mappings are fixed. The source does not establish the general choice among codes 1–5 or the standard for reasonably anticipated, practically significant errors in the Boolean exception. |

#### Skill: Input/Output Contract: Reference Parameters

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Use `[ref]` for required caller write-back and exclude ordinary unmodified complex inputs** | L2 | G: S/Input/Output Contract: Reference Parameters; Parameter Naming | Distinguish output write-back from passing an existing object without modification. |

#### Skill: Caller-Owned Objects and Derived Metadata

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Make repeated calls behave predictably** | IE/— | G: S/Caller-Owned Objects and Derived Metadata; Metadata | The alternatives are described, but a general standard for predictability is not supplied. |

#### Skill: Pipeline Behavior: Deliberately Disabled

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Reject pipeline input without `ValueFromPipeline` or `process` support** | L2 | G | Recognize pipeline support mechanisms and omit them. |
| **T2: State `None` in `.INPUTS`** | L2 | G | Identify the corresponding help section and supply the fixed content. |

#### Skill: Modern pipeline input support

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Add pipeline input support when needed in scripts requiring modern PowerShell** | IE/— | G: S/Pipeline Behavior: Deliberately Disabled, final sentence | The guide gives no criterion for when pipeline input is needed or what input contract is required. This is a stable conditional task with an undefined criterion, not an unresolved placement. |

#### Skill: Positional Parameter Support — Legacy

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Provide positional binding in declaration order for v1.0 usability** | L2 | G | Identify the declaration order and provide the described binding behavior. |

#### Skill: Positional Parameter Support — general applicability

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Use named call arguments except the permitted single positional message or payload** | L2 | G | Recognize call arguments, allowed `Write-*` commands, target availability, the `Write-Error` message-only case and excluded commands. |
| **T2: Name additional options and common parameters** | L2 | G | Identify options and their canonical parameter names. |

#### Skill: Documenting Positional Parameters in `.NOTES`

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Document positional support and ordering using the recommended multiline format** | L2 | G: S | Retrieve declared positions and names, omit the dash and apply the supplied layout. The guide also permits a terse form. |
| **T2: Identify internal-only changeable versus stable distributable contracts in positional documentation** | L2 | G: S | Classify the helper and apply the prescribed contract statement. |

#### Skill: Enforcing a Subset-Only Positional Contract

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Disable implicit positional binding** | L2 | G | Identify subset-only contracts and apply `PositionalBinding = $false`. |
| **T2: Apply explicit `Position` attributes only to intended positional parameters** | L2 | G | Match documented positions to actual declarations. |

### Modern advanced functions and scripts

#### Skill: Rule: "Modern Advanced" Function/Script Requirements — general applicability

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Select the legacy-compatible default or required modern advanced style** | IE/— | G | Dependency and feature availability can be established. The source does not settle what counts as a reasonable alternative for preserving v1.0 compatibility. |

#### Skill: Rule: "Modern Advanced" Function/Script Requirements — Modern

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Provide useful operational progress at meaningful stages and apply the silent-helper qualification** | IE/— | G | The standard for useful diagnostics and meaningful stages is unspecified. |

#### Skill: Exception for Suppressing Nested Verbose Streams

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Limit suppression to the documented necessary, noisy nested-command situation** | IE/— | G | The source does not define when noise warrants suppression. |

#### Skill: Singular `[OutputType()]`

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Declare the singular streamed object type without substituting its plural array type** | L2 | G: S | Distinguish each emitted object's type from the caller's collected result. |

#### Skill: Handling Multiple or Dynamic Output Types

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Use generic `System.Object` only as a last resort for genuinely unpredictable output** | IE/— | G | The source does not settle when the available alternatives have been sufficiently exhausted. |

#### Skill: Prioritizing Primary Output Types

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Prioritize primary high-level return types without requiring an exhaustive incidental scalar list** | IE/— | G | The general standard for deciding which results are sufficiently primary or important is unknown. |

#### Skill: Parameter Validation and Attributes

**Note:** The operational contract is an input to these rules. The guide does not independently assign invention of the application's domain limits.

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Apply mandatory binding only to required operational inputs, preserving safe-wrapper and graceful-default behavior** | L2 | G: S | Determine whether the contract can function without the value. |
| **T2: Apply `ValidateNotNullOrEmpty` for optional-but-nonempty and qualifying mandatory string inputs** | L2 | G: S | Identify nonempty-value dependencies. |
| **T3: Apply `ValidateRange` to constrained numeric domains, using natural bounds or the specified type maximum** | L2 | G: S | Retrieve domain and type bounds and apply the given mapping. |

#### Skill: Consuming Streaming Functions

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Wrap streaming calls in `@(...)` to preserve array results** | L2 | G: S | Identify streaming calls and apply the supplied wrapper. |
| **T2: Use the same array-preserving form in help examples** | L2 | G: S | Identify the demonstrated calls and apply the default representation. |

#### Skill: JSON array exception

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Check `NoEnumerate` capability directly and use it when available, without a version comparison** | L2 | G: S | Inspect the command parameter set and follow the supplied branches. |
| **T2: Preserve the top-level array as one object in one variable and enumerate once without extra wrapping or flattening** | L2 | G: S | Recognize the array boundary and apply the stated treatment. |

### Error handling

#### Skill: Core Error Suppression Mechanism

**Condition:** Legacy work that uses the v1.0 error-suppression mechanism.

**Note:** U5 records the disputed scope and placement of the atomic conversion/error-detection procedure. This skill's outcome is Insufficient evidence because that unresolved task could join it under one supported reading.

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Include one empty function-scope `trap { }` in each v1.0-targeted function** | L2 | G: S/Core Error Suppression Mechanism | Identify each v1.0-targeted function and apply the specified function-scope trap. This is one obligation per function. |

#### Skill: Reference-Comparison Example Preparation

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Load both linked helper definitions before running the reference-comparison examples** | L2 | G: S/Error Detection: Reference-Based Comparison, helper prerequisite | Retrieve the two named helper definitions from their linked sources and load them before executing the examples. The guide supplies the exact helpers and locations but not a loading command. |

#### Skill: Anomaly Reporting: Write-Warning for Logical Impossibilities

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Report logical impossibilities sparingly through `Write-Warning`** | IE/— | G | Contract violations are identified as the target, but the sparing-use standard is unknown. |

#### Skill: Modern `catch` Block Requirements

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Provide nonempty catch handling** | L3 | G: S | Construct the applicable handling body under the documented failure contract. |
| **T2: Fail closed for failed reads that could conceal validation or security inputs** | L3 | G: S | Implement propagation or an explicit documented failure result. |

#### Skill: Architectural Context: Library/Helper Functions vs. Higher-Level Code

**Note:** The more specific modern exception conditions and their associated documentation are below.

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Implement the library/helper nonthrowing contract through defined failure communication** | L3 | G | Construct the internal handling and defined result mechanism. |
| **T2: Document nonthrowing behavior in `.DESCRIPTION` and `.OUTPUTS`** | L3 | G | Express the actual failure contract in both required sections. |

#### Skill: Default Pattern: `Write-Debug` + `throw`

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Apply the supplied exception-type Debug diagnostic and protected bare rethrow** | L2 | G: S/Default Pattern: `Write-Debug` plus bare `throw`, compliant exception-handling example | Identify the caught exception and apply the supplied diagnostic sequence while preserving the original failure. |

#### Skill: Rethrow Anti-Pattern

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Avoid throwing replacement strings in catches intended to preserve the original failure** | L2 | G | Distinguish original-error propagation from intentional documented translation. |

#### Skill: Adding Context Before Rethrowing

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Supply safe contextual Debug information before the bare rethrow** | L3 | G | Compose relevant context while retaining the original failure. |

#### Skill: Wrapping Exceptions with `$PSCmdlet.ThrowTerminatingError()`

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Restrict wrapping to genuinely necessary additional context** | IE/— | G: S | The necessity standard beyond the default Debug pattern is unspecified. |

#### Skill: Documented Non-Throwing Exception

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Define the nonthrowing failure mechanism and explicitly document it in `.DESCRIPTION` and `.OUTPUTS`** | L3 | G: S/Documented Non-Throwing Exception | Compose the actual return, state, warning or other defined failure communication in both required sections. Naming the mechanism and locations gives the source's clarity requirement an explicit content test; it supplies no separate wording standard. |
| **T2: Implement the documented nonthrowing outcome in the catch** | L3 | G | Construct handling that communicates the contracted failure without an ordinary rethrow. |

#### Skill: Cause-Specific Results in Non-Throwing Catches

**Note:** The deterministic mocked test pattern illustrates testing the contract. It does not require every reader to implement the named example helper.

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Ensure named causes, operations and items match the actual caught failure** | L3 | G | Create classification and reporting logic based on exception type or documented `FullyQualifiedErrorId`. |
| **T2: Return truthful contracted outcomes for remaining errors even with Debug disabled** | L3 | G | Construct the generic or differentiated failure result. |
| **T3: Supply safe caught-failure information on Debug** | L3 | G: S/Cause-Specific Results in Non-Throwing Catches, Debug-information requirement | Compose diagnostic information without exposing sensitive values. |

#### Skill: Set-StrictMode Considerations for `finally` Blocks

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Initialize variables assigned in `try` and used in `finally` before entering `try`** | L2 | G: S/Set-StrictMode Considerations for `finally` Blocks, compliant example | Trace the relevant assignments and references and apply the supplied initialization pattern. |

#### Skill: Set-StrictMode placement

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Place `Set-StrictMode -Version Latest` for each covered Modern file according to its consumption mode and named-block structure** | L2 | G: S/Set-StrictMode Placement for Standalone Scripts; Set-StrictMode Placement for Dot-Sourced Files | Classify standalone, bundled, dual-use and direct-dot-sourced files, then apply the prescribed placement for each branch. Files are elements of the covered work; the sources do not require separate delivery units. |

### File writeability and operating-system compatibility

#### Skill: File Writeability Testing — Legacy scripts

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Verify destination writeability before significant processing using the bundled .NET `Test-FileWriteability` create/delete approach** | IE/— | G: S/File Writeability Testing; Reference Implementation; .NET Approach; Approaches | The supplied call and required helper establish the method. The threshold for significant processing and treatment of all specified destination failures are not fully established by the cited guide evidence. |
| **T2: Respond to a failed preflight without continuing the protected processing** | IE/— | G: S/File Writeability Testing; .NET Approach; Approaches | The example expressly leaves the appropriate exiting action open without an acceptance standard for it. |

#### Skill: File Writeability Testing — Modern scripts

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Verify destination writeability before significant processing using a create/delete probe** | IE/— | G: S/File Writeability Testing; try/catch Approach; .NET Approach; Approaches | The guide supplies two routes. The significant-processing threshold and full destination acceptance criterion remain unspecified. |
| **T2: Apply the preference for .NET versus `try/catch` according to the listed use cases** | IE/— | G: S/File Writeability Testing; try/catch Approach; .NET Approach; Approaches | The project may satisfy more than one consideration. The source does not settle competing preferences or define mission-critical or simple utility boundaries. |

#### Skill: Operating System Compatibility Checks — PowerShell Core 6+

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Implement an early OS guard before platform-specific operations using the built-in OS variables** | L3 | G: S/Operating System Compatibility Checks; PowerShell Core 6.0+ OS Detection | Construct the guard for the supported operating-system set and integrate its control flow. |

#### Skill: Operating System Compatibility Checks — PowerShell earlier than 6.0

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Perform early OS checks using the corresponding `PowerShell_Resources` detection functions** | L3 | G: S/Operating System Compatibility Checks; Cross-Version OS Detection | Integrate the required external detection functions and construct the supported-platform guard. |

#### Skill: Error Handling for Wrong OS

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Compose an error message that names every required operating system** | L3 | G: S/Error Handling for Wrong OS | Retrieve the supported operating systems and name each in the message. Explicitly naming every required OS is the source's complete factual clarity criterion; no separate wording standard is stated. |

### Language interoperability and .NET

#### Skill: Conditional .NET Feature Usage: Progressive Enhancement

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Guard version-dependent .NET type usage by PowerShell version** | L2 | G: S/Conditional .NET Feature Usage: Progressive Enhancement; .NET Type Usage Summary | Determine runtime version and apply the given feature mapping, including `BigInteger` only from v3 and the indicated earlier fallback. |

#### Skill: .NET Interop Patterns: Safe and Documented

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Report a permitted `ArrayList` fallback on Debug** | L3 | G | Compose a diagnostic reporting the actual fallback. |
| **T2: Implement required in-memory accumulation using `List[T]`, `.Add()` or `.AddRange()`** | L3 | G | Restructure collection building while preserving the intended data. |

#### Skill: String Comparison for Keys and Identity

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Implement explicit comparison where identity, deduplication or lookup results depend on it** | L3 | G | Construct comparison logic satisfying the consumer's contract and target availability. Apply the intended case-insensitive configuration/splatting exemption. |
| **T2: Verify the comparison on every supported target** | L3 | G | Construct verification for the actual identity contract and targets. |

#### Skill: Ordering Distinct String Keys

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: State the applicable comparison contract** | L3 | G | Express the intended primary ordering and distinction requirements. |
| **T2: Implement a total order consistent with the consumer's comparison contract** | L3 | G | Construct target-supported ordering, preserving the required ordinal or linguistic comparison. |
| **T3: Resolve primary-comparison ties between distinct keys deterministically** | L3 | G | Implement a tie-breaker consistent with the contract. The original-key ordinal example supplies one approach. |

### Output formatting and streams

#### Skill: Stream Usage: Clear Mapping

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Exclude `Write-Host`** | L2 | G | Recognize host-output calls. |

#### Skill: Stream Usage: legacy success output

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Prevent mixed success-stream object types** | L2 | G | Identify success-stream emissions and their types. |

#### Skill: Choosing Between Warning and Debug Streams

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Route nonhalting user-facing anomalies to Warning and internal diagnostic details to Debug** | L2 | G | Classify the message's purpose and intended recipient. |

#### Skill: Suppression of Method Output

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Suppress incidental value-returning .NET method output using `[void](...)`, avoiding `Out-Null`** | L2 | G | Locate incidental method results and apply the prescribed suppression form. |

#### Skill: Sensitive Data in Verbose and Debug Streams

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Exclude raw personal data, credentials, secrets, tokens and sensitive identifiers from diagnostics** | L3 | G | Construct safe diagnostics through omission, redaction, presence flags or non-sensitive metadata. |
| **T2: Prevent sensitive path-component disclosure, including local paths and opt-in diagnostics** | L3 | G | Check every displayed component and construct safe labels or generic operation messages. |
| **T3: Preserve operation results and error classification while changing diagnostic representation** | L3 | G | Structure diagnostic handling without changing operational outcomes. |
| **T4: Exclude omitted data from included records, command text, generated command lines and properties** | L3 | G | Build a safe representation of the included diagnostic data. |

#### Skill: Performance-Sensitive Verbose and Debug in Hot Paths

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Guard formatted Verbose and Debug calls in per-record or tight-loop paths with the corresponding preference check** | L2 | G: S | Identify hot-path formatting and apply the corresponding supplied guard. |

### Testing with Pester

The following skills apply to projects using or intentionally adopting the testing surface. The test host is distinct from the runtime target of production scripts.

#### Skill: Testing with Pester

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Provide corresponding Pester tests for new functions** | L3 | G: S/Testing (Quick Reference); Testing with Pester | Construct function-specific tests under the applicable testing requirements. |

#### Skill: Pester 6.3.0 installation, host and release verification

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Use the specified test host while preserving the script's own target** | L2 | G: S/Pester 6.3.0 Syntax and Host Requirements; Running Pester Tests; Testing with Pester | Identify Windows PowerShell 5.1 with .NET Framework 4.6.2+, or PowerShell 7.4+. |
| **T2: Install stable Pester 6.3.0 using the prescribed installation route** | L2 | G: S/Pester 6.3.0 Syntax and Host Requirements; Running Pester Tests; Testing with Pester | Classify the host and known publisher transition before selecting the supplied command. |
| **T3: Restrict the publisher-check exception and preserve the built-in module and machine execution policy** | L2 | G: S/Pester 6.3.0 Syntax and Host Requirements; Running Pester Tests; Testing with Pester | Distinguish the known exception from unrelated certificate or policy changes. |
| **T4: Verify installed and loaded stable release identity, importing by selected path when absent** | L2 | G: S/Pester 6.3.0 Syntax and Host Requirements; Running Pester Tests; Testing with Pester | Apply numeric version, prerelease label, copy identity and loaded-module checks using the supplied procedure. |
| **T5: Fail clearly for an incompatible, prerelease, conflicting or unavailable verified installation** | L2 | G: S/Pester 6.3.0 Syntax and Host Requirements; Running Pester Tests; Testing with Pester | Apply the supplied failure branches and diagnostics. |

#### Skill: Pester 6.3.0 Syntax and Host Requirements

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Use `BeforeEach` sparingly** | IE/— | G | No threshold for sparing use is established. |
| **T2: Use `AllowNullOrEmptyForEach` only for a justified intentional empty case** | IE/— | G | Intentional emptiness is identifiable. What justifies the exception is unknown. |

#### Skill: Test File Naming and Location

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Use `*.Tests.ps1` filenames** | L2 | G | Identify test files and apply the prescribed suffix. |
| **T2: Place test files under root `tests/`** | L2 | G | Locate the repository root and test files. |
| **T3: Provide one test file per function or script** | L2 | G | Identify the corresponding functions and scripts and assign files. |

#### Skill: Test File Dot-Sourcing Pattern

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Dot-source in `BeforeAll` using explicit parent resolution and two-argument path joining** | L2 | G: S/Pester 6.3.0 Syntax and Host Requirements; Test File Dot-Sourcing Pattern | Identify the source file and substitute its layout into the supplied pattern. |
| **T2: Exclude multi-segment `Join-Path` and anchored `..` shortcuts from the test-file pattern** | L2 | G: S/Pester 6.3.0 Syntax and Host Requirements; Test File Dot-Sourcing Pattern | Recognize the prohibited forms. |

#### Skill: Module Identity in Tests

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Use private scope only for a justified private check** | IE/— | G | The standard for a justified private check is unspecified. |

#### Skill: Test Structure: Arrange-Act-Assert

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Arrange test data, act on the subject and assert the expected outcome in order** | L3 | G | Compose the actual setup, operation and checks. |
| **T2: Restrict each `It` to one specific behavior** | L3 | G | Partition behavior into individual cases. |

#### Skill: Behavioral and Structural Assertions

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Limit internal-state inspection to behavior that cannot reliably or practically be checked otherwise** | IE/— | G | The reliability and practicality conditions are not settled or delegated. |

#### Skill: Focused Pester Examples

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Build distinct input rows and an owned result with the specified getter behavior** | L3 | G | Construct the prescribed fixture. |
| **T2: Establish the getter's origin and perform the separate capture observation independently** | L3 | G | Construct the applicable module/reference observation and separate shared-module handling. |
| **T3: Inspect the specified scalar and one-level list captures and add observations for other required retention paths** | L3 | G | Adapt the observation to the actual required path while preserving behavior and lifetime checks. |

#### Skill: Defensive Assertions Before Iteration and Indexing

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Assert returned collection nonemptiness before `foreach`** | L2 | G | Identify returned collections and iteration points. |
| **T2: Assert exact count or an adequate minimum count before indexing** | L2 | G | Identify the highest accessed index and whether exact count is contractual. |
| **T3: Assert nested property nonemptiness before its inner index** | L2 | G | Trace nested accesses. |
| **T4: Use the required outer guard, nested guard, applicable type check and behavior-check ordering** | L2 | G: S/Defensive Assertions Before Iteration and Indexing, ordered guard and behavior-check requirements | Identify each assertion's role and order them. |

#### Skill: Checking Tests Against Deliberate Changes — bug-fix and external-input tests

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Select and introduce small, contract-relevant mistakes individually in isolation** | IE/— | G | The examples supply possible mutations. The standard for sufficiently small and relevant mutation coverage remains unknown. |
| **T2: Try a meaningful correct alternative where available and establish that it passes** | IE/— | G | The guide does not settle meaningfulness or how to establish availability of a suitable alternative. |
| **T3: Keep protected cases with a short reason** | IE/— | G | The reason must relate to a distinct contract or named input. The applicable shortness standard is unknown. |

#### Skill: Checking Tests Against Deliberate Changes — executable-input tests

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Assert an independent execution marker before dependent value comparisons** | L3 | G | Construct a marker independent of the expected returned text. |
| **T2: Establish marker-read preconditions and restore original state even after failure** | L3 | G | Implement setup, ownership and cleanup for the actual session. |

#### Skill: Asserting Successful Execution With Should -Not -Throw

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Assert the required exception outcome, using the supplied success form or a positive expected-failure check that rejects absent and different errors** | L3 | G | Success has a prescribed form. Expected-failure checks require constructing the contract-specific match. |

#### Skill: Testing Return Code Conventions

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Verify the structured output contract, including applicable null-return cases** | L3 | G | Design contract-specific output checks. |

#### Skill: Functions Returning Integer Status Codes

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Exercise and verify documented success, failure and applicable partial-success codes** | L3 | G: S/Functions Returning Integer Status Codes; Testing Return Code Conventions | Construct inputs and assertions for the actual documented codes. The table's minimum partial-case example does not remove the checklist's complete documented-code requirement. |
| **T2: Verify reference-output population on success** | L3 | G: S/Functions Returning Integer Status Codes; Testing Return Code Conventions | Design checks against the expected populated result. |
| **T3: Verify reference-output state on failure** | L3 | G: S/Functions Returning Integer Status Codes; Testing Return Code Conventions | Design checks for the documented null or unchanged state. |

#### Skill: `Test-*` Functions Returning Boolean

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Provide a true-return case** | L3 | G: S | Construct a qualifying positive input and assertion. |
| **T2: Provide a false-return case** | L3 | G: S | Construct a qualifying negative input and assertion. |

#### Skill: Testing Property Names on PSCustomObject

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Compare expected property-name sets without relying on declaration order** | L2 | G | Identify property-name assertions and apply the supplied containment or sorted comparison patterns. |

#### Skill: Testing Strongly-Typed Array Properties

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Establish nonemptiness before count checks** | L2 | G | Identify applicable property assertions and order them. |
| **T2: Assert the precise array type using `-is` and `Should -BeTrue`, excluding `[object[]]` fallback and piped array-type checks** | L2 | G | Retrieve the actual declared array type and apply the prescribed assertion. |
| **T3: Order property-name, nonempty and strong-type checks** | L2 | G | Classify the assertion roles and apply their order. |

#### Skill: Mocking External Dependencies

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Use `Mock` to isolate external commands and dependencies** | L3 | G | Construct test-specific mock behavior. |
| **T2: Verify opted-in mock interactions with supported invocation assertions** | L3 | G | Construct the contract-specific invocation, filters and scope checks, avoiding legacy assertions. |
| **T3: Provide default fallback only when intended and cache the real command before mocking when invoking it** | L3 | G | Construct fallback behavior using the cached command. |

#### Skill: Asserting Query and Command Strings Sent to Mocks

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Test the emitted contract across each structure-changing path** | L3 | G | Design branch-specific test cases and expected structures. |
| **T2: Include a positive required-structure assertion without relying exclusively on negation** | L3 | G | Compose a check for the actual required structural element. |
| **T3: Check the absence of a known defect-causing construct** | L3 | G | Construct the applicable negative check. |
| **T4: Match relevant structure while tolerating insignificant whitespace and respecting case sensitivity** | L3 | G | Construct structural patterns appropriate to the target language. |
| **T5: Check all emitted strings through same-scope capture or matched total and valid-call counts** | L3 | G | Build the capture or filtered-count assertions, including distinct messages where needed. |

### PSScriptAnalyzer and CI integration

These are guide-assigned requirements for applicable adopting-project work. Their evidence basis is Guide-based even where their subject is CI.

#### Skill: PSScriptAnalyzer CI Diagnostic Output — integration or local output

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Choose active-host-native syntax or the required plain fallback** | L2 | G | Identify the host, distinguish neutral/local use and missing, contradictory or ambiguous detection, and apply the prescribed treatment. |

#### Skill: PSScriptAnalyzer CI Diagnostic Output — host-native CI diagnostics

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Construct active-host commands without interchanging GitHub Actions and Azure Pipelines syntax** | L3 | G | Assemble the appropriate host command from diagnostic information. |
| **T2: Format and escape dynamic values according to the active host's command syntax** | L3 | G | Implement field-specific encoding using applicable host documentation. |

#### Skill: PSScriptAnalyzer CI Diagnostic Output — plain CI log output

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Keep dynamic values on one physical line** | L3 | G | Construct a single-line diagnostic representation of arbitrary values. |
| **T2: Place fixed non-whitespace diagnostic text before every dynamic value** | L3 | G | Compose the diagnostic layout. |
| **T3: Preserve the original record, access path, severity and exit behavior** | L3 | G | Separate display formatting from the operational record and result. |
| **T4: Make fallback output safe for both specified CI hosts** | L3 | G | Construct fallback output satisfying both hosts' plain-log requirements. |

#### Skill: PSScriptAnalyzer Severity Filters and Parse Errors — CI gating

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Provide a test of committed settings that fails on omitted `ParseError`** | L3 | G | Construct the settings-reading regression test. |
| **T2: Verify actual gate failure signals independently of the example's assumed effective selection** | L3 | G | Establish which diagnostics and independent failure signals actually fail the gate. |

#### Skill: PSScriptAnalyzer Severity Filters and Parse Errors — PSScriptAnalyzer settings in use

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Provide a committed-settings test retrieving rule severities with `Get-ScriptAnalyzerRule` and failing on exclusions** | L3 | G | Construct the metadata-driven test. |

#### Skill: Running Pester Tests — project-owned CI

**Note:** The compliant example's particular environment-variable name, fixture naming limits and host selection are not independent universal requirements.

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Validate configured root components before discovery and confirm apparent absence through filesystem attributes** | L3 | G | Construct validation and absence handling for the actual checkout and host. |
| **T2: Restrict discovery to owned tests, excluding repository-root scans and unowned subtrees** | L3 | G | Construct a bounded traversal and exclusions for the project. |
| **T3: Walk original listed names and validate eligible Windows components before reuse** | L3 | G | Integrate original-spelling validation into discovery. |
| **T4: Require ordinary directories and regular files and fail on unsupported, unavailable or reparse-point entries** | L3 | G | Implement classification and fail-closed handling on supported hosts. |
| **T5: Discover one explicit list and reuse it for the skip decision and one file-backed `Run.Container` per original `FileInfo`** | L3 | G: S/Running Pester Tests, explicit-list discovery example | Construct single-pass discovery and identity-preserving container assignment. |
| **T6: Fail invalid configuration, non-directory roots, read errors, discovery errors and test failures through a nonzero CI exit** | L3 | G | Implement terminating errors and a supported result-to-exit path. |

#### Skill: Running Pester Tests — interactive examples

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Report failure without terminating the user's shell** | L2 | G | Distinguish interactive execution and avoid the CI exit treatment. |

#### Skill: Running Pester Tests — result or coverage reporting

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Count test cases within nested `NUnitXml` suites** | L3 | G: S/Running Pester Tests, nested `NUnitXml` suite-count example | Construct counting logic covering nested suites. |

### Performance, security and other requirements

#### Skill: Captured State in Long-Lived Closures

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Avoid a closure per item in a large collection when an alternative preserves behavior and lifetime** | IE/— | G | Behavior and lifetime preservation are required, but the threshold for a large collection is unspecified. |

#### Skill: Literal Non-Path Names

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Implement literal matching for a single member or property while preserving comparison behavior and required member kinds** | L3 | G | Construct the lookup or replacement expression for the contract, distinguishing properties from methods. |
| **T2: Read literal `-Property` values through expressions without relying on wildcard escaping** | L3 | G | Construct the applicable calculated-property expression. |
| **T3: Retain each selector's own name in a narrow child scope** | L3 | G | Construct selector-specific captured state. |
| **T4: Use literal lookup or equality for variable, command and `-like` consumers and verify required wildcard-only behavior** | L3 | G | Construct a suitable lookup or test that escaping preserves literal characters, backticks and comparison semantics. |

#### Skill: Symlink Targets and Repository Containment

| Task | Outcome | Basis/source | Reader supplies |
| --- | --- | --- | --- |
| **T1: Inspect every lexical directory below the trusted root before relying on containment** | L3 | G | Construct a traversal that examines intermediate directories. |
| **T2: Obtain required original target text before parent processing, normalization or provider use, failing closed when unavailable** | L3 | G | Implement capability checking, ordered inspection and failure handling using `LinkTarget` where available. |
| **T3: Check resolved paths and every link's original target for literal backslashes before provider access** | L3 | G | Construct the chain inspection and fail-closed handling of missing spelling or prohibited characters. |
| **T4: Report or propagate enumeration and classification failures without treating an incomplete validation walk as complete** | L3 | G: S/Symlink Targets and Repository Containment, validation-walk paragraph; Modern `catch` Block Requirements | Construct fail-closed traversal and reporting behavior. The validation-walk paragraph is inside this skill's source unit and does not establish a separate general-walk skill. |

## Unresolved Tasks and Task Sets

This section records placement or task-boundary uncertainty. An undefined criterion within a settled task remains an evidence gap in the **Task Evidence** section above.

### U2: Explicit return and status output for modern collection functions

**Status:** Unresolved applicability of the template's status-code result to Modern collection functions.

**Evidence:** Guide-based, `S`, Function Declaration and Structure, key characteristic 3; Functions and Parameter Blocks (Quick Reference), v1.0 return rules; Return Semantics: Explicit Status Codes; Modern `Output Formatting and Streams` Quick Reference; Processing Collections in Modern Functions.

The profile separates three results. First, the required explicit-return form for a single-value result is Level 2 wherever it applies; the Legacy requirement appears as T5 under **Function Declaration and Structure — Legacy**. Second, selecting a status value is a distinct Legacy task under **Return Semantics: Explicit Status Codes**. Third, Modern collection functions must stream objects directly rather than collect and return the collection. The open question is whether the unqualified template's final `return $statusCode` extends the v1.0 status-code result to Modern collection functions.

| Task | Outcome and ceiling | Supported readings and placement |
| --- | --- | --- |
| U2.1: Apply the v1.0 integer status-code result to a Modern function that streams a collection | **IE/—** | **Legacy-only reading:** this task is absent for Modern functions; the collection is streamed directly. **General-template reading:** the sample final status return applies to Modern functions too, but the sources do not explain how that extra return result works with the separately required direct collection stream. This is not a dispute about selecting a code or using explicit `return` for one value. Candidate placement is **Function Declaration and Structure — general applicability** under the broad reading. |

The Modern collection-streaming task remains separately assessed under its own skill. It is not evidence that a Modern status-code task exists under the Legacy-only reading.

### U3: Versioning of nondistributable functions and scripts

**Status:** Unresolved applicability.

**Evidence:** Guide-based, `S`, Documentation and Comments (Quick Reference), Comment-Based Help: Structure and Format, required sections, Help Content Quality: High Standards, item 4, Private/Internal Helper Function Documentation, third paragraph, and Function and Script Versioning, opening paragraph and baseline rules.

| Task | Outcome and ceiling | Supported readings and placement |
| --- | --- | --- |
| U3.1: Include internal version metadata in nondistributable helper or entry-point help | **L2** | The quick reference, general help instructions and private-helper discussion support a version entry beyond distributables. Apply the supplied format at the identified help location. The detailed versioning section expressly describes distributables. Candidate placement is the general help content requirement or a separate nondistributable **Function and Script Versioning** group. |
| U3.2: Apply published-baseline component changes to nondistributable work | **IE/—** | Under the distributable-only reading this additional duty is absent. Under the general checklist reading the applicable baseline for an internal item without a consumer publication is not established. The detailed publication model does not settle that case. |

U3.2 concerns nondistributable work and does not affect the distributable Function and Script Versioning skill. The stable distributable requirements remain separately supported.

### U4: Positional support for Modern declarations

**Status:** Unresolved applicability.

**Evidence:** Guide-based, `S`, Functions and Parameter Blocks (Quick Reference), Positional Parameter Support, opening and Important distinction paragraphs, and [Modern] Enforcing a Subset-Only Positional Contract.

| Task | Outcome and ceiling | Supported readings and placement |
| --- | --- | --- |
| U4.1: Provide positional binding in Modern declarations as an expected practice | **L2 only under the general reading** | **Legacy-only reading:** the task is absent for Modern declarations because the Quick Reference expressly limits this recommendation to v1.0-targeted functions. **General reading:** the unqualified Important distinction extends the Level 2 requirement to Modern declarations; identify the intended positions and use the supplied declaration mechanism. Candidate placement is **Positional Parameter Support** for Modern work. The subset-only Modern contract remains independently applicable under both readings. |

The explicit subset-contract enforcement remains applicable under both readings.

### U5: Atomic error-handling scope and grouping

**Status:** Unresolved applicability and task placement. No ceiling is established.

**Evidence:** Guide-based, `S`, Core Error Suppression Mechanism; Error Detection: Reference-Based Comparison; Atomic Error Handling Pattern; Error Context Preservation; Modern `catch` Block Requirements; Architectural Context; and Modern Advanced rule 4.

The atomic-pattern section requires its exact sequence for every type conversion or risky operation. The architectural discussion describes the preceding error-handling material as v1.0, while the modern rules prohibit the legacy trap and preference-toggling approach. The guide does not define all risky operations or settle the scope of the atomic sequence.

| Task | Outcome and contribution | Supported reading and candidate skill effect |
| --- | --- | --- |
| U5.1: Apply the prescribed atomic sequence to each covered type conversion or risky operation | **IE/—** | **Legacy-specific reading:** apply the sequence to v1.0 work; conversions have a fixed sequence, but the full risky-operation category is unknown. This task could join **Core Error Suppression Mechanism**, making that skill Insufficient evidence. **Universal reading:** apply it to all covered work; its relationship to the prohibited modern pattern is unresolved. Candidate skill: **Atomic Error Handling Pattern**, Insufficient evidence. |
| U5.2: Detect new errors using the before/after reference comparison | **L2** | Identify the operation boundary and use the prescribed reference comparison rather than the rejected heuristics. This result belongs to the atomic procedure under either reading. |
| U5.3: Preserve caller output when a conversion fails | **L3** | Structure conversion and write-back so failure leaves the original caller value intact. This result belongs to the atomic procedure under either reading. |
| U5.4: Preserve the original error record and its context | **L2** | Retain the original global error records without replacing or clearing them. This result belongs to the atomic procedure under either reading. |

The separate requirement to load helper definitions before running the reference-comparison examples remains in **Reference-Comparison Example Preparation**.

### U6: Boolean test coverage for integer-returning `Test-*` functions

**Status:** Unresolved task applicability. No ceiling is established.

**Evidence:** Guide-based, `S`, Testing (Quick Reference); Return Semantics: Explicit Status Codes; Testing Return Code Conventions; Functions Returning Integer Status Codes; and `Test-*` Functions Returning Boolean.

The Quick Reference requires true and false cases for `Test-*` functions generally. The detailed section limits that test to Boolean-returning functions. The guide permits some `Test-*` functions to return integer status codes but gives no mapping from Boolean test outcomes to those codes.

| Reading | Required task and outcome | Candidate skill |
| --- | --- | --- |
| The Quick Reference refers to the Boolean exception | Test both Boolean outcomes for Boolean-returning `Test-*` functions. **L3**, as recorded in the stable Boolean skill. Integer-returning functions retain their integer-code tests. | **`Test-*` Functions Returning Boolean**, Level 3. |
| The Quick Reference additionally requires Boolean behavior coverage for integer-returning `Test-*` functions | Establish true and false behavior alongside integer status tests. **IE/—**, because the guide provides no mapping between those Boolean outcomes and the integer/error contract. | **`Test-*` Boolean behavior coverage**, Insufficient evidence. |

The stable Boolean-return tests remain required under both readings. The unresolved extension does not change that skill's tasks or rating.

## Interpretation Notes

The rubric can support a substantial repository-specific assessment. The unresolved entries concern evidence and the boundaries of individual results. They do not establish a general failure of the scale.

Three limitations matter for use of the profile.

1. **Undefined evaluative standards.** The guide repeatedly uses terms such as “appropriate,” “meaningful,” “representative,” “sparingly,” and “non-obvious.” Examples sometimes clarify them without settling their acceptance criteria. Those material gaps have been recorded individually.
2. **Coverage and source organization.** Several detailed sections use unqualified language alongside version-specific checklist entries. The guide also mixes project-wide adoption instructions with file-level and construct-level rules. Where these affect task identity or placement, the **Unresolved Tasks and Task Sets** section preserves the supported readings.
3. **Unavailable adopting-project evidence.** The cited guide and external sources do not supply actual adopting-repository precedence, empty-file policies, consumer-specific artifact contracts or external helper contents. Their absence matters only where it prevents fixing a task outcome.

**L4:** I found no requirement that affirmatively delegates an unsettled acceptance criterion or trade-off strongly enough to establish this level. Instructions to choose an implementation, preserve a contract, handle exceptions or justify departures do not by themselves provide that evidence.

### Shared level summary

Each level describes the highest kind of contribution the guide leaves to its intended reader for a task result.

| Level | Reader contribution |
| --- | --- |
| 1 | Execute fully specified steps. A choice among alternatives is Level 1 only when each complete option is supplied or mechanically derivable and the source declares the options equally acceptable. |
| 2 | Locate or classify cases, retrieve fixed facts, and apply stated rules. |
| 3 | Construct a result whose form is open while the source settles its acceptance criteria. |
| 4 | Set or reconcile acceptance criteria only when the source delegates that authority. |

Derive a skill outcome from the highest level among its tasks. If an Insufficient evidence task or unresolved placement could raise or change that outcome, publish Insufficient evidence and state the supported ceiling, if any. A ceiling limits the supported level without assigning a rating. Unresolved means task placement, applicability, or task boundaries remain open. All four levels remain defined; unused levels are not evidence gaps.

These ratings describe expected work under this guide revision and stated conditions. They do not rate a person or measure ability, experience, difficulty, effort, or time. The skills, evidence, examples and ratings are specific to this repository. Equal levels across languages do not make tasks equivalent. Do not compare, rank, aggregate, or combine outcomes across skills, repositories, or domains.
