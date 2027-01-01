<!-- markdownlint-disable MD013 -->

# Reader Capability Rubric for Technical Style Guides

**Version:** 1.0.20270101.0

## Metadata

- **Status:** Active
- **Owner:** Repository Maintainers
- **Last Updated:** 2027-01-01
- **Scope:** Define the shared capability scale, evidence rules, task outcomes, and interpretation limits for reader profiles across technical style guide repositories.
- **Related:** [Reader skill profile](reader-skill-profile.md); [Create a language style guide repository](maintainers/create-language-style-guide.md).

## 1. Purpose and Scope

This rubric describes the **capability a typical reader is expected to supply** to complete work that a technical style guide assigns to its intended audience. It applies to guides for programming, configuration, markup, data formats, scripting, and other technical domains. Examples include PowerShell, Terraform, Markdown, JSON, Python, Bash, VBScript, C#, and domains not yet covered.

A rating states what remains for the reader after three things have done their part:

- the guide;
- the profile's permitted lookups and credited methods; and
- the profile's shared baseline.

**Expected capability, not observed proficiency.** The profile audience identifies whose work counts. A source-assigned task is evidence of the capability that audience is expected to supply. Its level describes the kind of capability the reader must exercise after the guide, permitted lookups, credited methods, and shared baseline provide their support. A skill level is derived from its member tasks under Section 8.3. Audience and prerequisite evidence set the scope and baseline; no survey or separate prerequisite statement is needed to count a task the guide assigns to that audience. The result is a normative capability threshold, not a measurement of typical readers.

A rating does not:

- rate any particular person;
- measure innate ability, intelligence, aptitude, experience, or total ability;
- show that tasks in different guides, domains, or skills are similar; or
- estimate difficulty, effort, time, size, frequency, or error risk.

**Shared meaning, local content.** Each level means the same kind of remaining contribution in every domain. Everything else is repository-specific, including tasks, skills, skill names, groupings, and ratings. Each repository derives them only from its own guide evidence.

There is no shared catalog of skill names or groupings. No attempt is made to align skills across languages or repositories.

Equal numbers do not mean equivalent tasks. Ratings are never aggregated, averaged, summed, ranked, or otherwise compared across skills, profiles, repositories, or domains.

This document defines a general construct. It contains no repository-specific skills or assessments.

## 2. Core Terms

### 2.1 Definitions

**Task.** The work that current sources assign to one audience to produce one independently required result (Section 6.1). This includes results that sources require only when the reader undertakes optional conduct. Every task requires some reader action. A requirement that is fulfilled entirely without reader action is not a task.

**Skill.** A group of tasks formed from source organization before any task is rated (Section 6.2). All tasks in a skill share the profile's audience and the same applicability conditions. A skill may contain one task. Its name and boundaries come from the guide being rated.

**Reader profile.** The published description of the contribution expected from one audience, for one guide, at one source revision (Section 10).

**Shared baseline.** The capability assumed for every member of the audience on every task in the profile. It consists of the minimal baseline (Section 4.4) plus any prerequisites that current sources establish for the whole audience. The baseline applies uniformly. It is never adjusted task by task.

**Remaining contribution.** For one task, the operations and decisions still required of the reader to produce the result. It is what remains after accounting for:

1. what the guide supplies, including normative examples, incorporated references, and reader workflow documents;
2. what permitted lookups and credited methods supply (Section 5); and
3. what the shared baseline covers (Section 4.4).

**Supporting terms:**

- **Applicability condition.** A circumstance of the reader's work as a whole under which sources say a task applies (Section 4.2). Examples are a project kind, deployment context, or optional feature in use. A file kind is applicability only when sources make it a condition on the task as a whole; otherwise, file kinds are elements to classify within the work.
- **Unit of work.** The object for which a source assigns a result, such as a whole change, a file, or an individual construct. Determine it from the source, not from a preferred rating (Section 4.2).
- **Home unit.** The most specific source unit that states a task's requirement (Section 6.2).
- **Mechanical operation.** An operation whose outcome is fixed by its literal inputs and its stated steps, and which selects no treatment of the work based on the work's properties (Section 7.2).
- **Permitted lookup.** A source that readers may consult while working (Sections 5.1 and 5.2).
- **Credited method.** A way of doing a task that current evidence establishes as available, permitted, and sufficient (Section 5.3).
- **Source evidence.** Current material in the guide's repository, or material that the guide authoritatively incorporates (Section 3).
- **Material.** A gap, uncertainty, or difference between readings is material when it could change the required result, the acceptable-result set, the highest kind of contribution required, or whether a task has the evidence needed for a numeric level (Sections 3.1 and 7.8). Differences only in routine operations, methods, or lookups within the same highest kind of contribution are not material; they are recorded as evidence.
- **Supported reading.** One of several source-supported resolutions of a matter that affects a task. Examples are audience interpretations, scope readings, and allowed workflows (Section 7.8). Whether a set of readings is exhaustive and bounded for a ceiling is decided under Section 8.2.
- **Unresolved task.** A source-supported task that cannot yet be placed in a skill because its applicability, home unit, or task partition is unsettled under the conditions in Section 6.3. A missing classification or acceptance criterion alone never makes a task unresolved.
- **Evidence-supported ceiling.** The highest level that current evidence allows for a task with Insufficient evidence (Section 8.2).
- **Working record.** The rater's unpublished notes (Section 9).

### 2.2 Relation

```text
Reader profile (one audience, one guide, one source revision)
 ├── Audience + source-supported audience interpretations
 ├── Applicability conditions (profile-wide)
 ├── Shared baseline = minimal baseline + source-established prerequisites
 ├── Permitted lookups, mandatory methods, workflow constraints
 ├── Skills (formed from home units and source relationships; frozen before rating)
 │    ├── Applicability conditions (same as profile or narrower)
 │    └── Tasks (one independently required result each)
 │         └── Remaining contribution = what the result requires
 │                                       − guide support
 │                                       − permitted lookups and credited methods
 │                                       − shared baseline
 │              └── Task outcome: Level 1–4 (highest kind of contribution required)
 │                                or Insufficient evidence (+ ceiling)
 │    └── Skill outcome: from member tasks and unresolved tasks that could affect it (Section 8.3)
 └── Unresolved tasks (published; never listed as members of a skill)
```

The baseline, lookups, and methods are part of the subtraction. A rating is therefore meaningful only within its own profile.

## 3. Source Evidence

### 3.1 What Supports a Rating

A task receives a numeric level when current sources establish all three of the following:

1. **The task exists.** Guide-based evidence (Section 3.2) states it or assigns it to the audience. Alternatively, it is a CI-only responsibility counted under Section 3.3.
2. **Its audience and applicability.** The task's audience is the profile's audience. Its applicability is established, or it is handled as an unresolved task (Section 6.3).
3. **Enough to fix one level.** The sources establish enough about the task's result and support to fix a single level. This means either what makes a result acceptable, or an affirmative delegation of acceptance criteria to the reader (Section 7.5). It also means what the guide, the lookups, the methods, and the baseline supply.

A gap is immaterial only when current evidence establishes that it cannot change the required result, the set of acceptable results, or the highest kind of contribution needed to produce an acceptable result. Throughout this rubric, a test of whether something could change "the reader contribution" asks whether it could change the highest kind of contribution required, not merely which routine operations supply it (Section 7.8). Use **Insufficient evidence** when current sources fail to establish any element needed to support one numeric level, including an acceptance criterion needed to determine whether a result is acceptable. A materially different set of acceptable results requires Insufficient evidence even when every supported reading requires the same kind of contribution or would receive the same nominal level. Record every task outcome and its full evidence in the source-based assessment record. Publish every Insufficient evidence task that affects a skill outcome or a material unresolved reading, with a statement of what is missing. Never guess or omit an outcome from the assessment record.

### 3.2 Guide-Based Evidence

| Evidence type | Description | Can it establish a task? |
| --- | --- | --- |
| Guide statement | Normative text in the guide, such as rules, requirements, recommendations, prohibitions, and procedures | Yes |
| Normative example | An example that the guide says readers must match, or presents as the definitive conforming or non-conforming form of a rule | Yes, to the extent the guide makes it normative |
| Illustrative example | An example that the guide does not make normative | No. It can clarify a stated rule or supply support. |
| Incorporated reference | In-repository or external material that the guide or a reader workflow document explicitly says readers must follow | Yes, to the extent it is incorporated. A "see also" link without an incorporation statement does not incorporate material. |
| Reader workflow document | Repository material addressed to the audience that assigns them steps, such as "Before submitting, do X" | Yes, for the assigned steps |
| Contribution instructions | Material addressed to people who change the guide itself | Yes, but only for a separate contributor audience (Section 4.3) |

A task has the Guide-based basis only when guide-based evidence supplies every substantive acceptance criterion (Section 3.3). When guide-based and CI-only criteria are jointly needed for one result, or required branches use different substantive bases, the task is Mixed under Section 3.3. A source that assigns a responsibility does not change its basis; record the assignment source separately from each criterion source.

An audience-facing recommendation is a task when the guide presents it as expected practice. An illustrative suggestion with no expectation is not a task.

### 3.3 CI Checks and Reader Responsibility

**Basis.** The basis identifies where the task's substantive acceptance criteria come from. It never depends on which source assigns the task. Record the assignment source separately from the source of each substantive criterion.

- **Guide-based** means guide-based evidence (Section 3.2), including incorporated material, supplies every substantive criterion.
- **CI-only** means the substantive criteria come only from an automated check, such as a lint configuration, test definition, or validation rule. A guide instruction to run, pass, or remediate that check records the assignment; it does not make the check's criteria guide-based.
- **Mixed** means both guide-based criteria and CI-only criteria are needed to decide whether the result is acceptable, or required branches use different substantive bases.

**Three responsibilities.** A source may assign the reader any of these responsibilities for a check:

- **Run.** Start the check, or cause it to run, and observe or report its result.
- **Interpret.** Determine what the results mean for the reader's work.
- **Remediate.** Change the reader's work so that findings are resolved or the check passes.

**Basis by responsibility.** Decide which criteria are substantive from the result that the assigned responsibility requires.

- **Run only.** The result is that the reader performs the prescribed step and observes, attaches, or reports its output as the source specifies. Acceptance does not depend on what the check finds, so the check's rules are not substantive criteria for this task. A prescribed run-only task, like any other execution-only step whose acceptance is only that the stated step be performed, is Guide-based, even when the check it runs applies CI-defined rules. A run-only task does not require interpreting hidden check rules.
- **Pass or remediate.** The result is acceptable only when findings are resolved or the check passes, so the rules the check applies are substantive criteria. The task is CI-only when the check definition supplies all of them. It is Guide-based when the guide states those criteria or expressly incorporates the check definition as a normative requirement. It is Mixed when the guide supplies some substantive criteria needed for the same result and the check supplies others, or when a required branch has a different substantive basis.
- **Interpret.** Classify each criterion that decides what the results mean for the work by its own source. A distinction the guide states and the reader applies to reported findings is Guide-based; the report supplies the findings as input, not as criteria. A meaning that only the check's rule or report defines, such as what a finding requires, is CI-only. Use Mixed when both are needed.
- **Running as a step.** When running a check is only a step toward a pass, interpretation, or remediation result, it belongs to that task (Section 6.1, item 2) and adds no criterion of its own.

**Counting rules:**

1. Any applicable guide-based evidence (Section 3.2), a reader workflow document, or contribution instructions may assign the responsibility. This includes incorporated requirements and normative examples.
2. Each responsibility counts only if it is assigned.
   - An assignment to run a check does not create an interpret task or a remediate task.
   - A remediation task includes whatever reading of the results the remediation needs.
3. **No assignment means Excluded.** A check for which no source assigns the audience any responsibility is not a reader task. Its output may still serve as a permitted lookup (Section 5.1) when sources make it visible to the audience.
4. **An unclear assignment or unknown check rule produces Insufficient evidence only when the gap matters.** Use Insufficient evidence when the unclear part could change the acceptable result, the reader contribution needed to achieve it, or whether the assigned task has the evidence required for a numeric level. Two situations commonly qualify:
   - sources leave unclear which checks or findings the responsibility covers; or
   - the reader must interpret or remediate, but the rule the check applies cannot be determined from current sources.

   A check's rule can be determined when its definition, such as test code or a schema, is available to the audience as a permitted lookup, or when its reports state what each finding requires. Unknown internal rules do not affect a check that the reader must only run and report.
5. **Guide-repository CI** maintains the style-guide repository itself. It never establishes an ordinary reader task. It can establish a task only for a contributor audience whose contribution instructions assign responsibility for it.

### 3.4 What Does Not Support a Rating

None of the following ever supports a rating:

- the rater's sense of how hard a language, tool, or practice is;
- the general reputation or popularity of a practice;
- what other guides or repositories require;
- issue discussions, review comments, or chat history, unless the guide incorporates them as authoritative;
- the bare existence of a tool or configuration file, without an assigned responsibility or reader-facing evidence of availability (Section 5.3);
- broad role labels, used as evidence of expertise (Section 4.4);
- removed or superseded text; or
- task-level outcomes from this or another profile as evidence for assigning a task's level. A task level may determine its own skill outcome under Section 8.3.

### 3.5 Citation Rules

- **Repository claims** cite repository-relative paths, with section headings or other stable locations where useful.
- **External claims** cite the public title and link when the current source identifies them. Do not invent a title, link, or version. If the source identifies an external reference only by description, cite the repository statement and state which identifying details are missing.
- **External requirements** cite the incorporation or assignment statement by path and heading. Also cite the external source by public title and link when identified. If the guide does not supply enough information to identify it, say so and do not imply that the missing identity was verified.
- **CI-only tasks** cite the source that assigns the responsibility and the check definition when it is accessible. If the definition is inaccessible, cite the visible report or authoritative check description that supports the task and state that the definition is unavailable.
- **Guide-based run-only tasks** cite the source that prescribes the step. Cite the check definition only when it affects the outcome.
- **Mixed tasks** identify each branch's basis and cite its sources. Apply the CI-only citation rule to the CI-only branch; cite the guide-based branch under the repository-evidence rule.
- **Lookups, methods, and baseline additions** cite their establishing source, or are marked "Default" (Section 5.1) or "Minimal baseline" (Section 4.4). Cite them on a task only when they affect that task's outcome.
- Published evidence never contains any of the following:
  - working-record identifiers;
  - machine-local or absolute filesystem paths;
  - user names; or
  - workstation details.

## 4. Audiences, Scope, and Baselines

### 4.1 One Audience per Profile

Each profile covers exactly one audience. When sources identify several audiences, each audience gets its own profile, or a clearly separated part of one document with its own scope, baseline, lookups, skills, and unresolved tasks. Examples of distinct audiences are code authors and reviewers. A narrower audience, such as the maintainers of one shared component, also gets its own profile.

Tasks for different audiences never share a skill.

### 4.2 Applicability and Source Scope

- A condition that applies to the whole profile is recorded once, at profile level.
- A narrower condition is recorded on the skill.
- Tasks with different applicability conditions belong to different skills.

**Enclosing scope governs.** A requirement applies throughout the scope that its enclosing source unit states, such as a section, page, or document. If no enclosing unit states a scope, the requirement applies throughout the guide's stated scope.

Words such as "every," "all," and "always" operate within that scope. A different scope applies only when another current source affirmatively broadens the requirement, or when a restrictive statement whose reach includes the requirement limits it (below).

**Entry-specific applicability tags.** An explicit `Applies to` label or condition attached to one checklist entry, list item, or table row applies to the requirement or requirements in that entry, item, or row. It does not create a home unit or grouping relationship by itself. Its resulting applicability condition participates in ordinary grouping: tasks with different applicability conditions form different skills under Section 6.2. It does not apply to a sibling entry or row unless it expressly says so. A label attached to a heading applies throughout that unit unless a narrower source states otherwise.

**Restrictive words.** Words such as "only," "solely," "exclusively," and "does not apply to" limit a requirement to a subset of cases. Apply them in this order:

1. **Determine the reach.** A restrictive statement governs its enclosing unit and subordinate units. It reaches an outside requirement only if it names that requirement or unit, or says it applies guide-wide. A link is navigational; shared topic or repetition does not extend scope. A limit reaches only the named requirement, not a separate unqualified restatement. Thus, "strict mode is required only in pipeline scripts" limits its pipeline unit, not a general every-script rule unless it expressly governs that rule or applies guide-wide.
2. **Unit scope.** If a broader statement of the same requirement lies outside the reach, the restrictive statement sets only the scope of its own unit's requirement. The two statements do not conflict, and each applies throughout its own scope. Where their scopes overlap, Section 6.1, item 3 decides whether the narrower statement is a restatement, supplies a mandatory method or detail, or adds a distinct result. Do not treat a possible broader reading of a restrictive statement as an implied limit or a supported reading.
3. **Cross-unit scope conflict.** If a broader statement of the same requirement (Section 6.1, item 3) lies within the reach, the sources conflict about scope for the cases outside the subset. Follow any precedence that current sources state. Otherwise, apply the conflicting-scope rule below.

