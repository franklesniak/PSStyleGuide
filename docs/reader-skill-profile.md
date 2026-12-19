<!-- markdownlint-disable MD013 -->

# Reader Profile: PowerShell Writing Style

## Metadata

- **Status:** Active
- **Owner:** Repository Maintainers
- **Last Updated:** 2026-12-19
- **Scope:** Expected reader contribution when authoring PowerShell code and applicable validation under PowerShell Writing Style.

## Profile Scope

- **Rubric:** [Reader Capability Rubric for Technical Style Guides](reader-skill-rating-scale.md), Version 1.0.20261219.0. Canonical path PSStyleGuide/docs/reader-skill-rating-scale.md. SHA-256 `3E3905F75F886AE1865707C28AA23E9832827F232733B2932C16BC06D84788CF`.
- **Guide sources:** [PowerShell Writing Style](../STYLE_GUIDE.md). All line citations identify the source at the revision below.
- **Incorporated external sources:** [RFC 2119](https://www.rfc-editor.org/rfc/rfc2119) supplies keyword meanings under `STYLE_GUIDE.md`, **Keywords**, lines 22–26. [Approved Verbs for PowerShell Commands](https://learn.microsoft.com/en-us/powershell/scripting/developer/cmdlet/approved-verbs-for-windows-powershell-commands?view=powershell-7.5) is the reference list under **Script and Function Naming: Approved Verbs**, lines 525–531. Older-runtime OS checks use the PowerShell_Resources [Test-Windows](https://github.com/franklesniak/PowerShell_Resources/blob/master/Test-Windows.ps1), [Test-macOS](https://github.com/franklesniak/PowerShell_Resources/blob/master/Test-macOS.ps1), or [Test-Linux](https://github.com/franklesniak/PowerShell_Resources/blob/master/Test-Linux.ps1) helper under **Cross-Version OS Detection**, lines 2718–2734. The `.NET` file-writeability method uses the PowerShell_Resources [Test-FileWriteability](https://github.com/franklesniak/PowerShell_Resources/blob/master/Test-FileWriteability.ps1) implementation under **File Writeability Testing**, lines 2648–2699. **Error Detection: Reference-Based Comparison**, lines 2122–2150, directs readers running its examples to load [Get-ReferenceToLastError](https://github.com/franklesniak/PowerShell_Resources/blob/95f9348295ae04eae033b53598c53d2347d89f49/Get-ReferenceToLastError.ps1) and [Test-ErrorOccurred](https://github.com/franklesniak/PowerShell_Resources/blob/95f9348295ae04eae033b53598c53d2347d89f49/Test-ErrorOccurred.ps1).
- **Source revision:** Commit `f44def15e97cf76738615fce2bfb92cb79a3663e`, tree `3ff10b7b50a85d74cc0ddde8c97840c21676de26`.
- **Reader audience:** A typical human developer authoring PowerShell `.ps1` work, including an author using the guide in an adopting repository. The repository README identifies human developers and applies the same guide to hand-written and AI-generated code. See `README.md`, lines 3–7, and `STYLE_GUIDE.md`, **Metadata**, **Applicability and Portability**, and **Quick Reference Checklist**, lines 7–32.
- **Audience interpretations considered:** Minimal baseline only.
- **Applicability conditions:** Apply `[All]`, `[Modern]`, and `[v1.0]` according to the declared target and each rule's conditions. Requirements on optional toolchains, file types, and repository features apply when the project uses or intentionally adopts them. A script's runtime target and its test host each have their own requirements. See `STYLE_GUIDE.md`, lines 14–32 and 3064–3108.
- **Shared baseline:** Minimal baseline. It covers reading the guide, editing covered files, running a spelled-out command and viewing its output, and following an explicit reference. The guide establishes no PowerShell or tool prerequisite for the whole audience.
- **Permitted lookups:** Default — guide sources available to this audience. Default — output of an assigned check or reader-visible workflow. Default — official public documentation and built-in help for named languages, formats, and tools. The guide names `Get-Verb` for approved verbs, official sources for acronym spellings, and `Get-ScriptAnalyzerRule` for rule severities. See `STYLE_GUIDE.md`, lines 525–531, 756–760, and 3880–3926.
- **Lookups not permitted:** None stated.
- **Mandatory methods and workflow constraints:** Use the target-specific methods in the task rows. Actual conflicts follow documented adopting-repository precedence. Applicable Pester work uses the documented stable version, supported host, and assigned local or CI sequence. Analyzer integration work follows the guide's brace, filter, and diagnostic rules where adopted. See `STYLE_GUIDE.md`, lines 14–20, 274–282, 3064–3108, and 3868–4010.

Guide navigation: [Quick Reference Checklist](../STYLE_GUIDE.md#quick-reference-checklist), [Keywords](../STYLE_GUIDE.md#keywords), [Functions and Parameter Blocks](../STYLE_GUIDE.md#functions-and-parameter-blocks), [Testing with Pester](../STYLE_GUIDE.md#testing-with-pester), [Editor and Analyzer Settings](../STYLE_GUIDE.md#editor-and-analyzer-settings), [Language Interop, Versioning, and .NET](../STYLE_GUIDE.md#language-interop-versioning-and-net), [Prefer `-LiteralPath` Over `-Path` for Concrete Paths](../STYLE_GUIDE.md#prefer--literalpath-over--path-for-concrete-paths), and [Comment-Based Help: Structure and Format](../STYLE_GUIDE.md#comment-based-help-structure-and-format).

## Skills

### Skill: Justifying Departures from Strong Recommendations

- **Applicability conditions:** When departing from a **SHOULD** or **RECOMMENDED** practice.
- **Grouping basis:** The general requirement in `STYLE_GUIDE.md`, **Keywords**, lines 22–26.
- **Skill rating:** Insufficient evidence.
- **Determining tasks:** Provide a justification for each departure from a strong recommendation.
- **Evidence gaps:** Provide a justification for each departure from a strong recommendation.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Provide a justification for each departure from a strong recommendation. | Insufficient evidence. No ceiling established. | Guide-based. `STYLE_GUIDE.md`, **Keywords**, lines 22–26. | The guide requires a justification but does not define its acceptance criteria or a recording location. |

### Skill: Indentation Rules

- **Applicability conditions:** Same as profile.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 219–222.
- **Skill rating:** Level 2.
- **Determining tasks:** Use four spaces per nested indentation level and omit tabs.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Use four spaces per nested indentation level and omit tabs. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 219–222. | Recognize nesting in the work and apply the stated count. |

### Skill: Brace Placement and Connected Keywords

- **Applicability conditions:** Same as profile.
- **Grouping basis:** **Brace Placement (OTBS)** and **Exception: catch, finally, and else Keywords** specify complementary treatments of the brace-layout result.
- **Skill rating:** Level 2.
- **Determining tasks:** Place opening and closing braces and the connected keywords on the prescribed lines.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Place opening and closing braces and the connected keywords on the prescribed lines. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 223–263. | Recognize block boundaries and distinguish permitted empty blocks from nonempty blocks. Apply the matching layout. |

### Skill: Operator Spacing and Alignment

- **Applicability conditions:** Same as profile.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 264–269.
- **Skill rating:** Level 2.
- **Determining tasks:** Use one space around operators, add a space after commas, omit alignment padding, avoid unnecessary interior whitespace, and avoid semicolon line terminators.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Use one space around operators and omit alignment padding. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 264–269. | Identify operators and remove padding according to the fixed rule. |
| Put one space after commas in parameter lists and arrays. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 264–269. | Identify comma separators in parameter lists and arrays and apply the fixed spacing rule. |
| Avoid unnecessary spaces inside parentheses, brackets, and subexpressions. | Level 2. | Guide-based. `STYLE_GUIDE.md`, line 266. | Identify unnecessary interior whitespace and remove it under the fixed rule. |
| Avoid semicolons as line terminators. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 264–269. | Identify semicolons used to terminate lines and remove them; any departure requires the justification recorded under **Justifying Departures from Strong Recommendations**. |

### Skill: Brace Enforcement with PSScriptAnalyzer

- **Applicability conditions:** When the project uses PSScriptAnalyzer for the guide's brace style.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 274–282.
- **Skill rating:** Level 2.
- **Determining tasks:** Apply the brace rule settings and account for findings on permitted empty blocks. Disable or exclude conflicting assignment-alignment checks when configuring this analyzer surface.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Apply the brace rule settings and account for findings on permitted empty blocks. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 274–282. | Select the named rules, review reports against the empty-block exception, and use the supplied multiline form if the project requires zero brace findings. |
| Disable or exclude conflicting assignment-alignment checks when configuring this analyzer surface. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 274–282. | Identify whether the rule is effectively selected, then use the stated settings and review existing operator padding independently. |

### Skill: Editor Formatting Verification

- **Applicability conditions:** When a project uses editor formatting for PowerShell code.
- **Grouping basis:** The effective-settings and resulting-layout verification in `STYLE_GUIDE.md`, **Editor and Analyzer Settings**, lines 270–272.
- **Skill rating:** Level 2.
- **Determining tasks:** Verify effective editor formatting settings and resulting layout for the versions the project supports.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Verify the effective editor formatting settings and resulting layout with the versions the project supports. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 270–272. | Identify supported versions, check effective settings, and inspect the layout they produce. |

### Skill: Line Length and Wrapping

- **Applicability conditions:** Same as profile.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 307–357.
- **Skill rating:** Insufficient evidence.
- **Determining tasks:** Wrap long lines and preserve semantics and useful indivisible text.
- **Evidence gaps:** Wrap long lines and preserve semantics and useful indivisible text.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Wrap long lines and preserve semantics and useful indivisible text. | Insufficient evidence. No ceiling established. | Guide-based. `STYLE_GUIDE.md`, lines 307–357. | The 114-character threshold and continuation patterns are fixed. The criteria for when readability or usability requires a different line break can change the remaining contribution. |

### Skill: Long-Line Analyzer Settings

- **Applicability conditions:** When the project uses the optional long-line check.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 309–311.
- **Skill rating:** Level 2.
- **Determining tasks:** Configure the optional analyzer check at 114 characters.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Configure the optional analyzer check at 114 characters. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 309–311. | Locate its selection and set the named rule and threshold. Its report can include lines the guide lets the author retain. |

### Skill: Multi-line Method Indentation

- **Applicability conditions:** Same as profile.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 359–381.
- **Skill rating:** Level 2.
- **Determining tasks:** Indent continuation arguments and embedded script blocks by the prescribed amount.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Indent continuation arguments and embedded script blocks by the prescribed amount. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 359–381. | Classify the method arguments and script-block nesting and apply the given levels. |

### Skill: Blank Line Usage

- **Applicability conditions:** Same as profile.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 383–409.
- **Skill rating:** Insufficient evidence.
- **Determining tasks:** Group related logic inside functions using blank lines.
- **Evidence gaps:** Group related logic inside functions using blank lines.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Group related logic inside functions using blank lines. | Insufficient evidence. No ceiling established. | Guide-based. `STYLE_GUIDE.md`, lines 383–409. | The source does not establish the acceptance boundary for grouping related logic inside functions. |
| Remove spaces and tabs from blank lines. | Level 1. | Guide-based. `STYLE_GUIDE.md`, lines 383–409. | Locate blank lines and make them physically empty. |
| Separate function definitions using the prescribed blank lines. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 383–409. | Recognize each function boundary and apply the supplied count. |

### Skill: Trailing Whitespace

- **Applicability conditions:** Same as profile.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 411–413.
- **Skill rating:** Level 1.
- **Determining tasks:** Remove trailing spaces and tabs from lines.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Remove trailing spaces and tabs from lines. | Level 1. | Guide-based. `STYLE_GUIDE.md`, lines 411–413. | Inspect line endings or use automatic trimming. The result is mechanically determined. |

### Skill: Final Newline and Script Line Endings

- **Applicability conditions:** Same as profile.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 415–427.
- **Skill rating:** Level 2.
- **Determining tasks:** End nonempty text with the prescribed single terminator when the ordinary rule applies.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| End nonempty text with the prescribed single terminator when the ordinary rule applies. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 415–427. | Identify an applicable byte-exact contract or repository-selected line ending, then apply the prescribed form. |

### Skill: Variable Delimiting in Strings

- **Applicability conditions:** Same as profile.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 429–449.
- **Skill rating:** Level 2.
- **Determining tasks:** Delimit variables in expandable strings or use the prescribed format-operator form.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Delimit variables in expandable strings or use the prescribed format-operator form. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 429–449. | Recognize interpolated variables and apply the given syntax to preserve the intended variable boundary. |

### Skill: String Formatting in Cmdlet Arguments

- **Applicability conditions:** Same as profile.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 451–474.
- **Skill rating:** Level 2.
- **Determining tasks:** Keep the format operator inside its argument expression.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Keep the format operator inside its argument expression. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 451–474. | Identify the format operator and the argument's parentheses. Move the operation within the expression as specified. |

### Skill: File Encoding

- **Applicability conditions:** Same as profile.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 476–478.
- **Skill rating:** Level 2.
- **Determining tasks:** Save PowerShell source with the applicable UTF-8 or ASCII form.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Save PowerShell source with the applicable UTF-8 or ASCII form. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 476–478. | Identify the target and presence of non-ASCII characters and apply the relevant BOM treatment. |

### Skill: PowerShell Editor Encoding Defaults

- **Applicability conditions:** When configuring an editor to author PowerShell `.ps1` files.
- **Grouping basis:** The editor-default recommendation in `STYLE_GUIDE.md`, **File Encoding**, lines 476–478.
- **Skill rating:** Level 2.
- **Determining tasks:** Configure the editor to save `.ps1` files as UTF-8 without BOM by default.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Configure the editor to save `.ps1` files as UTF-8 without BOM by default. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 476–478. | Locate the editor's default encoding setting and apply the prescribed encoding. |

### Skill: Programmatic File Writing Encoding

- **Applicability conditions:** When code writes or generates text programmatically.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 480–493.
- **Skill rating:** Level 2.
- **Determining tasks:** Specify an encoding supported by the declared runtime.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Specify an encoding supported by the declared runtime. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 480–493. | Identify the cross-version or PowerShell 7-only case and select the supplied explicit encoding pattern. |

### Skill: Byte-Exact Text Serialization

- **Applicability conditions:** When producing an artifact whose identity contract requires exact bytes.
- **Grouping basis:** The producer requirement in **Line Endings for Byte-Exact Text Artifacts**, `STYLE_GUIDE.md`, lines 495–500.
- **Skill rating:** Level 2.
- **Determining tasks:** Normalize serialized text to LF line endings before writing the byte-exact artifact.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Normalize serialized text to LF line endings before writing a byte-exact artifact. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 495–500. | Identify the byte-identity output contract and apply the stated serialization normalization. |

### Skill: Reading Byte-Exact Text Artifacts

- **Applicability conditions:** When consuming or comparing a text artifact under a fixed text or byte identity contract.
- **Grouping basis:** The consumer requirements in **Line Endings for Byte-Exact Text Artifacts**, `STYLE_GUIDE.md`, lines 501–508.
- **Skill rating:** Level 2.
- **Determining tasks:** Select text or byte reading according to the comparison contract.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Use raw text reading with the fixed encoding for text comparison, or read bytes for byte-identity comparison. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 497–508. | Classify the comparison contract and use the prescribed reader. |

### Skill: Capitalization and Naming Conventions

- **Applicability conditions:** Same as profile.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 510–512.
- **Skill rating:** Level 2.
- **Determining tasks:** Apply the casing required for public identifiers, keywords, and operators.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Apply the casing required for public identifiers, keywords, and operators. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 510–512. | Classify language tokens and public identifiers before applying the stated casing. |

### Skill: Script and Function Naming: Full Explicit Form

- **Applicability conditions:** When naming functions.
- **Grouping basis:** **Full Explicit Form** specifies one compliant function name. **Approved Verbs** and **Nouns** constrain its two parts.
- **Skill rating:** Level 3.
- **Determining tasks:** Compose an approved Verb–Noun name with a singular PascalCase noun.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Compose an approved Verb–Noun name with a singular PascalCase noun. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 516–694, 696–703. | Retrieve an approved verb with Get-Verb, choose the action described by the function, and compose its name using the singular object it operates on. |

### Skill: Module Naming: Noun-Based Containers

- **Applicability conditions:** When naming modules.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 705–714.
- **Skill rating:** Level 3.
- **Determining tasks:** Create a PascalCase noun or noun phrase for the module container.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Create a PascalCase noun or noun phrase for the module container. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 705–714. | Compose the name within the stated form and architectural role. |

### Skill: Module Manifest Tags

- **Applicability conditions:** When authoring a modern module manifest.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 713–714.
- **Skill rating:** Insufficient evidence.
- **Determining tasks:** Populate the manifest Tags entry with discovery terms.
- **Evidence gaps:** Populate the manifest Tags entry with discovery terms.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Populate the manifest Tags entry with discovery terms. | Insufficient evidence. No ceiling established. | Guide-based. `STYLE_GUIDE.md`, lines 713–714. | The source requires relevant keywords and gives a purpose but supplies no threshold for aggressive coverage. |

### Skill: Do Not Use Aliases

- **Applicability conditions:** Same as profile.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 716–724.
- **Skill rating:** Level 2.
- **Determining tasks:** Use complete command names in code.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Use complete command names in code. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 716–724. | Identify an abbreviated command or alias and resolve its full name. |

### Skill: Interactive Module Aliases

- **Applicability conditions:** When exporting an optional alias from a module manifest.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 716–724.
- **Skill rating:** Insufficient evidence.
- **Determining tasks:** Export aliases solely within the documented interactive-shortcut exception and document them as optional.
- **Evidence gaps:** Export aliases solely within the documented interactive-shortcut exception and document them as optional.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Export aliases solely within the documented interactive-shortcut exception and document them as optional. | Insufficient evidence. No ceiling established. | Guide-based. `STYLE_GUIDE.md`, lines 716–724. | The convenience standard that decides whether the exception applies is unsettled. Calling the alias optional is a fixed documentation property. |

### Skill: Parameter Naming

- **Applicability conditions:** When naming parameters.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 726–728.
- **Skill rating:** Insufficient evidence.
- **Determining tasks:** Choose a highly descriptive name for each parameter.
- **Evidence gaps:** Choose a highly descriptive name for each parameter.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Use PascalCase for parameter names. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 726–728. | Identify parameter declarations and apply the stated case rule. |
| Choose a highly descriptive name for each parameter. | Insufficient evidence. No ceiling established. | Guide-based. `STYLE_GUIDE.md`, lines 726–728. | The guide provides examples but does not define the required degree of description or delegate that criterion to the author. |

### Skill: v1.0 Reference Parameter Naming

- **Applicability conditions:** When naming reference parameters in v1.0-targeted functions.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, **Parameter Naming**, lines 726–728; applicability in **Capitalization and Naming Conventions (Quick Reference)**, lines 65–67.
- **Skill rating:** Level 2.
- **Determining tasks:** Prefix reference parameters with `ReferenceTo`.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Prefix reference parameters with `ReferenceTo` in v1.0-targeted functions. | Level 2. | Guide-based. `STYLE_GUIDE.md`, **Capitalization and Naming Conventions (Quick Reference)** and **Parameter Naming**, lines 65–67 and 726–728. | Recognize a reference parameter and apply the fixed prefix within the v1.0 applicability condition. |

### Skill: Local Variable Naming: Type-Prefixed camelCase

- **Applicability conditions:** Same as profile.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 730–790.
- **Skill rating:** Level 3.
- **Determining tasks:** Compose local names with the type prefix and spelled-out camelCase words.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Compose local names with the type prefix and spelled-out camelCase words. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 730–790. | Determine the type, retrieve any established acronym spelling from the relevant public source, and compose the descriptive portion. |

### Skill: Path and Scope Handling

- **Applicability conditions:** Same as profile.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 792–834.
- **Skill rating:** Level 2.
- **Determining tasks:** Anchor current-directory-dependent paths and qualify shared state at the prescribed scope.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Anchor current-directory-dependent paths and qualify shared state at the prescribed scope. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 792–834. | Identify environment-dependent path forms and the state owner, then apply the supplied anchoring or qualifier. |

### Skill: Resolving Paths for .NET Static Methods

- **Applicability conditions:** When passing an unresolved PowerShell path to a .NET file API.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 837–858.
- **Skill rating:** Level 2.
- **Determining tasks:** Convert unresolved FileSystem paths to absolute paths before the call.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Convert unresolved FileSystem paths to absolute paths before the call. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 837–858. | Determine the provider and path status. Apply the prescribed conversion and withhold non-FileSystem paths from the API. |

### Skill: Comment-Based Help: Structure and Format

- **Applicability conditions:** For functions, script entry points, and distributable scripts, subject to the stated exclusions.
- **Grouping basis:** **Comment-Based Help: Structure and Format** and **Help Content Quality** specify the content of one help deliverable.
- **Skill rating:** Level 3.
- **Determining tasks:** Compose complete comment-based help for the documented behavior.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Compose complete comment-based help for the documented behavior. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 865–954, 1106–1113. | Use the stated help sections to write the synopsis, descriptions, parameter and input details, output types and results, and examples that cover applicable edges. |
| Use single-line comments and the required dotted keywords for comment-based help. | Level 2. | Guide-based. `STYLE_GUIDE.md`, **Quick Reference**, lines 85–86, and **Help Format Options: Comparison**, lines 1348–1350. | Identify comment-based help and use the prescribed comment form and keyword syntax. |

### Skill: Function-Level Help Placement

- **Applicability conditions:** When documenting a function.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 865–871.
- **Skill rating:** Level 2.
- **Determining tasks:** Place function help immediately above the parameter block inside the function.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Place function help immediately above the parameter block inside the function. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 865–871. | Find the function declaration and parameter section and apply the required placement. |

### Skill: Script-Level Help Placement

- **Applicability conditions:** When script-level help is required.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 956–984.
- **Skill rating:** Level 2.
- **Determining tasks:** Order help and script header elements with the prescribed empty lines.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Order help and script header elements with the prescribed empty lines. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 956–984. | Classify comments, directives, using and parameter constructs, and an immediately following function. Apply the specified order and counts. |

### Skill: Comment-Based Help Spacing

- **Applicability conditions:** When writing comment-based help.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 985–1042.
- **Skill rating:** Level 2.
- **Determining tasks:** Use the specified blank comment lines around help sections.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Use the specified blank comment lines around help sections. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 985–1042. | Identify dotted keywords, boundaries, and comment-only lines, then apply the stated spacing. |

### Skill: Inline Comments Within .EXAMPLE Blocks

- **Applicability conditions:** When adding explanations or output descriptions inside a help example.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 1043–1104.
- **Skill rating:** Level 2.
- **Determining tasks:** Apply the double-comment form to example explanations.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Apply the double-comment form to example explanations. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 1043–1104. | Identify explanatory and output-description lines and use the supplied form. |

### Skill: Private/Internal Helper Function Documentation

- **Applicability conditions:** When documenting a script-, module-, or tool-specific private helper.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 1115–1229.
- **Skill rating:** Level 3.
- **Determining tasks:** Add the required opening private-helper banner to .NOTES.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Add the required opening private-helper banner to .NOTES. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 1115–1229. | Identify the API status and the distributable exemption, using the internal-helper fallback when reuse intent is unclear. State the API distinction and warn about changes to the three named aspects. |

### Skill: Inline Comments: Purpose and Placement

- **Applicability conditions:** When considering or writing inline comments in PowerShell code.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 1231–1235.
- **Skill rating:** Insufficient evidence.
- **Determining tasks:** Use an inline comment only when the behavior is non-obvious.
- **Evidence gaps:** Use an inline comment only when the behavior is non-obvious.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Use an inline comment only when the behavior is non-obvious. | Insufficient evidence. No ceiling established. | Guide-based. `STYLE_GUIDE.md`, line 1233. | The guide limits comments to non-obvious behavior but does not define the threshold for classifying behavior as non-obvious. |
| Place an inline comment at least two spaces from code. | Level 2. | Guide-based. `STYLE_GUIDE.md`, line 1233. | Identify the code/comment boundary and apply the stated minimum spacing. |
| Focus a used inline comment on why rather than what. | Level 3. | Guide-based. `STYLE_GUIDE.md`, line 1233. | Compose a concise explanation of the reason for behavior the author has determined is non-obvious. |

### Skill: v1.0 General-Purpose Comment Syntax

- **Applicability conditions:** When writing general-purpose comments in code that targets PowerShell v1.0.
- **Grouping basis:** **Help Format Options: Comparison**, `STYLE_GUIDE.md`, lines 1348–1350.
- **Skill rating:** Level 2.
- **Determining tasks:** Use single-line comments and avoid block comments in v1.0-targeted code.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Use `#` single-line comments and do not use `<# ... #>` block comments in v1.0-targeted code. | Level 2. | Guide-based. `STYLE_GUIDE.md`, **Help Format Options: Comparison**, lines 1348–1350. | Identify the target runtime and comment form, then use the supported single-line form. |

### Skill: Structural Documentation: Regions

- **Applicability conditions:** Same as profile.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 1237–1256.
- **Skill rating:** Insufficient evidence.
- **Determining tasks:** Use regions when folding helps readers navigate the script.
- **Evidence gaps:** Use regions when folding helps readers navigate the script.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Use regions when folding helps readers navigate the script. | Insufficient evidence. No ceiling established. | Guide-based. `STYLE_GUIDE.md`, lines 1237–1256. | The region syntax is fixed. The source does not settle which parts warrant folding in every ordinary script. |

### Skill: Structural Documentation: Licensing

- **Applicability conditions:** For distributable helpers.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 1258–1286.
- **Skill rating:** Level 2.
- **Determining tasks:** Place the license region after the helper's help and parameter block.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Place the license region after the helper's help and parameter block. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 1258–1286. | Recognize the helper and the prescribed structural elements, then order them as specified. |

### Skill: Function and Script Versioning

- **Applicability conditions:** For distributable functions and scripts.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 1288–1339.
- **Skill rating:** Level 2.
- **Determining tasks:** Assign the version against the appropriate published baseline.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Assign the version against the appropriate published baseline. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 1288–1339. | Retrieve the version published for the relevant consumer or destination branch. Classify change and publication, then apply the date and revision rules. |

### Skill: Direct Release Version Record

- **Applicability conditions:** When supplying an identified distributable version for use outside a repository target branch.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 1292–1298.
- **Skill rating:** Level 2.
- **Determining tasks:** Verify usage or adoption before reporting it.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Record the already identified version supplied for consumer use. | Level 1. | Guide-based. `STYLE_GUIDE.md`, lines 1292–1298. | Copy the determined version to the release record. Usage or adoption evidence is a distinct responsibility when the author reports it. |
| Verify usage or adoption before reporting it. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 1292–1298. | Retrieve evidence of the particular release and establish whether the reported event occurred. |

### Skill: Parameter Documentation Placement

- **Applicability conditions:** When documenting parameters.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 1340–1344.
- **Skill rating:** Level 2.
- **Determining tasks:** Keep the parameter description in comment-based help.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Keep the parameter description in comment-based help. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 1340–1344. | Identify parameter documentation and place it in the supplied section. |

### Skill: Function Declaration and Structure

- **Applicability conditions:** For v1.0-targeted functions.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 1384–1408, 1561–1567.
- **Skill rating:** Level 2.
- **Determining tasks:** Use the classic function declaration and parameter block while omitting unsupported advanced constructs.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Use the classic function declaration and parameter block while omitting unsupported advanced constructs. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 1384–1408, 1561–1567. | Classify the declared target and apply the classic template. |

### Skill: Function Purpose and Reuse

- **Applicability conditions:** When authoring functions.
- **Grouping basis:** The function-design requirement in `STYLE_GUIDE.md`, **Quick Reference**, line 132, and **Function Declaration and Structure**, lines 1384–1408.
- **Skill rating:** Insufficient evidence.
- **Determining tasks:** Design each function as an atomic, reusable tool with one purpose.
- **Evidence gaps:** Design each function as an atomic, reusable tool with one purpose.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Design each function as an atomic, reusable tool with one purpose. | Insufficient evidence. No ceiling established. | Guide-based. `STYLE_GUIDE.md`, **Quick Reference**, line 132, and **Function Declaration and Structure**, lines 1384–1408. | The guide states the design goal but does not define criteria for atomicity, reuse, or one purpose. |

### Skill: Parameter Block Design

- **Applicability conditions:** When defining a parameter contract.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 1410–1451.
- **Skill rating:** Insufficient evidence.
- **Determining tasks:** Set parameter defaults that preserve predictable behavior.
- **Evidence gaps:** Set parameter defaults that preserve predictable behavior.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Set parameter defaults that preserve predictable behavior. | Insufficient evidence. No ceiling established. | Guide-based. `STYLE_GUIDE.md`, lines 1410–1451. | The acceptance rule for an appropriate default without a supplied caller contract can change the remaining contribution. |
| Apply supported strong typing or the stated polymorphic exception. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 1410–1451. | Determine the input types in the defined contract and select the corresponding typed, object, or untyped form. |

### Skill: Return Semantics: Explicit Status Codes

- **Applicability conditions:** For legacy integer-status functions or the corresponding Boolean exception.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 1453–1513, 2905–2917.
- **Skill rating:** Level 2.
- **Determining tasks:** Return the status code or Boolean result allowed by the documented caller contract.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Return the status code or Boolean result allowed by the documented caller contract. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 1453–1513, 2905–2917. | Classify full success, applicable partial success, complete failure and eligible Boolean checks, then use the stated return form. |

### Skill: v1.0 Reference Output Parameters

- **Applicability conditions:** In v1.0-targeted functions, when an output must be written to caller scope.
- **Grouping basis:** The v1.0 output requirement in `STYLE_GUIDE.md`, lines 115 and 1515–1526.
- **Skill rating:** Level 2.
- **Determining tasks:** Use a reference parameter for each output that requires caller write-back.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Use a reference parameter for each v1.0 output that requires caller write-back. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 115 and 1515–1526. | Identify output values that must be written to caller-owned variables and use the prescribed form. |

### Skill: Restricting Reference Parameter Use

- **Applicability conditions:** When considering `[ref]` in any target style.
- **Grouping basis:** The all-target usage restriction in `STYLE_GUIDE.md`, lines 134–135 and 1515–1526.
- **Skill rating:** Level 2.
- **Determining tasks:** Use `[ref]` only when caller-scope write-back is required.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Use `[ref]` only for output that must be written back to caller scope; use ordinary value passing for complex objects that do not require modification. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 134–135 and 1515–1526. | Determine whether caller write-back is required and use ordinary value passing otherwise. |

### Skill: Preserving Caller-Owned Objects

- **Applicability conditions:** When processing caller-owned inputs.
- **Grouping basis:** The preservation and derived-metadata requirements in `STYLE_GUIDE.md`, lines 1528–1555.
- **Skill rating:** Level 3.
- **Determining tasks:** Preserve caller-visible input state except for changes explicitly included in the function's documented in-place-mutation purpose; place incidental metadata in an owned result or working structure.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Preserve caller-visible input state except for changes explicitly included in the function's documented in-place-mutation purpose; place incidental metadata in an owned result or working structure. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 1528–1555. | Determine which changes the documented purpose authorizes; construct an owned result and account for shallow-copy or shared-reference behavior under the input contract. |

### Skill: Documenting Deliberate In-Place Mutation

- **Applicability conditions:** When a function's purpose includes in-place mutation, whether or not its help already documents that behavior.
- **Grouping basis:** The conditional documentation requirement in `STYLE_GUIDE.md`, lines 1532–1534.
- **Skill rating:** Level 3.
- **Determining tasks:** Document changed members, collision handling, and repeat-call behavior.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| In function comment-based help, document what the function changes, how it handles collisions, and what happens on repeated calls. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 1532–1534. | Derive the observable mutation contract from the implementation and intended behavior, then state it in comment-based help. |

### Skill: Pipeline Behavior: Deliberately Disabled

- **Applicability conditions:** For v1.0-targeted functions.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 1561–1567.
- **Skill rating:** Level 2.
- **Determining tasks:** Reject pipeline input using the documented structure and .INPUTS treatment.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Reject pipeline input using the documented structure and .INPUTS treatment. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 1561–1567. | Recognize the input-related attributes and blocks and apply the fixed code and documentation forms. |

### Skill: v1.0 Positional Parameter Support

- **Applicability conditions:** When authoring v1.0-targeted function declarations.
- **Grouping basis:** The v1.0 positional-parameter recommendation in `STYLE_GUIDE.md`, line 118.
- **Skill rating:** Level 2.
- **Determining tasks:** Support positional binding in v1.0-targeted function declarations.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Support positional binding in v1.0-targeted function declarations. | Level 2. | Guide-based. `STYLE_GUIDE.md`, line 118. | Identify the declaration's parameter order and apply the positional form. |

### Skill: Named Parameters at Call Sites

- **Applicability conditions:** When writing function calls anywhere in the codebase.
- **Grouping basis:** **Positional Parameter Support**, `STYLE_GUIDE.md`, lines 1718–1730.
- **Skill rating:** Level 2.
- **Determining tasks:** Use named arguments at call sites, applying only the stated one-message/payload exception.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Use named arguments at function calls, except for one permitted message/payload argument to a covered `Write-*` cmdlet; name additional and cmdlet-specific options. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 1718–1730. | Identify the command, target-runtime availability, permitted payload form, and options that remain named. |

### Skill: Documenting Positional Parameters in .NOTES

- **Applicability conditions:** When functions or scripts support positional parameters.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 1738–1757.
- **Skill rating:** Level 2.
- **Determining tasks:** Document the positional mapping and the applicable public or internal header.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Document the positional mapping and the applicable public or internal header. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 1738–1757. | Retrieve the position and exact parameter names and apply the appropriate header and format. |

### Skill: Enforcing a Subset-Only Positional Contract

- **Applicability conditions:** For modern functions or scripts documenting only some parameters as positional.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 1759–1761.
- **Skill rating:** Level 2.
- **Determining tasks:** Disable implicit positional binding and mark only the named subset with positions.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Disable implicit positional binding and mark only the named subset with positions. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 1759–1761. | Identify the subset from the contract and apply the stated attributes. |

### Skill: Modern Advanced Function and Script Declarations

- **Applicability conditions:** For declared modern targets.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 1823–1835.
- **Skill rating:** Level 2.
- **Determining tasks:** Apply advanced declaration attributes and place script parameter constructs in the prescribed header sequence.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Apply advanced declaration attributes and place script parameter constructs in the prescribed header sequence. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 1823–1835. | Identify the function or script entry point and its applicable header elements. |

### Skill: Choosing a Function or Script Runtime Style

- **Applicability conditions:** When a function or script has no declared runtime target and the author must choose a compatible style.
- **Grouping basis:** The target-selection requirements in `STYLE_GUIDE.md`, **Function Declaration and Structure** and **Modern Advanced Function/Script Requirements**, lines 1384–1408 and 1823–1835.
- **Skill rating:** Insufficient evidence.
- **Determining tasks:** Select a target style for work with no declared runtime.
- **Evidence gaps:** Select a target style when the function or script has no declared runtime.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Select a target style when the function or script has no declared runtime. | Insufficient evidence. No ceiling established. | Guide-based. `STYLE_GUIDE.md`, **Function Declaration and Structure** and **Modern Advanced Function/Script Requirements**, lines 1384–1408 and 1823–1835. | The author must decide whether an alternative preserves v1.0, but the guide does not define what makes an alternative reasonable. |

### Skill: Modern Output Type Declarations

- **Applicability conditions:** For modern functions and scripts.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 1835, 2007–2021.
- **Skill rating:** Level 2.
- **Determining tasks:** Declare the output types required by the stream or polymorphic contract.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Declare the output types required by the stream or polymorphic contract. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 1835, 2007–2021. | Classify singular streamed items and intentionally polymorphic or unpredictable output and select the prescribed type treatment. |

### Skill: Modern Streaming Output

- **Applicability conditions:** For modern code emitting collections.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 1836, 2919–2959.
- **Skill rating:** Level 3.
- **Determining tasks:** Emit each result from the production loop and preserve the consumer-facing result contract.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Emit each result from the production loop and preserve the consumer-facing result contract. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 1836, 2919–2959. | Construct or restructure the production loop using the streaming form. The result objects remain governed by the supplied output contract. |

### Skill: Silent Loading of Function Libraries

- **Applicability conditions:** When loading a function-only library in the Modern Advanced style.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, line 1838.
- **Skill rating:** Level 2.
- **Determining tasks:** Keep loading a function-only library free of progress and success-stream output.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Keep loading a function-only library free of progress and success-stream output. | Level 2. | Guide-based. `STYLE_GUIDE.md`, line 1838. | Identify the library-loading path and keep it silent under the explicit prohibition. |

### Skill: Modern Advanced Diagnostic Streams

- **Applicability conditions:** For modern functions and scripts.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 1838.
- **Skill rating:** Insufficient evidence.
- **Determining tasks:** Emit useful diagnostics by purpose and report operational progress at the proper stages.
- **Evidence gaps:** Emit useful diagnostics by purpose and report operational progress at the proper stages.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Emit useful diagnostics by purpose and report operational progress at the proper stages. | Insufficient evidence. No ceiling established. | Guide-based. `STYLE_GUIDE.md`, lines 1838. | Caller preference and stream responsibilities are established. The source does not define which operational stages or messages are useful enough to require publication. |

### Skill: Exception for Suppressing Nested Verbose Streams

- **Applicability conditions:** When locally suppressing a noisy nested command's Verbose stream.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 1964–2005.
- **Skill rating:** Insufficient evidence.
- **Determining tasks:** Decide whether nested-command Verbose output is noisy enough to justify suppression.
- **Evidence gaps:** Decide whether nested-command Verbose output is noisy enough to justify suppression.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Decide whether nested-command Verbose output is noisy enough to justify suppression. | Insufficient evidence. No ceiling established. | Guide-based. `STYLE_GUIDE.md`, lines 1964–2005. | The guide permits the exception for a “chatty” or “noisy” command but gives no threshold for when suppression is justified. |
| Apply the prescribed temporary suppression and restoration pattern to the nested command, including restoration in `finally`. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 1964–2005. | Identify the command and apply the supplied save, temporary-setting, and `finally` restoration steps. |

### Skill: Parameter Validation and Attributes

- **Applicability conditions:** For modern functions and scripts.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 2023–2052.
- **Skill rating:** Level 2.
- **Determining tasks:** Map the established input contract to supported validation attributes.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Map the established input contract to supported validation attributes. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 2023–2052. | Identify whether a parameter is necessary, must be nonempty, has a numeric range, or permits a graceful default. Select the prescribed attribute. |

### Skill: Consuming Streaming Functions

- **Applicability conditions:** When consuming streaming results or the applicable Windows PowerShell 5.1 JSON array case.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 2054–2091.
- **Skill rating:** Level 2.
- **Determining tasks:** Preserve the output shape and enumerate the intended array once.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Preserve the output shape and enumerate the intended array once. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 2054–2091. | Identify the cardinality-sensitive consumer or top-level JSON array branch. Use the stated wrapper or inspect for the NoEnumerate capability and apply the matching form. |

### Skill: Core Error Suppression Mechanism and Atomic Error Handling

- **Applicability conditions:** For v1.0-targeted risky operations.
- **Grouping basis:** **Atomic Error Handling Pattern** requires the ordered suppression, reference check, and restoration sequence defined with **Core Error Suppression Mechanism** and **Error Detection**.
- **Skill rating:** Level 2.
- **Determining tasks:** Apply the specified trap, preference, error-reference comparison, and restoration workflow.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Apply the specified trap, preference, error-reference comparison, and restoration workflow. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 2097–2184. | Identify risky operations and carry out the supplied before/after error comparison and cleanup sequence. |

### Skill: Anomaly Reporting

- **Applicability conditions:** When handling a logical impossibility under the function contract.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 2186–2194.
- **Skill rating:** Level 3.
- **Determining tasks:** Report every logical impossibility through the Warning stream and do not suppress the warning.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Report a logically impossible state with `Write-Warning` and do not suppress the warning. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 2186–2194. | Identify the contract violation and compose a message that reports it through the Warning stream. |

### Skill: Modern Catch Block Requirements

- **Applicability conditions:** For modern functions and scripts that handle errors.
- **Grouping basis:** The modern error-handling requirement in `STYLE_GUIDE.md`, lines 120, 124, 1829–1837, and the catch requirements at lines 2204–2300.
- **Skill rating:** Level 3.
- **Determining tasks:** Construct a failure path that preserves error context and propagation, and fail closed when a suppressed read could hide validation or security input.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Construct a failure path preserving error context and producing the correct propagation behavior. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 2204–2300. | Identify affected calls, use the stated terminating-error setting, and construct the bounded catch or wrapper using the documented failure contract and context constraints. |
| Set handled cmdlet calls to terminate inside try. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 2204–2300. | Find calls the catch is intended to handle, then provide the prescribed ErrorAction value. |
| Fail closed when a suppressed read could hide validation or security input. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 2204–2300. | Construct an error path that propagates the read failure or returns the failure defined by its contract. |
| Use try/catch for modern error handling and do not use the v1.0 trap or preference-toggling pattern in modern code. | Level 2. | Guide-based. `STYLE_GUIDE.md`, **Quick Reference**, lines 120 and 124, and **Modern Advanced Function/Script Requirements**, lines 1829–1837. | Identify the target style and use its required error-handling mechanism. |

### Skill: Documented Non-Throwing Exception

- **Applicability conditions:** When an advanced function implements a documented non-throwing contract.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 2302–2365.
- **Skill rating:** Level 3.
- **Determining tasks:** Document the contract and construct the promised failure output.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Document the contract and construct the promised failure output. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 2302–2365. | Compose the description and output rules and implement the corresponding status, warning, or other documented result. |

### Skill: Cause-Specific Results in Non-Throwing Catches

- **Applicability conditions:** When a documented non-throwing result names a cause.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 2367–2521.
- **Skill rating:** Level 3.
- **Determining tasks:** Return truthful cause-specific results consistent with the failed operation.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Return truthful cause-specific results consistent with the failed operation. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 2367–2521. | Select evidence from the caught error, distinguish the operation and item, and construct the failure path and safe companion diagnostic. |

### Skill: Set-StrictMode Considerations for Finally Blocks

- **Applicability conditions:** When a finally block uses a variable assigned in the corresponding try.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 2523–2545.
- **Skill rating:** Level 2.
- **Determining tasks:** Initialize that variable before the try block.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Initialize that variable before the try block. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 2523–2545. | Locate the declaration and reads across the two blocks and apply the documented initialization. |

### Skill: Set-StrictMode Placement

- **Applicability conditions:** For modern standalone, bundled, or directly dot-sourced files.
- **Grouping basis:** **Set-StrictMode Placement for Standalone Scripts** and **Set-StrictMode Placement for Dot-Sourced Files** prescribe complementary placements based on how the file runs.
- **Skill rating:** Level 2.
- **Determining tasks:** Place strict mode at the position required by the file's execution and sourcing contract.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Place strict mode at the position required by the file's execution and sourcing contract. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 2547–2562. | Classify the file and identify its header, begin block, or function body. Apply the matching placement. |

### Skill: File Writeability Testing and Approaches

- **Applicability conditions:** When scripts write output files.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 2648–2699.
- **Skill rating:** Insufficient evidence.
- **Determining tasks:** Preflight destination writeability before significant processing.
- **Evidence gaps:** Preflight destination writeability before significant processing.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Preflight destination writeability before significant processing. | Insufficient evidence. No ceiling established. | Guide-based. `STYLE_GUIDE.md`, lines 2648–2699. | The legacy technique and the supplied create/delete procedures give concrete methods. The timing standard and choice between modern techniques can change the level when project criteria are absent. |
| For create-or-overwrite APIs, use a probe filename guaranteed to be unique or choose another probe method. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 2688–2695. | Apply the stated safety condition to the selected writeability probe; never probe the actual output file with an overwrite operation. |

### Skill: Operating System Compatibility Checks

- **Applicability conditions:** For platform-specific scripts or functions.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 2701–2734.
- **Skill rating:** Level 2.
- **Determining tasks:** Check the required OS before platform-specific work.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Check the required OS before platform-specific work. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 2701–2734. | Classify the runtime and select the matching built-in variable or the named PowerShell_Resources helper. |

### Skill: Error Handling for Wrong OS

- **Applicability conditions:** For platform-specific scripts or functions.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 2736–2738.
- **Skill rating:** Level 3.
- **Determining tasks:** Report unsupported OS using the existing error contract and identify required platforms.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Report unsupported OS using the existing error contract and identify required platforms. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 2736–2738. | Compose a message and failure result that fit the script's established handling. |

### Skill: Runtime Version Detection

- **Applicability conditions:** When supplying a runtime version probe.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 2744–2760.
- **Skill rating:** Level 2.
- **Determining tasks:** Report the actual version or the prescribed fallback.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Report the actual version or the prescribed fallback. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 2744–2760. | Identify the version table's presence and use the supplied branch procedure. |

### Skill: Conditional .NET Feature Usage

- **Applicability conditions:** When choosing supported numeric handling across targets.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 2762–2780.
- **Skill rating:** Level 2.
- **Determining tasks:** Use the numeric feature or fallback allowed on the declared target.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Use the numeric feature or fallback allowed on the declared target. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 2762–2780. | Classify the runtime and value requirement using the supplied choices. |

### Skill: .NET Interop Patterns

- **Applicability conditions:** When authoring applicable .NET operations or in-memory collections.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 2782–2818.
- **Skill rating:** Level 2.
- **Determining tasks:** Use the specified typed collection or permitted failure fallback and maintain literal parsing behavior. Avoid growing arrays with += inside accumulation loops.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Use the specified typed collection or permitted failure fallback and maintain literal parsing behavior. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 2782–2818. | Identify the element type, accumulation behavior, or special exception case and select the stated API form. |
| Avoid growing arrays with += inside accumulation loops. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 2782–2818. | Locate accumulation loops and apply the documented in-memory collection treatment. |

### Skill: String Comparison for Keys and Identity

- **Applicability conditions:** When comparison affects string identity, lookups, or deduplication.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 2820–2846.
- **Skill rating:** Level 2.
- **Determining tasks:** Select explicit comparison consistent with the consumer's contract; record relevant runtime globalization settings and verify supported targets.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Select explicit comparison consistent with the consumer's contract. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 2820–2846. | Identify the contract and intended case behavior and select the matching target-supported comparer. |
| Record the actual globalization mode and ICU/NLS backend when known. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 2820–2846. | Inspect each supported runtime's globalization mode and backend and record the observed values. |
| Verify comparison behavior on each supported target. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 2820–2846. | Run the comparison checks on every supported target runtime and backend. |

### Skill: Ordering Distinct String Keys

- **Applicability conditions:** When emitting sorted distinct string keys.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 2848–2883.
- **Skill rating:** Level 3.
- **Determining tasks:** State the comparison contract and implement a total order consistent with it.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| State the comparison contract and implement a total order consistent with it. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 2848–2883. | Use the supplied primary contract and construct a deterministic tie-breaker for distinct keys the primary comparator ties. |

### Skill: Stream Usage: Clear Mapping

- **Applicability conditions:** Same as profile.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 2967–2981.
- **Skill rating:** Level 2.
- **Determining tasks:** Keep successful results, anomalies, and prohibited host output within the stream contract.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Keep successful results, anomalies, and prohibited host output within the stream contract. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 2967–2981. | Classify outputs by purpose and apply the stated destination. |

### Skill: Choosing Between Warning and Debug Streams

- **Applicability conditions:** When writing a Warning or Debug diagnostic.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 2985–2990.
- **Skill rating:** Level 2.
- **Determining tasks:** Select the stream appropriate to the audience and intent of the message.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Select the stream appropriate to the audience and intent of the message. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 2985–2990. | Classify end-user anomalies and internal troubleshooting details and apply the fixed mapping. |

### Skill: Suppression of Method Output

- **Applicability conditions:** When a method emits an incidental value.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 2992–3002.
- **Skill rating:** Level 2.
- **Determining tasks:** Suppress method output that is outside the result contract.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Suppress method output that is outside the result contract. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 2992–3002. | Identify a returned method value and apply the prescribed suppression form. |

### Skill: Sensitive Data in Verbose and Debug Streams

- **Applicability conditions:** When constructing Verbose or Debug diagnostics.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 3004–3040.
- **Skill rating:** Level 3.
- **Determining tasks:** Report safe diagnostics while preserving operation and error meaning.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Report safe diagnostics while preserving operation and error meaning. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 3004–3040. | Identify sensitive values and path components, then compose a safe display value while keeping original data for the operation. |

### Skill: Performance-Sensitive Diagnostics in Hot Paths

- **Applicability conditions:** When modern code formats a diagnostic in a hot path.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 3042–3062.
- **Skill rating:** Level 2.
- **Determining tasks:** Guard the string formatting using the relevant stream preference.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Guard the string formatting using the relevant stream preference. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 3042–3062. | Identify per-item or tight-loop formatting and apply the supplied guard. |

### Skill: Test File Naming and Location

- **Applicability conditions:** When authoring Pester tests.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 3070–3076.
- **Skill rating:** Level 2.
- **Determining tasks:** Name test files with the exact suffix and place them in the prescribed structure.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Name test files with the exact suffix and place them in the prescribed structure. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 3070–3076. | Identify each subject and apply the naming, location, and file-per-subject conventions. |

### Skill: Pester Installation and Local Execution

- **Applicability conditions:** When running the guide's Pester tests.
- **Grouping basis:** **Pester 6.3.0 Syntax and Host Requirements** explicitly directs release verification under **Running Pester Tests** before execution.
- **Skill rating:** Level 2.
- **Determining tasks:** Verify and use an installed stable Pester 6.3.0 copy on a supported host, then run the tests.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Verify and use an installed stable Pester 6.3.0 copy on a supported host, then run the tests. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 3064–3066, 3078–3108, 3930–4000. | Classify the host and publisher-transition condition. Use the supply and verification procedure before invoking the prescribed test command. |

### Skill: Pester 6.3.0 Syntax and Host Requirements

- **Applicability conditions:** When writing tests for the documented Pester baseline.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 3078–3108.
- **Skill rating:** Level 3.
- **Determining tasks:** Construct test files with supported discovery, setup, and assertion forms.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Construct test files with supported discovery, setup, and assertion forms. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 3078–3108. | Compose valid test structure, isolate discovery data, and account for deliberately retained setup ordering and special empty-case tests. |

### Skill: Testing New Functions When Testability Is Required

- **Applicability conditions:** When the project requires testability for new functions.
- **Grouping basis:** **Testing (Quick Reference)**, line 191, and the prescribed Pester form in **Testing with Pester**, lines 3078–3108.
- **Skill rating:** Level 3.
- **Determining tasks:** Add corresponding Pester tests for new functions.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Add corresponding Pester tests for new functions when testability is a project requirement. | Level 3. | Guide-based. `STYLE_GUIDE.md`, **Testing (Quick Reference)**, line 191, and **Testing with Pester**, lines 3078–3108. | Identify whether the project requires testability and construct tests that cover the new function's required behavior. |

### Skill: Test File Dot-Sourcing Pattern

- **Applicability conditions:** When a Pester file dot-sources its subject in BeforeAll.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 3110–3126.
- **Skill rating:** Level 2.
- **Determining tasks:** Use the supplied two-step source path pattern.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Use the supplied two-step source path pattern. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 3110–3126. | Identify the source file and test location, then substitute them into the prescribed sequence. |

### Skill: Module Identity in Tests

- **Applicability conditions:** When testing a module artifact.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 3128–3230.
- **Skill rating:** Level 3.
- **Determining tasks:** Load and independently verify the intended artifact before testing it.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Load and independently verify the intended artifact before testing it. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 3128–3230. | Construct fixture-specific checks of the file, module base, and manifest identity. Handle loaded conflicts and internal module scope under the stated ownership and failure rules. |
| Supply values needed inside an internal module scope using the supported inputs. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 3128–3230. | Identify the separately scoped values and pass them with Parameters or ArgumentList. |

### Skill: Test Structure: Arrange-Act-Assert

- **Applicability conditions:** When authoring Pester cases.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 3231–3257.
- **Skill rating:** Level 3.
- **Determining tasks:** Construct a case for one behavior using setup, invocation, and assertion.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Construct a case for one behavior using setup, invocation, and assertion. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 3231–3257. | Compose the fixture and test against the documented behavior. |

### Skill: Behavioral and Structural Assertions

- **Applicability conditions:** When authoring Pester assertions.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 3259–3319 and 3503.
- **Skill rating:** Level 3.
- **Determining tasks:** Test documented behavior and, for functions or scripts returning structured data, test the output contract including applicable null returns; justify necessary structural inspection.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Verify observable behavior and justify necessary structural inspection. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 3259–3319. | Compose tests for the documented behavior. Where inspection is necessary, construct a check that accepts valid implementations and state the bounded observation it supports. |
| For functions or scripts returning structured data, test the output contract, including applicable `$null` returns. | Level 3. | Guide-based. `STYLE_GUIDE.md`, line 3503. | Compose Pester cases for the documented result shape and its applicable null-return edge cases. |

### Skill: Defensive Assertions Before Iteration and Indexing

- **Applicability conditions:** When Pester inspects a returned collection by iteration or index.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 3321–3384.
- **Skill rating:** Level 2.
- **Determining tasks:** Place the appropriate defensive assertion before dereferencing collection contents.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Place the appropriate defensive assertion before dereferencing collection contents. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 3321–3384. | Classify iteration versus indexing and use the contract's exact count or the minimum needed to cover the highest index. |

### Skill: Checking and Recording Deliberate-Change Outcomes

- **Applicability conditions:** When testing a bug fix or handling of outside input.
- **Grouping basis:** **Checking Tests Against Deliberate Changes** and its required baseline and detection record form one dependent procedure in `STYLE_GUIDE.md`, lines 3386–3416.
- **Skill rating:** Level 3.
- **Determining tasks:** Check test sensitivity to relevant wrong changes and acceptance of meaningful correct alternatives.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Check test sensitivity to relevant wrong changes and acceptance of meaningful correct alternatives. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 3386–3416. | Construct isolated trials under the supplied contract. Distinguish new attributable failures, preserve distinct coverage, and check it again after each proposed removal. |
| Record the already determined baseline outcomes and which cases detect each attempted change. | Level 1. | Guide-based. `STYLE_GUIDE.md`, lines 3386–3396. | Copy the baseline results and attributed case outcomes into the required record. The testing task determines whether a failure is new and attributable. |

### Skill: Checking Whether Test Input Executes

- **Applicability conditions:** When a test checks whether its input executes.
- **Grouping basis:** The independent execution-marker recommendation in `STYLE_GUIDE.md`, line 3396.
- **Skill rating:** Level 2.
- **Determining tasks:** Assert an independent execution marker before dependent output comparisons and restore its prior state.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Before dependent output comparisons, assert an independent execution marker and restore its prior state even if an assertion fails. | Level 2. | Guide-based. `STYLE_GUIDE.md`, line 3396. | Determine the test's existing state and input execution boundary, then apply the prescribed assertion and restoration order. |

### Skill: Asserting Successful Execution

- **Applicability conditions:** When asserting success or expected failure with Pester.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 3418–3497.
- **Skill rating:** Level 2.
- **Determining tasks:** Use the required Pester success check or a supported expected-error check.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Use the required Pester success check or a supported expected-error check. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 3418–3497. | Identify which outcome is being asserted and select the fixed script-block or capture/guard form. |

### Skill: Testing Integer Status Codes

- **Applicability conditions:** When testing integer-status functions or scripts.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 3499–3569.
- **Skill rating:** Level 3.
- **Determining tasks:** Test documented status-code paths and any `[ref]` output state on success and failure.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Test documented success, partial-success, and failure paths. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 3499–3569. | Construct inputs and verify each applicable documented code. |
| When a function uses `[ref]` output parameters, test the populated value on success and its required state on failure. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 3515–3518. | Compose success and failure tests that check the reference output value or state. |

### Skill: Testing Boolean Test Functions

- **Applicability conditions:** When testing Boolean Test-* functions.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 3571–3615.
- **Skill rating:** Level 3.
- **Determining tasks:** Cover both true and false results.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Cover both true and false results. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 3571–3615. | Construct inputs that exercise both outcomes from the established contract. |

### Skill: Testing Property Names on PSCustomObject

- **Applicability conditions:** When asserting a returned object's property names.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 3617–3647.
- **Skill rating:** Level 2.
- **Determining tasks:** Compare the required property set without assuming enumeration order.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Compare the required property set without assuming enumeration order. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 3617–3647. | Identify the expected names and apply the supplied order-insensitive check. |

### Skill: Testing Strongly-Typed Array Properties

- **Applicability conditions:** When asserting a nonempty strongly typed array property.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 3649–3698.
- **Skill rating:** Level 2.
- **Determining tasks:** Check non-emptiness and the exact array type before relying on the contents.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Check non-emptiness and the exact array type before relying on the contents. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 3649–3698. | Recognize the relevant property and use the prescribed test order and exact type check. |

### Skill: Mocking External Dependencies

- **Applicability conditions:** When Pester must isolate or inspect an external dependency.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 3700–3793.
- **Skill rating:** Level 3.
- **Determining tasks:** Construct appropriate mocks and verify the documented calls.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Construct appropriate mocks and verify the documented calls. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 3700–3793. | Compose the returned values, failures, or interaction checks. Choose invocation count and exactness using the supplied call contract. |
| Use the supported Pester invocation check and the correct count and exactness flags. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 3700–3793. | Classify the contract as no calls, at least the stated calls, exact calls, or verifiable calls, and apply the supplied expression. |

### Skill: Asserting Query and Command Strings Sent to Mocks

- **Applicability conditions:** When the subject sends composed strings to a mocked command parsed by another system.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 3795–3866.
- **Skill rating:** Level 3.
- **Determining tasks:** Test the required positive structure and applicable branch-specific string contract.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Test the required positive structure and applicable branch-specific string contract. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 3795–3866. | Compose structural assertions and capture or count checks that distinguish valid calls from invalid or extra calls. |

### Skill: PSScriptAnalyzer CI Diagnostic Output

- **Applicability conditions:** When authoring an analyzer integration that displays diagnostics.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 3868–3878.
- **Skill rating:** Level 3.
- **Determining tasks:** Emit correctly formatted host-native or plain diagnostics.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Emit correctly formatted host-native or plain diagnostics. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 3868–3878. | Determine the host and output mode. Construct escaped diagnostics using the fixed line, character, and fallback requirements. |
| Use plain diagnostics when the host cannot be determined. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 3868–3878. | Classify the host evidence as known, missing, ambiguous, or contradictory, then select the fixed output mode. |

### Skill: PSScriptAnalyzer Settings Severity Coverage

- **Applicability conditions:** For every actual PSScriptAnalyzer settings file that uses a severity filter.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 3901–3924.
- **Skill rating:** Level 2.
- **Determining tasks:** Include every enabled or configured rule's severity in each applicable settings file's filter.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| In every actual settings file, include the severity of each enabled or configured rule in `Severity`, unless that file has no `Severity` filter. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 3901–3903 and 3924. | Inspect each actual settings file, including generated or uncommitted files, and retrieve the configured rules' actual severities. |

### Skill: PSScriptAnalyzer CI Parse Error Coverage

- **Applicability conditions:** When a severity filter feeds a CI gate.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 3880–3887.
- **Skill rating:** Level 2.
- **Determining tasks:** Include `ParseError` in the filter or fail on parse errors through an independent parse check.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Ensure the CI gate fails on parse errors by including `ParseError` in the filter or parsing each input separately. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 3882–3887. | Inspect the effective filter and independent parser signals that cause the actual gate to fail. |

### Skill: Tests of PSScriptAnalyzer Settings

- **Applicability conditions:** When the repository commits PSScriptAnalyzer settings.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 3884–3885 and 3903–3904.
- **Skill rating:** Level 3.
- **Determining tasks:** Test the committed settings' parse-error filter and configured-rule severity coverage separately.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Test that committed settings retain `ParseError` in the severity filter. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 3884–3885. | Compose a test that reads the committed settings and verifies the required parse-error coverage. Check the actual gate separately. |
| Test that the severity filter in committed settings covers each rule that the file enables or configures. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 3903–3904. | Compose a test that reads the committed settings, retrieves configured-rule severities with `Get-ScriptAnalyzerRule`, and checks the filter. |

### Skill: Pester CI Discovery and Execution

- **Applicability conditions:** When authoring CI discovery and execution for Pester 6.3.0.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 4002–4286.
- **Skill rating:** Level 3.
- **Determining tasks:** Use one validated list of owned files for the skip decision and exact execution containers.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Use one validated list of owned files for the skip decision and exact execution containers. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 4002–4286. | Adapt the prescribed workflow to the project-owned layout and exclusions. Preserve failure behavior, file identity, hidden inputs, and configured reports. |
| Propagate the discovered failure or test failure to CI and skip only cases the guide allows. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 4002–4286. | Classify absence, an empty owned list, invalid configuration, discovery failure, and test failure, then select the supported result-to-exit handling. |
| Preserve the supported report formats and count cases inside nested suites when counting NUnitXml tests. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 4002–4286. | Identify configuration with coverage or reporting and apply the required format and count rules. |

### Skill: Captured State in Long-Lived Closures

- **Applicability conditions:** When modern code creates retained closures.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 4295–4330.
- **Skill rating:** Level 3.
- **Determining tasks:** Construct a retained capture that preserves required behavior and lifetime.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Construct a retained capture that preserves required behavior and lifetime. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 4295–4330. | Limit captured state to needed values and use a suitable representation under the isolation and identity rules. |

### Skill: Literal Matching for Concrete Paths

- **Applicability conditions:** When operating on a concrete or deliberately wildcarded path.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 4332–4396.
- **Skill rating:** Level 2.
- **Determining tasks:** Choose the intended literal or pattern treatment and preserve the target.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Choose the intended literal or pattern treatment and preserve the target. | Level 2. | Guide-based. `STYLE_GUIDE.md`, lines 4332–4396. | Classify matching versus creation, runtime and cmdlet capability, and the destructive-operation condition. Apply the supplied literal, escape, or .NET API form. |

### Skill: Checking Original Windows Repository Path Components

- **Applicability conditions:** When validating original Windows path components from Git input or directory enumeration.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 72, 74, 792–834, and 4396; Pester Example, line 4004.
- **Skill rating:** Level 3.
- **Determining tasks:** Validate original Git or enumerated names before normalization or provider/.NET use, and report unsafe names with their original spelling.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| For Windows paths from Git input or directory enumeration, validate each original component before normalization or provider/.NET use, and report unsafe names with their original spelling. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 72, 74, 792–834, and 4396; Pester Example, line 4004. | Implement the component checks before path normalization and preserve the original spelling in error reports. |

### Skill: Checking Original POSIX Names

- **Applicability conditions:** When handling original Linux or macOS repository-relative names from Git, directory enumeration, or another external source.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 4338–4340.
- **Skill rating:** Level 3.
- **Determining tasks:** Report an original name with a literal backslash instead of reading it through a provider; preserve its spelling and convert native path boundaries only by replacing `DirectorySeparatorChar` with `/`.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Report an original Linux or macOS repository-relative name containing a literal backslash instead of reading it through a provider; preserve its spelling and convert native path boundaries only by replacing `DirectorySeparatorChar` with `/`. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 4338–4340. | Construct the pre-use check without normalizing away a literal backslash, refuse provider reading when one is present, and convert only the platform's directory separator. |

### Skill: Literal Non-Path Names

- **Applicability conditions:** When addressing a single non-path member or property.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 4398–4473.
- **Skill rating:** Level 3.
- **Determining tasks:** Implement exact-name lookup or expression handling consistent with the contract.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Implement exact-name lookup or expression handling consistent with the contract. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 4398–4473. | Construct a target-supported lookup preserving member coverage, comparison, and independent retained names. |

### Skill: Symlink Target Paths Before Provider Use

- **Applicability conditions:** Before modern Linux or macOS code passes a path built from a link target to a provider cmdlet.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, line 4481.
- **Skill rating:** Level 3.
- **Determining tasks:** Validate the resolved target and raw target text of every link in the chain before provider use.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Before provider use of a path built from a link target, check the resolved target path and raw target text of every link in the chain, and fail closed if a required spelling is unavailable or contains a literal backslash. | Level 3. | Guide-based. `STYLE_GUIDE.md`, line 4481. | Construct checks for the target path and each link-chain spelling, then refuse provider use when the check cannot prove the required path identity. |

### Skill: Trusted Directory Symlink Containment

- **Applicability conditions:** When modern Linux or macOS code decides whether a path is inside a trusted directory.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 4475–4477.
- **Skill rating:** Level 3.
- **Determining tasks:** Inspect every lexical directory below the trusted root and fail closed on disallowed links or unreadable directories.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Before relying on containment, inspect every directory below the trusted root, fail closed if a directory cannot be read, and refuse any directory with the reparse-point attribute. If link target text is needed, read it before processing parent components, normalization, or provider use, and fail closed when it is unavailable or unreadable. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 4475–4477. | Construct the containment check around the lexical path and verify target text in the required order; do not reject the trusted root or its ancestors solely because they are links. |

### Skill: Validation Walk Enumeration Failures

- **Applicability conditions:** When a directory walk supplies validation or security-gate input.
- **Grouping basis:** Home unit cited in `STYLE_GUIDE.md`, lines 4479.
- **Skill rating:** Level 3.
- **Determining tasks:** Report traversal and entry-classification failures as failures of the walk.
- **Evidence gaps:** None.

| Task/result | Outcome/ceiling | Evidence/basis | Reader contribution/gap |
| --- | --- | --- | --- |
| Report traversal and entry-classification failures as failures of the walk. | Level 3. | Guide-based. `STYLE_GUIDE.md`, lines 4479. | Arrange the walk's error handling and reporting to preserve the stated failure result. |

## Unresolved Tasks and Task Sets

No unresolved task placement or task boundaries remain at this source revision.

## Interpretation Notes

Each level describes the highest kind of contribution the guide, credited methods, permitted lookups, and shared baseline leave to the reader. A higher-level task can also require lower-level operations.

| Level | Kind of contribution | What remains for the reader |
| --- | --- | --- |
| 1 | Execute specified operations | Follow fully specified mechanical steps or select among completely supplied, equally acceptable alternatives. |
| 2 | Retrieve or apply rules | Identify cases, retrieve or recall facts, and apply stated distinctions or rules. |
| 3 | Construct under fixed criteria | Produce an open-form result whose acceptance criteria the evidence settles. |
| 4 | Set or reconcile criteria | Decide an unsettled acceptance criterion only when current sources expressly delegate that decision. |

- **Insufficient evidence:** Current sources do not establish a single level. A ceiling, when supported, bounds the possible level and does not rate the task.
- **Unresolved task:** The profile cannot yet establish the task's placement. Its supported placements determine its possible effects on skill outcomes.
- **Skill rating:** The highest supported member-task level governs unless an evidence gap could exceed it.
- **Unused levels:** A level with no task is an ordinary outcome.
- **Limits:** The profile describes expected contributions for this audience. It does not rate people or measure difficulty, effort, or time. Equal numbers do not equate tasks. Ratings do not support aggregation, averaging, ranking, or comparison across skills, profiles, repositories, or domains.
