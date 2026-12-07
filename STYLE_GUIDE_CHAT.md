# PowerShell Writing Style Guide - Formatted for Copy-Paste Into LLM Chat

````markdown
<!-- markdownlint-disable MD013 -->

# PowerShell Writing Style

**Version:** 2.47.20261206.1

## Metadata

- **Status:** Active
- **Owner:** Repository Maintainers
- **Last Updated:** 2026-12-06
- **Scope:** PowerShell coding standards for all `.ps1` files in this repository — style, formatting, naming, error handling, documentation, and compatibility patterns for both legacy (v1.0) and modern (v2.0+) codebases.

## Applicability and Portability

- This guide is self-contained and intended for standalone use or vendoring into another repository.
- Use each item's scope tag and any explicit conditions to determine when it applies.
- Requirements tied to an optional toolchain, file type, or repository feature apply when the adopting project uses or intentionally adopts that surface.
- Applicable repository-wide instructions remain in force. This guide grants no exception to those instructions.
- Resolve actual conflicts through the adopting repository's documented precedence rules.

## Keywords

Use the meanings in [RFC 2119](https://www.rfc-editor.org/rfc/rfc2119). **MUST**, **SHALL**, and **REQUIRED** express an absolute requirement. **MUST NOT** and **SHALL NOT** express an absolute prohibition. **SHOULD** and **RECOMMENDED** express a strong recommendation. **SHOULD NOT** and **NOT RECOMMENDED** express strong discouragement. **MAY** and **OPTIONAL** leave the choice open.

Departures from a **SHOULD** or **RECOMMENDED** practice require justification.

<!-- rationale-anchor: keywords-extended-explanation -->

## Quick Reference Checklist

Scope tags: **[All]** = all PowerShell versions, **[Modern]** = PowerShell v2.0+ (requires features not available in v1.0), **[v1.0]** = backward compatible with Windows PowerShell v1.0. Each item links to its detailed section.

### Code Layout and Formatting (Quick Reference)

- **[All]** Code **MUST** use 4 spaces for indentation, never tabs → [Indentation Rules](#indentation-rules)
- **[All]** Opening braces **MUST** be placed on the statement line. Empty blocks **MAY** use `{ }` on that line → [Brace Placement (OTBS)](#brace-placement-otbs)
- **[All]** Projects using PSScriptAnalyzer to check this brace style **SHOULD** enable both brace rules and review reports on empty blocks → [Brace Enforcement with PSScriptAnalyzer](#brace-enforcement-with-psscriptanalyzer)
- **[All]** `catch`, `finally`, `else` **MUST** be on same line as closing brace → [Exception: catch, finally, and else Keywords](#exception-catch-finally-and-else-keywords)
- **[All]** Code **MUST** use single space around operators, no extra alignment → [Operator Spacing and Alignment](#operator-spacing-and-alignment)
- **[All]** Operators **MUST NOT** be vertically aligned across multiple lines → [Operator Spacing and Alignment](#operator-spacing-and-alignment)
- **[All]** Lines **SHOULD NOT** exceed 114 characters, including indentation → [Line Length and Wrapping](#line-length-and-wrapping)
- **[All]** Multi-line method parameters **MUST** have extra indentation → [Multi-line Method Indentation](#multi-line-method-indentation)
- **[All]** Blank lines **SHOULD** be used sparingly: two around functions, one within → [Blank Line Usage](#blank-line-usage)
- **[All]** Blank lines **MUST NOT** contain any whitespace (spaces or tabs) → [Blank Line Usage](#blank-line-usage)
- **[All]** Unless a byte-exact artifact contract applies, nonempty text files **MUST** end with exactly one line terminator. If a repository selects LF or CRLF for `.ps1` files, scripts **SHOULD** follow that convention consistently → [Final Newline and Script Line Endings](#final-newline-and-script-line-endings)
- **[All]** Lines **MUST NOT** end with trailing whitespace → [Trailing Whitespace](#trailing-whitespace)
- **[All]** Variables in strings **SHOULD** be delimited with `${}` or `-f` operator → [Variable Delimiting in Strings](#variable-delimiting-in-strings)
- **[All]** Source `.ps1` files **MUST** be UTF-8 without BOM by default; see [File Encoding](#file-encoding) for the Windows PowerShell/non-ASCII exception
- **[All]** When writing text files programmatically, encoding **MUST** be specified explicitly; prefer `.NET` for cross-version UTF-8 without BOM → [Programmatic File Writing Encoding](#programmatic-file-writing-encoding)
- **[All]** When producing byte-exact text artifacts, serializer output **MUST** be normalized to LF in memory before writing or comparing → [Line Endings for Byte-Exact Text Artifacts](#line-endings-for-byte-exact-text-artifacts)
- **[All]** Text-level file comparison **MUST** read files with `Get-Content -Raw` or `[System.IO.File]::ReadAllText()` under a fixed encoding/BOM convention; `Get-Content` without `-Raw` **MUST NOT** be used → [Line Endings for Byte-Exact Text Artifacts](#line-endings-for-byte-exact-text-artifacts)
- **[All]** True byte-for-byte comparison **MUST** read files with `[System.IO.File]::ReadAllBytes()`; this is required for hash/signature inputs and any other byte-exact identity check → [Line Endings for Byte-Exact Text Artifacts](#line-endings-for-byte-exact-text-artifacts)

### Capitalization and Naming Conventions (Quick Reference)

- **[All]** Public identifiers (functions, parameters, properties) **MUST** use PascalCase → [Capitalization and Naming Conventions](#capitalization-and-naming-conventions)
- **[All]** PowerShell keywords (function, param, if, else, return, trap) **MUST** be lowercase → [Capitalization and Naming Conventions](#capitalization-and-naming-conventions)
- **[All]** Local variables **MUST** use type-prefixed camelCase (e.g., `$strMessage`, `$intCount`). Spell out words in the descriptive part. Use technical acronyms only when a relevant specification, language, or official API uses them for that meaning → [Local Variable Naming: Type-Prefixed camelCase](#local-variable-naming-type-prefixed-camelcase)
- **[All]** Functions **MUST** follow Verb-Noun pattern with approved verbs → [Script and Function Naming: Full Explicit Form](#script-and-function-naming-full-explicit-form)
- **[All]** Functions **MUST** use singular nouns in function names → [Script and Function Naming: Nouns](#script-and-function-naming-nouns)
- **[All]** Modules **MUST** use PascalCase nouns (containers, not actions) → [Module Naming: Noun-Based Containers](#module-naming-noun-based-containers)
- **[Modern]** Module manifest `Tags` key **MUST** be populated aggressively with relevant keywords for discoverability → [Module Naming: Noun-Based Containers](#module-naming-noun-based-containers)
- **[All]** Aliases **MUST NOT** be used in code → [Do Not Use Aliases](#do-not-use-aliases)
- **[Modern]** Modules **MUST NOT** export compatibility aliases (exception: genuine interactive shortcuts) → [Do Not Use Aliases](#do-not-use-aliases)
- **[All]** Parameters **MUST** use PascalCase, fully descriptive names → [Parameter Naming](#parameter-naming)
- **[v1.0]** Reference parameters **MUST** use "ReferenceTo" prefix → [Parameter Naming](#parameter-naming)
- **[All]** Code **SHOULD** avoid relative paths and tilde (~) shortcut → [Path and Scope Handling](#path-and-scope-handling)
- **[All]** Code **SHOULD** use explicit scoping (`$global:`, `$script:`) → [Path and Scope Handling](#path-and-scope-handling)
- **[All]** `-LiteralPath` **SHOULD** be used instead of `-Path` when operating on concrete (non-wildcard) paths derived from variables or `Join-Path` → [Prefer `-LiteralPath` Over `-Path` for Concrete Paths](#prefer--literalpath-over--path-for-concrete-paths)
- **[All]** When only wildcard-enabled `-Path` is available to match an existing target, escape a concrete variable-derived path (**MUST**). Code and documented commands **SHOULD** escape other concrete paths from variables, pipeline input, or command output when used for wildcard matching when `-LiteralPath` is unavailable → [Prefer `-LiteralPath` Over `-Path` for Concrete Paths](#prefer--literalpath-over--path-for-concrete-paths)
- **[All]** Windows repository path components and listed names **MUST** be checked in their original form before path normalization or provider/.NET path operations → [Path and Scope Handling](#path-and-scope-handling)
- **[Modern]** Linux/macOS containment checks **MUST** inspect each lexical directory below the trusted root. Check any needed raw link target before parent traversal and fail closed if it cannot be read. Unreadable or unclassifiable entries in a validation walk **MUST** fail the walk → [Symlink Targets and Repository Containment](#symlink-targets-and-repository-containment)
- **[All]** Check original external names before provider resolution; report POSIX names containing a literal backslash and validate Windows path components before normalization → [Prefer `-LiteralPath` Over `-Path` for Concrete Paths](#prefer--literalpath-over--path-for-concrete-paths)
- **[All]** For destructive cmdlets (`Remove-Item`, `Move-Item`), `-LiteralPath` **MUST** be used for variable-derived paths → [Prefer `-LiteralPath` Over `-Path` for Concrete Paths](#prefer--literalpath-over--path-for-concrete-paths)
- **[All]** `New-Item` does **not** support `-LiteralPath`; use `-Path` with `New-Item` → [Prefer `-LiteralPath` Over `-Path` for Concrete Paths](#prefer--literalpath-over--path-for-concrete-paths)
- **[All]** For directory creation from variable-derived paths that may contain wildcard characters, prefer `[System.IO.Directory]::CreateDirectory()` → [Prefer `-LiteralPath` Over `-Path` for Concrete Paths](#prefer--literalpath-over--path-for-concrete-paths)
- **[All]** Paths passed to .NET file APIs (`System.IO.*`) **MUST** be resolved to absolute via `GetUnresolvedProviderPathFromPSPath()` first; non-FileSystem provider paths **MUST NOT** be used → [Resolving Paths for .NET Static Methods](#resolving-paths-for-net-static-methods)

### Documentation and Comments (Quick Reference)

- **[All]** Functions, script entry points, and distributable scripts **MUST** have full comment-based help with all applicable sections → [Comment-Based Help: Structure and Format](#comment-based-help-structure-and-format)
- **[All]** Function help **MUST** be placed inside the function body, immediately above the `param` block → [Comment-Based Help: Structure and Format](#comment-based-help-structure-and-format)
- **[All]** Script-level help **MUST** appear at the top of the file before any `using` statements or parameter declarations. Separate a following `#requires` directive from the help with at least one physically empty line → [Script-Level Help Placement](#script-level-help-placement)
- **[All]** Comment-based help **MUST** use single-line comments (#) with dotted keywords (.SYNOPSIS, .DESCRIPTION, etc.) → [Comment-Based Help: Structure and Format](#comment-based-help-structure-and-format)
- **[v1.0]** Block comments (`<# ... #>`) **MUST NOT** be used — they cause parser errors in PowerShell v1.0; use single-line comments (`#`) instead → [Help Format Options: Comparison](#help-format-options-comparison)
- **[All]** Comment-based help **MUST** include sections: .SYNOPSIS, .DESCRIPTION, .PARAMETER (one per parameter, if any), .EXAMPLE, .INPUTS, .OUTPUTS, .NOTES → [Comment-Based Help: Structure and Format](#comment-based-help-structure-and-format)
- **[All]** Comment-based help **MUST** use exactly one comment blank line between top-level help sections → [Comment-Based Help Spacing](#comment-based-help-spacing)
- **[All]** Explanatory or output-description lines within `.EXAMPLE` blocks **MUST** use double `#` (`# # <text>`) so that `Get-Help` renders them as valid PowerShell comments (`# <text>`) → [Inline Comments Within `.EXAMPLE` Blocks](#inline-comments-within-example-blocks)
- **[All]** Functions **SHOULD** provide multiple examples with input, output, and explanation → [Help Content Quality: High Standards](#help-content-quality-high-standards)
- **[All]** Every possible output/return value **MUST** be documented in .OUTPUTS with exact type and meaning; integer status codes **MUST** include full code-to-meaning mapping; output examples **MUST** be placed in .EXAMPLE blocks → [Help Content Quality: High Standards](#help-content-quality-high-standards)
- **[All]** Positional parameter support **MUST** be documented in .NOTES → [Help Content Quality: High Standards](#help-content-quality-high-standards)
- **[All]** Script/module/tool-specific private/internal helper functions' `.NOTES` **MUST** begin with a private-helper banner; distributable/vendored helpers with a per-function license region and clear cross-project reuse intent are exempt → [Private/Internal Helper Function Documentation](#privateinternal-helper-function-documentation)
- **[Modern]** Functions omitted from module manifest `FunctionsToExport` are treated as private/internal helpers unless the distributable/vendored-helper exemption applies → [Private/Internal Helper Function Documentation](#privateinternal-helper-function-documentation)
- **[All]** Positional parameter documentation for script/module/tool-specific private/internal helpers **SHOULD** state it is an internal-caller contract only; distributable/vendored helpers document a stable distributable contract → [Positional Parameter Support](#positional-parameter-support)
- **[All]** Version number **MUST** be included in .NOTES (format: Major.Minor.YYYYMMDD.Revision) → [Function and Script Versioning](#function-and-script-versioning)
- **[All]** Version build component **MUST** be current date in YYYYMMDD format → [Function and Script Versioning](#function-and-script-versioning)
- **[All]** `.NOTES` `Revision` **MUST** reset to `0` when `Major`, `Minor`, or `Build` changes; otherwise increment (`N + 1`) for same-day updates → [Function and Script Versioning](#function-and-script-versioning)
- **[All]** For a direct release versioned without a repository target branch, you **MUST** record which version you supplied for consumer use → [Function and Script Versioning](#function-and-script-versioning)
- **[All]** Inline comments **SHOULD** focus on "why" not "what" → [Inline Comments: Purpose and Placement](#inline-comments-purpose-and-placement)
- **[All]** Code **SHOULD** use `#region` / `#endregion` where logical folding improves navigation in larger files, for example for license blocks or cohesive helper sections → [Structural Documentation: Regions and Licensing](#structural-documentation-regions-and-licensing)
- **[All]** The param() block **MUST** be placed before license region (if applicable) → [Structural Documentation: Regions and Licensing](#structural-documentation-regions-and-licensing)
- **[All]** Distributable helpers **SHOULD** use per-function licensing (#region License after param block) → [Structural Documentation: Regions and Licensing](#structural-documentation-regions-and-licensing)
- **[All]** Parameter documentation **SHOULD** be centralized in help block, not above individual parameters → [Parameter Documentation Placement: Strategic Choice](#parameter-documentation-placement-strategic-choice)

### Functions and Parameter Blocks (Quick Reference)

- **[v1.0]** v1.0-targeted functions **MUST NOT** use [CmdletBinding()] attribute → [Function Declaration and Structure](#function-declaration-and-structure)
- **[v1.0]** v1.0-targeted functions **MUST NOT** use [OutputType()] attribute → [Function Declaration and Structure](#function-declaration-and-structure)
- **[v1.0]** v1.0-targeted functions **MUST NOT** use begin/process/end blocks → [Function Declaration and Structure](#function-declaration-and-structure)
- **[v1.0]** v1.0-targeted functions **MUST NOT** support pipeline input → [Pipeline Behavior: Deliberately Disabled](#pipeline-behavior-deliberately-disabled)
- **[v1.0]** v1.0-targeted functions **MUST** use simple function keyword with param() block → [Function Declaration and Structure](#function-declaration-and-structure)
- **[v1.0]** Parameters **MUST** use strong typing → [Parameter Block Design: Detailed Analysis](#parameter-block-design-detailed-analysis)
- **[v1.0]** v1.0-targeted functions **MUST** use explicit return statements → [Return Semantics: Explicit Status Codes](#return-semantics-explicit-status-codes)
- **[v1.0]** Reference parameters ([ref]) **MUST** be used for outputs requiring caller modification → [Input/Output Contract: Reference Parameters](#inputoutput-contract-reference-parameters)
- **[v1.0]** Functions **MUST** return single integer status code (0=success, 1-5=partial, -1=failure) → [Return Semantics: Explicit Status Codes](#return-semantics-explicit-status-codes)
- **[v1.0]** Exception: `Test-*` functions **MAY** return Boolean when no practical error handling needed → [Return Semantics: Explicit Status Codes](#return-semantics-explicit-status-codes)
- **[v1.0]** Positional parameters **SHOULD** be supported for v1.0 usability → [Positional Parameter Support](#positional-parameter-support)
- **[All]** One positional message/payload argument to covered `Write-*` cmdlets is an allowed syntax exception; additional options **SHOULD** be named → [Positional Parameter Support](#positional-parameter-support)
- **[v1.0]** v1.0-targeted functions **MUST** use trap-based error handling (not try/catch) → [Core Error Suppression Mechanism](#core-error-suppression-mechanism)
- **[Modern]** Modern functions and scripts **MUST** use [CmdletBinding()] attribute → [Rule: "Modern Advanced" Function/Script Requirements (v2.0+)](#rule-modern-advanced-functionscript-requirements-v20)
- **[Modern]** Modern functions and scripts **MUST** use [OutputType()] declaring singular primary type → [Rule: "Modern Advanced" Function/Script Requirements (v2.0+)](#rule-modern-advanced-functionscript-requirements-v20)
- **[Modern]** Modern functions and scripts **MUST** use streaming output (write objects directly to pipeline in loop) → [Rule: "Modern Advanced" Function/Script Requirements (v2.0+)](#rule-modern-advanced-functionscript-requirements-v20)
- **[Modern]** Modern functions and scripts **MUST** use try/catch for error handling → [Rule: "Modern Advanced" Function/Script Requirements (v2.0+)](#rule-modern-advanced-functionscript-requirements-v20)
- **[Modern]** A function or script does not need both `Write-Verbose` and `Write-Debug`. Choose the stream by purpose. Operational work **MUST** report useful Verbose progress at meaningful stages. Pure helpers **MAY** remain silent. Manual preference toggling is **prohibited** except for the documented nested-command suppression pattern → [Rule: "Modern Advanced" Function/Script Requirements (v2.0+)](#rule-modern-advanced-functionscript-requirements-v20)
- **[Modern]** Exception: Modern functions and scripts **MAY** temporarily suppress `$VerbosePreference` for noisy nested commands using try/finally → ["Modern Advanced" Functions/Scripts: Exception for Suppressing Nested Verbose Streams](#modern-advanced-functionsscripts-exception-for-suppressing-nested-verbose-streams)
- **[Modern]** `[Parameter(Mandatory=$true)]` **SHOULD** be used only when function cannot work without value → ["Modern Advanced" Functions/Scripts: Parameter Validation and Attributes (`[Parameter()]`)](#modern-advanced-functionsscripts-parameter-validation-and-attributes-parameter)
- **[Modern]** [ValidateNotNullOrEmpty()] **SHOULD** be used for optional-but-not-empty parameters and for mandatory [string] parameters whose logic depends on a non-empty value → ["Modern Advanced" Functions/Scripts: Parameter Validation and Attributes (`[Parameter()]`)](#modern-advanced-functionsscripts-parameter-validation-and-attributes-parameter)
- **[Modern]** [ValidateRange(min, max)] **SHOULD** be used on numeric parameters with a constrained valid domain (counts, delays/timeouts, thresholds, percentages) so invalid input fails at parameter binding rather than producing a confusing downstream error → ["Modern Advanced" Functions/Scripts: Parameter Validation and Attributes (`[Parameter()]`)](#modern-advanced-functionsscripts-parameter-validation-and-attributes-parameter)
- **[Modern]** Multiple [OutputType()] **SHOULD** only be used for intentionally polymorphic returns → ["Modern Advanced" Functions/Scripts: Handling Multiple or Dynamic Output Types](#modern-advanced-functionsscripts-handling-multiple-or-dynamic-output-types)
- **[Modern]** Subset-only positional contracts **MUST** use `PositionalBinding = $false` with explicit `[Parameter(Position = N)]` → [Positional Parameter Support](#positional-parameter-support)
- **[All]** Functions **MUST** be atomic, reusable tools with single purpose → [Function Declaration and Structure](#function-declaration-and-structure)
- **[All]** Polymorphic parameters (multiple incompatible types) **SHOULD** be left un-typed or [object] → [Parameter Block Design: Detailed Analysis](#parameter-block-design-detailed-analysis)
- **[All]** [ref] **MUST** be used exclusively for output requiring write-back to caller scope → [Input/Output Contract: Reference Parameters](#inputoutput-contract-reference-parameters)
- **[All]** [ref] **MUST NOT** be used for complex objects that don't need modification → [Input/Output Contract: Reference Parameters](#inputoutput-contract-reference-parameters)
- **[All]** Functions **SHOULD NOT** change caller-owned objects unless mutation is their documented purpose. Keep incidental metadata in an owned result or working structure → [Caller-Owned Objects and Derived Metadata](#caller-owned-objects-and-derived-metadata)
- **[All]** A function that performs documented in-place mutation **MUST** state in its comment-based help what it changes, how it handles collisions, and what happens on repeated calls → [Caller-Owned Objects and Derived Metadata](#caller-owned-objects-and-derived-metadata)
- **[Modern]** When code creates a long-lived closure, it **SHOULD** do so in a narrow child scope that contains only the application state the closure needs. Code **SHOULD** avoid a closure per item in a large collection when a parameterized operation or shared immutable capture preserves behavior and lifetime → [Captured State in Long-Lived Closures](#captured-state-in-long-lived-closures)
- **[Modern]** Code **MUST NOT** share a mutable capture when each item needs independent state. Code **MUST NOT** parse or evaluate PowerShell source text in place of a closure solely to reduce the number of closures → [Captured State in Long-Lived Closures](#captured-state-in-long-lived-closures)

### Error Handling (Quick Reference)

- **[v1.0]** v1.0-targeted functions **MUST** use an empty `trap` for error suppression → [Core Error Suppression Mechanism](#core-error-suppression-mechanism)
- **[Modern]** catch blocks **MUST NOT** be empty; default pattern is `Write-Debug` + `throw` → [Modern catch Block Requirements](#modern-catch-block-requirements)
- **[Modern]** Non-throwing catch (no `throw`) **MUST** have a documented non-throwing contract; any cause it reports **MUST** match the caught error → [Modern catch Block Requirements](#modern-catch-block-requirements)
- **[Modern]** A cmdlet failure handled by `try/catch` **MUST** use `-ErrorAction Stop` inside `try`; a failed read in a validation or security gate **MUST** fail closed → [Modern catch Block Requirements](#modern-catch-block-requirements)
- **[Modern]** `throw "message"` and `throw ("fmt" -f $args)` **MUST NOT** be used in catch blocks intended to rethrow → [Rethrow Anti-Pattern](#rethrow-anti-pattern)
- **[Modern]** Exception wrapping **SHOULD** use `$PSCmdlet.ThrowTerminatingError()` with the original as `InnerException` → [Wrapping Exceptions with `$PSCmdlet.ThrowTerminatingError()`](#wrapping-exceptions-with-pscmdletthrowterminatingerror)
- **[Modern]** Variables referenced in `finally` that are assigned in `try` **MUST** be initialized before the `try` block → [Set-StrictMode Considerations for finally Blocks](#set-strictmode-considerations-for-finally-blocks)
- **[Modern]** In standalone scripts intended only for independent execution, `Set-StrictMode -Version Latest` **MUST** be the first executable statement at script scope after the header and parameter constructs. With named blocks, place it first in `begin` and add `begin` if needed → [Set-StrictMode Placement for Standalone Scripts](#set-strictmode-placement-for-standalone-scripts)
- **[Modern]** Nonbundled files that support both independent execution and direct dot-sourcing **MUST** follow the dot-sourced-file rule → [Set-StrictMode Placement for Dot-Sourced Files](#set-strictmode-placement-for-dot-sourced-files)
- **[Modern]** In files bundled into a module or other aggregate script artifact, `Set-StrictMode -Version Latest` **MUST** be placed at script scope as the first executable statement in the file, after any `#requires` comments, `using` statements, and any script-level `[CmdletBinding()]`/`param` block → [Set-StrictMode Placement for Dot-Sourced Files](#set-strictmode-placement-for-dot-sourced-files)
- **[Modern]** In files intended to be dot-sourced directly into the caller's scope (test fixtures, ad-hoc scripts, build tooling), `Set-StrictMode -Version Latest` **MUST NOT** be placed at script scope; it **MUST** be placed inside the function body (as the first statement in `begin {}` when using a `begin/process/end` layout, or otherwise as the first statement in the function body) → [Set-StrictMode Placement for Dot-Sourced Files](#set-strictmode-placement-for-dot-sourced-files)

### File Writeability Testing (Quick Reference)

- **[All]** Scripts **MUST** verify file writeability before significant processing when writing output to files → [File Writeability Testing](#file-writeability-testing)
- **[v1.0]** v1.0-targeted scripts **MUST** use `.NET` approach (`Test-FileWriteability` function) → [Approaches](#approaches)
- **[Modern]** Scripts **MAY** use `.NET` or `try/catch` approach based on requirements → [Approaches](#approaches)

### Operating System Compatibility Checks (Quick Reference)

- **[All]** Scripts/functions supporting only specific operating systems **MUST** include OS compatibility checks → [Operating System Compatibility Checks](#operating-system-compatibility-checks)
- **[Modern]** PowerShell Core 6.0+ only scripts **SHOULD** use built-in `$IsWindows`, `$IsMacOS`, `$IsLinux` variables → [PowerShell Core 6.0+ OS Detection](#powershell-core-60-os-detection)
- **[v1.0]** Scripts supporting older versions **MUST** use `Test-Windows`, `Test-macOS`, `Test-Linux` functions from PowerShell_Resources → [Cross-Version OS Detection](#cross-version-os-detection)
- **[All]** Wrong OS errors **MUST** be reported consistently with existing error handling patterns → [Error Handling for Wrong OS](#error-handling-for-wrong-os)

### Output Formatting and Streams (Quick Reference)

- **[Modern]** Modern functions **MUST NOT** collect results in `List<T>` and return; **MUST** stream objects to pipeline → [Processing Collections in Modern Functions (Streaming Output)](#processing-collections-in-modern-functions-streaming-output)
- **[Modern]** Streaming function calls **SHOULD** be wrapped in @(...) to handle 0-1-Many problem → [Consuming Streaming Functions (The `0-1-Many` Problem)](#consuming-streaming-functions-the-0-1-many-problem)
- **[All]** Code supporting Windows PowerShell 5.1 that parses a JSON array **MUST** preserve the array as one object and enumerate once; use `-NoEnumerate` when the command exposes it → [Consuming Streaming Functions (The `0-1-Many` Problem)](#consuming-streaming-functions-the-0-1-many-problem)
- **[All]** Code **MUST** use Write-Warning for user-facing anomalies; Write-Debug for internal details → [Choosing Between Warning and Debug Streams](#choosing-between-warning-and-debug-streams)
- **[All]** .NET method output **MUST** be suppressed with [void](...), not | Out-Null → [Suppression of Method Output](#suppression-of-method-output)
- **[All]** `Write-Verbose` / `Write-Debug` **MUST NOT** emit raw PII, credentials, tokens, or other sensitive identifiers → [Sensitive Data in Verbose and Debug Streams](#sensitive-data-in-verbose-and-debug-streams)
- **[Modern]** Hot-path `Write-Verbose` / `Write-Debug` with string formatting **SHOULD** be guarded behind a preference check → [Performance-Sensitive `Write-Verbose` / `Write-Debug` in Hot Paths](#performance-sensitive-write-verbose--write-debug-in-hot-paths)
- **[All]** `-f` format operator **MUST** be applied inside the argument-expression parentheses of cmdlet calls → [String Formatting in Cmdlet Arguments (`-f` Scoping)](#string-formatting-in-cmdlet-arguments--f-scoping)

### Language Interop and .NET (Quick Reference)

- **[All]** `System.Collections.ArrayList` is deprecated and **MUST NOT** be used in new code; use `System.Collections.Generic.List[T]` instead → [.NET Interop Patterns: Safe and Documented](#net-interop-patterns-safe-and-documented)
- **[All]** Generic collections **MUST** provide specific type T (List[PSCustomObject], not List[object]) → [.NET Interop Patterns: Safe and Documented](#net-interop-patterns-safe-and-documented)
- **[All]** Code **MUST NOT** grow PowerShell arrays with `+=` inside accumulation loops; use `System.Collections.Generic.List[T]` when an in-memory collection is required → [.NET Interop Patterns: Safe and Documented](#net-interop-patterns-safe-and-documented)
- **[All]** String comparisons for identity, deduplication, or lookup **MUST** use an explicit comparison when the comparison rule affects results; **MUST NOT** rely on PowerShell defaults. Preserve the intended-case-insensitivity exemption and use the exact-comparison examples and target-version conditions in [String Comparison for Keys and Identity](#string-comparison-for-keys-and-identity).
- **[All]** Sorted output from distinct string keys **MUST** use a total order consistent with the consumer's comparison contract. Use a deterministic tie-breaker for distinct keys the primary comparison treats as equal. See [Ordering Distinct String Keys](#ordering-distinct-string-keys).
- **[All]** Code **MUST** use literal matching for a single non-path member or property name. Prefer a literal API or a validated expression. For pattern-only consumers, verify that escaping preserves the intended comparison. → [Literal Non-Path Names](#literal-non-path-names)

### Testing (Quick Reference)

- **[All]** Tests **SHOULD** assert observable behavior. Tests **MAY** inspect internal state when necessary and **SHOULD** explain the observation and accept correct alternatives. → [Behavioral and Structural Assertions](#behavioral-and-structural-assertions)
- **[All]** New functions **SHOULD** have corresponding Pester tests when testability is a project requirement → [Testing with Pester](#testing-with-pester)
- **[All]** Test files **MUST** use `*.Tests.ps1` naming convention → [Test File Naming and Location](#test-file-naming-and-location)
- **[All]** Tests **MUST** use Pester 6.3.0 syntax (BeforeAll, Describe, Context, It) on Windows PowerShell 5.1 with .NET Framework 4.6.2+ or PowerShell 7.4+ → [Testing with Pester](#testing-with-pester)
- **[All]** Tests **SHOULD** use Arrange-Act-Assert pattern in test cases → [Test Structure: Arrange-Act-Assert](#test-structure-arrange-act-assert)
- **[All]** Tests **MUST** verify all documented return codes for functions → [Testing Return Code Conventions](#testing-return-code-conventions)
- **[All]** `Test-*` functions **MUST** have tests for both `$true` and `$false` cases → [Testing Return Code Conventions](#testing-return-code-conventions)
- **[All]** Tests asserting property names on `[pscustomobject]` **MUST** use order-insensitive comparisons → [Testing Property Names on PSCustomObject](#testing-property-names-on-pscustomobject)
- **[All]** Tests asserting strongly-typed array properties **MUST** check non-emptiness first, then assert the exact array type with `-is`; **MUST NOT** permit `[object[]]` fallback → [Testing Strongly-Typed Array Properties](#testing-strongly-typed-array-properties)
- **[All]** Test `BeforeAll` dot-sourcing **MUST** use the `Split-Path` + `Join-Path` two-step pattern; multi-segment `Join-Path` forms **MUST NOT** be used → [Test File Dot-Sourcing Pattern](#test-file-dot-sourcing-pattern)
- **[All]** Module tests **SHOULD** load the intended artifact by an explicit path and verify its identity. Name-based internal scope **MUST NOT** silently select another copy → [Module Identity in Tests](#module-identity-in-tests)
- **[All]** Tests iterating a returned collection with `foreach` **MUST** assert non-emptiness before the loop → [Defensive Assertions Before Iteration and Indexing](#defensive-assertions-before-iteration-and-indexing)
- **[All]** Tests accessing specific indices of a returned collection **MUST** assert count before any indexed access → [Defensive Assertions Before Iteration and Indexing](#defensive-assertions-before-iteration-and-indexing)
- **[All]** Tests for bug fixes or outside-input handling **SHOULD** reject relevant deliberate mistakes and accept meaningful correct alternatives where available. Review the contract before using a finite set of results to remove test cases → [Checking Tests Against Deliberate Changes](#checking-tests-against-deliberate-changes)
- **[All]** Tests asserting that a call does not throw **MUST** use `{ ... } | Should -Not -Throw` and **MUST NOT** rely on `try/catch` plus negated assertions on exception text → [Asserting Successful Execution With Should -Not -Throw](#asserting-successful-execution-with-should--not--throw)
- **[All]** Tests verifying mock invocations **MUST** use `Should -Invoke` or `Should -InvokeVerifiable`; `Assert-MockCalled` and `Assert-VerifiableMock` **MUST NOT** be used → [Mocking External Dependencies](#mocking-external-dependencies)
- **[All]** For mock invocation counts, `-Times <N>` without `-Exactly` checks for at least N calls when N is positive. `-Times 0` checks for exactly zero. Use `-Exactly` when the contract requires an exact count → [Mocking External Dependencies](#mocking-external-dependencies)
- **[All]** When code under test passes a composed query, command, or request string to a mock, at least one test **SHOULD** assert the string's required structure; negated checks **MUST NOT** be the only contract assertion → [Asserting Query and Command Strings Sent to Mocks](#asserting-query-and-command-strings-sent-to-mocks)
- **[All]** PSScriptAnalyzer CI integrations that emit host-native diagnostics **MUST** use the active CI host's command format → [PSScriptAnalyzer CI Diagnostic Output](#psscriptanalyzer-ci-diagnostic-output)
- **[All]** Host-neutral, local, and interactive PSScriptAnalyzer runs **SHOULD** use plain output. Ambiguous, missing, or contradictory host detection **MUST** fall back to plain output. Plain diagnostics in CI logs **MUST** follow the plain diagnostic requirements → [PSScriptAnalyzer CI Diagnostic Output](#psscriptanalyzer-ci-diagnostic-output)
- **[All]** A PSScriptAnalyzer severity filter that feeds a CI gate **MUST** include `ParseError`, unless the gate separately parses every input and fails on parse errors → [PSScriptAnalyzer Severity Filters and Parse Errors](#psscriptanalyzer-severity-filters-and-parse-errors)
- **[All]** A PSScriptAnalyzer settings file **MUST NOT** enable or configure a rule whose severity its `Severity` filter leaves out → [PSScriptAnalyzer Severity Filters and Parse Errors](#psscriptanalyzer-severity-filters-and-parse-errors)
- **[All]** CI Pester discovery and execution **MUST** be scoped to the project-owned `tests/` tree or documented test root, not the repository root → [Running Pester Tests](#running-pester-tests)
- **[All]** CI Pester discovery **MUST** use one explicit list of owned `*.Tests.ps1` files, including hidden files, for the no-tests decision and file-backed `Run.Container` entries. Only an absent test root or an empty owned list **MAY** skip → [Running Pester Tests](#running-pester-tests)

<!-- rationale-anchor: executive-summary-author-profile -->

## Code Layout and Formatting

### Indentation Rules

Indentation **MUST** use four spaces for all logical blocks, including param declarations, conditional statements (if/else), loops, and function bodies—tabs **MUST NOT** be used.

### Brace Placement (OTBS)

Bracing **MUST** follow the "One True Brace Style" (OTBS). Opening braces **MUST** be placed at the end of the statement line. The body **MUST** begin on the next line. The closing brace **MUST** start on a new line, aligned with the opening statement. This applies to functions, conditionals, and most script blocks, including `switch` clause bodies.

An empty code block **MAY** use `{ }` on the statement line. This exception applies when the braces enclose only whitespace. A block with a comment inside the braces follows the multiline layout. To explain a compact empty block, put the comment on the preceding line or after the closing brace.

```powershell
$strMode = 'Text'
switch ($strMode) {
    'Text' {
        'Text mode'
    }
}
```

### Exception: catch, finally, and else Keywords

> The `catch`, `finally`, `else` and `elseif` keywords **MUST** follow the preceding block’s closing brace (`}`) on the **same line**. This gives connected clauses a consistent layout and keeps an `else` or `elseif` attached to its `if` when code is entered or pasted one line at a time at an interactive prompt. A complete script permits a newline before each of these keywords.
>
> **Compliant `if/else`:**
>
> ```powershell
> if ($condition) {
>     # ...
> } else {
>     # ...
> }
> ```
>
> **Compliant `try/catch`:**
>
> ```powershell
> try {
>     # ...
> } catch {
>     # ...
> } finally {
>     # ...
> }
> ```

### Operator Spacing and Alignment

Whitespace **MUST** be used precisely to enhance clarity: a single space **MUST** surround operators (e.g., -gt, =, -and, -eq) and **MUST** follow commas in parameter lists or arrays, with no unnecessary spaces inside parentheses, brackets, or subexpressions. Line terminators **SHOULD** avoid semicolons entirely, as they are unnecessary and can complicate edits.

Code **MUST** use **exactly one space** on either side of an operator (e.g., `=`, `-eq`). Code **MUST NOT** add extra whitespace to vertically align operators across multiple lines. An analyzer or formatter configured to align assignments can request extra spaces in a multiline hashtable.

### Editor and Analyzer Settings

PowerShell editor formatting and PSScriptAnalyzer are optional. Verify the effective settings and the resulting layout with the versions the project supports.

#### Brace Enforcement with PSScriptAnalyzer

**[All]** Projects using PSScriptAnalyzer to check this brace style **SHOULD** enable both `PSPlaceOpenBrace` and `PSPlaceCloseBrace` with `IgnoreOneLineBlock = $false` to detect common nonempty one-line blocks. The analyzer can report allowed empty blocks. The formatter can expand them. Review diagnostics and formatter changes against the [empty-block exception](#brace-placement-otbs). Keep connected `else`, `elseif`, `catch` and `finally` on the preceding closing-brace line.

Use the multiline form for an empty block if the project requires zero brace diagnostics.

Merge the entries below into the project's existing `Rules` table. Verify that the effective `IncludeRules` and `ExcludeRules` select both brace rules. Keep unrelated diagnostics, and follow [PSScriptAnalyzer Severity Filters and Parse Errors](#psscriptanalyzer-severity-filters-and-parse-errors). Check representative code for brace placement and alignment in addition to running the rules.

For [operator spacing](#operator-spacing-and-alignment), disable `PSAlignAssignmentStatement` as shown or exclude it from the effective selection. Review existing assignments for extra spaces separately. Disabling the rule can leave existing padding in place.

```powershell
@{
    Rules = @{
        PSPlaceOpenBrace = @{
            Enable = $true
            OnSameLine = $true
            NewLineAfter = $true
            IgnoreOneLineBlock = $false
        }
        PSPlaceCloseBrace = @{
            Enable = $true
            NewLineAfter = $false
            IgnoreOneLineBlock = $false
        }
        PSAlignAssignmentStatement = @{
            Enable = $false
        }
    }
}
```

<!-- rationale-anchor: brace-and-assignment-alignment-checks -->

### Line Length and Wrapping

Lines **SHOULD NOT** exceed 114 characters, including indentation. The recommendation counts source characters. A line of 115 characters is the first beyond the recommendation. Terminal display width can vary. Projects that use the optional PSScriptAnalyzer long-line check **SHOULD** enable and select `PSAvoidLongLines` with `MaximumLineLength = 114`.

Keep a statement on one line when it fits and remains clear. Split a fitting statement when separate lines make a collection, pipeline, or logical grouping easier to read. Wrap ordinary comments and help text where practical. A line **MAY** exceed 114 characters when splitting one item would impair its use, such as a URL, a necessary literal or regular expression, or a copyable example command. Apply the exception to that item. The optional check can report a line that qualifies for the exception.

Prefer a syntactically valid break after a binary operator, pipe, comma, assignment operator, or opening delimiter such as `(`, `@(`, or `@{`. A break after an operator or comma takes the place of the following space. Line continuation **SHOULD NOT** use backticks. Keep each token intact and preserve the expression's meaning. Use syntax supported by the declared PowerShell target.

Use four spaces per indentation level and retain the rules for arrays, hashtables, and nested blocks.

- After a binary operator or bare assignment, keep the continuation at the statement's indentation. Inside an open parenthesis, keep the indentation set by that parenthesis.
- After an opening parenthesis, indent the contents one level.
- After the first pipeline break, indent one level and keep successive stages at that level.
- For multiline method calls, follow [Multi-line Method Indentation](#multi-line-method-indentation), including the additional level for a script block.

The continuation examples target Windows PowerShell 5.1 and PowerShell 7. The assignments below capture `12`, `'example'`, `12`, and `'a'`, in order.

```powershell
$intTotal = 10 +
2

$strName =
'example'

$intGrouped = (
    10 + 2
)

$strFirst = @('b', 'a') |
    Sort-Object |
    Select-Object -First 1
```

This array fits on one line. Separate lines make the elements easier to scan.

```powershell
$arrLabels = @(
    'source'
    'target'
)
```

Wrap ordinary prose at a word boundary. Keep an indivisible URL on one line so readers can copy it.

```powershell
# This ordinary help comment explains how to validate source layout.
# It can be split at a word boundary without changing meaning.
# https://github.com/franklesniak/PSStyleGuide/blob/89f6073b58dce99099c81ce103ed0620aba5b36c/docs/dependency-maintenance.md
```

<!-- rationale-anchor: line-length-and-wrapping-rationale -->

### Multi-line Method Indentation

Indent wrapped method arguments one level inside the call. The contents of a multiline script block or hashtable passed as an argument **MUST** use one additional indentation level. In the following examples, the cast's parentheses and the method call each add one level. The hashtable entries and the script-block body add a third level.

```powershell
[void]($list.Add(
        [pscustomobject]@{
            # This line is indented three times:
            # 1. For the opening parenthesis
            # 2. For the .Add() method
            # 3. For the [pscustomobject]@{...} block
            Key = $Value
        }
    ))
```

```powershell
[void]($objList.Add(
        {
            'block-result'
        }
    ))
```

### Blank Line Usage

Blank lines **SHOULD** be used sparingly but effectively: two **SHOULD** surround function definitions for visual separation, and single blanks **SHOULD** group related logic within functions (e.g., before a block comment or between setup and main logic). Regions (#region ... #endregion) **SHOULD** logically group elements like licenses or helper sections, improving navigability in larger scripts.

Blank lines **MUST** be completely empty—they **MUST NOT** contain any whitespace characters (spaces or tabs).

**Compliant (blank line is truly empty):**

```powershell
{
    Invoke-SomeCmdlet

    Invoke-AnotherCmdlet
}
```

**Non-Compliant (blank line contains spaces):**

The `␠` marker below illustrates a space on an otherwise blank line; it is not PowerShell syntax. Do not copy the marker.

```powershell
{
    Invoke-SomeCmdlet
␠
    Invoke-AnotherCmdlet
}
```

### Trailing Whitespace

**Lines MUST NOT end with trailing whitespace** (spaces or tabs). Most modern editors can be configured to automatically remove trailing whitespace on save, which is **RECOMMENDED**.

### Final Newline and Script Line Endings

A nonempty text file **MUST** end with exactly one line terminator after its last line of content. Use one LF for LF text or one CRLF pair for CRLF text. Do not add empty or whitespace-only lines at the end. Apply the adopting repository’s empty-file policy to intentionally empty files.

An adopting repository **MAY** select LF or CRLF for `.ps1` source files. It **SHOULD** apply the selected convention consistently. A separate byte-exact artifact contract governs that artifact’s final bytes. Preserve its line-ending, encoding, and BOM requirements.

| Ending after the last content character | LF text | CRLF text |
| --- | --- | --- |
| No terminator | Fail | Fail |
| One LF (`0A` in an ASCII-compatible encoding) | Pass | Fail |
| One CRLF pair (`0D 0A` in an ASCII-compatible encoding) | Fail | Pass |
| Two LF terminators or two CRLF pairs | Fail | Fail |
| A trailing whitespace-only line | Fail | Fail |

### Variable Delimiting in Strings

When a variable in an expandable string (`"..."`) is immediately followed by punctuation (especially a colon `:`) or other text that is not part of the variable name, it can cause parsing errors.

- **Non-Compliant (Ambiguous):**

  ```powershell
  $strMessage = "$SSORegion: Error occurred"
  ```

- **Compliant (Preferred):** Use curly braces to explicitly delimit the variable name:

  ```powershell
  $strMessage = "${SSORegion}: Error occurred"
  ```

- **Compliant (Also Preferred):** Use the `-f` format operator, which avoids all parsing ambiguity.

  ```powershell
  $strMessage = ("{0}: Error occurred" -f $SSORegion)
  ```

### String Formatting in Cmdlet Arguments (`-f` Scoping)

When a composed string expression is passed to a cmdlet or language construct using parentheses as the argument expression (for example `Write-Warning`, `Write-Host`, `Write-Error`, `Write-Verbose`, `Write-Debug`, `Write-Output`, or `throw (...)`), any `-f` format operator **MUST** be applied inside the same parentheses that form the argument expression. Once the argument-expression parentheses close, PowerShell may parse `-f` as a parameter token rather than as the format operator.

See also [Variable Delimiting in Strings](#variable-delimiting-in-strings) for broader guidance on composing strings safely.

- **Non-Compliant:**

  ```powershell
  Write-Warning ("foo {0}" + "bar") -f $x
  ```

- **Compliant (Preferred):** Place the `-f` operator inside the argument-expression parentheses:

  ```powershell
  Write-Warning (("foo {0}" + "bar") -f $x)
  ```

- **Compliant (Alternative):** Assign the formatted string to a variable first:

  ```powershell
  $strMessage = ("foo {0}" + "bar") -f $x
  Write-Warning $strMessage
  ```

### File Encoding

PowerShell `.ps1` source files **MUST** be saved as UTF-8 **without** a Byte Order Mark (BOM, `U+FEFF`), **unless** the script contains non-ASCII characters (e.g., accented characters, CJK text, or special symbols in string literals or comments) **and** must run on Windows PowerShell v5.1 or earlier. In that case, the file **MUST** either (a) be saved as UTF-8 **with** BOM so that Windows PowerShell can detect the encoding, or (b) remain ASCII-only so that BOM-less UTF-8 and the system ANSI code page produce identical byte sequences. This exception does not apply to PowerShell 7+, which defaults to UTF-8. Editors used for PowerShell development **SHOULD** be configured to save `.ps1` files as UTF-8 without BOM by default. If tool-specific examples are included, they **SHOULD** be presented as examples rather than assumptions that all environments behave identically.

### Programmatic File Writing Encoding

When writing or generating text files programmatically (for example, build scripts producing `.psm1` files or code generators producing repository artifacts), the output encoding **MUST** be specified explicitly so results are deterministic across PowerShell versions.

The preferred cross-version pattern for UTF-8 without BOM **SHOULD** use a `.NET` encoding object:

```powershell
$objUtf8NoBomEncoding = New-Object -TypeName System.Text.UTF8Encoding -ArgumentList $false
[System.IO.File]::WriteAllText($strOutputFilePath, $strFileContent, $objUtf8NoBomEncoding)
```

`Set-Content` and similar cmdlets **MUST** include an explicit `-Encoding` parameter when writing generated artifacts, because default encoding behavior varies across PowerShell versions and can make output non-deterministic.

`-Encoding utf8NoBOM` **MUST NOT** be the required cross-version pattern, because it is unavailable in Windows PowerShell 5.1. For code that explicitly targets only PowerShell 7+, it **MAY** be used.

### Line Endings for Byte-Exact Text Artifacts

When a PowerShell script or test produces text output whose identity is its exact byte sequence (for example, golden baselines, snapshot fixtures, hash inputs, or signed payloads), the producer **MUST** normalize line endings to LF at serialization time. Consumers reading the entire file as text **MUST NOT** use `Get-Content` without `-Raw`; they **MUST** use `Get-Content -Raw` or the equivalent .NET `[System.IO.File]::ReadAllText()` API. Those text-returning APIs are acceptable only for text-level comparison when the encoding convention, including BOM presence or absence, is already fixed. For true byte-for-byte identity (for example, hash inputs and signed payloads), consumers **MUST** use `[System.IO.File]::ReadAllBytes()`, because `Get-Content -Raw` and `[System.IO.File]::ReadAllText()` decode bytes into a `System.String` and can mask byte-level differences such as a UTF-8 BOM or other encoding distinctions.

Cross-version differences in `ConvertTo-Json` and other serializers can emit CRLF on some hosts and LF on others, causing byte-exact comparisons to fail unless line endings are normalized in memory before writing or comparing. The recommended pattern is to normalize CRLF to LF immediately after serialization:

```powershell
$strJson = $objInput | ConvertTo-Json -Depth 5
$strJson = $strJson -replace "`r`n", "`n"
# If the artifact convention requires a trailing LF, also append one:
# $strJson = $strJson + "`n"
```

`Get-Content` without `-Raw` strips line terminators and returns an array of lines rather than the original on-disk text, so it **MUST NOT** be used for byte-exact comparison. Use `Get-Content -Raw` or `[System.IO.File]::ReadAllText()` to read the decoded text as a single string when the comparison is text-level, or use `[System.IO.File]::ReadAllBytes()` when true byte-for-byte identity is required. When using the .NET APIs, paths **MUST** first be resolved to an absolute filesystem path per [Resolving Paths for .NET Static Methods](#resolving-paths-for-net-static-methods).

## Capitalization and Naming Conventions

Public identifiers (functions, parameters, properties) **MUST** use PascalCase. Keywords (`function`, `param`, `if`, `else`, `return`, `trap`) **MUST** be lowercase. Operators (`-gt`, `-eq`) **MUST** be lowercase with surrounding spaces. Local variables **MUST** use camelCase with a type-hinting prefix (e.g., `$strMessage`, `$intReturnValue`, `$boolResult`, `$arrElements`).

<!-- rationale-anchor: overview-of-observed-naming-discipline -->

### Script and Function Naming: Full Explicit Form

**Function names** **MUST** strictly adhere to the **Verb-Noun** pattern using **approved verbs** and **singular nouns**, rendered in **PascalCase**. Examples include:

- `Convert-StringToObject`
- `Get-ReferenceToLastError`
- `Test-ErrorOccurred`
- `Split-StringOnLiteralString`

### Script and Function Naming: Approved Verbs

Functions **MUST** use approved PowerShell verbs. Run `Get-Verb` for the complete list. If a verb (like `Review` or `Check`) is not approved, choose the closest alternative (e.g., `Get-` or `Test-`). For the full reference, see [Microsoft's Approved Verbs](https://learn.microsoft.com/en-us/powershell/scripting/developer/cmdlet/approved-verbs-for-windows-powershell-commands?view=powershell-7.5).

> **Note:** The term *verb* in PowerShell describes any word implying an action, even if it isn't a standard English verb (e.g., `New`).

**Reserved verbs** (do not use): `ForEach` (`foreach`), `Ping` (`pi`), `Sort` (`sr`), `Tee` (`te`), `Where` (`wh`).

#### Similar Verbs for Different Actions

The following similar verbs represent different actions.

##### `New` vs. `Add`

Use the `New` verb to create a new resource. Use the `Add` to add something to an existing container or resource. For example, `Add-Content` adds output to an existing file.

##### `New` vs. `Set`

Use the `New` verb to create a new resource. Use the `Set` verb to modify an existing resource, optionally creating it if it doesn't exist, such as the `Set-Variable` cmdlet.

##### `Find` vs. `Search`

Use the `Find` verb to look for an object. Use the `Search` verb to create a reference to a resource in a container.

##### `Get` vs. `Read`

Use the `Get` verb to obtain information about a resource (such as a file) or to obtain an object with which you can access the resource in future. Use the `Read` verb to open a resource and extract information contained within.

##### `Invoke` vs. `Start`

Use the `Invoke` verb to perform synchronous operations, such as running a command and waiting for it to end. Use the `Start` verb to begin asynchronous operations, such as starting an autonomous process.

##### `Ping` vs. `Test`

Use the `Test` verb.

#### Common Verbs

| Verb (alias) | Synonyms to avoid |
| --- | --- |
| `Add` (`a`) | Append, Attach, Concatenate, Insert |
| `Clear` (`cl`) | Flush, Erase, Release, Unmark, Unset, Nullify |
| `Close` (`cs`) | |
| `Copy` (`cp`) | Duplicate, Clone, Replicate, Sync |
| `Enter` (`et`) | Push, Into |
| `Exit` (`ex`) | Pop, Out |
| `Find` (`fd`) | Search |
| `Format` (`f`) | |
| `Get` (`g`) | Read, Open, Cat, Type, Dir, Obtain, Dump, Acquire, Examine, Find, Search |
| `Hide` (`h`) | Block |
| `Join` (`j`) | Combine, Unite, Connect, Associate |
| `Lock` (`lk`) | Restrict, Secure |
| `Move` (`m`) | Transfer, Name, Migrate |
| `New` (`n`) | Create, Generate, Build, Make, Allocate |
| `Open` (`op`) | |
| `Optimize` (`om`) | |
| `Pop` (`pop`) | |
| `Push` (`pu`) | |
| `Redo` (`re`) | |
| `Remove` (`r`) | Clear, Cut, Dispose, Discard, Erase |
| `Rename` (`rn`) | Change |
| `Reset` (`rs`) | |
| `Resize` (`rz`) | |
| `Search` (`sr`) | Find, Locate |
| `Select` (`sc`) | Find, Locate |
| `Set` (`s`) | Write, Reset, Assign, Configure, Update |
| `Show` (`sh`) | Display, Produce |
| `Skip` (`sk`) | Bypass, Jump |
| `Split` (`sl`) | Separate |
| `Step` (`st`) | |
| `Switch` (`sw`) | |
| `Undo` (`un`) | |
| `Unlock` (`uk`) | Release, Unrestrict, Unsecure |
| `Watch` (`wc`) | |

#### Communications Verbs

| Verb (alias) | Synonyms to avoid |
| --- | --- |
| `Connect` (`cc`) | Join, Telnet, Login |
| `Disconnect` (`dc`) | Break, Logoff |
| `Read` (`rd`) | Acquire, Prompt, Get |
| `Receive` (`rc`) | Read, Accept, Peek |
| `Send` (`sd`) | Put, Broadcast, Mail, Fax |
| `Write` (`wr`) | Put, Print |

#### Data Verbs

| Verb (alias) | Synonyms to avoid |
| --- | --- |
| `Backup` (`ba`) | Save, Burn, Replicate, Sync |
| `Checkpoint` (`ch`) | Diff |
| `Compare` (`cr`) | Diff |
| `Compress` (`cm`) | Compact |
| `Convert` (`cv`) | Change, Resize, Resample |
| `ConvertFrom` (`cf`) | Export, Output, Out |
| `ConvertTo` (`ct`) | Import, Input, In |
| `Dismount` (`dm`) | Unmount, Unlink |
| `Edit` (`ed`) | Change, Update, Modify |
| `Expand` (`en`) | Explode, Uncompress |
| `Export` (`ep`) | Extract, Backup |
| `Group` (`gp`) | |
| `Import` (`ip`) | BulkLoad, Load |
| `Initialize` (`in`) | Erase, Init, Renew, Rebuild, Reinitialize, Setup |
| `Limit` (`l`) | Quota |
| `Merge` (`mg`) | Combine, Join |
| `Mount` (`mt`) | Connect |
| `Out` (`o`) | |
| `Publish` (`pb`) | Deploy, Release, Install |
| `Restore` (`rr`) | Repair, Return, Undo, Fix |
| `Save` (`sv`) | |
| `Sync` (`sy`) | Replicate, Coerce, Match |
| `Unpublish` (`ub`) | Uninstall, Revert, Hide |
| `Update` (`ud`) | Refresh, Renew, Recalculate, Re-index |

#### Diagnostic Verbs

| Verb (alias) | Synonyms to avoid |
| --- | --- |
| `Debug` (`db`) | Diagnose |
| `Measure` (`ms`) | Calculate, Determine, Analyze |
| `Ping` (`pi`) — *deprecated; use `Test`* | |
| `Repair` (`rp`) | Fix, Restore |
| `Resolve` (`rv`) | Expand, Determine |
| `Test` (`t`) | Diagnose, Analyze, Salvage, Verify |
| `Trace` (`tr`) | Track, Follow, Inspect, Dig |

#### Lifecycle Verbs

| Verb (alias) | Synonyms to avoid |
| --- | --- |
| `Approve` (`ap`) | |
| `Assert` (`as`) | Certify |
| `Build` (`bd`) — *PS 6+* | |
| `Complete` (`cp`) | |
| `Confirm` (`cn`) | Acknowledge, Agree, Certify, Validate, Verify |
| `Deny` (`dn`) | Block, Object, Refuse, Reject |
| `Deploy` (`dp`) — *PS 6+* | |
| `Disable` (`d`) | Halt, Hide |
| `Enable` (`e`) | Start, Begin |
| `Install` (`is`) | Setup |
| `Invoke` (`i`) | Run, Start |
| `Register` (`rg`) | |
| `Request` (`rq`) | |
| `Restart` (`rt`) | Recycle |
| `Resume` (`ru`) | |
| `Start` (`sa`) | Launch, Initiate, Boot |
| `Stop` (`sp`) | End, Kill, Terminate, Cancel |
| `Submit` (`sb`) | Post |
| `Suspend` (`ss`) | Pause |
| `Uninstall` (`us`) | |
| `Unregister` (`ur`) | Remove |
| `Wait` (`w`) | Sleep, Pause |

#### Security Verbs

| Verb (alias) | Synonyms to avoid |
| --- | --- |
| `Block` (`bl`) | Prevent, Limit, Deny |
| `Grant` (`gr`) | Allow, Enable |
| `Protect` (`pt`) | Encrypt, Safeguard, Seal |
| `Revoke` (`rk`) | Remove, Disable |
| `Unblock` (`ul`) | Clear, Allow |
| `Unprotect` (`up`) | Decrypt, Unseal |

#### Other Verbs

| Verb (alias) | Synonyms to avoid |
| --- | --- |
| `Use` (`u`) | |

### Script and Function Naming: Nouns

**Noun Singularity:** The noun **MUST** be singular, even if the function returns multiple objects. This is a core PowerShell convention (e.g., `Get-Process`, `Get-ChildItem`) and corresponds to the **PSScriptAnalyzer `PSUseSingularNouns`** rule. The noun describes the *type* of object the function works with, not the *quantity* of its output.

- **Correct:** `Get-Process` (returns *many* process objects)
- **Incorrect:** `Get-Processes`
- **Correct:** `Expand-TrustPrincipal` (operates on *one* principal node, even if it results in many values)
- **Incorrect:** `Expand-TrustPrincipals`

### Module Naming: Noun-Based Containers

**Modules are treated as .NET Namespaces or Class Libraries (Containers), not Actions.** Therefore, Module names **MUST** be **PascalCase Nouns** or **Noun Phrases**.

- **Correct:** `ObjectFlattener`, `NetworkManager`, `DataParser`
- **Incorrect:** `FlattenObject`, `ManageNetwork`, `ParseData`

Module names **MUST NOT** be compromised for the sake of keyword searching.

**[Modern]** In module-based code, the **Module Manifest (`.psd1`)** handles discoverability. The `Tags` key in the manifest **MUST** be populated aggressively with relevant keywords (including verbs) to ensure the module is found during searches, while keeping the architectural name pure.

### Do Not Use Aliases

Aliases (e.g., `gci`, `gps`) or abbreviated forms **MUST NOT** appear in the code. Even common operations **MUST** use full command names.

Furthermore, **Modules MUST NOT export "Compatibility Aliases"** solely to bridge a gap between a module name and a command name (e.g., do **not** export `Flatten-Object` when the correct command is `ConvertTo-FlatObject`).

**Exceptions:**

Aliases **MAY** only be exported in a Module Manifest if they provide genuine short-hand convenience for *interactive* users (e.g., `cfo` for `ConvertTo-FlatObject`) and are strictly documented as optional. They **MUST NOT** be used to mask non-approved verbs.

### Parameter Naming

**Parameter names** **MUST** use PascalCase and be highly descriptive (e.g., `$ReferenceToResultObject`, `$StringToProcess`, `$PSVersion`). The `ReferenceTo` prefix for `[ref]` parameters signals **pass-by-reference** semantics. [ref] **MUST** be used only when data needs to be written back to the caller’s scope; for passing complex objects that do not need modification, pass by value.

### Local Variable Naming: Type-Prefixed camelCase

Local variables follow a **Hungarian-style notation** combining a **type-hinting prefix** with **descriptive `camelCase`**. The descriptive portion of each name—everything after the type prefix—**MUST** use fully spelled-out words, except for technical acronyms established for that meaning by the relevant specification, language, or official API.

- **Prefixes:** `$str` (string), `$int` (integer), `$dbl` (double), `$bool` (boolean), `$arr` (array), `$obj` (object/default), `$hashtable` (hashtable), `$list` (generic list), etc.
- **Default prefix — `obj`:** Use `$obj` for any .NET type that does not have a dedicated approved prefix above. This includes enum values (e.g., `$objActionPreference`), complex .NET reference types (e.g., `$objMemoryStream`), and `[pscustomobject]` instances (e.g., `$objResult`).
- **Open-ended list:** The "etc." above means additional descriptive prefixes such as `$ref` and `$version` are permitted when they provide immediate type clarity (e.g., `$refLastKnownError`, `$versionPowerShell`). However, authors **SHOULD NOT** invent ad hoc abbreviated type-name prefixes when a canonical documented prefix already exists. Specifically:
  - Do **not** use `$enumActionPreference`; use `$objActionPreference` instead (enum values fall under the default `$obj` prefix).
  - Do **not** use `$hashSeen`, `$hashResult`, etc.; use `$hashtableSeen`, `$hashtableResult`, etc. instead (the canonical prefix for hashtables is `$hashtable`, not the abbreviated `$hash`).
- **Descriptive Name:** The **MUST** for spelled-out words applies to the part after the prefix. The **SHOULD NOT** for ad hoc prefixes applies to the prefix.

**Examples:**

- `$strPolicyString` (not `$strS` or `$strPolicy`)
- `$objMemoryStream` (not `$objMs` or `$stream`)
- `$arrStatements` (not `$arrStmt` or `$stmts`)
- `$strMessage`
- `$intReturnValue`
- `$boolResult`
- `$arrElements`
- `$hashtableSettings`
- `$objActionPreference`
- `$objResult`
- `$refLastKnownError`
- `$versionPowerShell`

#### Established Technical Acronyms in Local Names

Use an acronym only when a relevant specification, language, or official API uses it for that meaning. Keep the existing type prefix. Apply these casing rules:

- Capitalize both letters of a two-letter acronym, as in `$strIPAddress`. Do not mechanically capitalize every two-letter part of a compound.
- Treat `Id` and `Ok` as words, as in `$strUserId` and `$boolIsOk`.
- Use Pascal case for acronyms of three or more letters, as in `$strJson`, `$objFunctionAst`, `$hashtableSdk`, and `$boolEof`.
- Preserve established spelling when referring to a command. Use `Start-AzureRmVM` and avoid recasing it as `Start-AzureRmVm`.
- Team-only shorthand and ambiguous terms **MUST** be spelled out.

```powershell
# Compliant
$strJson = ConvertTo-Json -InputObject $objValue # JSON names the serialized format.
$objFunctionAst = $objParsedFunction # AST names a PowerShell syntax-tree node.
$hashtableSdk = @{ TargetFramework = 'net10.0' } # SDK names a software development kit.
$boolEof = $objXmlReader.EOF # EOF names the end-of-stream state in XmlReader.
$strIPAddress = '192.0.2.10'
$strUserId = 'user-123'
$boolIsOk = $true
$strTransfer = 'complete'

# Non-Compliant
$strJSON = ConvertTo-Json -InputObject $objValue # The format acronym takes the casing Json.
$objFunctionAST = $objParsedFunction # The syntax tree acronym takes the casing Ast.
$hashtableSDK = @{ TargetFramework = 'net10.0' } # The development kit acronym takes the casing Sdk.
$boolEOF = $objXmlReader.EOF # The EOF acronym takes the casing Eof.
$strIpAddress = '192.0.2.10'
$strUserID = 'user-123'
$boolIsOK = $true
$strXfr = 'complete'
```

<!-- RATIONALE: established-technical-acronyms-in-local-names -->

<!-- rationale-anchor: local-variable-naming-defensive-design-philosophy -->

### Path and Scope Handling

Code **SHOULD** avoid relative paths (`.`, `..`) and the **home directory shortcut `~`** entirely. This is due to:

- `~` behavior varies by provider (FileSystem vs. Registry vs. others).
- Relative paths depend on `[Environment]::CurrentDirectory`, which **MAY** diverge from `$PWD` when calling .NET methods or external tools.

Instead, **explicit scoping** **SHOULD** be used:

```powershell
$global:ErrorActionPreference
```

For shared state, use:

- `$Script:varName` for module/script-level variables
- `$Global:varName` for session-wide state

This eliminates environment-dependent behavior and ensures deterministic execution.

> **Note:** The guidance to avoid relative paths targets bare `.` / `..` paths
> that depend on `[Environment]::CurrentDirectory` or `$PWD`. Paths anchored to
> `$PSScriptRoot` — such as `"$PSScriptRoot/../config.json"` or
> `Join-Path -Path $PSScriptRoot -ChildPath '../src/Helper.ps1'` — are
> **deterministic** because they resolve relative to the executing script's
> directory, not the process working directory.

**Non-compliant** (CWD-dependent):

```powershell
# Bad — result changes depending on where the caller invoked the script:
Get-Content -Path '../config.json'
```

**Compliant** (`$PSScriptRoot`-anchored):

```powershell
# Good — always resolves relative to the script's own directory:
Get-Content -LiteralPath (Join-Path -Path $PSScriptRoot -ChildPath '../config.json')
```

**[All] On Windows, code MUST check every original component of a Git repository-relative path before passing it to `GetFullPath`, `Resolve-Path`, `Get-Item`, or another provider operation.** Reject a component that ends with a period or space, contains a forward slash (`/`), a backslash (`\`), `<`, `>`, `:`, a double quote, `|`, `?`, `*`, or a control character, or is a reserved device name such as `NUL` or `COM1`, including a device name followed by an extension. These spellings can change the component boundaries or address an NTFS stream, another drive, a device, or an invalid path. Report the original name as unsafe. Do not normalize a rejected component and then read the resulting alias.

<!-- RATIONALE: windows-component-and-listed-name-checks -->

#### Resolving Paths for .NET Static Methods

**[All]** When a script or function passes a user-provided or otherwise unresolved PowerShell path to a .NET file API (for example, `[System.IO.File]::WriteAllText()`, `[System.IO.File]::WriteAllLines()`, or other `System.IO.*` methods that expect a file-system path), the path **MUST** first be converted to an absolute file-system path via `$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath()`. This method assumes the path resolves through the FileSystem provider; non-FileSystem provider paths (such as `HKLM:\…` or `Cert:\…`) **MUST NOT** be passed to `System.IO.*` methods.

**Compliant:**

```powershell
# Resolve the PowerShell path before passing it to .NET
$strOutputPath = '.\output.txt'
$strOutputPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($strOutputPath)
[System.IO.File]::WriteAllText($strOutputPath, $strContent, $objEncoding)
```

**Non-Compliant:**

```powershell
# Non-Compliant: passing an unresolved PowerShell path directly to a .NET method
$strOutputPath = '.\output.txt'
[System.IO.File]::WriteAllText($strOutputPath, $strContent, $objEncoding)
```

<!-- rationale-anchor: options-for-local-variable-prefixes-analysis -->
<!-- rationale-anchor: summary-naming-as-defensive-architecture -->

## Documentation and Comments

<!-- rationale-anchor: overview-of-documentation-philosophy -->

### Comment-Based Help: Structure and Format

All functions, script entry points, and distributable scripts **MUST** include **full comment-based help** using **single-line comments** (`#`) with **dotted keywords**. Illustrative fragments, non-entry-point library source, and disposable fixtures are outside the script-level requirement unless they also serve as script entry points or distributable scripts.

Function help **MUST** appear **inside the function**, **immediately above the `param` block**. For scripts, follow [Script-Level Help Placement](#script-level-help-placement).

**Required sections**: `.SYNOPSIS`, `.DESCRIPTION`, `.PARAMETER` (one per declared parameter, if any), `.EXAMPLE` (multiple with input, output, and explanation), `.INPUTS`, `.OUTPUTS` (document all outputs; when integer status codes are used, include full mapping of codes to meanings), `.NOTES` (positional parameters, [versioning](#function-and-script-versioning)).

> **Note:** If a function or script declares no parameters (excluding implicit common parameters), omit the `.PARAMETER` section.

**Example of complete help block** (from [`ConvertFrom-ExampleText`](#positional-parameter-support)):

```powershell
# .SYNOPSIS
# Converts delimited example text to a result object and extra strings.
#
# .DESCRIPTION
# Splits text on the pipe character. Writes the first field and the selected
# PowerShell version to the result object. Writes later fields to the extra
# strings. Pass references to separate variables that can accept these types.
# Rejected text leaves both caller variables unchanged. Unexpected errors throw.
#
# .PARAMETER ReferenceToResultObject
# Reference to the variable that receives the result object.
#
# .PARAMETER ReferenceToExtraStrings
# Reference to the variable that receives the string array of extra fields.
#
# .PARAMETER StringToProcess
# Pipe-delimited text with a nonempty first field and up to five extra fields.
#
# .PARAMETER PSVersion
# Version to store in the result. Defaults to 0.0 when omitted.
#
# .EXAMPLE
# $objResult = $null
# $arrExtraStrings = @()
# $hashtableArguments = @{
#     ReferenceToResultObject = [ref]$objResult
#     ReferenceToExtraStrings = [ref]$arrExtraStrings
#     StringToProcess = 'sample|first|second|third|leftover'
# }
# $intReturnCode = ConvertFrom-ExampleText @hashtableArguments
#
# # $intReturnCode is 4, $objResult.Text is 'sample', and $objResult.PSVersion
# # is 0.0. $arrExtraStrings[3] is 'leftover'. The four extras account for
# # the partial-success code.
#
# .EXAMPLE
# $objResult = $null
# $arrExtraStrings = @()
# $hashtableArguments = @{
#     ReferenceToResultObject = [ref]$objResult
#     ReferenceToExtraStrings = [ref]$arrExtraStrings
#     StringToProcess = 'sample'
#     PSVersion = [version]'5.1'
# }
# $intReturnCode = ConvertFrom-ExampleText @hashtableArguments
#
# # $intReturnCode is 0, $objResult.Text is 'sample', $objResult.PSVersion
# # is 5.1, and $arrExtraStrings is an empty string array.
#
# .INPUTS
# None. This function does not accept pipeline input.
#
# .OUTPUTS
# System.Int32. 0 means success with no extras. 1 through 5 mean partial
# success with that many extras. -1 means the text was rejected.
# The result object and extras array are written through their references.
#
# .NOTES
# This function/script supports positional parameters:
#
#   Position 0: ReferenceToResultObject
#   Position 1: ReferenceToExtraStrings
#   Position 2: StringToProcess
#   Position 3: PSVersion
#
# Requires PowerShell 3.0 or later.
#
# Version: 1.0.20261129.0
```

> **Note:** The terse form is acceptable where brevity is preferred, for
> example: `# Supports positional parameters.` followed by
> `# Version: 1.0.20250218.0`. The multi-line format shown above is
> **RECOMMENDED** because it explicitly identifies which parameters are
> positional and at which positions. See
> [Positional Parameter Support](#positional-parameter-support) for full
> guidance.

### Script-Level Help Placement

Script-level help **MUST** appear at the top of the file. Only comments and empty lines **MAY** precede it. If a non-help comment precedes the help, including a `#requires` directive, there **MUST** be at least one empty line between that comment and the help. A `#requires` directive that follows the help in the header **MUST** be separated from the help by at least one physically empty line. Top-of-file placement keeps the help in place when a signature block occupies the end of the file.

Any `using` statements supported by the target runtime **MUST** follow the help and precede the script's parameter attributes and `param` block. If a function declaration immediately follows the help, there **MUST** be at least two empty lines between the help and the declaration so PowerShell attaches the help to the script. Count only empty lines. A line containing `#` is a comment.

This fragment shows header order with `using namespace` on a host that supports it. The last line illustrates [Set-StrictMode Placement for Standalone Scripts](#set-strictmode-placement-for-standalone-scripts).

```powershell
#requires -Version 5.1

# .SYNOPSIS
# Reads example data.
#
# .DESCRIPTION
# Reads records from the example source.
#
# .NOTES
# Version: 1.0.20000115.0

using namespace System.Text

[CmdletBinding()]
[OutputType([string])]
param ()

Set-StrictMode -Version Latest
```

### Comment-Based Help Spacing

A **comment blank line** is a line inside comment-based help that contains only
the comment marker (`#`), with the same indentation as the surrounding help
block. For function-level help, the comment blank line is indented with the help
block:

```powershell
function Get-Example {
    # .SYNOPSIS
    # Does something.
    #
    # .DESCRIPTION
    # Does something in more detail.
    param ()
}
```

Comment-based help **MUST** use exactly one comment blank line between
top-level help sections. Top-level help sections include `.SYNOPSIS`,
`.DESCRIPTION`, `.PARAMETER`, `.EXAMPLE`, `.INPUTS`, `.OUTPUTS`, and `.NOTES`.
A comment blank line **MUST NOT** appear before the first help keyword.
Consecutive `.PARAMETER` sections **MUST** be separated by exactly one comment
blank line. Consecutive `.EXAMPLE` sections **MUST** be separated by exactly one
comment blank line.

A comment blank line **SHOULD NOT** appear immediately after a dotted help
keyword when the section content begins on the next line. Wrapped lines
belonging to the same paragraph **MUST NOT** be separated by comment blank
lines.

Inside `.EXAMPLE` sections, executable sample code **SHOULD** be separated from
explanatory rendered-comment lines by exactly one comment blank line. The
existing requirement that explanatory or output-description lines use exactly
`# # <text>` remains unchanged:

```powershell
# .EXAMPLE
# $arrResult = @(Get-Example)
#
# # Returns zero or more example objects.
```

Within `.NOTES`, distinct note groups **SHOULD** be separated by exactly one
comment blank line, especially positional parameter documentation, additional
note text, private/internal helper banners, and version metadata:

```powershell
# .NOTES
# This script supports positional parameters:
#
#   Position 0: RootDirectoryPath
#
# Parameters without a listed position must be named.
#
# Version: 1.0.20260517.0
```

### Inline Comments Within `.EXAMPLE` Blocks

When writing explanatory or output-description lines within a `.EXAMPLE` section of comment-based help, use **double `#`** — that is, `# # <text>`. The first `#` is the standard comment-based help line prefix (required for all help content). The second `#` creates a PowerShell comment within the rendered example output so that:

1. `Get-Help -Examples` renders the line as `# <text>`, which is valid PowerShell syntax and can be safely copy-pasted.
2. The explanatory text is visually distinct from executable code lines in the example.

**Compliant** — explanatory lines use `# #`:

```powershell
# .EXAMPLE
# $arrRows = @(ConvertTo-VectorRow -Counts $arrCounts -FeatureIndexObject $objIndex)
#
# # $arrRows[0].PrincipalKey = 'user-abc'
# # $arrRows[0].Vector = [double[]] (fixed-length array)
```

Rendered by `Get-Help`:

```text
$arrRows = @(ConvertTo-VectorRow -Counts $arrCounts -FeatureIndexObject $objIndex)
# $arrRows[0].PrincipalKey = 'user-abc'
# $arrRows[0].Vector = [double[]] (fixed-length array)
```

**Non-compliant** — single `#` for explanation text:

```powershell
# .EXAMPLE
# $arrRows = @(ConvertTo-VectorRow -Counts $arrCounts -FeatureIndexObject $objIndex)
#
# Returns vector row objects with PrincipalKey, Vector, and TotalActions.
```

Rendered by `Get-Help`:

```text
$arrRows = @(ConvertTo-VectorRow -Counts $arrCounts -FeatureIndexObject $objIndex)
Returns vector row objects with PrincipalKey, Vector, and TotalActions.
```

The non-compliant form renders bare prose that (a) is not valid PowerShell, (b) can be confused with actual command output, and (c) is not safely copy-pasteable.

**Non-compliant** — triple `#` for explanation text:

```powershell
# .EXAMPLE
# $arrRows = @(ConvertTo-VectorRow -Counts $arrCounts -FeatureIndexObject $objIndex)
#
# # # Returns vector row objects with PrincipalKey and Vector.
```

Rendered by `Get-Help`:

```text
$arrRows = @(ConvertTo-VectorRow -Counts $arrCounts -FeatureIndexObject $objIndex)
## Returns vector row objects with PrincipalKey and Vector.
```

Lines within `.EXAMPLE` blocks that are intended to render as PowerShell comments in `Get-Help` output **MUST** use exactly two `#` characters (`# # <text>`). Using three or more `#` characters (for example, `# # # <text>`) is non-compliant because it does not preserve the intended rendered form of `# <text>` in `Get-Help` output.

---

### Help Content Quality: High Standards

1. **Behavioral Contracts**: Every possible output/return value documented with **exact type and meaning** (in .OUTPUTS) and **example** (in .EXAMPLE blocks); when integer status codes are used, include full mapping of codes to meanings.
2. **Edge Case Coverage**: Examples include valid input, invalid segments, overflow conditions, excess parts.
3. **Positional Parameter Support**: `.NOTES` explicitly documents positional ordering.
4. **Versioning**: Includes internal version in `.NOTES` for change tracking.

---

### Private/Internal Helper Function Documentation

**[All]** If a function exists only to serve a specific script, module, or tool and is not part of that script, module, or tool's public API surface, its `.NOTES` section **MUST** begin with a clear private-helper banner. That banner **MUST** state that the function is not part of the public API surface, and **MUST** warn that parameters, return shape, and positional contract may change without notice.

**[Modern]** In module-based code, a function intentionally omitted from the module manifest's `FunctionsToExport` is treated as a private/internal helper for purposes of the documentation requirements above unless the distributable/vendored-helper exemption applies.

A **distributable/vendored helper** is a reusable helper function that carries its own per-function `#region License` block and has clear cross-project reuse intent rather than existing as script/module/tool-specific glue. A per-function license region is a strong distributability signal for this exemption, but it is not standalone proof: if reuse intent is unclear, document the function's distributable intent or treat the function as a script/module/tool-specific internal helper. A `Version:` line by itself is not sufficient for the exemption, because ordinary internal helpers also carry version metadata.

Distributable/vendored helpers are exempt from the `PRIVATE/INTERNAL HELPER` banner, even when placed under `Private/` and omitted from `FunctionsToExport`. When they document positional parameters, they document a stable distributable contract rather than using the private-helper "internal-caller contract only; subject to change" header. Export visibility and API stability are separate concerns; an unexported helper can still have a stable distributable contract.

All other comment-based help requirements (`.SYNOPSIS`, `.DESCRIPTION`, `.PARAMETER`, `.EXAMPLE`, `.INPUTS`, `.OUTPUTS`, `.NOTES`) still apply to private/internal helpers — the banner is an addition, not a replacement.

**Compliant — private/internal helper with required `.NOTES` banner:**

```powershell
function Convert-RawRecord {
    # .SYNOPSIS
    # Transforms a raw input record into a normalized internal format.
    #
    # .DESCRIPTION
    # Parses the raw record hashtable, validates required keys, and
    # returns a normalized [pscustomobject]. This function is used
    # only by Import-DataSet and is not part of the public API.
    #
    # .PARAMETER ReferenceToResultObject
    # Reference to store the resulting normalized object.
    #
    # .PARAMETER RawRecord
    # The raw hashtable to normalize.
    #
    # .EXAMPLE
    # $objResult = $null
    # $intReturnCode = Convert-RawRecord ([ref]$objResult) $hashtableInput
    #
    # # $intReturnCode = 0, $objResult contains the normalized record
    #
    # .INPUTS
    # None. You can't pipe objects to this function.
    #
    # .OUTPUTS
    # [int] Status code: 0 = success, -1 = failure (missing keys)
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER — This function is not part of the
    # public API surface. Parameters, return shape, and positional
    # contract may change without notice.
    #
    # This function supports positional parameters
    # (internal-caller contract only; subject to change):
    #
    #   Position 0: ReferenceToResultObject
    #   Position 1: RawRecord
    #
    # Version: 1.0.20260415.0
    param (
        [ref]$ReferenceToResultObject,
        [hashtable]$RawRecord
    )

    # Implementation omitted for brevity
}
```

**Compliant - distributable/vendored helper exempt from the private-helper banner:**

```powershell
function Convert-DelimitedRecord {
    # .SYNOPSIS
    # Converts one delimited record into a normalized object.
    #
    # .DESCRIPTION
    # Parses a delimited record using a caller-provided delimiter and returns
    # a normalized [pscustomobject]. This helper is versioned and licensed for
    # reuse across projects, so its parameter order is a stable distributable
    # contract even when a consuming module does not export it.
    #
    # .PARAMETER RecordText
    # The delimited record text to parse.
    #
    # .PARAMETER Delimiter
    # The delimiter that separates fields in the record.
    #
    # .EXAMPLE
    # $objRecord = Convert-DelimitedRecord 'alpha,beta' ','
    #
    # # Returns a normalized record object.
    #
    # .INPUTS
    # None. You can't pipe objects to this function.
    #
    # .OUTPUTS
    # [pscustomobject] Normalized record object.
    #
    # .NOTES
    # This distributable helper supports positional parameters
    # (stable distributable contract):
    #
    #   Position 0: RecordText
    #   Position 1: Delimiter
    #
    # Version: 1.0.20260629.0
    param (
        [string]$RecordText,
        [string]$Delimiter
    )

    #region License ########################################################
    # MIT License or other per-function license text.
    #endregion License ########################################################

    # Implementation omitted for brevity
}
```

---

### Inline Comments: Purpose and Placement

Inline comments **SHOULD** focus on **"why"** rather than **"what"**, be used only when behavior is non-obvious, and be aligned with at least two spaces from code.

---

### Structural Documentation: Regions and Licensing

Use `#region` and `#endregion` where logical folding helps readers navigate. In a larger script, the license and a cohesive group of error-handling helpers can fold independently.

```powershell
#region License ########################################################
# Full MIT-style license
#endregion License ########################################################

#region FunctionsToSupportErrorHandling ############################
# Get-ReferenceToLastError
# Test-ErrorOccurred
#endregion FunctionsToSupportErrorHandling ############################
```

A short, single-purpose script can stay unfolded when its whole body is easy to scan.

```powershell
Get-Date -Format 'yyyy-MM-dd'
```

For distributable helper functions, the structure **MUST** be: function declaration, comment-based help, `param()` block, then `#region License` block.

**Example:**

```powershell
function Get-Example {
    # .SYNOPSIS
    # Example function with license
    #
    # .DESCRIPTION
    # This demonstrates the correct placement of param() before license.
    #
    # .NOTES
    # Version: 1.0.20260109.0

    param(
        [string]$Parameter
    )

    #region License ########################################################
    # MIT License or other license text
    #endregion License ########################################################

    # Function implementation
    return 0
}
```

---

### Function and Script Versioning

All distributable functions and scripts **MUST** include a version number in the `.NOTES` section of their comment-based help. This version number provides critical change tracking and **MUST** follow a strict, `[System.Version]`-compatible format: `Major.Minor.Build.Revision`.

Use the **previously published version** of the same distributable function or script as the baseline for this change.

- For a change that lands on a repository branch, use the `.NOTES` version on that branch. Work-in-progress versions from the current change leave this baseline unchanged.
- For a direct release that you version without a repository target branch, deliberate supply of an identified version for consumer use establishes publication. A private attachment sent for use, a posted download or gist, and a file-share release all count. Use the most recent `.NOTES` version published this way before this change. When you supply a version for use, you **MUST** record which version you supplied so you can determine the baseline for a later update. If you report that the supplied version ran or that consumers adopted it, verify the specific outcome separately.
- For a brand-new function or script, there is no previously published version.

Saving or backing up a draft or circulating a copy explicitly labeled as work in progress for review leaves the baseline unchanged and consumes no revision. For a release versioned without a repository target branch, evaluate any later supply of that identified copy for use as a separate publication event.

- **`Major`**: Increment the **Major** version (e.g., `1.0.20251103.0` to `2.0.20251230.0`) **any time a breaking change is introduced**. Breaking changes include:
  - Removing or renaming a function, parameter, or public interface
  - Changing parameter types in incompatible ways
  - Altering return types or output formats that break existing consumers
  - Any modification that requires users to update their code
- **`Minor`**: Increment the **Minor** version (e.g., `1.0.20251103.0` to `1.1.20251230.0`) **any time a feature or function change is introduced that is non-breaking**. This includes:
  - Adding new functions or capabilities
  - Adding new optional parameters
  - Enhancing existing functionality without changing interfaces
  - Performance improvements that don't affect behavior
- **`Build`**: This component **MUST** be an integer in the format **`YYYYMMDD`**, representing the date the code was last modified. This date **MUST** be updated to the **current date** for *any* modification, however minor.
- **`Revision`**: This component is typically `0` for the first published version of a given distributable function or script at a given `Major.Minor.Build`. It counts same-day published updates of the same function or script relative to the previously published version, not work-in-progress iterations or commits. When a `.NOTES` version is assigned or updated, after applying the required `Major`, `Minor`, and `Build` values above, `Revision` **MUST** be `0` if the resulting `Major.Minor.Build` differs from the previously published version's `Major.Minor.Build` or if there is no previously published version. If the previously published version already records the same `Major.Minor.Build` at revision `N`, `Revision` **MUST** be `N + 1`. Same-day updates at the same `Major.Minor.Build` that increment `Revision` can include, but are not limited to:
  - Trivial edits, such as typos, formatting, or comment fixes
  - Bug fixes that do not require a `Major` or `Minor` version bump
  - Documentation-only updates

| Event | Previously published version | Version for this change | Result |
| --- | --- | --- | --- |
| Repeatedly edit a new unsent draft on January 15, 2000 | None | `1.0.20000115.0` | The first intended version stays at revision `0`. |
| Send the identified file privately as an attachment for use | None | `1.0.20000115.0` | This delivery establishes the baseline. |
| Supply a same-day formatting-only replacement for use | `1.0.20000115.0` | `1.0.20000115.1` | The same `Major.Minor.Build` requires `N + 1`. |
| Edit and supply a replacement the next day | `1.0.20000115.1` | `1.0.20000116.0` | The new `Build` resets `Revision` to `0`. |
| Save, back up, or circulate an explicitly labeled work-in-progress review copy of a same-day update | `1.0.20000116.0` | `1.0.20000116.1` (draft) | The baseline stays at `1.0.20000116.0`. |
| Make several work-in-progress edits for one same-day repository update | `1.2.20260619.2` on the target branch | `1.2.20260619.3` | Each iteration uses the same target-branch baseline. |
| Publish a same-day breaking change | `1.2.20260619.3` | `2.0.20260619.0` | The new `Major` resets `Revision` to `0`. |
| Publish a same-day non-breaking feature | `1.2.20260619.3` | `1.3.20260619.0` | The new `Minor` resets `Revision` to `0`. |

**Compliant Example:**

```powershell
# .NOTES
# Version: 1.2.20251230.0
```

This example assumes that the current date is December 30, 2025. In any code you write, use the current date in place of December 30, 2025.

<!-- rationale-anchor: function-and-script-versioning-revision-counting -->

---

### Parameter Documentation Placement: Strategic Choice

Parameter help **SHOULD** be centralized in the comment-based help block, not duplicated above individual parameters in the `param` block.

---

### Help Format Options: Comparison

Comment-based help **MUST** use single-line comments (`#`) for v1.0-compatible code. Block comments (`<# ... #>`) **MUST NOT** be used when v1.0 compatibility is required.

> **⚠ PowerShell v1.0 Compatibility Warning:** Block comments (`<# ... #>`) were introduced in PowerShell v2.0. In PowerShell v1.0, attempting to use block comments results in a **parser error** that prevents the script from running. Scripts targeting v1.0 compatibility **MUST** use only single-line comments (`#`). This applies to both comment-based help and general-purpose comments.

**Example — what fails in PowerShell v1.0:**

```powershell
# This will cause a parser error in PowerShell v1.0:
function Get-Example {
    <#
    .SYNOPSIS
        Example function.
    #>
    param ()
}
```

**Correct approach for v1.0 compatibility:**

```powershell
# This works in all PowerShell versions, including v1.0:
function Get-Example {
    # .SYNOPSIS
    #     Example function.
    param ()
}
```

---

<!-- rationale-anchor: summary-documentation-as-complete-specification -->

## Functions and Parameter Blocks

<!-- rationale-anchor: overview-of-function-architecture -->

### Function Declaration and Structure

All functions **MUST** follow a **strict, uniform template**:

```powershell
function Verb-Noun {
    # Full comment-based help block
    param (
        [type]$ParameterName1,
        [type]$ParameterName2 = default
    )
    # Implementation
    return $statusCode
}
```

**Key characteristics**:

1. **No `[CmdletBinding()]`** → intentional omission for v1.0 compatibility; v1.0-targeted functions **MUST NOT** use this
2. **No pipeline blocks** → `process` block would imply pipeline input, which **MUST NOT** be supported in v1.0-targeted functions
3. **Explicit `return`** → **MUST** be used to guarantee single-value output and prevent accidental pipeline leakage
4. **Strongly typed `param` block** → **MUST** validate input at parse time
5. `[CmdletBinding()]` and `[OutputType()]` Present → **MUST** be included for modern, non-v1.0 functions where either the function or script it sits in relies on external dependencies (e.g., a module that only supports Windows PowerShell v5.1 or PowerShell 7.x), making the function explicitly non-v1.0-compatible.

---

### Parameter Block Design: Detailed Analysis

The `param` block is the **primary contract** between caller and function. Every parameter **MUST** be:

- **Strongly typed** using .NET types
- **Fully documented** in comment-based help
- **Defaulted where appropriate** to ensure predictable behavior

**Exception for Polymorphic Parameters:**

In rare cases, a function **MAY** be intentionally designed to accept a parameter that can be one of several different, incompatible types (e.g., a string *or* an object). This is common in "safe wrapper" functions that process dynamic input, such as the `Principal` element from an IAM policy.

In this scenario, the parameter **SHOULD** be left **un-typed** (or explicitly typed as `[object]`). The function's internal logic is then responsible for inspecting the received object's type (e.g., using `if ($MyParameter -is [string])`) and handling it appropriately. This pattern **SHOULD** be used sparingly and only when required by the function's core purpose.

**Parameter typing examples**:

| Parameter | Type | Purpose |
| --- | --- | --- |
| `$ReferenceToResultObject` | `[ref]` | Output: stores processed result (used only when modification in caller scope is needed) |
| `$ReferenceToExtraStrings` | `[ref]` | Output: array for additional data (used only for write-back) |
| `$StringToProcess` | `[string]` | Input: string to handle |
| `$PSVersion` | `[version]` | Optional: stores the selected version in the example result |

**Reference parameters (`[ref]`)** are used **exclusively for output** where data **MUST** be written back to the caller's scope—a deliberate pattern to:

- Return multiple complex values
- Avoid pipeline interference
- Maintain v1.0 compatibility
- Ensure caller controls variable lifetime

[ref] **SHOULD NOT** be used for passing complex objects that do not require modification, as PowerShell passes object references by default without performance gains from [ref] in such cases.

**Default values** are used judiciously:

```powershell
[string]$StringToProcess = '',
[version]$PSVersion = ([version]'0.0')
```

This ensures the function can be called with minimal arguments while maintaining type safety.

---

### Return Semantics: Explicit Status Codes

Every v1.0-targeted function **MUST** return a **single integer status code** via explicit `return` statement:

| Code | Meaning |
| --- | --- |
| `0` | Full success |
| `1–5` | Partial success with additional data |
| `-1` | Complete failure |

**Exception for `Test-*` Functions:**

For PowerShell v1.0 scripts/functions that use the `Test-` verb (in a Verb-Noun naming convention) and are **not reasonably anticipated to encounter errors that the caller needs to detect and react to programmatically**, a **Boolean return** **MAY** be used instead of an integer status code.

This exception applies when:

1. The function's verb is `Test-`
2. The function is designed to return a simple true/false result (e.g., testing for the existence of a condition)
3. There is no practical need for the caller to distinguish between different error conditions or partial success states

**Example of Compliant Test Function with Boolean Return:**

```powershell
function Test-PathExists {
    # .SYNOPSIS
    # Tests whether a path exists.
    #
    # .DESCRIPTION
    # Returns $true if the path exists, $false otherwise.
    #
    # .PARAMETER Path
    # The path to test.
    #
    # .EXAMPLE
    # $boolPathExists = Test-PathExists -Path 'C:\Temp'
    #
    # # $boolPathExists is $true when the path exists.
    #
    # .INPUTS
    # None. You can't pipe objects to this function.
    #
    # .OUTPUTS
    # [bool] $true if the path exists, $false otherwise.
    #
    # .NOTES
    # This function supports positional parameters:
    #
    #   Position 0: Path
    #
    # Version: 1.0.20260517.0
    param (
        [string]$Path
    )

    return (Test-Path -LiteralPath $Path)
}
```

For `Test-*` functions that might encounter meaningful errors (e.g., access denied, network issues) that the caller **SHOULD** be able to detect, the standard integer status code pattern **SHOULD** still be used.

---

### Input/Output Contract: Reference Parameters

Functions **MUST** use **`[ref]` parameters** to return complex data only when write-back is required:

```powershell
[ref]$ReferenceToResultObject → [object]
[ref]$ReferenceToExtraStrings → [string[]]
```

[ref] **SHOULD NOT** be used for passing complex objects that do not require modification, as PowerShell passes object references by default.

---

### Caller-Owned Objects and Derived Metadata

**[All]** A function **SHOULD NOT** change state the caller can see in a caller-owned input unless that mutation is part of its documented purpose. This includes adding, replacing, changing, or removing members or collection entries and changing shared objects reached through the input. The rule applies to ordinary object parameters and to pipeline input on targets that support it. A function **SHOULD** keep incidental metadata in a result or working structure it owns, or use a copy appropriate to the operation. A wrapper owns its new members and can still hold a reference to the caller's object. A shallow copy can share nested objects with the input. Edits through a shared reference can reach caller data. Copy the fields the function needs to change. A deep copy is optional.

A function whose purpose includes in-place mutation **MUST** state in its comment-based help what it changes, how it handles collisions, and what happens on repeated calls. Repeated calls **SHOULD** behave predictably. The contract can preserve an existing member, deliberately replace it, or report a clear error. Use `Add-Member -Force` only when the contract authorizes replacement. For inputs that `Add-Member` extends in place, `-PassThru` emits the extended object and the caller's reference still sees the change.

Choose how to associate metadata with the input. One wrapper per input occurrence preserves duplicates and stream order. A reference-identity map keeps one entry per distinct instance. A value-keyed map can share one entry across equal values. An ordinary hashtable with object keys can combine distinct instances whose equality and hash codes agree. When the contract requires reference identity, use a reference-aware mechanism on the declared runtime target. On targets that support `[object]::ReferenceEquals`, a small index can scan reference-type keys with that method when PowerShell passes the references you intend to compare. PowerShell can unwrap distinct `PSObject` wrappers to the same underlying object when it calls this method. If wrapper identity is part of the contract, use a comparison that receives the wrapper references. Follow [String Comparison for Keys and Identity](#string-comparison-for-keys-and-identity) when using string keys.

**Compliant example.** This PowerShell 3 or later fragment streams one new result for each input occurrence. For an item with `Name = 'Ada'` and `Key = 'caller-value'`, the result has `DerivedKey = 'Ada'` and its `InputObject` field refers to the item, which keeps its original `Key`.

```powershell
foreach ($objItem in $arrInput) {
    [pscustomobject]@{
        InputObject = $objItem
        DerivedKey = $objItem.Name
    }
}
```

**Non-compliant example.** This PowerShell 3 or later fragment puts the helper `Key` on the caller's custom object. A second call with the same object reports a duplicate if the first call added the property. With `-Force`, the first call can replace a caller's existing `Key`.

```powershell
foreach ($objItem in $arrInput) {
    $objItem | Add-Member -NotePropertyName Key -NotePropertyValue $objItem.Name
}
```

For older targets, construct the owned object with syntax and APIs the target supports and retain its existing output conventions. PowerShell v1.0 functions retain their [status-code](#return-semantics-explicit-status-codes) and [reference-output](#inputoutput-contract-reference-parameters) conventions.

<!-- rationale-anchor: caller-owned-objects-and-derived-metadata-rationale -->

---

### Pipeline Behavior: Deliberately Disabled

In v1.0-targeted functions, pipeline input **MUST** be **explicitly rejected**:

- No `ValueFromPipeline` attributes
- `.INPUTS` section states "None"
- No `process` block

In scripts requiring modern PowerShell, pipeline support is added as needed.

---

### Positional Parameter Support

Functions **SHOULD** support **positional parameter binding** for v1.0 usability:

In a basic PowerShell v1.0 function, positional arguments bind in the order of the parameters in the `param` block. This PowerShell 3.0 or later example gives each argument an explicit position. The receiver writes a result object and a string array to separate variables owned by the caller.

```powershell
function ConvertFrom-ExampleText {
    # .SYNOPSIS
    # Converts delimited example text to a result object and extra strings.
    #
    # .DESCRIPTION
    # Splits text on the pipe character. Writes the first field and the selected
    # PowerShell version to the result object. Writes later fields to the extra
    # strings. Pass references to separate variables that can accept these types.
    # Rejected text leaves both caller variables unchanged. Unexpected errors throw.
    #
    # .PARAMETER ReferenceToResultObject
    # Reference to the variable that receives the result object.
    #
    # .PARAMETER ReferenceToExtraStrings
    # Reference to the variable that receives the string array of extra fields.
    #
    # .PARAMETER StringToProcess
    # Pipe-delimited text with a nonempty first field and up to five extra fields.
    #
    # .PARAMETER PSVersion
    # Version to store in the result. Defaults to 0.0 when omitted.
    #
    # .EXAMPLE
    # $objResult = $null
    # $arrExtraStrings = @()
    # $hashtableArguments = @{
    #     ReferenceToResultObject = [ref]$objResult
    #     ReferenceToExtraStrings = [ref]$arrExtraStrings
    #     StringToProcess = 'sample|first|second|third|leftover'
    # }
    # $intReturnCode = ConvertFrom-ExampleText @hashtableArguments
    #
    # # $intReturnCode is 4, $objResult.Text is 'sample', and $objResult.PSVersion
    # # is 0.0. $arrExtraStrings[3] is 'leftover'. The four extras account for
    # # the partial-success code.
    #
    # .EXAMPLE
    # $objResult = $null
    # $arrExtraStrings = @()
    # $hashtableArguments = @{
    #     ReferenceToResultObject = [ref]$objResult
    #     ReferenceToExtraStrings = [ref]$arrExtraStrings
    #     StringToProcess = 'sample'
    #     PSVersion = [version]'5.1'
    # }
    # $intReturnCode = ConvertFrom-ExampleText @hashtableArguments
    #
    # # $intReturnCode is 0, $objResult.Text is 'sample', $objResult.PSVersion
    # # is 5.1, and $arrExtraStrings is an empty string array.
    #
    # .INPUTS
    # None. This function does not accept pipeline input.
    #
    # .OUTPUTS
    # System.Int32. 0 means success with no extras. 1 through 5 mean partial
    # success with that many extras. -1 means the text was rejected.
    # The result object and extras array are written through their references.
    #
    # .NOTES
    # This function/script supports positional parameters:
    #
    #   Position 0: ReferenceToResultObject
    #   Position 1: ReferenceToExtraStrings
    #   Position 2: StringToProcess
    #   Position 3: PSVersion
    #
    # Requires PowerShell 3.0 or later.
    #
    # Version: 1.0.20261129.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([int])]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [ref]$ReferenceToResultObject,
        [Parameter(Mandatory = $true, Position = 1)]
        [ref]$ReferenceToExtraStrings,
        [Parameter(Position = 2)]
        [string]$StringToProcess = '',
        [Parameter(Position = 3)]
        [version]$PSVersion = ([version]'0.0')
    )
    Set-StrictMode -Version Latest

    try {
        $arrFields = $StringToProcess.Split([char]'|')
        if ($arrFields[0].Length -eq 0 -or $arrFields.Count -gt 6) {
            return -1
        }

        $arrExtraStrings = [string[]]@()
        if ($arrFields.Count -gt 1) {
            $arrExtraStrings = [string[]]$arrFields[1..($arrFields.Count - 1)]
        }

        $ReferenceToResultObject.Value = [pscustomobject]@{
            Text = $arrFields[0]
            PSVersion = $PSVersion
        }
        $ReferenceToExtraStrings.Value = $arrExtraStrings
        return $arrExtraStrings.Count
    } catch {
        try {
            Write-Debug ("Example text conversion failed with exception type '{0}'." -f $_.Exception.GetType().FullName)
        } finally {
            throw
        }
    }
}
```

The named calls use the parameter names as splat keys. The positional calls use the order declared in the function. Each pair returns 4, writes `'sample'` to the result object's `Text`, and writes `'leftover'` to index 3 of the extras array. The result object's `PSVersion` is 0.0 in the first pair and 5.1 in the second pair.

```powershell
$strExampleText = 'sample|first|second|third|leftover'

# Omit PSVersion in both calls.
$objNamedResult = $null
$arrNamedExtraStrings = @()
$hashtableNamedArguments = @{
    ReferenceToResultObject = [ref]$objNamedResult
    ReferenceToExtraStrings = [ref]$arrNamedExtraStrings
    StringToProcess = $strExampleText
}
$intNamedReturnCode = ConvertFrom-ExampleText @hashtableNamedArguments

$objPositionalResult = $null
$arrPositionalExtraStrings = @()
# Positions: result reference, extras reference, input text.
$intPositionalReturnCode = ConvertFrom-ExampleText ([ref]$objPositionalResult) ([ref]$arrPositionalExtraStrings) $strExampleText

# Supply PSVersion in both calls. Write to the same caller variables as the first pair.
$hashtableNamedArguments['PSVersion'] = [version]'5.1'
$intNamedReturnCode = ConvertFrom-ExampleText @hashtableNamedArguments

# Position 3 is PSVersion.
$intPositionalReturnCode = ConvertFrom-ExampleText ([ref]$objPositionalResult) ([ref]$arrPositionalExtraStrings) $strExampleText ([version]'5.1')
```

**Important distinction:** While functions **SHOULD** support positional parameters in their declarations (for flexibility and v1.0 usability), function **calls** throughout the codebase **SHOULD** use named parameters for clarity and maintainability. PSScriptAnalyzer's `PSAvoidUsingPositionalParameters` rule is documented as flagging commands called with three or more positional parameters.

**[All]** As an explicit syntax exception to the general preference that calls use named parameters, one positional message/payload argument passed to a covered `Write-*` cmdlet is idiomatic and acceptable when the cmdlet is available in the target runtime and otherwise permitted by this guide. Because this uses only one positional message/payload argument, it is below the documented analyzer threshold described above. Additional options **SHOULD** be named:

```powershell
Write-Warning 'No managed devices were returned.'
Write-Error 'Invalid object' -ErrorId B1 -TargetObject $_
Write-Information 'Scan complete.' -Tags 'Audit'
```

The covered allow-list is `Write-Verbose`, `Write-Warning`, `Write-Debug`, `Write-Error`, and `Write-Information` (the last only when targeting PowerShell 5.0+ and otherwise permitted by this guide). For `Write-Error`, this exception covers the default message form (`Write-Error 'message'`) only; positional `-Exception` and positional `-ErrorRecord` payloads remain governed by the general named-parameter preference. For `Write-Error`, cmdlet-specific options such as `-Category`, `-ErrorId`, and `-TargetObject` **SHOULD** be named. For `Write-Information`, cmdlet-specific options such as `-Tags` **SHOULD** be named. Common parameters supported by the target runtime, such as `-WarningAction` and, on PowerShell 5.0+, `-InformationAction`, **SHOULD** likewise be named as common parameters.

This exception does not cover `Write-Output`, `Write-Host`, or `Write-Progress`, and no other stream-writing cmdlets are included by implication. A blanket "always `-Message`" rule is not adopted because the canonical first message/payload parameter varies across the family, and `Write-Output` has no `-Message` parameter or alias. This clarifies call syntax only; it does not change existing output rules, including v1.0 explicit return-code patterns, modern streaming-output guidance, success-stream guidance, or the `Write-Host` prohibition.

This enables:

- **Interactive use** without naming
- **Script compatibility** with older calling patterns
- **Flexibility** without sacrificing type safety

#### Documenting Positional Parameters in `.NOTES`

When a function or script supports positional parameters, the `.NOTES` section **SHOULD** use the following multi-line format to document which parameters are positional and at which positions:

```powershell
# .NOTES
# This function/script supports positional parameters:
#
#   Position 0: VectorRows
#   Position 1: KMeansResult
#
# Version: 1.0.20250218.0
```

Guidance for this format:

1. The header line **SHOULD** be `# This function/script supports positional parameters:` followed by each position listed on its own indented line as `#   Position N: ParameterName`.
2. Only list parameters that are expected to be used positionally. For functions or scripts with many optional parameters, listing only the mandatory or commonly-used positional parameters is acceptable.
3. The parameter name **SHOULD** match the declared parameter name without the `-` prefix (e.g., `VectorRows`, not `-VectorRows`), since the `.NOTES` section documents the parameter's identity, not its call syntax.
4. **[All]** If positional parameter behavior is documented for a script/module/tool-specific private/internal helper, that documentation **SHOULD** clearly state that it is an internal-caller contract only and is subject to change. For example, the header line **SHOULD** read `# This function supports positional parameters` / `# (internal-caller contract only; subject to change):` instead of the standard header. Distributable/vendored helpers are exempt from this private-helper header and **SHOULD** document positional parameters as a stable distributable contract instead.

#### [Modern] Enforcing a Subset-Only Positional Contract

**[Modern]** When a `[CmdletBinding()]` function or script documents only a **subset** of its parameters as positional, it **MUST** use `[CmdletBinding(PositionalBinding = $false)]` and **MUST** apply explicit `[Parameter(Position = N)]` attributes only to the parameters intended to be positional. This rule does not apply to v1.0-targeted functions, which cannot use `[CmdletBinding()]`.

**Compliant — subset-only positional contract enforced:**

```powershell
function Import-DataSet {
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$InputMode,

        [Parameter(Mandatory = $true, Position = 1)]
        [string]$OutputPath,

        [Parameter()]
        [switch]$Force,

        [Parameter()]
        [int]$RetryCount
    )

    # Only InputMode and OutputPath are positional;
    # Force and RetryCount must always be named.
    # ...
}
```

**Non-compliant — default PositionalBinding contradicts documented subset contract:**

```powershell
# BAD: Documentation claims only InputMode and OutputPath are positional,
# but CmdletBinding() defaults to PositionalBinding = $true, which silently
# makes Force and RetryCount positional as well.
function Import-DataSet {
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param (
        [Parameter(Mandatory = $true)]
        [string]$InputMode,

        [Parameter(Mandatory = $true)]
        [string]$OutputPath,

        [Parameter()]
        [switch]$Force,

        [Parameter()]
        [int]$RetryCount
    )

    # .NOTES claims "Position 0: InputMode, Position 1: OutputPath"
    # but all parameters accept positional input — mismatch.
    # ...
}
```

---

<!-- rationale-anchor: advanced-feature-emulation-v10-native -->
<!-- rationale-anchor: options-for-return-mechanism-comparison -->

### Rule: "Modern Advanced" Function/Script Requirements (v2.0+)

The "v1.0 Classicist" style is the default for standalone, portable utilities that **MUST** maintain backward compatibility.

However, if a script or function **cannot** target v1.0, it **MUST** be written in the "Modern Advanced" style. This condition is met if the code:

1. Has external module dependencies that require a modern PowerShell version (e.g., `AWS.Tools`, `Az`, `Microsoft.Graph`).
2. Intentionally uses features from PowerShell v2.0 or later (e.g., `try/catch`, `[pscustomobject]` literals, `Add-Type -AssemblyName`), and there are no reasonable alternative approaches that can be used to ensure support for PowerShell v1.0.

Functions and scripts written in this "Modern Advanced" style **MUST** adhere to the following rules:

1. **Must Use `[CmdletBinding()]`:** All modern functions and scripts **MUST** use the `[CmdletBinding()]` attribute. This is the non-negotiable identifier of an advanced function or script and enables support for common parameters (`-Verbose`, `-Debug`, `-ErrorAction`, etc.). For modern scripts (`.ps1` files that are not functions), `[CmdletBinding()]` and the `param` block **MUST** appear as the first statement in the script, other than permitted `using` statements, comments, and blank lines. Placing other statements before `[CmdletBinding()]` / `param` causes a `ParseException` when the script is invoked via the call operator (`& $path`).
2. **Must Use `[OutputType()]`:** All modern functions and scripts **MUST** declare their primary output object type using `[OutputType()]`. This is critical for discoverability, integration, and validating the function's or script's contract.
3. **Must Use Streaming Output:** Functions and scripts that return collections **MUST** write objects directly to the pipeline (stream) from within a loop. They **MUST NOT** collect results in a `List<T>` or array to be returned at the end. (See *Processing Collections in Modern Functions*).
4. **Must Use `try/catch`:** Error handling **MUST** use `try/catch` blocks. The v1.0 `trap` / preference-toggling pattern is **prohibited** in this style.
5. **Choose Diagnostic Streams by Purpose:** When a diagnostic message is useful, it **MUST** use the appropriate Verbose or Debug stream. Modern operational work **MUST** report useful progress on the Verbose stream at meaningful stages. A function or script does not need both commands or a message at every entry. Pure validation and data helpers **MAY** remain silent when they have no useful diagnostic. Test scripts, setup, and test helpers follow the same rule. Loading a library that only defines functions **MUST NOT** add progress messages or success-stream output. `Write-Verbose` and `Write-Debug` **MUST** honor caller preferences by default. Manual preference toggling is **prohibited** except for the documented nested-command suppression pattern. Follow the [Modern `catch` Block Requirements](#modern-catch-block-requirements) and [sensitive-data rules](#sensitive-data-in-verbose-and-debug-streams) for failure diagnostics.

<!-- RATIONALE: diagnostic-purpose-and-operational-progress -->

This operational diagnostics example includes [comment-based help](#comment-based-help-structure-and-format).

```powershell
function Get-ModernData {
    # .SYNOPSIS
    # Reads text records.
    #
    # .DESCRIPTION
    # Returns a line and its length for each input record. Read failures propagate.
    #
    # .PARAMETER InputPath
    # File-system path of the text input.
    #
    # .EXAMPLE
    # Get-ModernData -InputPath 'C:\Data\example.txt'
    #
    # # Returns one object per text line.
    # # With one line containing Alpha, the object has Length 5 and
    # # Line 'Alpha'. This call names InputPath.
    #
    # .EXAMPLE
    # Get-ModernData 'C:\Data\empty.txt'
    #
    # # If the file is empty, the function emits no objects. This call
    # # passes InputPath by position.
    #
    # .INPUTS
    # None.
    #
    # .OUTPUTS
    # System.Management.Automation.PSCustomObject.
    #
    # .NOTES
    # This function supports positional parameters:
    #
    #   Position 0: InputPath
    #
    # Version: 1.0.20260101.0
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$InputPath
    )

    process {
        Write-Verbose -Message 'Reading the requested text input.'
        try {
            $arrLines = @(Get-Content -LiteralPath $InputPath -ErrorAction Stop)
            foreach ($strLine in $arrLines) {
                [pscustomobject]@{
                    Length = $strLine.Length
                    Line = $strLine
                }
            }
        } catch {
            try {
                Write-Debug -Message 'Text acquisition failed; propagating the original error.'
            } finally {
                throw
            }
        }
    }
}
```

The example reports progress on the Verbose stream. On a read failure it sends a fixed Debug message according to the caller's preference. Both diagnostics omit the input path and error text. The bare `throw` in `finally` passes the original read error to the caller even if `Write-Debug` terminates.

**Silent pure validation helper:**

```powershell
function Test-NonBlankName {
    # .SYNOPSIS
    # Tests if a name contains a non-whitespace character.
    #
    # .DESCRIPTION
    # Returns $false for a null, empty, or whitespace-only name.
    # Otherwise, returns $true.
    #
    # .PARAMETER Name
    # Name to test.
    #
    # .EXAMPLE
    # Test-NonBlankName -Name ' example '
    #
    # # Returns $true because the name contains letters.
    #
    # .EXAMPLE
    # Test-NonBlankName -Name '   '
    #
    # # Returns $false because the name contains only spaces.
    #
    # .INPUTS
    # None. This function accepts no pipeline input.
    #
    # .OUTPUTS
    # [bool] $true for a name with a non-whitespace character.
    # $false for a null, empty, or whitespace-only name.
    #
    # .NOTES
    # This function supports positional parameters:
    #
    #   Position 0: Name
    #
    # Version: 1.0.20261125.0
    [CmdletBinding()]
    [OutputType([bool])]
    param (
        [string]$Name
    )

    return (-not [string]::IsNullOrEmpty($Name) -and $Name.Trim().Length -gt 0)
}
```

This helper returns one Boolean on the success stream. It has no useful progress or internal diagnostic. Test setup and helper code may likewise stay silent when no diagnostic helps explain their work. A define-only file emits no progress when it loads. The caller can receive diagnostics when it invokes an operation with useful progress or internal detail.

**Benefits**: Pipeline-friendly, discoverable

**Trade-off**: Breaks v1.0 compatibility

#### "Modern Advanced" Functions/Scripts: Exception for Suppressing Nested Verbose Streams

Rule 5 selects streams by message purpose, not by a per-function quota. Its intent is to preserve the caller's control of diagnostics while reporting useful progress for operational work and useful internal details when they aid troubleshooting. A function or script need not contain both `Write-Verbose` and `Write-Debug`; a suitable catch-path Debug message counts for that failure path, and Debug output on every successful call is unnecessary.

An exception to this rule **MAY** be made when you **MUST** *surgically suppress* the verbose stream from a "chatty" or "noisy" nested command (a command you call within your function or script). This pattern allows your function or script to remain verbose while silencing the underlying tool.

In this specific scenario, you **MUST** use the following pattern to temporarily set `$VerbosePreference` and guarantee it is restored, even if the command fails:

```powershell
# Pass a sample string as the nested command's Parameter input.
$strInput = 'sample'

# Save the user's current preference
$objVerbosePreferenceAtStartOfBlock = $VerbosePreference

try {
    # Temporarily silence the verbose stream for the nested command
    $VerbosePreference = [System.Management.Automation.ActionPreference]::SilentlyContinue

    # Call the noisy command.
    $objNoisyCommandResult = Get-NoisyCommand -Parameter $strInput -ErrorAction Stop

    # Restore the preference *immediately* after the call
    $VerbosePreference = $objVerbosePreferenceAtStartOfBlock

    # All logic that depends on $objNoisyCommandResult's success MUST
    # also be inside the 'try' block.
    Write-Verbose "Successfully processed result from noisy command."
    # ... (other code that uses $objNoisyCommandResult) ...
} catch {
    # If Get-NoisyCommand fails, this block will run and
    # the dependent logic above will be skipped.
    # Re-throw the error so the caller knows what happened.
    throw
} finally {
    # This 'finally' block ensures the preference is restored,
    # even if the 'catch' block runs and throws an error.
    $VerbosePreference = $objVerbosePreferenceAtStartOfBlock
}
```

This `try/finally` pattern is robust, safe, and compliantly achieves your goal of controlling output from third-party cmdlets.

#### "Modern Advanced" Functions/Scripts: Singular `[OutputType()]`

When a function returns one or more objects via the pipeline (streaming), the `[OutputType()]` attribute **MUST** declare the *singular* type of object in the stream (e.g., `[OutputType([pscustomobject])]`). Code **MUST NOT** use the plural array type (e.g., `[OutputType([pscustomobject[]])]`). The pipeline *always* creates an array for the caller automatically if multiple objects are returned.

#### "Modern Advanced" Functions/Scripts: Handling Multiple or Dynamic Output Types

When a function is *intentionally* designed to return different, non-related object types (e.g., a wrapper for `ConvertFrom-Json` which can return a single object, an array, or a scalar type), it is preferred to **list all primary output types** using multiple `[OutputType()]` attributes. This is far more descriptive and helpful to the caller than using a single, generic `[OutputType([System.Object])]`.

If a function's output type is truly dynamic and unpredictable, `[OutputType([System.Object])]` **SHOULD** be used only as a last resort, as it provides minimal value for discoverability.

#### "Modern Advanced" Functions/Scripts: Prioritizing Primary Output Types

When using multiple `[OutputType()]` attributes, the goal is to list the **primary, high-level** object types a user can expect. It is **not** necessary to create an exhaustive list of every possible scalar or primitive type (e.g., `[int]`, `[bool]`, `[double]`) if they are not the main, intended output of the function.

This practice avoids cluttering the function's definition and keeps the developer's focus on the most common and important return values. For example, a JSON parsing function **SHOULD** list `[pscustomobject]` and `[object[]]`, but does not need to list `[int]`.

#### "Modern Advanced" Functions/Scripts: Parameter Validation and Attributes (`[Parameter()]`)

Using `[CmdletBinding()]` unlocks powerful parameter validation attributes like `[Parameter(Mandatory = $true)]`, `[ValidateNotNullOrEmpty()]`, and `[ValidateSet()]`.

These are **not stylistic requirements**; they are **design tools** that **MUST** be used deliberately to enforce a function's operational contract.

- **Use `[Parameter(Mandatory = $true)]` when:**
  - The function **cannot possibly perform its core purpose** without this value (e.g., `$Identity` for a `Get-User` function).
  - You want the PowerShell engine to **fail fast** and prompt the user if it's missing.

- **DO NOT Use `[Parameter(Mandatory = $true)]` when:**
  - The function is a "safe" wrapper or helper designed to handle any input, including `$null`.
  - The function has a clear, graceful default behavior when the parameter is omitted (e.g., returning `$null`, an empty array, or `$false`).
  - **Example:** The `Convert-JsonFromPossiblyUrlEncodedString` function is a "safe" wrapper. Its contract is to *try* to convert a string. A `$null` string is a valid input that **SHOULD** gracefully return `$null`, not throw a script-terminating error. Making `$InputString` mandatory would violate this "safe" contract.

- **Prefer `[ValidateNotNullOrEmpty()]` over `[Parameter(Mandatory = $true)]` when:**
  - The parameter is *technically* optional, but if it *is* provided, it **MUST NOT** be an empty string.
  - This is common for optional parameters like `$LogPath` or `$Description`.

- **Also use `[ValidateNotNullOrEmpty()]` on mandatory `[string]` parameters when:**
  - The function's logic depends on the parameter having a non-empty value (e.g., computing a hash, constructing a path, or performing a lookup).
  - PowerShell coerces `$null` to `[string]::Empty` for `[string]`-typed parameters. Because `[string]::Empty` is not `$null`, a mandatory `[string]` parameter satisfied by this coercion will pass the mandatory check but silently bind an empty string. This can cause incorrect behavior—for example, hashing an empty string instead of rejecting invalid input.
  - Adding `[ValidateNotNullOrEmpty()]` alongside `[Parameter(Mandatory = $true)]` catches this edge case at parameter-binding time and produces a clear error message.
  - This guidance applies to functions and scripts targeting Windows PowerShell 2.0 or newer, because `[ValidateNotNullOrEmpty()]` is not available in Windows PowerShell v1.0.

- **Use `[ValidateRange(min, max)]` on numeric parameters when:**
  - The parameter has a constrained valid domain, such as counts, delays or timeouts, thresholds, or percentages.
  - Fail-fast parameter binding provides a clearer error than allowing an invalid value to surface later in downstream logic.
  - When the domain is naturally bounded on both sides, prefer explicit bounds (for example `0, 100` for percentages). When only a lower bound is principled, a type maximum such as `[int]::MaxValue` or `[double]::MaxValue` **SHOULD** be used as the upper bound to preserve the fail-fast benefit for the lower bound without imposing an artificial ceiling.
  - This attribute is available in Windows PowerShell 2.0 and newer.

### Consuming Streaming Functions (The `0-1-Many` Problem)

When a function or script streams its output (whether it's a "modern advanced" function/script as mandated by the "Processing Collections" rule, or whether it's a standard, v1.0-compatible function and just happens to be streaming its output), the caller's variable will be `$null` if zero objects are returned, a *scalar object* if one object is returned, or an `[object[]]` array if multiple objects are returned.

This can cause errors in subsequent code that *always* expects an array (e.g., `foreach ($item in $result)` or `$result.Count`).

To ensure the result is **always** an array (even if empty or with a single item), the caller **SHOULD** wrap the function call in the **array subexpression operator `@(...)`**. This is the standard, robust way to consume a streaming function and **SHOULD** be the default way to demonstrate usage in `.EXAMPLE` blocks.

**Compliant `.EXAMPLE`:**

```powershell
# .EXAMPLE
# $arrPrincipals = @(Expand-TrustPrincipal -PrincipalNode $objStatement.Principal)
#
# # This example shows how to safely call the function and guarantee the
# # result is an array, even if only one principal is returned.
```

**JSON array exception:** Code that supports Windows PowerShell 5.1 and parses a top-level JSON array **MUST** preserve that array as one object and enumerate it once. Check whether `ConvertFrom-Json` exposes the `NoEnumerate` parameter and use `-NoEnumerate` when available. Do not use a PowerShell version comparison for this capability check. Keep the parsed array in one variable and enumerate that variable once; do not add another array wrapper or flatten nested arrays.

```powershell
$objConvertFromJsonCommand = Get-Command -Name ConvertFrom-Json -ErrorAction Stop
if ($objConvertFromJsonCommand.Parameters.ContainsKey('NoEnumerate')) {
    $objJsonArray = ConvertFrom-Json -InputObject $strJson -NoEnumerate -ErrorAction Stop
} else {
    $objJsonArray = ConvertFrom-Json -InputObject $strJson -ErrorAction Stop
}

foreach ($objJsonElement in $objJsonArray) {
    # For JSON [[1, 2]], this loop receives one inner array.
}
```

<!-- RATIONALE: json-array-boundaries -->

---

<!-- rationale-anchor: summary-function-design-as-reliability-engineering -->

## Error Handling

<!-- rationale-anchor: executive-summary-error-handling-philosophy -->

### Core Error Suppression Mechanism

v1.0-targeted functions **MUST** use **two complementary v1.0-native suppression techniques**:

| Technique | Implementation | Purpose |
| --- | --- | --- |
| **`trap { }`** | Empty trap block at function scope | Catches **terminating errors** (e.g., type cast failures) and prevents script termination |
| **`$global:ErrorActionPreference = 'SilentlyContinue'`** | Temporarily set before risky operation, restored immediately after | Suppresses **non-terminating error output** to host |

```powershell
trap { }  # Intentional error suppression
$objOriginalErrorActionPreference = $global:ErrorActionPreference
$global:ErrorActionPreference = [System.Management.Automation.ActionPreference]::SilentlyContinue
# Risky operation here
$global:ErrorActionPreference = $objOriginalErrorActionPreference  # State restoration
```

**Key characteristics**:

- **No error leakage** to host → script continues
- **State preservation** → original preference restored
- **v1.0 compatibility** → works in all PowerShell versions

---

### Error Detection: Reference-Based Comparison

The author **rejects unreliable heuristics** (`$?`, `$Error[0].Exception`, null checks) and implements a **reference-equality detection system** using two custom helper functions:

1. **`Get-ReferenceToLastError`:** Returns `[ref]$Error[0]` if errors exist, `[ref]$null` otherwise
2. **`Test-ErrorOccurred`:** Compares two `[ref]` objects to determine if a **new error** appeared

The examples use the [Get-ReferenceToLastError](https://github.com/franklesniak/PowerShell_Resources/blob/95f9348295ae04eae033b53598c53d2347d89f49/Get-ReferenceToLastError.ps1) and [Test-ErrorOccurred](https://github.com/franklesniak/PowerShell_Resources/blob/95f9348295ae04eae033b53598c53d2347d89f49/Test-ErrorOccurred.ps1) helpers. Load the two definitions before running the examples.

**Detection workflow**:

```powershell
$refBefore = Get-ReferenceToLastError    # Snapshot pre-operation
# ... perform risky operation ...
$refAfter = Get-ReferenceToLastError     # Snapshot post-operation
$boolErrorOccurred = Test-ErrorOccurred -ReferenceToEarlierError $refBefore -ReferenceToLaterError $refAfter
```

**Reference comparison logic**:

| Before \ After | `$null` | Not `$null` (same) | Not `$null` (different) |
| --- | --- | --- | --- |
| `$null` | No | **YES** | N/A |
| Not `$null` | No | No | **YES** |

This eliminates false positives from `$error` array clearing and ensures **100% accurate error detection**.

---

### Atomic Error Handling Pattern

Every type conversion or risky operation **MUST** follow this **exact atomic pattern**:

```powershell
function ConvertTo-ExampleType {
    param([ref]$ReferenceToOutput, [string]$InputTypeName)

    trap { }  # Suppress termination
    $refErrorBeforeOperation = Get-ReferenceToLastError
    $objOriginalErrorActionPreference = $global:ErrorActionPreference
    $global:ErrorActionPreference = 'SilentlyContinue'

    $ReferenceToOutput.Value = [type]$InputTypeName  # Risky cast

    $global:ErrorActionPreference = $objOriginalErrorActionPreference
    $refErrorAfterOperation = Get-ReferenceToLastError

    $boolErrorOccurred = Test-ErrorOccurred -ReferenceToEarlierError $refErrorBeforeOperation -ReferenceToLaterError $refErrorAfterOperation
    if ($boolErrorOccurred) {
        return -1
    }
    return 0
}
```

**Key guarantees**:

- **A failed cast does not stop the caller.** PowerShell records the cast error in `$Error`.
- **State is restored** — preference reset
- **Result is an integer status code.** `0` reports full success and `-1` reports complete conversion failure.
- **Caller output is preserved on failure.** A failed conversion leaves the value in the caller's output reference unchanged.

---

### Anomaly Reporting: Write-Warning for Logical Impossibilities

`Write-Warning` **MUST** be used **sparingly** to flag **logically impossible states** (contract violations). Code **MUST NOT** suppress these warnings.

```powershell
Write-Warning -Message 'Conversion failed even though individual parts succeeded. This should not be possible!'
```

---

### Error Context Preservation

Despite suppression, **full error context is preserved** in the global `$Error` array (original `ErrorRecord` objects remain intact with stack trace and exception details).

---

<!-- rationale-anchor: comparison-with-modern-alternatives -->

### Modern `catch` Block Requirements

In modern functions using `try/catch` (i.e., those not targeting v1.0), `catch` blocks **MUST NOT** be empty. An empty `catch` block is flagged by PSScriptAnalyzer and provides no diagnostic value.

A `try` block catches only terminating errors. A cmdlet call whose failure the code handles **MUST** pass `-ErrorAction Stop` inside the `try` block, so the result does not depend on the caller's `$ErrorActionPreference`. When a failed read can hide input from a validation or security gate, the `catch` block **MUST** fail closed by rethrowing the error or reporting the failure in the documented output. This requirement does not remove a documented non-throwing contract.

#### Architectural Context: Library/Helper Functions vs. Higher-Level Code

The return-code and error-swallowing patterns described in the preceding v1.0 sections are primarily associated with **library/helper functions** — highly reusable building blocks that handle operational errors internally and communicate failure through an explicitly documented contract (e.g., integer return codes, reference outputs). These functions are designed to **never throw**, and their non-throwing behavior **MUST** be documented in `.DESCRIPTION` and `.OUTPUTS`. While v1.0 compatibility is a common consequence of this design goal, the non-throwing contract itself is the primary architectural motivation; a modern function can adopt the same pattern when the design requires it.

For **modern higher-level functions and scripts** — code that orchestrates these building blocks or performs tasks for end users — the default expectation is that unexpected failures **propagate** to the caller.

#### Default Pattern: `Write-Debug` + `throw`

The standard `catch` pattern for modern advanced functions and scripts **SHOULD** report a safe error detail on the **Debug** stream and use a bare `throw` to propagate the original error. Use this pattern unless the function is a non-throwing wrapper with a documented contract. When a diagnostic can interrupt the catch, put it in `try` and place the bare `throw` in `finally` so the original error still reaches the caller.

```powershell
# Default: log and re-throw
try {
    ...
} catch {
    try {
        Write-Debug ("Operation failed with exception type '{0}'." -f $_.Exception.GetType().FullName)
    } finally {
        throw
    }
}
```

#### Rethrow Anti-Pattern

When a `catch` block is intended to rethrow, `throw "message"` and `throw ("format string" -f $args)` **MUST NOT** be used. These forms throw a string that PowerShell wraps into a **new** `RuntimeException`/`ErrorRecord`, discarding the original exception type, stack trace, and `ErrorRecord`. This makes root-cause analysis significantly harder and breaks any caller logic that catches specific exception types. This prohibition applies only to catch blocks whose intent is to preserve and propagate the original failure; catch blocks that intentionally translate an error into a new, independently documented message (such as the [file writeability tests](#file-writeability-testing)) are not subject to this rule.

```powershell
# WRONG — destroys the original exception:
try {
    Get-Item -LiteralPath $strPath -ErrorAction Stop
} catch {
    throw "Failed to get item: $($_.Exception.Message)"
}

# WRONG — same problem with -f operator:
try {
    Get-Item -LiteralPath $strPath -ErrorAction Stop
} catch {
    throw ("Failed to get item: {0}" -f $_.Exception.Message)
}
```

#### Adding Context Before Rethrowing

If contextual information is needed before rethrowing, it **SHOULD** be logged via `Write-Debug` before the bare `throw`. Use safe details such as the operation and exception type. This preserves the original exception and follows the [Default Pattern](#default-pattern-write-debug--throw).

```powershell
# Correct — context logged, original exception preserved:
try {
    Get-Item -LiteralPath $strPath -ErrorAction Stop
} catch {
    try {
        Write-Debug ("Item lookup failed with exception type '{0}'." -f $_.Exception.GetType().FullName)
    } finally {
        throw
    }
}
```

#### Wrapping Exceptions with `$PSCmdlet.ThrowTerminatingError()`

If an exception **must** be wrapped with additional context while still propagating, the preferred pattern for advanced functions **SHOULD** use `$PSCmdlet.ThrowTerminatingError()` and preserve the original exception as the `InnerException`. This approach maintains the full exception chain for callers while adding meaningful context.

```powershell
# Correct — wraps with context, preserves original as InnerException:
function Get-ResolvedItem {
    [CmdletBinding()]
    param (
        [string]$Path
    )

    try {
        Get-Item -LiteralPath $Path -ErrorAction Stop
    } catch {
        $objException = [System.InvalidOperationException]::new(
            ("Failed to resolve item at path '{0}'" -f $Path),
            $_.Exception
        )
        $objErrorRecord = [System.Management.Automation.ErrorRecord]::new(
            $objException,
            'ResolvedItemFailure',
            [System.Management.Automation.ErrorCategory]::ObjectNotFound,
            $Path
        )
        $PSCmdlet.ThrowTerminatingError($objErrorRecord)
    }
}
```

> **Note:** The above wrapping pattern is appropriate only when additional context is genuinely needed beyond what `Write-Debug` + bare `throw` provides. In most cases, the [Default Pattern](#default-pattern-write-debug--throw) is sufficient.

#### Documented Non-Throwing Exception

A modern function **MAY** intentionally handle an exception without re-throwing **only** when its contract explicitly specifies non-throwing behavior. In that case, the function's comment-based help (`.DESCRIPTION` and `.OUTPUTS`) **MUST** clearly document that failures are communicated through return values, output state, warnings, or another defined mechanism rather than by throwing.

```powershell
# Wrapper with a documented conversion failure result
function Convert-SafelyFromJson {
    # .SYNOPSIS
    # Converts a JSON string and handles conversion exceptions.
    #
    # .DESCRIPTION
    # Null or empty input returns $null immediately. On successful
    # conversion, this function writes the output from ConvertFrom-Json.
    # If conversion throws, the function calls Write-Debug. If execution
    # continues after that call, the function returns $null. The effective
    # Debug preference can interrupt execution before that return.
    # Callers MUST check the returned result before use.
    #
    # .PARAMETER JsonString
    # JSON string to convert.
    #
    # .EXAMPLE
    # $objResult = Convert-SafelyFromJson -JsonString '{"name":"example"}'
    #
    # # $objResult holds the converted object for this input.
    #
    # .EXAMPLE
    # $objResult = Convert-SafelyFromJson -JsonString '{'
    #
    # # With the default Debug preference, $objResult is $null.
    #
    # .INPUTS
    # None. You can't pipe objects to this function.
    #
    # .OUTPUTS
    # [object] Output from ConvertFrom-Json on success. Concrete types
    # and output count depend on the input and PowerShell edition.
    # $null for null or empty input or when execution continues after a
    # conversion exception and its Debug diagnostic.
    #
    # .NOTES
    # This function supports positional parameters:
    #
    #   Position 0: JsonString
    #
    # Version: 1.1.20261125.0
    [CmdletBinding()]
    [OutputType([object])]
    param (
        [string]$JsonString
    )

    if ([string]::IsNullOrEmpty($JsonString)) {
        return $null
    }

    try {
        $JsonString | ConvertFrom-Json -ErrorAction Stop
    } catch {
        Write-Debug ("JSON conversion failed with exception type '{0}'." -f $_.Exception.GetType().FullName)
        $null
    }
}
```

#### Cause-Specific Results in Non-Throwing Catches

When a documented non-throwing catch returns a record, code, or message that names a particular cause, that cause **MUST** be supported by the caught error. Check the exception type or a documented `FullyQualifiedErrorId` from the operation that failed. The operation and item named by the result **MUST** match that failure. Use a narrow `try` block when other calls can raise the same exception type for a different cause. Use the command's applicable error classification. Avoid localized message text and a second query to guess the cause of the first failure.

Other errors **MUST** produce a truthful result under the documented contract. They **MAY** share a generic failure result when the caller does not need a finer distinction. An unreadable result can describe an applicable read failure. Keep the default rethrow policy for code without a documented non-throwing contract.

Write useful information about a caught failure to the Debug stream under the existing diagnostic rules. A safe exception type can be enough. Keep raw personal data, credentials, tokens, and sensitive identifiers out of diagnostics. The returned cause must remain accurate when Debug output is disabled.

**Non-Compliant** (fragment from a helper whose `.DESCRIPTION` and `.OUTPUTS` document its results):

```powershell
try {
    [void](Get-Item -LiteralPath $Path -ErrorAction Stop)
    return 'Available'
} catch {
    return 'MissingItem' # An access or I/O failure can reach this catch.
}
```

**Compliant** (complete example of a helper that handles lookup failures with documented status values):

```powershell
function Get-ItemStatus {
    # .SYNOPSIS
    # Returns a status for an item lookup.
    #
    # .DESCRIPTION
    # Handles lookup failures and returns one of the documented status values.
    # If a caller preference stops execution on Verbose or Debug output, the
    # function can stop before it returns a status.
    #
    # .PARAMETER Path
    # Path passed to Get-Item.
    #
    # .EXAMPLE
    # Get-ItemStatus -Path 'config.json'
    #
    # # Returns Available when the lookup succeeds.
    #
    # .EXAMPLE
    # Get-ItemStatus -Path 'missing-config.json'
    #
    # # Returns MissingItem when Get-Item reports ItemNotFoundException.
    #
    # .EXAMPLE
    # Get-ItemStatus -Path 'synthetic-private-item'
    #
    # # In the access-error test fixture, Get-Item throws
    # # UnauthorizedAccessException. The helper returns ReadFailed.
    #
    # .EXAMPLE
    # Get-ItemStatus -Path 'PSStyleGuideMissingDrive:\config.json'
    #
    # # Returns Failed when the named PowerShell drive does not exist.
    #
    # .INPUTS
    # None. You can't pipe objects to this function.
    #
    # .OUTPUTS
    # [string] Available when Get-Item succeeds, MissingItem when Get-Item
    # reports ItemNotFoundException, ReadFailed for access or I/O failures,
    # or Failed for all other lookup errors. No status is returned if a
    # diagnostic preference stops the function before the return.
    #
    # .NOTES
    # This function supports positional parameters:
    #
    #   Position 0: Path
    #
    # Version: 1.0.20261126.0
    [CmdletBinding()]
    [OutputType([string])]
    param (
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    Set-StrictMode -Version Latest

    Write-Verbose 'Checking the requested item.'
    try {
        [void](Get-Item -LiteralPath $Path -ErrorAction Stop)
        return 'Available'
    } catch [System.Management.Automation.ItemNotFoundException] {
        Write-Debug 'Get-Item reported ItemNotFoundException.'
        return 'MissingItem'
    } catch [System.UnauthorizedAccessException] {
        Write-Debug 'Get-Item failed with UnauthorizedAccessException.'
        return 'ReadFailed'
    } catch [System.IO.IOException] {
        Write-Debug 'Get-Item failed with IOException.'
        return 'ReadFailed'
    } catch {
        Write-Debug ("Get-Item failed with exception type '{0}'." -f $_.Exception.GetType().FullName)
        return 'Failed'
    }
}
```

The not-found result describes the command's reported category. It is not independent proof that a physical entry cannot exist on every platform.

**Test pattern** (invoke the same helper body and use deterministic mocked failures):

```powershell
Describe 'Get-ItemStatus' {
    BeforeAll {
        $strSourcePath = Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'src'
        . (Join-Path -Path $strSourcePath -ChildPath 'Get-ItemStatus.ps1')
    }

    It 'Returns MissingItem for a reported not-found error' {
        Mock Get-Item { throw [System.Management.Automation.ItemNotFoundException]::new('missing') }
        Get-ItemStatus -Path 'item' | Should -BeExactly 'MissingItem'
    }

    It 'Returns ReadFailed for an access error' {
        # Arrange
        $strSensitiveFixture = 'synthetic-private-item'
        Mock Get-Item { throw [System.UnauthorizedAccessException]::new("Denied: $LiteralPath") }
        $DebugPreference = 'Continue'
        $VerbosePreference = 'Continue'

        # Act
        $arrRecords = @(Get-ItemStatus -Path $strSensitiveFixture 4>&1 5>&1)

        # Assert
        $arrResults = @($arrRecords | Where-Object { $_ -is [string] })
        $arrResults.Count | Should -Be 1
        $arrResults[0] | Should -BeExactly 'ReadFailed'
        $arrDebugRecords = @($arrRecords | Where-Object { $_ -is [System.Management.Automation.DebugRecord] })
        $arrDebugRecords.Count | Should -Be 1
        $arrDebugRecords[0].Message | Should -BeExactly 'Get-Item failed with UnauthorizedAccessException.'
        ($arrRecords -join [Environment]::NewLine) | Should -Not -Match ([regex]::Escape($strSensitiveFixture))
    }

    It 'Returns ReadFailed for an I/O error' {
        Mock Get-Item { throw [System.IO.IOException]::new('read failed') }
        Get-ItemStatus -Path 'item' | Should -BeExactly 'ReadFailed'
    }

    It 'Returns Failed for an unexpected error' {
        Mock Get-Item { throw [System.InvalidOperationException]::new('unexpected') }
        Get-ItemStatus -Path 'item' | Should -BeExactly 'Failed'
    }

    It 'Returns Available after a successful lookup' {
        Mock Get-Item { [pscustomobject]@{ Name = 'item' } }
        Get-ItemStatus -Path 'item' | Should -BeExactly 'Available'
    }
}
```

<!-- RATIONALE: cause-specific-results-in-non-throwing-catches -->

---

### Set-StrictMode Considerations for `finally` Blocks

When `Set-StrictMode -Version Latest` is in effect, referencing a variable that has never been assigned raises a terminating error. This creates a subtle but important pitfall when a `finally` block references a variable that is assigned inside the corresponding `try` block (for example, a disposable resource). If an exception occurs before the assignment executes, `Set-StrictMode` will raise a terminating error for the uninitialized variable inside `finally`, which can mask the original exception and interfere with proper cleanup.

**Rule:** When a `finally` block references a variable that is assigned inside the corresponding `try` block, that variable **MUST** be initialized before the `try` block, typically to `$null`.

**Compliant Example:**

```powershell
$objResource = $null
try {
    $objResource = [SomeDisposable]::Create()
    # ... use $objResource ...
} finally {
    if ($null -ne $objResource) {
        $objResource.Dispose()
    }
}
```

In this example, `$objResource` is initialized to `$null` before the `try` block. If `[SomeDisposable]::Create()` throws before the assignment completes, the `finally` block can safely check `$null -ne $objResource` without triggering a `Set-StrictMode` violation.

---

### Set-StrictMode Placement for Standalone Scripts

**[Modern]** A standalone `.ps1` script intended only for execution in its own scope, such as by path (`.\Example.ps1`) or with the call operator (`& .\Example.ps1`), **MUST** place `Set-StrictMode -Version Latest` as follows.

- In a script without named blocks, put the call at script scope as its first executable statement after the file header, including any `#requires` directives, help, supported `using` statements, parameter attributes, and `param` block. See the [script header example](#script-level-help-placement).
- In a script with named blocks, put the call first in `begin`. Add a `begin` block if the script has none. This placement applies to script processing after parameter binding.

**[Modern]** A nonbundled file that supports both independent execution and direct dot-sourcing **MUST** follow the [dot-sourced-file rule](#set-strictmode-placement-for-dot-sourced-files).

### Set-StrictMode Placement for Dot-Sourced Files

Where `Set-StrictMode -Version Latest` belongs depends on how the `.ps1` file is consumed at runtime. A `.ps1` file that is dot-sourced executes its script-scope statements in the **caller's scope**, which means a script-scope `Set-StrictMode` call leaks into the caller and silently changes the caller's strict-mode setting. By contrast, when code is consumed through an imported module or by executing a script or aggregate artifact normally (for example, `.\Helpers.ps1`, `& .\Helpers.ps1`, or `Import-Module`), script-scope statements run in that artifact's own script scope, so a script-scope `Set-StrictMode` call is contained to that scope.

**Rule (bundled files):** For files bundled into a module or other aggregate script artifact, `Set-StrictMode -Version Latest` **MUST** be placed at script scope as the first executable statement in the file, after any required file-header constructs such as `#requires` comments, `using` statements, and any script-level `[CmdletBinding()]`/`param` block. The bundled artifact may also establish strict mode, making this redundant at runtime, but it preserves file-level correctness if the source file is ever executed directly. This rule does **not** make dot-sourcing the source file safe: dot-sourcing any `.ps1` file — including an individual bundled source file or a monolithic bundled artifact — still runs its script-scope statements in the caller's scope and will leak strict mode.

**Rule (dot-sourced files):** For files that are not bundled and are instead intended to be dot-sourced directly into the caller's scope (for example, test fixtures, ad-hoc scripts, or build tooling), `Set-StrictMode -Version Latest` **MUST NOT** be placed at script scope. Instead, it **MUST** be placed inside the function body — as the first statement in `begin {}` when the function uses a `begin/process/end` layout (so strict mode covers `begin`, `process`, and `end`, and is not re-invoked for every pipeline input), or otherwise as the first statement in the function body.

#### Bundled File — Compliant Example

```powershell
#requires -Version 5.1
using namespace System.Text

Set-StrictMode -Version Latest

function Get-Thing {
    [CmdletBinding()]
    [OutputType([string])]
    param (
        [string]$Name
    )

    process {
        # ... implementation ...
    }
}
```

#### Bundled File — Non-Compliant Example

```powershell
# Set-StrictMode is missing at file scope. If the bundled artifact fails to
# establish strict mode, or if this file is executed independently,
# strict-mode guarantees are lost.
function Get-Thing {
    [CmdletBinding()]
    [OutputType([string])]
    param (
        [string]$Name
    )

    process {
        # ... implementation ...
    }
}
```

#### Dot-Sourced File — Compliant Example

```powershell
function Invoke-TestFixture {
    [CmdletBinding()]
    [OutputType([void])]
    param (
        [string]$Path
    )

    begin {
        Set-StrictMode -Version Latest
    }

    process {
        # ... implementation ...
    }
}
```

#### Dot-Sourced File — Non-Compliant Example

```powershell
# WRONG — when this file is dot-sourced, Set-StrictMode executes in the
# caller's scope and silently changes the caller's strict-mode setting.
Set-StrictMode -Version Latest

function Invoke-TestFixture {
    [CmdletBinding()]
    [OutputType([void])]
    param (
        [string]$Path
    )

    process {
        # ... implementation ...
    }
}
```

---

<!-- rationale-anchor: summary-error-handling-as-diagnostic-instrumentation -->

## File Writeability Testing

Scripts that write output to files **MUST** verify the destination path is writable **before performing any significant processing** (preflight check for invalid paths, missing directories, insufficient permissions, read-only locations, locked files).

### Approaches

1. **`.NET` approach** (`Test-FileWriteability`): Comprehensive, uses .NET file operations. **MUST** be used for v1.0-targeted scripts (since `try/catch` causes parser errors in v1.0).
2. **`try/catch` approach**: Shorter (~10 lines), requires PowerShell v2.0+.

Both use a **create-then-delete pattern**. The delete step catches additional failure modes (e.g., file locks on Windows) that file creation alone may miss.

**[v1.0]** scripts **MUST** use the `.NET` approach. **[Modern]** scripts **MAY** use either approach.

Prefer `.NET` for mission-critical/unattended scripts, or where v1.0 parseability is needed. Prefer `try/catch` for simple utilities or when minimizing size.

---

### Code Examples

#### .NET Approach

Bundle `Test-FileWriteability` from the [reference implementation](#reference-implementation):

```powershell
$objErrorRecord = $null
$boolIsWritable = Test-FileWriteability -Path 'Z:\InvalidPath\file.log' -ReferenceToErrorRecord ([ref]$objErrorRecord)
if (-not $boolIsWritable) {
    Write-Warning ('Failed to write to path. Error: ' + $objErrorRecord.Exception.Message)
    return # replace with an appropriate exiting action
}
```

#### try/catch Approach

```powershell
try {
    $strOutputPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)
    $strWriteTestPath = [System.IO.Path]::Combine([System.IO.Path]::GetDirectoryName($strOutputPath), ('.write_test_{0}.tmp' -f [Guid]::NewGuid().ToString('N')))
    [System.IO.File]::Open($strWriteTestPath, [System.IO.FileMode]::CreateNew, [System.IO.FileAccess]::Write).Dispose()
    [System.IO.File]::Delete($strWriteTestPath)
} catch {
    throw ("Cannot write to '{0}': {1}" -f $OutputPath, $_.Exception.Message)
}
```

> **Warning:** File APIs with create-or-overwrite semantics (e.g., `[System.IO.File]::Create()`, `New-Item -Force`) **SHOULD NOT** be used for writeability probes unless the probe filename is guaranteed unique. Using the actual output path as the probe can destroy pre-existing data or cause false failures when the file already exists.

---

### Reference Implementation

Full `Test-FileWriteability` implementation: <https://github.com/franklesniak/PowerShell_Resources/blob/master/Test-FileWriteability.ps1>

## Operating System Compatibility Checks

Platform-specific scripts/functions **MUST** include OS checks before platform-specific operations. **Fail early** — perform checks at the beginning of the function or script.

### PowerShell Core 6.0+ OS Detection

Use built-in variables: `$IsWindows`, `$IsMacOS`, `$IsLinux`.

```powershell
if (-not $IsWindows) {
    Write-Error -Message "This function only runs on Windows."
    return -1
}
```

---

### Cross-Version OS Detection

For scripts supporting PowerShell older than 6.0 (including Windows PowerShell 1.0–5.1), `$IsWindows`/`$IsMacOS`/`$IsLinux` do not exist; referencing them yields `$null` or throws under strict mode, causing incorrect behavior. Use safe detection functions from [`PowerShell_Resources`](https://github.com/franklesniak/PowerShell_Resources):

| OS | Function | Link |
| --- | --- | --- |
| Windows | `Test-Windows` | [`Test-Windows.ps1`](https://github.com/franklesniak/PowerShell_Resources/blob/master/Test-Windows.ps1) |
| macOS | `Test-macOS` | [`Test-macOS.ps1`](https://github.com/franklesniak/PowerShell_Resources/blob/master/Test-macOS.ps1) |
| Linux | `Test-Linux` | [`Test-Linux.ps1`](https://github.com/franklesniak/PowerShell_Resources/blob/master/Test-Linux.ps1) |

```powershell
$boolIsWindows = Test-Windows
if (-not $boolIsWindows) {
    Write-Warning -Message "This function only runs on Windows."
    return -1
}
```

### Error Handling for Wrong OS

Report errors **consistently** with the script's existing error handling pattern (status codes, exceptions, or `Write-Error`). Error messages **SHOULD** clearly state which OS(es) are required.

## Language Interop, Versioning, and .NET

<!-- rationale-anchor: executive-summary-interop-and-versioning-strategy -->

### Runtime Version Detection: `Get-PSVersion`

A **dedicated version probe** returns a `[System.Version]` object:

```powershell
function Get-PSVersion {
    if (Test-Path variable:\PSVersionTable) {
        return $PSVersionTable.PSVersion
    } else {
        return [version]'1.0'
    }
}
```

Returns actual version on v2.0+; falls back to `[version]'1.0'` when `$PSVersionTable` is absent.

---

### Conditional .NET Feature Usage: Progressive Enhancement

Use PowerShell version as a feature flag for .NET types:

```powershell
if ($versionPowerShell.Major -ge 3) {
    $boolResult = Convert-StringToBigIntegerSafely ...
} else {
    $boolResult = Convert-StringToDoubleSafely ...
}
```

| PowerShell Version | .NET Type Used | Numeric Range |
| --- | --- | --- |
| v3.0+ | `[System.Numerics.BigInteger]` | Unlimited (subject to memory) |
| v1.0–v2.0 | `[double]` | ±1.7 × 10³⁰⁸ (IEEE 754) |
| All versions | `[int]`, `[int64]` | Built-in safe conversions |

---

### .NET Interop Patterns: Safe and Documented

| .NET Usage | Technical Justification |
| --- | --- |
| `[regex]::Escape()` + `[regex]::Split()` | Literal string splitting in v1.0 (alternative to v2.0+ `-split`) |
| `[System.Numerics.BigInteger]` | Overflow handling — only when PS v3+ detected |

**Deprecation of `System.Collections.ArrayList`:** `ArrayList` is **deprecated** and **MUST NOT** be used in new code. Use `System.Collections.Generic.List[T]` instead (available since .NET 2.0 / PS v1.0). `ArrayList` is only permitted as a caught-exception fallback, reported via debug stream.

```powershell
# Compliant
$listOutput = New-Object -TypeName System.Collections.Generic.List[PSCustomObject]

# Non-Compliant (Deprecated)
$listOutput = New-Object -TypeName System.Collections.ArrayList
```

**Typed Generic Collections:** The specific type `T` **MUST** be provided if known (e.g., `[PSCustomObject]`, `[string]`), not `[object]`.

**PowerShell Array Accumulation:** Code **MUST NOT** grow a PowerShell array with `+=` inside an accumulation loop. PowerShell arrays are fixed-size, so each `+=` creates a new array and copies the existing elements. When a collection must be accumulated in memory, code **MUST** use `System.Collections.Generic.List[T]` with `.Add()` or `.AddRange()`, and convert to an array with `.ToArray()` only at a boundary where an array is actually required. This rule complements, and does not weaken, the requirement that modern functions stream output when streaming is the correct contract.

```powershell
# Compliant
$listOutput = New-Object -TypeName System.Collections.Generic.List[PSCustomObject]
foreach ($objItem in $InputObject) {
    [void]($listOutput.Add($objItem))
}
$arrOutput = $listOutput.ToArray()

# Non-Compliant
$arrOutput = @()
foreach ($objItem in $InputObject) {
    $arrOutput += $objItem
}
```

---

### String Comparison for Keys and Identity

The comparison duty applies to all PowerShell versions in scope. Use syntax and APIs supported by the script's declared target. Constructs named below apply where available; this rule does not require an older target to provide newer constructs. The examples implement an exact comparison contract; they do not select the comparison contract for every consumer.

When code compares strings for identity, deduplication, or lookup, and the comparison rule affects results (for example, persisted keys or security decisions), code **MUST** use an explicit comparison and **MUST NOT** rely on PowerShell defaults:

- A hashtable literal (`@{}`) and `[ordered]@{}` ignore letter case in keys. PowerShell 7 uses an ordinal case-insensitive comparer; Windows PowerShell 5.1 uses a culture-aware comparer.
- `-eq`, `-contains`, `-in`, and `switch` ignore letter case. Under normal globalization, `-ceq`, `-ccontains`, and `switch -CaseSensitive` are linguistic, not ordinal: a precomposed `é` (U+00E9) `-ceq` `e` + U+0301 returns `$true`. The `-ceq` expectation is an inference from [PowerShell 7.5 comparison semantics](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_comparison_operators?view=powershell-7.5) and [.NET linguistic equivalence](https://learn.microsoft.com/en-us/dotnet/standard/base-types/best-practices-strings#linguistic-string-comparisons), not a claim of a new execution.
- For an exact index, use a generic dictionary with `[System.StringComparer]::Ordinal`. For equality, use `[string]::Equals()` with `[System.StringComparison]::Ordinal`. Normalize or case-fold the values first when the rule requires it.

The `-ceq` example uses invariant-culture linguistic comparison with globalization data enabled. Invariant-culture comparison and optional invariant-globalization mode are different. The latter disables linguistic comparison and uses ordinal behavior; do not extend the ordinary-mode example to that mode. [.NET documents this distinction](https://learn.microsoft.com/en-us/dotnet/standard/base-types/best-practices-strings#linguistic-string-comparisons). Record the actual mode and [ICU/NLS backend](https://learn.microsoft.com/en-us/dotnet/core/extensions/globalization-icu) when known, and verify each supported target. This qualification does not weaken the explicit-comparison duty.

This rule does not apply to configuration hashtables or splatting, where case-insensitive keys are intended.

```powershell
# Compliant (PowerShell 2 or later)
$objIndex = New-Object 'System.Collections.Generic.Dictionary[string,object]' -ArgumentList ([System.StringComparer]::Ordinal)
$boolSame = [string]::Equals($strLeft, $strRight, [System.StringComparison]::Ordinal)

# Non-Compliant (the keys 'ABC' and 'abc' are one key)
$hashtableIndex = @{}
$boolSame = ($strLeft -ceq $strRight)
```

The example uses `object` because it leaves the value schema open. Use the specific value type when it is known.

---

### Ordering Distinct String Keys

When code emits sorted output from string keys that its identity contract treats as distinct, the sort **MUST** define a total order over those keys. State the comparison contract. If the primary comparison can treat distinct keys as equal, use a deterministic tie-breaker.

When the consumer requires ordinal order, use an explicit ordinal comparer. When the consumer requires linguistic order, preserve the primary comparison and resolve ties deterministically. An ordinal comparison of the original keys preserves each exact key's spelling. If the primary comparison ties U+00E9 and U+0065 U+0301, the ordinal tie-breaker puts U+0065 U+0301 first. Use syntax and APIs supported by the declared PowerShell target.

This example targets Windows PowerShell 5.1 and PowerShell 7. It sorts separate copies of the same exact keys. `$arrOrdinalKeys` contains `ABC`, `B`, `Z`, `abc`, U+0065 U+0301, and U+00E9 in that order. `$arrLinguisticKeys` follows the case-sensitive `en-US` comparison for keys it distinguishes and uses ordinal order within each tie.

```powershell
$strComposed = [string][char]0x00E9
$strDecomposed = 'e' + [char]0x0301
$arrKeys = [string[]]@('Z', $strComposed, 'ABC', 'abc', $strDecomposed, 'B')

$objOrdinalComparer = [System.StringComparer]::Ordinal
$arrOrdinalKeys = [string[]]$arrKeys.Clone()
[System.Array]::Sort($arrOrdinalKeys, $objOrdinalComparer)

$objCulture = [System.Globalization.CultureInfo]::GetCultureInfo('en-US')
$objLinguisticComparer = [System.StringComparer]::Create($objCulture, $false)
$objComparison = [System.Comparison[string]]{
    param([string]$Left, [string]$Right)

    $intOrder = $objLinguisticComparer.Compare($Left, $Right)
    if ($intOrder -eq 0) {
        return $objOrdinalComparer.Compare($Left, $Right)
    }
    return $intOrder
}
$arrLinguisticKeys = [string[]]$arrKeys.Clone()
[System.Array]::Sort($arrLinguisticKeys, $objComparison)
```

---

<!-- rationale-anchor: type-conversion-safety-chain -->
<!-- rationale-anchor: version-aware-fallback-logic -->

### .NET Type Usage Summary

| .NET Type | First Available | Technical Purpose |
| --- | --- | --- |
| `[regex]` | .NET 2.0 (PS v1.0) | Literal string parsing |
| `[System.Numerics.BigInteger]` | .NET 4.0 (PS v3.0+) | Unlimited integer precision |
| `[version]` | .NET 2.0 | Standard version semantics |
| `[ref]` | .NET 2.0 | Multiple return values (only for write-back) |

All types are **v1.0-safe** except `BigInteger`, which is **guarded by version check**.

---

<!-- rationale-anchor: modernization-path-v20 -->
<!-- rationale-anchor: summary-interop-as-adaptive-resilience -->

## Output Formatting and Streams

<!-- rationale-anchor: executive-summary-output-discipline -->

### Primary Output: Integer Status Code via `return`

v1.0-targeted functions return a **single `[int]` status code** via explicit `return`:

```powershell
return 0    # Full success
return 4    # Partial success
return -1   # Complete failure
```

Document in `.OUTPUTS`: `# [int] Status code: 0=success, 1-5=partial with additional data, -1=failure`

---

### Processing Collections in Modern Functions (Streaming Output)

A modern (non-v1.0) function **SHOULD NOT** build a large collection (like a `List<T>`) and return it at the end. This is memory-inefficient, as it requires holding all results in memory, and often creates an unnecessary O(n) performance hit when the list is copied.

The preferred, idiomatic PowerShell pattern is to **"stream" the output**: write each result object *directly to the pipeline from within the processing loop*. This is highly memory-efficient and aligns with the pipeline's "one object at a time" philosophy.

- **Compliant (Streaming):** Write objects to the pipeline *inside* your loop.
- **Non-Compliant (Collecting):** Adding all objects to a `$list` and returning `$list` at the end.

**Compliant (Streaming) Example:**

```powershell
[CmdletBinding()]
[OutputType([pscustomobject])]
param(...)

foreach ($objItem in $SourceData) {
    # ... logic to create $objResult ...
    $objResult # This writes the object to the pipeline
}
# Note: There is no 'return' statement for the collection
```

**Non-Compliant (Collecting) Example:**

```powershell
[CmdletBinding()]
[OutputType([pscustomobject[]])] # Unnecessary plural
param(...)

$listOutput = New-Object -TypeName System.Collections.Generic.List[PSCustomObject]
foreach ($objItem in $SourceData) {
    # ... logic ...
    [void]($listOutput.Add($objResult))
}
return $listOutput.ToArray() # Unnecessary copy and non-idiomatic
```

This rule is distinct from the v1.0-native pattern, which uses explicit integer `return` codes and passes data via `[ref]` parameters. The v1.0-native pattern **MAY** be desireable in situations where the function **SHOULD** return no output in the event of any error occurring during processing, or where error/warning status needs to be passed back to the caller.

---

### Complex Output: Reference Parameters (`[ref]`)

All **structured data** is returned via **`[ref]` parameters** only when write-back to the caller is required.

---

### Stream Usage: Clear Mapping

| Stream | Command | Purpose |
| --- | --- | --- |
| **Success** | `return` | Primary result (status code) |
| **Warning** | `Write-Warning` | Logical anomalies (contract violations) |
| **Host** | *Never used* | **Prohibited** — `Write-Host` **MUST NOT** be used |

v1.0-targeted functions **MUST NOT** emit mixed object types on the success stream.

---

---

<!-- rationale-anchor: format-files-future-proof-design-pattern -->
<!-- rationale-anchor: modern-stream-capabilities-v20-context -->
<!-- rationale-anchor: summary-output-as-controlled-interface -->

### Choosing Between Warning and Debug Streams

The choice of output stream is critical for communicating intent:

- **Warning Stream (`Write-Warning`):** Reserved for logical anomalies or conditions that the **end-user** **SHOULD** be aware of, but which do not halt execution (e.g., "Could not determine root user email for account X").
- **Debug Stream (`Write-Debug`):** Used for logging **internal function details** that are not relevant to the end-user but are critical for diagnostics. This includes handled `catch` block errors, or fallback logic (e.g., "Failed to create generic lists; falling back to ArrayLists.").

### Suppression of Method Output

When calling .NET methods that return a value (like `System.Collections.ArrayList.Add()`), that output **MUST** be suppressed to avoid polluting the pipeline. The preferred method is to cast the entire statement to `[void]` for performance, as it is measurably faster than piping to `| Out-Null`.

```powershell
# Compliant (Preferred for performance)
[void]($listOutput.Add($objItem))

# Non-Compliant (Typically slower than casting to void)
$listOutput.Add($objItem) | Out-Null
```

### Sensitive Data in Verbose and Debug Streams

Functions **MUST NOT** emit raw PII, credentials, secrets, tokens, or sensitive identifiers via `Write-Verbose` or `Write-Debug`. Use safe alternatives: boolean presence flags, non-sensitive metadata (length, count, type name), or redacted values.

```powershell
# Non-Compliant
Write-Verbose -Message ('PrincipalKey: ' + $PrincipalKey)

# Compliant - logs whether the value is present (boolean)
Write-Verbose -Message ('PrincipalKey present: {0}' -f ($null -ne $PrincipalKey))
```

Code **MUST NOT** emit file-path components that expose these values. The same rule applies to local paths and opt-in diagnostics. For example, the temporary directory returned by `[System.IO.Path]::GetTempPath()` can include a user account name. Code **MAY** display a full path when all displayed components satisfy this rule.

For routine messages, code **SHOULD** use a verified non-sensitive root-relative label, a stable non-sensitive task identifier, a placeholder for a sensitive root such as `<UserProfile>`, or other non-sensitive metadata. Check every component that remains after shortening a path or replacing its root. Use a generic message about the operation when no suitable label is available.

Select or redact the displayed value when constructing the diagnostic. Keep the exact original path for file access and path identity. Preserve the operation's result and error classification. Use safe error context, such as the operation and a non-sensitive error category. Keep omitted data out of error records, command text, generated command lines, and their properties when including them in diagnostics. Apply required terminal or host-control escaping separately. Literal encoding and control-character escaping leave the sensitivity of the underlying value unchanged.

**Non-Compliant** when the temporary root contains an account name:

```powershell
Write-Verbose -Message ('Working folder: {0}' -f $strTemporaryRootPath)
```

**Compliant** with a work-item label already verified as non-sensitive:

```powershell
Write-Verbose -Message ('Preparing work item: {0}' -f $strNonSensitiveWorkItemLabel)
```

**Compliant** when no suitable label is available:

```powershell
Write-Debug -Message 'Preparing the temporary workspace.'
```

In both compliant cases, pass the original `$strTemporaryRootPath` to the filesystem operation. See [Prefer `-LiteralPath` Over `-Path` for Concrete Paths](#prefer--literalpath-over--path-for-concrete-paths).

### Performance-Sensitive `Write-Verbose` / `Write-Debug` in Hot Paths

**[Modern]** functions that are called per-record or inside tight loops (that is, hot paths) **SHOULD** guard `Write-Verbose` and `Write-Debug` calls that perform string formatting — such as with the `-f` operator or string concatenation — behind an appropriate preference check to avoid unconditional string allocation overhead when the stream is not enabled.

**Recommended pattern for `Write-Verbose`:**

```powershell
if ($VerbosePreference -ne 'SilentlyContinue') {
    Write-Verbose ("Processing item: {0}" -f $strCurrentItem)
}
```

**Recommended pattern for `Write-Debug`:**

```powershell
if ($DebugPreference -ne 'SilentlyContinue') {
    Write-Debug ("Processing item: {0}" -f $strCurrentItem)
}
```

> **Note:** This guard is recommended only for performance-sensitive code paths and is **NOT** required for functions that run once, or only a small number of times, per pipeline or script execution.

## Testing with Pester

Tests **MUST** use Pester **6.3.0** as the documented and validated baseline. The test host **MUST** be Windows PowerShell **5.1 with .NET Framework 4.6.2 or later**, or PowerShell **7.4 or later**. Install the stable release of Pester 6.3.0 and verify the loaded copy before running tests. A loaded prerelease or a different Pester version **MUST** cause a clear failure. Scripts under test retain their own declared runtime targets. Later baseline changes require a reviewed guide and example update. See [pester.dev](https://pester.dev/).

---

### Test File Naming and Location

- Test files **MUST** use `*.Tests.ps1` suffix
- Test files **SHOULD** be in a `tests/` directory at the repository root
- One test file per function/script **SHOULD** be created

---

### Pester 6.3.0 Syntax and Host Requirements

Tests **MUST** use Pester 6.3.0 syntax. Legacy Pester 3.x/4.x patterns **MUST NOT** be used.

| Block | Purpose |
| --- | --- |
| `BeforeAll` | One-time setup at the beginning of a `Describe` or `Context` block (e.g., dot-sourcing the function under test) |
| `BeforeEach` | Setup before each `It` block (use sparingly) |
| `AfterAll` / `AfterEach` | Teardown (cleanup resources, restore state) |
| `Describe` | Groups tests for a single function or script |
| `Context` | Groups tests for a specific scenario or condition |
| `It` | Defines an individual test case |
| `Should` | Assertion cmdlet for validating expected outcomes |

The test host **MUST** be Windows PowerShell 5.1 with .NET Framework 4.6.2 or later, or PowerShell 7.4 or later. This compatibility floor applies to the test host; it does not change the declared runtime target of the scripts under test.

Install Pester 6.3.0 with `Install-Module Pester -RequiredVersion 6.3.0 -Scope CurrentUser`. On Windows hosts affected by the documented Microsoft-to-community Pester publisher-certificate transition, use the Gallery's documented side-by-side installation with `-Force -SkipPublisherCheck -RequiredVersion 6.3.0 -Scope CurrentUser`. Limit this exception to that known transition. Do not suppress arbitrary certificate failures, remove the built-in module, or change machine-wide execution policy. Unaffected hosts need no publisher-check exception.

Before running tests, verify the installed and loaded release identities as shown in [Running Pester Tests](#running-pester-tests). Require numeric version `6.3.0` and a missing or empty `PrivateData.PSData.Prerelease` label. When Pester is absent from the session, import the selected stable manifest by path. Fail clearly if a different release is already loaded or the verified stable module cannot be loaded.

For Pester 6.3.0, each test file has its own runtime state. Put data needed during discovery in `BeforeDiscovery`; do not depend on another file's top-level discovery side effects. Null or empty `-ForEach`/`-TestCases` data fails by default. Use `AllowNullOrEmptyForEach` only for a justified test of an intentional empty case. Replace removed `Set-ItResult -Pending` uses with the intended Skip or Inconclusive result. Where relevant, `<...>` test names can contain expressions; escape literal delimiters according to the selected test-name form.

Pester 6.3.0 permits multiple `BeforeAll`, `AfterAll`, `BeforeEach`, and `AfterEach` blocks. Setup follows written registration order; teardown reverses the corresponding within-scope order. Inspect each scope with duplicate blocks and merge them unless their ordering is deliberate; deliberately retained multiple blocks require ordering checks. Pester 6.3.0 inherits `BeforeContainer` configuration; explain `#pester:no-inherit` only when an example uses that inheritance. Parallel execution remains optional and is outside this baseline.

**Pester 6.3.0 syntax:**

- Use `BeforeAll` for dot-sourcing scripts (not at the file level outside blocks)
- Discovery and Run phases are separate; code at the top level runs during discovery
- Use supported `Should` assertions such as `Should -Be`, `Should -BeExactly`, and `Should -BeNullOrEmpty`; do not use legacy Pester 3.x/4.x `Assert-*` patterns

---

### Test File Dot-Sourcing Pattern

Pester test files that dot-source scripts under test in `BeforeAll` **MUST** use the `Split-Path` + `Join-Path` two-step pattern. This pattern resolves the parent directory of the test file's directory and then builds the path to the source file:

```powershell
BeforeAll {
    $strSourcePath = Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'src'
    . (Join-Path -Path $strSourcePath -ChildPath 'FunctionName.ps1')
}
```

**Why this pattern is required:**

- Multi-segment `Join-Path` forms such as `Join-Path $PSScriptRoot '..' 'src' 'FunctionName.ps1'` rely on the `-AdditionalChildPath` parameter, which was introduced in PowerShell 6.0 and is **not available** in Windows PowerShell 5.1. Test files **MUST NOT** use this form.
- For consistency and canonical style in test files, `$PSScriptRoot`-anchored `..` path forms such as `$PSScriptRoot/../src/...` or `Join-Path -Path $PSScriptRoot -ChildPath '../src/...'` **MUST NOT** be used; use the explicit parent-resolution pattern instead.

---

### Module Identity in Tests

**[All]** A module test **SHOULD** import its intended source, build output, or installed artifact by explicit path. State which artifact the suite targets. For source and build output, use `$PSScriptRoot`, `Split-Path`, and two-argument `Join-Path` to derive paths from the documented test layout. Establish the expected artifact independently of the import candidate and the module it returns. Check the returned `PSModuleInfo` against the expected module base and file. Compare normalized absolute filesystem paths using the fixture filesystem's case rules. A directory match alone is insufficient.

When the intended artifact is a manifest, import the expected `.psd1` by path. If the suite accepts a separate import candidate, compare its normalized path with the expected manifest path before import. A manifest that loads a root `.psm1` can report that root file in `Path`. Check the manifest's declared root against the known layout and verify the loaded module's root file, GUID, and version against the expected artifact.

Prefer a fresh test process if another copy may already be loaded. In a reusable session the suite deliberately owns, remove only the conflicting module objects and account for suite-owned state. Repeat the identity checks after import. Refuse an uncontrolled conflict and preserve unrelated modules and caller-owned state. Removing module commands can leave assemblies and PowerShell class definitions loaded. Start a fresh process if the intended artifact needs different definitions. A reusable session **MUST NOT** proceed while the intended type identity remains uncertain.

When entering a module by name with `InModuleScope`, the test **MUST NOT** proceed unless exactly one compatible script or manifest module resolves to the intended artifact. Nested-module notation selects a module hierarchy and still resolves the root by name. Use internal scope for a justified private check and retain tests of exported behavior. Supply external values using `-Parameters` or `-ArgumentList` because ordinary surrounding variables do not automatically enter module scope. Verify the exported command's `Module` in the scope that calls it. Keep module state stable between setup and use, or repeat the checks at the call site.

This Pester 6.3.0 example uses a fresh, dedicated process. The test is in `tests/`. Its static fixture `source/MyModule.psd1` declares `RootModule = 'MyModule.psm1'`, `GUID = '4d44cd2a-c988-43c4-9ea3-ecf5801e7dca'`, and `ModuleVersion = '1.2.3'`. The root file is in the same directory. The fixture's export `Get-MyModuleValue` returns `source-public` and its private `Get-MyModulePrivateValue` returns `source-private`. The private result distinguishes the scope of this fixture from another copy. The comparison assumes ordinary case-insensitive Windows or case-sensitive Unix fixture directories with no links. Use the actual filesystem's case rules and account for links if the fixture permits them.

```powershell
Describe 'MyModule source artifact' {
    BeforeAll {
        $strFixtureRoot = Split-Path -Path $PSScriptRoot -Parent
        $strSourceDirectory = Join-Path -Path $strFixtureRoot -ChildPath 'source'
        $strExpectedModuleBase = (Resolve-Path -LiteralPath $strSourceDirectory -ErrorAction Stop).ProviderPath
        $strExpectedRootName = 'MyModule.psm1'
        $strExpectedRootPath = (Resolve-Path -LiteralPath (Join-Path -Path $strExpectedModuleBase -ChildPath $strExpectedRootName) -ErrorAction Stop).ProviderPath
        $strExpectedManifestPath = (Resolve-Path -LiteralPath (Join-Path -Path $strExpectedModuleBase -ChildPath 'MyModule.psd1') -ErrorAction Stop).ProviderPath
        $objPathComparison = if ([System.IO.Path]::DirectorySeparatorChar -eq '\') {
            [System.StringComparison]::OrdinalIgnoreCase
        } else {
            [System.StringComparison]::Ordinal
        }

        $hashtableExpectedManifest = Import-PowerShellDataFile -LiteralPath $strExpectedManifestPath -ErrorAction Stop
        if (-not [string]::Equals($hashtableExpectedManifest.RootModule, $strExpectedRootName, $objPathComparison)) {
            throw 'The source manifest must declare MyModule.psm1 as its root.'
        }
        $guidExpectedModule = [guid]::Empty
        $versionExpectedModule = $null
        if (-not [guid]::TryParse($hashtableExpectedManifest.GUID, [ref] $guidExpectedModule) -or
            $guidExpectedModule -eq [guid]::Empty -or
            -not [version]::TryParse($hashtableExpectedManifest.ModuleVersion, [ref] $versionExpectedModule) -or
            $versionExpectedModule -eq [version]'0.0') {
            throw 'The source manifest must declare a nonempty GUID and a nondefault module version.'
        }

        $arrConflicts = @(Get-Module -Name 'MyModule' -All -ErrorAction Stop)
        if ($arrConflicts.Count -ne 0) {
            throw 'Start this module suite in a fresh test process.'
        }
        $arrImportedModules = @(Import-Module -Name $strExpectedManifestPath -PassThru -ErrorAction Stop)
        $arrCompatibleModules = @(Get-Module -Name 'MyModule' -All -ErrorAction Stop | Where-Object { $_.ModuleType -in 'Script', 'Manifest' })
        if ($arrCompatibleModules.Count -ne 1) {
            throw 'Expected one compatible loaded MyModule copy.'
        }
        if ($arrImportedModules.Count -ne 1) {
            throw 'Expected one module object from Import-Module.'
        }
        $objUnderTest = $arrImportedModules[0]
        $objLoadedModule = $arrCompatibleModules[0]
        if (-not [object]::ReferenceEquals($objUnderTest, $objLoadedModule)) {
            throw 'The compatible loaded copy is not the returned module.'
        }
        $strLoadedRootPath = (Resolve-Path -LiteralPath $objLoadedModule.Path -ErrorAction Stop).ProviderPath
        $strLoadedModuleBase = (Resolve-Path -LiteralPath $objLoadedModule.ModuleBase -ErrorAction Stop).ProviderPath
        if (-not [string]::Equals($strLoadedRootPath, $strExpectedRootPath, $objPathComparison) -or
            -not [string]::Equals($strLoadedModuleBase, $strExpectedModuleBase, $objPathComparison)) {
            throw 'The loaded MyModule copy is not the expected source artifact.'
        }
        if ($objLoadedModule.Guid -ne $guidExpectedModule -or $objLoadedModule.Version -ne $versionExpectedModule) {
            throw 'The loaded MyModule GUID or version differs from the source manifest.'
        }
    }

    It 'Gets the source value through the exported command' {
        # Arrange
        $objExportedCommand = Get-Command -Name 'Get-MyModuleValue' -ErrorAction Stop
        if (-not [object]::ReferenceEquals($objExportedCommand.Module, $objUnderTest)) {
            throw 'The exported command is not from the intended MyModule copy.'
        }

        # Act
        $strActualValue = & $objExportedCommand

        # Assert
        $strActualValue | Should -BeExactly 'source-public'
    }

    It 'Gets the private source value with explicit test data' {
        # Arrange
        $strSuffix = 'probe'

        # Act
        $strActualValue = InModuleScope -ModuleName 'MyModule' -Parameters @{ Suffix = $strSuffix } -ScriptBlock {
            param([string] $Suffix)

            '{0}-{1}' -f (Get-MyModulePrivateValue), $Suffix
        }

        # Assert
        $strActualValue | Should -BeExactly 'source-private-probe'
    }
}
```

<!-- RATIONALE: why-module-tests-verify-the-intended-copy -->

---

### Test Structure: Arrange-Act-Assert

Tests **SHOULD** follow the **Arrange-Act-Assert (AAA)** pattern for clarity and maintainability:

1. **Arrange:** Set up test data, preconditions, and inputs
2. **Act:** Execute the function or script under test
3. **Assert:** Verify the output matches expectations

Each `It` block **SHOULD** test **one specific behavior**. Use comments to delineate the AAA sections for readability.

**Example:**

```powershell
It "Returns success code 0 when given valid input" {
    # Arrange
    $objResult = $null
    $strInput = "valid-input"

    # Act
    $intReturnCode = Get-ProcessedData -ReferenceToResult ([ref]$objResult) -InputString $strInput

    # Assert
    $intReturnCode | Should -Be 0
}
```

---

### Behavioral and Structural Assertions

**[All]** Tests **SHOULD** verify observable behavior, including returned values, documented errors and streams, intended changes to objects or files, public object shape and required mock interactions. Use order-insensitive checks for property-name sets. Correct changes to private names, helper layout or algorithms should continue to pass.

A test **MAY** inspect internal state when the requirement cannot reliably or practically be checked through behavior. It **SHOULD** explain what the observation proves and why it is needed. Keep a separate relevant behavior check. The structural assertion **SHOULD** test the required property and accept valid implementations with different names, containers or construction methods.

Establish that the subject, property and getter exist before interpreting an empty observation as success. A valid getter with a null module has no closure-module variables to inspect. Other objects, static state, arguments or other roots can still retain references. State the depth and kinds of captures inspected. An assertion about bounded captured values establishes neither whole-graph reachability nor heap size.

#### Focused Pester Examples

Set up two known, distinct input row objects and an owned result with a `Key` ScriptProperty that returns the names `alpha` and `beta` in order. The behavior test checks the result, including the documented order. Use the guide’s existing count guard before indexing.

```powershell
$objRow | Should -Not -BeNullOrEmpty
$objKeyProperty = $objRow.PSObject.Properties['Key']
$objKeyProperty | Should -Not -BeNullOrEmpty
$arrNames = @($objRow.Key)
$arrNames.Count | Should -Be 2
$arrNames[0] | Should -BeExactly 'alpha'
$arrNames[1] | Should -BeExactly 'beta'
```

In a separate test with the same setup, check the subject again so the example can run independently. A collection-time or elapsed-time assertion would depend on the host. For these fixtures, first establish during setup that the getter either has no associated module or was created with `GetNewClosure()` in the scope being tested. For the latter, compare the known row identities with values in that dynamic module. A getter defined in an ordinary shared module needs a separate observation because that module can hold the rows independently of the getter.

```powershell
$objRow | Should -Not -BeNullOrEmpty
$objKeyProperty = $objRow.PSObject.Properties['Key']
$objKeyProperty | Should -Not -BeNullOrEmpty
($objKeyProperty -is [System.Management.Automation.PSScriptProperty]) | Should -BeTrue
$objGetter = $objKeyProperty.GetterScript
$objGetter | Should -Not -BeNullOrEmpty
$arrInput.Count | Should -Be 2

$intHeldRows = 0
$objGetterModule = $objGetter.Module
if ($null -ne $objGetterModule) {
    $arrVariables = @(& $objGetterModule { Get-Variable -Scope Script })
    $arrVariables.Count | Should -BeGreaterThan 0
    foreach ($objVariable in $arrVariables) {
        $objValue = $objVariable.Value
        $arrCandidates = ,$objValue
        if ($objValue -is [System.Collections.IList]) {
            $arrCandidates = $objValue
        }
        foreach ($objCandidate in $arrCandidates) {
            foreach ($objInputRow in $arrInput) {
                if ([object]::ReferenceEquals($objCandidate, $objInputRow)) {
                    $intHeldRows++
                }
            }
        }
    }
}
$intHeldRows | Should -Be 0
```

Use scalar row objects and captured arrays or lists of those rows in the fixture. Check scalar values directly and inspect one level of elements in arrays or lists implementing `System.Collections.IList`. Add a separate, specific observation if the requirement includes a different retention path. Allow other valid getter shapes to use a justified observation that preserves the same behavior and lifetime requirement. Keep demonstrations deterministic without forcing garbage collection or claiming a universal failure frequency.

<!-- rationale-anchor: behavioral-and-structural-assertions-rationale -->

---

### Defensive Assertions Before Iteration and Indexing

When a test iterates or indexes into a collection returned by the function or script under test, the test **MUST** include defensive pre-assertions so that an empty or `$null` result produces a clear, immediate Pester failure instead of silently passing or generating a confusing runtime error.

1. **Pre-iteration non-emptiness.** Tests that iterate a collection with `foreach ($x in $collection) { ... }` **MUST** assert `$collection | Should -Not -BeNullOrEmpty` before the `foreach`. A `foreach` over `$null` or an empty collection executes zero iterations, causing all inner assertions to be silently skipped.

2. **Pre-index count assertion.** Tests that access specific indices of a returned collection (e.g., `$arrResult[0]`) **MUST** assert `$arrResult.Count | Should -Be <N>` before any indexed access when the exact count is part of the contract being tested. If exact count is not part of the contract, the test **MUST** assert a minimum-count condition that covers the highest index accessed—for example, `Should -BeGreaterThan <highest-index-accessed>` (since collections are zero-based, `$arr.Count | Should -BeGreaterThan 2` guarantees that `$arr[0]`, `$arr[1]`, and `$arr[2]` are safe to access).

3. **Pre-index non-empty on nested properties.** When a test indexes into a property of a returned element (e.g., `$arrResult[0].Principals[0]`), the test **MUST** also assert `$arrResult[0].Principals | Should -Not -BeNullOrEmpty` before the inner index.

4. **Ordering.** For a test that accesses `$arr[i].Prop[j]`, assertions **SHOULD** follow this order:
   1. `$arr | Should -Not -BeNullOrEmpty` or `$arr.Count | Should -Be <N>`
   2. `$arr[i].Prop | Should -Not -BeNullOrEmpty`
   3. Strong-type check on `$arr[i].Prop`, if applicable
   4. Assertions that verify the actual behavior under test

**Compliant** (`foreach` — assert non-emptiness before iterating):

```powershell
It "Each ClusterActions entry includes a Principals array" {
    # Assert
    $script:objResult.ClusterActions | Should -Not -BeNullOrEmpty
    foreach ($objCluster in $script:objResult.ClusterActions) {
        $objCluster.PSObject.Properties.Name | Should -Contain 'Principals'
        $objCluster.Principals | Should -Not -BeNullOrEmpty
        ($objCluster.Principals -is [string[]]) | Should -BeTrue
    }
}
```

**Non-Compliant** (`foreach` — missing non-emptiness assertion):

```powershell
# Non-Compliant: foreach over $null or an empty collection can execute zero
# iterations and leave the test without any evaluated inner assertions.
It "Each ClusterActions entry includes a Principals array" {
    # Assert
    foreach ($objCluster in $script:objResult.ClusterActions) {
        $objCluster.PSObject.Properties.Name | Should -Contain 'Principals'
    }
}
```

**Compliant** (indexed access — count and nested non-emptiness before indexing):

```powershell
# Assert
$arrResult.Count | Should -Be 1
$arrResult[0].Principals | Should -Not -BeNullOrEmpty
$arrResult[0].Principals.Count | Should -Be 2
$arrResult[0].Principals[0] | Should -Be 'userA'
$arrResult[0].Principals[1] | Should -Be 'userB'
```

**Non-Compliant** (indexed access — no count assertion before `[0]`):

```powershell
# Non-Compliant: no count assertion before [0].
# Assert
$arrResult[0].Principals.Count | Should -Be 1
$arrResult[0].Principals[0] | Should -Be 'userA'
```

---

### Checking Tests Against Deliberate Changes

**[All]** Tests for a bug fix or for code that handles outside input **SHOULD** be checked against small deliberate mistakes. Run the relevant tests on unchanged code first and record the result. They **SHOULD** pass. Record any preexisting failure separately. Count only new failures attributable to the deliberate change as detection evidence.

In an isolated copy or disposable workspace, make one wrong change at a time and rerun the relevant tests. Choose mistakes that matter to the contract. Examples include removing escaping, selecting the wrong variable, skipping a first, middle, or last item, repeating an item, reversing the result, using each row's order instead of the requested order, looking up by position instead of name, and returning the requested spelling instead of the stored spelling. Include a real end-to-end chained call when the fix affects one.

At least one test **SHOULD** fail for each behavior-breaking change. If a change produces no new attributable failure, add a test that distinguishes the incorrect behavior or explain how the change preserves the contract. Also try a meaningful correct alternative where available, such as a private-variable rename, a different container, or another implementation the contract permits. The relevant tests **SHOULD** pass for these alternatives. Disposable copies containing deliberate mistakes **MUST NOT** be committed. Keep the approved regression tests and the record of the checks.

Record which cases detect each attempted change. A case with no unique detection is a removal candidate only for that finite sample. Review its role in documented examples, boundaries, platform behavior, and error paths, including mistakes the sample omitted. Keep a case with a short reason when it protects a distinct contract or explains a named input. Remove eligible cases one at a time. After each removal, rerun the tests, verify that every previously detected behavior-breaking change still fails a test, and recheck the correct alternatives. Review any copied `-ForEach` or `-TestCases` list for the coverage its new test needs.

A test that checks whether input executes **SHOULD** assert an independent execution marker before dependent value comparisons. Establish any precondition needed to read the marker and restore its prior state even if an assertion fails. Preserve applicable [defensive assertions](#defensive-assertions-before-iteration-and-indexing) for count, non-emptiness, and property presence.

In this Pester 6.3.0 fragment, the illustrative `Get-DisplayName` is the function under test. It must return the supplied name as literal text. Run the fragment in a disposable session with `$global:objGuideMarker` absent at entry. The fragment owns that marker name and removes it in `finally`. If adapting the fragment to a session with existing state, preserve and restore that state. A literal result leaves the marker at `0` and matches the supplied name exactly. A change to the marker fails the first assertion, even if the returned text is correct.

```powershell
It 'Keeps a subexpression name as text' {
    $global:objGuideMarker = [pscustomobject]@{ Value = 0 }
    try {
        $strName = '$($global:objGuideMarker.Value = 1)'
        $strResult = Get-DisplayName -Name $strName
        $global:objGuideMarker.Value | Should -Be 0
        $strResult | Should -BeExactly $strName
    } finally {
        Remove-Variable -Name objGuideMarker -Scope Global -ErrorAction SilentlyContinue
    }
}
```

<!-- rationale-anchor: why-check-tests-against-deliberate-changes -->

---

### Asserting Successful Execution With Should -Not -Throw

When a Pester test's purpose is to assert that a call **succeeds** — that is, completes without throwing — the test **MUST** wrap the invocation in a script block and assert it with `Should -Not -Throw`. Such tests **MUST NOT** use `try { ... } catch { $objErrorRecord = $_ }` followed only by negated assertions against exception text (for example, `Should -Not -Match`) as the mechanism for proving success. Negated assertions on exception text silently pass when an unrelated exception is thrown whose message does not happen to match the negated pattern, producing a green result for fundamentally broken code.

Tests whose purpose is to assert a **specific expected failure** **MAY** inspect exception details, but follow-up assertions on the captured exception **MUST** fail when the expected exception is absent or different — for example, `Should -Throw -ExpectedMessage '<pattern>'`, or `Should -Throw -PassThru` (which returns the thrown `ErrorRecord`) or an explicit `try { ... } catch { $objErrorRecord = $_ }` to capture the exception, followed by assertions such as `Should -Match` or `Should -Be` against the captured object. A presence guard that fails when no exception was captured — specifically `$objErrorRecord | Should -Not -BeNullOrEmpty` immediately after a `try/catch` capture — **IS** permitted (and **SHOULD** be used before dereferencing `$objErrorRecord.Exception`) because it fails when `$objErrorRecord` is `$null`, which is the "expected exception absent" case. `Should -Throw` without `-PassThru` does **not** implicitly expose the thrown exception; a capture mechanism is required before any follow-up assertion. Negated assertions against exception **text** (for example, `$objErrorRecord.Exception.Message | Should -Not -Match '<pattern>'`) **MUST NOT** be used as the sole mechanism for validating either success or expected failure, because any exception whose message does not match the negated pattern — including an unrelated exception — will silently satisfy the assertion.

**Compliant** (success assertion — `Should -Not -Throw` fails on any exception):

```powershell
It "Completes without throwing for valid input" {
    # Arrange
    $strInput = 'valid-data'

    # Act / Assert
    { Convert-StringToObject -StringToConvert $strInput } | Should -Not -Throw
}
```

**Non-Compliant** (success assertion — `try/catch` plus negated message assertion can pass on an unrelated failure):

```powershell
# Non-Compliant: if the function throws for an unrelated reason whose message
# does not contain 'invalid', the negated -Not -Match assertion still passes
# and the test reports success even though the call failed.
It "Completes without throwing for valid input" {
    # Arrange
    $strInput = 'valid-data'
    $objErrorRecord = $null

    # Act
    try {
        Convert-StringToObject -StringToConvert $strInput
    } catch {
        $objErrorRecord = $_
    }

    # Assert
    $objErrorRecord.Exception.Message | Should -Not -Match 'invalid'
}
```

**Compliant** (expected-failure assertion — capture with `-PassThru` and assert positively):

```powershell
It "Throws a specific error for invalid input" {
    # Arrange
    $strInput = 'bad-data'

    # Act
    $objErrorRecord = { Convert-StringToObject -StringToConvert $strInput } |
        Should -Throw -PassThru

    # Assert
    $objErrorRecord | Should -Not -BeNullOrEmpty -ErrorAction Stop
    $objErrorRecord.Exception.Message | Should -Match 'invalid'
}
```

**Compliant** (expected-failure assertion — capture with `try/catch` and assert positively):

```powershell
It "Throws a specific error for invalid input" {
    # Arrange
    $strInput = 'bad-data'
    $objErrorRecord = $null

    # Act
    try {
        Convert-StringToObject -StringToConvert $strInput
    } catch {
        $objErrorRecord = $_
    }

    # Assert — positive assertion fails when $objErrorRecord is $null (no exception thrown)
    $objErrorRecord | Should -Not -BeNullOrEmpty
    $objErrorRecord.Exception.Message | Should -Match 'invalid'
}
```

---

### Testing Return Code Conventions

For functions and scripts that use explicit integer status codes, tests **MUST** verify the return code conventions documented in [Return Semantics: Explicit Status Codes](#return-semantics-explicit-status-codes).

> **Note for functions and scripts that return objects:** If a function or script returns `[pscustomobject]` or other structured data instead of integer status codes, this section does not apply. For such cases, output contract verification — including edge cases such as `$null` returns — SHOULD be covered by Pester tests in accordance with [Testing with Pester](#testing-with-pester), where applicable.

#### Functions Returning Integer Status Codes

For functions that return integer status codes (`0` = success, `1-5` = partial success, `-1` = failure), tests **MUST** cover:

| Return Code | Test Requirement |
| --- | --- |
| `0` | At least one test verifying success case |
| `1-5` | At least one test for partial success cases (if applicable to the function) |
| `-1` | At least one test verifying failure case |

Additionally, if the function uses `[ref]` parameters for output:

- Tests **MUST** verify the reference parameter is populated correctly on success
- Tests **MUST** verify the reference parameter state on failure (typically `$null` or unchanged)

**Example for Integer Status Code Function:**

```powershell
Describe "Convert-StringToObject" {
    BeforeAll {
        $strSourcePath = Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'src'
        . (Join-Path -Path $strSourcePath -ChildPath 'Convert-StringToObject.ps1')
    }

    Context "When given valid input" {
        It "Returns 0 for success" {
            # Arrange
            $objResult = $null
            $strInput = "valid-data"

            # Act
            $intReturnCode = Convert-StringToObject -ReferenceToResult ([ref]$objResult) -StringToConvert $strInput

            # Assert
            $intReturnCode | Should -Be 0
        }

        It "Populates the reference parameter with the converted object" {
            # Arrange
            $objResult = $null
            $strInput = "valid-data"

            # Act
            [void](Convert-StringToObject -ReferenceToResult ([ref]$objResult) -StringToConvert $strInput)

            # Assert
            $objResult | Should -Not -BeNullOrEmpty
        }
    }

    Context "When given invalid input" {
        It "Returns -1 for failure" {
            # Arrange
            $objResult = $null
            $strInput = ""

            # Act
            $intReturnCode = Convert-StringToObject -ReferenceToResult ([ref]$objResult) -StringToConvert $strInput

            # Assert
            $intReturnCode | Should -Be -1
        }
    }
}
```

#### `Test-*` Functions Returning Boolean

For `Test-*` functions that return Boolean values (as documented in the exception for `Test-*` functions), tests **MUST** verify:

- A case that returns `$true`
- A case that returns `$false`

**Example for Boolean Test Function:**

```powershell
Describe "Test-PathExists" {
    BeforeAll {
        $strSourcePath = Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'src'
        . (Join-Path -Path $strSourcePath -ChildPath 'Test-PathExists.ps1')
    }

    Context "When the path exists" {
        It "Returns true" {
            # Arrange
            $strPath = $env:TEMP  # Known to exist

            # Act
            $boolResult = Test-PathExists -Path $strPath

            # Assert
            $boolResult | Should -BeTrue
        }
    }

    Context "When the path does not exist" {
        It "Returns false" {
            # Arrange
            $strPath = "C:\NonExistent\Path\That\Does\Not\Exist"

            # Act
            $boolResult = Test-PathExists -Path $strPath

            # Assert
            $boolResult | Should -BeFalse
        }
    }
}
```

---

### Testing Property Names on PSCustomObject

When testing that a `[pscustomobject]` contains the expected property names, assertions **MUST** use an **order-insensitive** comparison. Although `PSObject.Properties.Name` preserves declaration order in practice for objects created via the `[pscustomobject]` type accelerator with a hashtable literal, this ordering is not a documented guarantee. Tests **SHOULD NOT** rely on property ordering because:

1. Future refactors might change the property declaration order.
2. Objects constructed via `Add-Member` or other mechanisms may not preserve insertion order.
3. Order-insensitive tests are more resilient and communicate intent more clearly.

**Per-property containment** (preferred when property count is small):

```powershell
$objResult.PSObject.Properties.Name | Should -Contain 'Key'
$objResult.PSObject.Properties.Name | Should -Contain 'Type'
$objResult.PSObject.Properties.Name | Should -HaveCount 2
```

**Sorted array comparison** (acceptable alternative — the expected array must be in sorted order to match the `Sort-Object` output):

```powershell
($objResult.PSObject.Properties.Name | Sort-Object) |
    Should -Be @('Key', 'Type')
```

**Non-Compliant** (order-sensitive — fragile):

```powershell
# Non-Compliant
$objResult.PSObject.Properties.Name | Should -Be @('Key', 'Type')
```

---

### Testing Strongly-Typed Array Properties

When asserting that a property on a returned object is a non-empty, strongly-typed array, tests **MUST** follow these rules:

1. **Non-emptiness first.** Tests **MUST** use `Should -Not -BeNullOrEmpty` before any `.Count`-based assertion. This produces a clear failure message when the property is `$null` or empty, rather than a confusing "expected greater than 0" when the property is `$null`.

2. **Strongly-typed assertion.** When production code explicitly casts an output property to a strongly-typed array (e.g., `[string[]]`), tests **MUST** assert that exact array type using the `-is` operator wrapped in `Should -BeTrue`:

   ```powershell
   ($obj.Prop -is [string[]]) | Should -BeTrue
   ```

   Tests **MUST NOT** use a disjunction that also permits `[object[]]`, because that masks regressions when the intended production cast is accidentally removed.

3. **Avoid `Should -BeOfType [string[]]` for array types.** Tests **SHOULD NOT** use `$x | Should -BeOfType [string[]]` to assert array type, because the pipeline unrolls the array before Pester evaluates the type. Prefer the `-is [string[]]` pattern.

4. **Ordering.** When combined with a property-name check, the recommended assertion order **SHOULD** be: property name first, then non-empty assertion, then strongly-typed assertion.

**Compliant** (preferred pattern):

```powershell
$script:objResult.ClusterActions | Should -Not -BeNullOrEmpty
foreach ($objCluster in $script:objResult.ClusterActions) {
    $objCluster.PSObject.Properties.Name | Should -Contain 'Principals'
    $objCluster.Principals | Should -Not -BeNullOrEmpty
    ($objCluster.Principals -is [string[]]) | Should -BeTrue
}
```

**Non-Compliant** (too permissive):

```powershell
# Non-Compliant: [object[]] disjunction masks regressions in the
# production strongly-typed cast.
(($objCluster.Principals -is [string[]]) -or ($objCluster.Principals -is [object[]])) |
    Should -BeTrue

# Non-Compliant: .Count on a potentially-null value is asserted before
# proving the property is non-empty.
$objCluster.Principals.Count | Should -BeGreaterThan 0
```

**Non-Compliant** (pipeline unrolling):

```powershell
# Non-Compliant: the array is unrolled before Pester evaluates the type assertion.
$objCluster.Principals | Should -BeOfType [string[]]
```

---

### Mocking External Dependencies

Use Pester's `Mock` command to isolate the function under test from external dependencies. In this example, `ConvertFrom-ExternalData` is the function under test and `Get-ExternalData` is its dependency.

```powershell
Context "When external service is unavailable" {
    BeforeAll {
        Mock Get-ExternalData { throw "Connection failed" }
    }

    It "Returns failure code -1 and does not throw" {
        # Arrange
        $objResult = $null

        # Act
        $intReturnCode = ConvertFrom-ExternalData -ReferenceToResult ([ref]$objResult)

        # Assert
        $intReturnCode | Should -Be -1
    }
}
```

**Mocking Guidelines:**

- Mock cmdlets and external commands that introduce dependencies (network, file system, cloud services)
- Mock at the narrowest scope possible (prefer `Context`-level mocks over `Describe`-level)
- Invocation verification is optional when appropriate. When tests verify a mock invocation, they **MUST** use `Should -Invoke` (with `-ParameterFilter`, `-Times`, `-Exactly`, or `-Scope` as needed) or `Should -InvokeVerifiable`. Put the assertion in an `It` block or an applicable runtime teardown block. `Assert-MockCalled` and `Assert-VerifiableMock` **MUST NOT** be used.
- `Should -Invoke -Times <N>` without `-Exactly` checks for at least N calls when N is greater than zero. `-Times 0` means exactly zero calls. Use `-Exactly` when the exact count is part of the contract.
- A parameter-filtered mock that does not match a call does not automatically invoke the original command. Add a default mock only when fallback is intended; cache the real command before mocking if that fallback invokes it.

**Matching filtered mock and verification:**

```powershell
Mock Get-Item { [pscustomobject]@{ Name = 'synthetic' } } -ParameterFilter {
    $LiteralPath -eq 'synthetic'
}
Get-Item -LiteralPath 'synthetic' | Should -Not -BeNullOrEmpty
Should -Invoke Get-Item -Times 1 -Exactly -ParameterFilter {
    $LiteralPath -eq 'synthetic'
}
```

**Unmatched call and intentional default fallback:**

```powershell
Describe 'Get-Item mock fallback' {
    BeforeAll {
        $strFixturePath = Join-Path -Path $TestDrive -ChildPath 'fixture.txt'
        Set-Content -LiteralPath $strFixturePath -Value 'fixture' -ErrorAction Stop
    }

    It 'Fails an unmatched call even when the target file exists' {
        Mock Get-Item { [pscustomobject]@{ Name = 'synthetic' } } -ParameterFilter {
            $LiteralPath -eq 'synthetic'
        }

        { Get-Item -LiteralPath $strFixturePath } | Should -Throw -ExpectedMessage '*[Nn]o mock*'
        Should -Invoke Get-Item -Times 0 -ParameterFilter { $LiteralPath -eq 'synthetic' }
    }

    It 'Uses the default mock only when the filter does not match' {
        $objGetItemCommand = Get-Command -Name Microsoft.PowerShell.Management\Get-Item -ErrorAction Stop
        Mock Get-Item { & $objGetItemCommand -LiteralPath $LiteralPath }
        Mock Get-Item { [pscustomobject]@{ Name = 'synthetic' } } -ParameterFilter {
            $LiteralPath -eq 'synthetic'
        }

        (Get-Item -LiteralPath $strFixturePath).Name | Should -BeExactly 'fixture.txt'
        (Get-Item -LiteralPath 'synthetic').Name | Should -BeExactly 'synthetic'
        Should -Invoke Get-Item -Times 2 -Exactly
    }
}
```

**Verifiable mock alternative:**

```powershell
Describe 'Item-name lookup' {
    BeforeAll {
        function Get-ItemName {
            (Get-Item -LiteralPath 'synthetic').Name
        }
    }

    It 'Calls the required dependency' {
        Mock Get-Item { [pscustomobject]@{ Name = 'synthetic' } } -Verifiable
        Get-ItemName | Should -BeExactly 'synthetic'
        Should -InvokeVerifiable
    }
}
```

---

### Asserting Query and Command Strings Sent to Mocks

Apply this guidance when code under test composes a string that an external system parses or validates, then sends that string to a mocked command. Examples include KQL, SQL, an OData `$filter`, an HTTP or JSON request body, and a native command line.

At least one test **SHOULD** assert the emitted string's contract. Tests **SHOULD** cover each code path that changes the emitted structure, such as terminal and non-terminal pages or chunks. A shared assertion about one common clause does not establish branch-specific structure.

Contract assertions **MUST** include at least one positive assertion that a required structural element is present. When a known-invalid construct has caused a defect, tests **SHOULD** also assert that it is absent. Negated checks **MUST NOT** be the only contract assertion; they can pass when required elements are missing.

Patterns **SHOULD** target structural elements and tolerate insignificant whitespace. Tests **SHOULD NOT** compare the whole string for equality unless exact text is the contract. Where the target language is case-sensitive, such as KQL, positive checks **SHOULD** be case-sensitive; use `Should -MatchExactly` or `-cmatch` in a filter.

Tests **SHOULD** use either capture of each emitted string in a `$script:`-scoped `System.Collections.Generic.List[string]` initialized in the same `It` block or `BeforeEach`, or a pair of `Should -Invoke` assertions with the same `-Times <N> -Exactly`: one unfiltered total and one `-ParameterFilter` count that accepts only valid strings. A filtered count alone ignores invalid extra calls. Use capture when several assertions need distinct failure messages. Initialize and use the same script-qualified collection for capture and assertions; an unqualified variable can resolve to a same-named caller-local variable.

Before iterating captured strings, tests **MUST** assert that the capture list is not empty. Tests **SHOULD** also assert the exact count before examining values when the call count is part of the contract. This applies to a mock's capture list; [Defensive Assertions Before Iteration and Indexing](#defensive-assertions-before-iteration-and-indexing) continues to govern returned collections.

The compliant examples use two example-only commands. `Get-AuditSummary` accepts a `-ReferenceToResult` argument of type `[ref]` and returns an integer status. `Invoke-LogQuery` accepts a `-Query` argument of type `[string]` and returns an object with a `Results` property.

For both examples, `Get-AuditSummary` emits a query that starts with this source and pipeline stage.

```kusto
AuditEvents
| summarize arg_min(TimeGenerated, *) by AccountId
```

The pattern `\A\s*AuditEvents\s*\|\s*summarize\s+arg_min\s*\(\s*TimeGenerated\s*,\s*\*\s*\)\s+by\s+AccountId(?=\s*(?:\||\z))` anchors the check at the start of the query. It checks the complete first stage, allows whitespace in the positions shown, and permits later pipeline stages. The examples also disallow the text `min_TimeGenerated` in this fixture.

**Compliant: capture each emitted string:**

```powershell
It 'Emits the required summarize stage and omits the disallowed text' {
    # Arrange
    $objResult = $null
    $script:listCapturedQuery = New-Object -TypeName System.Collections.Generic.List[string]
    Mock Invoke-LogQuery {
        [void]($script:listCapturedQuery.Add([string]$Query))
        [pscustomobject]@{ Results = @() }
    }

    # Act
    $intReturnCode = Get-AuditSummary -ReferenceToResult ([ref]$objResult)

    # Assert
    $intReturnCode | Should -Be 0
    $script:listCapturedQuery | Should -Not -BeNullOrEmpty
    $script:listCapturedQuery.Count | Should -Be 1
    foreach ($strCapturedQuery in $script:listCapturedQuery) {
        $strCapturedQuery | Should -MatchExactly '\A\s*AuditEvents\s*\|\s*summarize\s+arg_min\s*\(\s*TimeGenerated\s*,\s*\*\s*\)\s+by\s+AccountId(?=\s*(?:\||\z))'
        $strCapturedQuery | Should -Not -Match 'min_TimeGenerated'
    }
}
```

**Compliant: assert total and filtered valid-call counts:**

```powershell
Should -Invoke Invoke-LogQuery -Times 1 -Exactly
Should -Invoke Invoke-LogQuery -Times 1 -Exactly -ParameterFilter {
    $Query -cmatch '\A\s*AuditEvents\s*\|\s*summarize\s+arg_min\s*\(\s*TimeGenerated\s*,\s*\*\s*\)\s+by\s+AccountId(?=\s*(?:\||\z))' -and $Query -notmatch 'min_TimeGenerated'
}
```

**Non-Compliant: only a negated contract check:**

```powershell
# Non-Compliant: the only contract check is negated. It passes when the
# query is truncated or is missing the required summarize step.
$script:listCapturedQuery | Should -Not -BeNullOrEmpty
foreach ($strCapturedQuery in $script:listCapturedQuery) {
    $strCapturedQuery | Should -Not -Match 'min_TimeGenerated'
}
```

---

### PSScriptAnalyzer CI Diagnostic Output

When a PSScriptAnalyzer CI integration emits host-native diagnostics in addition to or instead of plain analyzer output, it **MUST** use the command format for the active CI host. GitHub Actions annotations **MUST** use GitHub Actions workflow commands such as `::warning file=...,line=...::...` or `::error file=...,line=...::...`. Azure Pipelines issues **MUST** use Azure Pipelines logging commands such as `##vso[task.logissue type=warning;sourcepath=...;linenumber=...]...` or `##vso[task.logissue type=error;sourcepath=...;linenumber=...]...`. These command syntaxes **MUST NOT** be interchanged.

When a command string includes dynamic values such as file paths, line numbers, rule names, messages, or titles, those values **MUST** be formatted, escaped, or encoded according to the active host's command syntax before they are written to the log. File paths **SHOULD** be emitted in the form the active host expects so that diagnostics resolve to the correct file.

When a PSScriptAnalyzer integration writes a plain diagnostic to a CI log, it **MUST** keep each dynamic value on one physical log line, encode every number sign in the displayed value, and put fixed, non-whitespace diagnostic text before each dynamic value on that line. For example, double each literal backslash before writing each number sign as `\x23`. Apply these requirements to plain diagnostics alongside native annotations and to plain fallback output. Preserve the original diagnostic record, the exact path used for file access, and the existing severity and exit behavior.

Host-neutral, local, and interactive runs **SHOULD** use plain diagnostic output unless the active CI host is explicitly known. If host detection is ambiguous, missing, or contradictory, the integration **MUST** use plain diagnostic output and **MUST NOT** emit host-native diagnostic commands. When the fallback is written to a CI log, it **MUST** meet the plain diagnostic requirements above and be safe for both GitHub Actions and Azure Pipelines.

---

### PSScriptAnalyzer Severity Filters and Parse Errors

Apply these guide rules whenever their conditions are met, regardless of the PSScriptAnalyzer version in use. The explanations beside the examples describe analyzer behavior in versions 1.24.0 and 1.25.0.

- A settings file or command that feeds a CI gate and filters by severity **MUST** name `ParseError`, unless the gate parses each input separately and fails on parse errors.
- The repository **SHOULD** have a test that reads the committed settings and fails when the `Severity` filter leaves out `ParseError`.

Verify which diagnostics or independent failure signals make the actual gate fail. The example explanations assume the displayed effective severity selection.

**Compliant:**

```powershell
Severity = @('Error', 'Warning', 'ParseError')
```

**Non-Compliant** (if this is the effective severity selection, relevant `ParseError` diagnostics are omitted; a gate can miss the parse failure when no other counted diagnostic or independent failure signal remains):

```powershell
Severity = @('Error', 'Warning')
```

Settings cannot change a built-in rule's fixed severity. Inspect the actual rule metadata and configuration.

- Every rule that a settings file enables or configures **MUST** have a severity that the `Severity` filter names, unless the settings file has no `Severity` filter. This requirement applies to every actual analyzer settings file, including generated and uncommitted files. An entry in `Rules` configures the named rule even when it sets `Enable = $false`.
- The repository **SHOULD** have a test that reads the committed settings, gets the severity of each rule the settings file enables or configures with `Get-ScriptAnalyzerRule`, and fails when the filter leaves out that severity. Check the actual gate separately.

**Compliant enabled-rule example:**

```powershell
Severity = @('Error', 'Warning', 'Information', 'ParseError')
Rules = @{
    PSProvideCommentHelp = @{ Enable = $true }
}
```

**Non-compliant enabled-rule example** (`PSProvideCommentHelp` has `Information` severity; with no other severity input adding `Information`, the effective filter excludes it from built-in script-rule execution):

```powershell
Severity = @('Error', 'Warning', 'ParseError')
Rules = @{
    PSProvideCommentHelp = @{ Enable = $true }
}
```

Keep each settings file consistent even when a command-line severity value makes the rule eligible.

<!-- rationale-anchor: rationale-for-psscriptanalyzer-severity-filters -->

---

### Running Pester Tests

Before running tests, require stable Pester 6.3.0 and verify that the loaded module matches an installed stable copy.

```powershell
$objTestStablePester = {
    param([System.Management.Automation.PSModuleInfo]$PesterModule)
    if ($PesterModule.Version -ne [version]'6.3.0') {
        return $false
    }
    $objPrivateData = $PesterModule.PrivateData
    if ($null -eq $objPrivateData) {
        return $true
    }
    if ($objPrivateData -isnot [System.Collections.IDictionary]) {
        return $false
    }
    $objGalleryData = $objPrivateData['PSData']
    if ($null -eq $objGalleryData) {
        return $true
    }
    if ($objGalleryData -isnot [System.Collections.IDictionary]) {
        return $false
    }
    $objPrerelease = $objGalleryData['Prerelease']
    return ($null -eq $objPrerelease -or ($objPrerelease -is [string] -and $objPrerelease.Length -eq 0))
}

$arrLoadedPesterModules = @(Get-Module -Name Pester)
$boolPesterWasLoaded = $arrLoadedPesterModules.Count -gt 0
$objConflictingPester = $arrLoadedPesterModules |
    Where-Object { -not (& $objTestStablePester $_) } |
    Select-Object -First 1
if ($null -ne $objConflictingPester) {
    throw (
        'Stable Pester 6.3.0 is required. The loaded copy reports {0} and does not match.' -f
        $objConflictingPester.Version
    )
}

$arrInstalledPesterModules = @(
    Get-Module -Name Pester -ListAvailable |
        Where-Object { & $objTestStablePester $_ }
)
if ($arrInstalledPesterModules.Count -eq 0) {
    throw 'No installed Pester module has the stable 6.3.0 release identity.'
}

if (-not $boolPesterWasLoaded) {
    Import-Module -Name $arrInstalledPesterModules[0].Path -RequiredVersion 6.3.0 -ErrorAction Stop
}
$arrLoadedPesterModules = @(Get-Module -Name Pester)
if ($arrLoadedPesterModules.Count -ne 1 -or -not (& $objTestStablePester $arrLoadedPesterModules[0])) {
    throw 'Expected exactly one loaded module with the stable Pester 6.3.0 release identity.'
}
$objLoadedPester = $arrLoadedPesterModules[0]
$objInstalledPester = $arrInstalledPesterModules |
    Where-Object {
        $_.Guid -eq $objLoadedPester.Guid -and
        [string]::Equals($_.ModuleBase, $objLoadedPester.ModuleBase, [System.StringComparison]::Ordinal)
    } |
    Select-Object -First 1
if ($null -eq $objInstalledPester) {
    throw 'The loaded Pester did not match an installed stable Pester 6.3.0 module.'
}
if ($boolPesterWasLoaded) {
    Import-Module -ModuleInfo $objLoadedPester -ErrorAction Stop
}

Invoke-Pester -Path tests/ -Output Detailed
```

CI discovery **MUST** stay within the project-owned `tests/` tree or documented test root. It **MUST NOT** scan from the repository root or collect starter, sample, template, vendored, dependency, or version-control tests. Keep one editable root that names a relative subdirectory of the trusted checkout. Validate its directory components before discovery. Discover the explicit owned file list once. Use that same list to decide whether to skip and to create one file-backed `Run.Container` entry per file. Give each container the original FileSystem `FileInfo` so Pester uses the file's original location and identity.

Include hidden owned test files in the discovery list. Match the complete `.Tests.ps1` suffix with case-sensitive ordinal comparison on each supported host. Exclude dependency and version-control directories by exact segment names such as `node_modules`, `.git`, `.svn`, and `.hg` before entering them. Match directory names with ordinal case-insensitive comparison on Windows and ordinal comparison on Unix. If the selected root contains other unowned trees, configure exact directory exclusions for those trees too. Build the walk paths from the original listed directory names. On Windows, apply the [component checks](#path-and-scope-handling) to configured components and eligible listed names before reusing them, including when a reserved stem has an extension. This example limits a Windows root component to 255 UTF-16 code units. Confirm provider-reported root absence with a filesystem attribute query. In this example, a POSIX root may skip only if every component after the missing directory fits within 255 UTF-8 bytes. Require ordinary directories and regular test files in the owned tree. Treat reparse-point directories and matching test entries with unsupported or unavailable file types as configuration failures. A valid root that is absent or an owned file list that is empty **MAY** skip. An existing non-directory root, read or enumeration error, invalid configuration, discovery failure, or test failure **MUST** fail. Use terminating errors and a supported result-to-exit path so CI receives a nonzero failure. `Run.Exit = $true` is one supported design. A checked result-to-exit path is also acceptable. Interactive examples **SHOULD NOT** end the user's shell to report a test failure.

For Pester 6.3.0, clear `Run.Path` and `Run.ScriptBlock` and keep `Run.Parallel` false in this configuration. This lets Pester run the exact file containers, including hidden files, without another path discovery pass.

Set `Run.RepoRoot` deliberately when coverage paths depend on it. Preserve supported `NUnitXml` test-result output and the supported coverage formats used by coverage examples. When counting tests in an `NUnitXml` report, include test cases inside nested suites. Do not add a coverage requirement to unrelated examples.

**Compliant** (single env-var-driven test root for discovery and execution):

```yaml
- name: Run Pester tests
  shell: pwsh
  env:
    PESTER_TEST_ROOT: tests
  run: |
    $objTestStablePester = {
        param([System.Management.Automation.PSModuleInfo]$PesterModule)
        if ($PesterModule.Version -ne [version]'6.3.0') {
            return $false
        }
        $objPrivateData = $PesterModule.PrivateData
        if ($null -eq $objPrivateData) {
            return $true
        }
        if ($objPrivateData -isnot [System.Collections.IDictionary]) {
            return $false
        }
        $objGalleryData = $objPrivateData['PSData']
        if ($null -eq $objGalleryData) {
            return $true
        }
        if ($objGalleryData -isnot [System.Collections.IDictionary]) {
            return $false
        }
        $objPrerelease = $objGalleryData['Prerelease']
        return ($null -eq $objPrerelease -or ($objPrerelease -is [string] -and $objPrerelease.Length -eq 0))
    }

    $arrLoadedPesterModules = @(Get-Module -Name Pester)
    $boolPesterWasLoaded = $arrLoadedPesterModules.Count -gt 0
    $objConflictingPester = $arrLoadedPesterModules |
        Where-Object { -not (& $objTestStablePester $_) } |
        Select-Object -First 1
    if ($null -ne $objConflictingPester) {
        throw (
            'Stable Pester 6.3.0 is required. The loaded copy reports {0} and does not match.' -f
            $objConflictingPester.Version
        )
    }

    $arrInstalledPesterModules = @(
        Get-Module -Name Pester -ListAvailable |
            Where-Object { & $objTestStablePester $_ }
    )
    if ($arrInstalledPesterModules.Count -eq 0) {
        throw 'No installed Pester module has the stable 6.3.0 release identity.'
    }

    if (-not $boolPesterWasLoaded) {
        Import-Module -Name $arrInstalledPesterModules[0].Path -RequiredVersion 6.3.0 -ErrorAction Stop
    }
    $arrLoadedPesterModules = @(Get-Module -Name Pester)
    if ($arrLoadedPesterModules.Count -ne 1 -or -not (& $objTestStablePester $arrLoadedPesterModules[0])) {
        throw 'Expected exactly one loaded module with the stable Pester 6.3.0 release identity.'
    }
    $objLoadedPester = $arrLoadedPesterModules[0]
    $objInstalledPester = $arrInstalledPesterModules |
        Where-Object {
            $_.Guid -eq $objLoadedPester.Guid -and
            [string]::Equals($_.ModuleBase, $objLoadedPester.ModuleBase, [System.StringComparison]::Ordinal)
        } |
        Select-Object -First 1
    if ($null -eq $objInstalledPester) {
        throw 'The loaded Pester did not match an installed stable Pester 6.3.0 module.'
    }
    if ($boolPesterWasLoaded) {
        Import-Module -ModuleInfo $objLoadedPester -ErrorAction Stop
    }

    $strConfiguredRoot = $env:PESTER_TEST_ROOT
    $boolWindowsPath = [System.IO.Path]::DirectorySeparatorChar -eq '\'
    if ([string]::IsNullOrWhiteSpace($strConfiguredRoot) -or
        [System.IO.Path]::IsPathRooted($strConfiguredRoot) -or
        (-not $boolWindowsPath -and $strConfiguredRoot.Contains('\'))) {
        throw 'PESTER_TEST_ROOT must name a relative checkout subdirectory.'
    }

    $objDirectoryNameComparer = if ($boolWindowsPath) {
        [System.StringComparer]::OrdinalIgnoreCase
    } else {
        [System.StringComparer]::Ordinal
    }
    $objExcludedDirectoryNames = New-Object -TypeName 'System.Collections.Generic.HashSet[string]' -ArgumentList $objDirectoryNameComparer
    foreach ($strExcludedDirectoryName in @('.', '..', 'node_modules', '.git', '.svn', '.hg')) {
        [void]$objExcludedDirectoryNames.Add($strExcludedDirectoryName)
    }
    $objWindowsDeviceNames = New-Object -TypeName 'System.Collections.Generic.HashSet[string]' -ArgumentList $objDirectoryNameComparer
    if ($boolWindowsPath) {
        foreach ($strDeviceName in @('CON', 'PRN', 'AUX', 'NUL')) {
            [void]$objWindowsDeviceNames.Add($strDeviceName)
        }
        $arrDeviceDigits = @('1', '2', '3', '4', '5', '6', '7', '8', '9', [char]0x00B9, [char]0x00B2, [char]0x00B3)
        foreach ($objDeviceDigit in $arrDeviceDigits) {
            [void]$objWindowsDeviceNames.Add(('COM{0}' -f $objDeviceDigit))
            [void]$objWindowsDeviceNames.Add(('LPT{0}' -f $objDeviceDigit))
        }
    }

    $arrRootSegments = $strConfiguredRoot -split '[\\/]'
    $arrInvalidNameChars = [System.IO.Path]::GetInvalidFileNameChars()
    $objGetWindowsNameProblem = {
        param([string]$strName)

        if ($strName.IndexOfAny($arrInvalidNameChars) -ge 0 -or $strName -cmatch '\p{Cc}|[ .]\z') {
            return 'InvalidComponent'
        }
        $strDeviceStem = ($strName -split '\.', 2)[0]
        if ($objWindowsDeviceNames.Contains($strDeviceStem)) {
            return 'ReservedDevice'
        }
        return $null
    }

    foreach ($strRootSegment in $arrRootSegments) {
        $strWindowsNameProblem = if ($boolWindowsPath) {
            & $objGetWindowsNameProblem -strName $strRootSegment
        } else {
            $null
        }
        if ([string]::IsNullOrWhiteSpace($strRootSegment) -or $objExcludedDirectoryNames.Contains($strRootSegment) -or
            $strWindowsNameProblem -ceq 'InvalidComponent' -or
            (-not $boolWindowsPath -and $strRootSegment.IndexOfAny($arrInvalidNameChars) -ge 0)) {
            throw 'PESTER_TEST_ROOT contains an invalid directory component.'
        }
        if ($boolWindowsPath) {
            if ($strRootSegment.Length -gt 255) {
                throw 'PESTER_TEST_ROOT contains a component that exceeds the example Windows name limit.'
            }
            if ($strWindowsNameProblem -ceq 'ReservedDevice') {
                throw 'PESTER_TEST_ROOT contains a reserved Windows device name.'
            }
        }
    }

    $objCheckoutDirectory = Get-Item -LiteralPath $env:GITHUB_WORKSPACE -Force -ErrorAction Stop
    $objLinkAttribute = [System.IO.FileAttributes]::ReparsePoint
    if ($objCheckoutDirectory -isnot [System.IO.DirectoryInfo] -or ($objCheckoutDirectory.Attributes -band $objLinkAttribute)) {
        throw 'The checkout workspace must be an ordinary filesystem directory.'
    }
    $strCheckoutPath = $objCheckoutDirectory.FullName
    $strRelativeTestRoot = ''
    for ($intRootIndex = 0; $intRootIndex -lt $arrRootSegments.Count; $intRootIndex++) {
        $strRootSegment = $arrRootSegments[$intRootIndex]
        $strParentDirectory = [System.IO.Path]::Combine($strCheckoutPath, $strRelativeTestRoot)
        $strNextDirectory = Join-Path -Path $strParentDirectory -ChildPath $strRootSegment
        try {
            $null = Get-Item -LiteralPath $strNextDirectory -Force -ErrorAction Stop
        } catch [System.Management.Automation.ItemNotFoundException] {
            try {
                [void][System.IO.File]::GetAttributes($strNextDirectory)
            } catch [System.IO.FileNotFoundException], [System.IO.DirectoryNotFoundException] {
                if (-not $boolWindowsPath) {
                    for ($intSuffixIndex = $intRootIndex + 1; $intSuffixIndex -lt $arrRootSegments.Count; $intSuffixIndex++) {
                        if ([System.Text.Encoding]::UTF8.GetByteCount($arrRootSegments[$intSuffixIndex]) -gt 255) {
                            throw 'PESTER_TEST_ROOT contains a component that exceeds the example POSIX skip limit.'
                        }
                    }
                }
                Write-Output ("No Pester test root exists at '{0}'." -f $strNextDirectory)
                exit 0
            } catch {
                throw
            }
            throw ("The provider did not find the existing test root component '{0}'." -f $strNextDirectory)
        }
        $arrListedRootEntries = @(
            Get-ChildItem -LiteralPath $strParentDirectory -Force -ErrorAction Stop |
                Where-Object { $objDirectoryNameComparer.Equals($_.Name, $strRootSegment) }
        )
        if ($arrListedRootEntries.Count -ne 1 -or $objExcludedDirectoryNames.Contains($arrListedRootEntries[0].Name)) {
            throw ("The test root component must match one allowed listed name: '{0}'." -f $strNextDirectory)
        }
        $objListedDirectory = $arrListedRootEntries[0]
        if ($boolWindowsPath -and $null -ne (& $objGetWindowsNameProblem -strName $objListedDirectory.Name)) {
            throw ("Unsafe Windows name in the listed Pester test root: '{0}'." -f $objListedDirectory.Name)
        }
        if ($objListedDirectory -isnot [System.IO.DirectoryInfo] -or ($objListedDirectory.Attributes -band $objLinkAttribute)) {
            throw ("The test root component is not an ordinary directory: '{0}'." -f $strNextDirectory)
        }
        $strRelativeTestRoot = [System.IO.Path]::Combine($strRelativeTestRoot, $objListedDirectory.Name)
    }

    $objDirectoryPaths = New-Object -TypeName 'System.Collections.Generic.Stack[string]'
    $objDirectoryPaths.Push($strRelativeTestRoot)
    $arrPesterTestFiles = @(
        while ($objDirectoryPaths.Count -gt 0) {
            $strRelativeDirectory = $objDirectoryPaths.Pop()
            $strDirectory = [System.IO.Path]::Combine($strCheckoutPath, $strRelativeDirectory)
            foreach ($objEntry in (Get-ChildItem -LiteralPath $strDirectory -Force -ErrorAction Stop)) {
                $strListedName = $objEntry.Name
                $boolIsDirectory = $objEntry -is [System.IO.DirectoryInfo]
                if ($boolIsDirectory -and $objExcludedDirectoryNames.Contains($strListedName)) {
                    continue
                }

                $boolIsTestFile = $strListedName.EndsWith('.Tests.ps1', [System.StringComparison]::Ordinal)
                if (-not $boolIsDirectory -and -not $boolIsTestFile) {
                    continue
                }

                if ($boolWindowsPath -and $null -ne (& $objGetWindowsNameProblem -strName $strListedName)) {
                    throw ("Unsafe Windows name in the owned Pester test tree: '{0}'." -f $strListedName)
                }
                if (($objEntry.Attributes -band $objLinkAttribute) -or (-not $boolWindowsPath -and $strListedName.Contains('\'))) {
                    throw ("Unsupported path in the owned Pester test tree: '{0}'." -f $strListedName)
                }
                if ($boolIsDirectory) {
                    $objDirectoryPaths.Push([System.IO.Path]::Combine($strRelativeDirectory, $strListedName))
                } elseif ($objEntry -is [System.IO.FileInfo]) {
                    if (-not $boolWindowsPath -and [string]($objEntry.UnixStat.ItemType) -cne 'File') {
                        throw ("Cannot verify a regular owned Pester test file: '{0}'." -f $objEntry.Name)
                    }
                    $objEntry
                } else {
                    throw ("Cannot classify owned Pester test entry '{0}'." -f $objEntry.Name)
                }
            }
        }
    )

    if ($arrPesterTestFiles.Count -eq 0) {
        $strTestRootPath = [System.IO.Path]::Combine($strCheckoutPath, $strRelativeTestRoot)
        Write-Output ("No owned Pester test files found under '{0}'." -f $strTestRootPath)
        exit 0
    }

    $arrPesterTestContainers = @(
        foreach ($objPesterTestFile in $arrPesterTestFiles) {
            if ($PSVersionTable.PSEdition -eq 'Desktop') {
                # Windows PowerShell 5.1 can expand wildcards when Pester invokes the file.
                $objPesterTestFile.PSPath = $objPesterTestFile.PSPath -replace '([`*?\[\]])', '`$1'
            }
            $objPesterTestContainer = [Pester.ContainerInfo]::Create()
            $objPesterTestContainer.Type = 'File'
            $objPesterTestContainer.Item = $objPesterTestFile
            $objPesterTestContainer
        }
    )

    $objPesterConfiguration = New-PesterConfiguration
    $objPesterConfiguration.Run.Container = $arrPesterTestContainers
    $objPesterConfiguration.Run.Path = @()
    $objPesterConfiguration.Run.ScriptBlock = @()
    $objPesterConfiguration.Run.Parallel = $false
    $objPesterConfiguration.Run.RepoRoot = $env:GITHUB_WORKSPACE
    $objPesterConfiguration.Run.Exit = $true
    $objPesterConfiguration.Output.Verbosity = 'Detailed'
    $objPesterConfiguration.TestResult.Enabled = $true
    $objPesterConfiguration.TestResult.OutputFormat = 'NUnitXml'
    $objPesterConfiguration.TestResult.OutputPath = 'test-results.xml'
    Invoke-Pester -Configuration $objPesterConfiguration
```

**Non-compliant** (repository-root discovery and execution):

```yaml
- name: Run Pester tests
  shell: pwsh
  run: |
    $arrPesterTestFiles = @(
        Get-ChildItem -Path . -Filter '*.Tests.ps1' -Recurse -File
    )

    if ($arrPesterTestFiles.Count -eq 0) {
        Write-Output "No Pester test files found."
        exit 0
    }

    $objPesterConfiguration = New-PesterConfiguration
    $objPesterConfiguration.Run.Path = '.'
    $objPesterConfiguration.Output.Verbosity = 'Detailed'
    Invoke-Pester -Configuration $objPesterConfiguration
```

## Performance, Security, and Other

<!-- rationale-anchor: executive-summary-holistic-design-constraints -->
<!-- rationale-anchor: performance-measured-pragmatism -->
<!-- rationale-anchor: security-defense-in-depth-by-design -->
<!-- rationale-anchor: other-maintainability-extensibility-and-modernization -->
<!-- rationale-anchor: summary-performance-security-and-holistic-design -->

### Captured State in Long-Lived Closures

**[Modern]** When a scriptblock created with `GetNewClosure()` can outlive its creator, code **SHOULD** create it in a narrow child scope containing only the application state the scriptblock needs. This applies to returned scriptblocks, `ScriptProperty` getters, and retained event callbacks. Code **SHOULD** assign the required values to local variables in that child scope or pass them as child-scope parameters.

Code **SHOULD** avoid creating a closure for every item in a large collection when a parameterized operation or shared immutable capture preserves the behavior and lifetime contract. Code **MUST NOT** share a mutable capture when each item needs independent state. Code **MUST NOT** replace a closure with PowerShell source text that it parses or evaluates solely to reduce the number of closures. Examples include creating a scriptblock from a string with `[scriptblock]::Create()` and evaluating a string with `Invoke-Expression`.

The following PowerShell 2 or later fragments belong inside a function that receives `$PropertyNames`. When `$objGetter` is installed as a `ScriptProperty` getter, `$this` is the object that owns the property. Both fragments read the selected properties in order.

**Compliant** (the child scope contains the needed application values):

```powershell
# Model unrelated function state for the capture comparison.
$arrLargeInput = 1 .. 100000
$objGetter = & {
    $arrPropertyNames = $PropertyNames
    {
        foreach ($strPropertyName in $arrPropertyNames) {
            $this.$strPropertyName
        }
    }.GetNewClosure()
}
```

**Non-Compliant** (the closure also captures the unrelated local array):

```powershell
# Model unrelated function state for the capture comparison.
$arrLargeInput = 1 .. 100000
$objGetter = {
    foreach ($strPropertyName in $PropertyNames) {
        $this.$strPropertyName
    }
}.GetNewClosure()
```

In the narrow example, the child scope assigns a reference to the array held in `$PropertyNames`. The getter sees later changes to that array's elements and keeps the same reference if the caller reassigns its variable. When parameter binding converts the caller's argument, it can produce a separate array. The getter then uses the bound array. Automatic variables, bound arguments, nested references, and other roots can also keep objects reachable. The examples compare capture of the named unrelated array.

### Prefer `-LiteralPath` Over `-Path` for Concrete Paths

When a cmdlet supports both `-Path` and `-LiteralPath`, and the code is operating on a **single concrete path value**—not an intentionally wildcarded pattern—`-LiteralPath` **SHOULD** be used instead of `-Path`. This especially applies when the path is derived from variables, `Join-Path`, or string construction, because `-Path` interprets wildcard characters (`[`, `]`, `*`, `?`) and can silently match the wrong files or match nothing at all.

For **destructive** operations—`Remove-Item`, `Move-Item`—`-LiteralPath` **MUST** be used when the path value comes from a variable or expression. Wildcard interpretation of a variable-derived path in a destructive cmdlet can silently delete or move unintended files.

Reserve unescaped `-Path` patterns for cases where wildcard expansion is **explicitly intended**.

**[All]** `-LiteralPath` stops wildcard expansion, but it does not override FileSystem path syntax. On Linux and macOS, the PowerShell FileSystem provider treats a backslash as a directory separator, even though the native filesystem can store a literal backslash in a file name. Before code passes a repository-relative name from Git, directory enumeration, or another external source to a provider cmdlet or provider-backed tool, it **MUST** check the original name. If a Linux or macOS name contains a literal backslash, code **MUST** report that name instead of reading it through the provider. Preserve the original spelling; do not replace a literal backslash with `/` to make the check pass. Use `/` for repository-relative component boundaries. When converting a native filesystem path to that form, replace only `[System.IO.Path]::DirectorySeparatorChar` with `/`.

**Exception — `New-Item`:** `New-Item` does **not** have a `-LiteralPath` parameter (across Windows PowerShell 5.1 and PowerShell 7.x). Use `New-Item -Path` for item creation. With `-Name`, `-Path` can match parent directories by wildcard. On the tested Windows FileSystem hosts, a new leaf supplied directly in `-Path` retains its spelling. Code **SHOULD** validate or reject untrusted input containing `[`, `]`, `*`, or `?` as literal characters, or use a .NET file API (e.g., `[System.IO.File]::Create()`) when literal path semantics are required.

**Concrete paths in code and documented commands:** When a cmdlet without `-LiteralPath` receives one concrete path from a variable, the pipeline, or command output and uses that path as a wildcard pattern to match an existing target, code and documented commands **SHOULD** escape each backtick character and each of `*`, `?`, `[`, and `]` with a backtick. Do not rely on `[System.Management.Automation.WildcardPattern]::Escape()` alone. PowerShell's 7.6 changelog records a fix so that method escapes lone backticks; code that supports earlier versions must escape backticks explicitly. Apply the following narrower rule when code passes a concrete, variable-derived `-Path` value to select an existing target item.

**Cmdlets without `-LiteralPath`:** When a cmdlet that lacks `-LiteralPath` uses its wildcard-enabled `-Path` parameter to match an existing target item and code passes one concrete, variable-derived path, code **MUST** escape the path so that it matches only the intended item. The escape **MUST** put a backtick before each backtick character and each of `*`, `?`, `[`, and `]`. Code **MUST NOT** rely on `WildcardPattern.Escape()` alone. A pattern that matches nothing can let the command succeed without output. When a skipped item could hide a failure, such as in a lint or security gate, code **SHOULD** also resolve the escaped path with `Resolve-Path -Path` and fail closed unless it resolves to exactly the intended item. For item creation, use the separate `New-Item` and directory-creation exceptions.

For example, an input name with brackets needs a pattern that treats them as literal characters:

```text
Input name: report[final].ps1
Escaped pattern: report`[final`].ps1
Expected match: only report[final].ps1
```

The escaped pattern preserves the original name and prevents the brackets from matching a different item.

**Directory creation:** When creating a directory from a variable-derived path that may contain wildcard characters (`[`, `]`, `*`, or `?`), code **SHOULD** prefer `[System.IO.Directory]::CreateDirectory()` over `New-Item -Path ... -ItemType Directory`. The path **MUST** first be resolved to an absolute filesystem path per [Resolving Paths for .NET Static Methods](#resolving-paths-for-net-static-methods).

**Compliant** (wildcard-safe directory creation):

```powershell
$strOutputPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)
if (-not (Test-Path -LiteralPath $strOutputPath)) {
    [void]([System.IO.Directory]::CreateDirectory($strOutputPath))
}
```

**Common cmdlets where this rule applies:** `Copy-Item`, `Get-ChildItem`, `Get-Content`, `Get-Item`, `Move-Item`, `Remove-Item`, `Set-Content`, `Test-Path`.

**Compliant:**

```powershell
Test-Path -LiteralPath $strFilePath
Get-Content -LiteralPath $strConfigFile -ErrorAction Stop
Remove-Item -LiteralPath $strTempFile -Force
```

**Non-compliant** (variable-derived path with `-Path`):

```powershell
# Risk: $strFilePath may contain [] or wildcard characters
Test-Path -Path $strFilePath
Get-Content -Path $strConfigFile -ErrorAction Stop
Remove-Item -Path $strTempFile -Force   # Dangerous: destructive + wildcard
```

**Acceptable** (intentional wildcard):

```powershell
# Intentional wildcard — -Path is correct here:
Get-ChildItem -Path 'C:\Logs\*.log'
Remove-Item -Path 'C:\Temp\*.tmp' -Force
```

**[All] On Windows, `GetFullPath` and FileSystem provider path operations can normalize trailing periods or spaces; for example, `dir.` can address `dir`.** Code that walks a directory tree **MUST** build each relative path from the original listed entry names. Before passing the joined path to a provider cmdlet or a .NET file API, code **MUST** apply the [Windows component checks](#path-and-scope-handling) to each listed name in its original form, including the check for a trailing period or space. Report an unsafe listed name using its original spelling.

### Literal Non-Path Names

**[All]** Code **MUST** use literal matching when a non-path name identifies one member or property. Code **SHOULD** use an exact-name API such as `$objRow.PSObject.Members[$strName]`. A replacement lookup **MUST** cover the member kinds the contract requires. Use `Properties` when the contract is limited to properties. For a contract that also covers methods, use `Members`. Preserve the intended comparison behavior when replacing pattern matching. See [String Comparison for Keys and Identity](#string-comparison-for-keys-and-identity).

For the `-Property` forms below, code **SHOULD** read the named property in an expression and **MUST NOT** rely on `WildcardPattern.Escape()`. With `Select-Object`, code **SHOULD** preserve the output property name and **MUST** supply a `[string]` when it uses the `Name` entry. A `Compare-Object` or `Group-Object` calculated-property hashtable **MUST** contain only `Expression`. `Measure-Object` does not accept a calculated-property hashtable. For Windows PowerShell 5.1, measure the selected values with `Measure-Object`. On PowerShell 7 with scriptblock-property support, `Measure-Object` can also take a scriptblock. Use the scriptblock directly for that form.

Each retained expression **MUST** keep its own intended name. Capture it in a narrow child scope as described in [Captured State in Long-Lived Closures](#captured-state-in-long-lived-closures). Cast a `Select-Object` calculated property's `Name` to `[string]` when it comes from wrapped metadata.

For literal names passed to `Get-Variable -Name`, `Get-Command -Name` or `-like`, code **SHOULD** use a supported literal lookup or equality comparison that fits the contract. When a consumer requires a wildcard pattern, code **SHOULD** use `[System.Management.Automation.WildcardPattern]::Escape()` only after verifying that the consumer and runtime preserve the intended literal characters and comparison. Include backticks in that verification when names can contain them. Keep intentional wildcard patterns and any applicable filesystem-specific rules.

The **[All]** rule applies on every target. Use only APIs available on the declared target runtime.

**Compliant examples for Windows PowerShell 5.1 and PowerShell 7.** A row with `Price[USD] = 1` and `PriceU = 2` has a literal `Price[USD]` property with value `1`.

```powershell
$strName = 'Price[USD]'
$objMember = $objRow.PSObject.Members[$strName]
$arrSelected = @(
    $arrRows | Select-Object -Property @{
        Name = [string]$strName
        Expression = {
            $_.$strName
        }
    }
)
$arrDifferences = @(
    Compare-Object -ReferenceObject $arrLeft -DifferenceObject $arrRight -Property @{
        Expression = {
            $_.$strName
        }
    }
)
$arrGroups = @(
    $arrRows | Group-Object -Property @{
        Expression = {
            $_.$strName
        }
    }
)
$objSum = $arrRows | ForEach-Object {
    $_.$strName
} | Measure-Object -Sum
```

**PowerShell 7 scriptblock-property example.**

```powershell
$objSum = $arrRows | Measure-Object -Property {
    $_.$strName
} -Sum
```

**Non-compliant example.** When the name is literal, `Get-Member -Name` can match the decoy `PriceU`.

```powershell
$objMember = $objRow | Get-Member -Name $strName
```

**Compliant retained selectors for Windows PowerShell 5.1 and PowerShell 7.** The two expressions keep their own names even when selection happens after the loop.

```powershell
$arrSelectors = foreach ($strPropertyName in @('Price[USD]', 'PriceU')) {
    & {
        $strCapturedName = [string]$strPropertyName
        @{
            Name = $strCapturedName
            Expression = {
                $_.$strCapturedName
            }.GetNewClosure()
        }
    }
}
$objSelected = $objRow | Select-Object -Property $arrSelectors
```

<!-- rationale-anchor: literal-non-path-names-rationale -->

### Symlink Targets and Repository Containment

**[Modern] On Linux and macOS, code that decides whether a path is inside a trusted directory MUST inspect every directory on the lexical path below that root for the `ReparsePoint` attribute before relying on containment, and MUST fail closed if it cannot read a directory. A directory with that attribute is a link for this containment decision and MUST be refused.** When a link target matters to the containment check, code **MUST** verify that the runtime can read its original target text. Use `LinkTarget` where it is available. Fail closed if the needed raw text is unavailable or unreadable. Read it before processing a parent component such as `..`, before normalization, and before provider use. Raw target text and the result of `FileSystemInfo.ResolveLinkTarget($true)`, where available, are noncanonical. .NET can follow a link in the final path component while the returned path still passes through an intermediate directory symlink. A string-prefix comparison or `GetRelativePath()` alone does not prove containment. Do not reject the trusted root or directories above it solely because they are links.

When a directory walk supplies input to a validation or security gate, an enumeration or entry-classification failure **MUST** be reported or propagated as a failure. Code **MUST NOT** silently skip an unreadable or unclassifiable entry and report the walk as complete.

**[Modern]** On Linux and macOS, the PowerShell FileSystem provider interprets a backslash as a directory separator even with `-LiteralPath`. The kernel and, where available, .NET `ResolveLinkTarget` can preserve a literal backslash as part of a name. Before code passes a path built from a link target to a provider cmdlet such as `Get-Item`, code **MUST** check the resolved target path and the raw target text of every link in the chain. Code **MUST** fail closed if it cannot obtain a required spelling or if any of those strings contains a literal backslash. The provider can otherwise address a different entry from the one checked for containment.
````