**Unit of work.** Use the object for which the source assigns one result, such as a whole change, a file, or an individual construct. When a source requires one result for each file or construct, those files or constructs are elements of the task unless it requires each as a separate deliverable. A condition on the work as a whole is applicability; a distinction among its elements is classified within the task. If source-supported readings change the task boundaries, use the task-set rules in Section 6.3. Do not force one task identity across different task-set readings.

**Conflicting or uncertain scope.** Classify scope uncertainty before rating.
Apply any stated precedence or expressly delegated reconciliation first (Section 7.5). If supported scope states change task identity, number, or boundaries, apply the task-partition rules in Section 6.3 before deciding placement.

- **Scope contradiction.** Current statements give the same requirement incompatible scopes for some work, and no current source resolves the conflict or establishes that exactly one statement governs. This includes a restrictive statement that expressly reaches a broader requirement while that requirement still applies outside the restricted subset. Treat the statements as in force at the same time. The conflict is about whether the requirement applies to the outer scope; it remains a contradiction even when one result could satisfy both statements. Do not treat the statements as alternative readings.
  - If the contradiction is immaterial under Section 3.1, rate the task normally and cite both statements. When material, the task is Insufficient evidence with ceiling “None established.” Record each possible scope resolution only as evidence, not as a supported reading, task outcome, or ceiling.
  - Apply Section 6.3 to placement, including when the home unit cannot be determined. Place the task in a skill only when its home unit and applicability are established.
- **Unresolved scope selection.** Current sources establish a closed set of mutually exclusive scope states, establish that exactly one governs, and leave open which state applies. Each state is a supported reading. Apply Section 6.3 to placement, including when the home unit cannot be determined. Rate the task under each reading (Section 7.8), whether or not its placement is resolved. Section 8.2 decides any ceiling.
- **Unknown scope.** When current sources leave scope uncertain without establishing a closed set of mutually exclusive states or a scope contradiction, apply the existing placement rules in Section 6.3. When the uncertainty is material, the task is Insufficient evidence with ceiling “None established.” Do not infer a closed set from missing precedence.

**Applicability versus classification.** Applicability conditions are circumstances of the work as a whole. Conditions on individual elements of the work are distinctions that the reader applies inside the task (Section 6.1). An undefined or ambiguous element distinction leaves the task's criteria unsettled; it does not make the task's applicability uncertain.

### 4.3 Guide Contributors

People who edit the guide itself are included only when the guide identifies them as readers. They then form a separate contributor audience with its own profile. Their tasks come from contribution instructions. Contributor tasks never appear in an ordinary reader profile.

### 4.4 Shared Baseline and Minimal Baseline

**The minimal baseline.** It consists of:

- reading the language the guide is written in;
- opening, editing, and saving files of the kinds the guide covers;
- running a command that the sources spell out, and viewing its output; and
- following an explicit reference to a specific location in a permitted lookup, and reading what is there.

The minimal baseline does not include searching a lookup for the relevant entry. It does not include any knowledge of the domain's language, format, or tools.

**When it applies.** The shared baseline is exactly the minimal baseline whenever current sources state no prerequisites. This holds whether the audience is named broadly, such as "developers," or not named at all.

**Additional capability requires evidence.** A capability enters the shared baseline only when current sources establish it as a prerequisite for the whole audience. Do not infer expertise from:

- role labels;
- the domain's reputation; or
- the guide's use of undefined terms.

A prerequisite stated for only some tasks does not enter the shared baseline. For those tasks, the named capability remains with the reader unless the guide or a lookup supplies it.

**Undefined terms.** An undefined term is a support gap, not missing evidence, when it names an **established technical category**. A category is established when its meaning is fixed in the domain, for example by the domain's official specification or documentation, whether or not that source is a permitted lookup. Recognizing members of the category then remains with the reader, usually at Level 2 (Section 7.2).

A fixed domain fact that is not supplied by the baseline or a permitted lookup also remains with the reader to recall or retrieve, usually at Level 2.

The rater may use an authoritative source to establish that a category is fixed in the domain. This does not add that source to the reader's permitted lookups.

Use Insufficient evidence when current evidence does not establish which category, interpretation, or standard governs and the gap could change the required result, the acceptable-result set, or the reader contribution. A common nominal level does not resolve materially different acceptable results (Section 7.5).

**What a baseline can and cannot supply.**

- **It can supply knowledge and routine operations.** It can supply facts the reader is established to know, so the reader need not retrieve them. It can also supply general skills the reader brings to any work.
- **It never performs the work-specific contribution a task requires.** That contribution includes:
  - locating and classifying the cases in this work;
  - constructing this result; and
  - setting criteria for this result.

A prerequisite can supply the knowledge needed to design or judge something. It does not supply the design or the judgment.

### 4.5 Source-Supported Audience Interpretations

Sources sometimes leave the audience's prerequisites uncertain, for example when it is unclear whether a stated prerequisite applies to the whole audience or to a subset.

1. **Limit interpretations to source support.** Each interpretation is the minimal baseline plus capability that its sources establish. No interpretation falls below the minimal baseline. No interpretation adds capability without source support. A role named in the sources changes the baseline only through prerequisites that the sources attach to that role.
2. **Use one interpretation when sources are silent.** When sources state no prerequisites, there is one interpretation: the minimal baseline. An unstated or broadly named audience does not, by itself, create uncertainty.
3. **Separate conflicts from audience alternatives.** Incompatible prerequisites that both apply to the same audience and task are a simultaneous conflict, not alternative interpretations. If material to the result, acceptable-result set, or reader contribution, rate Insufficient evidence with no ceiling. Treat prerequisites as alternatives only when sources leave open which mutually exclusive audience model applies.
4. **Rate under each interpretation.** When two or more mutually exclusive audience interpretations are supported, apply Section 7.8.
5. **Do not treat separate audiences as interpretations.** Clearly distinct audiences get separate profiles (Section 4.1).

The profile publishes the interpretations it considered.

## 5. Lookups and Methods

### 5.1 Default Lookups

When sources say nothing about lookups, the profile permits these defaults:

1. the guide's own sources that are available to the audience, including contribution instructions for a contributor audience;
2. the output of any check that the audience is assigned to run, or whose results the reader workflow makes visible to them; and
3. public official documentation, including built-in help, for a language, format, or tool that the guide names for the covered work.

The profile marks each default lookup "Default."

### 5.2 Explicit Permissions and Prohibitions

| Source statement | Effect |
| --- | --- |
| Explicit permission | Adds a lookup within the stated scope. |
| Explicit prohibition | Removes a lookup within the stated scope. A prohibition prevails over a permission for the same scope. |
| Exclusive list, such as "use only these references" | Replaces the defaults within its scope. |
| Narrower scope | Limits the statement to that scope. The defaults continue to apply elsewhere. |

If conflicting or unclear permissions could change the required result, the acceptable-result set, or the reader contribution, the task is Insufficient evidence.

### 5.3 Credited Methods

A method is credited only when current evidence establishes all three of the following:

- **Available.** Current sources connect the method to the audience and covered work. A reader-facing command or workflow may establish availability. Repository presence alone does not. A permitted lookup is available as a source of information.
- **Permitted.** It is not prohibited, and it does not skip a mandatory step.
- **Sufficient.** The sources establish that it produces an acceptable result for the task's full scope, or supplies what that result needs.

**Documentation is not availability.** A permitted lookup supplies its information. It does not make the tools, services, or generators that it describes available or permitted.

**Named alternative methods.** An instruction that expressly lets the reader choose any named method to satisfy the same requirement establishes permission and sufficiency for that requirement. Check availability, prohibitions, mandatory steps, and workflow constraints separately. Mere permission to use a tool does not establish that it satisfies the requirement. A bare list or mention does not establish method sufficiency or that differing outputs are acceptable. A tool’s ability to process several formats does not establish permission to author in those formats. This rule does not supply missing result criteria, targets, invocations, or permission for unlisted methods.

**Bounded search.** Consider only these methods:

- the methods that current sources name or assign; and
- doing the work directly with the guide, the lookups, and the baseline.

Do not search for other tools.

If the availability, permission, or sufficiency of a source-named method is unclear and the answer could change the required result, the acceptable-result set, or the reader contribution, the task is Insufficient evidence.

### 5.4 Effect on the Remaining Contribution

- **Supplied information is not remaining contribution.** Suppose a credited tool reports the exact location and the exact fix. The reader then needs neither to find nor to choose the fix.
- **Using a lookup can itself be remaining contribution.** The following count toward the level:
  - searching documentation for the relevant entry;
  - choosing the right help topic; and
  - tracing a diagnostic that reports a symptom rather than a cause.
- **Unavailable or unpermitted sources support nothing.** Capability that only such a source would supply remains with the reader.
- **Mandatory steps come first.** If sources require a step, tool, method, or lookup, it is part of the task, and the contribution it requires counts.
- **Rate the least-contribution credited method.** When several credited methods each produce an acceptable result, rate the one that requires the lowest level. This is subject to Section 5.5.
- **Optional routes do not count.** Contribution that a reader would make only on an optional route to a result that is already required does not count. Requirements that sources attach to optional conduct are different. They form tasks of their own (Section 6.1, item 5).

### 5.5 Workflow Constraints That Couple Tasks

Some source constraints apply to several tasks at once. Examples are a requirement that each change use exactly one of several workflows, or a tool that must be used for all covered work or for none.

Apply these constraints before choosing methods. The methods credited across coupled tasks must together form at least one allowed workflow. Never minimize coupled tasks separately in a way that describes no allowed workflow.

Evaluate workflow dominance separately under each supported combination of audience, scope, applicability, and method assumptions. Then combine task outcomes across the readings under Section 7.8.

1. **Compare like task sets.** Compare workflows for dominance only when they require the same set of tasks. If their task sets differ, treat each workflow as a separate supported reading; an absent task has no numeric value.
2. **Discard only workflows dominated across the complete task set.** Workflow W strictly dominates workflow V only when both require the same task set and current evidence establishes, for every task in that set, that W's outcome is no higher than V's, and for at least one task that W's outcome is lower. Compare outcomes as follows:
   - A numeric level allows one value. An Insufficient evidence outcome allows every level from 1 through its ceiling, or from 1 through 4 when no ceiling is established.
   - W's outcome is no higher than V's when the highest value that W's outcome allows is no higher than the lowest value that V's outcome allows. Because Level 1 is the floor, a Level 1 outcome in W is no higher than any outcome in V.
   - Two Insufficient evidence outcomes also count as equal when both workflows require the same reader actions and sources establish the same missing evidence. A matching state label or ceiling alone is not enough.
   - W's outcome is lower than V's when the highest value that W's outcome allows is below the lowest value that V's outcome allows.
   - If any task in the set fails these tests, W does not dominate V. Never discard a workflow because another workflow is lower on the tasks that can be compared while an incomparable outcome remains on another task.

   Discard only a workflow that another allowed workflow strictly dominates. Collapse workflows into one representative only when sources establish that their required results, acceptance criteria, reader actions, methods, and evidence are equivalent. Equal numeric levels alone do not establish equivalence.
3. **One workflow remains.** Rate its tasks under that workflow.
4. **Several workflows remain.** Compare required results across the workflows that require results in each disputed scope. First identify results that sources establish as combined, split, absorbed, or otherwise repartitioned. A workflow that requires no result in a disputed scope does not establish a boundary match and cannot bridge workflows whose source-established required-result identities or boundaries differ. When sources establish a no-result state as a complete alternative, record it under Section 6.3; do not infer an empty partition from a mere permitted-workflow omission. Separately identify independent workflow omissions only when sources establish that the omitted task is distinct from every result involved in a changed identity or boundary relationship, and its absence changes no other result. Treat all such independent omissions collectively; do not let pairwise or sequential comparison order change the determination. Exclude them from task-partition accounting and task-set ceilings. If sources do not establish whether an omission is independent of a changed result boundary, preserve that uncertainty and do not use a classification-dependent ceiling. For each task, identify exactly the remaining workflows in which sources require it under its applicability conditions and apply Section 7.8 across that subset. If only one remaining workflow requires it, rate it under that workflow. After setting aside independent omissions, record a task partition when sources establish a remaining change in required-result identity, number, or boundaries. If inclusion or applicability is unclear and could change the task's outcome, use Insufficient evidence.

## 6. Tasks and Skills Before Rating

Tasks and skills are formed from source evidence before any task receives a level. The grouping is frozen before rating begins.

A skill's numeric outcome, when Section 8.3 allows one, is the highest level among its member tasks within the applicable derivation. A grouping chosen after levels are known would let the numbers decide what the profile claims, by isolating, absorbing, or balancing high-level tasks.

### 6.1 Task Boundaries

1. **Create one task per independently required result or property.** A property is an independent result when sources state a distinct obligation for it and its compliance can be assessed separately. It need not be delivered separately. A formatted file and a completed change description are separate tasks; separately required properties of one file may also be separate tasks.
   - **Branches of one property stay together.** Mutually exclusive treatments of the same property are one task, even when stated in separate sections or covered by separate checks.
   - **Checks alone do not divide results.** Separate checks of branches or properties do not create separate tasks unless sources state distinct obligations whose compliance can be assessed separately.
2. **Keep together what serves one result.** The following belong to the task whose result they serve:
   - locating and classifying cases;
   - retrieving facts;
   - mandatory steps and methods;
   - the branches of one rule; and
   - repairs.

   Split them out only when sources independently require their outputs, such as a required list of the located cases. When a required record contains only an already determined value or choice, rate that recording task separately; copying the fixed content is Level 1. When sources require an explanation or reason, use its stated content criteria. If neither criteria nor delegated criteria are established, that separate task is Insufficient evidence.
3. **Count one requirement as one task.** A requirement that is repeated or cross-referenced in several places is one task. A narrower restatement is subsumed by a broader requirement when it adds no distinct result, acceptance criterion, method, or independently assigned responsibility. Preserve the broader applicability, use the narrower statement as supporting evidence or detail, cite both, and do not create a second task solely because the restatement has a narrower scope. Use the unit that defines the complete result for the home unit (Section 6.2). If the narrower statement adds a distinct result or responsibility, assess it separately. If sources do not establish whether the requirements are one result or distinct results, use Section 6.3.
4. **Do not treat classification as applicability.** Conditions on individual elements of the work are distinctions that the reader applies inside the task, even when they are phrased "when…" or "if…". Such elements include particular values, identifiers, lines, links, dependencies, and findings. Only circumstances of the work as a whole are applicability conditions (Section 4.2). Never turn a classification that the reader must perform into an applicability condition.
5. **Include obligations that govern optional conduct.** Sources sometimes let the reader choose conduct, such as suppressing a finding or deviating from a default, and impose requirements on that conduct. Those requirements are tasks that apply when the reader undertakes the conduct. They are rated even when the reader could always avoid the conduct.
   - An optional method that is merely another route to a result already required, with no requirement of its own, is not a task (Section 5.4).
   - Mandatory steps within an optional method remain part of that method when they only produce the result already required. Optional conduct is a separate task when it creates a distinct result or exception with its own acceptance, such as a suppression and its reason comment.
   - Whether the choice is an applicability condition follows item 4. A choice about the work as a whole, such as enabling an optional feature, is an applicability condition. A choice about individual elements, such as suppressing one finding, is a case within the task.

**Prohibitions.** A prohibition that governs the audience's assigned work is a task when the reader must recognize, avoid, verify, or prevent a prohibited result. Deliberate restraint is reader contribution even when compliance produces no separate artifact. A prohibition about an action outside the audience's assigned responsibility is Excluded unless another source assigns the reader a prevention or verification duty (Section 8.1).

### 6.2 Default Skill Grouping

