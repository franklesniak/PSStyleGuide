<!-- markdownlint-disable MD013 -->

# Reader Profile: PowerShell Writing Style

## Metadata

- **Status:** Active
- **Owner:** Repository Maintainers
- **Last Updated:** 2027-01-02
- **Scope:** Expected reader contribution for work assigned by PowerShell Writing Style.

## Profile Scope

- **Rubric:** [Reader Capability Rubric for Technical Style Guides](reader-skill-rating-scale.md), Version 1.0.20270102.0. The canonical PSStyleGuide file is `docs/reader-skill-rating-scale.md`, SHA-256 `9A0970EDC140E652CCDFBA5CDCCD32437B032346A52427F44D06B9D7E4C379DF`.
- **Guide sources:** [STYLE_GUIDE.md](../STYLE_GUIDE.md), version 2.47.20261206.1; commit `f44def15e97cf76738615fce2bfb92cb79a3663e`, tree `3ff10b7b50a85d74cc0ddde8c97840c21676de26`.
- **Source scope:** `.ps1` files, associated documentation and tests, and adopted project tooling where assigned. The guide distinguishes v1.0-compatible work from Modern PowerShell v2.0+ work.
- **Incorporated external sources:** [RFC 2119, “Key words for use in RFCs to Indicate Requirement Levels,” §§3–4](https://www.rfc-editor.org/rfc/rfc2119.html#section-3), incorporated under **Keywords**. The guide also names Pester Gallery transition guidance, but does not supply the specific document identity or link.
- **Reader audience:** People writing, modifying, documenting and testing covered PowerShell code. The guide names no separate contributor audience. See `STYLE_GUIDE.md`, Metadata and Applicability and Portability.
- **Audience interpretations considered:** Minimal baseline only.
- **Applicability conditions:** A means all covered PowerShell versions; V means v1.0-compatible work; M means PowerShell v2.0+ work, as defined by the guide; W and U identify the Windows and Unix-like host conditions stated by the guide; T means Pester use; P means PSScriptAnalyzer use; CI means reader-authored CI integration where expressly covered. Other conditions appear on each skill.
- **Shared baseline:** Minimal baseline: read the guide, open and edit covered files, run a supplied command and view its output, and follow an explicit reference to a specific location. No audience-wide PowerShell, .NET, testing, Git, shell, CI or platform prerequisite is established.
- **Permitted lookups:** The guide and available sources, visible assigned check output, and official public documentation (including built-in help) for named languages, formats and tools are permitted. Under rubric §5, these are default lookups where sources are silent; explicit restrictions govern their scope. The RFC and other named references are cited at the applicable skill.
- **Lookups not permitted:** None stated in the guide.
- **Mandatory methods and workflow constraints:** Apply the relevant `[All]`, `[Modern]` and `[v1.0]` rules; follow the applicable Pester and analyzer procedures, version conditions and ordered test or CI workflows cited with each skill.

## Skills

- **Skill fields:** Each bold skill name is followed by its applicability, Home grouping, rating, determining tasks (`D`) and evidence gaps. Task rows give the outcome, basis, citation and remaining contribution.
- **Citation keys:** `G` means `STYLE_GUIDE.md`; `QL`, `QN`, `QD`, `QF`, `QE`, `QW`, `QS`, `QO`, `QI` and `QT` name the corresponding Quick Reference headings in `STYLE_GUIDE.md`. L-prefixed numbers count physical lines from the start of STYLE_GUIDE.md. Unprefixed numbers count physical lines from the named heading; `¶` marks a named paragraph or example anchor. `Same heading` refers to that skill's Home heading.

### Applicability and normative practices

**Applicability and Portability** — A. Home `G`, Applicability and Portability. **Insufficient evidence.** D and Gaps AP2–AP3.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| AP1 Apply scope tags and optional-surface conditions | Level 2 | Guide-based; G 3–5, Quick Reference Checklist 3. | Identify the project's adopted surfaces and classify applicable rules. |
| AP2 Preserve applicable repository-wide instructions | Insufficient evidence; ceiling None established | Guide-based; G 6. | Applicable instructions and their substantive requirements are unknown. |
| AP3 Resolve actual conflicts by documented repository precedence | Insufficient evidence; ceiling None established | Guide-based; G 7. | Precedence policy and its coverage are unknown. The guide grants no independent reconciliation authority. |

**Indentation Rules** — A. Home `G`, Indentation Rules. **Level 2.** D L1 and L2. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| L1 Indent logical blocks by four spaces per level | Level 2 | Guide-based. G, Indentation Rules; QL 3. | Recognize blocks and nesting. |
| L2 Use no tabs for indentation | Level 2 | Guide-based. Same sources. | Identify indentation and apply the prohibition. |

**Brace Placement (OTBS)** — A. Home `G`, Brace Placement (OTBS). **Insufficient evidence.** D and Gaps L3a, L3b and L3c.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| L3a Place the opening brace on its statement line in the required position | Insufficient evidence; ceiling None established | Guide-based. G, Code Layout and Formatting (Quick Reference), L37; Brace Placement (OTBS), L225 and L227. | The checklist fixes the same-line rule. Functions, conditionals and switch clause bodies require end-of-line placement, a Level 2 treatment for those named cases. The detailed rule leaves which other script blocks require end-of-line placement unsettled. Apply the whitespace-only exception where allowed. |
| L3b Start a nonempty body on the next line | Insufficient evidence; ceiling None established | Guide-based. G, Brace Placement (OTBS) 3. | Level 2 for functions, conditionals and switch clause bodies. Other applicable script blocks are unspecified. |
| L3c Put the closing brace on its own aligned line | Insufficient evidence; ceiling None established | Guide-based. Same heading 3. | Level 2 for named constructs, subject to the connected-keyword rule. Other applicable script blocks are unspecified. |
| L4a Use compact empty blocks only for whitespace-only contents | Level 2 | Guide-based. Same heading 5. | Distinguish empty contents from comments and apply the appropriate layout. |
| L4b Place a compact block's explanatory comment outside the braces | Level 2 | Guide-based. Same heading 5. | Use the preceding line or the space after the closing brace. A comment inside requires multiline layout. |

**Exception: catch, finally, and else Keywords** — A. Home `G`, corresponding exception heading. **Level 2.** D L5. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| L5 Attach `catch`, `finally`, `else` and `elseif` to the preceding closing-brace line | Level 2 | Guide-based; G 3–23, QL 6. | Locate connected clauses and their preceding braces. |

**Operator Spacing and Alignment** — A. Home `G`, Operator Spacing and Alignment. **Insufficient evidence.** D and Gaps L8.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| L6 Use one space on either side of operators, with the specified break exception | Level 2 | Guide-based; G 3–5, Line Length and Wrapping 7, QL 7. | Recognize operators and continuation breaks. |
| L7 Follow commas in parameter lists and arrays with one space or the permitted break | Level 2 | Guide-based; G 3, Line Length and Wrapping 7. | Classify commas in the covered syntax. |
| L8 Avoid unnecessary internal spaces in parentheses, brackets and subexpressions | Insufficient evidence; ceiling None established | Guide-based; G 3. | The criterion for unnecessary internal spacing is unspecified. |
| L9 Avoid semicolon line terminators | Level 2 | Guide-based; G 3. | Recognize statement termination and avoid that form. |
| L10 Avoid extra whitespace for cross-line operator alignment | Level 2 | Guide-based; G 5, QL 7–8. | Identify alignment padding, including assignment padding. |

**Editor and Analyzer Settings** — Projects using editor formatting or analyzer formatting. Home `G`, Editor and Analyzer Settings. **Level 3.** D L11–L12. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| L11 Verify effective settings on supported versions | Level 3 | Guide-based; G 3. | Establish a verification procedure for the installed configurations and versions. |
| L12 Verify resulting layout on supported versions | Level 3 | Guide-based; G 3. | Exercise and inspect covered formatting behavior. |

**Brace Enforcement with PSScriptAnalyzer** — P, projects checking this brace style. Home `G`, Brace Enforcement with PSScriptAnalyzer. **Insufficient evidence.** D and Gaps L18.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| L13 Merge both brace-rule entries with the specified effective settings | Level 2 | Guide-based; G 3–9, configuration block 11–28, QL 5. | Locate the existing rules table and apply the supplied settings. |
| L14 Verify effective inclusion and exclusion select both brace rules | Level 2 | Guide-based; G 7. | Inspect effective selections against the two named rules. |
| L15 Review diagnostics and formatter changes against the empty-block exception | Level 2 | Guide-based; G 3, QL 5. | Distinguish allowed empty forms from nonempty blocks and keep connected clauses attached. |
| L16 Use multiline empty blocks for projects requiring zero brace diagnostics | Level 2 | Guide-based; G 5. | Apply the explicit project condition. |
| L17 Preserve unrelated diagnostics | Level 2 | Guide-based; G 7. | Identify existing unrelated selections and retain them. |
| L18 Check representative code for brace placement and alignment in addition to running the rules | Insufficient evidence; ceiling None established | Guide-based; G 7. | The standard for representative coverage is absent. Running the rules serves this check. |
| L19 Disable or effectively exclude assignment alignment | Level 2 | Guide-based; G 9, configuration block 23–25. | Apply either sanctioned configuration method. |
| L20 Review existing assignments for extra spacing separately | Level 2 | Guide-based; G 9. | Inspect assignments for the fixed spacing violation. |

**Line Length and Wrapping** — A. Home `G`, Line Length and Wrapping. **Insufficient evidence.** D and Gaps L21–L23.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| L21 Keep lines within 114 source characters, allowing impairment-of-use exceptions | Insufficient evidence; ceiling None established | Guide-based; G 3–5, QL 9. | The threshold is fixed. The boundary of impairment for indivisible items is undefined. |
| L22 Keep fitting statements together or split them when readability improves | Insufficient evidence; ceiling None established | Guide-based; G 5. | Clarity and ease-of-reading selection criteria are unsettled. |
| L23 Wrap ordinary comments and help prose where practical | Insufficient evidence; ceiling None established | Guide-based; G 5, ¶“Wrap ordinary prose” 1–7. | Practicality is undefined. The word-boundary example supplies a technique. |
| L26 Preserve tokens, expression meaning and declared-target syntax during wrapping | Level 3 | Guide-based; G 7. | Restructure expressions while preserving their behavior and compatible syntax. |

**Long-line analyzer settings** — P, projects using the optional long-line check. Home `G`, Line Length and Wrapping. **Level 2.** D L28. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| L28 Enable and select `PSAvoidLongLines` with maximum 114 | Level 2 | Guide-based; G 3. | Locate effective analyzer settings and configure the named rule. |

**Multi-line Method Indentation** — A. Home `G`, Multi-line Method Indentation. **Level 2.** D L29–L30. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| L29 Indent wrapped arguments one level inside the call | Level 2 | Guide-based; G 3–16, QL 10. | Identify call and enclosing-expression levels. |
| L30 Add one level for multiline script-block or hashtable argument contents | Level 2 | Guide-based; G 3–24. | Recognize nested argument kinds. |

**Blank Line Usage** — A. Home `G`, Blank Line Usage. **Insufficient evidence.** D and Gaps L32.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| L31 Use two blank lines around functions | Level 2 | Guide-based; G 3, QL 11. | Locate function boundaries. |
| L32 Use single blank lines sparingly to group related internal logic | Insufficient evidence; ceiling None established | Guide-based; G 3, QL 11. | Relatedness, sparing use and effective grouping have no settling standard. |
| L33 Keep blank lines completely empty | Level 2 | Guide-based; G 5–25, QL 12. | Classify whitespace-only lines and remove their contents. |

**Trailing Whitespace** — A. Home `G`, Trailing Whitespace. **Level 1.** D L34. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| L34 Remove ending spaces and tabs from lines | Level 1 | Guide-based; G 3, QL 14. | Identify the line-ending positions subject to the prohibition. |

**Automatic trailing-whitespace removal** — Projects using a configurable editor supporting this behavior. Home `G`, Trailing Whitespace. **Level 2.** D L35. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| L35 Configure automatic removal on save | Level 2 | Guide-based; G 3. | Retrieve and apply the applicable editor operation. |

**Final Newline and Script Line Endings** — A. Home `G`, Final Newline and Script Line Endings. **Insufficient evidence.** D and Gaps L37.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| L36 End nonempty ordinary text with exactly one appropriate terminator | Level 2 | Guide-based; G 3–13, QL 13. | Identify the final content and LF/CRLF convention, removing trailing empty lines. |
| L37 Apply the adopting repository's policy to intentionally empty files | Insufficient evidence; ceiling None established | Guide-based; G 3. | Empty-file policy is unknown. |

**Selected source line-ending convention** — Projects that select LF or CRLF for `.ps1` files. Same home. **Level 2.** D L38. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| L38 Use the selected convention consistently | Level 2 | Guide-based; G 5, QL 13. | Identify its selected value and apply it to the covered scripts. |

**Byte-exact artifact final bytes** — Projects producing artifacts subject to a separate byte contract. Same home. **Insufficient evidence.** D and Gaps L39.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| L39 Preserve the separate final-byte, encoding and BOM contract | Insufficient evidence; ceiling None established | Guide-based; G 5, Line Endings for Byte-Exact Text Artifacts 3. | The contract is unavailable. A conflicting non-LF contract would also require unresolved precedence. |

**Variable Delimiting in Strings** — A. Home `G`, Variable Delimiting in Strings. **Level 2.** D L40. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| L40 Delimit interpolated variables using braces or formatting | Level 2 | Guide-based; G 3–21, QL 15. | Identify variable boundaries and apply the supplied delimiter form. |

**String Formatting in Cmdlet Arguments** — A. Home `G`, String Formatting in Cmdlet Arguments (`-f` Scoping). **Level 2.** D L41. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| L41 Keep `-f` within the argument-expression parentheses or precompute the formatted value | Level 2 | Guide-based; G 3–24, QO 10. | Recognize the expression boundary and apply the supplied direct form. |

**File Encoding** — A. Home `G`, File Encoding. **Level 2.** D L42–L43. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| L42 Save `.ps1` source using the specified UTF-8/BOM rules | Level 2 | Guide-based; G 3, QL 16. | Identify non-ASCII content and older Windows targets. Apply BOM-less UTF-8 by default or the supplied compatible exception. |
| L43 Present included tool-specific encoding examples as examples | Level 2 | Guide-based; G 3. | Identify such examples and label or contextualize them accordingly. |

**Editor encoding defaults** — PowerShell development with configurable editors. Home `G`, File Encoding. **Level 2.** D L44. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| L44 Set the editor's `.ps1` default to UTF-8 without BOM | Level 2 | Guide-based; G 3. | Retrieve the relevant editor setting. |

**Programmatic File Writing Encoding** — Work generating text programmatically. Home `G`, Programmatic File Writing Encoding. **Level 2.** D L45–L47. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| L45 Specify output encoding explicitly, including `-Encoding` on applicable cmdlets | Level 2 | Guide-based; G 3–12, QL 17. | Identify writing APIs and supply explicit encoding selections. |
| L46 Prefer the supplied .NET encoding-object form for cross-version BOM-less UTF-8 | Level 2 | Guide-based; G 5–10. | Apply the provided object construction and file-writing form. |
| L47 Avoid requiring `utf8NoBOM` across versions | Level 2 | Guide-based; G 14. | Distinguish PowerShell 7+-only targets from cross-version work. |

**Line Endings for Byte-Exact Text Artifacts** — Work producing byte-exact text. Home `G`, corresponding heading. **Level 2.** D L48. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| L48 Normalize serialized line endings to LF in memory before writing or comparison | Level 2 | Guide-based; G 3–13, QL 18. | Locate the serialization boundary, normalize line endings and honor any required trailing LF. |

**File comparison methods** — Work comparing files. Home `G`, Line Endings for Byte-Exact Text Artifacts, with broader checklist comparison rules. **Level 2.** D L49. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| L49 Select raw text or byte-reading APIs according to comparison identity | Level 2 | Guide-based; G 3–15, QL 19–20. | Distinguish fixed-encoding text comparison from byte identity, use the named API and avoid line-stripping reads. |

### Capitalization, naming and paths

**Capitalization and Naming Conventions** — A. Home `G`, Capitalization and Naming Conventions. **Level 2.** D N1–N3. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| N1 Use PascalCase for public identifiers | Level 2 | Guide-based; G 3, QN 3, Parameter Naming 3. | Identify public functions, parameters and properties and apply casing. |
| N2 Lowercase PowerShell keywords | Level 2 | Guide-based; G 3, QN 4. | Recognize keywords in syntax. |
| N3 Lowercase operators | Level 2 | Guide-based; G 3. | Identify operator tokens and recase them. |

**Script and Function Naming: Full Explicit Form** — A. Home `G`, corresponding heading. **Level 2.** D N4. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| N4 Form function names as Verb-Noun | Level 2 | Guide-based; G 3–8, QN 6. | Identify the name components and apply the prescribed structure. |

**Script and Function Naming: Approved Verbs** — A. Home `G`, corresponding heading. **Insufficient evidence.** D and Gaps N5.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| N5 Select approved verbs, using `Get-Verb` and replacing unapproved verbs with the closest alternative | Insufficient evidence; ceiling None established | Guide-based; G 3–5, QN 6. | The list is retrievable, but closeness among alternatives outside the stated mappings is unsettled. |
| N6 Exclude reserved verbs | Level 2 | Guide-based; G 7. | Check the verb against the supplied prohibited set. |

**Similar Verbs for Different Actions** — A. Home `G`, Similar Verbs for Different Actions, the common enclosing unit of complementary verb-selection branches. **Level 2.** D N7. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| N7 Select the specified verb for the distinguished operations | Level 2 | Guide-based; G 3–27, including `New` vs. `Add` through `Ping` vs. `Test`. | Classify creation/addition/modification, finding/searching, obtaining/reading and synchronous/asynchronous operations, and replace Ping with Test. |

The following verb-table requirements have different most-specific homes. Each table establishes the synonyms to avoid for its own action category.

| Skill and condition | ID and result | Outcome and determining tasks | Remaining contribution and citation |
| --- | --- | --- | --- |
| Common Verbs, A | N8 Avoid listed common-verb synonyms | **Level 2**, D N8 | Classify intended action and apply the table. G Common Verbs 3–38 |
| Communications Verbs, A | N9 Avoid listed communications synonyms | **Level 2**, D N9 | Apply action-specific mappings. G Communications Verbs 3–10 |
| Data Verbs, A | N10 Avoid listed data synonyms | **Level 2**, D N10 | Apply action-specific mappings. G Data Verbs 3–28 |
| Diagnostic Verbs, A | N11 Avoid listed diagnostic synonyms and deprecated Ping | **Level 2**, D N11 | Apply the table and Test replacement. G Diagnostic Verbs 3–11 |
| Lifecycle Verbs, A | N12 Avoid listed lifecycle synonyms and honor marked target limits | **Level 2**, D N12 | Classify actions and target version. G Lifecycle Verbs 3–25 |
| Security Verbs, A | N13 Avoid listed security synonyms | **Level 2**, D N13 | Apply the stated mappings. G Security Verbs 3–10 |

Each entry is Guide-based and uses its named table heading for grouping. Gaps none. The Other Verbs table supplies `Use` as reference information without an additional synonym prohibition.

**Script and Function Naming: Nouns** — A. Home `G`, corresponding heading. **Level 3.** D N15. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| N15 Name the type of object the function operates on | Level 3 | Guide-based; G 3–8. | Compose the noun or noun phrase describing the object type. |

**Module Naming: Noun-Based Containers** — Module-based work. Home `G`, corresponding heading. **Level 3.** D N16. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| N16 Construct PascalCase noun or noun-phrase module names | Level 3 | Guide-based; G 3–6, QN 8. | Compose a container name with the prescribed grammatical form. |

**Module manifest discoverability** — M, module-based work. Same home. **Insufficient evidence.** D and Gaps N18.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| N18 Populate manifest `Tags` aggressively with relevant keywords, including verbs | Insufficient evidence; ceiling None established | Guide-based; G 10, QN 9. | Required relevance and extent of aggressive coverage are undefined. |

**Do Not Use Aliases** — A. Home `G`, Do Not Use Aliases. **Level 2.** D N19. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| N19 Use full command names instead of aliases and abbreviations | Level 2 | Guide-based; G 3, QN 10. | Recognize command aliases and retrieve full names. |

**Module alias exports** — Module-based work. Same home. **Insufficient evidence.** D and Gaps N21.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| N21 Limit other exports to genuine interactive conveniences | Insufficient evidence; ceiling None established | Guide-based; G 7–9. | A definitive standard for genuine convenience is absent. |
| N22 Document exported shortcuts as optional | Level 3 | Guide-based; G 9. | Compose documentation stating their optional nature. |

**Parameter Naming** — A. Home `G`, Parameter Naming. **Insufficient evidence.** D and Gaps N24.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| N24 Give parameters fully descriptive names | Insufficient evidence; ceiling None established | Guide-based; G 3, QN 12. | Descriptiveness has no defined acceptance threshold. |

**Reference parameter naming** — V. Home `G`, Capitalization and Naming Conventions (Quick Reference), supported by Parameter Naming. **Level 2.** D N25. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| N25 Prefix reference parameters with `ReferenceTo` | Level 2 | Guide-based; G QN 13, Parameter Naming 3. | Identify reference parameters and apply the literal prefix. |

**Local Variable Naming: Type-Prefixed camelCase** — A. Home `G`, corresponding heading. **Insufficient evidence.** D and Gaps N26 and N28.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| N26 Select the type prefix, including permitted added descriptive prefixes | Insufficient evidence; ceiling None established | Guide-based; G 3–10, QN 5. | Canonical and default examples are supplied, but “immediate type clarity” does not establish the open prefix set. |
| N27 Avoid ad hoc abbreviations where canonical prefixes exist | Level 2 | Guide-based; G 5–10. | Identify the canonical prefix and apply the stated enum and hashtable treatments. |
| N28 Construct descriptive camelCase local names | Insufficient evidence; ceiling None established | Guide-based; G 3–10. | Casing is specified, but the descriptive-content criterion is unsettled. |
| N29 Spell out descriptive words except established technical acronyms | Level 2 | Guide-based; G 3–10, QN 5. | Identify words and retrieve evidence of established technical usage. |

**Established Technical Acronyms in Local Names** — A. Home `G`, corresponding heading. **Insufficient evidence.** D and Gaps N32.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| N30 Apply acronym casing, including `Id`, `Ok` and two-letter exceptions | Level 2 | Guide-based; G 3–8. | Classify actual acronyms and apply the stated casing rules. |
| N31 Preserve established command spelling | Level 2 | Guide-based; G 9. | Retrieve or identify the established command name. |
| N32 Expand team-only shorthand and ambiguous terms | Insufficient evidence; ceiling None established | Guide-based; G 10. | Team-only usage can be classified, but the governing ambiguity standard is missing. |

**Path and Scope Handling** — A. Home `G`, Path and Scope Handling. **Level 3.** D N33. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| N33 Avoid working-directory-dependent relative paths and the tilde shortcut | Level 3 | Guide-based; G 3–7, 19–38, QN 14. | Construct stable path expressions, preserving intended destinations. Script-root anchoring supplies one permitted pattern. |

**Windows repository path validation** — W, handling repository-relative paths or walking directory trees. Homes `G`, Path and Scope Handling and Prefer `-LiteralPath` Over `-Path` for Concrete Paths. Combined because the walk must supply original listed components to the stated validation. **Level 3.** D N35–N37. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| N35 Check every original component before provider operations or normalization and reject specified unsafe names | Level 3 | Guide-based; G Path and Scope Handling ¶“[All] On Windows” 1, QN 18. | Implement the component checks, including forbidden characters, trailing forms and reserved-device stems. |
| N36 Report rejected original names without reading their normalized aliases | Level 3 | Guide-based; Same paragraph, QN 18. | Construct the failure path and retain the original spelling. |
| N37 Build walk-relative paths from original listed names and validate before reuse | Level 3 | Guide-based; G Prefer `-LiteralPath` ¶“[All] On Windows” 1. | Implement traversal using original entries and the required validation input. |

**Resolving Paths for .NET Static Methods** — A. Home `G`, corresponding heading. **Level 2.** D N38–N39. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| N38 Resolve PowerShell file paths to absolute FileSystem paths before .NET file operations | Level 2 | Guide-based; G 3–17, QN 24, Line Endings for Byte-Exact Text Artifacts ¶“`Get-Content` without” 1. | Identify affected arguments and apply `GetUnresolvedProviderPathFromPSPath()`. |
| N39 Exclude non-FileSystem provider paths from those APIs | Level 2 | Guide-based; G 3, QN 24. | Identify providers and prevent disallowed calls. |

### Documentation and comments

**Comment-Based Help: Structure and Format** — A. Home `G`, corresponding heading. **Level 3.** D H5 and H6. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| H1 Supply full help for covered functions, entry points and distributable scripts | Level 2 | Guide-based. G, Comment-Based Help: Structure and Format, L867. | Identify covered constructs and exclusions. |
| H2 Place function help immediately above its parameter constructs | Level 2 | Guide-based. G, Comment-Based Help: Structure and Format, L869. | Locate the function header and parameter block. |
| H3 Use single-line comments and dotted help keywords | Level 2 | Guide-based. G, Comment-Based Help: Structure and Format, L867. | Apply the required syntax. |
| H4 Include required sections and correct `.PARAMETER` cardinality | Level 2 | Guide-based. G, Comment-Based Help: Structure and Format, L871 and L873. | Count declared parameters and omit the section when appropriate. |
| H5 Compose synopsis, description, inputs and parameter documentation | Level 3 | Guide-based. G, Comment-Based Help: Structure and Format, L871 and complete-help example. | Describe the actual function, inputs and parameters. |
| H6 Supply multiple examples with input, output and explanation | Level 3 | Guide-based. G, Comment-Based Help: Structure and Format, L871 and complete-help example. | Construct examples for the actual contract. |

**Help Content Quality: High Standards** — A. Home `G`, corresponding heading. **Level 3.** D H19–H22. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| H19 Document each output or return value with exact type and meaning | Level 3 | Guide-based. G, Help Content Quality: High Standards, L1108. | Determine the complete output contract and compose its description. |
| H20 Include the complete integer status-code mapping | Level 3 | Guide-based. G, Comment-Based Help: Structure and Format, L871; Help Content Quality: High Standards, L1108. | Describe all applicable function-specific meanings. |
| H21 Demonstrate each possible output in an example | Level 3 | Guide-based. G, Help Content Quality: High Standards, L1108. | Construct examples for the applicable outcomes. |
| H22 Cover applicable valid, invalid, overflow and excess-part cases | Level 3 | Guide-based. G, Help Content Quality: High Standards, L1109. | Construct inputs and explanations for those cases. |

**Script-Level Help Placement** — A. Home `G`, corresponding heading. **Level 2.** D H8–H11. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| H8 Place script help at the top with only permitted preceding content | Level 2 | Guide-based; G 3, QD 5. | Identify the header and earlier constructs. |
| H9 Separate preceding non-help comments and following `#requires` with physical empty lines | Level 2 | Guide-based; G 3, QD 5. | Classify preceding/following lines and apply the minimum gap. |
| H10 Place supported `using` statements after help and before parameter constructs | Level 2 | Guide-based; G 5. | Identify the target-supported statements and required sequence. |
| H11 Insert at least two physical empty lines before an immediately following function | Level 2 | Guide-based; G 5. | Distinguish physical blank lines from comment lines. |

**Comment-Based Help Spacing** — A. Home `G`, corresponding heading. **Level 2.** D H12–H17. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| H12 Represent comment blank lines by an equally indented solitary `#` | Level 2 | Guide-based; G 3–16. | Identify the surrounding help indentation. |
| H13 Separate adjacent top-level sections by exactly one comment blank line | Level 2 | Guide-based; G 19–24, QD 9. | Recognize section boundaries, including consecutive examples and parameters. |
| H14 Avoid initial comment blank lines and unnecessary ones immediately after keywords | Level 2 | Guide-based; G 21–29. | Identify first keyword and next-line section content. |
| H15 Keep wrapped paragraph lines together | Level 2 | Guide-based; G 26–29. | Identify paragraph continuation lines. |
| H16 Separate sample code from rendered explanatory comments by one comment blank line | Level 2 | Guide-based; G 31–41. | Identify the content transition. |
| H17 Separate distinct note groups by one comment blank line | Level 2 | Guide-based; G 43–55. | Distinguish the stated note groups. |

**Inline Comments Within `.EXAMPLE` Blocks** — A. Home `G`, corresponding heading. **Level 2.** D H18. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| H18 Use exactly `# # <text>` for rendered comments and output descriptions | Level 2 | Guide-based; G 3–15, ¶“Lines within” 1, QD 10. | Distinguish these lines from executable sample lines. |

**Private/Internal Helper Function Documentation** — A. Home `G`, corresponding heading. **Insufficient evidence.** D and Gaps H23.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| H23 Determine banner eligibility and establish the distributable-helper exemption | Insufficient evidence; ceiling None established | Guide-based; G 3–9, QD 14–15. | The license requirement and fallback are explicit. The standard for clear cross-project reuse intent and adequate documentation of it is unsettled. |
| H24 Begin private-helper `.NOTES` with the required API and change warnings | Level 3 | Guide-based; G 3, ¶“Compliant — private/internal” 1–49. | Compose a banner stating nonpublic status and possible changes to parameters, returns and positional contract. |

**Module export visibility for private help** — M, module-based work. Same home. **Level 2.** D H26. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| H26 Treat intentionally omitted `FunctionsToExport` entries as private unless exempt | Level 2 | Guide-based; G 5–9, QD 15. | Inspect manifest membership and apply the established classification once exemption status is known. |

**Inline Comments: Purpose and Placement** — A. Home `G`, corresponding heading. **Insufficient evidence.** D and Gaps H28.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| H27 Explain reasons for behavior in inline comments | Level 3 | Guide-based; G 3, QD 21. | Compose an explanation of why the code behaves as it does. |
| H28 Limit inline comments to non-obvious behavior | Insufficient evidence; ceiling None established | Guide-based; G 3. | Non-obviousness is undefined and undelegated. |

**Structural Documentation: Regions and Licensing** — A. Home `G`, corresponding heading. **Insufficient evidence.** D and Gaps H30.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| H30 Use regions where folding assists navigation | Insufficient evidence; ceiling None established | Guide-based; G 3–18, Blank Line Usage 3, QD 22. | Helpful folding, cohesive grouping and easy scanning lack a deciding criterion. |
| H31 Place `param()` before an applicable license region | Level 2 | Guide-based; G ¶“For distributable helper functions” 1, QD 23. | Locate the constructs and enforce their order. |

**Distributable helper licensing** — Work producing distributable helpers. Same home. **Level 2.** D H32–H33. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| H32 Include a per-function license region | Level 2 | Guide-based; G ¶“For distributable helper functions” 1–22, QD 24. | Identify distributable helpers and insert the required region structure. No particular license text is assigned. |
| H33 Order declaration, help, parameters and license region | Level 2 | Guide-based; Same paragraph, lines 1–22. | Apply the prescribed sequence. |

**Function and Script Versioning** — A, applicable `.NOTES` version assignments. Home `G`, corresponding heading, supported by the broader checklist and help inventory. **Level 2.** D H34–H40. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| H34 Include a `[System.Version]`-compatible four-component version in `.NOTES` | Level 2 | Guide-based; G 3, QD 17, Help Content Quality 6. | Identify covered metadata and apply prescribed form. |
| H35 Select the previous publication baseline for the work | Level 2 | Guide-based; G 5–11. | Distinguish target-branch versions, direct publications, work in progress and new items. |
| H36 Increment Major for breaking changes | Level 2 | Guide-based; G 13–17. | Classify change consequences against the stated compatibility tests. |
| H37 Increment Minor for nonbreaking features or function changes | Level 2 | Guide-based; G 18–22. | Classify changes using the applicable examples and conditions. |
| H38 Update Build to the current modification date | Level 2 | Guide-based; G 23, QD 18. | Identify a modification, obtain its current date and supply `YYYYMMDD`. |
| H39 Reset or increment Revision from the published baseline | Level 2 | Guide-based; G 24–27, QD 19. | Compare the three preceding components and apply the specified reset or increment. |
| H40 Exclude draft iterations and review copies from publication counting | Level 2 | Guide-based; G 7–11, event table 29–38. | Identify actual supply for use and distinguish it from draft activity. |

The guide gives examples of initial versions and resetting the lower component of a major update. It does not independently prescribe a universal initial Major/Minor pair.

**Direct release publication record** — Direct releases versioned without a repository target branch. Home `G`, Function and Script Versioning. **Level 1.** D H41. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| H41 Record which identified version was supplied for consumer use | Level 1 | Guide-based; G, Function and Script Versioning, direct-release rule and checklist. | Record the already determined version when supplying it for use. No independent explanation or record format is required. |

**Direct release outcome verification** — Direct releases for which operation or adoption is reported. Home `G`, Function and Script Versioning. **Level 3.** D H42. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| H42 Separately verify any reported execution or adoption outcome | Level 3 | Guide-based; G 8. | Establish evidence for the specific claimed consumer result. |

**Parameter Documentation Placement: Strategic Choice** — A. Home `G`, corresponding heading. **Level 2.** D H43. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| H43 Centralize parameter help and avoid duplicate parameter-local documentation | Level 2 | Guide-based; G 3, QD 25. | Identify parameter descriptions and their locations. |

**Help Format Options: Comparison** — V. Home `G`, corresponding heading. **Level 2.** D H44. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| H44 Use only single-line comments throughout v1.0-compatible code | Level 2 | Guide-based; G 3–5, QD 7. | Recognize general-purpose block comments as well as help comments and replace them. |

### Functions, parameters and caller contracts

**Function Declaration and Structure** — A. Home `G`, corresponding heading. **Insufficient evidence.** D F2. Gaps F2.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| F2 Follow the general uniform function template and guarantee single-value output through explicit return | Insufficient evidence; ceiling None established | Guide-based; G 3–21, Rule: “Modern Advanced” 12–16, Processing Collections in Modern Functions 3–22. | The general template and unqualified explicit-return guarantee conflict with mandatory modern streaming of multiple objects. No stated precedence resolves the overlapping case. |
| F65 Prevent accidental success-stream output | Level 3 | Guide-based; G L1404; Processing Collections in Modern Functions, L2919–2940. | Build paths that emit only results allowed by the applicable output contract. |

**Atomic reusable functions** — A. Home `G`, Functions and Parameter Blocks (Quick Reference), entry beginning `Functions MUST be atomic`. **Insufficient evidence.** D F63–F64. Gaps F63–F64.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| F1 Give each function a single purpose | Level 3 | Guide-based; G, Functions and Parameter Blocks (Quick Reference), atomic-function entry. | Design the function around one operation. |
| F63 Make each function atomic | Insufficient evidence; ceiling None established | Guide-based; G, Functions and Parameter Blocks (Quick Reference), atomic-function entry. | The meaning and acceptance boundary of atomicity are not defined. |
| F64 Make each function reusable | Insufficient evidence; ceiling None established | Guide-based; G, Functions and Parameter Blocks (Quick Reference), atomic-function entry. | The required reuse contexts and sufficiency criterion are not stated. |

**Classic function declarations** — V. Home `G`, Function Declaration and Structure. **Level 2.** D F3–F6. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| F3 Use the simple `function` and `param()` declaration | Level 2 | Guide-based; G 3–13, QF 7. | Identify v1.0 declarations and use the supplied structure. |
| F4 Exclude `[CmdletBinding()]` | Level 2 | Guide-based; G 17, QF 3. | Locate the prohibited attribute. |
| F5 Exclude `[OutputType()]` | Level 2 | Guide-based; G QF 4, Function Declaration and Structure 21. | Locate the prohibited attribute. |
| F6 Exclude `begin`, `process` and `end` blocks | Level 2 | Guide-based; G 18, QF 5. | Recognize named pipeline blocks. |

**Parameter Block Design: Detailed Analysis** — A. Home `G`, corresponding heading. **Insufficient evidence.** D and Gaps F8, F10 and F11.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| F7 Apply strong .NET parameter types and the incompatible-type exception | Level 2 | Guide-based; G 3–13, Function Declaration and Structure 20, QF 8, 28. | Classify parameter domains, apply the declared type or permitted untyped/`[object]` form. |
| F8 Default parameters where appropriate | Insufficient evidence; ceiling None established | Guide-based; G 3–7, ¶“Default values” 1–8. | Appropriateness and the required default behavior outside stated examples are unknown. |
| F9 Inspect the received type of an intentionally polymorphic parameter | Level 2 | Guide-based; G 9–13. | Identify the form and implement the type test. |
| F10 Handle polymorphic input appropriately | Insufficient evidence; ceiling None established | Guide-based; G 13. | The acceptable handling for the different received types is unspecified. |
| F11 Use polymorphism sparingly and only when required by the core purpose | Insufficient evidence; ceiling None established | Guide-based; G 13. | Neither the sparing-use threshold nor the necessity standard is settled. |

**Return Semantics: Explicit Status Codes** — V. Home `G`, corresponding heading. **Insufficient evidence.** D and Gaps F13.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| F12 Return one result through explicit `return` | Level 2 | Guide-based; G 3–9, QF 9–11, Primary Output: Integer Status Code via `return` 3–11. | Identify return paths and exclude additional success-stream output. |
| F13 Use the integer status convention or the allowed Boolean `Test-*` exception | Insufficient evidence; ceiling None established | Guide-based; G 3–19, ¶“For `Test-*` functions” 1, QF 11–12. | The integer ranges are fixed. Reasonable anticipation of errors and practical caller need leave Boolean eligibility unsettled. |
| F14 Map full success to 0, partial success with data to 1–5, failure to −1 | Level 2 | Guide-based; G 3–9, QF 11. | Classify outcomes against the supplied categories where the integer contract applies. |

**Input/Output Contract: Reference Parameters** — A. Home `G`, corresponding heading. **Level 2.** D F15–F16. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| F15 Use `[ref]` for required caller write-back of complex output | Level 2 | Guide-based; G 3–8, QF 10, 29, Complex Output: Reference Parameters 3. | Identify required write-back and apply the reference form. |
| F16 Exclude `[ref]` from ordinary unmodified object input | Level 2 | Guide-based; G 10, QF 30, Parameter Naming 3, Parameter Block Design ¶“Reference parameters” 1–8. | Distinguish passing an object from returning a changed caller variable. |

**Caller-Owned Objects and Derived Metadata** — A. Home `G`, corresponding heading. **Insufficient evidence.** D and Gaps F22.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| F17 Avoid caller-visible mutation outside the documented purpose | Level 3 | Guide-based; G 3, QF 31. | Design operations that avoid direct and shared-reference side effects. |
| F18 Keep incidental metadata in owned results, working structures or suitable field copies | Level 3 | Guide-based; G 3, QF 31. | Construct an ownership-preserving result or copy. |
| F19 Preserve required association, occurrence, ordering and reference identity semantics | Level 3 | Guide-based; G 7. | Design associations or reference-aware comparison, including wrapper identity where required. |
| F20 Use target-compatible owned-object construction and existing output conventions | Level 3 | Guide-based; G ¶“For older targets” 1. | Construct a compatible result representation for the target. |
| F21 Document deliberate mutation, collisions and repeat-call effects | Level 3 | Guide-based; G 5, QF 32. | Compose all three contract elements in help. |
| F22 Make repeated mutation predictable | Insufficient evidence; ceiling None established | Guide-based; G 5. | Predictability is not defined by the illustrative collision choices. |

**Pipeline Behavior: Deliberately Disabled** — V. Home `G`, corresponding heading. **Level 2.** D F24–F25. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| F24 Reject pipeline input, including `ValueFromPipeline` binding | Level 2 | Guide-based; G 3–7, QF 6. | Identify the prohibited binding and input behavior. |
| F25 State `None` for pipeline input in `.INPUTS` | Level 2 | Guide-based; G 5–7. | Locate the relevant help section and apply the fixed statement. |

The `process` prohibition is already included in F6.

**Modern pipeline support** — M. Home `G`, Pipeline Behavior: Deliberately Disabled. **Insufficient evidence.** D and Gaps F26.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| F26 Add pipeline support as needed | Insufficient evidence; ceiling None established | Guide-based; G 9. | Need for support has no governing criterion or delegated standard. |

**Positional Parameter Support** — A. Home `G`, corresponding heading. **Level 3.** D F27. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| F27 Support positional binding in function declarations | Level 3 | Guide-based; G 3–5, ¶“Important distinction” 1, QF 13. | Design a positional parameter contract and order it using target-compatible binding. |

The general detailed declaration recommendation explicitly addresses functions throughout the codebase. The v1.0 checklist item does not restrict that broader statement.

**Enforcing a Subset-Only Positional Contract** — M. Home `G`, [Modern] Enforcing a Subset-Only Positional Contract. **Level 2.** D F35–F36. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| F35 Disable implicit positional binding for a documented subset | Level 2 | Guide-based; G 3, QF 26. | Identify subset contracts and set `PositionalBinding = $false`. |
| F36 Assign explicit positions only to intended parameters | Level 2 | Guide-based; G 3–28, QF 26. | Match declared attributes to documented positions. |

**Documenting Positional Parameters in `.NOTES`** — A, positional support. Home `G`, corresponding heading with its full-help and quality references. **Insufficient evidence.** D and Gaps F30.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| F30 Document positional support and ordering in `.NOTES` | Insufficient evidence; ceiling None established | Guide-based. G, Comment-Based Help: Structure and Format, terse-form note; Help Content Quality: High Standards, item 3; Documenting Positional Parameters in `.NOTES`, guidance 1–2. | The guide permits terse or partial forms and also calls for explicit ordering. The required entry set and level of detail are unsettled. |
| F32 Use the specified form for multiline positional entries | Level 2 | Guide-based. G, Documenting Positional Parameters in `.NOTES`, guidance 1. | Format selected entries using known positions. |
| F33 Use declared names without call-site hyphens | Level 2 | Guide-based. Same heading, guidance 3. | Map entries to declarations. |
| F34 Describe the applicable internal or stable distributable contract | Level 3 | Guide-based. Same heading, guidance 4. | Compose the scope and change statement for the helper. |

**Selection of Modern Advanced style** — A. Home `G`, Rule: "Modern Advanced" Function/Script Requirements (v2.0+). **Insufficient evidence.** D and Gaps F37.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| F37 Select Classicist or Modern Advanced style under the stated compatibility conditions | Insufficient evidence; ceiling None established | Guide-based; G 3–8. | Dependency conditions are recognizable. The absence of a reasonable v1.0 alternative is not operationally defined. |

**Modern Advanced Function/Script Requirements** — M. Home `G`, Rule: "Modern Advanced" Function/Script Requirements (v2.0+). **Insufficient evidence.** D and Gaps F42–F43, F46.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| F38 Use `[CmdletBinding()]` on covered functions and scripts | Level 2 | Guide-based. G 12; QF 16. | Identify a covered declaration and add the attribute. |
| F39 Put script binding and `param` before executable content | Level 2 | Guide-based. G 12. | Identify permitted `using` statements, comments and blanks. This ordering applies to scripts. |
| F40 Declare the primary output using `[OutputType()]` | Level 2 | Guide-based. G 13; QF 17. | Identify the primary output of the covered function or script. F50 covers streamed element type. |
| F41 Stream collection results from the processing loop without accumulating them for final return | Level 3 | Guide-based; G 14, QF 18, QO 3, Processing Collections in Modern Functions 3–34. | Restructure production and emission of results. |
| F42 Use `try/catch` and prohibit the classic trap/preference pattern | Insufficient evidence; ceiling None established | Guide-based; G 15, QF 19, Atomic Error Handling Pattern 3–24. | The unqualified exact atomic handling requirement also requires that prohibited pattern for overlapping operations. |
| F43 Report useful Verbose progress at meaningful operational stages | Insufficient evidence; ceiling None established | Guide-based; G 16, QF 20. | Useful diagnostics and meaningful stages are not defined. |
| F44 Keep define-only library loads free of progress and success output | Level 2 | Guide-based. G 16. | Distinguish loading definitions from invoking their functions. |
| F45 Honor caller diagnostic preferences by default | Level 2 | Guide-based. G 16; Exception for Suppressing Nested Verbose Streams. | Apply the default and limit overrides to the documented nested-command exception. See F47 for eligibility. |
| F46 Select diagnostic messages by useful operational or internal purpose | Insufficient evidence; ceiling None established | Guide-based; G 16, Exception for Suppressing Nested Verbose Streams 3. | Purpose distinctions are given, but the threshold for useful diagnostic content is missing. |

**Exception for Suppressing Nested Verbose Streams** — M. Home `G`, corresponding exception heading. **Insufficient evidence.** D and Gaps F47.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| F47 Restrict suppression to necessary isolation of noisy nested commands | Insufficient evidence; ceiling None established | Guide-based; G 3–7, QF 20–21. | Noise and surgical necessity have no supplied threshold. |
| F49 Keep success-dependent logic within `try` and propagate failure | Level 3 | Guide-based; G 21–39. | Restructure dependent operations and use the mandated failure path. |

**Singular `[OutputType()]`** — M. Home `G`, corresponding singular-type heading. **Level 2.** D F50. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| F50 Declare the singular streamed object type and exclude its array form | Level 2 | Guide-based; G 3, QF 17. | Determine the stream element type. |

**Handling Multiple or Dynamic Output Types** — M. Home `G`, corresponding heading. **Insufficient evidence.** D and Gaps F52.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| F51 Use multiple output attributes for intentionally unrelated output types | Level 2 | Guide-based; G 3, QF 25. | Identify intentional polymorphism and list the applicable types. |
| F52 Reserve generic `System.Object` for genuinely unpredictable output as a last resort | Insufficient evidence; ceiling None established | Guide-based; G 5. | Last resort and true unpredictability are not settled. |

**Prioritizing Primary Output Types** — M. Home `G`, corresponding heading. **Insufficient evidence.** D and Gaps F53.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| F53 Select primary high-level output types when listing multiple types | Insufficient evidence; ceiling None established | Guide-based; G 3–5. | The primary/secondary boundary and relevant frequency or importance criteria are unspecified. |

**Parameter Validation and Attributes** — M. Home `G`, corresponding `[Parameter()]` heading. **Level 3.** D F54. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| F54 Design validation that enforces the function's operational contract | Level 3 | Guide-based; G 3–5. | Construct the binding constraints for the declared contract. |

**Consuming Streaming Functions** — A. Home `G`, Consuming Streaming Functions (The `0-1-Many` Problem). **Level 2.** D F58–F59. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| F58 Wrap streaming calls in `@(...)` for stable array consumption | Level 2 | Guide-based; G 3–7, QO 4. | Recognize streaming calls and apply the wrapper. The detailed rule expressly includes v1.0-compatible producers. |
| F59 Use the array-consumption pattern by default in help examples | Level 2 | Guide-based; G 7–16. | Identify streaming examples and apply the shown form. |

**Top-level JSON array consumption** — Code supporting Windows PowerShell 5.1 and parsing such arrays. Same home. **Level 2.** D F60–F62. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| F60 Detect `NoEnumerate` through command capability and use it when available | Level 2 | Guide-based; G ¶“JSON array exception” 1–14, QO 5. | Inspect command parameters and select the supplied branch, avoiding a version comparison. |
| F61 Preserve the parsed top-level array as one variable/object | Level 2 | Guide-based; Same paragraph, lines 1–14. | Apply the shown assignment without extra wrapping. |
| F62 Enumerate the array once without flattening nested arrays | Level 2 | Guide-based; Same paragraph, lines 1–14. | Recognize array boundaries and use the prescribed single traversal. |

### Error handling and strict mode

**Core Error Suppression Mechanism** — V. Home `G`, corresponding heading. **Level 2.** D E1–E2. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| E1 Use an empty function-scope `trap` | Level 2 | Guide-based; G 3–15, QE 3, QF 15. | Identify the function scope and apply the supplied trap form. |
| E2 Temporarily suppress nonterminating output and restore the global preference | Level 2 | Guide-based; G 7–15. | Identify protected operations and apply the save/set/restore pattern. |

**Atomic Error Handling Pattern** — A under its unqualified assignment. Home `G`, Atomic Error Handling Pattern. **Insufficient evidence.** D and Gaps E3–E4.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| E3 Protect every type conversion or risky operation using the exact atomic handling sequence | Insufficient evidence; ceiling None established | Guide-based; G 3–24, Rule: “Modern Advanced” 15. | Riskiness is undefined. For modern work, the exact trap and preference sequence conflicts with the applicable prohibition. |
| E4 Detect new errors using the specified before/after reference-helper workflow | Insufficient evidence; ceiling None established | Guide-based; G 8–20, Error Detection: Reference-Based Comparison 3–24. | The reference comparison mapping is supplied, but the encompassing operation set and modern applicability of the mandatory pattern remain materially unsettled. |
| E5 Preserve caller output on failed conversion | Level 3 | Guide-based; G ¶“Key guarantees” 1–6. | Design the conversion and assignment path so failure leaves the caller's value intact. |

The heading Architectural Context describes preceding v1.0 patterns as primarily associated with particular functions. It does not expressly narrow the assignment to **every** conversion or settle its precedence against the modern prohibition.

**Anomaly Reporting: Write-Warning for Logical Impossibilities** — A. Home `G`, corresponding heading. **Insufficient evidence.** D and Gaps E7.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| E7 Report contract violations sparingly through `Write-Warning` | Insufficient evidence; ceiling None established | Guide-based; G 3–7. | The contract-violation category is identified, but the sparing-use standard is unknown. |
| E8 Do not suppress those warnings | Level 2 | Guide-based; G 3. | Identify the relevant warning path and avoid suppression. |

**Modern `catch` Block Requirements** — M. Home `G`, corresponding heading. **Level 3.** D E11. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| E11 Fail closed on reads capable of hiding validation or security input | Level 3 | Guide-based; G 5, QE 6. | Construct propagation or documented failure reporting for the gate. |

**Architectural Context: Library/Helper Functions vs. Higher-Level Code** — Work adopting nonthrowing library/helper contracts. Home `G`, corresponding heading. **Level 3.** D E12. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| E12 Document the nonthrowing failure mechanism in `.DESCRIPTION` and `.OUTPUTS` | Level 3 | Guide-based; G 3–5, Documented Non-Throwing Exception 3, QE 5. | Compose the actual status, output-state, warning or other defined mechanism. |

**Default Pattern: `Write-Debug` + `throw`** — M. Home `G`, corresponding heading. **Insufficient evidence.** D and Gaps E13.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| E13 Report a safe failure detail through Debug on the normal propagation path | Insufficient evidence; ceiling None established | Guide-based; G 3–16, QE 4. | A safe example is supplied. The complete sensitivity standard is unsettled, as in O6. |
| E14 Propagate original unexpected failures with bare `throw` outside documented exceptions | Level 2 | Guide-based; G 3–16, Architectural Context 5. | Identify the applicable path and use the prescribed form. |
| E15 Protect rethrow against interrupting diagnostics | Level 2 | Guide-based; G 3–16. | Recognize the interruption case and use the prescribed `try`/`finally` structure. |

**Rethrow Anti-Pattern** — M. Home `G`, corresponding heading. **Level 2.** D E16. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| E16 Avoid throwing strings or formatted strings when preserving the original failure | Level 2 | Guide-based; G 3–19, QE 7. | Distinguish rethrow from intentional documented translation. |

**Adding Context Before Rethrowing** — M. Home `G`, corresponding heading. **Level 3.** D E17. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| E17 Log needed context before rethrow through Debug | Level 3 | Guide-based; G 3–17. | Compose operation/type context and preserve the original exception path. |

**Wrapping Exceptions with `$PSCmdlet.ThrowTerminatingError()`** — M, advanced functions. Home `G`, corresponding heading. **Insufficient evidence.** D and Gaps E18.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| E18 Restrict wrapping to genuinely needed additional context | Insufficient evidence; ceiling None established | Guide-based; G 3, ¶“Note: The above wrapping pattern” 1. | No criterion establishes when the default pattern is insufficient. |
| E19 Construct a terminating error retaining the original as `InnerException` | Level 3 | Guide-based; G 3–28, QE 8. | Build the new exception and error record with relevant context and call the named method. |

**Documented Non-Throwing Exception** — M. Home `G`, corresponding heading. **Level 3.** D E21. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| E21 Communicate failure through the documented alternative mechanism | Level 3 | Guide-based; G 3, ¶“Wrapper with a documented conversion failure result” 1–63. | Implement the declared output, state, warning or other mechanism. |

The independent documentation obligation is E12.

**Cause-Specific Results in Non-Throwing Catches** — M. Home `G`, corresponding heading. **Insufficient evidence.** D and Gaps E27.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| E22 Base reported causes on the caught type or documented error identifier | Level 3 | Guide-based; G 3, QE 5. | Construct classification logic using the applicable operation's documented error distinctions. |
| E23 Match reported operation and item to the actual failure | Level 3 | Guide-based; G 3. | Preserve the correct failure context and isolate potentially confusable calls. |
| E25 Handle other failures truthfully under the contract, including permitted generic failures | Level 3 | Guide-based; G 5. | Construct the fallback mapping for unclassified failures. |
| E26 Preserve cause accuracy when Debug is disabled | Level 3 | Guide-based; G 7. | Separate classification from diagnostic execution. |
| E27 Supply useful, safe Debug information about handled failures | Insufficient evidence; ceiling None established | Guide-based; G 7, ¶“Compliant” 1–10. | Usefulness and the full sensitive-identifier boundary are unspecified. |

**Set-StrictMode Considerations for `finally` Blocks** — M. Home `G`, corresponding heading. **Level 2.** D E28. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| E28 Initialize variables assigned in `try` and referenced in `finally` before entering `try` | Level 2 | Guide-based; G 3–18, QE 9. | Trace the variable references and apply the prescribed initialization placement. |

**Set-StrictMode Placement** — M. Home `G`, Error Handling, the common enclosing unit of complementary standalone and dot-sourced placement rules. **Level 2.** D E29. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| E29 Place `Set-StrictMode -Version Latest` according to file consumption and block layout | Level 2 | Guide-based; G Set-StrictMode Placement for Standalone Scripts 3–8, Set-StrictMode Placement for Dot-Sourced Files 3–7, QE 10–13. | Classify standalone, bundled, dual-use and nonbundled dot-sourced files. Apply script-scope or function-scope placement and add `begin` where directed. The Modern checklist assigns these cases. |

These are treatments of the same placement property within covered work. The dual-use rule explicitly selects the dot-sourced treatment.

**Strict-mode placement in bundled or directly dot-sourced files** — V, bundled or nonbundled directly dot-sourced work. Home `G`, Set-StrictMode Placement for Dot-Sourced Files, bundled and directly sourced rules. **Insufficient evidence.** D and Gaps E29a.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| E29a Apply the stated strict-mode placement according to consumption | Insufficient evidence; ceiling None established | Guide-based. G, Set-StrictMode Placement for Dot-Sourced Files 3–7; QE 10–13. | The detailed rule assigns placement to these file uses. It supplies no compatible v1.0 method for applying the named command. The Modern-only checklist confirms E29 for Modern work. |

### File writeability and operating-system compatibility

**File Writeability Testing** — V, scripts writing output files. Home `G`, File Writeability Testing and Approaches, with the mandatory .NET method in Code Examples → .NET Approach. **Insufficient evidence.** D and Gaps W1.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| W1 Verify destination writeability before significant processing using the bundled .NET helper | Insufficient evidence; ceiling None established | Guide-based; G File Writeability Testing 3, Approaches 3–10, .NET Approach 3–12, Reference Implementation 3, QW 3–4. | The timing threshold is undefined. The full referenced implementation is unavailable, although its assignment and usage are explicit. |

**File Writeability Testing** — M, scripts writing output files. Same parent home and permitted approach branches. **Insufficient evidence.** D and Gaps W2–W3.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| W2 Perform create-then-delete preflight before significant processing | Insufficient evidence; ceiling None established | Guide-based; G File Writeability Testing 3, Approaches 3–10, try/catch Approach 3–13, QW 3, 5. | Both approaches are authorized. The guide leaves the significant-processing boundary unspecified. |
| W3 Prefer the prescribed approach for critical/unattended or simple/minimal utilities | Insufficient evidence; ceiling None established | Guide-based; G Approaches 10. | Mission-critical and simple cases lack a deciding standard when the characteristics overlap. |

**Writeability probe overwrite protection** — Scripts using file writeability probes. Home `G`, try/catch Approach, warning applicable to probes. **Level 2.** D W4. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| W4 Avoid create-or-overwrite APIs unless the probe filename is guaranteed unique | Level 2 | Guide-based; G try/catch Approach ¶“Warning” 1. | Identify overwrite semantics and whether uniqueness is established. |

**Operating System Compatibility Checks** — Platform-specific scripts/functions. Home `G`, corresponding heading. **Level 3.** D S1. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| S1 Implement early OS checks before platform-specific work | Level 3 | Guide-based; G 3, QS 3. | Construct a guard for the supported platforms and prevent unsupported execution. |

**PowerShell Core 6.0+ OS Detection** — Platform-specific work targeting Core 6.0+ only. Home `G`, corresponding heading. **Level 2.** D S2. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| S2 Use the built-in OS variables | Level 2 | Guide-based; G 3–10, QS 4. | Select the listed variable for the allowed platform. |

**Cross-Version OS Detection** — Platform-specific scripts supporting versions older than 6.0. Home `G`, corresponding heading. **Level 2.** D S3. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| S3 Use the applicable `PowerShell_Resources` detection function | Level 2 | Guide-based; G 3–17, QS 5. | Select and call the named function for the target OS. The guide supplies its role and usage. |

**Error Handling for Wrong OS** — Platform-specific scripts/functions. Home `G`, corresponding heading. **Insufficient evidence.** D and Gaps S5.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| S4 Follow the script's existing error-handling pattern for a wrong OS | Level 3 | Guide-based; G 3, QS 6. | Identify the existing error channel and construct its corresponding failure path. |
| S5 Clearly identify the required operating systems in the error | Insufficient evidence; ceiling None established | Guide-based; G 3. | Required subject matter is stated, but the additional clarity criterion is undefined. |

### Language interop, versioning and .NET

**Conditional .NET Feature Usage: Progressive Enhancement** — A. Home `G`, corresponding heading. **Level 2.** D I1. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| I1 Guard version-dependent .NET features, including the illustrated numeric fallback | Level 2 | Guide-based; G 3–18, .NET Interop Patterns 3–6, .NET Type Usage Summary 3–10. | Identify the actual version and apply the stated availability mapping for `BigInteger`, `double` and safe integer types. |

**.NET Interop Patterns: Safe and Documented** — A. Home `G`, corresponding heading. **Level 3.** D I3, I6–I7. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| I3 Report an allowed `ArrayList` fallback through Debug | Level 3 | Guide-based; G 8. | Compose a diagnostic identifying the fallback. |
| I6 Accumulate required in-memory collections using generic lists and `Add`/`AddRange` | Level 3 | Guide-based; Same paragraph, lines 1–15. | Restructure the accumulation loop and construct the typed collection. |
| I7 Convert to arrays only at actual array boundaries | Level 3 | Guide-based; Same paragraph, lines 1–15. | Reorganize the retained collection and its downstream conversion point. |

**String Comparison for Keys and Identity** — A. Home `G`, corresponding heading. **Level 3.** D I8, I11. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| I8 Implement explicit identity, deduplication or lookup comparison when results depend on it | Level 3 | Guide-based; G 3–13, QI 6. | Construct comparison behavior for the consumer contract and supported runtime, preserving intended case-insensitive configuration and splatting exemptions. |
| I11 Verify the comparison behavior on each supported target | Level 3 | Guide-based; G 3–11. | Construct target-specific verification that respects supported modes and API behavior. |

**Ordering Distinct String Keys** — A. Home `G`, corresponding heading. **Level 3.** D I12–I14. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| I12 State the comparison contract for sorted keys | Level 3 | Guide-based; G 3. | Describe the consumer's actual ordering requirement. |
| I13 Implement a total order consistent with consumer comparison | Level 3 | Guide-based; G 3–7, QI 7. | Construct the ordinal or linguistic ordering mechanism for the target. |
| I14 Resolve primary-comparison ties deterministically for distinct keys | Level 3 | Guide-based; G 3–7, QI 7. | Compose a tie-breaker preserving the required primary ordering. |

### Output formatting and streams

**Stream Usage: Clear Mapping** — A. Home `G`, corresponding heading. **Level 2.** D O1. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| O1 Prohibit `Write-Host` | Level 2 | Guide-based; G 3–7, Positional Parameter Support ¶“This exception does not cover” 1. | Identify and avoid the prohibited command. |

**Single success-stream type** — V. Same home. **Level 2.** D O2. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| O2 Exclude mixed object types on the success stream | Level 2 | Guide-based; G 9. | Identify success-stream emissions and classify their types. |

**Choosing Between Warning and Debug Streams** — A. Home `G`, corresponding heading. **Level 2.** D O3. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| O3 Route nonhalting user-facing anomalies to Warning and internal diagnostic details to Debug | Level 2 | Guide-based; G 3–6, QO 6. | Classify the intended audience and purpose of each message. |

**Suppression of Method Output** — A. Home `G`, corresponding heading. **Level 2.** D O4. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| O4 Suppress incidental returning .NET method output with `[void](...)` | Level 2 | Guide-based; G 3–11, QO 7. | Identify pipeline-polluting method output and apply the required cast instead of `Out-Null`. |

**Sensitive Data in Verbose and Debug Streams** — A. Home `G`, corresponding heading. **Insufficient evidence.** D and Gaps O5–O7, O11.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| O5 Exclude raw PII, credentials, secrets, tokens and other sensitive identifiers from diagnostics | Insufficient evidence; ceiling None established | Guide-based; G 3–11, QO 8. | The enumerated categories help, but the additional sensitive-identifier boundary is unspecified. |
| O6 Check all displayed path components and withhold revealing paths | Insufficient evidence; ceiling None established | Guide-based; G ¶“Code” concerning file-path components 1–3. | The required sensitivity classification remains open, including parts exposed after shortening. |
| O7 Use verified nonsensitive labels, metadata, redaction or generic operation messages | Insufficient evidence; ceiling None established | Guide-based; G ¶“For routine messages” 1. | Suitability and verification of nonsensitive alternatives lack a governing standard. |
| O9 Preserve operation results and error classification during redaction | Level 3 | Guide-based; Same paragraph, line 1. | Design independent diagnostic construction that leaves behavior unchanged. |
| O10 Prevent omitted values from resurfacing through records, commands or their properties | Level 3 | Guide-based; Same paragraph, line 1. | Construct diagnostic representations that exclude omitted values throughout. |
| O11 Apply independently required terminal or host-control escaping | Insufficient evidence; ceiling None established | Guide-based; Same paragraph, line 1. | Outside covered analyzer syntax, the applicable terminal or host escaping requirements are unknown. |

**Performance-Sensitive Verbose/Debug in Hot Paths** — M. Home `G`, corresponding heading. **Level 2.** D O12. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| O12 Guard formatted hot-path diagnostics behind matching preference checks | Level 2 | Guide-based; G 3–23, QO 9. | Identify per-record or tight-loop formatting and apply the supplied preference conditions. |

The separate streaming, status-code and reference-output sections support F41, F12–F14 and F15–F16 respectively. They do not establish duplicate collection or return-contract tasks.

### Pester adoption, setup and test organization

**Testing with Pester — new functions** — Projects requiring testability. Home `G`, Testing (Quick Reference), which states the new-function assignment. **Level 3.** D T1. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| T1 Supply corresponding Pester tests for new functions | Level 3 | Guide-based; G QT 4, Testing with Pester 3. | Construct tests of the new function's contract using the applicable testing requirements. |

**Test File Naming and Location** — T. Home `G`, corresponding heading. **Level 2.** D T2–T4. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| T2 Use the `*.Tests.ps1` suffix | Level 2 | Guide-based; G 3, QT 5. | Identify test files and apply the suffix. |
| T3 Locate tests in the repository-root `tests/` directory | Level 2 | Guide-based; G 4. | Identify the root and target directory. |
| T4 Create one test file per function or script | Level 2 | Guide-based; G 5. | Identify subjects and apply the prescribed file allocation. |

**Pester installation and release verification** — T, preparing to run tests. Homes `G`, Testing with Pester, Pester 6.3.0 Syntax and Host Requirements and Running Pester Tests. Combined by the required installation → identity verification → test-execution sequence. **Insufficient evidence.** D and Gaps T17.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| T16 Install stable Pester 6.3.0 using the prescribed ordinary or transition-specific command | Level 2 | Guide-based; G Testing with Pester 3, Pester 6.3.0 Syntax 17. | Identify the affected Windows transition case and execute the corresponding supplied installation form. |
| T17 Limit the publisher-check exception to the documented certificate transition | Insufficient evidence; ceiling None established | Guide-based; G Pester 6.3.0 Syntax 17. | The external transition identification procedure is absent. An arbitrary certificate failure cannot be treated as that case. |
| T18 Preserve the built-in module and machine-wide execution policy | Level 2 | Guide-based; Same heading 17. | Identify the prohibited changes during installation. |
| T19 Verify installed and loaded stable Pester 6.3.0 identities | Level 1 | Guide-based. G, Running Pester Tests, preflight; Pester 6.3.0 Syntax, release identity. | Run the supplied checks and conditional manifest import. |
| T20 Reject missing, wrong, prerelease, unloadable or unverified copies before tests | Level 1 | Guide-based. G, Running Pester Tests, preflight. | The same script supplies the refusal and checks GUID and module location. |

T19 and T20 identify independently required identity and rejection properties. Running the preflight is their shared method. There is no additional universal obligation to run every test solely because the guide illustrates `Invoke-Pester`.

**Pester 6.3.0 Syntax and Host Requirements** — T. Home `G`, corresponding heading. **Insufficient evidence.** D and Gaps T9 and T14.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| T5 Use Pester 6.3.0 syntax and exclude legacy assertion patterns | Level 2 | Guide-based; `G`, Pester 6.3.0 Syntax and Host Requirements | recognize supported blocks and replace legacy forms. |
| T6 Use a specified test-host configuration | Level 2 | Guide-based; G, Pester 6.3.0 Syntax and Host Requirements | verify PowerShell and framework versions against stated limits. |
| T7 Preserve the tested script's declared runtime target | Level 2 | Guide-based; G, Pester 6.3.0 Syntax and Host Requirements | distinguish host from production target. |
| T8 Put discovery data in `BeforeDiscovery` and avoid interfile discovery-state dependencies | Level 3 | Guide-based; G, Pester 6.3.0 Syntax and Host Requirements | reorganize discovery and runtime data ownership. |
| T9 Use `AllowNullOrEmptyForEach` only for justified intentional empty cases | Insufficient evidence; ceiling None established | Guide-based; G, Pester 6.3.0 Syntax and Host Requirements | intention is identifiable, but the justification standard is absent. |
| T10 Replace removed Pending results with intended Skip or Inconclusive | Level 2 | Guide-based; G, Pester 6.3.0 Syntax and Host Requirements | identify intended result and use its supported replacement. |
| T11 Escape literal test-name delimiters according to the selected form | Level 2 | Guide-based; G, Pester 6.3.0 Syntax and Host Requirements | retrieve the fixed syntax. |
| T12 Merge duplicate setup/teardown blocks unless ordering is deliberate | Level 3 | Guide-based; G, Pester 6.3.0 Syntax and Host Requirements | preserve registration and reverse teardown behavior. |
| T13 Verify ordering of deliberately retained duplicate blocks | Level 3 | Guide-based; G, Pester 6.3.0 Syntax and Host Requirements | construct ordering verification. |
| T14 Use `BeforeEach` sparingly | Insufficient evidence; ceiling None established | Guide-based; G, Pester 6.3.0 Syntax and Host Requirements | frequency and necessity criteria are undefined. |
| T15 Put dot-sourcing in `BeforeAll` rather than top-level discovery | Level 2 | Guide-based; G, Pester 6.3.0 Syntax and Host Requirements | recognize discovery-phase positions and relocate setup. |
| T15a Explain `#pester:no-inherit` in qualifying examples | Level 3 | Guide-based. G, Pester 6.3.0 Syntax and Host Requirements, inheritance paragraph. | Recognize examples that use inheritance and write the explanation. |

**Test File Dot-Sourcing Pattern** — T. Home `G`, corresponding heading. **Level 2.** D T21–T23. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| T21 Resolve the parent and build source paths using the two-step `Split-Path`/`Join-Path` method | Level 2 | Guide-based; G 3–10, QT 12. | Identify layout and substitute source components in the supplied form. |
| T22 Avoid multisegment `Join-Path` in tests | Level 2 | Guide-based; G 14, QT 12. | Recognize the prohibited command form. |
| T23 Avoid script-root-anchored `..` forms in tests | Level 2 | Guide-based; G 15. | Identify the prohibited test-specific path form. |

**Module Identity in Tests** — T, module tests. Home `G`, corresponding heading. **Insufficient evidence.** D and Gaps T34.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| T24 State the targeted source, build or installed artifact | Level 3 | Guide-based; G 3. | Describe the suite's actual artifact identity. |
| T25 Establish expected identity independently and import by explicit path | Level 3 | Guide-based; G 3, QT 13. | Construct independent layout-derived expectations and the prescribed import path. |
| T26 Verify returned module base and file using normalized absolute paths | Level 3 | Guide-based; G 3, 11. | Build verification accounting for fixture case semantics and permitted links. |
| T27 Validate manifest candidate before import and check declared root | Level 3 | Guide-based; G 5. | Compare candidate and expected manifest and verify the root against the layout. |
| T28 Verify loaded root file, GUID and version | Level 3 | Guide-based; G 5. | Construct identity assertions against expected artifact metadata. |
| T30 Limit reusable-session cleanup to owned conflicts and repeat identity checks | Level 3 | Guide-based; G 7. | Design state-aware cleanup preserving unrelated modules and caller state. |
| T31 Refuse uncontrolled conflicts or uncertain type identity | Level 3 | Guide-based; G 7. | Implement refusal and obtain a fresh process when definitions differ. |
| T32 Prevent named internal scope from selecting another module | Level 3 | Guide-based; G 9, QT 13. | Establish exactly one compatible intended module, including nested root resolution. |
| T34 Restrict internal scope to justified private checks | Insufficient evidence; ceiling None established | Guide-based; G 9. | The justification standard is absent. |
| T35 Retain exported-behavior tests | Level 3 | Guide-based; G 9. | Construct checks of the public behavior alongside private checks. |
| T36 Verify exported-command ownership where called and preserve or recheck module state | Level 3 | Guide-based; G 9. | Design call-site identity checks and prevent setup/use divergence. |

**Test Structure: Arrange-Act-Assert** — T. Home `G`, corresponding heading. **Level 3.** D T37–T38. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| T37 Organize each case into setup, execution and outcome assertions | Level 3 | Guide-based; G 3–7, QT 7. | Construct the test's data, action and expected-result checks. |
| T38 Limit each `It` to one specific behavior | Level 3 | Guide-based; G 9. | Partition the tested contract into individual behavioral cases. |

### Test semantics and deliberate changes

**Behavioral and Structural Assertions** — T. Home `G`, corresponding heading. **Insufficient evidence.** D and Gaps T42.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| T40 Verify observable results, errors, streams, state changes, public shape and required interactions | Level 3 | Guide-based; G 3, QT 3. | Design assertions against the actual observable contract. |
| T41 Accept correct changes to private implementation | Level 3 | Guide-based; G 3, QT 3. | Construct stable assertions independent of private names, layouts and algorithms. |
| T42 Restrict structural inspection to behavior that cannot reliably or practically be checked otherwise | Insufficient evidence; ceiling None established | Guide-based; G 5, QT 3. | Reliability and practicality of alternative observations are unsettled. |
| T43 Explain what an internal observation proves and why it is needed | Level 3 | Guide-based; G 5, QT 3. | Compose the two required explanation elements. |
| T44 Retain a separate relevant behavioral check | Level 3 | Guide-based; G 5. | Construct an independent behavioral test for the requirement. |
| T45 Test the required structural property while accepting alternative valid implementations | Level 3 | Guide-based; G 5. | Design an observation insensitive to unrelated implementation details. |
| T46 Establish subject, property and getter existence before accepting an empty observation | Level 3 | Guide-based; G 7. | Construct precondition assertions for the inspected object. |
| T47 State the depth and kinds of captures inspected | Level 3 | Guide-based; G 7. | Describe actual inspection scope and avoid claims beyond it. |

**Focused Pester Examples — retained-capture observations** — T, use or adaptation of the specified capture-observation fixture. Home `G`, Focused Pester Examples. **Insufficient evidence.** D and Gaps T51.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| T48 Establish the two distinct input objects and independently check the owned getter result | Level 3 | Guide-based; G 3–14. | Construct the fixture and verify the documented order with count guards. |
| T49 Establish getter/module provenance before comparing capture identities | Level 3 | Guide-based; G ¶“In a separate test” 1–34. | Determine which observation applies and implement the reference comparisons. |
| T51 Supply separate observations for other retention paths and justified alternative getter shapes | Insufficient evidence; ceiling None established | Guide-based; Same paragraph, line 1. | The required justification for an alternative observation is unsettled. |
| T52 Keep demonstrations deterministic without forced collection or universal failure claims | Level 3 | Guide-based; Same paragraph, line 1. | Construct stable fixture-based observations and bound the claims to those observations. |

These tasks are limited to the expressly directed fixture work. The illustrative getter implementation does not create a general requirement to test every closure with that fixture.

**Defensive Assertions Before Iteration and Indexing** — T. Home `G`, corresponding heading. **Level 2.** D T53–T56. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| T53 Assert nonemptiness before iterating returned collections | Level 2 | Guide-based; G 3–5, QT 14. | Identify returned collections and insert the prescribed guard. |
| T54 Assert exact or sufficient minimum count before indexing | Level 2 | Guide-based; G 7, QT 15. | Identify the count contract and highest accessed index. |
| T55 Assert nested-property nonemptiness before inner indexing | Level 2 | Guide-based; G 9. | Recognize nested access and apply the specified assertion. |
| T56 Order outer guards, nested guards, type checks and behavioral assertions | Level 2 | Guide-based; G 11–15. | Classify assertions and put them in the stated order. |

**Checking Tests Against Deliberate Changes** — T, bug-fix or outside-input tests. Home `G`, corresponding heading, with ordered baseline, mutation and reassessment steps. **Insufficient evidence.** D and Gaps T60, T64, T68.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| T60 Make isolated, one-at-a-time contract-relevant mistakes and rerun tests | Insufficient evidence; ceiling None established | Guide-based; G 5, QT 16. | The guide supplies example mutations but no sufficient standard for the required selection of relevant mistakes. |
| T61 Include an actual chained end-to-end call where the fix affects one | Level 3 | Guide-based; G 5. | Construct a call covering the affected chain. |
| T62 Obtain at least one test failure for each behavior-breaking change | Level 3 | Guide-based; G 7. | Construct distinguishing test coverage for the broken behavior. |
| T63 Add a distinguishing test or explain preservation of the contract when detection fails | Level 3 | Guide-based; G 7. | Establish the effect and construct the appropriate test or contract explanation. |
| T64 Exercise meaningful correct alternatives and establish that relevant tests still pass | Insufficient evidence; ceiling None established | Guide-based; G 7, QT 16. | Meaningfulness and available alternative coverage are unsettled. |
| T68 Review removal candidates against contractual coverage and retain protected cases with a short reason | Insufficient evidence; ceiling None established | Guide-based; G 9, QT 16. | The review dimensions are stated, but adequate distinct protection and the required brevity standard remain unsettled. |
| T69 Remove eligible cases individually and rerun detection and correct-alternative checks | Level 3 | Guide-based; G 9. | Preserve the detection matrix and correct behaviors using repeated isolated verification. |
| T70 Review copied parameterized test data against the new coverage requirement | Level 3 | Guide-based; G 9. | Establish cases required by the receiving test and revise the copied list accordingly. |

**Testing whether input executes** — T, tests of input execution. Home `G`, Checking Tests Against Deliberate Changes. **Level 3.** D T71–T73. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| T71 Assert an independent execution marker before dependent value comparisons | Level 3 | Guide-based; G 11. | Construct an independent observation and appropriately order the assertions. |
| T72 Establish the marker's required preconditions and restore prior state even on failure | Level 3 | Guide-based; G 11–13. | Design ownership and guaranteed cleanup for the test environment. |
| T73 Preserve applicable collection and property guards | Level 3 | Guide-based; G 11, Defensive Assertions Before Iteration and Indexing 3–15. | Integrate the marker test with the guarded observations. |

**Pester execution-marker fixture instructions** — T, readers who run or adapt the supplied fragment. Home `G`, Checking Tests Against Deliberate Changes, execution-marker example. **Level 3.** D U3b. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| U3b When adapting the fragment to existing session state, preserve and restore that state | Level 3 | Guide-based; G, Checking Tests Against Deliberate Changes, execution-marker example. | Design state preservation and restoration for the existing marker, including failure paths; this is conditional on adapting the example and does not duplicate T72. |

**Asserting Successful Execution With Should -Not -Throw** — T. Home `G`, corresponding heading. **Level 3.** D T75. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| T75 Make specific expected-failure assertions reject both missing and different exceptions | Level 3 | Guide-based; G 5. | Compose positive exception criteria and the corresponding assertion. |

**Testing Return Code Conventions — integer contracts** — T, testing integer-status functions/scripts. Homes `G`, Testing Return Code Conventions and Functions Returning Integer Status Codes. Combined by the specified status coverage and reference-state outcomes of the tested contract. **Level 3.** D T79–T83. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| T79 Verify full success | Level 3 | Guide-based; G Functions Returning Integer Status Codes 3–8, QT 8. | Construct a successful input and assert the documented 0 result. |
| T80 Verify applicable partial success and all documented codes | Level 3 | Guide-based; Same heading 3–9, QT 8. | Construct inputs for documented partial outcomes. The checklist's all-code requirement remains in force alongside the minimum. |
| T81 Verify complete failure | Level 3 | Guide-based; Same heading 3–9. | Construct a failure input and assert −1. |
| T82 Verify successful reference-output population | Level 3 | Guide-based; Same heading 11–14. | Establish expected successful reference contents and assert them. |
| T83 Verify failed reference-output state | Level 3 | Guide-based; Same heading 11–14. | Establish and assert the documented failure-state behavior. |

**Structured output contract tests** — T, functions/scripts returning structured data. Home `G`, Testing Return Code Conventions. **Level 3.** D T84. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| T84 Verify structured output contracts, including applicable null-return edges | Level 3 | Guide-based; G 5. | Compose tests for the documented outputs and edge behavior. |

**Boolean `Test-*` contracts** — T. Home `G`, Testing (Quick Reference), supported by `Test-*` Functions Returning Boolean. **Insufficient evidence.** D and Gaps T85.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| T85 Test both `$true` and `$false` cases for `Test-*` functions | Insufficient evidence; ceiling None established | Guide-based; G QT 9, `Test-*` Functions Returning Boolean 3–6, Return Semantics 11–19. | The checklist is unqualified. The detailed requirement addresses Boolean-returning functions, while the guide also permits or requires integer-returning `Test-*` functions. No compatible treatment is established for the latter. |

This is a settled checklist assignment with an incompatible result for some elements. It does not establish a choice of mutually exclusive testing policies.

**Testing Property Names on PSCustomObject** — T. Home `G`, corresponding heading. **Insufficient evidence.** D and Gaps T87.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| T86 Assert property-name sets without relying on declaration order | Level 2 | Guide-based; G 3–23, QT 10, Behavioral and Structural Assertions 3. | Identify property-name assertions and apply per-property containment or matching sorted forms. |
| T87 Prefer per-property containment for small property counts | Insufficient evidence; ceiling None established | Guide-based; G ¶“Per-property containment” 1–7. | “Small” has no threshold. |
| T88 Sort expected names when using sorted-array comparisons | Level 2 | Guide-based; G ¶“Sorted array comparison” 1–6. | Identify the chosen comparison form and order the expected array accordingly. |

**Testing Strongly-Typed Array Properties** — T. Home `G`, corresponding heading. **Level 2.** D T89–T92. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| T89 Establish nonemptiness before `.Count`-based assertions | Level 2 | Guide-based; G 3–5, QT 11. | Recognize the returned property and apply the guard. |
| T90 Assert the exact explicit array type using `-is` and `Should -BeTrue`, excluding object-array fallback | Level 2 | Guide-based; G 7–13, QT 11. | Identify the production cast and apply the specified type form. |
| T91 Avoid piped `Should -BeOfType` for array type checks | Level 2 | Guide-based; G 15. | Recognize the prohibited form. |
| T92 Order property-name, nonempty and strong-type assertions | Level 2 | Guide-based; G 17. | Apply the prescribed sequence when combined. |

### Mocking external dependencies

**Mocking External Dependencies** — T. Home `G`, corresponding heading. **Level 3.** D T93, T95, T99. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| T93 Isolate external commands and cmdlets with Pester `Mock` | Level 3 | Guide-based; G 3, ¶“Mocking Guidelines” 1–3. | Design replacement command behavior for the relevant contract. |
| T95 Verify chosen invocations through supported `Should` assertions | Level 3 | Guide-based; G ¶“Mocking Guidelines” 5, QT 18. | Construct invocation conditions, filters and scopes using the permitted forms. |
| T99 Supply intentional default fallback behavior and cache real commands before invoking them | Level 3 | Guide-based; Same paragraph, line 7, ¶“Unmatched call” 1–29. | Design filtered and default mock behavior and preserve the intended original invocation. |

**Asserting Query and Command Strings Sent to Mocks** — T, external-system strings supplied to mocked commands. Home `G`, corresponding heading. **Level 3.** D T100–T104, T107. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| T100 Test the emitted string's actual contract | Level 3 | Guide-based; G 3–5, QT 20. | Construct assertions covering the expected command/query/request structure. |
| T101 Cover each code path changing the emitted structure | Level 3 | Guide-based; G 5. | Construct branch-specific inputs and expectations. |
| T102 Include a positive structural assertion | Level 3 | Guide-based; G 7, QT 20. | Express the required element as a testable positive condition. |
| T103 Assert absence of known-invalid constructs implicated in defects | Level 3 | Guide-based; G 7. | Construct the targeted regression assertion. |
| T104 Target structure and tolerate insignificant whitespace | Level 3 | Guide-based; G 9. | Construct patterns for the external language's structural contract. |
| T107 Use complete capture or matched total/valid-call counts | Level 3 | Guide-based; G 11, ¶“Compliant: capture” 1–25, ¶“Compliant: assert total” 1–8. | Construct an assertion scheme covering every emission. Use capture where individual diagnostics are needed. |

### PSScriptAnalyzer integration and Pester CI

**PSScriptAnalyzer CI Diagnostic Output — native commands** — P, CI emitting native diagnostics. Home `G`, PSScriptAnalyzer CI Diagnostic Output. **Level 3.** D A2. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| A2 Format and escape dynamic command values for the host | Level 3 | Guide-based; G 5. | Construct compliant diagnostic serialization using the host syntax. |

**PSScriptAnalyzer CI Diagnostic Output — plain CI logs** — P, CI writing plain diagnostics. Same home. **Level 3.** D A7–A8. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| A7 Preserve the diagnostic record, access path, severity and exit behavior | Level 3 | Guide-based; G 7. | Separate display transformations from preserved operational data. |
| A8 Make plain CI fallback obey the plain requirements for both named hosts | Level 3 | Guide-based; G 7–9. | Construct a shared safe fallback path. |

**PSScriptAnalyzer diagnostic mode selection** — P. Same home. **Level 2.** D A9–A10. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| A9 Prefer plain output for host-neutral, local and interactive operation | Level 2 | Guide-based; G 9, QT 22. | Identify the run context and whether a host is explicitly known. |
| A10 Fall back to plain output and suppress native commands for uncertain host detection | Level 2 | Guide-based; G 9, QT 22. | Apply the missing, ambiguous or contradictory detection branches. |

**PSScriptAnalyzer Severity Filters and Parse Errors — CI gates** — P, severity-filtered CI gates. Home `G`, corresponding heading. **Level 3.** D A12–A13. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| A12 Test committed settings for omitted `ParseError` | Level 3 | Guide-based; G 6. | Construct a settings-reading test with the stated failure criterion. |
| A13 Establish the actual gate failure signals | Level 3 | Guide-based; G 8, ¶“The repository” concerning rule severity 1. | Trace diagnostic and independent failure mechanisms and verify the effective gate. |

**PSScriptAnalyzer settings-file consistency** — P, analyzer settings files. Same home. **Level 3.** D A15. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| A15 Test committed rule severities with `Get-ScriptAnalyzerRule` | Level 3 | Guide-based; G ¶“Settings cannot change” 4. | Construct a settings test comparing every configured severity with the filter. |

The rule and test requirements come directly from the guide. Inspecting metadata and gate behavior is assigned. No general obligation to repair every PSScriptAnalyzer diagnostic is inferred.

**Running Pester Tests — owned CI discovery and execution** — T, CI. Home `G`, Running Pester Tests. The requirements form an ordered workflow using the discovered file list as an input to execution. **Level 3.** D C1–C3, C5, C7–C12, C14. Gaps none.

For this skill, **CI paragraph** means the paragraph beginning “CI discovery” in `G`, Running Pester Tests. Lines 1, 3, 5 and 7 are the successive prose paragraphs before the compliant YAML example.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| C1 Restrict discovery and execution to the owned test tree or documented root | Level 3 | Guide-based; G CI paragraph 1, QT 25. | Construct discovery that prevents repository-root and unowned-tree collection. |
| C2 Provide one editable relative subdirectory root and validate its components | Level 3 | Guide-based; G CI paragraph 1–3. | Build validation against the trusted checkout before discovery. |
| C3 Discover one explicit list of owned test files, including hidden files | Level 3 | Guide-based; G CI paragraph 1–3, QT 26. | Implement the controlled traversal and retain the file identities. |
| C5 Exclude dependency, version-control and other unowned directories before descent | Level 3 | Guide-based; G CI paragraph 3. | Construct exact segment exclusions with the stated platform comparison. |
| C7 Confirm provider-reported root absence through filesystem attributes | Level 3 | Guide-based; G CI paragraph 3. | Implement the independent absence check and distinguish failure from absence. |
| C8 Require ordinary directories and regular test files | Level 3 | Guide-based; G CI paragraph 3. | Construct classification and refuse reparse directories and unsupported or unknown test-entry types. |
| C9 Use the same discovered list for skip decisions and execution | Level 3 | Guide-based; G CI paragraph 1–3, QT 26. | Maintain single-discovery data flow through both stages. |
| C10 Create one file-backed `Run.Container` entry per original `FileInfo` | Level 3 | Guide-based; G CI paragraph 1, QT 26. | Construct containers preserving original location and identity. |
| C11 Permit skips only for verified absent roots or empty owned lists | Level 3 | Guide-based; G CI paragraph 3, QT 26. | Implement conditional termination after validation and discovery. |
| C12 Fail invalid roots, read, classification, enumeration, discovery and test failures | Level 3 | Guide-based; G CI paragraph 3. | Construct comprehensive terminating-error handling and a supported nonzero exit route. |
| C14 Execute the intended containers without another discovery pass | Level 3 | Guide-based; G CI paragraph 1–5. | Integrate configuration and invocation against the single owned list. |

The example's particular directory-length limits, environment-variable names and exact workflow presentation are not additional general obligations.

**NUnitXml results** — T, work using the specified NUnitXml reporting surface. Home `G`, Running Pester Tests, final prose paragraph. **Level 3.** D C16. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| C15 Preserve supported `NUnitXml` test-result output when used | Level 2 | Guide-based; G, Running Pester Tests, final prose paragraph and compliant configuration. | Identify and retain the supported report format. |
| C16 Count cases inside nested NUnit suites | Level 3 | Guide-based; G, Running Pester Tests, final prose paragraph. | Construct report traversal that includes nested cases. |

**Pester coverage configuration** — T, work using coverage paths or coverage examples. Home `G`, Running Pester Tests. **Insufficient evidence.** D and Gaps C18.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| C17 Set `Run.RepoRoot` when coverage paths depend on it | Level 2 | Guide-based; G CI paragraph 7. | Recognize the dependency and select the intended repository root. |
| C18 Preserve supported coverage output formats used by coverage examples | Insufficient evidence; ceiling None established | Guide-based; G CI paragraph 7. | The supplied text does not identify which coverage examples and formats govern. |

**Interactive Pester execution** — T, interactive examples. Home `G`, Running Pester Tests. **Level 2.** D C19. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| C19 Avoid terminating the user's shell to report test failure | Level 2 | Guide-based; G CI paragraph 3. | Identify interactive operation and exclude shell-ending failure mechanisms. |

### Performance, security and other requirements

**Captured State in Long-Lived Closures** — M. Home `G`, corresponding heading. **Insufficient evidence.** D and Gaps P3.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| P1 Construct outliving closures in a narrow child scope containing only needed application state | Level 3 | Guide-based; G 3, QF 33. | Determine required state and isolate capture formation. |
| P2 Supply captured values through local variables or child-scope parameters | Level 3 | Guide-based; G 3. | Construct the child-scope state transfer. |
| P3 Avoid per-item closures for large collections when a suitable shared alternative preserves behavior and lifetime | Insufficient evidence; ceiling None established | Guide-based; G 5, QF 33. | The threshold for a large collection is undefined. |
| P4 Prevent sharing mutable capture when individual items need independent state | Level 3 | Guide-based; G 5, QF 34. | Construct independent state ownership and capture. |

**Prefer `-LiteralPath` Over `-Path` for Concrete Paths** — A. Home `G`, corresponding heading. **Level 3.** D P10, P13. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| P10 Validate or reject untrusted literal wildcard characters, or use a literal .NET creation method | Level 3 | Guide-based; G 11. | Construct input validation or literal-safe creation for the operation. |
| P13 Resolve the escaped pattern and fail closed when skipped items could hide failure | Level 3 | Guide-based; G 15. | Construct the exact-one-intended-item check with `Resolve-Path -Path`. |

**Original external repository names** — U, original names from Git, enumeration or other external sources. Home `G`, Prefer `-LiteralPath` Over `-Path` for Concrete Paths. **Level 3.** D P15–P16. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| P15 Check original names before provider use and prevent provider reads of literal-backslash names | Level 3 | Guide-based; G 9, QN 20. | Construct validation before provider resolution and preserve rejected input. |
| P16 Report the actual unsafe name | Level 3 | Guide-based; G 9. | Construct reporting with original spelling. |

**Literal Non-Path Names** — A. Home `G`, corresponding heading. **Level 3.** D P18, P20, P25–P27. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| P18 Match individual non-path members literally while preserving contract comparison behavior | Level 3 | Guide-based; G 3, QI 8. | Construct a replacement lookup maintaining the required comparison semantics. |
| P20 Read named properties through expressions in affected `-Property` forms | Level 3 | Guide-based; G 5. | Construct literal expressions, avoiding wildcard escaping as a substitute. |
| P25 Preserve each retained expression's independent name through narrow child-scope capture | Level 3 | Guide-based; G 7, ¶“Compliant retained selectors” 1–18. | Build the retained selector and capture state. |
| P26 Replace literal `Get-Variable`, `Get-Command` and `-like` uses with fitting literal/equality mechanisms | Level 3 | Guide-based; G 9. | Construct replacement lookup or comparison preserving the contract. |
| P27 Verify pattern-only escaping against runtime, characters and intended comparison | Level 3 | Guide-based; G 9, QI 8. | Design verification, including backticks when possible, while retaining intentional patterns. |

**Symlink Targets and Repository Containment** — M, U, work deciding containment within a trusted directory. Home `G`, corresponding heading. **Level 3.** D P28–P31. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| P28 Inspect every lexical directory below the trusted root for `ReparsePoint` before relying on containment | Level 3 | Guide-based; G 3, QN 19. | Construct an ordered lexical walk independent of final-path normalization. |
| P29 Refuse linked descendants and fail closed on unreadable directories | Level 3 | Guide-based; G 3. | Implement refusal and failure behavior while preserving the root/ancestor exception. |
| P30 Obtain needed original link-target text before parent traversal, normalization or provider use | Level 3 | Guide-based; G 3, QN 19. | Construct capability-aware acquisition using `LinkTarget` where available and fail closed on missing data. |
| P31 Avoid relying exclusively on final-target resolution, string prefix or relative-path computation | Level 3 | Guide-based; G 3. | Establish containment using the required intermediate checks. |

**Link-target spellings before provider use** — M, U, paths derived from link targets. Same home. **Level 3.** D P32–P33. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| P32 Check the resolved path and raw target text of every link in the chain before provider use | Level 3 | Guide-based; G 7. | Construct chain-wide spelling verification. |
| P33 Fail closed on missing spellings or any literal backslash | Level 3 | Guide-based; G 7. | Implement rejection and prevent provider access to altered identities. |

**Validation and security directory walks** — Directory walks furnishing input to validation or security gates. Home `G`, Symlink Targets and Repository Containment, unqualified walk-failure paragraph. **Level 3.** D P34. Gaps none.

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| P34 Report or propagate enumeration and classification failures without falsely claiming completeness | Level 3 | Guide-based; G 5, QN 19. | Construct failure handling that preserves the walk's completeness guarantee. |

The detailed walk-failure paragraph has no platform or version tag. The narrower checklist item does not restrict the independent detailed statement.

## Unresolved Tasks and Task Sets

The following task sets are non-exhaustive. Their candidate groups are not published as stable skills when membership is not established as invariant under every remaining source-supported possibility.

### U3. Departure justification and Keywords membership

**Status:** Conditional candidate group; task-set ceiling **None established**. **Basis:** Guide-based, including incorporated RFC 2119 §§3–4. See `STYLE_GUIDE.md`, Keywords.

The guide requires justification for departures. Neither the guide nor the incorporated RFC specifies a written record, recipient or separate justification field. The requirement may be inherent in the departure decision or may require an independently assessable explanation.

| Established result or possible additional result | Outcome or status | Evidence and remaining contribution |
| --- | --- | --- |
| K1 Decide whether a positive recommendation warrants departure | Level 4 | `G`, Keywords 3–5 and RFC 2119 §3. Understand the implications and weigh situation-specific reasons without a supplied deciding threshold. |
| K2 Decide whether a discouraged practice warrants use | Level 4 | `G`, Keywords 3 and RFC 2119 §4. Weigh the implications and usefulness of the particular case. |
| K3 Supply a separately assessable justification for a departure | Insufficient evidence under that reading | `G`, Keywords 5. The justification content standard and any separate explanation requirement are not established. No written report is required by the cited text. |
| Justification inherent in the departure decision | No additional result | The situation-specific reason and weighing form part of deciding whether the departure is warranted. This does not establish a separate recording task. |

Under the integrated reading, the Keywords group has a conditional **Level 4** outcome from K1–K2. Under the separate-explanation reading, K3 adds an evidence gap, but the conditional group outcome remains **Level 4**. Because membership changes across the supported readings, publish no stable Keywords skill row. The Level 4 decision remains independently supported; no separate written-justification skill is established.

### Other placement considerations

The cited sources establish no closed set of competing repository precedence policies, prerequisite models or whole-guide workflows. Missing policy text supplies no additional task partition or bounded ceiling. The general-template/streaming tension, atomic/modern handling conflict, Boolean-test mismatch and undefined classifications remain evidence gaps in assigned tasks; they do not create freely selectable workflows.

## Interpretation Notes

| Level | Kind of contribution | What remains for the reader |
| --- | --- | --- |
| 1 | Execute specified operations | Carry out fully specified mechanical steps, including a choice among complete alternatives that sources declare equally acceptable. |
| 2 | Retrieve or apply rules | Locate or classify cases, retrieve or recall fixed facts, and apply stated rules. |
| 3 | Construct under fixed criteria | Produce a result whose form is open while sources settle its acceptance criteria. |
| 4 | Set or reconcile criteria | Decide an acceptance criterion only when current sources affirmatively delegate it. Missing or ambiguous criteria mean Insufficient evidence when they could change the result, acceptable-result set, or reader contribution; they never establish delegation. |

See the [level definitions](reader-skill-rating-scale.md#7-numeric-levels).

- **Insufficient evidence** means the sources cannot establish one level. A ceiling is the highest level still possible under that evidence. **Excluded** means the work is outside the assessed audience or assignment. An unused level is expected when no assigned task needs it. An unresolved task has uncertain applicability, home, or result boundaries. An assigned task with a settled home can still lack the criteria needed to rate it.
- **Skill rating:** Apply Section 8.3. A workflow/group case with no required member task, no affecting ordinary unresolved task, and no applicable supported placement or combination has no conditional outcome or evidence gap and is excluded from unconditional outcome comparison; do not apply derivation step 1 to it. If no required member exists but an affecting supported placement or combination can change the group, the case is not empty: report Insufficient evidence due to the unresolved placement and do not calculate M from an empty member set. When one or more required member tasks exist but none has a numeric level, rate that applicable skill outcome Insufficient evidence.

  Otherwise, let *M* be the highest numeric member-task level. For a member task with Insufficient evidence, its upper bound is its ceiling, if any. For affecting ordinary unresolved tasks, consider jointly compatible placements and transitive combinations under each reading. In each resulting group, take the highest task level or ceiling; the skill's upper bound is the highest across readings. An affecting task with no level or ceiling under a compatible reading, or a material scope contradiction or materially unknown scope under Section 4.2, gives no upper bound. If *M* is 4, rate the skill Level 4 and list every member task with Insufficient evidence and every affecting unresolved task as evidence gaps. If *M* is below 4, rate the skill Level *M* only when every member task without a numeric level and every affecting unresolved task has an upper bound no higher than *M*; otherwise rate it Insufficient evidence.

  For partition uncertainty, calculate conditional skill and candidate-group outcomes separately within each recorded complete partition. Within each partition, skip only empty workflow/group cases as defined in Section 8.3. If no required member exists but an affecting supported placement or combination can change the group, report Insufficient evidence due to that unresolved placement and do not calculate M from an empty member set. For conditional outcomes by workflow, use only task outcomes, ceilings, and supported placements from readings compatible with that workflow; preserve the cross-workflow Section 7.8 task outcome separately. Apply Section 8.3 steps 1–5 to each nonempty group/workflow case, including step 1 when required members exist but none is numeric. Then determine an unconditional skill outcome from the defined conditional results and every remaining applicable possibility under Section 6.3. Do not reapply those steps to task outcomes collapsed across partitions.

  Determine identity from established member tasks across those partitions; hypothetical ordinary unresolved placements affect outcomes under Section 8.3 but do not change published membership. Publish no skill row unless its name, home units, applicability, and complete established member-task set are established across every remaining task-partition possibility. For an established skill, publish a numeric level only when every remaining applicable possibility establishes the same outcome; otherwise publish Insufficient evidence, show supported outcomes by recorded partition, and state what remains unknown. List determining tasks and evidence gaps under Section 8.3.
- Ratings describe assigned work for the stated conditions. They do not measure a person's ability, seniority or worth, or predict task difficulty, effort, duration or risk. Equal levels can describe different tasks. Do not aggregate, average, rank or compare ratings across skills, profiles, repositories or domains.
