<!-- markdownlint-disable MD013 -->

# Reader Capability Rubric for Technical Style Guides

**Version:** 1.0.20261219.0

## Metadata

- **Status:** Active
- **Owner:** Repository Maintainers
- **Last Updated:** 2026-12-19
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
- **Supported reading.** One of several source-supported resolutions of a matter that affects a task. Examples are audience interpretations, scope readings, and allowed workflows (Section 7.8).
- **Unresolved task.** A source-supported task that cannot yet be placed in a skill (Section 6.3).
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

A gap that could not change the level does not prevent a rating. When a gap could change the level, the task is **Insufficient evidence** (Section 8.1). It is published with a statement of what is missing. It is never guessed and never silently omitted.

### 3.2 Guide-Based Evidence

| Evidence type | Description | Can it establish a task? |
| --- | --- | --- |
| Guide statement | Normative text in the guide, such as rules, requirements, recommendations, prohibitions, and procedures | Yes |
| Normative example | An example that the guide says readers must match, or presents as the definitive conforming or non-conforming form of a rule | Yes, to the extent the guide makes it normative |
| Illustrative example | An example that the guide does not make normative | No. It can clarify a stated rule or supply support. |
| Incorporated reference | In-repository or external material that the guide or a reader workflow document explicitly says readers must follow | Yes, to the extent it is incorporated. A "see also" link without an incorporation statement does not incorporate material. |
| Reader workflow document | Repository material addressed to the audience that assigns them steps, such as "Before submitting, do X" | Yes, for the assigned steps |
| Contribution instructions | Material addressed to people who change the guide itself | Yes, but only for a separate contributor audience (Section 4.3) |

A task whose requirement comes from any of these sources has the basis **guide-based**.

An audience-facing recommendation is a task when the guide presents it as expected practice. An illustrative suggestion with no expectation is not a task.

### 3.3 CI Checks and Reader Responsibility

**Basis.**

- A requirement whose content appears in guide-based evidence is **guide-based**, even if CI also enforces it.
- A requirement whose content exists only in automated checks is **CI-only**. Automated checks include lint configurations, test definitions, and validation rules.
- Every published task states its basis: Guide-based, CI-only, or Mixed when supported branches have different bases. For a Mixed task, identify the basis of each branch.

**Three responsibilities.** A source may assign the reader any of these responsibilities for a check:

- **Run.** Start the check, or cause it to run, and observe or report its result.
- **Interpret.** Determine what the results mean for the reader's work.
- **Remediate.** Change the reader's work so that findings are resolved or the check passes.

**Counting rules:**

1. Any applicable guide-based evidence (Section 3.2), a reader workflow document, or contribution instructions may assign the responsibility. This includes incorporated requirements and normative examples.
2. Each responsibility counts only if it is assigned.
   - An assignment to run a check does not create an interpret task or a remediate task.
   - A remediation task includes whatever reading of the results the remediation needs.
3. **No assignment means Excluded.** A check for which no source assigns the audience any responsibility is not a reader task. Its output may still serve as a permitted lookup (Section 5.1) when sources make it visible to the audience.
4. **An unclear assignment or unknown check rule produces Insufficient evidence only when the gap matters.** The task is Insufficient evidence only when the unclear part could change the remaining contribution for the assigned responsibility. Two situations commonly qualify:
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
- **External claims** cite the source's public title and public link.
- **External requirements** cite two things:
  - the incorporation statement, by path and heading; and
  - the external source, by public title and public link.
- **CI-only tasks** cite the source that assigns the responsibility and the check definition when it is accessible. If the definition is inaccessible, cite the visible report or authoritative check description that supports the task and state that the definition is unavailable.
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

Words such as "every," "all," and "always" operate within that scope. A different scope applies only when another current source affirmatively broadens the requirement or contradicts its enclosing scope.

**Unit of work.** Use the object for which the source assigns one result, such as a whole change, a file, or an individual construct. When a source requires one result for each file or construct, those files or constructs are elements of the task unless it requires each as a separate deliverable. A condition on the work as a whole is applicability; a distinction among its elements is classified within the task. If source-supported readings change the task boundaries, use the task-set rules in Section 6.3. Do not force one task identity across different task-set readings.

**Conflicting or uncertain scope.** Sometimes sources contradict each other about scope without stated precedence, or imply a limit without establishing it.

- If the source-supported readings place the task in different skills, or in a skill whose conditions are unknown, the task is unresolved (Section 6.3).
- Otherwise, rate the task under each reading (Section 7.8).

**Applicability versus classification.** Applicability conditions are circumstances of the work as a whole. Conditions on individual elements of the work are distinctions that the reader applies inside the task (Section 6.1).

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

Use Insufficient evidence only when current evidence does not establish which category, interpretation, or standard governs, and that could change the level (Section 7.5).

**What a baseline can and cannot supply.**

- **It can supply knowledge and routine operations.** It can supply facts the reader is established to know, so the reader need not retrieve them. It can also supply general skills the reader brings to any work.
- **It never performs the work-specific contribution a task requires.** That contribution includes:
  - locating and classifying the cases in this work;
  - constructing this result; and
  - setting criteria for this result.

A prerequisite can supply the knowledge needed to design or judge something. It does not supply the design or the judgment.

### 4.5 Source-Supported Audience Interpretations

Sources sometimes leave the audience's prerequisites uncertain. Examples are conflicting prerequisite statements, or a statement whose scope is unclear.

1. **Limit interpretations to source support.** Each interpretation is the minimal baseline plus capability that its sources establish. No interpretation falls below the minimal baseline. No interpretation adds capability without source support. A role named in the sources changes the baseline only through prerequisites that the sources attach to that role.
2. **Use one interpretation when sources are silent.** When sources state no prerequisites, there is one interpretation: the minimal baseline. An unstated or broadly named audience does not, by itself, create uncertainty.
3. **Treat statements as conflicting only when they are incompatible.** Prerequisite statements conflict only when both cannot hold for the same capability.
4. **Rate under each interpretation.** When two or more interpretations are supported, apply Section 7.8.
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

If conflicting or unclear permissions could change a task's level, the task is Insufficient evidence.

### 5.3 Credited Methods