1. **Find each task's home unit.** The home unit is the most specific source unit that states the complete requirement and has its own heading, numbered procedure, or named workflow step.
   - Lists, sentences, tables, and examples inside such a unit are not separate units.
   - For a CI-only branch, the home unit is the unit that assigns the responsibility. Its check definition or report is evidence, not a home unit.
   - For a task with branches from different bases, identify each branch's basis and home unit before composing the task. A guide-based branch uses the most-specific unit that states its requirement; a CI-only branch uses its assignment unit.
   - For a result or branch that jointly requires guide-based and CI-only criteria, apply this rule to that result or branch before combining mutually exclusive branches. The home is the most-specific source unit among the assignment evidence types in Section 3.2 that assigns the complete reader-facing responsibility (Section 6.2, item 1). Cite the automated definition as a criterion source, not as a separate home. If no single assignment source unit states the complete responsibility, apply the existing Section 6.2 home-unit rules or record unresolved placement; do not create two task outcomes or a composite home only because CI supplies one criterion.
   - When complementary units state mutually exclusive branches of one result, use their most specific common enclosing unit as the home unit. If branches in separate documents have no common enclosing source unit, use the set of their most-specific branch units as one composite home unit and cite each. Use this only when sources establish mutually exclusive treatments of the same result. A separate CI check definition does not split that home unit or default skill grouping; separate assignment units can.
   - When no heading, procedure, or workflow step qualifies, use the containing document. An unheaded introduction belongs to that document unless a more specific source places it elsewhere.
   - When a requirement appears in several units, use the unit that defines the complete result; other units that repeat it refer to that result.
   - Sometimes two units each define the result and sources do not establish which governs. The task is then unresolved (Section 6.3).
2. **Form default groups.**
   - Tasks with identical complete home-unit sets, audience, and applicability conditions form one skill. Treat an ordinary home unit as a one-member set. Composite sets match only when every member matches; partial overlap is not identity.
   - Tasks with the same complete home-unit set but different applicability conditions form separate skills.
   - Tasks with different complete home-unit sets form separate skills. This holds even when they share an ancestor heading, a file kind, a topic, or a purpose stated at an enclosing level.
3. **Combine groups only on source-established relationships.** Derive relationships before rating tasks and before workflow dominance. Combine default groups that share the audience and applicability conditions only when current sources establish one of these relationships:
   - **Shared result.** The tasks jointly produce one result whose acceptance sources state as a whole.
   - **Shared workflow.** A source-required workflow assigns tasks from the groups as ordered steps of one sequence. A checklist that only points readers to several sections does not qualify. When another permitted workflow omits that relationship, it does not undo the source-established link. Optional routes excluded under Section 5.4 establish no relationship. Workflow dominance affects task outcomes, not the grouping already derived from source relationships.
   - **Dependency.** A stated input of a task in one group is the result of a task in another group.

   Combination is transitive. It joins only the linked groups, not every group under the same ancestor.
4. **Name skills locally.** Name each skill from its home units' own headings or terms. Do not align names or boundaries with other repositories, other languages, or this rubric's examples.
5. **Never use invalid grouping bases.** Never group or split tasks because of:
   - actual or expected task levels;
   - a wish to balance the number of skills per level; or
   - names or groupings used elsewhere.

### 6.3 Unresolved Tasks

**When a task is unresolved.** Only placement or task-partition conditions make a task unresolved. Distinguish two kinds of uncertainty:

- **Placement uncertainty.** The task's statement, result, and boundaries are the same under every supported reading; only its skill placement is uncertain. Treat it as an ordinary unresolved task with its own outcome only when the placement uncertainty exists independently of the disputed task partition, meaning its applicability uncertainty or supported candidate placements do not vary with that partition. This includes:
  - its applicability is unsettled and its skill’s applicability conditions are unknown, or source-supported readings or candidate resolutions of a scope contradiction (Section 4.2) place it in different skills; or
  - its home unit cannot be determined for reasons independent of the disputed task partition (Section 6.2, item 1).
- **Partition uncertainty.** After setting aside independent workflow omissions under Section 5.5, item 4, source-supported readings change the identity, number, or boundaries of independently required results. A workflow that requires no result in the disputed scope cannot bridge workflows that require results with different identities or boundaries. Record the changed-result set as one unresolved task-set entry (below), not as separate ordinary unresolved tasks or as copies of one task.

**Source-supported empty alternatives.** When current sources establish that one supported state assigns no additional result to a disputed part, record that state in the task-set entry as “No additional result,” even if the complete set of possible task partitions is not established. It has no task, disposition, outcome, or evidence gap. Do not form a candidate skill from its absence. Call it an **empty partition** only when current sources establish an exhaustive set of mutually exclusive complete task partitions, at least one assigns a required result, and another assigns none. Exhaustiveness and boundedness are separate: an established empty partition does not require bounded acceptance criteria for another partition, but a task-set ceiling requires both an exhaustive set and bounded outcomes (Section 8.2). If the set is not exhaustive, state that it is non-exhaustive; the supported empty state does not imply that other states assign no result. A task with settled boundaries, home, and applicability remains a member task when only its criteria are missing; use Insufficient evidence for a material gap (Section 3.1). An omission due solely to differences among allowed workflows follows Section 5.5, item 4; it is not an empty alternative. Unsupported conjecture is not a source-supported state (Section 7.8), and a task with settled identity and only uncertain placement follows the placement rules above. If every state in an exhaustive, complete set assigns no result, exclude the candidate instead of publishing an empty task set. An empty alternative contributes no numeric value to a task-set ceiling. If one partition absorbs the result into another task, record a changed partition; do not call it empty.

Independent workflow omissions under Section 5.5, item 4, do not by themselves change frozen task grouping, create a task partition, or enter task-set ceiling inputs. Rate each workflow-specific task only under workflows that require it. When deriving conditional outcomes for a stable skill or candidate group affected by a separate partition difference, include the task only in workflows that require it and only in groups to which its source-supported placement maps. Its presence or absence can change that group’s conditional outcome, but cannot create an additional partition or ceiling input. Apply task-partition accounting to source-established changes in required-result identity, number, or boundaries after independent omissions are set aside.

**Missing criteria do not make a task unresolved.** When a task's applicability, home unit, and boundaries are the same under every supported reading, place it in its skill even when a classification, term, or acceptance criterion that it needs is undefined, ambiguous, conflicting, or undelegated. It is an ordinary member task. Its outcome is Insufficient evidence when the gap is material (Section 3.1), and its effect on the skill follows Section 8.3. A distinction among elements of the work is classified within the task (Section 6.1, item 4), so an undefined distinction leaves the task's criteria unsettled, not its applicability or placement.

**Evidence required for unresolved tasks.** Each ordinary unresolved task and each alternative task must state the remaining contribution or missing criterion and cite its supporting reading, candidate resolution, or the source or sources that leave applicability or the home unit unresolved. Shared citations may be referenced. A task statement and level alone are not reproducible evidence.

**Partition versus placement.** Keep ordinary placement uncertainty separate from task-partition uncertainty. Use a task-set entry when supported readings change the identity, number, or partition of independently required results. An **independently established task** has an identity and result boundaries established without resolving the disputed partition. Rate that task even when no complete partition is established. A result established only as part of an incomplete alternative is a known fact, not an independently established task; record it without a partition-specific task outcome.

A complete task partition is one distinct set of independently required result identities and boundaries within the disputed scope. Source-supported readings with the same required-result identities and boundaries are one task partition, even when they differ in criteria, applicability, methods, placements, or other facts. Do not create separate partition rows for those differences. Retain all compatible readings within the same partition. Apply ordinary precedence and Section 7.8 across the compatible readings to determine each unconditional task outcome. For conditional skill or candidate-group derivation by workflow under Section 8.3, rate each task across only readings compatible with that workflow and use that workflow-specific task outcome, ceiling, and supported placements; retain the cross-workflow Section 7.8 task outcome separately. Do not use a task outcome collapsed across workflows in a workflow-specific group calculation. A qualifying workflow omission under Section 5.5, item 4, does not create a different task partition. Record each distinct source-established task partition when the set is finite. Cite the sources that establish each recorded partition as a coherent combination of required-result identities and boundaries; shared citations may be referenced. For a symbolic representation, cite the source-supported rule and represented range. When sources establish a parameterized or otherwise non-enumerable family, use a finite symbolic representation only when a source-supported rule preserves every distinct task partition, task boundary, placement effect, conditional task and skill outcome, and applicable ceiling input. State the represented range and why it is exhaustive. If no such representation is supported, record established facts and the unresolved extent without claiming exhaustive enumeration; do not publish an unconditional outcome or ceiling that depends on unrepresented possibilities. When interacting boundary disputes can change the same candidate group, treat them as one disputed scope. Do not construct unsupported combinations. If sources establish facts about an alternative but not its complete partition, state those facts and what remains unknown; do not complete it by inference.

For each recorded complete partition, derive task statements, bases, homes, applicability, task levels, skill groups, task outcomes, and candidate-group outcomes within that partition. Apply conditional partition analysis only to stable skills or candidate groups whose established membership, grouping relationships, possible placements, or outcomes can differ because of the disputed partition. A stable skill unaffected by the disputed scope uses the ordinary Section 8.3 derivation once; unrelated partition differences do not change its outcome. Throughout Sections 6.3, 7.8, 8.2, 8.3, 8.5, 9, and 10, instructions to derive, rate, record, retain, or show partition-specific tasks and outcomes apply only to the recorded complete partitions that can affect the task or skill at issue. A numeric task outcome is unconditional only when every remaining applicable source-supported possibility establishes the same task identity, required result, acceptable-result set, and numeric level. Otherwise preserve supported numeric outcomes by recorded partition and disclose the task-level evidence gap or unresolved possibility under Sections 3.1 and 7.8. For an independently established task, report Insufficient evidence whenever Section 3.1 or 7.8 requires it. This does not assign an outcome to an unestablished task or incomplete alternative. Do not let another member task's higher level erase a task evidence gap. Within each recorded partition, apply compatible-placement, transitive-combination, and upper-bound rules to ordinary unresolved tasks and to partition-specific tasks whose identity and boundaries are established in that partition but whose placement there remains uncertain. Keep those tasks and placement evidence in the task-set entry. Test stable skill identity from established membership in each partition before considering hypothetical placements. A hypothetical placement of any unresolved task, ordinary or partition-specific, does not establish skill membership or by itself change row identity; evaluate its conditional effect in the task-set entry and under Section 8.3. Apply those possible placements and combinations to outcomes without combining tasks across partitions. Test numeric skill outcomes against every remaining source-supported possibility. State what remains unestablished; do not invent partitions, task statements, outcomes, or combinations.

- When a task’s placement remains uncertain independently of the disputed partition, retain its ordinary unresolved-task status and reference it from each affected partition. A placement established by a partition itself counts as established membership within that partition. Apply invariant-task publication rules to changes in established membership, not hypothetical placements.
- **Partition-dependent placement.** When a task’s identity and result boundaries are established and its established placement or supported candidate-placement set varies among recorded complete partitions, between a complete partition and a source-supported incomplete alternative, or between established facts and such an incomplete alternative, list it once in the task-set entry. This includes placement established in some complete partitions and uncertain in another, different established placements across complete partitions, or candidate placements that remain uncertain but differ by partition. It also applies when no complete partition can be recorded but a source-supported incomplete alternative shows that placement depends on the disputed partition. For complete partitions, show established membership or candidate placements and conditional outcomes. For incomplete alternatives, show only established placements or candidate placements and remaining unknowns; do not invent a complete group or conditional outcome. Do not also list it as an ordinary unresolved task. Its numeric task outcome is unconditional only when every remaining applicable possibility establishes the same task identity, result, acceptable-result set, and numeric level; otherwise preserve supported numeric outcomes by complete partition and report Insufficient evidence whenever Sections 3.1 or 7.8 require it. Evaluate each supported candidate placement within its complete partition for conditional candidate-group outcomes. Placement uncertainty whose supported candidate set is the same across complete partitions and does not depend on the disputed partition remains ordinary unresolved work and is cross-referenced from affected partitions.
- **Invariant tasks.** A task with the same statement and result and established placement in every recorded complete partition is invariant within those partitions. Exclude a task whose placement uncertainty is independent of the disputed partition; it remains ordinary unresolved work and is cross-referenced from each affected partition. A task whose established placement or supported candidate-placement set differs among complete partitions or source-supported incomplete alternatives is not invariant for publication; publish it once under Partition-dependent placement with its known placements or candidate placements and conditional outcomes only for complete partitions. Preserve any unconditional task outcome required by Sections 3.1 or 7.8; this instruction does not assign an outcome to an incomplete alternative. Treat invariant-task membership as changed whenever its containing group’s name, home units, applicability, or complete member set changes, even if the task appears under the same heading. Its numeric task outcome is unconditional only when every remaining applicable possibility establishes the same task identity, required result, acceptable-result set, and numeric level. An independently established invariant task receives Insufficient evidence whenever Section 3.1 or 7.8 requires it, even when its acceptable-result sets or numeric outcomes differ by partition. List an invariant task once in the task-set entry whenever its established membership, task outcome, or containing skill or candidate-group outcome changes between recorded complete partitions, or when current sources do not establish its same membership and unconditional outcome across every remaining possibility. Include ordinary evidence fields and preserve outcomes by complete partition. Otherwise keep it in a stable skill row when its membership and unconditional outcome, numeric or Insufficient evidence, are established across every remaining possibility.
- **No complete partition established.** When no complete partition is established, publish each independently established task whose skill membership remains unsettled because of the partition dispute, including one whose placement varies in a source-supported incomplete alternative, once in the task-set entry. Give it its unconditional task outcome only as Sections 3.1 and 7.8 support it, with ordinary evidence fields. State known placements and remaining uncertainty for incomplete alternatives without inventing a complete partition, partition-specific task outcome, candidate-group outcome, or reference.
- **Stable skills.** A skill is stable only when its name, home units, applicability, and complete set of established member tasks are the same under every remaining task-partition possibility. Determine identity from placements established by each partition. Do not let a hypothetical placement of an ordinary unresolved task or a task with partition-dependent placement count as established membership or, by itself, change published skill identity. Evaluate those placements through Section 8.3 and retain them in the task-set entry. Do not publish any skill row unless its identity is established. If a known incomplete alternative could change the identity, retain candidate groups and conditional outcomes only in the task-set entry. Calculate conditional outcomes for each affected candidate group within each recorded complete partition; do not combine tasks across partitions. Publish a stable skill's numeric level only when every remaining applicable possibility establishes the same outcome. If its identity is stable but its outcome is not, publish Insufficient evidence and show supported conditional outcomes and remaining uncertainty. Apply ceilings only as Section 8.2 allows.
- **Unstable skills.** Do not publish a skill whose name, homes, applicability, or member tasks vary. Keep its candidate groups in the task-set entry.

Task sets cover uncertainty about the identity, number, or partition of results. When task statement, result, and boundaries stay fixed and placement uncertainty exists independently of the disputed partition, use ordinary unresolved-task treatment and Section 8.3. A task whose established placement or supported candidate-placement set differs by partition follows the Partition-dependent placement rule above. Within a recorded complete partition, a partition-specific task with established identity and boundaries but uncertain placement follows the same placement calculations inside that partition. Keep that task and its placement evidence in the task-set entry; do not force it into a skill row.

The task set has no numeric rating; it records a ceiling only as Section 8.2 allows.

**Placements and affected skills.**

The following placement and affected-skill rules apply only to ordinary unresolved tasks whose identity and boundaries are stable. For partition uncertainty, use the task-set entry above; do not apply these publication steps to alternative tasks or to invariant tasks whose skill membership changes.

- A **candidate placement** is a skill, existing or new, that the task would join under a source-supported reading or a candidate resolution of a scope contradiction.
- For placement and affected-skill analysis only, include source-supported candidate resolutions of a scope contradiction when identifying compatible placements and transitive combinations. These resolutions supply no task outcome or upper bound.
- When no candidate placement is supported, publish the unresolved task with its source and outcome, state “No placement established,” and infer no affected skill.
- A placement can also **combine groups**. Under a reading, the task may have a source relationship (Section 6.2, item 3) with tasks in another group. That group and the placement would then combine.
- A skill is **affected** by the unresolved task when a candidate placement would put the task in it, or would combine it with another group.
- Relationships that exist only through an unresolved task do not combine published skills while the task remains unresolved. Their possible effect is carried through Section 8.3.
- When multiple unresolved tasks could combine groups, consider jointly compatible placements and their transitive combinations. Do not combine groups through placements that require incompatible readings.

**Handling:**

1. **Publish the task.** Publish it in the profile's Unresolved Tasks area with:
   - its statement and result;
   - its outcome and any ceiling;
   - why it is unresolved; and
   - its citations.

   Do not list it as a member of any skill, and do not omit it.
2. For an ordinary unresolved task with supported readings, rate it under each source-supported reading (Section 7.8). For a scope contradiction, record each candidate resolution’s contribution as evidence only; when the contradiction is material, the task remains Insufficient evidence with ceiling “None established” (Section 4.2). If no reading or candidate resolution exists, do not invent one; rate the assigned task only when its task, criteria, and remaining contribution are settled.
3. **Record placements.** Identify every supported candidate placement and every affected stable skill. Record detailed outcome calculations only for placements that could change an affected skill's outcome. Include jointly compatible, transitive combinations and each task's level or ceiling in those calculations.
4. **Derive effects on affected skills.** Each affected skill names the unresolved task as possibly affecting it, and derives its outcome under Section 8.3.

