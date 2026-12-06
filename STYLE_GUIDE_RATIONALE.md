<!-- markdownlint-disable MD013 -->

# PowerShell Writing Style — Rationale and Design Philosophy

- **Status:** Active
- **Owner:** Repository Maintainers
- **Last Updated:** 2026-12-06
- **Scope:** Explains the rationale, design philosophy, trade-offs, and historical context behind the rules in `STYLE_GUIDE.md`. That guide defines the normative rules explained here.
- **Related:** [Style Guide](STYLE_GUIDE.md), [Documentation Writing Style](.github/instructions/docs.instructions.md)

This companion document preserves the extended rationale, design philosophy, and historical context behind the rules in [STYLE_GUIDE.md](STYLE_GUIDE.md). The main guide contains all actionable rules, normative guidance, examples, and reference material. This document explains *why* those rules exist.

## Table of Contents

- [Executive Summary: Author Profile](#executive-summary-author-profile)
- [Applicability and Portability Rationale](#applicability-and-portability-rationale)
  - [Applicability and Portability](#applicability-and-portability)
- [Code Layout and Formatting Rationale](#code-layout-and-formatting-rationale)
  - [Brace and Assignment Alignment Checks](#brace-and-assignment-alignment-checks)
  - [Line Length and Wrapping Rationale](#line-length-and-wrapping-rationale)
  - [File Encoding](#file-encoding)
  - [Programmatic File Writing Encoding](#programmatic-file-writing-encoding)
  - [Line Endings for Byte-Exact Text Artifacts](#line-endings-for-byte-exact-text-artifacts)
  - [String Formatting in Cmdlet Arguments (`-f` Scoping)](#string-formatting-in-cmdlet-arguments--f-scoping)
- [Naming Rationale](#naming-rationale)
  - [Overview of Observed Naming Discipline](#overview-of-observed-naming-discipline)
  - [Module Naming: Noun-Based Containers](#module-naming-noun-based-containers)
  - [Local Variable Naming: Defensive Design Philosophy](#local-variable-naming-defensive-design-philosophy)
  - [Established Technical Acronyms in Local Names](#established-technical-acronyms-in-local-names)
  - [Options for Local Variable Prefixes: Analysis](#options-for-local-variable-prefixes-analysis)
  - [Summary: Naming as Defensive Architecture](#summary-naming-as-defensive-architecture)
- [Documentation Rationale](#documentation-rationale)
  - [Overview of Documentation Philosophy](#overview-of-documentation-philosophy)
  - [Script-Level Help Placement](#script-level-help-placement)
  - [Comment-Based Help Spacing](#comment-based-help-spacing)
  - [Parameter Documentation Placement: Strategic Choice](#parameter-documentation-placement-strategic-choice)
  - [Help Format Options: Comparison](#help-format-options-comparison)
  - [Private/Internal Helper Function Documentation](#privateinternal-helper-function-documentation)
  - [Function and Script Versioning: Revision Counting](#function-and-script-versioning-revision-counting)
  - [Summary: Documentation as Complete Specification](#summary-documentation-as-complete-specification)
- [Function Design Rationale](#function-design-rationale)
  - [Overview of Function Architecture](#overview-of-function-architecture)
  - [Advanced Feature Emulation (v1.0-Native)](#advanced-feature-emulation-v10-native)
  - [Options for Return Mechanism: Comparison](#options-for-return-mechanism-comparison)
  - [Caller-Owned Objects and Derived Metadata Rationale](#caller-owned-objects-and-derived-metadata-rationale)
  - [Enforcing Subset-Only Positional Contracts in Modern Functions](#enforcing-subset-only-positional-contracts-in-modern-functions)
  - [One Positional Write Cmdlet Message/Payload Argument](#one-positional-write-cmdlet-messagepayload-argument)
  - [ValidateRange for Constrained Numeric Parameters](#validaterange-for-constrained-numeric-parameters)
  - [Summary: Function Design as Reliability Engineering](#summary-function-design-as-reliability-engineering)
- [Error Handling Rationale](#error-handling-rationale)
  - [Executive Summary: Error Handling Philosophy](#executive-summary-error-handling-philosophy)
  - [Comparison with Modern Alternatives](#comparison-with-modern-alternatives)
  - [Cause-Specific Results in Non-Throwing Catches](#cause-specific-results-in-non-throwing-catches)
  - [Summary: Error Handling as Diagnostic Instrumentation](#summary-error-handling-as-diagnostic-instrumentation)
- [Language Interop Rationale](#language-interop-rationale)
  - [Executive Summary: Interop and Versioning Strategy](#executive-summary-interop-and-versioning-strategy)
  - [String Comparison for Keys and Identity](#string-comparison-for-keys-and-identity)
  - [Ordering Distinct String Keys](#ordering-distinct-string-keys)
  - [Type Conversion Safety Chain](#type-conversion-safety-chain)
  - [Version-Aware Fallback Logic](#version-aware-fallback-logic)
  - [Modernization Path (v2.0+)](#modernization-path-v20)
  - [Summary: Interop as Adaptive Resilience](#summary-interop-as-adaptive-resilience)
- [Output and Streams Rationale](#output-and-streams-rationale)
  - [Executive Summary: Output Discipline](#executive-summary-output-discipline)
  - [Diagnostic Purpose and Operational Progress](#diagnostic-purpose-and-operational-progress)
  - [Format Files: Future-Proof Design Pattern](#format-files-future-proof-design-pattern)
  - [Modern Stream Capabilities (v2.0+ Context)](#modern-stream-capabilities-v20-context)
  - [JSON Array Boundaries](#json-array-boundaries)
  - [Summary: Output as Controlled Interface](#summary-output-as-controlled-interface)
- [Performance, Security, and Holistic Design Rationale](#performance-security-and-holistic-design-rationale)
  - [Executive Summary: Holistic Design Constraints](#executive-summary-holistic-design-constraints)
  - [Performance: Measured Pragmatism](#performance-measured-pragmatism)
  - [Security: Defense-in-Depth by Design](#security-defense-in-depth-by-design)
  - [Other: Maintainability, Extensibility, and Modernization](#other-maintainability-extensibility-and-modernization)
  - [Summary: Performance, Security, and Holistic Design](#summary-performance-security-and-holistic-design)
  - [Captured State in Long-Lived Closures](#captured-state-in-long-lived-closures)
  - [Prefer `-LiteralPath` Over `-Path` for Concrete Paths](#prefer--literalpath-over--path-for-concrete-paths)
  - [Literal Non-Path Names Rationale](#literal-non-path-names-rationale)
  - [Windows Component and Listed-Name Checks](#windows-component-and-listed-name-checks)
  - [Symlink Targets and Repository Containment](#symlink-targets-and-repository-containment)
  - [Resolving Paths for .NET Static Methods](#resolving-paths-for-net-static-methods)
- [Content Relocated from STYLE_GUIDE.md](#content-relocated-from-style_guidemd)

---

## Executive Summary: Author Profile
<!-- full-guide-v1 summary-before=Code Layout and Formatting -->

> For the actionable rules derived from this profile, see the [Quick Reference Checklist](STYLE_GUIDE.md#quick-reference-checklist) in the main guide.

The author's code writing style can be characterized as a highly disciplined "PowerShell v1.0 Classicist" approach when applicable. This is a deliberate engineering choice to ensure maximum backward compatibility with PowerShell version 1.0 in scenarios where the script could feasibly run on that platform, such as standalone string manipulation functions, data parsing utilities, or scripts that interact with basic Windows operating system information without external dependencies. It prioritizes portability, robustness, and deterministic behavior in legacy or mixed environments where newer PowerShell versions cannot be assumed. However, this v1.0 compatibility is not rigidly enforced; when external constraints require newer PowerShell versions (e.g., dependencies on modules like Az, which mandate Windows PowerShell 5.1 or PowerShell 7.x), the author readily adopts modern language constructs such as try/catch for error handling, advanced functions with [CmdletBinding()], and other features to align with the required runtime.

This explains the systematic avoidance of features introduced in v2.0 or later in v1.0-targeted scripts, such as advanced functions with the [CmdletBinding()] attribute, structured try/catch error handling, common parameters like -Verbose or -Debug, begin/process/end blocks, and modern output streams. Instead, the style relies on PowerShell's foundational mechanics, such as simple function declarations, strongly typed param blocks, explicit return statements for single values, and a custom error detection pattern using trap statements and global preference toggling.

Within these constraints, the author adheres closely to community best practices for readability, naming, documentation, and maintainability. Functions are designed as reusable tools with a single purpose—e.g., performing targeted data transformations or validations. Outputs are explicit and controlled: a status code (e.g., an integer indicating full success, partial success, or failure) is typically returned, while complex results are passed via reference parameters only when necessary to modify data in the caller's scope, avoiding unnecessary use of [ref] for read-only objects since it provides no performance benefits in PowerShell. Error handling is "fail-controlled," suppressing issues to allow graceful recovery without halting execution. The code is robust, thoroughly documented, and predictable across versions, making it ideal for tools in legacy or mixed environments. Performance is balanced with readability, favoring script constructs over pipelines. If the v1.0 constraint were lifted (e.g., due to modern dependencies), the style would evolve to incorporate features like pipeline-friendly objects and structured errors while retaining strong typing and documentation for clarity.

---

## Applicability and Portability Rationale

### Applicability and Portability

> For the operational guidance, see [Applicability and Portability](STYLE_GUIDE.md#applicability-and-portability) in the main guide.

The style guide is maintained as an independent, self-contained standard so the same text remains usable by itself and when vendored into different repositories. Vendoring the guide adds its applicable requirements to an adopting project's instructions; it does not make those independently maintained requirements interpretations of another document. Two documents may contain overlapping rules because they address the same engineering concern or converge on the same practice. That overlap, even at the same normative level, does not by itself show that either document derives its authority or meaning from the other.

Repository-specific provenance mappings, citations, and file references are integration details. They depend on the adopting repository's actual instruction set, paths, versions, and precedence model, so they belong in that repository's integration guidance. Keeping those mappings downstream prevents stale or inapplicable dependencies from entering the portable guide and allows standalone consumers to apply it without companion files.

Applicable instructions normally accumulate: matching or complementary rules can all be followed. The adopting repository's precedence rules are needed only when requirements actually conflict and cannot be satisfied together. This distinction preserves both the guide's independent authority and the adopting repository's control over its own instruction hierarchy.

---

## Code Layout and Formatting Rationale

> For the formatting rules themselves, see [Code Layout and Formatting](STYLE_GUIDE.md#code-layout-and-formatting) in the main guide.

### Brace and Assignment Alignment Checks

> For the actionable settings, see [Brace Enforcement with PSScriptAnalyzer](STYLE_GUIDE.md#brace-enforcement-with-psscriptanalyzer) in the main guide.

PSScriptAnalyzer 1.24.0's `CodeFormattingOTBS` preset ignores one-line blocks in both brace rules and enables assignment alignment. Setting `IgnoreOneLineBlock = $false` makes the rules report common nonempty one-line blocks and allowed empty blocks such as `trap { }`. Setting it to `$true` skips both kinds. Keep the checks enabled to catch common nonempty blocks. Review reports on empty blocks against the guide before applying corrections. With `NewLineAfter = $false`, the closing-brace rule accepts a connected keyword on the same line. The brace rules can miss a keyword separated by a comment, a misaligned closing brace, or a one-line script block passed to a command. Review these cases against the guide's rules. [OTBS preset](https://github.com/PowerShell/PSScriptAnalyzer/blob/1.24.0/Engine/Settings/CodeFormattingOTBS.psd1) · [Opening-brace rule](https://github.com/PowerShell/PSScriptAnalyzer/blob/1.24.0/Rules/PlaceOpenBrace.cs) · [Closing-brace rule](https://github.com/PowerShell/PSScriptAnalyzer/blob/1.24.0/Rules/PlaceCloseBrace.cs)

The same preset can request padding in an unaligned multiline hashtable. Disabling or excluding the assignment-alignment rule suppresses that diagnostic. In PSScriptAnalyzer 1.24.0, the optional settings in the guide leave existing assignment padding intact. Check operator spacing separately when reviewing formatter output. [Assignment-alignment rule](https://github.com/PowerShell/PSScriptAnalyzer/blob/1.24.0/Rules/AlignAssignmentStatement.cs)

In VS Code 1.147.0 with PowerShell extension 2025.4.0 and bundled PSScriptAnalyzer 1.24.0, Format Document used OTBS with `ignoreOneLineBlock = false` and `alignPropertyValuePairs = false`. The default pipeline indentation was `NoIndentation`. It removed continuation indentation from two published trailing-pipe examples. The change persisted through two formatting and whitespace-cleanup passes.

### Line Length and Wrapping Rationale

> For the actionable rule, see [Line Length and Wrapping](STYLE_GUIDE.md#line-length-and-wrapping) in the main guide.

Including indentation makes the count reproducible from the source. In PSScriptAnalyzer 1.24.0, `PSAvoidLongLines` measures the .NET string length in UTF-16 code units. The measured length can differ from the display width and from the number of visible characters. With the rule enabled and `MaximumLineLength = 114`, lines of 113 and 114 ASCII characters passed and lines of 115 and 116 produced diagnostics. A diagnostic can identify a line for review even when keeping a copyable item intact justifies the extra length. [PSScriptAnalyzer 1.24.0 long-line rule](https://raw.githubusercontent.com/PowerShell/PSScriptAnalyzer/1.24.0/Rules/AvoidLongLines.cs)

Indentation shows how a continuation fits into the surrounding syntax. A binary operator or bare assignment leaves the statement at its current level. Parentheses introduce a level for their contents. Giving the rest of a pipeline one common level shows that its stages belong together. A multiline method argument can add a block of its own.

On Windows PowerShell 5.1 and PowerShell 7, PSScriptAnalyzer 1.24.0's OTBS preset preserved the examples' continuation indentation. Its enabled `PSUseConsistentIndentation` rule used `Kind = 'space'`, `IndentationSize = 4`, and `PipelineIndentation = 'IncreaseIndentationForFirstPipeline'`. The preset leaves `PSAvoidLongLines` out of its selected rules. Enabling and selecting it at 114 alongside the same indentation settings preserved the continuation layout and still reported the over-limit URL. [PSScriptAnalyzer 1.24.0 OTBS preset](https://raw.githubusercontent.com/PowerShell/PSScriptAnalyzer/1.24.0/Engine/Settings/CodeFormattingOTBS.psd1)

### File Encoding

> For the actionable rule, see [File Encoding](STYLE_GUIDE.md#file-encoding) in the main guide.

UTF-8 does not require a BOM. A leading BOM is an invisible character that can cause practical problems, including interfering with regex-based text processing, breaking shebang (`#!`) handling on Linux/macOS, and creating unnecessary cross-tool inconsistencies or diff noise. Saving `.ps1` files as BOM-less UTF-8 avoids these issues and aligns with modern editor and automation behavior.

However, there is an important compatibility caveat: Windows PowerShell (v5.1 and earlier) does not assume UTF-8 for BOM-less files. Instead, it falls back to the system's ANSI code page. This means non-ASCII characters in a BOM-less UTF-8 script can be silently misinterpreted on legacy hosts. The actionable rule in the main guide addresses this with an explicit exception: scripts that contain non-ASCII characters and must target Windows PowerShell either need a BOM or must stay ASCII-only. For the vast majority of scripts (which are ASCII-only), BOM-less UTF-8 is safe across all PowerShell versions.

#### VS Code Configuration Example

VS Code defaults to UTF-8 without BOM (`files.encoding: utf8`), so no change is typically needed. To verify, check the encoding shown in the status bar at the bottom-right of the window. To make the intent explicit in a workspace, add `"files.encoding": "utf8"` to `.vscode/settings.json`. The value `"utf8"` means no BOM; `"utf8bom"` would add one. For the rare case where a script must contain non-ASCII characters and target Windows PowerShell, use `"utf8bom"` instead, per the exception in the actionable rule. To scope the setting to PowerShell files only, use a `"[powershell]"` language-specific override:

```json
{
    "[powershell]": {
        "files.encoding": "utf8"
    }
}
```

### Programmatic File Writing Encoding

> For the actionable rule, see [Programmatic File Writing Encoding](STYLE_GUIDE.md#programmatic-file-writing-encoding) in the main guide.

The default encoding used by `Set-Content`, `Out-File`, and the `>` redirection operator varies significantly across PowerShell versions. In Windows PowerShell 5.1, `Set-Content` defaults to the system ANSI code page, while `Out-File` and `>` default to UTF-16 LE (with BOM). In PowerShell 7+, all three default to UTF-8 without BOM. This divergence means that a script relying on default encoding can produce different output depending on the host, making build artifacts non-deterministic.

The `.NET` `System.Text.UTF8Encoding` approach is preferred for cross-version determinism because it is available in every PowerShell version (including v1.0) and produces identical output regardless of host. The constructor argument `$false` suppresses the BOM, matching the project's source file encoding convention.

The `-Encoding utf8NoBOM` parameter value was introduced in PowerShell 6.0 (Core). It does not exist in Windows PowerShell 5.1, so requiring it as the standard pattern would break backward compatibility. For projects that explicitly target only PowerShell 7+, using `-Encoding utf8NoBOM` with cmdlets is an acceptable alternative.

### Line Endings for Byte-Exact Text Artifacts

> For the actionable rule, see [Line Endings for Byte-Exact Text Artifacts](STYLE_GUIDE.md#line-endings-for-byte-exact-text-artifacts) in the main guide.

Some PowerShell workloads produce text whose identity is its exact byte sequence: golden/snapshot test baselines, files fed into cryptographic hash functions, signed payloads, and other artifacts that are later compared byte-for-byte. For these artifacts, a single stray CRLF where an LF was expected — or vice versa — is enough to cause a hash mismatch, a signature verification failure, or a confusing snapshot diff.

The built-in serializers in PowerShell do not guarantee a stable line-ending convention across hosts. In particular, `ConvertTo-Json` has historically emitted different line endings across PowerShell versions and platforms: some versions produce CRLF inside the serialized output even on Linux and macOS, while others produce LF. Code that trusts the serializer to produce a canonical byte sequence will therefore pass on one host and fail on another. The only reliable remedy at the PowerShell layer is to normalize line endings in memory after serialization and before writing or comparing, for example by replacing `` `r`n `` with `` `n `` on the serialized string. This makes the output deterministic regardless of the serializer's per-host behavior.

On the read side, `Get-Content` without `-Raw` is also unsuitable for byte-exact comparison. It returns an array of lines rather than the original on-disk text, and the line terminators themselves are stripped during that split. The reconstructed string is therefore not guaranteed to equal the bytes that were written — it loses both the specific terminator used (CRLF vs LF) and any trailing newline. `Get-Content -Raw` reads the entire file into a single string and preserves the decoded text verbatim, including embedded and trailing newlines, which is what text-level identity comparison requires. It does still decode the file contents, however, so it is not a byte-for-byte read and can hide differences such as a UTF-8 BOM or other encoding-level distinctions. When true byte-exact comparison is required — most notably for cryptographic hash inputs and signed payloads — use `[System.IO.File]::ReadAllBytes()`, which returns the raw byte array with no decoding. `[System.IO.File]::ReadAllText()` is the corresponding .NET option for text-centric codepaths and shares the same decoding caveat as `Get-Content -Raw`. Both .NET APIs are subject to the path-resolution discipline described in [Resolving Paths for .NET Static Methods](STYLE_GUIDE.md#resolving-paths-for-net-static-methods).

Repository-level controls such as `.gitattributes` entries that pin committed text files to LF can also matter for artifacts stored in version control, because Git's own line-ending handling can otherwise rewrite bytes between commit and checkout. That concern sits above the PowerShell language layer and is intentionally out of scope for `STYLE_GUIDE.md`, which only covers how `.ps1` code serializes and reads byte-exact text.

### String Formatting in Cmdlet Arguments (`-f` Scoping)

> For the actionable rule, see [String Formatting in Cmdlet Arguments (`-f` Scoping)](STYLE_GUIDE.md#string-formatting-in-cmdlet-arguments--f-scoping) in the main guide.

When a string expression is composed inline and passed to a cmdlet using parentheses as the argument, a common mistake is to place the `-f` format operator *after* the closing parenthesis of the argument expression. For example:

```powershell
Write-Warning ("foo {0}" + "bar") -f $x
```

In this case, PowerShell's parser treats the parenthesized expression `("foo {0}" + "bar")` as the complete argument to `Write-Warning`. The `-f` that follows is then parsed as a *parameter token* on `Write-Warning`, not as the format operator. Depending on the cmdlet, this produces either a parameter-binding error (e.g., *"A parameter cannot be found that matches parameter name 'f'"*) or, on commands that happen to have a parameter starting with `f`, an unexpected and silent misbinding.

This mistake is easy to make when composing strings inline because the developer mentally groups the entire expression including `-f` as a single unit, but PowerShell's parser does not. The parentheses close the argument expression before `-f` is reached.

The preferred fix is to nest the entire format expression inside the argument-expression parentheses:

```powershell
Write-Warning (("foo {0}" + "bar") -f $x)
```

Here the outer parentheses define the argument expression, and within them the inner parentheses plus `-f` form a complete format operation. PowerShell evaluates the whole expression before passing the result to `Write-Warning`.

Alternatively, assigning the formatted string to a variable before the cmdlet call avoids the nesting entirely and may improve readability for complex expressions:

```powershell
$strMessage = ("foo {0}" + "bar") -f $x
Write-Warning $strMessage
```

In the variable-assignment case, there are no cmdlet-parameter semantics in play, so `-f` is unambiguously the format operator. This pattern is particularly useful when the format expression is long or involves multiple placeholders.

---

## Naming Rationale

> For the naming rules themselves, see [Capitalization and Naming Conventions](STYLE_GUIDE.md#capitalization-and-naming-conventions) in the main guide.

### Overview of Observed Naming Discipline

The author favors **explicit, self-documenting identifiers**. Descriptive names and full command names make call sites easier to read. Spell out team-only shorthand and ambiguous terms. Local names can use established technical acronyms when the naming rule permits them. References to published commands retain the published spelling.

The naming strategy is rooted in **.NET Framework capitalization conventions**, treating PowerShell as a .NET scripting language. This results in:

- **PascalCase** for all public-facing identifiers (function names, parameters, properties).
- **lowercase** for PowerShell language keywords (`function`, `param`, `if`, `else`, `return`, `trap`).
- **camelCase with type-hinting prefixes** for local variables. Their descriptive portions use fully spelled-out words, with established technical acronyms following the documented source and casing rule (e.g., `$strMessage`, `$intReturnValue`, `$objMemoryStream`, `$strJson`).
- **Noun-based naming for Modules**, treating them as containers/namespaces (e.g., `ObjectFlattener`) distinct from the executable actions they contain.

This consistent application creates a visual hierarchy that allows rapid comprehension of code structure and data flow, even in large or complex functions.

---

### Module Naming: Noun-Based Containers

> For the module naming rules, see [Module Naming: Noun-Based Containers](STYLE_GUIDE.md#module-naming-noun-based-containers) in the main guide.

In the .NET Framework design philosophy, a **Verb-Noun** phrase represents an executable *method* or *command* (an action). A **Noun** represents the *class*, *library*, or *tool* that contains those capabilities (the container). Naming a module using a Verb-Noun pattern (e.g., `FlattenObject`) blurs this distinction and creates cognitive dissonance, leading users to falsely expect a command named `Flatten-Object` to exist.

By naming the module `ObjectFlattener` (the tool) and the function `ConvertTo-FlatObject` (the action), the architecture remains semantically pure and aligned with Microsoft’s own structural standards (e.g., the module `Microsoft.Graph` contains the command `Get-MgUser`).

The discoverability strategy relies on the **Module Manifest (`.psd1`)** rather than compromising the architectural name. The `Tags` key in the manifest handles keyword searching, keeping the module name pure while ensuring findability during searches.

Module manifests (`.psd1`) are a PowerShell v2.0+ feature — they do not exist in PowerShell v1.0. Manifest-specific guidance therefore cannot carry the `[All]` scope tag, which by convention means "all PowerShell versions, including v1.0." The general module naming rule remains `[All]` because PascalCase noun naming is applicable regardless of PowerShell version, while the manifest-specific `Tags` discoverability guidance is explicitly `[Modern]`.

---

### Local Variable Naming: Defensive Design Philosophy

> For the local variable naming rules, see [Local Variable Naming: Type-Prefixed camelCase](STYLE_GUIDE.md#local-variable-naming-type-prefixed-camelcase) in the main guide.

While some modern styles discourage type prefixes on local variables, in this context they represent **defensive programming**—a hallmark of the robustness philosophy that applies to all scripts regardless of target PowerShell version.

---

### Established Technical Acronyms in Local Names

> For the naming rule, see [Established Technical Acronyms in Local Names](STYLE_GUIDE.md#established-technical-acronyms-in-local-names) in the main guide.

Technical acronyms are useful when their source already uses them for the same concept. A maintainer can verify the term in a specification, language reference, or official API instead of guessing what a team abbreviation means. Casing follows established ecosystem usage. Two-letter acronyms stay uppercase, while longer acronyms use Pascal case in descriptive names, consistent with [.NET capitalization conventions](https://learn.microsoft.com/en-us/dotnet/standard/design-guidelines/capitalization-conventions). `Id` and `Ok` read as words. This keeps familiar names such as JSON and AST recognizable and avoids maintaining a separate list of approved acronyms.

The example terms come from documented formats, APIs, and tools. [JSON in RFC 8259](https://www.rfc-editor.org/rfc/rfc8259) · [PowerShell `Ast` class](https://learn.microsoft.com/en-us/dotnet/api/system.management.automation.language.ast) · [.NET project SDK](https://learn.microsoft.com/en-us/dotnet/core/project-sdk/overview) · [.NET `XmlReader.EOF` property](https://learn.microsoft.com/en-us/dotnet/api/system.xml.xmlreader.eof)

---

### Options for Local Variable Prefixes: Analysis

> For the required prefix list, see [Local Variable Naming: Type-Prefixed camelCase](STYLE_GUIDE.md#local-variable-naming-type-prefixed-camelcase) in the main guide.

The broader PowerShell community considers the use of type prefixes on local variables a **"matter of taste"** for private variables. Some style guides recommend plain camelCase (e.g., `$message`, `$count`) as a cleaner, more modern approach that aligns with .NET naming conventions. Below is a comparison of the two approaches for context:

| Option | Description | Pros | Cons |
| --- | --- | --- | --- |
| **1. Type Prefixes** (e.g., `$strMessage`, `$intCount`) | Hungarian-style notation **(required by this style guide)** | • Immediate type visibility in plain text • Critical in v1.0 without IDE support • Reduces runtime type errors • Self-documenting in large functions | • Increases visual noise • Feels dated in modern editors • **Intentionally descriptive variable names** (team-only shorthand is forbidden) |
| **2. Plain camelCase** (e.g., `$message`, `$count`) | Community alternative **(not permitted in this codebase)** | • Cleaner, more modern aesthetic • Aligns with .NET naming simplicity • Shorter, easier to type | • Requires IDE/IntelliSense for type clarity • Risk of confusion in complex logic • Less resilient in plain-text review |

**This style guide requires type prefixes (Option 1) in all code.** Plain camelCase is a valid community alternative, but it is **not permitted** in this codebase. The clarity benefit of type prefixes outweighs verbosity regardless of target PowerShell version, as IDE support cannot always be assumed and the prefixes provide immediate type context in any environment.

---

### Summary: Naming as Defensive Architecture

The author's naming conventions are not merely stylistic—they form a **defensive architecture** that:

1. **Eliminates ambiguity** through full explicit names.
2. **Future-proofs** against command evolution.
3. **Provides immediate type context** via type prefixes.
4. **Ensures deterministic behavior** through explicit scoping.

This results in code that is **self-documenting**, **resilient to change**, and **immediately comprehensible** to any PowerShell practitioner—regardless of their familiarity with the specific script.

---

## Documentation Rationale

> For documentation rules and examples, see [Documentation and Comments](STYLE_GUIDE.md#documentation-and-comments) in the main guide.

### Overview of Documentation Philosophy

The author treats **documentation as a first-class citizen** of the codebase, embedding comprehensive, structured, and immediately actionable information directly within every function—regardless of scope, complexity, or visibility. This is not an afterthought but a **core engineering principle**: code **MUST** be **self-explanatory** to any consumer, even in the absence of external manuals, IDE tooltips, or prior knowledge. The documentation strategy is **v1.0-native** in compatible scripts, relying exclusively on PowerShell's original comment-based help system (introduced in v1.0) without dependence on newer features like `[CmdletBinding()]`, `Get-Help` enhancements in v2.0+, or external XML help files. In scripts requiring modern PowerShell due to dependencies, the author incorporates these newer help features as appropriate.

Every function—**including nested private helpers**—receives **identical treatment** in documentation rigor. This creates a **uniform information density** across the entire script, enabling rapid onboarding, debugging, and maintenance. The documentation serves three distinct audiences:

1. **End users** (via `Get-Help`)
2. **Script maintainers** (via inline context)
3. **Code reviewers** (via complete behavioral contracts)

---

### Script-Level Help Placement

> For the rules and a header example, see [Script-Level Help Placement](STYLE_GUIDE.md#script-level-help-placement) in the main guide.

An empty line separates leading non-help comments from the help topic. When a function declaration follows the help directly, two empty lines distinguish script help from help attached to the function. A line containing only `#` still belongs to the contiguous comment block. PowerShell can treat an adjacent `#requires` directive after single-line help as part of the final help section. An empty line breaks the contiguous comment block and keeps the directive out of the help text. [Microsoft guidance on comment-based help](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_comment_based_help?view=powershell-5.1)

PowerShell allows comments above `using` statements, so script help can lead while `using` still precedes the parameter block. An Authenticode signature occupies the end of a signed script. Placing help in the header works with that layout. [Using statement order](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_using?view=powershell-5.1) · [Microsoft guidance on signing scripts](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_signing?view=powershell-5.1)

### Comment-Based Help Spacing

> For the spacing rule, see [Comment-Based Help Spacing](STYLE_GUIDE.md#comment-based-help-spacing) in the main guide.

Dense comment-based help blocks are technically valid, but they make section
boundaries harder to scan. A single comment blank line between top-level help
sections preserves the complete inline help contract while giving readers a
reliable visual rhythm for `.SYNOPSIS`, `.DESCRIPTION`, `.PARAMETER`,
`.EXAMPLE`, `.INPUTS`, `.OUTPUTS`, and `.NOTES`.

The rule uses a line containing only `#` instead of a true empty physical line
because the separator remains part of the comment-based help block. This keeps
the source visually separated without implying a break in the help content, and
it preserves predictable `Get-Help` rendering across Windows PowerShell and
PowerShell 7+.

---

### Parameter Documentation Placement: Strategic Choice

> For the parameter documentation rule, see [Parameter Documentation Placement: Strategic Choice](STYLE_GUIDE.md#parameter-documentation-placement-strategic-choice) in the main guide.

The rationale for centralizing parameter help in the comment-based help block:

- **Single source of truth** → reduces maintenance drift
- **v1.0 compatibility** → avoids v2.0+ parameter attributes
- **Clarity in examples** → full context in one place

**Alternative considered (but not used)**: Inline comments above each parameter:

```powershell
param (
    # Reference to store the result object
    [ref]$ReferenceToResultObject,
    # Array to store extra strings
    [ref]$ReferenceToExtraStrings
)
```

- **Pros**: Immediate proximity
- **Cons**: Risk of desync, visual noise

The choice prioritizes **consistency and maintainability**.

---

### Help Format Options: Comparison

> For the help format rule and v1.0 compatibility warning, see [Help Format Options: Comparison](STYLE_GUIDE.md#help-format-options-comparison) in the main guide.

The author uses **single-line comments** (`# .SECTION`) rather than **block comments** (`<# ... #>`).

| Format | Pros | Cons |
| --- | --- | --- |
| **Single-line (`#`)** | • Granular editing • Clear in diff tools • No escaping issues • Works in **all** PowerShell versions including v1.0 | • More vertical space • Slightly more typing |
| **Block (`<# ... #>`)** | • Compact • Modern aesthetic | • **Not supported in PowerShell v1.0** (causes parser error) • Harder to edit individual lines • Risk of malformed blocks |

**Finding**: Only **single-line comments** (`#`) are compatible with PowerShell v1.0. Block comments (`<# ... #>`) are valid in PowerShell v2.0+ and are discoverable by `Get-Help` in those versions, but they **MUST NOT** be used when v1.0 compatibility is required. The single-line format is **required** for the v1.0 compatibility goal.

---

### Private/Internal Helper Function Documentation

> For the private/internal helper documentation rules, see [Private/Internal Helper Function Documentation](STYLE_GUIDE.md#privateinternal-helper-function-documentation) in the main guide.

Private/internal helper functions receive the same full comment-based help treatment as public/exported functions. However, without an explicit banner distinguishing them, a reader examining a function file in isolation cannot tell whether it is part of the stable public API or an internal implementation detail. This matters because:

1. **Drift between file presentation and actual API surface.** When a helper's comment-based help looks identical to a public function's help, consumers may treat it as a supported entry point. If the function is later renamed, restructured, or removed during internal refactoring, those consumers encounter unexpected breakage.
2. **Positional contracts differ in stability.** A public function's positional parameter ordering is a stable contract; an internal helper's ordering may be changed freely as the implementation evolves. Explicitly labeling the positional documentation as an internal-caller contract prevents external callers from relying on ordering that was never guaranteed.
3. **Module manifests are not the only scoping mechanism.** While `FunctionsToExport` in a module manifest (`.psd1`) is the primary mechanism in module-based code, the concept of private/internal helpers is broader: standalone scripts, multi-function `.ps1` files, and v1.0-targeted code all have internal helpers that are not governed by a manifest. The banner rule therefore applies at the `[All]` scope.

The review distinction behind this rule is between module-specific implementation glue and vendored reusable helpers. A helper that exists only so one script, module, or tool can do its work is an implementation detail even when it has excellent help. A vendored helper, by contrast, may be kept unexported by a consuming module while still carrying a stable, versioned, reusable contract of its own. Export visibility and API stability are therefore related but not identical.

`FunctionsToExport` and `Export-ModuleMember` control which members a module exports to callers. They do not prove that a reusable helper is unstable, and they do not hide source code or prevent a reader from copying, reviewing, or invoking an unexported implementation. This is why a function omitted from `FunctionsToExport` remains a private-helper signal for module-specific code, but not an absolute classification rule for vendored/distributable helpers.

The exemption test uses two signals together: a per-function `#region License` block and clear cross-project reuse intent. The license region is strong evidence that the function is carried as a distributable unit with its own provenance, but it is not enough by itself because boilerplate can be copied without a real reusable contract. Conversely, a `Version:` line alone is insufficient because ordinary internal helpers also carry version metadata for change tracking. If reuse intent is unclear in review, the author should either document the distributable intent or apply the private-helper banner and internal-caller positional wording.

The banner is deliberately placed at the top of `.NOTES` so it is the first thing a reader encounters after the behavioral documentation sections. It does not reduce documentation quality; it adds a single, high-signal annotation that protects both the author's refactoring freedom and consumers' expectations.

---

### Function and Script Versioning: Revision Counting

> For the normative revision rule, see [Function and Script Versioning](STYLE_GUIDE.md#function-and-script-versioning) in the main guide.

The `.NOTES` version is consumed by `[System.Version]` comparison and used as provenance for a distributable function or script. A nondeterministic `Revision` value can make otherwise ordered versions ambiguous or incorrectly ordered, so the reset and increment calculation is a **MUST** rather than a **SHOULD**. RFC 2119 reserves imperatives for interoperation requirements and behavior whose inconsistency can cause harm; ambiguous version ordering is that kind of harm. The requirement is scoped to the calculation performed when a version is assigned or updated. It does not dictate how often a project publishes or versions a function or script.

`Revision` is the lowest-precedence component in the repository's `[System.Version]`-compatible `Major.Minor.Build.Revision` policy. It resets to `0` whenever any higher-order component changes: `Major`, `Minor`, or `Build`. If the previously published version already carries the same `Major.Minor.Build` at revision `N`, the next published same-day update for that same function or script uses `N + 1`. This is repository policy, informed by Semantic Versioning's reset-by-higher-precedence pattern by analogy and applied to the lowest-precedence `System.Version` component.

The **previously published version** is the most recent `.NOTES` version published for that same distributable function or script before the current change. In pull-request workflows, that means the version recorded on the base branch the change merges into. Because the base branch can receive other changes before a pull request merges, evaluate the value when finalizing the change rather than when starting branch work. If automated merge machinery, such as a merge queue, changes the target branch after finalization, treat any resulting provenance drift as follow-up work instead of complicating the author-facing rule. For a brand-new function or script, there is no previously published version, so `Revision` starts at `0`.

For a direct release versioned without a repository target branch, a delivery message that names the version, a retained copy of the sent file with its `.NOTES` version, or a local release note can provide the record of what was supplied. An author can keep that record with ordinary delivery materials.

An unlanded copy supplied for use and a different same-day update can receive the same version if both are calculated from the same target-branch baseline and use the same `Major.Minor.Build`. A record of the early delivery identifies what was sent and leaves the target-branch baseline unchanged. If consumers use one version history for repository and direct deliveries, you can avoid this collision by supplying the exact copy from the target branch after the change lands.

---

### Summary: Documentation as Complete Specification

The documentation system is **comprehensive and complete**:

- **Zero ambiguity** in function contracts
- **Full behavioral coverage** including failure modes
- **Immediate usability** via `Get-Help` in any PowerShell v1.0+ host
- **Self-contained** — no external help files required
- **Future-proof** — versioned, example-rich, and example-driven

This is not merely "good documentation"—it is **executable specification**. A developer could **delete the implementation** and **reconstruct correct behavior solely from the help blocks and examples**.

The author has elevated documentation from a **maintenance task** to a **core reliability mechanism**, ensuring the code remains understandable, debuggable, and maintainable across decades and environments.

---

## Function Design Rationale

> For function rules and templates, see [Functions and Parameter Blocks](STYLE_GUIDE.md#functions-and-parameter-blocks) in the main guide.

### Overview of Function Architecture

Functions **MUST** be designed as **atomic, reusable tools** with a single, well-defined purpose. Every function **MUST** be a **self-contained unit of execution** that accepts input, performs a transformation or validation, and produces a **predictable, deterministic output**. This design philosophy is rooted in **PowerShell v1.0 constraints** for compatible scripts and deliberately avoids any feature introduced in v2.0 or later in those cases. The result is a **robust, portable, and highly maintainable** codebase that operates identically across all PowerShell versions from 1.0 onward when feasible. However, in scripts with external dependencies requiring newer versions (e.g., modern modules), the author incorporates appropriate features like pipeline processing or structured error handling.

The characteristic pattern of this architecture in v1.0-targeted scripts is the **complete absence** of:

- `[CmdletBinding()]` and `[OutputType()]` attributes
- `begin`, `process`, or `end` blocks
- Common parameters (`-Verbose`, `-Debug`, `-WhatIf`, etc.)
- Pipeline-aware processing
- Structured error handling (`try/catch`)

Instead, the author relies on **v1.0-native constructs**:

- Simple `function` keyword
- Formal `param()` blocks
- Strong typing
- Explicit `return` statements
- Reference parameters (`[ref]`) for outputs that need to modify caller variables

This creates a **C-style procedural model** within PowerShell, prioritizing **control flow predictability** over pipeline composability.

---

### Advanced Feature Emulation (v1.0-Native)

In v1.0 scripts, the author **emulates modern features** using v1.0 constructs:

| Modern Feature | v1.0 Emulation |
| --- | --- |
| `[CmdletBinding()]` | Comment-based help + strong typing |
| `-WhatIf` support | Not applicable (no state change) |
| `SupportsShouldProcess` | N/A |
| `[OutputType()]` | Documented in `.OUTPUTS` |
| Parameter validation | Strong typing + manual checks |

---

### Options for Return Mechanism: Comparison

The use of explicit `return` vs. implicit output represents a **philosophical choice**:

| Approach | Pros | Cons |
| --- | --- | --- |
| **Explicit `return` (current)** | • Full control • No accidental output • v1.0 compatible • Clear contract | • Not pipeline-friendly • Verbose |
| **Implicit output (modern)** | • Pipeline composable • Concise | • Risk of extra objects • Requires v2.0+ for safety |

**Conclusion**: The explicit `return` pattern is **correct and optimal** for v1.0-targeted, non-pipeline tools.

---

### Caller-Owned Objects and Derived Metadata Rationale

> For the corresponding normative rule, see [Caller-Owned Objects and Derived Metadata](STYLE_GUIDE.md#caller-owned-objects-and-derived-metadata) in the main guide.

An ordinary parameter or pipeline input can give the function and the caller references to the same object. Adding a helper property can therefore change what the caller sees. Reusing the input can cause a duplicate-member error on a later call, and forcing replacement can overwrite caller data on the first call. An in-place mutator's help lets callers account for both effects before reusing an object. [Add-Member](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.utility/add-member?view=powershell-7.5)

The wrapper gives the derived value its own field. `InputObject` still refers to the caller's object. A shallow copy likewise shares any nested references it copies. For example, if the input contains a mutable list, changing that list through the wrapper or shallow copy changes the list seen by the caller. Copy the list if the function needs to edit it, and copy any mutable elements that the edit will reach. A retained wrapper keeps its input reachable while its `InputObject` reference is live. A result that needs only the derived scalar can omit that reference.

The association determines whether metadata is shared. Given two distinct objects that compare equal, followed by the first object again, per-occurrence wrappers produce three results in input order. A reference-identity index has two entries and reuses the first entry when it sees the first object again. A value-keyed index can have one entry for all three occurrences. An ordinary hashtable can combine distinct objects that have the same hash and compare equal. `[object]::ReferenceEquals` compares the references it receives. PowerShell can unwrap `PSObject` arguments before passing them to the method. Two `Add-Member -PassThru` results can share an underlying object and carry different members. A direct call can report that their references match. For an index keyed by wrapper identity, verify that both stored and lookup keys reach the comparison as wrapper references. Each scan can examine all stored references, so it is suitable for a small index. [Hashtable](https://learn.microsoft.com/en-us/dotnet/api/system.collections.hashtable?view=net-10.0) · [Object.ReferenceEquals](https://learn.microsoft.com/en-us/dotnet/api/system.object.referenceequals)

---

### Enforcing Subset-Only Positional Contracts in Modern Functions

> For the corresponding normative rule, see [Positional Parameter Support](STYLE_GUIDE.md#positional-parameter-support) in the main guide.

When `[CmdletBinding()]` is declared without specifying `PositionalBinding`, PowerShell defaults to `PositionalBinding = $true`. This default silently assigns positional slots to **every** declared parameter in the order they appear in the `param()` block. The implicit assignment has two consequences:

1. **Parameter reordering or insertion creates breaking changes.** If a maintainer adds a new parameter between existing ones, or reorders the `param()` block, every positional caller that relied on the original declaration order will silently bind arguments to the wrong parameters. Because the binding change is invisible at the call site, it is difficult to detect during code review or testing.
2. **Documentation/implementation mismatch.** When `.NOTES` documents only a subset of parameters as positional (e.g., `Position 0: InputMode`, `Position 1: OutputPath`) but the runtime actually permits positional binding for all parameters, callers may unknowingly pass values to unintended parameters. This silent divergence between the documented contract and the runtime behavior undermines trust in the function's interface.

`PositionalBinding = $false` eliminates both risks by requiring the author to opt in to positional binding explicitly via `[Parameter(Position = N)]` on each intended positional parameter. Parameters without an explicit `Position` attribute become name-only, regardless of their declaration order.

---

### One Positional Write Cmdlet Message/Payload Argument

> For the corresponding normative rule, see [Positional Parameter Support](STYLE_GUIDE.md#positional-parameter-support) in the main guide.

The guide keeps the general preference for named arguments at call sites, but it treats one positional message/payload argument to a small allow-list of `Write-*` cmdlets as an idiomatic syntax exception. Microsoft Learn shows positional message/payload examples for these cmdlets and also uses named-parameter examples on some pages. It also shows the mixed shape the guide endorses: one positional message plus named options, such as `Write-Error "Invalid object" -ErrorId B1 -TargetObject $_` and `Write-Warning "This is only a test warning." -WarningAction Inquire`.

PSScriptAnalyzer's `PSAvoidUsingPositionalParameters` rule is documented as an Information-severity rule that detects commands called with three or more positional parameters. The guide cites that documented threshold rather than asserting exact runtime behavior, and the exception remains intentionally narrower than the general named-argument preference.

The first message/payload parameter is not named consistently across the relevant command family:

| Cmdlet | First message/payload parameter for the discussed form | `-Message` binding | Availability and boundary notes |
| --- | --- | --- | --- |
| `Write-Verbose` | `-Message` at Position 0 | Real parameter | Listed in the archived Windows PowerShell 1.0 cmdlet set; covered by the syntax exception when otherwise permitted. |
| `Write-Warning` | `-Message` at Position 0 | Real parameter | Listed in the archived Windows PowerShell 1.0 cmdlet set; covered by the syntax exception when otherwise permitted. |
| `Write-Debug` | `-Message` at Position 0 | Real parameter | Listed in the archived Windows PowerShell 1.0 cmdlet set; covered by the syntax exception when otherwise permitted. |
| `Write-Error` | Default `NoException` parameter set: `-Message` at Position 0 | Real parameter | Listed in the archived Windows PowerShell 1.0 cmdlet set; only the default message form is covered. `-Exception` and `-ErrorRecord` are also Position 0 in other parameter sets, but those payloads are outside this syntax exception. |
| `Write-Information` | `-MessageData` at Position 0 | `Message` and `Msg` aliases | Introduced with the Information stream in Windows PowerShell 5.0; covered only for targets that support it and when otherwise permitted. `-Tags` is cmdlet-specific. |
| `Write-Output` | `-InputObject` at Position 0 | No `-Message` parameter or alias | Listed in the archived Windows PowerShell 1.0 cmdlet set; not covered. Use remains governed by the guide's output and success-stream rules. |
| `Write-Host` | `-Object` at Position 0 | `Message` and `Msg` aliases | Listed in the archived Windows PowerShell 1.0 cmdlet set; discussed only for parameter-name comparison because the guide prohibits `Write-Host`. |

This variation is why the guide does not adopt a blanket "always `-Message`" rule. Such a rule would be wrong for `Write-Information`, meaningless for `Write-Output`, and misleading for `Write-Host`, which remains prohibited.

Additional options should be named regardless of whether they are cmdlet-specific or common parameters. `-Category`, `-ErrorId`, and `-TargetObject` are `Write-Error` parameters; `-Tags` is a `Write-Information` parameter. `-WarningAction` and, on PowerShell 5.0+, `-InformationAction` are common parameters supported by the target runtime rather than parameters specific to `Write-Warning` or `Write-Information`, but the same "name additional options" guidance applies.

`Write-Information` writes structured data to the Information stream and is distinct from the prohibited `Write-Host`, which the guide bans for host-only display. Allow-listing `Write-Information` when the target runtime supports it therefore does not conflict with prohibiting `Write-Host`.

Excluding `Write-Output` from this idiom does not create a named-parameter requirement for `Write-Output` calls. Any use of `Write-Output` remains governed by the guide's output and success-stream rules, including the preference for returning or emitting success-stream objects according to the surrounding function model.

`Write-Progress` is also outside the exception. Its positional parameters (`Activity` at Position 0, `Status` at Position 1, and `Id` at Position 2) describe progress state rather than a simple one-message/payload idiom.

For availability, use the archived Windows PowerShell 1.0 cmdlet list as archived evidence that `Write-Output`, `Write-Error`, `Write-Warning`, `Write-Verbose`, `Write-Debug`, and `Write-Host` existed in that runtime. `Write-Information` and the Information stream were introduced in Windows PowerShell 5.0. The current `about_Output_Streams` table is useful stream documentation, but it should not be used by itself to infer cmdlet availability because it documents output streams and associated write cmdlets, not the full historical cmdlet set for every target runtime.

---

### ValidateRange for Constrained Numeric Parameters

> For the corresponding normative rule, see ["Modern Advanced" Functions/Scripts: Parameter Validation and Attributes (`[Parameter()]`)](STYLE_GUIDE.md#modern-advanced-functionsscripts-parameter-validation-and-attributes-parameter) in the main guide.

`[ValidateRange(min, max)]` shifts validation of constrained numeric inputs from runtime logic to the parameter-binding phase. This has several practical benefits:

1. **Fail-fast with clear diagnostics.** When a caller passes an out-of-range value, PowerShell raises a descriptive `ParameterBindingValidationException` before the function body executes. Without the attribute, the invalid value propagates into downstream logic where it may trigger a confusing or misleading error far from the root cause—for example, a negative retry count silently bypassing a retry loop, or a percentage above 100 producing nonsensical progress output.

2. **Single source of truth for the valid domain.** Encoding the constraint in the attribute declaration keeps the contract visible in `Get-Help` output and in the parameter block itself, rather than burying it in conditional checks scattered through the function body. This improves discoverability for both human readers and LLM-based coding agents.

3. **Consistency with other validation attributes.** The style guide already recommends `[Parameter(Mandatory = $true)]` and `[ValidateNotNullOrEmpty()]` for similar fail-fast goals. `[ValidateRange()]` extends this principle to numeric domains and follows the same design rationale: catch invalid input at the boundary, not in the interior.

**Choosing bounds:**

- When the domain is naturally bounded on both sides (e.g., a percentage from 0 to 100, or a port number from 1 to 65535), both bounds should be explicit.
- When only a lower bound is meaningful (e.g., a retry count that must be non-negative but has no principled maximum), the upper bound should be the type's maximum value (`[int]::MaxValue`, `[double]::MaxValue`, etc.). This preserves the fail-fast benefit for the lower bound without imposing an artificial ceiling.

**Motivating examples of delayed failures without `[ValidateRange()]`:**

- A `$RetryCount` parameter set to `-1` silently bypasses a standard retry loop (`for ($i = 0; $i -lt $RetryCount; $i++)`) because the condition is immediately false, so the function fails on the first attempt with no retries—and the resulting error blames the downstream operation, not the invalid argument.
- A `$TimeoutSeconds` parameter set to `0` is passed to `Start-Sleep`, which silently returns immediately, causing the function to report "timed out" on first check rather than explaining that the timeout value was invalid.
- A `$PercentComplete` parameter set to `200` is passed to `Write-Progress`, which either displays a misleading progress bar or throws a cryptic error depending on the PowerShell host.

In each case, `[ValidateRange()]` would have surfaced the real problem—an out-of-range argument—at parameter binding with a clear, actionable message.

---

### Summary: Function Design as Reliability Engineering

The function and parameter block design represents **reliability engineering at the architectural level**:

- **Atomic operations** with clear contracts
- **Strong typing** for fail-early validation
- **Explicit returns** for deterministic output
- **Reference parameters** for complex state only when write-back is needed
- **Positional support** for usability
- **Pipeline avoidance** for control in v1.0 cases

This creates **industrial-grade script components** that can be:

- Dropped into any PowerShell v1.0+ environment when compatible
- Understood without documentation (though documentation is provided)
- Maintained decades later
- Integrated into larger systems with confidence

The absence of modern features in v1.0 scripts is not a limitation—it is **evidence of mastery** over the v1.0 platform and a deliberate choice for **maximum reliability**.

---

## Error Handling Rationale

> For error handling rules and patterns, see [Error Handling](STYLE_GUIDE.md#error-handling) in the main guide.

### Executive Summary: Error Handling Philosophy

The author implements a **complete, v1.0-native error handling system** in compatible scripts that is **fail-controlled, deterministic, and self-diagnosing**. This is not a workaround for missing `try/catch` (introduced in v2.0) but a **deliberately engineered reliability layer** that:

1. **Suppresses terminating and non-terminating errors** to prevent script abortion
2. **Detects error occurrence** with 100% accuracy using reference-based comparison
3. **Preserves error context** for downstream analysis
4. **Restores original state** after error-prone operations
5. **Communicates anomalies** via the Warning stream when logic reaches "impossible" states

The system is **atomic**—each error-prone operation is isolated, measured, and reported independently. This creates a **diagnostic breadcrumb trail** that enables root cause analysis even in production environments where verbose output is disabled. In scripts requiring modern PowerShell (e.g., due to module dependencies), the author switches to try/catch and other structured mechanisms for improved readability and functionality.

---

### Comparison with Modern Alternatives

| Feature | v1.0 Implementation | v2.0+ Equivalent |
| --- | --- | --- |
| Error suppression | `trap { }` + preference toggle | `try/catch` with `-ErrorAction Stop` |
| Error detection | Reference comparison | `catch` block execution |
| State management | Manual preference restore | Automatic scope exit |
| Anomaly reporting | `Write-Warning` | `Write-Warning` (same) |

The v1.0 pattern is **functionally equivalent** but **more verbose** and **duplicate-prone**.

Modern `try/catch` handles terminating errors. A cmdlet's non-terminating error does not enter `catch` unless the command's effective error action escalates it; `-ErrorAction Stop` makes that behavior explicit at the operation that the catch handles. This avoids relying on a caller's `$ErrorActionPreference`. The [PowerShell error-handling documentation](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_error_handling?view=powershell-7.6) describes the escalation. Issue probes on Windows PowerShell 5.1.26100.9818, Windows PowerShell 7.6.9, and Linux PowerShell 7.4.6 showed explicit `-ErrorAction Stop` entering `catch` under all tested preference values; without it, the cmdlet failure reached `catch` only when the preference was `Stop`. The separate macOS PowerShell Core 7.6.9 run also observed plain `Write-Error` continue inside `try` under `Continue` and `SilentlyContinue`, while `Write-Error -ErrorAction Stop` reached `catch` under both. These results are bounded to the tested commands and runtimes; they do not change the documented non-throwing contract for catches that intentionally handle a failure without rethrowing.

---

### Cause-Specific Results in Non-Throwing Catches

> For the normative rule, see [Cause-Specific Results in Non-Throwing Catches](STYLE_GUIDE.md#cause-specific-results-in-non-throwing-catches) in the main guide.

A non-throwing helper's result is part of its public contract. A cause-specific value such as `MissingItem` is truthful only when the caught error from the operation supports that cause. A broad catch that maps access denial or an I/O failure to `MissingItem` can send the caller toward the wrong repair. Match a typed exception or a command-specific documented identifier; keep the protected operation narrow when other calls could raise the same type. Do not parse localized message text or perform a second query to guess what the first failure meant.

A generic failure result remains useful when callers do not need a finer distinction. It preserves the non-throwing contract without pretending that every exception has the same cause. Debug diagnostics can include a safe exception type, but they do not repair an inaccurate result. Avoid raw paths and other sensitive values in diagnostic output. PowerShell documents [typed catch behavior](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_try_catch_finally?view=powershell-7.5), and the [ItemNotFoundException API](https://learn.microsoft.com/en-us/dotnet/api/system.management.automation.itemnotfoundexception?view=powershellsdk-7.4.0) identifies the command-level not-found category used in the example.

---

### Summary: Error Handling as Diagnostic Instrumentation

The error handling system is a **masterclass in v1.0 reliability engineering**:

- **Fail-controlled** — never crashes
- **Self-diagnosing** — detects errors with certainty
- **State-preserving** — restores environment
- **Comprehensive** — preserves full error context
- **Production-safe** — warnings for impossible states

This is not "working around" v1.0 limitations — it is **exploiting v1.0 mechanics to achieve enterprise-grade reliability**. The system transforms potentially fatal failures into **predictable, analyzable status codes** while maintaining **zero host output** in normal operation.

The only identified weakness is **helper function duplication**, which **SHOULD** be consolidated into shared nested definitions to eliminate maintenance risk. With this single improvement, the error handling system would achieve **perfect reliability scoring** across all PowerShell versions.

---

## Language Interop Rationale

> For interop rules and patterns, see [Language Interop, Versioning, and .NET](STYLE_GUIDE.md#language-interop-versioning-and-net) in the main guide.

### Executive Summary: Interop and Versioning Strategy

The author employs a **sophisticated, version-aware interoperability layer** that seamlessly bridges **PowerShell v1.0 scripting** with **.NET Framework capabilities** while maintaining **strict backward compatibility** and **deterministic behavior** across all PowerShell versions from 1.0 to modern releases in compatible scripts. This is achieved through:

1. **Runtime version detection** via a dedicated helper function
2. **Conditional execution paths** based on detected PowerShell version
3. **Progressive enhancement** — using advanced .NET types only when available
4. **Graceful degradation** — falling back to simpler types when modern features are absent
5. **Explicit .NET interop** with full documentation of rationale

The strategy transforms potentially version-breaking operations (e.g., handling large numbers) into **resilient, self-adapting code** that works identically whether running on PowerShell 1.0, 3.0, or 7.x. In scripts with dependencies requiring newer PowerShell, version detection is minimized or omitted in favor of assuming the required features.

---

### String Comparison for Keys and Identity

> For the normative rule, see [String Comparison for Keys and Identity](STYLE_GUIDE.md#string-comparison-for-keys-and-identity) in the main guide.

PowerShell's default string operations are convenient for ordinary scripting, but convenience defaults do not define every identity contract. Hashtable keys and common comparison operators ignore letter case; case-sensitive operators still use linguistic comparison under normal globalization. Linguistic equivalence can treat different Unicode sequences as equal. That behavior is useful for language-aware text and unsafe when exact identity, deduplication, or lookup determines persisted keys or security decisions.

An ordinal comparer makes the identity rule explicit for a dictionary index, and `StringComparison.Ordinal` does the same for equality. Normalize or case-fold only when the consumer's own contract requires it. A configuration hashtable or splatting map remains case-insensitive when that is the intended contract; configuration-derived exact identities still need explicit comparison.

PowerShell 7 and Windows PowerShell 5.1 use different default hashtable comparer behavior, and runtime globalization mode or ICU/NLS backend can also affect linguistic results. These differences support documenting explicit comparisons and recording the actual validation environment. The PowerShell 2+ example is not an all-version syntax mandate; older targets still need a supported construction form.

---

### Ordering Distinct String Keys

> For the normative rule, see [Ordering Distinct String Keys](STYLE_GUIDE.md#ordering-distinct-string-keys) in the main guide.

An exact-key collection can retain different strings that compare equal under a linguistic sort. `Sort-Object -CaseSensitive` can distinguish letter case while leaving canonically equivalent Unicode sequences tied. A stable sort preserves input order within a tie, so reversing the input can reverse those keys in the output. [PowerShell sorting](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.utility/sort-object#parameters) and [.NET linguistic comparisons](https://learn.microsoft.com/en-us/dotnet/standard/base-types/best-practices-strings#linguistic-string-comparisons) describe these behaviors.

An ordinal tie-breaker compares the original UTF-16 code units. Canonical normalization can collapse the two spellings to the same sequence and leave them tied. The tie-breaker only affects pairs the primary comparer treats as equal. The primary comparer still determines the order of other pairs, which can vary with the culture, runtime, and globalization backend. [Ordinal comparison](https://learn.microsoft.com/en-us/dotnet/api/system.stringcomparer.ordinal) and [.NET globalization and ICU](https://learn.microsoft.com/en-us/dotnet/core/extensions/globalization-icu) describe these comparison rules.

---

### Type Conversion Safety Chain

> For .NET interop patterns, see [.NET Interop Patterns: Safe and Documented](STYLE_GUIDE.md#net-interop-patterns-safe-and-documented) in the main guide.

The author implements a **defense-in-depth conversion chain** for numeric strings:

```powershell
# 1. Try int32 (safe, fast)
# 2. If overflow → try int64
# 3. If still overflow and PS v3+ → try BigInteger
# 4. If still overflow or PS v1.0 → try double
# 5. If all fail → treat as non-numeric
```

Each step uses the **atomic error handling pattern** (trap + preference toggle + reference comparison) to:

- Attempt conversion
- Detect failure
- Preserve original error
- Return `$false` without throwing in this numeric fallback chain.
  The `ConvertTo-ExampleType` example reports a failed cast with integer `-1`.

---

### Version-Aware Fallback Logic

> For version detection, see [Runtime Version Detection: `Get-PSVersion`](STYLE_GUIDE.md#runtime-version-detection-get-psversion) in the main guide.

Functions use version detection to **bypass expensive checks** when possible:

```powershell
if ($PSVersion -eq ([version]'0.0')) {
    $versionPowerShell = Get-PSVersion  # Detect if not provided
} else {
    $versionPowerShell = $PSVersion     # Use caller-provided value
}
```

**Benefits**:

- **Performance optimization** → skip version detection if caller knows runtime
- **Flexibility** → supports both interactive and scripted use
- **Defensive programming** → default case handles unexpected input

---

### Modernization Path (v2.0+)

If v1.0 compatibility were not required, the author would likely:

1. **Replace manual version detection** with `#requires -Version 3.0`
2. **Use `[bigint]` PSCustomObject** instead of `BigInteger` (PS v7+)
3. **Leverage `-split` operator** with `[regex]::Escape()` for literal splits
4. **Add `[ValidateScript()]` attributes** for input validation

---

### Summary: Interop as Adaptive Resilience

The language interop and versioning strategy represents **adaptive resilience engineering**:

- **Version detection** → knows its environment
- **Progressive enhancement** → uses best available tools
- **Graceful degradation** → never fails due to missing features
- **Explicit .NET usage** → documented, safe, and v1.0-compatible
- **Provider-agnostic paths** → deterministic across environments

This creates code that:

- Works on **PowerShell 1.0** with basic functionality
- **Automatically upgrades** performance/precision on newer runtimes
- **Never crashes** due to version differences
- **Self-documents** its capabilities and limitations

The system transforms version fragmentation from a liability into a **non-issue** — the script simply **does the right thing** regardless of where it runs.

---

## Output and Streams Rationale

> For output rules and patterns, see [Output Formatting and Streams](STYLE_GUIDE.md#output-formatting-and-streams) in the main guide.

### Executive Summary: Output Discipline

The author enforces a **zero-tolerance policy for uncontrolled output** and implements a **strict, single-typed, stream-isolated communication model**. This is not merely stylistic preference but a **core reliability requirement** driven by the function's role as a **reusable tool** in **v1.0 PowerShell environments** when applicable.

All output follows **three key principles**:

1. **Single output type** — only one kind of object ever leaves the function
2. **Explicit stream routing** — each message type uses exactly one stream
3. **No host pollution** — no output appears unless explicitly requested

This creates a **predictable, composable, and debuggable** interface that works identically whether the function is called interactively, from a script, or within a larger pipeline. In modern-dependent scripts, additional streams like Verbose or Debug are used as needed.

---

### Diagnostic Purpose and Operational Progress

> For the normative rule, see the diagnostic-stream requirement in [Modern Advanced Function/Script Requirements](STYLE_GUIDE.md#rule-modern-advanced-functionscript-requirements-v20) in the main guide.

Choosing a stream by purpose preserves a useful diagnostic contract without inventing output to satisfy a per-function quota. Verbose progress helps an operator follow work that reads or changes real resources. Debug output helps investigate internal state or a handled failure. A pure predicate can return its result silently when no message makes the result clearer. Define-only library loading should also stay silent so that importing definitions does not pollute a caller's success stream.

Test setup and helpers follow the same distinction. A test may capture success output and diagnostic streams independently when asserting the output contract. `Write-Verbose` and `Write-Debug` already honor the caller's preference controls. Manually changing those preferences can hide messages the caller requested. Keep messages on their selected streams, preserve error propagation, and apply the sensitive-data restrictions to both diagnostic streams.

Caller settings that stop or prompt can interrupt `Write-Debug`. A bare `throw` in `finally` preserves the original operation error even if the diagnostic is interrupted. Callers can set `$DebugPreference` to `Continue` for unattended runs that need Debug output and continued execution. This is useful on Windows PowerShell hosts where `-Debug` can select a prompting preference.

---

### Format Files: Future-Proof Design Pattern

While not implemented in this v1.0 script, the author's design **anticipates** the use of **`.format.ps1xml` files** for custom object display:

```xml
<!-- Hypothetical modulename.format.ps1xml -->
<Type>
  <Name>ProcessingResult</Name>
  <Members>
    <NoteProperty Name="Status"    Type="int" />
    <NoteProperty Name="Result"   Type="object" />
    <NoteProperty Name="Extras" Type="string[]" />
  </Members>
</Type>
```

**Design considerations**:

- **Raw data preserved** — objects contain full fidelity
- **Display decoupled** — formatting is external
- **Pipeline-safe** — formatting applied only at display time

---

### Modern Stream Capabilities (v2.0+ Context)

In PowerShell v2.0+, the author would likely add:

```powershell
[CmdletBinding()]
param(...)
process {
    Write-Verbose "Attempting operation on $StringToProcess"
    Write-Debug   "Pre-operation error count: $($Error.Count)"
}
```

> **Note:** This example uses `$StringToProcess` for brevity. When the logged variable could contain PII, credentials, or other sensitive data, follow the guidance in [Sensitive Data in Verbose and Debug Streams](STYLE_GUIDE.md#sensitive-data-in-verbose-and-debug-streams).

**Streams enabled**:

- **Verbose** → operational details
- **Debug** → internal state
- **Progress** → long-running operations (not applicable here)

But in **v1.0**, these are **deliberately omitted** — not due to ignorance, but **design constraint**.

---

### JSON Array Boundaries

> For the normative exception, see [Consuming Streaming Functions](STYLE_GUIDE.md#consuming-streaming-functions-the-0-1-many-problem) in the main guide.

Top-level JSON arrays need a separate boundary rule from ordinary function output. `ConvertFrom-Json -NoEnumerate` sends an array as one object. Check whether the running command exposes the switch. Store the parsed array, then enumerate it once; another wrapper or a second flattening step can change the distinction between an empty array, a one-element array, and a nested array. In the PS #260 probes, capability-gated parsing retained top-level and nested array boundaries on Windows PowerShell 5.1.26100.9818, Windows PowerShell 7.6.9, and Linux PowerShell 7.4.6. The separate macOS PowerShell Core 7.6.9 run observed `-NoEnumerate` produce one `System.Object[]` record for each of `[]`, `[1]`, `[1,2]`, and `[[1,2]]`; one loop over the nested result received one inner array of length two. The [official cmdlet reference](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.utility/convertfrom-json?view=powershell-7.6) documents the switch.

---

### Summary: Output as Controlled Interface

The output formatting and stream usage represent **military-grade interface discipline**:

- **Single return type** (`[int]`) → predictable
- **Reference parameters** → complex data without pipeline risk (only for write-back)
- **Warning stream** → diagnostic beacon for impossible states
- **Host stream** → completely sealed
- **Format files** → anticipated for future display needs

This creates a **fortified boundary** between the function and its environment:

- **No data leakage**
- **No side effects**
- **Full diagnostic visibility** when needed
- **Perfect compatibility** with automation, scripting, and interactive use

The absence of `Write-Host` and mixed output types is not a limitation — it is **evidence of mastery** over PowerShell's output model and a deliberate choice for **maximum reliability** in v1.0 environments.

---

## Performance, Security, and Holistic Design Rationale

> For performance, security, and design rules, see [Performance, Security, and Other](STYLE_GUIDE.md#performance-security-and-other) in the main guide.

### Executive Summary: Holistic Design Constraints

The author operates under **three immutable design pillars** that govern every decision in performance, security, and auxiliary behavior:

1. **v1.0 Compatibility** — the code **MUST** run on PowerShell 1.0 without modification when the script's nature allows (e.g., no modern dependencies)
2. **Deterministic Execution** — every path **MUST** produce identical, predictable results
3. **Zero Side Effects** — the function **MUST NOT** alter global state or emit uncontrolled output

These constraints create a **highly constrained optimization space** where performance, security, and maintainability are balanced against **absolute portability**. The result is a **lean, defensive, and self-documenting** implementation that sacrifices micro-optimizations for **macro-reliability**. In dependency-constrained scripts, these pillars adapt to include modern optimizations.

---

### Performance: Measured Pragmatism

The author adopts a **"measure, then optimize"** philosophy, but within v1.0 constraints, **measurement is limited**. No `Measure-Command` or profiling cmdlets exist in v1.0, so performance decisions are based on **algorithmic complexity analysis** and **known PowerShell behavioral characteristics**.

#### Key Performance Characteristics

| Operation | Complexity | Technical Rationale |
| --- | --- | --- |
| **String splitting** | O(n) | `[regex]::Split` with escaped delimiter — linear pass |
| **Type casting loop** | O(1) per attempt, bounded | Bounded by input segments |
| **Error detection** | O(1) | Reference comparison — no array scanning |
| **Version detection** | O(1) | Single `Test-Path variable:\PSVersionTable` |

**Total worst-case complexity**: **O(n)** where *n* is input string length.

#### Performance-Critical Paths

1. **Literal string splitting**

    Uses `[regex]::Escape()` + `[regex]::Split()` instead of `-split` operator
    **Reason**: `-split` is v2.0+; regex method is v1.0-compatible and **faster** for literal splits (no regex engine overhead for metacharacters)

2. **Conditional BigInteger usage**
    Only invoked when:

    - Numeric segment > `[int32]::MaxValue`
    - PowerShell version ≥ 3.0

    **Avoids** costly `BigInteger` allocation in v1.0/v2.0 environments

3. **Short-circuit processing**

   On first successful parse, **excess segments are stored** and processing halts

   Prevents unnecessary type conversion attempts

#### Performance Trade-offs

| Trade-off | Decision | Technical Justification |
| --- | --- | --- |
| **Script vs. Pipeline** | Script constructs (`foreach`) | Avoids pipeline overhead; v1.0 has no optimized pipeline |
| **Regex vs. String methods** | Regex for splitting | `[regex]::Escape()` ensures literal behavior; `String.Split()` has different empty-string semantics |
| **Early version detection** | Optional `$PSVersion` parameter | Caller can skip `Get-PSVersion` if known → saves one `Test-Path` |

**Conclusion**: Performance is **bounded, predictable, and appropriate** for typical use cases. No premature optimization occurs.

---

### Security: Defense-in-Depth by Design

The function processes **untrusted inputs** (e.g., from external sources). The security model is **input-agnostic and side-effect-free**.

#### Security Posture

| Threat Vector | Mitigation | Evidence |
| --- | --- | --- |
| **Injection via string** | Strong typing + safe casting | Type casts fail fast if malformed |
| **Path traversal** | No file system access | Function is pure computation |
| **Memory exhaustion** | Bounded input handling | Max fixed segments + excess string |
| **Information disclosure** | No `Write-Host` | Only Warning stream for anomalies |
| **Privilege escalation** | No external calls | Pure .NET type usage |

#### Secure-by-Default Patterns

1. **No file/registry access** → eliminates path-based attacks
2. **No `Invoke-Expression`** → prevents code injection
3. **No external processes** → no command execution
4. **All .NET interop is read-only** → `[regex]`, `[version]`, `[Numerics.BigInteger]`

#### Credential Handling (Inferred)

While not present, the author's pattern suggests future security handling would use:

```powershell
[Parameter()]
[PSCredential]$Credential
```

With **SecureString** and **never** clear-text storage.

**Design consideration**: The function is **security-neutral** — it neither introduces nor mitigates external risks, but **cannot be exploited** due to its isolated, pure-function design.

---

### Other: Maintainability, Extensibility, and Modernization

#### Maintainability: High Cohesion, Controlled Coupling

| Aspect | Implementation | Benefit |
| --- | --- | --- |
| **Single responsibility** | Targeted operations | Clear contract |
| **No global state mutation** | Only `$global:ErrorActionPreference` (restored) | Predictable |
| **Helper consolidation needed** | Duplicate error functions | **Action item**: nest in parent scope |
| **Versioned internally** | `.NOTES: Version: 1.0.20250218.0` | Change tracking |

#### Extensibility Points

| Extension | Method | v1.0 Compatibility |
| --- | --- | --- |
| **Custom number bases** | Add parameter `[int]$Base = 10` | Yes |
| **Strict mode** | Add switch `[switch]$Strict` | Yes |
| **Output object** | Return `[pscustomobject]` | No (requires v2.0+) |

#### Modernization Path (v2.0+)

If v1.0 compatibility were not required, the author would likely:

```powershell
[CmdletBinding()]
[OutputType([PSCustomObject])]
param(
    [string]$StringToProcess
)
process {
    [pscustomobject]@{
        Status = 0
        Result = $res
        Extras = $extras
    }
}
```

**Benefits**:

- Pipeline-friendly
- `Get-Help` integration
- `-Verbose`/`-Debug` support

**Trade-off**: Breaks v1.0 compatibility

---

### Summary: Performance, Security, and Holistic Design

The **Performance, Security, and Other** aspects reveal a **mature, constrained optimization**:

- **Performance**: Bounded, predictable, and **optimized within v1.0 limits** — no premature micro-optimizations, but **algorithmic efficiency** is excellent.
- **Security**: **Inherently safe** — pure function, no external interfaces, no data leakage. **Cannot be weaponized**.
- **Maintainability**: High, with **one actionable improvement** (consolidate duplicate helpers).
- **Extensibility**: Clear points for future enhancement.
- **Modernization**: Well-defined path to v2.0+ features **without breaking core contract**.

The function is a **minimal, maximalist** design: it does **exactly one thing**, does it **perfectly**, and **refuses to do anything else**. This is the hallmark of **industrial-grade PowerShell tooling** — code that can be deployed in 2006 or 2026 with identical behavior when compatible.

**Final Assessment**: **"Fit for purpose across 18 years of PowerShell evolution."**

---

### Captured State in Long-Lived Closures

> For the normative rules, see [Captured State in Long-Lived Closures](STYLE_GUIDE.md#captured-state-in-long-lived-closures) in the main guide.

`GetNewClosure()` returns a scriptblock bound to a dynamic module and copies local variables from the calling scope into that module. A property getter, returned scriptblock, or retained callback can keep the module and those references reachable after the creator returns. Creating the closure in a child scope limits the application locals that it copies.

The broad getter's module contains `$arrLargeInput`, which refers to the same array the creator stored. The narrow getter's module omits that variable. Its `$arrPropertyNames` refers to the array held in `$PropertyNames`. Parameter binding can produce a separate array when it converts the caller's argument. The getter reflects edits to the bound array's elements and keeps the reference after the caller reassigns its variable. Other references can also keep the unrelated array reachable elsewhere. Memory cost and collection timing depend on the rest of the program and the runtime.

If callbacks for different items capture the same mutable object, a later change to that object is visible to every callback. For example, if a loop updates a shared object's `Value` property for each item, all callbacks can read the last value. Separate state lets each callback retain its own value. A parameterized scriptblock can serve every item when the caller can supply the required value on each invocation for as long as the operation needs it. A shared immutable capture also works when every item can use the same value.

Constructing PowerShell source to replace a closure can let inserted data change what code runs. The final command text may also be unavailable to tools that inspect the source before execution. A scriptblock with explicit parameters can receive values directly.

---

### Prefer `-LiteralPath` Over `-Path` for Concrete Paths

> For the actionable rules, see [Prefer `-LiteralPath` Over `-Path` for Concrete Paths](STYLE_GUIDE.md#prefer--literalpath-over--path-for-concrete-paths) in the main guide.

#### Why `-Path` Is Dangerous for Concrete Paths

PowerShell's `-Path` parameter interprets wildcard characters (`*`, `?`, `[`, `]`) before resolving to the file system. This is by design—`-Path` supports glob patterns—but it creates a class of subtle, silent bugs when the path is a concrete value that happens to contain these characters:

| Character | Wildcard Meaning | Real-World Source |
| --- | --- | --- |
| `[` `]` | Character-range match | Valid in Windows file names: version tags (`[1.0]`), user-generated names, bracketed metadata |
| `*` | Zero-or-more-character match | Reserved in Windows file names; may appear via user-supplied input or on non-Windows filesystems |
| `?` | Single-character match | Reserved in Windows file names; may appear via user-supplied input or on non-Windows filesystems |

When `-Path` encounters these characters, it attempts wildcard resolution. If no file matches the pattern, the cmdlet may silently return nothing or fail with a misleading error. If multiple files match, the cmdlet operates on all of them—potentially deleting, moving, or overwriting files the code never intended to touch.

#### Variable-Derived Paths Are Especially Risky

Paths built from variables, `Join-Path` output, user input, environment variables, or API results are particularly dangerous with `-Path` because their content is not visible at authoring time. A path like `$strDownloadPath` might resolve to `C:\Users\name\Downloads\report[final].docx`—and `Remove-Item -Path $strDownloadPath` would interpret `[final]` as a character class, potentially matching (and deleting) the wrong files or failing silently.

#### Why `-LiteralPath` Is the Safe Default

`-LiteralPath` disables wildcard interpretation. It does not guarantee that the provider and native filesystem identify a name in the same way: provider syntax, separator rules, path normalization, and links still affect resolution. Treating it as a promise of exact filesystem identity would hide those separate path-resolution steps. It removes wildcard matching from the decision, but it does not remove the need to validate an externally supplied name before provider resolution.

This distinction appeared in the PS #260 macOS run on ARM64, macOS 27.2.1, APFS, and PowerShell Core 7.6.9. The native .NET API read a file whose name contained a literal backslash, while `Get-Item -LiteralPath` and `Get-Content -LiteralPath` selected a distinct slash-separated decoy. The result is specific to that tested provider and runtime. It supports checking the original repository-relative name before handing it to a provider and reporting a POSIX name containing a literal backslash rather than rewriting it.

#### Destructive Operations Require Stronger Protection

For `Remove-Item` and `Move-Item`, the consequences of accidental wildcard expansion are **irreversible**—deleted files cannot be recovered (without backups), and moved files may overwrite existing targets. This is why the main guide elevates the rule from **SHOULD** to **MUST** for destructive cmdlets with variable-derived paths.

#### Matching Concrete Paths With Wildcard-Enabled Parameters

The general **SHOULD** to escape concrete paths used for wildcard matching remains useful even when `-LiteralPath` is unavailable. The narrower **MUST** for a concrete, variable-derived path to a `-Path`-only cmdlet makes selection of an existing target item deterministic. The PowerShell [7.6 changelog](https://github.com/PowerShell/PowerShell/blob/master/CHANGELOG/7.6.md) records a fix to `WildcardPattern.Escape()` for lone backticks; code that supports releases before that fix must escape backticks explicitly instead of relying on that method alone. The reported PS #260 run used PowerShell 7.6.9; a pre-7.6 runtime was not run.

#### `New-Item` Exception

`New-Item` does not expose a `-LiteralPath` parameter in Windows PowerShell 5.1 or PowerShell 7.x. Attempting `New-Item -LiteralPath` produces a `ParameterBindingException`. With `-Name`, a wildcard in `-Path` can match multiple existing parent directories and cause creation in multiple locations. Use `New-Item -Path` when the path value is trusted or validated. For untrusted input that may contain wildcard characters (`[`, `]`, `*`, `?`), validate or reject the input, or use an appropriate .NET API, such as `[System.IO.File]::Create()` or `[System.IO.Directory]::CreateDirectory()`, when literal path semantics are required.

The item-creation exceptions apply when a command creates a target. In the Windows FileSystem provider probes on Windows PowerShell 5.1.26100.10068 and PowerShell 7.6.9, `New-Item` preserved brackets and literal backticks in a new name supplied as part of `-Path`. With the name in `-Name`, it expanded a wildcard in the parent `-Path` to both test directories. Apply the matching rule to commands that select an existing target.

#### Wildcard-Safe Directory Creation With `[System.IO.Directory]::CreateDirectory()`

For directory creation specifically, `[System.IO.Directory]::CreateDirectory()` is the preferred .NET alternative when the path is variable-derived and may contain wildcard characters. `CreateDirectory()` accepts a literal filesystem path and leaves character validity to the target filesystem. It does not expand PowerShell wildcard patterns.

The path must be resolved to an absolute filesystem path via `$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath()` before being passed to `CreateDirectory()`, as documented in the "Resolving Paths for .NET Static Methods" rule. `GetUnresolvedProviderPathFromPSPath()` is particularly appropriate here because the target directory may not yet exist.

`CreateDirectory()` is also safe to call when the directory already exists—it returns the existing `DirectoryInfo` object without error—making a preceding `Test-Path -LiteralPath` check optional but useful for clarity. The compliant example in the main guide includes the `Test-Path` guard for readability.

For *file* creation with wildcard-safe semantics, the corresponding .NET API is `[System.IO.File]::Create()` or `[System.IO.StreamWriter]`, but that case is not covered by this rule. The directory-creation guidance is separated because it is the most common scenario where `New-Item -ItemType Directory` would otherwise be the idiomatic choice.

---

### Literal Non-Path Names Rationale

> For the actionable rule, see [Literal Non-Path Names](STYLE_GUIDE.md#literal-non-path-names) in the main guide.

The member named `Price[USD]` and the member named `PriceU` are distinct. A bracket expression in a wildcard pattern can match `U`, so a wildcard name parameter can select the second member. The `PSObject.Members` indexer covers methods as well as properties. This matters when a replacement for `Get-Member` still needs to find a method such as `Save`. A literal indexer can also preserve the consumer's existing case-insensitive behavior.

Calculated properties are specific to the command. The `Select-Object` result can carry the original name as a string. `Compare-Object` and `Group-Object` accept `Expression`, which lets each operate on the named value without using the supplied name as a pattern. `Measure-Object` uses the values from the pipeline on Windows PowerShell 5.1. Output checks distinguish these forms because an unsupported or misdirected expression can yield empty or combined results. [Calculated property forms](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_calculated_properties?view=powershell-7.6) · [Measure-Object on Windows PowerShell 5.1](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.utility/measure-object?view=powershell-5.1)

Backtick handling can differ even when both runtime versions expose `WildcardPattern.Escape()`. In the Windows PowerShell 5.1 test, the API left a lone backtick in a name as written. The resulting `-like` pattern matched a decoy without that character. PowerShell 7.6.9 escaped the backtick and matched the original. In the same tests, `-like` handled escaped brackets on both versions, while `Get-Member -Name` still missed the bracketed literal. These differences make a literal API preferable where it fits. [WildcardPattern.Escape API](https://learn.microsoft.com/en-us/dotnet/api/system.management.automation.wildcardpattern.escape) · [PowerShell 7.6 changelog](https://github.com/PowerShell/PowerShell/blob/master/CHANGELOG/7.6.md)

### Windows Component and Listed-Name Checks

> For the normative checks, see [Path and Scope Handling](STYLE_GUIDE.md#path-and-scope-handling) in the main guide.

On Windows, file and directory names have reserved characters and device names, and Windows path handling can remove trailing periods or spaces. The [Windows naming guidance](https://learn.microsoft.com/en-us/windows/win32/fileio/naming-a-file) lists the reserved names and characters; Microsoft's [whitespace behavior note](https://learn.microsoft.com/en-us/troubleshoot/windows-client/shell-experience/file-folder-name-whitespace-characters) describes the handling of trailing ASCII periods and spaces. Checking each original component and each enumerated name before normalization prevents a later path operation from silently changing which name the code addresses.

---

### Symlink Targets and Repository Containment

> For the normative checks, see [Symlink Targets and Repository Containment](STYLE_GUIDE.md#symlink-targets-and-repository-containment) in the main guide.

Link target strings and resolved path strings are also not interchangeable. .NET documents `LinkTarget` as the link's target path and `ResolveLinkTarget(true)` as following links to a final target ([`LinkTarget`](https://learn.microsoft.com/en-us/dotnet/api/system.io.filesysteminfo.linktarget), [`ResolveLinkTarget`](https://learn.microsoft.com/en-us/dotnet/api/system.io.filesysteminfo.resolvelinktarget)). The [.NET 6 source](https://github.com/dotnet/runtime/blob/v6.0.0/src/libraries/System.Private.CoreLib/src/System/IO/FileSystemInfo.cs#L109-L157) exposes both members. Check the runtime before relying on them. Refuse a containment decision when the needed original target text is unavailable. In the PS #260 macOS run, a `sub/../x` path reached an outside fixture through native and provider opens, while `GetFullPath()` and `ResolveLinkTarget(true).FullName` returned the trusted decoy spelling `trusted/x`; a separate resolved path also retained an intermediate directory link. These observations are bounded to the tested runtime and filesystem. They explain why containment checks inspect lexical directories below the trusted root and examine a raw link target before processing parent traversal. When enumeration feeds a validation gate, an unreadable or unclassifiable entry also prevents the walk from proving that it covered the whole tree; the same run observed native enumeration and `Get-ChildItem -ErrorAction Stop` fail after the test directory's mode was changed to `000`.

In the same macOS fixture, raw `LinkTarget` kept the literal backslash. The original link alias reached the literal target, while a provider open of the resolved target spelling reached a different, slash-separated file. Checking both spellings before the provider call preserves which entry the containment check is about.

---

### Resolving Paths for .NET Static Methods

> For the actionable rule, see [Resolving Paths for .NET Static Methods](STYLE_GUIDE.md#resolving-paths-for-net-static-methods) in the main guide.

#### Why .NET Static Methods Require Absolute Paths

.NET static methods such as `[System.IO.File]::WriteAllText()`, `[System.IO.File]::WriteAllLines()`, and `[System.IO.Path]::GetFullPath()` resolve relative paths using `[System.Environment]::CurrentDirectory`, which is a process-wide property inherited from the .NET runtime. PowerShell, however, maintains its own working directory via `$PWD`, and the two can diverge silently—for example, when the current PowerShell location is a non-FileSystem provider such as `HKLM:` or `Cert:`, when running in PowerShell 7.x (which no longer syncs `[Environment]::CurrentDirectory` with `$PWD` on `Set-Location`), or when external .NET code changes `[Environment]::CurrentDirectory` independently of PowerShell's location state. This mismatch means that a relative path like `.\output.txt` may resolve to a completely different directory when passed to a .NET method than when used with a native PowerShell cmdlet, producing non-deterministic behavior that is difficult to diagnose.

#### Why `GetUnresolvedProviderPathFromPSPath()` Is Preferred Over `Resolve-Path`

`Resolve-Path` requires that the target path already exists on the file system; if the file has not yet been created, `Resolve-Path` emits an error and does not return a usable path. `$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath()` converts a PowerShell provider path (including PSDrive-relative and `$PWD`-relative paths) into an absolute file-system path *without* verifying that the path exists. This makes it the correct choice for output paths, new file creation, and any scenario where the target may not yet be present.

---

## Content Relocated from STYLE_GUIDE.md

> The following material was moved from `STYLE_GUIDE.md` to reduce the main guide's token footprint while preserving useful human-readable context.

### Metadata and Navigation

The main guide previously included:

- **Status**, **Owner**, and **Last Updated** metadata fields for human maintainers
- A full Table of Contents with links to all major sections
- Navigational aids for human readers

These are not required for runtime instruction processing and have been removed from the operational guide.

### Keywords — Extended Explanation

The main guide previously included the full RFC 2119 keyword definitions with all synonyms:

- **MUST** / **REQUIRED** / **SHALL** — Absolute requirement. Non-negotiable.
- **MUST NOT** / **SHALL NOT** — Absolute prohibition.
- **SHOULD** / **RECOMMENDED** — Strong recommendation. Valid reasons may exist to deviate, but implications must be understood.
- **SHOULD NOT** / **NOT RECOMMENDED** — Strong discouragement. Valid reasons may exist to do otherwise, but implications must be understood.
- **MAY** / **OPTIONAL** — Truly optional. Implementations can choose to include or omit.

### Blank Line Usage

Example snippet illustrating bracing, indentation, spacing, and blank lines:

```powershell
function ExampleFunction {
    param (
        [string]$ParamOne
    )

    if ($ParamOne -gt 0) {
        # Spaced operator example
    } else {
        # Alternative path
    }

    return 0
}
```

The compliant and non-compliant examples must make a spaces-only line visibly
different from a truly empty line. Spaces can disappear from rendered Markdown,
editor views, or copied text, so the non-compliant example uses `␠` as an
illustration marker. The marker is not PowerShell syntax and is not a copyable
replacement for the spaces it represents. This keeps the distinction clear
without relying on trailing spaces in the Markdown source.

### Trailing Whitespace

The prohibition on trailing whitespace is motivated by practical concerns: trailing whitespace can cause issues with version control systems, some editors, and linters. It also serves no functional purpose and reduces code consistency.

**Compliant (no trailing whitespace):**

```powershell
function ExampleFunction {
    param (
        [string]$ParamOne
    )
}
```

**Non-Compliant (trailing spaces on line 3):**

```powershell
function ExampleFunction {
    param (
        [string]$ParamOne   # ← trailing spaces here (not shown)
    )
}
```

In the non-compliant example, line 3 would end with trailing spaces after `$ParamOne` (before the comment), which is not allowed. The actual trailing spaces are not shown in this documentation to avoid violating the rule within this file itself.

### Variable Delimiting in Strings

In addition to curly braces and the format operator, string concatenation is also an acceptable approach:

- **Compliant (Acceptable):** Use string concatenation.

  ```powershell
  $strMessage = ($SSORegion + ': Error occurred')
  ```

### Script and Function Naming: Approved Verbs

Using approved verbs is a core PowerShell convention that ensures discoverability and consistency. You **MAY** always retrieve the complete list of approved verbs by running the following command:

```powershell
Get-Verb
```

If a verb (like `Review` or `Check`) is not on this list, you **MUST** choose the closest approved alternative, such as `Get-` (to retrieve information) or `Test-` (to return a boolean).

The list of approved PowerShell verbs can be viewed [on Microsoft's Docs page](https://learn.microsoft.com/en-us/powershell/scripting/developer/cmdlet/approved-verbs-for-windows-powershell-commands?view=powershell-7.5). For offline scenarios, a copy of this page is included below, retrieved on November 3, 2025:

PowerShell uses a verb-noun pair for the names of cmdlets and for their derived .NET classes. The verb part of the name identifies the action that the cmdlet performs. The noun part of the name identifies the entity on which the action is performed. For example, the `Get-Command` cmdlet retrieves all the commands that are registered in PowerShell.

> **Note:** PowerShell uses the term *verb* to describe a word that implies an action even if that word isn't a standard verb in the English language. For example, the term `New` is a valid PowerShell verb name because it implies an action even though it isn't a verb in the English language.

Each approved verb has a corresponding *alias prefix* defined. We use this alias prefix in aliases for commands using that verb. For example, the alias prefix for `Import` is `ip` and, accordingly, the alias for `Import-Module` is `ipmo`. This is a recommendation but not a rule; in particular, it need not be respected for command aliases mimicking well known commands from other environments.

#### Verb Naming Recommendations

The following recommendations help you choose an appropriate verb for your cmdlet, to ensure consistency between the cmdlets that you create, the cmdlets that are provided by PowerShell, and the cmdlets that are designed by others.

- Use one of the predefined verb names provided by PowerShell
- Use the verb to describe the general scope of the action, and use parameters to further refine the action of the cmdlet.
- Don't use a synonym of an approved verb. For example, always use `Remove`, never use `Delete` or `Eliminate`.
- Use only the form of each verb that's listed in this topic. For example, use `Get`, but don't use `Getting` or `Gets`.
- Don't use the following reserved verbs or aliases. The PowerShell language and a rare few cmdlets use these verbs under exceptional circumstances.
  - `ForEach` (`foreach`)
  - `Ping` (`pi`)
  - `Sort` (`sr`)
  - `Tee` (`te`)
  - `Where` (`wh`)

You **MAY** get a complete list of verbs using the `Get-Verb` cmdlet.

#### Approved Verb Tables — Action Descriptions

The full verb tables previously included an "Action" column describing what each verb does. These descriptions are from [Microsoft's Approved Verbs documentation](https://learn.microsoft.com/en-us/powershell/scripting/developer/cmdlet/approved-verbs-for-windows-powershell-commands?view=powershell-7.5). The condensed tables in the main guide retain verb names, aliases, and synonyms to avoid.

### Do Not Use Aliases

Using full command names ensures:

1. **Discoverability**: The code is immediately understandable to any PowerShell user.
2. **Future-proofing**: Changes to parameter sets in underlying cmdlets cannot break the script due to positional or partial-name matching.
3. **Syntax highlighting**: Full names trigger proper IDE and GitHub syntax coloring.

### Parameter Naming

Examples of descriptive parameter names:

- `$ReferenceToResultObject` — clearly indicates a `[ref]` parameter for result storage
- `$ReferenceToExtraStrings` — describes both the reference mechanism and content type
- `$StringToProcess` — specifies both the type and purpose
- `$PSVersion` — follows the established PowerShell naming convention

These names leave no ambiguity about the parameter's purpose, expected type, or direction of data flow. The use of `ReferenceTo` prefix for `[ref]` parameters is a deliberate pattern that instantly signals pass-by-reference semantics — a critical distinction in PowerShell v1.0 where such mechanics are not visually obvious.

### Local Variable Naming: Type-Prefixed camelCase

This prefixing is **not** a legacy artifact but a **deliberate design decision** to compensate for PowerShell's dynamic typing and the frequent absence of modern IDE tooling. The prefix:

- **Eliminates type inference errors** during debugging
- **Reduces cognitive load** when reading code without IntelliSense
- **Prevents accidental type mismatches** in complex logic flows

#### Why Ad Hoc Abbreviated Type Prefixes Are Called Out

The prefix list in [Local Variable Naming: Type-Prefixed camelCase](STYLE_GUIDE.md#local-variable-naming-type-prefixed-camelcase) is intentionally **open-ended** for additional descriptive prefixes — the main guide explicitly permits prefixes like `$ref` and `$version` when they provide immediate type clarity — but **canonical** for the common built-in types it already names: `$obj` is established as the default prefix for any .NET type without a dedicated approved prefix (including enum values), and `$hashtable` is established as the canonical prefix for hashtable variables. Authors remain free to introduce *new* descriptive prefixes for types the list does not cover; what they **SHOULD NOT** do is invent *parallel abbreviated* prefixes for types the list already handles (such as `$enum…` for enums or `$hash…` for hashtables). Doing so fragments the convention: reviewers scanning code can no longer rely on a single, predictable token to identify a variable's type, and searches for `$hashtable` (or for `$obj` on enums) miss the ad hoc variants.

Two specific substitutions are called out because they are the most tempting mistakes:

- **`$enum…` → `$obj…`.** An enum is a .NET type without a dedicated approved prefix, so it falls under the default `$obj` bucket exactly like any other such type. Introducing a separate `$enum` prefix would imply that enums are a first-class category in the prefix list, when in fact the guide's design is for `$obj` to absorb all such types uniformly.
- **`$hash…` → `$hashtable…`.** Use the approved `$hashtable` prefix to distinguish this type from cryptographic hashes and hash codes. The separate rule for the descriptive portion permits established technical acronyms and requires authors to spell out team-only shorthand.

Consistency with the documented prefix list is what keeps the type-hinting convention useful and predictable. Every deviation that is individually "obvious" erodes the guarantee that a reader can identify a variable's type from its prefix alone.

### Comment-Based Help: Structure and Format

The help block **MUST** be **placed inside the function**, **immediately above the `param` block**, ensuring:

- **Proximity to implementation** → reduces drift during refactoring
- **Visibility in plain text** → no IDE required
- **Discoverability via `Get-Help`** → works in PowerShell v1.0+

**Detailed section reference:**

| Section | Purpose | Observed Implementation |
| --- | --- | --- |
| `.SYNOPSIS` | One-sentence purpose | Concise, imperative-voice summary |
| `.DESCRIPTION` | Detailed behavior | Explains logic, edge cases, and failure modes |
| `.PARAMETER` (if the function declares parameters in its `param()` block) | Per-parameter documentation | One block per parameter, even for `[ref]` types |
| `.EXAMPLE` | Usage demonstration | **Multiple examples** with input, output, and explanation |
| `.INPUTS` | Pipeline input | Explicitly "None" (correct for non-pipeline design) |
| `.OUTPUTS` | Return value semantics | Document all outputs; include full mapping for integer status codes when used |
| `.NOTES` | Additional context | Positional parameters, versioning, design rationale |

> **Note:** If a function declares no parameters in its `param()` block (excluding implicit common parameters), the `.PARAMETER` section is omitted entirely. Do not include an empty or placeholder `.PARAMETER` block.

#### Why Three or More `#` Characters Are Non-Compliant in `.EXAMPLE` Blocks

In comment-based help, the first `#` on each line serves as the comment-based help prefix — PowerShell strips it when rendering the help content. For explanatory lines that should appear as PowerShell comments in `Get-Help` output, the second `#` becomes the visible comment marker, producing the intended `# <text>` rendering.

When an author mistakenly uses three `#` characters (`# # # <text>`), the first `#` is consumed as the help prefix, leaving `# # <text>` as the rendered content. `Get-Help` then displays `## <text>`, which does not preserve the intended `# <text>` rendered form and introduces an extra visible comment marker that is visually inconsistent with the surrounding example content. This is a subtle authoring error that the single-`#` non-compliant example does not explicitly cover, because the failure mode is different: single `#` produces bare prose (no comment marker at all), whereas triple `#` produces a *double* comment marker that looks like a Markdown heading rather than a PowerShell comment.

### Help Content Quality: High Standards

Comprehensive help also demonstrates **State Transparency**: showing **exact contents** of output variables after execution, so callers know precisely what to expect.

### Inline Comments: Purpose and Placement

**Examples**:

```powershell
# Retrieve the newest error on the stack prior to doing work
$refLastKnownError = Get-ReferenceToLastError

# Set ErrorActionPreference to SilentlyContinue; this will suppress error output...
$global:ErrorActionPreference = [System.Management.Automation.ActionPreference]::SilentlyContinue
```

No redundant comments (e.g., `# Increment i by 1`) appear—code is considered self-documenting when possible.

### Structural Documentation: Regions and Licensing

In an editor that supports region folding, separate folds let readers hide a long license or a cohesive group of helpers while keeping the main body visible. In a short file, region delimiters add visual clutter when readers can already scan the whole body.

A per-function license block records provenance for a distributable helper. The required placement keeps the declaration and parameters easy to find even in a short helper.

### Return Semantics: Explicit Status Codes

**Rationale for explicit `return`**:

1. **Determinism** — only the status code is returned
2. **No pipeline pollution** — prevents accidental object emission
3. **v1.0 compatibility** — `return` works identically in all versions
4. **Caller control** — status code can be stored, tested, or ignored

The caller stores the returned integer in `$intReturnCode` and checks for `0` to identify full success. The caller passes `$objResult` and `$arrExtraStrings` by reference and reads the result and extras from those variables.

This pattern creates a **C-style error code contract** that is immediately familiar to systems programmers.

### Input/Output Contract: Reference Parameters

**Advantages**:

- **No pipeline interference** — data never accidentally flows downstream
- **Caller-controlled lifetime** — variables persist after function exit
- **Multiple return values** — result + additional data in one call
- **v1.0 compatible** — `[ref]` works in all versions

**Post-call state example.** In the first partial-success `ConvertFrom-ExampleText` help example, the input is `sample|first|second|third|leftover` and the caller omits the version. `$intReturnCode` is `4`. `$objResult.Text` is `sample`, and `$objResult.PSVersion` is version `0.0`. `$arrExtraStrings` contains the four strings `first`, `second`, `third`, and `leftover`, in that order.

### Pipeline Behavior: Deliberately Disabled

In v1.0-targeted functions, pipeline input is deliberately disabled. This is **not a limitation** but a **design requirement** for:

- **Deterministic ordering** — processes one input at a time
- **Stateful operations** — requires full control over input sequence
- **v1.0 compatibility** — pipeline binding attributes require v2.0+

### Anomaly Reporting: Write-Warning for Logical Impossibilities

**Purpose** of `Write-Warning` for anomaly reporting:

- **Diagnostic beacon** for developers
- **Production-safe** — does not terminate execution
- **Actionable** — includes exact context (variable values, expected vs. actual)

These warnings represent **contract violations** in the parsing logic and serve as diagnostic information for root cause analysis.

### Error Context Preservation

Despite suppression, **full error context is preserved** in the global `$Error` array:

- Original `ErrorRecord` objects remain intact
- Stack trace, exception details, and target object are available
- Can be inspected after execution for detailed analysis

```powershell
if ($boolErrorOccurred) {
    # Full error details available in $Error[0]
    $objLastError = $Error[0]
}
```

### Set-StrictMode Placement for Standalone Scripts

> For the startup rule, see [Set-StrictMode Placement for Standalone Scripts](STYLE_GUIDE.md#set-strictmode-placement-for-standalone-scripts) in the main guide.

A statement before the named blocks can make PowerShell interpret the blocks as commands. Placing strict mode first in `begin` covers subsequent processing even when an empty pipeline skips `process`. PowerShell evaluates `dynamicparam` during parameter binding before `begin`. [Microsoft guidance on named blocks](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_functions_advanced_methods?view=powershell-7.6)

When a nonbundled file supports both independent execution and direct dot-sourcing, function-local strict mode protects the caller in either invocation mode. Dot-sourcing runs script-scope statements in the caller's scope. [Microsoft guidance on PowerShell scopes](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_scopes?view=powershell-7.6)

### Set-StrictMode Placement for Dot-Sourced Files

The placement rule for `Set-StrictMode -Version Latest` (see [Set-StrictMode Placement for Dot-Sourced Files](STYLE_GUIDE.md#set-strictmode-placement-for-dot-sourced-files) in `STYLE_GUIDE.md`) is driven by how PowerShell handles scope when a `.ps1` file is dot-sourced versus when it is executed or bundled into a module.

#### Dot-Sourcing Scope Semantics

When a `.ps1` file is **dot-sourced** with the `.` operator (for example, `. .\Helpers.ps1`), PowerShell does **not** create a new script scope for the file. Instead, every script-scope statement in the file executes in the **caller's scope**. This includes not only function and variable definitions — which is typically the intended effect — but also settings that modify the execution environment, such as:

- `Set-StrictMode -Version Latest`
- `$ErrorActionPreference = 'Stop'`
- `$InformationPreference = 'Continue'`
- `$VerbosePreference`, `$DebugPreference`, `$WarningPreference`
- Any other preference variable assignment or environment-mutating cmdlet invoked at script scope

If a dot-sourced file sets any of these at script scope, the setting silently persists in the caller's scope after the dot-source completes. The caller has no way to know the setting was changed, and the change is indistinguishable from one the caller made deliberately. This is a classic source of "spooky action at a distance" bugs: a test fixture that enables strict mode for its own helpers can flip strict mode on in the caller's script, causing unrelated code downstream to start failing on previously tolerated constructs (uninitialized variables, missing properties, and so on).

By contrast, when a `.ps1` file is **executed** (for example, via `.\Helpers.ps1` or `& .\Helpers.ps1`), PowerShell creates a fresh script scope for the file. Script-scope statements affect only that scope and are discarded when the file exits. When a file is **bundled** into a module or an aggregate script artifact (for example, concatenated into a single `.psm1` or a monolithic script), the bundled artifact has its own isolated scope when it is imported (`Import-Module`) or executed (not dot-sourced), so script-scope `Set-StrictMode` calls inside the bundled source file are contained in those cases. Dot-sourcing any `.ps1` — including an individual bundled source file or a monolithic bundled artifact — still runs its script-scope statements in the caller's scope and therefore still leaks.

#### Why Require `Set-StrictMode` at All in Bundled Source Files

Requiring `Set-StrictMode -Version Latest` near the top of bundled source files — immediately after any PowerShell-required leading constructs such as `#requires` comments, `using` statements, and any allowed script-level `[CmdletBinding()]`/`param` block — is deliberately redundant at runtime: the bundled artifact itself typically establishes strict mode for the whole module, so the per-file call is a no-op in normal module use. The redundancy exists to preserve **file-level correctness** as a standalone property of the source file. Developers frequently run individual source files directly — to reproduce a bug, to execute a quick unit test, to diff two versions of a helper, or to iterate during authoring — and in those workflows the bundled artifact's strict-mode setting is not in effect. Keeping the directive at the start of each source file's executable body ensures that the file behaves identically whether it is loaded through the bundled artifact or executed on its own, which in turn means local reproduction of a bug cannot be obscured by a strict-mode mismatch.

#### Why Forbid Script-Scope `Set-StrictMode` in Dot-Sourced Files

Dot-sourced files — test fixtures, ad-hoc scripts, build tooling — are by contract supposed to *add* names (functions, variables) to the caller's scope and nothing else. Injecting strict-mode or preference-variable changes into the caller violates that contract and turns a helper file into a source of non-local behavior changes. Moving `Set-StrictMode -Version Latest` into the function body (as the first statement in `begin {}` for advanced functions that use a `begin/process/end` layout, or as the first statement in the function body otherwise) confines the setting to the function's own scope chain, so strict mode is active exactly while the function runs and is cleanly restored when the function returns. Using `begin {}` in advanced functions with named pipeline blocks ensures strict mode applies uniformly to `begin`, `process`, and `end`, and avoids re-running `Set-StrictMode` for every pipeline input. The same logic applies to any other preference variable the function needs to set: set it inside the function body, not at script scope, so the caller's environment is not silently mutated.

### Approaches

#### v1.0 Parser Error Rationale

Since `try/catch` was introduced in PowerShell v2.0, any script containing this syntax will fail to parse on v1.0, even if the code path is never executed. This is why v1.0-targeted scripts **MUST** use the `.NET` approach.

Use the `Test-FileWriteability` function bundled from the reference implementation (see [Reference Implementation](#reference-implementation)).

#### Scripts Requiring PowerShell v2.0+ Support

For scripts targeting PowerShell v2.0 or later, **either approach is acceptable**.

##### Prefer the `.NET` Approach (`Test-FileWriteability`) When

- Script performs **mission-critical operations** or where strict error control/avoidance (i.e., avoiding users seeing an error) is paramount
- Script runs **unattended** (scheduled tasks, automation pipelines)
- Script is part of a **larger module or library** where consistency matters, or where the script/library has to be runnable on PowerShell v1.0 without throwing a parser error
- **Detailed error capture** is needed (e.g., populating a reference to an ErrorRecord for logging)
- Script size is **not a concern**

##### Prefer the `try/catch` Approach When

- Script is a **simple, single-purpose utility**
- Script runs **interactively** where users can see and respond to errors
- The typical user is **PowerShell-savvy** and would be expected to interpret any issues without trouble
- Script is **distributed to others** who may need to read/modify it (simpler code is easier to understand)
- **Minimizing script size** is important

### Code Examples

#### try/catch Approach Rationale

The `try/catch` code example uses .NET static methods for path construction (`[System.IO.Path]::Combine()`) and file operations (`[System.IO.File]::Open()` and `[System.IO.File]::Delete()`). These APIs use literal filesystem paths without PowerShell wildcard expansion.

The probe writes to a GUID-based temporary filename (`.write_test_{GUID}.tmp`) in the target file's parent directory instead of probing at the actual output path. This avoids two problems:

- **Data destruction**: APIs with create-or-overwrite semantics (e.g., `[System.IO.File]::Create()`, `New-Item -Force`) truncate or overwrite an existing file at the probe path, destroying pre-existing user data.
- **False failures in overwrite workflows**: If the output file already exists and the script intends to overwrite it, probing at the exact output path with `[System.IO.FileMode]::CreateNew` would throw an `IOException` — a false negative that incorrectly reports the directory as non-writable.

The probe uses `[System.IO.FileMode]::CreateNew` rather than `[System.IO.FileMode]::Create` or `[System.IO.File]::Create()`. `CreateNew` throws an `IOException` if the target file already exists, providing a safety net even in the vanishingly unlikely event of a GUID collision. `Create` (and `[System.IO.File]::Create()`) silently truncate an existing file, which would mask the collision and destroy the other file's contents.

The `[System.IO.FileAccess]::Write` parameter is specified explicitly because the two-argument `File.Open(path, FileMode)` overload defaults to `FileAccess.ReadWrite`. Since the probe only needs to verify write permission, requesting read access is unnecessary and could cause a false negative in environments where inherited ACLs deny read on newly created files while permitting write.

The path is resolved to absolute form via `$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath()` before being passed to the `.NET` static methods. See [Resolving Paths for .NET Static Methods](STYLE_GUIDE.md#resolving-paths-for-net-static-methods) for the general rule and rationale.

### Reference Implementation

For scripts requiring the comprehensive `.NET` approach, a full implementation of the `Test-FileWriteability` function is available at:

<https://github.com/franklesniak/PowerShell_Resources/blob/master/Test-FileWriteability.ps1>

This implementation includes:

- Explicit file handle control and resource cleanup
- Detailed error capture via reference parameters
- Full documentation and examples
- Support for PowerShell v1.0+

### PowerShell Core 6.0+ OS Detection

If the script or function **only** needs to support PowerShell Core 6.0 or newer (and does not need to run on Windows PowerShell 1.0-5.1), the built-in automatic variables can be used for OS detection:

- **`$IsWindows`** — `$true` on Windows, `$false` on other platforms
- **`$IsMacOS`** — `$true` on macOS, `$false` on other platforms
- **`$IsLinux`** — `$true` on Linux, `$false` on other platforms

**Example: Windows-only script for PowerShell Core 6.0+:**

```powershell
function Get-WindowsSystemInfo {
    # .SYNOPSIS
    # Retrieves Windows-specific system information.
    # .DESCRIPTION
    # This function only runs on Windows and uses Windows-specific cmdlets.
    # .NOTES
    # Requires PowerShell Core 6.0+
    # Version: 1.0.20260109.0

    param()

    # Check if running on Windows
    if (-not $IsWindows) {
        Write-Error -Message "This function only runs on Windows."
        return -1
    }

    # Proceed with Windows-specific operations
    $objSystemInfo = Get-CimInstance -ClassName Win32_OperatingSystem
    return 0
}
```

**Example: Linux or macOS script:**

```powershell
function Get-UnixSystemInfo {
    # .SYNOPSIS
    # Retrieves Unix-based system information.
    # .DESCRIPTION
    # This function runs on Linux or macOS only.
    # .NOTES
    # Requires PowerShell Core 6.0+
    # Version: 1.0.20260109.0

    param()

    # Check if running on a Unix-based system
    if (-not ($IsLinux -or $IsMacOS)) {
        Write-Error -Message "This function only runs on Linux or macOS."
        return -1
    }

    # Proceed with Unix-specific operations
    $strOutput = uname -a
    return 0
}
```

### Cross-Version OS Detection

**Example: Windows-only script for PowerShell 1.0+:**

```powershell
# Bundle the Test-Windows function from PowerShell_Resources repository
# (Include full function definition here or dot-source it)

function Get-WindowsSystemInfo {
    # .SYNOPSIS
    # Retrieves Windows-specific system information.
    # .DESCRIPTION
    # This function only runs on Windows and uses Windows-specific cmdlets.
    # Compatible with PowerShell 1.0+.
    # .NOTES
    # Version: 1.0.20260109.0

    param()

    # Check if running on Windows using safe cross-version detection
    $boolIsWindows = Test-Windows
    if (-not $boolIsWindows) {
        Write-Warning -Message "This function only runs on Windows."
        return -1
    }

    # Proceed with Windows-specific operations
    # Use appropriate cmdlets based on PowerShell version
    return 0
}
```

**Example: Linux or macOS script for PowerShell 1.0+:**

```powershell
# Bundle Test-Linux and Test-macOS functions from PowerShell_Resources
# (Include full function definitions here or dot-source them)

function Get-UnixSystemInfo {
    # .SYNOPSIS
    # Retrieves Unix-based system information.
    # .DESCRIPTION
    # This function runs on Linux or macOS only.
    # Compatible with PowerShell 1.0+.
    # .NOTES
    # Version: 1.0.20260109.0

    param()

    # Check if running on a Unix-based system
    $boolIsLinux = Test-Linux
    $boolIsMacOS = Test-macOS

    if (-not ($boolIsLinux -or $boolIsMacOS)) {
        Write-Warning -Message "This function only runs on Linux or macOS."
        return -1
    }

    # Proceed with Unix-specific operations
    return 0
}
```

**Rationale for using dedicated functions:**

The `$IsWindows`, `$IsMacOS`, and `$IsLinux` variables were introduced in PowerShell Core 6.0. Attempting to reference these variables in PowerShell 1.0-5.1 results in a `$null` value, which can lead to incorrect behavior (e.g., `-not $IsWindows` evaluates to `$true` on Windows PowerShell 5.1, incorrectly suggesting the script is not on Windows).

The `Test-Windows`, `Test-macOS`, and `Test-Linux` functions from the PowerShell_Resources repository provide safe, reliable OS detection that works identically across all PowerShell versions from 1.0 onward.

### Error Handling for Wrong OS

If the script or function detects that it is running on an unsupported operating system, it **SHOULD** report the error in a way that is **consistent with the script's or function's existing error handling patterns**.

**Guidelines:**

1. **Match the error reporting style:** If the function returns integer status codes (e.g., `0` for success, `-1` for failure), return the appropriate error code. If it uses exceptions, throw an exception. If it uses `Write-Error`, use that.

2. **Provide clear error messages:** The error message **SHOULD** clearly state which operating system(s) are required and which OS was detected.

3. **Fail early:** Perform the OS check at the beginning of the function or script, before any significant processing occurs.

**Example: Function returning status code:**

```powershell
function Get-WindowsRegistryValue {
    # .SYNOPSIS
    # Retrieves a value from the Windows Registry.
    # .OUTPUTS
    # [int] Status code: 0=success, -1=failure (including wrong OS)

    param(
        [string]$Path
    )

    # OS check at the beginning
    if (-not $IsWindows) {
        Write-Error -Message "This function requires Windows. Current OS is not supported."
        return -1
    }

    # Proceed with Windows-specific operations
    return 0
}
```

**Example: Function using Write-Warning for non-critical failure:**

```powershell
function Get-OptionalWindowsInfo {
    # .SYNOPSIS
    # Retrieves optional Windows information.

    param()

    # Check OS and warn if not Windows
    if (-not $IsWindows) {
        Write-Warning -Message "This function is optimized for Windows. Some features may not be available on other platforms."
        return $null
    }

    # Proceed with Windows-specific operations
    return $objInfo
}
```

**Example: Script exiting with clear error:**

```powershell
# At the top of a Windows-only script
if (-not $IsWindows) {
    Write-Error -Message "This script requires Windows. Current OS: $(if ($IsLinux) { 'Linux' } elseif ($IsMacOS) { 'macOS' } else { 'Unknown' })"
    exit 1
}

# Continue with Windows-specific script logic
```

#### Summary: OS Compatibility Checks

Operating system compatibility checks are a **critical reliability requirement** for platform-specific scripts and functions:

- **Required** when scripts/functions support only specific operating systems
- **Use built-in variables** (`$IsWindows`, `$IsMacOS`, `$IsLinux`) for PowerShell Core 6.0+ only scripts
- **Use safe functions** (`Test-Windows`, `Test-macOS`, `Test-Linux`) for scripts supporting older PowerShell versions
- **Report errors consistently** with the script's existing error handling patterns
- **Fail early** to prevent unexpected behavior on unsupported platforms

### Runtime Version Detection: `Get-PSVersion`

**Analysis of detection logic**:

| Condition | PowerShell Version | Result |
| --- | --- | --- |
| `$PSVersionTable` exists | v2.0+ | Actual version (e.g., 5.1.22621.2506) |
| `$PSVersionTable` missing | v1.0 | Hard-coded `[version]'1.0'` |

**Critical findings**:

- **No reliance** on `$PSVersionTable.PSVersion.Major` ≥ 2 → avoids false positives
- **Explicit fallback** to `'1.0'` → prevents `$null` or exceptions
- **Returns `[version]` type** → enables direct comparison (`$version.Major -ge 3`)
- **v1.0 compatible** → uses only v1.0 features (`Test-Path`, variable access)

### Conditional .NET Feature Usage: Progressive Enhancement

The **progressive enhancement stack** for numeric overflow handling:

| PowerShell Version | .NET Type Used | Numeric Range |
| --- | --- | --- |
| v3.0+ | `[System.Numerics.BigInteger]` | Unlimited (subject to memory) |
| v1.0–v2.0 | `[double]` | ±1.7 × 10³⁰⁸ (IEEE 754) |
| All versions | `[int]`, `[int64]` | Built-in safe conversions |

**Rationale**:

- **BigInteger** → handles numbers larger than `[int32]::MaxValue` (2,147,483,647)
- **Double** → v1.0-compatible approximation for large numbers
- **No runtime exceptions** → conversion functions return `$false` on failure

### .NET Interop Patterns: Safe and Documented

The author uses **direct .NET interop** in controlled scenarios:

| .NET Usage | Implementation | Technical Justification |
| --- | --- | --- |
| **`[regex]::Escape()`** | `Split-StringOnLiteralString` | Ensures literal string splitting (not regex) in v1.0 |
| **`[regex]::Split()`** | Same function | v1.0-compatible alternative to `-split` operator (v2.0+) |
| **`[System.Numerics.BigInteger]`** | Overflow handling | Only when PS v3+ detected |

**Example: Literal string splitting**:

```powershell
$strSplitterInRegEx = [regex]::Escape($Splitter)
$result = [regex]::Split($StringToSplit, $strSplitterInRegEx)
```

**Deprecation of `System.Collections.ArrayList`:** `System.Collections.ArrayList` is **deprecated** (consistent with [Microsoft's .NET guidance](https://learn.microsoft.com/en-us/dotnet/api/system.collections.arraylist)) and **MUST NOT** be used in new code. All new and newly-modified code **MUST** use `System.Collections.Generic.List[T]` instead. `System.Collections.Generic.List[T]` has been available since .NET Framework 2.0 (PowerShell v1.0).

`ArrayList` is only permitted as a fallback in rare, well-justified cases where an attempt to instantiate `System.Collections.Generic.List[T]` throws an exception that is caught and handled. Such fallback **MUST** be reported via the debug stream, and the debug message **MUST** include the caught exception type and message (for example: `Write-Debug "Failed to create generic list; falling back to ArrayList. Exception: $($_.Exception.GetType().FullName): $($_.Exception.Message)"`).

```powershell
# Compliant (Required for all new code)
$listOutput = New-Object -TypeName System.Collections.Generic.List[PSCustomObject]

# Non-Compliant (Deprecated — do not use in new code)
$listOutput = New-Object -TypeName System.Collections.ArrayList
```

> **Migration Note:** Legacy code that uses `System.Collections.ArrayList` **SHOULD** be refactored to use `System.Collections.Generic.List[T]` with the appropriate type parameter when the code is next modified. Replace `New-Object System.Collections.ArrayList` with `New-Object -TypeName System.Collections.Generic.List[PSCustomObject]` (or the appropriate type), and verify that all `.Add()` calls and downstream consumers are compatible with the typed list.

**Typed Generic Collections:** When instantiating generic .NET collections, such as `System.Collections.Generic.List[T]`, the specific type `T` **MUST** be provided if known (e.g., `[PSCustomObject]`, `[string]`). This is more precise, safer, and more descriptive than using the generic `[object]`.

```powershell
# Compliant (Preferred)
$listAttached = New-Object System.Collections.Generic.List[PSCustomObject]

# Non-Compliant (Vague)
$listAttached = New-Object System.Collections.Generic.List[object]
```

**Avoiding PowerShell Array `+=` in Accumulation Loops:** PowerShell arrays are fixed-size. When code uses `$arrOutput += $objItem` inside a loop, PowerShell must allocate a new array and copy all existing elements on every append. Those repeated copies add up as the collection grows: 1 + 2 + ... + n copies, which makes the loop O(n^2) instead of linear.

`System.Collections.Generic.List[T]` is the correct in-memory accumulation structure because appends are amortized O(1). The list can grow without reallocating and copying every element for every single `.Add()` call. A final `.ToArray()` conversion is justified only at a boundary where an array is actually part of the required contract, such as a strongly typed array property, a legacy API call, or a documented return/reference-output shape.

Wrapping `List[T].Add()` in `[void](...)` is defensive consistency with the guide's broader method-output suppression style, not a technical requirement for `List[T]`: `List[T].Add()` and `.AddRange()` return `void`. This differs from the deprecated `System.Collections.ArrayList.Add()` method, which returns the new element index as an `[int]` and can pollute the success stream if not suppressed.

**Advantages**:

- **v1.0 compatible** → `[regex]` class exists in .NET 2.0
- **Deterministic behavior** → no regex metacharacter interpretation
- **No external dependencies** → pure .NET Framework

### Primary Output: Integer Status Code via `return`

**Key characteristics** of the primary output status code:

| Property | Implementation |
| --- | --- |
| **Type** | `[int]` (32-bit signed integer) |
| **Source** | Explicit `return` statement |
| **Stream** | Success (pipeline) |
| **Cardinality** | Exactly one value |

**Documented in `.OUTPUTS`**:

```powershell
# .OUTPUTS
# [int] Status code: 0=success, 1-5=partial with additional data, -1=failure
```

This status code serves as the **function's contract** — a machine-readable indicator of outcome.

### Complex Output: Reference Parameters (`[ref]`)

When structured data must be written back to the caller, `[ref]` parameters provide several practical **advantages**:

- **No pipeline interference** — data never accidentally flows downstream
- **Caller-controlled lifetime** — variables persist after function exit
- **Multiple return values** — result + additional data in one call
- **v1.0 compatible** — `[ref]` works in all versions

**Post-call state example.** In the first partial-success `ConvertFrom-ExampleText` help example, the input is `sample|first|second|third|leftover` and the caller omits the version. `$intReturnCode` is `4`. `$objResult.Text` is `sample`, and `$objResult.PSVersion` is version `0.0`. `$arrExtraStrings` contains the four strings `first`, `second`, `third`, and `leftover`, in that order.

### Stream Usage: Clear Mapping

#### Warning Stream Details

`Write-Warning` **MUST** be used **sparingly and surgically** for **logically impossible states**:

```powershell
Write-Warning -Message 'Conversion of string failed even though valid. This should not be possible!'
```

**Purpose**:

- **Developer alert** — indicates internal contract violation
- **Non-terminating** — does not halt execution
- **Actionable** — includes exact values and context
- **Production-safe** — visible only with `-WarningAction` or `$WarningPreference`

#### Host Stream Rationale

**No output ever goes to the host console** via:

- `Write-Host`
- `Write-Output` (except via `return`)
- Echo/print statements

**Rationale**:

- **Pipeline safety** — prevents data leakage
- **Script compatibility** — silent operation in automation
- **v1.0 compliance** — avoids v2.0+ stream features

#### Output Type Consistency

The function **never emits mixed object types**. The only object that can leave via the success stream is the **integer status code**.

**Guarantee**:

When the function returns normally, the success stream contains exactly one `System.Int32` status code. In the example, the caller supplies separate references for the result object and the extras array. The function writes these values through the references, so neither value enters the success stream.

This enables:

- **Pipeline chaining** with confidence
- **Type-based filtering** in larger scripts
- **Static analysis** of data flow

#### Stream Interaction Matrix

| Caller Context | Success Stream | Warning Stream | Host Stream |
| --- | --- | --- | --- |
| Interactive | Status code visible | Warnings shown | **Never** |
| Script | `$status` captured | Warnings logged | **Never** |
| Pipeline | Status flows downstream | Warnings preserved | **Never** |

### Sensitive Data in Verbose and Debug Streams

Additional compliant examples for logging sensitive data safely:

```powershell
# Compliant - logs the value's type name with a null-safe fallback
$strPrincipalKeyTypeName = if ($null -ne $PrincipalKey) { $PrincipalKey.GetType().Name } else { '<null>' }
Write-Debug -Message ('PrincipalKey type: {0}' -f $strPrincipalKeyTypeName)

# Compliant - logs non-sensitive metadata (string length) with a type-safe fallback
$strPrincipalKeyLength = if ($PrincipalKey -is [string]) { [string]$PrincipalKey.Length } else { '<n/a>' }
Write-Verbose -Message ('PrincipalKey length: {0}' -f $strPrincipalKeyLength)
```

### Test File Naming and Location

**Example directory structure:**

```text
repository/
├── src/
│   └── Get-UserInfo.ps1
└── tests/
    └── Get-UserInfo.Tests.ps1
```

#### Pester Intro

**Pester** is the standard testing framework for PowerShell, providing a domain-specific language for writing and executing tests. This section documents testing conventions that integrate with the coding standards in this guide. For comprehensive Pester documentation, see [pester.dev](https://pester.dev/).

> **Note:** The selected test host floor is Windows PowerShell 5.1 with .NET Framework 4.6.2 or later, or PowerShell 7.4 or later. This host requirement does not change the declared runtime targets of the scripts under test.

### Why Module Tests Verify the Intended Copy

> For the actionable rule, see [Module Identity in Tests](STYLE_GUIDE.md#module-identity-in-tests) in the main guide.

A name-only import can choose an installed copy from `PSModulePath`. A path import can add another copy even with `-Force`. For a simple module name, Pester 6.3.0 enumerates all loaded copies by name, filters to script and manifest modules, and refuses zero or multiple compatible matches. Verifying one compatible copy and matching it to an independently expected artifact also detects the sole wrong copy. Checking the module base helps identify the layout. The exact file check distinguishes two files in one directory, and comparing module objects ties the returned import, loaded scope, and exported command to the same instance. [Pester 6.3.0 module resolution](https://github.com/pester/Pester/blob/6.3.0/src/functions/InModuleScope.ps1#L227-L282)

Importing a manifest and importing its root `.psm1` directly can produce the same loaded `Path` and `ModuleBase`. In the static fixture, a direct root import has an empty GUID and version `0.0`, so the loaded metadata check detects that substitution. Two manifests can declare the same GUID and version. The independently expected manifest path selects the file, the declared root check verifies the fixture layout, and the loaded metadata check verifies the manifest's identity values. [Microsoft module manifest documentation](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_module_manifests?view=powershell-7.6) · [Microsoft `Import-PowerShellDataFile` documentation](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.utility/import-powershelldatafile?view=powershell-7.6)

The public result exercises the interface consumers use. A private assertion can distinguish which copy the internal scope actually ran and provide a focused check for behavior that the public contract cannot isolate. Supplying the input explicitly keeps that assertion independent of the test script's caller scope. [Pester `InModuleScope` parameters](https://pester.dev/docs/commands/InModuleScope)

Selective removal in a suite-owned session can clear conflicting commands while keeping other modules in place. The process can still hold an assembly or a class definition imported earlier. In particular, an existing caller can keep constructing the old PowerShell class after a later import supplies commands that construct the new class with the same name. Command identity and type identity therefore require separate checks when the test relies on types. A fresh process establishes a new type-loading context. [Microsoft `Remove-Module` documentation](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/remove-module?view=powershell-7.5) · [Microsoft class reloading guidance](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_classes?view=powershell-7.5#load-newly-changed-code-during-development)

### PSScriptAnalyzer CI Diagnostic Output

> For the actionable rule, see [PSScriptAnalyzer CI Diagnostic Output](STYLE_GUIDE.md#psscriptanalyzer-ci-diagnostic-output) in the main guide.

`Invoke-ScriptAnalyzer` returns `DiagnosticRecord` objects by default; it does not provide a built-in switch that emits GitHub Actions workflow annotations or Azure Pipelines logged issues. `-EnableExit` controls exit behavior, but translation from analyzer records to CI diagnostics belongs to the integration that writes the log commands. Those records include fields such as `ScriptPath` and severity values such as `Information`, `Warning`, `Error`, and `ParseError`, so the integration has enough structured data to format host-specific output deliberately.

GitHub Actions and Azure Pipelines consume different log command syntaxes. GitHub Actions workflow commands use forms such as `::notice`, `::warning`, and `::error` with comma-delimited properties and message data after `::`. Azure Pipelines logging commands use `##vso[task.logissue ...]` with semicolon-delimited properties. A command string that is valid for one host is ordinary log text to the other, so the selected syntax must follow the active host rather than a generic "CI" assumption.

Host detection should be explicit and conservative. GitHub Actions can be identified with `GITHUB_ACTIONS=true`, and path translation often also needs `GITHUB_WORKSPACE`. Azure Pipelines can be identified with `TF_BUILD=True` and/or Azure Pipelines `SYSTEM_*` variables. If these signals are missing, ambiguous, or contradictory, use host-neutral plain output. When writing the fallback to a CI log, render it safely for both CI hosts.

Dynamic command fields must be escaped according to the selected host syntax before the command is written. GitHub Actions workflow-command properties and message data use percent-encoding rules such as `%25`, `%0D`, `%0A`, `%3A`, and `%2C` in the relevant command fields. Azure Pipelines logging commands use a different escaping contract, including `%AZP25`, `%0A`, `%0D`, `%3B`, and `%5D` for percent signs, newlines, carriage returns, semicolons, and closing brackets. Escaping must cover paths, line numbers, rule names, titles, and diagnostic messages because any one of those values can contain characters that corrupt the command.

A CI runner can interpret portions of plain diagnostic output as commands. A line break in a displayed field can start a new physical log line. Fixed labels keep field values away from the start of a line, and encoding number signs keeps hash-prefixed command markers out of the displayed values. Apply these protections when rendering a copy for display. Doubling literal backslashes in the `\x23` example keeps existing escape-like text distinguishable from encoded number signs and doubles the separators in displayed Windows paths. File operations use the original path. Intentionally emitted annotations still need the active host’s command-field escaping. [GitHub Actions workflow commands](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-commands#about-workflow-commands) · [Azure Pipelines logging commands](https://learn.microsoft.com/en-us/azure/devops/pipelines/scripts/logging-commands?view=azure-devops#how-logging-commands-work)

File paths also need host-aware formatting. GitHub Actions workflow commands support a `file` property on `notice`, `warning`, and `error` commands, and GitHub examples use repository paths such as `app.js`. For GitHub Actions workflow commands, repository-relative paths are the safest portable form. Absolute paths under `GITHUB_WORKSPACE` may be normalized by the runner to workspace-relative paths, but paths outside the workspace should not be relied on for repository annotations. GitHub Checks API annotations use a required `path` value such as `assets/css/main.css`; this path should be repository-relative. Azure Pipelines logging-command guidance says file paths should be absolute, so `sourcepath` should be normalized to an absolute path before emitting `task.logissue`. PSScriptAnalyzer `DiagnosticRecord.ScriptPath` is the path of the analyzed file and may need translation before being emitted as a host-native diagnostic.

Severity mapping should be explicit. GitHub Actions can represent warnings and errors; informational findings can be notices if the integration intentionally supports that mapping. Azure Pipelines `task.logissue` supports `type=error` and `type=warning`, so informational findings should remain plain output or be included in summaries or artifacts. PSScriptAnalyzer `ParseError` should map to an error or failure diagnostic.

GitHub documents multiple annotation surfaces with different limits. Problem matchers document GitHub Actions display limits of 10 warning, 10 error, and 10 notice annotations per step, 50 annotations per job, and 50 annotations per run. The Checks API accepts a maximum of 50 annotations per API request and separately notes GitHub Actions warning/error per-step limits. Because analyzer output can exceed these display surfaces, annotations should complement plain output, summaries, or artifacts rather than replace them.

### Rationale for PSScriptAnalyzer Severity Filters

> For the normative rules, see [PSScriptAnalyzer Severity Filters and Parse Errors](STYLE_GUIDE.md#psscriptanalyzer-severity-filters-and-parse-errors) in the main guide.

#### Parser diagnostics in the tagged source

In the source at PSScriptAnalyzer 1.24.0 and 1.25.0, `AnalyzeScriptDefinition` and `AnalyzeFile` add relevant parser errors as `ParseError` diagnostics only when the effective severity selection is absent or includes `ParseError`. Before that branch, `TypeNotFound` parser errors are converted to `Information` diagnostics, and analysis continues with `AnalyzeSyntaxTree`. Omitting `ParseError` can therefore hide relevant parse diagnostics; it does not imply that every parser error is suppressed or that no other diagnostics are produced. A CI gate that relies only on the resulting analyzer records can miss a parse failure when no other counted diagnostic or independent failure signal makes it fail. This is an inference from tagged source, not an executed gate test. See [1.24.0 parse path](https://github.com/PowerShell/PSScriptAnalyzer/blob/4b4a136d3b669a1fc127f182e7360160e4919acb/Engine/ScriptAnalyzer.cs#L1491-L1533), [1.25.0 parse path](https://github.com/PowerShell/PSScriptAnalyzer/blob/f05704df81b2aca17dc027ee39b3fce106d418fc/Engine/ScriptAnalyzer.cs#L1453-L1495), [1.24.0 TypeNotFound handling](https://github.com/PowerShell/PSScriptAnalyzer/blob/4b4a136d3b669a1fc127f182e7360160e4919acb/Engine/ScriptAnalyzer.cs#L1706-L1726), and [1.25.0 TypeNotFound handling](https://github.com/PowerShell/PSScriptAnalyzer/blob/f05704df81b2aca17dc027ee39b3fce106d418fc/Engine/ScriptAnalyzer.cs#L1668-L1688).

#### Built-in script-rule eligibility

In the PSScriptAnalyzer 1.24.0 and 1.25.0 built-in script-rule path, the effective severity selection participates in rule eligibility before `AnalyzeScript` runs: `IsSeverityAllowed` compares the selected severities with `rule.GetSeverity()`, together with include/exclude, enabled-state, and help-file conditions. Enabling or configuring a rule does not guarantee its execution, and a settings-list omission alone does not establish effective omission when command-line severity values add to that selection. Settings cannot change a built-in rule's fixed severity. The examined `PSProvideCommentHelp` implementation returns `Information` for both rule metadata and its diagnostics; its documented configuration options do not provide a severity override. This finite source inspection does not establish that every built-in rule in every version has immutable severity. Inspect the actual rule metadata and configuration instead of assuming an override. See [1.24.0 eligibility](https://github.com/PowerShell/PSScriptAnalyzer/blob/4b4a136d3b669a1fc127f182e7360160e4919acb/Engine/ScriptAnalyzer.cs#L1987-L2017), [1.25.0 eligibility](https://github.com/PowerShell/PSScriptAnalyzer/blob/f05704df81b2aca17dc027ee39b3fce106d418fc/Engine/ScriptAnalyzer.cs#L1947-L1977), [ProvideCommentHelp metadata 1.24.0](https://github.com/PowerShell/PSScriptAnalyzer/blob/4b4a136d3b669a1fc127f182e7360160e4919acb/Rules/ProvideCommentHelp.cs#L156-L159), [ProvideCommentHelp metadata 1.25.0](https://github.com/PowerShell/PSScriptAnalyzer/blob/f05704df81b2aca17dc027ee39b3fce106d418fc/Rules/ProvideCommentHelp.cs#L156-L159), [ProvideCommentHelp diagnostics 1.24.0](https://github.com/PowerShell/PSScriptAnalyzer/blob/4b4a136d3b669a1fc127f182e7360160e4919acb/Rules/ProvideCommentHelp.cs#L175-L178), and [ProvideCommentHelp diagnostics 1.25.0](https://github.com/PowerShell/PSScriptAnalyzer/blob/f05704df81b2aca17dc027ee39b3fce106d418fc/Rules/ProvideCommentHelp.cs#L175-L178).

#### Settings and command-line severity

Do not assume command-line `-Severity` replaces the settings-file selection. In the source at PSScriptAnalyzer 1.24.0 and 1.25.0, `BeginProcessing` applies the settings and then initializes analysis with the command arguments; `UpdateSettings` and `Initialize` combine the settings and command severity selections by union. Command values can therefore make a severity effective even when it is absent from the displayed settings. The same-tag help instead describes profile precedence and filtering only after all rules run; those descriptions conflict with the examined initialization and built-in script-rule selection paths and are not positive evidence for them. This is a source comparison, not a runtime adjudication. Fix the actual settings to satisfy the file-consistency rule in the main guide and verify the records and failure signals that reach the actual gate. See [1.24.0 command initialization](https://github.com/PowerShell/PSScriptAnalyzer/blob/4b4a136d3b669a1fc127f182e7360160e4919acb/Engine/Commands/InvokeScriptAnalyzerCommand.cs#L274-L372), [1.25.0 command initialization](https://github.com/PowerShell/PSScriptAnalyzer/blob/f05704df81b2aca17dc027ee39b3fce106d418fc/Engine/Commands/InvokeScriptAnalyzerCommand.cs#L272-L370), [1.24.0 severity union](https://github.com/PowerShell/PSScriptAnalyzer/blob/4b4a136d3b669a1fc127f182e7360160e4919acb/Engine/ScriptAnalyzer.cs#L678-L836), [1.25.0 severity union](https://github.com/PowerShell/PSScriptAnalyzer/blob/f05704df81b2aca17dc027ee39b3fce106d418fc/Engine/ScriptAnalyzer.cs#L643-L798), [contrary precedence help 1.24.0](https://github.com/PowerShell/PSScriptAnalyzer/blob/4b4a136d3b669a1fc127f182e7360160e4919acb/docs/Cmdlets/Invoke-ScriptAnalyzer.md#L181-L199), [1.25.0](https://github.com/PowerShell/PSScriptAnalyzer/blob/f05704df81b2aca17dc027ee39b3fce106d418fc/docs/Cmdlets/Invoke-ScriptAnalyzer.md#L181-L199), [contrary filtering help 1.24.0](https://github.com/PowerShell/PSScriptAnalyzer/blob/4b4a136d3b669a1fc127f182e7360160e4919acb/docs/Cmdlets/Invoke-ScriptAnalyzer.md#L530-L547), and [1.25.0](https://github.com/PowerShell/PSScriptAnalyzer/blob/f05704df81b2aca17dc027ee39b3fce106d418fc/docs/Cmdlets/Invoke-ScriptAnalyzer.md#L530-L547).

#### Limits of the metadata check

The tagged `Get-ScriptAnalyzerRule` implementation returns rule metadata from `GetSeverity`; that metadata check does not prove the actual settings were discovered, a rule executed, or a gate failed. The main guide recommends this metadata check for repository settings. The upstream sources describe the metadata API. The behavior claims here come from the tagged source. See [Get-ScriptAnalyzerRule metadata 1.24.0](https://github.com/PowerShell/PSScriptAnalyzer/blob/4b4a136d3b669a1fc127f182e7360160e4919acb/Engine/Commands/GetScriptAnalyzerRuleCommand.cs#L98-L121), and [1.25.0](https://github.com/PowerShell/PSScriptAnalyzer/blob/f05704df81b2aca17dc027ee39b3fce106d418fc/Engine/Commands/GetScriptAnalyzerRuleCommand.cs#L98-L121).

This rule is document guidance, not evidence that an actual CI gate parses every input or fails closed. The repository should test the committed settings and separately validate the analyzer records and failure signals that reach its gate. The source inspection is finite and version-specific; it is not a runtime test or a universal claim about every analyzer version.

### Running Pester Tests

> For the actionable rule, see [Running Pester Tests](STYLE_GUIDE.md#running-pester-tests) in the main guide.

The framework version is part of the test contract. A repository can have several Pester versions installed or load a built-in version before its tests start, so installation alone does not prove which code ran. Import the required version and check the loaded module. A mismatched loaded version or failed import should stop the run with a clear error.

On Windows PowerShell 5.1 and PowerShell 7.6.9 with Pester 6.3.0, installed-module enumeration reported the manifest path (`Pester.psd1`) and the loaded module reported the script-module path (`Pester.psm1`). Comparing those paths rejects a valid import. Verify that one loaded module has the required version and that its GUID and module directory match the same installed candidate.

Pester 6.3.0's per-file discovery/run lifecycle makes discovery data local to each test file. `BeforeDiscovery` is the supported place for data required while Pester discovers parameterized tests. Runtime setup belongs in the appropriate setup block. When multiple setup or teardown blocks remain, written order and reverse teardown order are observable behavior and need a focused ordering check. These rules do not require parallel execution.

**Basic invocation:**

```powershell
Invoke-Pester -Path tests/
```

**Detailed output:**

```powershell
Invoke-Pester -Path tests/ -Output Detailed
```

**Single test file:**

```powershell
Invoke-Pester -Path tests/Get-UserInfo.Tests.ps1
```

For CI, the guide's configuration example combines exact file selection with detailed output, NUnit results, and a nonzero exit on failure. In Pester 6.3.0, NUnitXml puts a direct test in its own suite when the same block also contains a child block. A report consumer needs to find test cases at either depth. [Pester 6.3.0 release notes](https://github.com/pester/Pester/releases/tag/6.3.0#6.3.0-potentially-breaking-changes)

#### Why CI Pester discovery must be scoped to the project test root

A CI workflow that discovers tests from the repository root can produce a misleading green result by finding tests the project does not actually own. For example, a repository can contain `samples/template/Example.Tests.ps1` from a starter project while the real `tests/` directory is missing. A root scan such as `Get-ChildItem -Path . -Filter '*.Tests.ps1' -Recurse` will find and execute the sample test, so CI reports that Pester passed even though the project's real test suite is absent.

Scoping discovery to `tests/` or to the project's documented test root converts that situation into the intended signal: either the owned tests run, or the workflow reports that no owned Pester tests were found. It also prevents vendored modules, dependencies, scaffolding, and examples from changing the test surface area behind the project's back.

#### Why discovery and execution need a single test-root source of truth

The preflight decision and Pester execution both depend on the exact owned file list. Scanning a different directory during execution can pick up unrelated tests or omit files from the list.

In Pester 6.3.0, an explicit hidden-file path supplied to `Run.Path` or `New-PesterContainer -Path` can be omitted when the finder resolves it with `Get-Item`. Creating a file container from each original `FileInfo` preserves its provider path and file-based setup, including relative paths. The parallel worker reconstructs path inputs, so this example runs the file containers sequentially and clears the other input lists. [Pinned file finder](https://github.com/pester/Pester/blob/5f29e9dd38da4c06afcec3eb8620378e128158f6/src/Pester.RSpec.ps1#L15-L112) · [Container factory](https://github.com/pester/Pester/blob/5f29e9dd38da4c06afcec3eb8620378e128158f6/src/csharp/Pester/ContainerInfo.cs#L7-L22) · [Parallel worker](https://github.com/pester/Pester/blob/5f29e9dd38da4c06afcec3eb8620378e128158f6/src/functions/Pester.Parallel.ps1#L459-L472)

Pester dot-sources each file using its `PSPath`. Windows PowerShell 5.1 can expand brackets in that path and invoke a different file. The example escapes the invocation string on that host, including literal backticks. The original `FileInfo`, its `FullName`, and the file's attributes remain intact. PowerShell 7.6.9 used the original provider path for the tested names. [Pinned file invocation](https://github.com/pester/Pester/blob/5f29e9dd38da4c06afcec3eb8620378e128158f6/src/Pester.Runtime.ps1#L3112-L3129) · [Wildcard escaping fix](https://github.com/PowerShell/PowerShell/pull/25211)

#### Why discovery must fail closed

An absent test root or an existing root with no owned test files can be an intentional state. Other discovery failures are defects: a file at the root path, denied access, I/O failure, or invalid configuration must not be mistaken for "no tests." The FileSystem provider can report an invalid Windows name as missing. The example checks all configured Windows components for reserved stems and uses a 255 UTF-16 code-unit bound before lookup. The bound matches a common Windows volume limit. It catches an overlong component even if an earlier directory is missing. Actual volume and total path limits can differ. A direct filesystem attribute query confirms provider-reported absence and surfaces other errors on reachable paths. On POSIX, the example allows a skip only if each unvisited component fits within the [ext4 limit of 255 bytes](https://docs.kernel.org/filesystems/ext4/directory.html) when counted as UTF-8. A missing directory prevents the filesystem from checking those components. Use the target filesystem’s rules when it needs a different check. Existing paths keep their normal filesystem checks. [Windows naming conventions](https://learn.microsoft.com/en-us/windows/win32/fileio/naming-a-file#naming-conventions) describe reserved stems, including those with extensions or superscript digits. [Windows path length limits](https://learn.microsoft.com/en-us/windows/win32/fileio/maximum-file-path-limitation) describe volume-dependent limits. [File.GetAttributes](https://learn.microsoft.com/en-us/dotnet/api/system.io.file.getattributes) documents the exceptions for the direct query.

The earlier FileSystem provider filter accepted case variants of the `.Tests.ps1` suffix. The explicit owned list matches the exact suffix, so it excludes `Example.tests.PS1` and `Example.Tests.ps1.txt`. Give an intended owned test the exact suffix, for example `Example.Tests.ps1`. The configured directory segments have their own comparison rule because segment matching defines which trees discovery may enter.

The CI example requires an ordinary filesystem workspace before it selects the trusted walk root. It validates the relative root before discovery and checks each configured component against the original names listed by its parent. Windows may accept a short alias for a different listed name, so a successful lookup alone does not establish ownership. The example visits one directory at a time to apply exact segment exclusions before descent. On Windows, it checks each eligible original name before it reads attributes, enqueues a directory, or accepts a test file. A provider lookup can trim a trailing period or space and select a different directory. The example builds each relative walk path from checked listed components. The shared ordinal comparer ignores case on Windows and retains it on Unix. Linguistic matching can ignore a soft hyphen, which would let an excluded name hide tests under a distinct owned directory. It rejects eligible entries with the reparse-point attribute, which includes symbolic links and Windows junctions. On Unix, it uses the filesystem provider's non-following `UnixStat.ItemType` to require a regular file. A `FileInfo` object can also describe a named pipe. The example refuses literal POSIX backslashes in eligible names before passing paths to a provider. The original ordinary file objects, including hidden files, control the skip decision and `Run.Container`. `-ErrorAction Stop` makes enumeration failures reach CI. A supported result-to-exit path makes failing tests return a nonzero process status.

### Mocking External Dependencies

> For the normative rules, see [Mocking External Dependencies](STYLE_GUIDE.md#mocking-external-dependencies) in the main guide.

Pester deprecated `Assert-MockCalled` and `Assert-VerifiableMock` in the 5.0.0 release and removed them in 6.0.0. The supported 6.3.0 interfaces are `Should -Invoke` and `Should -InvokeVerifiable`; invocation checks remain optional when they do not add value. See the [Pester 5.0.0 release](https://github.com/pester/Pester/releases/tag/5.0.0) and [Pester 6.0.0 release](https://github.com/pester/Pester/releases/tag/6.0.0).

For `Should -Invoke`, positive `-Times N` without `-Exactly` means at least N calls. Zero is intentionally different: `-Times 0` asserts that no calls occurred. When the exact count is part of the contract, use `-Exactly`. A `-ParameterFilter` can narrow which invocations count; it does not include invalid extra calls in that result. Pair a filtered count with an unfiltered total when both cardinality and valid arguments matter.

A filtered mock miss does not imply that Pester will run the original command. Use a deliberate default mock if an unmatched call should reach the original command. The example resolves and caches the real command before installing the mocks so the fallback target is explicit. Pester 6.3.0 also makes a mock body's call to the command it mocks reach the real command. An invocation assertion belongs at runtime, after the mock can record calls. Pester 6.3.0 reports a discovery error if it runs directly in a `Describe` or `Context` body. [Pester 6.3.0 release notes](https://github.com/pester/Pester/releases/tag/6.3.0#6.3.0-potentially-breaking-changes)

### Asserting Query and Command Strings Sent to Mocks

> For the normative rules, see [Asserting Query and Command Strings Sent to Mocks](STYLE_GUIDE.md#asserting-query-and-command-strings-sent-to-mocks) in the main guide.

A mock supplies a controlled return value without sending the composed string through the real service's parser or semantic validation. A return-code or call-count assertion can therefore pass while the string itself is malformed. Positive structural assertions detect missing required clauses. A complementary negative assertion detects a known invalid construct that can coexist with the required clause; neither check replaces the other.

Whitespace-tolerant structural patterns avoid coupling a test to formatting when formatting is not part of the contract. The KQL example anchors its check to the declared source and first pipeline stage. A match anywhere in the query can accept the expected words inside a comment or a quoted value. Case-sensitive checks matter for languages such as KQL. Whole-string equality is appropriate only when exact text is required. When using a filtered invocation count, an unfiltered total is also needed so an invalid extra call cannot disappear from the filtered result. Script-scoped capture makes the mock and assertion address the same per-test collection even when a caller-local variable has the same name. Each test initializes its own capture state to preserve isolation.

These assertions establish what the code sent to the mock; they do not prove that the service accepts the string. Where practical, validate it through an integration test or an offline parser. This is a recommendation for additional evidence, not a requirement to use both validation methods for every test.

#### Motivating case

At [GloryRole issue #52](https://github.com/franklesniak/GloryRole/issues/52), the code at commit [`8a4d6fe33d076c1c1c29da8abbc4d51885a3ba68`](https://github.com/franklesniak/GloryRole/commit/8a4d6fe33d076c1c1c29da8abbc4d51885a3ba68) used `project-rename TimeGenerated = min_TimeGenerated` after `summarize arg_min(TimeGenerated, ...)`. The reported service response was `BadRequest` / `SEM0001` for an unresolved `min_TimeGenerated` column. Passing mocked Pester jobs did not show that the service accepted the query. The [Kusto `arg_min` reference](https://learn.microsoft.com/en-us/kusto/query/arg-min-aggregation-function) distinguishes the output column name from the source column expression; checking only for `arg_min` would still allow the invalid rename.

### Testing Strongly-Typed Array Properties

> For the normative rules, see [Testing Strongly-Typed Array Properties](STYLE_GUIDE.md#testing-strongly-typed-array-properties) in the main guide.

#### Why `Should -Not -BeNullOrEmpty` before `.Count`

When a property is `$null` or an empty array, `$obj.Prop.Count | Should -BeGreaterThan 0` can produce the same generic failure message—such as *"Expected the actual value to be greater than 0, but got 0"*—because in PowerShell `$null.Count` also evaluates to `0`. In contrast, `$obj.Prop | Should -Not -BeNullOrEmpty` immediately communicates that the value was null or empty, giving the developer a much clearer signal about what went wrong. Testing non-emptiness first also guards subsequent assertions—such as type checks—from operating on a `$null` value that would produce misleading results.

#### Why permitting `[object[]]` weakens the test

When production code intentionally casts a property to a strongly-typed array like `[string[]]`, the test exists to ensure that cast is preserved. If a future refactor accidentally removes the cast, the property silently degrades to `[object[]]`—PowerShell's default array type. A disjunction such as `($x -is [string[]]) -or ($x -is [object[]])` will still pass in that scenario, defeating the purpose of the assertion. By requiring the exact type match (`-is [string[]]` alone), the test catches the regression immediately.

#### Why `Should -BeOfType [string[]]` is discouraged for array-type assertions

Pester's `-BeOfType` assertion receives its input through the PowerShell pipeline. When an array is piped (`$x | Should -BeOfType [string[]]`), PowerShell unrolls the array and sends each element individually to `Should`. Pester then evaluates `-BeOfType` against each *element*, not against the *array itself*. This means the assertion tests whether each string is of type `[string[]]`—which it is not—and the test fails even when the property is correctly typed.

A workaround exists: the unary comma operator (`, $x | Should -BeOfType [string[]]`) wraps the array in a single-element wrapper array so that the original array survives pipeline unrolling as a single object. However, this idiom is obscure and error-prone; contributors unfamiliar with the trick may remove the comma or misunderstand the intent. The `-is` operator pattern (`($x -is [string[]]) | Should -BeTrue`) avoids pipeline unrolling entirely, is self-documenting, and is consistent across all array-type assertions.

### Behavioral and Structural Assertions Rationale

> For the corresponding rules, see [Behavioral and Structural Assertions](STYLE_GUIDE.md#behavioral-and-structural-assertions) in the main guide.

The getter's output establishes what callers receive. A private variable name cannot establish what the getter retains. A rename can make a name-based check pass even when the same objects remain captured. A new array can hold the original row references. The observation in the guide compares reference identity, so it recognizes the same rows in the tested module's variables, including one level of list or array elements.

A getter without a closure module can still use its argument, another object, or static state. A zero count in this fixture means no known row appeared among the inspected values. It describes that bounded observation. Heap size or reachability through other roots needs evidence specific to that requirement.

### Defensive Assertions Before Iteration and Indexing

> For the normative rules, see [Defensive Assertions Before Iteration and Indexing](STYLE_GUIDE.md#defensive-assertions-before-iteration-and-indexing) in the main guide.

#### Why `foreach` over `$null` or an empty collection is a silent-pass risk

In PowerShell, `foreach ($x in $null) { ... }` and `foreach ($x in @()) { ... }` both execute zero loop iterations. When a Pester `It` block places all of its `Should` assertions inside such a `foreach`, a bug that causes the function under test to return `$null` or an empty array will not trigger any assertion failure—the test silently passes with zero evaluated assertions. This is one of the most dangerous patterns in Pester tests because it gives a green test result for fundamentally broken code. A single `Should -Not -BeNullOrEmpty` assertion before the loop converts that silent pass into an immediate, descriptive failure.

#### Why a direct Pester assertion is more actionable than a runtime indexing error

When a test accesses `$arrResult[0]` without first asserting the collection count, a `$null` or empty result produces a runtime error such as *"Cannot index into a null array"* rather than a structured Pester failure. This runtime error obscures the root cause—the function returned unexpected output—behind an implementation detail of the test itself. A pre-index `$arrResult.Count | Should -Be <N>` assertion produces a clear Pester message like *"Expected 1, but got 0"*, immediately signaling that the function's output contract was violated, not the test code.

#### Why outer-collection and nested-property assertions protect different failure modes

An outer assertion like `$arrResult.Count | Should -Be 1` confirms that the top-level collection has the expected number of elements, but it says nothing about the structure of each element. A nested assertion like `$arrResult[0].Principals | Should -Not -BeNullOrEmpty` confirms that a specific property within that element is populated. These guard against different regression scenarios: one where the function returns too few (or too many) top-level results, and another where the function returns the right number of results but with missing or empty nested data. Both assertions are needed to fully protect subsequent indexed access into the nested property.

#### How pre-assertions strengthen Arrange-Act-Assert

The Arrange-Act-Assert pattern structures a test into setup, execution, and verification phases. Defensive pre-assertions fit naturally at the beginning of the Assert phase as *structural guards* that validate the shape and size of the result before the test proceeds to verify specific values. This layered approach ensures that each assertion failure maps to a single, unambiguous cause: a structural guard failure means the output contract was violated at a structural level, while a value assertion failure means the structure was correct but a specific value was wrong. Without these guards, a single failure can be ambiguous—did the function return the wrong value, or did it return nothing at all?

### Why Check Tests Against Deliberate Changes

> For the actionable guidance, see [Checking Tests Against Deliberate Changes](STYLE_GUIDE.md#checking-tests-against-deliberate-changes) in the main guide.

A passing baseline establishes the starting behavior. Comparing that baseline with one deliberate change at a time makes a new failure easier to attribute. Correct alternatives check the other side of the contract. A test that fails after a private rename or a permitted container change may depend on an implementation detail. Passing the alternatives provides evidence for the variations tried. Coverage of other valid implementations and undiscovered mistakes remains open.

Distinct values and a real call chain make data-flow mistakes visible. An exact output check can expose a repeated column after the count check passes. Moving an item before a chained lookup exposes a positional assumption that the original arrangement could hide. An execution marker checks a different observable effect. A function can change the marker and still return the expected text. Checking the marker first reports that effect even when the returned text also differs.

Two cases can both detect the same sampled mistakes. Either may look redundant while both are present. Removing both can lose all detection for those mistakes. Reviewing one removal at a time reveals that dependency, and reviewing the contract preserves cases that exercise boundaries, platform differences, error paths, or named examples outside the finite sample. A few targeted changes can supply this evidence without introducing a mutation framework, exhaustive score, or timing target.

### Asserting Successful Execution With Should -Not -Throw

> For the normative rules, see [Asserting Successful Execution With Should -Not -Throw](STYLE_GUIDE.md#asserting-successful-execution-with-should--not--throw) in the main guide.

#### Why `try/catch` plus negated assertions on exception text is a silent-pass risk

A success-case test that wraps the call in `try { ... } catch { $objErrorRecord = $_ }` and then asserts only `$objErrorRecord.Exception.Message | Should -Not -Match '<pattern>'` is structurally fragile. The test passes under two very different conditions: (1) the call did not throw at all (the intended success path), and (2) the call threw for some unrelated reason and the exception message simply did not contain the negated pattern. Case (2) is a false positive: the function under test failed, but the test reports green. Worse, as the implementation evolves, the exception text can change for reasons wholly unrelated to the behavior being tested—error messages are rephrased, wrapping exceptions are added or removed, localization is introduced—and none of those changes would cause the negated assertion to fail. The test becomes a permanent green light that cannot distinguish success from a broad class of unrelated failures.

#### Why `{ ... } | Should -Not -Throw` is the correct pattern for asserting success

`Should -Not -Throw` evaluates the script block and fails the test on **any** exception, regardless of type, message, or origin. This is exactly the semantics required of a success-case assertion: "the call completed without throwing." There is no pattern to maintain, no message text that can drift, and no silent-pass path. A regression that introduces any new exception—expected or not, related or not—immediately produces a descriptive Pester failure that names the thrown exception, making the root cause easy to diagnose. The idiom is also self-documenting: a reader sees the script block and `Should -Not -Throw` and immediately understands that the assertion under test is "this does not throw."

#### Why expected-failure tests are different and must use positive assertions

Tests that verify a *specific expected failure* are the inverse problem: their purpose is to confirm that a particular exception condition is reached. These tests legitimately need to inspect exception details, but their follow-up assertions on the captured exception **MUST** fail when the expected exception is absent or different. `Should -Throw -ExpectedMessage '<pattern>'` fails both when no exception is thrown and when an exception is thrown whose message does not match the pattern—both are defects. Capturing the exception in a `catch` block and then asserting `$objErrorRecord.Exception.Message | Should -Match '<pattern>'` is similarly safe, because `$objErrorRecord` is `$null` when no exception was thrown and the `-Match` assertion fails on `$null`. The failure mode that must be avoided is a negated assertion against exception **text** (`Should -Not -Match`, `Should -Not -Be` against `$objErrorRecord.Exception.Message`) used as the *only* check, because any input that makes the negated predicate true—including the absence of any exception at all, or an exception with a totally unrelated message—counts as a pass. A presence-guard assertion such as `$objErrorRecord | Should -Not -BeNullOrEmpty` against the captured `ErrorRecord` itself is not subject to this failure mode: it fails precisely when `$objErrorRecord` is `$null`, which is the "expected exception absent" case, and is therefore explicitly permitted — and recommended — as a structural guard before dereferencing `$objErrorRecord.Exception`.

#### How to capture the thrown exception for follow-up assertions

`Should -Throw` on its own does not implicitly expose the thrown exception to subsequent statements, so any follow-up assertion against the exception needs an explicit capture mechanism. Pester 6.3.0 supports both capture patterns. The first is `Should -Throw -PassThru`, which evaluates the script block, asserts that it throws, and returns the thrown `ErrorRecord` as its output so it can be assigned to a variable and inspected—for example, `$objErrorRecord = { ... } | Should -Throw -PassThru; $objErrorRecord | Should -Not -BeNullOrEmpty -ErrorAction Stop; $objErrorRecord.Exception.Message | Should -Match '<pattern>'`. With soft assertions (`Should.ErrorAction = 'Continue'`), a block that does not throw leaves no error record, so `-ErrorAction Stop` on the presence check ends this test before it reads `.Exception.Message`. The second is the classic `try { ... } catch { $objErrorRecord = $_ }` pattern, in which the caught `$_` is an `ErrorRecord` whose `Exception` property exposes the same detail; a presence-guard assertion such as `$objErrorRecord | Should -Not -BeNullOrEmpty` followed by `$objErrorRecord.Exception.Message | Should -Match '<pattern>'` is safe because both assertions fail when `$objErrorRecord` is `$null`. Both idioms are acceptable; the critical constraint is that the follow-up assertions on the captured exception fail when the expected exception is absent or different. Assertions that satisfy this constraint include both positive predicates on exception detail (`Should -Match`, `Should -Be`, `Should -BeOfType`, etc.) and the presence guard `Should -Not -BeNullOrEmpty` against the captured `ErrorRecord` itself — despite using `-Not`, the presence guard fails precisely in the absent-exception case and is therefore consistent with (and complementary to) the rule. What **MUST NOT** be used as the sole follow-up check is a negated predicate against exception **text** (e.g., `$objErrorRecord.Exception.Message | Should -Not -Match '<pattern>'`), because that assertion is silently satisfied by any exception whose message does not match — including unrelated exceptions and the absence of an exception altogether.

#### Motivating case

This rule was added in response to a review thread on [franklesniak/PSStyleGuide#37](https://github.com/franklesniak/PSStyleGuide/pull/37) (review comment `r3121685195`), which surfaced Pester success-case tests written as `try/catch` with `Should -Not -Match` assertions on `$e.Exception.Message`. In that context, a regression that caused the function under test to throw an unrelated exception would still have produced a green test result, because the negated message assertion was satisfied by any message that did not happen to contain the forbidden substring. Codifying the `{ ... } | Should -Not -Throw` requirement prevents that silent-pass class of test from recurring.

<!-- full-guide-v1 appendices-start -->