A method is credited only when current evidence establishes all three of the following:

- **Available.** Current sources connect the method to the audience and covered work. A reader-facing command or workflow may establish availability. Repository presence alone does not. A permitted lookup is available as a source of information.
- **Permitted.** It is not prohibited, and it does not skip a mandatory step.
- **Sufficient.** The sources establish that it produces an acceptable result for the task's full scope, or supplies what that result needs.

**Documentation is not availability.** A permitted lookup supplies its information. It does not make the tools, services, or generators that it describes available or permitted.

**Bounded search.** Consider only these methods:

- the methods that current sources name or assign; and
- doing the work directly with the guide, the lookups, and the baseline.

Do not search for other tools.

If the availability, permission, or sufficiency of a source-named method is unclear, and the answer could change the level, the task is Insufficient evidence.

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
2. **Discard dominated workflows.** Workflow W dominates workflow V when every shared task has a numeric level under W that is no higher than its level under V. If both workflows have Insufficient evidence for a task, count them as equal only when they require the same reader actions and sources establish the same missing evidence. A matching state label or ceiling alone is not enough. Discard every workflow another allowed workflow dominates. Of workflows with equal contributions, keep one.
3. **One workflow remains.** Rate its tasks under that workflow.
4. **Several workflows remain.** For each task, identify exactly the remaining workflows in which sources require that task under its applicability conditions. Apply Section 7.8 across that subset. If only one remaining workflow requires it, rate it under that workflow. A task's absence from another workflow is not a numeric outcome, an evidence gap, or a contrary reading. If its inclusion or applicability is unclear and could change its outcome, use Insufficient evidence.

## 6. Tasks and Skills Before Rating

Tasks and skills are formed from source evidence before any task receives a level. The grouping is frozen before rating begins.

A skill's outcome is the highest level among its tasks (Section 8.3). A grouping chosen after levels are known would let the numbers decide what the profile claims, by isolating, absorbing, or balancing high-level tasks.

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
3. **Count one requirement as one task.** A requirement that is repeated or cross-referenced in several places is one task.
4. **Do not treat classification as applicability.** Conditions on individual elements of the work are distinctions that the reader applies inside the task, even when they are phrased "when…" or "if…". Such elements include particular values, identifiers, lines, links, dependencies, and findings. Only circumstances of the work as a whole are applicability conditions (Section 4.2). Never turn a classification that the reader must perform into an applicability condition.
5. **Include obligations that govern optional conduct.** Sources sometimes let the reader choose conduct, such as suppressing a finding or deviating from a default, and impose requirements on that conduct. Those requirements are tasks that apply when the reader undertakes the conduct. They are rated even when the reader could always avoid the conduct.
   - An optional method that is merely another route to a result already required, with no requirement of its own, is not a task (Section 5.4).
   - Mandatory steps within an optional method remain part of that method when they only produce the result already required. Optional conduct is a separate task when it creates a distinct result or exception with its own acceptance, such as a suppression and its reason comment.
   - Whether the choice is an applicability condition follows item 4. A choice about the work as a whole, such as enabling an optional feature, is an applicability condition. A choice about individual elements, such as suppressing one finding, is a case within the task.

### 6.2 Default Skill Grouping

1. **Find each task's home unit.** The home unit is the most specific source unit that states the complete requirement and has its own heading, numbered procedure, or named workflow step.
   - Lists, sentences, tables, and examples inside such a unit are not separate units.
   - For a CI-only branch, the home unit is the unit that assigns the responsibility. Its check definition or report is evidence, not a home unit.
   - For a task with branches from different bases, identify each branch's basis and home unit before composing the task. A guide-based branch uses the most-specific unit that states its requirement; a CI-only branch uses its assignment unit.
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

**When a task is unresolved.** A source-supported task is unresolved when either of these holds:

- its applicability cannot be established, and the source-supported readings place it in different skills, or in a skill whose conditions are unknown (Section 4.2); or
- its home unit cannot be determined (Section 6.2, item 1).

**When task boundaries differ across readings.** If coherent source-supported readings produce different task partitions for one result, create one unresolved task-set entry for that disputed set. Do not record one copy for each alternative or treat the alternatives as simultaneous. Under each complete partition, independently derive its task statements, bases, home units, applicability, levels, skill groups, and skill outcomes. In the single task-set entry, list the alternative task statements and the candidate skill names, conditions, and outcomes for each partition. Also list each invariant task once: its identity and result are the same under every partition, but its skill membership may change. Give it the ordinary task fields, including basis, citations, remaining contribution, and outcome under each reading. In each partition, refer to an invariant task by its statement and show its candidate skill membership; do not duplicate its task details. Include invariant tasks whose outcome or skill outcome changes because of the partition or workflow. Do not publish alternative tasks or displaced invariant tasks as members of separate skill rows. A skill unaffected by the disputed partition can be rated normally. If a skill's name, home unit, applicability, or member tasks differ across readings, do not publish it as a stable skill; retain its candidates in the task-set entry. If those are stable but its outcome differs, publish Insufficient evidence with the skill outcome under each reading. The stable skill references the invariant task by statement; put that task's full task fields only in the task-set entry. The task set has no numeric rating.

**Placements and affected skills.**

- A **candidate placement** is a skill, existing or new, that the task would join under a source-supported reading.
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
2. **Rate it under each source-supported reading** (Section 7.8).
3. **Record placements.** Note candidate placements and combinations only when they could change an affected skill's outcome. Include jointly compatible, transitive combinations and their task levels or ceilings.
4. **Derive effects on affected skills.** Each affected skill names the unresolved task as possibly affecting it, and derives its outcome under Section 8.3.

**Later resolution.**

- A task is resolved only when current sources establish its applicability or its home unit. This can happen through a new source revision, or through correction of a misreading at the same revision.
- On resolution:
  1. Place the task in its skill, or form a new skill, and combine groups as Section 6.2 requires.
  2. Remove it from the Unresolved Tasks area.
  3. Re-rate it if its outcome depended on its placement.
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
- supply or recall an established domain fact that the guide, lookups, and baseline do not provide.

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