**Later resolution.**

- Resolve an ordinary unresolved task only when current sources settle every placement condition that made it unresolved, including applicability and/or home unit. Resolve a disputed task set only when current sources establish its required-result partition. This can happen through a new source revision or correction of a misreading at the same revision.
- When a task partition is resolved, reassess its resulting tasks and affected groups under the established partition. Retain any task with remaining placement uncertainty as an ordinary unresolved task. Apply the numbered steps below only to tasks whose placement is settled. Re-rate tasks whose outcomes depended on the partition or placement.
- On resolution:
  1. Place the task in its skill, or form a new skill, and combine groups as Section 6.2 requires.
  2. Remove it from the Unresolved Tasks area.
  3. Re-rate it if its outcome depended on its partition or placement.
  4. Re-derive every formerly affected skill and the receiving skill.
- Levels are never a reason for resolution.

### 6.4 Freezing and Regrouping

Regroup in these situations:

- source evidence shows that a grouping misapplied Sections 6.1 to 6.3; or
- a source change alters the task boundary, home unit, or relationship under Sections 6.1 to 6.3; or
- an unresolved task is resolved.

Note the source reason in the working record. A change in levels is never a valid reason to regroup.

## 7. Numeric Levels

### 7.1 What Levels Measure

The scale has **four levels, numbered 1 through 4**. Levels are identified by number only.

Each level names the **highest kind of contribution that current sources leave to the reader** for a task's result. The sequence moves from carrying out specified operations, through identifying cases and applying rules, to constructing a result, to setting acceptance criteria. These are different kinds of contribution, not increasing amounts of difficulty or total ability.

| Level | Kind of contribution | What remains for the reader |
| --- | --- | --- |
| 1 | Execution | Carrying out fully specified, mechanical operations, and choosing only among fully supplied or mechanically derivable alternatives that sources declare equally acceptable. The sources and specified operations determine the result. |
| 2 | Retrieval and rule application | Identifying the cases and facts that stated rules depend on. This includes locating elements by meaning, applying stated distinctions, conditions, thresholds, or precedence to the work, and retrieving facts by searching a permitted lookup. The sources then determine the result. |
| 3 | Construction under fixed criteria | Producing a result whose form sources leave open, against acceptance criteria that sources settle |
| 4 | Setting or reconciling criteria | Deciding part or all of an unsettled acceptance criterion or trade-off, as current sources affirmatively delegate, and then selecting or producing the result |

Each profile names and links to the exact rubric version and includes the short level summary in Section 10.

**Several kinds of contribution.** A task often requires several kinds of contribution. Higher kinds often include lower operations. For example, constructing a result usually also requires locating and executing.

- **The highest kind governs.** A task's level is the highest kind of contribution it requires.
- **Lower operations never disqualify a higher level.** A Level 3 task that also requires locating is still Level 3.
- **A higher level need not include every lower operation.** A Level 4 task may require no construction.

**Decision authority** separates the upper levels. At Levels 3 and 4, the reader decides what the result is. At Level 4, the reader also decides part of what counts as acceptable. Decision authority alone does not explain Levels 1 and 2. Those levels differ in whether the reader must interpret the work or search for facts before stated rules determine the result.

**What the scale does not show.** Levels do not indicate difficulty, time, error risk, or total ability. A Level 1 task can be long and error-prone. A Level 4 task can be brief.

The rubric uses four levels because it distinguishes these four kinds of contribution. It makes no claim about scales with other numbers or kinds of levels.

### 7.2 Level Definitions

**Level 1: Execution.**

The sources, together with credited methods, determine:

- what to do;
- where to do it; and
- what an acceptable result is.

Every remaining operation is either mechanical or a choice among equivalent alternatives under Section 7.4.

A **mechanical operation** has an outcome fixed by its literal inputs and its stated steps. It requires neither interpreting what part of the work means in the domain nor applying a stated case distinction to elements of the work. Mechanical operations include:

- **Executing a stated action.** Examples are running a spelled-out command and viewing or attaching its output, copying stated text, and applying an exact replacement that a credited tool reports.
- **Going to given locations.** These are locations that are supplied directly, or produced by an explicitly specified operation. Examples are every file in the change, each location that a credited tool reports, and each occurrence of a stated character sequence, matched literally.
  - Matching is mechanical only when the source asks for the literal sequence. When it asks for an element that the sequence spells, such as a key or an identifier, recognizing that element is Level 2.
- **Executing a fully specified computation.** This means carrying out a procedure that computes its own derived value from given input, such as a check digit. Branches used to calculate that value are part of the mechanical procedure.

Level 1 requires a supplied exact operation and target. If the reader must recall or retrieve a fixed operation, or identify its target by meaning, the contribution is Level 2 when the result and acceptable methods are settled. Use Insufficient evidence only when a material gap in the operation, target, result, or acceptable methods prevents fixing one level (Section 3.1). Open-form construction with settled acceptance criteria is Level 3 (Section 7.2). Running a supplied `<lock command>` in a stated directory is Level 1; committing its output without a prescribed Git operation is Level 2. Rate any separate commit-message decision on its own evidence.

**A derived value is Level 1.** Executing a fully specified computation to produce a field, digit, marker, or other derived value is Level 1 when that value is the task's result, alone or appended to otherwise unchanged input. A marker may name a case; if it is the only branch-specific output, computing it remains Level 1. **Selecting a treatment is Level 2.** It applies when a property of the work selects an additional operation or a separately specified form of that work beyond producing the derived value. For example, choosing between compact and expanded object forms based on the value's character count is Level 2, even if a marker is also recorded.

**Test question:** Could the reader complete the task correctly by performing the specified operations, deciding nothing except among equivalent alternatives under Section 7.4?

**Level 2: Retrieval and rule application.**

Once the reader identifies the relevant cases and facts, the sources determine every acceptable result. They do this through any of the following:

- stated rules;
- enumerated forms with stated selection criteria;
- thresholds;
- prescribed exception conditions;
- precedence rules;
- fixed consequence tests; or
- mappings from causes to prescribed repairs.

Without a credited method that does it for them, the reader must do one or more of the following:

- locate elements identifiable only by what they are or mean, such as identifiers, quoted strings, members of an established technical category (Section 4.4), or a construct described in a troubleshooting table;
- apply a stated distinction, condition, threshold, exception condition, or precedence rule to elements of the work, including a property the reader computes;
- select an option by a stated criterion; or
- retrieve a specific fact by searching a permitted lookup for the relevant entry.
- supply or recall an established domain fact, including a fixed tool operation, that the guide, lookups, and baseline do not provide.

**Test question:** Once every case and fact is correctly identified, do the sources determine the result?

**Level 3: Construction under fixed criteria.**

The sources settle the acceptance criteria. The criteria are:

- stated;
- complete for the task;
- mutually consistent; and
- not open to adjustment by the reader.

The sources do not determine the result's form. The reader must produce one, for example by composing, combining, restructuring, designing, or devising a repair whose form is open.

The task remains Level 3 when sources declare every conforming result equally acceptable. It also remains Level 3 when sources expressly leave the means to the reader.

**Test question:** Are the criteria settled by the sources, while the form of the result is left to the reader to produce?

**Level 4: Setting or reconciling criteria.**

Current sources affirmatively delegate to the reader part or all of an acceptance criterion or trade-off that they leave unsettled (Section 7.5). The reader decides what makes a result acceptable in that respect, and then selects or produces a result. Delegation may be partial. If sources fix some criteria and delegate others, the task is still Level 4.

**Test question:** Do current sources expressly leave it to the reader to decide part of what makes a result acceptable, with no stated rule that settles it?

Level 4 is the top of this scale. The rubric does not subdivide it.

### 7.3 Adjacent Boundaries

| Boundary | Deciding question | Lower side | Higher side |
| --- | --- | --- | --- |
| Not a reader task ↔ Level 1 | Must the reader perform any action? | No. The requirement is Excluded. | Yes. The task is at least Level 1. |
| Level 1 ↔ Level 2 | Without a credited method, must the reader interpret or classify elements, select a treatment by a property of the work, search a lookup, or supply or recall a fixed domain fact not provided by the guide or baseline? | No. Locations are mechanically evident, computations are fully specified, and choices are among equivalent alternatives. | Yes, and the sources then determine the result. |
| Level 2 ↔ Level 3 | After correct identification, do the sources determine the result? | Yes | No. The form is open under settled criteria. |
| Level 3 ↔ Level 4 | Do the sources affirmatively delegate an unsettled acceptance criterion or trade-off? | No. Stated rules settle the criteria, and any discretion concerns only the means. Those rules include thresholds, exceptions, and precedence. | Yes (Section 7.5) |

Sometimes criteria are missing, ambiguous, or inconsistent, and no source delegates them. If that gap could change the required result, acceptable-result set, or reader contribution, the task is **Insufficient evidence**, even if all supported readings would receive the same nominal level. It is not placed on either side of a boundary.

### 7.4 Equivalent Choices and Enumerated Options

- A choice among alternatives counts as execution only when each alternative’s complete form and target are supplied or mechanically derivable, and current sources establish that each independently suffices for the same required result. Apply Section 5.3 to establish method sufficiency and Sections 5.4–5.5 to select credited methods before assessing the remaining choice. A permission to use one of several named methods is governed by Section 5.3; it does not by itself establish equivalence of different complete result forms. Selecting by a property of the work or a stated rule is Level 2. A bare list without permission, selection criteria, or delegated authority does not establish an acceptable-result set; use Insufficient evidence when that gap is material.
- Throughout this rubric, explicit authorization of any listed complete result as independently sufficient counts as a statement of equivalence. Permission to use a method alone does not supply its result, target, or missing criteria.
- **Open equivalence is not Level 1.** A statement that every result meeting the criteria is equally acceptable supplies no result. The construction remains Level 3.
- **Selection by a stated criterion is Level 2.**
- **An enumerated list alone is not evidence of either.** Sometimes sources list options without stating that they are equivalent, without stating selection criteria, and without delegating the choice. The selection criteria are then unestablished. The task is Insufficient evidence if the gap could change which results are acceptable or the highest kind of contribution needed, even if each reading would receive the same nominal level.

### 7.5 Level 4: Delegation Versus Fixed Rules and Missing Evidence

Level 4 requires affirmative current-source evidence. The sources must assign the reader a decision about acceptability that the sources leave unsettled.

**Clear delegation.** Clear delegation exists when current sources do any of the following:

- expressly assign judgment about an acceptance criterion, exception standard, or trade-off that they leave unsettled, such as "the author decides whether the default would harm maintainability";
- name considerations or trade-offs and instruct the reader to balance them, without a settling rule;
- instruct the reader to reconcile named rules that conflict in the reader's situation, without stated precedence;
- provide a deviation mechanism whose invoking condition is expressly left to the reader's judgment; or
- instruct the reader to assess consequences against a standard that the reader must set.

**Fixed rules and discretion over means are not delegation.** The following never establish Level 4, even though the reader must determine whether they apply or how to meet them:

- fixed thresholds and limits;
- prescribed exception conditions and their recording requirements;
- precedence rules;
- deterministic consequence tests, such as checking compatibility against a fixed list of versions;
- a requirement to record a reason, on its own; and
- express discretion over how to satisfy settled criteria, such as "the author decides how to split the function."

Rate these by the operations they require under Section 7.2.

**Missing evidence is not delegation.** The following produce Insufficient evidence, never Level 4:

- silence about criteria;
- evaluative terms used without a definition and without an instruction that the reader decides their meaning, such as "clear," "appropriate," "consistent," or "non-obvious";
- terms whose governing category or standard current evidence does not establish (Section 4.4);
- rules that conflict without stated precedence and without an instruction to reconcile them;
- unexplained inconsistencies between sources; and
- the rater's belief that a skilled reader would naturally use judgment.

Apply the materiality rule in Section 3.1: missing information produces Insufficient evidence when it could change the required result, acceptable-result set, or reader contribution. A difference in acceptable results is material even when it does not change the nominal level. Missing information never establishes delegation. When the task's applicability, home unit, and boundaries are settled, missing information leaves it a member of its skill (Section 6.3).

If simultaneous requirements conflict so that no result can satisfy them, without stated precedence or delegated reconciliation, the task is Insufficient evidence. Requirements are simultaneous when current sources make each of them apply to the same result at the same time. They are alternative readings only when sources leave open which of mutually exclusive resolutions of a matter holds, such as audience, scope, applicability, or workflow, and each resolution is a satisfiable requirement on its own (Section 7.8). Do not treat the conflicting rules as alternative readings, even when each rule alone would produce the same level. A simultaneous conflict leaves no acceptable result to bound, so it supports no ceiling (Section 8.2).

A material scope contradiction (Section 4.2) is also not a set of alternative readings and supports no ceiling, even when one result could satisfy both statements.

### 7.6 Diagnostics, Causes, and Repairs

- **Location and exact repair supplied.** A credited diagnostic may supply the location and either the exact repair or a reference to the exact source entry that gives it. The task can then be Level 1.
- **Prescribed repairs.** If sources map reported causes to prescribed repairs, then locating or classifying the cause is Level 2.
- **Open repair form.** Level 3 applies when the repair form remains open under settled criteria. An automated check settles criteria only when its rule can be determined (Section 3.3, item 4).
- **Nothing determinable.** The task is Insufficient evidence in either of these cases:
  - sources state neither repairs nor acceptance criteria for repairs; or
  - the check's rule cannot be determined, and that could change the kind of repair required.
- **Assignment required.** Remediation counts only when it is assigned (Section 3.3).

### 7.7 Assigning a Task Level

1. Identify the task's result, audience, applicability, and basis.
2. Determine what the guide, the credited methods and lookups, and the baseline supply. Apply mandatory steps and workflow constraints first (Section 4.4 and Sections 5.3 to 5.5).
3. Identify the highest remaining kind of contribution and any operation or uncertainty that could change it (Section 7.2). Do not list routine subordinate steps that cannot affect the outcome, except that each supported reading's operations are recorded under Section 7.8.
4. Assign the **highest kind required**. Assign Level 4 only with clear delegation (Section 7.5).
5. Apply Section 7.8 when sources support several readings.
6. Record **Insufficient evidence** when missing information could change the required result, acceptable-result set, or reader contribution, or when simultaneous conflicting requirements leave no supported acceptable result. State what is missing, and give a ceiling only where Section 8.2 supports one.

The amount of work, number of files, or time required never raises a level. A task consisting only of mechanical operations and equivalent choices is Level 1 regardless of its size.

### 7.8 Several Supported Readings

Sources sometimes support more than one reading of a matter that affects a task:

- audience interpretations (Section 4.5);
- scope or applicability states that sources establish as mutually exclusive while leaving open which one governs, including an unresolved scope selection and readings that make a task unresolved (Sections 4.2 and 6.3); and
- remaining allowed workflows (Section 5.5).

Determine each ordinary task's outcome under each supported reading and record its remaining operations. For a disputed task partition, derive partition-specific tasks and outcomes only within every complete partition established by current sources and recorded under Section 6.3. Preserve established facts about incomplete alternatives and identify what remains unknown; do not treat them as complete partitions or invent task outcomes. A numeric task outcome may be stated unconditionally only when every remaining applicable possibility establishes the same task identity, required result, acceptable-result set, and numeric level. For an independently established task, report Insufficient evidence whenever Section 3.1 or 7.8 requires it; do not assign an outcome to an unestablished task or incomplete alternative. Otherwise record supported numeric outcomes by complete partition and disclose the task-level gap.

Supported readings are mutually exclusive alternatives: current sources leave open which reading holds, but exactly one can hold, and each must describe a coherent, satisfiable requirement supported by the sources. Requirements that sources make apply at the same time are not alternative readings; if they cannot be satisfied together, Section 7.5 applies instead. For workflow readings, include only workflows whose required task sets include this task under its applicability conditions. Omission from another workflow is not an outcome or missing evidence. If task inclusion or applicability is unresolved and could change its outcome, use Insufficient evidence.

A scope contradiction under Section 4.2 is not a supported reading. Its candidate resolutions identify possible placements only; they do not create task outcomes or a ceiling.

- **Same outcome.** If every reading establishes the same required result and the same acceptable-result set, and requires the same highest kind of contribution, assign that numeric level. Readings may still differ in routine operations, methods, or lookups within that kind, such as running different spelled-out commands, using different credited methods, or retrieving a fixed fact from different permitted lookups. Such differences are not material and never make the outcome Insufficient evidence. Record each reading and its operations with the task's evidence in the source-based assessment record. When the task is published, its remaining-contribution entry states those operations by reading under the single numeric outcome.
- **Material difference.** Readings differ materially when they establish different required results or acceptable-result sets, or require different highest kinds of contribution. A difference in required contribution is material only when it changes the highest kind required. A common numeric level alone does not resolve materially different acceptable results. When readings differ materially, the task is Insufficient evidence. Publish its outcome under each reading, and its ceiling only when Section 8.2 supports one.

Never consider a reading that sources do not support.

Outside the workflow-omission case in Section 5.5, item 4, record every source-supported no-additional-result alternative in the task-set entry under Section 6.3, even when the set is non-exhaustive. It has no task outcome. Call it an empty partition only when the set of complete task partitions is exhaustive. Assign a task-set ceiling only when the exhaustive complete partitions also have bounded outcomes under Section 8.2. Exclude a conjectured result only when neither current sources nor any source-supported partition assigns it. An assigned task with contradictory or unknown scope follows Section 4.2.

### 7.9 The Floor and Unused Levels

- **Level 1 is the floor.** Every task that receives a numeric level receives at least Level 1. This holds even when the baseline covers everything except performing the action. There is no level below 1.
- **Unused levels are allowed.** All four levels are defined whether or not a profile uses them. An empty level is not an evidence gap. Never move a task to fill an empty level.

## 8. Outcomes and Evidence States

### 8.1 Task Outcomes

**Level 1, Level 2, Level 3, or Level 4.** The task is in scope, current, and supported under Section 3.1. Record its outcome in the source-based assessment record. Publish it in the profile only as required by Section 10.

**Insufficient evidence.** The task is in scope and source-supported, but current evidence does not support a single level. Causes include:

- criteria that are missing, ambiguous, or inconsistent, without delegation;
- a material scope contradiction (Section 4.2);
- an enumerated list whose acceptable-result set is not established and whose acceptability criteria are not delegated to the reader;
- lookups, methods, or permissions that are unclear and material;
- outcomes that differ materially across supported readings (Section 7.8); and
- an assigned CI responsibility whose unclear scope or undeterminable rule could change the required result, acceptable-result set, or reader contribution.

These causes do not, by themselves, make a task unresolved. A task whose applicability, home unit, and boundaries are settled remains a member of its skill (Section 6.3).

Record the complete task outcome in the source-based assessment record. When Section 10 requires publication, the profile includes:

- the outcome "Insufficient evidence";
- a statement of what is missing, or the outcome under each reading; and
- its ceiling, or "None established."

It is never guessed or omitted from the source-based assessment record.

**Excluded.** The candidate is outside this profile's reader scope. Examples:

- it belongs to another audience;
- it is a check with no assigned responsibility, or a responsibility that is not assigned;
- it is guide-repository CI when contributors are not a profile audience; or
- it is a requirement that tooling fulfills with no reader action.

Excluded is a disposition, not a rating. Note exclusions in the working record. They may be noted collectively by source reason. They are omitted from the published profile.

**Retired.** This state applies when a profile is being revised and a task previously published in that profile, whether numeric or Insufficient evidence, has been removed from current sources or has changed materially.

- **Material change.** A change is material when it could change the result, conditions, audience, assigned responsibility, or support in a way that affects remaining contribution. Wording-only edits are not material.
- **No carry-over.** A materially changed requirement enters as a new task. It is grouped and rated from current sources only. No prior level carries over.
- **Not published.** Retired items are noted in the working record. They are never published or cited as current evidence.
- **No history for initial assessments.** An initial assessment does not reconstruct history.

### 8.2 Evidence-Supported Ceilings

A ceiling is the highest level that current evidence allows for a task with Insufficient evidence. A ceiling requires evidence that bounds the contribution needed for every acceptable result that current sources allow. Within one reading, that requires settled evidence about the reading's scope, task boundaries, and acceptable-result set. Across readings, it requires exhaustive bounded readings, as defined below. Do not infer a ceiling from unknown task scope or materially unsettled acceptance criteria. Record a ceiling only when one of these conditions supports it:

| Ceiling | Condition |
| --- | --- |
| Ceiling 1 | For an individual task, exhaustive bounded readings each establish Level 1, but Section 7.8 requires Insufficient evidence because they differ materially. For a disputed task set, the complete partitions are exhaustive and bounded, at least one actual alternative task exists, and every actual alternative task is numeric Level 1; an empty partition has no task outcome and does not defeat this set-level ceiling. |
| Ceiling 2 | Sources establish every acceptable result form, and either the selecting distinctions or criteria, or a prescribed repair for each cause. The only open question is whether some locating, classifying, or retrieval is supplied by a lookup, a method, or the baseline. |
| Ceiling 3 | Sources settle the acceptance criteria and delegate none. The result form may be open. The only open question involves, at most, construction. |
| Across readings | Under Section 7.8, the supported readings are exhaustive and bounded. The ceiling is the highest numeric level or ceiling among them. This applies even when the readings differ in applicability, task partition, or acceptable results. |

**Exhaustive bounded readings.** Readings qualify only when all of these hold:

- current sources establish the complete set of ways the matter can be resolved, so the recorded readings are the only source-supported readings. Examples are a source-defined closed set of allowed workflows, a source-defined closed set of mutually exclusive audience interpretations, or scope alternatives where current sources establish that exactly one scope state applies to the work and define the complete candidate set. A scope contradiction is not a bounded reading set and supports no ceiling, even when its candidate resolutions are individually bounded.
- the readings are mutually exclusive alternatives: exactly one of them can hold, and each is satisfiable on its own. Requirements that apply simultaneously but cannot all be satisfied are not readings; Section 7.5 governs them, and they support no ceiling; and
- each reading settles its own scope, applicability, task boundaries, and acceptable-result set, and gives the task a numeric level or a ceiling.

A difference in acceptable-result sets does not by itself prevent a ceiling when the supported readings are exhaustive and each result set is settled. The ceiling must cover the highest outcome across every reading. If even one reading leaves its acceptable-result set or criteria materially open, no ceiling is established.

**Unknown or unsettled matters are not bounded.** Record "None established" when sources leave scope or acceptance criteria unknown or materially unsettled instead of offering a closed set of readings. Examples are an undefined evaluative term, silence about criteria, and an unclear range of covered checks. Listing the interpretations a rater can imagine does not make an open question exhaustive.

**Task partitions.** When readings partition a disputed result set into different tasks (Section 6.3), apply the same test to every actual alternative task under every complete partition. For this calculation, an actual alternative task is a required result within the changed-result scope whose presence, identity, or boundaries vary among represented task partitions. Exclude independently omitted workflow-specific tasks under Section 5.5, item 4, from task-set ceiling inputs even when their presence varies. A task whose presence, required-result identity, and boundaries remain the same across all represented partitions but whose placement varies is not an actual alternative task; exclude it from the task-set ceiling, but retain its conditional placement effects under Section 8.3. Any actual alternative task remains a ceiling input even if its placement is uncertain. An empty partition (Section 6.3) counts toward exhaustiveness but has no task outcome and contributes no numeric value; it does not by itself defeat a ceiling. Every source-supported no-additional-result alternative must be recorded, including when the set is non-exhaustive; it does not make the set exhaustive or support a ceiling. If alternatives are not established as exhaustive and bounded, record “None established,” even when one supported alternative assigns no additional result. If the partitions are exhaustive and bounded, the task-set entry records the highest supported level or ceiling among actual alternative tasks. A finite symbolic family is exhaustive and bounded only when the source-supported representation covers every member and the ceiling conditions hold across the family; otherwise record “None established.” A task-set ceiling of 1 is supported when the complete partitions are exhaustive and bounded, at least one actual alternative task exists, and every actual alternative task has numeric Level 1. The individual-task rule that every reading establish Level 1 does not apply to the set, because an empty partition has no task outcome. For any other ceiling, apply the existing ceiling conditions to each actual alternative task. If any actual alternative task has Insufficient evidence with no ceiling, any actual alternative task has Level 4, or a partition is not exhaustive and bounded, record “None established.” If the highest supported value is 1 but any actual alternative task has only an individual ceiling of 1 rather than numeric Level 1, record “None established” for the set. Rate each invariant task under Sections 7.7–7.8 and 8.1–8.2 within each recorded complete partition. Preserve conditional task outcomes there when any remaining possibility is incomplete or could change the task outcome. Exclude invariant tasks and placement-only tasks whose presence, required-result identity, and boundaries remain unchanged across the represented partitions from the task-set ceiling. Do not exclude an actual alternative task solely because its placement also varies, and do not include independent workflow omissions in the changed-result ceiling. Apply Sections 6.3 and 8.3 to conditional candidate-group outcomes and publication. A task-set ceiling is not a rating and gives the set no numeric outcome.

- **Ceiling 1 is limited.** Record a ceiling of 1 only when Section 7.8 requires Insufficient evidence because exhaustive bounded readings differ materially and every reading establishes numeric Level 1. Each reading must supply the exact operation, its target, and a settled acceptable result (Section 7.2). A simultaneous conflict between Level 1 requirements, or unsettled method acceptability or criteria in any reading, supports no ceiling of 1. When the supported result and acceptable-result set are settled and meet Level 1, assign Level 1 instead of a ceiling. For a disputed task set, a ceiling of 1 is available only under the task-partition rule above. Do not require an empty partition to have a numeric outcome, and do not assign a ceiling of 1 if any actual alternative task is not numeric Level 1 or has materially unsettled criteria.
- **No ceiling of 4.** A ceiling of 4 would impose no limit. When the supported maximum would be 4, when any reading gives neither a numeric level nor a ceiling, or when the readings are not exhaustive and bounded, record "None established." For a disputed task set, apply these tests to the complete partitions and actual alternative tasks only. An empty partition counts toward exhaustiveness, has no task outcome, and does not trigger the missing-outcome condition. Assess invariant tasks separately.
- **Enumeration is not enough.** A list of options without selection criteria, a statement of equivalence, or affirmative delegation to set acceptability supports no ceiling. Its possible selection criteria are open, not a closed set of readings.
- If more than one ceiling applies to the same reading, record the lowest supported ceiling. Across readings, use the highest ceiling.

A ceiling is not a rating.

### 8.3 Skill Outcome

**Which tasks are considered.** Apply the ordinary derivation to stable published skill rows unaffected by partition uncertainty. Apply conditional derivation within recorded complete partitions only to stable skills or candidate groups affected by the partition dispute. Do not combine tasks across partitions or publish a conditional candidate group as a stable skill row. Consider ordinary unresolved tasks and partition-dependent placements only where they may affect the skill or candidate group under Section 6.3. A workflow-specific task set aside from partition accounting still contributes to a conditional skill or candidate-group outcome only in workflows that require it and only where its source-supported placement maps it to that group; its omission may change the outcome but does not create a task partition or task-set ceiling input. Include which independent workflow-specific tasks are source-required in each compatible workflow when deciding whether partition differences can affect an outcome. If that required-task set differs, derive each affected conditional outcome using only that workflow’s required tasks and the task outcomes, ceilings, and supported placements under readings compatible with that workflow. Do not use a task outcome collapsed across workflows in a workflow-specific group calculation; preserve the cross-workflow Section 7.8 task outcome separately. A workflow/group case with no required member task, no affecting ordinary unresolved task, and no applicable supported placement or combination has no conditional outcome or evidence gap and is excluded from unconditional outcome comparison; do not apply derivation step 1 to it. If no required member exists but an affecting supported placement or combination can change the group, the case is not empty: apply derivation step 1 and report Insufficient evidence due to the unresolved placement, without calculating M from an empty member set. If required member tasks exist but none has a numeric level, apply step 1. If partition uncertainty cannot affect a skill’s membership, grouping relationships, placements, task outcomes, applicable task ceilings, supported upper bounds, or the source-required set of independent workflow-specific tasks that contributes to its conditional outcome, do not recalculate that skill per partition.

Within each recorded complete partition, derive stable-skill and conditional candidate-group outcomes separately for each compatible workflow with required member tasks or an affecting supported placement or combination. Use only that workflow’s task outcomes, ceilings, and supported placement combinations, rated across readings compatible with that workflow. Keep any cross-workflow Section 7.8 task outcome separately in the task record; do not feed it into a workflow-specific group calculation. Apply steps 1–5 to each nonempty group/workflow case. Determine the unconditional skill outcome from the defined conditional results and every remaining applicable possibility under Section 6.3. For an incomplete alternative, use established placement facts to identify the skills or candidate groups it could affect, retain the outcome uncertainty, and do not calculate a conditional outcome for that incomplete alternative. Do not reapply steps 1–5 to task outcomes collapsed across partitions. Hypothetical placements, including partition-specific placements whose identity and boundaries are established within a partition, do not establish skill membership; their supported effects are included in conditional outcomes. Publish no skill row when group identity is not established. If identity is established but outcome is not, publish Insufficient evidence and show supported outcomes and remaining uncertainty. List determining tasks by partition when they differ.

**Upper bounds:**

| Task | Upper bound |
| --- | --- |
| Member task with Insufficient evidence | Its ceiling. If it has no ceiling, it has no upper bound. |
| Tasks with unresolved placement affecting this skill, including ordinary unresolved tasks and partition-dependent tasks whose identity and boundaries are established within a recorded complete partition | Within each applicable reading or recorded partition, consider jointly compatible placements and transitive combinations. In each resulting group, take the highest level or ceiling among its tasks. The upper bound is the highest across those readings within that partition. Ignore combinations that require incompatible readings or cross partitions. If a task that could affect the skill has neither a level nor a ceiling under a compatible reading, there is no upper bound. |

An ordinary unresolved task with a material scope contradiction or materially unknown scope under Section 4.2 provides no upper bound to any skill it could affect. Do not infer an upper bound from candidate resolutions or an incomplete set of scope readings. An immaterial scope contradiction does not itself remove an upper bound. Assess independent placement uncertainty and evidence gaps under Sections 6.3 and 8.3.

**Derivation steps:**

1. If no member task has a numeric level, the skill is **Insufficient evidence**.
2. Otherwise, let *M* be the highest member task level.
3. If *M* is 4, the skill is **Level 4**. List every member task with Insufficient evidence, and every affecting unresolved task, as evidence gaps.
4. Otherwise, consider every member task without a numeric level and every affecting unresolved task. If any of them has no upper bound, or an upper bound above *M*, the skill is **Insufficient evidence**.
5. Otherwise, the skill is **Level *M***. List those tasks as evidence gaps.

**Determining tasks:**

- **Numeric skill rating.** The determining tasks are the member tasks rated at *M*.
- **Insufficient evidence skill.** The determining tasks are the tasks that prevent a rating.

Do not publish a provisional overall number for an Insufficient evidence skill. Where Section 6.3 requires reading-specific skill outcomes, show them only as outcomes under their respective partitions, not as an overall rating. Retain every task outcome in the source-based assessment record. The profile shows the task outcomes required by Section 10.

### 8.4 Cross-Skill Prohibition

Skill outcomes are never aggregated, averaged, summed, counted by level, ranked, sorted by level, or otherwise compared across skills. A profile has no overall score.

### 8.5 State Summary

| State | Applies to | In assessment record | In profile | Is it a rating? |
| --- | --- | --- | --- | --- |
| Level 1–4 | Task, skill | Yes | Determining tasks and any task required by Section 10; every skill outcome | Yes |
| Insufficient evidence | Task, skill | Yes, with what is missing and any ceiling | When it determines a skill result, supplies an evidence gap, or affects a material unresolved reading | No. It is an evidence outcome. |
| Excluded | Candidate task | Yes | No | No |
| Retired | Previously published task, numeric or Insufficient evidence, during revision | Yes | No | No |

"Unresolved" is a placement or task-boundary status, not an outcome. Only the conditions in Section 6.3 create it; a missing classification or acceptance criterion alone does not. An ordinary unresolved task, whose placement alone is uncertain independently of the disputed partition, has its own outcome; a disputed task set is recorded once with conditional outcomes under every recorded complete partition and compatible workflow where they apply, states established facts and uncertainty for incomplete alternatives, has no numeric rating, and records a ceiling only under Section 8.2. A task whose placement remains uncertain independently of partition uncertainty remains ordinary unresolved work and is cross-referenced from each affected partition. A task whose established placement or supported candidate-placement set varies among complete partitions or between complete and source-supported incomplete alternatives appears once under Partition-dependent placement, with known placements or candidate placements and conditional outcomes only for complete partitions. When no complete partition is established, publish an independently established task in the task-set entry when its skill membership remains unsettled because of the partition dispute, including placement variation shown by an incomplete alternative; this does not suppress ordinary unresolved-task or determining-task publication otherwise required by these sections. A stable skill row references an invariant task only when its membership is established across every remaining task-partition possibility. Do not record an empty workflow/group case as Insufficient evidence; where no required member exists but an affecting supported placement can change the group, preserve the unresolved-placement evidence and report Insufficient evidence without calculating M from an empty member set. For conditional outcomes by workflow, use task outcomes and placements compatible with that workflow, and preserve cross-workflow Section 7.8 task outcomes separately.