Sometimes criteria are missing, ambiguous, or inconsistent, and no source delegates them. If that gap could change the level, the task is **Insufficient evidence**. It is not placed on either side of a boundary.

### 7.4 Equivalent Choices and Enumerated Options

- **Supplied equivalents are Level 1.** A choice among alternatives counts as execution only when both of these hold:
  - each alternative's complete form is supplied or mechanically derivable; and
  - the sources explicitly declare the alternatives equally acceptable.
- **Open equivalence is not Level 1.** A statement that every result meeting the criteria is equally acceptable supplies no result. The construction remains Level 3.
- **Selection by a stated criterion is Level 2.**
- **An enumerated list alone is not evidence of either.** Sometimes sources list options without stating that they are equivalent, without stating selection criteria, and without delegating the choice. The selection criteria are then unestablished. The task is Insufficient evidence if that gap could change the level.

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

Apply the materiality rule in Section 3.1: missing information produces Insufficient evidence only when it could change the level. It never establishes delegation.

If simultaneous requirements conflict so that no result can satisfy them, without stated precedence or delegated reconciliation, the task is Insufficient evidence. Do not treat the conflicting rules as alternative readings, even when each rule alone would produce the same level.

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
3. Identify the highest remaining kind of contribution and any operation or uncertainty that could change it (Section 7.2). Do not list routine subordinate steps that cannot affect the outcome.
4. Assign the **highest kind required**. Assign Level 4 only with clear delegation (Section 7.5).
5. Apply Section 7.8 when sources support several readings.
6. Record **Insufficient evidence** when missing information could change the level, or when simultaneous conflicting requirements leave no supported acceptable result. State what is missing, and give a ceiling where one is supported (Section 8.2).

The amount of work, number of files, or time required never raises a level. A task consisting only of mechanical operations and equivalent choices is Level 1 regardless of its size.

### 7.8 Several Supported Readings

Sources sometimes support more than one reading of a matter that affects a task:

- audience interpretations (Section 4.5);
- scope or applicability readings, including those that make a task unresolved (Sections 4.2 and 6.3); and
- remaining allowed workflows (Section 5.5).

Determine the task's outcome under each reading.

Each reading must describe a coherent requirement supported by the sources. If current requirements apply simultaneously and cannot be satisfied together, Section 7.5 applies instead. For workflow readings, include only workflows whose required task sets include this task under its applicability conditions. Omission from another workflow is not an outcome or missing evidence. If task inclusion or applicability is unresolved and could change its outcome, use Insufficient evidence.

- If every reading gives the same numeric level, assign that level.
- Otherwise, the task is Insufficient evidence. Publish its outcome under each reading, and its ceiling under Section 8.2.

Never consider a reading that sources do not support.

### 7.9 The Floor and Unused Levels

- **Level 1 is the floor.** Every task that receives a numeric level receives at least Level 1. This holds even when the baseline covers everything except performing the action. There is no level below 1.
- **Unused levels are allowed.** All four levels are defined whether or not a profile uses them. An empty level is not an evidence gap. Never move a task to fill an empty level.

## 8. Outcomes and Evidence States

### 8.1 Task Outcomes

**Level 1, Level 2, Level 3, or Level 4.** The task is in scope, current, and supported under Section 3.1. It is published.

**Insufficient evidence.** The task is in scope and source-supported, but current evidence does not support a single level. Causes include:

- criteria that are missing, ambiguous, or inconsistent, without delegation;
- enumerated options without selection criteria or a statement of equivalence;
- lookups, methods, or permissions that are unclear and material;
- outcomes that differ across supported readings (Section 7.8); and
- an assigned CI responsibility whose unclear scope or undeterminable rule could change the level.

The task is published with:

- the outcome "Insufficient evidence";
- a statement of what is missing, or the outcome under each reading; and
- its ceiling, or "None established."

It is never guessed or omitted.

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

A ceiling is the highest level that current evidence allows for a task with Insufficient evidence. Record a ceiling only when one of these conditions supports it:

| Ceiling | Condition |
| --- | --- |
| Ceiling 2 | Sources establish every acceptable result form, and either the selecting distinctions or criteria, or a prescribed repair for each cause. The only open question is whether some locating, classifying, or retrieval is supplied by a lookup, a method, or the baseline. |
| Ceiling 3 | Sources settle the acceptance criteria and delegate none. The result form may be open. The only open question involves, at most, construction. |
| Across readings | Under Section 7.8, every supported reading gives either a numeric level or a ceiling. The ceiling is the highest of those values. |

- **No ceiling of 1.** A ceiling of 1 is never recorded. A task that cannot exceed Level 1 is Level 1.
- **No ceiling of 4.** A ceiling of 4 would impose no limit. When the supported maximum would be 4, or when any reading gives neither a numeric level nor a ceiling, record "None established."
- **Enumeration is not enough.** A list of options without selection criteria or a statement of equivalence supports no ceiling.
- If more than one ceiling applies to the same reading, record the lowest supported ceiling. Across readings, use the highest ceiling.

A ceiling is not a rating.

### 8.3 Skill Outcome

**Which tasks are considered.** For each skill, consider:

1. its member tasks; and
2. each unresolved task that affects the skill (Section 6.3).

**Upper bounds:**

| Task | Upper bound |
| --- | --- |
| Member task with Insufficient evidence | Its ceiling. If it has no ceiling, it has no upper bound. |
| Unresolved tasks affecting this skill | Consider jointly compatible placements, including transitive combinations, under each source-supported reading. In each resulting group, take the highest level or ceiling among its tasks. The upper bound is the highest across those readings. Ignore combinations that require incompatible readings. If a task that could affect the skill has neither a level nor a ceiling under a compatible reading, there is no upper bound. |

**Derivation steps:**

1. If no member task has a numeric level, the skill is **Insufficient evidence**.
2. Otherwise, let *M* be the highest member task level.
3. If *M* is 4, the skill is **Level 4**. List every member task with Insufficient evidence, and every affecting unresolved task, as evidence gaps.
4. Otherwise, consider every member task without a numeric level and every affecting unresolved task. If any of them has no upper bound, or an upper bound above *M*, the skill is **Insufficient evidence**.
5. Otherwise, the skill is **Level *M***. List those tasks as evidence gaps.