## 9. Rating Procedure

1. **Collect current sources.** Gather the guide, normative examples, incorporated references with their incorporation statements, reader workflow documents, applicable contribution instructions, and check definitions. Record the source revision.
2. **Establish audiences and scope** (Sections 4.1 to 4.3). Create one profile per audience.
3. **Record each profile's setup.** Record the shared baseline and audience interpretations (Sections 4.4 and 4.5). Also record the permitted lookups, the mandatory methods, and any workflow constraints (Section 5).
4. **Identify tasks** (Section 6.1). Note exclusions in the working record, collectively where possible. When revising an existing profile, also note retirements.
5. **Group tasks into skills** (Section 6.2). For an initial profile or a fresh rating, form the task inventory and groupings from current authoritative sources and this rubric before consulting an earlier profile or scale. Do not use prior audience descriptions, skill boundaries, task lists, examples, ratings, or scale wording as inputs to that source-first assessment. After the independent inventory and grouping are complete, compare prior profiles only to identify omissions, retirements, and other revision bookkeeping; do not use that comparison to supply or rate tasks. Identify any unresolved tasks and their possible placements (Section 6.3). Freeze the supported groupings.
6. **Rate each task**, including unresolved tasks (Section 7.7).
7. **Resolve material placement effects** under Section 6.3, then derive each skill outcome (Section 8.3). Keep detailed combinations when they could change a published stable skill outcome or a conditional candidate-group outcome in a recorded complete partition.
8. **Publish the profile** (Section 10).
9. **Reassess when sources change.** Identify the tasks, grouping relationships, and profile assumptions that the change could affect. Reassess only those items under Sections 6 to 8, apply Section 8.1 to retirements, and update the source revision. Reassess the full profile only when evidence with profile-wide scope, such as a change to the audience, baseline, permitted lookups, shared methods, or workflow constraints, could affect every task.
   - Wording-only changes require no reassessment.

The working record must hold whatever can affect an outcome:

- exclusions;
- candidate placements, affected skills, and per-reading levels or ceilings of unresolved tasks;
- the complete finite partition set with citations to sources establishing each coherent result combination, or the source-supported symbolic representation with citations to its rule and range, or, when neither is possible, established facts and unresolved extent, plus available evidence about incomplete alternatives and what remains unknown;
- conditional task and candidate-group outcomes for each recorded complete partition and compatible workflow when they differ; empty workflow/group cases have no outcome or evidence gap;
- regrouping reasons; and
- retirements, during revision.

Raters may also keep ordinary derivation notes, such as lists of remaining operations. These notes need not be retained or published, except that each supported reading's operations for a task remain with that task's evidence in the source-based assessment record (Section 7.8). This includes partition-specific tasks in recorded complete partitions. For incomplete alternatives, record only source-established operations and state what remains unknown; do not invent operations. For task partitions, retain outcomes and supporting evidence for every recorded complete partition and the established facts and unknowns for incomplete alternatives as Section 6.3 requires.
No separate ledger format is required. Keep only the evidence and notes needed to support the profile and update affected items.

## 10. Reusable Reader-Profile Structure

The structure below prescribes **fields only**. It does not prescribe skill names, categories, the number of skills, or ratings. Those come from each guide's own evidence. Use a compact table or task blocks, whichever reads better; include each field once, and refer to task rows for evidence gaps instead of repeating their explanation. Text in angle brackets is a placeholder.

```markdown
# Reader Profile: `<guide title as stated in the guide>`

## Profile Scope

- **Rubric:** [Reader Capability Rubric for Technical Style Guides](reader-skill-rating-scale.md), Version 1.0.20270101.0
- **Guide sources:** `<repository-relative path(s)>`
- **Incorporated external sources:** `<identified public title and link when supplied; otherwise repository statement and any missing identity details; incorporation or assignment statement with path and heading, or None>`
- **Source revision:** `<revision identifier or date>`
- **Reader audience:** `<audience as stated, with citation, or Not stated in sources>`
- **Audience interpretations considered:** `<Minimal baseline only, or each source-supported interpretation with citations>`
- **Applicability conditions:** `<profile-wide conditions, with citation | "Guide's stated scope">`
- **Shared baseline:** `<Minimal baseline, or minimal baseline plus source-established prerequisites with citations>`
- **Permitted lookups:** `<each marked "Default" or cited as an explicit permission>`
- **Lookups not permitted:** `<each with citation, or None stated>`
- **Mandatory methods and workflow constraints:** `<each with citation, or None stated>`

## Skills

### Skill: `<repository-specific skill name>`

- **Applicability conditions:** `<same as profile, or narrower conditions with citation>`
- **Grouping basis:** `<home unit(s); any shared-result, shared-workflow, or dependency relationship, with citation>`
- **Skill rating:** `<Level 1, Level 2, Level 3, Level 4, or Insufficient evidence>`
- **Determining tasks:** `<tasks rated at the skill's level by reading, if needed | tasks preventing a rating>`
- **Evidence gaps:** `<affected task statements; explain missing information in each task entry | "None">`

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| `<statement; result>` | `<Level n or Insufficient evidence; ceiling if applicable>` | `<basis: Guide-based, CI-only, or Mixed by branch; assignment source and criteria sources cited separately per Section 3.5; affecting lookups or methods>` | `<remaining operations and decisions, by reading when supported readings differ; what is missing; or the outcome under each reading>` |

<!-- Repeat the Skill section for each skill. -->

## Unresolved Tasks and Task Sets

<!-- List unresolved tasks. For boundary ambiguity, use one row for the complete disputed task set. Write "None" if empty. -->

For ordinary unresolved tasks, list every supported candidate placement and every affected stable skill. Include detailed combination calculations only for placements that could change a skill outcome. For task sets, enumerate every complete task partition when the set is finite or provide the source-supported symbolic representation required by Section 6.3. If neither is possible, state established facts and unresolved extent without claiming exhaustive coverage. For each recorded complete partition, cite sources establishing its required-result identities and boundaries as one coherent combination; shared citations may be referenced. For a symbolic family, cite the source-supported rule and state its represented range. List conditional task and candidate-group outcomes for each recorded complete partition or represented family, by compatible workflow when they differ. Use workflow-compatible task outcomes and placements for conditional skill/group calculations; preserve the cross-workflow Section 7.8 task outcome separately. Do not record empty workflow/group cases as Insufficient evidence. For incomplete alternatives, report established placement or candidate-placement facts and what remains unknown, but do not invent a complete group or conditional outcome. When no complete partition is established, publish each independently established task whose skill membership remains unsettled because of the partition dispute once in the task-set entry, including when placement variation is supported only by an incomplete alternative; state its unconditional task outcome only as Sections 3.1 and 7.8 support it. State known facts and remaining uncertainty without inventing complete partitions or outcomes. List invariant tasks under the conditions in Section 6.3. Derive candidate-group outcomes within each recorded complete partition before comparing them. Never publish alternatives or displaced invariant tasks as stable skill members. When no candidate placement is supported, state “No placement established,” cite the source or sources that leave applicability or the home unit unresolved, and do not list the task as affecting any skill. Show each source-supported no-additional-result alternative as “No additional result,” with citations, and say whether the alternatives are exhaustive. It has no task outcome or evidence gap. If the alternatives are not exhaustive, state “None established” for the task-set ceiling.

| Task or disputed task set | Outcome and ceiling, or task-set status | Why unresolved | Evidence, basis, and citations | Invariant tasks and outcomes, once | Partition tasks, remaining contribution, evidence, and candidate skill outcomes by reading |
| --- | --- | --- | --- | --- | --- |
| `<statement; result, or disputed result set>` | `<Level n or Insufficient evidence; ceiling if applicable, or unresolved task boundaries with task-set ceiling or None established>` | `<unsettled applicability, including when no candidate placement is established, undetermined home unit, or disputed task partition; a missing criterion alone is not a reason>` | `<basis: Guide-based, CI-only, or Mixed by branch; citations; affecting lookups or methods>` | `<None, or affected invariant task statements, results, basis, citations, remaining contribution, and outcomes under each reading>` | `<alternative task statements, remaining contribution or gap, supporting citations, task outcomes, candidate groups and conditional outcomes for each recorded complete partition and compatible workflow when they differ; preserve cross-workflow Section 7.8 task outcomes separately; leave empty workflow/group cases without an outcome or evidence gap; if represented symbolically, state the range and rule; reference invariant tasks by statement>` |

## Interpretation Notes

Each level names the highest kind of contribution that current sources leave to
a typical member of this audience for a task's result. See the linked rubric for
complete definitions. A task may also require lower kinds of contribution.

| Level | Kind of contribution | What remains for the reader |
| --- | --- | --- |
| 1 | Execute specified operations | Carry out fully specified mechanical steps, including a choice among complete alternatives that sources declare equally acceptable. |
| 2 | Retrieve or apply rules | Locate or classify cases, retrieve or recall fixed facts, and apply stated rules. |
| 3 | Construct under fixed criteria | Produce a result whose form is open while sources settle its acceptance criteria. |
| 4 | Set or reconcile criteria | Decide an acceptance criterion only when current sources affirmatively delegate it. Missing or ambiguous criteria mean Insufficient evidence when they could change the result, acceptable-result set, or reader contribution; they never establish delegation. |

- **Insufficient evidence:** Current sources do not support a single level. The
  row states what is missing. A ceiling is the highest level that current
  evidence allows. A ceiling is not a rating.
- **Unresolved task:** An ordinary task whose applicability or home unit is
  unsettled, so it cannot yet be placed in a skill, or a task set whose
  required-result partition is uncertain. A stable skill lists an ordinary
  unresolved task only when it could affect that skill. A task with a settled
  placement and a missing criterion is an ordinary Insufficient evidence
  member task.
- **Skill rating:** Apply Section 8.3. A workflow/group case with no required member task, no affecting ordinary unresolved task, and no applicable supported placement or combination has no conditional outcome or evidence gap and is excluded from unconditional outcome comparison; do not apply derivation step 1 to it. If no required member exists but an affecting supported placement or combination can change the group, the case is not empty: report Insufficient evidence due to the unresolved placement and do not calculate M from an empty member set. When one or more required member tasks exist but none has a numeric level, rate that applicable skill outcome Insufficient evidence. Otherwise, let *M* be the highest numeric member-task level. For a member task with Insufficient evidence, its upper bound is its ceiling, if any. For affecting ordinary unresolved tasks, consider jointly compatible placements and transitive combinations under each reading. In each resulting group, take the highest task level or ceiling; the skill's upper bound is the highest across readings. An affecting task with no level or ceiling under a compatible reading, or a material scope contradiction or materially unknown scope under Section 4.2, gives no upper bound. If *M* is 4, rate the skill Level 4 and list every member task with Insufficient evidence and every affecting unresolved task as evidence gaps. If *M* is below 4, rate the skill Level *M* only when every member task without a numeric level and every affecting unresolved task has an upper bound no higher than *M*; otherwise rate it Insufficient evidence. For partition uncertainty, calculate conditional skill and candidate-group outcomes separately within each recorded complete partition. Within each partition, skip only empty workflow/group cases as defined in Section 8.3. If no required member exists but an affecting supported placement or combination can change the group, report Insufficient evidence due to that unresolved placement and do not calculate M from an empty member set. For conditional outcomes by workflow, use only task outcomes, ceilings, and supported placements from readings compatible with that workflow; preserve the cross-workflow Section 7.8 task outcome separately. Apply Section 8.3 steps 1–5 to each nonempty group/workflow case, including step 1 when required members exist but none is numeric. Then determine an unconditional skill outcome from the defined conditional results and every remaining applicable possibility under Section 6.3. Do not reapply those steps to task outcomes collapsed across partitions. Determine identity from established member tasks across those partitions; hypothetical ordinary unresolved placements affect outcomes under Section 8.3 but do not change published membership. Publish no skill row unless its name, home units, applicability, and complete established member-task set are established across every remaining task-partition possibility. For an established skill, publish a numeric level only when every remaining applicable possibility establishes the same outcome; otherwise publish Insufficient evidence, show supported outcomes by recorded partition, and state what remains unknown. List determining tasks and evidence gaps under Section 8.3.
- **Unused levels:** A level with no tasks is not a gap.
- **Limits:** Ratings do not rate any person, and do not indicate difficulty,
  effort, or time. Equal numbers do not mean equivalent tasks. Ratings are not
  comparable across skills, profiles, repositories, or domains, and must not be
  aggregated, averaged, or ranked.