**Determining tasks:**

- **Numeric skill rating.** The determining tasks are the member tasks rated at *M*.
- **Insufficient evidence skill.** The determining tasks are the tasks that prevent a rating.

Do not publish a provisional number for an Insufficient evidence skill. Task rows still show their own outcomes.

### 8.4 Cross-Skill Prohibition

Skill outcomes are never aggregated, averaged, summed, counted by level, ranked, sorted by level, or otherwise compared across skills. A profile has no overall score.

### 8.5 State Summary

| State | Applies to | Published? | Is it a rating? |
| --- | --- | --- | --- |
| Level 1–4 | Task, skill | Yes | Yes |
| Insufficient evidence | Task, skill | Yes, with what is missing and any ceiling | No. It is an evidence outcome. |
| Excluded | Candidate task | No. Working record only. | No |
| Retired | Previously published task, numeric or Insufficient evidence, during revision | No. Working record only. | No |

"Unresolved" is a placement or task-boundary status, not an outcome. An unresolved task has its own outcome; a disputed task set is recorded once with outcomes under each partition and has no numeric rating. Invariant tasks displaced from stable skill rows appear once in that task-set entry with their evidence and outcome.

## 9. Rating Procedure

1. **Collect current sources.** Gather the guide, normative examples, incorporated references with their incorporation statements, reader workflow documents, applicable contribution instructions, and check definitions. Record the source revision.
2. **Establish audiences and scope** (Sections 4.1 to 4.3). Create one profile per audience.
3. **Record each profile's setup.** Record the shared baseline and audience interpretations (Sections 4.4 and 4.5). Also record the permitted lookups, the mandatory methods, and any workflow constraints (Section 5).
4. **Identify tasks** (Section 6.1). Note exclusions in the working record, collectively where possible. When revising an existing profile, also note retirements.
5. **Group tasks into skills** (Section 6.2). Identify any unresolved tasks and their possible placements (Section 6.3). Freeze the supported groupings.
6. **Rate each task**, including unresolved tasks (Section 7.7).
7. **Resolve material placement effects** under Section 6.3, then derive each skill outcome (Section 8.3). Keep detailed combinations only when they could change a published skill outcome.
8. **Publish the profile** (Section 10).
9. **Reassess when sources change.** Identify the tasks, grouping relationships, and profile assumptions that the change could affect. Reassess only those items under Sections 6 to 8, apply Section 8.1 to retirements, and update the source revision. Reassess the full profile only when evidence with profile-wide scope, such as a change to the audience, baseline, permitted lookups, shared methods, or workflow constraints, could affect every task.
   - Wording-only changes require no reassessment.

The working record must hold whatever can affect an outcome:

- exclusions;
- candidate placements, affected skills, and per-reading levels or ceilings of unresolved tasks;
- regrouping reasons; and
- retirements, during revision.

Raters may also keep ordinary derivation notes, such as lists of remaining operations. These notes need not be retained or published.
No separate ledger format is required. Keep only the evidence and notes needed to support the profile and update affected items.

## 10. Reusable Reader-Profile Structure

The structure below prescribes **fields only**. It does not prescribe skill names, categories, the number of skills, or ratings. Those come from each guide's own evidence. Use a compact table or task blocks, whichever reads better; include each field once, and refer to task rows for evidence gaps instead of repeating their explanation. Text in angle brackets is a placeholder.

```markdown
# Reader Profile: `<guide title as stated in the guide>`

## Profile Scope

- **Rubric:** [Reader Capability Rubric for Technical Style Guides](reader-skill-rating-scale.md), Version 1.0.20261219.0
- **Guide sources:** `<repository-relative path(s)>`
- **Incorporated external sources:** `<public title and link; incorporation statement with path and heading, or None>`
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
- **Determining tasks:** `<tasks rated at the skill's level | tasks preventing a rating>`
- **Evidence gaps:** `<affected task statements; explain missing information in each task entry | "None">`

| Task (statement and result) | Outcome and ceiling | Evidence, basis, and citations | Remaining contribution or gap |
| --- | --- | --- | --- |
| `<statement; result>` | `<Level n or Insufficient evidence; ceiling if applicable>` | `<basis: Guide-based, CI-only, or Mixed by branch; citations per Section 3.5; affecting lookups or methods>` | `<remaining operations and decisions; what is missing; or the outcome under each reading>` |

<!-- Repeat the Skill section for each skill. -->

## Unresolved Tasks and Task Sets

<!-- List unresolved tasks. For boundary ambiguity, use one row for the complete disputed task set. Write "None" if empty. -->

For a task-set row, list each complete source-supported partition, its alternative task statements and outcomes, and its candidate skill groups and outcomes in the last column. List invariant tasks once in the fifth column with their ordinary task fields. In each partition, reference those tasks by statement and show their skill membership without repeating their details. If a stable skill outcome differs by reading, the skill row references the invariant task by statement and shows the skill outcome under each reading; do not repeat the task's full fields in the skill row. Do not publish alternative tasks or displaced invariant tasks as members of separate skill rows.

| Task or disputed task set | Outcome and ceiling, or task-set status | Why unresolved | Evidence, basis, and citations | Invariant tasks and outcomes, once | Partition tasks and candidate skill outcomes by reading |
| --- | --- | --- | --- | --- | --- |
| `<statement; result, or disputed result set>` | `<Level n or Insufficient evidence; ceiling if applicable, or unresolved task boundaries>` | `<why it cannot be placed or partitioned>` | `<basis: Guide-based, CI-only, or Mixed by branch; citations; affecting lookups or methods>` | `<None, or invariant task statements, results, basis, citations, remaining contribution, and outcomes under each reading>` | `<alternative task statements, outcomes, and candidate skills; reference invariant tasks by statement>` |

## Interpretation Notes

Each level names the highest kind of contribution that current sources leave to
a typical member of this audience for a task's result. See the linked rubric for
complete definitions. A task may also require lower kinds of contribution.

| Level | Kind of contribution | What remains for the reader |
| --- | --- | --- |
| 1 | Execute specified operations | Carry out fully specified mechanical steps, including a choice among complete alternatives that sources declare equally acceptable. |
| 2 | Retrieve or apply rules | Locate or classify cases, retrieve or recall fixed facts, and apply stated rules. |
| 3 | Construct under fixed criteria | Produce a result whose form is open while sources settle its acceptance criteria. |
| 4 | Set or reconcile criteria | Decide an acceptance criterion only when current sources affirmatively delegate it. Missing or ambiguous criteria mean Insufficient evidence only when they could change the level; they never establish delegation. |

- **Insufficient evidence:** Current sources do not support a single level. The
  row states what is missing. A ceiling is the highest level that current
  evidence allows. A ceiling is not a rating.
- **Unresolved task:** A task that cannot yet be placed in a skill. Each skill
  that it could affect lists it.
- **Skill rating:** The highest level among the skill's tasks, unless an evidence
  gap could exceed it.
- **Unused levels:** A level with no tasks is not a gap.
- **Limits:** Ratings do not rate any person, and do not indicate difficulty,
  effort, or time. Equal numbers do not mean equivalent tasks. Ratings are not
  comparable across skills, profiles, repositories, or domains, and must not be
  aggregated, averaged, or ranked.