```

**Publication rules:**

- Use the table for concise entries. When citations or explanations make a table hard to read, use task blocks with the same fields. Do not repeat an evidence-gap explanation in more than one place.
- Refer to tasks by their statements. A profile may also use task IDs when it defines or links each ID to its statement.
- Every current task outcome and its full evidence remain in the source-based assessment record. Publish every task that determines a skill outcome, every Insufficient evidence task that affects a skill, and each material unresolved task set with its supported alternatives. A numeric task below the skill maximum may be omitted when it neither changes a skill outcome nor supplies an evidence gap, except when Section 6.3 requires its publication in the task-set entry. Do not repeat task details across the profile; use a clear task ID or exact statement to cross-reference them.
- Follow Section 3.5 for citations.
- Omit Excluded and Retired items.
- Never list an unresolved task as a member of a skill.
- Publish a separate profile for each audience.

## 11. Examples

All examples are language-neutral. Phrases such as "the named formatter," "a unit," or "a value" stand for whatever the domain uses. Paths are placeholders.

Unless an example says otherwise:

- the audience is authors of covered files;
- the shared baseline is the minimal baseline; and
- the lookups are the defaults.

### 11.1 Task Boundaries and Grouping

**One result, several operations.**

- **Source facts:**
  - `docs/style/links.md`, "External links," says: "Run `<link command>` on your change. Replace each link it reports as dead with the replacement in the Table 9 row that the report names."
  - The command is spelled out in `docs/submitting.md`.
  - Each report entry gives the dead link's location and a Table 9 row number.
- **Boundary:** Running the command, going to the reported links, and replacing them all serve one result: every reported dead link is replaced by its Table 9 replacement. This is one task.
- **Outcome:** Level 1. The tool supplies the locations and the exact table entries.
- **If sources added a separate requirement:** Suppose sources also required "List every dead link in the change description." That list would be independently required, so it would be a second task.

**Separate checks of one output.**

- **Source facts:**
  - `docs/style/entries.md`, "Status field," has separate subsections "Public entries" and "Private entries." Together they say: "Each entry has one `status` field. For a public entry, write `PUBLIC`. For a private entry, write one sentence stating the owner and the expiry date."
  - `.ci/checks.yml` has one check for each branch.
- **Boundary:** One task. The branches prescribe mutually exclusive forms of the same field; the parent "Status field" unit is the home unit. Separate checks do not change the result boundary.
- **Outcome:** Level 3. Composing the private-entry sentence under fixed content criteria governs.

**Several assessable properties in one file.**

- **Source facts:** A JSON guide has separate headings for alphabetic key order, date format, and public-property descriptions. Each states a distinct requirement that can be assessed separately. All apply to the same JSON file, and the sources establish no shared result, workflow, or dependency.
- **Boundary:** Three tasks. Separate delivery is not required for a property to be a task.
- **Grouping:** Each task has its own heading as its home unit, so they form separate skills unless another source establishes a relationship.

**A narrower restatement does not create a duplicate task.**

- **Source facts:** A guide requires every configuration file in a change to use the named header. A subsection repeats that exact header requirement for files in a deployment directory. Neither source adds a different result, criterion, method, or assigned responsibility.
- **Boundary and home unit:** Record one task with the broader applicability. Use the unit that defines the complete requirement as its home unit and cite the narrower restatement as supporting evidence.
- **Contrast:** If the narrower subsection also requires a deployment-specific validation result, that distinct result is a separate task.
- **Restrictive wording in the subsection:** If the subsection said "This header rule applies only to files in the deployment directory," its "only" would limit the subsection's own statement (Section 4.2, restrictive words). It does not reach the broader requirement, so no scope conflict arises and the outcome is unchanged.

**Whole-work applicability takes precedence over item branches.**

- **Source facts:** `docs/style/published-packages.md`, "Dependency versions," requires the exact pinned form shown in Table 2 for every dependency in a change that publishes a package. `docs/style/local-scripts.md`, "Dependency versions," requires the exact unpinned form shown in Table 3 for every dependency in a change to a standalone local script. Each condition applies to the whole change.
- **Boundary:** Two tasks with different whole-work applicability conditions. They are not two branches of one task in the same change.
- **Skills:** `Package dependency versions` applies to package-publishing changes. `Local script dependency versions` applies to standalone-script changes. Keep the skills separate even though they address the same property. Both are Level 2 because the reader must locate dependencies by meaning; the source supplies the required version form.

**Branches in separate documents within one work unit.**

- **Source facts:** One dependency manifest may contain entries for both runtime and development use, and each entry has exactly one `role` value. `docs/style/runtime-dependencies.md`, "Runtime entries," says to pin the version for entries whose role is runtime. `docs/style/development-dependencies.md`, "Development entries," says to use the wildcard form for entries whose role is development-only.
- **Boundary:** One task: set the version field for every entry in the manifest. The role is classified per entry, so it is a distinction within the task, not whole-manifest applicability.
- **Home unit:** The two most-specific sections form one composite home unit because no common enclosing source unit exists. Cite both sections.
- **Grouping and outcome:** The composite home unit forms one skill under the applicability condition "changes to a dependency manifest." The reader identifies each entry's role and applies its stated form, so the task and skill are Level 2.

**Guide-based and CI-only branches of one field.**

- **Source facts:** `docs/style/entries.md`, "Status field," requires the literal `PUBLIC` for each public entry. `docs/submitting.md`, "Before submitting," assigns remediation for the private-status check. `.ci/private-status.json` defines the private branch as one sentence with owner and expiry; the submitting instructions permit readers to use that definition.
- **Boundary:** One task sets the status field for each entry in one manifest. Public and private entries are mutually exclusive branches of that result. The task basis is Mixed: the public branch is Guide-based and the private branch is CI-only.
- **Home unit:** The composite home unit contains `docs/style/entries.md`, "Status field," and `docs/submitting.md`, "Before submitting." The schema is CI evidence, not a home unit.
- **Skill and outcome:** The task belongs to one skill under the shared manifest applicability. Classifying entries is Level 2; composing the private sentence under fixed criteria is Level 3, so the task and skill are Level 3. Its complete composite home-unit set is `{docs/style/entries.md, Status field; docs/submitting.md, Before submitting}`. A second Mixed field with this same complete set joins the skill when audience and applicability match, even if a different check definition supplies its CI evidence. A CI-only field assigned only in `Before submitting` has the smaller home set `{docs/submitting.md, Before submitting}` and forms a separate default group unless a source establishes a shared result, workflow, or dependency.

**Default grouping follows the most specific units.**

- **Source facts:** `docs/style/settings.md`, "Settings files," states the purpose "keep settings uniform for automated loading." Its three subsections each impose a separately assessable obligation, share the same applicability, and have no source-established shared result, workflow, or dependency:
  - "Key ordering"
  - "Value representation"
  - "Environment overrides"
- **Default:** three skills. The parent heading's purpose does not combine them.
- **If a dependency exists:** Suppose "Environment overrides" says: "Derive each override file from the base file as ordered under Key ordering." The ordered base file is a stated input to the override task. That dependency combines "Key ordering" and "Environment overrides." "Value representation" stays separate.

**Classification is not applicability.**

- **A condition on an element:** "When a value contains any character from the set in Table 2, use form B. Otherwise, use form A." This condition concerns individual values. Applying it is part of the task.
- **A condition on the whole work:** "Projects that publish a reusable module pin every dependency." This condition concerns the project. It is an applicability condition.

**Unit of work.** When a source requires one result for each file in a change, the change is the work and the files are elements within it. Treat each file as a separate unit only when sources require each file as a separately delivered result. If supported readings change task boundaries, record one disputed task set under Section 6.3. Use Section 7.8 when the task identities stay the same across readings.

**Unheaded documents.** If a guide consists of unheaded paragraphs, the document is the fallback home unit. Requirements about independently required results in that document form tasks under Section 6.1 and group under Section 6.2.

**Uncertain task partition with an invariant task.**

- **Source facts:** The “Submission work” section contains one table with the requirements below and is the home unit for every task. It says the submission uses exactly one of two modes, no other mode is allowed, and the available sources do not identify which mode is selected. Under separate-file mode, exactly one separately delivered public file requires one header and exactly one separately delivered private file requires one header. Their public or private classifications and insertion targets are supplied directly. The public header uses the exact Example 5 header; the private header is composed under fixed criteria. Under batch mode, the source imposes one joint acceptance requirement on the combined header content, leaves its form open under fixed criteria, and imposes no independently assessable obligation on either field. Every submission also requires copying the supplied Example 6 release notice unchanged into its release-notice field. Audience and applicability are identical under both modes.
- **Reading A — separate files:** The public-header task is Level 1, the private-header task is Level 3, and the invariant release-notice task is Level 1. The tasks share one home unit, audience, and applicability, so the candidate group contains all three tasks and has a conditional Level 3 outcome.
- **Reading B — batch:** One combined header task is Level 3, and the same release-notice task is Level 1. The tasks share the same home unit, audience, and applicability, so the candidate group contains both tasks and has a conditional Level 3 outcome.
- **Publication:** Use one task-set entry. List the release notice once with its ordinary evidence and Level 1 outcome, then reference it in both recorded partitions. The candidate group is not a stable skill because its complete member set changes. Do not publish it as a stable skill row. Show the alternative header tasks and conditional group outcomes by partition.
- **Contrast: placement uncertainty only.** If the header task had the same statement and result under both modes and only its home unit were disputed, it would be an ordinary unresolved task with its own outcome (Section 11.4), not part of a task set.
- **Task-set ceiling:** 3. The source establishes the two complete modes as exhaustive, every actual alternative task has a numeric level, and the highest is Level 3. The ceiling is not a rating.

**Partition that omits a result.** `docs/style/changes.md`, “Change summary,” requires a change summary with the Section 4 elements; composing it is Level 3. `docs/style/migration.md`, “Migration notes,” is the home unit for the disputed notice result and says: “The maintainers have adopted exactly one of two policies, recorded outside this guide. Under policy P, copy the Example 8 notice unchanged to the end of each change description. Under policy Q, no notice is required. Authors do not choose the policy.” Under P, the notice is one alternative Level 1 task and the conditional `Migration notes` candidate skill is Level 1. Under Q, the disputed task set has an empty partition: “No additional result,” and no candidate skill. Publish one task-set entry with both complete partitions and citations; do not give the omitted notice an outcome in Q. `Migration notes` is unstable and is not published. `Change summary` is stable and remains Level 3. The task-set ceiling is 1 because the policies are exhaustive and the only actual alternative task is Level 1. If the source instead required “an appropriate migration note” without criteria or a policy omitting the result, the task would exist with Insufficient evidence; that is not an empty partition.

**Supported absence in a non-exhaustive set.** The `Migration notes` section is the home unit. The guide says: “An external authority selects exactly one policy. Under policy A, append the supplied notice to each change description. Under policy B, no additional notice is required. Other policies may also be selected; their requirements are not stated here. Authors do not select the policy.” Under A, record the Level 1 notice task and the conditional `Migration notes` candidate-group outcome of Level 1. Under B, record “No additional result” with no candidate group. State that the alternatives are not exhaustive because other policies may apply. Do not invent an outcome for those other policies or publish the unstable candidate as a skill. The task-set ceiling is “None established” because the complete set is not known.

### 11.2 Numeric Levels

**Boundary contrasts.** In each of the following, no credited tool performs the distinction unless one is stated.

| Source rule | Outcome | Reason |
| --- | --- | --- |
| "Replace every literal occurrence of the character sequence `OLD` with `NEW`." | Level 1 | The locations come from literal matching, and the replacement is fixed. |
| "Replace every occurrence of `OLD` outside quoted strings with `NEW`." | Level 2 | Recognizing quoted strings requires interpreting the domain's syntax. |
| "Replace every occurrence of `OLD` that denotes the deprecated identifier with `NEW`." | Level 2 | Each occurrence must be classified by meaning. |
| "Replace every dynamically scoped reference with the explicit form in Example 3." The guide does not define the term, and no permitted lookup supplies it. | Level 2 | The term names a category that the domain's official specification defines. Recognizing its members remains with the reader. |
| "Replace every unsafe reference with the explicit form in Example 3." "Unsafe" is undefined and not delegated. | Insufficient evidence. Ceiling: None established. | No source establishes which references qualify, so the acceptable-result set is unknown. The task's placement is settled, so it is a member task, not an unresolved task (Section 11.4). |
| "For each value listed one per line in `ids.txt`, compute the check digit using the steps in Section 4, and append it to the line." | Level 1 | The locations are given lines, and the algorithm computes its own derived value. |
| "Use the compact object form for each serialized value up to 80 characters. Use the expanded object form above 80 characters." | Level 2 | A property selects a separately specified representation of the work. |
| "For each serialized value listed one per line in `ids.txt`, count its characters and append marker `L` above 80 or `S` otherwise. Leave the value unchanged." | Level 1 | The input locations are supplied. The computed marker is the only branch-specific output; the value itself receives no other treatment. |
| "For each version in Table 10, run `<build command> --version <v>`, and attach the results." | Level 1 | This is a consequence test against a fixed list, done by spelled-out commands. It is not Level 4. |
| "Add a caption to every table that lacks one. The caption states the table's subject and units in at most one sentence." | Level 3 | Locating tables is Level 2. Composing captions under fixed content criteria is Level 3, and the highest kind governs. Declaring every conforming caption equally acceptable would not lower this. |

**Level 1: fully specified task.** The guide supplies `<formatter command>` with configuration, targets every changed file, and forbids editing its output. Run it: Level 1. If it only names the formatter, retrieving its invocation is Level 2 (Section 7.2).

**Level 1: equivalent choices.** The guide supplies two complete license lines and accepts either without distinction. Choosing one is Level 1.

**Level 1: credited diagnostic.** A guide requires every ASCII identifier in changed files to be lowercase. The submitting instructions supply the literal command `lint --changed-files`, target every changed file, and state that the diagnostic reports every non-lowercase identifier's location and exact replacement. Running the command and applying its reported replacements is Level 1. Without the supplied command, retrieving the fixed invocation is Level 2; without the diagnostic, locating and classifying identifiers is Level 2.

**Level 2: locate by meaning.** A guide defines literal values and gives a table selecting form B when a listed character occurs, form A otherwise. The reader must locate values in domain syntax and apply the stated distinction; the result is Level 2.

**Level 2: prescribed repair.** A validator reports an error code and file; troubleshooting maps each code to its triggering construct and one repair. The reader locates and classifies the construct, so the task is Level 2.

**Level 3: restructure under fixed criteria.** A guide sets independent line-count, parameter-count, and duplication limits, assigns authors to meet them, and leaves the structure open. Each property is a task; they share one skill because they share a home unit. Designing a compliant structure is Level 3. Letting authors choose the means does not change the fixed criteria.

**Level 3: open repair form (CI-only).** The guide assigns authors to make unit tests pass by changing their code. CI exposes test definitions and failure messages, but no source maps failures to repairs. Criteria are fixed; readers must trace causes and devise changes, so the task is Level 3. If test definitions and criteria were unavailable, it would be Insufficient evidence.

**Level 4: clear delegation.** The guide lets authors decide whether a default pattern would make results harder to maintain for expected consumers. It supplies two equally acceptable alternatives and asks for a reason. Selecting the pattern is Level 4 because the author judges the stated condition. Recording a reason is a separate task with no acceptance criterion, so it is Insufficient evidence; the reason gap does not lower the skill's Level 4 outcome.

**Conflict without delegation.** One guide requires `imports begin` on every file's first line; another forbids it there. Both apply and cannot be satisfied, so this is a simultaneous conflict, not alternative readings (Section 7.5). Without precedence, rate Insufficient evidence with no ceiling.

### 11.3 Task and Skill Evidence States

**Task: Insufficient evidence.**

- **Source facts:** `docs/style/general.md` says: "Follow the project's naming conventions." No source defines or locates the conventions, names a check, or delegates the conventions to authors.
- **Outcome:** Insufficient evidence.
- **Ceiling:** None established.
- **Placement:** The requirement applies throughout the guide's stated scope, and its home unit is `docs/style/general.md`. It is an ordinary member task of that unit's skill. The undefined conventions leave its criteria unsettled; they do not make it unresolved.

**Skill with a numeric rating.**

- **Grouping basis:** home unit `docs/style/config.md`, "Configuration files," which has no subsections. Each row below states one separately assessable obligation; all apply to the same files.

| Task source fact | Remaining contribution | Outcome |
| --- | --- | --- |
| "Run `<validator command>` on each changed configuration file and attach its output." The validator's rules are not published. No source assigns fixing findings. | Running and attaching. This is a run-only task, so it is Guide-based; the unknown rules cannot change this. | Level 1 |
| "Order keys in each section: first the keys listed in Table 1, in the table's order; then all other keys, alphabetically." | Locating keys and classifying each one as listed or not | Level 2 |
| "Write each value in the form that Table 2 gives for its type." | Classifying each value's type | Level 2 |

- **Skill rating:** Level 2.
- **Determining tasks:** both Level 2 tasks.
- **Evidence gaps:** None.

**Skill with a bounded evidence gap.**

- **Grouping basis:** home unit `docs/style/values.md`, "Value forms."
- **Rated task:** the literal-form task from Section 11.2, at Level 2.
- **Date task:**
  - Table 3 gives one date form for user-visible text and one date form for all other text. The guide states how to tell these contexts apart.
  - `docs/submitting.md` spells out `<date-check command>`, says that authors may run it locally on the change, and makes the CI report visible to them. It reports exact locations and replacements. No source establishes whether it covers every date in a change.
  - If it covers every date, the task is Level 1. Otherwise, the reader must locate and classify the remaining dates, which is Level 2.
  - **Outcome:** Insufficient evidence.
  - **Ceiling:** 2.
- **Skill rating:** Level 2. The date task is listed as an evidence gap, with the missing checker information.

**Insufficient evidence skill: no rated tasks.**

- **Grouping basis:** home unit `docs/style/environments.md`, "Environment configuration," which states both tasks.
- **Task 1:** "Keep configuration values consistent across environments." "Consistent" is undefined and is not delegated.
  - **Outcome:** Insufficient evidence.
  - **Ceiling:** None established.
- **Task 2:** "Make the environment schema check pass."
  - The check applies a schema fetched from an undocumented location. Neither its reports nor any source states what the schema requires.
  - Remediation is assigned, but the reader cannot determine whether a finding calls for an exact value, a prescribed form, or open construction (Section 3.3, item 4).
  - **Outcome:** Insufficient evidence.
  - **Ceiling:** None established.
- **Skill outcome:** Insufficient evidence.

**Insufficient evidence skill: an unrated task could exceed the maximum.**

- **Grouping basis:** home unit `docs/style/file-docs.md`, "File documentation."
- **Task 1:** "Begin each new file with the license line exactly as shown in Example 1."
  - **Outcome:** Level 1.
- **Task 2:** "After the license line, insert the documentation block template from Example 2. Keep its fixed text unchanged, and fill the `File:` field with the file's name."
  - **Outcome:** Level 1.
- **Task 3:** "In the template's `Behavior notes:` field, document any non-obvious behavior of the file." "Non-obvious" is undefined and is not delegated.
  - **Outcome:** Insufficient evidence.
  - **Ceiling:** None established.
  - **Why it is a separate task:** It is a separately stated requirement with its own acceptance. The template designates the field as editable, so the task does not conflict with Task 2.
- **Skill outcome:** Insufficient evidence.
- **Determining task:** Task 3.
- **Publication:** No provisional number is published.

**Optional conduct with its own obligations.**

- **Grouping basis:** home unit `docs/style/suppressions.md`, "Suppressing checks," which has no subsections. The tasks below apply when the author chooses to suppress a covered finding. Whether to suppress a given finding is a case within the work, not an applicability condition.
- **Alternative route:** `docs/tools/linter.md` states that the linter's fix mode, run by a command in `docs/submitting.md`, applies an exact repair for every finding. Authors can therefore always resolve findings without suppressing.
- **Task 1:** "You may suppress a check finding in your change only when you judge that complying would harm readability more than the risks listed in Section 6.1 would harm reliability. The author makes this judgment." This is the Level 4 decision about whether to suppress.
- **Task 2:** "Use the single-line suppression form for a suppression that covers one line, and the block form for a suppression that covers more than one line, as shown in Table 6." Outcome: Level 2.
- **Task 3:** "For each suppression, write the fixed word `suppress` in the comment to record the selected action; do not add an explanation." This separately required record copies the fixed result of Task 1, so its outcome is Level 1.
- **Task 4:** "In a separate free-text reason field in the suppression record, write a concise reason for the suppression." "Concise" is undefined and is not delegated. Outcome: Insufficient evidence. Ceiling: None established.
- **Why these tasks are rated:** Suppression is optional, but sources impose requirements on it. Those requirements apply whenever the author suppresses (Section 6.1, item 5). The code-comment record task is separate from the decision task; its exact fixed one-word content makes it Level 1. The separate free-text reason varies, and the undefined concision criterion leaves the acceptable results unsettled. A numeric level cannot be supported even though every reading requires composing a reason. This task is Insufficient evidence, as in Section 11.2.
- **Contrast:** Suppose sources said only "Resolve each finding with the fix mode or by hand." Hand repair would then be an optional route to the same result. It would not count.
- **Skill rating:** Level 4.
- **Determining task:** Task 1.
- **Evidence gap:** Task 4, with its missing criteria.

### 11.4 Unresolved Tasks

**A missing classification criterion is not unresolved placement.**

- **Source facts:** `docs/style/references.md`, "Reference forms," applies throughout the guide's stated scope and says: "Replace every unsafe reference with the explicit form in Example 3." "Unsafe" is undefined and not delegated.
- **Disposition:** The task's applicability, home unit, and boundaries are the same under every reading. Which references count as unsafe is a classification inside the task (Section 6.1, item 4), not an applicability condition. The task is a member of the `Reference forms` skill with Insufficient evidence and ceiling None established. It does not appear in Unresolved Tasks, and the skill outcome follows Section 8.3.

**Scope conflict.**

- **Skill F:** home unit `docs/style/dependencies.md`, "Declaring dependencies." It applies to all projects. Its tasks are Level 1. *M* = 1.
- **Skill G:** home unit `docs/style/publishing.md`, "Publishing modules." That page applies to projects that publish a reusable module. Its tasks are Level 1. *M* = 1.
- **Statement in `publishing.md`:** "Dependency pinning applies only to projects that publish a reusable module; this limit also governs the pinning rule in `docs/style/dependencies.md`, 'Declaring dependencies.' Generate pins with `<publish tool> lock`. It writes each external dependency's version as recorded in `deps.lock`, in the Table 7 form. Do not edit its output."
- **Statement in `dependencies.md`:** "Every project pins each external dependency to the exact version recorded for it in `deps.lock`, in the Table 7 form."
- **No precedence:** Neither statement states precedence.

**Disposition of the original source facts:** The `publishing.md` statement expressly reaches the `dependencies.md` rule, while that rule applies the same pinning requirement to every project. No source resolves the conflict or establishes that exactly one statement governs. The disagreement concerns whether pinning applies to projects that do not publish a module. It remains a scope contradiction even though a pinned dependency could satisfy both statements.

**Candidate resolutions (evidence only):** If the `publishing.md` statement governs, the task would use its mandatory lock command and fall in Skill G at Level 1. If the `dependencies.md` statement governs, the task would fall in Skill F at Level 2 because no source makes the lock command available to non-publishing projects. These are candidate resolutions, not readings or outcomes.

**Task outcome:** Insufficient evidence. Ceiling: None established. The candidate resolutions place the task in different skills, so it is an ordinary unresolved task with candidate placements in Skills F and G. Neither candidate resolution is an outcome or ceiling. The pinning task is determining for both skills; Skills F and G are each Insufficient evidence with no upper bound from this task. Neither placement creates a source relationship with another group, so no combination arises.

**Contrast: unresolved scope selection.** Remove the `publishing.md` clause that says its limit governs the `dependencies.md` rule. Add `docs/style/scope.md`, “Pinning scope”: “The maintainers adopted exactly one complete pinning-scope model for this guide, and recorded its selection outside this guide. Model A limits both rules to projects that publish a reusable module. Model B leaves each rule in its own unit’s stated scope. These are the complete models. The selected model governs the scope of both pinning rules and takes precedence over their scope statements. It does not replace their result definitions or prescribed methods. This section selects scope only. Under Model A, ‘Publishing modules’ defines the complete pinning requirement. Under Model B, ‘Declaring dependencies’ defines it, and the lock command in ‘Publishing modules’ remains mandatory for publishers. Authors do not choose which one applies.” The sources now establish a closed set of mutually exclusive scope states and leave the guide-wide selection unresolved.

- **Reading A (publishers only):** Level 1 in Skill G.
- **Reading B (all projects):** Level 2 in Skill F.
- **Outcome:** Insufficient evidence. Ceiling: 2. The source establishes that exactly one of the two states governs; each state settles scope and criteria and has a numeric level, so the readings are exhaustive and bounded (Section 8.2).

| Skill | Affecting reading | Upper bound | *M* | Outcome |
| --- | --- | --- | --- | --- |
| G | A | 1 | 1 | Level 1. The pinning task is listed as an evidence gap. |
| F | B | 2 | 1 | Insufficient evidence. The pinning task is the determining task. |

The ceiling of 2 does not invalidate Skill G. No reading that affects Skill G exceeds Level 1.

**Contrast: unit scope only.** If `publishing.md` says pins are required only for module publishers and links to `dependencies.md` without expressly governing its all-project pin rule, the link is navigational. Each rule keeps its unit's scope; the all-project requirement still applies, and the task remains Level 2 in Skill F.

**Checklist tag, linked detail, and unqualified restatement.** A checklist item says: “Applies only to package releases: pin each external dependency to the exact version in Table 5.” It links to the detailed heading “Dependency versions,” which says: “Every project pins each external dependency to the exact version in Table 5.” An unqualified sibling checklist item repeats the same every-project requirement. Under Section 6.1, all three statements specify one dependency-pinning result. The tag applies only to its own checklist item; the link is navigational. The detailed rule and sibling restatement remain guide-wide. The sibling independently requires pinning for every project; a contradiction confined to the other two statements does not remove that requirement unless it changes another material aspect of the task. In a variant, the tagged item adds: “This package-only restriction also governs ‘Dependency versions.’” That restriction reaches the same dependency-pinning requirement in the detailed heading, so the two statements form a scope contradiction under Section 4.2. The unqualified sibling remains guide-wide because the condition does not name it. If the variant condition also names the sibling, it reaches that statement too. Apply stated precedence or expressly delegated reconciliation first. Otherwise apply Section 4.2’s scope-contradiction and materiality rules.

**Later resolution:** A later revision states that the `dependencies.md` rule governs. The task then joins Skill F at Level 2, Skill F is re-derived as Level 2, and Skill G is re-derived as Level 1.

**Placement-induced combination.**

- **Skill A:** home unit `docs/style/release.md`, "Release token." Its one task writes the release token by Table 4. Level 1.
- **Skill B:** home unit `docs/style/notes.md`, "Release notes." Its one task composes release notes under fixed content criteria. Level 3.
- **Task U:** "Copy the release token produced by the release-token step from its specified output location to the supplied footer insertion point." Both units define the footer result, without precedence. The token and location are supplied directly. U has the same required result and acceptable-result set under both readings and is Level 1 under both, so its outcome is Level 1. It remains unresolved because its home unit cannot be determined.
- **Placements:**
  - **In A:** U's input is a result of A's own task. No combination arises.
  - **In B:** U's stated input is the result of A's task. That dependency would combine A and B.

| Skill | Readings that affect it | Upper bound | *M* | Outcome |
| --- | --- | --- | --- | --- |
| A | U in A: 1. U in B: combination adds B's Level 3 task. | 3 | 1 | Insufficient evidence. U is the determining task. |
| B | U in B: U at 1, plus A's Level 1 task. The resulting group also contains B's Level 3 task. | 3 | 3 | Level 3. U is listed as an evidence gap. |

**Jointly compatible placements.**

- **Skills:** A and B each have Level 1 tasks. C has a Level 3 task.
- **Task U:** Level 1; it may join A or B. If it joins B, its result depends on A's task, combining A and B.
- **Task V:** Level 1; it may join B or C. If it joins C, its result depends on B's task, combining B and C.
- **Compatible reading:** Sources allow U in B and V in C together. Transitive combination makes one possible A–B–C group. A and B are Insufficient evidence because that group could include C's Level 3 task. C remains Level 3, with U and V listed as evidence gaps if they affect it.
- **Published grouping:** A, B, and C remain separate until the task placements are resolved.

### 11.5 Methods and Workflows

**An uncredited tool from documentation.**

- **Source facts:**
  - `docs/style/manifest.md` names the format and `<validator>`.
  - The repository also contains `tools/rewrite.py`, but no reader-facing source identifies it as available for author work.
  - The guide requires a manifest that meets stated structural constraints; its organization remains open.
  - The format's official documentation, a default lookup, describes `<converter>`, which generates conforming manifests.
  - No source names either generator as available to authors.
- **Method:** Neither generator is credited. The repository file and official documentation do not make the tools available to this audience. The rater does not search for other generators.
- **Outcome:** Level 3, from the credited methods.

**Coupled workflows.**

- **Source facts:** `docs/submitting.md`, "Submission workflows," says: "Submit each change through exactly one workflow." Section 4 lists the elements of every change summary, and Section 7 states the content requirements for every change-log entry.
  - **Workflow A:** run `<formatter command>` on every changed file; write the change summary with the elements listed in Section 4; and run `<log command>`, which writes a change-log entry that meets Section 7.
  - **Workflow B:** lay out every changed file by the construct-to-layout table in `docs/style/layout.md`, and run `<summary command>`, which writes both a summary with the Section 4 elements and a change-log entry that meets Section 7.
  - **Workflow C:** lay out every changed file by the same table; write the change summary with the elements listed in Section 4; and compose a change-log entry that meets the content requirements in Section 7.

| Task | Workflow A | Workflow B | Workflow C |
| --- | --- | --- | --- |
| Conforming layout | 1 | 2 | 2 |
| Change summary | 3 | 1 | 3 |
| Change-log entry | 1 | 1 | 3 |

- **Discard dominated workflows:** Workflow A strictly dominates Workflow C. All three workflows require the same task set, every outcome is numeric, A is no higher on every task, and A is lower on layout and change log. C is discarded. Without that step, the change-log task would appear to vary.
- **Grouping:** The tasks share the "Submission workflows" home unit, so they form one skill before the workflow comparison. If separate home-unit tasks were sequenced together in any applicable source-required workflow, that relationship would likewise remain in the grouping even if another permitted workflow omitted it.
- **Remaining workflows:** Neither A nor B dominates the other. Minimizing each task separately would give Level 1 to every task, which describes no allowed workflow. For each task, compare only workflows whose required task set includes it.
- **Outcomes:**
  - **Layout task:** Insufficient evidence. Levels: A = 1, B = 2. Ceiling: 2.
  - **Summary task:** Insufficient evidence. Levels: A = 3, B = 1. Ceiling: 3.
  - **Change-log task:** Level 1. Both remaining workflows require the same result and acceptable-result set, an entry that meets Section 7, and each requires only running a spelled-out command. The different commands are routine operations within Level 1, not a material difference (Section 7.8). The task's evidence records `<log command>` under A and `<summary command>` under B, and its published remaining-contribution entry states both.
- **Contrast (Workflows A and C only):** Restrict this contrast to A and C. Suppose C instead required a "complete" change summary, with "complete" undefined and not delegated. C's summary task would be Insufficient evidence with no ceiling, allowing any level from 1 through 4. A's Level 3 summary is not established as no higher than that outcome, so A would not dominate C. C remains in this two-workflow comparison, and its summary task has no established ceiling. In a separate variant, keep C's original Level 3 summary but make its change-log task unbounded. A would dominate C: A's Level 1 change-log outcome is no higher than any C outcome, and A's outcomes for the other tasks are no higher. The main example above retains Workflow B and its separate dominance result.
- **Contrast:** If Workflow B also provided a layout command, B would dominate A. All three tasks would then be Level 1, rated under Workflow B.

### 11.6 Scope Dispositions

**Excluded**, noted collectively in the working record and omitted from the profile:

- all checks in `.ci/guide-lint.yml`, which lint the guide's own pages, when contributors are not a profile audience;
- a check in `.ci/checks.yml` for which no source assigns authors any responsibility;
- a pre-commit hook that rewrites line endings automatically, with no reader action.
- an action reserved to a release manager, when the guide does not assign the author any action to perform or verify; by contrast, avoiding a prohibited construct in the author's covered code is an in-scope task.

**Retired**, during revision of an existing profile:

- **A removed requirement.** An earlier revision required a fixed header block in every file, and the current guide has removed it. The item is retired and is not published.
- **A materially changed requirement.** An earlier revision recommended a pattern "where convenient." The current revision requires it under stated conditions. The old item is retired. The current requirement is grouped and rated only from current sources.

An initial assessment records no retirements.

### 11.7 CI Responsibilities and Contributor Audience

**CI-only criteria assigned through the guide.** The guide assigns a passing line-length check; CI supplies its limit. Exact replacements at each reported location plus a spelled-out command make remediation Level 1. Otherwise rate the remaining contribution.

**Run-only instruction.** The guide names `LinkCheck`; submitting instructions give the literal invocation `linkcheck --changed-files`, target all changed files, and require attaching the unchanged report. Running it is Guide-based Level 1; link repair is Excluded. If the invocation were missing, retrieving the fixed operation is Level 2 (Section 7.2).

**Interpretation assigned.** The guide says: "Run the dependency audit. For each finding, state whether its reported path is part of your change." The guide supplies the distinction; the report supplies inputs. This is Guide-based Level 2.

**Unclear responsibility.** "Keep CI green" covers three checks, two of which lint the guide itself, and no source says which checks authors own or whether they must change work. This is Insufficient evidence with no established ceiling.

**Contributor audience.** The README identifies guide contributors. The contribution guide assigns the terminology check; CI gives exact locations and replacements. Use a separate profile; remediation is CI-only Level 1.

### 11.8 Audiences and Baselines

**Audience labels do not supply prerequisites.** A README that names "developers" does not establish domain fluency. Applying a shown form to each occurrence still requires recognizing occurrences, so it is Level 2. With no stated audience, retrieving a fixed encoding declaration from a permitted default lookup is also Level 2; a link to the exact entry would make it Level 1. Supplying that fact from memory rather than looking it up remains Level 2.

**Fixed fact, lookup prohibited.** If the guide requires a fixed encoding declaration, prohibits external references, and provides no declaration text or prerequisite, supplying the fact is Level 2.

**Conflicting prerequisites.** A task requires an unsupplied declaration. One source says the whole audience knows it and forbids lookup; another says the same audience must retrieve it. The simultaneous conflict changes the contribution from Level 1 to Level 2. Rate Insufficient evidence with no ceiling (Section 4.5).

**Alternative fixed outputs at Level 1.** The release authority has selected exactly one of two mutually exclusive profiles for the current work, but the source set available to the reader omits that selection and does not delegate it to the reader. Under profile A, copy literal “A” from Table 5A into the supplied “mode” field. Under profile B, copy literal “B” from Table 5B into the same field. Neither profile requires both literals. The source establishes that the profiles are exhaustive alternatives, not simultaneous requirements. Each reading supplies the exact operation, target, and acceptable result. Rate Insufficient evidence with ceiling 1 under Sections 7.8 and 8.2.

**A prerequisite does not perform the design.** Knowing how to design normalized schemas does not choose the organization of a schema for a new data set. That open design task is Level 3.

## 12. Interpretation Limits

- **Profile-relative meaning.** A rating describes the highest kind of contribution that current sources leave to a typical member of one audience. It is relative to one guide at one source revision, and to that profile's baseline, lookups, and methods. It is not a statement about any individual.
- **Not a measure of ability, difficulty, or effort.** Ratings do not measure innate ability, intelligence, aptitude, seniority, total ability, or worth. Levels are ordered by the kind of remaining contribution. They do not indicate difficulty, time, volume, frequency, or likelihood of error.
- **No cross-domain equivalence or shared catalog.** The same level means the same kind of contribution in every domain. Equal numbers do not mean that two tasks, skills, or domains are similar, equally difficult, or interchangeable. Skills, their names, and their groupings are derived separately in each repository and are never aligned across repositories.
- **No combination or comparison.** Ratings are never aggregated, averaged, summed, counted by level, ranked, or compared across skills, profiles, repositories, or domains. Skill ratings use only the within-skill derivation in Section 8.3. Evidence-supported ceilings under Section 8.2 are bounds, not aggregated ratings.
- **Evidence-bound.** Apply the rubric only to work that current sources assign. Use Insufficient evidence for a material evidence gap in an assigned task; exclude unassigned work. A changed source can change ratings, groupings, or unresolved status within the scope that Section 9 identifies for reassessment.
- **Limited validation.** Representative examples or probes in domains such as PowerShell, Terraform, Markdown, JSON, Python, Bash, VBScript, and C# can test whether the rubric applies consistently there. Probes cannot prove that the rubric fits every future domain. Check each new domain against the level definitions before relying on its ratings.