```

**Publication rules:**

- Use the table for concise entries. When citations or explanations make a table hard to read, use task blocks with the same fields. Do not repeat an evidence-gap explanation in more than one place.
- Refer to tasks by their statements.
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

**Unit of work.** When a source requires one result for each file in a change, the change is the work and the files are elements within it. Treat each file as a separate unit only when sources require each file as a separately delivered result. If supported readings change task boundaries, record one disputed task set under Section 6.3. Use Section 7.8 only when the task identities stay the same and their outcomes differ.

**Unheaded documents.** If a guide consists of unheaded paragraphs, the document is the fallback home unit. Requirements about independently required results in that document form tasks under Section 6.1 and group under Section 6.2.

**Uncertain task partition with an invariant task.**

- **Source facts:** The guide requires a fixed header for each public file and a composed header under fixed criteria for each private file. It permits either submitting each file separately or submitting a batch. A separate release-notice subsection requires the same fixed notice for the change in either mode. The batch workflow groups the notice with the headers; no such workflow applies when each file is submitted separately. No source establishes which delivery unit controls header task boundaries.
- **Reading A — separate files:** The public-header task is Level 1 in `Public file headers`; the private-header task is Level 3 in `Private file headers`. The invariant release-notice task is Level 1 in `Release notice`.
- **Reading B — batch:** One task covers the batch's headers, with public and private branches, and is Level 3. The batch workflow groups the invariant Level 1 release notice with it in `Batch handoff`, rated Level 3.
- **Publication:** Record one unresolved task set. List the release-notice task once with its result, basis, evidence, remaining contribution, and Level 1 outcome. Reference it in both partitions: alone in Reading A and as a member of `Batch handoff` in Reading B. List the alternative header tasks and candidate skill outcomes under each partition. Do not publish a stable `Release notice` skill because its membership changes; do not duplicate its task record. Skills unrelated to headers remain unaffected.

### 11.2 Numeric Levels

**Boundary contrasts.** In each of the following, no credited tool performs the distinction unless one is stated.

| Source rule | Outcome | Reason |
| --- | --- | --- |
| "Replace every literal occurrence of the character sequence `OLD` with `NEW`." | Level 1 | The locations come from literal matching, and the replacement is fixed. |
| "Replace every occurrence of `OLD` outside quoted strings with `NEW`." | Level 2 | Recognizing quoted strings requires interpreting the domain's syntax. |
| "Replace every occurrence of `OLD` that denotes the deprecated identifier with `NEW`." | Level 2 | Each occurrence must be classified by meaning. |
| "Replace every dynamically scoped reference with the explicit form in Example 3." The guide does not define the term, and no permitted lookup supplies it. | Level 2 | The term names a category that the domain's official specification defines. Recognizing its members remains with the reader. |
| "Replace every unsafe reference with the explicit form in Example 3." "Unsafe" is undefined and not delegated. | Insufficient evidence. Ceiling: None established. | No source establishes which references qualify, and that could change the level. |
| "For each value listed one per line in `ids.txt`, compute the check digit using the steps in Section 4, and append it to the line." | Level 1 | The locations are given lines, and the algorithm computes its own derived value. |
| "Use the compact object form for each serialized value up to 80 characters. Use the expanded object form above 80 characters." | Level 2 | A property selects a separately specified representation of the work. |
| "For each serialized value listed one per line in `ids.txt`, count its characters and append marker `L` above 80 or `S` otherwise. Leave the value unchanged." | Level 1 | The input locations are supplied. The computed marker is the only branch-specific output; the value itself receives no other treatment. |
| "For each version in Table 10, run `<build command> --version <v>`, and attach the results." | Level 1 | This is a consequence test against a fixed list, done by spelled-out commands. It is not Level 4. |
| "Add a caption to every table that lacks one. The caption states the table's subject and units in at most one sentence." | Level 3 | Locating tables is Level 2. Composing captions under fixed content criteria is Level 3, and the highest kind governs. Declaring every conforming caption equally acceptable would not lower this. |

**Level 1: fully specified task.**

- **Source facts:** `docs/submitting.md`, section "Before submitting," says: "Run `<formatter command>` with the configuration file `<path>` on every file in your change. Do not edit the formatter's output." The step assigns no other action.
- **Remaining contribution:** running the spelled-out command on the files in the change. That set of files is mechanically identified.
- **Outcome:** Level 1.

**Level 1: choice among supplied equivalents.**

- **Source facts:** `docs/style/headers.md`, "License line," says: "Begin each new file with one of the two license lines shown in Example 1, copied exactly. Both lines are equally acceptable."
- **Outcome:** Level 1. Both alternatives are supplied in full, and the choice applies no stated distinction.

**Level 1: through a credited diagnostic.**

- **Source facts:**
  - `docs/style/naming.md` states an identifier-casing rule.
  - `docs/submitting.md` gives `<linter command>` and says that authors may run it locally.
  - `docs/tools/linter.md` states that the linter reports every violation's file, line, exact character range, and replacement text for that range.
- **Method:** The linter is available, permitted, and sufficient, so it is credited (Section 5.3).
- **Remaining contribution:** running the command and applying each reported replacement.
- **Outcome:** Level 1.
- **Without the linter:** If the linter were not credited, the reader would have to locate identifiers and classify each one against the rule. The task would then be Level 2.

**Level 2: locating by meaning and applying a stated distinction.**

- **Source facts:** `docs/style/values.md`, "Value forms," defines a literal value. Its Table 2 gives two forms:
  - form B for a value that contains any character from a listed set; and
  - form A for every other value.

  No credited tool reports violations.
- **Remaining contribution:** finding each literal value, which requires recognizing literal values in the domain's syntax, and applying the stated distinction.
- **Outcome:** Level 2. The table then determines each form.

**Level 2: prescribed repairs for reported causes.**

- **Source facts:**
  - `docs/submitting.md` says: "Resolve all validator errors before submitting, using the repairs in `docs/troubleshooting.md`."
  - The validator reports a message code and a file, but no line.
  - `docs/troubleshooting.md` maps each code to a description of the triggering construct and one prescribed repair.
- **Remaining contribution:** locating the described construct, and classifying it by the table.
- **Outcome:** Level 2. The repair is prescribed.

**Level 3: restructuring under fixed criteria.**

- **Source facts:**
  - `docs/style/structure.md`, "Unit limits," says: "No unit may exceed `<n>` lines or take more than `<m>` parameters. A block of `<k>` or more identical lines may not appear in more than one place. These limits have no exceptions."
  - `docs/review.md` says: "Authors restructure their own changes to meet the unit limits. Reviewers verify the limits."
  - No source prescribes how to split or combine units.
- **Task boundaries:** Three tasks: stay within the line limit, stay within the parameter limit, and avoid repeating a qualifying block. Each property is independently assessable. All three tasks share the "Unit limits" home unit and form one skill.
- **Remaining contribution:** For each task, designing a structure that meets its own fixed limit. Many structures qualify.
- **Outcome:** Level 3 for each task and for the skill. The shared home unit does not merge the task results.
- **Discretion over means:** The outcome would be the same if the source added "The author decides how to split units." That discretion concerns the means, not the fixed limits.

**Level 3: open repair form (CI-only).**

- **Source facts:**
  - `docs/submitting.md`, "Before submitting," says: "Make the unit-test check pass by changing your own code. Do not edit, skip, or disable tests under `tests/shared/`. Read those tests to see what each one asserts."
  - `.ci/checks.yml` runs those tests. Its report, visible to authors, names each failing test and gives its assertion message.
  - No source maps failures to repairs.
- **Basis:** CI-only.
- **Lookup:** The test definitions are explicitly permitted, so the check's rule can be determined. The tests' assertions fix the acceptance criteria (Section 3.3, item 4).
- **Citations:** `.ci/checks.yml`; `tests/shared/`; and `docs/submitting.md`, "Before submitting."
- **Remaining contribution:** tracing each failure to its cause, and devising a change. The repair form is open, and the criteria are fixed.
- **Outcome:** Level 3.
- **Contrast:** If the definitions were unavailable and the report stated nothing about what each test requires, the reader could not determine the kind of repair required. The task would then be Insufficient evidence, as in the schema task in Section 11.3.

**Level 4: clear delegation.**

- **Source facts:** `docs/style/patterns.md`, "Default pattern," says: "Use the default pattern unless it would make the result harder to maintain for its expected consumers. The author decides whether that is the case. When you deviate, use either of the two fully specified alternatives in Section 5.2, which are equally acceptable, and record your reason."
- **Scope assumption:** The reader selects a pattern separately for each element within one change. Each element has one pattern-selection result.
- **Pattern task:** For each element, the required result is one pattern: the default, or a supplied alternative when the author decides the default would make the result harder to maintain. Deciding whether the default is acceptable is part of selecting that result and is Level 4. When deviation is required, selecting between the fully specified, equally acceptable alternatives is Level 1 under Section 7.4; it does not remove the Level 4 decision.
- **Reason task:** Recording a reason is a separate required result. The instruction only says "record your reason," so the source does not establish what makes the reason acceptable or delegate that criterion. Rate this task Insufficient evidence. Recording alone does not establish delegation.
- **Skill effect:** Both tasks share the "Default pattern" home unit, so they form one skill. The skill remains Level 4 and lists the reason task as an evidence gap; a Level 4 decision does not supply evidence for another task.

**Contrast: conflict without delegation.**

- **Source facts:**
  - `docs/style/imports.md` says: "Place all imports at the top of the file."
  - `docs/style/layout.md` says: "Place each import immediately before its first use."
  - Neither states precedence or tells readers to reconcile them.
- **Outcome:** Insufficient evidence.
- **Missing:** a precedence rule or a reconciling instruction.
- **Ceiling:** None established.

### 11.3 Task and Skill Evidence States

**Task: Insufficient evidence.**

- **Source facts:** `docs/style/general.md` says: "Follow the project's naming conventions." No source defines or locates the conventions, names a check, or delegates the conventions to authors.
- **Outcome:** Insufficient evidence.
- **Ceiling:** None established.

**Skill with a numeric rating.**

- **Grouping basis:** home unit `docs/style/config.md`, "Configuration files," which has no subsections. Each row below states one separately assessable obligation; all apply to the same files.

| Task source fact | Remaining contribution | Outcome |
| --- | --- | --- |
| "Run `<validator command>` on each changed configuration file and attach its output." The validator's rules are not published. No source assigns fixing findings. | Running and attaching. The unknown rules cannot change this. | Level 1 |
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
  - `docs/submitting.md` says that authors may run the date checker locally, and the CI report is visible to them. It reports exact locations and replacements. No source establishes whether it covers every date in a change.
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
- **Why these tasks are rated:** Suppression is optional, but sources impose requirements on it. Those requirements apply whenever the author suppresses (Section 6.1, item 5). The code-comment record task is separate from the decision task; its exact fixed one-word content makes it Level 1. The separate free-text reason varies, so the undefined concision criterion can change which results are acceptable. This task is Insufficient evidence, as in Section 11.2.
- **Contrast:** Suppose sources said only "Resolve each finding with the fix mode or by hand." Hand repair would then be an optional route to the same result. It would not count.
- **Skill rating:** Level 4.
- **Determining task:** Task 1.
- **Evidence gap:** Task 4, with its missing criteria.

### 11.4 Unresolved Tasks

**Scope conflict.**

- **Skill F:** home unit `docs/style/dependencies.md`, "Declaring dependencies." It applies to all projects. Its tasks are Level 1. *M* = 1.
- **Skill G:** home unit `docs/style/publishing.md`, "Publishing modules." That page applies to projects that publish a reusable module. Its tasks are Level 1. *M* = 1.
- **Statement in `publishing.md`:** "Dependency pinning applies only to projects that publish a reusable module. Generate pins with `<publish tool> lock`. It writes each external dependency's version as recorded in `deps.lock`, in the Table 7 form. Do not edit its output."
- **Statement in `dependencies.md`:** "Every project pins each external dependency to the exact version recorded for it in `deps.lock`, in the Table 7 form."
- **No precedence:** Neither statement states precedence.

**Why unresolved:** The two sources contradict each other about scope (Section 4.2). The readings determine which unit defines the result, and so they place the task differently:

- **Reading A** (publishers only): the `publishing.md` statement defines the result and its scope. Its unit is the home unit, and the task falls in Skill G.
- **Reading B** (all projects): the `dependencies.md` statement defines the result for every project. The `publishing.md` statement adds a mandatory method for publishing projects. The home unit is in `dependencies.md`, and the task falls in Skill F.

Neither placement creates a source relationship with another group, so no combination arises.

**Contrast:** Without the `dependencies.md` statement, pinning would apply only within the publishing page's stated scope. The task would belong to Skill G, and nothing would be unresolved.

**Task outcome:**

- **Under Reading A:** The lock command is mandatory and sufficient. Level 1.
- **Under Reading B:** No source makes the lock command available to projects that do not publish a module. Authors of those projects locate each external dependency, retrieve its version from `deps.lock`, and write the Table 7 form. Level 2.
- **Outcome:** Insufficient evidence.
- **Ceiling:** 2, the highest level across the readings (Section 8.2).

**Published:** The task appears in Unresolved Tasks.

**Skill effects (Section 8.3):**

| Skill | Affecting reading | Upper bound | *M* | Outcome |
| --- | --- | --- | --- | --- |
| G | A | 1 | 1 | Level 1. The pinning task is listed as an evidence gap. |
| F | B | 2 | 1 | Insufficient evidence. The pinning task is the determining task. |

The overall ceiling of 2 does not invalidate Skill G. No reading that affects Skill G exceeds Level 1.

**Later resolution:** A later revision states that the `dependencies.md` rule governs.

- The pinning task joins Skill F, at Level 2.
- Skill F is re-derived as Level 2.
- Skill G is re-derived as Level 1.

**Placement-induced combination.**

- **Skill A:** home unit `docs/style/release.md`, "Release token." Its one task writes the release token by Table 4. Level 1.
- **Skill B:** home unit `docs/style/notes.md`, "Release notes." Its one task composes release notes under fixed content criteria. Level 3.
- **Task U:** "Copy the release token produced by the release-token step from its specified output location to the supplied footer insertion point." Both units define the footer result, without precedence. The token and location are supplied directly. U is Level 1 under both readings, so its outcome is Level 1. It remains unresolved.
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
  - It requires a manifest that meets stated structural constraints, with its organization left open.
  - The format's official documentation, a default lookup, describes `<converter>`, which generates conforming manifests.
  - No source names either generator as available to authors.
- **Method:** Neither generator is credited. The repository file and official documentation do not make the tools available to this audience. The rater does not search for other generators.
- **Outcome:** Level 3, from the credited methods.

**Coupled workflows.**

- **Source facts:** `docs/submitting.md`, "Submission workflows," says: "Submit each change through exactly one workflow."
  - **Workflow A:** run `<formatter command>` on every changed file; write the change summary with the elements listed in Section 4; and run `<log command>`, which writes the change-log entry.
  - **Workflow B:** lay out every changed file by the construct-to-layout table in `docs/style/layout.md`, and run `<summary command>`, which writes both the summary and the change-log entry.
  - **Workflow C:** lay out every changed file by the same table; write the change summary with the elements listed in Section 4; and compose a change-log entry that meets the content requirements in Section 7.

| Task | Workflow A | Workflow B | Workflow C |
| --- | --- | --- | --- |
| Conforming layout | 1 | 2 | 2 |
| Change summary | 3 | 1 | 3 |
| Change-log entry | 1 | 1 | 3 |

- **Discard dominated workflows:** Workflow A dominates Workflow C, so C is discarded. Without that step, the change-log task would appear to vary.
- **Grouping:** The tasks share the "Submission workflows" home unit, so they form one skill before the workflow comparison. If separate home-unit tasks were sequenced together in any applicable source-required workflow, that relationship would likewise remain in the grouping even if another permitted workflow omitted it.
- **Remaining workflows:** Neither A nor B dominates the other. Minimizing each task separately would give Level 1 to every task, which describes no allowed workflow. For each task, compare only workflows whose required task set includes it.
- **Outcomes:**
  - **Layout task:** Insufficient evidence. Levels: A = 1, B = 2. Ceiling: 2.
  - **Summary task:** Insufficient evidence. Levels: A = 3, B = 1. Ceiling: 3.
  - **Change-log task:** Level 1 under both remaining workflows.
- **Contrast:** If Workflow B also provided a layout command, B would dominate A. All three tasks would then be Level 1, rated under Workflow B.

### 11.6 Scope Dispositions

**Excluded**, noted collectively in the working record and omitted from the profile:

- all checks in `.ci/guide-lint.yml`, which lint the guide's own pages, when contributors are not a profile audience;
- a check in `.ci/checks.yml` for which no source assigns authors any responsibility; and
- a pre-commit hook that rewrites line endings automatically, with no reader action.

**Retired**, during revision of an existing profile:

- **A removed requirement.** An earlier revision required a fixed header block in every file, and the current guide has removed it. The item is retired and is not published.
- **A materially changed requirement.** An earlier revision recommended a pattern "where convenient." The current revision requires it under stated conditions. The old item is retired. The current requirement is grouped and rated only from current sources.

An initial assessment records no retirements.

### 11.7 CI Responsibilities and Contributor Audience

**CI-only remediation, with exact fixes.**

- **Source facts:**
  - `.ci/checks.yml` enforces a maximum line length that the guide never mentions.
  - The check reports each finding's file, line, and exact rewrapped replacement, and authors can see the report.
  - The fix mode, run by a command listed in `docs/submitting.md`, applies the replacement to every reported finding.
  - `docs/submitting.md`, "Before submitting," says: "Make every check in `.ci/checks.yml` pass."
- **Basis:** CI-only.
- **Outcome:** Level 1.

**Run assigned only.**

- **Source facts:** `docs/submitting.md` says: "Run `<link checker command>` and paste its unchanged report into the change description." The checker's rules are not published. No source assigns interpretation or repair.
- **Outcome:** Level 1. The unknown rules cannot change running the checker and pasting its report.
- **Not counted:** Repairing links is not assigned, so it is Excluded.

**Interpretation assigned.**

- **Source facts:** "Run the dependency audit. For each finding, state whether its reported path is part of your change."
- **Outcome:** Level 2. The reader classifies each finding by a stated distinction.

**Unclear scope.**

- **Source facts:**
  - `docs/submitting.md` says: "Keep CI green."
  - Of three checks, two check only the guide's own pages.
  - No source says which checks authors own, or whether "keep green" includes changing work.
- **Outcome:** Insufficient evidence. The answer could change the contribution from running checks to remediating them.
- **Ceiling:** None established.

**Contributor audience.**

- **Source facts:**
  - `README.md`, "Readers," lists people who propose changes to the guide.
  - `CONTRIBUTING.md` says: "Before opening a change, make the guide terminology check pass."
  - `.ci/guide-checks.yml` reports each flagged term's location and its exact replacement, and contributors receive the report.
- **Profile:** a separate contributor profile.
- **Basis:** CI-only.
- **Outcome:** Level 1.

### 11.8 Audiences and Baselines

**Named role without prerequisites.**

- **Source facts:**
  - `README.md` says: "This guide is for developers who contribute to this project."
  - The task: "Wrap each call to a command listed in Table 8 in the error-handling form shown in Example 4."
- **Baseline:** the minimal baseline. The label "developers" does not establish fluency in the domain.
- **Remaining contribution:** recognizing calls to the listed commands in the domain's syntax, and placing each in the shown form.
- **Outcome:** Level 2.

**Audience not stated.**

- **Source facts:**
  - No source states an audience or prerequisites.
  - `docs/style/encoding.md` says: "Begin every file in your change with the format's encoding declaration for the encoding in Section 3." The declaration text is not shown.
  - The format's official documentation, a default lookup, lists the declaration text for each encoding.
- **Remaining contribution:** searching the documentation for the entry, and retrieving its text.
- **Outcome:** Level 2.
- **Contrast:** If the guide printed the declaration, or linked to the exact entry, the task would be Level 1. Do not assign Level 1 on the grounds that experienced readers already know the declaration. Supplying the fixed declaration from memory, without searching, is also Level 2.

**Fixed fact, lookup not permitted.**

- **Source facts:** The guide requires the official encoding declaration for the encoding named in Section 3. Sources prohibit external references and provide no declaration text. The official standard fixes one declaration for that encoding; the audience has no stated prerequisite.
- **Remaining contribution:** Supplying the established declaration from the reader's own knowledge. It is not in the baseline or a permitted lookup.
- **Outcome:** Level 2. The fact is fixed, but the reader must supply it.

**Conflicting prerequisites.**

- **Source facts:** This uses the same task. However:
  - `README.md` says: "Readers need not know the format's declaration syntax."
  - `docs/style/intro.md` says: "Readers are expected to know the format's declaration syntax, including encoding declarations."
  - Both cannot hold for the same capability, and neither statement supersedes the other.
- **Interpretations:**
  - **Minimal baseline:** Level 2, because the reader must retrieve the declaration.
  - **Minimal baseline plus the stated prerequisite:** Level 1. The known fact needs no retrieval.
- **Outcome:** Insufficient evidence.
- **Ceiling:** 2.

**A prerequisite does not perform the design.**

- **Source facts:**
  - `docs/style/intro.md` says: "Readers are expected to know how to design normalized schemas."
  - `docs/style/data.md` requires a schema for each new data set that meets stated structural constraints. It leaves the schema's organization open.
- **Remaining contribution:** designing this schema. The prerequisite supplies the knowledge used in the design, not the design itself.
- **Outcome:** Level 3.

## 12. Interpretation Limits

- **Profile-relative meaning.** A rating describes the highest kind of contribution that current sources leave to a typical member of one audience. It is relative to one guide at one source revision, and to that profile's baseline, lookups, and methods. It is not a statement about any individual.
- **Not a measure of ability, difficulty, or effort.** Ratings do not measure innate ability, intelligence, aptitude, seniority, total ability, or worth. Levels are ordered by the kind of remaining contribution. They do not indicate difficulty, time, volume, frequency, or likelihood of error.
- **No cross-domain equivalence or shared catalog.** The same level means the same kind of contribution in every domain. Equal numbers do not mean that two tasks, skills, or domains are similar, equally difficult, or interchangeable. Skills, their names, and their groupings are derived separately in each repository and are never aligned across repositories.
- **No combination or comparison.** Ratings are never aggregated, averaged, summed, counted by level, ranked, or compared across skills, profiles, repositories, or domains. The only combination this rubric allows is the within-skill maximum in Section 8.3.
- **Evidence-bound.** Ratings reflect what current sources state. Unstated expectations produce Insufficient evidence, not ratings. A changed source can change ratings, groupings, or unresolved status within the scope that Section 9 identifies for reassessment.
- **Limited validation.** Representative examples or probes in domains such as PowerShell, Terraform, Markdown, JSON, Python, Bash, VBScript, and C# can test whether the rubric applies consistently there. Probes cannot prove that the rubric fits every future domain. Check each new domain against the level definitions before relying on its ratings.
