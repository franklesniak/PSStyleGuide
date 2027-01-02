# .SYNOPSIS
# Validates governed agent instructions and optional authenticated Git ranges.
#
# .DESCRIPTION
# Local self-tests may use AGENT_INSTRUCTIONS_LOCAL_PR_BASE_REVISION to compare
# changed document metadata with an exact PR-base commit. The commit must be a
# full lowercase commit SHA that is an ancestor of the checked-out local branch.
# The override is rejected on detached HEAD, in CI, and outside local SelfTest.
#
# .PARAMETER SelfTest
# Runs the repository's mutation and integration self-tests after ordinary
# local validation. Omit both revision arguments when using SelfTest.
#
# .PARAMETER RequireStagedInputMatch
# Requires the local classification manifest and selected inputs to match the
# captured staged tree. With SelfTest, also checks all admitted setup and
# governance inputs and both verifier scripts. Main must match its executing
# source and SelfTest uses the current companion contract for captured inputs.
# Without SelfTest, unchanged
# inputs other than the classification manifest retain their ordinary reader.
# This switch is local only and cannot combine with revision modes.
#
# .PARAMETER MetadataClassificationOnly
# Validates bounded classification data against exact accepted B/H endpoints.
# Requires checkout B and returns before Markdown dependency/bootstrap work.
# This result is data validation, not merge or owner authority.
#
# .PARAMETER FinalizeMetadataNow
# Checks changed-document metadata against the captured current UTC date at
# deliberate author finalization. Requires exact accepted B/H and checkout B.
# Cannot run with SelfTest or MetadataClassificationOnly. Later ordinary checks
# do not establish the historical finalization date.
#
# .PARAMETER ProposedPolicy
# Runs full B/H transition diagnostics with proposed checker code at H.
# Requires distinct nonzero endpoints and checkout H. This is not accepted
# policy, owner, merge or finalization authority. Cannot combine other modes.
#
# .PARAMETER InputRevision
# A full lowercase commit hash. By itself this reads committed input without
# a separate published baseline. With PublishedBaselineRevision it selects H
# for the requested paired-endpoint mode. An explicitly bound empty value is invalid.
#
# .PARAMETER PublishedBaselineRevision
# The exact full lowercase commit hash for accepted baseline B in endpoint modes.
# Omit this parameter outside endpoint mode. An explicitly bound empty value is invalid.
#
# .EXAMPLE
# $env:AGENT_INSTRUCTIONS_LOCAL_PR_BASE_REVISION = $strPullRequestBaseRevision
# & .\.github\workflows\Test-AgentInstructions.ps1 -SelfTest
#
# # Output: local validation status and self-test results; failures terminate.
# # Checks metadata against the exact PR base. Clear the process variable after validation.
#
# .EXAMPLE
# & .\.github\workflows\Test-AgentInstructions.ps1 -InputRevision $strCandidateRevision
#
# # Reads the exact commit and reports the content contract and limited
# # finalization status. There is no B/H comparison or historical date check.
#
# .EXAMPLE
# $hashtableEndpointArguments = @{
#     InputRevision = $strCandidateRevision
#     PublishedBaselineRevision = $strBaseRevision
# }
# & .\.github\workflows\Test-AgentInstructions.ps1 -MetadataClassificationOnly @hashtableEndpointArguments
#
# # Output: Metadata classification data validated with the B/H commit identities.
# # Validates classification data while checked out at accepted baseline B.
#
# .EXAMPLE
# & .\.github\workflows\Test-AgentInstructions.ps1 -FinalizeMetadataNow @hashtableEndpointArguments
#
# # On success, reports the author finalization UTC date and B/H identities.
#
# .EXAMPLE
# & .\.github\workflows\Test-AgentInstructions.ps1 @hashtableEndpointArguments
#
# # On accepted checkout B, reports the content contract and that this invocation
# # did not verify the historical finalization date. It includes the B/H pair.
#
# .EXAMPLE
# & .\.github\workflows\Test-AgentInstructions.ps1 -ProposedPolicy @hashtableEndpointArguments
#
# # On candidate checkout H, reports PROPOSED_POLICY_TRANSITION and its B/H pair
# # before evaluating the content. The notice can precede a terminating failure.
# # Success reports the content, date status, and proposed-policy checks.
# # These diagnostics convey no accepted-policy, owner, or merge authority.
#
# .INPUTS
# None. This script does not accept pipeline input.
#
# .OUTPUTS
# [string] Successful local validation reports the content contract and the
# status of local date checks. SelfTest then reports mutation-test success
# when its checks finish. Content and date notices can precede a SelfTest
# failure. Revision-only validation reports the content contract and the
# committed-input date notice without a B/H pair. Classification-only reports
# the validated B/H pair.
# A successful ordinary paired-endpoint check reports the content contract
# and states that it did not verify the finalization date, with the B/H pair.
# Author finalization reports the content contract, checked UTC date, and B/H.
# ProposedPolicy emits PROPOSED_POLICY_TRANSITION with B/H before content
# checks, including when a later check fails. Success reports the content
# contract, unverified finalization date, and proposed-policy checks for B/H.
# Validation failures are terminating errors.
#
# .NOTES
# Positional parameters are not supported.
#
# Version: 2.0.20270101.0

[CmdletBinding(PositionalBinding = $false)]
[OutputType([string])]
param(
    [Parameter()][switch] $SelfTest,
    [Parameter()][switch] $RequireStagedInputMatch,
    [Parameter()][switch] $MetadataClassificationOnly,
    [Parameter()][switch] $FinalizeMetadataNow,
    [Parameter()][switch] $ProposedPolicy,
    [Parameter()][AllowEmptyString()][string] $InputRevision = '',
    [Parameter()][AllowEmptyString()][string] $PublishedBaselineRevision = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$arrValidatorGitEnvironmentNames = @(
    'GIT_DIR',
    'GIT_WORK_TREE',
    'GIT_INDEX_FILE',
    'GIT_COMMON_DIR',
    'GIT_OBJECT_DIRECTORY',
    'GIT_ALTERNATE_OBJECT_DIRECTORIES',
    'GIT_NAMESPACE',
    'GIT_GRAFT_FILE',
    'GIT_TEMPLATE_DIR',
    'GIT_SHALLOW_FILE',
    'GIT_CONFIG',
    'GIT_CONFIG_COUNT',
    'GIT_CONFIG_PARAMETERS',
    'GIT_CONFIG_GLOBAL',
    'GIT_CONFIG_SYSTEM',
    'GIT_CONFIG_NOSYSTEM'
)
$arrValidatorGitEnvironmentNames = [string[]]$arrValidatorGitEnvironmentNames

function Get-ProcessEnvironmentVariableEntry {
    # .SYNOPSIS
    # Finds process environment entries by ordinal case-insensitive name.
    #
    # .DESCRIPTION
    # Enumerates dictionary entries directly so an environment variable named
    # Keys cannot shadow the dictionary member used to enumerate its entries.
    #
    # .PARAMETER EnvironmentDictionary
    # The process environment dictionary or an isolated test dictionary.
    #
    # .PARAMETER Name
    # The environment variable name to match without regard to case.
    #
    # .EXAMPLE
    # Get-ProcessEnvironmentVariableEntry -EnvironmentDictionary $objEnvironment -Name 'CI'
    #
    # # Returns every matching entry with its original name and value.
    #
    # .EXAMPLE
    # $arrCIEntries = @(Get-ProcessEnvironmentVariableEntry `
    #     -EnvironmentDictionary $objEnvironment -Name 'CI')
    #
    # # With no match, the function emits nothing and the caller captures an empty array.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # Zero or more [pscustomobject] results in dictionary enumeration order.
    # Name is the original [string] key. Value is a [string] or null.
    # No match emits nothing. A matching nonstring, non-null value throws.
    # Any earlier matches were already emitted in dictionary enumeration order.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)]
        [Collections.IDictionary] $EnvironmentDictionary,

        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string] $Name
    )

    foreach ($objEnvironmentEntry in $EnvironmentDictionary.GetEnumerator()) {
        $strEnvironmentName = [string]$objEnvironmentEntry.Key
        if (-not [string]::Equals(
                $strEnvironmentName,
                $Name,
                [StringComparison]::OrdinalIgnoreCase
            )) {
            continue
        }
        $objEnvironmentValue = $objEnvironmentEntry.Value
        if ($null -ne $objEnvironmentValue -and $objEnvironmentValue -isnot [string]) {
            throw [IO.InvalidDataException]::new(
                'A process environment entry has a value that is not a string or null.')
        }
        [pscustomobject]@{
            Name = $strEnvironmentName
            Value = $objEnvironmentValue
        }
    }
}

function Get-ValidatorGitEnvironmentVariable {
    # .SYNOPSIS
    # Lists active Git environment variables that can alter validation.
    #
    # .DESCRIPTION
    # Finds present repository, index, storage, configuration, template, shallow,
    # graft and trace settings without returning their values. It permits only
    # the exact no-system/no-global-config pair used by Linux CI.
    #
    # .PARAMETER KnownVariableName
    # The Git environment variable names to check without regard to case.
    #
    # .PARAMETER LinuxHost
    # Whether the validator is running on Linux and can accept its CI no-config pair.
    #
    # .EXAMPLE
    # Get-ValidatorGitEnvironmentVariable -KnownVariableName $arrKnownGitNames -LinuxHost:$IsLinux
    #
    # # Returns active Git variables that could alter repository validation.
    #
    # .EXAMPLE
    # $arrActiveGitNames = @(
    #     Get-ValidatorGitEnvironmentVariable -KnownVariableName $arrKnownGitNames -LinuxHost:$IsLinux
    # )
    #
    # # Returns names only and does not expose the variable values.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] Each active Git environment variable name.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261223.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [string[]] $KnownVariableName,

        [Parameter()][switch] $LinuxHost
    )

    $setKnownVariableNames = [Collections.Generic.HashSet[string]]::new(
        [StringComparer]::OrdinalIgnoreCase)
    foreach ($strKnownVariableName in $KnownVariableName) {
        [void]($setKnownVariableNames.Add($strKnownVariableName))
    }
    $setPresentVariableNames = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $boolAllowLinuxNoConfigurationPair = $LinuxHost -and
        [string]::Equals(
            [Environment]::GetEnvironmentVariable('GIT_CONFIG_GLOBAL', 'Process'),
            '/dev/null',
            [StringComparison]::Ordinal
        ) -and
        [string]::Equals(
            [Environment]::GetEnvironmentVariable('GIT_CONFIG_NOSYSTEM', 'Process'),
            '1',
            [StringComparison]::Ordinal
        )
    $objProcessEnvironment = [Environment]::GetEnvironmentVariables('Process')
    foreach ($objEnvironmentEntry in $objProcessEnvironment.GetEnumerator()) {
        $strEnvironmentName = [string]$objEnvironmentEntry.Key
        if (($setKnownVariableNames.Contains($strEnvironmentName) -or
                $strEnvironmentName.StartsWith('GIT_TRACE', [StringComparison]::OrdinalIgnoreCase)) -and
            $null -ne $objEnvironmentEntry.Value -and
            $setPresentVariableNames.Add($strEnvironmentName)) {
            if ($boolAllowLinuxNoConfigurationPair -and
                ([string]::Equals($strEnvironmentName, 'GIT_CONFIG_GLOBAL', [StringComparison]::Ordinal) -or
                    [string]::Equals($strEnvironmentName, 'GIT_CONFIG_NOSYSTEM', [StringComparison]::Ordinal))) {
                continue
            }
            Write-Output $strEnvironmentName
        }
    }
}

$arrPresentValidatorGitEnvironmentNames = @(
    Get-ValidatorGitEnvironmentVariable -KnownVariableName $arrValidatorGitEnvironmentNames -LinuxHost:$IsLinux
)
if ($arrPresentValidatorGitEnvironmentNames.Count -gt 0) {
    throw (
        'Validator requires unset Git repository, storage, graft, configuration and trace variables: ' +
        ($arrPresentValidatorGitEnvironmentNames -join ', ')
    )
}
$intAgentsMaximumInputBytes = 32768
$intClaudeMaximumInputBytes = 131072
$intCodexConfigMaximumInputBytes = 65536
$intDocsInstructionsMaximumInputBytes = 131072
$intInstructionDocumentMaximumInputBytes = 131072
$intReaderSkillRatingScaleMaximumInputBytes = 196608
$intStyleGuideRationaleMaximumInputBytes = 196608
$intStyleGuideMaximumInputBytes = 524288
$intGitPathListMaximumBytes = 1048576
$intDocumentClassificationMaximumInputBytes = 32768
$strPythonPrerequisite =
    'Python 3.12 is required to validate .codex/config.toml. On Windows, ' +
    'install the Python launcher for `py -3.12`; otherwise, expose ' +
    '`python3.12`, `python3`, or `python` on PATH.'
$hashtableRuntimeContext = @{
    WindowsPlatform = $IsWindows
    PythonPathNames = @('python3.12', 'python3', 'python')
    PythonCommandContext = $null
    PythonResolutionKey = ''
    NodeApplicationContext = $null
    LinuxPlatform = $IsLinux
    ValidatorGitEnvironmentVariableNames = $arrValidatorGitEnvironmentNames
}
$script:objValidationUtcNow = [DateTimeOffset]::UtcNow
$script:strMaximumMetadataUtcDate = $script:objValidationUtcNow.ToString(
    'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
$script:objMaximumCommitUtcTimestamp = $script:objValidationUtcNow.AddMinutes(5)
$script:arrCheckoutAttributePaths = @(
    '.gitattributes',
    '.github/.gitattributes',
    '.github/workflows/.gitattributes'
)
$script:arrOperationalLintGuidePaths = @(
    '.github/workflows/MARKDOWN-LINTING-IMPLEMENTATION.md',
    '.github/workflows/scripts-README.md'
)
$script:arrGovernedInstructionRootPaths = @(
    '.hermes.md',
    'AGENTS.md',
    'CLAUDE.md',
    'GEMINI.md',
    '.github/copilot-instructions.md'
)
$script:arrPushGovernedExactPaths = @(
    $script:arrCheckoutAttributePaths
    $script:arrOperationalLintGuidePaths
    '.codex/config.toml',
    '.github/document-metadata-classification.json',
    '.github/workflows/Test-AgentInstructions.SelfTest.ps1',
    '.github/workflows/Test-AgentInstructions.ps1',
    '.github/workflows/workflow-policy-cases.json',
    '.github/workflows/workflow-policy-contract.json',
    '.github/workflows/Validate-WorkflowPolicy.mjs',
    '.github/workflows/build.yml',
    '.github/workflows/markdownlint.yml',
    '.github/workflows/agent-instructions.yml',
    '.github/workflows/copilot-setup-steps.yml',
    '.github/workflows/copilot-code-review.yml',
    '.gitignore',
    '.npmrc',
    'docs/ISSUE_EVALUATION_PROMPT.md',
    'npm-shrinkwrap.json',
    'package-lock.json',
    'package.json',
    'STYLE_GUIDE_RATIONALE.md'
)
$script:strDecisionRecordPathPattern =
    '^docs/decisions/[0-9]{4}-[a-z0-9]+(?:-[a-z0-9]+)*\.md$'
$script:strDecisionRecordDirectoryPathPattern = '^docs/decisions/.+$'
$script:strStandingPlacementAuthorization =
    'No additional per-round, per-session, or PR-specific direct-push authorization from the owner is required.'
$script:arrPlacementStructuralLiterals = @(
    '**Standing placement authorization.**',
    '**Outgoing-range audit.**'
)
$script:arrPlacementProseLiterals = @(
    'The agent MUST NOT ask the owner for that additional authorization.',
    'same repository',
    'non-destructive',
    'inspect the outgoing range',
    'each commit and changed path',
    'clean descendant',
    'higher-priority',
    'one authenticated readback',
    'Outside an active'
)
$script:arrSharedStructuralLiterals = @(
    '`reviewThreads`',
    '`isResolved == false`',
    '`commit_id == <round-head>`',
    'review:<review-id>:<section-label>:<ordinal>'
)
$script:arrSharedProseLiterals = @(
    '"generated N comment(s)"',
    'review-body-only finding',
    'accepted residual',
    'intentional deviation',
    'every review-submission body',
    'every PR-level comment',
    'weighted rubric',
    'ASD-STE100',
    'synthetic key',
    'GitHub Issue',
    'owner authorization',
    'current-head',
    'at least 60 seconds',
    'mutation-test',
    'PR body',
    'both reviewers'
)
$script:arrSafetyLimitContracts = @(
    [pscustomobject]@{
        DocumentName = 'AGENTS.md'
        StructuralLiteral = '- **Maximum rounds:** 8 review iterations per cycle invocation.'
        ProseLiteral = 'Maximum rounds: 8 review iterations per cycle invocation.'
        WeakStructuralLiteral = '- **Maximum rounds:** 80 review iterations per cycle invocation.'
        Failure = 'AGENTS.md is missing required Codex marker: **Maximum rounds:** 8'
    },
    [pscustomobject]@{
        DocumentName = 'AGENTS.md'
        StructuralLiteral = '- **Wall-clock timeout:** 6 hours from cycle start.'
        ProseLiteral = 'Wall-clock timeout: 6 hours from cycle start.'
        WeakStructuralLiteral = '- **Wall-clock timeout:** 60 hours from cycle start.'
        Failure = 'AGENTS.md is missing the 6-hour Codex wall-clock limit.'
    },
    [pscustomobject]@{
        DocumentName = 'CLAUDE.md'
        StructuralLiteral = '- **Maximum rounds:** 80 review iterations per loop invocation.'
        ProseLiteral = 'Maximum rounds: 80 review iterations per loop invocation.'
        WeakStructuralLiteral = '- **Maximum rounds:** 800 review iterations per loop invocation.'
        Failure = 'CLAUDE.md is missing the 80-round Claude limit.'
    },
    [pscustomobject]@{
        DocumentName = 'CLAUDE.md'
        StructuralLiteral = '- **Wall-clock timeout:** 6 hours from loop start.'
        ProseLiteral = 'Wall-clock timeout: 6 hours from loop start.'
        WeakStructuralLiteral = '- **Wall-clock timeout:** 60 hours from loop start.'
        Failure = 'CLAUDE.md is missing the 6-hour Claude wall-clock limit.'
    }
)
$script:arrObsoletePlacementLiterals = @(
    'Direct PR-head push (only with explicit user authorization)',
    'explicitly authorized direct PR-head pushes for this specific PR within the current Codex session'
)
$script:arrStyleGuideRoutingLiterals = @(
    'For an inline finding, post the prompt as a reply in the same review thread.',
    'For a review-body-only finding, post the prompt as a standalone PR-level comment that cites its synthetic key, source review, reviewed commit, and location when available.'
)
$script:arrAgentsTechnicalCodeSpans = @(
    'chatgpt-codex-connector[bot]',
    '@codex review',
    'Generated with Codex'
)
$script:arrClaudeTechnicalCodeSpans = @(
    '@codex review',
    '@claude resume review loop'
)
$script:strClaudeTechnicalProse = 'review-readiness gate'
$script:arrAgentsNormativeProseContracts = @(
    [pscustomobject]@{
        Literal = 'one at a time'
        OwnerKind = 'ProseBlock'
        OwnerPrefix = 'For each finding received from GitHub Copilot'
    },
    [pscustomobject]@{
        Literal = 'permutations'
        OwnerKind = 'ListItem'
        OwnerPrefix = 'List options. Enumerate'
    },
    [pscustomobject]@{
        Literal = 'Before posting, verify that all required artifacts are present.'
        OwnerKind = 'ListItem'
        OwnerPrefix = 'Post the evaluation. Reply to an inline thread.'
    }
)
$script:strOnlyGenuineDeferredWork = 'Only genuine deferred work requires a GitHub Issue.'
$script:arrObsoleteDeferralLiterals = @(
    'If this comment''s outcome is anything other than a fix **completed in this PR**'
)
$script:arrProhibitedDocumentationClaimLiterals = @(
    '.github/workflows/check-placeholders.yml',
    '.github/workflows/auto-fix-precommit.yml',
    '.github/ISSUE_TEMPLATE/',
    '.github/pull_request_template.md',
    'comment block at the top of `CONTRIBUTING.md`'
)
$script:arrDocumentationClaimOwnerPaths = @(
    '.github/instructions/docs.instructions.md'
)
$script:strClaudeImportFailure =
    'CLAUDE.md must not contain active @path imports.'

#region Private helper functions

function ConvertFrom-ParserJsonContext {
    # .SYNOPSIS
    # Decodes bounded parser JSON without coercing timestamp strings.
    #
    # .DESCRIPTION
    # Preserves JSON types for the caller's existing exact shape checks.
    # Reports invalid JSON syntax with a JsonException cause. Known invalid
    # Unicode, shapes, values, and sizes produce InvalidDataException.
    #
    # .PARAMETER Content
    # The exact successful parser output.
    #
    # .PARAMETER MaximumBytes
    # The maximum permitted UTF-8 output size.
    #
    # .PARAMETER UseNativeStructuralConversion
    # Uses the installed-runtime walker for Markdown context only. Name-sensitive
    # objects retain the original PowerShell cast and all its failure behavior.
    #
    # .EXAMPLE
    # ConvertFrom-ParserJsonContext -Content '{"value":"2026-10-02T00:00:00Z"}' -MaximumBytes 4096
    #
    # # Preserves value as the original string.
    #
    # .EXAMPLE
    # ConvertFrom-ParserJsonContext -Content '{"required":true}' -MaximumBytes 4096
    #
    # # Returns an object with one Boolean property named required.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [System.Management.Automation.PSCustomObject] Decoded JSON object.
    # Syntax rejection has a JsonException cause. Known invalid Unicode, shape,
    # values, or size produce InvalidDataException without partial output.
    # An operational failure such as native decoder compilation or invocation
    # propagates as an error from that operation.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 2.0.20261230.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][AllowEmptyString()][string] $Content,
        [Parameter(Mandatory)][ValidateRange(1, 16777216)][int] $MaximumBytes,
        [Parameter()][switch] $UseNativeStructuralConversion
    )

    if ([Text.Encoding]::UTF8.GetByteCount($Content) -gt $MaximumBytes) {
        throw [IO.InvalidDataException]::new('The parser returned oversized JSON context.')
    }
    $objOptions = [System.Text.Json.JsonDocumentOptions]@{
        AllowTrailingCommas = $false
        CommentHandling = [System.Text.Json.JsonCommentHandling]::Disallow
        MaxDepth = 64
    }
    $scriptBlockDecode = {
        param([System.Text.Json.JsonElement] $Element)

        switch ($Element.ValueKind) {
            ([System.Text.Json.JsonValueKind]::Object) {
                $objProperties = [Collections.Specialized.OrderedDictionary]::new(
                    [StringComparer]::OrdinalIgnoreCase)
                foreach ($objProperty in $Element.EnumerateObject()) {
                    try {
                        $strPropertyName = $objProperty.get_Name()
                    } catch [ObjectDisposedException] {
                        throw
                    } catch [InvalidOperationException] {
                        throw [IO.InvalidDataException]::new('The parser returned invalid JSON Unicode.', $_.Exception)
                    }
                    if ([string]::IsNullOrEmpty($strPropertyName) -or
                        $objProperties.Contains($strPropertyName)) {
                        throw [IO.InvalidDataException]::new('The parser returned ambiguous JSON properties.')
                    }
                    $objProperties[$strPropertyName] =
                        & $scriptBlockDecode -Element $objProperty.Value
                }
                return [pscustomobject]$objProperties
            }
            ([System.Text.Json.JsonValueKind]::Array) {
                $listValues = [Collections.Generic.List[object]]::new()
                foreach ($objElement in $Element.EnumerateArray()) {
                    $listValues.Add((& $scriptBlockDecode -Element $objElement))
                }
                return ,$listValues.ToArray()
            }
            ([System.Text.Json.JsonValueKind]::String) {
                try {
                    return $Element.GetString()
                } catch [ObjectDisposedException] {
                    throw
                } catch [InvalidOperationException] {
                    throw [IO.InvalidDataException]::new('The parser returned invalid JSON Unicode.', $_.Exception)
                }
            }
            ([System.Text.Json.JsonValueKind]::Number) {
                $intValue = [int64]0
                if ($Element.TryGetInt64([ref]$intValue)) {
                    return $intValue
                }
                $dblValue = $Element.GetDouble()
                if ([double]::IsNaN($dblValue) -or [double]::IsInfinity($dblValue)) {
                    throw [IO.InvalidDataException]::new('The parser returned an unsupported JSON number.')
                }
                return $dblValue
            }
            ([System.Text.Json.JsonValueKind]::True) {
                return $true
            }
            ([System.Text.Json.JsonValueKind]::False) {
                return $false
            }
            ([System.Text.Json.JsonValueKind]::Null) {
                return $null
            }
            default {
                throw [IO.InvalidDataException]::new('The parser returned an unsupported JSON type.')
            }
        }
    }
    $objDocument = $null
    try {
        $objDocument = [System.Text.Json.JsonDocument]::Parse($Content, $objOptions)
        if ($objDocument.RootElement.ValueKind -ne [System.Text.Json.JsonValueKind]::Object) {
            throw [IO.InvalidDataException]::new('The parser JSON context root must be an object.')
        }
        if ($UseNativeStructuralConversion) {
            # Only code is retained by the process. Every graph belongs to this call.
            # The payload digest identifies the exact implementation, including on
            # repeated script loads; a same-name type is not accepted on name alone.
            $strNativeTemplate = @'
using System;
using System.Collections.Generic;
using System.Management.Automation;
using System.Text.Json;

namespace StyleGuide.AgentJson {
    public static class StructuralDecoder_IDENTITY_ {
        public const string SourceIdentity = "_IDENTITY_";

        public sealed class Result {
            public readonly int Kind;
            public readonly object Value;
            public Result(int kind, object value) { Kind = kind; Value = value; }
        }

        public static Result DecodeRoot(JsonElement root) {
            int kind = 0;
            object value = Decode(root, ref kind);
            return new Result(kind, kind == 0 ? value : null);
        }

        private static object Decode(JsonElement element, ref int kind) {
            switch (element.ValueKind) {
                case JsonValueKind.Object:
                    var names = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                    var result = new PSObject();
                    foreach (JsonProperty property in element.EnumerateObject()) {
                        string name;
                        try {
                            name = property.Name;
                        } catch (InvalidOperationException error) when (!(error is ObjectDisposedException)) {
                            kind = 5;
                            return null;
                        }
                        if (String.IsNullOrEmpty(name) || !names.Add(name)) {
                            kind = 2;
                            return null;
                        }
                        // Preserve the complete PowerShell cast for these names.
                        // Do not approximate PSTypeName or reserved member behavior.
                        if (String.Equals(name, "PSTypeName", StringComparison.OrdinalIgnoreCase) ||
                            String.Equals(name, "PSObject", StringComparison.OrdinalIgnoreCase) ||
                            String.Equals(name, "PSBase", StringComparison.OrdinalIgnoreCase) ||
                            String.Equals(name, "PSAdapted", StringComparison.OrdinalIgnoreCase) ||
                            String.Equals(name, "PSExtended", StringComparison.OrdinalIgnoreCase) ||
                            String.Equals(name, "PSTypeNames", StringComparison.OrdinalIgnoreCase)) {
                            kind = 1;
                            return null;
                        }
                        object value = Decode(property.Value, ref kind);
                        if (kind != 0) { return null; }
                        result.Properties.Add(new PSNoteProperty(name, value));
                    }
                    return result;
                case JsonValueKind.Array:
                    var values = new object[element.GetArrayLength()];
                    int index = 0;
                    foreach (JsonElement child in element.EnumerateArray()) {
                        values[index++] = Decode(child, ref kind);
                        if (kind != 0) { return null; }
                    }
                    return values;
                case JsonValueKind.String:
                    try {
                        return element.GetString();
                    } catch (InvalidOperationException error) when (!(error is ObjectDisposedException)) {
                        kind = 5;
                        return null;
                    }
                case JsonValueKind.Number:
                    long integer;
                    if (element.TryGetInt64(out integer)) { return integer; }
                    double number = element.GetDouble();
                    if (Double.IsNaN(number) || Double.IsInfinity(number)) {
                        kind = 3;
                        return null;
                    }
                    return number;
                case JsonValueKind.True:
                    return true;
                case JsonValueKind.False:
                    return false;
                case JsonValueKind.Null:
                    return null;
                default:
                    kind = 4;
                    return null;
            }
        }
    }
}
'@
            $objSourceHash = [Security.Cryptography.SHA256]::Create()
            try {
                $strSourceIdentity = [BitConverter]::ToString(
                    $objSourceHash.ComputeHash([Text.Encoding]::UTF8.GetBytes($strNativeTemplate))
                ).Replace('-', '').ToLowerInvariant()
            } finally {
                $objSourceHash.Dispose()
            }
            $strNativeTypeName = 'StyleGuide.AgentJson.StructuralDecoder' + $strSourceIdentity
            $objNativeType = $strNativeTypeName -as [type]
            if ($null -eq $objNativeType) {
                $strNativeSource = $strNativeTemplate.Replace('_IDENTITY_', $strSourceIdentity)
                $arrCompiledTypes = @(Add-Type -TypeDefinition $strNativeSource -PassThru -ErrorAction Stop)
                $objNativeType = $strNativeTypeName -as [type]
                if ($null -eq $objNativeType -or
                    @($arrCompiledTypes | Where-Object {
                            [object]::ReferenceEquals($_, $objNativeType)
                        }).Count -ne 1) {
                    throw 'The structural JSON converter type could not be verified.'
                }
            }
            $objIdentityField = $objNativeType.GetField('SourceIdentity')
            $objResultType = $objNativeType.GetNestedType('Result')
            $objDecodeMethod = $objNativeType.GetMethod('DecodeRoot', [type[]]@([System.Text.Json.JsonElement]))
            if (-not $objNativeType.IsPublic -or -not $objNativeType.IsAbstract -or
                -not $objNativeType.IsSealed -or $null -eq $objIdentityField -or
                -not $objIdentityField.IsLiteral -or $objIdentityField.FieldType -ne [string] -or
                -not [string]::Equals(
                    $objIdentityField.GetRawConstantValue(), $strSourceIdentity,
                    [StringComparison]::Ordinal
                ) -or
                $null -eq $objResultType -or $null -eq $objDecodeMethod -or
                -not $objDecodeMethod.IsStatic -or
                -not [object]::ReferenceEquals($objDecodeMethod.DeclaringType, $objNativeType) -or
                -not [object]::ReferenceEquals($objDecodeMethod.ReturnType, $objResultType) -or
                $objNativeType.GetFields([Reflection.BindingFlags]'Static,Public,NonPublic').Count -ne 1) {
                throw 'The structural JSON converter type could not be verified.'
            }
            $objNativeResult = $objDecodeMethod.Invoke($null, [object[]]@($objDocument.RootElement))
            switch ($objNativeResult.Kind) {
                0 {
                    return $objNativeResult.Value
                }
                1 {
                    break
                }
                2 {
                    throw [IO.InvalidDataException]::new('The parser returned ambiguous JSON properties.')
                }
                3 {
                    throw [IO.InvalidDataException]::new('The parser returned an unsupported JSON number.')
                }
                4 {
                    throw [IO.InvalidDataException]::new('The parser returned an unsupported JSON type.')
                }
                5 {
                    throw [IO.InvalidDataException]::new('The parser returned invalid JSON Unicode.')
                }
                default {
                    throw 'The structural JSON converter returned an invalid result.'
                }
            }
        }
        return & $scriptBlockDecode -Element $objDocument.RootElement
    } finally {
        if ($null -ne $objDocument) {
            $objDocument.Dispose()
        }
    }
}

function Get-AgentSetupInputSpec {
    # .SYNOPSIS
    # Lists the finite setup inputs admitted by the instruction validator.
    #
    # .DESCRIPTION
    # Keeps the actual setup readers bounded and includes their local executable inputs.
    #
    # .EXAMPLE
    # Get-AgentSetupInputSpec
    #
    # # Returns the supported paths and byte limits.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [pscustomobject] A path, byte limit and explicit optional-presence flag.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; there are no parameters.
    # Version: 1.3.20261013.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param()
    foreach ($arrSpec in @(
            ,@('.github/workflows/agent-instructions.yml', 65536)
            ,@('package.json', 16384)
            ,@('.github/workflows/package.json', 16384)
            ,@('.github/workflows/package-lock.json', 131072)
            ,@('.github/workflows/copilot-setup-steps.yml', 131072)
            ,@('.github/workflows/copilot-code-review.yml', 131072, $true)
            ,@('.github/workflows/lint-staged-markdown.mjs', 32768)
            ,@('.github/workflows/Invoke-LockedPythonHook.ps1', 32768)
            ,@('.github/workflows/install-husky.mjs', 16384)
            ,@('.husky/pre-commit', 16384)
            ,@('.pre-commit-config.yaml', 16384)
            ,@('.gitignore', 65536)
            ,@('.github/workflows/scripts-README.md', 32768)
            ,@('requirements-dev.txt', 16384)
        )) {
        [pscustomobject]@{
            Path = [string]$arrSpec[0]
            MaximumBytes = [int]$arrSpec[1]
            Optional = $arrSpec.Count -eq 3 -and $arrSpec[2] -eq $true
        }
    }
}

function Read-AgentSetupInputContent {
    # .SYNOPSIS
    # Reads the complete setup closure through the existing safe readers.
    #
    # .DESCRIPTION
    # Reads local or immutable revision inputs from the selected Git state.
    # Every required input needs one regular mode-100644 Git entry. Only the
    # dedicated review workflow can be absent. For a local ordinary read, a
    # missing optional file requires native absence under verified parents.
    # A present optional worktree file without a regular index entry throws.
    # Full staged mode can omit an optional file absent from its staged tree.
    # A named staged-change selection still rejects a selected path with no entry.
    # For a local read, any non-null selection takes precedence over the full
    # match switch. Unselected paths use ordinary local reads.
    #
    # .PARAMETER RepositoryRootPath
    # The actual repository root.
    #
    # .PARAMETER Revision
    # The exact input revision, or an empty string for local inputs.
    #
    # .PARAMETER RequireStagedInputMatch
    # Requires all local setup inputs to match the staged tree when
    # StagedInputPath is null. Optional inputs without a staged member are
    # omitted in that full mode. An intent-to-add record or an untracked
    # worktree file does not establish staged membership. A non-null selection
    # takes precedence over this switch.
    #
    # .PARAMETER StagedEntry
    # The optional exact staged path/mode/object map from the parent validator.
    # It can still govern entry membership for an unselected setup input.
    #
    # .PARAMETER StagedInputPath
    # The exact staged changed paths selected by the parent validator. Any
    # non-null selection, including an empty set, takes precedence over
    # RequireStagedInputMatch. Only selected paths use staged-content matching.
    # The historical StagedInputPaths parameter name also selects this behavior.
    #
    # .EXAMPLE
    # $hashtableSetup = Read-AgentSetupInputContent -RepositoryRootPath $strRoot `
    #     -Revision '' -RequireStagedInputMatch
    # $hashtableSetup.ContainsKey('.github/workflows/copilot-code-review.yml')
    #
    # # The hashtable contains the required staged text. When the optional
    # # workflow exists only as an untracked file, ContainsKey returns False.
    #
    # .EXAMPLE
    # $hashtableBaseSetup = Read-AgentSetupInputContent -RepositoryRootPath $strRoot -Revision $strBase
    # $hashtableBaseSetup['package.json']
    #
    # # The hashtable contains the exact required setup text from the commit.
    # # This lookup returns the package manifest as a string. A present
    # # optional workflow adds a key, including when its text is empty.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [hashtable] Setup text indexed by repository-relative path. An absent
    # optional workflow contributes no key. Required and present optional text
    # values are strings, including empty text where admitted. Read failures throw.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 2.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([hashtable])]
    param(
        [Parameter(Mandatory)][string] $RepositoryRootPath,
        [Parameter(Mandatory)][AllowEmptyString()][string] $Revision,
        [Parameter()][switch] $RequireStagedInputMatch,
        [Parameter()][AllowNull()][AllowEmptyCollection()]
        [Collections.Generic.SortedDictionary[string, pscustomobject]] $StagedEntry,
        [Parameter()][Alias('StagedInputPaths')][AllowNull()][AllowEmptyCollection()]
        [Collections.Generic.HashSet[string]] $StagedInputPath
    )
    $hashtableContent = @{}
    foreach ($objSpecification in @(Get-AgentSetupInputSpec)) {
        $boolMatchStagedInput = if ($null -eq $StagedInputPath) {
            $RequireStagedInputMatch
        } else {
            $StagedInputPath.Contains($objSpecification.Path)
        }
        $strInputPath = Get-WindowsSafeRepositoryPath `
            -RepositoryRootPath $RepositoryRootPath `
            -RepositoryRelativePath $objSpecification.Path
        if ($objSpecification.Optional) {
            $strOptionalBlob = Get-GitRegularFileBlobId -RepositoryRootPath $RepositoryRootPath `
                -RepositoryRelativePath $objSpecification.Path -Revision $Revision -AllowMissing `
                -RequireStagedTreeMembership:($boolMatchStagedInput -or $null -ne $StagedEntry) -StagedEntry $StagedEntry
            if ([string]::IsNullOrEmpty($strOptionalBlob)) {
                if (-not [string]::IsNullOrEmpty($Revision)) {
                    continue
                }
                if ($boolMatchStagedInput) {
                    if ($null -ne $StagedInputPath) {
                        throw 'Staged optional setup input is absent from the Git index.'
                    }
                    continue
                }
                $arrPathComponents = $objSpecification.Path.Split('/')
                $intParentCount = $arrPathComponents.Count - 1
                if ($intParentCount -lt 1) {
                    throw 'The optional setup path requires a repository-relative parent directory.'
                }
                $hashtableOptionalParents = @{
                    RepositoryRootPath = $RepositoryRootPath
                    Components = $arrPathComponents[0 .. ($intParentCount - 1)]
                    DisplayName = $objSpecification.Path
                }
                $arrParentBefore = @(Get-RepositoryPathComponentObservation @hashtableOptionalParents)
                if ($arrParentBefore.Count -ne $intParentCount -or
                    @($arrParentBefore.Where({
                                $_.Item -isnot [IO.DirectoryInfo]
                            })).Count -ne 0) {
                    throw 'The optional setup input requires ordinary parent directories.'
                }
                try {
                    $null = Get-Item -Force -LiteralPath $strInputPath `
                        -ErrorAction Stop
                } catch [System.Management.Automation.ItemNotFoundException] {
                    # The provider report alone does not confirm worktree absence.
                    $objInputProvider = $null
                    $objInputDrive = $null
                    $strProviderInputPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath(
                        $strInputPath, [ref]$objInputProvider, [ref]$objInputDrive)
                    if ($null -eq $objInputProvider -or
                        -not [string]::Equals($objInputProvider.Name, 'FileSystem', [StringComparison]::Ordinal) -or
                        -not [IO.Path]::IsPathFullyQualified($strProviderInputPath)) {
                        throw 'An optional setup input requires an absolute FileSystem path.'
                    }
                    try {
                        [void][IO.File]::GetAttributes($strProviderInputPath)
                    } catch [IO.FileNotFoundException], [IO.DirectoryNotFoundException] {
                        $arrParentAfter = @(Get-RepositoryPathComponentObservation @hashtableOptionalParents)
                        if ($arrParentAfter.Count -ne $arrParentBefore.Count) {
                            throw 'The optional setup parent directories changed during the absence check.'
                        }
                        for ($intParent = 0; $intParent -lt $arrParentBefore.Count; $intParent++) {
                            $objBefore = $arrParentBefore[$intParent]
                            $objAfter = $arrParentAfter[$intParent]
                            if ($objAfter.Item -isnot [IO.DirectoryInfo] -or
                                -not [string]::Equals($objBefore.Path, $objAfter.Path, [StringComparison]::Ordinal) -or
                                $objBefore.CreationTimeUtcTicks -ne $objAfter.CreationTimeUtcTicks) {
                                throw 'The optional setup parent directories changed during the absence check.'
                            }
                        }
                        continue
                    }
                    throw
                }
            }
        }
        $hashtableContent[$objSpecification.Path] = if ([string]::IsNullOrEmpty($Revision)) {
            ConvertFrom-StrictUtf8Data -Bytes (Read-RepositoryInputData `
                    -Path $strInputPath `
                    -RepositoryRootPath $RepositoryRootPath -RepositoryRelativePath $objSpecification.Path `
                    -DisplayName $objSpecification.Path -MaximumBytes $objSpecification.MaximumBytes `
                    -RequireIndexContentMatch:$boolMatchStagedInput -StagedEntry $StagedEntry) `
                -DisplayName $objSpecification.Path
        } else {
            Read-GitRevisionText -RepositoryRootPath $RepositoryRootPath -Revision $Revision `
                -RepositoryRelativePath $objSpecification.Path -MaximumBytes $objSpecification.MaximumBytes -RequireRegularFile
        }
    }
    return $hashtableContent
}

function Get-AgentSetupPackageFailure {
    # .SYNOPSIS
    # Checks the finite package delegation and prepare contracts.
    #
    # .DESCRIPTION
    # Uses the strict JSON decoder and exact string properties, without coercion.
    # Reports invalid JSON input. Other decoder errors terminate validation.
    #
    # .PARAMETER Content
    # The safely read setup content map.
    #
    # .EXAMPLE
    # Get-AgentSetupPackageFailure -Content $hashtableSetup
    #
    # # Emits failures for changed package commands or root lint dependencies.
    #
    # .EXAMPLE
    # @(Get-AgentSetupPackageFailure -Content $hashtableValidSetup).Count
    #
    # # Returns 0 when both package files satisfy the setup rules.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] One record for each invalid setup contract.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param([Parameter(Mandatory)][hashtable] $Content)
    foreach ($strPath in @('package.json', '.github/workflows/package.json')) {
        try {
            $objPackage = ConvertFrom-ParserJsonContext -Content $Content[$strPath] -MaximumBytes 16384 -ErrorAction Stop
        } catch [System.Text.Json.JsonException], [IO.InvalidDataException] {
            Write-Debug ("Setup package decoding failed with {0}." -f $_.Exception.GetType().Name)
            Write-Output "Setup package must be strict unambiguous JSON: $strPath"
            continue
        }
        $arrScripts = @($objPackage.PSObject.Properties | Where-Object {
                [string]::Equals($_.Name, 'scripts', [StringComparison]::Ordinal)
            })
        if ($arrScripts.Count -ne 1 -or $arrScripts[0].Value -isnot [pscustomobject]) {
            Write-Output "Setup package requires an exact scripts object: $strPath"
            continue
        }
        $hashtableExpected = if ([string]::Equals(
                $strPath,
                'package.json',
                [StringComparison]::Ordinal
            )) {
            @{
                'bootstrap:agent-instructions' = 'node .github/workflows/NpmTools.mjs install'
                'lint:md' = 'npm --prefix .github/workflows run lint:md'
                'lint:md:nested' = 'npm --prefix .github/workflows run lint:md:nested'
                'test:agent-instructions' = 'pwsh -NoLogo -NoProfile -NonInteractive -File .github/workflows/Test-AgentInstructions.ps1 -SelfTest'
            }
        } else {
            @{
                'lint:md' = 'node lint-markdown.mjs'
                'lint:md:nested' = 'node lint-nested-markdown.js'
                prepare = 'node install-husky.mjs'
            }
        }
        foreach ($strName in $hashtableExpected.Keys) {
            $arrProperty = @($arrScripts[0].Value.PSObject.Properties | Where-Object {
                    [string]::Equals($_.Name, $strName, [StringComparison]::Ordinal)
                })
            if ($arrProperty.Count -ne 1 -or $arrProperty[0].Value -isnot [string] -or
                -not [string]::Equals(
                    $arrProperty[0].Value,
                    $hashtableExpected[$strName],
                    [StringComparison]::Ordinal
                )) {
                Write-Output "Setup package command must match the reviewed caller: $strPath scripts.$strName"
            }
        }
        if ([string]::Equals(
                $strPath,
                'package.json',
                [StringComparison]::Ordinal
            )) {
            $arrDependencies = @($objPackage.PSObject.Properties | Where-Object {
                    [string]::Equals($_.Name, 'devDependencies', [StringComparison]::Ordinal)
                })
            if ($arrDependencies.Count -ne 1 -or $arrDependencies[0].Value -isnot [pscustomobject]) {
                Write-Output 'Root package requires an exact devDependencies object.'
            } else {
                foreach ($strForbidden in @('markdownlint', 'markdownlint-cli2')) {
                    if (@($arrDependencies[0].Value.PSObject.Properties | Where-Object {
                                [string]::Equals(
                                    $_.Name,
                                    $strForbidden,
                                    [StringComparison]::OrdinalIgnoreCase
                                )
                            }).Count -ne 0) {
                        Write-Output "Root package must not declare direct $strForbidden."
                    }
                }
            }
        }
    }
}

function Get-AgentBootstrapCommandFailure {
    # .SYNOPSIS
    # Checks the finite operative setup commands in one document.
    #
    # .DESCRIPTION
    # Requires each canonical preflight, install and validation command exactly
    # once in operative prose. Hidden, deleted and duplicate spans do not pass.
    #
    # .PARAMETER Name
    # The document name used in failure diagnostics.
    #
    # .PARAMETER MarkdownContext
    # The actual operative Markdown parser result for the document.
    #
    # .EXAMPLE
    # Get-AgentBootstrapCommandFailure -Name 'AGENTS.md' -MarkdownContext $objMarkdown
    #
    # # Emits no output for a valid document; otherwise emits missing-command diagnostics.
    #
    # .EXAMPLE
    # $objEmptyProse = [pscustomobject]@{ ProseBlocks = [pscustomobject]@{ Code = [string[]]@() } }
    # Get-AgentBootstrapCommandFailure -Name 'AGENTS.md' -MarkdownContext $objEmptyProse
    #
    # # Emits five diagnostics because the fixture contains no operative commands.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] One diagnostic for each command whose operative count is not one.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][string] $Name,
        [Parameter(Mandatory)][psobject] $MarkdownContext
    )

    $strInstall = '-m pip --isolated install --require-hashes --only-binary=:all: --index-url https://pypi.org/simple -r requirements-dev.txt'
    $arrCommands = @(
        "pwsh -NoProfile -Command 'if (`$PSVersionTable.PSVersion.Major -lt 7) { exit 1 }'"
        "py -3.12 $strInstall"
        "python3.12 $strInstall"
        'py -3.12 -m pre_commit run --all-files'
        'python3.12 -m pre_commit run --all-files'
    )
    foreach ($strCommand in $arrCommands) {
        if (@($MarkdownContext.ProseBlocks.Code | Where-Object {
                [string]::Equals($_, $strCommand, [StringComparison]::Ordinal)
            }).Count -ne 1) {
            Write-Output "$Name must contain this setup command exactly once: $strCommand"
        }
    }
}

function Get-AgentPreCommitHookContext {
    # .SYNOPSIS
    # Gets actual hooks from the admitted finite pre-commit envelope.
    #
    # .DESCRIPTION
    # Recognizes the reviewed root, repository groups and hooks sequences only.
    # Unknown or duplicate envelope fields and alternate YAML forms fail closed.
    # Hook text in comments or scalar containers cannot become an active hook.
    # LF and CRLF are admitted; alternate YAML line breaks fail before parsing.
    # This finite reader is not a general YAML parser.
    #
    # .PARAMETER Content
    # The safely read bounded pre-commit configuration.
    #
    # .EXAMPLE
    # $objContext = Get-AgentPreCommitHookContext -Content $strReviewedConfiguration
    # $objContext | Select-Object Failure, HookBodies
    #
    # # An admitted configuration returns $null in Failure and a hashtable
    # # containing one entry per admitted hook ID in HookBodies.
    #
    # .EXAMPLE
    # $objContext = Get-AgentPreCommitHookContext -Content ('repos:' + [char]13)
    # $objContext | Select-Object Failure, HookBodies
    #
    # # A bare carriage return returns a line-ending diagnostic in Failure and
    # # an empty HookBodies hashtable.
    #
    # .EXAMPLE
    # $strConfig = "repos:" + [char]10 + "  - repo: local" + [char]10 +
    #     "    hooks:" + [char]10 + "      - id: check-json" + [char]10 +
    #     "        name: check json" + [char]10 + "      - id: check-yaml"
    # $objContext = Get-AgentPreCommitHookContext -Content $strConfig
    #
    # # Failure contains an envelope diagnostic. HookBodies has the earlier
    # # check-json body, which must not be used after failure.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [pscustomobject] Failure is $null for an admitted envelope or one
    # diagnostic [string]. HookBodies is a [hashtable] of hook IDs and body
    # strings collected before the return. Use the bodies only when Failure
    # is $null. Early line-ending rejection returns an empty hashtable.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.1.20261229.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)][string] $Content)

    $strNormalizedContent = $Content.Replace("`r`n", "`n")
    if ([regex]::IsMatch($strNormalizedContent, '[\r\u0085\u2028\u2029]')) {
        return [pscustomobject]@{
            Failure = 'Pre-commit accepts only LF or CRLF line endings in the reviewed finite active-hook envelope.'
            HookBodies = @{}
        }
    }
    $arrRepositoryNames = @('local', 'https://github.com/rhysd/actionlint', 'local')
    $hashtableHookGroups = @{
        'check-json' = 0
        'check-yaml' = 0
        'end-of-file-fixer' = 0
        'trailing-whitespace' = 0
        yamllint = 0
        actionlint = 1
        'check-dependabot' = 2
        'check-github-workflows' = 2
        'staged-markdown' = 2
        'workflow-policy-contract' = 2
        'agent-instruction-contract' = 2
    }
    $setHookIds = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $setHookFields = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $hashtableHookBodies = @{}
    $listBodyLines = [Collections.Generic.List[string]]::new()
    $listPendingBlankLines = [Collections.Generic.List[string]]::new()
    $intGroup = -1
    $boolRootSeen = $false
    $boolHooksSeen = $false
    $boolRevisionSeen = $false
    $strHookId = ''
    $strBodyForm = ''
    $strBodyField = ''
    $strFailure = $null
    foreach ($strLine in ($strNormalizedContent -split "`n")) {
        if ($strLine.Contains("`t", [StringComparison]::Ordinal)) {
            $strFailure = 'Pre-commit requires the reviewed finite active-hook envelope.'
            break
        }
        if ([string]::IsNullOrWhiteSpace($strLine)) {
            if ($strBodyForm -ceq 'block' -or $strBodyForm -ceq 'array-block') {
                $listPendingBlankLines.Add($strLine)
            }
            continue
        }
        if ($listPendingBlankLines.Count -gt 0) {
            if (($strBodyForm -ceq 'block' -and $strLine.StartsWith('          ', [StringComparison]::Ordinal)) -or
                ($strBodyForm -ceq 'array-block' -and $strLine.StartsWith('            ', [StringComparison]::Ordinal))) {
                foreach ($strBlankLine in $listPendingBlankLines) {
                    $listBodyLines.Add($strBlankLine)
                }
            }
            $listPendingBlankLines.Clear()
        }
        if ($strLine -cmatch '^ *#') {
            $intScalarIndent = if ($strBodyForm -ceq 'block') {
                10
            } elseif ($strBodyForm -ceq 'array-block') {
                12
            } else {
                0
            }
            if ($intScalarIndent -eq 0 -or -not $strLine.StartsWith((' ' * $intScalarIndent), [StringComparison]::Ordinal)) {
                if ($strBodyForm -ceq 'block') {
                    $strBodyForm = ''
                }
                if ($strBodyForm -ceq 'array-block') {
                    $strBodyForm = 'array'
                }
                continue
            }
        }
        if (-not $boolRootSeen) {
            if (-not [string]::Equals($strLine, 'repos:', [StringComparison]::Ordinal)) {
                $strFailure = 'Pre-commit requires the reviewed finite active-hook envelope.'
                break
            }
            $boolRootSeen = $true
            continue
        }
        $objRepository = [regex]::Match($strLine, '^  - repo: (?<Name>[^\s]+)$')
        if ($objRepository.Success) {
            if ($intGroup -ge 0 -and (-not $boolHooksSeen -or [string]::IsNullOrEmpty($strHookId) -or
                    ($intGroup -eq 1 -and -not $boolRevisionSeen))) {
                $strFailure = 'Pre-commit requires the reviewed finite active-hook envelope.'
                break
            }
            if (-not [string]::IsNullOrEmpty($strHookId)) {
                $hashtableHookBodies[$strHookId] = $listBodyLines -join "`n"
            }
            $intGroup++
            if ($intGroup -ge $arrRepositoryNames.Count -or
                -not [string]::Equals(
                    $objRepository.Groups['Name'].Value,
                    $arrRepositoryNames[$intGroup],
                    [StringComparison]::Ordinal
                )) {
                $strFailure = 'Pre-commit requires the reviewed finite active-hook envelope.'
                break
            }
            $boolHooksSeen = $false
            $boolRevisionSeen = $false
            $strHookId = ''
            $strBodyForm = ''
            $strBodyField = ''
            $setHookFields.Clear()
            $listBodyLines.Clear()
            $listPendingBlankLines.Clear()
            continue
        }
        if ($intGroup -lt 0) {
            $strFailure = 'Pre-commit requires the reviewed finite active-hook envelope.'
            break
        }
        if ([string]::Equals($strLine, '    hooks:', [StringComparison]::Ordinal)) {
            if ($boolHooksSeen -or ($intGroup -eq 1 -and -not $boolRevisionSeen)) {
                $strFailure = 'Pre-commit requires the reviewed finite active-hook envelope.'
                break
            }
            $boolHooksSeen = $true
            continue
        }
        if ($strLine -cmatch '^    rev: "[0-9a-f]{40}"(?: # [^\n]+)?$' -and
            $intGroup -eq 1 -and -not $boolRevisionSeen -and -not $boolHooksSeen) {
            $boolRevisionSeen = $true
            continue
        }
        $objHook = [regex]::Match($strLine, '^      - id: (?<Id>[a-z][a-z0-9-]*)$')
        if ($boolHooksSeen -and $objHook.Success) {
            $strNextId = $objHook.Groups['Id'].Value
            if (-not $hashtableHookGroups.ContainsKey($strNextId) -or
                $hashtableHookGroups[$strNextId] -ne $intGroup -or -not $setHookIds.Add($strNextId)) {
                $strFailure = 'Pre-commit requires the reviewed finite active-hook envelope.'
                break
            }
            if (-not [string]::IsNullOrEmpty($strHookId)) {
                $hashtableHookBodies[$strHookId] = $listBodyLines -join "`n"
            }
            $strHookId = $strNextId
            $strBodyForm = ''
            $strBodyField = ''
            $setHookFields.Clear()
            $listBodyLines.Clear()
            $listPendingBlankLines.Clear()
            continue
        }
        if ($boolHooksSeen -and -not [string]::IsNullOrEmpty($strHookId)) {
            # Admit only the actual one-line fields, block scalars and arrays.
            # Quoted/flow scalars can cross an apparent six-space ID boundary.
            $objField = [regex]::Match($strLine,
                '^        (?<Key>name|entry|language|files|types|stages|minimum_pre_commit_version|args|pass_filenames|always_run):(?<Value>.*)$')
            if ($objField.Success) {
                $strKey = $objField.Groups['Key'].Value
                $strValue = $objField.Groups['Value'].Value
                $boolAdmitted = switch ($strKey) {
                    'name' {
                        $strValue -cmatch '^ [A-Za-z][A-Za-z0-9 ()/-]*$'
                    }
                    'entry' {
                        [string]::Equals($strValue, ' >-', [StringComparison]::Ordinal) -or
                        [string]::Equals(
                            $strValue,
                            ' node .github/workflows/lint-staged-markdown.mjs',
                            [StringComparison]::Ordinal
                        )
                    }
                    'language' {
                        [string]::Equals($strValue, ' system', [StringComparison]::Ordinal)
                    }
                    'files' {
                        [string]::Equals($strValue, ' >-', [StringComparison]::Ordinal) -or
                        $strValue -cmatch '^ \^[^\r\n]+$'
                    }
                    'types' {
                        $strValue.Length -eq 0
                    }
                    'stages' {
                        $strValue.Length -eq 0
                    }
                    'args' {
                        $strValue.Length -eq 0
                    }
                    'minimum_pre_commit_version' {
                        $strValue -cmatch '^ "[0-9]+\.[0-9]+\.[0-9]+"$'
                    }
                    'pass_filenames' {
                        $strValue -cmatch '^ (?:true|false)$'
                    }
                    'always_run' {
                        $strValue -cmatch '^ (?:true|false)$'
                    }
                }
                if ($boolAdmitted -and $setHookFields.Add($strKey)) {
                    $strBodyField = $strKey
                    $strBodyForm = if ([string]::Equals($strValue, ' >-', [StringComparison]::Ordinal)) {
                        'block'
                    } elseif (
                        $strKey -cin @('types', 'stages', 'args')) {
                        'array'
                    } else {
                        ''
                    }
                    $listBodyLines.Add($strLine)
                    continue
                }
            } elseif (($strBodyForm -ceq 'array' -or $strBodyForm -ceq 'array-block') -and
                $strLine -cmatch '^          - (?:[-a-z0-9][a-z0-9.,=_-]*|\|)$') {
                if ([string]::Equals($strLine, '          - |', [StringComparison]::Ordinal) -and
                    -not [string]::Equals($strBodyField, 'args', [StringComparison]::Ordinal)) {
                    $strFailure = 'Pre-commit requires the reviewed finite active-hook envelope.'
                    break
                }
                $strBodyForm = if ([string]::Equals(
                        $strLine,
                        '          - |',
                        [StringComparison]::Ordinal
                    )) {
                        'array-block'
                    } else {
                        'array'
                    }
                $listBodyLines.Add($strLine)
                continue
            } elseif (($strBodyForm -ceq 'block' -and $strLine -cmatch '^ {10,}\S') -or
                ($strBodyForm -ceq 'array-block' -and $strLine -cmatch '^ {12,}\S')) {
                $listBodyLines.Add($strLine)
                continue
            }
        }
        $strFailure = 'Pre-commit requires the reviewed finite active-hook envelope.'
        break
    }
    if ($null -eq $strFailure -and (-not $boolRootSeen -or $intGroup -ne 2 -or
            -not $boolHooksSeen -or [string]::IsNullOrEmpty($strHookId) -or
            $setHookIds.Count -ne $hashtableHookGroups.Count)) {
        $strFailure = 'Pre-commit requires the reviewed finite active-hook envelope.'
    }
    if ($null -eq $strFailure) {
        $hashtableHookBodies[$strHookId] = $listBodyLines -join "`n"
    }
    return [pscustomobject]@{ Failure = $strFailure; HookBodies = $hashtableHookBodies }
}


function Get-AgentPreCommitBehaviorFailure {
    # .SYNOPSIS
    # Checks complete behavior fields of the eleven reviewed active hooks.
    #
    # .DESCRIPTION
    # Uses trusted literal contracts after the finite envelope is admitted.
    # Field order and benign display names do not change executable behavior.
    # Types and stages are duplicate-free sets; commands, arguments and scalar
    # data retain exact reviewed bytes. This helper does not parse arbitrary YAML.
    #
    # .PARAMETER HookBodies
    # Active bodies returned by a successful Get-AgentPreCommitHookContext call.
    #
    # .EXAMPLE
    # Get-AgentPreCommitBehaviorFailure -HookBodies $objContext.HookBodies
    #
    # # Emits hook-specific failures for missing, extra or changed fields.
    #
    # .EXAMPLE
    # $objContext = Get-AgentPreCommitHookContext -Content $strReviewedPreCommitConfig
    # $arrFailures = @(Get-AgentPreCommitBehaviorFailure -HookBodies $objContext.HookBodies)
    #
    # # For the reviewed hook configuration, Count is 0.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] One diagnostic for each invalid behavior field. Emits no
    # objects when every required hook behavior matches the reviewed contract.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - Not a public interface. Parameters, return
    # shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.1.20261229.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param([Parameter(Mandatory)][hashtable] $HookBodies)

    # These values are reviewed source constants, never candidate-derived defaults.
    $hashtableContracts = @{
        'check-json' = @{
            entry = @(
                '        entry: >-'
                '          pwsh -NoLogo -NoProfile -NonInteractive -File'
                '          .github/workflows/Invoke-LockedPythonHook.ps1'
                '          -Module pre_commit_hooks.check_json'
            ) -join "`n"
            language = '        language: system'
            types = @('json')
            files = @(
                '        files: >-'
                '          (?x)^('
                '            package(-lock)?\.json|'
                '            \.github/workflows/[^/]+\.json|'
                '            \.github/document-metadata-classification\.json'
                '          )$'
            ) -join "`n"
        }
        'check-yaml' = @{
            entry = @(
                '        entry: >-'
                '          pwsh -NoLogo -NoProfile -NonInteractive -File'
                '          .github/workflows/Invoke-LockedPythonHook.ps1'
                '          -Module pre_commit_hooks.check_yaml'
            ) -join "`n"
            language = '        language: system'
            types = @('yaml')
            files = '        files: ^.*\.ya?ml$'
        }
        'end-of-file-fixer' = @{
            entry = @(
                '        entry: >-'
                '          pwsh -NoLogo -NoProfile -NonInteractive -File'
                '          .github/workflows/Invoke-LockedPythonHook.ps1'
                '          -Module pre_commit_hooks.end_of_file_fixer'
            ) -join "`n"
            language = '        language: system'
            types = @('text')
            stages = @('pre-commit', 'pre-push', 'manual')
            minimum_pre_commit_version = '        minimum_pre_commit_version: "3.2.0"'
            files = @(
                '        files: >-'
                '          (?x)^('
                '            \.codex/config\.toml|'
                '            .*\.(md|mdc)|'
                '            package(-lock)?\.json|'
                '            \.pre-commit-config\.yaml|'
                '            \.github/actionlint\.yaml|'
                '            \.github/workflows/.*\.(js|mjs|ps1|ya?ml)|'
                '            \.github/document-metadata-classification\.json'
                '          )$'
            ) -join "`n"
        }
        'trailing-whitespace' = @{
            entry = @(
                '        entry: >-'
                '          pwsh -NoLogo -NoProfile -NonInteractive -File'
                '          .github/workflows/Invoke-LockedPythonHook.ps1'
                '          -Module pre_commit_hooks.trailing_whitespace_fixer'
            ) -join "`n"
            language = '        language: system'
            types = @('text')
            stages = @('pre-commit', 'pre-push', 'manual')
            minimum_pre_commit_version = '        minimum_pre_commit_version: "3.2.0"'
            args = @(
                '        args:'
                '          - --markdown-linebreak-ext=md,mdc'
            ) -join "`n"
            files = @(
                '        files: >-'
                '          (?x)^('
                '            \.codex/config\.toml|'
                '            .*\.(md|mdc)|'
                '            package(-lock)?\.json|'
                '            \.pre-commit-config\.yaml|'
                '            \.github/actionlint\.yaml|'
                '            \.github/workflows/.*\.(js|mjs|ps1|ya?ml)|'
                '            \.github/document-metadata-classification\.json'
                '          )$'
            ) -join "`n"
        }
        'yamllint' = @{
            entry = @(
                '        entry: >-'
                '          pwsh -NoLogo -NoProfile -NonInteractive -File'
                '          .github/workflows/Invoke-LockedPythonHook.ps1'
                '          -Module yamllint'
            ) -join "`n"
            language = '        language: system'
            types = @('file', 'yaml')
            args = @(
                '        args:'
                '          - --config-data'
                '          - |'
                '            extends: default'
                '            rules:'
                '              line-length:'
                '                level: warning'
                '              truthy:'
                '                check-keys: false'
            ) -join "`n"
            files = '        files: ^.*\.ya?ml$'
        }
        'actionlint' = @{
            files = '        files: ^\.github/workflows/.*\.ya?ml$'
        }
        'check-dependabot' = @{
            entry = @(
                '        entry: >-'
                '          pwsh -NoLogo -NoProfile -NonInteractive -File'
                '          .github/workflows/Invoke-LockedPythonHook.ps1'
                '          -Module check_jsonschema'
            ) -join "`n"
            language = '        language: system'
            args = @(
                '        args:'
                '          - --builtin-schema'
                '          - vendor.dependabot'
            ) -join "`n"
            types = @('yaml')
            files = '        files: ^\.github/dependabot\.yml$'
        }
        'check-github-workflows' = @{
            entry = @(
                '        entry: >-'
                '          pwsh -NoLogo -NoProfile -NonInteractive -File'
                '          .github/workflows/Invoke-LockedPythonHook.ps1'
                '          -Module check_jsonschema'
            ) -join "`n"
            language = '        language: system'
            args = @(
                '        args:'
                '          - --builtin-schema'
                '          - vendor.github-workflows'
            ) -join "`n"
            types = @('yaml')
            files = '        files: ^\.github/workflows/.*\.ya?ml$'
        }
        'staged-markdown' = @{
            entry = '        entry: node .github/workflows/lint-staged-markdown.mjs'
            language = '        language: system'
            pass_filenames = '        pass_filenames: false'
            files = '        files: ^(\.github/workflows/lint-staged-markdown\.mjs|.*\.(md|mdc))$'
        }
        'workflow-policy-contract' = @{
            entry = @(
                '        entry: >-'
                '          pwsh -NoLogo -NoProfile -NonInteractive'
                '          -WorkingDirectory .github/workflows -Command'
                '          node Validate-WorkflowPolicy.mjs'
                '          build.yml markdownlint.yml'
            ) -join "`n"
            language = '        language: system'
            pass_filenames = '        pass_filenames: false'
            always_run = '        always_run: true'
        }
        'agent-instruction-contract' = @{
            entry = @(
                '        entry: >-'
                '          pwsh -NoLogo -NoProfile -NonInteractive -File'
                '          .github/workflows/Test-AgentInstructions.ps1 -SelfTest -RequireStagedInputMatch'
            ) -join "`n"
            language = '        language: system'
            pass_filenames = '        pass_filenames: false'
            always_run = '        always_run: true'
        }
    }
    foreach ($strId in $hashtableContracts.Keys) {
        if (-not $HookBodies.ContainsKey($strId)) {
            Write-Output "Pre-commit hook must retain its reviewed behavior: $strId (missing body)"
            continue
        }
        $hashtableFields = @{}
        $strField = ''
        foreach ($strLine in ($HookBodies[$strId] -split "`n")) {
            $objField = [regex]::Match($strLine, '^        (?<Key>[a-z_]+):')
            if ($objField.Success) {
                $strField = $objField.Groups['Key'].Value
                $hashtableFields[$strField] = $strLine
            } elseif (-not [string]::IsNullOrEmpty($strField)) {
                $hashtableFields[$strField] += "`n" + $strLine
            }
        }
        $hashtableExpected = $hashtableContracts[$strId]
        foreach ($strKey in $hashtableFields.Keys) {
            # Name grammar is already finite. The instruction guard retains its
            # separate exact body/name check in Get-AgentSetupContractFailure.
            if (-not [string]::Equals($strKey, 'name', [StringComparison]::Ordinal) -and
                -not $hashtableExpected.ContainsKey($strKey)) {
                Write-Output "Pre-commit hook must retain its reviewed behavior: $strId (extra $strKey)"
            }
        }
        foreach ($strKey in $hashtableExpected.Keys) {
            if (-not $hashtableFields.ContainsKey($strKey)) {
                Write-Output "Pre-commit hook must retain its reviewed behavior: $strId (missing $strKey)"
                continue
            }
            $boolMatches = $false
            if ($strKey -cin @('types', 'stages')) {
                $arrLines = $hashtableFields[$strKey] -split "`n"
                $setValues = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
                $boolMatches = [string]::Equals(
                    $arrLines[0],
                    ('        ' + $strKey + ':'),
                    [StringComparison]::Ordinal
                )
                for ($intIndex = 1; $intIndex -lt $arrLines.Count; $intIndex++) {
                    $objValue = [regex]::Match($arrLines[$intIndex], '^          - (?<Value>[-a-z0-9][a-z0-9.,=_-]*)$')
                    if (-not $objValue.Success -or -not $setValues.Add($objValue.Groups['Value'].Value)) {
                        $boolMatches = $false
                    }
                }
                $boolMatches = $boolMatches -and $setValues.SetEquals([string[]]$hashtableExpected[$strKey])
            } else {
                $boolMatches = [string]::Equals(
                    $hashtableFields[$strKey],
                    $hashtableExpected[$strKey],
                    [StringComparison]::Ordinal
                )
            }
            if (-not $boolMatches) {
                Write-Output "Pre-commit hook must retain its reviewed behavior: $strId (changed $strKey)"
            }
        }
    }
}


function Get-TrackedCompiledPythonFailure {
    # .SYNOPSIS
    # Rejects compiled Python names in a complete target Git inventory.
    #
    # .DESCRIPTION
    # Checks every decoded target-index or exact target-revision name without
    # filesystem, Git-mode, ignore, metadata or generated-path exemptions.
    # The caller supplies the already bounded and fully validated Git inventory.
    #
    # .PARAMETER TrackedPath
    # The complete target inventory from Read-GitTrackedPath.
    #
    # .EXAMPLE
    # Get-TrackedCompiledPythonFailure -TrackedPath $arrTrackedRepositoryPaths
    #
    # # Emits one corrective diagnostic per forbidden target name.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] One diagnostic for each matching tracked name; no output if none.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261007.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param([Parameter(Mandatory)][AllowEmptyCollection()][string[]] $TrackedPath)

    foreach ($strPath in $TrackedPath) {
        if ([regex]::IsMatch($strPath, '(?i)(^|/)__pycache__/|\.py[cod]$')) {
            Write-Output ("Compiled Python artifacts must not be committed: $strPath. " +
                'Remove the tracked artifact; .gitignore does not untrack files.')
        }
    }
}


function Get-AgentSetupContractFailure {
    # .SYNOPSIS
    # Checks the retained local hook, lock and setup contracts.
    #
    # .DESCRIPTION
    # Validates finite actual caller forms and nonprotected bootstrap prose.
    # Lock grammar and module availability do not attest installed package bytes.
    # Protected bootstrap prose retains its separately authorized instruction checks.
    #
    # .PARAMETER Content
    # The complete safely read setup content map.
    #
    # .EXAMPLE
    # Get-AgentSetupContractFailure -Content $hashtableSetup
    #
    # # Emits setup contract violations without installing or executing hooks.
    #
    # .EXAMPLE
    # $hashtableSetup = Read-AgentSetupInputContent -RepositoryRootPath $strReviewedRoot -Revision $strReviewedRevision
    # $arrFailures = @(Get-AgentSetupContractFailure -Content $hashtableSetup)
    #
    # # For reviewed setup inputs, Count is 0.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] One record for each invalid setup contract. Emits no objects
    # when the setup inputs satisfy every checked contract.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.3.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param([Parameter(Mandatory)][hashtable] $Content)
    Get-AgentSetupPackageFailure -Content $Content
    $strHook = $Content['.husky/pre-commit'].Replace("`r`n", "`n")
    $arrHookCommands = @(
        "if git diff --cached --quiet --diff-filter=ACMR -- '*.md' '*.mdc'; then"
        'if node .github/workflows/lint-staged-markdown.mjs; then'
        'if npm --prefix .github/workflows run lint:md; then'
        'if npm --prefix .github/workflows run lint:md:nested; then'
    )
    $intPrevious = -1
    foreach ($strCommand in $arrHookCommands) {
        $arrMatches = @([regex]::Matches($strHook, '(?m)^' + [regex]::Escape($strCommand) + '$'))
        if ($arrMatches.Count -ne 1 -or $arrMatches[0].Index -le $intPrevious) {
            Write-Output "Husky must run each reviewed guard/lint phase once in order: $strCommand"
        } else {
            $intPrevious = $arrMatches[0].Index
        }
    }
    $strConfig = $Content['.pre-commit-config.yaml'].Replace("`r`n", "`n")
    $objHookContext = Get-AgentPreCommitHookContext -Content $strConfig
    if ($null -ne $objHookContext.Failure) {
        Write-Output $objHookContext.Failure
    }
    if ([regex]::Matches($strConfig, '(?m)^repos:$').Count -ne 1 -or
        $strConfig -cmatch '(?m)^(?!#|repos:$)[^\s]') {
        Write-Output 'Pre-commit must retain only the reviewed root mapping without global selectors or stage overrides.'
    }
    $arrRepositories = @([regex]::Matches($strConfig,
            '(?ms)^  - repo: (?<Name>[^\n]+)\n(?<Body>.*?)(?=^  - repo:|\z)'))
    $arrLocal = @($arrRepositories | Where-Object {
            [string]::Equals($_.Groups['Name'].Value, 'local', [StringComparison]::Ordinal)
        })
    $arrRemote = @($arrRepositories | Where-Object {
            -not [string]::Equals($_.Groups['Name'].Value, 'local', [StringComparison]::Ordinal)
        })
    if ($arrRepositories.Count -ne 3 -or $arrLocal.Count -ne 2 -or $arrRemote.Count -ne 1) {
        Write-Output 'Pre-commit requires two local groups and one immutable actionlint group.'
    }
    if ($arrRemote.Count -ne 1 -or
        -not [string]::Equals(
            $arrRemote[0].Groups['Name'].Value,
            'https://github.com/rhysd/actionlint',
            [StringComparison]::Ordinal
        ) -or
        [regex]::Matches($arrRemote[0].Groups['Body'].Value, '(?m)^    rev: "[0-9a-f]{40}"(?: # [^\n]+)?$').Count -ne 1 -or
        [regex]::Matches($arrRemote[0].Groups['Body'].Value, '(?m)^      - id: actionlint$').Count -ne 1 -or
        [regex]::Matches($arrRemote[0].Groups['Body'].Value, '(?m)^      - id:').Count -ne 1) {
        Write-Output 'The sole remote hook must be actionlint at a full lowercase commit pin.'
    }
    if ($strConfig -cmatch '(?m)^        (?:language: python(?:\s|$)|additional_dependencies:)') {
        Write-Output 'Python hooks must not resolve a separate dependency environment.'
    }
    $hashtableModules = [ordered]@{
        'check-json' = 'pre_commit_hooks.check_json'
        'check-yaml' = 'pre_commit_hooks.check_yaml'
        'end-of-file-fixer' = 'pre_commit_hooks.end_of_file_fixer'
        'trailing-whitespace' = 'pre_commit_hooks.trailing_whitespace_fixer'
        yamllint = 'yamllint'
        'check-dependabot' = 'check_jsonschema'
        'check-github-workflows' = 'check_jsonschema'
    }
    $hashtableHookBodies = $objHookContext.HookBodies
    if ($null -eq $objHookContext.Failure) {
        Get-AgentPreCommitBehaviorFailure -HookBodies $hashtableHookBodies
    }
    foreach ($strId in @($hashtableModules.Keys) + @('staged-markdown', 'agent-instruction-contract')) {
        if ($null -ne $objHookContext.Failure -or -not $hashtableHookBodies.ContainsKey($strId)) {
            Write-Output "Pre-commit requires one hook definition: $strId"
            $hashtableHookBodies[$strId] = ''
        }
    }
    foreach ($strId in $hashtableModules.Keys) {
        $strBody = $hashtableHookBodies[$strId]
        foreach ($strLine in @(
                '          pwsh -NoLogo -NoProfile -NonInteractive -File'
                '          .github/workflows/Invoke-LockedPythonHook.ps1'
                ('          -Module ' + $hashtableModules[$strId])
                '        language: system'
            )) {
            if ([regex]::Matches($strBody, '(?m)^' + [regex]::Escape($strLine) + '$').Count -ne 1) {
                Write-Output "Python hook must use the reviewed system launcher/module: $strId"
            }
        }
    }
    foreach ($strId in @('check-yaml', 'yamllint')) {
        if ([regex]::Matches($hashtableHookBodies[$strId], '(?m)^' +
                [regex]::Escape('        files: ^.*\.ya?ml$') + '$').Count -ne 1) {
            Write-Output "Hook must select all repository YAML: $strId"
        }
    }
    foreach ($strId in @('check-json', 'end-of-file-fixer', 'trailing-whitespace')) {
        if ([regex]::Matches($hashtableHookBodies[$strId], '(?m)^' +
                [regex]::Escape('            \.github/document-metadata-classification\.json') + '$').Count -ne 1) {
            Write-Output "Hook must select the classification manifest: $strId"
        }
    }
    foreach ($arrRequiredLine in @(
            ,@('staged-markdown', '        entry: node .github/workflows/lint-staged-markdown.mjs')
            ,@('staged-markdown', '        files: ^(\.github/workflows/lint-staged-markdown\.mjs|.*\.(md|mdc))$')
            ,@('agent-instruction-contract', '          pwsh -NoLogo -NoProfile -NonInteractive -File')
            ,@('agent-instruction-contract', '          .github/workflows/Test-AgentInstructions.ps1 -SelfTest -RequireStagedInputMatch')
            ,@('agent-instruction-contract', '        always_run: true')
            ,@('agent-instruction-contract', '        pass_filenames: false')
            ,@('agent-instruction-contract', '        language: system')
        )) {
        if ([regex]::Matches($hashtableHookBodies[$arrRequiredLine[0]],
                '(?m)^' + [regex]::Escape($arrRequiredLine[1]) + '$').Count -ne 1) {
            Write-Output "Hook must retain its reviewed activation and selector: $($arrRequiredLine[0])"
        }
    }
    $strExpectedInstructionHookBody = @(
        '        name: agent instruction contract and mutation tests'
        '        entry: >-'
        '          pwsh -NoLogo -NoProfile -NonInteractive -File'
        '          .github/workflows/Test-AgentInstructions.ps1 -SelfTest -RequireStagedInputMatch'
        '        language: system'
        '        pass_filenames: false'
        '        always_run: true'
    ) -join "`n"
    if (-not [string]::Equals(
            $hashtableHookBodies['agent-instruction-contract'],
            $strExpectedInstructionHookBody,
            [StringComparison]::Ordinal
        )) {
        Write-Output 'Pre-commit requires the exact active always-run instruction guard without extra fields or overrides.'
    }
    $strIgnore = ([string]$Content['.gitignore']).Replace("`r`n", "`n")
    $arrCompiledIgnoreRules = @('*.[pP][yY][cCoOdD]', '!*.[pP][yY][cCoOdD]/',
        '__[pP][yY][cC][aA][cC][hH][eE]__/')
    foreach ($strRequiredIgnoreLine in $arrCompiledIgnoreRules) {
        if ([regex]::Matches($strIgnore, '(?m)^' + [regex]::Escape($strRequiredIgnoreLine) + '$').Count -ne 1) {
            Write-Output "Git ignore must contain one compiled-artifact rule: $strRequiredIgnoreLine"
        }
    }
    # Git uses the last matching rule. Keep this policy suffix after unrelated
    # rules so no later negation or positive pattern can change its behavior.
    $arrOperativeIgnoreRules = @($strIgnore -split "`n" | Where-Object {
            -not [string]::IsNullOrWhiteSpace($_) -and -not $_.StartsWith('#', [StringComparison]::Ordinal)
        })
    $arrExpectedIgnoreSuffix = @($arrCompiledIgnoreRules) + @('CLAUDE.local.md')
    if ($arrOperativeIgnoreRules.Count -lt 4 -or
        -not (Test-OrdinalStringArraySequenceEqual `
            -Left $arrOperativeIgnoreRules[($arrOperativeIgnoreRules.Count - 4) .. ($arrOperativeIgnoreRules.Count - 1)] `
            -Right $arrExpectedIgnoreSuffix)) {
        Write-Output 'Git ignore must end with the reviewed compiled-artifact rules and personal-memory rule.'
    }
    foreach ($strSetupPath in @('.github/workflows/copilot-setup-steps.yml',
            '.github/workflows/copilot-code-review.yml')) {
        if (-not $Content.ContainsKey($strSetupPath)) {
            continue
        }
        $strSetup = $Content[$strSetupPath]
        if ($strSetup -match '(?m)^[ \t]+(?:-[ \t]*)?uses[ \t]*:') {
            Write-Output 'Copilot setup must not execute an action.'
        }
        foreach ($strPattern in @(
                '(?m)^[ \t]+(?:GITHUB_TOKEN|GH_TOKEN|ACTIONS_RUNTIME_TOKEN)[ \t]*:'
                '\bgithub\s*\.\s*token\b'
                '\bgithub\s*\['
                '\bsecrets\b'
                '\btojson\s*\(\s*github\s*\)'
            )) {
            if ($strSetup -match $strPattern) {
                Write-Output 'Copilot setup must not project credentials.'
                break
            }
        }
    }
    $strRequirements = $Content['requirements-dev.txt'].Replace("`r`n", "`n").Replace("`r", "`n")
    $strPreamble = "--only-binary=:all:`n--require-hashes`n`n"
    $boolLockValid = $strRequirements.StartsWith($strPreamble, [StringComparison]::Ordinal)
    $strBody = if ($boolLockValid) {
        $strRequirements.Substring($strPreamble.Length)
    } else {
        $strRequirements
    }
    $arrPackages = @([regex]::Matches($strBody,
            '(?m)^(?<Name>[a-z][a-z0-9-]*)==(?<Version>[^\s\\]+) \\\n' +
            '(?<Hashes>    --hash=sha256:[0-9a-f]{64}(?: \\\n    --hash=sha256:[0-9a-f]{64})*)\n'))
    $setNames = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    foreach ($objPackage in $arrPackages) {
        $strBody = $strBody.Replace($objPackage.Value, '')
        if (-not $setNames.Add($objPackage.Groups['Name'].Value) -or
            $objPackage.Groups['Version'].Value -cnotmatch '^\d+\.\d+(?:\.\d+)?(?:[a-zA-Z0-9.+-]*)$') {
            $boolLockValid = $false
        }
    }
    foreach ($strRequired in @('pre-commit', 'pre-commit-hooks', 'yamllint', 'check-jsonschema')) {
        if (-not $setNames.Contains($strRequired)) {
            $boolLockValid = $false
        }
    }
    if (-not $boolLockValid -or $strBody.Length -ne 0) {
        Write-Output 'Python requirements must have binary/hash flags, unique pinned packages and complete SHA-256 records.'
    }
    $objMarkdown = Get-OperativeMarkdownContext -Content $Content['.github/workflows/scripts-README.md']
    Get-AgentBootstrapCommandFailure -Name 'Script index' -MarkdownContext $objMarkdown
}

function Test-InitialMetadataCoveragePath {
    # .SYNOPSIS
    # Tests exact trusted prior exemption promotion.
    #
    # .DESCRIPTION
    # Uses exact exemptions from a validated existing baseline manifest.
    # Without a trusted manifest, no invalid parent can be waived.
    # Known governed paths cannot become initial coverage.
    #
    # .PARAMETER HasTrustedBaselineManifest
    # True when the trusted baseline already has classification data.
    #
    # .PARAMETER TrustedBaselineExemptPath
    # Exact exemptions read from the validated trusted baseline manifest.
    #
    # .PARAMETER RepositoryRelativePath
    # The exact candidate document path validated by the bounded input reader.
    #
    # .EXAMPLE
    # Test-InitialMetadataCoveragePath -HasTrustedBaselineManifest $true `
    #     -TrustedBaselineExemptPath @('docs/Guidance.md') `
    #     -RepositoryRelativePath 'docs/Guidance.md'
    #
    # # Returns true only for a proved previously ungoverned path.
    #
    # .EXAMPLE
    # $strLookalikePath = 'docs/Guida' + [char]0x200B + 'nce.md'
    # Test-InitialMetadataCoveragePath -HasTrustedBaselineManifest $true `
    #     -TrustedBaselineExemptPath @('docs/Guidance.md') `
    #     -RepositoryRelativePath $strLookalikePath
    #
    # # Returns false because exemption matching uses ordinal path identity.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [bool] $true when the exact path is in the trusted prior exemptions
    # and is not a known governed path. $false for previously governed paths,
    # missing trusted classification, and paths without an exact exemption.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261229.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)][bool] $HasTrustedBaselineManifest,
        [Parameter()][AllowEmptyCollection()][string[]] $TrustedBaselineExemptPath = @(),
        [Parameter(Mandatory)][string] $RepositoryRelativePath
    )

    [string[]] $arrProvedPriorGovernedPaths = @(
        'AGENTS.md', 'CLAUDE.md', '.github/copilot-instructions.md',
        '.github/instructions/docs.instructions.md', '.github/instructions/yaml.instructions.md',
        'docs/ISSUE_EVALUATION_PROMPT.md', 'STYLE_GUIDE_RATIONALE.md',
        '.github/workflows/MARKDOWN-LINTING-IMPLEMENTATION.md', '.github/workflows/scripts-README.md')
    if ([Array]::IndexOf($arrProvedPriorGovernedPaths, $RepositoryRelativePath) -ge 0 -or
        $RepositoryRelativePath -cmatch '^docs/decisions/[0-9]{4}-[a-z0-9]+(?:-[a-z0-9]+)*\.md$') {
        return $false
    }
    if ($HasTrustedBaselineManifest) {
        return [Array]::IndexOf($TrustedBaselineExemptPath, $RepositoryRelativePath) -ge 0
    }
    return $false
}

function ConvertFrom-StrictUtf8Data {
    # .SYNOPSIS
    # Decodes trusted bytes as strict UTF-8 without a byte-order mark.
    #
    # .DESCRIPTION
    # Rejects recognized byte-order marks or malformed UTF-8 before decoding. An
    # empty byte sequence decodes to an empty string.
    #
    # .PARAMETER Bytes
    # Trusted bytes to decode. An empty array is accepted.
    #
    # .PARAMETER DisplayName
    # Input name for invalid-data diagnostics.
    #
    # .EXAMPLE
    # ConvertFrom-StrictUtf8Data -Bytes ([byte[]] @(0x4F, 0x4B)) `
    #     -DisplayName 'fixture'
    #
    # # Returns the string 'OK'.
    #
    # .EXAMPLE
    # ConvertFrom-StrictUtf8Data -Bytes ([byte[]] @()) -DisplayName 'empty fixture'
    #
    # # Returns the empty string.
    #
    # .EXAMPLE
    # ConvertFrom-StrictUtf8Data -Bytes ([byte[]] @(0xFF)) -DisplayName 'malformed fixture'
    #
    # # Throws System.IO.InvalidDataException for malformed UTF-8.
    #
    # .EXAMPLE
    # ConvertFrom-StrictUtf8Data -Bytes ([byte[]] @(0xEF, 0xBB, 0xBF)) -DisplayName 'BOM fixture'
    #
    # # Throws System.IO.InvalidDataException for a UTF-8 byte-order mark.
    #
    # .INPUTS
    # None. Pipeline input is not supported.
    #
    # .OUTPUTS
    # [string] The decoded text, or an empty string when Bytes is empty.
    # Malformed UTF-8 and recognized byte-order marks throw
    # System.IO.InvalidDataException.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.1.20261229.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [byte[]] $Bytes,

        [Parameter(Mandatory)]
        [string] $DisplayName
    )

    $arrByteOrderMarks = @(
        [byte[]] @(0xEF, 0xBB, 0xBF),
        [byte[]] @(0xFF, 0xFE, 0x00, 0x00),
        [byte[]] @(0x00, 0x00, 0xFE, 0xFF),
        [byte[]] @(0xFF, 0xFE),
        [byte[]] @(0xFE, 0xFF)
    )
    foreach ($arrByteOrderMark in $arrByteOrderMarks) {
        if ($Bytes.Length -lt $arrByteOrderMark.Length) {
            continue
        }

        $boolHasByteOrderMark = $true
        for ($intByteIndex = 0; $intByteIndex -lt $arrByteOrderMark.Length; $intByteIndex++) {
            if ($Bytes[$intByteIndex] -ne $arrByteOrderMark[$intByteIndex]) {
                $boolHasByteOrderMark = $false
                break
            }
        }
        if ($boolHasByteOrderMark) {
            throw [System.IO.InvalidDataException]::new(
                "$DisplayName must contain valid UTF-8 without a BOM."
            )
        }
    }

    try {
        return [System.Text.UTF8Encoding]::new($false, $true).GetString($Bytes)
    } catch [System.Text.DecoderFallbackException] {
        throw [System.IO.InvalidDataException]::new(
            "$DisplayName must contain valid UTF-8 without a BOM.",
            $_.Exception
        )
    }
}

function Assert-EncodingMutationRejected {
    # .SYNOPSIS
    # Confirms that an invalid encoding fixture fails closed.
    #
    # .DESCRIPTION
    # Decodes the supplied fixture and verifies the exact invalid-data failure.
    # The expected failure is handled and does not escape this helper.
    #
    # .PARAMETER Name
    # The fixture name to include in failure messages.
    #
    # .PARAMETER Bytes
    # The invalid encoded bytes to test.
    #
    # .EXAMPLE
    # Assert-EncodingMutationRejected -Name 'UTF-8 BOM' -Bytes $arrBytes
    #
    # # Returns no output when the fixture is rejected as expected.
    #
    # .EXAMPLE
    # $arrMalformedUtf8 = [byte[]]@(0xC3, 0x28)
    # Assert-EncodingMutationRejected -Name 'Invalid continuation byte' -Bytes $arrMalformedUtf8
    #
    # # Emits no output after confirming that the invalid continuation byte is refused.
    #
    # .INPUTS
    # None. You can't pipe objects to this function.
    #
    # .OUTPUTS
    # None.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.1.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)]
        [string] $Name,

        [Parameter(Mandatory)]
        [byte[]] $Bytes
    )

    try {
        [void](ConvertFrom-StrictUtf8Data -ErrorAction Stop -Bytes $Bytes -DisplayName $Name)
        throw "Self-test '$Name' was accepted."
    } catch [System.IO.InvalidDataException] {
        $strExpectedMessage = "$Name must contain valid UTF-8 without a BOM."
        if (-not [string]::Equals($_.Exception.Message, $strExpectedMessage, [StringComparison]::Ordinal)) {
            throw "Self-test '$Name' returned an unexpected failure: $($_.Exception.Message)"
        }
    }
}

function Get-RepositoryInputMetadataFailure {
    # .SYNOPSIS
    # Finds unsafe repository-input metadata.
    #
    # .DESCRIPTION
    # Validates file-system metadata and, when supplied, Git index fixture metadata.
    #
    # .PARAMETER DisplayName
    # The trusted label to use in diagnostics.
    #
    # .PARAMETER GitIndexEntryCount
    # The number of exact Git index entries in a fixture. Omit when using a validated blob identity.
    #
    # .PARAMETER GitMode
    # The exact Git mode recorded for the path.
    #
    # .PARAMETER GitStage
    # The Git index stage recorded for the path.
    #
    # .PARAMETER IsFileInfo
    # Indicates whether file-system inspection returned a regular FileInfo object.
    #
    # .PARAMETER Attributes
    # The file-system attributes recorded for the path.
    #
    # .PARAMETER LinkType
    # The file-system link type, when one exists.
    #
    # .PARAMETER UnixMode
    # The Unix file mode recorded for the path.
    #
    # .EXAMPLE
    # Get-RepositoryInputMetadataFailure -DisplayName 'fixture.md' -GitIndexEntryCount 1 `
    #     -GitMode '100644' -GitStage '0' -IsFileInfo $true -Attributes Normal
    # # A regular stage-0 file with the expected mode produces no output.
    #
    # .EXAMPLE
    # Get-RepositoryInputMetadataFailure -DisplayName 'fixture.md' -GitIndexEntryCount 1 `
    #     -GitMode '100755' -GitStage '0' -IsFileInfo $true -Attributes Normal
    # # Writes 'fixture.md must be a stage-0 regular file with Git mode 100644.'
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] One diagnostic for each rejected metadata condition. Conditions
    # include entry count, index mode or stage, worktree file type, link or reparse
    # status, and regular Unix file type. Admitted input returns no output.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.1.20261228.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [string] $DisplayName,

        [Parameter()]
        [int] $GitIndexEntryCount,

        [Parameter()]
        [AllowNull()]
        [string] $GitMode,

        [Parameter()]
        [AllowNull()]
        [string] $GitStage,

        [Parameter(Mandatory)]
        [bool] $IsFileInfo,

        [Parameter(Mandatory)]
        [System.IO.FileAttributes] $Attributes,

        [Parameter()]
        [AllowEmptyString()]
        [string] $LinkType = '',

        [Parameter()]
        [AllowEmptyString()]
        [string] $UnixMode = ''
    )

    if ($PSBoundParameters.ContainsKey('GitIndexEntryCount')) {
        if ($GitIndexEntryCount -ne 1) {
            Write-Output "$DisplayName must have exactly one Git index entry."
        } elseif (-not [string]::Equals($GitMode, '100644', [StringComparison]::Ordinal) -or
            -not [string]::Equals($GitStage, '0', [StringComparison]::Ordinal)) {
            Write-Output "$DisplayName must be a stage-0 regular file with Git mode 100644."
        }
    }

    if (-not $IsFileInfo) {
        Write-Output "$DisplayName must be a regular worktree file."
    }
    if (($Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
        Write-Output "$DisplayName must not be a symbolic link or reparse point."
    }
    if (-not [string]::IsNullOrEmpty($LinkType)) {
        Write-Output "$DisplayName must not have a link type."
    }
    if ((-not [string]::IsNullOrEmpty($UnixMode)) -and ($UnixMode[0] -cne '-')) {
        Write-Output "$DisplayName must have a regular Unix file type."
    }
}

function Assert-RepositoryInputMetadataMutationRejected {
    # .SYNOPSIS
    # Confirms that an unsafe metadata fixture fails closed.
    #
    # .DESCRIPTION
    # Builds one unsafe metadata fixture and confirms that the metadata validator rejects it with the exact expected diagnostic.
    #
    # .PARAMETER Name
    # The fixture or document name to use in diagnostics.
    #
    # .PARAMETER GitIndexEntryCount
    # The number of exact Git index entries for the path.
    #
    # .PARAMETER GitMode
    # The exact Git mode recorded for the path.
    #
    # .PARAMETER GitStage
    # The Git index stage recorded for the path.
    #
    # .PARAMETER IsFileInfo
    # Indicates whether file-system inspection returned a regular FileInfo object.
    #
    # .PARAMETER Attributes
    # The file-system attributes recorded for the path.
    #
    # .PARAMETER LinkType
    # The file-system link type, when one exists.
    #
    # .PARAMETER UnixMode
    # The Unix file mode recorded for the path.
    #
    # .PARAMETER Failure
    # The exact diagnostic that the fixture must produce.
    #
    # .EXAMPLE
    # Assert-RepositoryInputMetadataMutationRejected -Name 'non-file worktree item mutation' `
    #     -IsFileInfo $false `
    #     -Failure 'non-file worktree item mutation must be a regular worktree file.'
    #
    # # With the prepared invalid metadata and expected diagnostic, returns no output
    # # on the expected refusal. Acceptance or a missing expected diagnostic throws.
    #
    # .EXAMPLE
    # Assert-RepositoryInputMetadataMutationRejected -Name 'Unix device mutation' `
    #     -UnixMode 'crw-rw-rw-' `
    #     -Failure 'Unix device mutation must have a regular Unix file type.'
    # # A matching refusal produces no pipeline output. Accepting the device
    # # or omitting the expected diagnostic throws.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. Acceptance or a missing expected diagnostic throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261230.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)]
        [string] $Name,

        [Parameter()]
        [int] $GitIndexEntryCount = 1,

        [Parameter()]
        [AllowNull()]
        [string] $GitMode = '100644',

        [Parameter()]
        [AllowNull()]
        [string] $GitStage = '0',

        [Parameter()]
        [bool] $IsFileInfo = $true,

        [Parameter()]
        [System.IO.FileAttributes] $Attributes = [System.IO.FileAttributes]::Normal,

        [Parameter()]
        [AllowEmptyString()]
        [string] $LinkType = '',

        [Parameter()]
        [AllowEmptyString()]
        [string] $UnixMode = '',

        [Parameter(Mandatory)]
        [string] $Failure
    )

    $arrFailures = @(Get-RepositoryInputMetadataFailure `
            -DisplayName $Name `
            -GitIndexEntryCount $GitIndexEntryCount `
            -GitMode $GitMode `
            -GitStage $GitStage `
            -IsFileInfo $IsFileInfo `
            -Attributes $Attributes `
            -LinkType $LinkType `
            -UnixMode $UnixMode)
    if ($arrFailures.Count -eq 0) {
        throw "Self-test '$Name' was accepted."
    }
    if (-not (Test-OrdinalStringArrayMembership -Value $arrFailures -Candidate $Failure)) {
        throw "Self-test '$Name' returned an unexpected failure: $($arrFailures -join '; ')"
    }
}

function Read-BoundedStreamData {
    # .SYNOPSIS
    # Reads a stream through a strict byte limit.
    #
    # .DESCRIPTION
    # Reads a stream until end-of-stream while enforcing a strict byte cap and cancellation.
    #
    # .PARAMETER Stream
    # The readable stream to consume.
    #
    # .PARAMETER MaximumBytes
    # The maximum permitted size in bytes. Zero requires immediate end-of-stream.
    #
    # .PARAMETER DisplayName
    # The trusted label to use in diagnostics.
    #
    # .PARAMETER CancellationToken
    # The token that bounds or cancels the read.
    #
    # .EXAMPLE
    # Read-BoundedStreamData @hashtableArguments
    #
    # # Returns one byte array after the complete read succeeds.
    #
    # .EXAMPLE
    # Read-BoundedStreamData -Stream $objInputStream -MaximumBytes 4096 -DisplayName 'Package input'
    #
    # # Returns one array of up to 4096 bytes. Throws if the stream is longer.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [System.Byte[]] One array with all validated bytes, including an empty array.
    # Read or validation failure throws before any byte array is emitted.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 2.0.20261227.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([byte[]])]
    param(
        [Parameter(Mandatory)]
        [System.IO.Stream] $Stream,

        [Parameter(Mandatory)]
        [ValidateRange(0, 2147483646)]
        [int] $MaximumBytes,

        [Parameter(Mandatory)]
        [string] $DisplayName,

        [Parameter()]
        [Threading.CancellationToken] $CancellationToken =
            [Threading.CancellationToken]::None
    )

    $arrBuffer = [byte[]]::new(8192)
    $objOutputStream = [System.IO.MemoryStream]::new()
    try {
        while ($objOutputStream.Length -le $MaximumBytes) {
            $intRemainingBytes = [int]([Math]::Min(
                    $arrBuffer.Length,
                    ($MaximumBytes + 1L) - $objOutputStream.Length
                ))
            try {
                $intReadBytes = if ($CancellationToken.CanBeCanceled) {
                    $objReadTask = $Stream.ReadAsync(
                        $arrBuffer, 0, $intRemainingBytes, $CancellationToken)
                    [void][Threading.Tasks.Task]::WaitAny(
                        [Threading.Tasks.Task[]]@($objReadTask), $CancellationToken)
                    $objReadTask.GetAwaiter().GetResult()
                } else {
                    $Stream.Read($arrBuffer, 0, $intRemainingBytes)
                }
            } catch [OperationCanceledException] {
                throw [TimeoutException]::new("$DisplayName timed out.", $_.Exception)
            }
            if ($intReadBytes -eq 0) {
                break
            }
            $objOutputStream.Write($arrBuffer, 0, $intReadBytes)
        }

        if ($objOutputStream.Length -gt $MaximumBytes) {
            throw [System.IO.InvalidDataException]::new(
                "$DisplayName must not exceed $MaximumBytes bytes."
            )
        }

        return ,$objOutputStream.ToArray()
    } finally {
        $objOutputStream.Dispose()
    }
}

function Close-AgentInstructionProcessResource {
    # .SYNOPSIS
    # Disposes resources owned by a bounded process reader.
    #
    # .DESCRIPTION
    # Attempts each non-null resource independently and returns cleanup
    # exceptions so the caller can preserve its primary failure.
    # Debug output reports the caught exception type without its text.
    # A terminating Debug diagnostic is stored, when possible, in the original
    # exception's Data under DisposalDebugDeliveryFailure. A successful
    # attachment replaces that key. Repeated disposal attempts preserve the
    # existing entry unless another diagnostic is successfully attached.
    # An attachment failure leaves the original disposal exception in the result.
    #
    # .PARAMETER Resource
    # Owned resources in disposal order. An unacquired resource can be null.
    #
    # .EXAMPLE
    # $arrCleanupFailures = @(Close-AgentInstructionProcessResource -Resource @($objReader, $objProcess))
    #
    # # Returns any failures after attempting both disposals.
    #
    # .EXAMPLE
    # Close-AgentInstructionProcessResource -Resource @($null)
    #
    # # Returns no output because no resource was acquired.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [System.Exception] Zero or more disposal exceptions.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled for internal callers.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([Exception])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [AllowNull()]
        [IDisposable[]] $Resource
    )

    foreach ($objResource in $Resource) {
        if ($null -ne $objResource) {
            try {
                $objResource.Dispose()
            } catch {
                $objDisposalException = $_.Exception
                try {
                    Write-Debug -ErrorAction Stop -Message (
                        'Disposal failed with exception type {0}.' -f $objDisposalException.GetType().FullName)
                } catch {
                    # A caller's stopping Debug preference must not stop cleanup.
                    $objDiagnosticFailure = $_.Exception
                    try {
                        $objDisposalException.Data['DisposalDebugDeliveryFailure'] = $objDiagnosticFailure
                    } catch {
                        # This secondary error cannot replace the original.
                        Write-Output $objDisposalException
                        continue
                    }
                }
                Write-Output $objDisposalException
            }
        }
    }
}


function Write-AgentInstructionFailureDetail {
    # .SYNOPSIS
    # Attaches an available secondary detail to an existing exception.
    #
    # .DESCRIPTION
    # Assigns one value in the caller-owned exception's Data dictionary.
    # A repeated key replaces its previous value. If the store rejects an
    # assignment, this best-effort action returns without throwing.
    #
    # .PARAMETER Failure
    # The original exception that remains responsible for the failure.
    #
    # .PARAMETER Name
    # The fixed diagnostic key for the secondary detail.
    #
    # .PARAMETER Value
    # The available secondary detail. Its type and content are preserved.
    #
    # .EXAMPLE
    # Write-AgentInstructionFailureDetail -Failure $objPrimaryFailure -Name 'CleanupFailure' -Value $objCleanupFailure
    #
    # # Stores the cleanup exception when the primary Data dictionary permits it.
    #
    # .EXAMPLE
    # Write-AgentInstructionFailureDetail -Failure $objPrimaryFailure -Name 'CleanupFailure' -Value $arrCleanupFailures
    #
    # # Stores the complete array as one value and emits no output.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. Failure to access or update the Data dictionary is non-throwing.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Callers pass named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][Exception] $Failure,
        [Parameter(Mandatory)][string] $Name,
        [Parameter(Mandatory)][AllowEmptyCollection()][object] $Value
    )

    try {
        $Failure.Data[$Name] = $Value
    } catch {
        # An unavailable diagnostic store cannot replace the original failure.
        return
    }
}


function Read-BoundedProcessData {
    # .SYNOPSIS
    # Reads bounded data from a child process.
    #
    # .DESCRIPTION
    # Caps standard output. By default drains standard error without keeping
    # its text. Callers can reject the first stderr byte or capture the stream
    # within a separate finite limit.
    # One deadline covers output collection, child exit and error-stream completion.
    # On failure, cancel the reads and allow up to five seconds to reap the child.
    # For a Git child, sets GIT_NO_REPLACE_OBJECTS to 1 in the supplied start
    # information, replacing any prior value. It does not alter the parent
    # environment. This assignment happens after the configuration check and
    # before the protected run takes process ownership. If intervening setup
    # fails, the caller still owns the process and any completed assignment
    # remains. Another call repeats the assignment if it reaches that step.
    # After ownership transfers, the protected run disposes the process on
    # success or failure. A later call requires a fresh process.
    #
    # .PARAMETER Process
    # The configured shell-free process to start.
    #
    # .PARAMETER MaximumBytes
    # The maximum permitted output size in bytes.
    #
    # .PARAMETER TimeoutMilliseconds
    # The deadline in milliseconds for collecting the process result. The
    # reader checks this deadline before accepting completed bytes.
    # The reap wait is separate. The deadline does not preempt synchronous work.
    #
    # .PARAMETER DisplayName
    # The trusted label to use in diagnostics.
    #
    # .PARAMETER RejectStandardError
    # Rejects a stderr byte immediately when observed during a small application
    # identity probe, including when output or exit is also ready.
    #
    # .PARAMETER MaximumStandardErrorBytes
    # An optional, independent stderr capture limit. Cannot combine with
    # RejectStandardError. The same deadline applies to both streams.
    #
    # .EXAMPLE
    # Read-BoundedProcessData @hashtableArguments
    #
    # # A prepared child that exceeds MaximumBytes causes the read to throw.
    # # The helper returns no result for that child.
    #
    # .EXAMPLE
    # $objProcessResult = Read-BoundedProcessData @hashtableArguments
    # $objProcessResult | Select-Object Bytes, ExitCode
    #
    # # A quiet child that writes one byte and exits 0 returns that byte in
    # # Bytes and 0 in ExitCode. A quiet child may return an empty Bytes array.
    #
    # .EXAMPLE
    # $objProcessResult = Read-BoundedProcessData @hashtableArguments
    # $objProcessResult | Select-Object Bytes, ExitCode
    #
    # # With a prepared quiet child that writes no stdout and exits 7,
    # # Bytes is an empty byte array and ExitCode is 7. The read succeeds.
    #
    # .EXAMPLE
    # $objProcessResult = Read-BoundedProcessData @hashtableArguments -MaximumStandardErrorBytes 1024
    # $objProcessResult.StandardErrorBytes
    #
    # # With redirected standard error, returns the complete bounded byte array.
    # # If the prepared child writes no error bytes, this array is empty.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [pscustomobject] One object with Bytes ([byte[]]), the bounded stdout
    # bytes, and ExitCode ([int]), the child's native status. The child
    # defines the meaning of its exit code. When capture is requested,
    # StandardErrorBytes ([byte[]]) also contains the complete stderr stream.
    # A reader failure throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.2.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][Diagnostics.Process] $Process,
        [Parameter(Mandatory)][ValidateRange(1, 2147483646)][int] $MaximumBytes,
        [Parameter(Mandatory)][ValidateRange(1, 60000)][int] $TimeoutMilliseconds,
        [Parameter(Mandatory)][string] $DisplayName,
        [Parameter()][switch] $RejectStandardError,
        [Parameter()][ValidateRange(1, 16777216)][int] $MaximumStandardErrorBytes
    )
    if ($Process.StartInfo.UseShellExecute -or
        -not $Process.StartInfo.RedirectStandardOutput -or
        -not $Process.StartInfo.RedirectStandardError) {
        throw "$DisplayName requires shell-free redirected process streams."
    }
    $boolCaptureError = $PSBoundParameters.ContainsKey('MaximumStandardErrorBytes')
    if ($boolCaptureError -and $RejectStandardError) {
        throw "$DisplayName cannot capture and reject error output in the same invocation."
    }
    Write-Verbose 'Starting bounded process execution.'
    if ([string]::Equals(
            [IO.Path]::GetFileNameWithoutExtension($Process.StartInfo.FileName),
            'git',
            [StringComparison]::OrdinalIgnoreCase)) {
        $Process.StartInfo.Environment['GIT_NO_REPLACE_OBJECTS'] = '1'
    }
    $objCancellationTokenSource = [Threading.CancellationTokenSource]::new($TimeoutMilliseconds)
    $objTimer = [Diagnostics.Stopwatch]::StartNew()
    $boolRan = $false
    $objOutputReader = $null
    $objErrorReader = $null
    $objPrimaryFailure = $null
    $listCleanupFailures = [Collections.Generic.List[Exception]]::new()
    try {
        if (-not $Process.Start()) {
            throw "Could not start $DisplayName."
        }
        $boolRan = $true
        $objErrorReader = $Process.StandardError
        $objErrorStream = $objErrorReader.BaseStream
        $objOutputReader = $Process.StandardOutput
        $objOutputStream = $objOutputReader.BaseStream
        if ($RejectStandardError -or $boolCaptureError) {
            $arrProbeBytes = [byte[]]::new($MaximumBytes + 1)
            $arrErrorProbeBytes = [byte[]]::new($MaximumStandardErrorBytes + 1)
            $intOutputLength = 0
            $intErrorLength = 0
            $objOutputTask = $objOutputStream.ReadAsync($arrProbeBytes, 0, $arrProbeBytes.Length, $objCancellationTokenSource.Token)
            $objErrorTask = $objErrorStream.ReadAsync(
                $arrErrorProbeBytes, 0, $arrErrorProbeBytes.Length, $objCancellationTokenSource.Token)
            while ($null -ne $objErrorTask -or $null -ne $objOutputTask) {
                if ($null -ne $objErrorTask -and $objErrorTask.IsCompletedSuccessfully) {
                    $intReadErrorBytes = $objErrorTask.Result
                    $intErrorLength += $intReadErrorBytes
                    if ($intErrorLength -gt $MaximumStandardErrorBytes) {
                        if ($RejectStandardError) {
                            throw "$DisplayName returned unexpected error output."
                        }
                        throw [IO.InvalidDataException]::new(
                            "$DisplayName standard error must not exceed $MaximumStandardErrorBytes bytes.")
                    }
                    $objErrorTask = if ($intReadErrorBytes -eq 0) {
                        $null
                    } else {
                        $objErrorStream.ReadAsync($arrErrorProbeBytes, $intErrorLength,
                            $arrErrorProbeBytes.Length - $intErrorLength, $objCancellationTokenSource.Token)
                    }
                }
                if ($null -ne $objOutputTask -and $objOutputTask.IsCompletedSuccessfully) {
                    $intReadBytes = $objOutputTask.Result
                    $intOutputLength += $intReadBytes
                    if ($intOutputLength -gt $MaximumBytes) {
                        throw [IO.InvalidDataException]::new("$DisplayName must not exceed $MaximumBytes bytes.")
                    }
                    $objOutputTask = if ($intReadBytes -eq 0) {
                        $null
                    } else {
                        $objOutputStream.ReadAsync(
                            $arrProbeBytes, $intOutputLength, $arrProbeBytes.Length - $intOutputLength, $objCancellationTokenSource.Token)
                    }
                }
                $arrPendingTasks = [Threading.Tasks.Task[]]@(
                    foreach ($objTask in @($objErrorTask, $objOutputTask)) {
                        if ($null -ne $objTask) {
                            if ($objTask.IsFaulted) {
                                [void]$objTask.GetAwaiter().GetResult()
                            }
                            $objTask
                        }
                    }
                )
                if ($arrPendingTasks.Count -eq 0) {
                    break
                }
                $intRemaining = [Math]::Max(0, $TimeoutMilliseconds - [int]$objTimer.ElapsedMilliseconds)
                if ($intRemaining -eq 0 -or $objCancellationTokenSource.IsCancellationRequested) {
                    if ($null -ne $objErrorTask -and $objErrorTask.IsCompletedSuccessfully -and
                        $intErrorLength + $objErrorTask.Result -gt $MaximumStandardErrorBytes) {
                        if ($RejectStandardError) {
                            throw "$DisplayName returned unexpected error output."
                        }
                        throw [IO.InvalidDataException]::new(
                            "$DisplayName standard error must not exceed $MaximumStandardErrorBytes bytes.")
                    }
                    if ($null -ne $objOutputTask -and $objOutputTask.IsCompletedSuccessfully -and
                        $intOutputLength + $objOutputTask.Result -gt $MaximumBytes) {
                        throw [IO.InvalidDataException]::new("$DisplayName must not exceed $MaximumBytes bytes.")
                    }
                    throw [TimeoutException]::new("$DisplayName timed out.")
                }
                [void][Threading.Tasks.Task]::WaitAny($arrPendingTasks, $intRemaining)
            }
            $intRemaining = [Math]::Max(0, $TimeoutMilliseconds - [int]$objTimer.ElapsedMilliseconds)
            if (-not $Process.WaitForExit($intRemaining)) {
                throw [TimeoutException]::new("$DisplayName timed out.")
            }
            $arrBytes = [byte[]]::new($intOutputLength)
            [Array]::Copy($arrProbeBytes, $arrBytes, $intOutputLength)
        } else {
            $objErrorTask = $objErrorStream.CopyToAsync([IO.Stream]::Null, 8192, $objCancellationTokenSource.Token)
            $arrBytes = Read-BoundedStreamData -ErrorAction Stop `
                -Stream $objOutputStream `
                -MaximumBytes $MaximumBytes `
                -DisplayName $DisplayName `
                -CancellationToken $objCancellationTokenSource.Token
            $intRemaining = [Math]::Max(
                0, $TimeoutMilliseconds - [int]$objTimer.ElapsedMilliseconds)
            if (-not $Process.WaitForExit($intRemaining)) {
                throw [TimeoutException]::new("$DisplayName timed out.")
            }
            try {
                [void][Threading.Tasks.Task]::WaitAny(
                    [Threading.Tasks.Task[]]@($objErrorTask), $objCancellationTokenSource.Token)
                [void]$objErrorTask.GetAwaiter().GetResult()
            } catch [OperationCanceledException] {
                throw [TimeoutException]::new("$DisplayName timed out.", $_.Exception)
            }
        }
        $intExitCode = $Process.ExitCode
        if ($objTimer.Elapsed -ge [TimeSpan]::FromMilliseconds($TimeoutMilliseconds)) {
            throw [TimeoutException]::new("$DisplayName timed out.")
        }
        $hashtableResult = [ordered]@{ Bytes = $arrBytes; ExitCode = $intExitCode }
        if ($boolCaptureError) {
            $arrStandardErrorBytes = [byte[]]::new($intErrorLength)
            [Array]::Copy($arrErrorProbeBytes, $arrStandardErrorBytes, $intErrorLength)
            $hashtableResult.StandardErrorBytes = $arrStandardErrorBytes
        }
        $objResult = [pscustomobject]$hashtableResult
    } catch {
        $objPrimaryFailure = $_.Exception
        try {
            $objCancellationTokenSource.Cancel()
        } catch {
            $listCleanupFailures.Add($_.Exception)
        }
        if ($boolRan) {
            try {
                if (-not $Process.HasExited) {
                    try {
                        $Process.Kill($true)
                    } catch [InvalidOperationException] {
                        if (-not $Process.HasExited) {
                            throw
                        }
                    }
                }
                if (-not $Process.WaitForExit(5000)) {
                    throw "$DisplayName could not be reaped after failure."
                }
            } catch {
                $listCleanupFailures.Add($_.Exception)
            }
        }
        throw
    } finally {
        $objTimer.Stop()
        $listCleanupFailures.AddRange([Exception[]] @(Close-AgentInstructionProcessResource -Resource @(
                    $objOutputReader, $objErrorReader, $objCancellationTokenSource, $Process)))
        if ($listCleanupFailures.Count -gt 0) {
            if ($null -eq $objPrimaryFailure) {
                throw [AggregateException]::new('Bounded process cleanup failed.', $listCleanupFailures.ToArray())
            }
            $arrCleanupFailureTypes = [string[]]@(
                foreach ($objCleanupError in $listCleanupFailures) {
                    $objCleanupError.GetType().FullName
                }
            )
            Write-AgentInstructionFailureDetail -Failure $objPrimaryFailure -Name 'CleanupFailureTypes' `
                -Value $arrCleanupFailureTypes
        }
    }
    Write-Verbose 'Finished bounded process execution.'
    return $objResult
}


function ConvertFrom-GitPathListData {
    # .SYNOPSIS
    # Decodes a NUL-delimited Git path list.
    #
    # .DESCRIPTION
    # Requires strict UTF-8, a terminal NUL, nonempty path records, and unique
    # paths by default. Commit-range path-touch output can opt into duplicates
    # because one path can be changed by more than one commit in the same range.
    #
    # .PARAMETER Bytes
    # The bounded raw bytes produced by a Git path-list command.
    #
    # .PARAMETER AllowDuplicatePath
    # Allows repeated ordinal path records while retaining every other check.
    #
    # .EXAMPLE
    # ConvertFrom-GitPathListData -Bytes $arrGitOutput
    #
    # # Returns each unique decoded tracked path.
    #
    # .EXAMPLE
    # ConvertFrom-GitPathListData -Bytes $arrRangeOutput -AllowDuplicatePath
    #
    # # Returns repeated commit-range path touches in their original order.
    #
    # .INPUTS
    # None. You can't pipe objects to this function.
    #
    # .OUTPUTS
    # [string] Zero or more decoded repository-relative paths.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.2.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [byte[]] $Bytes,

        [Parameter()]
        [switch] $AllowDuplicatePath
    )

    if ($Bytes.Length -eq 0) {
        return
    }
    if ($Bytes[-1] -ne 0) {
        throw [IO.InvalidDataException]::new('Git path list must end with a NUL byte.')
    }

    $setPaths = [Collections.Generic.HashSet[string]]::new(
        [StringComparer]::Ordinal
    )
    $intRecordStart = 0
    for ($intByteIndex = 0; $intByteIndex -lt $Bytes.Length; $intByteIndex++) {
        if ($Bytes[$intByteIndex] -ne 0) {
            continue
        }
        if ($intByteIndex -eq $intRecordStart) {
            throw [IO.InvalidDataException]::new('Git path list contains an empty path.')
        }
        $arrPathBytes = $Bytes[$intRecordStart .. ($intByteIndex - 1)]
        $strPath = ConvertFrom-StrictUtf8Data `
            -Bytes $arrPathBytes -DisplayName 'Git path'
        if (-not $setPaths.Add($strPath) -and -not $AllowDuplicatePath) {
            throw [IO.InvalidDataException]::new('Git path list contains a duplicate path.')
        }
        $intRecordStart = $intByteIndex + 1
    }
    # Validate all records before emitting any path from the bounded input.
    $intRecordStart = 0
    for ($intByteIndex = 0; $intByteIndex -lt $Bytes.Length; $intByteIndex++) {
        if ($Bytes[$intByteIndex] -eq 0) {
            ConvertFrom-StrictUtf8Data `
                -Bytes $Bytes[$intRecordStart .. ($intByteIndex - 1)] `
                -DisplayName 'Git path'
            $intRecordStart = $intByteIndex + 1
        }
    }
}

function Read-GitTrackedPath {
    # .SYNOPSIS
    # Lists bounded tracked paths from the Git index or a revision.
    #
    # .DESCRIPTION
    # Lists tracked paths from the index or from the tree at the supplied revision.
    #
    # .PARAMETER RepositoryRootPath
    # The absolute path of the trusted Git repository.
    #
    # .PARAMETER Revision
    # The exact Git revision to inspect. Omit or pass an empty string to read the index.
    #
    # .PARAMETER MaximumBytes
    # The maximum permitted output size in bytes.
    #
    # .PARAMETER RequireStagedTreeMembership
    # Lists actual staged paths for admitted exact self-test inputs. Ignores
    # intent-to-add placeholders and rejects unmerged paths before listing.
    #
    # .EXAMPLE
    # Read-GitTrackedPath -RepositoryRootPath $strRepositoryRootPath -Revision 'HEAD' -MaximumBytes 1048576
    #
    # # If HEAD contains README.md and docs/guide.md, emits one string for each path.
    #
    # .EXAMPLE
    # Read-GitTrackedPath -RepositoryRootPath $strEmptyRepositoryPath -MaximumBytes 4096
    #
    # # If the repository index has no tracked files, emits no strings.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] One string per decoded tracked path. Listing and decoding failures throw.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.1.20261230.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [string] $RepositoryRootPath,

        [Parameter()]
        [AllowEmptyString()]
        [string] $Revision = '',

        [Parameter(Mandatory)]
        [ValidateRange(1, 2147483646)]
        [int] $MaximumBytes,
        [Parameter()][switch] $RequireStagedTreeMembership
    )

    if ($RequireStagedTreeMembership) {
        if (-not [string]::IsNullOrEmpty($Revision)) {
            throw 'A staged-tree listing cannot use a committed revision argument.'
        }
        $arrStagedInventoryArguments = @(
            @('ls-files', '--unmerged', '-z'),
            @('rev-parse', '--show-object-format=storage')
        )
        $intStageInventoryProbe = 0
        $listStagedInventoryResult = [Collections.Generic.List[pscustomobject]]::new()
        foreach ($arrProbeArguments in $arrStagedInventoryArguments) {
            $objStageInventoryStartInfo = [Diagnostics.ProcessStartInfo]::new('git')
            $objStageInventoryStartInfo.UseShellExecute = $false
            $objStageInventoryStartInfo.CreateNoWindow = $true
            $objStageInventoryStartInfo.RedirectStandardOutput = $true
            $objStageInventoryStartInfo.RedirectStandardError = $true
            foreach ($strArgument in (@('--no-optional-locks', '-C', $RepositoryRootPath) + $arrProbeArguments)) {
                $objStageInventoryStartInfo.ArgumentList.Add($strArgument)
            }
            $objStageInventoryProcess = [Diagnostics.Process]::new()
            $objStageInventoryProcess.StartInfo = $objStageInventoryStartInfo
            $intStageProbeLimit = if ($intStageInventoryProbe -eq 0) {
                $MaximumBytes
            } else {
                16
            }
            $objStageInventoryResult = Read-BoundedProcessData -Process $objStageInventoryProcess `
                -MaximumBytes $intStageProbeLimit -TimeoutMilliseconds 10000 `
                -DisplayName 'Git staged inventory preflight' -RejectStandardError
            if ($objStageInventoryResult.ExitCode -ne 0) {
                throw 'Could not verify the staged Git inventory.'
            }
            $listStagedInventoryResult.Add($objStageInventoryResult)
            $intStageInventoryProbe++
        }
        if ($listStagedInventoryResult[0].Bytes.Length -ne 0) {
            throw 'The staged Git inventory has unresolved index entries.'
        }
        $strObjectFormat = [Text.Encoding]::ASCII.GetString($listStagedInventoryResult[1].Bytes)
        # Canonical empty tree IDs for Git's supported repository object formats.
        $strEmptyTreeId = if ([string]::Equals($strObjectFormat, "sha1`n", [StringComparison]::Ordinal)) {
            '4b825dc642cb6eb9a060e54bf8d69288fbee4904'
        } elseif ([string]::Equals($strObjectFormat, "sha256`n", [StringComparison]::Ordinal)) {
            '6ef19b41225c5369f1c104d45d8d85efa9b057b53b14b4b9b939dd74decc5321'
        } else {
            throw 'Git returned an unsupported staged inventory object format.'
        }
        $arrArguments = @('--no-optional-locks', '-C', $RepositoryRootPath, 'diff-index', '--cached',
            '--ita-invisible-in-index', '--ignore-submodules=none', '--name-only', '--no-renames',
            '--no-ext-diff', '--no-textconv', '-z', $strEmptyTreeId, '--')
    } elseif ([string]::IsNullOrEmpty($Revision)) {
        $arrArguments = @('-C', $RepositoryRootPath, 'ls-files', '--cached', '-z')
    } else {
        $arrArguments = @('-C', $RepositoryRootPath, 'ls-tree', '-r', '-z', '--name-only', $Revision)
    }
    $objStartInfo = [Diagnostics.ProcessStartInfo]::new('git')
    $objStartInfo.UseShellExecute = $false
    $objStartInfo.CreateNoWindow = $true
    $objStartInfo.RedirectStandardOutput = $true
    $objStartInfo.RedirectStandardError = $true
    foreach ($strArgument in $arrArguments) {
        $objStartInfo.ArgumentList.Add($strArgument)
    }

    $objGitProcess = [Diagnostics.Process]::new()
    $objGitProcess.StartInfo = $objStartInfo
    $objProcessResult = Read-BoundedProcessData `
        -Process $objGitProcess `
        -MaximumBytes $MaximumBytes `
        -TimeoutMilliseconds 10000 `
        -DisplayName 'Git tracked-path enumeration'
    if ($objProcessResult.ExitCode -ne 0) {
        throw 'Could not enumerate tracked files for the governed instruction inventory.'
    }
    return ConvertFrom-GitPathListData -Bytes $objProcessResult.Bytes
}

function Get-StagedCandidateEntryMap {
    # .SYNOPSIS
    # Captures an exact read-only Git path, mode and object map.
    #
    # .DESCRIPTION
    # Uses the bounded name inventory only to size a native raw query.
    # The complete raw query supplies all selected paths, modes and object IDs.
    # Excludes intent-only entries and rejects unresolved or malformed input.
    # Does not write an index or a Git tree object.
    #
    # .PARAMETER RepositoryRootPath
    # The actual repository containing the staged or committed entries.
    #
    # .PARAMETER Revision
    # Optional exact checkout commit. An omitted value selects the staged index.
    #
    # .PARAMETER MaximumPathBytes
    # The maximum total UTF-8 bytes in NUL-delimited path records.
    #
    # .EXAMPLE
    # $objStaged = Get-StagedCandidateEntryMap -RepositoryRootPath $strRoot -MaximumPathBytes 1048576
    # $objStaged['README.md'].Mode
    #
    # # In an index with a regular README.md, returns 100644.
    #
    # .EXAMPLE
    # Get-StagedCandidateEntryMap -RepositoryRootPath $strUnmergedRoot -MaximumPathBytes 1048576
    #
    # # Throws when the staged inventory has an unresolved index entry.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [Collections.Generic.SortedDictionary[string, pscustomobject]] One ordinal dictionary.
    # Each [string] key is an exact staged path. Each value has a [string] Mode
    # from the Git index and a [string] ObjectId in the repository's object format.
    # An empty source returns an empty dictionary. Admission failures throw.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([Collections.Generic.SortedDictionary[string, pscustomobject]])]
    param(
        [Parameter(Mandatory)][string] $RepositoryRootPath,
        [Parameter(Mandatory)][ValidateRange(1, 1048576)][int] $MaximumPathBytes,
        [Parameter()][ValidatePattern('\A[0-9a-f]{40}\z')][string] $Revision
    )

    $boolReadStaged = [string]::IsNullOrEmpty($Revision)
    $arrSizingPaths = @(Read-GitTrackedPath -RepositoryRootPath $RepositoryRootPath `
            -MaximumBytes $MaximumPathBytes -Revision $Revision -RequireStagedTreeMembership:$boolReadStaged)
    # At most 147 bytes for each complete SHA-256 raw record header.
    $intMaximumRawBytes = $MaximumPathBytes + (147 * $arrSizingPaths.Count)
    $dictionaryEntries = [Collections.Generic.SortedDictionary[string, pscustomobject]]::new(
        [StringComparer]::Ordinal)
    $objFormatStart = [Diagnostics.ProcessStartInfo]::new('git')
    $objFormatStart.UseShellExecute = $false
    $objFormatStart.CreateNoWindow = $true
    $objFormatStart.RedirectStandardOutput = $true
    $objFormatStart.RedirectStandardError = $true
    foreach ($strArgument in @('--no-optional-locks', '-C', $RepositoryRootPath, 'rev-parse', '--show-object-format=storage')) {
        $objFormatStart.ArgumentList.Add($strArgument)
    }
    $objFormatProcess = [Diagnostics.Process]::new()
    $objFormatProcess.StartInfo = $objFormatStart
    $objFormatResult = Read-BoundedProcessData -Process $objFormatProcess -MaximumBytes 16 `
        -TimeoutMilliseconds 10000 -DisplayName 'Git staged object format' -RejectStandardError
    if ($objFormatResult.ExitCode -ne 0) {
        throw 'Could not determine the staged candidate Git object format.'
    }
    $strObjectFormat = [Text.Encoding]::ASCII.GetString($objFormatResult.Bytes)
    if ([string]::Equals($strObjectFormat, "sha1`n", [StringComparison]::Ordinal)) {
        $strEmptyTree = '4b825dc642cb6eb9a060e54bf8d69288fbee4904'
        $intObjectLength = 40
    } elseif ([string]::Equals($strObjectFormat, "sha256`n", [StringComparison]::Ordinal)) {
        $strEmptyTree = '6ef19b41225c5369f1c104d45d8d85efa9b057b53b14b4b9b939dd74decc5321'
        $intObjectLength = 64
    } else {
        throw 'Git returned an unsupported staged candidate object format.'
    }

    $objStartInfo = [Diagnostics.ProcessStartInfo]::new('git')
    $objStartInfo.UseShellExecute = $false
    $objStartInfo.CreateNoWindow = $true
    $objStartInfo.RedirectStandardOutput = $true
    $objStartInfo.RedirectStandardError = $true
    $arrArguments = @('--no-optional-locks', '-C', $RepositoryRootPath)
    $arrArguments += if ($boolReadStaged) {
        @('diff-index', '--cached', '--ita-invisible-in-index')
    } else {
        @('diff-tree', '--no-commit-id')
    }
    $arrArguments += @('--ignore-submodules=none', '--raw', '--no-abbrev', '--no-renames',
        '--no-ext-diff', '--no-textconv', '-r', '-z', $strEmptyTree)
    if (-not $boolReadStaged) {
        $arrArguments += $Revision
    }
    foreach ($strArgument in ($arrArguments + '--')) {
        $objStartInfo.ArgumentList.Add($strArgument)
    }
    $objProcess = [Diagnostics.Process]::new()
    $objProcess.StartInfo = $objStartInfo
    $objResult = Read-BoundedProcessData -Process $objProcess -MaximumBytes $intMaximumRawBytes `
        -TimeoutMilliseconds 10000 -DisplayName 'Git staged candidate entries' -RejectStandardError
    if ($objResult.ExitCode -ne 0) {
        throw 'Could not read the staged candidate entries.'
    }
    if ($objResult.Bytes.Length -eq 0) {
        return ,$dictionaryEntries
    }
    $strRawEntries = ConvertFrom-StrictUtf8Data -Bytes $objResult.Bytes -DisplayName 'Git staged candidate entries'
    $arrFields = $strRawEntries.Split([char]0)
    if (($arrFields.Length -lt 3) -or ($arrFields.Length % 2 -ne 1) -or $arrFields[-1].Length -ne 0) {
        throw 'The staged candidate entries are not complete NUL-delimited records.'
    }
    $strPattern = '\A:000000 (?<mode>100644|100755|120000|160000) 0{' + $intObjectLength +
        '} (?<id>[0-9a-f]{' + $intObjectLength + '}) A\z'
    $objEntryPattern = [regex]::new($strPattern, [Text.RegularExpressions.RegexOptions]::CultureInvariant)
    $intPathBytes = 0
    for ($intField = 0; $intField -lt ($arrFields.Length - 1); $intField += 2) {
        $objHeader = $objEntryPattern.Match($arrFields[$intField])
        $strPath = $arrFields[$intField + 1]
        $strObjectId = $objHeader.Groups['id'].Value
        if (-not $objHeader.Success -or [string]::IsNullOrEmpty($strPath) -or
            [string]::Equals($strObjectId, ('0' * $intObjectLength), [StringComparison]::Ordinal) -or
            $dictionaryEntries.ContainsKey($strPath)) {
            throw 'The staged candidate index changed or has unsupported or unresolved entries.'
        }
        $intPathBytes += [Text.Encoding]::UTF8.GetByteCount($strPath) + 1
        if ($intPathBytes -gt $MaximumPathBytes) {
            throw 'The staged candidate path list exceeds its byte limit.'
        }
        $dictionaryEntries.Add($strPath, [pscustomobject]@{
                Mode = $objHeader.Groups['mode'].Value
                ObjectId = $strObjectId
            })
    }
    return ,$dictionaryEntries
}


function Assert-StagedCandidateEntryMap {
    # .SYNOPSIS
    # Confirms that the current logical Git index still matches the captured map.
    #
    # .DESCRIPTION
    # Compares every staged path, mode and object ID. Ignores index metadata
    # that cannot change the candidate tree. A mismatch throws.
    #
    # .PARAMETER RepositoryRootPath
    # The actual repository containing the normal Git index.
    #
    # .PARAMETER Expected
    # The ordinal entry map captured before validation.
    #
    # .PARAMETER MaximumPathBytes
    # The original staged path budget in bytes.
    #
    # .EXAMPLE
    # Assert-StagedCandidateEntryMap -RepositoryRootPath $strRoot -Expected $objStaged -MaximumPathBytes 1048576
    #
    # # Returns no output if every staged entry is unchanged.
    #
    # .EXAMPLE
    # Assert-StagedCandidateEntryMap -RepositoryRootPath $strChangedRoot -Expected $objPrior -MaximumPathBytes 1048576
    #
    # # Throws if a staged object changes even when all paths are unchanged.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. Admission or comparison failure throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][string] $RepositoryRootPath,
        [Parameter(Mandatory)][AllowEmptyCollection()]
        [Collections.Generic.SortedDictionary[string, pscustomobject]] $Expected,
        [Parameter(Mandatory)][int] $MaximumPathBytes
    )

    $dictionaryCurrent = Get-StagedCandidateEntryMap -RepositoryRootPath $RepositoryRootPath `
        -MaximumPathBytes $MaximumPathBytes
    if ($dictionaryCurrent.psbase.Count -ne $Expected.psbase.Count) {
        throw 'The staged candidate changed during validation.'
    }
    foreach ($objEntry in $Expected.GetEnumerator()) {
        $objCurrent = $null
        if (-not $dictionaryCurrent.TryGetValue($objEntry.Key, [ref]$objCurrent) -or
            -not [string]::Equals($objCurrent.Mode, $objEntry.Value.Mode, [StringComparison]::Ordinal) -or
            -not [string]::Equals($objCurrent.ObjectId, $objEntry.Value.ObjectId, [StringComparison]::Ordinal)) {
            throw 'The staged candidate changed during validation.'
        }
    }
}


function Get-OrdinalUniqueString {
    # .SYNOPSIS
    # Returns exact distinct strings in ordinal order.
    #
    # .DESCRIPTION
    # Uses an ordinal comparer for both identity and ordering. Case variants and
    # Unicode-normalization variants remain distinct.
    #
    # .PARAMETER Value
    # The nonempty strings to sort and deduplicate by ordinal identity.
    #
    # .EXAMPLE
    # Get-OrdinalUniqueString -Value @('docs/Foo.md', 'docs/foo.md', 'docs/Foo.md')
    #
    # # Returns both case variants once in ordinal order.
    #
    # .EXAMPLE
    # Get-OrdinalUniqueString -Value ([string[]]@())
    #
    # # Returns no strings for an empty input array.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] Each exact distinct string in ordinal order.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261223.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [string[]] $Value
    )

    $setOrdinalValues = [Collections.Generic.SortedSet[string]]::new([StringComparer]::Ordinal)
    foreach ($strValue in $Value) {
        if ([string]::IsNullOrEmpty($strValue)) {
            throw [IO.InvalidDataException]::new(
                'Ordinal string ordering requires nonempty strings.')
        }
        [void]$setOrdinalValues.Add($strValue)
    }
    foreach ($strValue in $setOrdinalValues) {
        $strValue
    }
}

function Read-GitPublishedEndpointChangedPath {
    # .SYNOPSIS
    # Reads bounded paths changed between the published baseline and final state.
    #
    # .DESCRIPTION
    # Uses the complete exact baseline and final trees without a path filter.
    # Includes changed Git submodule entries regardless of ignore settings.
    # Preserves exact spelling and returns ordinally sorted distinct paths.
    # For published validation, the caller authenticates both commit IDs and
    # the required checkout before calling. Private Git fixtures can pass tree IDs.
    #
    # .PARAMETER RepositoryRootPath
    # The absolute path of the trusted Git repository.
    #
    # .PARAMETER BaselineRevision
    # The existing baseline commit or tree as a full lowercase 40-character Git object ID.
    #
    # .PARAMETER FinalRevision
    # The existing final commit or tree as a full lowercase 40-character Git object ID.
    #
    # .PARAMETER MaximumBytes
    # The maximum permitted Git path-list output size.
    #
    # .EXAMPLE
    # # $strBefore and $strAfter are authenticated commits where only docs/profile.md changed.
    # Read-GitPublishedEndpointChangedPath -RepositoryRootPath $strRoot `
    #     -BaselineRevision $strBefore -FinalRevision $strAfter -MaximumBytes 1048576
    #
    # # Returns docs/profile.md because that path differs between the endpoint trees.
    #
    # .EXAMPLE
    # Read-GitPublishedEndpointChangedPath -RepositoryRootPath $strRoot `
    #     -BaselineRevision $strRevision -FinalRevision $strRevision `
    #     -MaximumBytes 1048576
    #
    # # Returns no paths when both endpoints are identical.
    #
    # .EXAMPLE
    # Read-GitPublishedEndpointChangedPath -RepositoryRootPath $strRoot `
    #     -BaselineRevision ('0' * 40) -FinalRevision $strAfter -MaximumBytes 1048576
    #
    # # Throws because the all-zero object ID does not resolve to an endpoint tree.
    #
    # .EXAMPLE
    # Read-GitPublishedEndpointChangedPath -RepositoryRootPath $strFixtureRoot `
    #     -BaselineRevision $strGitlinkBaselineTree -FinalRevision $strGitlinkFinalTree -MaximumBytes 4096
    #
    # # Returns link-fixture when that gitlink is the only changed tree entry.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] Zero or more changed repository-relative paths. An unavailable
    # endpoint, invalid path data, or a failed or oversized Git read throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.1.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][string] $RepositoryRootPath,
        [Parameter(Mandatory)][AllowEmptyString()][string] $BaselineRevision,
        [Parameter(Mandatory)][string] $FinalRevision,
        [Parameter(Mandatory)][ValidateRange(1, 2147483646)][int] $MaximumBytes
    )

    foreach ($strRevision in @($BaselineRevision, $FinalRevision)) {
        if ($strRevision -cnotmatch '\A[0-9a-f]{40}\z') {
            throw 'The document comparison requires two full lowercase Git object IDs.'
        }
    }
    $arrArguments = @('-C', $RepositoryRootPath, 'diff', '--name-only', '-z',
        '--no-renames', '--no-ext-diff', '--no-textconv', '--ignore-submodules=none',
        $BaselineRevision, $FinalRevision, '--')
    $objStartInfo = [Diagnostics.ProcessStartInfo]::new('git')
    $objStartInfo.UseShellExecute = $false
    $objStartInfo.CreateNoWindow = $true
    $objStartInfo.RedirectStandardOutput = $true
    $objStartInfo.RedirectStandardError = $true
    foreach ($strArgument in $arrArguments) {
        $objStartInfo.ArgumentList.Add($strArgument)
    }
    $objProcess = [Diagnostics.Process]::new()
    $objProcess.StartInfo = $objStartInfo
    $objResult = Read-BoundedProcessData -Process $objProcess `
        -MaximumBytes $MaximumBytes -TimeoutMilliseconds 10000 `
        -DisplayName 'Git published-endpoint path enumeration'
    if ($objResult.ExitCode -ne 0) {
        throw 'Could not enumerate paths changed between published endpoints.'
    }
    $arrPaths = @(ConvertFrom-GitPathListData -Bytes $objResult.Bytes)
    Get-OrdinalUniqueString -Value $arrPaths
}

function Read-GitStagedInputPath {
    # .SYNOPSIS
    # Reads the bounded staged ACMR path set.
    #
    # .DESCRIPTION
    # Uses NUL Git output regardless of local submodule-ignore settings. Native failures,
    # malformed paths, incomplete records and oversized output are rejected.
    #
    # .PARAMETER RepositoryRootPath
    # The absolute path of the trusted Git repository.
    #
    # .PARAMETER MaximumBytes
    # The maximum byte size of the complete path output.
    #
    # .EXAMPLE
    # Read-GitStagedInputPath -RepositoryRootPath $strRoot -MaximumBytes 1048576
    #
    # # Returns exact staged paths without reading their bodies.
    #
    # .EXAMPLE
    # $arrStagedPaths = @(Read-GitStagedInputPath -RepositoryRootPath $strCleanRoot -MaximumBytes 1024)
    # $arrStagedPaths.Count
    #
    # # With an unchanged index, the command emits no paths and the captured array count is 0.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] Each validated staged path. No output for an empty staged set.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.1.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][string] $RepositoryRootPath,
        [Parameter(Mandatory)][ValidateRange(1, 2147483646)][int] $MaximumBytes
    )
    $objStartInfo = [Diagnostics.ProcessStartInfo]::new('git')
    $objStartInfo.UseShellExecute = $false
    $objStartInfo.CreateNoWindow = $true
    $objStartInfo.RedirectStandardOutput = $true
    $objStartInfo.RedirectStandardError = $true
    foreach ($strArgument in @('-C', $RepositoryRootPath, 'diff', '--cached',
            '--ita-invisible-in-index', '--ignore-submodules=none', '--name-only', '--diff-filter=ACMR',
            '--no-ext-diff', '--no-textconv', '-z', '--')) {
        $objStartInfo.ArgumentList.Add($strArgument)
    }
    $objProcess = [Diagnostics.Process]::new()
    $objProcess.StartInfo = $objStartInfo
    $objResult = Read-BoundedProcessData -Process $objProcess -MaximumBytes $MaximumBytes `
        -TimeoutMilliseconds 10000 -DisplayName 'staged validator input paths'
    if ($objResult.ExitCode -ne 0) {
        throw 'Could not inspect staged validator input paths.'
    }
    ConvertFrom-GitPathListData -Bytes $objResult.Bytes
}

function Format-RepositoryPathDiagnostic {
    # .SYNOPSIS
    # Formats an original repository path for use in diagnostics.
    #
    # .DESCRIPTION
    # Quotes the path as JSON and escapes control characters remaining in
    # that representation. It does not interpret the path.
    #
    # .PARAMETER Path
    # The original path to display, including empty strings.
    #
    # .EXAMPLE
    # Format-RepositoryPathDiagnostic -Path 'docs/example.md'
    #
    # # Returns the literal quoted path.
    #
    # .EXAMPLE
    # Format-RepositoryPathDiagnostic -Path "docs/odd$([char]10)name.md"
    #
    # # Returns "docs/odd\nname.md" as one string with an escaped newline.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] The control-escaped path representation.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param([Parameter(Mandatory)][AllowEmptyString()][string] $Path)

    $strPathJson = ConvertTo-Json -InputObject $Path -Compress
    return [regex]::Replace($strPathJson, '\p{Cc}', {
            param([Text.RegularExpressions.Match] $Control)
            '\u' + ([int][char]$Control.Value).ToString('x4', [Globalization.CultureInfo]::InvariantCulture)
        })
}

function Assert-WindowsSafeRepositoryRelativePath {
    # .SYNOPSIS
    # Validates an original repository-relative path before resolution.
    #
    # .DESCRIPTION
    # Checks each unnormalized component for Windows aliases and invalid names.
    # Uses culture-invariant case rules for reserved device names.
    #
    # .PARAMETER RepositoryRelativePath
    # The original Git repository-relative path to validate.
    #
    # .EXAMPLE
    # Assert-WindowsSafeRepositoryRelativePath @hashtableArguments
    #
    # # Returns no output when every original path component is safe.
    #
    # .EXAMPLE
    # $hashtableArguments.RepositoryRelativePath = 'docs/NUL.md'
    # Assert-WindowsSafeRepositoryRelativePath @hashtableArguments
    #
    # # Reports the JSON-escaped original name before resolving the alias.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [void] No output. Throws when the original relative path is unsafe.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string] $RepositoryRelativePath
    )

    $strOriginalPathDisplay = Format-RepositoryPathDiagnostic -Path $RepositoryRelativePath
    $strUnsafePathMessage = (
        "The original Windows repository-relative path $strOriginalPathDisplay is unsafe."
    )
    $arrPathComponents = $RepositoryRelativePath.Split('/')
    $strReservedDevicePattern = (
        '(?i)^(?:CON|PRN|AUX|NUL|CONIN\$|CONOUT\$|' +
        'COM(?:[1-9]|\u00B9|\u00B2|\u00B3)|' +
        'LPT(?:[1-9]|\u00B9|\u00B2|\u00B3))(?: *\..*)?$'
    )
    foreach ($strPathComponent in $arrPathComponents) {
        if ([string]::IsNullOrEmpty($strPathComponent) -or
            [string]::Equals($strPathComponent, '.', [StringComparison]::Ordinal) -or
            [string]::Equals($strPathComponent, '..', [StringComparison]::Ordinal) -or
            $strPathComponent.EndsWith('.', [StringComparison]::Ordinal) -or
            $strPathComponent.EndsWith(' ', [StringComparison]::Ordinal) -or
            $strPathComponent -match '[<>:"|?*\p{Cc}]' -or
            [regex]::IsMatch(
                $strPathComponent,
                $strReservedDevicePattern,
                [System.Text.RegularExpressions.RegexOptions]::CultureInvariant
            )) {
            throw [IO.InvalidDataException]::new($strUnsafePathMessage)
        }
    }
    if ($RepositoryRelativePath.Contains('\', [StringComparison]::Ordinal)) {
        throw [IO.InvalidDataException]::new($strUnsafePathMessage)
    }
}

function Get-WindowsSafeRepositoryPath {
    # .SYNOPSIS
    # Joins a root with a validated original Git path.
    #
    # .DESCRIPTION
    # Validates every original component before Join-Path touches the input.
    #
    # .PARAMETER RepositoryRootPath
    # The trusted repository root path.
    #
    # .PARAMETER RepositoryRelativePath
    # The original Git repository-relative path to validate and join.
    #
    # .EXAMPLE
    # Get-WindowsSafeRepositoryPath @hashtableArguments
    #
    # # Returns the resolved path after every original component passes checks.
    #
    # .EXAMPLE
    # $hashtableArguments.RepositoryRelativePath = 'docs/NUL.md'
    # Get-WindowsSafeRepositoryPath @hashtableArguments
    #
    # # Throws before Join-Path can normalize an unsafe Windows name.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] The absolute path under the repository root.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261220.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string] $RepositoryRootPath,

        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string] $RepositoryRelativePath
    )

    Assert-WindowsSafeRepositoryRelativePath -RepositoryRelativePath $RepositoryRelativePath
    return Join-Path -Path $RepositoryRootPath -ChildPath $RepositoryRelativePath
}

function Test-UnixRepositoryRegularInput {
    # .SYNOPSIS
    # Establishes regular Unix worktree input type before opening a path.
    #
    # .DESCRIPTION
    # Uses typed nonfollowing filesystem metadata when available. On older
    # PowerShell hosts uses a bounded literal Node lstat probe. This proves
    # type when observed. It does not make a later separate file open atomic.
    #
    # .PARAMETER FileSystemItem
    # The exact item from the module-qualified filesystem provider.
    #
    # .PARAMETER Path
    # The validated absolute path supplied to the older-host type probe.
    #
    # .PARAMETER UseNativeProbe
    # Requests the bounded lstat path directly for portable fixture coverage.
    #
    # .EXAMPLE
    # # On Unix, $objFile comes from the FileSystem provider for this regular file.
    # Test-UnixRepositoryRegularInput -FileSystemItem $objFile -Path $objFile.FullName
    #
    # # Returns true when this exact item is a regular file.
    #
    # .EXAMPLE
    # # On Unix, $objDirectory is an existing directory from the FileSystem provider.
    # Test-UnixRepositoryRegularInput -FileSystemItem $objDirectory -Path $objDirectory.FullName
    #
    # # Returns false because the verified item is a directory.
    #
    # .EXAMPLE
    # Test-UnixRepositoryRegularInput -FileSystemItem $objFile -Path 'relative.md'
    #
    # # Throws because the supplied path is not the absolute path of that exact item.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [bool] True for a positively classified regular file. False for a positively
    # classified nonregular item. Invalid input or unavailable classification throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Callers use named arguments.
    # Version: 1.0.20261228.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)][IO.FileSystemInfo] $FileSystemItem,
        [Parameter(Mandatory)][string] $Path,
        [Parameter()][switch] $UseNativeProbe
    )
    if ($IsWindows -or -not [IO.Path]::IsPathFullyQualified($Path) -or
        -not [string]::Equals($FileSystemItem.FullName, $Path, [StringComparison]::Ordinal) -or
        -not [string]::Equals($FileSystemItem.PSProvider.Name, 'FileSystem', [StringComparison]::Ordinal)) {
        throw 'Unix worktree type classification requires the exact filesystem item.'
    }
    if (-not $UseNativeProbe) {
        $objUnixStatProperty = $FileSystemItem.PSObject.Properties['UnixStat']
        if ($null -ne $objUnixStatProperty -and $null -ne $objUnixStatProperty.Value -and
            [string]::Equals($objUnixStatProperty.Value.GetType().FullName,
                'System.Management.Automation.Platform+Unix+CommonStat', [StringComparison]::Ordinal)) {
            $objItemType = $objUnixStatProperty.Value.ItemType
            if ($objItemType -is [Enum] -and [Enum]::IsDefined($objItemType.GetType(), $objItemType)) {
                return [string]::Equals($objItemType.ToString(), 'File', [StringComparison]::Ordinal)
            }
        }
    }
    $objNode = Get-NodeApplicationContext
    if ($null -eq $objNode) {
        throw 'Unix worktree file type is unavailable. The verifier requires a supported Node application.'
    }
    $objStartInfo = [Diagnostics.ProcessStartInfo]::new($objNode.Path)
    $objStartInfo.UseShellExecute = $false
    $objStartInfo.CreateNoWindow = $true
    $objStartInfo.RedirectStandardOutput = $true
    $objStartInfo.RedirectStandardError = $true
    [void]$objStartInfo.Environment.Remove('NODE_OPTIONS')
    [void]$objStartInfo.Environment.Remove('NODE_PATH')
    $strProbeSource = 'const fs=require("node:fs");process.stdout.write(fs.lstatSync(process.argv[1]).isFile() ? "1" : "0");'
    foreach ($strArgument in @('-e', $strProbeSource, '--', $Path)) {
        $objStartInfo.ArgumentList.Add($strArgument)
    }
    $objProbe = [Diagnostics.Process]::new()
    $objProbe.StartInfo = $objStartInfo
    $objProbeResult = Read-BoundedProcessData -Process $objProbe -MaximumBytes 1 -TimeoutMilliseconds 2500 `
        -DisplayName 'Unix worktree file type' -RejectStandardError
    if ($objProbeResult.ExitCode -ne 0 -or $null -eq $objProbeResult.Bytes -or
        $objProbeResult.Bytes.Length -ne 1 -or $objProbeResult.Bytes -isnot [byte[]] -or
        $objProbeResult.Bytes[0] -notin @(48, 49)) {
        throw 'Unix worktree type classification returned no valid type record.'
    }
    return $objProbeResult.Bytes[0] -eq 49
}

function Get-RepositoryPathComponentObservation {
    # .SYNOPSIS
    # Observes the exact names of components beneath a trusted root.
    #
    # .DESCRIPTION
    # Enumerates the actual entries and requires ordinal name matches.
    # Rejects linked components and returns each observed item and its identity fields.
    #
    # .PARAMETER RepositoryRootPath
    # The absolute path of the trusted directory.
    #
    # .PARAMETER Components
    # The validated literal names in repository-relative order.
    #
    # .PARAMETER DisplayName
    # The trusted label to use in diagnostics.
    #
    # .EXAMPLE
    # Get-RepositoryPathComponentObservation -RepositoryRootPath $strRoot -Components @('docs', 'profile.md') -DisplayName 'Reader profile'
    #
    # # Returns two exact path observations from root to leaf.
    #
    # .EXAMPLE
    # Get-RepositoryPathComponentObservation -RepositoryRootPath $strRoot -Components @('missing.md') -DisplayName 'Optional document'
    #
    # # Throws when the listed entry is absent.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [pscustomobject] One observation per component, in root-to-leaf order.
    # Path is the [string] absolute path. Type is the [string] full runtime type name.
    # CreationTimeUtcTicks is the [long] creation time in UTC ticks. Item is
    # the [System.IO.FileSystemInfo] instance returned by the FileSystem provider.
    # An absent or unsafe component throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][string] $RepositoryRootPath,
        [Parameter(Mandatory)][string[]] $Components,
        [Parameter(Mandatory)][string] $DisplayName
    )

    $strParentPath = $RepositoryRootPath
    $objOptions = [IO.EnumerationOptions]::new()
    $objOptions.AttributesToSkip = [IO.FileAttributes] 0
    $objOptions.IgnoreInaccessible = $false
    foreach ($strName in $Components) {
        $objDirectory = [IO.DirectoryInfo]::new($strParentPath)
        $objMatchingEntry = $null
        foreach ($objCandidateEntry in $objDirectory.EnumerateFileSystemInfos($strName, $objOptions)) {
            if ([string]::Equals($objCandidateEntry.Name, $strName, [StringComparison]::Ordinal)) {
                if ($null -ne $objMatchingEntry) {
                    throw "$DisplayName is unsafe: more than one exact directory entry for '$strName'."
                }
                $objMatchingEntry = $objCandidateEntry
            }
        }
        if ($null -eq $objMatchingEntry) {
            throw "$DisplayName does not exist as an exact directory entry for '$strName'."
        }

        $strParentPath = $objMatchingEntry.FullName
        $objItem = Microsoft.PowerShell.Management\Get-Item -Force -LiteralPath $strParentPath -ErrorAction Stop
        $objItemLinkType = $objItem.PSObject.Properties['LinkType']
        if (($objMatchingEntry.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0 -or
            ($objItem.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0 -or
            ($null -ne $objItemLinkType -and -not [string]::IsNullOrEmpty($objItemLinkType.Value))) {
            throw "$DisplayName has an unsafe linked path component: $strName."
        }
        [pscustomobject]@{
            Path = $strParentPath
            Type = $objItem.GetType().FullName
            CreationTimeUtcTicks = $objItem.CreationTimeUtc.Ticks
            Item = $objItem
        }
    }
}

function Read-RepositoryInputData {
    # .SYNOPSIS
    # Reads one governed repository file safely.
    #
    # .DESCRIPTION
    # Reads one worktree file only after exact repository metadata validation.
    # Verifies each original directory name before the read and checks it again
    # afterward. The separate checks do not make the file open atomic.
    # An initial Git index I/O failure includes this input's context and
    # keeps the original exception as its cause. Other lookup failures
    # retain their own diagnostics.
    #
    # .PARAMETER Path
    # The absolute worktree path to read.
    #
    # .PARAMETER RepositoryRootPath
    # The absolute path of the trusted Git repository.
    #
    # .PARAMETER RepositoryRelativePath
    # The canonical repository-relative path to inspect.
    #
    # .PARAMETER DisplayName
    # The trusted label to use in diagnostics.
    #
    # .PARAMETER MaximumBytes
    # The maximum permitted output size in bytes.
    #
    # .PARAMETER RequireIndexContentMatch
    # Requires this staged input to equal its bounded strict UTF-8 index content.
    #
    # .PARAMETER StagedEntry
    # The optional exact staged path/mode/object map from the parent validator.
    # A null map preserves the standalone helper's ordinary index behavior.
    #
    # .EXAMPLE
    # Read-RepositoryInputData @hashtableArguments
    #
    # # Returns one byte array after input validation succeeds.
    #
    # .EXAMPLE
    # $hashtableArguments.RequireIndexContentMatch = $true
    # $arrBytes = Read-RepositoryInputData @hashtableArguments
    #
    # # Returns one array after staged and worktree bytes match.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [System.Byte[]] One array with all validated bytes, including an empty array.
    # Read or validation failure throws before any byte array is emitted.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 2.0.20261230.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([byte[]])]
    param(
        [Parameter(Mandatory)]
        [string] $Path,

        [Parameter(Mandatory)]
        [string] $RepositoryRootPath,

        [Parameter(Mandatory)]
        [string] $RepositoryRelativePath,

        [Parameter(Mandatory)]
        [string] $DisplayName,

        [Parameter(Mandatory)]
        [ValidateRange(1, 2147483646)]
        [int] $MaximumBytes,

        [Parameter()][switch] $RequireIndexContentMatch,
        [Parameter()][AllowNull()][AllowEmptyCollection()]
        [Collections.Generic.SortedDictionary[string, pscustomobject]] $StagedEntry
    )

    Assert-WindowsSafeRepositoryRelativePath -RepositoryRelativePath $RepositoryRelativePath
    $hashtableIndexArguments = @{
        RepositoryRootPath = $RepositoryRootPath
        RepositoryRelativePath = $RepositoryRelativePath
        RequireStagedTreeMembership = $RequireIndexContentMatch -or $null -ne $StagedEntry
        StagedEntry = $StagedEntry
    }
    try {
        $strOriginalIndexBlob = Get-GitRegularFileBlobId @hashtableIndexArguments -ErrorAction Stop
    } catch [IO.IOException] {
        throw [IO.IOException]::new(
            "Could not inspect the Git index entry for $DisplayName`: $($_.Exception.Message)",
            $_.Exception)
    }

    $objRootProvider = $null
    $objRootDrive = $null
    $strProviderRootPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath(
        $RepositoryRootPath, [ref]$objRootProvider, [ref]$objRootDrive)
    $objInputProvider = $null
    $objInputDrive = $null
    $strProviderInputPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath(
        $Path, [ref]$objInputProvider, [ref]$objInputDrive)
    if ($null -eq $objRootProvider -or $null -eq $objInputProvider -or
        -not [string]::Equals($objRootProvider.Name, 'FileSystem', [StringComparison]::Ordinal) -or
        -not [string]::Equals($objInputProvider.Name, 'FileSystem', [StringComparison]::Ordinal)) {
        throw "$DisplayName requires FileSystem paths for the repository root and worktree input."
    }
    $strRepositoryRootFullPath = [IO.Path]::GetFullPath($strProviderRootPath).TrimEnd(
        [IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
    $strResolvedInputPath = [IO.Path]::GetFullPath($strProviderInputPath)
    $strExpectedInputPath = [IO.Path]::GetFullPath(
        [IO.Path]::Combine(
            $strRepositoryRootFullPath,
            $RepositoryRelativePath.Replace('/', [IO.Path]::DirectorySeparatorChar)
        )
    )
    $objPathComparison = if ([IO.Path]::DirectorySeparatorChar -eq '\') {
        [StringComparison]::OrdinalIgnoreCase
    } else {
        [StringComparison]::Ordinal
    }
    $strRepositoryRootPrefix =
        $strRepositoryRootFullPath + [IO.Path]::DirectorySeparatorChar
    if (-not [string]::Equals(
            $strResolvedInputPath,
            $strExpectedInputPath,
            $objPathComparison
        ) -or
        -not $strResolvedInputPath.StartsWith(
            $strRepositoryRootPrefix,
            $objPathComparison
        )) {
        throw "$DisplayName must resolve to its exact path beneath the repository root."
    }

    $arrExpectedComponents = $RepositoryRelativePath.Split('/')
    $hashtableComponentArguments = @{
        RepositoryRootPath = $strRepositoryRootFullPath
        Components = $arrExpectedComponents
        DisplayName = $DisplayName
    }
    $arrBefore = @(Get-RepositoryPathComponentObservation @hashtableComponentArguments)
    if ($arrBefore.Count -ne $arrExpectedComponents.Count) {
        throw "$DisplayName did not return the expected path component count before the read."
    }
    $objInputItem = $arrBefore[-1].Item
    $strResolvedInputPath = $arrBefore[-1].Path
    $objLinkTypeProperty = $objInputItem.PSObject.Properties['LinkType']
    $strLinkType = if ($null -eq $objLinkTypeProperty) {
        ''
    } else {
        [string] $objLinkTypeProperty.Value
    }
    $arrMetadataFailures = @(Get-RepositoryInputMetadataFailure `
            -DisplayName $DisplayName `
            -IsFileInfo ($objInputItem -is [System.IO.FileInfo]) `
            -Attributes $objInputItem.Attributes `
            -LinkType $strLinkType)
    if ($arrMetadataFailures.Count -gt 0) {
        throw "Repository input is unsafe:`n- $($arrMetadataFailures -join "`n- ")"
    }

    if (-not $IsWindows -and
        -not (Test-UnixRepositoryRegularInput -FileSystemItem $objInputItem -Path $strResolvedInputPath)) {
        throw "$DisplayName must have a regular Unix file type."
    }

    # A one-byte buffer disables managed read-ahead beyond the cap probe.
    $objInputStream = [System.IO.FileStream]::new(
        $strResolvedInputPath,
        [System.IO.FileMode]::Open,
        [System.IO.FileAccess]::Read,
        [System.IO.FileShare]::Read,
        1
    )
    try {
        $arrInputBytes = Read-BoundedStreamData `
            -Stream $objInputStream `
            -MaximumBytes $MaximumBytes `
            -DisplayName $DisplayName
    } finally {
        $objInputStream.Dispose()
    }
    $arrAfter = @(Get-RepositoryPathComponentObservation @hashtableComponentArguments)
    if ($arrAfter.Count -ne $arrExpectedComponents.Count) {
        throw "$DisplayName did not return the expected path component count after the read."
    }
    for ($intComponent = 0; $intComponent -lt $arrBefore.Count; $intComponent++) {
        $objBefore = $arrBefore[$intComponent]
        $objAfter = $arrAfter[$intComponent]
        if (-not [string]::Equals($objBefore.Path, $objAfter.Path, [StringComparison]::Ordinal) -or
            -not [string]::Equals($objBefore.Type, $objAfter.Type, [StringComparison]::Ordinal) -or
            $objBefore.CreationTimeUtcTicks -ne $objAfter.CreationTimeUtcTicks) {
            throw "$DisplayName path components changed during the bounded read."
        }
    }
    if ($RequireIndexContentMatch) {
        $strIndexBlob = Get-GitRegularFileBlobId @hashtableIndexArguments
        if (-not [string]::Equals($strOriginalIndexBlob, $strIndexBlob, [StringComparison]::Ordinal)) {
            throw "$DisplayName Git index identity changed during the bounded read."
        }
        $arrIndexBytes = Read-ExactGitBlobData -RepositoryRootPath $RepositoryRootPath `
            -BlobId $strIndexBlob -MaximumBytes $MaximumBytes -DisplayName "staged $DisplayName" `
            -ReadFailureMessage "Could not read staged $DisplayName."
        $null = ConvertFrom-StrictUtf8Data -Bytes $arrInputBytes -DisplayName $DisplayName
        $null = ConvertFrom-StrictUtf8Data -Bytes $arrIndexBytes -DisplayName "staged $DisplayName"
        if (-not [Collections.StructuralComparisons]::StructuralEqualityComparer.Equals($arrInputBytes, $arrIndexBytes)) {
            throw "$DisplayName worktree content must match its staged Git index blob."
        }
    }
    return ,$arrInputBytes
}

function Get-GitRegularFileBlobId {
    # .SYNOPSIS
    # Gets one exact regular Git entry identity without reading its content.
    #
    # .DESCRIPTION
    # Uses bounded literal NUL Git metadata. Requires one 100644 blob in a
    # revision or a single stage-zero 100644 record for an actual local member.
    # It does not inspect worktree types or read blob content.
    # A nonzero exit from either Git lookup throws IOException. Launch,
    # timeout, output and transport failures propagate from the bounded reader.
    # Malformed, conflicted or nonregular admitted entries throw.
    #
    # .PARAMETER RepositoryRootPath
    # The absolute path of the trusted Git repository.
    #
    # .PARAMETER RepositoryRelativePath
    # The exact ordinal repository-relative path.
    #
    # .PARAMETER Revision
    # The exact Git revision. Empty selects the current index.
    #
    # .PARAMETER AllowMissing
    # Returns no object after a successful exact lookup establishes absence.
    # With RequireStagedTreeMembership, intent-only records are absent.
    # The default requires a regular entry. Errors never establish absence.
    #
    # .PARAMETER RequireStagedTreeMembership
    # For index reads, independently checks that the exact path is a member
    # of the staged tree rather than an intent-to-add placeholder.
    # With AllowMissing, an intent-only entry returns no output.
    #
    # .PARAMETER StagedEntry
    # The optional exact staged path/mode/object map from the parent validator.
    # A null map preserves the standalone helper's ordinary index behavior.
    #
    # .EXAMPLE
    # Get-GitRegularFileBlobId @hashtableArguments
    #
    # # Returns a validated blob identity without a content read.
    #
    # .EXAMPLE
    # $hashtableArguments = @{
    #     RepositoryRootPath = $strRepositoryRootPath
    #     RepositoryRelativePath = 'docs/optional.md'
    #     Revision = $strRevision
    #     AllowMissing = $true
    # }
    # $arrBlobIds = @(Get-GitRegularFileBlobId @hashtableArguments)
    #
    # # If the Git listing succeeds and the path is absent at that revision,
    # # $arrBlobIds.Count is 0. If Git cannot list the revision, the call throws.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] The regular entry's immutable blob identity; no object for an
    # absent entry only when AllowMissing is selected. All other failures throw.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 2.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][string] $RepositoryRootPath,
        [Parameter(Mandatory)][string] $RepositoryRelativePath,
        [Parameter()][AllowEmptyString()][string] $Revision = '',
        [Parameter()][switch] $AllowMissing,
        [Parameter()][switch] $RequireStagedTreeMembership,
        [Parameter()][AllowNull()][AllowEmptyCollection()]
        [Collections.Generic.SortedDictionary[string, pscustomobject]] $StagedEntry
    )

    if ($null -ne $StagedEntry) {
        if (-not $RequireStagedTreeMembership -or -not [string]::IsNullOrEmpty($Revision)) {
            throw 'A captured staged map requires an exact local staged entry lookup.'
        }
        $objEntry = $null
        if (-not $StagedEntry.TryGetValue($RepositoryRelativePath, [ref]$objEntry)) {
            if ($AllowMissing) {
                return
            }
            throw "Git revision input is not one regular 100644 blob: $Revision`:$RepositoryRelativePath"
        }
        if (-not [string]::Equals($objEntry.Mode, '100644', [StringComparison]::Ordinal)) {
            throw "Git revision input is not one regular 100644 blob: $Revision`:$RepositoryRelativePath"
        }
        return $objEntry.ObjectId
    }

    $longTreeMaximumBytes = [long][Text.Encoding]::UTF8.GetByteCount($RepositoryRelativePath) + 78
    if ($longTreeMaximumBytes -gt 2147483646) {
        throw 'Git revision entry exceeds the supported bounded output size.'
    }
    $objTreeStartInfo = [Diagnostics.ProcessStartInfo]::new('git')
    $objTreeStartInfo.UseShellExecute = $false
    $objTreeStartInfo.CreateNoWindow = $true
    $objTreeStartInfo.RedirectStandardOutput = $true
    $objTreeStartInfo.RedirectStandardError = $true
    $arrEntryArguments = @('--literal-pathspecs', '-C', $RepositoryRootPath)
    if ([string]::IsNullOrEmpty($Revision)) {
        $arrEntryArguments += @('ls-files', '--stage', '-z', '--', $RepositoryRelativePath)
    } else {
        $arrEntryArguments += @('ls-tree', '-z', '--full-tree', $Revision, '--', $RepositoryRelativePath)
    }
    foreach ($strArgument in $arrEntryArguments) {
        $objTreeStartInfo.ArgumentList.Add($strArgument)
    }
    $objTreeProcess = [Diagnostics.Process]::new()
    $objTreeProcess.StartInfo = $objTreeStartInfo
    $objTreeResult = Read-BoundedProcessData -Process $objTreeProcess `
        -MaximumBytes ([int]$longTreeMaximumBytes) -TimeoutMilliseconds 10000 `
        -DisplayName "Git revision entry $Revision`:$RepositoryRelativePath"
    if ($objTreeResult.ExitCode -ne 0) {
        throw [IO.IOException]::new("Could not inspect $Revision`:$RepositoryRelativePath in Git.")
    }
    if ($AllowMissing -and $objTreeResult.Bytes.Length -eq 0) {
        return
    }
    $strTreeRecord = if ($objTreeResult.Bytes.Length -eq 0) {
        ''
    } else {
        ConvertFrom-StrictUtf8Data -Bytes $objTreeResult.Bytes -DisplayName 'Git revision entry'
    }
    $strEntryPattern = if ([string]::IsNullOrEmpty($Revision)) {
        '\A(?<Mode>100644|100755|120000|160000|040000) (?<ObjectId>[0-9a-fA-F]{40}|[0-9a-fA-F]{64}) 0\t(?<Path>[^\x00]+)\x00\z'
    } else {
        '\A100644 blob (?<ObjectId>[0-9a-fA-F]{40}|[0-9a-fA-F]{64})\t(?<Path>[^\x00]+)\x00\z'
    }
    $objTreeMatch = [regex]::Match($strTreeRecord, $strEntryPattern)
    if (-not $objTreeMatch.Success -or
        -not [string]::Equals($objTreeMatch.Groups['Path'].Value,
            $RepositoryRelativePath, [StringComparison]::Ordinal)) {
        throw "Git revision input is not one regular 100644 blob: $Revision`:$RepositoryRelativePath"
    }

    $strObjectId = $objTreeMatch.Groups['ObjectId'].Value
    if ($RequireStagedTreeMembership -and [string]::Equals($Revision, '', [StringComparison]::Ordinal)) {
        # Project committed index membership independently of the blob ID.
        # The length identifies the Git object format for the empty-tree input.
        $strEmptyTreeId = if ($strObjectId.Length -eq 40) {
            '4b825dc642cb6eb9a060e54bf8d69288fbee4904'
        } else {
            '6ef19b41225c5369f1c104d45d8d85efa9b057b53b14b4b9b939dd74decc5321'
        }
        $objMembershipStartInfo = [Diagnostics.ProcessStartInfo]::new('git')
        $objMembershipStartInfo.UseShellExecute = $false
        $objMembershipStartInfo.CreateNoWindow = $true
        $objMembershipStartInfo.RedirectStandardOutput = $true
        $objMembershipStartInfo.RedirectStandardError = $true
        foreach ($strArgument in @('--no-optional-locks', '--literal-pathspecs', '-C', $RepositoryRootPath,
                'diff-index', '--cached', '--ita-invisible-in-index', '--ignore-submodules=none',
                '--name-only', '--no-renames', '--no-ext-diff', '--no-textconv',
                '-z', $strEmptyTreeId, '--', $RepositoryRelativePath)) {
            $objMembershipStartInfo.ArgumentList.Add($strArgument)
        }
        $objMembershipProcess = [Diagnostics.Process]::new()
        $objMembershipProcess.StartInfo = $objMembershipStartInfo
        $objMembershipResult = Read-BoundedProcessData -Process $objMembershipProcess `
            -MaximumBytes ([int]$longTreeMaximumBytes) -TimeoutMilliseconds 10000 `
            -DisplayName 'Git staged-tree path membership' -RejectStandardError
        if ($objMembershipResult.ExitCode -ne 0) {
            throw [IO.IOException]::new('Could not verify staged Git tree membership.')
        }
        $arrMembershipPaths = @(ConvertFrom-GitPathListData -Bytes $objMembershipResult.Bytes)
        if ($AllowMissing -and $arrMembershipPaths.Count -eq 0) {
            return
        }
        if ($arrMembershipPaths.Count -ne 1 -or -not [string]::Equals(
                $arrMembershipPaths[0], $RepositoryRelativePath, [StringComparison]::Ordinal)) {
            throw 'The exact Git index path is absent from the staged tree.'
        }
    }
    if ([string]::IsNullOrEmpty($Revision) -and
        -not [string]::Equals($objTreeMatch.Groups['Mode'].Value, '100644', [StringComparison]::Ordinal)) {
        throw "Git revision input is not one regular 100644 blob: $Revision`:$RepositoryRelativePath"
    }
    return $strObjectId
}

function Read-ExactGitBlobData {
    # .SYNOPSIS
    # Reads bounded bytes from one exact Git blob object.
    #
    # .DESCRIPTION
    # Verifies the stored type by full object ID before reading the same ID.
    # The bounded process reader disables Git replacement objects.
    #
    # .PARAMETER RepositoryRootPath
    # The absolute path of the trusted repository.
    #
    # .PARAMETER BlobId
    # The full object ID from a validated regular-file tree or index record.
    #
    # .PARAMETER MaximumBytes
    # Maximum content size, separate from the type probe.
    #
    # .PARAMETER DisplayName
    # Identifies the input in diagnostics.
    #
    # .PARAMETER ReadFailureMessage
    # The caller's diagnostic for an unavailable or unreadable object.
    #
    # .PARAMETER TypeOnly
    # Verifies only that the available stored object is a blob. Reads no body
    # and writes no output when successful.
    #
    # .EXAMPLE
    # $arrBytes = Read-ExactGitBlobData @hashtableArguments
    #
    # # Returns raw bytes or an empty array for an empty blob.
    #
    # .EXAMPLE
    # $hashtableRead = @{
    #     RepositoryRootPath = $strRepositoryRootPath
    #     BlobId = $strFixtureBlob
    #     MaximumBytes = 16
    #     DisplayName = 'fixture document'
    #     ReadFailureMessage = 'Fixture blob is unavailable.'
    # }
    # Read-ExactGitBlobData @hashtableRead
    #
    # # Throws if the identified regular blob contains more than sixteen bytes.
    #
    # .EXAMPLE
    # Read-ExactGitBlobData @hashtableRead -TypeOnly
    #
    # # With an existing blob, writes no output and does not read its content.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [byte[]] One byte array when reading content, or no output for TypeOnly.
    # Throws when the stored object is unavailable, non-blob or invalid.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261230.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([byte[]])]
    param(
        [Parameter(Mandatory)][string] $RepositoryRootPath,
        [Parameter(Mandatory)][ValidatePattern('\A[0-9a-fA-F]{40}(?:[0-9a-fA-F]{24})?\z')][string] $BlobId,
        [Parameter(Mandatory)][ValidateRange(1, 2147483646)][int] $MaximumBytes,
        [Parameter(Mandatory)][string] $DisplayName,
        [Parameter(Mandatory)][string] $ReadFailureMessage,
        [Parameter()][switch] $TypeOnly
    )

    foreach ($strOperand in @('-t', 'blob')) {
        $objStartInfo = [Diagnostics.ProcessStartInfo]::new('git')
        $objStartInfo.UseShellExecute = $false
        $objStartInfo.CreateNoWindow = $true
        $objStartInfo.RedirectStandardOutput = $true
        $objStartInfo.RedirectStandardError = $true
        foreach ($strArgument in @('-C', $RepositoryRootPath, 'cat-file', $strOperand, $BlobId)) {
            $objStartInfo.ArgumentList.Add($strArgument)
        }
        $objProcess = [Diagnostics.Process]::new()
        $objProcess.StartInfo = $objStartInfo
        $boolTypeProbe = [string]::Equals($strOperand, '-t', [StringComparison]::Ordinal)
        $intLimit = if ($boolTypeProbe) {
            16
        } else {
            $MaximumBytes
        }
        $objResult = Read-BoundedProcessData -Process $objProcess -MaximumBytes $intLimit `
            -TimeoutMilliseconds 10000 -DisplayName $DisplayName
        if ($objResult.ExitCode -ne 0) {
            throw $ReadFailureMessage
        }
        if (-not $boolTypeProbe) {
            return ,$objResult.Bytes
        }
        $strReportedType = [Text.Encoding]::ASCII.GetString($objResult.Bytes)
        if ([string]::Equals($strReportedType, "blob`n", [StringComparison]::Ordinal)) {
            if ($TypeOnly) {
                return
            }
            continue
        }
        if ($strReportedType -cmatch '\A(?:commit|tag|tree)\n\z') {
            throw "$DisplayName points to a stored Git object that is not a blob."
        }
        throw "$DisplayName received an invalid Git object type response."
    }
}

function Read-GitRevisionText {
    # .SYNOPSIS
    # Reads one bounded UTF-8 file from a Git revision.
    #
    # .DESCRIPTION
    # Reads one file from an exact Git revision as strict UTF-8. Required regular
    # files use a bounded NUL-delimited tree record, mode 100644, and an
    # exact ordinal path.
    #
    # .PARAMETER RepositoryRootPath
    # The absolute path of the trusted Git repository.
    #
    # .PARAMETER Revision
    # The exact Git revision to inspect.
    #
    # .PARAMETER RepositoryRelativePath
    # The canonical repository-relative path to inspect.
    #
    # .PARAMETER MaximumBytes
    # The maximum permitted output size in bytes.
    #
    # .PARAMETER RequireRegularFile
    # Requires one regular non-executable Git blob with mode 100644.
    # Rejects executable blobs with mode 100755.
    #
    # .EXAMPLE
    # Read-GitRevisionText @hashtableArguments
    #
    # # Returns the decoded file text, or an empty string for an empty blob.
    # # Throws if it cannot read or decode the file.
    #
    # .EXAMPLE
    # $hashtableArguments.RepositoryRelativePath = 'docs/missing.md'
    # $hashtableArguments.RequireRegularFile = $true
    # Read-GitRevisionText @hashtableArguments
    #
    # # Throws when the named document is absent from the selected revision.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [System.String] Exactly one strict UTF-8 string, including an empty string for an empty blob.
    # Throws on read or validation failure.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.1.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [string] $RepositoryRootPath,

        [Parameter(Mandatory)]
        [string] $Revision,

        [Parameter(Mandatory)]
        [string] $RepositoryRelativePath,

        [Parameter(Mandatory)]
        [ValidateRange(1, 2147483646)]
        [int] $MaximumBytes,

        [Parameter()]
        [switch] $RequireRegularFile
    )

    $strBlobObject = "${Revision}:$RepositoryRelativePath"
    if ($RequireRegularFile) {
        $strBlobObject = Get-GitRegularFileBlobId -RepositoryRootPath $RepositoryRootPath `
            -Revision $Revision -RepositoryRelativePath $RepositoryRelativePath
        $strDisplayName = "$Revision`:$RepositoryRelativePath"
        $arrBlobBytes = Read-ExactGitBlobData -RepositoryRootPath $RepositoryRootPath `
            -BlobId $strBlobObject -MaximumBytes $MaximumBytes -DisplayName $strDisplayName `
            -ReadFailureMessage "Could not read $strDisplayName from Git."
        return ConvertFrom-StrictUtf8Data -Bytes $arrBlobBytes -DisplayName $strDisplayName
    }

    $objStartInfo = [System.Diagnostics.ProcessStartInfo]::new()
    $objStartInfo.FileName = 'git'
    $objStartInfo.UseShellExecute = $false
    $objStartInfo.CreateNoWindow = $true
    $objStartInfo.RedirectStandardOutput = $true
    $objStartInfo.RedirectStandardError = $true
    foreach ($strArgument in @(
            '-C',
            $RepositoryRootPath,
            'cat-file',
            'blob',
            $strBlobObject
        )) {
        $objStartInfo.ArgumentList.Add($strArgument)
    }

    $objGitProcess = [System.Diagnostics.Process]::new()
    $objGitProcess.StartInfo = $objStartInfo
    $objProcessResult = Read-BoundedProcessData `
        -Process $objGitProcess `
        -MaximumBytes $MaximumBytes `
        -TimeoutMilliseconds 10000 `
        -DisplayName "$Revision`:$RepositoryRelativePath"
    if ($objProcessResult.ExitCode -ne 0) {
        throw "Could not read $Revision`:$RepositoryRelativePath from Git."
    }
    return ConvertFrom-StrictUtf8Data `
        -Bytes $objProcessResult.Bytes `
        -DisplayName "$Revision`:$RepositoryRelativePath"
}

function Read-PublishedBaselineDocumentText {
    # .SYNOPSIS
    # Reads complete historical metadata without relaxing current input limits.
    #
    # .DESCRIPTION
    # Historical AGENTS metadata supports the prior 65536-byte reader. This
    # private parent-only path never supplies current instruction admission.
    # Other documents retain their current bounded read limits.
    #
    # .PARAMETER RepositoryRootPath
    # The absolute path of the repository containing the baseline Git object.
    #
    # .PARAMETER Revision
    # The published parent revision selected by the existing role checks.
    #
    # .PARAMETER RepositoryRelativePath
    # The exact ordinal repository-relative document path.
    #
    # .PARAMETER CurrentMaximumBytes
    # The current document read limit, retained for all other parent paths.
    #
    # .PARAMETER VerifiedBlobId
    # Optional regular blob identity already admitted for this exact path and revision.
    #
    # .EXAMPLE
    # Read-PublishedBaselineDocumentText @hashtableArguments
    #
    # # Reads only a metadata parent through the regular strict UTF-8 reader.
    #
    # .EXAMPLE
    # $hashtableArguments.RepositoryRelativePath = 'AGENTS.md'
    # $hashtableArguments.CurrentMaximumBytes = 32768
    # Read-PublishedBaselineDocumentText @hashtableArguments
    #
    # # Reads a regular 40000-byte historical AGENTS.md through the parent-only 65536-byte allowance.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] The complete historical document.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; callers use named arguments.
    # Version: 1.1.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][string] $RepositoryRootPath,
        [Parameter(Mandatory)][string] $Revision,
        [Parameter(Mandatory)][string] $RepositoryRelativePath,
        [Parameter(Mandatory)]
        [ValidateRange(1, 2147483646)]
        [int] $CurrentMaximumBytes,
        [Parameter()][ValidatePattern('\A[0-9a-fA-F]{40}(?:[0-9a-fA-F]{24})?\z')][string] $VerifiedBlobId
    )

    $boolIsAgentsPath = [string]::Equals(
        $RepositoryRelativePath,
        'AGENTS.md',
        [StringComparison]::Ordinal
    )
    $intParentMaximumBytes = if ($boolIsAgentsPath) {
        65536
    } else {
        $CurrentMaximumBytes
    }
    $strBlobId = if ([string]::IsNullOrEmpty($VerifiedBlobId)) {
        Get-GitRegularFileBlobId -RepositoryRootPath $RepositoryRootPath `
            -Revision $Revision -RepositoryRelativePath $RepositoryRelativePath
    } else {
        $VerifiedBlobId
    }
    $strBaselineName = "$Revision`:$RepositoryRelativePath"
    $arrBaselineBytes = Read-ExactGitBlobData -RepositoryRootPath $RepositoryRootPath `
        -BlobId $strBlobId -MaximumBytes $intParentMaximumBytes -DisplayName $strBaselineName `
        -ReadFailureMessage "Could not read $strBaselineName from Git."
    return ConvertFrom-StrictUtf8Data -Bytes $arrBaselineBytes -DisplayName $strBaselineName
}

function Read-OptionalPublishedBaselineDocumentText {
    # .SYNOPSIS
    # Reads an optional published document with fail-closed presence checks.
    #
    # .DESCRIPTION
    # Returns null only when a successful bounded Git tree listing proves that
    # the exact path is absent. A listed entry must pass the strict blob reader.
    #
    # .PARAMETER RepositoryRootPath
    # The absolute path of the repository containing the baseline commit.
    #
    # .PARAMETER Revision
    # The exact validated baseline commit.
    #
    # .PARAMETER RepositoryRelativePath
    # The exact repository-relative path to inspect.
    #
    # .PARAMETER CurrentMaximumBytes
    # The current bounded read size for the document.
    #
    # .EXAMPLE
    # $strContent = Read-OptionalPublishedBaselineDocumentText @hashtableArguments
    #
    # # Returns strict UTF-8 content or null only for a successful absent path.
    #
    # .EXAMPLE
    # $strContent = Read-OptionalPublishedBaselineDocumentText `
    #     -RepositoryRootPath $strRoot -Revision $strBase -RepositoryRelativePath 'docs/item.md' `
    #     -CurrentMaximumBytes 131072
    #
    # # Throws when a listed baseline entry cannot be read safely.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] The complete content, or no object only for an absent baseline path.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string] $RepositoryRootPath,
        [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string] $Revision,
        [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string] $RepositoryRelativePath,
        [Parameter(Mandatory)][ValidateRange(1, 2147483646)][int] $CurrentMaximumBytes
    )

    $strBaselineBlobId = Get-GitRegularFileBlobId -RepositoryRootPath $RepositoryRootPath `
        -Revision $Revision -RepositoryRelativePath $RepositoryRelativePath -AllowMissing
    if ($null -eq $strBaselineBlobId) {
        return
    }
    return Read-PublishedBaselineDocumentText -RepositoryRootPath $RepositoryRootPath `
        -Revision $Revision -RepositoryRelativePath $RepositoryRelativePath `
        -CurrentMaximumBytes $CurrentMaximumBytes -VerifiedBlobId $strBaselineBlobId
}

function Get-PublishedBaselineDocumentContext {
    # .SYNOPSIS
    # Gets the published baseline context for one governed worktree document.
    #
    # .DESCRIPTION
    # Reads BaselineRevision when supplied or local HEAD otherwise. Compares the
    # candidate document with that baseline. Staged validation compares the Git
    # index through a bounded Git process. Ordinary local validation compares
    # the candidate text it validates. A failed or timed-out Git operation throws.
    # ParentContent is null when the baseline has no file. ExpectedUtcDate is set
    # only for a transition and uses the UTC date captured for this invocation.
    #
    # .PARAMETER RepositoryRootPath
    # The absolute path of the trusted Git repository.
    #
    # .PARAMETER RepositoryRelativePath
    # The canonical repository-relative path to inspect.
    #
    # .PARAMETER MaximumBytes
    # The maximum permitted output size in bytes.
    #
    # .PARAMETER BaselineRevision
    # An already validated exact baseline commit; empty means local HEAD.
    #
    # .PARAMETER UseIndexForWorkingTreeTransition
    # Compares the candidate index with the selected baseline during staged validation.
    #
    # .PARAMETER CurrentContent
    # The previously read candidate text for ordinary local validation. When
    # omitted, read it with the bounded repository input reader.
    #
    # .PARAMETER StagedEntry
    # The optional exact staged path/mode/object map from the parent validator.
    # A null map preserves the standalone helper's ordinary index behavior.
    #
    # .EXAMPLE
    # $hashtableArguments = @{
    #     RepositoryRootPath = $strRepositoryRootPath
    #     RepositoryRelativePath = 'docs/profile.md'
    #     MaximumBytes = 131072
    #     CurrentContent = $strDocumentContent
    # }
    # $objContext = Get-PublishedBaselineDocumentContext @hashtableArguments
    #
    # # Output: one context object with the baseline content, expected date,
    # # baseline revision and transition flag.
    # # Reads local HEAD when BaselineRevision is empty.
    #
    # .EXAMPLE
    # $hashtableArguments.BaselineRevision = $strValidatedPullRequestBaseRevision
    # Get-PublishedBaselineDocumentContext @hashtableArguments
    #
    # # Output: the same context object, now based on the supplied exact commit.
    # # Use only after the caller validates the full commit SHA and ancestry.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [System.Management.Automation.PSCustomObject] ParentContent is a string or
    # null; ExpectedUtcDate and ParentRevision are strings; IsWorktreeTransition
    # is a Boolean.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.1.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string] $RepositoryRootPath,

        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string] $RepositoryRelativePath,

        [Parameter(Mandatory)]
        [ValidateRange(1, 2147483646)]
        [int] $MaximumBytes,

        [Parameter()][AllowEmptyString()][string] $BaselineRevision = '',

        [Parameter()][switch] $UseIndexForWorkingTreeTransition,

        [Parameter()][AllowEmptyString()][string] $CurrentContent,
        [Parameter()][AllowNull()][AllowEmptyCollection()]
        [Collections.Generic.SortedDictionary[string, pscustomobject]] $StagedEntry
    )

    $strParentRevision = if ([string]::IsNullOrEmpty($BaselineRevision)) {
        'HEAD'
    } else {
        $BaselineRevision
    }
    $hashtableBaselineReadArguments = @{
        RepositoryRootPath = $RepositoryRootPath
        Revision = $strParentRevision
        RepositoryRelativePath = $RepositoryRelativePath
        CurrentMaximumBytes = $MaximumBytes
    }
    $strParentContent = Read-OptionalPublishedBaselineDocumentText @hashtableBaselineReadArguments
    if ($null -ne $StagedEntry) {
        if (-not $UseIndexForWorkingTreeTransition) {
            throw 'A captured staged map requires staged date-transition validation.'
        }
        $strCandidateBlob = Get-GitRegularFileBlobId -RepositoryRootPath $RepositoryRootPath `
            -RepositoryRelativePath $RepositoryRelativePath -RequireStagedTreeMembership -StagedEntry $StagedEntry -AllowMissing
        $strBaselineBlob = Get-GitRegularFileBlobId -RepositoryRootPath $RepositoryRootPath `
            -RepositoryRelativePath $RepositoryRelativePath -Revision $strParentRevision -AllowMissing
        $boolTransition = -not [string]::Equals($strCandidateBlob, $strBaselineBlob, [StringComparison]::Ordinal)
    } elseif ($UseIndexForWorkingTreeTransition) {
        $objGitStartInfo = [Diagnostics.ProcessStartInfo]::new('git')
        $objGitStartInfo.UseShellExecute = $false
        $objGitStartInfo.CreateNoWindow = $true
        $objGitStartInfo.RedirectStandardOutput = $true
        $objGitStartInfo.RedirectStandardError = $true
        $arrGitArguments = @(
            '--literal-pathspecs', '-C', $RepositoryRootPath, 'diff', '--cached', '--quiet',
            '--no-ext-diff', '--no-textconv', $strParentRevision, '--', $RepositoryRelativePath
        )
        foreach ($strGitArgument in $arrGitArguments) {
            $objGitStartInfo.ArgumentList.Add($strGitArgument)
        }
        $objGitProcess = [Diagnostics.Process]::new()
        $objGitProcess.StartInfo = $objGitStartInfo
        $objGitResult = Read-BoundedProcessData -Process $objGitProcess -MaximumBytes 1 `
            -TimeoutMilliseconds 10000 -DisplayName 'Git staged baseline comparison'
        $intDiffExitCode = $objGitResult.ExitCode
        if ($intDiffExitCode -notin @(0, 1)) {
            throw "Could not compare $RepositoryRelativePath with $strParentRevision."
        }
        $boolTransition = $intDiffExitCode -eq 1
    } else {
        if (-not $PSBoundParameters.ContainsKey('CurrentContent')) {
            $strPath = Get-WindowsSafeRepositoryPath -RepositoryRootPath $RepositoryRootPath `
                -RepositoryRelativePath $RepositoryRelativePath
            $hashtableCandidateReadArguments = @{
                Path = $strPath
                RepositoryRootPath = $RepositoryRootPath
                RepositoryRelativePath = $RepositoryRelativePath
                DisplayName = $RepositoryRelativePath
                MaximumBytes = $MaximumBytes
            }
            $arrCandidateBytes = Read-RepositoryInputData @hashtableCandidateReadArguments
            $CurrentContent = ConvertFrom-StrictUtf8Data `
                -Bytes $arrCandidateBytes -DisplayName $RepositoryRelativePath
        }
        $boolTransition = -not [string]::Equals(
            $strParentContent, $CurrentContent, [StringComparison]::Ordinal)
    }
    $strExpectedUtcDate = if ($boolTransition) {
        $script:strMaximumMetadataUtcDate
    } else {
        ''
    }
    return [pscustomobject]@{
        ParentContent = $strParentContent
        ExpectedUtcDate = $strExpectedUtcDate
        ParentRevision = $strParentRevision
        IsWorktreeTransition = $boolTransition
    }
}


function ConvertFrom-GitGraftPathOutput {
    # .SYNOPSIS
    # Parses one terminated absolute Git graft-path output record.
    #
    # .DESCRIPTION
    # Rejects empty, relative, malformed, or multi-record Git output before a
    # filesystem check can treat an unrelated path as absent.
    #
    # .PARAMETER OutputBytes
    # The exact bounded UTF-8 bytes written by Git for the graft path.
    #
    # .EXAMPLE
    # ConvertFrom-GitGraftPathOutput -OutputBytes $arrGitPathOutputBytes
    #
    # # Returns the fully qualified graft path from one LF-terminated record.
    # # Rejects extra records and relative paths.
    #
    # .EXAMPLE
    # $strGraftPath = ConvertFrom-GitGraftPathOutput @hashtableArguments
    #
    # # Preserves spaces in the path while rejecting embedded line breaks.
    # # Throws when the output is empty, malformed, or unterminated.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] One fully qualified path from the framed Git output.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [byte[]] $OutputBytes
    )

    if ($OutputBytes.Count -lt 2 -or $OutputBytes[$OutputBytes.Count - 1] -ne 10) {
        throw 'Git did not return one nonempty LF-terminated graft path.'
    }
    $intGitGraftPathByteCount = $OutputBytes.Count - 1
    for ($intByteIndex = 0; $intByteIndex -lt $intGitGraftPathByteCount; $intByteIndex++) {
        if ($OutputBytes[$intByteIndex] -eq 10 -or $OutputBytes[$intByteIndex] -eq 13) {
            throw 'Git returned multiple graft-path records or an embedded line break.'
        }
    }
    $arrGitGraftPathBytes = $OutputBytes[0 .. ($intGitGraftPathByteCount - 1)]
    $strGitGraftPath = ConvertFrom-StrictUtf8Data `
        -Bytes $arrGitGraftPathBytes `
        -DisplayName 'Git graft path'
    if ($strGitGraftPath -cmatch '[\u000B\u000C\u0085\u2028\u2029]') {
        throw 'Git returned multiple graft-path records or an embedded line break.'
    }
    if ([string]::IsNullOrEmpty($strGitGraftPath) -or
        $strGitGraftPath.Contains([char]0) -or
        -not [IO.Path]::IsPathFullyQualified($strGitGraftPath)) {
        throw 'Git returned an empty or non-absolute graft path.'
    }
    return $strGitGraftPath
}

function Get-GitGraftPath {
    # .SYNOPSIS
    # Resolves one repository-local Git graft path.
    #
    # .DESCRIPTION
    # Uses a bounded Git process and strict output parsing to return the
    # repository's absolute info/grafts path.
    #
    # .PARAMETER RepositoryRootPath
    # The absolute Git repository path to inspect.
    #
    # .EXAMPLE
    # Get-GitGraftPath -RepositoryRootPath $strRepositoryRootPath
    #
    # # Returns one absolute info/grafts path for an ordinary checkout.
    # # Throws if Git fails or emits malformed output.
    #
    # .EXAMPLE
    # $strGitGraftPath = Get-GitGraftPath @hashtableArguments
    #
    # # Resolves the linked-worktree Git directory through Git itself.
    # # Rejects multiple, relative, or malformed output records.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] One fully qualified repository-local info/grafts path.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261220.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string] $RepositoryRootPath
    )

    $objGitGraftPathStartInfo = [Diagnostics.ProcessStartInfo]::new('git')
    $objGitGraftPathStartInfo.UseShellExecute = $false
    $objGitGraftPathStartInfo.CreateNoWindow = $true
    $objGitGraftPathStartInfo.RedirectStandardOutput = $true
    $objGitGraftPathStartInfo.RedirectStandardError = $true
    foreach ($strArgument in @(
            '-C', $RepositoryRootPath,
            'rev-parse', '--path-format=absolute', '--git-path', 'info/grafts'
        )) {
        $objGitGraftPathStartInfo.ArgumentList.Add($strArgument)
    }
    $objGitGraftPathProcess = [Diagnostics.Process]::new()
    $objGitGraftPathProcess.StartInfo = $objGitGraftPathStartInfo
    $objGitGraftPathResult = Read-BoundedProcessData `
        -Process $objGitGraftPathProcess `
        -MaximumBytes 32768 `
        -TimeoutMilliseconds 10000 `
        -DisplayName 'Git graft path'
    if ($objGitGraftPathResult.ExitCode -ne 0) {
        throw 'The repository-local Git graft path could not be resolved.'
    }
    return ConvertFrom-GitGraftPathOutput -OutputBytes $objGitGraftPathResult.Bytes
}

function Assert-NoActiveGitGraftFile {
    # .SYNOPSIS
    # Rejects a repository-local Git graft file before ancestry validation.
    #
    # .DESCRIPTION
    # Resolves the repository's info/grafts path through Git and fails closed if
    # the file exists, because it can change reported commit ancestry.
    # FileNotFoundException and DirectoryNotFoundException mean the path is
    # absent. All other attribute lookup failures propagate.
    #
    # .PARAMETER RepositoryRootPath
    # The absolute repository path whose Git directory is checked.
    #
    # .EXAMPLE
    # Assert-NoActiveGitGraftFile -RepositoryRootPath $strRepositoryRootPath
    #
    # # Completes when the repository has no info/grafts file.
    # # Throws before a graft can change a PR-base ancestry decision.
    #
    # .EXAMPLE
    # $null = Assert-NoActiveGitGraftFile -RepositoryRootPath $strFixtureRoot
    #
    # # Uses Git's resolved info/grafts path for a linked or ordinary worktree.
    # # Does not remove or modify repository metadata.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [void] No output. Throws if path resolution fails or grafts are present.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261230.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string] $RepositoryRootPath
    )

    $strGitGraftPath = Get-GitGraftPath -RepositoryRootPath $RepositoryRootPath
    $strGraftProviderPath = Resolve-ExactFixtureFileSystemPath -Path $strGitGraftPath
    try {
        $objGitGraftPathAttributes = [IO.File]::GetAttributes($strGraftProviderPath)
    } catch [IO.FileNotFoundException] {
        return
    } catch [IO.DirectoryNotFoundException] {
        return
    }
    if (($objGitGraftPathAttributes -band [IO.FileAttributes]::Directory) -ne 0) {
        throw 'The repository-local Git graft path is a directory, not an absent file.'
    }
    throw 'A repository-local Git graft file prevents trusted PR-base ancestry validation.'
}

function Resolve-LocalPullRequestBaseRevision {
    # .SYNOPSIS
    # Resolves the optional local pull request base revision.
    #
    # .DESCRIPTION
    # Requires an exact available commit that is an ancestor of the task branch.
    # The caller supplies mode and CI state. Only a local SelfTest is eligible.
    # Requires a checked-out local branch. Verifies its exact reference and
    # checks the requested commit's ancestry with bounded Git processes.
    #
    # .PARAMETER RepositoryRootPath
    # The absolute path of the trusted Git repository.
    #
    # .PARAMETER Revision
    # The optional full lowercase commit hash from the process environment.
    #
    # .PARAMETER RevisionIsPresent
    # Whether the process setting was present, including an empty value.
    #
    # .PARAMETER SelfTest
    # Whether the validator is running its local self-test mode.
    #
    # .PARAMETER HasOtherMode
    # Whether another endpoint or finalization mode is also active.
    #
    # .PARAMETER CheckedOutRevision
    # The captured exact commit whose attached branch must contain the PR base.
    # If omitted, the helper captures the attached branch commit itself.
    #
    # .PARAMETER ReferenceToCheckedOutBranch
    # Optional output reference for the verified attached branch name. Once
    # populated, subsequent validation must observe that same branch.
    #
    # .PARAMETER IsCIEnvironment
    # Whether a CI environment marker is present.
    #
    # .EXAMPLE
    # $hashtableArguments = @{
    #     RepositoryRootPath = $strRepositoryRootPath
    #     Revision = $strRequestedPullRequestBaseRevision
    #     SelfTest = $true
    #     HasOtherMode = $false
    #     IsCIEnvironment = $false
    # }
    # $strRevision = Resolve-LocalPullRequestBaseRevision @hashtableArguments
    #
    # # Returns the validated commit hash for a local SelfTest outside CI.
    #
    # .EXAMPLE
    # Resolve-LocalPullRequestBaseRevision -RepositoryRootPath $strRepositoryRootPath `
    #     -RevisionIsPresent $false -SelfTest $true -HasOtherMode $false -IsCIEnvironment $false
    #
    # # Returns an empty string when the process setting is absent.
    #
    # .EXAMPLE
    # $hashtableArguments.IsCIEnvironment = $true
    # $strRevision = Resolve-LocalPullRequestBaseRevision @hashtableArguments
    # # Output: a terminating error when a PR-base override is set in CI.
    # # Rejects an override that could change CI validation.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] The validated exact commit, or an empty string when unset.
    # An invalid or unavailable base, detached HEAD, invalid branch lookup,
    # Git timeout, or failed ancestry throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string] $RepositoryRootPath,

        [Parameter()][AllowEmptyString()][string] $Revision = '',

        [Parameter()][bool] $RevisionIsPresent = $true,

        [Parameter(Mandatory)]
        [bool] $SelfTest,

        [Parameter(Mandatory)]
        [bool] $HasOtherMode,

        [Parameter(Mandatory)]
        [bool] $IsCIEnvironment,

        [Parameter()][AllowEmptyString()][ValidatePattern('\A(?:[0-9a-f]{40})?\z')]
        [string] $CheckedOutRevision = '',

        [Parameter()][AllowNull()][ref] $ReferenceToCheckedOutBranch
    )

    if (-not $RevisionIsPresent) {
        return ''
    }
    if ([string]::IsNullOrEmpty($Revision)) {
        throw 'The local PR-base revision must not be empty when the process variable is present.'
    }
    if (-not $SelfTest -or $HasOtherMode -or $IsCIEnvironment) {
        throw 'The local PR-base revision is available only to a local SelfTest outside CI.'
    }
    if ($Revision -cnotmatch '\A[0-9a-f]{40}\z') {
        throw 'The local PR-base revision must be a full lowercase commit hash.'
    }
    $arrRevisionResolveArguments = @(
        '-C', $RepositoryRootPath,
        'rev-parse', '--quiet', '--verify', "$Revision`^{commit}"
    )
    $objResolveGitStart = [Diagnostics.ProcessStartInfo]::new('git')
    $objResolveGitStart.UseShellExecute = $false
    $objResolveGitStart.CreateNoWindow = $true
    $objResolveGitStart.RedirectStandardOutput = $true
    $objResolveGitStart.RedirectStandardError = $true
    foreach ($strGitArgument in $arrRevisionResolveArguments) {
        $objResolveGitStart.ArgumentList.Add($strGitArgument)
    }
    $objResolveGitProcess = [Diagnostics.Process]::new()
    $objResolveGitProcess.StartInfo = $objResolveGitStart
    $objResolveResult = Read-BoundedProcessData -Process $objResolveGitProcess -MaximumBytes 128 `
        -TimeoutMilliseconds 10000 -DisplayName 'Git local PR-base commit resolution'
    if ($objResolveResult.ExitCode -ne 0) {
        throw "The local PR-base revision is unavailable: $Revision"
    }
    $strResolvedRevision = (ConvertFrom-StrictUtf8Data -Bytes $objResolveResult.Bytes `
        -DisplayName 'Git local PR-base commit resolution').Trim()
    if (-not [string]::Equals($strResolvedRevision, $Revision, [StringComparison]::Ordinal)) {
        throw "The local PR-base revision is unavailable: $Revision"
    }
    Assert-NoActiveGitGraftFile -RepositoryRootPath $RepositoryRootPath
    $objBranchGitStart = [Diagnostics.ProcessStartInfo]::new('git')
    $objBranchGitStart.UseShellExecute = $false
    $objBranchGitStart.CreateNoWindow = $true
    $objBranchGitStart.RedirectStandardOutput = $true
    $objBranchGitStart.RedirectStandardError = $true
    foreach ($strGitArgument in @('-C', $RepositoryRootPath, 'symbolic-ref', '--quiet', 'HEAD')) {
        $objBranchGitStart.ArgumentList.Add($strGitArgument)
    }
    $objBranchGitProcess = [Diagnostics.Process]::new()
    $objBranchGitProcess.StartInfo = $objBranchGitStart
    $objBranchResult = Read-BoundedProcessData -Process $objBranchGitProcess -MaximumBytes 4096 `
        -TimeoutMilliseconds 10000 -DisplayName 'Git local PR-base branch' -RejectStandardError
    if ($objBranchResult.ExitCode -eq 1 -and $objBranchResult.Bytes.Length -eq 0) {
        throw 'The local PR-base revision requires a checked-out local branch.'
    }
    if ($objBranchResult.ExitCode -ne 0) {
        throw [IO.IOException]::new('Could not verify the checked-out local branch for PR-base validation.')
    }
    $strBranchRecord = ConvertFrom-StrictUtf8Data -Bytes $objBranchResult.Bytes -DisplayName 'Git local PR-base branch'
    $objBranchMatch = [regex]::Match($strBranchRecord, '\A(?<Branch>refs/heads/[^\p{Cc} ]+)\r?\n\z')
    if (-not $objBranchMatch.Success) {
        throw 'Git did not report one exact checked-out local branch for PR-base validation.'
    }
    $strBranchReference = $objBranchMatch.Groups['Branch'].Value
    if ($null -ne $ReferenceToCheckedOutBranch -and
        -not [string]::IsNullOrEmpty($ReferenceToCheckedOutBranch.Value) -and
        -not [string]::Equals($strBranchReference, $ReferenceToCheckedOutBranch.Value, [StringComparison]::Ordinal)) {
        throw 'The attached checkout changed to another branch during local validation.'
    }
    $strObservedBranchCommit = Resolve-GitCommitRevision -RepositoryRootPath $RepositoryRootPath `
        -Revision $strBranchReference
    if ([string]::IsNullOrEmpty($CheckedOutRevision)) {
        $CheckedOutRevision = $strObservedBranchCommit
    } elseif (-not [string]::Equals($strObservedBranchCommit, $CheckedOutRevision, [StringComparison]::Ordinal)) {
        throw 'The checked-out branch changed before local PR-base ancestry validation.'
    }
    $arrAncestryArguments = @('-C', $RepositoryRootPath, 'merge-base', '--is-ancestor', $Revision, $CheckedOutRevision)
    $objAncestryGitStart = [Diagnostics.ProcessStartInfo]::new('git')
    $objAncestryGitStart.UseShellExecute = $false
    $objAncestryGitStart.CreateNoWindow = $true
    $objAncestryGitStart.RedirectStandardOutput = $true
    $objAncestryGitStart.RedirectStandardError = $true
    foreach ($strGitArgument in $arrAncestryArguments) {
        $objAncestryGitStart.ArgumentList.Add($strGitArgument)
    }
    $objAncestryGitProcess = [Diagnostics.Process]::new()
    $objAncestryGitProcess.StartInfo = $objAncestryGitStart
    $objAncestryResult = Read-BoundedProcessData -Process $objAncestryGitProcess -MaximumBytes 1 `
        -TimeoutMilliseconds 10000 -DisplayName 'Git local PR-base ancestry'
    if ($objAncestryResult.ExitCode -ne 0) {
        throw 'The local PR-base revision must be an ancestor of the checked-out task branch.'
    }
    $objCurrentBranchProcess = [Diagnostics.Process]::new()
    $objCurrentBranchProcess.StartInfo = $objBranchGitStart
    $objCurrentBranchResult = Read-BoundedProcessData -Process $objCurrentBranchProcess -MaximumBytes 4096 `
        -TimeoutMilliseconds 10000 -DisplayName 'Git local PR-base branch recheck' -RejectStandardError
    if ($objCurrentBranchResult.ExitCode -ne 0 -or
        -not [Collections.StructuralComparisons]::StructuralEqualityComparer.Equals(
            $objCurrentBranchResult.Bytes, $objBranchResult.Bytes)) {
        throw 'The checked-out branch changed during local PR-base ancestry validation.'
    }
    $strCurrentCheckout = Resolve-GitCommitRevision -RepositoryRootPath $RepositoryRootPath -Revision 'HEAD'
    if (-not [string]::Equals($strCurrentCheckout, $CheckedOutRevision, [StringComparison]::Ordinal)) {
        throw 'The checked-out commit changed during local PR-base ancestry validation.'
    }
    if ($null -ne $ReferenceToCheckedOutBranch) {
        $ReferenceToCheckedOutBranch.Value = $strBranchReference
    }
    Write-Verbose 'Using the verified explicit local PR base for SelfTest metadata validation.'
    return $Revision
}

function Get-LocalPullRequestBaseRevisionFromEnvironment {
    # .SYNOPSIS
    # Reads and validates the optional local pull request base setting.
    #
    # .DESCRIPTION
    # Distinguishes an unset process variable from a present empty value. It
    # rejects conflicting case variants, every set value outside local SelfTest
    # mode, and every set value when a CI marker is present.
    #
    # .PARAMETER RepositoryRootPath
    # The absolute path of the repository to validate.
    #
    # .PARAMETER SelfTest
    # Whether the validator is running local self-test mode.
    #
    # .PARAMETER HasOtherMode
    # Whether another validation mode or revision endpoint is active.
    #
    # .PARAMETER CheckedOutRevision
    # Optional exact checkout commit used for local base ancestry validation.
    #
    # .PARAMETER ReferenceToCheckedOutBranch
    # Optional output reference for the verified attached branch name. Once
    # populated, subsequent validation must observe that same branch.
    #
    # .PARAMETER EnvironmentDictionary
    # The process environment dictionary. Tests may supply a case-sensitive
    # dictionary to cover names that differ only by case.
    #
    # .EXAMPLE
    # $strRevision = Get-LocalPullRequestBaseRevisionFromEnvironment `
    #     -RepositoryRootPath $strRoot -SelfTest $true -HasOtherMode $false
    #
    # # Returns the validated base commit or an empty string when unset.
    #
    # .EXAMPLE
    # $strRevision = Get-LocalPullRequestBaseRevisionFromEnvironment @hashtableArguments
    #
    # # Rejects empty, malformed, non-ancestor, CI, and ineligible mode settings.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] The validated base commit, or an empty string when the setting is unset.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261224.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string] $RepositoryRootPath,
        [Parameter(Mandatory)][bool] $SelfTest,
        [Parameter(Mandatory)][bool] $HasOtherMode,

        [Parameter()]
        [Collections.IDictionary] $EnvironmentDictionary,
        [Parameter()][AllowEmptyString()][ValidatePattern('\A(?:[0-9a-f]{40})?\z')]
        [string] $CheckedOutRevision = '',

        [Parameter()][AllowNull()][ref] $ReferenceToCheckedOutBranch
    )

    if ($null -eq $EnvironmentDictionary) {
        $EnvironmentDictionary = [Environment]::GetEnvironmentVariables('Process')
    }
    $strEnvironmentVariableName = 'AGENT_INSTRUCTIONS_LOCAL_PR_BASE_REVISION'
    $arrRevisionEntries = @(
        Get-ProcessEnvironmentVariableEntry `
            -EnvironmentDictionary $EnvironmentDictionary `
            -Name $strEnvironmentVariableName
    )
    if ($arrRevisionEntries.Count -eq 0) {
        return ''
    }
    $strRevision = $arrRevisionEntries[0].Value
    for ($intEntryIndex = 1; $intEntryIndex -lt $arrRevisionEntries.Count; $intEntryIndex++) {
        $objRevisionEntry = $arrRevisionEntries[$intEntryIndex]
        $boolValuesMatch = if ($null -eq $strRevision) {
            $null -eq $objRevisionEntry.Value
        } elseif ($objRevisionEntry.Value -is [string]) {
            [string]::Equals(
                $strRevision,
                $objRevisionEntry.Value,
                [StringComparison]::Ordinal
            )
        } else {
            $false
        }
        if (-not $boolValuesMatch) {
            throw 'Case variants of the local PR-base environment variable contain conflicting values.'
        }
    }
    if ($null -eq $strRevision) {
        return ''
    }
    if ([string]::IsNullOrEmpty($strRevision)) {
        throw 'The local PR-base revision must not be empty when the process variable is present.'
    }
    $arrCIEntries = @(
        Get-ProcessEnvironmentVariableEntry `
            -EnvironmentDictionary $EnvironmentDictionary `
            -Name 'CI'
    )
    $arrGitHubActionsEntries = @(
        Get-ProcessEnvironmentVariableEntry `
            -EnvironmentDictionary $EnvironmentDictionary `
            -Name 'GITHUB_ACTIONS'
    )
    $boolIsCIEnvironment = @($arrCIEntries | Where-Object {
        $null -ne $_.Value
    }).Count -gt 0 -or
        @($arrGitHubActionsEntries | Where-Object {
            $null -ne $_.Value
        }).Count -gt 0
    $hashtableResolveArguments = @{
        RepositoryRootPath = $RepositoryRootPath
        Revision = $strRevision
        RevisionIsPresent = $true
        SelfTest = $SelfTest
        HasOtherMode = $HasOtherMode
        IsCIEnvironment = $boolIsCIEnvironment
        CheckedOutRevision = $CheckedOutRevision
    }
    if ($null -ne $ReferenceToCheckedOutBranch) {
        $hashtableResolveArguments.ReferenceToCheckedOutBranch = $ReferenceToCheckedOutBranch
    }
    return Resolve-LocalPullRequestBaseRevision @hashtableResolveArguments
}

function Resolve-GitCommitRevision {
    # .SYNOPSIS
    # Resolves one Git commit without following replacement refs.
    #
    # .DESCRIPTION
    # Uses the bounded Git process reader to resolve one revision expression to
    # a full lowercase commit hash.
    #
    # .PARAMETER RepositoryRootPath
    # The absolute path of the trusted Git repository.
    #
    # .PARAMETER Revision
    # The exact commit hash or trusted symbolic expression to resolve.
    #
    # .EXAMPLE
    # $strCommit = Resolve-GitCommitRevision -RepositoryRootPath $strRoot -Revision 'HEAD'
    #
    # # Returns the exact full commit hash for HEAD.
    #
    # .EXAMPLE
    # $strCommit = Resolve-GitCommitRevision @hashtableArguments
    #
    # # Rejects missing or non-commit revisions.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] One full lowercase Git commit hash.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261220.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string] $RepositoryRootPath,
        [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string] $Revision
    )

    $objStartInfo = [Diagnostics.ProcessStartInfo]::new('git')
    $objStartInfo.UseShellExecute = $false
    $objStartInfo.CreateNoWindow = $true
    $objStartInfo.RedirectStandardOutput = $true
    $objStartInfo.RedirectStandardError = $true
    foreach ($strArgument in @(
            '-C', $RepositoryRootPath, 'rev-parse', '--quiet', '--verify', "$Revision`^{commit}"
        )) {
        $objStartInfo.ArgumentList.Add($strArgument)
    }
    $objProcess = [Diagnostics.Process]::new()
    $objProcess.StartInfo = $objStartInfo
    $objResult = Read-BoundedProcessData -Process $objProcess -MaximumBytes 128 `
        -TimeoutMilliseconds 10000 -DisplayName "Git commit resolution for $Revision"
    if ($objResult.ExitCode -ne 0) {
        throw "The Git commit revision is unavailable: $Revision"
    }
    $strResolvedRevision = (ConvertFrom-StrictUtf8Data -Bytes $objResult.Bytes `
        -DisplayName "Git commit resolution for $Revision").Trim()
    if ($strResolvedRevision -cnotmatch '\A[0-9a-f]{40}\z') {
        throw "Git did not return one full lowercase commit hash for $Revision."
    }
    return $strResolvedRevision
}

function Assert-OversizedStreamMutationRejected {
    # .SYNOPSIS
    # Confirms that bounded stream and child-process reads fail closed.
    #
    # .DESCRIPTION
    # Exercises oversized stream and child-process fixtures.
    #
    # .EXAMPLE
    # Assert-OversizedStreamMutationRejected
    #
    # # Runs with no arguments. Expected bounded-read results produce no output.
    # # The helper throws if a checked stream or process result differs.
    #
    # .EXAMPLE
    # Assert-OversizedStreamMutationRejected -Verbose
    # # Reports progress on the stream and process cases. Successful checks
    # # still produce no pipeline output.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. Unexpected stream or process results throw.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. This helper has no parameters.
    # Version: 1.1.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param()

    Write-Verbose 'Checking the bounded stream refusal.'
    $objOversizedStream = [System.IO.MemoryStream]::new([byte[]] @(1, 2, 3, 4, 5))
    try {
        [void](Read-BoundedStreamData -ErrorAction Stop `
                -Stream $objOversizedStream `
                -MaximumBytes 4 `
                -DisplayName 'oversized stream mutation')
        throw "Self-test 'oversized stream mutation' was accepted."
    } catch [System.IO.InvalidDataException] {
        $strExpectedMessage = 'oversized stream mutation must not exceed 4 bytes.'
        if (-not [string]::Equals($_.Exception.Message, $strExpectedMessage, [StringComparison]::Ordinal)) {
            throw "Self-test 'oversized stream mutation' returned an unexpected failure: $($_.Exception.Message)"
        }
    } finally {
        $objOversizedStream.Dispose()
    }

    Write-Verbose 'Checking empty and over-limit bounded process results.'
    $objEmptyStartInfo = [Diagnostics.ProcessStartInfo]::new(
        (Get-Process -Id $PID).Path
    )
    $objEmptyStartInfo.UseShellExecute = $false
    $objEmptyStartInfo.CreateNoWindow = $true
    $objEmptyStartInfo.RedirectStandardOutput = $true
    $objEmptyStartInfo.RedirectStandardError = $true
    foreach ($strArgument in @(
            '-NoLogo', '-NoProfile', '-NonInteractive', '-Command', 'exit 0'
        )) {
        $objEmptyStartInfo.ArgumentList.Add($strArgument)
    }
    $objEmptyProcess = [Diagnostics.Process]::new()
    $objEmptyProcess.StartInfo = $objEmptyStartInfo
    $objEmptyResult = Read-BoundedProcessData `
        -Process $objEmptyProcess `
        -MaximumBytes 4 `
        -TimeoutMilliseconds 5000 `
        -DisplayName 'successful zero-output process read'
    if ($null -eq $objEmptyResult.Bytes -or
        -not ($objEmptyResult.Bytes -is [byte[]]) -or
        $objEmptyResult.Bytes.Length -ne 0 -or
        $objEmptyResult.ExitCode -ne 0) {
        throw "Self-test 'successful zero-output process read' changed output."
    }

    $arrProcessCases = @(
        @{N = 'stalled process read';C = 'Start-Sleep -Seconds 5';T = 250;E = [TimeoutException]},
        @{
            N = 'oversized process read'
            C = '[Console]::OpenStandardOutput().Write([byte[]]::new(1024)); Start-Sleep -Seconds 5'
            T = 3000
            E = [IO.InvalidDataException]
        },
        @{
            N = 'concurrent process error drain'
            C = "[Console]::Error.Write('e' * 131072); [Console]::OpenStandardOutput().Write([byte[]]@(97,0)); exit 7"
            T = 5000
            E = $null
        })
    foreach ($objProcessCase in $arrProcessCases) {
        $objStartInfo = [Diagnostics.ProcessStartInfo]::new((Get-Process -Id $PID).Path)
        $objStartInfo.UseShellExecute = $false
        $objStartInfo.CreateNoWindow = $true
        $objStartInfo.RedirectStandardOutput = $true
        $objStartInfo.RedirectStandardError = $true
        foreach ($strArgument in @(
                '-NoLogo', '-NoProfile', '-NonInteractive', '-Command',
                $objProcessCase.C
            )) {
            $objStartInfo.ArgumentList.Add($strArgument)
        }
        $objProcess = [Diagnostics.Process]::new()
        $objProcess.StartInfo = $objStartInfo
        $objTimer = [Diagnostics.Stopwatch]::StartNew()
        try {
            $objResult = Read-BoundedProcessData -ErrorAction Stop `
                -Process $objProcess `
                -MaximumBytes 4 `
                -TimeoutMilliseconds $objProcessCase.T `
                -DisplayName $objProcessCase.N
            if ($null -ne $objProcessCase.E) {
                throw "Self-test '$($objProcessCase.N)' was accepted."
            }
            $arrOutputBytes = $objResult.Bytes
            if ($null -eq $arrOutputBytes -or @($arrOutputBytes).Count -eq 0) {
                throw "Self-test '$($objProcessCase.N)' must return nonempty output bytes."
            }
            if ($objResult.ExitCode -ne 7 -or $arrOutputBytes -isnot [byte[]] -or
                $arrOutputBytes.Length -ne 2 -or $arrOutputBytes[0] -ne 97 -or $arrOutputBytes[1] -ne 0) {
                throw "Self-test '$($objProcessCase.N)' changed output."
            }
        } catch {
            if ($null -eq $objProcessCase.E -or
                -not $objProcessCase.E.IsAssignableFrom($_.Exception.GetType())) {
                throw
            }
        } finally {
            $objTimer.Stop()
        }
        if ($objTimer.ElapsedMilliseconds -ge 4000) {
            throw "Self-test '$($objProcessCase.N)' exceeded its cleanup deadline."
        }
    }
}

function Resolve-ExactFixtureFileSystemPath {
    # .SYNOPSIS
    # Resolves one unambiguous native absolute fixture path to the FileSystem provider.
    #
    # .DESCRIPTION
    # Validates the original root and components before provider or native
    # normalization. Allows native Windows separator variants but no dot
    # segments, empty components, device aliases, or other ambiguous names.
    # Requires the provider to identify the same path using native spelling.
    #
    # .PARAMETER Path
    # The native absolute fixture path, with its original component spelling.
    #
    # .EXAMPLE
    # $strFixturePath = [IO.Path]::Combine([IO.Path]::GetTempPath(), 'fixture.md')
    # Resolve-ExactFixtureFileSystemPath -Path $strFixturePath
    #
    # # Returns the absolute FileSystem path to fixture.md in the temporary root.
    #
    # .EXAMPLE
    # $strFixturePath = [IO.Path]::Combine([IO.Path]::GetTempPath(), '.', 'fixture.md')
    # Resolve-ExactFixtureFileSystemPath -Path $strFixturePath
    #
    # # Throws because the original path contains a dot component.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] The verified absolute native path. Invalid input throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param([Parameter(Mandatory)][string] $Path)

    if (-not [IO.Path]::IsPathFullyQualified($Path)) {
        throw 'Fixture access requires an absolute native path.'
    }
    $strNativeSpelling = $Path
    if ($IsWindows) {
        $strNativeSpelling = $Path.Replace('/', '\')
        $objRoot = [regex]::Match($strNativeSpelling,
            '\A(?:[A-Za-z]:\\|\\\\\?\\[A-Za-z]:\\|\\\\(?:\?\\[Uu][Nn][Cc]\\)?(?<Server>[^\\]+)\\(?<Share>[^\\]+)\\)')
        if (-not $objRoot.Success) {
            throw 'Fixture access requires an ordinary Windows drive or UNC root.'
        }
        $strComponents = $strNativeSpelling.Substring($objRoot.Length)
        if ($objRoot.Groups['Server'].Success) {
            $strComponents = $objRoot.Groups['Server'].Value + '\' +
                $objRoot.Groups['Share'].Value + '\' + $strComponents
        }
        try {
            Assert-WindowsSafeRepositoryRelativePath -ErrorAction Stop -RepositoryRelativePath $strComponents.Replace('\', '/')
        } catch [IO.InvalidDataException] {
            throw [IO.InvalidDataException]::new('Fixture access refused an ambiguous Windows path component.')
        }
    } else {
        if ($Path.Contains('\', [StringComparison]::Ordinal) -or
            $Path.Substring(1) -cmatch '(?:\A|/)(?:\.{1,2})?(?:/|\z)' -or
            $Path.IndexOf([char]0) -ge 0) {
            throw 'Fixture access refused an ambiguous Unix path component.'
        }
    }

    $objProvider = $null
    $objDrive = $null
    $strResolvedPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath(
        $Path, [ref]$objProvider, [ref]$objDrive)
    if ($null -eq $objProvider -or
        -not [string]::Equals($objProvider.Name, 'FileSystem', [StringComparison]::Ordinal)) {
        throw 'Fixture access requires one exact FileSystem path identity.'
    }
    $strNativePath = [IO.Path]::GetFullPath($strNativeSpelling)
    if (-not [string]::Equals($strNativeSpelling, $strNativePath, [StringComparison]::Ordinal) -or
        -not [string]::Equals($strResolvedPath, $strNativePath, [StringComparison]::Ordinal)) {
        throw 'Fixture access requires one exact FileSystem path identity.'
    }
    return $strNativePath
}

function Resolve-MacOSAgentTestTemporaryAlias {
    # .SYNOPSIS
    # Resolves a supported macOS temporary directory alias without following links.
    #
    # .DESCRIPTION
    # Expects the already validated lexical path. Reads only a fixed top-level
    # alias and its root entry. If the conventional alias is a symbolic link,
    # requires ownership by root and its installed exact target. Replaces its
    # spelling with the physical prefix without following any descendant link.
    # The protected caller checks every physical path component before creation.
    #
    # .PARAMETER DirectoryPath
    # The checked absolute native macOS directory path.
    #
    # .EXAMPLE
    # Resolve-MacOSAgentTestTemporaryAlias -DirectoryPath '/private/var/folders/example'
    #
    # # Returns the same lexical spelling because it has no system alias prefix.
    #
    # .EXAMPLE
    # Resolve-MacOSAgentTestTemporaryAlias -DirectoryPath '/tmp/example'
    #
    # # On macOS with the expected root-owned /tmp link, returns /private/tmp/example.
    # # Throws if the link has an unexpected owner or target.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] One absolute directory spelling. Unsupported platforms,
    # unexpected aliases and unsuccessful metadata reads throw.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param([Parameter(Mandatory)][string] $DirectoryPath)

    if (-not $IsMacOS) {
        throw 'The system temporary directory alias check requires macOS.'
    }
    if ($DirectoryPath -cnotmatch '\A/(?:var|tmp)(?:/|\z)') {
        return $DirectoryPath
    }

    $objNode = Get-NodeApplicationContext
    if ($null -eq $objNode) {
        throw 'macOS temporary directory verification requires the verified Node application.'
    }
    # Only these Apple system entries are examined with lstat and readlink.
    # The input supplies a suffix, never the link target.
    $strProbe = @'
const fs = require('node:fs');
const input = process.argv[1];
const match = /^\/(var|tmp)(?=\/|$)/u.exec(input);
if (!match) process.exit(2);
const root = fs.lstatSync('/');
if (!root.isDirectory() || root.uid !== 0 || (root.mode & 0o022) !== 0) process.exit(3);
const alias = '/' + match[1];
const entry = fs.lstatSync(alias);
if (!entry.isSymbolicLink()) {
  if (!entry.isDirectory()) process.exit(4);
  process.stdout.write('ordinary');
} else {
  const expected = '/private' + alias;
  const target = fs.readlinkSync(alias);
  if (entry.uid !== 0 || (target !== expected && target !== expected.slice(1))) process.exit(5);
  process.stdout.write('system-alias');
}
'@
    $objStartInfo = [Diagnostics.ProcessStartInfo]::new($objNode.Path)
    $objStartInfo.UseShellExecute = $false
    $objStartInfo.CreateNoWindow = $true
    $objStartInfo.RedirectStandardOutput = $true
    $objStartInfo.RedirectStandardError = $true
    [void]$objStartInfo.Environment.Remove('NODE_OPTIONS')
    [void]$objStartInfo.Environment.Remove('NODE_PATH')
    foreach ($strArgument in @('-e', $strProbe, '--', $DirectoryPath)) {
        $objStartInfo.ArgumentList.Add($strArgument)
    }
    $objProcess = [Diagnostics.Process]::new()
    $objProcess.StartInfo = $objStartInfo
    $objAliasResult = Read-BoundedProcessData -Process $objProcess -MaximumBytes 12 `
        -TimeoutMilliseconds 10000 -DisplayName 'macOS temporary directory alias check' -RejectStandardError
    if ($objAliasResult.ExitCode -ne 0) {
        throw 'The macOS temporary root has an unexpected system alias or directory identity.'
    }
    $strResult = ConvertFrom-StrictUtf8Data -Bytes $objAliasResult.Bytes -DisplayName 'macOS temporary directory alias receipt'
    if ([string]::Equals($strResult, 'ordinary', [StringComparison]::Ordinal)) {
        return $DirectoryPath
    }
    if ([string]::Equals($strResult, 'system-alias', [StringComparison]::Ordinal)) {
        return '/private' + $DirectoryPath
    }
    throw 'The macOS temporary root check returned an invalid receipt.'
}


function Get-ExactFixtureTemporaryRoot {
    # .SYNOPSIS
    # Returns the exact, validated runtime temporary directory spelling.
    #
    # .DESCRIPTION
    # Checks the original lexical path before any filesystem lookup. On macOS,
    # recognizes the fixed root-owned /var and /tmp system aliases only and
    # returns their exact physical spelling. A mismatched alias throws.
    # Does not create temporary output. The protected caller checks ownership
    # and permissions for every directory in the resulting path.
    #
    # .EXAMPLE
    # $strRoot = Get-ExactFixtureTemporaryRoot
    # [IO.Path]::Combine($strRoot, 'fixture.md')
    #
    # # With a valid runtime temporary directory, returns an absolute fixture path.
    #
    # .EXAMPLE
    # $strRoot = Get-ExactFixtureTemporaryRoot
    # [IO.Path]::IsPathFullyQualified($strRoot)
    #
    # # Returns true on a supported host with a valid temporary directory. No child is created.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] The validated native temporary directory path. Invalid input throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. There are no parameters.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param()

    $strAvailableTemporaryPath = [IO.Path]::GetTempPath()
    $strLexicalChild = [IO.Path]::Combine($strAvailableTemporaryPath, 'fixture-root-check')
    $strVerifiedPath = Resolve-ExactFixtureFileSystemPath -Path $strLexicalChild
    $strTemporaryRoot = [IO.Path]::GetDirectoryName($strVerifiedPath)
    if (-not $IsMacOS) {
        return $strTemporaryRoot
    }
    return Resolve-MacOSAgentTestTemporaryAlias -DirectoryPath $strTemporaryRoot
}

function New-ExactTemporaryFixtureDirectory {
    # .SYNOPSIS
    # Exclusively creates an exact temporary directory for a private fixture.
    #
    # .DESCRIPTION
    # Creates one directory. An existing directory or file is a failure.
    # Requires a native absolute Unix path whose parent is the checked runtime
    # temp root. The directory is created with owner-only mode. The calling
    # protected acquisition checks parent trust and rechecks the new directory.
    # Invalid or declined creation throws before writing.
    #
    # .PARAMETER Path
    # The exact absolute path for a direct child of the runtime temp root.
    # The fixture chooses the path. The caller owns it only on success.
    #
    # .EXAMPLE
    # # On Linux or macOS, obtain the physical spelling of the trusted root.
    # $strTemporaryRoot = Get-ExactFixtureTemporaryRoot
    # Assert-StagedSelfTestUnixDirectory -DirectoryPath $strTemporaryRoot
    # $strPath = [IO.Path]::Combine(
    #     $strTemporaryRoot, 'agent-parser-receipt-' + [Guid]::NewGuid().ToString('N')
    # )
    # $objDirectory = New-ExactTemporaryFixtureDirectory -Path $strPath
    # try {
    #     Assert-StagedSelfTestUnixDirectory -DirectoryPath $objDirectory.FullName -OwnedDirectory
    #     $objDirectory.Exists
    # } finally {
    #     $objDirectory.Delete()
    # }
    #
    # # The returned DirectoryInfo refers to the new directory, so Exists is $true.
    #
    # .EXAMPLE
    # New-ExactTemporaryFixtureDirectory -Path $strOwnedReceiptDirectoryPath
    #
    # # When $strOwnedReceiptDirectoryPath is an existing direct child of the
    # # runtime temp root, this call throws and leaves its contents unchanged.
    #
    # .EXAMPLE
    # New-ExactTemporaryFixtureDirectory -Path $strUnusedReceiptDirectoryPath -WhatIf
    #
    # # Reports the proposed creation and throws before creating the absent path.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [IO.DirectoryInfo] The directory created by this call. Failure or refusal throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false, SupportsShouldProcess = $true, ConfirmImpact = 'Low')]
    [OutputType([IO.DirectoryInfo])]
    param([Parameter(Mandatory)][string] $Path)

    if ($IsWindows) {
        throw 'This protected test directory primitive accepts Unix paths only.'
    }
    if (-not $PSCmdlet.ShouldProcess('private fixture temporary directory', 'Create exclusive directory')) {
        throw 'Temporary fixture directory creation was declined.'
    }
    $strResolvedPath = Resolve-ExactFixtureFileSystemPath -Path $Path
    $strTemporaryRoot = Get-ExactFixtureTemporaryRoot
    if (-not [string]::Equals(
            [IO.Path]::GetDirectoryName($strResolvedPath), $strTemporaryRoot, [StringComparison]::Ordinal)) {
        throw 'An exclusive fixture directory must be a direct child of the temporary root.'
    }
    $objDirectory = [IO.DirectoryInfo]::new($strResolvedPath)
    Write-Verbose 'Preparing an exclusive temporary fixture directory.'
    $strNativeSource = @'
using System;
using System.ComponentModel;
using System.Runtime.InteropServices;

namespace StyleGuide.AgentParser {
    public static class ReceiptDirectory {
        [DllImport("System.Native", EntryPoint = "SystemNative_MkDir", ExactSpelling = true, SetLastError = true)]
        private static extern int CreateUnixDirectory([MarshalAs(UnmanagedType.LPUTF8Str)] string path, int mode);

        public static void CreateExclusive(string path) {
            const int ownerOnly = 448; // 0700
            if (CreateUnixDirectory(path, ownerOnly) != 0) {
                throw new Win32Exception(Marshal.GetLastWin32Error());
            }
        }
    }
}
'@
    $objNativeType = Add-Type -TypeDefinition $strNativeSource -PassThru -ErrorAction Stop
    $objNativeType::CreateExclusive($objDirectory.FullName)
    return $objDirectory
}

function Get-StagedSelfTestWindowsDirectoryLease {
    # .SYNOPSIS
    # Holds each exact ordinary directory along the Windows fixture path.
    #
    # .DESCRIPTION
    # Opens components from the local drive root outward. Refuses reparse
    # points and non-directories by inspecting each retained native handle.
    # The handles prevent deletion or rename while the caller uses the path.
    # An error closes the handles already acquired.
    #
    # .PARAMETER DirectoryPath
    # The checked absolute Windows directory. Network and device roots fail closed.
    #
    # .EXAMPLE
    # $arrDirectoryLease = @(Get-StagedSelfTestWindowsDirectoryLease -DirectoryPath $strTempRoot)
    #
    # # Returns one bundle containing the live directory handles. Dispose them after use.
    #
    # .EXAMPLE
    # Get-StagedSelfTestWindowsDirectoryLease -DirectoryPath 'C:\Missing\LaunchRoot'
    #
    # # If the directory does not exist, throws without returning leases.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [pscustomobject] with Handles ([IDisposable[]]), the held native directory
    # handles in root-to-leaf order, and NativeType ([type]), the owning API.
    # The caller disposes every handle. A failed acquisition returns no bundle.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)][string] $DirectoryPath)

    if (-not $IsWindows) {
        throw 'Windows directory leases require Windows.'
    }
    $strResolvedDirectory = Resolve-ExactFixtureFileSystemPath -Path $DirectoryPath
    $strDriveRoot = [IO.Path]::GetPathRoot($strResolvedDirectory)
    if ($strDriveRoot -cnotmatch '\A[A-Za-z]:\\\z') {
        throw 'The protected Windows fixture requires a local drive.'
    }
    $strNativeSource = @'
using System;
using System.ComponentModel;
using System.IO;
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;

namespace StyleGuide.AgentParser {
    public static class LaunchDirectoryLease {
        [StructLayout(LayoutKind.Sequential)]
        private struct AttributeTag {
            public uint Attributes;
            public uint ReparseTag;
        }

        [StructLayout(LayoutKind.Sequential)]
        private struct NativeName {
            public ushort Length;
            public ushort MaximumLength;
            public IntPtr Buffer;
        }

        [StructLayout(LayoutKind.Sequential)]
        private struct ObjectAttributes {
            public uint Length;
            public IntPtr RootDirectory;
            public IntPtr ObjectName;
            public uint Attributes;
            public IntPtr SecurityDescriptor;
            public IntPtr SecurityQualityOfService;
        }

        [StructLayout(LayoutKind.Sequential)]
        private struct StatusBlock {
            public IntPtr Status;
            public UIntPtr Information;
        }

        [DllImport("ntdll.dll", ExactSpelling = true)]
        private static extern int NtCreateFile(out SafeFileHandle handle, uint wanted,
            ref ObjectAttributes attributes, out StatusBlock status, IntPtr allocation,
            uint fileAttributes, uint share, uint disposition, uint options, IntPtr extra, uint extraLength);

        [DllImport("ntdll.dll", ExactSpelling = true)]
        private static extern uint RtlNtStatusToDosError(int status);

        [DllImport("kernel32.dll", ExactSpelling = true, SetLastError = true)]
        [return: MarshalAs(UnmanagedType.Bool)]
        private static extern bool SetFileInformationByHandle(
            SafeFileHandle handle, int category, ref byte disposition, uint size);

        [DllImport("kernel32.dll", EntryPoint = "CreateFileW", CharSet = CharSet.Unicode,
            ExactSpelling = true, SetLastError = true)]
        private static extern SafeFileHandle Open(string path, uint access, uint share,
            IntPtr security, uint disposition, uint flags, IntPtr template);

        [DllImport("kernel32.dll", ExactSpelling = true, SetLastError = true)]
        [return: MarshalAs(UnmanagedType.Bool)]
        private static extern bool GetFileInformationByHandleEx(
            SafeFileHandle handle, int category, out AttributeTag tag, uint size);

        public static SafeFileHandle CreateOwnedDirectory(SafeFileHandle parent, string leaf, byte[] descriptor) {
            const uint caseInsensitiveNoReparse = 0x1040;
            const uint readAndDelete = 0x80010000;
            const uint shareReadWrite = 3;
            const uint createNew = 2;
            const uint directoryOnly = 1;
            const uint fileCreated = 2;

            IntPtr buffer = IntPtr.Zero;
            IntPtr nativeName = IntPtr.Zero;
            GCHandle pinned = default(GCHandle);
            bool parentReference = false;
            try {
                parent.DangerousAddRef(ref parentReference);
                pinned = GCHandle.Alloc(descriptor, GCHandleType.Pinned);
                buffer = Marshal.StringToHGlobalUni(leaf);
                ushort length = checked((ushort)(leaf.Length * 2));
                var name = new NativeName {
                    Length = length,
                    MaximumLength = checked((ushort)(length + 2)),
                    Buffer = buffer
                };
                nativeName = Marshal.AllocHGlobal(Marshal.SizeOf<NativeName>());
                Marshal.StructureToPtr(name, nativeName, false);
                var attributes = new ObjectAttributes {
                    Length = (uint)Marshal.SizeOf<ObjectAttributes>(),
                    RootDirectory = parent.DangerousGetHandle(),
                    ObjectName = nativeName,
                    Attributes = caseInsensitiveNoReparse,
                    SecurityDescriptor = pinned.AddrOfPinnedObject()
                };

                int result = NtCreateFile(out SafeFileHandle handle, readAndDelete, ref attributes,
                    out StatusBlock status, IntPtr.Zero, 0, shareReadWrite, createNew,
                    directoryOnly, IntPtr.Zero, 0);
                if (result < 0) {
                    handle?.Dispose();
                    throw new Win32Exception((int)RtlNtStatusToDosError(result));
                }
                if (handle.IsInvalid || status.Information.ToUInt64() != fileCreated) {
                    handle.Dispose();
                    throw new IOException("The launch directory was not newly created.");
                }
                return handle;
            } finally {
                if (nativeName != IntPtr.Zero) Marshal.FreeHGlobal(nativeName);
                if (buffer != IntPtr.Zero) Marshal.FreeHGlobal(buffer);
                if (pinned.IsAllocated) pinned.Free();
                if (parentReference) parent.DangerousRelease();
            }
        }

        public static void DeleteOwnedDirectory(SafeFileHandle handle) {
            const int fileDispositionInfo = 4;
            byte delete = 1;
            if (!SetFileInformationByHandle(handle, fileDispositionInfo, ref delete, 1)) {
                throw new Win32Exception(Marshal.GetLastWin32Error());
            }
        }

        public static SafeFileHandle HoldOrdinaryDirectory(string path) {
            const uint genericRead = 0x80000000;
            const uint shareReadWrite = 3;
            const uint openExisting = 3;
            const uint backupSemanticsOpenReparsePoint = 0x02200000;
            const uint directory = 0x10;
            const uint reparsePoint = 0x400;
            const int fileAttributeTagInfo = 9;
            SafeFileHandle handle = Open(path, genericRead, shareReadWrite, IntPtr.Zero,
                openExisting, backupSemanticsOpenReparsePoint, IntPtr.Zero);
            if (handle.IsInvalid) {
                int error = Marshal.GetLastWin32Error();
                handle.Dispose();
                throw new Win32Exception(error);
            }
            try {
                AttributeTag tag;
                if (!GetFileInformationByHandleEx(handle, fileAttributeTagInfo,
                        out tag, (uint)Marshal.SizeOf<AttributeTag>())) {
                    throw new Win32Exception(Marshal.GetLastWin32Error());
                }
                if ((tag.Attributes & directory) == 0 || (tag.Attributes & reparsePoint) != 0) {
                    throw new IOException("A staged self-test path component is not an ordinary directory.");
                }
                return handle;
            } catch {
                handle.Dispose();
                throw;
            }
        }
    }
}
'@
    $objLeaseType = Add-Type -TypeDefinition $strNativeSource -PassThru -ErrorAction Stop |
        Where-Object -FilterScript {
            [string]::Equals($_.FullName, 'StyleGuide.AgentParser.LaunchDirectoryLease', [StringComparison]::Ordinal)
        }
    $listLeases = [Collections.Generic.List[Microsoft.Win32.SafeHandles.SafeFileHandle]]::new()
    try {
        $strHeldDirectory = '\\?\' + $strDriveRoot
        $listLeases.Add($objLeaseType::HoldOrdinaryDirectory($strHeldDirectory))
        foreach ($strDirectoryComponent in $strResolvedDirectory.Substring($strDriveRoot.Length).Split('\')) {
            $strHeldDirectory = [IO.Path]::Combine($strHeldDirectory, $strDirectoryComponent)
            $listLeases.Add($objLeaseType::HoldOrdinaryDirectory($strHeldDirectory))
        }
    } catch {
        $null = Close-AgentInstructionProcessResource -Resource ([IDisposable[]]$listLeases.ToArray())
        throw
    }
    return [pscustomobject]@{
        Handles = [IDisposable[]]$listLeases.ToArray()
        NativeType = $objLeaseType
    }
}


function Assert-StagedSelfTestUnixDirectory {
    # .SYNOPSIS
    # Checks the Unix fixture path and its ownership before using it.
    #
    # .DESCRIPTION
    # Uses the verified Node executable to inspect every original directory
    # without following links. Allows shared writable parents only if a
    # trusted owner and sticky bit protect their existing names. An owned
    # fixture directory must be mode 0700 and belong to the effective user.
    #
    # .PARAMETER DirectoryPath
    # A checked native absolute directory path.
    #
    # .PARAMETER OwnedDirectory
    # Requires the leaf to be the newly created private directory.
    #
    # .EXAMPLE
    # Assert-StagedSelfTestUnixDirectory -DirectoryPath $strTempRoot
    #
    # # Checks an ordinary trusted or sticky temporary parent.
    #
    # .EXAMPLE
    # Assert-StagedSelfTestUnixDirectory -DirectoryPath $strLaunchRoot -OwnedDirectory
    #
    # # Throws if the new leaf is not accessible only to its effective user.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. A validation or native lookup failure throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][string] $DirectoryPath,
        [Parameter()][switch] $OwnedDirectory
    )

    if ($IsWindows) {
        throw 'Unix staged self-test directory checks require a Unix host.'
    }
    $strDirectory = Resolve-ExactFixtureFileSystemPath -Path $DirectoryPath
    $objNode = Get-NodeApplicationContext
    if ($null -eq $objNode) {
        throw 'Unix staged self-test directory checks require the verified Node application.'
    }
    $strProbe = @'
const fs = require('node:fs');
const uid = process.geteuid();
const input = process.argv[1];
const owned = process.argv[2] === 'owned';
if (!input.startsWith('/')) process.exit(2);
const parts = [''].concat(input.slice(1).split('/'));
let current = '';
for (let i = 0; i < parts.length; ++i) {
  const name = i === 0 ? '/' : current + '/' + parts[i];
  const entry = fs.lstatSync(name);
  if (!entry.isDirectory() || (entry.uid !== 0 && entry.uid !== uid)) process.exit(3);
  if ((entry.mode & 0o022) !== 0 && (entry.mode & 0o1000) === 0) process.exit(4);
  if (owned && i === parts.length - 1 && (entry.uid !== uid || (entry.mode & 0o7777) !== 0o700)) process.exit(5);
  current = name === '/' ? '' : name;
}
'@
    $objStartInfo = [Diagnostics.ProcessStartInfo]::new($objNode.Path)
    $objStartInfo.UseShellExecute = $false
    $objStartInfo.CreateNoWindow = $true
    $objStartInfo.RedirectStandardOutput = $true
    $objStartInfo.RedirectStandardError = $true
    [void]$objStartInfo.Environment.Remove('NODE_OPTIONS')
    [void]$objStartInfo.Environment.Remove('NODE_PATH')
    $strRole = if ($OwnedDirectory) {
        'owned'
    } else {
        'parent'
    }
    foreach ($strArgument in @('-e', $strProbe, '--', $strDirectory, $strRole)) {
        $objStartInfo.ArgumentList.Add($strArgument)
    }
    $objProcess = [Diagnostics.Process]::new()
    $objProcess.StartInfo = $objStartInfo
    $objPathResult = Read-BoundedProcessData -Process $objProcess -MaximumBytes 1 `
        -TimeoutMilliseconds 10000 -DisplayName 'Unix staged self-test directory check' -RejectStandardError
    if ($objPathResult.ExitCode -ne 0 -or $objPathResult.Bytes.Length -ne 0) {
        throw 'The Unix staged self-test path is not protected by trusted directory ownership and permissions.'
    }
}


function New-ProtectedAgentTestDirectory {
    # .SYNOPSIS
    # Acquires one private directory for executable validator test files.
    #
    # .DESCRIPTION
    # Creates a direct child of the checked runtime temporary directory. On
    # Windows, retains the exact new directory handle and protected inherited
    # access for descendants. On Unix, requires trusted ancestry and mode 0700
    # on the new directory. Declined creation throws before acquisition.
    # A setup failure releases any acquired ownership.
    #
    # .PARAMETER Role
    # Selects the staged companion or the private integration-fixture container.
    #
    # .EXAMPLE
    # $objDirectory = New-ProtectedAgentTestDirectory -Role 'IntegrationFixtures'
    # try {
    #     [IO.Directory]::Exists($objDirectory.Path)
    # } finally {
    #     $null = Close-ProtectedAgentTestDirectory -Directory $objDirectory
    # }
    #
    # # Returns true while the empty protected directory is owned.
    #
    # .EXAMPLE
    # New-ProtectedAgentTestDirectory -Role 'Unrecognized'
    #
    # # Rejects the unknown role before acquiring resources.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [pscustomobject] The directory path and platform ownership resources.
    # Its caller must close it after removing any contents it created.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Callers use named arguments.
    # Version: 1.0.20270101.0
    [CmdletBinding(PositionalBinding = $false, SupportsShouldProcess = $true, ConfirmImpact = 'Low')]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)]
        [ValidateSet('StagedCompanion', 'IntegrationFixtures', IgnoreCase = $false)]
        [string] $Role
    )

    if (-not $PSCmdlet.ShouldProcess('private validator test directory', 'Create protected directory')) {
        throw 'Protected validator test directory creation was declined.'
    }
    $strTemporaryRoot = Get-ExactFixtureTemporaryRoot
    $strDirectoryPrefix = if ([string]::Equals($Role, 'StagedCompanion', [StringComparison]::Ordinal)) {
        'agent-selftest-launch-'
    } else {
        'agent-fixture-'
    }
    $strOwnedRoot = [IO.Path]::Combine($strTemporaryRoot, $strDirectoryPrefix + [Guid]::NewGuid().ToString('N'))
    $objWindowsParentLease = $null
    $objWindowsOwnedHandle = $null
    $objWindowsLeaseType = $null
    $objUnixOwnedDirectory = $null
    try {
        Write-Verbose 'Acquiring the protected validator test directory.'
        if ($IsWindows) {
            $objWindowsParentLease = Get-StagedSelfTestWindowsDirectoryLease -ErrorAction Stop -DirectoryPath $strTemporaryRoot
            $objWindowsLeaseType = $objWindowsParentLease.NativeType
            $arrHeldParentHandles = $objWindowsParentLease.Handles
            if ($arrHeldParentHandles.Count -lt 1) {
                throw 'The private fixture Windows parent lease is empty.'
            }
            $objParentHandle = $arrHeldParentHandles[-1]
            $objCurrentIdentity = [Security.Principal.WindowsIdentity]::GetCurrent()
            try {
                $objCurrentUser = $objCurrentIdentity.User
            } finally {
                $objCurrentIdentity.Dispose()
            }
            $arrTrustedOwner = [Security.Principal.SecurityIdentifier[]]@(
                $objCurrentUser
                [Security.Principal.SecurityIdentifier]::new('S-1-5-18')
                [Security.Principal.SecurityIdentifier]::new('S-1-5-32-544')
            ) | Select-Object -ErrorAction Stop -Unique
            $objAccessControl = [Security.AccessControl.DirectorySecurity]::new()
            $objAccessControl.SetOwner($objCurrentUser)
            $objAccessControl.SetAccessRuleProtection($true, $false)
            $objInheritFlags = [Security.AccessControl.InheritanceFlags]::ContainerInherit -bor
                [Security.AccessControl.InheritanceFlags]::ObjectInherit
            foreach ($objOwner in $arrTrustedOwner) {
                $objAccessControl.AddAccessRule([Security.AccessControl.FileSystemAccessRule]::new(
                    $objOwner, [Security.AccessControl.FileSystemRights]::FullControl, $objInheritFlags,
                    [Security.AccessControl.PropagationFlags]::None, [Security.AccessControl.AccessControlType]::Allow))
            }
            $arrSecurityDescriptor = $objAccessControl.GetSecurityDescriptorBinaryForm()
            $objWindowsOwnedHandle = $objWindowsLeaseType::CreateOwnedDirectory(
                $objParentHandle, [IO.Path]::GetFileName($strOwnedRoot), $arrSecurityDescriptor)
            $objObservedAccess = Get-Acl -LiteralPath $strOwnedRoot -ErrorAction Stop
            $objActualOwner = $objObservedAccess.GetOwner([Security.Principal.SecurityIdentifier])
            $arrObservedRule = @($objObservedAccess.GetAccessRules($true, $true, [Security.Principal.SecurityIdentifier]))
            $setObservedOwner = [Collections.Generic.HashSet[Security.Principal.SecurityIdentifier]]::new()
            foreach ($objRule in $arrObservedRule) {
                if ($objRule.IsInherited -or $objRule.AccessControlType -ne [Security.AccessControl.AccessControlType]::Allow -or
                    $objRule.FileSystemRights -ne [Security.AccessControl.FileSystemRights]::FullControl -or
                    $objRule.InheritanceFlags -ne $objInheritFlags -or
                    $objRule.PropagationFlags -ne [Security.AccessControl.PropagationFlags]::None -or
                    -not $setObservedOwner.Add($objRule.IdentityReference)) {
                    throw 'The protected fixture directory has an unexpected Windows access rule.'
                }
            }
            if (-not $objObservedAccess.AreAccessRulesProtected -or -not $objCurrentUser.Equals($objActualOwner) -or
                -not $setObservedOwner.SetEquals([Security.Principal.SecurityIdentifier[]]$arrTrustedOwner)) {
                throw 'The protected fixture directory does not have the expected protected Windows access.'
            }
        } else {
            Assert-StagedSelfTestUnixDirectory -ErrorAction Stop -DirectoryPath $strTemporaryRoot
            $objUnixOwnedDirectory = New-ExactTemporaryFixtureDirectory -ErrorAction Stop -Path $strOwnedRoot -Confirm:$false -WhatIf:$false
            Assert-StagedSelfTestUnixDirectory -ErrorAction Stop -DirectoryPath $objUnixOwnedDirectory.FullName -OwnedDirectory
        }
        return [pscustomobject]@{
            Path = $strOwnedRoot
            ParentLease = $objWindowsParentLease
            OwnedHandle = $objWindowsOwnedHandle
            NativeType = $objWindowsLeaseType
            UnixDirectory = $objUnixOwnedDirectory
        }
    } catch {
        $objAcquisitionFailure = $_
        $objIncompleteDirectory = [pscustomobject]@{
            Path = $strOwnedRoot
            ParentLease = $objWindowsParentLease
            OwnedHandle = $objWindowsOwnedHandle
            NativeType = $objWindowsLeaseType
            UnixDirectory = $objUnixOwnedDirectory
        }
        $arrAcquisitionCleanupFailures = @(Close-ProtectedAgentTestDirectory -Directory $objIncompleteDirectory)
        if ($arrAcquisitionCleanupFailures.Count -gt 0) {
            Write-AgentInstructionFailureDetail -Failure $objAcquisitionFailure.Exception `
                -Name 'ProtectedDirectoryAcquisitionCleanupFailures' -Value $arrAcquisitionCleanupFailures
        }
        throw
    }
}


function Close-ProtectedAgentTestDirectory {
    # .SYNOPSIS
    # Removes the original empty protected directory and releases its resources.
    #
    # .DESCRIPTION
    # Marks the same held Windows directory for deletion before releasing its
    # handle. On Unix, deletes the owned directory. Attempts to release all
    # acquired resources even when deletion fails. Emits handled removal and
    # release exceptions as objects so the caller can preserve its primary failure.
    # Consumes the supplied
    # ownership resources without replacing their properties. Only the first
    # call for a given ownership record is supported.
    #
    # .PARAMETER Directory
    # An ownership record from New-ProtectedAgentTestDirectory. The caller
    # must remove any owned contents first and must not retry a closed lease.
    #
    # .EXAMPLE
    # $objDirectory = New-ProtectedAgentTestDirectory -Role 'IntegrationFixtures'
    # $arrFailures = @(Close-ProtectedAgentTestDirectory -Directory $objDirectory)
    #
    # # A successful close removes the empty directory and returns no failures.
    #
    # .EXAMPLE
    # $arrFailures = @(Close-ProtectedAgentTestDirectory -Directory $null)
    #
    # # No ownership was acquired, so no cleanup is attempted.
    #
    # .EXAMPLE
    # $objBackingStream = [IO.MemoryStream]::new()
    # $objBufferedWriter = [IO.StreamWriter]::new($objBackingStream)
    # $objBufferedWriter.Write('pending')
    # $objBackingStream.Dispose()
    # $objFixtureLease = [pscustomobject]@{
    #     OwnedHandle = $null
    #     UnixDirectory = $null
    #     ParentLease = [pscustomobject]@{ Handles = [IDisposable[]] @($objBufferedWriter) }
    # }
    # $arrFailures = @(Close-ProtectedAgentTestDirectory -Directory $objFixtureLease)
    # $arrFailures[0] -is [System.Exception]
    #
    # # Returns True. The test record owns only the buffered writer. Disposing
    # # it cannot flush to the closed stream, so cleanup returns the exception.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [System.Exception] Each removal or release failure, if any.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Callers use named arguments.
    # Version: 1.0.20270101.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([Exception])]
    param([Parameter(Mandatory)][AllowNull()][pscustomobject] $Directory)

    if ($null -eq $Directory) {
        return
    }
    if ($null -ne $Directory.OwnedHandle) {
        try {
            $objNativeType = $Directory.NativeType
            $objNativeType::DeleteOwnedDirectory($Directory.OwnedHandle)
        } catch {
            Write-Output -InputObject $_.Exception
        } finally {
            Close-AgentInstructionProcessResource -Resource @($Directory.OwnedHandle)
        }
    } elseif ($null -ne $Directory.UnixDirectory) {
        try {
            $Directory.UnixDirectory.Delete()
        } catch {
            Write-Output -InputObject $_.Exception
        }
    }
    if ($null -ne $Directory.ParentLease) {
        Close-AgentInstructionProcessResource -Resource $Directory.ParentLease.Handles
    }
}


function Remove-ProtectedAgentTestFixture {
    # .SYNOPSIS
    # Removes an acquired fixture child and closes its protected container.
    #
    # .DESCRIPTION
    # Refuses linked or unexpected children. Removes the exact ordinary child
    # while the container is retained and then releases the original empty
    # container. A cleanup failure is attached to a primary error when one
    # exists. The call consumes the ownership record. Do not call it again.
    #
    # .PARAMETER Directory
    # The container returned by New-ProtectedAgentTestDirectory.
    #
    # .PARAMETER ChildName
    # The fixed, single-component fixture name within the container.
    #
    # .PARAMETER PrimaryFailure
    # The caller's exception record if the fixture is already failing.
    # Replaces the cleanup details of a previous call with the same key.
    #
    # .EXAMPLE
    # $objDirectory = New-ProtectedAgentTestDirectory -Role 'IntegrationFixtures'
    # [void][IO.Directory]::CreateDirectory([IO.Path]::Combine($objDirectory.Path, 'fixture'))
    # Remove-ProtectedAgentTestFixture -Directory $objDirectory -ChildName 'fixture' -PrimaryFailure $null
    #
    # # Removes the ordinary child and container and returns no output.
    #
    # .EXAMPLE
    # Remove-ProtectedAgentTestFixture -Directory $objDirectory -ChildName 'fixture' -PrimaryFailure $objPrimaryError
    #
    # # Records any cleanup failure on the existing primary error without replacing it.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. Unhandled cleanup failure throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false, SupportsShouldProcess = $true, ConfirmImpact = 'Low')]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][pscustomobject] $Directory,
        [Parameter(Mandatory)][ValidatePattern('\A[a-z][a-z0-9-]{0,63}\z')][string] $ChildName,
        [Parameter(Mandatory)][AllowNull()][System.Management.Automation.ErrorRecord] $PrimaryFailure
    )

    if (-not $PSCmdlet.ShouldProcess('owned test fixture container', 'Remove the private fixture and release ownership')) {
        throw 'The protected test fixture removal was declined.'
    }
    $listCleanupFailures = [Collections.Generic.List[Exception]]::new()
    try {
        $strChild = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path ([IO.Path]::Combine($Directory.Path, $ChildName))
        $objAttributes = try {
            [IO.File]::GetAttributes($strChild)
        } catch [IO.FileNotFoundException], [IO.DirectoryNotFoundException] {
            $null
        }
        if ($null -ne $objAttributes) {
            if (($objAttributes -band [IO.FileAttributes]::Directory) -eq 0 -or
                ($objAttributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
                throw 'The protected fixture has an unexpected child type.'
            }
            $arrObservedChild = @(Get-RepositoryPathComponentObservation -ErrorAction Stop -RepositoryRootPath $Directory.Path `
                    -Components @($ChildName) -DisplayName 'Protected fixture cleanup')
            if ($arrObservedChild.Count -ne 1 -or $arrObservedChild[0].Item -isnot [IO.DirectoryInfo]) {
                throw 'The protected fixture cleanup child does not have its exact ordinary identity.'
            }
            Remove-Item -LiteralPath $strChild -Recurse -Force -Confirm:$false -WhatIf:$false -ErrorAction Stop
        }
    } catch {
        $listCleanupFailures.Add($_.Exception)
    } finally {
        $listCleanupFailures.AddRange([Exception[]]@(Close-ProtectedAgentTestDirectory -Directory $Directory))
    }
    if ($listCleanupFailures.Count -gt 0) {
        $objCleanupError = [AggregateException]::new('Could not remove the protected Git fixture.', $listCleanupFailures.ToArray())
        if ($null -eq $PrimaryFailure) {
            throw $objCleanupError
        }
        Write-AgentInstructionFailureDetail -Failure $PrimaryFailure.Exception `
            -Name 'FixtureRootCleanupFailure' -Value $objCleanupError
    }
}


function Invoke-ProtectedAgentTestScript {
    # .SYNOPSIS
    # Runs exact validator test bytes as a native PowerShell script.
    #
    # .DESCRIPTION
    # Installs the selected role under its fixed basename inside an exclusive
    # temporary directory and verifies exact bytes before native child scope.
    # Windows holds ordinary directory handles,
    # applies protected access at creation, and deletes the acquired directory
    # through its original handle. The file's read lease spans verification and launch.
    # Unix checks trusted directory ancestry and owner-only launch permissions.
    # The exact location is preflighted before the script runs. Cleanup
    # failure does not replace a primary error.
    #
    # .PARAMETER ScriptBytes
    # Strict UTF-8 bytes for the admitted staged companion or runtime fixture.
    #
    # .PARAMETER Role
    # StagedCompanion (the default) selects Test-AgentInstructions.SelfTest.ps1.
    # RuntimeCache selects runtime-child.ps1.
    #
    # .PARAMETER Arguments
    # Named child arguments, which can include the shared runtime context.
    #
    # .EXAMPLE
    # $arrExampleBytes = [Text.UTF8Encoding]::new($false).GetBytes(
    #     'param([string] $Name) "Verified $Name"')
    # Invoke-ProtectedAgentTestScript -ScriptBytes $arrExampleBytes -Role 'RuntimeCache' `
    #     -Arguments @{ Name = 'reader' }
    #
    # # Emits Verified reader from the native child script.
    #
    # .EXAMPLE
    # Invoke-ProtectedAgentTestScript -ScriptBytes $arrRuntimeBytes -Role 'RuntimeCache' -Arguments $hashtableInvalidArguments
    #
    # # A required-parameter binding failure propagates after temporary cleanup.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # Zero or more [object] results emitted by the child script, in order.
    # Installation, invocation, or cleanup can throw. A later failure does
    # not retract any output the child already emitted.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([object])]
    param(
        [Parameter(Mandatory)][ValidateCount(1, 1048576)][byte[]] $ScriptBytes,
        [Parameter(Mandatory)][hashtable] $Arguments,
        [Parameter()][ValidateSet('StagedCompanion', 'RuntimeCache', IgnoreCase = $false)]
        [string] $Role = 'StagedCompanion'
    )

    $strScriptName = if ([string]::Equals($Role, 'RuntimeCache', [StringComparison]::Ordinal)) {
        'runtime-child.ps1'
    } else {
        'Test-AgentInstructions.SelfTest.ps1'
    }
    $objOwnedDirectory = $null
    $objVerifiedRead = $null
    $objPrimaryFailure = $null
    $strScriptPath = $null
    $boolScriptCreated = $false
    try {
        Write-Verbose 'Checking the access boundary for the private validator test script.'
        $objOwnedDirectory = New-ProtectedAgentTestDirectory -ErrorAction Stop -Role 'StagedCompanion'
        $strScriptPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($objOwnedDirectory.Path, $strScriptName))
        Assert-NewFixtureOutputWriteability -Path $strScriptPath -ErrorAction Stop
        Write-Verbose 'Installing the exact validator test script after output preflight.'
        $objWriteStream = [IO.FileStream]::new($strScriptPath, [IO.FileMode]::CreateNew,
            [IO.FileAccess]::Write, [IO.FileShare]::None)
        $boolScriptCreated = $true
        $objInstallFailure = $null
        try {
            $objWriteStream.Write($ScriptBytes, 0, $ScriptBytes.Length)
        } catch {
            $objInstallFailure = $_
            throw
        } finally {
            try {
                $objWriteStream.Dispose()
            } catch {
                if ($null -eq $objInstallFailure) {
                    throw
                }
                Write-AgentInstructionFailureDetail -Failure $objInstallFailure.Exception `
                    -Name 'ValidatorTestInstallCloseFailure' -Value $_.Exception
            }
        }
        $arrObservations = @(Get-RepositoryPathComponentObservation -ErrorAction Stop -RepositoryRootPath $objOwnedDirectory.Path `
                -Components @($strScriptName) -DisplayName 'Private validator test script')
        if ($arrObservations.Count -ne 1 -or $arrObservations[0].Item -isnot [IO.FileInfo] -or
            $arrObservations[0].Item.Length -ne $ScriptBytes.Length) {
            throw 'The installed validator test script is not the expected regular file.'
        }
        if ($IsWindows) {
            $objVerifiedRead = [IO.FileStream]::new(
                $strScriptPath, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::Read)
        }
        $arrInstalledBytes = [IO.File]::ReadAllBytes($strScriptPath)
        if (-not [Collections.StructuralComparisons]::StructuralEqualityComparer.Equals(
                $arrInstalledBytes, $ScriptBytes)) {
            throw 'The installed validator test script does not match the admitted bytes.'
        }
        & $strScriptPath @Arguments
    } catch {
        $objPrimaryFailure = $_
        throw
    } finally {
        $listCleanupFailures = [Collections.Generic.List[Exception]]::new()
        $listCleanupFailures.AddRange([Exception[]]@(Close-AgentInstructionProcessResource -Resource @($objVerifiedRead)))
        if ($boolScriptCreated) {
            try {
                [IO.File]::Delete($strScriptPath)
            } catch {
                $listCleanupFailures.Add($_.Exception)
            }
        }
        $listCleanupFailures.AddRange([Exception[]]@(Close-ProtectedAgentTestDirectory -Directory $objOwnedDirectory))
        if ($listCleanupFailures.Count -gt 0) {
            if ($null -eq $objPrimaryFailure) {
                throw [AggregateException]::new('Could not remove the validator test script copy.',
                    $listCleanupFailures.ToArray())
            }
            Write-AgentInstructionFailureDetail -Failure $objPrimaryFailure.Exception `
                -Name 'ValidatorTestScriptCleanupFailures' -Value $listCleanupFailures.ToArray()
        }
    }
}


function Assert-MarkdownParserTransportCleanup {
    # .SYNOPSIS
    # Confirms that bounded parser attempts return and clean up correctly.
    #
    # .DESCRIPTION
    # Exercises completed and failed parser transports, retry, and TOML syntax status.
    # A recorded positive parser process ID that is absent from the process
    # lookup, or identifies an exited process, passes the cleanup check.
    #
    # .EXAMPLE
    # Assert-MarkdownParserTransportCleanup
    #
    # # Runs with no arguments and produces no output when all parser checks pass.
    # # The helper throws for unexpected parser results or incorrect cleanup.
    #
    # .EXAMPLE
    # Assert-MarkdownParserTransportCleanup -Verbose
    # # Reports fixture preparation and transport checks. Successful checks
    # # produce no pipeline output.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. An absent or exited parser process counts as completed cleanup.
    # An unexpected result, running process, or other cleanup failure throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. This helper has no parameters.
    # Version: 1.1.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param()

    Write-Verbose 'Preparing the parser transport and retry fixtures.'
    $objReceiptDirectory = New-ProtectedAgentTestDirectory -Role 'IntegrationFixtures'
    $strPidPath = $null
    $boolOwnReceipt = $false
    $objPrimaryFailure = $null
    try {
        $strPidPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($objReceiptDirectory.Path, 'pids.txt'))
        $objWriteProbe = [IO.File]::Open($strPidPath, [IO.FileMode]::CreateNew,
            [IO.FileAccess]::Write, [IO.FileShare]::None)
        $boolOwnReceipt = $true
        try {
            $objWriteProbe.WriteByte(0)
        } catch {
            $objPrimaryFailure = $_
            throw
        } finally {
            try {
                $objWriteProbe.Dispose()
            } catch {
                if ($null -eq $objPrimaryFailure) {
                    throw
                }
                Write-AgentInstructionFailureDetail -Failure $objPrimaryFailure.Exception -Name 'ParserTransportPidProbeDisposeFailure' `
                    -Value $_.Exception
            }
        }
        [IO.File]::Delete($strPidPath)
        $boolOwnReceipt = $false
        $objReceipt = [IO.File]::Open($strPidPath, [IO.FileMode]::CreateNew,
            [IO.FileAccess]::Write, [IO.FileShare]::None)
        $boolOwnReceipt = $true
        $objReceipt.Dispose()
        $objNode = Get-NodeApplicationContext -ErrorAction Stop
        if ($null -eq $objNode) {
            throw 'The parser transport fixture requires a verified Node.js application.'
        }
        $objStartInfo = [Diagnostics.ProcessStartInfo]::new($objNode.Path)
        [void]$objStartInfo.Environment.Remove('NODE_OPTIONS')
        [void]$objStartInfo.Environment.Remove('NODE_PATH')
        $objStartInfo.UseShellExecute = $false
        $objStartInfo.CreateNoWindow = $true
        $objStartInfo.RedirectStandardInput = $true
        $objStartInfo.RedirectStandardOutput = $true
        $objStartInfo.RedirectStandardError = $true
        $objStartInfo.StandardInputEncoding = [Text.UTF8Encoding]::new($false)
        $objStartInfo.StandardOutputEncoding = [Text.UTF8Encoding]::new($false)
        $objStartInfo.StandardErrorEncoding = [Text.UTF8Encoding]::new($false)
        foreach ($strArgument in @(
                '-e',
                'const fs = require("node:fs"); fs.appendFileSync(process.argv[1], process.pid + "\n", "utf8"); setTimeout(() => process.exit(23), 100);',
                $strPidPath
            )) {
            $objStartInfo.ArgumentList.Add($strArgument)
        }

        if ($IsWindows -or $IsLinux) {
            $strSentinel = 'governed-content-must-not-appear-in-transport-evidence'
            $objTimer = [Diagnostics.Stopwatch]::StartNew()
            try {
                [void](Invoke-MarkdownParserProcess -ErrorAction Stop `
                        -StartInfo $objStartInfo `
                        -Content ($strSentinel + ('x' * 1048576)))
                throw "Self-test 'premature parser input close' was accepted."
            } catch [IO.IOException] {
                if (-not $_.Exception.Message.Contains(
                        'input closed prematurely after 2 attempts',
                        [StringComparison]::Ordinal
                    ) -or
                    ([regex]::Matches(
                            $_.Exception.Message,
                            'premature-input-close, exit=23, stderr=empty'
                        )).Count -ne 2 -or
                    $_.Exception.Message.Contains(
                        $strSentinel,
                        [StringComparison]::Ordinal
                    )) {
                    throw (
                        "Self-test 'premature parser input close' changed classification: " +
                            $_.Exception.Message
                    )
                }
            } finally {
                $objTimer.Stop()
            }
            if ($objTimer.ElapsedMilliseconds -ge 5000) {
                throw "Self-test 'premature parser input close' exceeded its cleanup deadline."
            }

            $arrParserPids = @(
                [IO.File]::ReadAllLines($strPidPath) |
                    ForEach-Object -ErrorAction Stop {
                        [int]$_
                    }
            )
            if ($arrParserPids.Count -ne 2) {
                throw "Self-test 'premature parser input close' changed attempt count."
            }
            foreach ($intParserPid in $arrParserPids) {
                if ($intParserPid -le 0) {
                    throw 'The parser cleanup fixture requires a positive process ID.'
                }
                try {
                    $objParserProcess = [Diagnostics.Process]::GetProcessById($intParserPid)
                } catch [ArgumentException] {
                    Write-Debug 'The parser process recorded by the cleanup fixture no longer exists.'
                    continue
                }
                try {
                    if (-not $objParserProcess.HasExited) {
                        throw "Self-test 'premature parser input close' left a child running."
                    }
                } finally {
                    $objParserProcess.Dispose()
                }
            }
            $objPython = Get-Python312CommandContext -ErrorAction Stop
            if ($null -eq $objPython) {
                throw 'The input-close fixture requires the trusted Python 3.12 application.'
            }
            # The Windows Python launcher may keep its own redirected handles
            # open while waiting. Run the resolved interpreter for this fixture.
            $objPythonIdentityInfo = [Diagnostics.ProcessStartInfo]::new($objPython.Path)
            $objPythonIdentityInfo.UseShellExecute = $false
            $objPythonIdentityInfo.CreateNoWindow = $true
            $objPythonIdentityInfo.RedirectStandardError = $true
            $objPythonIdentityInfo.RedirectStandardOutput = $true
            foreach ($strArgument in @($objPython.Arguments) + @('-I', '-S', '-c',
                    'import sys;sys.stdout.buffer.write(sys.executable.encode("utf-8"))')) {
                $objPythonIdentityInfo.ArgumentList.Add($strArgument)
            }
            $objPythonIdentityProcess = [Diagnostics.Process]::new()
            $objPythonIdentityProcess.StartInfo = $objPythonIdentityInfo
            $objPythonIdentity = Read-BoundedProcessData -ErrorAction Stop -Process $objPythonIdentityProcess -MaximumBytes 4096 `
                -TimeoutMilliseconds 5000 -DisplayName 'Python fixture interpreter' -RejectStandardError
            $strDelayApplication = ConvertFrom-StrictUtf8Data -ErrorAction Stop -Bytes $objPythonIdentity.Bytes `
                -DisplayName 'Python fixture interpreter'
            if ($objPythonIdentity.ExitCode -ne 0 -or -not [IO.Path]::IsPathFullyQualified($strDelayApplication)) {
                throw 'The input-close fixture did not resolve a Python interpreter.'
            }
            $strResolvedDelayApplication = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path $strDelayApplication
            if (-not [IO.File]::Exists($strResolvedDelayApplication)) {
                throw 'The resolved input-close fixture interpreter does not exist.'
            }
            $objDelayStartInfo = [Diagnostics.ProcessStartInfo]::new($strResolvedDelayApplication)
            $objDelayStartInfo.UseShellExecute = $false
            $objDelayStartInfo.CreateNoWindow = $true
            $objDelayStartInfo.RedirectStandardInput = $true
            $objDelayStartInfo.RedirectStandardError = $true
            $objDelayStartInfo.RedirectStandardOutput = $true
            foreach ($strArgument in @('-I', '-S', '-c', 'import os, time; os.close(0); time.sleep(14)')) {
                $objDelayStartInfo.ArgumentList.Add($strArgument)
            }
            try {
                [void](Invoke-MarkdownParserProcess -ErrorAction Stop -StartInfo $objDelayStartInfo -Content ('x' * 1048576))
                throw 'A parser with a closed input pipe and delayed exit was accepted.'
            } catch [IO.IOException] {
                if (([regex]::Matches($_.Exception.Message, 'premature-input-close')).Count -ne 2) {
                    throw 'Verified input close did not retain its two bounded retry outcomes.'
                }
            }
        }

        Write-Verbose 'Checking bounded identity and transport results.'
        $arrIdentityCases = @(
            @{ Program = 'process.stdout.write("ready")'; Failure = '' },
            @{ Program = 'process.stderr.write("diagnostic");process.stdout.write("ready")'; Failure = 'unexpected error output' },
            @{ Program = 'process.stdout.write("ready");setTimeout(()=>process.stderr.write("diagnostic"),150);setTimeout(()=>{},7000)'; Failure = 'unexpected error output' },
            @{ Program = 'process.stdout.write("ready");setTimeout(()=>{},7000)'; Failure = 'timed out' },
            @{ Program = 'process.stdout.write("x".repeat(17));setTimeout(()=>{},7000)'; Failure = 'must not exceed 16 bytes' }
        )
        foreach ($objIdentityCase in $arrIdentityCases) {
            $objStartInfo.ArgumentList.Clear()
            $objStartInfo.ArgumentList.Add('-e')
            $objStartInfo.ArgumentList.Add($objIdentityCase.Program)
            $objIdentityProcess = [Diagnostics.Process]::new()
            $objIdentityProcess.StartInfo = $objStartInfo
            $intIdentityAllowance = if ([string]::Equals(
                    $objIdentityCase.Failure, 'timed out', [StringComparison]::Ordinal)) {
                5100
            } else {
                2600
            }
            $objIdentityFailure = $null
            $objIdentity = $null
            $objProbeClock = [Diagnostics.Stopwatch]::StartNew()
            try {
                $objIdentity = Read-BoundedProcessData -ErrorAction Stop -Process $objIdentityProcess -MaximumBytes 16 `
                    -TimeoutMilliseconds 2600 -DisplayName 'Identity test' -RejectStandardError
            } catch {
                $objIdentityFailure = $_.Exception
            } finally {
                $objProbeClock.Stop()
            }
            if ([string]::IsNullOrEmpty($objIdentityCase.Failure)) {
                if ($null -ne $objIdentityFailure -or $null -eq $objIdentity -or $objIdentity.ExitCode -ne 0 -or
                    $null -eq $objIdentity.Bytes -or $objIdentity.Bytes.Length -eq 0 -or
                    $objIdentity.Bytes -isnot [byte[]] -or
                    -not [string]::Equals([Text.Encoding]::ASCII.GetString($objIdentity.Bytes),
                        'ready', [StringComparison]::Ordinal)) {
                    throw 'The bounded identity probe changed a complete quiet result.'
                }
            } elseif ($null -eq $objIdentityFailure -or $null -ne $objIdentity -or
                -not $objIdentityFailure.Message.Contains($objIdentityCase.Failure, [StringComparison]::Ordinal) -or
                $objProbeClock.ElapsedMilliseconds -ge $intIdentityAllowance) {
                throw 'The identity probe lost its failure classification, precedence or time limit.'
            }
        }

        $arrTransportCases = @(
            @{
                Program = 'process.stdin.resume();process.stdin.on("end",()=>process.stdout.write(Buffer.from([0x22,0xff,0x22])))'
                Content = ''
                Limit = 5000
                Malformed = $true
            },
            @{
                Program = 'process.stdin.pipe(process.stdout)'
                Content = 'readback'
                Limit = 5000
                ExitCode = 0
                Output = 'readback'
                ErrorPresent = $false
            },
            @{
                Program = 'process.stdin.resume();process.stdin.on("end",()=>{process.stderr.write("probe".repeat(16384));process.exitCode=78;})'
                Content = 'version fixture'
                Limit = 5000
                ExitCode = 78
                Output = ''
                ErrorPresent = $true
            },
            @{
                Program = 'process.stdin.resume();process.stdin.on("end",()=>process.stdout.write("x".repeat(4096)))'
                Content = ''
                Limit = 5000
                ExitCode = 0
                Output = 'x' * 4096
                ErrorPresent = $false
            },
            @{
                Program = 'process.stdin.resume();process.stdout.write("x".repeat(4097));setTimeout(()=>{},6500);'
                Content = 'ordinary content'
                Limit = 5000
                TooLarge = $true
            },
            @{
                Program = 'setTimeout(()=>{},5000)'
                Content = 'x' * 1048576
                Limit = 500
            },
            @{
                Program = 'process.stdin.resume();process.stdin.on("end",()=>{process.stdout.write("partial");setTimeout(()=>{},5000);})'
                Content = 'ordinary data'
                Limit = 500
            }
        )
        foreach ($objTransportCase in $arrTransportCases) {
            $objStartInfo.ArgumentList.Clear()
            $objStartInfo.ArgumentList.Add('-e')
            $objStartInfo.ArgumentList.Add($objTransportCase.Program)
            $objTime = [Diagnostics.Stopwatch]::StartNew()
            $objAttempt = Invoke-BoundedParserAttempt -ErrorAction Stop -StartInfo $objStartInfo `
                -Content $objTransportCase.Content -TimeoutMilliseconds $objTransportCase.Limit -MaximumOutputBytes 4096
            $objTime.Stop()
            if ($null -ne $objAttempt.CleanupFailure -or
                $objTime.ElapsedMilliseconds -gt ($objTransportCase.Limit + 2500)) {
                throw 'The parser transport did not clean up within the test allowance.'
            }
            if ($objTransportCase.ContainsKey('Malformed')) {
                if (-not $objAttempt.MalformedOutput -or $objAttempt.TimedOut -or
                    $objAttempt.Failure -isnot [IO.InvalidDataException] -or $null -ne $objAttempt.Output) {
                    throw 'The parser transport did not reject invalid UTF-8 as malformed data.'
                }
                try {
                    [void](Invoke-MarkdownParserProcess -ErrorAction Stop -StartInfo $objStartInfo -Content '')
                    throw 'The Markdown caller accepted invalid UTF-8.'
                } catch [IO.InvalidDataException] {
                    if (-not [string]::Equals($_.Exception.Message,
                            'The locked Markdown parser returned invalid context data.',
                            [StringComparison]::Ordinal)) {
                        throw
                    }
                }
            } elseif ($objTransportCase.ContainsKey('TooLarge')) {
                if (-not $objAttempt.OutputTooLarge -or $objAttempt.TimedOut -or
                    $null -ne $objAttempt.Output -or $objTime.ElapsedMilliseconds -ge $objTransportCase.Limit) {
                    throw 'The parser transport did not reject oversize before its deadline.'
                }
            } elseif ($objTransportCase.ContainsKey('ExitCode')) {
                if ($objAttempt.TimedOut -or $objAttempt.OutputTooLarge -or $null -ne $objAttempt.Failure -or
                    $null -ne $objAttempt.InputFailure -or
                    $objAttempt.ExitCode -ne $objTransportCase.ExitCode -or
                    $objAttempt.StandardErrorPresent -ne $objTransportCase.ErrorPresent -or
                    -not [string]::Equals(
                        $objAttempt.Output, $objTransportCase.Output, [StringComparison]::Ordinal)) {
                    throw 'The parser transport changed a completed result.'
                }
            } elseif (-not $objAttempt.TimedOut -or $null -ne $objAttempt.Output) {
                throw 'The parser transport returned a partial result on timeout.'
            }
        }


        Write-Verbose 'Checking parser output at and above its limits.'
        foreach ($intMaximum in @(4096, 16777216)) {
            foreach ($intOffset in @(-1, 0, 1)) {
                $objStartInfo.ArgumentList.Clear()
                $objStartInfo.ArgumentList.Add('-e')
                $objStartInfo.ArgumentList.Add(
                    'process.stdin.resume();process.stdin.on("end",()=>{process.stdout.write("x".repeat(Number(process.argv[1])));});')
                $objStartInfo.ArgumentList.Add([string]($intMaximum + $intOffset))
                $objCapResult = Invoke-BoundedParserAttempt -ErrorAction Stop -StartInfo $objStartInfo `
                    -Content '' -MaximumOutputBytes $intMaximum -TimeoutMilliseconds 5000
                if ($intOffset -gt 0) {
                    if (-not $objCapResult.OutputTooLarge -or $objCapResult.TimedOut -or
                        $null -ne $objCapResult.Output -or $null -ne $objCapResult.CleanupFailure) {
                        throw 'The format cap did not reject its own one-over result.'
                    }
                } elseif ($objCapResult.OutputTooLarge -or $null -ne $objCapResult.Failure -or
                    $null -ne $objCapResult.CleanupFailure -or
                    $null -ne $objCapResult.InputFailure -or
                    $null -eq $objCapResult.Output -or
                    $objCapResult.Output.Length -ne ($intMaximum + $intOffset)) {
                    throw 'The format cap did not return the complete allowed output.'
                }
            }
        }
        if (Test-ParserInputClosed -ErrorAction Stop -Failure ([IO.IOException]::new('Unrelated input write failure.'))) {
            throw 'An unrelated input error was classified as a closed pipe.'
        }

        $objMalformedToml = Get-TomlParseContext -ErrorAction Stop -Content '['
        if (-not [string]::Equals(
                $objMalformedToml.Failure,
                'The project configuration must contain valid TOML.',
                [StringComparison]::Ordinal)) {
            throw 'The trusted TOML parser did not identify a known syntax error.'
        }
    } catch {
        $objPrimaryFailure = $_
        throw
    } finally {
        $listReceiptCleanupFailures = [Collections.Generic.List[Exception]]::new()
        try {
            if ($boolOwnReceipt) {
                [IO.File]::Delete($strPidPath)
            }
        } catch {
            $listReceiptCleanupFailures.Add($_.Exception)
        } finally {
            $listReceiptCleanupFailures.AddRange([Exception[]]@(Close-ProtectedAgentTestDirectory -Directory $objReceiptDirectory))
        }
        if ($listReceiptCleanupFailures.Count -gt 0) {
            $objCleanupError = [AggregateException]::new('Could not remove the protected parser receipt.', $listReceiptCleanupFailures.ToArray())
            if ($null -eq $objPrimaryFailure) {
                throw $objCleanupError
            }
            Write-AgentInstructionFailureDetail -Failure $objPrimaryFailure.Exception -Name 'ParserTransportPidCleanupFailure' `
                -Value $objCleanupError
        }
    }
}

function Test-Python312Application {
    # .SYNOPSIS
    # Tests one isolated Python application for the exact supported version.
    #
    # .DESCRIPTION
    # Uses the bounded process reader and returns false on unavailable, noisy,
    # oversized, timed-out or incompatible applications.
    # A caller can also stop execution on the Debug message for a caught exception.
    #
    # .PARAMETER Path
    # The application path to probe.
    #
    # .PARAMETER PrefixArgument
    # Launcher arguments that precede the isolated probe.
    #
    # .EXAMPLE
    # Test-Python312Application -Path '/usr/bin/python3.12'
    #
    # # On a system with Python 3.12 installed at this path, returns $true.
    #
    # .EXAMPLE
    # Test-Python312Application -Path '/usr/bin/python3.11'
    #
    # # On a system with Python 3.11 installed at this path, returns $false.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [bool] True when the probe confirms Python 3.12; otherwise false.
    # When a caught exception is reported to Debug, a caller preference that
    # stops on that message can interrupt the function before it returns.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)][string] $Path,
        [Parameter()][string[]] $PrefixArgument = @()
    )
    $objStartInfo = [Diagnostics.ProcessStartInfo]::new($Path)
    $objStartInfo.UseShellExecute = $false
    $objStartInfo.CreateNoWindow = $true
    $objStartInfo.RedirectStandardOutput = $true
    $objStartInfo.RedirectStandardError = $true
    foreach ($strArgument in @($PrefixArgument) + @('-I', '-S', '-c',
            'import sys;sys.stdout.write("3.12" if sys.version_info[:2]==(3,12) else "")')) {
        $objStartInfo.ArgumentList.Add($strArgument)
    }
    $objProcess = [Diagnostics.Process]::new()
    $objProcess.StartInfo = $objStartInfo
    try {
        $objResult = Read-BoundedProcessData -Process $objProcess -MaximumBytes 4 `
            -TimeoutMilliseconds 5000 -DisplayName 'Python 3.12 prerequisite probe' `
            -RejectStandardError -ErrorAction Stop
        return $objResult.ExitCode -eq 0 -and
            [string]::Equals([Text.Encoding]::UTF8.GetString($objResult.Bytes), '3.12', [StringComparison]::Ordinal)
    } catch {
        Write-Debug 'The Python application did not complete the isolated version probe.'
        return $false
    }
}

function Get-Python312CommandContext {
    # .SYNOPSIS
    # Resolves and caches an exact Python 3.12 application.
    #
    # .DESCRIPTION
    # Tries the Windows launcher and supported PATH names in order. Rejects
    # aliases and functions. Fixture resolvers bypass the live cache.
    # Operational probe failures allow the next supported application.
    #
    # .PARAMETER RuntimeContext
    # Caller-owned PythonCommandContext and PythonResolutionKey cache entries.
    # A matching live hit reuses the same result. A successful live lookup for
    # another key replaces both entries. Failed or injected lookups leave them unchanged.
    #
    # .PARAMETER CommandResolver
    # Optional private fixture resolver for application command records.
    #
    # .PARAMETER VersionProbe
    # Optional private fixture predicate for an application and prefix arguments.
    #
    # .PARAMETER WindowsPlatform
    # Includes the Windows launcher before the supported PATH names.
    #
    # .PARAMETER PathNames
    # The supported Python application names in resolution order.
    #
    # .EXAMPLE
    # Get-Python312CommandContext
    #
    # # With Python 3.12 on PATH, returns Path and the associated Arguments.
    #
    # .EXAMPLE
    # $scriptBlockNoApplication = { param([string] $Name) [void]$Name; return $null }
    # $null -eq (Get-Python312CommandContext -CommandResolver $scriptBlockNoApplication)
    #
    # # Outputs $true because the injected resolver returns no applications.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [pscustomobject] Path ([string]) and Arguments ([string[]]) for the
    # verified application. Returns $null when no candidate qualifies.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261229.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param(
        [Parameter()][ValidateNotNull()][hashtable] $RuntimeContext = $hashtableRuntimeContext,
        [Parameter()][AllowNull()][scriptblock] $CommandResolver,
        [Parameter()][AllowNull()][scriptblock] $VersionProbe,
        [Parameter()][bool] $WindowsPlatform = $RuntimeContext.WindowsPlatform,
        [Parameter()][string[]] $PathNames = $RuntimeContext.PythonPathNames
    )
    $boolLiveResolution = $null -eq $CommandResolver -and $null -eq $VersionProbe
    $strResolutionKey = [string]$WindowsPlatform + ':' + ($PathNames -join '|')
    if ($boolLiveResolution -and $null -ne $RuntimeContext.PythonCommandContext -and
        [string]::Equals(
            $RuntimeContext.PythonResolutionKey, $strResolutionKey, [StringComparison]::Ordinal)) {
        return $RuntimeContext.PythonCommandContext
    }
    if ($null -eq $CommandResolver) {
        $CommandResolver = {
            param([string] $Name)
            Get-Command -Name $Name -CommandType Application -All -ErrorAction SilentlyContinue
        }
    }
    if ($null -eq $VersionProbe) {
        $VersionProbe = {
            param([string] $Path, [string[]] $PrefixArgument)
            Test-Python312Application -ErrorAction Stop -Path $Path -PrefixArgument $PrefixArgument
        }
    }
    $arrCommandNames = @(
        if ($WindowsPlatform) {
            'py'
        }
        $PathNames
    )
    $setApplications = [Collections.Generic.HashSet[string]]::new($(if ($IsWindows) {
            [StringComparer]::OrdinalIgnoreCase
        } else {
            [StringComparer]::Ordinal
        }))
    foreach ($strName in $arrCommandNames) {
        $arrPrefixArguments = [string[]]@()
        if ([string]::Equals($strName, 'py', [StringComparison]::Ordinal)) {
            $arrPrefixArguments = [string[]]@('-3.12')
        }
        foreach ($objCommand in @(& $CommandResolver $strName)) {
            if ($null -eq $objCommand -or
                $null -eq $objCommand.PSObject.Properties['CommandType'] -or
                -not [string]::Equals([string]$objCommand.CommandType, 'Application', [StringComparison]::Ordinal) -or
                $null -eq $objCommand.PSObject.Properties['Path'] -or
                -not [IO.Path]::IsPathFullyQualified([string]$objCommand.Path)) {
                continue
            }
            $strApplicationPath = [IO.Path]::GetFullPath([string]$objCommand.Path)
            if (-not $setApplications.Add($strApplicationPath + '|' + ($arrPrefixArguments -join '|'))) {
                continue
            }
            try {
                if (-not (& $VersionProbe $strApplicationPath $arrPrefixArguments)) {
                    continue
                }
            } catch {
                Write-Debug 'The Python version predicate failed; try the next application.'
                continue
            }
            $objContext = [pscustomobject]@{
                Path = $strApplicationPath
                Arguments = $arrPrefixArguments
            }
            if ($boolLiveResolution) {
                $RuntimeContext.PythonCommandContext = $objContext
                $RuntimeContext.PythonResolutionKey = $strResolutionKey
            }
            return $objContext
        }
    }
    return $null
}

function Invoke-NodeRuntimeProbe {
    # .SYNOPSIS
    # Reads bounded identity data from one Node application.
    #
    # .DESCRIPTION
    # Removes preload environment variables and runs a fixed identity program.
    # Returns null on native, timeout, output-size or stderr failure.
    # A caller can also stop execution on the Debug message for a caught exception.
    #
    # .PARAMETER Path
    # The application path to probe.
    #
    # .EXAMPLE
    # Invoke-NodeRuntimeProbe -Path '/usr/bin/node'
    #
    # # On a working Node installation, the fixed program prints JSON with execPath and nodeVersion.
    #
    # .EXAMPLE
    # Invoke-NodeRuntimeProbe -Path $strSilentProbeFixturePath
    #
    # # A trusted fixture that exits with code 0 and writes nothing returns an empty string.
    #
    # .EXAMPLE
    # $strMissingNodePath = [IO.Path]::Combine(
    #     [IO.Path]::GetTempPath(), 'absent-node-' + [Guid]::NewGuid().ToString('N') + '.exe'
    # )
    # $null -eq (Invoke-NodeRuntimeProbe -Path $strMissingNodePath)
    #
    # # With no executable at that path, outputs $true because the probe returns $null.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] Strict UTF-8 output of up to 4096 bytes from a successful run.
    # A successful run with no standard output returns an empty string.
    # Get-NodeApplicationContext checks the JSON and its required fields.
    # Returns $null on probe failure, including nonzero exit, stderr output,
    # excess output, timeout, malformed UTF-8, or a recognized byte-order mark.
    # When a caught exception is reported to Debug, a caller preference that
    # stops on that message can interrupt the function before it returns.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param([Parameter(Mandatory)][string] $Path)
    $objStartInfo = [Diagnostics.ProcessStartInfo]::new($Path)
    $objStartInfo.UseShellExecute = $false
    $objStartInfo.CreateNoWindow = $true
    $objStartInfo.RedirectStandardOutput = $true
    $objStartInfo.RedirectStandardError = $true
    [void]$objStartInfo.Environment.Remove('NODE_OPTIONS')
    [void]$objStartInfo.Environment.Remove('NODE_PATH')
    $objStartInfo.ArgumentList.Add('-p')
    $objStartInfo.ArgumentList.Add(
        'JSON.stringify({execPath:process.execPath,nodeVersion:process.versions.node})')
    $objProcess = [Diagnostics.Process]::new()
    $objProcess.StartInfo = $objStartInfo
    try {
        $objResult = Read-BoundedProcessData -Process $objProcess -MaximumBytes 4096 `
            -TimeoutMilliseconds 10000 -DisplayName 'Node application identity probe' `
            -RejectStandardError -ErrorAction Stop
        if ($objResult.ExitCode -ne 0) {
            return $null
        }
        return ConvertFrom-StrictUtf8Data -Bytes $objResult.Bytes -DisplayName 'Node identity' -ErrorAction Stop
    } catch {
        Write-Debug 'The Node application did not return a bounded identity.'
        return $null
    }
}

function Get-NodeApplicationContext {
    # .SYNOPSIS
    # Resolves and caches the direct supported Node application.
    #
    # .DESCRIPTION
    # Probes application candidates and validates their reported absolute
    # executable path and Node 22-or-later version with the strict JSON decoder.
    # Invalid or unavailable candidates fall through. The default direct
    # resolver treats CommandNotFoundException as a silent miss. Other direct
    # resolution failures reach the candidate catch, which reports the type
    # to Debug before moving to the next candidate. Initial PATH enumeration
    # is outside that catch. Private fixture hooks do not cache.
    #
    # .PARAMETER RuntimeContext
    # Caller-owned NodeApplicationContext cache entry. A live hit reuses it.
    # On a live miss, a successful lookup stores the result. Failed or injected
    # lookups leave the entry unchanged.
    #
    # .PARAMETER CommandResolver
    # Optional private resolver for PATH application candidates.
    #
    # .PARAMETER RuntimeProbe
    # Optional private probe that returns the candidate's JSON identity text.
    #
    # .PARAMETER ApplicationResolver
    # Optional private resolver for the reported direct application path.
    #
    # .EXAMPLE
    # Get-NodeApplicationContext
    #
    # # Returns the verified direct application path and version, or null.
    #
    # .EXAMPLE
    # $objNode = Get-NodeApplicationContext
    # $objNode.Path
    #
    # # Returns the verified executable path when Node is installed.
    #
    # .EXAMPLE
    # $objNode = Get-NodeApplicationContext -CommandResolver { param([string] $Name) }
    # $null -eq $objNode
    #
    # # Returns true from the comparison because the fixture supplies no candidates.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [pscustomobject] Path and Version for the application, or null if unavailable.
    # An initial PATH resolver failure can propagate. A caller preference
    # that stops on Debug can terminate the lookup.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param(
        [Parameter()][ValidateNotNull()][hashtable] $RuntimeContext = $hashtableRuntimeContext,
        [Parameter()][AllowNull()][scriptblock] $CommandResolver,
        [Parameter()][AllowNull()][scriptblock] $RuntimeProbe,
        [Parameter()][AllowNull()][scriptblock] $ApplicationResolver
    )
    $boolLiveResolution = $null -eq $CommandResolver -and $null -eq $RuntimeProbe -and
        $null -eq $ApplicationResolver
    if ($boolLiveResolution -and $null -ne $RuntimeContext.NodeApplicationContext) {
        return $RuntimeContext.NodeApplicationContext
    }
    $boolDefaultCommandResolver = $null -eq $CommandResolver
    if ($boolDefaultCommandResolver) {
        $CommandResolver = {
            param([string] $Name)
            Get-Command -Name $Name -CommandType Application -All -ErrorAction SilentlyContinue
        }
    }
    if ($null -eq $RuntimeProbe) {
        $RuntimeProbe = {
            param([string] $Path)

            Invoke-NodeRuntimeProbe -ErrorAction Stop -Path $Path
        }
    }
    if ($null -eq $ApplicationResolver) {
        if ($boolDefaultCommandResolver) {
            $ApplicationResolver = {
                param([string] $Name)

                try {
                    Get-Command -Name $Name -CommandType Application -All -ErrorAction Stop
                } catch [System.Management.Automation.CommandNotFoundException] {
                    return
                }
            }
        } else {
            $ApplicationResolver = $CommandResolver
        }
    }
    foreach ($objCandidate in @(& $CommandResolver 'node')) {
        if ($null -eq $objCandidate -or
            $null -eq $objCandidate.PSObject.Properties['CommandType'] -or
            -not [string]::Equals([string]$objCandidate.CommandType, 'Application', [StringComparison]::Ordinal) -or
            $null -eq $objCandidate.PSObject.Properties['Path'] -or
            -not [IO.Path]::IsPathFullyQualified([string]$objCandidate.Path)) {
            continue
        }
        try {
            $strIdentity = & $RuntimeProbe ([string]$objCandidate.Path)
            if ($strIdentity -isnot [string]) {
                continue
            }
            $objIdentity = ConvertFrom-ParserJsonContext -Content $strIdentity -MaximumBytes 4096 -ErrorAction Stop
            if ($null -eq $objIdentity) {
                continue
            }
            $objPathProperty = $objIdentity.PSObject.Properties['execPath']
            $objVersionProperty = $objIdentity.PSObject.Properties['nodeVersion']
            if ($null -eq $objPathProperty -or $null -eq $objVersionProperty -or
                -not [string]::Equals($objPathProperty.Name, 'execPath', [StringComparison]::Ordinal) -or
                -not [string]::Equals($objVersionProperty.Name, 'nodeVersion', [StringComparison]::Ordinal) -or
                $objIdentity.execPath -isnot [string] -or
                $objIdentity.nodeVersion -isnot [string] -or
                -not [IO.Path]::IsPathFullyQualified($objIdentity.execPath)) {
                continue
            }
            $objVersion = [regex]::Match($objIdentity.nodeVersion, '\A(?<Major>[0-9]+)\.[0-9]+\.[0-9]+\z')
            $intMajorVersion = 0
            if (-not $objVersion.Success -or
                -not [int]::TryParse($objVersion.Groups['Major'].Value, [ref]$intMajorVersion) -or
                $intMajorVersion -lt 22) {
                continue
            }
            $strDirectPath = [IO.Path]::GetFullPath($objIdentity.execPath)
            $objComparison = if ($IsWindows) {
                [StringComparison]::OrdinalIgnoreCase
            } else {
                [StringComparison]::Ordinal
            }
            foreach ($objApplication in @(& $ApplicationResolver $strDirectPath)) {
                if ($null -eq $objApplication -or
                    $null -eq $objApplication.PSObject.Properties['CommandType'] -or
                    -not [string]::Equals([string]$objApplication.CommandType, 'Application', [StringComparison]::Ordinal) -or
                    $null -eq $objApplication.PSObject.Properties['Path'] -or
                    -not [IO.Path]::IsPathFullyQualified([string]$objApplication.Path) -or
                    -not [string]::Equals([IO.Path]::GetFullPath([string]$objApplication.Path),
                        $strDirectPath, $objComparison)) {
                    continue
                }
                $objContext = [pscustomobject]@{ Path = $strDirectPath; Version = $objIdentity.nodeVersion }
                if ($boolLiveResolution) {
                    $RuntimeContext.NodeApplicationContext = $objContext
                }
                return $objContext
            }
        } catch {
            Write-Debug -Message ('The Node candidate lookup failed ({0}). Trying the next candidate.' -f
                $_.Exception.GetType().Name)
        }
    }
    return $null
}

function Test-ParserInputClosed {
    # .SYNOPSIS
    # Identifies verified closure of a parser input pipe during its write.
    #
    # .DESCRIPTION
    # Checks the bounded exception chain from the input write for verified
    # Windows and Linux pipe-closure signatures. Unknown failures stay
    # unclassified. Only the Markdown caller retries a proven closure.
    #
    # .PARAMETER Failure
    # The exception from the asynchronous input write operation.
    #
    # .EXAMPLE
    # $objInputFailure = [IO.IOException]::new('Broken pipe.', [int]0x8007006D)
    # Test-ParserInputClosed -Failure $objInputFailure
    #
    # # On Windows, returns $true for this broken-pipe signature.
    #
    # .EXAMPLE
    # Test-ParserInputClosed -Failure ([IO.IOException]::new('Unrelated write failure.'))
    #
    # # Returns $false because the exception has no recognized pipe-closure signature.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [bool] True for a verified pipe-closure signature. False when the error
    # does not establish that the input pipe closed.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261229.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([bool])]
    param([Parameter(Mandatory)][Exception] $Failure)

    $objCause = $Failure
    for ($intDepth = 0; $intDepth -lt 16 -and $null -ne $objCause; $intDepth++) {
        if ($IsWindows -and $objCause -is [IO.IOException] -and
            $objCause.HResult -eq [int]0x8007006D) {
            # Windows ERROR_BROKEN_PIPE.
            return $true
        }
        if ($IsLinux -and $objCause -is [Net.Sockets.SocketException] -and
            $objCause.SocketErrorCode -eq [Net.Sockets.SocketError]::Shutdown -and
            $objCause.NativeErrorCode -eq 32) {
            # Linux EPIPE in the redirected pipe's asynchronous write.
            return $true
        }
        $objCause = $objCause.InnerException
    }
    return $false
}


function Invoke-BoundedParserAttempt {
    # .SYNOPSIS
    # Runs one trusted parser or fixture process with bounded redirected I/O.
    #
    # .DESCRIPTION
    # One deadline covers input, exit and both output streams. Cleanup cancels
    # pending I/O. An unfinished child has a separate 1000 ms reap allowance.
    # Stdout uses a cap-plus-one buffer and strict UTF-8. Stderr is drained without retaining
    # its body. No partial output is returned. The caller owns retry and diagnostics.
    # Handled launch, transport, deadline, decoding, input-write, and cleanup
    # errors return an attempt record without rethrowing. Check Failure,
    # InputFailure, and CleanupFailure. Invalid call setup can still throw.
    #
    # .PARAMETER StartInfo
    # The shell-free process configuration with all three streams redirected.
    #
    # .PARAMETER Content
    # The text sent to the process as UTF-8 without a byte order mark.
    #
    # .PARAMETER InputBytes
    # The admitted bytes sent directly to the process, including an empty array.
    # Supply either Content or InputBytes.
    #
    # .PARAMETER MaximumOutputBytes
    # The format-specific stdout byte cap. One extra byte identifies an
    # oversized result before any output is decoded.
    #
    # .PARAMETER TimeoutMilliseconds
    # The shared input, output and exit budget before cleanup.
    #
    # .EXAMPLE
    # Invoke-BoundedParserAttempt -StartInfo $objStartInfo -Content $strText -MaximumOutputBytes 4096
    #
    # # With StartInfo configured for a quiet child that writes 'ready' and exits 0,
    # # Output is 'ready', ExitCode is 0, and StandardErrorPresent is false.
    #
    # .EXAMPLE
    # Invoke-BoundedParserAttempt -StartInfo $objGitStart -InputBytes $arrAdmittedBytes -MaximumOutputBytes 42
    #
    # # For a quiet Git hash child that exits 0, Output is its decoded digest line.
    #
    # .EXAMPLE
    # $objAttempt = Invoke-BoundedParserAttempt -StartInfo $objQuietStart -Content '' -MaximumOutputBytes 4096
    # $objAttempt | Select-Object Output, ExitCode, Failure, StandardErrorPresent
    #
    # # For a child that writes neither stdout nor stderr and exits 0, Output is the
    # # empty string, ExitCode is 0, Failure is null, and StandardErrorPresent is false.
    #
    # .EXAMPLE
    # $objAttempt = Invoke-BoundedParserAttempt -StartInfo $objStartInfo -Content '' -MaximumOutputBytes 1
    # $objAttempt | Select-Object OutputTooLarge, Failure, Output
    # # With StartInfo configured for a quiet child that writes 'ready', this returns
    # # an attempt with OutputTooLarge true, an InvalidDataException in Failure, and null Output.
    #
    # .EXAMPLE
    # $objAttempt = Invoke-BoundedParserAttempt -StartInfo $objMalformedStart -Content '' -MaximumOutputBytes 4096
    # $objAttempt | Select-Object MalformedOutput, Failure, Output, ExitCode
    # # For a child that exits 0 after writing invalid UTF-8 within the cap, MalformedOutput
    # # is true, Failure is an InvalidDataException, Output is null, and ExitCode is 0.
    #
    # .EXAMPLE
    # $objAttempt = Invoke-BoundedParserAttempt -StartInfo $objSlowStart -Content '' -TimeoutMilliseconds 250 -MaximumOutputBytes 4096
    # $objAttempt | Select-Object TimedOut, Failure, Output, ExitCode
    # # For a child that has not completed before the deadline, TimedOut is true,
    # # Failure is a TimeoutException, and Output is null. ExitCode is null until
    # # an exit status can be observed, including during cleanup.
    #
    # .EXAMPLE
    # $objAttempt = Invoke-BoundedParserAttempt -StartInfo $objClosedInputStart -InputBytes $arrInputBytes -MaximumOutputBytes 4096
    # $objAttempt | Select-Object InputClosed, InputFailure, Failure, Output
    # # If this fixture closes stdin while a write is pending and the write reports
    # # a recognized closure, InputClosed is true, InputFailure contains the write
    # # exception, and Output is null. Failure remains null if no separate error occurs.
    #
    # .EXAMPLE
    # $objAttempt = Invoke-BoundedParserAttempt -StartInfo $objStartInfo -InputBytes $arrInputBytes -MaximumOutputBytes 4096
    # $objAttempt | Select-Object InputClosed, InputFailure, Failure, Output
    #
    # # If the input write reports an error that does not establish pipe closure,
    # # InputClosed is false, InputFailure contains the write exception, and Output
    # # is null. Failure remains null if no separate error occurs.
    #
    # .EXAMPLE
    # $objAttempt = Invoke-BoundedParserAttempt -StartInfo $objStartInfo -Content '' -MaximumOutputBytes 4096
    # $objAttempt | Select-Object CleanupFailure, Failure, Output, ExitCode
    # # If the child writes 'ready' and exits 0 but disposing a resource fails,
    # # CleanupFailure is an AggregateException, Failure is null, Output is 'ready',
    # # and ExitCode is 0. A cleanup error can also accompany a primary error.
    #
    # .EXAMPLE
    # $objAttempt = Invoke-BoundedParserAttempt -StartInfo $objStatusStart -Content '' -MaximumOutputBytes 4096
    # $objAttempt | Select-Object ExitCode, Failure, Output, StandardErrorPresent
    # # For a child that writes its result 'rejected' to stdout, writes a diagnostic
    # # to stderr, and exits 3, ExitCode is 3, Failure is null, Output is 'rejected',
    # # and StandardErrorPresent is true. The child defines the meaning of status 3.
    #
    # .EXAMPLE
    # $objAttempt = Invoke-BoundedParserAttempt -StartInfo $objUnavailableStart -Content '' -MaximumOutputBytes 4096
    # $objAttempt | Select-Object Failure, Output, ExitCode, StandardErrorPresent
    # # If the application cannot be launched, Failure contains the launch exception
    # # and Output, ExitCode, and StandardErrorPresent are null.
    #
    # .EXAMPLE
    # $objAttempt = Invoke-BoundedParserAttempt -StartInfo $objStartInfo -Content '' -MaximumOutputBytes 4096
    # $objAttempt | Select-Object Failure, Output, ExitCode, StandardErrorPresent
    # # If a redirected stdout read fails before decoding completes, Failure is the
    # # read exception and Output is null. ExitCode and StandardErrorPresent reflect
    # # what the attempt observed, or remain null where unknown.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [pscustomobject] One attempt result. Handled failures return this record.
    # Output ([string] or null) is complete strict UTF-8 stdout, possibly empty.
    # It is null if decoding did not complete, sending input failed, or the
    # attempt reached its deadline before admitting complete output.
    # ExitCode ([int] or null) is the observed child exit code. It can be present
    # even on failure. A nonzero exit alone does not populate Failure.
    # StandardErrorPresent ([bool] or null) records whether stderr had a byte.
    # Null means it was not determined. The result never contains stderr text.
    # Failure ([Exception] or null) records a handled launch, transport, deadline,
    # or decoding error. InputFailure ([Exception] or null) independently records
    # a failed input write. CleanupFailure ([AggregateException] or null) records
    # cancellation, reap, or resource cleanup errors. It can coexist with output,
    # an exit code, or another failure.
    # InputClosed, OutputTooLarge, MalformedOutput, and TimedOut ([bool]) indicate
    # recognized input closure, stdout beyond the byte cap, invalid UTF-8, and a
    # timed-out attempt, respectively. They are false when their condition was not observed.
    # Invalid parameters, invalid stream configuration, or unexpected errors
    # outside the protected attempt can throw.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.1.20261228.0
    [CmdletBinding(PositionalBinding = $false, DefaultParameterSetName = 'Text')]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)]
        [Diagnostics.ProcessStartInfo] $StartInfo,

        [Parameter(Mandatory, ParameterSetName = 'Text')]
        [AllowEmptyString()]
        [string] $Content,

        [Parameter(Mandatory, ParameterSetName = 'Bytes')]
        [AllowEmptyCollection()]
        [ValidateNotNull()]
        [byte[]] $InputBytes,

        [Parameter(Mandatory)]
        [ValidateRange(1, 16777216)]
        [int] $MaximumOutputBytes,

        [Parameter()]
        [ValidateRange(1, 10000)]
        [int] $TimeoutMilliseconds = 10000
    )

    if ($StartInfo.UseShellExecute -or
        -not $StartInfo.RedirectStandardInput -or
        -not $StartInfo.RedirectStandardOutput -or
        -not $StartInfo.RedirectStandardError) {
        throw 'The parser requires shell-free redirected process streams.'
    }

    Write-Verbose 'Starting a bounded parser attempt.'
    $objResult = [pscustomobject]@{
        Output = $null
        ExitCode = $null
        StandardErrorPresent = $null
        Failure = $null
        InputFailure = $null
        InputClosed = $false
        OutputTooLarge = $false
        MalformedOutput = $false
        CleanupFailure = $null
        TimedOut = $false
    }
    $objProcess = [Diagnostics.Process]::new()
    $objProcess.StartInfo = $StartInfo
    $objCancellationTokenSource = [Threading.CancellationTokenSource]::new()
    $objInputStream = $null
    $objErrorStream = $null
    $objOutputReader = $null
    $objErrorReader = $null
    $listCleanupFailures = [Collections.Generic.List[Exception]]::new()
    $objInputTask = $null
    $objOutputTask = $null
    $objErrorFirstTask = $null
    $objErrorDrainTask = $null
    $arrOutputBytes = [byte[]]::new($MaximumOutputBytes + 1)
    $boolStarted = $false
    $intOutputLength = 0
    $objClock = [Diagnostics.Stopwatch]::StartNew()
    try {
        $boolStarted = $objProcess.Start()
        if (-not $boolStarted) {
            throw [InvalidOperationException]::new('The parser process could not start.')
        }
        $objCancellationToken = $objCancellationTokenSource.Token
        $objOutputReader = $objProcess.StandardOutput
        $objOutputStream = $objOutputReader.BaseStream
        $objOutputTask = $objOutputStream.ReadAsync($arrOutputBytes, 0, $arrOutputBytes.Length, $objCancellationToken)
        $objErrorReader = $objProcess.StandardError
        $objErrorStream = $objErrorReader.BaseStream
        $objErrorFirstTask = $objErrorStream.ReadAsync([byte[]]::new(1), 0, 1, $objCancellationToken)
        $objInputStream = $objProcess.StandardInput.BaseStream
        if ($PSCmdlet.ParameterSetName -ceq 'Text') {
            $arrInputBytes = [Text.Encoding]::UTF8.GetBytes($Content)
        } else {
            $arrInputBytes = $InputBytes
        }
        try {
            $objInputTask = $objInputStream.WriteAsync($arrInputBytes, 0, $arrInputBytes.Length, $objCancellationToken)
        } catch {
            $objResult.InputFailure = $_.Exception
            $objResult.InputClosed = Test-ParserInputClosed -Failure $_.Exception
            $listCleanupFailures.AddRange([Exception[]] @(Close-AgentInstructionProcessResource -Resource @($objInputStream)))
            $objInputStream = $null
        }

        while ($true) {
            if ($null -ne $objOutputTask -and $objOutputTask.IsCompleted) {
                $intReadBytes = $objOutputTask.GetAwaiter().GetResult()
                $intOutputLength += $intReadBytes
                if ($intOutputLength -gt $MaximumOutputBytes) {
                    $objResult.OutputTooLarge = $true
                    throw [IO.InvalidDataException]::new(
                        "Parser output must not exceed $MaximumOutputBytes bytes.")
                }
                $objOutputTask = if ($intReadBytes -eq 0) {
                    $null
                } else {
                    $objOutputStream.ReadAsync(
                        $arrOutputBytes, $intOutputLength, $arrOutputBytes.Length - $intOutputLength, $objCancellationToken)
                }
            }
            if ($null -ne $objErrorFirstTask -and $objErrorFirstTask.IsCompleted) {
                $objResult.StandardErrorPresent = $objErrorFirstTask.GetAwaiter().GetResult() -gt 0
                $objErrorFirstTask = $null
                if ($objResult.StandardErrorPresent) {
                    $objErrorDrainTask = $objErrorStream.CopyToAsync([IO.Stream]::Null, 8192, $objCancellationToken)
                }
            }
            if ($null -ne $objInputTask -and $objInputTask.IsCompleted) {
                try {
                    [void]$objInputTask.GetAwaiter().GetResult()
                } catch {
                    $objResult.InputFailure = $_.Exception
                    $objResult.InputClosed = Test-ParserInputClosed -Failure $_.Exception
                }
                $objInputTask = $null
                $listCleanupFailures.AddRange([Exception[]] @(Close-AgentInstructionProcessResource -Resource @($objInputStream)))
                $objInputStream = $null
            }
            if ($null -ne $objErrorDrainTask -and $objErrorDrainTask.IsCompleted) {
                [void]$objErrorDrainTask.GetAwaiter().GetResult()
                $objErrorDrainTask = $null
            }

            $arrPendingTasks = [Threading.Tasks.Task[]]@(
                foreach ($objTask in @($objOutputTask, $objErrorFirstTask,
                        $objInputTask, $objErrorDrainTask)) {
                    if ($null -ne $objTask) {
                        $objTask
                    }
                }
            )
            if ($arrPendingTasks.Count -eq 0) {
                break
            }
            $intRemaining = [Math]::Max(0, $TimeoutMilliseconds - [int]$objClock.ElapsedMilliseconds)
            if ([Threading.Tasks.Task]::WaitAny($arrPendingTasks, $intRemaining) -lt 0) {
                if ($null -ne $objOutputTask -and $objOutputTask.IsCompletedSuccessfully -and
                    $objOutputTask.Result + $intOutputLength -gt $MaximumOutputBytes) {
                    $objResult.OutputTooLarge = $true
                    throw [IO.InvalidDataException]::new(
                        "Parser output must not exceed $MaximumOutputBytes bytes.")
                }
                throw [TimeoutException]::new('The parser attempt exhausted its time budget.')
            }
        }
        $intRemaining = [Math]::Max(0, $TimeoutMilliseconds - [int]$objClock.ElapsedMilliseconds)
        if (-not $objProcess.WaitForExit($intRemaining)) {
            throw [TimeoutException]::new('The parser attempt exhausted its time budget.')
        }
        $objResult.ExitCode = $objProcess.ExitCode
        if ($null -eq $objResult.InputFailure) {
            try {
                $strOutput = [Text.UTF8Encoding]::new($false, $true).GetString(
                    $arrOutputBytes, 0, $intOutputLength)
            } catch [Text.DecoderFallbackException] {
                $objResult.MalformedOutput = $true
                throw [IO.InvalidDataException]::new('The parser returned invalid UTF-8.', $_.Exception)
            }
            if ($objClock.Elapsed -ge [TimeSpan]::FromMilliseconds($TimeoutMilliseconds)) {
                throw [TimeoutException]::new('The parser attempt exhausted its time budget.')
            }
            $objResult.Output = $strOutput
        }
    } catch [TimeoutException] {
        $objResult.TimedOut = $true
        $objResult.Failure = $_.Exception
    } catch {
        $objResult.Failure = $_.Exception
    } finally {
        try {
            $objCancellationTokenSource.Cancel()
        } catch {
            $listCleanupFailures.Add($_.Exception)
        }
        try {
            if ($boolStarted -and -not $objProcess.HasExited) {
                try {
                    $objProcess.Kill($true)
                } catch [InvalidOperationException] {
                    if (-not $objProcess.HasExited) {
                        throw
                    }
                }
                if (-not $objProcess.WaitForExit(1000)) {
                    throw [TimeoutException]::new('The parser process could not be reaped.')
                }
            }
            if ($boolStarted -and $objProcess.HasExited) {
                $objResult.ExitCode = $objProcess.ExitCode
            }
            if ($null -ne $objErrorFirstTask -and $objErrorFirstTask.IsCompletedSuccessfully) {
                $objResult.StandardErrorPresent = $objErrorFirstTask.Result -gt 0
            }
        } catch {
            $listCleanupFailures.Add($_.Exception)
        } finally {
            $listCleanupFailures.AddRange([Exception[]] @(Close-AgentInstructionProcessResource -Resource @(
                        $objInputStream, $objOutputReader, $objErrorReader, $objCancellationTokenSource, $objProcess)))
            $objClock.Stop()
        }
        if ($listCleanupFailures.Count -gt 0) {
            $objResult.CleanupFailure = [AggregateException]::new(
                'The parser process cleanup failed.', $listCleanupFailures.ToArray())
        }
    }
    Write-Verbose 'Finished the bounded parser attempt.'
    return $objResult
}


function Get-TomlParseContext {
    # .SYNOPSIS
    # Parses the trusted TOML subset used by the validator.
    #
    # .DESCRIPTION
    # Parses the repository-owned TOML subset without evaluating code. Handled
    # prerequisite, process, TOML, and schema failures return one context object
    # with a nonempty Failure property. Unexpected exceptions outside the handled
    # process and decoder boundaries can still propagate.
    #
    # .PARAMETER Content
    # The trusted input text to parse or transform.
    #
    # .EXAMPLE
    # $objContext = Get-TomlParseContext -Content 'project_doc_max_bytes = 65536'
    # $objContext | Select-Object Failure, CapacityType, CapacityValue
    # # With trusted Python 3.12 available, Failure is empty and CapacityType is 'int'.
    # # CapacityValue is the Int64 value 65536.
    #
    # .EXAMPLE
    # $objContext = Get-TomlParseContext -Content '['
    # $objContext.Failure
    # # With trusted Python 3.12 available, writes this string:
    # # The project configuration must contain valid TOML.
    #
    # .EXAMPLE
    # (Get-TomlParseContext -Content 'project_doc_max_bytes = 65536').Failure
    #
    # # With no verified Python 3.12 application available, Failure contains the
    # # Python 3.12 prerequisite diagnostic for .codex/config.toml.
    #
    # .EXAMPLE
    # (Get-TomlParseContext -Content 'project_doc_max_bytes = 65536').Failure
    #
    # # With a test transport that times out and completes cleanup, Failure is
    # # 'TOML validation must complete within 10 seconds.'
    #
    # .EXAMPLE
    # (Get-TomlParseContext -Content 'project_doc_max_bytes = 65536').Failure
    #
    # # With a test child that exits 23, Failure is
    # # 'The trusted TOML validation process failed unexpectedly.'
    #
    # .EXAMPLE
    # (Get-TomlParseContext -Content 'project_doc_max_bytes = 65536').Failure
    #
    # # With a test child that exits 0 after writing to stderr, Failure is
    # # 'The trusted TOML parser returned unexpected error output.'
    #
    # .EXAMPLE
    # (Get-TomlParseContext -Content 'project_doc_max_bytes = 65536').Failure
    #
    # # When a test child emits 4097 output bytes and cleanup succeeds, Failure is
    # # 'The trusted TOML parser returned oversized typed context.'
    #
    # .EXAMPLE
    # (Get-TomlParseContext -Content 'project_doc_max_bytes = 65536').Failure
    #
    # # With a test child that exits 0 and emits {} with empty stderr, Failure is
    # # 'The trusted TOML parser returned invalid typed context.'
    #
    # .EXAMPLE
    # (Get-TomlParseContext -Content 'project_doc_max_bytes = 65536').Failure
    #
    # # With a test decoder that raises InvalidOperationException, Failure is
    # # 'The trusted TOML context decoder failed unexpectedly.'
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [pscustomobject] One context object with the following properties.
    # Failure ([string]) is empty on success or contains a handled failure
    # diagnostic. Missing or incompatible Python uses the prerequisite
    # diagnostic. TOML syntax failure, timeout, unexpected stderr, excessive
    # or invalid typed output, and unexpected process or decoder failure have
    # distinct diagnostics. On the unexpected process and decoder failure paths,
    # available exception types go to Debug. Use the other fields after success.
    # CapacityPresent ([bool]) indicates presence of project_doc_max_bytes.
    # CapacityType ([string]) gives its parsed type or 'missing'.
    # CapacityFitsInt64 ([bool]) indicates a representable signed integer.
    # CapacityValue ([long]) is that integer, or 0 when it is unavailable.
    # PluginTablePresent ([bool]) indicates a GitHub plugin entry under
    # the plugins table, regardless of that entry's type.
    # PluginEnabledPresent ([bool]) indicates enabled in a GitHub plugin table.
    # PluginTableType and PluginEnabledType ([string]) give their parsed types
    # or 'missing'. PluginEnabledValue ([bool]) is the parsed Boolean or false
    # when the value is unavailable or has another type.
    # FeatureTablePresent ([bool]) indicates a top-level features key,
    # regardless of value type. MultiAgentPresent ([bool]) indicates
    # multi_agent in a features table.
    # FeatureTableType and MultiAgentType ([string]) give their parsed types
    # or 'missing'. MultiAgentValue ([bool]) is the parsed Boolean or false
    # when the value is unavailable or has another type.
    # CapacityIsFirstStatement, PluginHeaderIsSecondStatement, and
    # PluginEnablementIsThirdStatement ([bool]) indicate the respective
    # recognized statement positions.
    # PluginEnabledValueStatementOffset and PluginEnabledValueLength ([int])
    # are the zero-based offset and character length of the recognized
    # enabled value within its statement, or -1 and 0 when unavailable.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.2.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)]
        [string] $Content
    )

    $objContext = [ordered]@{
        Failure = ''
        CapacityPresent = $false
        CapacityType = 'missing'
        CapacityFitsInt64 = $false
        CapacityValue = [int64]0
        PluginTablePresent = $false
        PluginTableType = 'missing'
        PluginEnabledPresent = $false
        PluginEnabledType = 'missing'
        PluginEnabledValue = $false
        FeatureTablePresent = $false
        FeatureTableType = 'missing'
        MultiAgentPresent = $false
        MultiAgentType = 'missing'
        MultiAgentValue = $false
        CapacityIsFirstStatement = $false
        PluginHeaderIsSecondStatement = $false
        PluginEnablementIsThirdStatement = $false
        PluginEnabledValueStatementOffset = -1
        PluginEnabledValueLength = 0
    }

    $objPythonCommand = Get-Python312CommandContext
    if ($null -eq $objPythonCommand) {
        $objContext.Failure = $strPythonPrerequisite
        return [pscustomobject]$objContext
    }
    $strPythonPath = $objPythonCommand.Path

    $strPythonProgram = @'
import json,re,sys
if sys.version_info[:2]!=(3,12):sys.exit(78)
import tomllib
c=sys.stdin.read()
try:
 d=tomllib.loads(c)
except tomllib.TOMLDecodeError:
 sys.exit(65)
l=[];e=[];o=0
for x in c.splitlines(keepends=True):
 t=x[:-2] if x.endswith("\r\n") else x[:-1] if x.endswith("\n") else x;o+=len(x);s=t.lstrip()
 if s and not s.startswith("#"):l.append(t);e.append(o)
def p(n):
 if len(e)<n:return None
 try:return tomllib.loads(c[:e[n-1]])
 except tomllib.TOMLDecodeError:return None
def g(x,k):return x.get(k) if type(x)is dict else None
a=p(1);b=p(2);f=p(3);a1=type(a)is dict and set(a)=={"project_doc_max_bytes"}
bp=g(b,"plugins");bt=g(bp,"github@openai-curated")
h=len(l)>1 and l[1].lstrip().startswith("[") and not l[1].lstrip().startswith("[[")
h=a1 and h and type(b)is dict and set(b)=={"project_doc_max_bytes","plugins"} and type(bp)is dict and set(bp)=={"github@openai-curated"} and bt=={}
fp=g(f,"plugins");ft=g(fp,"github@openai-curated")
v=len(l)>2 and not l[2].lstrip().startswith("[")
v=h and v and type(f)is dict and set(f)=={"project_doc_max_bytes","plugins"} and type(fp)is dict and set(fp)=={"github@openai-curated"} and type(ft)is dict and set(ft)=={"enabled"} and type(ft.get("enabled"))is bool
vo=-1;vl=0
if v:
 q=l[2].find("=");m=re.fullmatch(r"\s*(true|false)\s*(?:#.*)?",l[2][q+1:]) if q>=0 else None
 if m is None:v=False
 else:vo=q+1+m.start(1);vl=len(m.group(1))
cp="project_doc_max_bytes" in d;cv=d.get("project_doc_max_bytes");ps=d.get("plugins");tb=g(ps,"github@openai-curated")
tp=type(ps)is dict and "github@openai-curated" in ps;ep=type(tb)is dict and "enabled" in tb;ev=g(tb,"enabled")
fe=d.get("features");mp=type(fe)is dict and "multi_agent" in fe;ma=g(fe,"multi_agent")
r=dict(a=cp,b=type(cv).__name__ if cp else "missing",c=str(cv) if type(cv)is int else None,d=tp,e=type(tb).__name__ if tp else "missing",f=ep,g=type(ev).__name__ if ep else "missing",h=ev if type(ev)is bool else None,i=a1,j=h,k=v,l=vo,m=vl,n="features" in d,o=type(fe).__name__ if "features" in d else "missing",p=mp,q=type(ma).__name__ if mp else "missing",r=ma if type(ma)is bool else None)
print(json.dumps(r,separators=(",",":"),sort_keys=True))
'@

    $listPythonArguments = [Collections.Generic.List[string]]::new()
    foreach ($strPythonArgument in $objPythonCommand.Arguments) {
        $listPythonArguments.Add($strPythonArgument)
    }
    foreach ($strPythonArgument in @(
            '-I',
            '-S',
            '-c',
            $strPythonProgram
        )) {
        $listPythonArguments.Add($strPythonArgument)
    }

    $objStartInfo = [System.Diagnostics.ProcessStartInfo]::new()
    $objStartInfo.FileName = $strPythonPath
    $objStartInfo.UseShellExecute = $false
    $objStartInfo.CreateNoWindow = $true
    $objStartInfo.RedirectStandardInput = $true
    $objStartInfo.RedirectStandardOutput = $true
    $objStartInfo.RedirectStandardError = $true
    $objStartInfo.StandardInputEncoding = [System.Text.UTF8Encoding]::new($false)
    $objStartInfo.StandardOutputEncoding = [System.Text.UTF8Encoding]::new($false)
    $objStartInfo.StandardErrorEncoding = [System.Text.UTF8Encoding]::new($false)
    foreach ($strPythonArgument in $listPythonArguments) {
        $objStartInfo.ArgumentList.Add($strPythonArgument)
    }

    $objAttempt = Invoke-BoundedParserAttempt -StartInfo $objStartInfo -Content $Content `
        -MaximumOutputBytes 4096
    if ($objAttempt.OutputTooLarge -and $null -eq $objAttempt.CleanupFailure) {
        $objContext.Failure = 'The trusted TOML parser returned oversized typed context.'
        return [pscustomobject]$objContext
    }
    if ($objAttempt.TimedOut -and $null -eq $objAttempt.CleanupFailure) {
        $objContext.Failure = 'TOML validation must complete within 10 seconds.'
        return [pscustomobject]$objContext
    }
    if ($objAttempt.MalformedOutput -and $null -eq $objAttempt.CleanupFailure) {
        $objContext.Failure = 'The trusted TOML parser returned invalid typed context.'
        return [pscustomobject]$objContext
    }
    if ($null -ne $objAttempt.CleanupFailure -or $null -ne $objAttempt.Failure -or
        $null -ne $objAttempt.InputFailure -or $null -eq $objAttempt.ExitCode) {
        foreach ($objProcessFailure in @($objAttempt.CleanupFailure, $objAttempt.Failure, $objAttempt.InputFailure)) {
            if ($null -ne $objProcessFailure) {
                Write-Debug ("TOML validation process exception type: {0}." -f
                    $objProcessFailure.GetType().FullName)
            }
        }
        $objContext.Failure = 'The trusted TOML validation process failed unexpectedly.'
        return [pscustomobject]$objContext
    }
    if ($objAttempt.ExitCode -ne 0) {
        $objContext.Failure = switch ($objAttempt.ExitCode) {
            78 {
                $strPythonPrerequisite
            }
            65 {
                'The project configuration must contain valid TOML.'
            }
            default {
                'The trusted TOML validation process failed unexpectedly.'
            }
        }
        return [pscustomobject]$objContext
    }
    if ($objAttempt.StandardErrorPresent) {
        $objContext.Failure = 'The trusted TOML parser returned unexpected error output.'
        return [pscustomobject]$objContext
    }
    $strParserOutput = $objAttempt.Output

    if ([Text.Encoding]::UTF8.GetByteCount($strParserOutput) -gt 4096) {
        $objContext.Failure = 'The trusted TOML parser returned oversized typed context.'
        return [pscustomobject]$objContext
    }

    try {
        $objParserContext = ConvertFrom-ParserJsonContext `
            -Content $strParserOutput -MaximumBytes 4096 -ErrorAction Stop
    } catch [System.Text.Json.JsonException], [IO.InvalidDataException] {
        Write-Debug ("Rejected TOML decoder data with exception type '{0}'." -f
            $_.Exception.GetType().FullName)
        $objContext.Failure = 'The trusted TOML parser returned invalid typed context.'
        return [pscustomobject]$objContext
    } catch {
        Write-Debug ("TOML decoder failed with exception type '{0}'." -f
            $_.Exception.GetType().FullName)
        $objContext.Failure = 'The trusted TOML context decoder failed unexpectedly.'
        return [pscustomobject]$objContext
    }

    $arrExpectedProperties = @('a', 'b', 'c', 'd', 'e', 'f', 'g',
        'h', 'i', 'j', 'k', 'l', 'm', 'n', 'o', 'p', 'q', 'r')
    $arrActualProperties = @($objParserContext.PSObject.Properties.Name)
    $setExpectedProperties = [Collections.Generic.HashSet[string]]::new(
        [string[]]$arrExpectedProperties, [StringComparer]::Ordinal)
    if ($arrActualProperties.Count -ne $arrExpectedProperties.Count -or
        -not $setExpectedProperties.SetEquals([string[]]$arrActualProperties) -or
        $objParserContext.a -isnot [bool] -or $objParserContext.b -isnot [string] -or
        ($null -ne $objParserContext.c -and $objParserContext.c -isnot [string]) -or
        $objParserContext.d -isnot [bool] -or $objParserContext.e -isnot [string] -or
        $objParserContext.f -isnot [bool] -or $objParserContext.g -isnot [string] -or
        ($null -ne $objParserContext.h -and $objParserContext.h -isnot [bool]) -or
        $objParserContext.i -isnot [bool] -or $objParserContext.j -isnot [bool] -or
        $objParserContext.k -isnot [bool] -or $objParserContext.l -isnot [int64] -or
        $objParserContext.m -isnot [int64] -or $objParserContext.l -lt -1 -or
        $objParserContext.n -isnot [bool] -or $objParserContext.o -isnot [string] -or
        $objParserContext.p -isnot [bool] -or $objParserContext.q -isnot [string] -or
        ($null -ne $objParserContext.r -and $objParserContext.r -isnot [bool]) -or
        $objParserContext.l -gt $Content.Length -or $objParserContext.m -lt 0 -or
        $objParserContext.m -gt 5 -or
        ($objParserContext.k -and ($objParserContext.l -lt 0 -or
                $objParserContext.m -notin @(4, 5))) -or
        (-not $objParserContext.k -and ($objParserContext.l -ne -1 -or
                $objParserContext.m -ne 0))) {
        $objContext.Failure = 'The trusted TOML parser returned invalid typed context.'
        return [pscustomobject]$objContext
    }

    $objContext.CapacityPresent = $objParserContext.a
    $objContext.CapacityType = $objParserContext.b
    if ([string]::Equals(
            $objParserContext.b, 'int',
            [StringComparison]::Ordinal
        ) -and $objParserContext.c -is [string]) {
        $intCapacityValue = [int64]0
        $objContext.CapacityFitsInt64 = [int64]::TryParse(
            $objParserContext.c,
            [System.Globalization.NumberStyles]::AllowLeadingSign,
            [System.Globalization.CultureInfo]::InvariantCulture,
            [ref] $intCapacityValue
        )
        if ($objContext.CapacityFitsInt64) {
            $objContext.CapacityValue = $intCapacityValue
        }
    }
    $objContext.PluginTablePresent = $objParserContext.d
    $objContext.PluginTableType = $objParserContext.e
    $objContext.PluginEnabledPresent = $objParserContext.f
    $objContext.PluginEnabledType = $objParserContext.g
    if ($objParserContext.h -is [bool]) {
        $objContext.PluginEnabledValue = $objParserContext.h
    }
    $objContext.FeatureTablePresent = $objParserContext.n
    $objContext.FeatureTableType = $objParserContext.o
    $objContext.MultiAgentPresent = $objParserContext.p
    $objContext.MultiAgentType = $objParserContext.q
    if ($objParserContext.r -is [bool]) {
        $objContext.MultiAgentValue = $objParserContext.r
    }
    $objContext.CapacityIsFirstStatement = $objParserContext.i
    $objContext.PluginHeaderIsSecondStatement = $objParserContext.j
    $objContext.PluginEnablementIsThirdStatement = $objParserContext.k
    $objContext.PluginEnabledValueStatementOffset = [int]$objParserContext.l
    $objContext.PluginEnabledValueLength = [int]$objParserContext.m

    return [pscustomobject]$objContext
}

function Invoke-MarkdownParserProcess {
    # .SYNOPSIS
    # Runs the locked Markdown parser process with strict bounds.
    #
    # .DESCRIPTION
    # Sends Markdown to the locked parser through redirected streams.
    # Each attempt uses a ten-second completion deadline. If the child is still
    # running during cleanup, a separate reap wait allows up to 1000 ms.
    # Eligible premature input closure permits one retry. Synchronous launch,
    # decoding, and cleanup can add elapsed time beyond these budgets.
    # Successful output is strict UTF-8 and at most 16777216 bytes.
    # The function throws on timeout, invalid output, or process or cleanup failure.
    #
    # .PARAMETER StartInfo
    # The validated process start configuration.
    #
    # .PARAMETER Content
    # The trusted input text to parse or transform.
    #
    # .EXAMPLE
    # $objResult = Invoke-MarkdownParserProcess -StartInfo $objJsonStart -Content '# Title'
    # $objResult | Select-Object Output, AttemptCount
    #
    # # With a trusted fixture child that reads its input, writes '{}' and exits 0,
    # # Output is the string '{}' and AttemptCount is 1.
    #
    # .EXAMPLE
    # $objResult = Invoke-MarkdownParserProcess -StartInfo $objRetryStart -Content $strMarkdown
    # $objResult | Select-Object Output, AttemptCount
    #
    # # If the first child attempt reports a retryable input closure and the second
    # # child writes '{}' and exits 0, Output is the string '{}' and AttemptCount is 2.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [pscustomobject] A success result with Output ([string]), the complete
    # strict UTF-8 stdout, which can be empty, and AttemptCount ([int]), either
    # 1 for first-attempt success or 2 for success after the retry.
    # Throws on a terminal parser or process failure.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 2.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)]
        [Diagnostics.ProcessStartInfo] $StartInfo,

        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string] $Content
    )

    $listAttemptEvidence = [Collections.Generic.List[string]]::new()
    foreach ($intAttempt in 1 .. 2) {
        $objAttempt = Invoke-BoundedParserAttempt -StartInfo $StartInfo -Content $Content `
            -MaximumOutputBytes 16777216
        $strExitClassification = if ($null -eq $objAttempt.ExitCode) {
            'unavailable'
        } else {
            [string]$objAttempt.ExitCode
        }
        $strErrorClassification = if ($null -eq $objAttempt.StandardErrorPresent) {
            'stderr=unavailable'
        } elseif ($objAttempt.StandardErrorPresent) {
            'stderr=present'
        } else {
            'stderr=empty'
        }
        if ($null -ne $objAttempt.CleanupFailure) {
            $objPrimaryFailure = $objAttempt.CleanupFailure
            if ($null -ne $objAttempt.Failure) {
                $objPrimaryFailure = $objAttempt.Failure
            } elseif ($null -ne $objAttempt.InputFailure) {
                $objPrimaryFailure = $objAttempt.InputFailure
            }
            $objTransportFailure = [InvalidOperationException]::new(
                "The locked Markdown parser cleanup failed on attempt $intAttempt " +
                    "(exit=$strExitClassification; $strErrorClassification).",
                $objPrimaryFailure
            )
            if (-not [object]::ReferenceEquals($objPrimaryFailure, $objAttempt.CleanupFailure)) {
                $objTransportFailure.Data['CleanupFailure'] = $objAttempt.CleanupFailure
            }
            if ($null -ne $objAttempt.InputFailure -and
                -not [object]::ReferenceEquals($objPrimaryFailure, $objAttempt.InputFailure) -and
                -not [object]::ReferenceEquals($objAttempt.CleanupFailure, $objAttempt.InputFailure)) {
                $objTransportFailure.Data['InputFailure'] = $objAttempt.InputFailure
            }
            throw $objTransportFailure
        }
        if ($objAttempt.MalformedOutput) {
            throw [IO.InvalidDataException]::new(
                'The locked Markdown parser returned invalid context data.', $objAttempt.Failure)
        }
        $objFailure = if ($null -ne $objAttempt.Failure) {
            $objAttempt.Failure
        } else {
            $objAttempt.InputFailure
        }
        if ($null -ne $objFailure) {
            if ($objAttempt.InputClosed -and ($null -eq $objAttempt.Failure -or $objAttempt.TimedOut)) {
                $listAttemptEvidence.Add(
                    "attempt $intAttempt`: premature-input-close, " +
                        "exit=$strExitClassification, $strErrorClassification"
                )
                if ($intAttempt -lt 2) {
                    continue
                }
                throw [IO.IOException]::new(
                    'The locked Markdown parser input closed prematurely after ' +
                        "2 attempts ($($listAttemptEvidence -join '; ')).",
                    $objAttempt.InputFailure
                )
            }
            if ($objAttempt.TimedOut) {
                throw [TimeoutException]::new(
                    'Markdown block parsing must complete within 10 seconds ' +
                        "(attempt $intAttempt; exit=$strExitClassification; " +
                        "$strErrorClassification).",
                    $objFailure
                )
            }
            throw [InvalidOperationException]::new(
                "The locked Markdown parser failed on attempt $intAttempt " +
                    "(exit=$strExitClassification; $strErrorClassification).",
                $objFailure
            )
        }
        if ($objAttempt.ExitCode -ne 0) {
            throw "The locked Markdown parser rejected a governed document " +
                "(attempt $intAttempt; exit=$strExitClassification; " +
                "$strErrorClassification)."
        }
        return [pscustomobject]@{
            Output = $objAttempt.Output
            AttemptCount = $intAttempt
        }
    }
}

function Get-MarkdownParseReuseSlot {
    # .SYNOPSIS
    # Creates one private document-owned structural reuse slot.
    #
    # .DESCRIPTION
    # Shares only a retained-snapshot counter with sibling document slots.
    # No lookup table or process-wide state is created.
    #
    # .PARAMETER Budget
    # The private invocation-owned counter, or null for a new owner.
    #
    # .EXAMPLE
    # $objSlot = Get-MarkdownParseReuseSlot -Budget $null
    # $objSlot.Budget.Retained
    #
    # # Outputs the new budget's count, 0. The slot's Snapshot is $null.
    #
    # .EXAMPLE
    # $objBudget = [pscustomobject]@{ Retained = 2 }
    # $objSlot = Get-MarkdownParseReuseSlot -Budget $objBudget
    # [object]::ReferenceEquals($objSlot.Budget, $objBudget)
    #
    # # Outputs $true. The supplied budget keeps its count and Snapshot is $null.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [pscustomobject] One slot. Budget ([pscustomobject]) is the supplied budget
    # or a new budget with Retained ([int]) equal to 0. Snapshot is $null.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - Not a public interface. Parameters, return
    # shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261229.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param([Parameter()][AllowNull()][pscustomobject] $Budget)

    if ($null -eq $Budget) {
        $Budget = [pscustomobject]@{ Retained = 0 }
    }
    return [pscustomobject]@{ Budget = $Budget; Snapshot = $null }
}

function Clear-MarkdownParseReuseSlot {
    # .SYNOPSIS
    # Releases a private retained snapshot without changing validation results.
    #
    # .DESCRIPTION
    # Does not change an absent slot, a slot without a Snapshot property, or a
    # slot whose Snapshot is null. Otherwise, it clears Snapshot and decrements
    # the owner's integer Retained count only when that count is greater than zero.
    # Repeated calls after clearing leave the owner unchanged.
    # Only slots created by the private factory are supplied by production callers.
    #
    # .PARAMETER Slot
    # The document-owned slot to clear.
    #
    # .EXAMPLE
    # Clear-MarkdownParseReuseSlot -Slot $objSlot
    #
    # # Output: none. Clears an existing document snapshot.
    #
    # .EXAMPLE
    # Clear-MarkdownParseReuseSlot -Slot $null
    #
    # # Output: none. An absent slot requires no cleanup.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - Not a public interface. Parameters, return
    # shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261224.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param([Parameter()][AllowNull()][object] $Slot)

    if ($null -eq $Slot -or $null -eq $Slot.PSObject.Properties['Snapshot']) {
        return
    }
    if ($null -eq $Slot.Snapshot) {
        return
    }
    $Slot.Snapshot = $null
    if ($null -ne $Slot.PSObject.Properties['Budget'] -and $null -ne $Slot.Budget -and
        $null -ne $Slot.Budget.PSObject.Properties['Retained'] -and
        $Slot.Budget.Retained -is [int] -and $Slot.Budget.Retained -gt 0) {
        $Slot.Budget.Retained--
    }
}

function Copy-MarkdownParseReuseContext {
    # .SYNOPSIS
    # Copies the seven validated structural arrays within fixed retention bounds.
    #
    # .DESCRIPTION
    # Copies every mutable record and nested array. Strings are immutable.
    # Returns null when retention would exceed one MiB of charged UTF-16 payload,
    # 2048 records or 8192 array elements. This is not a content-admission limit.
    #
    # .PARAMETER Context
    # The fully validated structural result; never raw parser output.
    #
    # .PARAMETER ParserText
    # The exact normalized parser input charged to retention.
    #
    # .PARAMETER ParserOutput
    # The exact successful raw parser JSON charged to retention.
    #
    # .EXAMPLE
    # $objCopy = Copy-MarkdownParseReuseContext -Context $objEmptyContext `
    #     -ParserText '' -ParserOutput $strEmptyDocumentJson
    # $objCopy | Select-Object Context, Characters, Records, Elements
    #
    # # For a validated empty document, Context is a new object, Characters
    # # equals $strEmptyDocumentJson.Length, and Records and Elements are 0.
    #
    # .EXAMPLE
    # Copy-MarkdownParseReuseContext -Context $objContext `
    #     -ParserText $strText -ParserOutput $strJson
    #
    # # With a validated over-retention fixture whose $strText and $strJson
    # # exceed 524288 UTF-16 code units in total, the helper returns $null.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [pscustomobject] One record with Context ([pscustomobject]), a new
    # copy of the seven validated structural arrays and their mutable contents.
    # Characters ([long]) counts UTF-16 code units charged for parser input,
    # output and retained strings. Records ([int]) counts retained structural
    # records, including table cells. Elements ([long]) counts structural
    # array elements, including table cells and entries in Code and Links.
    # Returns $null when any retention limit would be exceeded.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - Not a public interface. Parameters, return
    # shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261229.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][pscustomobject] $Context,
        [Parameter(Mandatory)][AllowEmptyString()][string] $ParserText,
        [Parameter(Mandatory)][AllowEmptyString()][string] $ParserOutput
    )

    $longCharacters = [long]$ParserText.Length + [long]$ParserOutput.Length
    if ($longCharacters -gt 524288) {
        return $null
    }
    $longElements = 0L
    $listRecords = [Collections.Generic.List[pscustomobject]]::new()
    foreach ($strArrayName in @('CodeBlockRanges', 'ProseBlocks', 'TableRows',
            'TopLevelBlocks', 'TopLevelListItems', 'Headings', 'LevelTwoHeadings')) {
        $longElements += $Context.$strArrayName.Count
        if ($longElements -gt 8192) {
            return $null
        }
        foreach ($objRecord in $Context.$strArrayName) {
            $listRecords.Add($objRecord)
            if ($listRecords.Count -gt 2048) {
                return $null
            }
            if ($strArrayName -ceq 'TableRows') {
                $longElements += $objRecord.Cells.Count
                if ($longElements -gt 8192) {
                    return $null
                }
                foreach ($objCell in $objRecord.Cells) {
                    $listRecords.Add($objCell)
                    if ($listRecords.Count -gt 2048) {
                        return $null
                    }
                }
            }
        }
    }
    foreach ($objRecord in $listRecords) {
        foreach ($strPropertyName in @('Type', 'Tag', 'Text')) {
            $objProperty = $objRecord.PSObject.Properties[$strPropertyName]
            if ($null -ne $objProperty -and $null -ne $objProperty.Value) {
                $longCharacters += $objProperty.Value.Length
            }
        }
        foreach ($strArrayName in @('Code', 'Links')) {
            $objProperty = $objRecord.PSObject.Properties[$strArrayName]
            if ($null -ne $objProperty) {
                $longElements += $objProperty.Value.Count
                if ($longElements -gt 8192) {
                    return $null
                }
                foreach ($strValue in $objProperty.Value) {
                    $longCharacters += $strValue.Length
                    if ($longCharacters -gt 524288) {
                        return $null
                    }
                }
            }
        }
        if ($longCharacters -gt 524288) {
            return $null
        }
    }

    $objCopy = [pscustomobject]@{
        CodeBlockRanges = [pscustomobject[]]@(
            foreach ($objRecord in $Context.CodeBlockRanges) {
                [pscustomobject]@{ Start = $objRecord.Start; End = $objRecord.End }
            })
        ProseBlocks = [pscustomobject[]]@(
            foreach ($objRecord in $Context.ProseBlocks) {
                [pscustomobject]@{ Start = $objRecord.Start; End = $objRecord.End; Text = $objRecord.Text
                    Code = [string[]]$objRecord.Code.Clone(); Links = [string[]]$objRecord.Links.Clone() }
            })
        TableRows = [pscustomobject[]]@(
            foreach ($objRecord in $Context.TableRows) {
                [pscustomobject]@{ Start = $objRecord.Start; End = $objRecord.End
                    Cells = [pscustomobject[]]@(
                        foreach ($objCell in $objRecord.Cells) {
                            [pscustomobject]@{ Tag = $objCell.Tag; Start = $objCell.Start; End = $objCell.End
                                Text = $objCell.Text; Code = [string[]]$objCell.Code.Clone()
                                Links = [string[]]$objCell.Links.Clone() }
                        }) }
            })
        TopLevelBlocks = [pscustomobject[]]@(
            foreach ($objRecord in $Context.TopLevelBlocks) {
                [pscustomobject]@{ Type = $objRecord.Type; Tag = $objRecord.Tag
                    Start = $objRecord.Start; End = $objRecord.End; Text = $objRecord.Text }
            })
        TopLevelListItems = [pscustomobject[]]@(
            foreach ($objRecord in $Context.TopLevelListItems) {
                [pscustomobject]@{ Start = $objRecord.Start; End = $objRecord.End; Text = $objRecord.Text
                    Code = [string[]]$objRecord.Code.Clone(); Links = [string[]]$objRecord.Links.Clone() }
            })
        Headings = [pscustomobject[]]@(
            foreach ($objRecord in $Context.Headings) {
                [pscustomobject]@{ Tag = $objRecord.Tag; Start = $objRecord.Start
                    End = $objRecord.End; Text = $objRecord.Text }
            })
        LevelTwoHeadings = [pscustomobject[]]@(
            foreach ($objRecord in $Context.LevelTwoHeadings) {
                [pscustomobject]@{ Start = $objRecord.Start; End = $objRecord.End; Text = $objRecord.Text }
            })
    }
    return [pscustomobject]@{ Context = $objCopy; Characters = $longCharacters
        Records = $listRecords.Count; Elements = $longElements }
}


function Get-MarkdownParseContext {
    # .SYNOPSIS
    # Parses Markdown into trusted structural context.
    #
    # .DESCRIPTION
    # Uses the repository-locked markdown-it package to identify code-block ranges,
    # prose blocks with operative code spans and link destinations, top-level
    # blocks, table rows and cells, top-level list items, all top-level headings,
    # and level-two headings.
    # Requires the installed package manifest and CommonJS entry beneath
    # ordinary repository directories. It validates all parser output.
    # The locked parser still runs before an exact-content snapshot can be reused.
    # Missing or malformed outer slots are ignored without changing caller-owned
    # values. An exact complete snapshot hit returns a defensive copy and leaves
    # Retained unchanged. A changed or incomplete snapshot in a valid slot is cleared
    # and decrements a positive Retained count; a successful replacement increments
    # Retained when the owner budget permits. After a parse failure, the parser tries
    # to clear a valid supplied slot before propagating the original error.
    # Cleanup or its Debug diagnostic cannot replace that error.
    #
    # .PARAMETER Content
    # The Markdown text to parse.
    #
    # .PARAMETER LineCount
    # The source line count used to bound parser ranges.
    #
    # .PARAMETER ReuseSlot
    # Optional private document-owned structural interpretation slot.
    #
    # .EXAMPLE
    # Get-MarkdownParseContext -Content $strMarkdown -LineCount $arrLines.Count
    #
    # # Returns validated Markdown block, list-item, and prose context.
    #
    # .EXAMPLE
    # $objContext = Get-MarkdownParseContext -Content 'One operative line.' -LineCount 1
    # $objContext.ProseBlocks[0] | Select-Object Start, End, Text
    #
    # # Returns one prose block with Start 0, End 1, and Text 'One operative line.'.
    #
    # .INPUTS
    # None. You can't pipe objects to this function.
    #
    # .OUTPUTS
    # [pscustomobject] The validated Markdown parse context. Each property is
    # a [pscustomobject[]] that can be empty. CodeBlockRanges contains fenced or
    # indented code ranges. ProseBlocks contains text blocks with code spans and
    # links. TableRows contains rows and their cells. TopLevelBlocks contains
    # parsed top-level block records. TopLevelListItems contains top-level list
    # item records. Headings contains all top-level heading records, and
    # LevelTwoHeadings contains the level-two heading records. The LineCount
    # argument bounds ranges. The context has no LineCount property.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 2.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string] $Content,

        [Parameter(Mandatory)]
        [ValidateRange(1, 2147483647)]
        [int] $LineCount,

        [Parameter()][AllowNull()][object] $ReuseSlot
    )

    if ($null -ne $ReuseSlot -and
        ($null -eq $ReuseSlot.PSObject.Properties['Snapshot'] -or
            $null -eq $ReuseSlot.PSObject.Properties['Budget'] -or
            $null -eq $ReuseSlot.Budget -or
            $null -eq $ReuseSlot.Budget.PSObject.Properties['Retained'] -or
            $ReuseSlot.Budget.Retained -isnot [int] -or
            $ReuseSlot.Budget.Retained -lt 0 -or $ReuseSlot.Budget.Retained -gt 8)) {
        $ReuseSlot = $null
    }
    $scriptblockAssertPropertyNames = {
        param([object] $Record, [string[]] $Names)

        if ($null -ne $Record) {
            foreach ($strName in $Names) {
                $objProperty = $Record.PSObject.Properties[$strName]
                if ($null -ne $objProperty -and
                    -not [string]::Equals($objProperty.Name, $strName, [StringComparison]::Ordinal)) {
                    throw [IO.InvalidDataException]::new(
                        "The locked Markdown parser returned '$($objProperty.Name)' instead of '$strName'.")
                }
            }
        }
    }

    try {
        $strRepositoryRootPath = [IO.Path]::GetDirectoryName(
            [IO.Path]::GetDirectoryName($PSScriptRoot)
        )
        $objNodeCommand = Get-NodeApplicationContext -ErrorAction Stop
        if ($null -eq $objNodeCommand) {
            throw 'A trusted Node.js runtime is required to validate operative Markdown.'
        }

        $strNodeProgram = @(
            'const fs = require("node:fs");'
            'const path = require("node:path");'
            'const root = fs.realpathSync.native(process.cwd());'
            'let packageDir = root;'
            'for (const name of ["node_modules", "markdown-it"]) {'
            '  packageDir = path.join(packageDir, name);'
            '  if (!fs.lstatSync(packageDir).isDirectory()) throw new Error("The locked Markdown package requires ordinary directories.");'
            '}'
            'const manifest = path.join(packageDir, "package.json");'
            'const dist = path.join(packageDir, "dist");'
            'const entry = path.join(dist, "index.cjs.js");'
            'if (!fs.lstatSync(manifest).isFile() || !fs.lstatSync(dist).isDirectory() ||'
            '    !fs.lstatSync(entry).isFile()) throw new Error("The locked Markdown parser is missing ordinary package files.");'
            'const MarkdownIt = require(entry);'
            'const input = fs.readFileSync(0, "utf8");'
            'const tokens = new MarkdownIt({ html: true }).parse(input, {});'
            'const inlineHtmlTagPattern = /^<\s*(\/?)\s*([A-Za-z][A-Za-z0-9:-]*)(?=[\s/>])/;'
            'const voidHtmlTags = new Set(["area", "base", "br", "col", "embed", "hr", "img", "input", "link", "meta", "param", "source", "track", "wbr"]);'
            'const getOperativeInlineContext = (children) => {'
            '  const deletionStack = [];'
            '  const htmlContainerStack = [];'
            '  const output = [];'
            '  const renderedOutput = [];'
            '  const code = [];'
            '  const links = [];'
            '  for (const child of children) {'
            '    if (child.type === "s_open" || child.type === "s_close") {'
            '      const isOpening = child.type === "s_open";'
            '      if (child.tag !== "s" || child.nesting !== (isOpening ? 1 : -1)) throw new Error("Invalid Markdown deletion token.");'
            '      if (isOpening) deletionStack.push("s");'
            '      else if (deletionStack.pop() !== "s") throw new Error("Unbalanced Markdown deletion token.");'
            '      continue;'
            '    }'
            '    if (child.type === "html_inline") {'
            '      const htmlTag = inlineHtmlTagPattern.exec(child.content);'
            '      if (htmlTag) {'
            '        const tagName = htmlTag[2].toLowerCase();'
            '        const isClosing = htmlTag[1] === "/";'
            '        if (voidHtmlTags.has(tagName)) {'
            '          if (isClosing) throw new Error("Invalid closing HTML void tag.");'
            '        } else if (!isClosing) {'
            '          htmlContainerStack.push(tagName);'
            '        } else if (htmlContainerStack.pop() !== tagName) {'
            '          throw new Error("Unbalanced inline HTML container.");'
            '        }'
            '        continue;'
            '      }'
            '    }'
            '    if (deletionStack.length > 0 || htmlContainerStack.length > 0) continue;'
            '    if (child.type === "link_open") {'
            '      const href = child.attrGet("href");'
            '      if (typeof href !== "string") throw new Error("Invalid Markdown link destination.");'
            '      links.push(href);'
            '    }'
            '    if (child.type === "text" || child.type === "text_special") {'
            '      output.push(child.content);'
            '      renderedOutput.push(child.content);'
            '    } else if (child.type === "softbreak" || child.type === "hardbreak") {'
            '      output.push("\n");'
            '      renderedOutput.push("\n");'
            '    } else if (child.type === "code_inline") {'
            '      code.push(child.content);'
            '      renderedOutput.push(child.content);'
            '    }'
            '  }'
            '  if (deletionStack.length > 0) throw new Error("Unclosed deletion container.");'
            '  if (htmlContainerStack.length > 0) throw new Error("Unclosed inline HTML container.");'
            '  return { text: output.join(""), renderedText: renderedOutput.join(""), code, links };'
            '};'
            'const codeBlockRanges = tokens.filter((token) => token.type === "fence" || token.type === "code_block").map((token) => token.map);'
            'const proseBlocks = tokens.filter((token) => token.type === "inline" && Array.isArray(token.map) && Array.isArray(token.children)).map((token) => {'
            '  const context = getOperativeInlineContext(token.children);'
            '  return { range: token.map, text: context.text, code: context.code, links: context.links };'
            '});'
            'const topLevelBlocks = tokens.flatMap((token, index) => {'
            '  if (token.level !== 0 || !Array.isArray(token.map) || (token.nesting !== 0 && token.nesting !== 1)) return [];'
            '  let text = null;'
            '  if (token.type === "heading_open" || token.type === "paragraph_open") {'
            '    const inlineToken = tokens[index + 1];'
            '    if (inlineToken?.type !== "inline" || !Array.isArray(inlineToken.children)) throw new Error("Invalid top-level inline container.");'
            '    text = getOperativeInlineContext(inlineToken.children).text;'
            '  }'
            '  return [{ type: token.type, tag: token.tag, range: token.map, text }];'
            '});'
            'const topLevelListItems = tokens.flatMap((token, index) => {'
            '  if (token.type !== "list_item_open" || token.tag !== "li" || token.level !== 1 || !Array.isArray(token.map)) return [];'
            '  const closeIndex = tokens.findIndex((candidate, candidateIndex) => candidateIndex > index && candidate.type === "list_item_close" && candidate.tag === "li" && candidate.level === 1);'
            '  if (closeIndex < 0) throw new Error("Unclosed top-level list item.");'
            '  const blocks = [];'
            '  for (let paragraphIndex = index + 1; paragraphIndex < closeIndex; paragraphIndex += 1) {'
            '    const paragraphToken = tokens[paragraphIndex];'
            '    if (paragraphToken.type !== "paragraph_open" || paragraphToken.level !== 2) continue;'
            '    if (paragraphToken.tag !== "p" || paragraphToken.nesting !== 1 || !Array.isArray(paragraphToken.map)) throw new Error("Invalid top-level list-item paragraph.");'
            '    const inlineToken = tokens[paragraphIndex + 1];'
            '    const closeToken = tokens[paragraphIndex + 2];'
            '    if (inlineToken?.type !== "inline" || inlineToken.level !== 3 || !Array.isArray(inlineToken.children) || closeToken?.type !== "paragraph_close" || closeToken.tag !== "p" || closeToken.level !== 2 || closeToken.nesting !== -1) throw new Error("Invalid top-level list-item paragraph container.");'
            '    const context = getOperativeInlineContext(inlineToken.children);'
            '    blocks.push({ range: paragraphToken.map, text: context.text, code: context.code, links: context.links });'
            '  }'
            '  return blocks;'
            '});'
            'const headings = tokens.flatMap((token, index) => {'
            '  if (token.type !== "heading_open" || token.level !== 0) return [];'
            '  if (!/^h[1-6]$/.test(token.tag) || token.nesting !== 1 || !Array.isArray(token.map)) throw new Error("Invalid Markdown heading.");'
            '  const inlineToken = tokens[index + 1];'
            '  const closeToken = tokens[index + 2];'
            '  if (inlineToken?.type !== "inline" || !Array.isArray(inlineToken.children) || closeToken?.type !== "heading_close" || closeToken.tag !== token.tag || closeToken.nesting !== -1) throw new Error("Invalid Markdown heading container.");'
            '  return [{ tag: token.tag, range: token.map, text: getOperativeInlineContext(inlineToken.children).text }];'
            '});'
            'const levelTwoHeadings = tokens.flatMap((token, index) => {'
            '  if (token.type !== "heading_open" || token.tag !== "h2" || token.level !== 0) return [];'
            '  const inlineToken = tokens[index + 1];'
            '  return [{ range: token.map, text: inlineToken?.type === "inline" ? inlineToken.content : null }];'
            '});'
            'const tableContainers = new Map();'
            'const tableStack = [];'
            'tokens.forEach((token, index) => {'
            '  if (token.type === "table_open") {'
            '    if (token.tag !== "table" || token.nesting !== 1 || !Array.isArray(token.map)) throw new Error("Invalid Markdown table container.");'
            '    tableStack.push({ level: token.level, index });'
            '  } else if (token.type === "table_close") {'
            '    const table = tableStack.pop();'
            '    if (token.tag !== "table" || token.nesting !== -1 || !table || table.level !== token.level) throw new Error("Unbalanced Markdown table container.");'
            '  } else if (token.type === "tr_open") {'
            '    const table = tableStack[tableStack.length - 1];'
            '    if (!table) throw new Error("Markdown table row has no table container.");'
            '    tableContainers.set(index, table);'
            '  }'
            '});'
            'if (tableStack.length > 0) throw new Error("Unclosed Markdown table container.");'
            'const tableRows = tokens.flatMap((token, index) => {'
            '  if (token.type !== "tr_open" || token.tag !== "tr" || token.nesting !== 1 || !Array.isArray(token.map)) return [];'
            '  const table = tableContainers.get(index);'
            '  if (!table) throw new Error("Markdown table row has no tracked container.");'
            '  if (table.level !== 0) return [];'
            '  const closeIndex = tokens.findIndex((candidate, candidateIndex) => candidateIndex > index && candidate.type === "tr_close" && candidate.tag === "tr" && candidate.nesting === -1 && candidate.level === token.level);'
            '  if (closeIndex < 0) throw new Error("Unclosed Markdown table row.");'
            '  const cells = [];'
            '  for (let cellIndex = index + 1; cellIndex < closeIndex; cellIndex += 1) {'
            '    const cellToken = tokens[cellIndex];'
            '    if (cellToken.type !== "th_open" && cellToken.type !== "td_open") continue;'
            '    if ((cellToken.tag !== "th" && cellToken.tag !== "td") || cellToken.nesting !== 1) throw new Error("Invalid Markdown table cell.");'
            '    const inlineToken = tokens[cellIndex + 1];'
            '    const closeToken = tokens[cellIndex + 2];'
            '    if (inlineToken?.type !== "inline" || !Array.isArray(inlineToken.children) || closeToken?.type !== `${cellToken.tag}_close` || closeToken.tag !== cellToken.tag || closeToken.nesting !== -1) throw new Error("Invalid Markdown table-cell container.");'
            '    const context = getOperativeInlineContext(inlineToken.children);'
            '    cells.push({ tag: cellToken.tag, text: context.renderedText, code: context.code, links: context.links });'
            '  }'
            '  if (cells.length === 0) throw new Error("Markdown table row has no cells.");'
            '  return [{ range: token.map, cells }];'
            '});'
            'process.stdout.write(JSON.stringify({ codeBlockRanges, proseBlocks, tableRows, topLevelBlocks, topLevelListItems, headings, levelTwoHeadings }));'
        ) -join "`n"

        $objStartInfo = [System.Diagnostics.ProcessStartInfo]::new()
        $objStartInfo.FileName = $objNodeCommand.Path
        $objStartInfo.WorkingDirectory = $strRepositoryRootPath
        $objStartInfo.UseShellExecute = $false
        $objStartInfo.CreateNoWindow = $true
        $objStartInfo.RedirectStandardInput = $true
        $objStartInfo.RedirectStandardOutput = $true
        $objStartInfo.RedirectStandardError = $true
        $objStartInfo.StandardInputEncoding = [System.Text.UTF8Encoding]::new($false)
        $objStartInfo.StandardOutputEncoding = [System.Text.UTF8Encoding]::new($false)
        $objStartInfo.StandardErrorEncoding = [System.Text.UTF8Encoding]::new($false)
        [void]$objStartInfo.Environment.Remove('NODE_OPTIONS')
        [void]$objStartInfo.Environment.Remove('NODE_PATH')
        $objStartInfo.ArgumentList.Add('-e')
        $objStartInfo.ArgumentList.Add($strNodeProgram)

        $objParserResult = Invoke-MarkdownParserProcess `
            -StartInfo $objStartInfo -Content $Content -ErrorAction Stop
        $strParserOutput = $objParserResult.Output

        # Every call above has checked availability and executed the bounded parser.
        # Reuse only interpretation of identical fresh output under unchanged helpers.
        if ($null -ne $ReuseSlot -and $null -ne $ReuseSlot.Snapshot) {
            $objSnapshot = $ReuseSlot.Snapshot
            $boolCompleteSnapshot = $true
            foreach ($strProperty in @('ParserText', 'LineCount', 'ParserOutput',
                    'ParserDefinition', 'DecoderDefinition', 'CopyDefinition', 'Context')) {
                if ($null -eq $objSnapshot.PSObject.Properties[$strProperty]) {
                    $boolCompleteSnapshot = $false
                }
            }
            if ($boolCompleteSnapshot -and $objSnapshot.ParserText -is [string] -and
                $objSnapshot.ParserOutput -is [string] -and $objSnapshot.LineCount -is [int] -and
                [string]::Equals($objSnapshot.ParserText, $Content, [StringComparison]::Ordinal) -and
                $objSnapshot.LineCount -eq $LineCount -and
                [string]::Equals($objSnapshot.ParserOutput, $strParserOutput, [StringComparison]::Ordinal) -and
                [object]::ReferenceEquals($objSnapshot.ParserDefinition, ${function:Get-MarkdownParseContext}) -and
                [object]::ReferenceEquals($objSnapshot.DecoderDefinition, ${function:ConvertFrom-ParserJsonContext}) -and
                [object]::ReferenceEquals($objSnapshot.CopyDefinition, ${function:Copy-MarkdownParseReuseContext})) {
                $objCopy = Copy-MarkdownParseReuseContext -Context $objSnapshot.Context `
                    -ParserText $Content -ParserOutput $strParserOutput -ErrorAction Stop
                if ($null -ne $objCopy) {
                    return $objCopy.Context
                }
            }
            Clear-MarkdownParseReuseSlot -Slot $ReuseSlot -ErrorAction Stop
        }

        try {
            $objRawContext = ConvertFrom-ParserJsonContext `
                -Content $strParserOutput -MaximumBytes 16777216 -UseNativeStructuralConversion -ErrorAction Stop
        } catch [System.Text.Json.JsonException], [IO.InvalidDataException] {
            throw [IO.InvalidDataException]::new(
                'The locked Markdown parser returned invalid context data.',
                $_.Exception
            )
        }
        $arrFamilyNames = @(
            'codeBlockRanges', 'proseBlocks', 'tableRows', 'topLevelBlocks',
            'topLevelListItems', 'headings', 'levelTwoHeadings')
        & $scriptblockAssertPropertyNames -Record $objRawContext -Names $arrFamilyNames
        if ($null -eq $objRawContext) {
            throw 'The locked Markdown parser returned incomplete context data.'
        }
        foreach ($strFamilyName in $arrFamilyNames) {
            $objFamilyProperty = $objRawContext.PSObject.Properties[$strFamilyName]
            if ($null -eq $objFamilyProperty -or $objFamilyProperty.Value -isnot [array]) {
                throw 'The locked Markdown parser returned incomplete context data.'
            }
        }

        $listRanges = [Collections.Generic.List[pscustomobject]]::new()
        $intPreviousEnd = 0
        foreach ($arrRawRange in @($objRawContext.codeBlockRanges)) {
            if ($arrRawRange -isnot [array] -or $arrRawRange.Count -ne 2) {
                throw 'The locked Markdown parser returned a malformed range.'
            }

            $intStart = $arrRawRange[0]
            $intEnd = $arrRawRange[1]
            if ($intStart -isnot [long] -or $intEnd -isnot [long] -or
                $intStart -lt $intPreviousEnd -or
                $intStart -lt 0 -or
                $intEnd -le $intStart -or
                $intEnd -gt $LineCount) {
                throw 'The locked Markdown parser returned an invalid or overlapping range.'
            }

            $listRanges.Add([pscustomobject]@{
                    Start = [int]$intStart
                    End = [int]$intEnd
                })
            $intPreviousEnd = [int]$intEnd
        }

        $listProseBlocks = [Collections.Generic.List[pscustomobject]]::new()
        foreach ($objRawProseBlock in @($objRawContext.proseBlocks)) {
            & $scriptblockAssertPropertyNames -Record $objRawProseBlock -Names @('range', 'text', 'code', 'links')
            if ($null -eq $objRawProseBlock -or
                $objRawProseBlock.range -isnot [array] -or
                $objRawProseBlock.range.Count -ne 2 -or
                $objRawProseBlock.text -isnot [string] -or
                $objRawProseBlock.code -isnot [array] -or
                ($objRawProseBlock.code.Count -ne 0 -and
                    @($objRawProseBlock.code | Where-Object -ErrorAction Stop {
                        $_ -isnot [string]
                    }).Count -ne 0) -or
                $objRawProseBlock.links -isnot [array] -or
                ($objRawProseBlock.links.Count -ne 0 -and
                    @($objRawProseBlock.links | Where-Object -ErrorAction Stop {
                        $_ -isnot [string]
                    }).Count -ne 0)) {
                throw 'The locked Markdown parser returned a malformed prose block.'
            }

            $intStart = $objRawProseBlock.range[0]
            $intEnd = $objRawProseBlock.range[1]
            if ($intStart -isnot [long] -or $intEnd -isnot [long] -or
                $intStart -lt 0 -or
                $intEnd -le $intStart -or
                $intEnd -gt $LineCount) {
                throw 'The locked Markdown parser returned an invalid prose-block range.'
            }

            $listProseBlocks.Add([pscustomobject]@{
                    Start = [int]$intStart
                    End = [int]$intEnd
                    Text = [string]$objRawProseBlock.text
                    Code = [string[]]@($objRawProseBlock.code)
                    Links = [string[]]@($objRawProseBlock.links)
                })
        }

        $listTableRows = [Collections.Generic.List[pscustomobject]]::new()
        $intPreviousTableRowEnd = 0
        foreach ($objRawTableRow in @($objRawContext.tableRows)) {
            & $scriptblockAssertPropertyNames -Record $objRawTableRow -Names @('range', 'cells')
            if ($null -eq $objRawTableRow -or
                $objRawTableRow.range -isnot [array] -or
                $objRawTableRow.range.Count -ne 2 -or
                $objRawTableRow.cells -isnot [array] -or
                $objRawTableRow.cells.Count -eq 0) {
                throw 'The locked Markdown parser returned a malformed table row.'
            }

            $intStart = $objRawTableRow.range[0]
            $intEnd = $objRawTableRow.range[1]
            if ($intStart -isnot [long] -or $intEnd -isnot [long] -or
                $intStart -lt $intPreviousTableRowEnd -or
                $intStart -lt 0 -or
                $intEnd -le $intStart -or
                $intEnd -gt $LineCount) {
                throw 'The locked Markdown parser returned an invalid table-row range.'
            }

            $listCells = [Collections.Generic.List[pscustomobject]]::new()
            foreach ($objRawCell in @($objRawTableRow.cells)) {
                & $scriptblockAssertPropertyNames -Record $objRawCell -Names @('tag', 'text', 'code', 'links')
                if ($null -eq $objRawCell -or
                    $objRawCell.tag -isnot [string] -or
                    -not (Test-OrdinalStringArrayMembership -ErrorAction Stop `
                        -Value @('th', 'td') -Candidate $objRawCell.tag) -or
                    $objRawCell.text -isnot [string] -or
                    $objRawCell.code -isnot [array] -or
                    ($objRawCell.code.Count -ne 0 -and
                        @($objRawCell.code | Where-Object -ErrorAction Stop {
                            $_ -isnot [string]
                        }).Count -ne 0) -or
                    $objRawCell.links -isnot [array] -or
                    ($objRawCell.links.Count -ne 0 -and
                        @($objRawCell.links | Where-Object -ErrorAction Stop {
                            $_ -isnot [string]
                        }).Count -ne 0)) {
                    throw 'The locked Markdown parser returned a malformed table cell.'
                }
                $listCells.Add([pscustomobject]@{
                        Tag = [string]$objRawCell.tag
                        Start = [int]$intStart
                        End = [int]$intEnd
                        Text = [string]$objRawCell.text
                        Code = [string[]]@($objRawCell.code)
                        Links = [string[]]@($objRawCell.links)
                    })
            }

            $listTableRows.Add([pscustomobject]@{
                    Start = [int]$intStart
                    End = [int]$intEnd
                    Cells = [pscustomobject[]]$listCells.ToArray()
                })
            $intPreviousTableRowEnd = [int]$intEnd
        }

        $strHeadingTagPattern = '\Ah[1-6]\z'
        $listTopLevelBlocks = [Collections.Generic.List[pscustomobject]]::new()
        $intPreviousTopLevelBlockEnd = 0
        foreach ($objRawBlock in @($objRawContext.topLevelBlocks)) {
            & $scriptblockAssertPropertyNames -Record $objRawBlock -Names @('type', 'tag', 'range', 'text')
            if ($null -eq $objRawBlock -or
                $objRawBlock.type -isnot [string] -or
                $objRawBlock.tag -isnot [string] -or
                $objRawBlock.range -isnot [array] -or
                $objRawBlock.range.Count -ne 2 -or
                ($null -ne $objRawBlock.text -and $objRawBlock.text -isnot [string])) {
                throw 'The locked Markdown parser returned a malformed top-level block.'
            }
            if ([string]::Equals($objRawBlock.type, 'heading_open', [StringComparison]::Ordinal) -and
                $objRawBlock.tag -cnotmatch $strHeadingTagPattern) {
                throw 'The locked Markdown parser returned a malformed top-level heading.'
            }

            $intStart = $objRawBlock.range[0]
            $intEnd = $objRawBlock.range[1]
            if ($intStart -isnot [long] -or $intEnd -isnot [long] -or
                $intStart -lt $intPreviousTopLevelBlockEnd -or
                $intStart -lt 0 -or
                $intEnd -le $intStart -or
                $intEnd -gt $LineCount) {
                throw 'The locked Markdown parser returned an invalid top-level block range.'
            }

            $listTopLevelBlocks.Add([pscustomobject]@{
                    Type = [string]$objRawBlock.type
                    Tag = [string]$objRawBlock.tag
                    Start = [int]$intStart
                    End = [int]$intEnd
                    Text = if ($null -eq $objRawBlock.text) {
                        $null
                    } else {
                        [string]$objRawBlock.text
                    }
                })
            $intPreviousTopLevelBlockEnd = [int]$intEnd
        }

        $listTopLevelListItems = [Collections.Generic.List[pscustomobject]]::new()
        $intPreviousTopLevelListItemEnd = 0
        foreach ($objRawListItem in @($objRawContext.topLevelListItems)) {
            & $scriptblockAssertPropertyNames -Record $objRawListItem -Names @('range', 'text', 'code', 'links')
            if ($null -eq $objRawListItem -or
                $objRawListItem.range -isnot [array] -or
                $objRawListItem.range.Count -ne 2 -or
                ($null -ne $objRawListItem.text -and $objRawListItem.text -isnot [string]) -or
                $objRawListItem.code -isnot [array] -or
                ($objRawListItem.code.Count -ne 0 -and
                    @($objRawListItem.code | Where-Object -ErrorAction Stop {
                        $_ -isnot [string]
                    }).Count -ne 0) -or
                $objRawListItem.links -isnot [array] -or
                ($objRawListItem.links.Count -ne 0 -and
                    @($objRawListItem.links | Where-Object -ErrorAction Stop {
                        $_ -isnot [string]
                    }).Count -ne 0)) {
                throw 'The locked Markdown parser returned a malformed top-level list item.'
            }

            $intStart = $objRawListItem.range[0]
            $intEnd = $objRawListItem.range[1]
            if ($intStart -isnot [long] -or $intEnd -isnot [long] -or
                $intStart -lt $intPreviousTopLevelListItemEnd -or
                $intStart -lt 0 -or
                $intEnd -le $intStart -or
                $intEnd -gt $LineCount) {
                throw 'The locked Markdown parser returned an invalid top-level list-item range.'
            }

            $listTopLevelListItems.Add([pscustomobject]@{
                    Start = [int]$intStart
                    End = [int]$intEnd
                    Text = if ($null -eq $objRawListItem.text) {
                        $null
                    } else {
                        [string]$objRawListItem.text
                    }
                    Code = [string[]]@($objRawListItem.code)
                    Links = [string[]]@($objRawListItem.links)
                })
            $intPreviousTopLevelListItemEnd = [int]$intEnd
        }

        $listHeadings = [Collections.Generic.List[pscustomobject]]::new()
        $intPreviousHeadingEnd = 0
        foreach ($objRawHeading in @($objRawContext.headings)) {
            & $scriptblockAssertPropertyNames -Record $objRawHeading -Names @('tag', 'range', 'text')
            if ($null -eq $objRawHeading -or
                $objRawHeading.tag -isnot [string] -or
                $objRawHeading.tag -cnotmatch $strHeadingTagPattern -or
                $objRawHeading.range -isnot [array] -or
                $objRawHeading.range.Count -ne 2 -or
                $objRawHeading.text -isnot [string]) {
                throw 'The locked Markdown parser returned a malformed heading.'
            }

            $intStart = $objRawHeading.range[0]
            $intEnd = $objRawHeading.range[1]
            if ($intStart -isnot [long] -or $intEnd -isnot [long] -or
                $intStart -lt $intPreviousHeadingEnd -or
                $intStart -lt 0 -or
                $intEnd -le $intStart -or
                $intEnd -gt $LineCount) {
                throw 'The locked Markdown parser returned an invalid heading range.'
            }

            $listHeadings.Add([pscustomobject]@{
                    Tag = [string]$objRawHeading.tag
                    Start = [int]$intStart
                    End = [int]$intEnd
                    Text = [string]$objRawHeading.text
                })
            $intPreviousHeadingEnd = [int]$intEnd
        }

        $listLevelTwoHeadings = [Collections.Generic.List[pscustomobject]]::new()
        $intPreviousHeadingEnd = 0
        foreach ($objRawHeading in @($objRawContext.levelTwoHeadings)) {
            & $scriptblockAssertPropertyNames -Record $objRawHeading -Names @('range', 'text')
            if ($null -eq $objRawHeading -or
                $objRawHeading.range -isnot [array] -or
                $objRawHeading.range.Count -ne 2 -or
                $objRawHeading.text -isnot [string]) {
                throw 'The locked Markdown parser returned a malformed level-two heading.'
            }

            $intStart = $objRawHeading.range[0]
            $intEnd = $objRawHeading.range[1]
            if ($intStart -isnot [long] -or $intEnd -isnot [long] -or
                $intStart -lt $intPreviousHeadingEnd -or
                $intStart -lt 0 -or
                $intEnd -le $intStart -or
                $intEnd -gt $LineCount) {
                throw 'The locked Markdown parser returned an invalid level-two heading range.'
            }

            $listLevelTwoHeadings.Add([pscustomobject]@{
                    Start = [int]$intStart
                    End = [int]$intEnd
                    Text = [string]$objRawHeading.text
                })
            $intPreviousHeadingEnd = [int]$intEnd
        }

        $objValidatedContext = [pscustomobject]@{
            CodeBlockRanges = [pscustomobject[]]$listRanges.ToArray()
            ProseBlocks = [pscustomobject[]]$listProseBlocks.ToArray()
            TableRows = [pscustomobject[]]$listTableRows.ToArray()
            TopLevelBlocks = [pscustomobject[]]$listTopLevelBlocks.ToArray()
            TopLevelListItems = [pscustomobject[]]$listTopLevelListItems.ToArray()
            Headings = [pscustomobject[]]$listHeadings.ToArray()
            LevelTwoHeadings = [pscustomobject[]]$listLevelTwoHeadings.ToArray()
        }
        if ($null -ne $ReuseSlot -and $ReuseSlot.Budget.Retained -lt 8) {
            $objCopy = Copy-MarkdownParseReuseContext -Context $objValidatedContext `
                -ParserText $Content -ParserOutput $strParserOutput -ErrorAction Stop
            if ($null -ne $objCopy) {
                $ReuseSlot.Snapshot = [pscustomobject]@{
                    ParserText = $Content
                    LineCount = $LineCount
                    ParserOutput = $strParserOutput
                    ParserDefinition = ${function:Get-MarkdownParseContext}
                    DecoderDefinition = ${function:ConvertFrom-ParserJsonContext}
                    CopyDefinition = ${function:Copy-MarkdownParseReuseContext}
                    Context = $objCopy.Context
                    Characters = $objCopy.Characters
                    Records = $objCopy.Records
                    Elements = $objCopy.Elements
                }
                $ReuseSlot.Budget.Retained++
            }
        }
        return $objValidatedContext
    } catch {
        try {
            try {
                Clear-MarkdownParseReuseSlot -Slot $ReuseSlot -ErrorAction Stop
            } catch {
                Write-Debug 'Reuse cleanup failed after validation failure.'
            }
        } finally {
            throw
        }
    }
}

function Assert-MarkdownFixtureArrayProperty {
    # .SYNOPSIS
    # Checks a typed array property returned to a Markdown self-test.
    #
    # .DESCRIPTION
    # Checks that the property exists. For a required nonempty array, rejects
    # an empty value before checking count or exact type. Optionally returns
    # its original value through a caller-provided reference.
    #
    # .PARAMETER Record
    # The returned fixture object. A null record fails the assertion.
    #
    # .PARAMETER Name
    # The exact array property name.
    #
    # .PARAMETER ArrayType
    # The expected runtime array type.
    #
    # .PARAMETER ExpectedCount
    # The required count, including zero. The default of -1 allows any count.
    #
    # .PARAMETER RequireNonempty
    # Requires at least one item when the exact count is unspecified.
    #
    # .PARAMETER ReferenceToArray
    # Optional reference that receives the original array after it passes.
    #
    # .EXAMPLE
    # $arrHeadings = $null
    # $hashtableArguments = @{
    #     Record = $objContext
    #     Name = 'Headings'
    #     ArrayType = [pscustomobject[]]
    #     ExpectedCount = 2
    #     ReferenceToArray = [ref]$arrHeadings
    # }
    # Assert-MarkdownFixtureArrayProperty @hashtableArguments
    #
    # # Requires two heading records in an exact object array and writes
    # # the same array to $arrHeadings when the assertion passes.
    #
    # .EXAMPLE
    # $hashtableArguments = @{
    #     Record = $objRecord
    #     Name = 'Links'
    #     ArrayType = [string[]]
    #     ExpectedCount = 0
    # }
    # Assert-MarkdownFixtureArrayProperty @hashtableArguments
    #
    # # Accepts an empty string array. Throws if Links is missing or has another type.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. When supplied, ReferenceToArray receives the original validated
    # array of the exact ArrayType. A failed assertion throws and does not
    # write to the reference.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Callers use named arguments.
    # Version: 1.0.20261229.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][AllowNull()][object] $Record,
        [Parameter(Mandatory)][string] $Name,
        [Parameter(Mandatory)][type] $ArrayType,
        [Parameter()][ValidateRange(-1, 2147483647)][int] $ExpectedCount = -1,
        [Parameter()][switch] $RequireNonempty,
        [Parameter()][ref] $ReferenceToArray
    )

    if ($null -eq $Record -or $null -eq $Record.PSObject.Properties[$Name] -or
        -not [string]::Equals($Record.PSObject.Properties[$Name].Name, $Name, [StringComparison]::Ordinal)) {
        throw "The Markdown fixture lacks the array property '$Name'."
    }
    $objArray = $Record.PSObject.Properties[$Name].Value
    if (($RequireNonempty -or $ExpectedCount -gt 0) -and
        ($null -eq $objArray -or ($objArray -is [array] -and $objArray.Count -eq 0))) {
        throw "The Markdown fixture requires a nonempty '$Name' array."
    }
    if (-not ($objArray -is $ArrayType) -or $objArray.GetType() -ne $ArrayType) {
        throw "The Markdown fixture array '$Name' has an unexpected type."
    }
    if ($ExpectedCount -ge 0 -and $objArray.Count -ne $ExpectedCount) {
        throw "The Markdown fixture array '$Name' has an unexpected item count."
    }
    if ($null -ne $ReferenceToArray) {
        $ReferenceToArray.Value = $objArray
    }
}


function Assert-MarkdownContextStructure {
    # .SYNOPSIS
    # Checks exact typed Markdown fixture structures.
    #
    # .DESCRIPTION
    # Checks the expected property count before comparing ordinal names
    # independently of their order. Accepts an empty object only where the
    # expected fixture is empty. Preserves array and scalar identity checks.
    #
    # .PARAMETER Expected
    # The independently retained expected property or item.
    #
    # .PARAMETER Actual
    # The candidate property or item to compare.
    #
    # .EXAMPLE
    # Assert-MarkdownContextStructure -Expected $objExpectedContext -Actual $objContext
    #
    # # Throws on a shape, type, or value difference.
    #
    # .EXAMPLE
    # Assert-MarkdownContextStructure -Expected @('heading') -Actual @()
    #
    # # Throws because the actual array lost its expected item.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. A mismatch throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Callers use named arguments.
    # Version: 1.0.20261230.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][AllowNull()][AllowEmptyCollection()][object] $Expected,
        [Parameter(Mandatory)][AllowNull()][AllowEmptyCollection()][object] $Actual
    )

    if ($null -eq $Expected) {
        if ($null -ne $Actual) {
            throw 'The Markdown parser context changed a null value.'
        }
    } elseif ($Expected -is [array]) {
        if ($Expected.Count -gt 0 -and
            ($null -eq $Actual -or ($Actual -is [array] -and $Actual.Count -eq 0))) {
            throw 'The Markdown parser context lost items from an array.'
        }
        $objExpectedType = $Expected.GetType()
        if (-not ($Actual -is $objExpectedType) -or $Actual.GetType() -ne $objExpectedType) {
            throw 'The Markdown parser context changed a value type.'
        }
        if ($Expected.Count -ne $Actual.Count) {
            throw 'The Markdown parser context changed an array length.'
        }
        for ($intIndex = 0; $intIndex -lt $Expected.Count; $intIndex++) {
            Assert-MarkdownContextStructure -Expected $Expected[$intIndex] -Actual $Actual[$intIndex]
        }
    } elseif ($null -eq $Actual -or $Actual.GetType() -ne $Expected.GetType()) {
        throw 'The Markdown parser context changed a value type.'
    } elseif ($Expected -is [pscustomobject]) {
        $arrExpectedProperties = @($Expected.PSObject.Properties)
        $arrActualProperties = @($Actual.PSObject.Properties)
        if ($arrExpectedProperties.Count -ne $arrActualProperties.Count) {
            throw 'The Markdown parser context changed the number of properties.'
        }
        if ($arrExpectedProperties.Count -eq 0) {
            return
        }
        $dictionaryActualProperties = [Collections.Generic.Dictionary[string, object]]::new(
            [StringComparer]::Ordinal)
        foreach ($objProperty in $arrActualProperties) {
            $dictionaryActualProperties.Add($objProperty.Name, $objProperty.Value)
        }
        foreach ($objProperty in $arrExpectedProperties) {
            if (-not $dictionaryActualProperties.ContainsKey($objProperty.Name)) {
                throw "The Markdown parser context lacks property '$($objProperty.Name)'."
            }
            Assert-MarkdownContextStructure -Expected $objProperty.Value -Actual $dictionaryActualProperties[$objProperty.Name]
        }
    } elseif ($Expected -is [string]) {
        if (-not [string]::Equals($Expected, $Actual, [StringComparison]::Ordinal)) {
            throw 'The Markdown parser context changed a string value.'
        }
    } elseif (-not $Expected.Equals($Actual)) {
        throw 'The Markdown parser context changed a scalar value.'
    }
}

function Assert-MarkdownParserExactContext {
    # .SYNOPSIS
    # Confirms exact operative Markdown parsing behavior.
    #
    # .DESCRIPTION
    # Parses adversarial Markdown fixtures and confirms that only visible, operative content reaches policy checks.
    #
    # .EXAMPLE
    # Assert-MarkdownParserExactContext
    #
    # # Runs with no arguments and produces no output when all contexts match.
    # # The helper throws when the parser or its context differs from the fixture.
    #
    # .EXAMPLE
    # try {
    #     Assert-MarkdownParserExactContext -ErrorAction Stop
    # } catch {
    #     $_.Exception.Message
    # }
    #
    # # When a trusted Node.js runtime is unavailable, this prints:
    # # A trusted Node.js runtime is required to validate operative Markdown.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. An unexpected parser or context result throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. This helper has no parameters.
    # Version: 1.1.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param()

    $strMarkdown = @(
        '## Transport'
        ''
        'Paragraph `code`.'
    ) -join "`n"
    $objContext = Get-MarkdownParseContext -Content $strMarkdown -LineCount 3
    $objExpectedContext = [pscustomobject]@{
        CodeBlockRanges = [pscustomobject[]]@()
        ProseBlocks = [pscustomobject[]]@(
            [pscustomobject]@{ Start = 0; End = 1; Text = 'Transport'; Code = [string[]]@(); Links = [string[]]@() }
            [pscustomobject]@{ Start = 2; End = 3; Text = 'Paragraph .'; Code = [string[]]@('code'); Links = [string[]]@() }
        )
        TableRows = [pscustomobject[]]@()
        TopLevelBlocks = [pscustomobject[]]@(
            [pscustomobject]@{ Type = 'heading_open'; Tag = 'h2'; Start = 0; End = 1; Text = 'Transport' }
            [pscustomobject]@{ Type = 'paragraph_open'; Tag = 'p'; Start = 2; End = 3; Text = 'Paragraph .' }
        )
        TopLevelListItems = [pscustomobject[]]@()
        Headings = [pscustomobject[]]@([pscustomobject]@{ Tag = 'h2'; Start = 0; End = 1; Text = 'Transport' })
        LevelTwoHeadings = [pscustomobject[]]@([pscustomobject]@{ Start = 0; End = 1; Text = 'Transport' })
    }
    Assert-MarkdownContextStructure -Expected $objExpectedContext -Actual $objContext

    $strTableMarkdown = @(
        '| **Decision** `Status` | Value |'
        '| :--- | ---: |'
        '| Field | *Accepted* |'
    ) -join "`n"
    $objTableContext = Get-MarkdownParseContext `
        -Content $strTableMarkdown -LineCount 3
    Assert-MarkdownFixtureArrayProperty -Record $objTableContext -Name 'TableRows' `
        -ArrayType ([pscustomobject[]]) -ExpectedCount 2
    Assert-MarkdownFixtureArrayProperty -Record $objTableContext.TableRows[0] -Name 'Cells' `
        -ArrayType ([pscustomobject[]]) -ExpectedCount 2
    Assert-MarkdownFixtureArrayProperty -Record $objTableContext.TableRows[1] -Name 'Cells' `
        -ArrayType ([pscustomobject[]]) -ExpectedCount 2
    Assert-MarkdownFixtureArrayProperty -Record $objTableContext.TableRows[0].Cells[0] -Name 'Code' `
        -ArrayType ([string[]]) -ExpectedCount 1
    if ($null -eq $objTableContext.TableRows[1].Cells[1] -or
        $objTableContext.TableRows[0].Start -ne 0 -or
        $objTableContext.TableRows[0].End -ne 1 -or
        -not [string]::Equals($objTableContext.TableRows[0].Cells[0].Tag, 'th', [StringComparison]::Ordinal) -or
        -not [string]::Equals($objTableContext.TableRows[0].Cells[0].Text, 'Decision Status', [StringComparison]::Ordinal) -or
        -not [string]::Equals($objTableContext.TableRows[0].Cells[0].Code[0], 'Status', [StringComparison]::Ordinal) -or
        $objTableContext.TableRows[1].Start -ne 2 -or
        $objTableContext.TableRows[1].End -ne 3 -or
        -not [string]::Equals($objTableContext.TableRows[1].Cells[1].Tag, 'td', [StringComparison]::Ordinal) -or
        -not [string]::Equals($objTableContext.TableRows[1].Cells[1].Text, 'Accepted', [StringComparison]::Ordinal)) {
        throw "Self-test 'exact Markdown table context' changed output."
    }

    $strTopLevelListMarkdown = @(
        '- First paragraph.'
        ''
        '  Status: Accepted'
        ''
        '  > Status: Proposed'
        ''
        '  - Status: Deprecated'
    ) -join "`n"
    $objTopLevelListContext = Get-MarkdownParseContext `
        -Content $strTopLevelListMarkdown -LineCount 7
    Assert-MarkdownFixtureArrayProperty -Record $objTopLevelListContext -Name 'TopLevelListItems' `
        -ArrayType ([pscustomobject[]]) -ExpectedCount 2
    if ($null -eq $objTopLevelListContext.TopLevelListItems[0] -or
        $null -eq $objTopLevelListContext.TopLevelListItems[1] -or
        $objTopLevelListContext.TopLevelListItems[0].Start -ne 0 -or
        $objTopLevelListContext.TopLevelListItems[0].End -ne 1 -or
        -not [string]::Equals($objTopLevelListContext.TopLevelListItems[0].Text, 'First paragraph.', [StringComparison]::Ordinal) -or
        $objTopLevelListContext.TopLevelListItems[1].Start -ne 2 -or
        $objTopLevelListContext.TopLevelListItems[1].End -ne 3 -or
        -not [string]::Equals($objTopLevelListContext.TopLevelListItems[1].Text, 'Status: Accepted', [StringComparison]::Ordinal)) {
        throw "Self-test 'direct top-level list-item paragraphs' changed output."
    }

    $arrNestedTableFixtures = @(
        [pscustomobject]@{
            Name = 'blockquoted table'
            Content = @(
                '> | Field | Value |'
                '> | --- | --- |'
                '> | Status | Accepted |'
            ) -join "`n"
        },
        [pscustomobject]@{
            Name = 'listed table'
            Content = @(
                '- Example:'
                ''
                '  | Field | Value |'
                '  | --- | --- |'
                '  | Status | Accepted |'
            ) -join "`n"
        },
        [pscustomobject]@{
            Name = 'nested-list table'
            Content = @(
                '- Outer'
                '  - Inner:'
                ''
                '    | Field | Value |'
                '    | --- | --- |'
                '    | Status | Accepted |'
            ) -join "`n"
        }
    )
    foreach ($objNestedTableFixture in $arrNestedTableFixtures) {
        $intNestedTableLineCount = @(
            [regex]::Split($objNestedTableFixture.Content, '\r\n|\r|\n')
        ).Count
        $objNestedTableContext = Get-MarkdownParseContext `
            -Content $objNestedTableFixture.Content `
            -LineCount $intNestedTableLineCount
        if ($null -eq $objNestedTableContext -or
            $null -eq $objNestedTableContext.PSObject.Properties['TableRows'] -or
            $objNestedTableContext.TableRows -isnot [pscustomobject[]]) {
            throw "$($objNestedTableFixture.Name) did not return the expected table-row array."
        }
        if ($objNestedTableContext.TableRows.Count -ne 0) {
            throw "$($objNestedTableFixture.Name) became document-level table context."
        }
    }

    $strHeadingMarkdown = @(
        '## Context'
        '### Decision **Status**'
        '#### `Status`'
    ) -join "`n"
    $objHeadingContext = Get-MarkdownParseContext `
        -Content $strHeadingMarkdown -LineCount 3
    Assert-MarkdownFixtureArrayProperty -Record $objHeadingContext -Name 'Headings' `
        -ArrayType ([pscustomobject[]]) -ExpectedCount 3
    Assert-MarkdownFixtureArrayProperty -Record $objHeadingContext -Name 'LevelTwoHeadings' `
        -ArrayType ([pscustomobject[]]) -ExpectedCount 1
    if ($null -eq $objHeadingContext.Headings[0] -or $null -eq $objHeadingContext.Headings[1] -or
        $null -eq $objHeadingContext.Headings[2] -or $null -eq $objHeadingContext.LevelTwoHeadings[0] -or
        -not [string]::Equals($objHeadingContext.Headings[0].Tag, 'h2', [StringComparison]::Ordinal) -or
        -not [string]::Equals($objHeadingContext.Headings[0].Text, 'Context', [StringComparison]::Ordinal) -or
        -not [string]::Equals($objHeadingContext.Headings[1].Tag, 'h3', [StringComparison]::Ordinal) -or
        -not [string]::Equals($objHeadingContext.Headings[1].Text, 'Decision Status', [StringComparison]::Ordinal) -or
        -not [string]::Equals($objHeadingContext.Headings[2].Tag, 'h4', [StringComparison]::Ordinal) -or
        -not [string]::Equals($objHeadingContext.Headings[2].Text, '', [StringComparison]::Ordinal) -or
        -not [string]::Equals($objHeadingContext.LevelTwoHeadings[0].Text, 'Context', [StringComparison]::Ordinal)) {
        throw "Self-test 'all Markdown headings context' changed output."
    }

    $strNestedHeadingMarkdown = @(
        '## Context'
        '> ### Decision Status'
        '- Item'
        '  #### Status'
        '```markdown'
        '##### Status'
        '```'
        '<!--'
        '###### Decision Status'
        '-->'
        '##### Decision Status'
    ) -join "`n"
    $objNestedHeadingContext = Get-MarkdownParseContext `
        -Content $strNestedHeadingMarkdown -LineCount 11
    Assert-MarkdownFixtureArrayProperty -Record $objNestedHeadingContext -Name 'CodeBlockRanges' `
        -ArrayType ([pscustomobject[]]) -ExpectedCount 1
    Assert-MarkdownFixtureArrayProperty -Record $objNestedHeadingContext -Name 'Headings' `
        -ArrayType ([pscustomobject[]]) -ExpectedCount 2
    Assert-MarkdownFixtureArrayProperty -Record $objNestedHeadingContext -Name 'LevelTwoHeadings' `
        -ArrayType ([pscustomobject[]]) -ExpectedCount 1
    $objNestedHeadingActual = [pscustomobject]@{
        CodeBlockRanges = $objNestedHeadingContext.CodeBlockRanges
        Headings = $objNestedHeadingContext.Headings
        LevelTwoHeadings = $objNestedHeadingContext.LevelTwoHeadings
    }
    $objNestedHeadingExpected = [pscustomobject]@{
        CodeBlockRanges = [pscustomobject[]]@([pscustomobject]@{ Start = 4; End = 7 })
        Headings = [pscustomobject[]]@(
            [pscustomobject]@{ Tag = 'h2'; Start = 0; End = 1; Text = 'Context' }
            [pscustomobject]@{ Tag = 'h5'; Start = 10; End = 11; Text = 'Decision Status' }
        )
        LevelTwoHeadings = [pscustomobject[]]@([pscustomobject]@{ Start = 0; End = 1; Text = 'Context' })
    }
    Assert-MarkdownContextStructure -Expected $objNestedHeadingExpected -Actual $objNestedHeadingActual

    $strParserSource = ${function:Get-MarkdownParseContext}.Ast.Extent.Text
    $strTopLevelHeadingGuard =
        'if (token.type !== "heading_open" || token.level !== 0) return [];'
    if ([regex]::Matches($strParserSource, [regex]::Escape($strTopLevelHeadingGuard)).Count -ne 1) {
        throw 'The loaded Markdown parser must contain one exact top-level heading guard.'
    }
    $strNestedHeadingMutation = $strParserSource.Replace(
        $strTopLevelHeadingGuard,
        'if (token.type !== "heading_open") return [];'
    )
    if ([string]::Equals($strNestedHeadingMutation, $strParserSource, [StringComparison]::Ordinal) -or
        $strNestedHeadingMutation.Contains(
            $strTopLevelHeadingGuard,
            [StringComparison]::Ordinal
        )) {
        throw 'The top-level heading collector mutation was not detected.'
    }
}

function Get-OperativeMarkdownContext {
    # .SYNOPSIS
    # Gets the operative prose context from Markdown.
    #
    # .DESCRIPTION
    # Removes comments, excludes fenced and indented code blocks, and returns the
    # remaining text with source and prose metadata.
    #
    # .PARAMETER Content
    # The Markdown text to analyze.
    #
    # .EXAMPLE
    # Get-OperativeMarkdownContext -Content $strAgentsContent
    #
    # # Returns operative text and its source mapping.
    #
    # .INPUTS
    # None. You can't pipe objects to this function.
    #
    # .OUTPUTS
    # [pscustomobject] Operative Markdown text, prose, lines, and range metadata.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261005.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)]
        [string] $Content
    )

    $strWithoutComments = [regex]::Replace(
        $Content,
        '<!--(?s:.*?)-->|<!--(?s:.*)\z',
        ''
    )
    $arrLines = [regex]::Split($strWithoutComments, '\r\n|\r|\n')
    $arrCodeBlockLines = [bool[]]::new($arrLines.Count)
    $objParseContext = Get-MarkdownParseContext `
            -Content $strWithoutComments `
            -LineCount $arrLines.Count
    foreach ($objRange in $objParseContext.CodeBlockRanges) {
        for ($intLine = $objRange.Start; $intLine -lt $objRange.End; $intLine++) {
            $arrCodeBlockLines[$intLine] = $true
        }
    }

    $listOperativeLines = [Collections.Generic.List[string]]::new()
    for ($intLine = 0; $intLine -lt $arrLines.Count; $intLine++) {
        if (-not $arrCodeBlockLines[$intLine]) {
            $listOperativeLines.Add($arrLines[$intLine])
        }
    }

    return [pscustomobject]@{
        Text = $listOperativeLines -join "`n"
        ProseText = @($objParseContext.ProseBlocks.Text) -join "`n"
        SourceLines = [string[]]$arrLines
        CodeBlockLines = [bool[]]$arrCodeBlockLines
        ProseBlocks = [pscustomobject[]]$objParseContext.ProseBlocks
        TableRows = [pscustomobject[]]$objParseContext.TableRows
        TopLevelBlocks = [pscustomobject[]]$objParseContext.TopLevelBlocks
        TopLevelListItems = [pscustomobject[]]$objParseContext.TopLevelListItems
        Headings = [pscustomobject[]]$objParseContext.Headings
        LevelTwoHeadings = [pscustomobject[]]$objParseContext.LevelTwoHeadings
    }
}

function ConvertTo-OperativeMarkdownText {
    # .SYNOPSIS
    # Converts Markdown to operative non-code text.
    #
    # .DESCRIPTION
    # Returns the operative text from the full Markdown context helper.
    #
    # .PARAMETER Content
    # The Markdown text to convert.
    #
    # .EXAMPLE
    # ConvertTo-OperativeMarkdownText -Content $strMarkdown
    #
    # # Returns text with comments and code blocks excluded.
    #
    # .INPUTS
    # None. You can't pipe objects to this function.
    #
    # .OUTPUTS
    # [string] The operative Markdown text.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261005.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [string] $Content
    )

    return (Get-OperativeMarkdownContext -Content $Content).Text
}

function Get-ActiveClaudeImportReference {
    # .SYNOPSIS
    # Gets active Claude file-import references from operative Markdown prose.
    #
    # .DESCRIPTION
    # Inspects parser-derived prose only. Fenced code, indented code, inline code,
    # comments, and raw HTML are excluded before import matching.
    #
    # .PARAMETER MarkdownContext
    # The validated operative Markdown context to inspect.
    #
    # .EXAMPLE
    # Get-ActiveClaudeImportReference -MarkdownContext $objClaudeContext
    #
    # # Returns each active import target, including extensionless file names.
    #
    # .INPUTS
    # None. You can't pipe objects to this function.
    #
    # .OUTPUTS
    # [string] Each active Claude import target.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261005.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [pscustomobject] $MarkdownContext
    )

    $strImportPattern =
        '(?m)(?<!\S)@(?<Target>(?!(?:claude|codex)(?=$|\s))[^\s<>]+)' +
        '(?=$|\s)'
    foreach ($objProseBlock in $MarkdownContext.ProseBlocks) {
        foreach ($objMatch in [regex]::Matches(
                $objProseBlock.Text,
                $strImportPattern
            )) {
            Write-Output $objMatch.Groups['Target'].Value
        }
    }
}

function Get-ClaudeImportFailure {
    # .SYNOPSIS
    # Finds an active import in one governed Claude instruction document.
    #
    # .DESCRIPTION
    # Inspects one validated Markdown context for an active Claude import.
    #
    # .PARAMETER Name
    # The fixture or document name to use in diagnostics.
    #
    # .PARAMETER MarkdownContext
    # The validated operative Markdown context to inspect.
    #
    # .EXAMPLE
    # $objContext = Get-OperativeMarkdownContext -Content '@README'
    # Get-ClaudeImportFailure -Name 'CLAUDE.md' -MarkdownContext $objContext
    #
    # # Writes the string 'CLAUDE.md must not contain active @path imports.'
    #
    # .EXAMPLE
    # $objContext = Get-OperativeMarkdownContext -Content 'Follow the guide.'
    # Get-ClaudeImportFailure -Name 'CLAUDE.md' -MarkdownContext $objContext
    #
    # # Writes no output because the source contains no active import.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] One diagnostic if any active import is present, or no output.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261229.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [string] $Name,

        [Parameter(Mandatory)]
        [pscustomobject] $MarkdownContext
    )

    if (@(Get-ActiveClaudeImportReference `
                -MarkdownContext $MarkdownContext).Count -gt 0) {
        Write-Output "$Name must not contain active @path imports."
    }
}

function Get-NestedClaudeImportFailure {
    # .SYNOPSIS
    # Finds active imports in cataloged nested Claude instruction documents.
    #
    # .DESCRIPTION
    # Inspects every cataloged nested Claude instruction context.
    #
    # .PARAMETER DocumentContexts
    # The cataloged nested instruction document contexts to inspect.
    #
    # .EXAMPLE
    # $objContext = [pscustomobject]@{ Path = 'tools/CLAUDE.md'; Content = 'Follow the guide.' }
    # Get-NestedClaudeImportFailure -DocumentContexts @($objContext)
    # # The document has no active imports. This command writes no output.
    #
    # .EXAMPLE
    # $objContext = [pscustomobject]@{ Path = 'tools/CLAUDE.md'; Content = '@README' }
    # Get-NestedClaudeImportFailure -DocumentContexts @($objContext)
    # # Writes the string 'tools/CLAUDE.md must not contain active @path imports.'
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] Zero or more active-import diagnostics, identified by document path.
    # Writes no output when no governed nested document has active imports. Parser errors can throw.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261228.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [object[]] $DocumentContexts
    )

    foreach ($objDocumentContext in $DocumentContexts) {
        if ([string]::Equals($objDocumentContext.Path, 'CLAUDE.md', [StringComparison]::Ordinal) -or
            $objDocumentContext.Path -cnotmatch '(?:^|/)CLAUDE\.md$') {
            continue
        }
        $objNestedClaudeContext = Get-OperativeMarkdownContext `
            -Content $objDocumentContext.Content
        Write-Output @(Get-ClaudeImportFailure `
                -Name $objDocumentContext.Path `
                -MarkdownContext $objNestedClaudeContext)
    }
}

function Get-MarkdownLevelTwoSectionContext {
    # .SYNOPSIS
    # Gets one level-two Markdown section.
    #
    # .DESCRIPTION
    # Locates one exact top-level level-two heading from validated Markdown tokens
    # and returns its operative section text and prose. An absent or duplicate
    # heading returns an empty context.
    #
    # .PARAMETER MarkdownContext
    # The validated operative Markdown context.
    #
    # .PARAMETER Heading
    # The exact parsed level-two heading text, without Markdown heading markers.
    #
    # .EXAMPLE
    # Get-MarkdownLevelTwoSectionContext -MarkdownContext $objContext `
    #     -Heading 'Automated Review Loop'
    #
    # # Returns operative text and prose for the unique section.
    #
    # .EXAMPLE
    # Get-MarkdownLevelTwoSectionContext -MarkdownContext $objContext -Heading 'Missing'
    #
    # # Returns an empty section when the source has no matching heading.
    #
    # .INPUTS
    # None. You can't pipe objects to this function.
    #
    # .OUTPUTS
    # [pscustomobject] The section's text and parser-derived block context.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261224.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)]
        [pscustomobject] $MarkdownContext,

        [Parameter(Mandatory)]
        [string] $Heading
    )

    $arrMatchingHeadings = @(
        $MarkdownContext.LevelTwoHeadings |
            Where-Object {
                [string]::Equals($_.Text, $Heading, [StringComparison]::Ordinal)
            }
    )
    if ($arrMatchingHeadings.Count -ne 1) {
        return [pscustomobject]@{
            Text = ''
            ProseText = ''
            ProseBlocks = [pscustomobject[]]@()
            TopLevelListItems = [pscustomobject[]]@()
        }
    }

    $intSectionStart = $arrMatchingHeadings[0].Start
    $intSectionEnd = $MarkdownContext.SourceLines.Count
    foreach ($objHeading in $MarkdownContext.LevelTwoHeadings) {
        if ($objHeading.Start -gt $intSectionStart) {
            $intSectionEnd = $objHeading.Start
            break
        }
    }

    $listSectionLines = [Collections.Generic.List[string]]::new()
    for ($intLine = $intSectionStart; $intLine -lt $intSectionEnd; $intLine++) {
        if (-not $MarkdownContext.CodeBlockLines[$intLine]) {
            $listSectionLines.Add($MarkdownContext.SourceLines[$intLine])
        }
    }

    $listSectionProse = [Collections.Generic.List[string]]::new()
    foreach ($objProseBlock in $MarkdownContext.ProseBlocks) {
        if ($objProseBlock.Start -ge $intSectionStart -and
            $objProseBlock.End -le $intSectionEnd) {
            $listSectionProse.Add($objProseBlock.Text)
        }
    }

    return [pscustomobject]@{
        Text = $listSectionLines -join "`n"
        ProseText = $listSectionProse -join "`n"
        ProseBlocks = [pscustomobject[]]@(
            $MarkdownContext.ProseBlocks |
                Where-Object {
                    $_.Start -ge $intSectionStart -and $_.End -le $intSectionEnd
                }
        )
        TopLevelListItems = [pscustomobject[]]@(
            $MarkdownContext.TopLevelListItems |
                Where-Object {
                    $_.Start -ge $intSectionStart -and $_.End -le $intSectionEnd
                }
        )
    }
}

function Test-MetadataCalendarDatePair {
    # .SYNOPSIS
    # Tests one Version date and Last Updated date as a matching calendar date.
    #
    # .DESCRIPTION
    # Parses the hyphenated date with the invariant Gregorian calendar and
    # confirms that its compact form equals the Version date.
    #
    # .PARAMETER VersionDate
    # The compact yyyyMMdd date from Version metadata.
    #
    # .PARAMETER UpdatedDate
    # The yyyy-MM-dd date from Last Updated metadata.
    #
    # .EXAMPLE
    # Test-MetadataCalendarDatePair -VersionDate '20240229' `
    #     -UpdatedDate '2024-02-29'
    #
    # # Returns $true for the matching leap-day pair.
    #
    # .EXAMPLE
    # Test-MetadataCalendarDatePair -VersionDate '20230229' -UpdatedDate '2023-02-29'
    #
    # # Returns $false because the hyphenated date is invalid.
    #
    # .EXAMPLE
    # Test-MetadataCalendarDatePair -VersionDate '20240229' -UpdatedDate '2024-03-01'
    #
    # # Returns $false because the dates differ.
    #
    # .INPUTS
    # None. You can't pipe objects to this function.
    #
    # .OUTPUTS
    # [bool] $true when the hyphenated date is valid and its compact form
    # exactly matches VersionDate. $false for an invalid hyphenated date or
    # a different compact date.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261229.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)]
        [string] $VersionDate,

        [Parameter(Mandatory)]
        [string] $UpdatedDate
    )

    $objParsedDate = [datetime]::MinValue
    if (-not [datetime]::TryParseExact(
            $UpdatedDate,
            'yyyy-MM-dd',
            [System.Globalization.CultureInfo]::InvariantCulture,
            [System.Globalization.DateTimeStyles]::None,
            [ref] $objParsedDate
        )) {
        return $false
    }

    $strCompactDate = $objParsedDate.ToString(
        'yyyyMMdd',
        [System.Globalization.CultureInfo]::InvariantCulture
    )
    return [string]::Equals($strCompactDate, $VersionDate, [StringComparison]::Ordinal)
}

function ConvertTo-MetadataComparisonText {
    # .SYNOPSIS
    # Normalizes governed text for metadata-only comparison.
    #
    # .DESCRIPTION
    # Masks two validated header lines, then normalizes mechanical whitespace.
    #
    # .PARAMETER Content
    # The governed document text to normalize.
    #
    # .PARAMETER MetadataContext
    # The parser-validated document-level metadata context.
    #
    # .EXAMPLE
    # $strContent = @(
    #     '**Version:** 1.0.20261229.0'
    #     '- **Last Updated:** 2026-12-29'
    #     "One content line.$([char]9)"
    #     ''
    # ) -join [Environment]::NewLine
    # $objContext = [pscustomobject]@{ VersionLineIndex = 0; UpdatedLineIndex = 1 }
    # ConvertTo-MetadataComparisonText -Content $strContent -MetadataContext $objContext
    #
    # # Returns three lines joined with LF, without a trailing newline:
    # # **Version:** <metadata-version>
    # # - **Last Updated:** <metadata-date>
    # # One content line.
    #
    # .EXAMPLE
    # $strContent = "**Version:** 1.2.20261231.0" + [char]10 + '- **Last Updated:** 2026-12-31'
    # $objContext = [pscustomobject]@{ VersionLineIndex = 0; UpdatedLineIndex = 1 }
    # ConvertTo-MetadataComparisonText -Content $strContent -MetadataContext $objContext
    #
    # # Returns the version and date placeholders joined by LF and no trailing newline.
    #
    # .INPUTS
    # None.
    #
    # .OUTPUTS
    # [string] Comparison text with validated version and date placeholders
    # and normalized line endings and trailing whitespace. Preserves
    # significant Markdown line breaks. An invalid header index throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [string] $Content,

        [Parameter(Mandatory)]
        [pscustomobject] $MetadataContext
    )

    $arrNormalizedLines = [regex]::Split($Content, '\r\n|\r|\n')
    $intUpdatedLineIndex = [int]$MetadataContext.UpdatedLineIndex
    if ($intUpdatedLineIndex -lt 0 -or
        $intUpdatedLineIndex -ge $arrNormalizedLines.Count -or
        $arrNormalizedLines[$intUpdatedLineIndex] -cnotmatch
        '^- \*\*Last Updated:\*\* \d{4}-\d{2}-\d{2}$') {
        throw 'The metadata comparison received an invalid header field index.'
    }
    $intVersionLineIndex = [int]$MetadataContext.VersionLineIndex
    if ($intVersionLineIndex -ge 0) {
        if ($intVersionLineIndex -ge $arrNormalizedLines.Count -or
            $arrNormalizedLines[$intVersionLineIndex] -cnotmatch
            '^\*\*Version:\*\* \d+\.\d+\.\d{8}\.\d+$') {
            throw 'The metadata comparison received an invalid Version field index.'
        }
        $arrNormalizedLines[$intVersionLineIndex] = '**Version:** <metadata-version>'
    }
    $arrNormalizedLines[$intUpdatedLineIndex] = '- **Last Updated:** <metadata-date>'

    $listNormalizedLines = [Collections.Generic.List[string]]::new()
    foreach ($strLine in $arrNormalizedLines) {
        if ($strLine -match ' {2,}$') {
            $listNormalizedLines.Add($strLine)
        } else {
            $listNormalizedLines.Add($strLine.TrimEnd([char[]] @(' ', "`t")))
        }
    }
    while ($listNormalizedLines.Count -gt 0 -and
        $listNormalizedLines[$listNormalizedLines.Count - 1].Length -eq 0) {
        $listNormalizedLines.RemoveAt($listNormalizedLines.Count - 1)
    }

    return $listNormalizedLines -join "`n"
}

function Get-PublishedEndpointLastUpdatedFailure {
    # .SYNOPSIS
    # Validates metadata and freshness with an optional Version field.
    #
    # .DESCRIPTION
    # Validates Last Updated and any present Version. A newly introduced
    # Version uses revision zero while retaining the actual parent for date
    # and rendered-content checks; optional removal also retains that parent.
    # Cleanup preserves any primary parsing or validation exception. A cleanup
    # failure propagates when no primary exception is pending.
    #
    # .PARAMETER Name
    # The fixture or document name to use in diagnostics.
    #
    # .PARAMETER CurrentContent
    # The exact content at the current event revision.
    #
    # .PARAMETER BaseContent
    # The exact content at the comparison revision. Null means no parent;
    # empty text is invalid when a published parent exists.
    #
    # .PARAMETER TrustedEventUtcDate
    # The authenticated event date in UTC.
    #
    # .PARAMETER RequireCurrentMaximumDateForRenderedChange
    # Requires changed rendered content to use the latest allowed current date.
    #
    # .PARAMETER CurrentParseReuse
    # Optional private structural slot for current content. Parsing may retain,
    # replace or clear the snapshot and update the shared retention count.
    # An identical successful parse may reuse a valid retained snapshot as a
    # defensive copy. Changed or failed parses can release that entry.
    # Metadata checks run anew.
    #
    # .PARAMETER ParentParseReuse
    # Optional private structural slot for prior content. Parsing may retain,
    # replace or clear the snapshot and update the shared retention count.
    # An identical successful parse may reuse a valid retained snapshot as a
    # defensive copy. Changed or failed parses can release that entry.
    # Metadata checks run anew.
    #
    # .EXAMPLE
    # Get-PublishedEndpointLastUpdatedFailure @hashtableArguments
    #
    # # Set CurrentContent and BaseContent to the same valid versioned text,
    # # and set TrustedEventUtcDate to an empty string. Success writes no output.
    #
    # .EXAMPLE
    # Get-PublishedEndpointLastUpdatedFailure -Name 'fixture.md' -CurrentContent $strValidDocument `
    #     -BaseContent '' -TrustedEventUtcDate ''
    # # Writes 'fixture.md parent content must not be empty when a published baseline entry exists.'
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] Zero or more diagnostics describing invalid metadata, dates, or transitions.
    # Writes no output on success. Parser or cleanup errors can throw.
    # When both fail, only the original error propagates.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 2.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][string] $Name,
        [Parameter(Mandatory)][string] $CurrentContent,
        [Parameter()][AllowNull()][object] $BaseContent,
        [Parameter(Mandatory)][AllowEmptyString()][string] $TrustedEventUtcDate,
        [Parameter()][bool] $RequireCurrentMaximumDateForRenderedChange = $false,

        [Parameter()][AllowNull()][object] $CurrentParseReuse,
        [Parameter()][AllowNull()][object] $ParentParseReuse
    )

    if ($null -ne $BaseContent -and $BaseContent -isnot [string]) {
        Write-Output "$Name parent content must be text when a published baseline entry exists."
        return
    }
    if ($BaseContent -is [string] -and $BaseContent.Length -eq 0) {
        Write-Output "$Name parent content must not be empty when a published baseline entry exists."
        return
    }

    $boolOwnParseReuse = $null -eq $CurrentParseReuse -and $null -eq $ParentParseReuse
    $objReusePrimaryFailure = $null
    try {
        if ($boolOwnParseReuse) {
            $CurrentParseReuse = Get-MarkdownParseReuseSlot -ErrorAction Stop
            $ParentParseReuse = Get-MarkdownParseReuseSlot -ErrorAction Stop -Budget $CurrentParseReuse.Budget
        }
        $objCurrentMetadata = Get-DocumentMetadataContext -ErrorAction Stop `
            -Content $CurrentContent -RequiresVersion $false -ReuseSlot $CurrentParseReuse
        if ($null -ne $objCurrentMetadata.Failure) {
            Write-Output "$Name $($objCurrentMetadata.Failure)"
            return
        }
        $strCurrentDate = $objCurrentMetadata.UpdatedDate
        if (-not (Test-MetadataCalendarDatePair -ErrorAction Stop `
                    -VersionDate $strCurrentDate.Replace('-', '') `
                    -UpdatedDate $strCurrentDate)) {
            Write-Output "$Name Last Updated must contain one real calendar date."
            return
        }
        if ([string]::CompareOrdinal(
                $strCurrentDate, $script:strMaximumMetadataUtcDate) -gt 0) {
            Write-Output "$Name Last Updated is later than trusted UTC."
            return
        }

        $boolRenderedContentChanged = $true
        $objBaseMetadata = $null
        if ($null -ne $BaseContent) {
            $objBaseMetadata = Get-DocumentMetadataContext -ErrorAction Stop `
                -Content $BaseContent -RequiresVersion $false -ReuseSlot $ParentParseReuse
            if ($null -ne $objBaseMetadata.Failure) {
                Write-Output "The parent of $Name $($objBaseMetadata.Failure)"
                return
            }
            $strBaseDate = $objBaseMetadata.UpdatedDate
            if (-not (Test-MetadataCalendarDatePair -ErrorAction Stop `
                        -VersionDate $strBaseDate.Replace('-', '') `
                        -UpdatedDate $strBaseDate)) {
                Write-Output "The parent of $Name Last Updated must contain one real calendar date."
                return
            }
            $strCurrentComparison = ConvertTo-MetadataComparisonText -ErrorAction Stop -Content $CurrentContent `
                -MetadataContext $objCurrentMetadata
            $strBaseComparison = ConvertTo-MetadataComparisonText -ErrorAction Stop -Content $BaseContent `
                -MetadataContext $objBaseMetadata
            $boolRenderedContentChanged = -not [string]::Equals(
                $strCurrentComparison,
                $strBaseComparison,
                [StringComparison]::Ordinal
            )
            if ([string]::CompareOrdinal(
                    $strCurrentDate,
                    $strBaseDate
                ) -lt 0) {
                Write-Output (
                    "$Name Last Updated must not move backward from " +
                    "$strBaseDate to $strCurrentDate."
                )
                return
            }
        }
        if ($null -ne $objBaseMetadata -and $null -ne $objBaseMetadata.VersionDate -and
            $null -eq $objCurrentMetadata.VersionDate) {
            Write-Output @(Get-PublishedEndpointMetadataFailure -ErrorAction Stop -Name "The parent of $Name" `
                    -CurrentContent $BaseContent -ParentContent $null -ExpectedUtcDate '' `
                    -IsNewDocumentTransition $false -RequireExpectedUtcDateForRenderedChange $false `
                    -CurrentParseReuse $ParentParseReuse)
        }
        if ($null -ne $objCurrentMetadata.VersionDate) {
            $objVersionParentContent = $null
            if ($null -ne $objBaseMetadata -and $null -ne $objBaseMetadata.VersionDate) {
                $objVersionParentContent = $BaseContent
            }
            # Null here describes only the new Version tuple. The actual parent
            # has already passed Last Updated and rendered-comparison checks above.
            Write-Output @(Get-PublishedEndpointMetadataFailure -ErrorAction Stop -Name $Name `
                    -CurrentContent $CurrentContent -ParentContent $objVersionParentContent `
                    -ExpectedUtcDate '' -IsNewDocumentTransition ($null -eq $objVersionParentContent) `
                    -RequireExpectedUtcDateForRenderedChange $false `
                    -CurrentParseReuse $CurrentParseReuse `
                    -ParentParseReuse $(if ($null -ne $objVersionParentContent) {
                        $ParentParseReuse
                    } else {
                        $null
                    }))
        }
        if (-not $boolRenderedContentChanged) {
            return
        }
        if (-not [string]::IsNullOrEmpty($TrustedEventUtcDate) -and
            -not [string]::Equals($strCurrentDate, $TrustedEventUtcDate, [StringComparison]::Ordinal)) {
            Write-Output (
                "$Name Last Updated must be $TrustedEventUtcDate after the current " +
                'event input changes rendered content.'
            )
        } elseif ($RequireCurrentMaximumDateForRenderedChange -and
            -not $TrustedEventUtcDate -and
            $strCurrentDate -cne $script:strMaximumMetadataUtcDate) {
            Write-Output (
                "$Name Last Updated must be $script:strMaximumMetadataUtcDate " +
                'after a rendered-content change without a trusted event date.'
            )
        }
    } catch {
        $objReusePrimaryFailure = $_
        throw
    } finally {
        if ($boolOwnParseReuse) {
            foreach ($objSlot in @($CurrentParseReuse, $ParentParseReuse)) {
                try {
                    Clear-MarkdownParseReuseSlot -Slot $objSlot -ErrorAction Stop
                } catch {
                    if ($null -eq $objReusePrimaryFailure) {
                        throw
                    }
                }
            }
        }
    }
}

function Get-MarkdownParserBootstrapFailure {
    # .SYNOPSIS
    # Reports a missing locked Markdown parser bootstrap.
    #
    # .DESCRIPTION
    # Checks for the Markdown parser package manifest in the pinned root
    # node_modules install. A missing manifest produces one install diagnostic.
    #
    # .PARAMETER RepositoryRootPath
    # The absolute path of the trusted Git repository.
    #
    # .EXAMPLE
    # $arrFailures = @(Get-MarkdownParserBootstrapFailure -RepositoryRootPath $strInstalledRoot)
    #
    # # Count is 0 when the locked parser package manifest is present.
    #
    # .EXAMPLE
    # $arrFailures = @(Get-MarkdownParserBootstrapFailure -RepositoryRootPath $strRootWithoutDependencies)
    #
    # # Count is 1. The diagnostic gives the locked dependency install command.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] One diagnostic if the parser package manifest is missing.
    # Returns no output when the manifest is present. Path validation can throw.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261229.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param([Parameter(Mandatory)][string] $RepositoryRootPath)

    $strMarkdownParserPath = Get-WindowsSafeRepositoryPath `
        -RepositoryRootPath $RepositoryRootPath `
        -RepositoryRelativePath 'node_modules/markdown-it/package.json'
    if (-not (Test-Path -LiteralPath $strMarkdownParserPath -PathType Leaf)) {
        Write-Output (
            'Locked Node.js dependencies are missing. Run ' +
            '`node .github/workflows/NpmTools.mjs install` before pre-commit validation.'
        )
    }
}

function Test-RecursivePersonalMemoryIgnoreContract {
    # .SYNOPSIS
    # Proves an all-depth personal-memory exclusion in the root ignore file.
    #
    # .DESCRIPTION
    # Supports a root-only tracked ignore inventory. A canonical recursive
    # exclusion must follow every negation; native Git probes remain separate.
    # Nested or case-alias ignore files invalidate this bounded proof.
    #
    # .PARAMETER GitIgnoreContent
    # The exact root .gitignore text, not user-local exclusion configuration.
    #
    # .PARAMETER TrackedPath
    # The complete bounded candidate tracked-path inventory.
    #
    # .EXAMPLE
    # Test-RecursivePersonalMemoryIgnoreContract -GitIgnoreContent 'CLAUDE.local.md' `
    #     -TrackedPath @('.gitignore')
    #
    # # Returns $true for the recursive exclusion with only the canonical root
    # # ignore file tracked.
    #
    # .EXAMPLE
    # Test-RecursivePersonalMemoryIgnoreContract -GitIgnoreContent 'CLAUDE.local.md' `
    #     -TrackedPath @()
    #
    # # Returns $false because the inventory lacks the canonical root ignore file.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [bool] $true when the tracked inventory has the canonical root ignore
    # file and no other ignore file and a supported recursive exclusion
    # follows any negations. $false when any of these checks fails.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261229.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)][AllowEmptyString()][string] $GitIgnoreContent,
        [Parameter(Mandatory)][AllowEmptyCollection()][string[]] $TrackedPath
    )

    if (-not (Test-OrdinalStringArrayMembership -Value $TrackedPath -Candidate '.gitignore')) {
        return $false
    }
    foreach ($strTrackedPath in $TrackedPath) {
        $strIgnoreName = $strTrackedPath.Substring($strTrackedPath.LastIndexOf([char]'/') + 1)
        if ([string]::Equals($strIgnoreName, '.gitignore', [StringComparison]::OrdinalIgnoreCase) -and
            -not [string]::Equals($strTrackedPath, '.gitignore', [StringComparison]::Ordinal)) {
            return $false
        }
    }
    $boolRecursiveExclusion = $false
    foreach ($strRawLine in ($GitIgnoreContent -split '\r?\n')) {
        # Git ignores unescaped trailing spaces; leading spaces remain literal.
        $strLine = $strRawLine.TrimEnd([char]' ')
        if (Test-OrdinalStringArrayMembership `
                -Value @('CLAUDE.local.md', '**/CLAUDE.local.md') -Candidate $strLine) {
            $boolRecursiveExclusion = $true
        } elseif ($strLine.Length -gt 1 -and
            $strLine.StartsWith('!', [StringComparison]::Ordinal)) {
            $boolRecursiveExclusion = $false
        }
    }
    return $boolRecursiveExclusion
}

function Assert-NewFixtureOutputWriteability {
    # .SYNOPSIS
    # Tests whether an exact unused fixture path can hold an output file.
    #
    # .DESCRIPTION
    # Exclusively creates the temporary probe file and writes one byte. After
    # creation, attempts to close and delete it even when the write fails.
    # Reports the first failure and attaches later close or delete failures
    # to its exception data. A failed create leaves any existing item alone.
    #
    # .PARAMETER Path
    # The absolute literal probe path. The fixture checks the location before
    # calling and selects an unused leaf at that location.
    #
    # .PARAMETER FailureMessage
    # When supplied, wraps a create, write or close failure in an IOException
    # with this message and the original exception as its cause. A standalone
    # deletion failure propagates directly.
    #
    # .EXAMPLE
    # Assert-NewFixtureOutputWriteability -Path $strUnusedProbePath
    #
    # # On success, leaves the tested destination absent.
    #
    # .EXAMPLE
    # Assert-NewFixtureOutputWriteability -Path $strExistingFile -FailureMessage 'Could not create the fixture probe.'
    #
    # # An existing file triggers an IOException with the supplied message and the create error as its cause.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. Returns after a successful probe or throws on failure.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][string] $Path,
        [Parameter()][string] $FailureMessage
    )

    $strResolvedProbePath = Resolve-ExactFixtureFileSystemPath -Path $Path
    $objProbeDeleteFailure = $null
    try {
        $objProbe = [IO.File]::Open($strResolvedProbePath, [IO.FileMode]::CreateNew,
            [IO.FileAccess]::Write, [IO.FileShare]::None)
        $objProbeWriteFailure = $null
        try {
            $objProbe.WriteByte(0)
        } catch {
            $objProbeWriteFailure = $_
            throw
        } finally {
            $objProbeDisposeFailure = $null
            try {
                $objProbe.Dispose()
            } catch {
                $objProbeDisposeFailure = $_
            }
            try {
                [IO.File]::Delete($strResolvedProbePath)
            } catch {
                $objProbeDeleteFailure = $_
            }
            if ($null -ne $objProbeWriteFailure) {
                if ($null -ne $objProbeDisposeFailure) {
                    Write-AgentInstructionFailureDetail -Failure $objProbeWriteFailure.Exception -Name 'FixtureProbeDisposeFailure' `
                        -Value $objProbeDisposeFailure.Exception
                }
                if ($null -ne $objProbeDeleteFailure) {
                    Write-AgentInstructionFailureDetail -Failure $objProbeWriteFailure.Exception -Name 'FixtureProbeDeleteFailure' `
                        -Value $objProbeDeleteFailure.Exception
                }
            } elseif ($null -ne $objProbeDisposeFailure) {
                if ($null -ne $objProbeDeleteFailure) {
                    Write-AgentInstructionFailureDetail -Failure $objProbeDisposeFailure.Exception -Name 'FixtureProbeDeleteFailure' `
                        -Value $objProbeDeleteFailure.Exception
                }
                throw $objProbeDisposeFailure
            }
        }
    } catch {
        if (-not [string]::IsNullOrEmpty($FailureMessage)) {
            throw [IO.IOException]::new($FailureMessage, $_.Exception)
        }
        throw
    }
    if ($null -ne $objProbeDeleteFailure) {
        throw $objProbeDeleteFailure
    }
}

function Test-GitIgnorePathEffective {
    # .SYNOPSIS
    # Tests whether a Git ignore rule excludes one exact path.
    #
    # .DESCRIPTION
    # Evaluates the supplied ignore rules against one exact repository-relative path
    # through a bounded Git process inside a protected owned fixture.
    # Removes only that fixture. A failed or timed-out Git operation throws.
    #
    # .PARAMETER GitIgnoreContent
    # The exact .gitignore text to evaluate.
    #
    # .PARAMETER RepositoryRelativePath
    # The canonical repository-relative path to inspect.
    #
    # .EXAMPLE
    # Test-GitIgnorePathEffective -GitIgnoreContent '/docs/draft.md' -RepositoryRelativePath 'docs/draft.md'
    #
    # # Returns true because the supplied rule matches the exact candidate path.
    #
    # .EXAMPLE
    # Test-GitIgnorePathEffective -GitIgnoreContent '/docs/draft.md' -RepositoryRelativePath 'docs/public.md'
    #
    # # Returns false because the supplied rule names a different file.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [bool] True when the supplied rules ignore the path. False if no rule ignores it.
    # Invalid input or a failed Git operation throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.1.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string] $GitIgnoreContent,

        [Parameter(Mandatory)]
        [string] $RepositoryRelativePath
    )

    if ($RepositoryRelativePath.StartsWith('-', [StringComparison]::Ordinal) -or
        [IO.Path]::IsPathRooted($RepositoryRelativePath) -or
        $RepositoryRelativePath -match '(^|/)\.\.?(/|$)' -or
        $RepositoryRelativePath.Contains('\', [StringComparison]::Ordinal)) {
        throw 'The effective-ignore probe path is invalid.'
    }

    Write-Verbose 'Preparing the effective Git ignore fixture.'
    $objIgnoreDirectory = New-ProtectedAgentTestDirectory -Role 'IntegrationFixtures'
    $objPrimaryFixtureFailure = $null
    try {
        $strFixtureRoot = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($objIgnoreDirectory.Path, 'fixture'))
        [void][IO.Directory]::CreateDirectory($strFixtureRoot)
        $objUtf8WithoutBom = [Text.UTF8Encoding]::new($false)
        $strIgnorePath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, '.gitignore'))
        $strEmptyExcludesPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, 'empty-excludes'))
        # Probe both absolute paths in this owned fixture before writing either output.
        foreach ($strOutputPath in @($strIgnorePath, $strEmptyExcludesPath)) {
            Assert-NewFixtureOutputWriteability -ErrorAction Stop -Path $strOutputPath
            if (Test-Path -LiteralPath $strOutputPath -ErrorAction Stop) {
                throw 'The effective-ignore output probe remained after deletion.'
            }
        }
        [IO.File]::WriteAllText(
            $strIgnorePath,
            $GitIgnoreContent,
            $objUtf8WithoutBom
        )
        [IO.File]::WriteAllText($strEmptyExcludesPath, '', $objUtf8WithoutBom)
        & git -C $strFixtureRoot init --quiet --template=
        if ($LASTEXITCODE -ne 0) {
            throw 'Could not initialize the effective-ignore fixture.'
        }
        Write-Verbose 'Checking the supplied rules with bounded Git output.'
        $objGitStartInfo = [Diagnostics.ProcessStartInfo]::new('git')
        $objGitStartInfo.UseShellExecute = $false
        $objGitStartInfo.CreateNoWindow = $true
        $objGitStartInfo.RedirectStandardOutput = $true
        $objGitStartInfo.RedirectStandardError = $true
        $arrGitArguments = @(
            '-C', $strFixtureRoot, '-c', "core.excludesFile=$strEmptyExcludesPath",
            'check-ignore', '--no-index', '--quiet', '--', $RepositoryRelativePath
        )
        foreach ($strGitArgument in $arrGitArguments) {
            $objGitStartInfo.ArgumentList.Add($strGitArgument)
        }
        $objGitProcess = [Diagnostics.Process]::new()
        $objGitProcess.StartInfo = $objGitStartInfo
        $objGitResult = Read-BoundedProcessData -ErrorAction Stop -Process $objGitProcess -MaximumBytes 1 `
            -TimeoutMilliseconds 10000 -DisplayName 'Git effective-ignore probe'
        $intCheckIgnoreExitCode = $objGitResult.ExitCode
        if ($intCheckIgnoreExitCode -eq 0) {
            return $true
        }
        if ($intCheckIgnoreExitCode -eq 1) {
            return $false
        }
        throw 'Git could not evaluate the proposed ignore rules.'
    } catch {
        $objPrimaryFixtureFailure = $_
        throw
    } finally {
        Remove-ProtectedAgentTestFixture -Directory $objIgnoreDirectory -ChildName 'fixture' `
            -PrimaryFailure $objPrimaryFixtureFailure -Confirm:$false -WhatIf:$false
    }
}

function ConvertTo-OrdinalAsciiLowercase {
    # .SYNOPSIS
    # Lowercases only ASCII uppercase characters in a string.
    #
    # .DESCRIPTION
    # Preserves all non-ASCII UTF-16 code units. This supports ordinal,
    # case-insensitive matching for policy names that contain ASCII only.
    #
    # .PARAMETER Value
    # The string to transform. An empty string is valid.
    #
    # .EXAMPLE
    # ConvertTo-OrdinalAsciiLowercase -Value 'GEMINI.md'
    #
    # # Returns 'gemini.md'.
    #
    # .EXAMPLE
    # ConvertTo-OrdinalAsciiLowercase -Value ('GEM' + [char]0x0130 + 'NI.md')
    #
    # # Preserves U+0130 and changes only ASCII uppercase characters.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] The input string with only ASCII A through Z changed to a through z.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261223.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string] $Value
    )

    $arrCharacters = $Value.ToCharArray()
    for ($intIndex = 0; $intIndex -lt $arrCharacters.Length; $intIndex++) {
        $intCharacterCode = [int]$arrCharacters[$intIndex]
        if ($intCharacterCode -ge 65 -and $intCharacterCode -le 90) {
            $arrCharacters[$intIndex] = [char]($intCharacterCode + 32)
        }
    }
    return (-join $arrCharacters)
}

function Test-ProhibitedClaudeLocalPath {
    # .SYNOPSIS
    # Tests whether a tracked path is prohibited operative local Claude memory.
    #
    # .DESCRIPTION
    # Classifies one repository-relative path under the prohibited Claude local-memory policy.
    #
    # .PARAMETER RepositoryRelativePath
    # The canonical repository-relative path to inspect.
    #
    # .EXAMPLE
    # Test-ProhibitedClaudeLocalPath -RepositoryRelativePath 'docs/CLAUDE.local.md'
    #
    # # Returns $true because the nested path has the prohibited basename.
    #
    # .EXAMPLE
    # Test-ProhibitedClaudeLocalPath -RepositoryRelativePath 'docs/CLAUDE.md'
    #
    # # Returns $false because CLAUDE.md is a different basename.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [System.Boolean] True when the condition in the synopsis is satisfied; otherwise false.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261229.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([bool])]
    param([Parameter(Mandatory)][string] $RepositoryRelativePath)

    $strOrdinalAsciiLowerPath = ConvertTo-OrdinalAsciiLowercase -Value $RepositoryRelativePath
    return $strOrdinalAsciiLowerPath -cmatch '^(?:[^/]+/)*claude\.local\.md$'
}

function Test-OrdinalStringArrayMembership {
    # .SYNOPSIS
    # Tests exact or ordinal case-insensitive string membership.
    #
    # .DESCRIPTION
    # Uses an explicit ordinal comparer for string identity. The optional
    # case-insensitive mode uses ordinal casing rules and does not use linguistic
    # equivalence.
    #
    # .PARAMETER Value
    # The string values to inspect. The collection may be empty.
    #
    # .PARAMETER Candidate
    # The string to find.
    #
    # .PARAMETER IgnoreCase
    # Uses ordinal case-insensitive comparison.
    #
    # .EXAMPLE
    # Test-OrdinalStringArrayMembership -Value @('AGENTS.md') -Candidate 'AGENTS.md'
    #
    # # Returns $true because the strings are ordinally equal.
    #
    # .EXAMPLE
    # Test-OrdinalStringArrayMembership -Value @('AGENTS.md') -Candidate 'agents.md' -IgnoreCase
    #
    # # Returns $true because only letter casing differs.
    #
    # .EXAMPLE
    # Test-OrdinalStringArrayMembership -Value @('AGENTS.md') -Candidate 'agents.md'
    #
    # # Returns $false because ordinal identity is case-sensitive by default.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [bool] True when the candidate matches a value under the selected ordinal
    # comparison; otherwise, false.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261225.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [string[]] $Value,

        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string] $Candidate,

        [Parameter()]
        [switch] $IgnoreCase
    )

    $objComparer = if ($IgnoreCase) {
        [System.StringComparer]::OrdinalIgnoreCase
    } else {
        [System.StringComparer]::Ordinal
    }
    $setValues = [System.Collections.Generic.HashSet[string]]::new($objComparer)
    foreach ($strValue in $Value) {
        if ($null -ne $strValue) {
            [void]$setValues.Add($strValue)
        }
    }
    return $setValues.Contains($Candidate)
}

function Test-OrdinalStringArraySequenceEqual {
    # .SYNOPSIS
    # Tests whether two string arrays have the same ordinal items in order.
    #
    # .DESCRIPTION
    # Compares both array length and each item with ordinal string equality.
    #
    # .PARAMETER Left
    # The first ordered string array. The collection may be empty.
    #
    # .PARAMETER Right
    # The second ordered string array. The collection may be empty.
    #
    # .EXAMPLE
    # Test-OrdinalStringArraySequenceEqual -Left @('a.md', 'b.md') -Right @('a.md', 'b.md')
    #
    # # Returns $true because both arrays contain the same ordinal strings in order.
    #
    # .EXAMPLE
    # Test-OrdinalStringArraySequenceEqual -Left @('README.md') -Right @('READ' + [char]0x200B + 'ME.md')
    #
    # # Returns $false because the path strings differ by U+200B.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [bool] True when both arrays contain the same ordinal strings in the same
    # order; otherwise, false.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261223.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [string[]] $Left,

        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [string[]] $Right
    )

    if ($Left.Count -ne $Right.Count) {
        return $false
    }
    for ($intIndex = 0; $intIndex -lt $Left.Count; $intIndex++) {
        if (-not [string]::Equals(
                $Left[$intIndex],
                $Right[$intIndex],
                [System.StringComparison]::Ordinal
            )) {
            return $false
        }
    }
    return $true
}

function Test-GovernedInstructionPath {
    # .SYNOPSIS
    # Tests whether a repository-relative path is a governed instruction path.
    #
    # .DESCRIPTION
    # Matches an exact governed root path or a supported recursive instruction
    # family. The comparison is ordinal and case-sensitive. A case-folded
    # near-match is handled by Test-GovernedInstructionPathCaseMismatch.
    #
    # .PARAMETER RepositoryRelativePath
    # The slash-separated repository-relative path to classify.
    #
    # .PARAMETER GovernedRootPaths
    # The exact governed root instruction paths. The collection may be empty.
    #
    # .EXAMPLE
    # Test-GovernedInstructionPath `
    #     -RepositoryRelativePath 'tools/CLAUDE.md' `
    #     -GovernedRootPaths @('AGENTS.md', 'CLAUDE.md')
    #
    # # Returns $true because nested CLAUDE.md files are governed.
    #
    # .EXAMPLE
    # Test-GovernedInstructionPath `
    #     -RepositoryRelativePath 'docs/readme.md' `
    #     -GovernedRootPaths @('AGENTS.md', 'CLAUDE.md')
    #
    # # Returns $false because the path is not a governed family or exact root.
    #
    # .INPUTS
    # None. You can't pipe objects to this function.
    #
    # .OUTPUTS
    # [bool] True for an exact governed root or recursive governed instruction
    # family; otherwise, false.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261223.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)]
        [string] $RepositoryRelativePath,

        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [string[]] $GovernedRootPaths
    )

    return (
        (Test-OrdinalStringArrayMembership -Value $GovernedRootPaths -Candidate $RepositoryRelativePath) -or
        $RepositoryRelativePath -cmatch `
            '^(?:(?!\.\.?/)[^/]+/)*GEMINI\.md$' -or
        $RepositoryRelativePath -cmatch `
            '^(?:[^/]+/)*AGENTS(?:\.override)?\.md$' -or
        $RepositoryRelativePath -cmatch `
            '^(?:[^/]+/)*CLAUDE\.md$' -or
        $RepositoryRelativePath -cmatch `
            '^\.github/instructions/(?:[^/]+/)*[^/]+\.instructions\.md$' -or
        $RepositoryRelativePath -cmatch `
            '^\.cursor/rules/(?:[^/]+/)*[^/]+\.mdc$' -or
        $RepositoryRelativePath -cmatch `
            '^\.claude/rules/(?:[^/]+/)*[^/]+\.md$'
    )
}

function Test-GovernedInstructionPathCaseMismatch {
    # .SYNOPSIS
    # Detects noncanonical casing of one governed instruction path.
    #
    # .DESCRIPTION
    # Compares one path with the governed root paths.
    #
    # .PARAMETER RepositoryRelativePath
    # The canonical repository-relative path to inspect.
    #
    # .PARAMETER GovernedRootPaths
    # The canonical governed root instruction paths.
    #
    # .EXAMPLE
    # Test-GovernedInstructionPathCaseMismatch -RepositoryRelativePath 'agents.md' `
    #     -GovernedRootPaths @('AGENTS.md')
    #
    # # Returns $true for a case variant of a governed root.
    #
    # .EXAMPLE
    # Test-GovernedInstructionPathCaseMismatch -RepositoryRelativePath 'AGENTS.md' `
    #     -GovernedRootPaths @('AGENTS.md')
    #
    # # Returns $false for the exact governed root.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [System.Boolean] True when the condition in the synopsis is satisfied; otherwise false.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261229.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)]
        [string] $RepositoryRelativePath,

        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [string[]] $GovernedRootPaths
    )

    if (Test-GovernedInstructionPath `
            -RepositoryRelativePath $RepositoryRelativePath `
            -GovernedRootPaths $GovernedRootPaths) {
        return $false
    }
    $strOrdinalAsciiLowerPath = ConvertTo-OrdinalAsciiLowercase -Value $RepositoryRelativePath
    $hashtableRootCaseMismatchArguments = @{
        Value = $GovernedRootPaths
        Candidate = $RepositoryRelativePath
        IgnoreCase = $true
    }
    $boolGovernedRootCaseMismatch =
        Test-OrdinalStringArrayMembership @hashtableRootCaseMismatchArguments
    return (
        $boolGovernedRootCaseMismatch -or
        $strOrdinalAsciiLowerPath -cmatch '^(?:(?!\.\.?/)[^/]+/)*gemini\.md$' -or
        $strOrdinalAsciiLowerPath -cmatch '^(?:[^/]+/)*agents(?:\.override)?\.md$' -or
        $strOrdinalAsciiLowerPath -cmatch '^(?:[^/]+/)*claude\.md$' -or
        $strOrdinalAsciiLowerPath -cmatch '^\.github/instructions/(?:[^/]+/)*[^/]+\.instructions\.md$' -or
        $strOrdinalAsciiLowerPath -cmatch '^\.cursor/rules/(?:[^/]+/)*[^/]+\.mdc$' -or
        $strOrdinalAsciiLowerPath -cmatch '^\.claude/rules/(?:[^/]+/)*[^/]+\.md$'
    )
}

function Test-ExactPathCaseMismatch {
    # .SYNOPSIS
    # Detects noncanonical casing of one path from an exact reviewed set.
    #
    # .DESCRIPTION
    # Compares one path with an exact reviewed path set.
    #
    # .PARAMETER RepositoryRelativePath
    # The canonical repository-relative path to inspect.
    #
    # .PARAMETER CanonicalPaths
    # The exact canonical paths accepted by the policy.
    #
    # .EXAMPLE
    # Test-ExactPathCaseMismatch -RepositoryRelativePath 'docs/guide.md' `
    #     -CanonicalPaths @('docs/Guide.md')
    #
    # # Returns $true for the case variant.
    #
    # .EXAMPLE
    # Test-ExactPathCaseMismatch -RepositoryRelativePath 'docs/Guide.md' `
    #     -CanonicalPaths @('docs/Guide.md')
    #
    # # Returns $false for the canonical spelling.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [System.Boolean] True when the condition in the synopsis is satisfied; otherwise false.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261229.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)]
        [string] $RepositoryRelativePath,

        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [string[]] $CanonicalPaths
    )

    return (
        (Test-OrdinalStringArrayMembership -Value $CanonicalPaths -Candidate $RepositoryRelativePath -IgnoreCase) -and
        -not (Test-OrdinalStringArrayMembership -Value $CanonicalPaths -Candidate $RepositoryRelativePath)
    )
}

function Test-GovernedInstructionInventoryPath {
    # .SYNOPSIS
    # Selects paths for the closed-world governed instruction inventory.
    #
    # .DESCRIPTION
    # Includes canonical governed instructions, their case variants, prohibited
    # local Claude memory files, and case variants of the exact push paths.
    # A canonical push path is included only when another condition selects it.
    #
    # .PARAMETER RepositoryRelativePath
    # The canonical repository-relative path to inspect.
    #
    # .EXAMPLE
    # Test-GovernedInstructionInventoryPath -RepositoryRelativePath 'AGENTS.md'
    #
    # # Returns $true for the governed root instruction file.
    #
    # .EXAMPLE
    # Test-GovernedInstructionInventoryPath -RepositoryRelativePath 'docs/guide.md'
    #
    # # Returns $false for an unrelated document path.
    #
    # .EXAMPLE
    # Test-GovernedInstructionInventoryPath -RepositoryRelativePath 'Package.json'
    #
    # # Returns $true because the configured push path 'package.json' has different casing.
    #
    # .EXAMPLE
    # Test-GovernedInstructionInventoryPath -RepositoryRelativePath 'package.json'
    #
    # # Returns $false because the canonical push path does not otherwise match the inventory rules.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [bool] True for any inventory condition in the description. Otherwise false.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261229.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)]
        [string] $RepositoryRelativePath
    )

    return (
        (Test-ProhibitedClaudeLocalPath `
            -RepositoryRelativePath $RepositoryRelativePath) -or
        (Test-GovernedInstructionPath `
            -RepositoryRelativePath $RepositoryRelativePath `
            -GovernedRootPaths $script:arrGovernedInstructionRootPaths) -or
        (Test-GovernedInstructionPathCaseMismatch `
            -RepositoryRelativePath $RepositoryRelativePath `
            -GovernedRootPaths $script:arrGovernedInstructionRootPaths) -or
        (Test-ExactPathCaseMismatch `
            -RepositoryRelativePath $RepositoryRelativePath `
            -CanonicalPaths $script:arrPushGovernedExactPaths)
    )
}

function Test-AgentInstructionWorkflowPath {
    # .SYNOPSIS
    # Tests whether one exact changed path requires agent validation.
    #
    # .DESCRIPTION
    # Selects changes under the decision-record directory, prohibited local
    # Claude memory files, governed instruction names and directory families,
    # exact push paths, and the applicable case variants of governed or push paths.
    #
    # .PARAMETER RepositoryRelativePath
    # The canonical repository-relative path to inspect.
    #
    # .EXAMPLE
    # Test-AgentInstructionWorkflowPath -RepositoryRelativePath 'AGENTS.md'
    #
    # # Returns $true for the governed root instruction file.
    #
    # .EXAMPLE
    # Test-AgentInstructionWorkflowPath -RepositoryRelativePath 'docs/guide.md'
    #
    # # Returns $false for an unrelated document path.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [bool] True for a path selected by any condition in the description. Otherwise false.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261229.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)]
        [string] $RepositoryRelativePath
    )

    return (
        (Test-ProhibitedClaudeLocalPath `
            -RepositoryRelativePath $RepositoryRelativePath) -or
        $RepositoryRelativePath -cmatch $script:strDecisionRecordDirectoryPathPattern -or
        (Test-OrdinalStringArrayMembership -Value $script:arrPushGovernedExactPaths -Candidate $RepositoryRelativePath) -or
        (Test-ExactPathCaseMismatch `
            -RepositoryRelativePath $RepositoryRelativePath `
            -CanonicalPaths $script:arrPushGovernedExactPaths) -or
        (Test-GovernedInstructionPath `
            -RepositoryRelativePath $RepositoryRelativePath `
            -GovernedRootPaths $script:arrGovernedInstructionRootPaths) -or
        (Test-GovernedInstructionPathCaseMismatch `
            -RepositoryRelativePath $RepositoryRelativePath `
            -GovernedRootPaths $script:arrGovernedInstructionRootPaths)
    )
}

function Get-DecisionRecordPathFailure {
    # .SYNOPSIS
    # Gets a decision-name failure.
    #
    # .DESCRIPTION
    # Validates one decision-record path against the canonical numbered filename contract.
    #
    # .PARAMETER RepositoryRelativePath
    # The canonical repository-relative path to inspect.
    #
    # .EXAMPLE
    # Get-DecisionRecordPathFailure -RepositoryRelativePath 'docs/decisions/0001-scope.md'
    #
    # # Emits no output for this valid decision-record path.
    #
    # .EXAMPLE
    # Get-DecisionRecordPathFailure -RepositoryRelativePath 'docs/decisions/scope.md'
    #
    # # Emits one diagnostic requiring the numbered decision-record filename.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] One diagnostic if a path under docs/decisions has an invalid name.
    # Emits no output for a valid decision path or a path outside that directory.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261230.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param([Parameter(Mandatory)][string] $RepositoryRelativePath)

    if ($RepositoryRelativePath -cmatch $script:strDecisionRecordDirectoryPathPattern -and
        $RepositoryRelativePath -cnotmatch $script:strDecisionRecordPathPattern) {
        Write-Output "$RepositoryRelativePath must use docs/decisions/NNNN-short-title.md."
    }
}

function Get-GovernedInstructionInventoryFailure {
    # .SYNOPSIS
    # Finds drift between governed-instruction catalogs and tracked files.
    #
    # .DESCRIPTION
    # Compares two bounded repository-relative path sets with ordinal matching.
    # Duplicate, missing, and stale catalog entries fail closed.
    #
    # .PARAMETER CatalogPaths
    # The reviewed governed-instruction catalog paths.
    #
    # .PARAMETER TrackedPaths
    # The tracked paths in governed instruction-file families.
    #
    # .EXAMPLE
    # Get-GovernedInstructionInventoryFailure `
    #     -CatalogPaths @('AGENTS.md') -TrackedPaths @('AGENTS.md', 'CLAUDE.md')
    #
    # # Reports CLAUDE.md as missing from the reviewed catalog.
    #
    # .INPUTS
    # None. You can't pipe objects to this function.
    #
    # .OUTPUTS
    # [string] One record for each inventory failure.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261005.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [string[]] $CatalogPaths,

        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [string[]] $TrackedPaths
    )

    $setCatalogPaths = [System.Collections.Generic.HashSet[string]]::new(
        [System.StringComparer]::Ordinal
    )
    foreach ($strCatalogPath in $CatalogPaths) {
        if ([string]::IsNullOrWhiteSpace($strCatalogPath) -or
            [IO.Path]::IsPathRooted($strCatalogPath) -or
            $strCatalogPath.Contains('\', [StringComparison]::Ordinal) -or
            $strCatalogPath -match '(?:^|/)\.\.(?:/|$)' -or
            $strCatalogPath.IndexOfAny([char[]] @("`0", "`r", "`n")) -ge 0) {
            Write-Output "The governed instruction catalog contains an unsafe path: $strCatalogPath"
            continue
        }
        if (-not $setCatalogPaths.Add($strCatalogPath)) {
            Write-Output "The governed instruction catalog contains a duplicate path: $strCatalogPath"
        }
    }

    $setTrackedPaths = [System.Collections.Generic.HashSet[string]]::new(
        [System.StringComparer]::Ordinal
    )
    foreach ($strTrackedPath in $TrackedPaths) {
        if (-not $setTrackedPaths.Add($strTrackedPath)) {
            Write-Output "The governed instruction inventory contains a duplicate path: $strTrackedPath"
        }
    }

    foreach ($strTrackedPath in $setTrackedPaths) {
        if (Test-ProhibitedClaudeLocalPath -RepositoryRelativePath $strTrackedPath) {
            Write-Output (
                'Tracked CLAUDE.local.md is prohibited operative project memory: ' +
                $strTrackedPath
            )
            continue
        }
        if (-not $setCatalogPaths.Contains($strTrackedPath)) {
            Write-Output (
                'Tracked governed instruction is missing from the catalog: ' +
                $strTrackedPath
            )
        }
    }
    foreach ($strCatalogPath in $setCatalogPaths) {
        if (-not $setTrackedPaths.Contains($strCatalogPath)) {
            Write-Output (
                'Governed instruction catalog path is not tracked at the validation ' +
                "revision: $strCatalogPath"
            )
        }
    }
}

function Get-DocumentationClaimFailure {
    # .SYNOPSIS
    # Finds false repository-specific documentation source claims.
    #
    # .DESCRIPTION
    # Rejects known absent placeholder-tooling claims and proves that each named
    # owner retained by the PSStyleGuide URL policy is tracked at the exact input
    # revision.
    #
    # .PARAMETER Content
    # The documentation instruction content to inspect.
    #
    # .PARAMETER TrackedPaths
    # The exact input revision's tracked repository paths.
    #
    # .EXAMPLE
    # Get-DocumentationClaimFailure -Content $strDocs -TrackedPaths $arrPaths
    #
    # # Returns one string for each false or unowned repository claim.
    #
    # .EXAMPLE
    # $arrClaims = @(Get-DocumentationClaimFailure -Content $strVerifiedDocs -TrackedPaths $arrReviewedPaths)
    # $arrClaims.Count
    #
    # # Returns 0 when every claim and its exact tracked owner agree.
    #
    # .INPUTS
    # None. You can't pipe objects to this function.
    #
    # .OUTPUTS
    # [string] One record for each documentation claim failure.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [string] $Content,

        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [string[]] $TrackedPaths
    )

    foreach ($strLiteral in $script:arrProhibitedDocumentationClaimLiterals) {
        if ($Content.Contains($strLiteral, [StringComparison]::Ordinal)) {
            Write-Output (
                'Documentation instructions name an absent repository-specific ' +
                "source or enforcement claim: $strLiteral"
            )
        }
    }

    $objMarkdownContext = Get-OperativeMarkdownContext -Content $Content
    $arrVisibleCodeSpans = [string[]]@($objMarkdownContext.ProseBlocks.Code)
    foreach ($strOwnerPath in $script:arrDocumentationClaimOwnerPaths) {
        if (-not (Test-OrdinalStringArrayMembership -Value $arrVisibleCodeSpans -Candidate $strOwnerPath)) {
            Write-Output (
                'Documentation instructions are missing the named claim owner: ' +
                $strOwnerPath
            )
        }
        if (-not (Test-OrdinalStringArrayMembership -Value $TrackedPaths -Candidate $strOwnerPath)) {
            Write-Output (
                'Documentation claim owner is not tracked at the validation ' +
                "revision: $strOwnerPath"
            )
        }
    }
}

function Get-DecisionLifecyclePolicyFailure {
    # .SYNOPSIS
    # Finds an invalid decision-record lifecycle policy.
    #
    # .DESCRIPTION
    # Requires one decision-record Status representation, the four retained
    # lifecycle values, an explicit prohibition on a second narrative status,
    # and the unchanged-byte legacy migration boundary.
    #
    # .PARAMETER Content
    # The documentation instruction content to inspect.
    #
    # .EXAMPLE
    # Get-DecisionLifecyclePolicyFailure -Content $strDocs
    #
    # # Returns one string for each lifecycle-policy failure.
    #
    # .INPUTS
    # None. You can't pipe objects to this function.
    #
    # .OUTPUTS
    # [string] One record for each decision lifecycle policy failure.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261005.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [string] $Content
    )

    $arrSectionMatches = @([regex]::Matches(
            $Content,
            '(?ms)^## Decision Record Standards\s*\r?\n(?<Body>.*?)(?=^## |\z)'
        ))
    if ($arrSectionMatches.Count -ne 1) {
        Write-Output (
            'Documentation instructions must contain exactly one Decision Record ' +
            'Standards section.'
        )
        return
    }

    $strSectionBody = $arrSectionMatches[0].Groups['Body'].Value
    if ([regex]::Matches($strSectionBody, '\*\*Status\*\*').Count -ne 1) {
        Write-Output (
            'Decision records must use exactly one Tier 1 Status representation.'
        )
    }

    $arrAllowedValuesMatches = @([regex]::Matches(
            $strSectionBody,
            'For decision records, its value MUST be ' +
                '(?<Values>[A-Za-z]+(?: \| [A-Za-z]+)+)\.'
        ))
    $strExpectedValues = 'Proposed | Accepted | Superseded | Deprecated'
    if ($arrAllowedValuesMatches.Count -ne 1 -or
        $arrAllowedValuesMatches[0].Groups['Values'].Value -cne $strExpectedValues) {
        Write-Output (
            'Decision record Status must allow exactly ' + $strExpectedValues + '.'
        )
    }

    if ([regex]::Matches(
            $strSectionBody,
            'A decision record MUST NOT add a separate narrative status field or section\.'
        ).Count -ne 1) {
        Write-Output (
            'Decision records must prohibit a separate narrative status representation.'
        )
    }

    if ([regex]::Matches(
            $strSectionBody,
            ('Published legacy decision records that predate this lifecycle rule ' +
                'MAY retain their existing status representation while their bytes ' +
                'remain unchanged\. The next change to such a record MUST migrate it ' +
                'to the single Tier 1 Status metadata field and MUST remove each ' +
                'separate narrative status field or section\.')
        ).Count -ne 1) {
        Write-Output (
            'Decision records must document the unchanged legacy migration boundary.'
        )
    }
}

function Test-DecisionLifecycleStatusLabel {
    # .SYNOPSIS
    # Tests one normalized decision lifecycle label.
    #
    # .DESCRIPTION
    # Returns true only for Status or Decision Status after trimming and
    # collapsing whitespace. Uses an ordinal case-insensitive comparison.
    #
    # .PARAMETER Label
    # The heading or field label to test.
    #
    # .EXAMPLE
    # Test-DecisionLifecycleStatusLabel -Label 'Decision Status'
    #
    # # Returns $true for the supported decision status label.
    #
    # .EXAMPLE
    # Test-DecisionLifecycleStatusLabel -Label 'Project Status'
    #
    # # Returns $false because this is not a decision lifecycle label.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [bool] $true when the normalized label matches Status or Decision Status
    # using ordinal, case-insensitive comparison. $false for any other label.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261229.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string] $Label
    )

    $strNormalizedLabel = [regex]::Replace($Label.Trim(), '\s+', ' ')
    return (
        [string]::Equals($strNormalizedLabel, 'Status', [StringComparison]::OrdinalIgnoreCase) -or
        [string]::Equals($strNormalizedLabel, 'Decision Status', [StringComparison]::OrdinalIgnoreCase)
    )
}

function Get-DecisionRecordLifecycleFailure {
    # .SYNOPSIS
    # Finds lifecycle representation failures in one decision record.
    #
    # .DESCRIPTION
    # Requires one four-state metadata Status and no separate structured Status
    # field or section for a new or changed ADR. An unchanged published legacy ADR
    # remains valid until its next content change under the migration boundary.
    # Uses validated parser coordinates to exempt only the canonical Status
    # list item in either direct or headed metadata.
    #
    # .PARAMETER Name
    # The repository-relative decision-record path.
    #
    # .PARAMETER CurrentContent
    # The final decision-record content.
    #
    # .PARAMETER BaselineContent
    # The published baseline content, or null when no baseline document exists.
    #
    # .EXAMPLE
    # Get-DecisionRecordLifecycleFailure @hashtableArguments
    #
    # # Returns lifecycle failures for one changed decision record.
    #
    # .EXAMPLE
    # Get-DecisionRecordLifecycleFailure -Name 'docs/decisions/adr-0001.md' `
    #     -CurrentContent $strPublishedRecord -BaselineContent $strPublishedRecord
    #
    # # Returns no failures for an unchanged published record.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] Zero or more lifecycle diagnostics.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261228.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][string] $Name,
        [Parameter(Mandatory)][string] $CurrentContent,
        [Parameter()][AllowNull()][string] $BaselineContent
    )

    if ($null -ne $BaselineContent -and
        [string]::Equals($CurrentContent, $BaselineContent, [StringComparison]::Ordinal)) {
        return
    }
    $objMetadata = Get-DocumentMetadataContext `
        -Content $CurrentContent -RequiresVersion $false
    if ($null -ne $objMetadata.Failure) {
        return
    }
    $arrAllowedStatuses = @(
        'Proposed', 'Accepted', 'Superseded', 'Deprecated'
    )
    if (-not (Test-OrdinalStringArrayMembership -Value $arrAllowedStatuses -Candidate $objMetadata.Status)) {
        Write-Output (
            "$Name Status must be Proposed, Accepted, Superseded, or Deprecated."
        )
    }
    $objMarkdownContext = $objMetadata.MarkdownParseContext
    if (@($objMarkdownContext.Headings |
            Where-Object {
                -not [string]::Equals($_.Tag, 'h1', [StringComparison]::Ordinal) -and
                (Test-DecisionLifecycleStatusLabel -Label $_.Text)
            }).Count -ne 0) {
        Write-Output "$Name must not contain a separate operative Status section."
    }
    $arrTopLevelLifecycleFieldBlocks = @(
        $objMarkdownContext.TopLevelBlocks |
            Where-Object {
                [string]::Equals($_.Type, 'paragraph_open', [StringComparison]::Ordinal)
            }
        $objMarkdownContext.TopLevelListItems
    )
    if (@($arrTopLevelLifecycleFieldBlocks |
            Where-Object {
                $boolCanonicalMetadataStatus =
                    $_.Start -eq $objMetadata.StatusLineIndex -and
                    $_.Start -ge $objMetadata.MetadataListStart -and
                    $_.End -le $objMetadata.MetadataListEnd
                $objFieldMatch = [regex]::Match(
                    $_.Text,
                    '^\s*(?<Label>[^:\r\n]+?)\s*:\s*\S'
                )
                -not $boolCanonicalMetadataStatus -and
                    $objFieldMatch.Success -and
                    (Test-DecisionLifecycleStatusLabel `
                        -Label $objFieldMatch.Groups['Label'].Value)
            }).Count -ne 0) {
        Write-Output (
            "$Name must not contain a separate operative Status field."
        )
    }
    if (@($objMarkdownContext.TableRows |
            Where-Object {
                $boolHasStatusField = $false
                if ($_.Cells.Count -eq 2 -and
                    $_.Cells[0].Tag -ceq 'td' -and
                    $_.Cells[1].Tag -ceq 'td') {
                    $strValue = [regex]::Replace(
                        $_.Cells[1].Text.Trim(),
                        '\s+',
                        ' '
                    )
                    $boolHasStatusField =
                        (Test-DecisionLifecycleStatusLabel `
                            -Label $_.Cells[0].Text) -and
                        -not [string]::IsNullOrWhiteSpace($strValue)
                }
                $boolHasStatusField
            }).Count -ne 0) {
        Write-Output (
            "$Name must not contain a separate operative Status field."
        )
    }
}

function Get-DocumentMetadataClassificationContext {
    # .SYNOPSIS
    # Parses the inert Markdown classification manifest.
    #
    # .DESCRIPTION
    # Requires a strict, bounded JSON object with one schema version and sorted
    # exact-path arrays for Tier 2, generated, and future authorized exemptions.
    # Known JSON, schema, and unsafe or untracked path input failures return a result
    # whose Failure property describes the problem; unexpected operational errors
    # propagate. Success returns validated arrays with Failure set to null. Active
    # exemptions must be safe tracked Markdown paths. Authorization paths are inert
    # until they exist in a trusted published baseline. Handled input exceptions
    # write a diagnostic to the Debug stream before returning a failure.
    #
    # .PARAMETER Content
    # Nonempty strict JSON manifest text. Parameter binding rejects an empty string.
    #
    # .PARAMETER TrackedPath
    # The complete tracked repository path inventory at the validation revision.
    #
    # .EXAMPLE
    # Get-DocumentMetadataClassificationContext `
    #     -Content '{"schemaVersion":2,"authorizedExemptionPaths":[],"tier2Paths":[],"generatedPaths":[]}' `
    #     -TrackedPath @()
    #
    # # Returns an empty, valid exemption set.
    #
    # .EXAMPLE
    # $strClassification = @{
    #     schemaVersion = 2
    #     authorizedExemptionPaths = @()
    #     tier2Paths = @('docs/../unsafe.md')
    #     generatedPaths = @()
    # } | ConvertTo-Json -Compress
    # Get-DocumentMetadataClassificationContext -Content $strClassification `
    #     -TrackedPath @('docs/../unsafe.md')
    #
    # # Returns a failure that identifies the unsafe original path in JSON.
    #
    # .EXAMPLE
    # Get-DocumentMetadataClassificationContext -Content '' -TrackedPath @()
    #
    # # Fails parameter binding before producing any classification result.
    #
    # .INPUTS
    # None. You can't pipe objects to this function.
    #
    # .OUTPUTS
    # [pscustomobject] On success, Failure is null and SchemaVersion ([int]) is 2.
    # Tier2Paths and GeneratedPaths contain the validated paths in each active
    # category. ExemptPaths combines both active categories in category order.
    # AuthorizedExemptionPaths lists candidate authorizations without activating
    # them. All four path fields are [string[]]. A handled input failure sets
    # Failure to a [string] diagnostic, SchemaVersion to 0 and all arrays to empty.
    # An empty Content argument fails parameter binding before a result.
    # If Debug stops execution or an unexpected operational error occurs, the
    # function throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the
    # public API surface. Parameters, return shape, and positional
    # contract may change without notice.
    #
    # This function does not support positional parameters.
    # Version: 1.3.20261229.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)]
        [string] $Content,

        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [string[]] $TrackedPath
    )

    $scriptBlockFailure = {
        param([string] $Message)

        return [pscustomobject]@{
            Failure = $Message
            SchemaVersion = 0
            Tier2Paths = [string[]]@()
            GeneratedPaths = [string[]]@()
            ExemptPaths = [string[]]@()
            AuthorizedExemptionPaths = [string[]]@()
        }
    }
    $objJsonOptions = [System.Text.Json.JsonDocumentOptions]@{
        AllowTrailingCommas = $false
        CommentHandling = [System.Text.Json.JsonCommentHandling]::Disallow
        MaxDepth = 8
    }
    $objJsonDocument = $null
    try {
        $objJsonDocument = [System.Text.Json.JsonDocument]::Parse(
            $Content,
            $objJsonOptions
        )
        $objRoot = $objJsonDocument.RootElement
        if ($objRoot.ValueKind -ne [System.Text.Json.JsonValueKind]::Object) {
            return & $scriptBlockFailure `
                -Message 'The document classification manifest root must be an object.'
        }

        $dictionaryProperties =
            [System.Collections.Generic.Dictionary[
                string,
                System.Text.Json.JsonElement
            ]]::new([System.StringComparer]::Ordinal)
        $arrAllowedProperties = @(
            'schemaVersion',
            'authorizedExemptionPaths',
            'tier2Paths',
            'generatedPaths'
        )
        $setAllowedProperties = [Collections.Generic.HashSet[string]]::new(
            [StringComparer]::Ordinal)
        foreach ($strAllowedProperty in $arrAllowedProperties) {
            [void]$setAllowedProperties.Add($strAllowedProperty)
        }
        foreach ($objProperty in $objRoot.EnumerateObject()) {
            try {
                $strPropertyName = $objProperty.get_Name()
            } catch [ObjectDisposedException] {
                throw
            } catch [InvalidOperationException] {
                Write-Debug -Message 'Decoding a document classification property name failed because Unicode is invalid.'
                return & $scriptBlockFailure -Message (
                    'The document classification contains a property name with invalid Unicode.'
                )
            }
            if (-not $setAllowedProperties.Contains($strPropertyName)) {
                return & $scriptBlockFailure -Message (
                    'The document classification manifest contains an unknown property: ' +
                    $strPropertyName
                )
            }
            if ($dictionaryProperties.ContainsKey($strPropertyName)) {
                return & $scriptBlockFailure -Message (
                    'The document classification manifest contains a duplicate property: ' +
                    $strPropertyName
                )
            }
            $dictionaryProperties.Add($strPropertyName, $objProperty.Value.Clone())
        }
        foreach ($strRequiredProperty in $arrAllowedProperties) {
            if (-not $dictionaryProperties.ContainsKey($strRequiredProperty)) {
                return & $scriptBlockFailure -Message (
                    'The document classification manifest is missing property: ' +
                    $strRequiredProperty
                )
            }
        }

        $intSchemaVersion = 0
        if ($dictionaryProperties['schemaVersion'].ValueKind -ne [System.Text.Json.JsonValueKind]::Number -or
            -not $dictionaryProperties['schemaVersion'].TryGetInt32(
                [ref]$intSchemaVersion
            ) -or $intSchemaVersion -ne 2) {
            return & $scriptBlockFailure `
                -Message 'The document classification schemaVersion must be integer 2.'
        }

        $setTrackedPaths = [System.Collections.Generic.HashSet[string]]::new(
            $TrackedPath,
            [System.StringComparer]::Ordinal
        )
        $setExemptPaths = [System.Collections.Generic.HashSet[string]]::new(
            [System.StringComparer]::Ordinal
        )
        $listExemptPaths = [System.Collections.Generic.List[string]]::new()
        $dictionaryCategoryPaths = @{}
        foreach ($strArrayProperty in @('tier2Paths', 'generatedPaths')) {
            $listCategoryPaths = [Collections.Generic.List[string]]::new()
            $objArray = $dictionaryProperties[$strArrayProperty]
            if ($objArray.ValueKind -ne [System.Text.Json.JsonValueKind]::Array) {
                return & $scriptBlockFailure -Message (
                    "The document classification $strArrayProperty value must be an array."
                )
            }
            $strPreviousPath = $null
            foreach ($objPathValue in $objArray.EnumerateArray()) {
                if ($objPathValue.ValueKind -ne [System.Text.Json.JsonValueKind]::String) {
                    return & $scriptBlockFailure -Message (
                        "The document classification $strArrayProperty entries must be strings."
                    )
                }
                try {
                    $strPath = $objPathValue.GetString()
                } catch [ObjectDisposedException] {
                    throw
                } catch [InvalidOperationException] {
                    Write-Debug -Message 'Decoding a categorized document classification path failed because Unicode is invalid.'
                    return & $scriptBlockFailure -Message (
                        'The document classification contains a path string with invalid Unicode.'
                    )
                }
                $strEscapedPath = Format-RepositoryPathDiagnostic -Path $strPath
                try {
                    Assert-WindowsSafeRepositoryRelativePath -RepositoryRelativePath $strPath -ErrorAction Stop
                } catch [IO.InvalidDataException] {
                    Write-Debug -Message 'Validating a categorized document classification path failed because the path is unsafe.'
                    return & $scriptBlockFailure -Message (
                        "The document classification contains an unsafe path: $strEscapedPath"
                    )
                }
                if ([string]::IsNullOrWhiteSpace($strPath) -or
                    $strPath -inotmatch '\.(?:md|mdc)$') {
                    return & $scriptBlockFailure -Message (
                        "The document classification contains an unsafe path: $strEscapedPath"
                    )
                }
                if ($null -ne $strPreviousPath -and
                    [string]::CompareOrdinal($strPreviousPath, $strPath) -ge 0) {
                    return & $scriptBlockFailure -Message (
                        "The document classification $strArrayProperty array must be " +
                        'strictly ordinal-sorted and duplicate-free.'
                    )
                }
                if (-not $setExemptPaths.Add($strPath)) {
                    return & $scriptBlockFailure -Message (
                        "The document classification repeats a path: $strPath"
                    )
                }
                if (-not $setTrackedPaths.Contains($strPath)) {
                    return & $scriptBlockFailure -Message (
                        "The document classification path is not tracked: $strPath"
                    )
                }
                $listExemptPaths.Add($strPath)
                $listCategoryPaths.Add($strPath)
                $strPreviousPath = $strPath
            }
            $dictionaryCategoryPaths[$strArrayProperty] = $listCategoryPaths.ToArray()
        }

        $objAuthorizationArray = $dictionaryProperties['authorizedExemptionPaths']
        if ($objAuthorizationArray.ValueKind -ne [System.Text.Json.JsonValueKind]::Array) {
            return & $scriptBlockFailure -Message (
                'The document classification authorizedExemptionPaths value must be an array.'
            )
        }
        $listAuthorizedExemptionPaths = [System.Collections.Generic.List[string]]::new()
        $strPreviousAuthorizationPath = $null
        foreach ($objPathValue in $objAuthorizationArray.EnumerateArray()) {
            if ($objPathValue.ValueKind -ne [System.Text.Json.JsonValueKind]::String) {
                return & $scriptBlockFailure -Message (
                    'The document classification authorizedExemptionPaths entries must be strings.'
                )
            }
            try {
                $strPath = $objPathValue.GetString()
            } catch [ObjectDisposedException] {
                throw
            } catch [InvalidOperationException] {
                Write-Debug -Message 'Decoding a document classification authorization path failed because Unicode is invalid.'
                return & $scriptBlockFailure -Message (
                    'The document classification contains a path string with invalid Unicode.'
                )
            }
            $strEscapedPath = Format-RepositoryPathDiagnostic -Path $strPath
            try {
                Assert-WindowsSafeRepositoryRelativePath -RepositoryRelativePath $strPath -ErrorAction Stop
            } catch [IO.InvalidDataException] {
                Write-Debug -Message 'Validating a document classification authorization path failed because the path is unsafe.'
                return & $scriptBlockFailure -Message (
                    "The document classification contains an unsafe path: $strEscapedPath"
                )
            }
            if ([string]::IsNullOrWhiteSpace($strPath) -or
                $strPath -inotmatch '\.(?:md|mdc)$') {
                return & $scriptBlockFailure -Message (
                    "The document classification contains an unsafe path: $strEscapedPath"
                )
            }
            if ($null -ne $strPreviousAuthorizationPath -and
                [string]::CompareOrdinal(
                    $strPreviousAuthorizationPath,
                    $strPath
                ) -ge 0) {
                return & $scriptBlockFailure -Message (
                    'The document classification authorizedExemptionPaths array must be ' +
                    'strictly ordinal-sorted and duplicate-free.'
                )
            }
            if ($setExemptPaths.Contains($strPath) -or
                $listAuthorizedExemptionPaths.Contains($strPath)) {
                return & $scriptBlockFailure -Message (
                    "The document classification repeats a path: $strPath"
                )
            }
            $listAuthorizedExemptionPaths.Add($strPath)
            $strPreviousAuthorizationPath = $strPath
        }

        return [pscustomobject]@{
            Failure = $null
            SchemaVersion = $intSchemaVersion
            Tier2Paths = [string[]]$dictionaryCategoryPaths['tier2Paths']
            GeneratedPaths = [string[]]$dictionaryCategoryPaths['generatedPaths']
            ExemptPaths = [string[]]$listExemptPaths.ToArray()
            AuthorizedExemptionPaths =
                [string[]]$listAuthorizedExemptionPaths.ToArray()
        }
    } catch [System.Text.Json.JsonException] {
        Write-Debug -Message 'Decoding the document classification manifest failed because JSON is invalid.'
        return & $scriptBlockFailure `
            -Message 'The document classification manifest is not strict JSON.'
    } finally {
        if ($null -ne $objJsonDocument) {
            $objJsonDocument.Dispose()
        }
    }
}

function Get-InitialDocumentMetadataClassificationFailure {
    # .SYNOPSIS
    # Validates the one supported initial classification mapping.
    #
    # .DESCRIPTION
    # Requires the exact known manifest-absent baseline and prior validator.
    # Validates parsed category mappings, not formatting or candidate assertions.
    # This bootstrap check does not establish first-install or merge authority.
    #
    # .PARAMETER BaselineRevision
    # The exact trusted baseline, whose manifest absence the caller proved.
    #
    # .PARAMETER TrustedBaselineValidatorSha256
    # SHA-256 of the bounded regular validator blob at the trusted baseline.
    #
    # .PARAMETER CandidateContext
    # The result from the shared strict classification parser.
    #
    # .EXAMPLE
    # Get-InitialDocumentMetadataClassificationFailure @hashtableExactInitialArguments
    #
    # # Emits nothing for the exact trusted inputs and reviewed mapping.
    #
    # .EXAMPLE
    # Get-InitialDocumentMetadataClassificationFailure -BaselineRevision '' `
    #     -TrustedBaselineValidatorSha256 '' -CandidateContext $objInitialContext
    #
    # # Emits the unsupported exact initialization diagnostic for an unrecognized baseline.
    #
    # .EXAMPLE
    # $hashtableChangedMapping = $hashtableExactInitialArguments.Clone()
    # $hashtableChangedMapping.CandidateContext = $objContextWithChangedTier2Paths
    # Get-InitialDocumentMetadataClassificationFailure @hashtableChangedMapping
    #
    # # With exact trusted identities, emits the reviewed mapping diagnostic.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] One diagnostic for unsupported baseline identities, or one
    # diagnostic for a rejected classification result when the identities are
    # exact. Rejection covers a parser failure, a schema version other than 2,
    # nonempty authorizations, or a changed Tier 2 or generated path mapping.
    # Exact identities and the reviewed mapping produce no output.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261229.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][AllowEmptyString()][string] $BaselineRevision,
        [Parameter(Mandatory)][AllowEmptyString()][string] $TrustedBaselineValidatorSha256,
        [Parameter(Mandatory)][pscustomobject] $CandidateContext
    )

    if (-not [string]::Equals($BaselineRevision, 'a71f16a8d76beeca1ba8fdc3b1c95e1958e0973c',
            [StringComparison]::Ordinal) -or
        -not [string]::Equals($TrustedBaselineValidatorSha256,
            '5a61845f756be1d1bc4ddb772ffbc6c71ab525f0394d11d8c672f998a05fb4a5',
            [StringComparison]::Ordinal)) {
        Write-Output 'The manifest-absent classification baseline is not the supported exact initialization.'
        return
    }
    $arrInitialTier2Paths = @(
        'ACKNOWLEDGMENTS.md', 'CONTRIBUTING.md', 'README.md',
        'samples/test-nested-markdown-linting.md', 'samples/test-recursive-nested-markdown.md')
    $arrInitialGeneratedPaths = @(
        'STYLE_GUIDE_CHAT.md', 'STYLE_GUIDE_FULL.md',
        'copilot-instructions.md', 'powershell.instructions.md')
    if ($null -ne $CandidateContext.Failure -or
        $CandidateContext.SchemaVersion -ne 2 -or
        $CandidateContext.AuthorizedExemptionPaths.Count -ne 0 -or
        -not (Test-OrdinalStringArraySequenceEqual -Left $CandidateContext.Tier2Paths -Right $arrInitialTier2Paths) -or
        -not (Test-OrdinalStringArraySequenceEqual -Left $CandidateContext.GeneratedPaths -Right $arrInitialGeneratedPaths)) {
        Write-Output 'The initial classification must retain the exact reviewed Tier 2/generated mappings and empty authorizations.'
    }
}

function Get-DocumentMetadataClassificationExpansionFailure {
    # .SYNOPSIS
    # Rejects candidate-only Markdown metadata exemptions.
    #
    # .DESCRIPTION
    # Compares the parsed candidate exemption set with an authenticated baseline.
    # A new active exemption must already be active or authorized in the trusted
    # published baseline. Candidate-only authorizations are inert. A missing
    # baseline manifest fails this helper and requires the separate closed
    # initialization proof.
    # Generated status must already be generated or authorized in the baseline;
    # membership in the baseline Tier2 category does not authorize that change.
    # Removals and generated-to-Tier2 moves strengthen metadata validation.
    #
    # .PARAMETER HasTrustedBaselineManifest
    # Indicates that the authenticated baseline contains the manifest.
    #
    # .PARAMETER TrustedBaselineExemptPath
    # Parsed exact exemptions in the authenticated baseline.
    #
    # .PARAMETER TrustedBaselineAuthorizedExemptionPath
    # Parsed exact future exemptions authorized in the authenticated baseline.
    #
    # .PARAMETER CandidateExemptPath
    # Parsed exact exemptions in the candidate revision.
    #
    # .PARAMETER TrustedBaselineGeneratedPath
    # Parsed generated paths in the authenticated baseline.
    #
    # .PARAMETER CandidateGeneratedPath
    # Parsed generated paths in the candidate revision.
    #
    # .EXAMPLE
    # Get-DocumentMetadataClassificationExpansionFailure `
    #     -HasTrustedBaselineManifest $true `
    #     -TrustedBaselineExemptPath @('README.md') `
    #     -TrustedBaselineAuthorizedExemptionPath @('docs/guide.md') `
    #     -CandidateExemptPath @('README.md', 'docs/RUNBOOK.md') `
    #     -TrustedBaselineGeneratedPath @() -CandidateGeneratedPath @()
    #
    # # Reports docs/RUNBOOK.md as an unauthenticated exemption addition.
    #
    # .INPUTS
    # None. You can't pipe objects to this function.
    #
    # .OUTPUTS
    # [string] One failure for each unauthorized exemption or generated classification.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the
    # public API surface. Parameters, return shape, and positional
    # contract may change without notice.
    #
    # This function does not support positional parameters.
    # Version: 1.2.20261002.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [bool] $HasTrustedBaselineManifest,

        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [string[]] $TrustedBaselineExemptPath,

        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [string[]] $TrustedBaselineAuthorizedExemptionPath,

        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [string[]] $CandidateExemptPath,

        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [string[]] $TrustedBaselineGeneratedPath,

        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [string[]] $CandidateGeneratedPath
    )

    if (-not $HasTrustedBaselineManifest) {
        Write-Output 'Classification expansion requires a trusted manifest or the separately proved closed initialization.'
        return
    }
    $setTrustedBaselineExemptPaths =
        [System.Collections.Generic.HashSet[string]]::new(
            $TrustedBaselineExemptPath,
            [System.StringComparer]::Ordinal
        )
    $setTrustedBaselineAuthorizedExemptionPaths =
        [System.Collections.Generic.HashSet[string]]::new(
            $TrustedBaselineAuthorizedExemptionPath,
            [System.StringComparer]::Ordinal
        )
    $setTrustedBaselineGeneratedPaths =
        [System.Collections.Generic.HashSet[string]]::new(
            $TrustedBaselineGeneratedPath,
            [System.StringComparer]::Ordinal
        )
    foreach ($strCandidateExemptPath in $CandidateExemptPath) {
        if ($setTrustedBaselineExemptPaths.Contains($strCandidateExemptPath) -or
            $setTrustedBaselineAuthorizedExemptionPaths.Contains(
                $strCandidateExemptPath
            )) {
            continue
        }
        Write-Output (
            'The document classification adds an unauthenticated metadata ' +
            "exemption: $strCandidateExemptPath. Add the exact path to " +
            'authorizedExemptionPaths in a separate change and publish that ' +
            'authorization before activating the exemption.'
        )
    }
    foreach ($strCandidateGeneratedPath in $CandidateGeneratedPath) {
        if ($setTrustedBaselineGeneratedPaths.Contains($strCandidateGeneratedPath) -or
            $setTrustedBaselineAuthorizedExemptionPaths.Contains($strCandidateGeneratedPath)) {
            continue
        }
        Write-Output (
            "The document classification adds unauthenticated generated status: $strCandidateGeneratedPath. " +
            'The exact path must already be generated or authorized in the trusted baseline; ' +
            'a Tier2 exemption does not authorize generated status.'
        )
    }
}

function Get-DiscoveredGovernedMarkdownDocumentPath {
    # .SYNOPSIS
    # Selects tracked Markdown that is not already classified.
    #
    # .DESCRIPTION
    # Partitions every tracked Markdown or Cursor Markdown path between the
    # reviewed governed catalog, a bounded Tier 2/generated exception list, and
    # a fail-closed Tier 1 default. Rejects ambiguous or unsafe path inventories.
    #
    # .PARAMETER CandidatePath
    # The complete tracked repository path inventory at the validation revision.
    #
    # .PARAMETER KnownGovernedPath
    # Paths already present in the reviewed governed-document catalog.
    #
    # .PARAMETER ExemptPath
    # Exact reviewed Tier 2 or generated-document paths that do not require
    # document-level metadata validation.
    #
    # .EXAMPLE
    # Get-DiscoveredGovernedMarkdownDocumentPath `
    #     -CandidatePath @('README.md', 'docs/RELEASE-RUNBOOK.md') `
    #     -KnownGovernedPath @() -ExemptPath @('README.md')
    #
    # # Returns docs/RELEASE-RUNBOOK.md for Tier 1 metadata validation.
    #
    # .EXAMPLE
    # Get-DiscoveredGovernedMarkdownDocumentPath `
    #     -CandidatePath @('docs/NUL .md') `
    #     -KnownGovernedPath @() -ExemptPath @()
    #
    # # Throws with the original unsafe path JSON-escaped in its diagnostic.
    #
    # .INPUTS
    # None. You can't pipe objects to this function.
    #
    # .OUTPUTS
    # [string] Zero or more newly discovered governed Markdown paths.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the
    # public API surface. Parameters, return shape, and positional
    # contract may change without notice.
    #
    # This function does not support positional parameters.
    # Version: 1.1.20261225.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [string[]] $CandidatePath,

        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [string[]] $KnownGovernedPath,

        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [string[]] $ExemptPath
    )

    $scriptBlockAssertSafeMarkdownPath = {
        param(
            [string] $Path,
            [string] $InventoryName
        )

        $strEscapedPath = ConvertTo-Json -InputObject $Path -Compress
        Assert-WindowsSafeRepositoryRelativePath -RepositoryRelativePath $Path
        if ([string]::IsNullOrWhiteSpace($Path) -or
            $Path -inotmatch '\.(?:md|mdc)$') {
            throw "$InventoryName contains an unsafe Markdown path: $strEscapedPath"
        }
    }

    $setCandidates = [System.Collections.Generic.HashSet[string]]::new(
        [System.StringComparer]::Ordinal
    )
    foreach ($strCandidatePath in $CandidatePath) {
        if ($strCandidatePath -inotmatch '\.(?:md|mdc)[ .\p{Cc}]*\z') {
            continue
        }
        & $scriptBlockAssertSafeMarkdownPath `
            -Path $strCandidatePath `
            -InventoryName 'The tracked document inventory'
        if (-not $setCandidates.Add($strCandidatePath)) {
            throw "The tracked document inventory contains a duplicate path: $strCandidatePath"
        }
    }

    $setKnownGoverned = [System.Collections.Generic.HashSet[string]]::new(
        [System.StringComparer]::Ordinal
    )
    foreach ($strKnownGovernedPath in $KnownGovernedPath) {
        & $scriptBlockAssertSafeMarkdownPath `
            -Path $strKnownGovernedPath `
            -InventoryName 'The governed document catalog'
        if (-not $setKnownGoverned.Add($strKnownGovernedPath)) {
            throw "The governed document catalog contains a duplicate path: $strKnownGovernedPath"
        }
    }

    $setExempt = [System.Collections.Generic.HashSet[string]]::new(
        [System.StringComparer]::Ordinal
    )
    foreach ($strExemptPath in $ExemptPath) {
        & $scriptBlockAssertSafeMarkdownPath `
            -Path $strExemptPath `
            -InventoryName 'The Tier 2/generated exception catalog'
        if (-not $setExempt.Add($strExemptPath)) {
            throw "The Tier 2/generated exception catalog contains a duplicate path: $strExemptPath"
        }
        if ($setKnownGoverned.Contains($strExemptPath)) {
            throw "A Markdown path is both governed and exempt: $strExemptPath"
        }
        if (-not $setCandidates.Contains($strExemptPath)) {
            throw "A Tier 2/generated exception is not tracked: $strExemptPath"
        }
    }

    $setSortedCandidates = [System.Collections.Generic.SortedSet[string]]::new(
        [System.StringComparer]::Ordinal
    )
    foreach ($strCandidatePath in $setCandidates) {
        if (-not $setKnownGoverned.Contains($strCandidatePath) -and
            -not $setExempt.Contains($strCandidatePath)) {
            [void]($setSortedCandidates.Add($strCandidatePath))
        }
    }
    foreach ($strCandidatePath in $setSortedCandidates) {
        Write-Output $strCandidatePath
    }
}

function Get-GovernedInstructionContentDictionary {
    # .SYNOPSIS
    # Creates the ordinal path cache for governed instruction content.
    #
    # .DESCRIPTION
    # Keeps repository-relative document paths distinct by exact spelling.
    # A null input has no cache entry; an empty document remains a present
    # entry with an empty string value.
    #
    # .PARAMETER AgentsContent
    # The AGENTS.md content. Null means no cache entry for that path.
    #
    # .PARAMETER ClaudeContent
    # The CLAUDE.md content. Null means no cache entry for that path.
    #
    # .PARAMETER DocsInstructionsContent
    # The documentation-instruction content. Null means no cache entry for that path.
    #
    # .EXAMPLE
    # Get-GovernedInstructionContentDictionary @hashtableArguments
    #
    # # Returns an ordinal dictionary seeded with the three core instruction paths.
    #
    # .EXAMPLE
    # $dictionaryContent = Get-GovernedInstructionContentDictionary @hashtableArguments
    # $dictionaryContent.Add('docs/reader-skill-rating-scale.md', $strRatingScaleContent)
    #
    # # Adds another exact repository-relative path without folding its case.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [Collections.Generic.Dictionary[string, string]] Exact-path content values.
    # A missing key means no content; a present empty string means empty content.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261223.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([Collections.Generic.Dictionary[string, string]])]
    param(
        [Parameter(Mandatory)][AllowNull()][AllowEmptyString()][object] $AgentsContent,
        [Parameter(Mandatory)][AllowNull()][AllowEmptyString()][object] $ClaudeContent,
        [Parameter(Mandatory)][AllowNull()][AllowEmptyString()][object] $DocsInstructionsContent
    )

    if (($null -ne $AgentsContent -and $AgentsContent -isnot [string]) -or
        ($null -ne $ClaudeContent -and $ClaudeContent -isnot [string]) -or
        ($null -ne $DocsInstructionsContent -and $DocsInstructionsContent -isnot [string])) {
        throw [IO.InvalidDataException]::new(
            'Governed instruction content must be a string or null.')
    }
    $dictionaryContent = [Collections.Generic.Dictionary[string, string]]::new(
        [StringComparer]::Ordinal)
    if ($null -ne $AgentsContent) {
        $dictionaryContent.Add('AGENTS.md', $AgentsContent)
    }
    if ($null -ne $ClaudeContent) {
        $dictionaryContent.Add('CLAUDE.md', $ClaudeContent)
    }
    if ($null -ne $DocsInstructionsContent) {
        $dictionaryContent.Add('.github/instructions/docs.instructions.md', $DocsInstructionsContent)
    }
    return $dictionaryContent
}

function Add-GovernedInstructionContentIfPresent {
    # .SYNOPSIS
    # Adds a present governed document to the exact-path content cache.
    #
    # .DESCRIPTION
    # Skips null content so a missing baseline document remains absent from the cache.
    # Adds an empty string because a present zero-byte document is distinct from a
    # missing document. A duplicate path propagates the dictionary add error and
    # leaves its existing value unchanged.
    #
    # .PARAMETER ContentCache
    # The ordinal exact-path content dictionary to update.
    #
    # .PARAMETER RepositoryRelativePath
    # The exact repository-relative document path.
    #
    # .PARAMETER Content
    # The document text, or null when the baseline document is absent.
    #
    # .EXAMPLE
    # Add-GovernedInstructionContentIfPresent `
    #     -ContentCache $dictionaryContent `
    #     -RepositoryRelativePath 'docs/deleted-baseline.md' `
    #     -Content $null
    #
    # # Leaves the missing baseline path absent from the cache.
    #
    # .EXAMPLE
    # Add-GovernedInstructionContentIfPresent `
    #     -ContentCache $dictionaryContent `
    #     -RepositoryRelativePath 'docs/empty.md' `
    #     -Content ''
    #
    # # Stores the empty document as a present cache entry.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract may change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261223.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)]
        [Collections.Generic.Dictionary[string, string]] $ContentCache,

        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string] $RepositoryRelativePath,

        [Parameter(Mandatory)]
        [AllowNull()]
        [AllowEmptyString()]
        [object] $Content
    )

    if ($null -ne $Content -and $Content -isnot [string]) {
        throw [IO.InvalidDataException]::new(
            'Governed instruction content must be a string or null.')
    }
    if ($null -ne $Content) {
        $ContentCache.Add($RepositoryRelativePath, [string]$Content)
    }
}

function Add-DiscoveredGovernedDocumentContent {
    # .SYNOPSIS
    # Loads one governed document into the production ordinal content cache.
    #
    # .DESCRIPTION
    # Reads a bounded worktree or exact Git document according to the caller's
    # existing path limits. Adds present content, including empty text, to the
    # caller's ordinal cache at its exact path. A historical-only entry skips
    # the content read and stays absent after exact path validation. Invalid
    # path resolution still throws. An existing key stays unchanged and skips
    # both path resolution and the read. A required worktree or revision
    # read throws if it fails, including when the input is missing.
    #
    # .PARAMETER ContentCache
    # The existing ordinal dictionary for the candidate document inventory.
    #
    # .PARAMETER RepositoryRootPath
    # The absolute root of the repository that supplies the input.
    #
    # .PARAMETER RepositoryRelativePath
    # The exact governed path selected by the document inventory.
    #
    # .PARAMETER MaximumBytes
    # The byte limit chosen by the caller for this exact path.
    #
    # .PARAMETER Revision
    # The Git revision. An empty value selects the worktree.
    #
    # .PARAMETER PublishedBaselineOnly
    # Keeps a document absent if it exists only in the historical baseline.
    #
    # .PARAMETER RequireStagedInputMatch
    # Requires the worktree read to match staged content.
    #
    # .PARAMETER StagedEntry
    # The optional exact staged path/mode/object map from the parent validator.
    # A null map preserves the standalone helper's ordinary index behavior.
    #
    # .EXAMPLE
    # Add-DiscoveredGovernedDocumentContent @hashtableDocumentRead
    #
    # # Loads a discovered Markdown document into the same cache as other documents.
    #
    # .EXAMPLE
    # Add-DiscoveredGovernedDocumentContent @hashtableDocumentRead -PublishedBaselineOnly
    #
    # # Given an uncached path present only in the baseline, leaves the key
    # # absent and writes no output.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. A successful read of a new path adds its text to ContentCache,
    # including empty text. Existing keys and historical-only entries leave
    # the cache unchanged. A failed path resolution or required read throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.1.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)]
        [Collections.Generic.Dictionary[string, string]] $ContentCache,

        [Parameter(Mandatory)][string] $RepositoryRootPath,
        [Parameter(Mandatory)][string] $RepositoryRelativePath,
        [Parameter(Mandatory)][ValidateRange(1, 2147483646)][int] $MaximumBytes,
        [Parameter()][AllowEmptyString()][string] $Revision = '',
        [Parameter()][switch] $PublishedBaselineOnly,
        [Parameter()][switch] $RequireStagedInputMatch,
        [Parameter()][AllowNull()][AllowEmptyCollection()]
        [Collections.Generic.SortedDictionary[string, pscustomobject]] $StagedEntry
    )

    if ($ContentCache.ContainsKey($RepositoryRelativePath)) {
        return
    }
    $strDocumentPath = Get-WindowsSafeRepositoryPath `
        -RepositoryRootPath $RepositoryRootPath -RepositoryRelativePath $RepositoryRelativePath
    $strDocumentContent = if ($PublishedBaselineOnly) {
        $null
    } elseif ([string]::IsNullOrEmpty($Revision)) {
        $hashtableReadArguments = @{
            Path = $strDocumentPath
            RepositoryRootPath = $RepositoryRootPath
            RepositoryRelativePath = $RepositoryRelativePath
            DisplayName = $RepositoryRelativePath
            MaximumBytes = $MaximumBytes
            RequireIndexContentMatch = $RequireStagedInputMatch
            StagedEntry = $StagedEntry
        }
        $arrDocumentBytes = Read-RepositoryInputData @hashtableReadArguments
        ConvertFrom-StrictUtf8Data -Bytes $arrDocumentBytes -DisplayName $RepositoryRelativePath
    } else {
        Read-GitRevisionText -RepositoryRootPath $RepositoryRootPath -Revision $Revision `
            -RepositoryRelativePath $RepositoryRelativePath -MaximumBytes $MaximumBytes -RequireRegularFile
    }
    Add-GovernedInstructionContentIfPresent `
        -ContentCache $ContentCache -RepositoryRelativePath $RepositoryRelativePath -Content $strDocumentContent
}


function Get-DiscoveredGovernedMarkdownInputLimit {
    # .SYNOPSIS
    # Gets the exact bounded input size for a discovered Markdown path.
    #
    # .DESCRIPTION
    # Grants the rating-scale capacity only to its exact ordinal repository path.
    # Other discovered Markdown keeps the ordinary instruction-document bound.
    #
    # .PARAMETER RepositoryRelativePath
    # The exact repository-relative path selected for bounded metadata checks.
    #
    # .PARAMETER DefaultMaximumBytes
    # The ordinary byte limit for discovered Markdown documents.
    #
    # .PARAMETER RatingScaleMaximumBytes
    # The byte limit for the exact reader-rating-scale path.
    #
    # .EXAMPLE
    # $hashtableArguments = @{
    #     RepositoryRelativePath = 'docs/reader-skill-rating-scale.md'
    #     DefaultMaximumBytes = 131072
    #     RatingScaleMaximumBytes = 196608
    # }
    # Get-DiscoveredGovernedMarkdownInputLimit @hashtableArguments
    #
    # # Returns 196608 because the path matches the rating-scale path exactly.
    #
    # .EXAMPLE
    # $hashtableArguments.RepositoryRelativePath = 'docs/reader-skill-Rating-scale.md'
    # Get-DiscoveredGovernedMarkdownInputLimit @hashtableArguments
    #
    # # Returns 131072 because a case variant uses the ordinary limit.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [int] The maximum UTF-8 input size in bytes.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([int])]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string] $RepositoryRelativePath,

        [Parameter(Mandatory)]
        [ValidateRange(1, 2147483646)]
        [int] $DefaultMaximumBytes,

        [Parameter(Mandatory)]
        [ValidateRange(1, 2147483646)]
        [int] $RatingScaleMaximumBytes
    )

    if ([string]::Equals(
            $RepositoryRelativePath,
            'docs/reader-skill-rating-scale.md',
            [StringComparison]::Ordinal)) {
        return $RatingScaleMaximumBytes
    }
    return $DefaultMaximumBytes
}

function Test-DocumentMetadataHeaderIntent {
    # .SYNOPSIS
    # Detects intentional optional metadata without accepting its structure.
    #
    # .DESCRIPTION
    # Normally uses parsed document-level header blocks. Excludes closed
    # leading front matter, quoted or fenced examples, and later ordinary
    # sections. Peer H2 Metadata sections and recognized incomplete fields
    # still select strict validation. An unclosed leading front-matter
    # delimiter uses the published line-anchored fallback on raw text.
    # A positive fallback selects strict validation, which reports the
    # delimiter error. The caller excludes generated paths first.
    #
    # .PARAMETER Content
    # The bounded document text supplied by the existing safe input reader.
    #
    # .PARAMETER ReuseSlot
    # A private document slot passed to structural parsing. The parser may
    # retain, replace or clear its snapshot and update its shared retention
    # count. An identical successful parse may reuse a valid retained snapshot
    # as a defensive copy. Changed or failed parses can release the old entry.
    # Metadata checks run anew.
    #
    # .EXAMPLE
    # Test-DocumentMetadataHeaderIntent -Content "# Reader`n`n## Metadata"
    #
    # # Returns $true because the Metadata heading selects validation.
    #
    # .EXAMPLE
    # Test-DocumentMetadataHeaderIntent -Content "# Reader`n`nGetting started."
    #
    # # Returns $false because the document contains no metadata markers.
    #
    # .INPUTS
    # None. This function does not accept pipeline input.
    #
    # .OUTPUTS
    # [bool] $true when recognized metadata markers select strict validation,
    # including supported misplaced or incomplete markers. $false when no
    # recognized markers select validation. The result does not attest validity.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.2.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)][AllowEmptyString()][string] $Content,
        [Parameter()][AllowNull()][object] $ReuseSlot
    )

    $objMarkerOptions = [Text.RegularExpressions.RegexOptions]::IgnoreCase -bor
        [Text.RegularExpressions.RegexOptions]::CultureInvariant
    $arrLines = [regex]::Split($Content, '\r\n|\r|\n')
    $arrParserLines = [string[]]$arrLines.Clone()
    $intBodyStart = 0
    if ([string]::Equals($arrLines[0], '---', [StringComparison]::Ordinal)) {
        $intFrontMatterEnd = -1
        for ($intLine = 1; $intLine -lt $arrLines.Count; $intLine++) {
            if ([string]::Equals($arrLines[$intLine], '---', [StringComparison]::Ordinal)) {
                $intFrontMatterEnd = $intLine
                break
            }
        }
        if ($intFrontMatterEnd -lt 0) {
            # Keep the published selection on the original text. Strict metadata
            # validation, when selected, diagnoses the unclosed delimiter.
            return [regex]::IsMatch($Content,
                '(?m)^(?:#+\s+Metadata|[-+*]\s+\*\*(?:Status|Owner|Last Updated|Scope)|\*\*Version:)',
                $objMarkerOptions)
        }
        for ($intLine = 0; $intLine -le $intFrontMatterEnd; $intLine++) {
            $arrParserLines[$intLine] = ''
        }
        $intBodyStart = $intFrontMatterEnd + 1
    }
    $objParseContext = Get-MarkdownParseContext `
        -Content ($arrParserLines -join "`n") -LineCount $arrLines.Count -ReuseSlot $ReuseSlot
    $arrBlocks = @($objParseContext.TopLevelBlocks)
    # A later peer Metadata section is misplaced intent, not an ordinary
    # subsection example. Leave deeper headings to the existing header window.
    foreach ($objBlock in $arrBlocks) {
        if ([string]::Equals(
                $objBlock.Type, 'heading_open',
                [StringComparison]::Ordinal
            ) -and [string]::Equals(
                $objBlock.Tag, 'h2',
                [StringComparison]::Ordinal
            ) -and
            [regex]::IsMatch($objBlock.Text, '^Metadata\s*:?$', $objMarkerOptions)) {
            return $true
        }
    }
    $intHeaderStart = $intBodyStart
    foreach ($objBlock in $arrBlocks) {
        if ([string]::Equals(
                $objBlock.Type, 'heading_open',
                [StringComparison]::Ordinal
            ) -and [string]::Equals(
                $objBlock.Tag, 'h1',
                [StringComparison]::Ordinal
            ) -and
            ($objBlock.Start - $intBodyStart) -lt 30) {
            $intHeaderStart = $objBlock.End
            break
        }
    }
    # A recognizable header before an early title is misplaced, not absent.
    # Stop this prefix at its first heading so later examples stay excluded.
    $intPrefixEnd = $intHeaderStart
    foreach ($objBlock in $arrBlocks) {
        if ($objBlock.Start -ge $intBodyStart -and $objBlock.Start -lt $intHeaderStart -and
            [string]::Equals($objBlock.Type, 'heading_open', [StringComparison]::Ordinal)) {
            if (-not [string]::Equals(
                    $objBlock.Tag, 'h1',
                    [StringComparison]::Ordinal
                ) -and [regex]::IsMatch($objBlock.Text, '^Metadata\s*:?$', $objMarkerOptions)) {
                return $true
            }
            $intPrefixEnd = $objBlock.Start
            break
        }
    }
    $intHeaderEnd = $arrLines.Count
    foreach ($objBlock in $arrBlocks) {
        if ($objBlock.Start -lt $intHeaderStart -or -not [string]::Equals(
                $objBlock.Type, 'heading_open',
                [StringComparison]::Ordinal
            )) {
            continue
        }
        if (-not [string]::Equals(
                $objBlock.Tag, 'h1',
                [StringComparison]::Ordinal
            ) -and [regex]::IsMatch($objBlock.Text, '^Metadata\s*:?$', $objMarkerOptions)) {
            return $true
        }
        $intHeaderEnd = $objBlock.Start
        break
    }
    foreach ($objBlock in $arrBlocks) {
        $boolInHeader = ($objBlock.Start -ge $intHeaderStart -and $objBlock.Start -lt $intHeaderEnd) -or
            ($objBlock.Start -ge $intBodyStart -and $objBlock.Start -lt $intPrefixEnd)
        if ($boolInHeader -and
            [string]::Equals(
                $objBlock.Type, 'paragraph_open',
                [StringComparison]::Ordinal
            ) -and [regex]::IsMatch($objBlock.Text, '^Version\s*:', $objMarkerOptions)) {
            return $true
        }
    }
    foreach ($objItem in $objParseContext.TopLevelListItems) {
        $boolInHeader = ($objItem.Start -ge $intHeaderStart -and $objItem.Start -lt $intHeaderEnd) -or
            ($objItem.Start -ge $intBodyStart -and $objItem.Start -lt $intPrefixEnd)
        if (-not $boolInHeader) {
            continue
        }
        # Status/date labels are distinctive. Generic Owner/Scope prose alone
        # is not an opt-in; explicitly emphasized reserved fields are markers.
        if ([regex]::IsMatch($objItem.Text, '^(?:Status|Last\s+Updated)\s*(?::|$)', $objMarkerOptions) -or
            [regex]::IsMatch($arrLines[$objItem.Start],
                '^\s*[-+*]\s+\*\*(?:Status|Owner|Last\s+Updated|Scope)\s*(?::|\*\*)',
                $objMarkerOptions)) {
            return $true
        }
    }
    return $false
}

function Get-DocumentMetadataContext {
    # .SYNOPSIS
    # Gets validated document-level metadata context.
    #
    # .DESCRIPTION
    # Parses direct or headed document-level metadata after an early H1,
    # or direct metadata at body start after an optional leading directive.
    # Leading YAML front matter is excluded from the 30-line H1 window.
    # Parses any present Version, independently of whether it is required.
    # Returns validated list and Status coordinates with the same parser context
    # for private consumers that must identify the canonical metadata field.
    #
    # .PARAMETER Content
    # The trusted input text to parse or transform.
    #
    # .PARAMETER RequiresVersion
    # Indicates whether the document header must contain Version metadata.
    #
    # .PARAMETER ReuseSlot
    # A private document slot passed to structural parsing. The parser may
    # retain, replace or clear its snapshot and update its shared retention
    # count. An identical successful parse may reuse a valid retained snapshot
    # as a defensive copy. Changed or failed parses can release the old entry.
    # Metadata checks run anew.
    #
    # .EXAMPLE
    # $objContext = Get-DocumentMetadataContext -Content $strValidDocument
    # if ($null -eq $objContext.Failure) {
    #     $objContext.Status
    # }
    #
    # # Returns the validated Status from a document with required metadata.
    #
    # .EXAMPLE
    # $objContext = Get-DocumentMetadataContext -Content '# Missing metadata' `
    #     -RequiresVersion $false
    # $objContext.Failure
    #
    # # Returns a placement diagnostic because the document has no metadata list.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [pscustomobject] One success or validation-failure result. Check Failure
    # before accessing fields that are present only on success.
    # On success, Failure is null. Status and UpdatedDate are strings; the date
    # text uses yyyy-MM-dd. Major, Minor, VersionDate (yyyyMMdd), and Revision
    # are strings when a Version is present, or null when it is absent.
    # VersionLineIndex, UpdatedLineIndex, MetadataListStart, and StatusLineIndex
    # are zero-based integer line positions. VersionLineIndex is -1 when Version is absent.
    # MetadataListEnd is a zero-based exclusive boundary. It can equal the line count.
    # MarkdownParseContext is the validated parser result object.
    # On validation failure, Failure is a diagnostic string, and VersionDate,
    # UpdatedDate, and Revision are null. No other fields are present.
    # Parser or runtime errors can throw instead of returning either result.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.8.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)]
        [string] $Content,

        [Parameter()]
        [bool] $RequiresVersion = $true,

        [Parameter()][AllowNull()][object] $ReuseSlot
    )

    $arrLines = [regex]::Split($Content, '\r\n|\r|\n')
    $arrParserLines = [string[]]$arrLines.Clone()
    $intBodyStart = 0
    if ($arrLines.Count -gt 0 -and [string]::Equals($arrLines[0], '---', [StringComparison]::Ordinal)) {
        $intFrontMatterEnd = -1
        for ($intLine = 1; $intLine -lt $arrLines.Count; $intLine++) {
            if ([string]::Equals($arrLines[$intLine], '---', [StringComparison]::Ordinal)) {
                $intFrontMatterEnd = $intLine
                break
            }
        }
        if ($intFrontMatterEnd -lt 0) {
            return [pscustomobject]@{
                Failure = 'must close leading YAML front matter with an exact --- delimiter.'
                VersionDate = $null
                UpdatedDate = $null
                Revision = $null
            }
        }
        for ($intLine = 0; $intLine -le $intFrontMatterEnd; $intLine++) {
            $arrParserLines[$intLine] = ''
        }
        $intBodyStart = $intFrontMatterEnd + 1
    }
    $strParserContent = $arrParserLines -join "`n"
    $objParseContext = Get-MarkdownParseContext `
        -Content $strParserContent `
        -LineCount $arrLines.Count -ReuseSlot $ReuseSlot
    $arrTopLevelBlocks = @($objParseContext.TopLevelBlocks)
    $arrTopLevelListItems = @($objParseContext.TopLevelListItems)

    $listH1Indices = [Collections.Generic.List[int]]::new()
    $listH2Indices = [Collections.Generic.List[int]]::new()
    for ($intIndex = 0; $intIndex -lt $arrTopLevelBlocks.Count; $intIndex++) {
        $objBlock = $arrTopLevelBlocks[$intIndex]
        if ([string]::Equals(
                $objBlock.Type, 'heading_open',
                [StringComparison]::Ordinal
            ) -and [string]::Equals(
                $objBlock.Tag, 'h1',
                [StringComparison]::Ordinal
            )) {
            $listH1Indices.Add($intIndex)
        } elseif ([string]::Equals(
                $objBlock.Type, 'heading_open',
                [StringComparison]::Ordinal
            ) -and [string]::Equals(
                $objBlock.Tag, 'h2',
                [StringComparison]::Ordinal
            )) {
            $listH2Indices.Add($intIndex)
        }
    }

    if ($listH1Indices.Count -gt 1) {
        return [pscustomobject]@{
            Failure = 'must contain at most one document-level H1.'
            VersionDate = $null
            UpdatedDate = $null
            Revision = $null
        }
    }

    $intH1Index = -1
    if ($listH1Indices.Count -eq 1 -and
        ($arrTopLevelBlocks[$listH1Indices[0]].Start - $intBodyStart) -lt 30) {
        $intH1Index = $listH1Indices[0]
    }
    $intMetadataIndex = 0
    if ($intH1Index -ge 0) {
        $intMetadataIndex = $intH1Index + 1
    } elseif ($arrTopLevelBlocks.Count -gt 0 -and
        [string]::Equals($arrTopLevelBlocks[0].Type, 'html_block', [StringComparison]::Ordinal)) {
        $objLeadingBlock = $arrTopLevelBlocks[0]
        $strLeadingBlock = ($arrLines[$objLeadingBlock.Start .. ($objLeadingBlock.End - 1)] -join "`n").Trim()
        if ($strLeadingBlock -cmatch '^<!-- markdownlint-disable(?: [A-Za-z0-9_-]+)* -->$') {
            $intMetadataIndex = 1
        }
    }

    $intHeaderRegionEnd = $arrLines.Count
    $intVersionRegionStart = $intBodyStart
    if ($intH1Index -ge 0) {
        $intVersionRegionStart = $arrTopLevelBlocks[$intH1Index].End
    }
    foreach ($objHeaderBlock in $arrTopLevelBlocks) {
        if ($objHeaderBlock.Start -lt $intVersionRegionStart -or
            -not [string]::Equals($objHeaderBlock.Type, 'heading_open', [StringComparison]::Ordinal)) {
            continue
        }
        if ($intH1Index -ge 0 -and [string]::Equals($objHeaderBlock.Tag, 'h2', [StringComparison]::Ordinal) -and
            [string]::Equals($objHeaderBlock.Text, 'Metadata', [StringComparison]::Ordinal)) {
            continue
        }
        $intHeaderRegionEnd = $objHeaderBlock.Start
        break
    }

    $strVersionPattern = '^\*\*Version:\*\* (?<Major>\d+)\.(?<Minor>\d+)\.' +
        '(?<Date>\d{8})\.(?<Revision>\d+)$'
    $listVersionRecords = [Collections.Generic.List[pscustomobject]]::new()
    for ($intIndex = 0; $intIndex -lt $arrTopLevelBlocks.Count; $intIndex++) {
        $objBlock = $arrTopLevelBlocks[$intIndex]
        if ($objBlock.Start -ge $intVersionRegionStart -and
            $objBlock.Start -lt $intHeaderRegionEnd -and
            [string]::Equals($objBlock.Type, 'paragraph_open', [StringComparison]::Ordinal) -and
            $objBlock.Text -is [string] -and
            [regex]::IsMatch($objBlock.Text, '^Version\s*:',
                ([Text.RegularExpressions.RegexOptions]::IgnoreCase -bor
                    [Text.RegularExpressions.RegexOptions]::CultureInvariant))) {
            $listVersionRecords.Add([pscustomobject]@{ BlockIndex = $intIndex; Block = $objBlock })
        }
    }
    $objVersionMatch = $null
    $boolHasVersion = $listVersionRecords.Count -gt 0
    if ($RequiresVersion -or $boolHasVersion) {
        if ($intH1Index -ge 0 -and $listVersionRecords.Count -eq 1 -and
            $listVersionRecords[0].BlockIndex -eq $intMetadataIndex -and
            $listVersionRecords[0].Block.End -eq ($listVersionRecords[0].Block.Start + 1)) {
            $objVersionMatch = [regex]::Match(
                $arrLines[$listVersionRecords[0].Block.Start], $strVersionPattern)
        }
        if ($null -eq $objVersionMatch -or -not $objVersionMatch.Success) {
            return [pscustomobject]@{
                Failure = 'must contain one exact document-level Version paragraph immediately after an H1 within the first 30 body lines.'
                VersionDate = $null
                UpdatedDate = $null
                Revision = $null
            }
        }
        $intMetadataIndex++
    }

    $strMetadataPlacementFailure = 'must place one document-level metadata list immediately after ' +
        'the early H1 and optional Version, or at body start after an optional leading markdownlint-disable directive; ' +
        'an optional Metadata section must be the first H2 immediately after the early H1 and optional Version.'
    $arrMetadataHeadings = @($listH2Indices | Where-Object {
        [string]::Equals($arrTopLevelBlocks[$_].Text, 'Metadata', [StringComparison]::Ordinal)
    })
    if ($arrMetadataHeadings.Count -gt 0) {
        if ($intH1Index -lt 0 -or $arrMetadataHeadings.Count -ne 1 -or
            $listH2Indices[0] -ne $intMetadataIndex -or $arrMetadataHeadings[0] -ne $intMetadataIndex) {
            return [pscustomobject]@{
                Failure = $strMetadataPlacementFailure
                VersionDate = $null
                UpdatedDate = $null
                Revision = $null
            }
        }
        $intMetadataIndex++
    }
    if ($intMetadataIndex -ge $arrTopLevelBlocks.Count -or
        -not [string]::Equals(
            $arrTopLevelBlocks[$intMetadataIndex].Type, 'bullet_list_open',
            [StringComparison]::Ordinal
        )) {
        return [pscustomobject]@{
            Failure = $strMetadataPlacementFailure
            VersionDate = $null
            UpdatedDate = $null
            Revision = $null
        }
    }
    $objMetadataList = $arrTopLevelBlocks[$intMetadataIndex]
    $arrRequiredFields = @(
        [pscustomobject]@{
            Name = 'Status'
            Pattern = '^- \*\*Status:\*\* ' +
                '(?<Value>Draft|Proposed|Active|Accepted|Superseded|Deprecated)$'
        },
        [pscustomobject]@{
            Name = 'Owner'
            Pattern = '^- \*\*Owner:\*\* (?<Value>\S(?:.*\S)?)$'
        },
        [pscustomobject]@{
            Name = 'Last Updated'
            Pattern = '^- \*\*Last Updated:\*\* (?<Date>\d{4}-\d{2}-\d{2})$'
        },
        [pscustomobject]@{
            Name = 'Scope'
            Pattern = '^- \*\*Scope:\*\* (?<Value>\S(?:.*\S)?)$'
        }
    )
    $hashtableFieldMatches = @{}
    $hashtableFieldLineIndices = @{}
    foreach ($objField in $arrRequiredFields) {
        $strFieldLabelPattern = '^' +
            (($objField.Name.Split(' ') | ForEach-Object {
                [regex]::Escape($_)
            }) -join '\s+') + '\s*:'
        $arrFieldRecords = @(
            $arrTopLevelListItems |
                Where-Object {
                    $_.Start -ge $objMetadataList.Start -and
                    $_.Start -lt $intHeaderRegionEnd -and
                    $_.Text -is [string] -and
                    [regex]::IsMatch($_.Text, $strFieldLabelPattern,
                        ([Text.RegularExpressions.RegexOptions]::IgnoreCase -bor
                            [Text.RegularExpressions.RegexOptions]::CultureInvariant))
                }
        )
        $strFieldFailure = "must contain one exact top-level $($objField.Name) " +
            'list item in the document-level metadata list.'
        $boolFieldHasContinuation = $false
        if ($arrFieldRecords.Count -eq 1) {
            for ($intLine = $arrFieldRecords[0].Start + 1;
                $intLine -lt $arrFieldRecords[0].End;
                $intLine++) {
                if (-not [string]::IsNullOrWhiteSpace($arrLines[$intLine])) {
                    $boolFieldHasContinuation = $true
                    break
                }
            }
        }
        if ($arrFieldRecords.Count -ne 1 -or $boolFieldHasContinuation -or
            $arrFieldRecords[0].Start -lt $objMetadataList.Start -or
            $arrFieldRecords[0].End -gt $objMetadataList.End) {
            return [pscustomobject]@{
                Failure = $strFieldFailure
                VersionDate = $null
                UpdatedDate = $null
                Revision = $null
            }
        }
        $objFieldMatch = [regex]::Match(
            $arrLines[$arrFieldRecords[0].Start],
            $objField.Pattern
        )
        if (-not $objFieldMatch.Success) {
            return [pscustomobject]@{
                Failure = $strFieldFailure
                VersionDate = $null
                UpdatedDate = $null
                Revision = $null
            }
        }
        $hashtableFieldMatches[$objField.Name] = $objFieldMatch
        $hashtableFieldLineIndices[$objField.Name] = $arrFieldRecords[0].Start
    }
    $objUpdatedMatch = $hashtableFieldMatches['Last Updated']

    return [pscustomobject]@{
        Failure = $null
        Status = $hashtableFieldMatches['Status'].Groups['Value'].Value
        Major = if ($boolHasVersion) {
            $objVersionMatch.Groups['Major'].Value
        } else {
            $null
        }
        Minor = if ($boolHasVersion) {
            $objVersionMatch.Groups['Minor'].Value
        } else {
            $null
        }
        VersionDate = if ($boolHasVersion) {
            $objVersionMatch.Groups['Date'].Value
        } else {
            $null
        }
        UpdatedDate = $objUpdatedMatch.Groups['Date'].Value
        Revision = if ($boolHasVersion) {
            $objVersionMatch.Groups['Revision'].Value
        } else {
            $null
        }
        VersionLineIndex = if ($boolHasVersion) {
            $listVersionRecords[0].Block.Start
        } else {
            -1
        }
        UpdatedLineIndex = $hashtableFieldLineIndices['Last Updated']
        MetadataListStart = $objMetadataList.Start
        MetadataListEnd = $objMetadataList.End
        StatusLineIndex = $hashtableFieldLineIndices['Status']
        MarkdownParseContext = $objParseContext
    }
}

function Get-PublishedEndpointMetadataFailure {
    # .SYNOPSIS
    # Finds metadata failures in one document transition.
    #
    # .DESCRIPTION
    # Validates structure, dates, version order, rendered changes, and the
    # optional expected UTC date for current and parent content. Null parent
    # content means absence; an existing empty parent is invalid.
    #
    # .PARAMETER Name
    # The document name for diagnostics.
    #
    # .PARAMETER CurrentContent
    # The current Markdown content.
    #
    # .PARAMETER ParentContent
    # The parent content, or null for creation.
    #
    # .PARAMETER ExpectedUtcDate
    # The authenticated yyyy-MM-dd date, when available. If the check is
    # required after a rendered change, an omitted, empty, or invalid date
    # produces a validation diagnostic.
    #
    # .PARAMETER IsNewDocumentTransition
    # True when null parent content means document creation.
    #
    # .PARAMETER RequireExpectedUtcDateForRenderedChange
    # True to require the expected date after rendered changes.
    #
    # .PARAMETER CurrentParseReuse
    # Optional private structural slot for current content. Parsing may retain,
    # replace or clear the snapshot and update the shared retention count.
    # An identical successful parse may reuse a valid retained snapshot as a
    # defensive copy. Changed or failed parses can release that entry.
    # Metadata checks run anew.
    #
    # .PARAMETER ParentParseReuse
    # Optional private structural slot for prior content. Parsing may retain,
    # replace or clear the snapshot and update the shared retention count.
    # An identical successful parse may reuse a valid retained snapshot as a
    # defensive copy. Changed or failed parses can release that entry.
    # Metadata checks run anew.
    #
    # .EXAMPLE
    # Get-PublishedEndpointMetadataFailure -Name 'fixture.md' -CurrentContent $strValidDocument `
    #     -ParentContent $null -IsNewDocumentTransition $true -RequireExpectedUtcDateForRenderedChange $false
    # # Use valid current metadata with revision 0. This creation case writes no output.
    #
    # .EXAMPLE
    # Get-PublishedEndpointMetadataFailure -Name 'fixture.md' -CurrentContent $strValidDocument `
    #     -ParentContent '' -IsNewDocumentTransition $false
    # # Given valid current metadata, writes this string:
    # # fixture.md parent content must not be empty when a published baseline entry exists.
    #
    # .INPUTS
    # None.
    #
    # .OUTPUTS
    # [string] Zero or more diagnostics about structure, dates, or version transitions.
    # Writes no output on success. Parser or runtime errors can throw.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 2.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [string] $Name,

        [Parameter(Mandatory)]
        [string] $CurrentContent,

        [Parameter()]
        [AllowNull()]
        [AllowEmptyString()]
        [object] $ParentContent,

        [Parameter()]
        [AllowEmptyString()]
        [string] $ExpectedUtcDate = '',

        [Parameter(Mandatory)]
        [bool] $IsNewDocumentTransition,

        [Parameter()]
        [bool] $RequireExpectedUtcDateForRenderedChange = $true,

        [Parameter()][AllowNull()][object] $CurrentParseReuse,
        [Parameter()][AllowNull()][object] $ParentParseReuse
    )

    $objCurrentMetadata = Get-DocumentMetadataContext -Content $CurrentContent -ReuseSlot $CurrentParseReuse
    if ($null -ne $objCurrentMetadata.Failure) {
        Write-Output "$Name $($objCurrentMetadata.Failure)"
        return
    }

    $strCurrentVersionDate = $objCurrentMetadata.VersionDate
    $strCurrentUpdatedDate = $objCurrentMetadata.UpdatedDate
    if (-not (Test-MetadataCalendarDatePair `
            -VersionDate $strCurrentVersionDate `
            -UpdatedDate $strCurrentUpdatedDate)) {
        Write-Output "$Name Version and Last Updated must contain one real matching calendar date."
        return
    }
    if ([string]::CompareOrdinal(
            $strCurrentUpdatedDate,
            $script:strMaximumMetadataUtcDate
        ) -gt 0) {
        Write-Output (
            "$Name Last Updated $strCurrentUpdatedDate must not be later than trusted UTC " +
            "date $script:strMaximumMetadataUtcDate."
        )
        return
    }

    $intCurrentMajor = [int64] 0
    $intCurrentMinor = [int64] 0
    $intCurrentRevision = [int64] 0
    if (-not [int64]::TryParse($objCurrentMetadata.Major, [ref] $intCurrentMajor) -or
        -not [int64]::TryParse($objCurrentMetadata.Minor, [ref] $intCurrentMinor) -or
        -not [int64]::TryParse($objCurrentMetadata.Revision, [ref] $intCurrentRevision)) {
        Write-Output "$Name Version major, minor, and revision must fit in signed 64-bit integers."
        return
    }

    if ($null -eq $ParentContent) {
        if (-not $IsNewDocumentTransition) {
            return
        }
        if ($RequireExpectedUtcDateForRenderedChange) {
            if ($ExpectedUtcDate -cnotmatch '\A[0-9]{4}-[0-9]{2}-[0-9]{2}\z' -or
                -not (Test-MetadataCalendarDatePair `
                    -VersionDate $ExpectedUtcDate.Replace('-', '') `
                    -UpdatedDate $ExpectedUtcDate)) {
                Write-Output "The expected UTC date for $Name is unavailable or invalid."
                return
            }
            if ($strCurrentUpdatedDate -cne $ExpectedUtcDate) {
                Write-Output (
                    "$Name Last Updated must be $ExpectedUtcDate after a rendered-content change."
                )
            }
        }
        if ($intCurrentRevision -ne 0) {
            Write-Output (
                "$Name Version revision must be exactly 0 when no published baseline exists."
            )
        }
        return
    }

    if ($ParentContent -isnot [string]) {
        Write-Output "$Name parent content must be text when a published baseline entry exists."
        return
    }
    if ($ParentContent.Length -eq 0) {
        Write-Output "$Name parent content must not be empty when a published baseline entry exists."
        return
    }

    $objParentMetadata = Get-DocumentMetadataContext -Content $ParentContent -ReuseSlot $ParentParseReuse
    if ($null -ne $objParentMetadata.Failure) {
        Write-Output "The parent of $Name $($objParentMetadata.Failure)"
        return
    }
    $strParentVersionDate = $objParentMetadata.VersionDate
    $strParentUpdatedDate = $objParentMetadata.UpdatedDate
    if (-not (Test-MetadataCalendarDatePair `
            -VersionDate $strParentVersionDate `
            -UpdatedDate $strParentUpdatedDate)) {
        Write-Output "The parent of $Name must contain one real matching calendar date."
        return
    }
    if ([string]::CompareOrdinal(
            $strParentUpdatedDate,
            $script:strMaximumMetadataUtcDate
        ) -gt 0) {
        Write-Output (
            "The parent of $Name Last Updated $strParentUpdatedDate must not be later than " +
            "trusted UTC date $script:strMaximumMetadataUtcDate."
        )
        return
    }

    $intParentMajor = [int64] 0
    $intParentMinor = [int64] 0
    $intParentRevision = [int64] 0
    if (-not [int64]::TryParse($objParentMetadata.Major, [ref] $intParentMajor) -or
        -not [int64]::TryParse($objParentMetadata.Minor, [ref] $intParentMinor) -or
        -not [int64]::TryParse($objParentMetadata.Revision, [ref] $intParentRevision)) {
        Write-Output (
            "The published baseline $Name Version major, minor, and revision must fit " +
            'in signed 64-bit integers.'
        )
        return
    }

    $intVersionDateComparison = [string]::CompareOrdinal(
        $strCurrentVersionDate,
        $strParentVersionDate
    )
    $intMajorMinorComparison = if ($intCurrentMajor -ne $intParentMajor) {
        $intCurrentMajor.CompareTo($intParentMajor)
    } elseif ($intCurrentMinor -ne $intParentMinor) {
        $intCurrentMinor.CompareTo($intParentMinor)
    } else {
        0
    }
    $strCurrentComparison = ConvertTo-MetadataComparisonText `
        -Content $CurrentContent -MetadataContext $objCurrentMetadata
    $strParentComparison = ConvertTo-MetadataComparisonText `
        -Content $ParentContent -MetadataContext $objParentMetadata
    $boolRenderedContentChanged = -not [string]::Equals(
        $strCurrentComparison,
        $strParentComparison,
        [StringComparison]::Ordinal
    )
    if ($intVersionDateComparison -lt 0) {
        Write-Output (
            "$Name Version date must not move backward from $strParentVersionDate to " +
            "$strCurrentVersionDate."
        )
        return
    }
    if ($intMajorMinorComparison -lt 0) {
        Write-Output (
            "$Name Version major and minor tuple must not move backward from " +
            "$intParentMajor.$intParentMinor to $intCurrentMajor.$intCurrentMinor."
        )
        return
    }
    $boolSameVersionTuple = $intMajorMinorComparison -eq 0 -and
        $intVersionDateComparison -eq 0
    if ($boolSameVersionTuple -and $intCurrentRevision -lt $intParentRevision) {
        Write-Output (
            "$Name Version revision must not decrease from $intParentRevision to " +
            "$intCurrentRevision."
        )
        return
    }

    $boolRevisionChanged = $intCurrentRevision -ne $intParentRevision
    if ($boolSameVersionTuple -and
        ($boolRenderedContentChanged -or $boolRevisionChanged)) {
        if ($intParentRevision -eq [int64]::MaxValue) {
            Write-Output (
                "The published baseline $Name Version revision cannot be incremented safely."
            )
            return
        }
        $intExpectedRevision = $intParentRevision + 1
        if ($intCurrentRevision -ne $intExpectedRevision) {
            Write-Output (
                "$Name Version revision must be exactly $intExpectedRevision after a " +
                'published change with an unchanged published-baseline major, minor, ' +
                'and date tuple.'
            )
        }
    } elseif (-not $boolSameVersionTuple -and $intCurrentRevision -ne 0) {
        Write-Output (
            "$Name Version revision must be exactly 0 when a published-baseline " +
            'major, minor, or date segment changes.'
        )
    }

    if (-not $boolRenderedContentChanged) {
        return
    }

    if ($RequireExpectedUtcDateForRenderedChange) {
        if ($ExpectedUtcDate -cnotmatch '\A[0-9]{4}-[0-9]{2}-[0-9]{2}\z' -or
            -not (Test-MetadataCalendarDatePair `
                -VersionDate $ExpectedUtcDate.Replace('-', '') `
                -UpdatedDate $ExpectedUtcDate)) {
            Write-Output "The expected UTC date for $Name is unavailable or invalid."
            return
        }
        if ($strCurrentUpdatedDate -cne $ExpectedUtcDate) {
            Write-Output (
                "$Name Last Updated must be $ExpectedUtcDate after a rendered-content change."
            )
        }
    }
}

function Get-TomlSemanticStatementContext {
    # .SYNOPSIS
    # Gets semantic TOML statement locations.
    #
    # .DESCRIPTION
    # Scans physical lines and writes each nonblank, noncomment TOML statement
    # with its zero-based text offset.
    #
    # .PARAMETER Content
    # The TOML text to scan.
    #
    # .EXAMPLE
    # $arrStatements = @(Get-TomlSemanticStatementContext -Content $strToml)
    #
    # # Collects semantic statement text and source offsets.
    #
    # .INPUTS
    # None. You can't pipe objects to this function.
    #
    # .OUTPUTS
    # [pscustomobject] One semantic TOML statement and source offset.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261005.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string] $Content
    )

    $intLineStart = 0
    while ($intLineStart -lt $Content.Length) {
        $intLineEnd = $Content.IndexOfAny([char[]] "`r`n", $intLineStart)
        if ($intLineEnd -lt 0) {
            $intLineEnd = $Content.Length
        }

        $strLine = $Content.Substring($intLineStart, $intLineEnd - $intLineStart)
        $strTrimmedLine = $strLine.TrimStart()
        if ($strTrimmedLine.Length -gt 0 -and
            -not $strTrimmedLine.StartsWith('#', [StringComparison]::Ordinal)) {
            Write-Output ([pscustomobject]@{
                    Text = $strLine
                    Index = $intLineStart
                })
        }

        if ($intLineEnd -eq $Content.Length) {
            break
        }
        if ($Content[$intLineEnd] -eq "`r" -and
            ($intLineEnd + 1) -lt $Content.Length -and
            $Content[$intLineEnd + 1] -eq "`n") {
            $intLineStart = $intLineEnd + 2
        } else {
            $intLineStart = $intLineEnd + 1
        }
    }
}

function Get-GitHubPluginEnablementContext {
    # .SYNOPSIS
    # Gets the validated GitHub plugin enablement context.
    #
    # .DESCRIPTION
    # Parses the Codex configuration and locates the exact GitHub plugin enablement assignment.
    #
    # .PARAMETER Content
    # The trusted input text to parse or transform.
    #
    # .EXAMPLE
    # $strConfig = @(
    #     'project_doc_max_bytes = 65536'
    #     '[plugins."github@openai-curated"]'
    #     'enabled = true'
    # ) -join [char]10
    # $objContext = Get-GitHubPluginEnablementContext -Content $strConfig
    # $objContext | Select-Object TableMatchCount, EnablementMatchCount, EnabledValue
    #
    # # Returns one table match and one assignment match with the token true.
    #
    # .EXAMPLE
    # Get-GitHubPluginEnablementContext -Content 'project_doc_max_bytes = 65536'
    #
    # # Returns zero matches, an empty token, index -1 and length 0.
    #
    # .EXAMPLE
    # $strConfig = @(
    #     'project_doc_max_bytes = 65536'
    #     '[plugins."github@openai-curated"]'
    # ) -join [char]10
    # Get-GitHubPluginEnablementContext -Content $strConfig
    #
    # # Returns one table match, zero assignment matches, an empty token, index -1 and length 0.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [pscustomobject] One context when parsing completes. TableMatchCount and
    # EnablementMatchCount ([int]) are each 0 or 1 for the required table and assignment.
    # EnabledValue ([string]) is the exact token, or an empty string without a match.
    # EnabledValueIndex and EnabledValueLength ([int]) locate the token in UTF-16
    # code units, or are -1 and 0 when absent. A parser operation can throw.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261230.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)]
        [string] $Content
    )

    $objTomlContext = Get-TomlParseContext -Content $Content
    $arrStatements = @(Get-TomlSemanticStatementContext -Content $Content)
    $boolTableHeaderMatches = [string]::IsNullOrEmpty($objTomlContext.Failure) -and
        $objTomlContext.PluginHeaderIsSecondStatement
    $intEnablementMatchCount = 0
    $strEnabledValue = ''
    $intEnabledValueIndex = -1
    $intEnabledValueLength = 0
    if ($boolTableHeaderMatches -and
        $objTomlContext.PluginEnablementIsThirdStatement -and
        $arrStatements.Count -gt 2 -and
        $objTomlContext.PluginEnabledValueStatementOffset -ge 0 -and
        ($objTomlContext.PluginEnabledValueStatementOffset +
            $objTomlContext.PluginEnabledValueLength) -le $arrStatements[2].Text.Length) {
        $intEnablementMatchCount = 1
        $intEnabledValueLength = $objTomlContext.PluginEnabledValueLength
        $strEnabledValue = $arrStatements[2].Text.Substring(
            $objTomlContext.PluginEnabledValueStatementOffset,
            $intEnabledValueLength
        )
        $intEnabledValueIndex = $arrStatements[2].Index +
            $objTomlContext.PluginEnabledValueStatementOffset
    }

    return [pscustomobject]@{
        TableMatchCount = [int]$boolTableHeaderMatches
        EnablementMatchCount = $intEnablementMatchCount
        EnabledValue = $strEnabledValue
        EnabledValueIndex = $intEnabledValueIndex
        EnabledValueLength = $intEnabledValueLength
    }
}

function ConvertTo-DisabledGitHubPluginMutation {
    # .SYNOPSIS
    # Creates a configuration mutation that disables the GitHub plugin.
    #
    # .DESCRIPTION
    # Uses the validated enablement context to replace the active GitHub plugin value with false while preserving all unrelated text.
    #
    # .PARAMETER Content
    # The trusted input text to parse or transform.
    #
    # .EXAMPLE
    # $strConfig = @(
    #     'project_doc_max_bytes = 65536'
    #     '[plugins."github@openai-curated"]'
    #     'enabled = true'
    # ) -join [char]10
    # $strMutation = ConvertTo-DisabledGitHubPluginMutation -Content $strConfig
    # $strMutation -split [char]10 | Select-Object -Last 1
    #
    # # Displays enabled = false. The original text and active settings stay unchanged.
    #
    # .EXAMPLE
    # $strConfig = @(
    #     'project_doc_max_bytes = 65536'
    #     '[plugins."github@openai-curated"]'
    #     'enabled = false'
    # ) -join [char]10
    # ConvertTo-DisabledGitHubPluginMutation -Content $strConfig
    #
    # # Throws because there is no enabled true value to mutate.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] The input text with exactly the matched true token replaced by
    # false. Throws if there is no unique true match or the text does not change.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [string] $Content
    )

    $objContext = Get-GitHubPluginEnablementContext -Content $Content
    if ($objContext.TableMatchCount -ne 1 -or
        $objContext.EnablementMatchCount -ne 1 -or
        -not [string]::Equals($objContext.EnabledValue, 'true', [StringComparison]::Ordinal) -or
        $objContext.EnabledValueIndex -lt 0 -or
        $objContext.EnabledValueLength -ne 4) {
        throw 'Could not locate one enabled GitHub plugin value for the disabled mutation.'
    }

    $strMutation = $Content.Remove(
        $objContext.EnabledValueIndex,
        $objContext.EnabledValueLength
    ).Insert(
        $objContext.EnabledValueIndex,
        'false'
    )
    if ([string]::Equals($strMutation, $Content, [StringComparison]::Ordinal)) {
        throw 'The disabled GitHub plugin mutation did not change the configuration.'
    }

    return $strMutation
}

function Get-AgentInstructionFailure {
    # .SYNOPSIS
    # Finds violations of the shared agent-instruction contract.
    #
    # .DESCRIPTION
    # Validates the combined AGENTS, Claude, and Codex configuration contract.
    #
    # .PARAMETER AgentsContent
    # The root AGENTS.md content to validate.
    #
    # .PARAMETER ClaudeContent
    # The root CLAUDE.md content to validate.
    #
    # .PARAMETER CodexConfigContent
    # The Codex configuration content to validate.
    #
    # .PARAMETER ParentAgentsContent
    # The optional parent AGENTS.md content used by the fixture. Null means no
    # parent; empty text is invalid when a published parent exists.
    #
    # .PARAMETER ParentClaudeContent
    # The optional parent CLAUDE.md content used by the fixture. Null means no
    # parent; empty text is invalid when a published parent exists.
    #
    # .PARAMETER AgentsExpectedUtcDate
    # The expected AGENTS.md metadata date in UTC.
    #
    # .PARAMETER ClaudeExpectedUtcDate
    # The expected CLAUDE.md metadata date in UTC.
    #
    # .EXAMPLE
    # Get-AgentInstructionFailure @hashtableArguments
    #
    # # Supply valid agent instructions and configuration. Success writes no output.
    #
    # .EXAMPLE
    # $hashtableArguments['ParentAgentsContent'] = 7
    # Get-AgentInstructionFailure @hashtableArguments
    # # With otherwise valid inputs, writes 'Published parent instruction content must be text or null.'
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] Zero or more agent instruction or configuration diagnostics.
    # Writes no output on success. Parser or runtime errors can throw.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 2.0.20261228.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [string] $AgentsContent,

        [Parameter(Mandatory)]
        [string] $ClaudeContent,

        [Parameter(Mandatory)]
        [string] $CodexConfigContent,

        [Parameter()]
        [AllowNull()]
        [AllowEmptyString()]
        [object] $ParentAgentsContent,

        [Parameter()]
        [AllowNull()]
        [AllowEmptyString()]
        [object] $ParentClaudeContent,

        [Parameter()]
        [AllowEmptyString()]
        [string] $AgentsExpectedUtcDate = '',

        [Parameter()]
        [AllowEmptyString()]
        [string] $ClaudeExpectedUtcDate = ''
    )

    $objTomlParseContext = Get-TomlParseContext -Content $CodexConfigContent
    if (-not [string]::IsNullOrEmpty($objTomlParseContext.Failure)) {
        Write-Output $objTomlParseContext.Failure
        return
    }

    if (-not $objTomlParseContext.CapacityIsFirstStatement) {
        Write-Output 'project_doc_max_bytes must be the first semantic TOML statement.'
    }

    if (($null -ne $ParentAgentsContent -and $ParentAgentsContent -isnot [string]) -or
        ($null -ne $ParentClaudeContent -and $ParentClaudeContent -isnot [string])) {
        Write-Output 'Published parent instruction content must be text or null.'
        return
    }

    if (-not $objTomlParseContext.PluginHeaderIsSecondStatement) {
        Write-Output (
            'The github@openai-curated plugin table must be the second semantic TOML statement.'
        )
    }

    if (-not $objTomlParseContext.PluginEnablementIsThirdStatement) {
        Write-Output (
            'The github@openai-curated enabled value must be the third semantic TOML statement.'
        )
    }

    $intConfiguredMaximumBytes = [int64]0
    if (-not $objTomlParseContext.CapacityPresent -or
        -not [string]::Equals($objTomlParseContext.CapacityType, 'int', [StringComparison]::Ordinal)) {
        Write-Output 'project_doc_max_bytes must be an integer.'
    } elseif (-not $objTomlParseContext.CapacityFitsInt64) {
        Write-Output 'project_doc_max_bytes must fit in a signed 64-bit integer.'
    } else {
        $intConfiguredMaximumBytes = $objTomlParseContext.CapacityValue
        if ($intConfiguredMaximumBytes -lt 65536) {
            Write-Output 'project_doc_max_bytes must be at least 65536.'
        }
    }

    if (-not $objTomlParseContext.PluginTablePresent -or
        -not [string]::Equals($objTomlParseContext.PluginTableType, 'dict', [StringComparison]::Ordinal)) {
        Write-Output (
            'The project configuration must declare [plugins."github@openai-curated"] exactly once.'
        )
    } elseif (-not $objTomlParseContext.PluginEnabledPresent -or
        -not [string]::Equals($objTomlParseContext.PluginEnabledType, 'bool', [StringComparison]::Ordinal) -or
        -not $objTomlParseContext.PluginEnabledValue) {
        Write-Output (
            'The github@openai-curated plugin table must declare enabled = true exactly once.'
        )
    }

    if (-not $objTomlParseContext.FeatureTablePresent -or
        -not [string]::Equals($objTomlParseContext.FeatureTableType, 'dict', [StringComparison]::Ordinal)) {
        Write-Output 'The project configuration must declare [features] exactly once.'
    } elseif (-not $objTomlParseContext.MultiAgentPresent -or
        -not [string]::Equals($objTomlParseContext.MultiAgentType, 'bool', [StringComparison]::Ordinal) -or
        -not $objTomlParseContext.MultiAgentValue) {
        Write-Output 'The [features] table must declare multi_agent = true exactly once.'
    }

    $intAgentsBytes = [Text.Encoding]::UTF8.GetByteCount($AgentsContent)
    if ($intAgentsBytes -gt 32768) {
        Write-Output 'AGENTS.md must not exceed the ordinary 32768-byte Codex limit.'
    }
    if (($intConfiguredMaximumBytes - $intAgentsBytes) -lt 16384) {
        Write-Output 'Configured AGENTS.md capacity must retain at least 16384 bytes of reserve.'
    }

    $objAgentsMarkdownContext = Get-OperativeMarkdownContext -Content $AgentsContent
    $objClaudeMarkdownContext = Get-OperativeMarkdownContext -Content $ClaudeContent
    Get-AgentBootstrapCommandFailure -Name 'AGENTS.md' -MarkdownContext $objAgentsMarkdownContext
    Get-AgentBootstrapCommandFailure -Name 'CLAUDE.md' -MarkdownContext $objClaudeMarkdownContext
    $strAgentsOperativeContent = $objAgentsMarkdownContext.Text
    $strClaudeOperativeContent = $objClaudeMarkdownContext.Text
    $objAgentsPlacementContext = Get-MarkdownLevelTwoSectionContext `
        -MarkdownContext $objAgentsMarkdownContext `
        -Heading 'PR Review Workflow (Codex-adapted)'
    $objAgentsSafetyContext = Get-MarkdownLevelTwoSectionContext `
        -MarkdownContext $objAgentsMarkdownContext `
        -Heading 'Automated Review Loop (User-Initiated)'
    $objClaudeLoopContext = Get-MarkdownLevelTwoSectionContext `
        -MarkdownContext $objClaudeMarkdownContext `
        -Heading 'Automated Review Loop'
    $objClaudeReviewContext = Get-MarkdownLevelTwoSectionContext `
        -MarkdownContext $objClaudeMarkdownContext `
        -Heading 'Handling Code Review Comments'
    foreach ($strImportFailure in @(Get-ClaudeImportFailure `
            -Name 'CLAUDE.md' `
            -MarkdownContext $objClaudeMarkdownContext)) {
        Write-Output $strImportFailure
    }
    $arrDocuments = @(
        [pscustomobject]@{
            Name = 'AGENTS.md'
            RawContent = $AgentsContent
            Content = $strAgentsOperativeContent
            ProseContent = $objAgentsMarkdownContext.ProseText
            LevelTwoHeadings = $objAgentsMarkdownContext.LevelTwoHeadings
            ParentContent = $ParentAgentsContent
            ExpectedUtcDate = $AgentsExpectedUtcDate
            ReviewPolicyContext = $objAgentsPlacementContext
            InventoryPrefix = 'Inline threads. Enumerate'
            SyntheticPrefix = 'Key each review-body-only finding as'
            PlacementContent = $objAgentsPlacementContext.Text
            PlacementProseContent = $objAgentsPlacementContext.ProseText
            SafetyContent = $objAgentsSafetyContext.Text
            SafetyProseContent = $objAgentsSafetyContext.ProseText
        },
        [pscustomobject]@{
            Name = 'CLAUDE.md'
            RawContent = $ClaudeContent
            Content = $strClaudeOperativeContent
            ProseContent = $objClaudeMarkdownContext.ProseText
            LevelTwoHeadings = $objClaudeMarkdownContext.LevelTwoHeadings
            ParentContent = $ParentClaudeContent
            ExpectedUtcDate = $ClaudeExpectedUtcDate
            ReviewPolicyContext = $objClaudeReviewContext
            InventoryPrefix = 'Inline review comments and threads. Enumerate'
            SyntheticPrefix = 'Assign each review-body-only finding the stable synthetic key'
            PlacementContent = $objClaudeLoopContext.Text
            PlacementProseContent = $objClaudeLoopContext.ProseText
            SafetyContent = $objClaudeLoopContext.Text
            SafetyProseContent = $objClaudeLoopContext.ProseText
        }
    )

    foreach ($objDocument in $arrDocuments) {
        $intDeferringWorkHeadingCount = @(
            $objDocument.LevelTwoHeadings |
                Where-Object {
                    [string]::Equals($_.Text, 'Deferring Work', [StringComparison]::Ordinal)
                }
        ).Count
        if ($intDeferringWorkHeadingCount -ne 1) {
            Write-Output (
                "$($objDocument.Name) must contain one exact level-two " +
                'Deferring Work heading.'
            )
        }
        $arrInventoryOwners = @(
            $objDocument.ReviewPolicyContext.TopLevelListItems |
                Where-Object {
                    $null -ne $_.Text -and $_.Text.StartsWith(
                        $objDocument.InventoryPrefix,
                        [StringComparison]::Ordinal
                    )
                }
        )
        $arrSyntheticOwners = @(
            $objDocument.ReviewPolicyContext.ProseBlocks |
                Where-Object {
                    $_.Text.StartsWith(
                        $objDocument.SyntheticPrefix,
                        [StringComparison]::Ordinal
                    )
                }
        )
        for ($intMarker = 0; $intMarker -lt $script:arrSharedStructuralLiterals.Count; $intMarker++) {
            $strLiteral = $script:arrSharedStructuralLiterals[$intMarker]
            $arrOwners = @(
                if ($intMarker -lt 3) {
                    $arrInventoryOwners
                } else {
                    $arrSyntheticOwners
                }
            )
            $intLiteralCount = if ($arrOwners.Count -eq 1) {
                @(
                    $arrOwners[0].Code |
                        Where-Object {
                            [string]::Equals($_, $strLiteral.Trim([char]96), [StringComparison]::Ordinal)
                        }
                ).Count
            } else {
                0
            }
            if ($intLiteralCount -ne 1) {
                Write-Output "$($objDocument.Name) is missing required capability marker: $strLiteral"
            }
        }
        foreach ($strLiteral in $script:arrSharedProseLiterals) {
            if (-not $objDocument.ProseContent.Contains(
                    $strLiteral,
                    [StringComparison]::Ordinal
                )) {
                Write-Output "$($objDocument.Name) is missing required capability marker: $strLiteral"
            }
        }

        $intStandingAuthorizationCount = [regex]::Matches(
            $objDocument.PlacementProseContent,
            [regex]::Escape($script:strStandingPlacementAuthorization)
        ).Count
        if ($intStandingAuthorizationCount -ne 1) {
            Write-Output (
                "$($objDocument.Name) must contain the standing direct-placement " +
                'authorization exactly once.'
            )
        }
        $strNoAdditionalAuthorizationRequest =
            'The agent MUST NOT ask the owner for that additional authorization.'
        if (-not $objDocument.PlacementProseContent.Contains(
                $strNoAdditionalAuthorizationRequest,
                [StringComparison]::Ordinal
            )) {
            Write-Output (
                "$($objDocument.Name) must contain the no-additional-authorization rule as prose."
            )
        }

        foreach ($strLiteral in $script:arrPlacementStructuralLiterals) {
            $strStructuralPattern = '(?m)^[\t ]*' +
                '(?:(?:>[\t ]*)|(?:(?:[-+*]|\d+[.)])[\t ]+))*' +
                [regex]::Escape($strLiteral) + '(?:\s|$)'
            if (-not [regex]::IsMatch(
                    $objDocument.PlacementContent,
                    $strStructuralPattern
                )) {
                Write-Output "$($objDocument.Name) is missing required direct-placement safety marker: $strLiteral"
            }
        }

        foreach ($strLiteral in $script:arrPlacementProseLiterals) {
            if (-not $objDocument.PlacementProseContent.Contains(
                    $strLiteral,
                    [StringComparison]::Ordinal
                )) {
                Write-Output "$($objDocument.Name) is missing required direct-placement safety marker: $strLiteral"
            }
        }

        foreach ($strLiteral in $script:arrObsoletePlacementLiterals) {
            if ($objDocument.Content.Contains($strLiteral, [StringComparison]::Ordinal)) {
                Write-Output (
                    "$($objDocument.Name) contains obsolete session-specific " +
                    "direct-placement authorization: $strLiteral"
                )
            }
        }

        foreach ($strLiteral in $script:arrStyleGuideRoutingLiterals) {
            $intRoutingLiteralCount = [regex]::Matches(
                $objDocument.ProseContent,
                [regex]::Escape($strLiteral)
            ).Count
            if ($intRoutingLiteralCount -ne 1) {
                Write-Output (
                    "$($objDocument.Name) must contain the style-guide routing marker " +
                    "exactly once: $strLiteral"
                )
            }
        }

        $intOnlyGenuineDeferredWorkCount = [regex]::Matches(
            $objDocument.ProseContent,
            [regex]::Escape($script:strOnlyGenuineDeferredWork)
        ).Count
        if ($intOnlyGenuineDeferredWorkCount -ne 1) {
            Write-Output (
                "$($objDocument.Name) must contain the genuine-deferral Issue rule exactly once."
            )
        }

        foreach ($strLiteral in $script:arrObsoleteDeferralLiterals) {
            if ($objDocument.Content.Contains($strLiteral, [StringComparison]::Ordinal)) {
                Write-Output "$($objDocument.Name) contains an obsolete blanket Issue rule: $strLiteral"
            }
        }
    }

    $arrAgentsLevelTwoHeadings = @(
        'Codex Execution Model and Interfaces',
        'Automated Review Loop (User-Initiated)'
    )
    foreach ($strHeading in $arrAgentsLevelTwoHeadings) {
        $intHeadingCount = @(
            $objAgentsMarkdownContext.LevelTwoHeadings |
                Where-Object {
                    [string]::Equals($_.Text, $strHeading, [StringComparison]::Ordinal)
                }
        ).Count
        if ($intHeadingCount -ne 1) {
            Write-Output "AGENTS.md must contain one exact level-two heading: $strHeading"
        }
    }
    $arrAgentsVisibleCodeSpans = [string[]]@(
        $objAgentsMarkdownContext.ProseBlocks.Code
    )
    foreach ($strLiteral in $script:arrAgentsTechnicalCodeSpans) {
        if (@($arrAgentsVisibleCodeSpans | Where-Object {
            [string]::Equals($_, $strLiteral, [StringComparison]::Ordinal)
        }).Count -eq 0) {
            Write-Output "AGENTS.md is missing required Codex marker: $strLiteral"
        }
    }
    foreach ($objContract in $script:arrAgentsNormativeProseContracts) {
        $arrCandidateOwners = if ($objContract.OwnerKind -ceq 'ListItem') {
            $objAgentsPlacementContext.TopLevelListItems
        } else {
            $objAgentsPlacementContext.ProseBlocks
        }
        $arrOwners = @(
            $arrCandidateOwners |
                Where-Object {
                    $null -ne $_.Text -and $_.Text.StartsWith(
                        $objContract.OwnerPrefix,
                        [StringComparison]::Ordinal
                    )
                }
        )
        if ($arrOwners.Count -ne 1 -or
            -not $arrOwners[0].Text.Contains(
                $objContract.Literal,
                [StringComparison]::Ordinal
            )) {
            Write-Output (
                'AGENTS.md must contain required policy as prose: ' +
                $objContract.Literal
            )
        }
    }
    $arrClaudeVisibleCodeSpans = [string[]]@(
        $objClaudeMarkdownContext.ProseBlocks.Code
    )
    foreach ($strLiteral in $script:arrClaudeTechnicalCodeSpans) {
        if (@($arrClaudeVisibleCodeSpans | Where-Object {
            [string]::Equals($_, $strLiteral, [StringComparison]::Ordinal)
        }).Count -eq 0) {
            Write-Output "CLAUDE.md is missing required Claude marker: $strLiteral"
        }
    }
    if (-not $objClaudeMarkdownContext.ProseText.Contains(
            $script:strClaudeTechnicalProse,
            [StringComparison]::Ordinal
        )) {
        Write-Output (
            'CLAUDE.md is missing required Claude marker: ' +
            $script:strClaudeTechnicalProse
        )
    }
    foreach ($objSafetyLimitContract in $script:arrSafetyLimitContracts) {
        $objSafetyDocument = $arrDocuments |
            Where-Object {
                $_.Name -ceq $objSafetyLimitContract.DocumentName
            }
        $strStructuralLimitPattern = '(?m)^' +
            [regex]::Escape($objSafetyLimitContract.StructuralLiteral)
        $strProseLimitPattern = '(?m)^' +
            [regex]::Escape($objSafetyLimitContract.ProseLiteral) + '(?:\s|$)'
        if ([regex]::Matches(
                $objSafetyDocument.SafetyContent,
                $strStructuralLimitPattern
            ).Count -ne 1 -or
            [regex]::Matches(
                $objSafetyDocument.SafetyProseContent,
                $strProseLimitPattern
            ).Count -ne 1) {
            Write-Output $objSafetyLimitContract.Failure
        }
    }

    foreach ($objDocument in $arrDocuments) {
        $arrMetadataFailures = @(Get-PublishedEndpointMetadataFailure `
                -Name $objDocument.Name `
                -CurrentContent $objDocument.RawContent `
                -ParentContent $objDocument.ParentContent `
                -ExpectedUtcDate $objDocument.ExpectedUtcDate `
                -IsNewDocumentTransition (
                    $null -eq $objDocument.ParentContent -and
                    -not [string]::IsNullOrEmpty($objDocument.ExpectedUtcDate)
                ))
        foreach ($strMetadataFailure in $arrMetadataFailures) {
            Write-Output $strMetadataFailure
        }
    }
}

function Assert-Failure {
    # .SYNOPSIS
    # Confirms that an agent-instruction mutation fails closed.
    #
    # .DESCRIPTION
    # Confirms that a mutated fixture reports the expected diagnostic.
    # The default uses a case-insensitive literal substring. ExactDiagnostic
    # requires ordinal equality with the complete diagnostic.
    #
    # .PARAMETER Name
    # The fixture or document name to use in diagnostics.
    #
    # .PARAMETER AgentsContent
    # The root AGENTS.md content to validate.
    #
    # .PARAMETER ClaudeContent
    # The root CLAUDE.md content to validate.
    #
    # .PARAMETER CodexConfigContent
    # The Codex configuration content to validate.
    #
    # .PARAMETER Failure
    # The expected literal fragment, or the complete string with ExactDiagnostic.
    #
    # .PARAMETER ExactDiagnostic
    # Requires an exact ordinal match against the full diagnostic string.
    #
    # .PARAMETER ParentAgentsContent
    # The optional parent AGENTS.md content used by the fixture. Null means no
    # parent; empty text is invalid when a published parent exists.
    #
    # .PARAMETER ParentClaudeContent
    # The optional parent CLAUDE.md content used by the fixture. Null means no
    # parent; empty text is invalid when a published parent exists.
    #
    # .PARAMETER AgentsExpectedUtcDate
    # The expected AGENTS.md metadata date in UTC.
    #
    # .PARAMETER ClaudeExpectedUtcDate
    # The expected CLAUDE.md metadata date in UTC.
    #
    # .EXAMPLE
    # Assert-Failure @hashtableArguments
    # # Use fixture content with invalid TOML and a Failure value of 'valid TOML'.
    # # Writes no success output when a diagnostic contains the fragment.
    #
    # .EXAMPLE
    # Assert-Failure @hashtableArguments -ExactDiagnostic
    # # Set Failure to 'The project configuration must contain valid TOML.' for that same fixture.
    # # Writes no success output when the complete diagnostic matches exactly. Otherwise throws.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. Throws when validation reports no failure or no diagnostic matches.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 2.0.20261228.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter()][string] $Name,

        [Parameter()]
        [string] $AgentsContent = $script:strAgentsContent,

        [Parameter()]
        [string] $ClaudeContent = $script:strClaudeContent,

        [Parameter()]
        [string] $CodexConfigContent = $script:strCodexConfigContent,

        [Parameter(Mandatory)]
        [string] $Failure,

        [Parameter()][switch] $ExactDiagnostic,

        [Parameter()]
        [AllowNull()]
        [AllowEmptyString()]
        [object] $ParentAgentsContent,

        [Parameter()]
        [AllowNull()]
        [AllowEmptyString()]
        [object] $ParentClaudeContent,

        [Parameter()]
        [AllowEmptyString()]
        [string] $AgentsExpectedUtcDate = '',

        [Parameter()]
        [AllowEmptyString()]
        [string] $ClaudeExpectedUtcDate = ''
    )

    if ([string]::IsNullOrEmpty($Name)) {
        Write-Verbose "Testing rejected mutation: $Failure"
    } else {
        Write-Verbose "Testing rejected mutation '$Name': $Failure"
    }
    $arrFailures = @(Get-AgentInstructionFailure `
            -AgentsContent $AgentsContent `
            -ClaudeContent $ClaudeContent `
            -CodexConfigContent $CodexConfigContent `
            -ParentAgentsContent $ParentAgentsContent `
            -ParentClaudeContent $ParentClaudeContent `
            -AgentsExpectedUtcDate $AgentsExpectedUtcDate `
            -ClaudeExpectedUtcDate $ClaudeExpectedUtcDate)
    if ($arrFailures.Count -eq 0) {
        throw "Mutation for '$Failure' did not fail closed."
    }
    $boolExpectedFailure = if ($ExactDiagnostic) {
        Test-OrdinalStringArrayMembership -Value $arrFailures -Candidate $Failure
    } else {
        @($arrFailures -match [regex]::Escape($Failure)).Count -gt 0
    }
    if (-not $boolExpectedFailure) {
        throw "Mutation for '$Failure' failed for the wrong reason. Failures: $($arrFailures -join '; ')"
    }
}

function Assert-FixtureAccepted {
    # .SYNOPSIS
    # Confirms that an agent-instruction fixture is accepted.
    #
    # .DESCRIPTION
    # Applies one valid agent-instruction fixture and confirms that validation returns no diagnostics.
    #
    # .PARAMETER Name
    # The fixture or document name to use in diagnostics.
    #
    # .PARAMETER AgentsContent
    # The root AGENTS.md content to validate.
    #
    # .PARAMETER ClaudeContent
    # The root CLAUDE.md content to validate.
    #
    # .PARAMETER CodexConfigContent
    # The Codex configuration content to validate.
    #
    # .PARAMETER ParentAgentsContent
    # The optional parent AGENTS.md content used by the fixture. Null means no
    # parent; empty text is invalid when a published parent exists.
    #
    # .PARAMETER ParentClaudeContent
    # The optional parent CLAUDE.md content used by the fixture. Null means no
    # parent; empty text is invalid when a published parent exists.
    #
    # .PARAMETER AgentsExpectedUtcDate
    # The expected AGENTS.md metadata date in UTC.
    #
    # .PARAMETER ClaudeExpectedUtcDate
    # The expected CLAUDE.md metadata date in UTC.
    #
    # .EXAMPLE
    # Assert-FixtureAccepted -AgentsContent $strNewDayReset `
    #     -ParentAgentsContent $strPreviousDateParent -AgentsExpectedUtcDate '2024-03-01'
    #
    # # With prepared content expected to pass validation, returns no output.
    # # The helper throws if validation reports a failure for that content.
    #
    # .EXAMPLE
    # Assert-FixtureAccepted -ParentAgentsContent $strAgentsContent
    # # With the admitted AGENTS.md content as both endpoints, the unchanged
    # # metadata passes and returns no pipeline output.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. Fixture validation failures throw.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 2.0.20261230.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter()][string] $Name,

        [Parameter()]
        [string] $AgentsContent = $script:strAgentsContent,

        [Parameter()]
        [string] $ClaudeContent = $script:strClaudeContent,

        [Parameter()]
        [string] $CodexConfigContent = $script:strCodexConfigContent,

        [Parameter()]
        [AllowNull()]
        [AllowEmptyString()]
        [object] $ParentAgentsContent,

        [Parameter()]
        [AllowNull()]
        [AllowEmptyString()]
        [object] $ParentClaudeContent,

        [Parameter()]
        [AllowEmptyString()]
        [string] $AgentsExpectedUtcDate = '',

        [Parameter()]
        [AllowEmptyString()]
        [string] $ClaudeExpectedUtcDate = ''
    )

    if ([string]::IsNullOrEmpty($Name)) {
        Write-Verbose 'Testing accepted fixture.'
    } else {
        Write-Verbose "Testing accepted fixture: $Name."
    }
    $arrFailures = @(Get-AgentInstructionFailure `
            -AgentsContent $AgentsContent `
            -ClaudeContent $ClaudeContent `
            -CodexConfigContent $CodexConfigContent `
            -ParentAgentsContent $ParentAgentsContent `
            -ParentClaudeContent $ParentClaudeContent `
            -AgentsExpectedUtcDate $AgentsExpectedUtcDate `
            -ClaudeExpectedUtcDate $ClaudeExpectedUtcDate)
    if ($arrFailures.Count -gt 0) {
        throw "Accepted fixture failed validation: $($arrFailures -join '; ')"
    }
}

#endregion Private helper functions

#region Repository validation

$strWorkflowsDirectoryPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($PSScriptRoot)
$strGitHubDirectoryPath = [IO.Path]::GetDirectoryName($strWorkflowsDirectoryPath)
$strRepositoryRootPath = [IO.Path]::GetDirectoryName($strGitHubDirectoryPath)
$strAgentsPath = Get-WindowsSafeRepositoryPath `
    -RepositoryRootPath $strRepositoryRootPath `
    -RepositoryRelativePath 'AGENTS.md'
$strClaudePath = Get-WindowsSafeRepositoryPath `
    -RepositoryRootPath $strRepositoryRootPath `
    -RepositoryRelativePath 'CLAUDE.md'
$strCodexConfigPath = Get-WindowsSafeRepositoryPath `
    -RepositoryRootPath $strRepositoryRootPath `
    -RepositoryRelativePath '.codex/config.toml'
$strDocsInstructionsPath = Get-WindowsSafeRepositoryPath `
    -RepositoryRootPath $strRepositoryRootPath `
    -RepositoryRelativePath '.github/instructions/docs.instructions.md'
$arrGovernedInstructionDocuments = @(
    [pscustomobject]@{
        Path = 'AGENTS.md'
        MaximumBytes = $intAgentsMaximumInputBytes
        RequiresMetadata = $true
        RequiresVersion = $true
    },
    [pscustomobject]@{
        Path = 'CLAUDE.md'
        MaximumBytes = $intClaudeMaximumInputBytes
        RequiresMetadata = $true
        RequiresVersion = $true
    },
    [pscustomobject]@{
        Path = '.github/copilot-instructions.md'
        MaximumBytes = $intInstructionDocumentMaximumInputBytes
        RequiresMetadata = $false
        RequiresVersion = $false
    },
    [pscustomobject]@{
        Path = '.github/instructions/docs.instructions.md'
        MaximumBytes = $intDocsInstructionsMaximumInputBytes
        RequiresMetadata = $true
        RequiresVersion = $true
    },
    [pscustomobject]@{
        Path = '.github/instructions/yaml.instructions.md'
        MaximumBytes = $intInstructionDocumentMaximumInputBytes
        RequiresMetadata = $true
        RequiresVersion = $true
    }
)
$arrGovernedMetadataDocuments = @($arrGovernedInstructionDocuments) + @(
    [pscustomobject]@{
        Path = 'docs/ISSUE_EVALUATION_PROMPT.md'
        MaximumBytes = $intInstructionDocumentMaximumInputBytes
        RequiresMetadata = $true
        RequiresVersion = $false
    },
    [pscustomobject]@{
        Path = 'STYLE_GUIDE_RATIONALE.md'
        MaximumBytes = $intStyleGuideRationaleMaximumInputBytes
        RequiresMetadata = $true
        RequiresVersion = $false
    }
)
$arrGovernedMetadataDocuments += @(
    $script:arrOperationalLintGuidePaths | ForEach-Object {
        [pscustomobject]@{
        Path = $_
        MaximumBytes = $intInstructionDocumentMaximumInputBytes
        RequiresMetadata = $true
        RequiresVersion = $false
        }
    }
)
$boolInputRevisionBound = $PSBoundParameters.ContainsKey('InputRevision')
$boolPublishedBaselineBound = $PSBoundParameters.ContainsKey('PublishedBaselineRevision')
$boolRevisionArgumentBound = $boolInputRevisionBound -or $boolPublishedBaselineBound
if ($RequireStagedInputMatch -and ($MetadataClassificationOnly -or $FinalizeMetadataNow -or
        $ProposedPolicy -or $boolRevisionArgumentBound)) {
    throw 'Staged-input matching cannot be combined with revision validation or endpoint modes.'
}
$strValidatedInputRevision = $InputRevision
$strEffectivePublishedBaselineRevision = $PublishedBaselineRevision
$strPublishedFinalRevision = $InputRevision
$boolPublishedEndpointsRequested = -not [string]::IsNullOrEmpty($PublishedBaselineRevision)
if ($ProposedPolicy -and ($SelfTest -or $MetadataClassificationOnly -or $FinalizeMetadataNow -or
        -not $boolPublishedEndpointsRequested -or [string]::IsNullOrEmpty($InputRevision) -or
        $InputRevision -ceq $PublishedBaselineRevision -or
        $InputRevision -ceq ('0' * 40) -or $PublishedBaselineRevision -ceq ('0' * 40))) {
    throw 'ProposedPolicy requires distinct nonzero exact B/H endpoints and cannot combine other modes.'
}
if ($MetadataClassificationOnly -and ($SelfTest -or -not $boolPublishedEndpointsRequested)) {
    throw 'MetadataClassificationOnly requires exact B/H endpoints and cannot run with SelfTest.'
}
if ($FinalizeMetadataNow -and ($SelfTest -or $MetadataClassificationOnly -or
        -not $boolPublishedEndpointsRequested)) {
    throw 'FinalizeMetadataNow requires exact B/H endpoints and cannot run with other modes.'
}
if ($boolPublishedEndpointsRequested -and [string]::IsNullOrEmpty($InputRevision)) {
    throw 'An exact published baseline requires an exact input commit.'
}
$boolLocalPullRequestBaseHasOtherMode = $MetadataClassificationOnly -or $FinalizeMetadataNow -or
    $ProposedPolicy -or $boolRevisionArgumentBound
if ($SelfTest -and $boolLocalPullRequestBaseHasOtherMode) {
    throw 'SelfTest cannot be combined with revision validation or endpoint modes.'
}
if ($boolInputRevisionBound -and [string]::IsNullOrEmpty($InputRevision)) {
    throw 'InputRevision requires a nonempty full lowercase commit hash when supplied.'
}
if ($boolPublishedBaselineBound -and [string]::IsNullOrEmpty($PublishedBaselineRevision)) {
    throw 'PublishedBaselineRevision requires a nonempty full lowercase commit hash when supplied.'
}
$strCheckedOutRevision = Resolve-GitCommitRevision `
    -RepositoryRootPath $strRepositoryRootPath -Revision 'HEAD'
$strVerifiedLocalBranch = ''
$hashtableLocalPullRequestBaseEnvironmentArguments = @{
    RepositoryRootPath = $strRepositoryRootPath
    SelfTest = [bool]$SelfTest
    HasOtherMode = $boolLocalPullRequestBaseHasOtherMode
    CheckedOutRevision = $strCheckedOutRevision
    ReferenceToCheckedOutBranch = [ref]$strVerifiedLocalBranch
}
$strLocalPullRequestBaseRevision =
    Get-LocalPullRequestBaseRevisionFromEnvironment @hashtableLocalPullRequestBaseEnvironmentArguments
foreach ($strRevision in @($InputRevision, $PublishedBaselineRevision)) {
    if ([string]::IsNullOrEmpty($strRevision)) {
        continue
    }
    if ($strRevision -cnotmatch '\A[0-9a-f]{40}\z') {
        throw 'Instruction validation requires a full lowercase commit hash.'
    }
    $strResolvedRevision = Resolve-GitCommitRevision `
        -RepositoryRootPath $strRepositoryRootPath -Revision $strRevision
    if ($strResolvedRevision -cne $strRevision) {
        throw "The instruction input commit is unavailable: $strRevision"
    }
}
if ($ProposedPolicy) {
    if ($strCheckedOutRevision -cne $InputRevision) {
        throw 'The proposed instruction checker must be checked out at the exact candidate head.'
    }
    Write-Output ("PROPOSED_POLICY_TRANSITION: B=$PublishedBaselineRevision H=$InputRevision. " +
        'Candidate checker code supplies diagnostics, not accepted-policy, owner or merge authority.')
} elseif ($boolPublishedEndpointsRequested -and $strCheckedOutRevision -cne $PublishedBaselineRevision) {
    throw 'The trusted instruction checker must be checked out at the accepted baseline.'
}

$strMainValidatorRelativePath = '.github/workflows/Test-AgentInstructions.ps1'
$strExtractedSelfTestPath = '.github/workflows/Test-AgentInstructions.SelfTest.ps1'
$arrAdmittedSelfTestBytes = $null
$boolExactStagedSelfTest = $RequireStagedInputMatch -and $SelfTest
$dictionaryAdmittedStagedEntry = $null
$setStagedInputPath = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
$setStagedSetupPath = $setStagedInputPath
$dictionaryStagedValidatorDigest = [Collections.Generic.Dictionary[string, string]]::new([StringComparer]::Ordinal)
if ($RequireStagedInputMatch) {
    $dictionaryAdmittedStagedEntry = Get-StagedCandidateEntryMap -RepositoryRootPath $strRepositoryRootPath `
        -MaximumPathBytes $intGitPathListMaximumBytes
    $dictionaryCheckoutEntry = Get-StagedCandidateEntryMap -RepositoryRootPath $strRepositoryRootPath `
        -MaximumPathBytes $intGitPathListMaximumBytes -Revision $strCheckedOutRevision
    foreach ($objCandidateEntry in $dictionaryAdmittedStagedEntry.GetEnumerator()) {
        $objCheckoutEntry = $null
        if (-not $dictionaryCheckoutEntry.TryGetValue($objCandidateEntry.Key, [ref]$objCheckoutEntry)) {
            [void]$setStagedInputPath.Add($objCandidateEntry.Key)
            continue
        }
        $objIndexValue = $objCandidateEntry.Value
        # Git's A/C/M/R filter excludes deletions and changes between file types.
        # Within the regular-file type, staged executable-mode changes are M.
        $boolSameEntryType = $objIndexValue.Mode -ceq $objCheckoutEntry.Mode -or
            ($objIndexValue.Mode.StartsWith('100', [StringComparison]::Ordinal) -and
                $objCheckoutEntry.Mode.StartsWith('100', [StringComparison]::Ordinal))
        if ($boolSameEntryType -and ($objIndexValue.Mode -cne $objCheckoutEntry.Mode -or
                $objIndexValue.ObjectId -cne $objCheckoutEntry.ObjectId)) {
            [void]$setStagedInputPath.Add($objCandidateEntry.Key)
        }
    }
    # Required setup bytes must match even when a previously nonregular
    # checkout entry becomes a regular staged file. Other paths keep ACMR selection.
    $setStagedSetupPath = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $arrStagedSetupPath = @((Get-AgentSetupInputSpec -ErrorAction Stop).Path) +
        @($strMainValidatorRelativePath, $strExtractedSelfTestPath, '.codex/config.toml')
    foreach ($strStagedSetupPath in $arrStagedSetupPath) {
        if ($setStagedInputPath.Contains($strStagedSetupPath)) {
            [void]$setStagedSetupPath.Add($strStagedSetupPath)
            continue
        }
        $objSetupCandidateEntry = $null
        $objSetupCheckoutEntry = $null
        if ($dictionaryAdmittedStagedEntry.TryGetValue($strStagedSetupPath, [ref]$objSetupCandidateEntry) -and
            $objSetupCandidateEntry.Mode -ceq '100644' -and
            $dictionaryCheckoutEntry.TryGetValue($strStagedSetupPath, [ref]$objSetupCheckoutEntry) -and
            -not $objSetupCheckoutEntry.Mode.StartsWith('100', [StringComparison]::Ordinal)) {
            [void]$setStagedSetupPath.Add($strStagedSetupPath)
        }
    }
    $objValidatorDigest = [Security.Cryptography.SHA256]::Create()
    try {
        foreach ($strExecutableInputPath in @($strMainValidatorRelativePath, $strExtractedSelfTestPath)) {
            $boolSelectedExecutable = $setStagedSetupPath.Contains($strExecutableInputPath)
            if (-not ($boolSelectedExecutable -or $boolExactStagedSelfTest)) {
                continue
            }
            $strExecutableInputFullPath = Get-WindowsSafeRepositoryPath `
                -RepositoryRootPath $strRepositoryRootPath -RepositoryRelativePath $strExecutableInputPath
            $arrAdmittedValidator = Read-RepositoryInputData -Path $strExecutableInputFullPath `
                -RepositoryRootPath $strRepositoryRootPath -RepositoryRelativePath $strExecutableInputPath `
                -DisplayName $strExecutableInputPath -MaximumBytes $intGitPathListMaximumBytes `
                -RequireIndexContentMatch -StagedEntry $dictionaryAdmittedStagedEntry
            if ([string]::Equals($strExecutableInputPath, $strExtractedSelfTestPath, [StringComparison]::Ordinal)) {
                $arrAdmittedSelfTestBytes = $arrAdmittedValidator
            } else {
                $objExecutingValidatorExtent = $MyInvocation.MyCommand.ScriptBlock.Ast.Extent
                $strAdmittedValidator = ConvertFrom-StrictUtf8Data -Bytes $arrAdmittedValidator `
                    -DisplayName 'Admitted staged main validator'
                if (-not [string]::Equals($objExecutingValidatorExtent.File, $strExecutableInputFullPath,
                        [StringComparison]::Ordinal) -or
                    -not [string]::Equals($objExecutingValidatorExtent.Text, $strAdmittedValidator,
                        [StringComparison]::Ordinal)) {
                    throw 'The executing checker differs from the admitted staged main validator.'
                }
            }
            if ($SelfTest) {
                $dictionaryStagedValidatorDigest.Add($strExecutableInputPath,
                    [BitConverter]::ToString($objValidatorDigest.ComputeHash($arrAdmittedValidator)).Replace('-', '').ToLowerInvariant())
            }
        }
    } finally {
        $objValidatorDigest.Dispose()
    }
    Assert-StagedCandidateEntryMap -RepositoryRootPath $strRepositoryRootPath `
        -Expected $dictionaryAdmittedStagedEntry -MaximumPathBytes $intGitPathListMaximumBytes
}

$arrTrackedRepositoryPaths = if ($RequireStagedInputMatch) {
    # Git path keys can share names with PowerShell dictionary members.
    @($dictionaryAdmittedStagedEntry.psbase.Keys)
} else {
    @(Read-GitTrackedPath -RepositoryRootPath $strRepositoryRootPath `
        -Revision $strValidatedInputRevision -MaximumBytes $intGitPathListMaximumBytes)
}
$arrTrackedRepositoryPaths = @($arrTrackedRepositoryPaths)

# Apply the name-wide rule before classification-only can return. The complete
# target inventory is independent of checkout state and metadata exemptions.
$arrCompiledPythonFailures = @(Get-TrackedCompiledPythonFailure -TrackedPath $arrTrackedRepositoryPaths)
if ($arrCompiledPythonFailures.Count -gt 0) {
    throw ($arrCompiledPythonFailures -join [Environment]::NewLine)
}

# Classification is candidate data. Use only the existing bounded safe readers.
$strDocumentClassificationRelativePath = '.github/document-metadata-classification.json'
$strDocumentClassificationPath = Get-WindowsSafeRepositoryPath `
    -RepositoryRootPath $strRepositoryRootPath `
    -RepositoryRelativePath $strDocumentClassificationRelativePath
$strDocumentClassificationContent = if ([string]::IsNullOrEmpty($strValidatedInputRevision)) {
    ConvertFrom-StrictUtf8Data `
        -Bytes (Read-RepositoryInputData `
            -Path $strDocumentClassificationPath `
            -RepositoryRootPath $strRepositoryRootPath `
            -RepositoryRelativePath $strDocumentClassificationRelativePath `
            -DisplayName $strDocumentClassificationRelativePath `
            -MaximumBytes $intDocumentClassificationMaximumInputBytes `
            -RequireIndexContentMatch:$RequireStagedInputMatch -StagedEntry $dictionaryAdmittedStagedEntry) `
        -DisplayName $strDocumentClassificationRelativePath
} else {
    Read-GitRevisionText `
        -RepositoryRootPath $strRepositoryRootPath `
        -Revision $strValidatedInputRevision `
        -RepositoryRelativePath $strDocumentClassificationRelativePath `
        -MaximumBytes $intDocumentClassificationMaximumInputBytes `
        -RequireRegularFile
}
$objDocumentClassificationContext = Get-DocumentMetadataClassificationContext `
    -Content $strDocumentClassificationContent `
    -TrackedPath $arrTrackedRepositoryPaths
if ($null -ne $objDocumentClassificationContext.Failure) {
    throw $objDocumentClassificationContext.Failure
}
$strDocumentClassificationBaselineRevision = if ($boolPublishedEndpointsRequested) {
    $PublishedBaselineRevision
} elseif (-not [string]::IsNullOrEmpty($strLocalPullRequestBaseRevision)) {
    $strLocalPullRequestBaseRevision
} elseif (-not [string]::IsNullOrEmpty($strValidatedInputRevision)) {
    $strValidatedInputRevision
} else {
    $strCheckedOutRevision
}
$boolHasTrustedBaselineClassificationManifest = $false
$arrTrustedBaselineClassificationExemptPaths = @()
$arrTrustedBaselineClassificationGeneratedPaths = @()
$arrTrustedBaselineClassificationAuthorizedExemptionPaths = @()
if (-not [string]::IsNullOrEmpty($strDocumentClassificationBaselineRevision)) {
    $strBaselineDocumentClassificationContent = Read-OptionalPublishedBaselineDocumentText `
        -RepositoryRootPath $strRepositoryRootPath `
        -Revision $strDocumentClassificationBaselineRevision `
        -RepositoryRelativePath $strDocumentClassificationRelativePath `
        -CurrentMaximumBytes $intDocumentClassificationMaximumInputBytes
    if ($null -ne $strBaselineDocumentClassificationContent) {
        $arrBaselineClassificationTrackedPaths = @(Read-GitTrackedPath `
                -RepositoryRootPath $strRepositoryRootPath `
                -Revision $strDocumentClassificationBaselineRevision `
                -MaximumBytes $intGitPathListMaximumBytes)
        $objBaselineDocumentClassificationContext = Get-DocumentMetadataClassificationContext `
            -Content $strBaselineDocumentClassificationContent `
            -TrackedPath $arrBaselineClassificationTrackedPaths
        if ($null -ne $objBaselineDocumentClassificationContext.Failure) {
            throw ('The trusted baseline document classification is invalid: ' +
                $objBaselineDocumentClassificationContext.Failure)
        }
        $boolHasTrustedBaselineClassificationManifest = $true
        $arrTrustedBaselineClassificationExemptPaths = @(
            $objBaselineDocumentClassificationContext.ExemptPaths)
        $arrTrustedBaselineClassificationGeneratedPaths = @(
            $objBaselineDocumentClassificationContext.GeneratedPaths)
        $arrTrustedBaselineClassificationAuthorizedExemptionPaths = @(
            $objBaselineDocumentClassificationContext.AuthorizedExemptionPaths)
    }
}
$strTrustedBaselineValidatorSha256 = ''
if (-not $boolHasTrustedBaselineClassificationManifest -and
    -not [string]::IsNullOrEmpty($strDocumentClassificationBaselineRevision)) {
    $strValidatorRelativePath = '.github/workflows/Test-AgentInstructions.ps1'
    $strBaselineValidatorId = Get-GitRegularFileBlobId -RepositoryRootPath $strRepositoryRootPath `
        -Revision $strDocumentClassificationBaselineRevision -RepositoryRelativePath $strValidatorRelativePath
    $strBaselineValidatorDisplayName = "$strDocumentClassificationBaselineRevision`:$strValidatorRelativePath"
    $arrTrustedPriorValidatorBytes = Read-ExactGitBlobData -RepositoryRootPath $strRepositoryRootPath `
        -BlobId $strBaselineValidatorId -MaximumBytes 573440 -DisplayName $strBaselineValidatorDisplayName `
        -ReadFailureMessage "Could not read $strBaselineValidatorDisplayName from Git."
    $null = ConvertFrom-StrictUtf8Data -Bytes $arrTrustedPriorValidatorBytes `
        -DisplayName $strBaselineValidatorDisplayName
    $objPriorValidatorSha256 = [Security.Cryptography.SHA256]::Create()
    try {
        $strTrustedBaselineValidatorSha256 = ([BitConverter]::ToString(
                $objPriorValidatorSha256.ComputeHash($arrTrustedPriorValidatorBytes)
            )).Replace('-', '').ToLowerInvariant()
    } finally {
        $objPriorValidatorSha256.Dispose()
    }
}

$arrDocumentClassificationExpansionFailures = @(if ($boolHasTrustedBaselineClassificationManifest) {
    @(Get-DocumentMetadataClassificationExpansionFailure `
        -HasTrustedBaselineManifest $true `
        -TrustedBaselineExemptPath $arrTrustedBaselineClassificationExemptPaths `
        -TrustedBaselineAuthorizedExemptionPath $arrTrustedBaselineClassificationAuthorizedExemptionPaths `
        -CandidateExemptPath $objDocumentClassificationContext.ExemptPaths `
        -TrustedBaselineGeneratedPath $arrTrustedBaselineClassificationGeneratedPaths `
        -CandidateGeneratedPath $objDocumentClassificationContext.GeneratedPaths)
} else {
    @(Get-InitialDocumentMetadataClassificationFailure `
        -BaselineRevision $strDocumentClassificationBaselineRevision `
        -TrustedBaselineValidatorSha256 $strTrustedBaselineValidatorSha256 `
        -CandidateContext $objDocumentClassificationContext)
})
if ($arrDocumentClassificationExpansionFailures.Count -gt 0) {
    throw ('Document classification expansion failed:' + [Environment]::NewLine + '- ' +
        ($arrDocumentClassificationExpansionFailures -join ([Environment]::NewLine + '- ')))
}
# Generated exemption affects metadata content only, not candidate Git type.
foreach ($strGeneratedMetadataPath in $objDocumentClassificationContext.GeneratedPaths) {
    $strGeneratedBlobId = Get-GitRegularFileBlobId -RepositoryRootPath $strRepositoryRootPath `
        -Revision $strValidatedInputRevision -RepositoryRelativePath $strGeneratedMetadataPath `
        -RequireStagedTreeMembership:$RequireStagedInputMatch -StagedEntry $dictionaryAdmittedStagedEntry
    $null = Read-ExactGitBlobData -RepositoryRootPath $strRepositoryRootPath -BlobId $strGeneratedBlobId `
        -MaximumBytes 16 -DisplayName $strGeneratedMetadataPath `
        -ReadFailureMessage "Generated Git object unavailable: $strGeneratedMetadataPath" -TypeOnly
}
if ($MetadataClassificationOnly) {
    Write-Output ("Metadata classification data validated: B=$PublishedBaselineRevision H=$InputRevision. " +
        'This is not first-install, owner or merge authority.')
    return
}

Write-Verbose 'Checking repository setup inputs and the locked Markdown parser.'
$hashtableAgentSetupReadArguments = @{
    RepositoryRootPath = $strRepositoryRootPath
    Revision = $strValidatedInputRevision
    RequireStagedInputMatch = $RequireStagedInputMatch
    StagedEntry = $dictionaryAdmittedStagedEntry
}
if (-not $boolExactStagedSelfTest) {
    $hashtableAgentSetupReadArguments.StagedInputPath = $setStagedSetupPath
}
$hashtableAgentSetupContent = Read-AgentSetupInputContent @hashtableAgentSetupReadArguments

$arrBootstrapFailures = @(Get-MarkdownParserBootstrapFailure `
        -RepositoryRootPath $strRepositoryRootPath)
if ($arrBootstrapFailures.Count -gt 0) {
    throw ($arrBootstrapFailures -join [Environment]::NewLine)
}

$arrPublishedBaselinePaths = @()
$arrPublishedChangedPaths = @()
if ($boolPublishedEndpointsRequested) {
    if (-not [string]::IsNullOrEmpty(
            $strEffectivePublishedBaselineRevision
        )) {
        $arrPublishedBaselinePaths = @(Read-GitTrackedPath `
            -RepositoryRootPath $strRepositoryRootPath `
            -Revision $strEffectivePublishedBaselineRevision `
            -MaximumBytes $intGitPathListMaximumBytes)
    }
    $arrPublishedChangedPaths = @(
        Read-GitPublishedEndpointChangedPath `
            -RepositoryRootPath $strRepositoryRootPath `
            -BaselineRevision $PublishedBaselineRevision `
            -FinalRevision $strPublishedFinalRevision `
            -MaximumBytes $intGitPathListMaximumBytes
    )
}
$arrPublishedDecisionPaths = @(
    @($arrPublishedBaselinePaths + $arrTrackedRepositoryPaths +
        $arrPublishedChangedPaths) |
        Where-Object {
            $_ -cmatch $script:strDecisionRecordDirectoryPathPattern
        }
)
$arrPublishedGovernedInstructionPaths = @(
    @($arrPublishedBaselinePaths + $arrTrackedRepositoryPaths +
        $arrPublishedChangedPaths) |
        Where-Object {
            Test-GovernedInstructionInventoryPath `
                -RepositoryRelativePath ([string]$_)
        }
)
$arrDecisionRecordInventoryCandidates = @(
    @($arrTrackedRepositoryPaths + $arrPublishedDecisionPaths) |
        Where-Object {
            $_ -cmatch $script:strDecisionRecordDirectoryPathPattern
        }
)
$arrDecisionRecordInventoryPaths = @(
    Get-OrdinalUniqueString -Value $arrDecisionRecordInventoryCandidates
)
$arrDecisionRecordDocuments = @(
    foreach ($strDecisionRecordPath in $arrDecisionRecordInventoryPaths) {
        [pscustomobject]@{
            Path = $strDecisionRecordPath
            MaximumBytes = $intInstructionDocumentMaximumInputBytes
            RequiresMetadata = $true
            RequiresVersion = $false
        }
    }
)
$arrGovernedMetadataDocuments += $arrDecisionRecordDocuments
$arrTrackedGovernedInstructionPathCandidates = @(
    @($arrTrackedRepositoryPaths + $arrPublishedGovernedInstructionPaths) |
        Where-Object {
            Test-GovernedInstructionInventoryPath `
                -RepositoryRelativePath ([string] $_)
        }
)
$arrTrackedGovernedInstructionPaths = @(
    Get-OrdinalUniqueString -Value $arrTrackedGovernedInstructionPathCandidates
)
$arrGovernedInstructionInventoryFailures = @(
    Get-GovernedInstructionInventoryFailure `
        -CatalogPaths @($arrGovernedInstructionDocuments.Path) `
        -TrackedPaths $arrTrackedGovernedInstructionPaths
)
if ($arrGovernedInstructionInventoryFailures.Count -gt 0) {
    throw (
        'Governed instruction inventory failed:' + [Environment]::NewLine + '- ' +
        ($arrGovernedInstructionInventoryFailures -join ([Environment]::NewLine + '- '))
    )
}

$arrGovernedMetadataDocuments += [pscustomobject]@{
    Path = 'STYLE_GUIDE.md'
    MaximumBytes = $intStyleGuideMaximumInputBytes
    RequiresMetadata = $true
    RequiresVersion = $true
}
$arrDiscoveredGovernedMarkdownPaths = @(
    Get-DiscoveredGovernedMarkdownDocumentPath `
        -CandidatePath $arrTrackedRepositoryPaths `
        -KnownGovernedPath @($arrGovernedMetadataDocuments.Path) `
        -ExemptPath $objDocumentClassificationContext.ExemptPaths)
$arrDiscoveredGovernedMetadataDocuments = @(
    foreach ($strDiscoveredGovernedMarkdownPath in $arrDiscoveredGovernedMarkdownPaths) {
        $hashtableDiscoveredMaximumArguments = @{
            RepositoryRelativePath = $strDiscoveredGovernedMarkdownPath
            DefaultMaximumBytes = $intInstructionDocumentMaximumInputBytes
            RatingScaleMaximumBytes = $intReaderSkillRatingScaleMaximumInputBytes
        }
        $intDiscoveredGovernedMarkdownMaximumBytes = Get-DiscoveredGovernedMarkdownInputLimit `
            @hashtableDiscoveredMaximumArguments
        [pscustomobject]@{
            Path = $strDiscoveredGovernedMarkdownPath
            MaximumBytes = $intDiscoveredGovernedMarkdownMaximumBytes
            RequiresMetadata = $true
            RequiresVersion = $false
        }
    }
)
$arrGovernedMetadataDocuments += $arrDiscoveredGovernedMetadataDocuments
$arrOptionalMetadataDocuments = @(
    foreach ($strOptionalMetadataPath in $objDocumentClassificationContext.Tier2Paths) {
        [pscustomobject]@{
            Path = $strOptionalMetadataPath
            MaximumBytes = $intInstructionDocumentMaximumInputBytes
            RequiresMetadata = $false
            RequiresVersion = $false
        }
    }
)
$arrGovernedMetadataDocuments += $arrOptionalMetadataDocuments

$setStagedDocumentInputPath = $setStagedInputPath
if ($RequireStagedInputMatch -and -not [string]::IsNullOrEmpty($strLocalPullRequestBaseRevision)) {
    # A task-branch commit can already contain a PR-relative document change.
    # Its metadata text must still match the candidate used for the date check.
    $setStagedDocumentInputPath = [Collections.Generic.HashSet[string]]::new(
        $setStagedInputPath, [StringComparer]::Ordinal)
    $dictionaryPullRequestBaseEntry = Get-StagedCandidateEntryMap -RepositoryRootPath $strRepositoryRootPath `
        -MaximumPathBytes $intGitPathListMaximumBytes -Revision $strLocalPullRequestBaseRevision
    foreach ($objDocumentSpecification in $arrGovernedMetadataDocuments) {
        $strDocumentRelativePath = $objDocumentSpecification.Path
        $objSelectedDocument = $null
        if (-not $dictionaryAdmittedStagedEntry.TryGetValue($strDocumentRelativePath, [ref]$objSelectedDocument)) {
            continue
        }
        $objParentDocument = $null
        if (-not $dictionaryPullRequestBaseEntry.TryGetValue($strDocumentRelativePath, [ref]$objParentDocument) -or
            $objSelectedDocument.Mode -cne $objParentDocument.Mode -or
            $objSelectedDocument.ObjectId -cne $objParentDocument.ObjectId) {
            [void]$setStagedDocumentInputPath.Add($strDocumentRelativePath)
        }
    }
}

if ([string]::IsNullOrEmpty($strValidatedInputRevision)) {
    $arrRequiredPaths = @($strCodexConfigPath)
    $arrRequiredPaths += @(
        $arrGovernedMetadataDocuments |
            Where-Object {
                -not (Test-OrdinalStringArrayMembership `
                    -Value $arrPublishedChangedPaths -Candidate $_.Path) -or
                (Test-OrdinalStringArrayMembership `
                    -Value $arrTrackedRepositoryPaths -Candidate $_.Path)
            } |
            ForEach-Object {
                Get-WindowsSafeRepositoryPath `
                    -RepositoryRootPath $strRepositoryRootPath `
                    -RepositoryRelativePath $_.Path
            }
    )
    foreach ($strRequiredPath in $arrRequiredPaths) {
        if (-not (Test-Path -LiteralPath $strRequiredPath -PathType Leaf)) {
            throw "Required agent-instruction input is missing: $strRequiredPath"
        }
    }
}

$strAgentsContent = if ([string]::IsNullOrEmpty($strValidatedInputRevision)) {
    ConvertFrom-StrictUtf8Data `
        -Bytes (Read-RepositoryInputData `
            -Path $strAgentsPath `
            -RepositoryRootPath $strRepositoryRootPath `
            -RepositoryRelativePath 'AGENTS.md' `
            -DisplayName 'AGENTS.md' `
            -MaximumBytes $intAgentsMaximumInputBytes `
            -RequireIndexContentMatch:($boolExactStagedSelfTest -or $setStagedDocumentInputPath.Contains('AGENTS.md')) -StagedEntry $dictionaryAdmittedStagedEntry) `
        -DisplayName 'AGENTS.md'
} else {
    Read-GitRevisionText `
        -RepositoryRootPath $strRepositoryRootPath `
        -Revision $strValidatedInputRevision `
        -RepositoryRelativePath 'AGENTS.md' `
        -MaximumBytes $intAgentsMaximumInputBytes `
        -RequireRegularFile
}
$strClaudeContent = if ([string]::IsNullOrEmpty($strValidatedInputRevision)) {
    ConvertFrom-StrictUtf8Data `
        -Bytes (Read-RepositoryInputData `
            -Path $strClaudePath `
            -RepositoryRootPath $strRepositoryRootPath `
            -RepositoryRelativePath 'CLAUDE.md' `
            -DisplayName 'CLAUDE.md' `
            -MaximumBytes $intClaudeMaximumInputBytes `
            -RequireIndexContentMatch:($boolExactStagedSelfTest -or $setStagedDocumentInputPath.Contains('CLAUDE.md')) -StagedEntry $dictionaryAdmittedStagedEntry) `
        -DisplayName 'CLAUDE.md'
} else {
    Read-GitRevisionText `
        -RepositoryRootPath $strRepositoryRootPath `
        -Revision $strValidatedInputRevision `
        -RepositoryRelativePath 'CLAUDE.md' `
        -MaximumBytes $intClaudeMaximumInputBytes `
        -RequireRegularFile
}
$strCodexConfigContent = if ([string]::IsNullOrEmpty($strValidatedInputRevision)) {
    ConvertFrom-StrictUtf8Data `
        -Bytes (Read-RepositoryInputData `
            -Path $strCodexConfigPath `
            -RepositoryRootPath $strRepositoryRootPath `
            -RepositoryRelativePath '.codex/config.toml' `
            -DisplayName '.codex/config.toml' `
            -MaximumBytes $intCodexConfigMaximumInputBytes `
            -RequireIndexContentMatch:($boolExactStagedSelfTest -or $setStagedSetupPath.Contains('.codex/config.toml')) -StagedEntry $dictionaryAdmittedStagedEntry) `
        -DisplayName '.codex/config.toml'
} else {
    Read-GitRevisionText `
        -RepositoryRootPath $strRepositoryRootPath `
        -Revision $strValidatedInputRevision `
        -RepositoryRelativePath '.codex/config.toml' `
        -MaximumBytes $intCodexConfigMaximumInputBytes `
        -RequireRegularFile
}
$strDocsInstructionsContent = if ([string]::IsNullOrEmpty($strValidatedInputRevision)) {
    ConvertFrom-StrictUtf8Data `
        -Bytes (Read-RepositoryInputData `
            -Path $strDocsInstructionsPath `
            -RepositoryRootPath $strRepositoryRootPath `
            -RepositoryRelativePath '.github/instructions/docs.instructions.md' `
            -DisplayName '.github/instructions/docs.instructions.md' `
            -MaximumBytes $intDocsInstructionsMaximumInputBytes `
            -RequireIndexContentMatch:($boolExactStagedSelfTest -or $setStagedDocumentInputPath.Contains('.github/instructions/docs.instructions.md')) -StagedEntry $dictionaryAdmittedStagedEntry) `
        -DisplayName '.github/instructions/docs.instructions.md'
} else {
    Read-GitRevisionText `
        -RepositoryRootPath $strRepositoryRootPath `
        -Revision $strValidatedInputRevision `
        -RepositoryRelativePath '.github/instructions/docs.instructions.md' `
        -MaximumBytes $intDocsInstructionsMaximumInputBytes `
        -RequireRegularFile
}
$hashtableGovernedInstructionContentArguments = @{
    AgentsContent = $strAgentsContent
    ClaudeContent = $strClaudeContent
    DocsInstructionsContent = $strDocsInstructionsContent
}
$dictionaryGovernedInstructionContent = Get-GovernedInstructionContentDictionary `
    @hashtableGovernedInstructionContentArguments
foreach ($objDocumentSpecification in $arrGovernedMetadataDocuments) {
    if ($dictionaryGovernedInstructionContent.ContainsKey($objDocumentSpecification.Path)) {
        continue
    }
    $boolPublishedBaselineOnlyDocument =
        (Test-OrdinalStringArrayMembership `
            -Value $arrPublishedBaselinePaths -Candidate $objDocumentSpecification.Path) -and
        -not (Test-OrdinalStringArrayMembership `
            -Value $arrTrackedRepositoryPaths -Candidate $objDocumentSpecification.Path)
    $hashtableDocumentRead = @{
        ContentCache = $dictionaryGovernedInstructionContent
        RepositoryRootPath = $strRepositoryRootPath
        RepositoryRelativePath = $objDocumentSpecification.Path
        MaximumBytes = $objDocumentSpecification.MaximumBytes
        Revision = $strValidatedInputRevision
        PublishedBaselineOnly = $boolPublishedBaselineOnlyDocument
        RequireStagedInputMatch = $boolExactStagedSelfTest -or $setStagedDocumentInputPath.Contains($objDocumentSpecification.Path)
        StagedEntry = $dictionaryAdmittedStagedEntry
    }
    Add-DiscoveredGovernedDocumentContent @hashtableDocumentRead
}

Write-Verbose 'Validating governed documents and their metadata.'
$objDocumentParseBudget = [pscustomobject]@{ Retained = 0 }
$listDocumentParseSlots = [Collections.Generic.List[pscustomobject]]::new()
$objDocumentParseFailure = $null
try {
    $listGovernedDocumentContexts = [Collections.Generic.List[pscustomobject]]::new()
    foreach ($objDocumentSpecification in $arrGovernedMetadataDocuments) {
        $objCurrentParseReuse = Get-MarkdownParseReuseSlot -ErrorAction Stop -Budget $objDocumentParseBudget
        $listDocumentParseSlots.Add($objCurrentParseReuse)
        $objParentParseReuse = Get-MarkdownParseReuseSlot -ErrorAction Stop -Budget $objDocumentParseBudget
        $listDocumentParseSlots.Add($objParentParseReuse)
        $objParentContext = if ($boolPublishedEndpointsRequested) {
            $strPublishedBaselineContent = $null
            $strMetadataBaselineRevision =
                $strEffectivePublishedBaselineRevision
            if (-not [string]::IsNullOrEmpty($strMetadataBaselineRevision)) {
                $hashtableOptionalBaselineReadArguments = @{
                    RepositoryRootPath = $strRepositoryRootPath
                    Revision = $strMetadataBaselineRevision
                    RepositoryRelativePath = $objDocumentSpecification.Path
                    CurrentMaximumBytes = $objDocumentSpecification.MaximumBytes
                }
                $strPublishedBaselineContent = Read-OptionalPublishedBaselineDocumentText -ErrorAction Stop `
                    @hashtableOptionalBaselineReadArguments
            }
            [pscustomobject]@{
                ParentContent = $strPublishedBaselineContent
                ExpectedUtcDate = ''
                ParentRevision = $strMetadataBaselineRevision
                IsWorktreeTransition = $false
            }
        } elseif ([string]::IsNullOrEmpty($strValidatedInputRevision)) {
            $hashtableLocalBaselineArguments = @{
                RepositoryRootPath = $strRepositoryRootPath
                RepositoryRelativePath = $objDocumentSpecification.Path
                MaximumBytes = $objDocumentSpecification.MaximumBytes
                BaselineRevision = $strDocumentClassificationBaselineRevision
                StagedEntry = $dictionaryAdmittedStagedEntry
                UseIndexForWorkingTreeTransition = $RequireStagedInputMatch
                CurrentContent = $dictionaryGovernedInstructionContent[$objDocumentSpecification.Path]
            }
            Get-PublishedBaselineDocumentContext -ErrorAction Stop @hashtableLocalBaselineArguments
        } else {
            [pscustomobject]@{
                ParentContent = $dictionaryGovernedInstructionContent[$objDocumentSpecification.Path]
                ExpectedUtcDate = ''
                ParentRevision = $strValidatedInputRevision
                IsWorktreeTransition = $false
            }
        }
        if ($FinalizeMetadataNow) {
            $objParentContext.ExpectedUtcDate = $script:strMaximumMetadataUtcDate
        }
        $boolInitialMetadataCoverage = $false
        $objMetadataParentContent = $objParentContext.ParentContent
        $strGovernedInstructionContent = $dictionaryGovernedInstructionContent[$objDocumentSpecification.Path]
        $boolValidateMetadata = $objDocumentSpecification.RequiresMetadata
        if (-not $boolValidateMetadata -and
            $null -ne $strGovernedInstructionContent) {
            $boolValidateMetadata = Test-DocumentMetadataHeaderIntent -ErrorAction Stop `
                -Content $strGovernedInstructionContent -ReuseSlot $objCurrentParseReuse
        }
        if ($boolValidateMetadata -and -not $objDocumentSpecification.RequiresVersion -and
            $null -ne $objMetadataParentContent -and $objMetadataParentContent.Length -gt 0) {
            $boolPriorMetadataIntent = Test-DocumentMetadataHeaderIntent -ErrorAction Stop -Content $objMetadataParentContent -ReuseSlot $objParentParseReuse
            if (-not $boolPriorMetadataIntent) {
                $boolInitialMetadataCoverage = -not $objDocumentSpecification.RequiresMetadata -or
                    (Test-InitialMetadataCoveragePath -ErrorAction Stop `
                        -HasTrustedBaselineManifest $boolHasTrustedBaselineClassificationManifest `
                        -TrustedBaselineExemptPath $arrTrustedBaselineClassificationExemptPaths `
                        -RepositoryRelativePath $objDocumentSpecification.Path)
                if ($boolInitialMetadataCoverage) {
                    $objMetadataParentContent = $null
                    Clear-MarkdownParseReuseSlot -Slot $objParentParseReuse -ErrorAction Stop
                }
            }
        }
        if (-not $boolValidateMetadata) {
            Clear-MarkdownParseReuseSlot -Slot $objCurrentParseReuse -ErrorAction Stop
            Clear-MarkdownParseReuseSlot -Slot $objParentParseReuse -ErrorAction Stop
        }
        $listGovernedDocumentContexts.Add([pscustomobject]@{
                CurrentParseReuse = $objCurrentParseReuse
                ParentParseReuse = $objParentParseReuse
                Path = $objDocumentSpecification.Path
                MaximumBytes = $objDocumentSpecification.MaximumBytes
                Content = $strGovernedInstructionContent
                ParentContent = $objParentContext.ParentContent
                MetadataParentContent = $objMetadataParentContent
                IsInitialMetadataCoverage = $boolInitialMetadataCoverage
                ExpectedUtcDate = $objParentContext.ExpectedUtcDate
                IsWorktreeTransition = $objParentContext.IsWorktreeTransition
                RequireFinalizationDate = ($objParentContext.IsWorktreeTransition -or $FinalizeMetadataNow)
                RequiresMetadata = $boolValidateMetadata
                RequiresVersion = $objDocumentSpecification.RequiresVersion
                RequiredDocument = -not (Test-OrdinalStringArrayMembership -ErrorAction Stop `
                    -Value $arrDecisionRecordInventoryPaths -Candidate $objDocumentSpecification.Path)
            })
    }

    $listRepositoryFailures = [Collections.Generic.List[string]]::new()
    $listRepositoryFailures.AddRange([string[]] @(Get-AgentSetupContractFailure -ErrorAction Stop -Content $hashtableAgentSetupContent))
    $listRepositoryFailures.AddRange([string[]] @(Get-AgentInstructionFailure -ErrorAction Stop `
            -AgentsContent $strAgentsContent `
            -ClaudeContent $strClaudeContent `
            -CodexConfigContent $strCodexConfigContent))
    $strGitIgnoreContent = [string]$hashtableAgentSetupContent['.gitignore']
    if (-not (Test-RecursivePersonalMemoryIgnoreContract -ErrorAction Stop `
            -GitIgnoreContent $strGitIgnoreContent -TrackedPath $arrTrackedRepositoryPaths)) {
        $listRepositoryFailures.AddRange([string[]] (
            'The root .gitignore must exclude CLAUDE.local.md at every depth with ' +
            'CLAUDE.local.md or **/CLAUDE.local.md after all negations. ' +
            'Nested or case-alias ignore files require a separately validated contract.'
        ))
    }
    foreach ($strPersonalMemoryPath in @('CLAUDE.local.md', 'nested/CLAUDE.local.md', 'tools/project/CLAUDE.local.md')) {
        if (-not (Test-GitIgnorePathEffective -ErrorAction Stop `
                -GitIgnoreContent $strGitIgnoreContent `
                -RepositoryRelativePath $strPersonalMemoryPath)) {
            $listRepositoryFailures.AddRange([string[]] (
                "The personal CLAUDE.local.md ignore rule is ineffective: $strPersonalMemoryPath"))
        }
    }
    foreach ($strPublicInstructionPath in @('CLAUDE.md', 'nested/CLAUDE.md', 'tools/project/CLAUDE.md')) {
        if (Test-GitIgnorePathEffective -ErrorAction Stop `
                -GitIgnoreContent $strGitIgnoreContent `
                -RepositoryRelativePath $strPublicInstructionPath) {
            $listRepositoryFailures.AddRange([string[]] (
                "The public instruction file must not be ignored: $strPublicInstructionPath"))
        }
    }
    $listRepositoryFailures.AddRange([string[]] @(Get-DocumentationClaimFailure -ErrorAction Stop `
            -Content $strDocsInstructionsContent `
            -TrackedPaths $arrTrackedRepositoryPaths))
    $listRepositoryFailures.AddRange([string[]] @(Get-DecisionLifecyclePolicyFailure -ErrorAction Stop `
            -Content $strDocsInstructionsContent))
    $arrCanonicalDecisionGuideLinks = @(
        '../../STYLE_GUIDE.md',
        '../../STYLE_GUIDE_RATIONALE.md'
    )
    foreach ($objDecisionContext in @(
            $listGovernedDocumentContexts |
                Where-Object -ErrorAction Stop {
                    $_.Path -cmatch $script:strDecisionRecordDirectoryPathPattern
                }
        )) {
        $listRepositoryFailures.AddRange([string[]] @(Get-DecisionRecordPathFailure -ErrorAction Stop `
                -RepositoryRelativePath $objDecisionContext.Path))
        if ($null -eq $objDecisionContext.Content) {
            continue
        }
        $listRepositoryFailures.AddRange([string[]] @(Get-DecisionRecordLifecycleFailure -ErrorAction Stop `
                -Name $objDecisionContext.Path `
                -CurrentContent $objDecisionContext.Content `
                -BaselineContent $objDecisionContext.ParentContent))
        $objDecisionMarkdownContext = Get-OperativeMarkdownContext -ErrorAction Stop `
            -Content $objDecisionContext.Content
        $arrDecisionLinks = [string[]]@(
            $objDecisionMarkdownContext.ProseBlocks.Links
        )
        foreach ($strGuideLink in $arrCanonicalDecisionGuideLinks) {
            if (-not (Test-OrdinalStringArrayMembership -ErrorAction Stop `
                    -Value $arrDecisionLinks -Candidate $strGuideLink)) {
                $listRepositoryFailures.AddRange([string[]] "$($objDecisionContext.Path) must contain an operative link to $strGuideLink")
            }
        }
    }
    $listRepositoryFailures.AddRange([string[]] @(Get-NestedClaudeImportFailure -ErrorAction Stop `
            -DocumentContexts @(
                $listGovernedDocumentContexts |
                    Where-Object -ErrorAction Stop {
                        Test-OrdinalStringArrayMembership -ErrorAction Stop `
                            -Value ([string[]]@($arrGovernedInstructionDocuments.Path)) `
                            -Candidate $_.Path
                    } |
                    Select-Object -ErrorAction Stop -Property Path, Content
            )))
    foreach ($objDocumentContext in $listGovernedDocumentContexts) {
        $objDocumentEndpointFailure = $null
        try {
            if (-not $objDocumentContext.RequiresMetadata) {
                continue
            }
            if ($null -eq $objDocumentContext.Content) {
                if ($objDocumentContext.RequiredDocument) {
                    $listRepositoryFailures.AddRange([string[]] "$($objDocumentContext.Path) is required in the published final state.")
                }
                continue
            }
            if ($objDocumentContext.RequiresVersion) {
                $listRepositoryFailures.AddRange([string[]] @(Get-PublishedEndpointMetadataFailure -ErrorAction Stop `
                        -Name $objDocumentContext.Path `
                        -CurrentContent $objDocumentContext.Content `
                        -ParentContent $objDocumentContext.ParentContent `
                        -ExpectedUtcDate $objDocumentContext.ExpectedUtcDate `
                        -IsNewDocumentTransition ($null -eq $objDocumentContext.ParentContent) `
                        -RequireExpectedUtcDateForRenderedChange `
                            $objDocumentContext.RequireFinalizationDate `
                        -CurrentParseReuse $objDocumentContext.CurrentParseReuse `
                        -ParentParseReuse $objDocumentContext.ParentParseReuse))
            } else {
                $listRepositoryFailures.AddRange([string[]] @(Get-PublishedEndpointLastUpdatedFailure -ErrorAction Stop `
                        -Name $objDocumentContext.Path `
                        -CurrentContent $objDocumentContext.Content `
                        -BaseContent $objDocumentContext.MetadataParentContent `
                        -TrustedEventUtcDate $objDocumentContext.ExpectedUtcDate `
                        -RequireCurrentMaximumDateForRenderedChange `
                            $objDocumentContext.RequireFinalizationDate `
                        -CurrentParseReuse $objDocumentContext.CurrentParseReuse `
                        -ParentParseReuse $objDocumentContext.ParentParseReuse))
            }
        } catch {
            $objDocumentEndpointFailure = $_
            throw
        } finally {
            foreach ($objSlot in @($objDocumentContext.CurrentParseReuse, $objDocumentContext.ParentParseReuse)) {
                try {
                    Clear-MarkdownParseReuseSlot -Slot $objSlot -ErrorAction Stop
                } catch {
                    if ($null -eq $objDocumentEndpointFailure) {
                        throw
                    }
                }
            }
        }
    }
} catch {
    $objDocumentParseFailure = $_
    throw
} finally {
    foreach ($objSlot in $listDocumentParseSlots) {
        try {
            Clear-MarkdownParseReuseSlot -Slot $objSlot -ErrorAction Stop
        } catch {
            if ($null -eq $objDocumentParseFailure) {
                throw
            }
        }
    }
}

if ($listRepositoryFailures.Count -gt 0) {
    throw "Agent-instruction contract failed:`n- $($listRepositoryFailures -join "`n- ")"
}

$scriptblockAssertLocalValidationIdentity = {
    if ($RequireStagedInputMatch) {
        Assert-StagedCandidateEntryMap -RepositoryRootPath $strRepositoryRootPath `
            -Expected $dictionaryAdmittedStagedEntry -MaximumPathBytes $intGitPathListMaximumBytes
    }
    if ([string]::IsNullOrEmpty($strValidatedInputRevision)) {
        $strRecheckedPullRequestBase = Get-LocalPullRequestBaseRevisionFromEnvironment @hashtableLocalPullRequestBaseEnvironmentArguments
        if (-not [string]::Equals($strRecheckedPullRequestBase, $strLocalPullRequestBaseRevision, [StringComparison]::Ordinal)) {
            throw 'The local PR-base setting changed during validation.'
        }
        $strCurrentCheckoutRevision = Resolve-GitCommitRevision -RepositoryRootPath $strRepositoryRootPath `
            -Revision 'HEAD'
        if (-not [string]::Equals($strCurrentCheckoutRevision, $strCheckedOutRevision, [StringComparison]::Ordinal)) {
            throw 'The repository checkout changed during local validation.'
        }
    }
}
& $scriptblockAssertLocalValidationIdentity
Write-Output 'Agent-instruction content contract passed; maintenance authority is checked separately.'
if ($FinalizeMetadataNow) {
    Write-Output ("Author finalization UTC date checked: $script:strMaximumMetadataUtcDate; " +
        "B=$PublishedBaselineRevision H=$InputRevision.")
} elseif ($boolPublishedEndpointsRequested) {
    Write-Output ("Finalization date not verified by this invocation; " +
        "structural, calendar, baseline and version checks passed: B=$PublishedBaselineRevision H=$InputRevision.")
} else {
    Write-Output 'Finalization date not verified for committed input; local changed-worktree date checks remain applicable.'
}


if ($ProposedPolicy) {
    Write-Output "Proposed-policy transition checks passed: B=$PublishedBaselineRevision H=$InputRevision."
}

#endregion Repository validation

if ($SelfTest) {
    #region Mutation self-tests

    $strLinguisticIdentityNearMiss = 'scri' + [char]0x00AD + 'pts'
    if (Test-OrdinalStringArrayMembership `
            -Value @('scripts') -Candidate $strLinguisticIdentityNearMiss) {
        throw 'Ordinal identity membership accepted a linguistically equivalent near miss.'
    }
    $strPreCommitContent = [string]$hashtableAgentSetupContent['.pre-commit-config.yaml']
    foreach ($objOrdinalPreCommitMutation in @(
            [pscustomobject]@{
                Name = 'root field'
                OldValue = 'repos:'
                NewValue = 'repo' + [char]0x00AD + 's:'
            }
            [pscustomobject]@{
                Name = 'repository identity'
                OldValue = 'repo: local'
                NewValue = 'repo: loca' + [char]0x00AD + 'l'
            }
        )) {
        $strPreCommitMutation = $strPreCommitContent.Replace(
            $objOrdinalPreCommitMutation.OldValue,
            $objOrdinalPreCommitMutation.NewValue,
            [StringComparison]::Ordinal
        )
        $objPreCommitMutationContext = Get-AgentPreCommitHookContext `
            -Content $strPreCommitMutation
        if ($null -eq $objPreCommitMutationContext.Failure) {
            throw "Pre-commit parser accepted an ordinal identity near miss: $($objOrdinalPreCommitMutation.Name)."
        }
    }

    $objClassificationFixture = [System.Text.Json.JsonDocument]::Parse($strDocumentClassificationContent)
    try {
        $intExpectedGeneratedPathCount = $objClassificationFixture.RootElement.GetProperty('generatedPaths').GetArrayLength()
        $intExpectedTier2PathCount = $objClassificationFixture.RootElement.GetProperty('tier2Paths').GetArrayLength()
    } finally {
        $objClassificationFixture.Dispose()
    }

    $arrGeneratedClassificationPaths = $objDocumentClassificationContext.GeneratedPaths
    if ($intExpectedGeneratedPathCount -gt 0 -and
        ($null -eq $arrGeneratedClassificationPaths -or @($arrGeneratedClassificationPaths).Count -eq 0)) {
        throw 'Generated classification returned no paths for a nonempty manifest array.'
    }
    if ($arrGeneratedClassificationPaths -isnot [string[]] -or $arrGeneratedClassificationPaths.Count -ne $intExpectedGeneratedPathCount) {
        throw 'Generated classification does not match the admitted manifest path count.'
    }
    if ($intExpectedGeneratedPathCount -gt 0) {
        foreach ($strGeneratedMetadataPath in $arrGeneratedClassificationPaths) {
            if (@($listGovernedDocumentContexts | Where-Object {
                    [string]::Equals($_.Path, $strGeneratedMetadataPath, [StringComparison]::Ordinal)
                }).Count -ne 0) {
                throw 'Generated aggregate metadata was promoted into optional document validation.'
            }
        }
    }

    $arrTier2ClassificationPaths = $objDocumentClassificationContext.Tier2Paths
    if ($intExpectedTier2PathCount -gt 0 -and
        ($null -eq $arrTier2ClassificationPaths -or @($arrTier2ClassificationPaths).Count -eq 0)) {
        throw 'Tier2 classification returned no paths for a nonempty manifest array.'
    }
    if ($arrTier2ClassificationPaths -isnot [string[]] -or $arrTier2ClassificationPaths.Count -ne $intExpectedTier2PathCount) {
        throw 'Tier2 classification does not match the admitted manifest path count.'
    }
    if ($intExpectedTier2PathCount -gt 0) {
        foreach ($strOptionalMetadataPath in $arrTier2ClassificationPaths) {
            if (@($listGovernedDocumentContexts | Where-Object {
                    [string]::Equals($_.Path, $strOptionalMetadataPath, [StringComparison]::Ordinal)
                }).Count -ne 1) {
                throw 'A retained Tier2 document is missing its optional metadata context.'
            }
        }
    }

    $boolSavedWindowsPython = $hashtableRuntimeContext.WindowsPlatform
    $arrSavedPythonNames = $hashtableRuntimeContext.PythonPathNames
    if ((Get-TomlParseContext -Content $strCodexConfigContent).Failure) {
        throw 'Python 3.12 could not validate TOML through the configured runtime.'
    }
    try {
        $hashtableRuntimeContext.WindowsPlatform = $false
        foreach ($strRejectedPythonName in @(
                'pwsh', 'missing-python312')) {
            $hashtableRuntimeContext.PythonPathNames = @($strRejectedPythonName)
            $strParserFailure = (Get-TomlParseContext -Content $strCodexConfigContent).Failure
            if (-not [string]::Equals($strParserFailure, $strPythonPrerequisite, [StringComparison]::Ordinal)) {
                throw "Python candidate was accepted: $strRejectedPythonName"
            }
        }
    } finally {
        $hashtableRuntimeContext.WindowsPlatform = $boolSavedWindowsPython
        $hashtableRuntimeContext.PythonPathNames = $arrSavedPythonNames
    }

    $strMissingBootstrapFixture = [IO.Path]::Combine(
        [IO.Path]::GetTempPath(),
        ('agent-instruction-bootstrap-{0}' -f [Guid]::NewGuid().ToString('N'))
    )
    $arrMissingBootstrapFailures = @(Get-MarkdownParserBootstrapFailure `
            -RepositoryRootPath $strMissingBootstrapFixture)
    if ($arrMissingBootstrapFailures.Count -ne 1 -or
        -not $arrMissingBootstrapFailures[0].Contains(
            'node .github/workflows/NpmTools.mjs install',
            [StringComparison]::Ordinal
        )) {
        throw 'The node_modules-absent bootstrap fixture did not fail actionably.'
    }

    foreach ($objIgnoreFixture in @(
            [pscustomobject]@{
                Name = 'effective exact root rule'
                Content = "/CLAUDE.local.md`n"
                Expected = $true
            },
            [pscustomobject]@{
                Name = 'later exact negation'
                Content = "/CLAUDE.local.md`n!/CLAUDE.local.md`n"
                Expected = $false
            },
            [pscustomobject]@{
                Name = 'later broad negation'
                Content = "/CLAUDE.local.md`n!/*.local.md`n"
                Expected = $false
            },
            [pscustomobject]@{
                Name = 'unrelated later negation'
                Content = "/CLAUDE.local.md`n!/README.local.md`n"
                Expected = $true
            }
        )) {
        $boolIgnoreResult = Test-GitIgnorePathEffective `
            -GitIgnoreContent $objIgnoreFixture.Content `
            -RepositoryRelativePath 'CLAUDE.local.md'
        if ($boolIgnoreResult -ne $objIgnoreFixture.Expected) {
            throw "Effective-ignore fixture failed: $($objIgnoreFixture.Name)"
        }
    }

    $arrDocumentationClaimFailures = @(Get-DocumentationClaimFailure `
            -Content $strDocsInstructionsContent `
            -TrackedPaths $arrTrackedRepositoryPaths)
    if ($arrDocumentationClaimFailures.Count -ne 0) {
        throw (
            'The documentation claim baseline failed validation: ' +
            ($arrDocumentationClaimFailures -join '; ')
        )
    }
    $arrDecisionLifecycleFailures = @(Get-DecisionLifecyclePolicyFailure `
            -Content $strDocsInstructionsContent)
    if ($arrDecisionLifecycleFailures.Count -ne 0) {
        throw (
            'The decision lifecycle baseline failed validation: ' +
            ($arrDecisionLifecycleFailures -join '; ')
        )
    }
    $strGenericDecisionStatusMutation = $strDocsInstructionsContent.Replace(
        'Proposed | Accepted | Superseded | Deprecated',
        'Draft | Proposed | Active | Accepted | Superseded | Deprecated'
    )
    if ([string]::Equals(
            $strGenericDecisionStatusMutation, $strDocsInstructionsContent,
            [StringComparison]::Ordinal
        ) -or
        -not (Test-OrdinalStringArrayMembership `
            -Value @(Get-DecisionLifecyclePolicyFailure `
                -Content $strGenericDecisionStatusMutation) `
            -Candidate ('Decision record Status must allow exactly ' +
                'Proposed | Accepted | Superseded | Deprecated.'))) {
        throw 'A generic decision Status set did not fail closed.'
    }
    $strDuplicateDecisionStatusMutation = $strDocsInstructionsContent.Replace(
        'A decision record MUST NOT add a separate narrative status field or section.',
        ('A second **Status** representation records decision history. ' +
            'A decision record MUST NOT add a separate narrative status field or section.')
    )
    if ([string]::Equals(
            $strDuplicateDecisionStatusMutation, $strDocsInstructionsContent,
            [StringComparison]::Ordinal
        ) -or
        -not (Test-OrdinalStringArrayMembership `
            -Value @(Get-DecisionLifecyclePolicyFailure `
                -Content $strDuplicateDecisionStatusMutation) `
            -Candidate 'Decision records must use exactly one Tier 1 Status representation.')) {
        throw 'A duplicate decision Status representation did not fail closed.'
    }
    $strNarrativeDecisionStatusMutation = $strDocsInstructionsContent.Replace(
        'A decision record MUST NOT add a separate narrative status field or section.',
        'A decision record MAY add a separate narrative status field or section.'
    )
    if ([string]::Equals(
            $strNarrativeDecisionStatusMutation, $strDocsInstructionsContent,
            [StringComparison]::Ordinal
        ) -or
        -not (Test-OrdinalStringArrayMembership `
            -Value @(Get-DecisionLifecyclePolicyFailure `
                -Content $strNarrativeDecisionStatusMutation) `
            -Candidate 'Decision records must prohibit a separate narrative status representation.')) {
        throw 'A permitted narrative decision Status did not fail closed.'
    }
    $strPermanentLegacyDecisionMutation = $strDocsInstructionsContent.Replace(
        'while their bytes remain unchanged.',
        'without a required migration boundary.'
    )
    if ([string]::Equals(
            $strPermanentLegacyDecisionMutation, $strDocsInstructionsContent,
            [StringComparison]::Ordinal
        ) -or
        -not (Test-OrdinalStringArrayMembership `
            -Value @(Get-DecisionLifecyclePolicyFailure `
                -Content $strPermanentLegacyDecisionMutation) `
            -Candidate 'Decision records must document the unchanged legacy migration boundary.')) {
        throw 'A permanent legacy decision exception did not fail closed.'
    }
    $strOptionalLegacyMigrationMutation = $strDocsInstructionsContent.Replace(
        'The next change to such a record MUST migrate it',
        'The next change to such a record MAY migrate it'
    )
    if ([string]::Equals(
            $strOptionalLegacyMigrationMutation, $strDocsInstructionsContent,
            [StringComparison]::Ordinal
        ) -or
        -not (Test-OrdinalStringArrayMembership `
            -Value @(Get-DecisionLifecyclePolicyFailure `
                -Content $strOptionalLegacyMigrationMutation) `
            -Candidate 'Decision records must document the unchanged legacy migration boundary.')) {
        throw 'An optional legacy decision migration did not fail closed.'
    }
    $strLegacyDecisionRecord = @(
        '# Decision 0001: Legacy fixture'
        '## Metadata'
        '- **Status:** Active'
        '- **Owner:** Repository Maintainers'
        '- **Last Updated:** 2026-08-30'
        '- **Scope:** Tests transition-aware ADR lifecycle enforcement.'
        '## Status'
        'Accepted before the lifecycle migration.'
        '## Context'
        'Legacy context.'
    ) -join "`n"
    if (@(Get-DecisionRecordLifecycleFailure `
            -Name 'docs/decisions/0001-legacy.md' `
            -CurrentContent $strLegacyDecisionRecord `
            -BaselineContent $strLegacyDecisionRecord).Count -ne 0) {
        throw 'An unchanged published legacy ADR did not remain valid.'
    }
    $strChangedLegacyDecisionRecord = $strLegacyDecisionRecord.Replace(
        'Legacy context.',
        'Changed legacy context.'
    )
    $arrChangedLegacyDecisionFailures = @(Get-DecisionRecordLifecycleFailure `
            -Name 'docs/decisions/0001-legacy.md' `
            -CurrentContent $strChangedLegacyDecisionRecord `
            -BaselineContent $strLegacyDecisionRecord)
    foreach ($strExpectedFailure in @(
            ('docs/decisions/0001-legacy.md Status must be Proposed, Accepted, ' +
                'Superseded, or Deprecated.'),
            ('docs/decisions/0001-legacy.md must not contain a separate operative ' +
                'Status section.')
        )) {
        if (-not (Test-OrdinalStringArrayMembership `
                -Value $arrChangedLegacyDecisionFailures -Candidate $strExpectedFailure)) {
            throw (
                'A changed legacy ADR did not require lifecycle migration: ' +
                ($arrChangedLegacyDecisionFailures -join '; ')
            )
        }
    }
    $strCompliantDecisionRecord = $strChangedLegacyDecisionRecord.Replace(
        '- **Status:** Active',
        '- **Status:** Accepted'
    ).Replace(
        "## Status`nAccepted before the lifecycle migration.`n",
        ''
    )
    if (@(Get-DecisionRecordLifecycleFailure `
            -Name 'docs/decisions/0001-legacy.md' `
            -CurrentContent $strCompliantDecisionRecord `
            -BaselineContent $strLegacyDecisionRecord).Count -ne 0) {
        throw 'A changed ADR with one valid lifecycle Status did not pass.'
    }
    # The same canonical Status exemption must apply to headed and direct metadata.
    $strDirectDecisionRecord = $strCompliantDecisionRecord.Replace("## Metadata`n", '')
    foreach ($strDecisionForm in @($strCompliantDecisionRecord, $strDirectDecisionRecord)) {
        foreach ($strLifecycleState in @('Proposed', 'Accepted', 'Superseded', 'Deprecated')) {
            $strStateRecord = $strDecisionForm.Replace(
                '- **Status:** Accepted', "- **Status:** $strLifecycleState")
            if (@(Get-DecisionRecordLifecycleFailure `
                        -Name 'docs/decisions/0001-legacy.md' `
                        -CurrentContent $strStateRecord -BaselineContent $null).Count -ne 0) {
                throw "A supported metadata form rejected lifecycle state $strLifecycleState."
            }
        }
        foreach ($strExtraLifecycleField in @(
                "`nStatus: Accepted`n`n",
                "- **Decision Status:** Accepted`n",
                "`n| Field | Value |`n| --- | --- |`n| **decision** ``status`` | *Accepted* |`n`n"
            )) {
            $strExtraFieldRecord = $strDecisionForm.Replace(
                "## Context`n", "$strExtraLifecycleField## Context`n")
            if (-not (Test-OrdinalStringArrayMembership `
                    -Value @(Get-DecisionRecordLifecycleFailure `
                        -Name 'docs/decisions/0001-legacy.md' `
                        -CurrentContent $strExtraFieldRecord `
                        -BaselineContent $strLegacyDecisionRecord) `
                    -Candidate 'docs/decisions/0001-legacy.md must not contain a separate operative Status field.')) {
                throw 'A separate lifecycle field escaped the canonical metadata Status exemption.'
            }
        }
        $strExtraMetadataRecord = $strDecisionForm.Replace(
            "## Context`n", "- **Related:** An ordinary supporting reference.`n## Context`n")
        if (@(Get-DecisionRecordLifecycleFailure `
                    -Name 'docs/decisions/0001-legacy.md' `
                    -CurrentContent $strExtraMetadataRecord `
                    -BaselineContent $strLegacyDecisionRecord).Count -ne 0) {
            throw 'Ordinary extra metadata caused a lifecycle false positive.'
        }
    }
    $strBodyStartDecisionRecord = $strDirectDecisionRecord.Replace(
        "# Decision 0001: Legacy fixture`n", '')
    foreach ($strMappedDecisionRecord in @(
            $strBodyStartDecisionRecord,
            "<!-- markdownlint-disable MD013 -->`n$strBodyStartDecisionRecord",
            "---`nkind: decision`n---`n$strDirectDecisionRecord",
            "<!-- Leading`nmultiline comment -->`n$strDirectDecisionRecord",
            "<!-- Leading`nmultiline comment -->`n$strCompliantDecisionRecord"
        )) {
        if (@(Get-DecisionRecordLifecycleFailure `
                    -Name 'docs/decisions/0001-legacy.md' `
                    -CurrentContent $strMappedDecisionRecord -BaselineContent $null).Count -ne 0) {
            throw 'A supported metadata placement failed canonical Status validation.'
        }
        $strMappedExtraFieldRecord = $strMappedDecisionRecord.Replace(
            'Changed legacy context.', 'Status: Accepted')
        if (-not (Test-OrdinalStringArrayMembership `
                -Value @(Get-DecisionRecordLifecycleFailure `
                    -Name 'docs/decisions/0001-legacy.md' `
                    -CurrentContent $strMappedExtraFieldRecord -BaselineContent $null) `
                -Candidate 'docs/decisions/0001-legacy.md must not contain a separate operative Status field.')) {
            throw 'Metadata source-coordinate mapping hid a separate lifecycle field.'
        }
    }
    $strDirectLegacyDecisionRecord = $strLegacyDecisionRecord.Replace("## Metadata`n", '')
    if (@(Get-DecisionRecordLifecycleFailure `
                -Name 'docs/decisions/0001-legacy.md' `
                -CurrentContent $strDirectLegacyDecisionRecord `
                -BaselineContent $strDirectLegacyDecisionRecord).Count -ne 0) {
        throw 'An unchanged direct-form legacy ADR lost its migration boundary.'
    }
    $strChangedDirectLegacyDecisionRecord = $strDirectLegacyDecisionRecord.Replace(
        'Legacy context.', 'Changed legacy context.')
    $arrDirectLegacyFailures = @(Get-DecisionRecordLifecycleFailure `
            -Name 'docs/decisions/0001-legacy.md' `
            -CurrentContent $strChangedDirectLegacyDecisionRecord `
            -BaselineContent $strDirectLegacyDecisionRecord)
    foreach ($strExpectedDirectLegacyFailure in @(
            'docs/decisions/0001-legacy.md Status must be Proposed, Accepted, Superseded, or Deprecated.',
            'docs/decisions/0001-legacy.md must not contain a separate operative Status section.'
        )) {
        if (-not (Test-OrdinalStringArrayMembership `
                -Value $arrDirectLegacyFailures -Candidate $strExpectedDirectLegacyFailure)) {
            throw 'A changed direct-form legacy ADR did not require lifecycle migration.'
        }
    }

    foreach ($strAcceptedStatusLabel in @(
            'Status', 'status', 'Decision Status', " Decision`tStatus "
        )) {
        if (-not (Test-DecisionLifecycleStatusLabel `
                -Label $strAcceptedStatusLabel)) {
            throw "Exact lifecycle label was rejected: $strAcceptedStatusLabel"
        }
    }
    foreach ($strRejectedStatusLabel in @(
            '', 'HTTP Status Codes', 'Deployment Status',
            'Deployment Status Checks', 'Status Check'
        )) {
        if (Test-DecisionLifecycleStatusLabel -Label $strRejectedStatusLabel) {
            throw "Unrelated lifecycle label was accepted: $strRejectedStatusLabel"
        }
    }
    $strDecisionStatusSectionRecord = $strCompliantDecisionRecord.Replace(
        "## Context`n",
        "## Decision Status`nAccepted.`n## Context`n"
    )
    if (-not (Test-OrdinalStringArrayMembership `
            -Value @(Get-DecisionRecordLifecycleFailure `
                -Name 'docs/decisions/0001-legacy.md' `
                -CurrentContent $strDecisionStatusSectionRecord `
                -BaselineContent $strLegacyDecisionRecord) `
            -Candidate ('docs/decisions/0001-legacy.md must not contain a separate operative ' +
                'Status section.'))) {
        throw 'A Decision Status section escaped lifecycle validation.'
    }
    $arrSubordinateStatusSectionFixtures = @(
        [pscustomobject]@{
            Name = 'level-three Decision Status section'
            Heading = '### Decision Status'
        },
        [pscustomobject]@{
            Name = 'formatted level-three Decision Status section'
            Heading = '### Decision **Status**'
        },
        [pscustomobject]@{
            Name = 'linked level-four Status section'
            Heading = '#### Decision [Status](https://example.invalid/status)'
        },
        [pscustomobject]@{
            Name = 'level-five Status section'
            Heading = '##### Status'
        },
        [pscustomobject]@{
            Name = 'level-six Decision Status section'
            Heading = '###### Decision Status'
        }
    )
    foreach ($objStatusSectionFixture in $arrSubordinateStatusSectionFixtures) {
        $strSubordinateStatusSectionRecord = $strCompliantDecisionRecord.Replace(
            'Changed legacy context.',
            "Changed legacy context.`n$($objStatusSectionFixture.Heading)`nAccepted."
        )
        if (-not (Test-OrdinalStringArrayMembership `
                -Value @(Get-DecisionRecordLifecycleFailure `
                    -Name 'docs/decisions/0001-legacy.md' `
                    -CurrentContent $strSubordinateStatusSectionRecord `
                    -BaselineContent $strLegacyDecisionRecord) `
                -Candidate ('docs/decisions/0001-legacy.md must not contain a separate operative ' +
                    'Status section.'))) {
            throw "$($objStatusSectionFixture.Name) escaped lifecycle validation."
        }
    }
    foreach ($strUnrelatedStatusHeading in @(
            '### HTTP Status Codes', '#### Deployment Status Checks'
        )) {
        $strUnrelatedStatusHeadingRecord = $strCompliantDecisionRecord.Replace(
            'Changed legacy context.',
            "Changed legacy context.`n$strUnrelatedStatusHeading`nNo lifecycle field."
        )
        if (@(Get-DecisionRecordLifecycleFailure `
                -Name 'docs/decisions/0001-legacy.md' `
                -CurrentContent $strUnrelatedStatusHeadingRecord `
                -BaselineContent $strLegacyDecisionRecord).Count -ne 0) {
            throw "Unrelated heading caused a lifecycle finding: $strUnrelatedStatusHeading"
        }
    }
    $arrNonOperativeStatusHeadingFixtures = @(
        [pscustomobject]@{
            Name = 'quoted level-three Status heading'
            Payload = '> ### Decision Status'
        },
        [pscustomobject]@{
            Name = 'listed level-four Status heading'
            Payload = "- Example`n  #### Status"
        },
        [pscustomobject]@{
            Name = 'fenced level-three Status heading example'
            Payload = @(
                '```markdown'
                '### Decision Status'
                '```'
            ) -join "`n"
        },
        [pscustomobject]@{
            Name = 'indented level-three Status heading example'
            Payload = '    ### Decision Status'
        },
        [pscustomobject]@{
            Name = 'commented level-three Status heading example'
            Payload = '<!-- ### Decision Status -->'
        },
        [pscustomobject]@{
            Name = 'inline-code-only level-three Status heading example'
            Payload = '### `Decision Status`'
        },
        [pscustomobject]@{
            Name = 'raw-HTML-only level-three Status heading example'
            Payload = '### <span>Decision Status</span>'
        }
    )
    foreach ($objStatusHeadingFixture in $arrNonOperativeStatusHeadingFixtures) {
        $strNonOperativeStatusHeadingRecord = $strCompliantDecisionRecord.Replace(
            'Changed legacy context.',
            "Changed legacy context.`n$($objStatusHeadingFixture.Payload)"
        )
        if (@(Get-DecisionRecordLifecycleFailure `
                -Name 'docs/decisions/0001-legacy.md' `
                -CurrentContent $strNonOperativeStatusHeadingRecord `
                -BaselineContent $strLegacyDecisionRecord).Count -ne 0) {
            throw "$($objStatusHeadingFixture.Name) caused a false lifecycle finding."
        }
    }
    $strDecisionStatusFieldRecord = $strCompliantDecisionRecord.Replace(
        "## Context`n",
        "## Context`n- **Decision Status:** Accepted`n"
    )
    if (-not (Test-OrdinalStringArrayMembership `
            -Value @(Get-DecisionRecordLifecycleFailure `
                -Name 'docs/decisions/0001-legacy.md' `
                -CurrentContent $strDecisionStatusFieldRecord `
                -BaselineContent $strLegacyDecisionRecord) `
            -Candidate ('docs/decisions/0001-legacy.md must not contain a separate operative ' +
                'Status field.'))) {
        throw 'A Decision Status field escaped lifecycle validation.'
    }
    $strStatusFieldRecord = $strCompliantDecisionRecord.Replace(
        'Changed legacy context.',
        'Status: Accepted'
    )
    if (-not (Test-OrdinalStringArrayMembership `
            -Value @(Get-DecisionRecordLifecycleFailure `
                -Name 'docs/decisions/0001-legacy.md' `
                -CurrentContent $strStatusFieldRecord `
                -BaselineContent $strLegacyDecisionRecord) `
            -Candidate ('docs/decisions/0001-legacy.md must not contain a separate operative ' +
                'Status field.'))) {
        throw 'A Status prose field escaped lifecycle validation.'
    }
    $strLaterListStatusFieldRecord = $strCompliantDecisionRecord.Replace(
        'Changed legacy context.',
        @(
            '- Example paragraph.'
            ''
            '  Status: Accepted'
        ) -join "`n"
    )
    if (-not (Test-OrdinalStringArrayMembership `
            -Value @(Get-DecisionRecordLifecycleFailure `
                -Name 'docs/decisions/0001-legacy.md' `
                -CurrentContent $strLaterListStatusFieldRecord `
                -BaselineContent $strLegacyDecisionRecord) `
            -Candidate ('docs/decisions/0001-legacy.md must not contain a separate operative ' +
                'Status field.'))) {
        throw 'A later direct top-level list-item Status field escaped lifecycle validation.'
    }
    $arrNonOperativeListStatusFieldFixtures = @(
        [pscustomobject]@{
            Name = 'nested-list Status field example'
            Payload = @(
                '- Example paragraph.'
                '  - Status: Accepted'
            ) -join "`n"
        },
        [pscustomobject]@{
            Name = 'list-item blockquoted Status field example'
            Payload = @(
                '- Example paragraph.'
                ''
                '  > Status: Accepted'
            ) -join "`n"
        }
    )
    foreach ($objStatusFieldFixture in $arrNonOperativeListStatusFieldFixtures) {
        $strNonOperativeListStatusFieldRecord = $strCompliantDecisionRecord.Replace(
            'Changed legacy context.',
            $objStatusFieldFixture.Payload
        )
        if (@(Get-DecisionRecordLifecycleFailure `
                -Name 'docs/decisions/0001-legacy.md' `
                -CurrentContent $strNonOperativeListStatusFieldRecord `
                -BaselineContent $strLegacyDecisionRecord).Count -ne 0) {
            throw "$($objStatusFieldFixture.Name) caused a false lifecycle finding."
        }
    }
    $strQuotedStatusFieldRecord = $strCompliantDecisionRecord.Replace(
        'Changed legacy context.',
        '> **Status:** Proposed'
    )
    if (@(Get-DecisionRecordLifecycleFailure `
            -Name 'docs/decisions/0001-legacy.md' `
            -CurrentContent $strQuotedStatusFieldRecord `
            -BaselineContent $strLegacyDecisionRecord).Count -ne 0) {
        throw 'A blockquoted Status example caused a false lifecycle finding.'
    }
    $arrTableStatusFailureFixtures = @(
        [pscustomobject]@{
            Name = 'exact two-cell Status data row'
            Content = $strCompliantDecisionRecord.Replace(
                "## Context`n",
                (@(
                        '## Context'
                        '| Field | Value |'
                        '| --- | --- |'
                        '| Status | Accepted |'
                    ) -join "`n") + "`n"
            )
        },
        [pscustomobject]@{
            Name = 'body Decision Status field with alignment and inline formatting'
            Content = $strCompliantDecisionRecord.Replace(
                "## Context`n",
                (@(
                        '## Context'
                        '| Field | Value |'
                        '| :--- | ---: |'
                        '| **decision** `status` | *Accepted* |'
                    ) -join "`n") + "`n"
            )
        }
    )
    foreach ($objTableStatusFixture in $arrTableStatusFailureFixtures) {
        if (-not (Test-OrdinalStringArrayMembership `
                -Value @(Get-DecisionRecordLifecycleFailure `
                    -Name 'docs/decisions/0001-legacy.md' `
                    -CurrentContent $objTableStatusFixture.Content `
                    -BaselineContent $strLegacyDecisionRecord) `
                -Candidate ('docs/decisions/0001-legacy.md must not contain a separate operative ' +
                    'Status field.'))) {
            throw "$($objTableStatusFixture.Name) escaped lifecycle validation."
        }
    }
    $arrTableStatusAcceptedFixtures = @(
        [pscustomobject]@{
            Name = 'header-only Status row'
            Content = $strCompliantDecisionRecord.Replace(
                'Changed legacy context.',
                (@(
                        'Changed legacy context.'
                        '| STATUS | Accepted |'
                        '| --- | --- |'
                    ) -join "`n")
            )
        },
        [pscustomobject]@{
            Name = 'ordinary three-column option table'
            Content = $strCompliantDecisionRecord.Replace(
                'Changed legacy context.',
                (@(
                        'Changed legacy context.'
                        '| Option | Status | Rationale |'
                        '| --- | --- | --- |'
                        '| Keep | Accepted | Least churn |'
                    ) -join "`n")
            )
        },
        [pscustomobject]@{
            Name = 'multi-column Status data row'
            Content = $strCompliantDecisionRecord.Replace(
                'Changed legacy context.',
                (@(
                        'Changed legacy context.'
                        '| Field | Value | Rationale |'
                        '| --- | --- | --- |'
                        '| Status | Accepted | Current decision |'
                    ) -join "`n")
            )
        },
        [pscustomobject]@{
            Name = 'blockquoted two-cell Status table'
            Content = $strCompliantDecisionRecord.Replace(
                'Changed legacy context.',
                (@(
                        'Changed legacy context.'
                        '> | Field | Value |'
                        '> | --- | --- |'
                        '> | Status | Accepted |'
                    ) -join "`n")
            )
        },
        [pscustomobject]@{
            Name = 'listed two-cell Status table'
            Content = $strCompliantDecisionRecord.Replace(
                'Changed legacy context.',
                (@(
                        'Changed legacy context.'
                        '- Example:'
                        ''
                        '  | Field | Value |'
                        '  | --- | --- |'
                        '  | Status | Accepted |'
                    ) -join "`n")
            )
        },
        [pscustomobject]@{
            Name = 'nested-list two-cell Status table'
            Content = $strCompliantDecisionRecord.Replace(
                'Changed legacy context.',
                (@(
                        'Changed legacy context.'
                        '- Outer'
                        '  - Inner:'
                        ''
                        '    | Field | Value |'
                        '    | --- | --- |'
                        '    | Status | Accepted |'
                    ) -join "`n")
            )
        },
        [pscustomobject]@{
            Name = 'fenced table example'
            Content = $strCompliantDecisionRecord.Replace(
                'Changed legacy context.',
                (@(
                        'Changed legacy context.'
                        '```markdown'
                        '| Status | Accepted |'
                        '| --- | --- |'
                        '```'
                    ) -join "`n")
            )
        },
        [pscustomobject]@{
            Name = 'commented table example'
            Content = $strCompliantDecisionRecord.Replace(
                'Changed legacy context.',
                (@(
                        'Changed legacy context.'
                        '<!--'
                        '| Status | Accepted |'
                        '| --- | --- |'
                        '-->'
                    ) -join "`n")
            )
        },
        [pscustomobject]@{
            Name = 'unrelated table'
            Content = $strCompliantDecisionRecord.Replace(
                'Changed legacy context.',
                (@(
                        'Changed legacy context.'
                        '| State | Owner |'
                        '| --- | --- |'
                        '| Accepted | Maintainers |'
                    ) -join "`n")
            )
        },
        [pscustomobject]@{
            Name = 'unrelated exact two-cell Deployment Status data row'
            Content = $strCompliantDecisionRecord.Replace(
                'Changed legacy context.',
                (@(
                        'Changed legacy context.'
                        '| Field | Value |'
                        '| --- | --- |'
                        '| Deployment Status | healthy |'
                    ) -join "`n")
            )
        },
        [pscustomobject]@{
            Name = 'empty Status table value'
            Content = $strCompliantDecisionRecord.Replace(
                'Changed legacy context.',
                (@(
                        'Changed legacy context.'
                        '| Field | Value |'
                        '| --- | --- |'
                        '| Status | |'
                    ) -join "`n")
            )
        }
    )
    foreach ($objTableStatusFixture in $arrTableStatusAcceptedFixtures) {
        if (@(Get-DecisionRecordLifecycleFailure `
                -Name 'docs/decisions/0001-legacy.md' `
                -CurrentContent $objTableStatusFixture.Content `
                -BaselineContent $strLegacyDecisionRecord).Count -ne 0) {
            throw "$($objTableStatusFixture.Name) caused a false lifecycle finding."
        }
    }
    $strDecisionStatusProseRecord = $strCompliantDecisionRecord.Replace(
        'Changed legacy context.',
        'The decision status remains accepted in ordinary prose.'
    )
    if (@(Get-DecisionRecordLifecycleFailure `
            -Name 'docs/decisions/0001-legacy.md' `
            -CurrentContent $strDecisionStatusProseRecord `
            -BaselineContent $strLegacyDecisionRecord).Count -ne 0) {
        throw 'Ordinary decision status prose was rejected as a second representation.'
    }
    foreach ($strUnrelatedStatusField in @(
            'Deployment Status: healthy', 'HTTP Status Codes: 200 and 204'
        )) {
        $strUnrelatedStatusFieldRecord = $strCompliantDecisionRecord.Replace(
            'Changed legacy context.',
            $strUnrelatedStatusField
        )
        if (@(Get-DecisionRecordLifecycleFailure `
                -Name 'docs/decisions/0001-legacy.md' `
                -CurrentContent $strUnrelatedStatusFieldRecord `
                -BaselineContent $strLegacyDecisionRecord).Count -ne 0) {
            throw "Unrelated prose field caused a lifecycle finding: $strUnrelatedStatusField"
        }
    }
    if (@(Get-DecisionRecordLifecycleFailure `
            -Name 'docs/decisions/0003-new.md' `
            -CurrentContent $strLegacyDecisionRecord `
            -BaselineContent $null).Count -ne 2) {
        throw 'A new ADR accepted the legacy two-status representation.'
    }
    foreach ($strOwnerPath in $script:arrDocumentationClaimOwnerPaths) {
        $arrMissingOwnerFailures = @(Get-DocumentationClaimFailure `
                -Content $strDocsInstructionsContent `
                -TrackedPaths @(
                    $arrTrackedRepositoryPaths |
                        Where-Object {
                            -not [string]::Equals($_, $strOwnerPath, [StringComparison]::Ordinal)
                        }
                ))
        $strExpectedOwnerFailure =
            'Documentation claim owner is not tracked at the validation ' +
            "revision: $strOwnerPath"
        if (-not (Test-OrdinalStringArrayMembership `
                -Value $arrMissingOwnerFailures -Candidate $strExpectedOwnerFailure)) {
            throw "A missing documentation claim owner did not fail closed: $strOwnerPath"
        }
    }
    $strFalseDocumentationClaimMutation = $strDocsInstructionsContent +
        [Environment]::NewLine + [Environment]::NewLine +
        'The absent `.github/workflows/check-placeholders.yml` enforces this rule.'
    $arrFalseDocumentationClaimFailures = @(Get-DocumentationClaimFailure `
            -Content $strFalseDocumentationClaimMutation `
            -TrackedPaths $arrTrackedRepositoryPaths)
    if (-not ($arrFalseDocumentationClaimFailures -match [regex]::Escape(
                'Documentation instructions name an absent repository-specific source'
            ))) {
        throw 'A false documentation enforcement claim did not fail closed.'
    }

    $arrClaudeImportMutations = @(
        [pscustomobject]@{ Name = 'relative import'; Text = '@docs/claude-policy.md' },
        [pscustomobject]@{ Name = 'absolute import'; Text = '@/etc/claude-policy.md' },
        [pscustomobject]@{ Name = 'home import'; Text = '@~/claude-policy.md' },
        [pscustomobject]@{ Name = 'traversal import'; Text = '@../claude-policy.md' },
        [pscustomobject]@{ Name = 'single-file import'; Text = '@policy.md' },
        [pscustomobject]@{ Name = 'extensionless bare import'; Text = '@README' },
        [pscustomobject]@{
            Name = 'recursive and multiple imports'
            Text = "@docs/recursive/CLAUDE.md`n@docs/second-policy.md"
        }
    )
    foreach ($objImportMutation in $arrClaudeImportMutations) {
        Assert-Failure `
            -ClaudeContent (
                $strClaudeContent + [Environment]::NewLine +
                $objImportMutation.Text
            ) `
            -Failure $script:strClaudeImportFailure -ExactDiagnostic
    }

    $arrNestedClaudeImportFailures = @(Get-NestedClaudeImportFailure `
            -DocumentContexts @(
                [pscustomobject]@{
                    Path = 'tools/CLAUDE.md'
                    Content = '@README'
                }
            ))
    if (-not (Test-OrdinalStringArrayMembership `
            -Value $arrNestedClaudeImportFailures `
            -Candidate 'tools/CLAUDE.md must not contain active @path imports.')) {
        throw 'A nested governed CLAUDE.md extensionless import did not fail closed.'
    }

    $arrAcceptedClaudeImportLikeFixtures = @(
        [pscustomobject]@{
            Name = 'Claude import-like inline code'
            Text = '`@docs/claude-policy.md`'
        },
        [pscustomobject]@{
            Name = 'Claude import-like fenced code'
            Text = '```text' + [Environment]::NewLine +
                '@docs/claude-policy.md' + [Environment]::NewLine + '```'
        },
        [pscustomobject]@{
            Name = 'ordinary Claude and Codex mentions'
            Text = "@claude resume review loop`n`n@codex review"
        }
    )
    foreach ($objAcceptedFixture in $arrAcceptedClaudeImportLikeFixtures) {
        Assert-FixtureAccepted `
            -ClaudeContent (
                $strClaudeContent + [Environment]::NewLine +
                $objAcceptedFixture.Text
            ) `
            -CodexConfigContent $strCodexConfigContent
    }

    $strDocsStaleMetadataMutation = $strDocsInstructionsContent +
        [Environment]::NewLine + [Environment]::NewLine +
        'Rendered docs metadata transition mutation.'
    $objDocsMetadataContext = Get-DocumentMetadataContext `
        -Content $strDocsInstructionsContent
    if ($null -ne $objDocsMetadataContext.Failure) {
        throw 'Could not parse documentation instructions metadata for mutation tests.'
    }
    $objDocsExpectedUtcDate = [DateTime]::ParseExact(
        $objDocsMetadataContext.UpdatedDate,
        'yyyy-MM-dd',
        [System.Globalization.CultureInfo]::InvariantCulture
    )
    $arrNewDocumentMismatchDates = @(
        $objDocsExpectedUtcDate.AddDays(-1).ToString(
            'yyyy-MM-dd',
            [System.Globalization.CultureInfo]::InvariantCulture
        )
        $objDocsExpectedUtcDate.AddDays(-2).ToString(
            'yyyy-MM-dd',
            [System.Globalization.CultureInfo]::InvariantCulture
        )
    )
    foreach ($strNewDocumentDate in $arrNewDocumentMismatchDates) {
        $strNewDocumentMutation = $strDocsInstructionsContent.Replace(
            $objDocsMetadataContext.VersionDate,
            $strNewDocumentDate.Replace('-', '')
        ).Replace(
            "- **Last Updated:** $($objDocsMetadataContext.UpdatedDate)",
            "- **Last Updated:** $strNewDocumentDate"
        )
        $arrNewDocumentFailures = @(Get-PublishedEndpointMetadataFailure `
                -Name '.github/instructions/docs.instructions.md' `
                -CurrentContent $strNewDocumentMutation `
                -ParentContent $null `
                -ExpectedUtcDate $objDocsMetadataContext.UpdatedDate `
                -IsNewDocumentTransition $true)
        if (-not ($arrNewDocumentFailures -match 'Last Updated must be')) {
            throw "A new document with date $strNewDocumentDate did not fail closed."
        }
    }
    $arrDocsStaleMetadataFailures = @(Get-PublishedEndpointMetadataFailure `
            -Name '.github/instructions/docs.instructions.md' `
            -CurrentContent $strDocsStaleMetadataMutation `
            -ParentContent $strDocsInstructionsContent `
            -ExpectedUtcDate $objDocsMetadataContext.UpdatedDate `
            -IsNewDocumentTransition $false)
    if (-not ($arrDocsStaleMetadataFailures -match [regex]::Escape(
                '.github/instructions/docs.instructions.md Version revision must be exactly'
            ))) {
        throw 'The docs-only stale-metadata mutation did not fail closed.'
    }

    $arrNewlyCoveredPaths = @(
        '.github/instructions/yaml.instructions.md'
    )
    foreach ($strNewlyCoveredPath in $arrNewlyCoveredPaths) {
        $objDocumentContext = $listGovernedDocumentContexts |
            Where-Object {
                [string]::Equals($_.Path, $strNewlyCoveredPath, [StringComparison]::Ordinal)
            }
        if ($null -eq $objDocumentContext) {
            throw "Could not locate newly covered metadata input: $strNewlyCoveredPath"
        }
        $objMetadataContext = Get-DocumentMetadataContext `
            -Content $objDocumentContext.Content
        if ($null -ne $objMetadataContext.Failure) {
            throw "Could not parse newly covered metadata input: $strNewlyCoveredPath"
        }
        $strStaleMetadataMutation = $objDocumentContext.Content +
            [Environment]::NewLine + [Environment]::NewLine +
            'Rendered governed-instruction metadata mutation.'
        $arrStaleMetadataFailures = @(Get-PublishedEndpointMetadataFailure `
                -Name $strNewlyCoveredPath `
                -CurrentContent $strStaleMetadataMutation `
                -ParentContent $objDocumentContext.Content `
                -ExpectedUtcDate $objMetadataContext.UpdatedDate `
                -IsNewDocumentTransition $false)
        $strFailure = "$strNewlyCoveredPath Version revision must be exactly"
        if (-not ($arrStaleMetadataFailures -match [regex]::Escape(
                    $strFailure
                ))) {
            throw "$strNewlyCoveredPath stale-metadata mutation did not fail closed."
        }
    }

    if (-not (Test-OrdinalStringArrayMembership `
            -Value $arrTrackedGovernedInstructionPaths -Candidate 'CLAUDE.md') -or
        -not (Test-OrdinalStringArrayMembership `
            -Value ([string[]]@($arrGovernedInstructionDocuments.Path)) -Candidate 'CLAUDE.md')) {
        throw 'The supported root CLAUDE.md instruction is not cataloged.'
    }
    foreach ($strProhibitedClaudeLocalPath in @(
            'CLAUDE.local.md',
            'tools/CLAUDE.local.md',
            'CLAUDE.LOCAL.md',
            'tools/claude.Local.MD'
        )) {
        if (-not (Test-ProhibitedClaudeLocalPath `
                    -RepositoryRelativePath $strProhibitedClaudeLocalPath) -or
            -not (Test-AgentInstructionWorkflowPath `
                    -RepositoryRelativePath $strProhibitedClaudeLocalPath) -or
            -not (Test-GovernedInstructionInventoryPath `
                    -RepositoryRelativePath $strProhibitedClaudeLocalPath)) {
            throw "Prohibited Claude local memory escaped a validator surface: $strProhibitedClaudeLocalPath"
        }
        $arrProhibitedClaudeLocalFailures = @(
            Get-GovernedInstructionInventoryFailure `
                -CatalogPaths @($arrGovernedInstructionDocuments.Path) `
                -TrackedPaths @(
                    $arrTrackedGovernedInstructionPaths + $strProhibitedClaudeLocalPath
                )
        )
        if (-not (Test-OrdinalStringArrayMembership `
                -Value $arrProhibitedClaudeLocalFailures -Candidate (
                    'Tracked CLAUDE.local.md is prohibited operative project memory: ' +
                    $strProhibitedClaudeLocalPath
                ))) {
            throw "Tracked Claude local memory was not explicitly rejected: $strProhibitedClaudeLocalPath"
        }
    }
    if (Test-ProhibitedClaudeLocalPath -RepositoryRelativePath 'CLAUDE.local.md.bak') {
        throw 'A Claude local-memory near miss was prohibited.'
    }
    $strExtractedSelfTestRevision = if (
        [string]::IsNullOrEmpty($strValidatedInputRevision)
    ) {
        $strCheckedOutRevision
    } else {
        $strValidatedInputRevision
    }
    $strLocalPullRequestBaseEnvironmentVariableName = 'AGENT_INSTRUCTIONS_LOCAL_PR_BASE_REVISION'
    $objProcessEnvironment = [Environment]::GetEnvironmentVariables('Process')
    $arrSavedLocalPullRequestBaseEntries = @(
        Get-ProcessEnvironmentVariableEntry `
            -EnvironmentDictionary $objProcessEnvironment `
            -Name $strLocalPullRequestBaseEnvironmentVariableName
    )
    $hashtableRuntimeContext.AdmittedSelfTestSetupContent = $hashtableAgentSetupContent
    if ($RequireStagedInputMatch) {
        $hashtableRuntimeContext.AdmittedSelfTestStagedEntry = $dictionaryAdmittedStagedEntry
        $hashtableRuntimeContext.AdmittedSelfTestStagedValidatorDigest = $dictionaryStagedValidatorDigest
    }
    $hashtableExtractedSelfTestArguments = @{
        RuntimeContext = $hashtableRuntimeContext
        RepositoryRootPath = $strRepositoryRootPath
        Revision = $strExtractedSelfTestRevision
        MaximumBytes = $intGitPathListMaximumBytes
        MaximumMetadataUtcDate = $script:strMaximumMetadataUtcDate
    }
    if ($boolExactStagedSelfTest) {
        # The legacy companion reopens real-root setup and script files. Only
        # the current contract accepts the exact inputs admitted by Main.
        $strAdmittedCompanion = ConvertFrom-StrictUtf8Data -Bytes $arrAdmittedSelfTestBytes `
            -DisplayName 'Admitted staged SelfTest validator'
        $arrCompanionTokens = $null
        $arrCompanionErrors = $null
        $objCompanionAst = [Management.Automation.Language.Parser]::ParseInput(
            $strAdmittedCompanion, [ref]$arrCompanionTokens, [ref]$arrCompanionErrors)
        $setCompanionParameters = [Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
        if ($arrCompanionErrors.Count -eq 0 -and $null -ne $objCompanionAst.ParamBlock) {
            foreach ($objCompanionParameter in $objCompanionAst.ParamBlock.Parameters) {
                [void]$setCompanionParameters.Add($objCompanionParameter.Name.VariablePath.UserPath)
            }
        }
        $boolAdvancedCompanion = $false
        if ($null -ne $objCompanionAst.ParamBlock) {
            :CompanionAttributes foreach ($objAttribute in $objCompanionAst.ParamBlock.Attributes) {
                if ($objAttribute.TypeName.GetReflectionAttributeType() -eq [Management.Automation.CmdletBindingAttribute]) {
                    $boolAdvancedCompanion = $true
                    break CompanionAttributes
                }
            }
            if (-not $boolAdvancedCompanion) {
                :CompanionParameters foreach ($objCompanionParameter in $objCompanionAst.ParamBlock.Parameters) {
                    foreach ($objAttribute in $objCompanionParameter.Attributes) {
                        if ($objAttribute.TypeName.GetReflectionAttributeType() -eq [Management.Automation.ParameterAttribute]) {
                            $boolAdvancedCompanion = $true
                            break CompanionParameters
                        }
                    }
                }
            }
        }
        $arrRequiredCompanionParameters = [string[]]@(
            'RuntimeContext', 'RepositoryRootPath', 'Revision', 'MaximumBytes', 'MaximumMetadataUtcDate',
            'AgentSetupContent', 'CandidateContainsRatingScale', 'StagedCandidateEntry', 'StagedValidatorDigest'
        )
        if (-not $boolAdvancedCompanion -or -not $setCompanionParameters.IsSupersetOf($arrRequiredCompanionParameters)) {
            throw 'Exact staged SelfTest requires the companion contract for captured setup and validator inputs.'
        }
        # The protected launcher passes this named common parameter inside
        # its cleanup boundary. Only the captured advanced companion uses it.
        $hashtableExtractedSelfTestArguments.ErrorAction = 'Stop'
        $hashtableExtractedSelfTestArguments.AgentSetupContent = $hashtableAgentSetupContent
        $hashtableExtractedSelfTestArguments.CandidateContainsRatingScale = Test-OrdinalStringArrayMembership `
            -Value $arrTrackedRepositoryPaths -Candidate 'docs/reader-skill-rating-scale.md'
        $hashtableExtractedSelfTestArguments.StagedCandidateEntry = $dictionaryAdmittedStagedEntry
        $hashtableExtractedSelfTestArguments.StagedValidatorDigest = $dictionaryStagedValidatorDigest
    }
    try {
        foreach ($objSavedLocalPullRequestBaseEntry in $arrSavedLocalPullRequestBaseEntries) {
            [Environment]::SetEnvironmentVariable(
                $objSavedLocalPullRequestBaseEntry.Name,
                [System.Management.Automation.Language.NullString]::Value,
                'Process')
        }
        if ($null -ne $arrAdmittedSelfTestBytes) {
            Invoke-ProtectedAgentTestScript -ScriptBytes $arrAdmittedSelfTestBytes `
                -Arguments $hashtableExtractedSelfTestArguments
        } else {
            $strExtractedSelfTestFullPath = Get-WindowsSafeRepositoryPath `
                -RepositoryRootPath $strRepositoryRootPath -RepositoryRelativePath $strExtractedSelfTestPath
            & $strExtractedSelfTestFullPath @hashtableExtractedSelfTestArguments
        }
    } finally {
        foreach ($objSavedLocalPullRequestBaseEntry in $arrSavedLocalPullRequestBaseEntries) {
            $objRestoreValue = if ($null -eq $objSavedLocalPullRequestBaseEntry.Value) {
                [System.Management.Automation.Language.NullString]::Value
            } else {
                $objSavedLocalPullRequestBaseEntry.Value
            }
            [Environment]::SetEnvironmentVariable(
                $objSavedLocalPullRequestBaseEntry.Name,
                $objRestoreValue,
                'Process')
        }
    }
    $strInvisiblePathCharacter = [char]0x200B
    $strInvisibleAgentPath = 'AGENTS' + $strInvisiblePathCharacter + '.md'
    if (-not (Test-GovernedInstructionInventoryPath -RepositoryRelativePath 'AGENTS.md')) {
        throw 'An exact governed-root path was not recognized in the inventory.'
    }
    if (Test-GovernedInstructionInventoryPath -RepositoryRelativePath $strInvisibleAgentPath) {
        throw 'An invisible path character passed governed-root inventory membership.'
    }
    $strInvisiblePushPath = '.github/workflows/build' + $strInvisiblePathCharacter + '.yml'
    if (Test-AgentInstructionWorkflowPath -RepositoryRelativePath $strInvisiblePushPath) {
        throw 'An invisible path character passed exact workflow-path membership.'
    }
    if (-not (Test-AgentInstructionWorkflowPath -RepositoryRelativePath '.github/workflows/build.yml')) {
        throw 'An exact push-only workflow path was not recognized.'
    }
    $objOriginalCulture = [System.Globalization.CultureInfo]::CurrentCulture
    try {
        [System.Globalization.CultureInfo]::CurrentCulture =
            [System.Globalization.CultureInfo]::GetCultureInfo('tr-TR')
        foreach ($strTurkishCaseVariant in @('docs/gemini.md', 'docs/agents.OVERRIDE.md')) {
            if (-not (Test-GovernedInstructionInventoryPath `
                        -RepositoryRelativePath $strTurkishCaseVariant) -or
                -not (Test-AgentInstructionWorkflowPath `
                        -RepositoryRelativePath $strTurkishCaseVariant)) {
                throw "An ASCII case-only instruction path escaped under tr-TR: $strTurkishCaseVariant"
            }
        }
        $strUnicodeGeminiLookalikePath =
            'docs/GEM' + [char]0x0130 + 'N' + [char]0x0130 + '.md'
        if ((Test-GovernedInstructionInventoryPath `
                    -RepositoryRelativePath $strUnicodeGeminiLookalikePath) -or
            (Test-AgentInstructionWorkflowPath `
                    -RepositoryRelativePath $strUnicodeGeminiLookalikePath)) {
            throw 'A non-ASCII dotted-I lookalike entered the instruction inventory.'
        }
    } finally {
        [System.Globalization.CultureInfo]::CurrentCulture = $objOriginalCulture
    }
    foreach ($strExactValidatorInputPath in $script:arrPushGovernedExactPaths) {
        if (-not (Test-AgentInstructionWorkflowPath `
                    -RepositoryRelativePath $strExactValidatorInputPath)) {
            throw "An exact validator input escaped push applicability: $strExactValidatorInputPath"
        }
    }
    $strRationalePath = 'STYLE_GUIDE_RATIONALE.md'
    $arrRationaleSpecifications = @($arrGovernedMetadataDocuments |
            Where-Object {
                [string]::Equals($_.Path, $strRationalePath, [StringComparison]::Ordinal)
            })
    $arrRationaleContexts = @($listGovernedDocumentContexts |
            Where-Object {
                [string]::Equals($_.Path, $strRationalePath, [StringComparison]::Ordinal)
            })
    if (@($script:arrPushGovernedExactPaths |
            Where-Object {
                [string]::Equals($_, $strRationalePath, [StringComparison]::Ordinal)
            }).Count -ne 1 -or
        $arrRationaleSpecifications.Count -ne 1 -or
        $arrRationaleContexts.Count -ne 1 -or
        $arrRationaleSpecifications[0].MaximumBytes -ne
            $intStyleGuideRationaleMaximumInputBytes -or
        -not $arrRationaleSpecifications[0].RequiresMetadata -or
        $arrRationaleSpecifications[0].RequiresVersion -or
        $intStyleGuideRationaleMaximumInputBytes -ne 196608 -or
        [Text.Encoding]::UTF8.GetByteCount($arrRationaleContexts[0].Content) -gt
            $intStyleGuideRationaleMaximumInputBytes) {
        throw 'The canonical rationale lacks exact bounded Tier 1 catalog enforcement.'
    }
    foreach ($strLintGuidePath in $script:arrOperationalLintGuidePaths) {
        $arrLintGuideContexts = @($listGovernedDocumentContexts |
                Where-Object {
                    [string]::Equals($_.Path, $strLintGuidePath, [StringComparison]::Ordinal)
                })
        if ($arrLintGuideContexts.Count -ne 1) {
            throw "Lint guide is outside Tier 1 policy: $strLintGuidePath"
        }
    }
    foreach ($strValidatorInputNearMiss in @(
            '.github/.gitignore',
            '.github/workflows/MARKDOWN-LINTING-IMPLEMENTATION.md.bak',
            '.github/workflows/scripts-README.md.bak',
            'docs/ISSUE_EVALUATION_PROMPT.md.bak'
        )) {
        if (Test-AgentInstructionWorkflowPath `
                -RepositoryRelativePath $strValidatorInputNearMiss) {
            throw "A validator-input near miss selected push validation: $strValidatorInputNearMiss"
        }
    }
    $strCanonicalDecisionPath = 'docs/decisions/0003-new-policy.md'
    if (@(Get-DecisionRecordPathFailure `
                -RepositoryRelativePath $strCanonicalDecisionPath).Count -ne 0 -or
        -not (Test-AgentInstructionWorkflowPath `
                -RepositoryRelativePath $strCanonicalDecisionPath)) {
        throw 'A canonical decision-record path was not accepted and governed.'
    }
    foreach ($objDecisionPathMutation in @(
            [pscustomobject]@{ Find = '0003-new-policy.md'; Replace = 'security.md' },
            [pscustomobject]@{ Find = 'new'; Replace = 'New' },
            [pscustomobject]@{ Find = '.md'; Replace = '.txt' }
        )) {
        $intMutationCount = [regex]::Matches(
            $strCanonicalDecisionPath,
            [regex]::Escape($objDecisionPathMutation.Find)
        ).Count
        $strDecisionPathMutation = $strCanonicalDecisionPath.Replace(
            $objDecisionPathMutation.Find,
            $objDecisionPathMutation.Replace
        )
        $arrDecisionPathFailures = @(Get-DecisionRecordPathFailure `
                -RepositoryRelativePath $strDecisionPathMutation)
        if ($intMutationCount -ne 1 -or
            [string]::Equals($strDecisionPathMutation, $strCanonicalDecisionPath, [StringComparison]::Ordinal) -or
            -not (Test-AgentInstructionWorkflowPath `
                    -RepositoryRelativePath $strDecisionPathMutation) -or
            $arrDecisionPathFailures.Count -ne 1 -or
            -not [string]::Equals(
                $arrDecisionPathFailures[0],
                "$strDecisionPathMutation must use docs/decisions/NNNN-short-title.md.",
                [StringComparison]::Ordinal
            )) {
            throw "A noncanonical decision path did not fail closed exactly: $strDecisionPathMutation"
        }
    }
    $strNestedDecisionNearMiss = "$strCanonicalDecisionPath/nested"
    $arrNestedDecisionFailures = @(Get-DecisionRecordPathFailure `
            -RepositoryRelativePath $strNestedDecisionNearMiss)
    if (-not (Test-AgentInstructionWorkflowPath `
                -RepositoryRelativePath $strNestedDecisionNearMiss) -or
        $arrNestedDecisionFailures.Count -ne 1 -or
        -not [string]::Equals(
            $arrNestedDecisionFailures[0],
            "$strNestedDecisionNearMiss must use docs/decisions/NNNN-short-title.md.",
            [StringComparison]::Ordinal
        )) {
        throw 'A nested decision path escaped explicit canonical rejection.'
    }
    foreach ($strHierarchicalGeminiPath in @(
            'GEMINI.md',
            'tools/GEMINI.md',
            'tools/deep/GEMINI.md'
        )) {
        if (-not (Test-GovernedInstructionPath `
                    -RepositoryRelativePath $strHierarchicalGeminiPath `
                    -GovernedRootPaths $script:arrGovernedInstructionRootPaths) -or
            -not (Test-AgentInstructionWorkflowPath `
                    -RepositoryRelativePath $strHierarchicalGeminiPath)) {
            throw "A hierarchical Gemini context escaped governance: $strHierarchicalGeminiPath"
        }
    }
    foreach ($strGeminiNearMissPath in @(
            'tools/Gemini.md',
            'tools/GEMINI.md.bak',
            './GEMINI.md',
            '../GEMINI.md',
            'tools/../GEMINI.md',
            'tools//GEMINI.md'
        )) {
        if (Test-GovernedInstructionPath `
                -RepositoryRelativePath $strGeminiNearMissPath `
                -GovernedRootPaths $script:arrGovernedInstructionRootPaths) {
            throw "A Gemini near-miss path entered governance: $strGeminiNearMissPath"
        }
    }

    $arrCaseFoldedGovernedPaths = @(
        'agents.md',
        'tools/agents.md',
        'AGENTS.Override.md',
        'claude.md',
        'gemini.md',
        '.GitHub/instructions/sample.instructions.md',
        '.Cursor/rules/sample.mdc',
        '.Claude/rules/sample.md',
        '.github/Workflows/agent-instructions.yml',
        '.Github/workflows/Test-AgentInstructions.ps1'
    )
    foreach ($strCaseFoldedGovernedPath in $arrCaseFoldedGovernedPaths) {
        if ((Test-GovernedInstructionPath `
                    -RepositoryRelativePath $strCaseFoldedGovernedPath `
                    -GovernedRootPaths $script:arrGovernedInstructionRootPaths) -or
            -not (Test-AgentInstructionWorkflowPath `
                    -RepositoryRelativePath $strCaseFoldedGovernedPath)) {
            throw "Canonical acceptance changed for case near-match: $strCaseFoldedGovernedPath"
        }
        $boolCaseMismatch = if (Test-ExactPathCaseMismatch `
                -RepositoryRelativePath $strCaseFoldedGovernedPath `
                -CanonicalPaths $script:arrPushGovernedExactPaths) {
            $true
        } else {
            Test-GovernedInstructionPathCaseMismatch `
                -RepositoryRelativePath $strCaseFoldedGovernedPath `
                -GovernedRootPaths $script:arrGovernedInstructionRootPaths
        }
        if (-not $boolCaseMismatch) {
            throw "A case-folded governed path was not detected: $strCaseFoldedGovernedPath"
        }
        if (-not (Test-GovernedInstructionInventoryPath `
                    -RepositoryRelativePath $strCaseFoldedGovernedPath)) {
            throw "A case-folded path escaped the production inventory selector: $strCaseFoldedGovernedPath"
        }
    }
    foreach ($strCanonicalGovernedPath in @(
            'AGENTS.md',
            'tools/AGENTS.md',
            'AGENTS.override.md',
            'CLAUDE.md',
            'GEMINI.md',
            '.github/instructions/sample.instructions.md',
            '.cursor/rules/sample.mdc',
            '.claude/rules/sample.md',
            '.github/workflows/agent-instructions.yml'
        )) {
        if (-not (Test-AgentInstructionWorkflowPath `
                    -RepositoryRelativePath $strCanonicalGovernedPath)) {
            throw "A canonical governed control was rejected: $strCanonicalGovernedPath"
        }
        if (Test-GovernedInstructionPathCaseMismatch `
                -RepositoryRelativePath $strCanonicalGovernedPath `
                -GovernedRootPaths $script:arrGovernedInstructionRootPaths) {
            throw "A canonical governed control was reported as a case mismatch: $strCanonicalGovernedPath"
        }
    }

    $arrUncatalogedGovernedInstructionPaths = @(
        '.github/instructions/future.instructions.md',
        '.github/instructions/team/future.instructions.md',
        '.cursor/rules/future.mdc',
        '.cursor/rules/team/future.mdc',
        '.hermes.md',
        'GEMINI.md',
        'tools/GEMINI.md',
        'tools/deep/GEMINI.md',
        'tools/AGENTS.md',
        'AGENTS.override.md',
        'tools/AGENTS.override.md',
        '.claude/CLAUDE.md',
        'tools/CLAUDE.md',
        '.claude/rules/base.md',
        '.claude/rules/frontend/base.md'
    )
    foreach (
        $strUncatalogedGovernedInstructionPath in
            $arrUncatalogedGovernedInstructionPaths
    ) {
        if (-not (Test-GovernedInstructionPath `
                    -RepositoryRelativePath $strUncatalogedGovernedInstructionPath `
                    -GovernedRootPaths $script:arrGovernedInstructionRootPaths)) {
            throw (
                'The governed-instruction selector omitted a documented surface: ' +
                $strUncatalogedGovernedInstructionPath
            )
        }

        $arrGovernedInstructionInventoryFailures = @(
            Get-GovernedInstructionInventoryFailure `
                -CatalogPaths @($arrGovernedInstructionDocuments.Path) `
                -TrackedPaths @(
                    $arrTrackedGovernedInstructionPaths +
                        $strUncatalogedGovernedInstructionPath
                )
        )
        $strExpectedGovernedInstructionFailure =
            'Tracked governed instruction is missing from the catalog: ' +
            $strUncatalogedGovernedInstructionPath
        if (-not (Test-OrdinalStringArrayMembership `
                -Value $arrGovernedInstructionInventoryFailures `
                -Candidate $strExpectedGovernedInstructionFailure)) {
            throw (
                'The uncataloged governed instruction mutation did not fail closed: ' +
                $strUncatalogedGovernedInstructionPath
            )
        }
    }

    $arrCatalogedNestedGeminiFailures = @(
        Get-GovernedInstructionInventoryFailure `
            -CatalogPaths @($arrGovernedInstructionDocuments.Path +
                'tools/GEMINI.md') `
            -TrackedPaths @($arrTrackedGovernedInstructionPaths +
                'tools/GEMINI.md')
    )
    if ($arrCatalogedNestedGeminiFailures.Count -ne 0) {
        throw 'A cataloged nested GEMINI.md did not enter the governed inventory.'
    }
    $arrNestedGeminiMetadataFailures = @(Get-PublishedEndpointMetadataFailure `
            -Name 'tools/GEMINI.md' `
            -CurrentContent $strDocsStaleMetadataMutation `
            -ParentContent $strDocsInstructionsContent `
            -ExpectedUtcDate $objDocsMetadataContext.UpdatedDate `
            -IsNewDocumentTransition $false)
    if (-not ($arrNestedGeminiMetadataFailures -match [regex]::Escape(
                'tools/GEMINI.md Version revision must be exactly'
            ))) {
        throw 'A cataloged nested GEMINI.md bypassed rendered metadata transition.'
    }

    $arrRequiredFieldNames = @('Status', 'Owner', 'Last Updated', 'Scope')
    $arrMetadataMutationSubjects = @(
        $listGovernedDocumentContexts | Where-Object {
            $_.RequiresMetadata
        }
    )
    if ($arrMetadataMutationSubjects.Count -eq 0) {
        throw 'Required-field mutations need at least one governed metadata document.'
    }
    foreach ($objDocumentContext in $arrMetadataMutationSubjects) {
        foreach ($strFieldName in $arrRequiredFieldNames) {
            $objFieldLineMatch = [regex]::Match(
                $objDocumentContext.Content,
                "(?m)^- \*\*$([regex]::Escape($strFieldName)):\*\* [^\r\n]+$"
            )
            if (-not $objFieldLineMatch.Success) {
                throw "Could not locate $strFieldName in $($objDocumentContext.Path)."
            }
            $strFieldDeletion = $objDocumentContext.Content.Remove(
                $objFieldLineMatch.Index,
                $objFieldLineMatch.Length
            )
            $arrFieldFailures = if ($objDocumentContext.RequiresVersion) {
                @(Get-PublishedEndpointMetadataFailure -Name $objDocumentContext.Path `
                        -CurrentContent $strFieldDeletion `
                        -ParentContent $objDocumentContext.Content `
                        -ExpectedUtcDate $objDocumentContext.ExpectedUtcDate `
                        -IsNewDocumentTransition $false)
            } else {
                @(Get-PublishedEndpointLastUpdatedFailure -Name $objDocumentContext.Path `
                        -CurrentContent $strFieldDeletion `
                        -BaseContent $objDocumentContext.Content `
                        -TrustedEventUtcDate $objDocumentContext.ExpectedUtcDate)
            }
            $strExpectedFieldFailure = "$($objDocumentContext.Path) must contain " +
                "one exact top-level $strFieldName list item"
            if (-not ($arrFieldFailures -match [regex]::Escape(
                        $strExpectedFieldFailure
                    ))) {
                throw "$($objDocumentContext.Path) accepted deleted $strFieldName."
            }
        }
    }

    if ($listGovernedDocumentContexts.Count -eq 0) {
        throw 'The governed-document mutation requires a representative context.'
    }
    $objRepresentativeDocument = $listGovernedDocumentContexts[0]
    $arrRepresentativeFieldMutations = @(
        [pscustomobject]@{
            Field = 'Status'
            Replacement = '- **Status:** Complete'
        },
        [pscustomobject]@{
            Field = 'Owner'
            Replacement = '- **Owner:** '
        },
        [pscustomobject]@{
            Field = 'Scope'
            Replacement = '- **Scope:** '
        }
    )
    foreach ($objFieldMutation in $arrRepresentativeFieldMutations) {
        $objFieldLineMatch = [regex]::Match(
            $objRepresentativeDocument.Content,
            "(?m)^- \*\*$([regex]::Escape($objFieldMutation.Field)):\*\* [^\r\n]+$"
        )
        $strFieldMutation = $objRepresentativeDocument.Content.Remove(
            $objFieldLineMatch.Index,
            $objFieldLineMatch.Length
        ).Insert($objFieldLineMatch.Index, $objFieldMutation.Replacement)
        $arrFieldFailures = @(Get-PublishedEndpointMetadataFailure `
                -Name $objRepresentativeDocument.Path `
                -CurrentContent $strFieldMutation `
                -ParentContent $objRepresentativeDocument.Content `
                -ExpectedUtcDate $objRepresentativeDocument.ExpectedUtcDate `
                -IsNewDocumentTransition $false)
        $strExpectedFieldFailure = "$($objRepresentativeDocument.Path) must contain " +
            "one exact top-level $($objFieldMutation.Field) list item"
        if (-not ($arrFieldFailures -match [regex]::Escape(
                    $strExpectedFieldFailure
                ))) {
            throw "Malformed $($objFieldMutation.Field) mutation was accepted."
        }
    }

    $strStatusLine = [regex]::Match(
        $objRepresentativeDocument.Content,
        '(?m)^- \*\*Status:\*\* [^\r\n]+$'
    ).Value
    foreach ($objHiddenStatusCase in @(
            [pscustomobject]@{ Content = "<div>`n$strStatusLine`n</div>";
                ExpectedFailure = 'must place one document-level metadata list immediately' },
            [pscustomobject]@{ Content = "- Wrapper`n  $strStatusLine";
                ExpectedFailure = 'one exact top-level Status list item' }
        )) {
        $strHiddenStatusMutation = $objRepresentativeDocument.Content.Replace(
            $strStatusLine,
            $objHiddenStatusCase.Content
        )
        $arrFieldFailures = @(Get-PublishedEndpointMetadataFailure `
                -Name $objRepresentativeDocument.Path `
                -CurrentContent $strHiddenStatusMutation `
                -ParentContent $objRepresentativeDocument.Content `
                -ExpectedUtcDate $objRepresentativeDocument.ExpectedUtcDate `
                -IsNewDocumentTransition $false)
        if ($arrFieldFailures.Count -eq 0 -or -not ($arrFieldFailures -match
                [regex]::Escape($objHiddenStatusCase.ExpectedFailure))) {
            throw ("Non-operative Status mutation did not produce its intended failure: " +
                "$($objHiddenStatusCase.ExpectedFailure). Actual: $($arrFieldFailures -join '; ')")
        }
    }

    # Input metadata and linked-component mutations run in the extracted helper.

    Assert-OversizedStreamMutationRejected

    Assert-MarkdownParserTransportCleanup

    Assert-MarkdownParserExactContext

    Assert-EncodingMutationRejected `
        -Name 'malformed UTF-8 mutation' `
        -Bytes ([byte[]] @(0xC3, 0x28))

    Assert-EncodingMutationRejected `
        -Name 'UTF-8 BOM mutation' `
        -Bytes ([byte[]] @(0xEF, 0xBB, 0xBF, 0x41))

    Assert-EncodingMutationRejected `
        -Name 'UTF-16LE BOM mutation' `
        -Bytes ([byte[]] @(0xFF, 0xFE, 0x41, 0x00))

    $arrHostileGovernedPaths = @(
        "caf$([char]0x00e9)/AGENTS.md", "tab`tname/AGENTS.override.md",
        'quote"name/CLAUDE.md', 'back\slash/GEMINI.md', "line`nfeed/AGENTS.md",
        "carriage`rreturn/CLAUDE.md", '-leading/AGENTS.md')
    $listGitPathBytes = [Collections.Generic.List[byte]]::new()
    foreach ($strHostilePath in $arrHostileGovernedPaths) {
        $listGitPathBytes.AddRange([Text.Encoding]::UTF8.GetBytes($strHostilePath))
        $listGitPathBytes.Add(0)
    }
    $arrParsedHostilePaths = @(ConvertFrom-GitPathListData `
            -Bytes $listGitPathBytes.ToArray())
    if ($arrParsedHostilePaths.Count -ne $arrHostileGovernedPaths.Count) {
        throw 'Hostile Git path count changed.'
    }
    for ($intPath = 0; $intPath -lt $arrHostileGovernedPaths.Count; $intPath++) {
        if (-not [string]::Equals(
                $arrParsedHostilePaths[$intPath], $arrHostileGovernedPaths[$intPath],
                [StringComparison]::Ordinal
            ) -or
            -not (Test-GovernedInstructionPath `
                -RepositoryRelativePath $arrParsedHostilePaths[$intPath] `
                -GovernedRootPaths $script:arrGovernedInstructionRootPaths)) {
            throw 'A hostile Git path changed or escaped governance.'
        }
    }
    $arrPathDataMutations = @(
        [pscustomobject]@{Name = 'late empty';Bytes = [Text.Encoding]::UTF8.GetBytes("a`0`0");Failure = 'empty path'},
        [pscustomobject]@{Name = 'empty';Bytes = [byte[]]@(0);Failure = 'empty path'},
        [pscustomobject]@{Name = 'UTF-8';Bytes = [byte[]]@(0xC3, 0x28, 0);Failure = 'valid UTF-8'},
        [pscustomobject]@{Name = 'unterminated';Bytes = [byte[]]@(0x61);Failure = 'end with a NUL'},
        [pscustomobject]@{Name = 'duplicate';Bytes = [Text.Encoding]::UTF8.GetBytes("a`0a`0");Failure = 'duplicate path'})
    foreach ($objPathDataMutation in $arrPathDataMutations) {
        $listPathPrefix = [Collections.Generic.List[string]]::new()
        try {
            ConvertFrom-GitPathListData -ErrorAction Stop -Bytes $objPathDataMutation.Bytes |
                ForEach-Object -ErrorAction Stop {
                    $listPathPrefix.Add($_)
                }
            throw "Git path mutation passed: $($objPathDataMutation.Name)"
        } catch [IO.InvalidDataException] {
            if ($listPathPrefix.Count -ne 0) {
                throw 'Rejected Git path data emitted a partial result.'
            }
            if (-not $_.Exception.Message.Contains(
                    $objPathDataMutation.Failure, [StringComparison]::Ordinal)) {
                throw "Wrong Git path failure: $($objPathDataMutation.Name)"
            }
        }
    }
    if (@(ConvertFrom-GitPathListData -Bytes ([byte[]] @())).Count -ne 0) {
        throw 'Empty Git output changed inventory.'
    }
    # Index/revision parity and staged-addition tests use the extracted fixture.

    Assert-Failure `
        -CodexConfigContent ($strCodexConfigContent + [Environment]::NewLine +
            'invalid = [' + [Environment]::NewLine) `
        -Failure 'The project configuration must contain valid TOML.' -ExactDiagnostic

    $objAgentsVersionMatch = [regex]::Match(
        $strAgentsContent,
        '(?m)^\*\*Version:\*\* (?<Prefix>\d+\.\d+\.)' +
            '(?<Date>\d{8})\.(?<Revision>\d+)$'
    )
    $objAgentsUpdatedMatch = [regex]::Match(
        $strAgentsContent,
        '(?m)^- \*\*Last Updated:\*\* (?<Date>\d{4}-\d{2}-\d{2})$'
    )
    if (-not $objAgentsVersionMatch.Success -or -not $objAgentsUpdatedMatch.Success) {
        throw 'Could not parse AGENTS metadata for transition mutation tests.'
    }
    $objClaudeVersionMatch = [regex]::Match(
        $strClaudeContent,
        '(?m)^\*\*Version:\*\* (?<Prefix>\d+\.\d+\.)' +
            '(?<Date>\d{8})\.(?<Revision>\d+)$'
    )
    $objClaudeUpdatedMatch = [regex]::Match(
        $strClaudeContent,
        '(?m)^- \*\*Last Updated:\*\* (?<Date>\d{4}-\d{2}-\d{2})$'
    )
    if (-not $objClaudeVersionMatch.Success -or -not $objClaudeUpdatedMatch.Success) {
        throw 'Could not parse CLAUDE metadata for structural mutation tests.'
    }

    $arrMetadataStructureDocuments = @(
        [pscustomobject]@{
            Name = 'AGENTS.md'
            Content = $strAgentsContent
            H1Line = [regex]::Match($strAgentsContent, '(?m)^# .+$').Value
            VersionLine = $objAgentsVersionMatch.Value
            UpdatedLine = $objAgentsUpdatedMatch.Value
        },
        [pscustomobject]@{
            Name = 'CLAUDE.md'
            Content = $strClaudeContent
            H1Line = [regex]::Match($strClaudeContent, '(?m)^# .+$').Value
            VersionLine = $objClaudeVersionMatch.Value
            UpdatedLine = $objClaudeUpdatedMatch.Value
        }
    )
    foreach ($objDocument in $arrMetadataStructureDocuments) {
        if ([string]::IsNullOrEmpty($objDocument.H1Line)) {
            throw "Could not locate the $($objDocument.Name) H1 for structural mutation tests."
        }
        $strCodeFence = '```'
        $strH1Failure = "$($objDocument.Name) must contain at most one document-level H1."
        $strVersionFailure = "$($objDocument.Name) must contain one exact " +
            'document-level Version paragraph immediately after an H1 within the first 30 body lines.'
        $strMetadataHeadingFailure = "$($objDocument.Name) must place one document-level metadata list immediately after " +
            'the early H1 and optional Version, or at body start after an optional leading markdownlint-disable directive; ' +
            'an optional Metadata section must be the first H2 immediately after the early H1 and optional Version.'
        $strUpdatedFailure = "$($objDocument.Name) must contain one exact top-level " +
            'Last Updated list item in the document-level metadata list.'
        $strParentVersionFailure = "The parent of $($objDocument.Name) must contain " +
            'one exact document-level Version paragraph immediately after an H1 within the first 30 body lines.'

        $arrMetadataStructureMutations = @(
            [pscustomobject]@{
                Name = 'duplicate document-level H1'
                Content = $objDocument.Content.Replace(
                    $objDocument.H1Line,
                    "$($objDocument.H1Line)`n`n$($objDocument.H1Line)"
                )
                Failure = $strH1Failure
            },
            [pscustomobject]@{
                Name = 'required Version cannot follow a late H1'
                Content = $objDocument.Content.Replace(
                    $objDocument.H1Line,
                    (("`n" * 30) + $objDocument.H1Line)
                )
                Failure = $strVersionFailure
            },
            [pscustomobject]@{
                Name = 'Version in fenced code'
                Content = $objDocument.Content.Replace(
                    $objDocument.VersionLine,
                    ($strCodeFence + "text`n" + $objDocument.VersionLine +
                        "`n" + $strCodeFence)
                )
                Failure = $strVersionFailure
            },
            [pscustomobject]@{
                Name = 'Version in multiline HTML comment'
                Content = $objDocument.Content.Replace(
                    $objDocument.VersionLine,
                    "<!--`n$($objDocument.VersionLine)`n-->"
                )
                Failure = $strVersionFailure
            },
            [pscustomobject]@{
                Name = 'Version in block quote'
                Content = $objDocument.Content.Replace(
                    $objDocument.VersionLine,
                    "> $($objDocument.VersionLine)"
                )
                Failure = $strVersionFailure
            },
            [pscustomobject]@{
                Name = 'Version in raw HTML block'
                Content = $objDocument.Content.Replace(
                    $objDocument.VersionLine,
                    "<div>`n$($objDocument.VersionLine)`n</div>"
                )
                Failure = $strVersionFailure
            },
            [pscustomobject]@{
                Name = 'intervening paragraph before Version'
                Content = $objDocument.Content.Replace(
                    $objDocument.VersionLine,
                    "Intervening paragraph.`n`n$($objDocument.VersionLine)"
                )
                Failure = $strVersionFailure
            },
            [pscustomobject]@{
                Name = 'duplicate document-level Version'
                Content = $objDocument.Content.Replace(
                    $objDocument.VersionLine,
                    "$($objDocument.VersionLine)`n`n$($objDocument.VersionLine)"
                )
                Failure = $strVersionFailure
            },
            [pscustomobject]@{
                Name = 'malformed document-level Version'
                Content = $objDocument.Content.Replace(
                    $objDocument.VersionLine,
                    '**Version:** malformed'
                )
                Failure = $strVersionFailure
            },
            [pscustomobject]@{
                Name = 'malformed duplicate document-level Version'
                Content = $objDocument.Content.Replace(
                    $objDocument.VersionLine,
                    "$($objDocument.VersionLine)`n`n**Version:** malformed"
                )
                Failure = $strVersionFailure
            },
            [pscustomobject]@{
                Name = 'earlier level-two section before Metadata'
                Content = $objDocument.Content.Replace(
                    '## Metadata',
                    "## Earlier Section`n`nEarlier text.`n`n## Metadata"
                )
                Failure = $strMetadataHeadingFailure
            },
            [pscustomobject]@{
                Name = 'duplicate Metadata section'
                Content = $objDocument.Content.Replace(
                    '## Metadata',
                    "## Metadata`n`n## Metadata"
                )
                Failure = $strMetadataHeadingFailure
            },
            [pscustomobject]@{
                Name = 'Last Updated in fenced code'
                Content = $objDocument.Content.Replace(
                    $objDocument.UpdatedLine,
                    ($strCodeFence + "text`n" + $objDocument.UpdatedLine +
                        "`n" + $strCodeFence)
                )
                Failure = $strUpdatedFailure
            },
            [pscustomobject]@{
                Name = 'Last Updated in multiline HTML comment'
                Content = $objDocument.Content.Replace(
                    $objDocument.UpdatedLine,
                    "<!--`n$($objDocument.UpdatedLine)`n-->"
                )
                Failure = $strUpdatedFailure
            },
            [pscustomobject]@{
                Name = 'Last Updated in block quote'
                Content = $objDocument.Content.Replace(
                    $objDocument.UpdatedLine,
                    "> $($objDocument.UpdatedLine)"
                )
                Failure = $strUpdatedFailure
            },
            [pscustomobject]@{
                Name = 'Last Updated in nested list'
                Content = $objDocument.Content.Replace(
                    $objDocument.UpdatedLine,
                    "- Wrapper`n  $($objDocument.UpdatedLine)"
                )
                Failure = $strUpdatedFailure
            },
            [pscustomobject]@{
                Name = 'Last Updated in raw HTML block'
                Content = $objDocument.Content.Replace(
                    $objDocument.UpdatedLine,
                    "<div>`n$($objDocument.UpdatedLine)`n</div>"
                )
                Failure = $strUpdatedFailure
            },
            [pscustomobject]@{
                Name = 'Last Updated in later section'
                Content = $objDocument.Content.Replace(
                    $objDocument.UpdatedLine,
                    ''
                ).Replace(
                    '## Canonical Instructions',
                    "## Canonical Instructions`n`n$($objDocument.UpdatedLine)"
                )
                Failure = $strUpdatedFailure
            },
            [pscustomobject]@{
                Name = 'duplicate top-level Last Updated'
                Content = $objDocument.Content.Replace(
                    $objDocument.UpdatedLine,
                    "$($objDocument.UpdatedLine)`n$($objDocument.UpdatedLine)"
                )
                Failure = $strUpdatedFailure
            },
            [pscustomobject]@{
                Name = 'malformed top-level Last Updated'
                Content = $objDocument.Content.Replace(
                    $objDocument.UpdatedLine,
                    '- **Last Updated:** someday'
                )
                Failure = $strUpdatedFailure
            },
            [pscustomobject]@{
                Name = 'malformed duplicate top-level Last Updated'
                Content = $objDocument.Content.Replace(
                    $objDocument.UpdatedLine,
                    "$($objDocument.UpdatedLine)`n- **Last Updated:** someday"
                )
                Failure = $strUpdatedFailure
            }
        )

        foreach ($objMutation in $arrMetadataStructureMutations) {
            Write-Verbose (
                "Testing metadata structure mutation: $($objDocument.Name) " +
                $objMutation.Name
            )
            $hashtableMutation = @{
                Name = "$($objDocument.Name) $($objMutation.Name)"
                AgentsContent = if ($objDocument.Name -ceq 'AGENTS.md') {
                    $objMutation.Content
                } else {
                    $strAgentsContent
                }
                ClaudeContent = if ($objDocument.Name -ceq 'CLAUDE.md') {
                    $objMutation.Content
                } else {
                    $strClaudeContent
                }
                CodexConfigContent = $strCodexConfigContent
                Failure = $objMutation.Failure
            }
            Assert-Failure @hashtableMutation
        }

        $strParentMutation = $objDocument.Content.Replace(
            $objDocument.VersionLine,
            ($strCodeFence + "text`n" + $objDocument.VersionLine +
                "`n" + $strCodeFence)
        )
        $hashtableParentMutation = @{
            Name = "$($objDocument.Name) parent Version in fenced code"
            AgentsContent = $strAgentsContent
            ClaudeContent = $strClaudeContent
            CodexConfigContent = $strCodexConfigContent
            Failure = $strParentVersionFailure
        }
        if ($objDocument.Name -ceq 'AGENTS.md') {
            $hashtableParentMutation.ParentAgentsContent = $strParentMutation
        } else {
            $hashtableParentMutation.ParentClaudeContent = $strParentMutation
        }
        Write-Verbose (
            "Testing metadata structure mutation: $($objDocument.Name) parent " +
            'Version in fenced code'
        )
        Assert-Failure @hashtableParentMutation

        $strParentUpdatedMutation = $objDocument.Content.Replace(
            $objDocument.UpdatedLine,
            "<!--`n$($objDocument.UpdatedLine)`n-->"
        )
        $hashtableParentUpdatedMutation = @{
            Name = "$($objDocument.Name) parent Last Updated in HTML comment"
            AgentsContent = $strAgentsContent
            ClaudeContent = $strClaudeContent
            CodexConfigContent = $strCodexConfigContent
            Failure = "The parent of $strUpdatedFailure"
        }
        if ($objDocument.Name -ceq 'AGENTS.md') {
            $hashtableParentUpdatedMutation.ParentAgentsContent = $strParentUpdatedMutation
        } else {
            $hashtableParentUpdatedMutation.ParentClaudeContent = $strParentUpdatedMutation
        }
        Write-Verbose (
            "Testing metadata structure mutation: $($objDocument.Name) parent " +
            'Last Updated in HTML comment'
        )
        Assert-Failure @hashtableParentUpdatedMutation
    }

    # Reserve bytes for expanding semantic fixtures without shortening policy text.
    # Real documents and explicit byte-boundary mutations retain their exact input.
    $strAgentsFixtureScopePattern = '(?m)^- \*\*Scope:\*\* [^\r\n]+$'
    if ([regex]::Matches($strAgentsContent, $strAgentsFixtureScopePattern).Count -ne 1) {
        throw 'Expected one AGENTS Scope value for semantic fixture construction.'
    }
    $strAgentsSemanticFixture = [regex]::Replace(
        $strAgentsContent,
        $strAgentsFixtureScopePattern,
        '- **Scope:** Agent-instruction mutation fixtures.'
    )
    Assert-FixtureAccepted -AgentsContent $strAgentsSemanticFixture

    $strDateFixtureVersionLine = '**Version:** 1.0.20240301.3'
    $strDateFixtureUpdatedLine = '- **Last Updated:** 2024-03-01'
    $strAgentsDateFixture = [regex]::Replace(
        $strAgentsContent,
        $strAgentsFixtureScopePattern,
        '- **Scope:** A'
    ).Replace(
        $objAgentsVersionMatch.Value,
        $strDateFixtureVersionLine,
        [StringComparison]::Ordinal
    ).Replace(
        $objAgentsUpdatedMatch.Value,
        $strDateFixtureUpdatedLine,
        [StringComparison]::Ordinal
    )
    $arrInvalidCurrentDateFixtures = @(
        [pscustomobject]@{
            Name = 'impossible metadata month'
            VersionDate = '99999999'
            UpdatedDate = '9999-99-99'
        },
        [pscustomobject]@{
            Name = 'impossible metadata day'
            VersionDate = '20260230'
            UpdatedDate = '2026-02-30'
        },
        [pscustomobject]@{
            Name = 'non-leap metadata day'
            VersionDate = '20250229'
            UpdatedDate = '2025-02-29'
        }
    )
    foreach ($objDateFixture in $arrInvalidCurrentDateFixtures) {
        $strInvalidDateContent = $strAgentsDateFixture.Replace(
            $strDateFixtureVersionLine,
            '**Version:** 1.0.' + $objDateFixture.VersionDate + '.3'
        ).Replace(
            $strDateFixtureUpdatedLine,
            '- **Last Updated:** ' + $objDateFixture.UpdatedDate
        )
        Assert-Failure `
            -AgentsContent $strInvalidDateContent `
            -ParentAgentsContent $strAgentsDateFixture `
            -Failure (
                'AGENTS.md Version and Last Updated must contain one real matching calendar date.'
            )
    }

    $strFutureMetadataContent = $strAgentsDateFixture.Replace(
        $strDateFixtureVersionLine,
        '**Version:** 1.0.20991231.3'
    ).Replace(
        $strDateFixtureUpdatedLine,
        '- **Last Updated:** 2099-12-31'
    ) + [Environment]::NewLine + 'Future metadata fixture.'
    Assert-Failure `
        -AgentsContent $strFutureMetadataContent `
        -ParentAgentsContent $strAgentsDateFixture `
        -Failure (
            'AGENTS.md Last Updated 2099-12-31 must not be later than trusted UTC date'
        )
    Assert-Failure `
        -AgentsContent $strAgentsDateFixture `
        -ParentAgentsContent $strFutureMetadataContent `
        -Failure (
            'The parent of AGENTS.md Last Updated 2099-12-31 must not be later than trusted UTC date'
        )

    $strValidLeapDateContent = $strAgentsDateFixture.Replace(
        $strDateFixtureVersionLine,
        '**Version:** 1.0.20240229.0'
    ).Replace(
        $strDateFixtureUpdatedLine,
        '- **Last Updated:** 2024-02-29'
    )
    $strValidLeapDateParent = $strAgentsDateFixture.Replace(
        $strDateFixtureVersionLine,
        '**Version:** 1.0.20000101.7'
    ).Replace(
        $strDateFixtureUpdatedLine,
        '- **Last Updated:** 2000-01-01'
    )
    Assert-FixtureAccepted `
        -AgentsContent $strValidLeapDateContent `
        -ParentAgentsContent $strValidLeapDateParent

    $strInvalidDateParent = $strAgentsDateFixture.Replace(
        $strDateFixtureVersionLine,
        '**Version:** 1.0.99999999.3'
    ).Replace(
        $strDateFixtureUpdatedLine,
        '- **Last Updated:** 9999-99-99'
    )
    Assert-Failure `
        -AgentsContent $strAgentsDateFixture `
        -ParentAgentsContent $strInvalidDateParent `
        -Failure 'The parent of AGENTS.md must contain one real matching calendar date.'

    $strRenderedAgentsMutation = $strAgentsDateFixture.Replace(
        '- **Scope:** A', '- **Scope:** B', [StringComparison]::Ordinal)
    Assert-Failure `
        -AgentsContent $strRenderedAgentsMutation `
        -ParentAgentsContent $strAgentsDateFixture `
        -AgentsExpectedUtcDate '9999-99-99' `
        -Failure 'The expected UTC date for AGENTS.md is unavailable or invalid.'

    Assert-Failure `
        -AgentsContent $strRenderedAgentsMutation `
        -ParentAgentsContent $strAgentsDateFixture `
        -AgentsExpectedUtcDate '2024-03-01' `
        -Failure ("AGENTS.md Version revision must be exactly " +
            '4 after a published change with an ' +
            'unchanged published-baseline major, minor, and date tuple.')

    $strHigherRevisionParent = $strAgentsDateFixture.Replace(
        $strDateFixtureVersionLine,
        '**Version:** 1.0.20240301.4'
    )
    Assert-Failure `
        -AgentsContent $strRenderedAgentsMutation `
        -ParentAgentsContent $strHigherRevisionParent `
        -AgentsExpectedUtcDate '2024-03-01' `
        -Failure ("AGENTS.md Version revision must not decrease from " +
            '4 to 3.')

    Assert-Failure `
        -AgentsContent $strAgentsDateFixture `
        -ParentAgentsContent $strHigherRevisionParent `
        -AgentsExpectedUtcDate '2024-03-01' `
        -Failure ("AGENTS.md Version revision must not decrease from " +
            '4 to 3.')

    Assert-FixtureAccepted -ParentAgentsContent $strAgentsContent

    $strMaximumRevisionContent = @(
        '# Maximum revision fixture'
        ''
        ('**Version:** 1.0.20240301.' + [int64]::MaxValue)
        ''
        '## Metadata'
        ''
        '- **Status:** Active'
        '- **Owner:** Fixture Maintainers'
        '- **Last Updated:** 2024-03-01'
        '- **Scope:** Maximum revision.'
    ) -join [char]10
    $arrMaximumRevisionFailures = @(Get-PublishedEndpointMetadataFailure `
        -Name 'maximum-revision-fixture.md' -CurrentContent $strMaximumRevisionContent `
        -ParentContent $strMaximumRevisionContent -ExpectedUtcDate '' -IsNewDocumentTransition $false)
    if ($arrMaximumRevisionFailures.Count -ne 0) {
        throw ('An unchanged maximum revision failed: ' + ($arrMaximumRevisionFailures -join '; '))
    }

    $strSameDayRevisionJump = $strRenderedAgentsMutation.Replace(
        $strDateFixtureVersionLine,
        '**Version:** 1.0.20240301.5'
    )
    Assert-Failure `
        -AgentsContent $strSameDayRevisionJump `
        -ParentAgentsContent $strAgentsDateFixture `
        -AgentsExpectedUtcDate '2024-03-01' `
        -Failure ("AGENTS.md Version revision must be exactly " +
            '4 after a published change with an ' +
            'unchanged published-baseline major, minor, and date tuple.')

    Assert-Failure `
        -AgentsContent $strRenderedAgentsMutation `
        -ParentAgentsContent $strAgentsDateFixture `
        -AgentsExpectedUtcDate '2099-01-01' `
        -Failure 'AGENTS.md Last Updated must be 2099-01-01 after a rendered-content change.' -ExactDiagnostic

    $strPreviousDateParent = $strAgentsDateFixture.Replace(
        $strDateFixtureVersionLine,
        '**Version:** 1.0.20000101.7'
    ).Replace(
        $strDateFixtureUpdatedLine,
        '- **Last Updated:** 2000-01-01'
    )
    Assert-Failure `
        -AgentsContent $strRenderedAgentsMutation `
        -ParentAgentsContent $strPreviousDateParent `
        -AgentsExpectedUtcDate '2024-03-01' `
        -Failure ('AGENTS.md Version revision must be exactly 0 when a published-baseline ' +
            'major, minor, or date segment changes.') -ExactDiagnostic

    $strNewDayReset = $strRenderedAgentsMutation.Replace(
        $strDateFixtureVersionLine,
        '**Version:** 1.0.20240301.0'
    )
    Assert-FixtureAccepted `
        -AgentsContent $strNewDayReset `
        -ParentAgentsContent $strPreviousDateParent `
        -AgentsExpectedUtcDate '2024-03-01'

    $strMetadataForwardParent = $strAgentsDateFixture.Replace(
        $strDateFixtureVersionLine,
        '**Version:** 1.0.20000101.0'
    ).Replace(
        $strDateFixtureUpdatedLine,
        '- **Last Updated:** 2000-01-01'
    )
    Assert-FixtureAccepted `
        -AgentsContent $strAgentsDateFixture.Replace($strDateFixtureVersionLine, '**Version:** 1.0.20240301.0') `
        -ParentAgentsContent $strMetadataForwardParent

    $strRegressedDateContent = $strRenderedAgentsMutation.Replace(
        $strDateFixtureVersionLine,
        '**Version:** 1.0.20000101.0'
    ).Replace(
        $strDateFixtureUpdatedLine,
        '- **Last Updated:** 2000-01-01'
    )
    Assert-Failure `
        -AgentsContent $strRegressedDateContent `
        -ParentAgentsContent $strAgentsDateFixture `
        -AgentsExpectedUtcDate '2000-01-01' `
        -Failure ("AGENTS.md Version date must not move backward from " +
            '20240301 to 20000101.')

    $strMetadataOnlyRegressedDate = $strAgentsDateFixture.Replace(
        $strDateFixtureVersionLine,
        '**Version:** 1.0.20000101.0'
    ).Replace(
        $strDateFixtureUpdatedLine,
        '- **Last Updated:** 2000-01-01'
    )
    Assert-Failure `
        -AgentsContent $strMetadataOnlyRegressedDate `
        -ParentAgentsContent $strAgentsDateFixture `
        -AgentsExpectedUtcDate '2024-03-01' `
        -Failure ("AGENTS.md Version date must not move backward from " +
            '20240301 to 20000101.')

    # Published endpoint regressions deliberately ignore intermediate topic commits.
    $strEndpointBaseline = @(
        '# Endpoint fixture'
        '**Version:** 1.0.20260830.0'
        '## Metadata'
        '- **Status:** Active'
        '- **Owner:** Repository Maintainers'
        '- **Last Updated:** 2026-08-30'
        '- **Scope:** Endpoint metadata regression.'
        '## Content'
        'Published baseline.'
    ) -join "`n"
    $strEndpointFinal = @(
        '# Endpoint fixture'
        '**Version:** 1.0.20260831.0'
        '## Metadata'
        '- **Status:** Active'
        '- **Owner:** Repository Maintainers'
        '- **Last Updated:** 2026-08-31'
        '- **Scope:** Endpoint metadata regression.'
        '## Content'
        'Corrected published final state.'
    ) -join "`n"
    $strInvalidIntermediate = $strEndpointBaseline.Replace(
        'Published baseline.',
        'Intermediate rendered change without metadata advancement.'
    )
    if ([string]::Equals($strInvalidIntermediate, $strEndpointBaseline, [StringComparison]::Ordinal)) {
        throw 'The deterministic intermediate fixture changed zero bytes.'
    }
    $arrPublishedFinalFailures = @(Get-PublishedEndpointMetadataFailure `
        -Name 'endpoint-fixture.md' -CurrentContent $strEndpointFinal `
        -ParentContent $strEndpointBaseline -ExpectedUtcDate '2026-08-31' `
        -IsNewDocumentTransition $false)
    if ($arrPublishedFinalFailures.Count -ne 0) {
        throw ('A corrected multi-commit published final state failed: ' +
            ($arrPublishedFinalFailures -join '; '))
    }
    $hashtableChangedEndpointFixture = @{
        Name = 'endpoint-fixture.md'
        CurrentContent = $strEndpointFinal
        ParentContent = $strEndpointBaseline
        IsNewDocumentTransition = $false
    }
    $strMissingEndpointDateDiagnostic = 'The expected UTC date for endpoint-fixture.md is unavailable or invalid.'
    $arrOmittedDateFailures = @(Get-PublishedEndpointMetadataFailure @hashtableChangedEndpointFixture)
    $arrEmptyDateFailures = @(Get-PublishedEndpointMetadataFailure @hashtableChangedEndpointFixture -ExpectedUtcDate '')
    $arrHyphenDateFailures = @(Get-PublishedEndpointMetadataFailure @hashtableChangedEndpointFixture -ExpectedUtcDate '-')
    $arrHyphenCreationFailures = @(Get-PublishedEndpointMetadataFailure -Name 'endpoint-fixture.md' `
            -CurrentContent $strEndpointFinal -ParentContent $null -ExpectedUtcDate '-' -IsNewDocumentTransition $true)
    $arrUnrequiredDateFailures = @(Get-PublishedEndpointMetadataFailure @hashtableChangedEndpointFixture `
            -RequireExpectedUtcDateForRenderedChange $false)
    if ($arrOmittedDateFailures.Count -ne 1 -or $arrEmptyDateFailures.Count -ne 1 -or
        $arrHyphenDateFailures.Count -ne 1 -or $arrHyphenCreationFailures.Count -ne 1 -or
        $arrUnrequiredDateFailures.Count -ne 0 -or
        -not [string]::Equals($arrOmittedDateFailures[0], $strMissingEndpointDateDiagnostic,
            [StringComparison]::Ordinal) -or
        -not [string]::Equals($arrEmptyDateFailures[0], $strMissingEndpointDateDiagnostic,
            [StringComparison]::Ordinal) -or
        -not [string]::Equals($arrHyphenDateFailures[0], $strMissingEndpointDateDiagnostic,
            [StringComparison]::Ordinal) -or
        -not [string]::Equals($arrHyphenCreationFailures[0], $strMissingEndpointDateDiagnostic,
            [StringComparison]::Ordinal)) {
        throw 'Changed versioned metadata did not diagnose a missing required endpoint date.'
    }
    $arrAbsentParentFailures = @(Get-PublishedEndpointMetadataFailure `
        -Name 'endpoint-fixture.md' -CurrentContent $strEndpointFinal `
        -ParentContent $null -ExpectedUtcDate '' -IsNewDocumentTransition $false)
    if ($arrAbsentParentFailures.Count -ne 0) {
        throw 'An absent published parent was confused with empty existing content.'
    }
    $arrEmptyParentFailures = @(Get-PublishedEndpointMetadataFailure `
        -Name 'endpoint-fixture.md' -CurrentContent $strEndpointFinal `
        -ParentContent '' -ExpectedUtcDate '' -IsNewDocumentTransition $false)
    if (-not (Test-OrdinalStringArrayMembership `
            -Value $arrEmptyParentFailures `
            -Candidate 'endpoint-fixture.md parent content must not be empty when a published baseline entry exists.')) {
        throw 'An empty existing published parent was treated as absent.'
    }
    $arrAbsentEndpointLastUpdatedFailures = @(Get-PublishedEndpointLastUpdatedFailure `
        -Name 'endpoint-fixture.md' -CurrentContent $strEndpointFinal `
        -BaseContent $null -TrustedEventUtcDate '' `
        -RequireCurrentMaximumDateForRenderedChange $false)
    if ($arrAbsentEndpointLastUpdatedFailures.Count -ne 0) {
        throw 'An absent optional parent was rejected by endpoint Last Updated validation.'
    }
    $arrEmptyEndpointLastUpdatedFailures = @(Get-PublishedEndpointLastUpdatedFailure `
        -Name 'endpoint-fixture.md' -CurrentContent $strEndpointFinal `
        -BaseContent '' -TrustedEventUtcDate '' `
        -RequireCurrentMaximumDateForRenderedChange $false)
    if (-not (Test-OrdinalStringArrayMembership `
            -Value $arrEmptyEndpointLastUpdatedFailures `
            -Candidate 'endpoint-fixture.md parent content must not be empty when a published baseline entry exists.')) {
        throw 'An empty published parent was treated as absent by endpoint Last Updated validation.'
    }
    $strHigherRevisionPublishedFinal = $strEndpointFinal.Replace(
        '**Version:** 1.0.20260831.0', '**Version:** 1.0.20260831.2')
    $arrHigherRevisionPublishedFinalFailures = @(Get-PublishedEndpointMetadataFailure `
        -Name 'endpoint-fixture.md' -CurrentContent $strHigherRevisionPublishedFinal `
        -ParentContent $strEndpointBaseline -ExpectedUtcDate '2026-08-31' `
        -IsNewDocumentTransition $false)
    if (-not (Test-OrdinalStringArrayMembership `
            -Value $arrHigherRevisionPublishedFinalFailures `
            -Candidate ('endpoint-fixture.md Version revision must be exactly 0 when a ' +
                'published-baseline major, minor, or date segment changes.'))) {
        throw 'A nonzero revision after a higher-order change did not fail closed.'
    }
    $strSameTupleFinal = $strEndpointBaseline.Replace(
        '**Version:** 1.0.20260830.0', '**Version:** 1.0.20260830.1'
    ).Replace('Published baseline.', 'Published final on the same tuple.')
    if (@(Get-PublishedEndpointMetadataFailure -Name 'endpoint-fixture.md' `
            -CurrentContent $strSameTupleFinal -ParentContent $strEndpointBaseline `
            -ExpectedUtcDate '2026-08-30' -IsNewDocumentTransition $false).Count -ne 0) {
        throw 'An exact published-baseline revision increment did not pass.'
    }
    $strSkippedRevisionFinal = $strSameTupleFinal.Replace(
        '**Version:** 1.0.20260830.1', '**Version:** 1.0.20260830.2')
    if (-not (Test-OrdinalStringArrayMembership `
        -Value @(Get-PublishedEndpointMetadataFailure -Name 'endpoint-fixture.md' `
            -CurrentContent $strSkippedRevisionFinal `
            -ParentContent $strEndpointBaseline -ExpectedUtcDate '2026-08-30' `
            -IsNewDocumentTransition $false) `
        -Candidate ('endpoint-fixture.md Version revision must be exactly 1 after a ' +
            'published change with an unchanged published-baseline major, ' +
            'minor, and date tuple.'))) {
        throw 'A skipped same-tuple published final revision did not fail closed.'
    }
    foreach ($strLifecycleStatus in @(
            'Draft', 'Proposed', 'Active', 'Accepted', 'Superseded', 'Deprecated'
        )) {
        $strLifecycleFixture = $strEndpointFinal.Replace(
            '- **Status:** Active', "- **Status:** $strLifecycleStatus")
        if ($null -ne (Get-DocumentMetadataContext `
                -Content $strLifecycleFixture).Failure) {
            throw "A generic Tier 1 lifecycle status was rejected: $strLifecycleStatus"
        }
    }
    if (@(Read-GitPublishedEndpointChangedPath `
            -RepositoryRootPath $strRepositoryRootPath `
            -BaselineRevision $strCheckedOutRevision `
            -FinalRevision $strCheckedOutRevision `
            -MaximumBytes $intGitPathListMaximumBytes).Count -ne 0) {
        throw 'Identical published endpoint trees reported changed paths.'
    }
    $strMetadataNormalizationBase = @(
        '**Version:** 1.0.20260819.3'
        '- **Last Updated:** 2026-08-19'
        'Body'
    ) -join "`n"
    $strMetadataMechanicalMutation = @(
        '**Version:** 1.0.20260819.4'
        '- **Last Updated:** 2026-08-19'
        'Body '
        ''
    ) -join "`r`n"
    $objMetadataNormalizationContext = [pscustomobject]@{
        VersionLineIndex = 0
        UpdatedLineIndex = 1
    }
    $strNormalizedMetadataBase = ConvertTo-MetadataComparisonText -Content $strMetadataNormalizationBase `
        -MetadataContext $objMetadataNormalizationContext
    $strNormalizedMutation = ConvertTo-MetadataComparisonText -Content $strMetadataMechanicalMutation `
        -MetadataContext $objMetadataNormalizationContext
    if (-not [string]::Equals(
            $strNormalizedMetadataBase, $strNormalizedMutation, [StringComparison]::Ordinal
        )) {
        throw 'Metadata normalization did not exempt mechanical line-ending, EOF, and trailing-space changes.'
    }
    $strMetadataHardBreakMutation = $strMetadataNormalizationBase.Replace('Body', 'Body  ')
    $strNormalizedMutation = ConvertTo-MetadataComparisonText -Content $strMetadataHardBreakMutation `
        -MetadataContext $objMetadataNormalizationContext
    if ([string]::Equals(
            $strNormalizedMetadataBase, $strNormalizedMutation, [StringComparison]::Ordinal
        )) {
        throw 'Metadata normalization incorrectly exempted a Markdown hard-line-break change.'
    }
    $strMetadataExampleBase = @(
        $strMetadataNormalizationBase
        '```markdown'
        '**Version:** 9.9.20260101.1'
        '- **Last Updated:** 2026-01-01'
        '```'
    ) -join "`n"
    $strNormalizedExampleBase = ConvertTo-MetadataComparisonText -Content $strMetadataExampleBase `
        -MetadataContext $objMetadataNormalizationContext
    foreach ($strMetadataExampleMutation in @(
            $strMetadataExampleBase.Replace('9.9.20260101.1', '9.9.20260101.2'),
            $strMetadataExampleBase.Replace('2026-01-01', '2026-01-02')
        )) {
        $strNormalizedMutation = ConvertTo-MetadataComparisonText -Content $strMetadataExampleMutation `
            -MetadataContext $objMetadataNormalizationContext
        if ([string]::Equals(
                $strNormalizedExampleBase, $strNormalizedMutation, [StringComparison]::Ordinal
            )) {
            throw 'Metadata normalization incorrectly exempted a fenced metadata example change.'
        }
    }

    $strAgentsStandingParagraph = [regex]::Match(
        $strAgentsContent,
        '(?m)^[^\S\r\n]+\*\*Standing placement authorization\.\*\*.*$'
    ).Value
    if ([string]::IsNullOrEmpty($strAgentsStandingParagraph)) {
        throw 'Could not locate the AGENTS standing-placement paragraph for mutation tests.'
    }

    $strAgentsPlacementHeading = '## PR Review Workflow (Codex-adapted)'
    $strRawHtmlAgentsPlacementHeading = '<div>' + [Environment]::NewLine +
        $strAgentsPlacementHeading + [Environment]::NewLine + '</div>'
    Assert-Failure `
        -AgentsContent $strAgentsContent.Replace(
            $strAgentsPlacementHeading,
            $strRawHtmlAgentsPlacementHeading
        ) `
        -Failure 'AGENTS.md must contain the standing direct-placement authorization exactly once.'

    $strClaudeLoopHeading = '## Automated Review Loop'
    $strRawHtmlClaudeLoopHeading = '<div>' + [Environment]::NewLine +
        $strClaudeLoopHeading + [Environment]::NewLine + '</div>'
    Assert-Failure `
        -ClaudeContent $strClaudeContent.Replace(
            $strClaudeLoopHeading,
            $strRawHtmlClaudeLoopHeading
        ) `
        -Failure 'CLAUDE.md must contain the standing direct-placement authorization exactly once.'

    $strRawHtmlBoundaryFixture = $strAgentsPlacementHeading +
        [Environment]::NewLine + [Environment]::NewLine + '<div>' +
        [Environment]::NewLine + '## Raw HTML Impostor Boundary' +
        [Environment]::NewLine + '</div>'
    Assert-FixtureAccepted `
        -AgentsContent $strAgentsSemanticFixture.Replace(
            $strAgentsPlacementHeading,
            $strRawHtmlBoundaryFixture
        ) `
        -CodexConfigContent $strCodexConfigContent

    Assert-Failure `
        -AgentsContent ($strAgentsContent + [Environment]::NewLine +
            $strAgentsPlacementHeading) `
        -Failure 'AGENTS.md must contain the standing direct-placement authorization exactly once.'

    $strContraryPlacementRule =
        'The agent must request a new owner approval before each direct PR-head push.'

    $strClaudeStandingParagraph = [regex]::Match(
        $strClaudeContent,
        '(?m)^[^\S\r\n]+\*\*Standing placement authorization\.\*\*.*$'
    ).Value
    if ([string]::IsNullOrEmpty($strClaudeStandingParagraph)) {
        throw 'Could not locate the CLAUDE standing-placement paragraph for mutation tests.'
    }

    $arrDeletionVariants = @(
        [pscustomobject]@{
            Name = 'Markdown strikethrough'
            Prefix = '~~'
            Suffix = '~~'
        },
        [pscustomobject]@{
            Name = 'nested Markdown strikethrough'
            Prefix = '~~**'
            Suffix = '**~~'
        },
        [pscustomobject]@{
            Name = 'raw HTML s'
            Prefix = '<s>'
            Suffix = '</s>'
        },
        [pscustomobject]@{
            Name = 'raw HTML del with attributes'
            Prefix = '<DEL data-reason="withdrawn">'
            Suffix = '</DEL>'
        },
        [pscustomobject]@{
            Name = 'raw HTML strike'
            Prefix = '<strike>'
            Suffix = '</strike>'
        }
    )
    $arrStandingDocuments = @(
        [pscustomobject]@{
            Name = 'AGENTS'
            Content = $strAgentsContent
            Paragraph = $strAgentsStandingParagraph
            Failure = 'AGENTS.md must contain the standing direct-placement authorization exactly once.'
        },
        [pscustomobject]@{
            Name = 'CLAUDE'
            Content = $strClaudeContent
            Paragraph = $strClaudeStandingParagraph
            Failure = 'CLAUDE.md must contain the standing direct-placement authorization exactly once.'
        }
    )
    foreach ($objDeletionVariant in $arrDeletionVariants) {
        $strDeletedAuthorization = $objDeletionVariant.Prefix +
            $script:strStandingPlacementAuthorization + $objDeletionVariant.Suffix
        foreach ($objStandingDocument in $arrStandingDocuments) {
            $strDeletedParagraph = $objStandingDocument.Paragraph.Replace(
                $script:strStandingPlacementAuthorization,
                $strDeletedAuthorization
            )
            $strDeletedContent = $objStandingDocument.Content.Replace(
                $objStandingDocument.Paragraph,
                $strDeletedParagraph + [Environment]::NewLine +
                    [Environment]::NewLine + '      ' + $strContraryPlacementRule
            )
            if ($objStandingDocument.Name -ceq 'AGENTS') {
                Assert-Failure `
                    -AgentsContent $strDeletedContent `
                    -Failure $objStandingDocument.Failure
            } else {
                Assert-Failure `
                    -ClaudeContent $strDeletedContent `
                    -Failure $objStandingDocument.Failure
            }
        }
    }

    $arrInlineHtmlContainerVariants = @(
        [pscustomobject]@{
            Name = 'hidden inline HTML span'
            Prefix = '<span hidden>'
            Suffix = '</span>'
        },
        [pscustomobject]@{
            Name = 'styled hidden inline HTML span'
            Prefix = '<span style="display: none">'
            Suffix = '</span>'
        },
        [pscustomobject]@{
            Name = 'visible inline HTML span'
            Prefix = '<span>'
            Suffix = '</span>'
        },
        [pscustomobject]@{
            Name = 'uppercase hidden inline HTML span'
            Prefix = '<SPAN HIDDEN>'
            Suffix = '</SPAN>'
        },
        [pscustomobject]@{
            Name = 'nested hidden inline HTML containers'
            Prefix = '<span hidden><em>'
            Suffix = '</em></span>'
        },
        [pscustomobject]@{
            Name = 'slash-suffixed hidden non-void HTML span'
            Prefix = '<span hidden />'
            Suffix = '</span>'
        }
    )
    foreach ($objHtmlVariant in $arrInlineHtmlContainerVariants) {
        $strHtmlWrappedAuthorization = $objHtmlVariant.Prefix +
            $script:strStandingPlacementAuthorization + $objHtmlVariant.Suffix
        foreach ($objStandingDocument in $arrStandingDocuments) {
            $strHtmlWrappedParagraph = $objStandingDocument.Paragraph.Replace(
                $script:strStandingPlacementAuthorization,
                $strHtmlWrappedAuthorization
            )
            $strHtmlWrappedContent = $objStandingDocument.Content.Replace(
                $objStandingDocument.Paragraph,
                $strHtmlWrappedParagraph + [Environment]::NewLine +
                    [Environment]::NewLine + '      ' + $strContraryPlacementRule
            )
            if ($objStandingDocument.Name -ceq 'AGENTS') {
                Assert-Failure `
                    -AgentsContent $strHtmlWrappedContent `
                    -Failure $objStandingDocument.Failure
            } else {
                Assert-Failure `
                    -ClaudeContent $strHtmlWrappedContent `
                    -Failure $objStandingDocument.Failure
            }
        }
    }

    $objVisibleEmphasisContext = Get-OperativeMarkdownContext `
        -Content 'Visible **operative** prose.'
    if (-not $objVisibleEmphasisContext.ProseText.Contains(
            'Visible operative prose.',
            [StringComparison]::Ordinal
        )) {
        throw 'Operative Markdown filtering removed ordinary emphasized prose.'
    }

    $strLinkFence = [string]::new([char]96, 3)
    $strDecisionLinkFixture = @(
        '[Guide](../../STYLE_GUIDE.md)',
        '[Rationale][rationale]',
        '',
        '[rationale]: ../../STYLE_GUIDE_RATIONALE.md',
        '',
        '~~[Deleted](../../STYLE_GUIDE.md)~~',
        '<span>[HTML](../../STYLE_GUIDE.md)</span>',
        '<!-- [Comment](../../STYLE_GUIDE.md) -->',
        $strLinkFence,
        '[Fence](../../STYLE_GUIDE.md)',
        $strLinkFence
    ) -join "`n"
    $objDecisionLinkContext = Get-OperativeMarkdownContext `
        -Content $strDecisionLinkFixture
    $arrDecisionLinkFixtureActual = [string[]]@(
        $objDecisionLinkContext.ProseBlocks.Links
    )
    $arrDecisionLinkFixtureExpected = [string[]]@(
        '../../STYLE_GUIDE.md',
        '../../STYLE_GUIDE_RATIONALE.md'
    )
    if ($arrDecisionLinkFixtureActual.Count -ne 2 -or
        -not [string]::Equals($arrDecisionLinkFixtureActual[0], $arrDecisionLinkFixtureExpected[0],
            [StringComparison]::Ordinal) -or
        -not [string]::Equals($arrDecisionLinkFixtureActual[1], $arrDecisionLinkFixtureExpected[1],
            [StringComparison]::Ordinal)) {
        throw 'Operative Markdown link parsing accepted hidden or rejected visible links.'
    }

    $objVoidHtmlContext = Get-OperativeMarkdownContext `
        -Content 'Visible<br> operative prose.'
    if (-not $objVoidHtmlContext.ProseText.Contains(
            'Visible operative prose.',
            [StringComparison]::Ordinal
        )) {
        throw 'Operative Markdown filtering removed prose adjacent to an HTML void element.'
    }

    $boolUnbalancedDeletionRejected = $false
    try {
        [void](Get-OperativeMarkdownContext -ErrorAction Stop -Content 'Visible </del> text.')
    } catch {
        $boolUnbalancedDeletionRejected = $_.Exception.Message.Contains(
            'locked Markdown parser rejected',
            [StringComparison]::OrdinalIgnoreCase
        )
    }
    if (-not $boolUnbalancedDeletionRejected) {
        throw 'Unbalanced inline deletion markup did not fail closed.'
    }

    $boolUnbalancedHtmlRejected = $false
    try {
        [void](Get-OperativeMarkdownContext -ErrorAction Stop -Content 'Visible </span> text.')
    } catch {
        $boolUnbalancedHtmlRejected = $_.Exception.Message.Contains(
            'locked Markdown parser rejected',
            [StringComparison]::OrdinalIgnoreCase
        )
    }
    if (-not $boolUnbalancedHtmlRejected) {
        throw 'Unbalanced inline HTML markup did not fail closed.'
    }

    Assert-Failure `
        -AgentsContent $strAgentsContent.Replace(
            $strAgentsStandingParagraph,
            '<!--' + [Environment]::NewLine +
                $strAgentsStandingParagraph + [Environment]::NewLine +
                '-->' + [Environment]::NewLine + $strContraryPlacementRule
        ) `
        -Failure 'AGENTS.md must contain the standing direct-placement authorization exactly once.'

    $strInlineCodeMutation = $strAgentsStandingParagraph.Replace(
        $strAgentsStandingParagraph.TrimStart(),
        [string][char]96 + $strAgentsStandingParagraph.TrimStart() + [string][char]96
    )
    Assert-Failure `
        -AgentsContent $strAgentsContent.Replace(
            $strAgentsStandingParagraph,
            $strInlineCodeMutation + [Environment]::NewLine +
                [Environment]::NewLine + '      ' + $strContraryPlacementRule
        ) `
        -Failure 'AGENTS.md must contain the standing direct-placement authorization exactly once.'

    $strTechnicalInlineFixture = 'Use `reviewThreads` to enumerate review threads.'
    $objTechnicalInlineContext = Get-OperativeMarkdownContext `
        -Content $strTechnicalInlineFixture
    if (@(
            $objTechnicalInlineContext.ProseBlocks.Code |
                Where-Object {
                    [string]::Equals($_, 'reviewThreads', [StringComparison]::Ordinal)
                }
        ).Count -ne 1 -or
        $objTechnicalInlineContext.ProseText.Contains(
            'reviewThreads',
            [StringComparison]::Ordinal
        )) {
        throw 'Inline Markdown parsing did not separate technical code from policy prose.'
    }

    $strMarkdownFence = [string]::new([char] 96, 3)
    $arrTechnicalCodeSpanContracts = @(
        [pscustomobject]@{
            Name = 'AGENTS'
            Content = $strAgentsContent
            Literals = $script:arrAgentsTechnicalCodeSpans
        },
        [pscustomobject]@{
            Name = 'CLAUDE'
            Content = $strClaudeContent
            Literals = $script:arrClaudeTechnicalCodeSpans
        }
    )
    foreach ($objContract in $arrTechnicalCodeSpanContracts) {
        foreach ($strLiteral in $objContract.Literals) {
            $strCodeSpan = [string][char]96 + $strLiteral + [string][char]96
            $strRemovedContent = $objContract.Content.Replace(
                $strCodeSpan,
                'removed technical marker'
            )
            $arrConcealmentMutations = @(
                [pscustomobject]@{
                    Name = 'raw block HTML'
                    Payload = '<div hidden>' + [Environment]::NewLine +
                        $strCodeSpan + [Environment]::NewLine + '</div>'
                },
                [pscustomobject]@{
                    Name = 'inline HTML'
                    Payload = '<span hidden>' + $strCodeSpan + '</span>'
                },
                [pscustomobject]@{
                    Name = 'HTML comment'
                    Payload = '<!-- ' + $strCodeSpan + ' -->'
                },
                [pscustomobject]@{
                    Name = 'deleted text'
                    Payload = '~~' + $strCodeSpan + '~~'
                },
                [pscustomobject]@{
                    Name = 'fenced code'
                    Payload = $strMarkdownFence + 'text' + [Environment]::NewLine +
                        $strCodeSpan + [Environment]::NewLine + $strMarkdownFence
                },
                [pscustomobject]@{
                    Name = 'indented code'
                    Payload = '    ' + $strCodeSpan
                },
                [pscustomobject]@{
                    Name = 'plain prose'
                    Payload = $strLiteral
                }
            )
            foreach ($objMutation in $arrConcealmentMutations) {
                $strMutation = $strRemovedContent + [Environment]::NewLine +
                    [Environment]::NewLine + $objMutation.Payload
                $strFailure = "$($objContract.Name).md is missing required " +
                    $(if ($objContract.Name -ceq 'AGENTS') {
                            'Codex'
                        } else {
                            'Claude'
                        }) + " marker: $strLiteral"
                if ($objContract.Name -ceq 'AGENTS') {
                    Assert-Failure `
                        -AgentsContent $strMutation `
                        -Failure $strFailure
                } else {
                    Assert-Failure `
                        -ClaudeContent $strMutation `
                        -Failure $strFailure
                }
            }
        }
    }

    $strRemovedClaudeProse = $strClaudeContent.Replace(
        $script:strClaudeTechnicalProse,
        'removed readiness marker'
    )
    $arrClaudeProseMutations = @(
        '<div hidden>' + [Environment]::NewLine + $script:strClaudeTechnicalProse +
            [Environment]::NewLine + '</div>',
        '<span hidden>' + $script:strClaudeTechnicalProse + '</span>',
        '<!-- ' + $script:strClaudeTechnicalProse + ' -->',
        '~~' + $script:strClaudeTechnicalProse + '~~',
        $strMarkdownFence + 'text' + [Environment]::NewLine +
            $script:strClaudeTechnicalProse + [Environment]::NewLine + $strMarkdownFence,
        '    ' + $script:strClaudeTechnicalProse,
        [string][char]96 + $script:strClaudeTechnicalProse + [string][char]96
    )
    foreach ($strPayload in $arrClaudeProseMutations) {
        Assert-Failure `
            -ClaudeContent ($strRemovedClaudeProse + [Environment]::NewLine +
                [Environment]::NewLine + $strPayload) `
            -Failure (
                'CLAUDE.md is missing required Claude marker: ' +
                $script:strClaudeTechnicalProse
            )
    }

    Assert-Failure `
        -AgentsContent $strAgentsContent.Replace(
            $strAgentsStandingParagraph,
            $strMarkdownFence + 'text' + [Environment]::NewLine +
                $strAgentsStandingParagraph + [Environment]::NewLine +
                $strMarkdownFence + [Environment]::NewLine + $strContraryPlacementRule
        ) `
        -Failure 'AGENTS.md must contain the standing direct-placement authorization exactly once.'

    Assert-Failure `
        -AgentsContent $strAgentsContent.Replace(
            $strAgentsStandingParagraph,
            '> ' + $strMarkdownFence + 'text' + [Environment]::NewLine +
                '> ' + $strAgentsStandingParagraph + [Environment]::NewLine +
                '> ' + $strMarkdownFence + [Environment]::NewLine +
                $strContraryPlacementRule
        ) `
        -Failure 'AGENTS.md must contain the standing direct-placement authorization exactly once.'

    $strMarkdownTildeFence = '~~~'
    Assert-Failure `
        -AgentsContent $strAgentsContent.Replace(
            $strAgentsStandingParagraph,
            '> > ' + $strMarkdownTildeFence + 'text' + [Environment]::NewLine +
                '> > ' + $strAgentsStandingParagraph + [Environment]::NewLine +
                '> > ' + $strMarkdownTildeFence + [Environment]::NewLine +
                $strContraryPlacementRule
        ) `
        -Failure 'AGENTS.md must contain the standing direct-placement authorization exactly once.'

    Assert-Failure `
        -AgentsContent $strAgentsContent.Replace(
            $strAgentsStandingParagraph,
            '- ' + $strMarkdownFence + 'text' + [Environment]::NewLine +
                '  ' + $strAgentsStandingParagraph + [Environment]::NewLine +
                '  ' + $strMarkdownFence + [Environment]::NewLine +
                $strContraryPlacementRule
        ) `
        -Failure 'AGENTS.md must contain the standing direct-placement authorization exactly once.'

    Assert-Failure `
        -AgentsContent $strAgentsContent.Replace(
            $strAgentsStandingParagraph,
            '> ' + $strMarkdownFence + 'text' + [Environment]::NewLine +
                '> ' + $strAgentsStandingParagraph + [Environment]::NewLine +
                $strContraryPlacementRule
        ) `
        -Failure 'AGENTS.md must contain the standing direct-placement authorization exactly once.'

    Assert-FixtureAccepted `
        -AgentsContent $strAgentsContent.Replace(
            $strAgentsStandingParagraph,
            '    > ' + $strAgentsStandingParagraph.TrimStart()
        ) `
        -CodexConfigContent $strCodexConfigContent

    Assert-Failure `
        -AgentsContent $strAgentsContent.Replace(
            $strAgentsStandingParagraph,
            '    ' + $strAgentsStandingParagraph + [Environment]::NewLine +
                [Environment]::NewLine + '    ' + $strContraryPlacementRule
        ) `
        -Failure 'AGENTS.md must contain the standing direct-placement authorization exactly once.'

    $arrIndentedCodeFixtures = @(
        [pscustomobject]@{
            Name = 'top-level indented code block'
            Content = "Before`n`n    HIDDEN-CODE`n`nAfter"
        },
        [pscustomobject]@{
            Name = 'blockquoted indented code block'
            Content = "> Before`n>`n>     HIDDEN-CODE`n>`n> After"
        },
        [pscustomobject]@{
            Name = 'tab-indented code block'
            Content = "Before`n`n`tHIDDEN-CODE`n`nAfter"
        }
    )
    foreach ($objFixture in $arrIndentedCodeFixtures) {
        $strOperativeFixture = ConvertTo-OperativeMarkdownText -Content $objFixture.Content
        if ($strOperativeFixture.Contains('HIDDEN-CODE', [StringComparison]::Ordinal) -or
            -not $strOperativeFixture.Contains('Before', [StringComparison]::Ordinal) -or
            -not $strOperativeFixture.Contains('After', [StringComparison]::Ordinal)) {
            throw "Operative Markdown filtering failed for $($objFixture.Name)."
        }
    }

    $strNestedListProse = @(
        '1. Parent'
        ''
        '    1. Child'
        ''
        '        OPERATIVE-NESTED-PROSE'
    ) -join "`n"
    $strNestedListOperativeText = ConvertTo-OperativeMarkdownText -Content $strNestedListProse
    if (-not $strNestedListOperativeText.Contains(
            'OPERATIVE-NESTED-PROSE',
            [StringComparison]::Ordinal
        )) {
        throw 'Operative Markdown filtering removed ordinary nested-list prose.'
    }

    $strAgentsAutomatedLoopHeading = '## Automated Review Loop (User-Initiated)'
    $strRelocatedStandingPlacement = $strAgentsContent.Replace(
        $strAgentsStandingParagraph,
        ''
    ).Replace(
        $strAgentsAutomatedLoopHeading,
        $strAgentsAutomatedLoopHeading + [Environment]::NewLine +
            $strAgentsStandingParagraph
    )
    Assert-Failure `
        -AgentsContent $strRelocatedStandingPlacement `
        -Failure 'AGENTS.md must contain the standing direct-placement authorization exactly once.'

    Assert-Failure `
        -AgentsContent $strAgentsContent.Replace('`reviewThreads`', '`reviewThreadz`') `
        -Failure 'AGENTS.md is missing required capability marker: `reviewThreads`'

    $arrSharedMarkerSource = @(
        $script:arrSharedStructuralLiterals |
            ForEach-Object {
                if ($_.StartsWith([string][char]96, [StringComparison]::Ordinal)) {
                    $_
                } else {
                    [char]96 + $_ + [char]96
                }
            }
    )
    $strSharedMarkerLines = $arrSharedMarkerSource -join [Environment]::NewLine
    $arrSharedMarkerConcealments = @(
        [pscustomobject]@{
            Name = 'raw HTML block'
            Suffix = '<div hidden>' + [Environment]::NewLine +
                $strSharedMarkerLines + [Environment]::NewLine + '</div>'
        },
        [pscustomobject]@{
            Name = 'fenced code block'
            Suffix = $strMarkdownFence + [Environment]::NewLine +
                $strSharedMarkerLines + [Environment]::NewLine + $strMarkdownFence
        },
        [pscustomobject]@{
            Name = 'inline HTML container'
            Suffix = '<span hidden>' + ($arrSharedMarkerSource -join ' ') + '</span>'
        },
        [pscustomobject]@{
            Name = 'unrelated visible paragraph'
            Suffix = 'Unrelated example: ' + ($arrSharedMarkerSource -join ' ')
        }
    )
    foreach ($strDocumentName in @('AGENTS.md', 'CLAUDE.md')) {
        $strDocumentContent = if ($strDocumentName -ceq 'AGENTS.md') {
            $strAgentsContent
        } else {
            $strClaudeContent
        }
        foreach ($strLiteral in $script:arrSharedStructuralLiterals) {
            $strDocumentContent = $strDocumentContent.Replace(
                $strLiteral,
                'removed shared structural marker'
            )
        }
        foreach ($objConcealment in $arrSharedMarkerConcealments) {
            $strMutation = $strDocumentContent + [Environment]::NewLine +
                [Environment]::NewLine + $objConcealment.Suffix
            $strFailure = $strDocumentName +
                ' is missing required capability marker: `reviewThreads`'
            if ($strDocumentName -ceq 'AGENTS.md') {
                Assert-Failure `
                    -AgentsContent $strMutation `
                    -Failure $strFailure
            } else {
                Assert-Failure `
                    -ClaudeContent $strMutation `
                    -Failure $strFailure
            }
        }
    }

    foreach ($strDocumentName in @('AGENTS.md', 'CLAUDE.md')) {
        $strDocumentContent = if ($strDocumentName -ceq 'AGENTS.md') {
            $strAgentsContent
        } else {
            $strClaudeContent
        }
        $strDeferringWorkHeading = '## Deferring Work'
        $arrDeferringWorkMutations = @(
            [pscustomobject]@{
                Name = 'hidden in raw HTML'
                Content = $strDocumentContent.Replace(
                    $strDeferringWorkHeading,
                    '<div>' + [Environment]::NewLine +
                        $strDeferringWorkHeading + [Environment]::NewLine +
                        '</div>'
                )
            },
            [pscustomobject]@{
                Name = 'demoted to level three'
                Content = $strDocumentContent.Replace(
                    $strDeferringWorkHeading,
                    '### Deferring Work'
                )
            },
            [pscustomobject]@{
                Name = 'duplicated'
                Content = $strDocumentContent.Replace(
                    $strDeferringWorkHeading,
                    $strDeferringWorkHeading + [Environment]::NewLine +
                        $strDeferringWorkHeading
                )
            }
        )
        foreach ($objMutation in $arrDeferringWorkMutations) {
            $strFailure =
                "$strDocumentName must contain one exact level-two Deferring Work heading."
            if ($strDocumentName -ceq 'AGENTS.md') {
                Assert-Failure `
                    -AgentsContent $objMutation.Content `
                    -Failure $strFailure
            } else {
                Assert-Failure `
                    -ClaudeContent $objMutation.Content `
                    -Failure $strFailure
            }
        }
    }

    foreach ($strLiteral in $script:arrSharedProseLiterals) {
        foreach ($strDocumentName in @('AGENTS.md', 'CLAUDE.md')) {
            $strDocumentContent = if ($strDocumentName -ceq 'AGENTS.md') {
                $strAgentsContent
            } else {
                $strClaudeContent
            }
            $strMutationToken = ($strLiteral -split ' ')[-1]
            $strRemovedMarkerContent = $strDocumentContent.Replace(
                $strMutationToken,
                'removed shared policy marker'
            )
            $objRemovedMarkerContext = Get-OperativeMarkdownContext `
                -Content $strRemovedMarkerContent
            if ($objRemovedMarkerContext.ProseText.Contains(
                    $strLiteral,
                    [StringComparison]::Ordinal
                )) {
                throw "Could not remove shared prose marker for mutation: $strLiteral"
            }
            $strInlineCodeMutation = $strRemovedMarkerContent +
                [Environment]::NewLine + '`' + $strLiteral + '`'
            $strRawHtmlMutation = $strRemovedMarkerContent +
                [Environment]::NewLine + '<pre>' + [Environment]::NewLine +
                $strLiteral + [Environment]::NewLine + '</pre>'
            foreach ($objMutation in @(
                    [pscustomobject]@{
                        Name = 'inline code'
                        Content = $strInlineCodeMutation
                    },
                    [pscustomobject]@{
                        Name = 'raw HTML'
                        Content = $strRawHtmlMutation
                    }
                )) {
                $strFailure =
                    "$strDocumentName is missing required capability marker: $strLiteral"
                if ($strDocumentName -ceq 'AGENTS.md') {
                    Assert-Failure `
                        -AgentsContent $objMutation.Content `
                        -Failure $strFailure
                } else {
                    Assert-Failure `
                        -ClaudeContent $objMutation.Content `
                        -Failure $strFailure
                }
            }
        }
    }

    foreach ($objContract in $script:arrAgentsNormativeProseContracts) {
        $strLiteral = $objContract.Literal
        $strRemovedMarkerContent = $strAgentsContent.Replace(
            $strLiteral,
            'removed agent-specific policy marker'
        )
        $objRemovedMarkerContext = Get-OperativeMarkdownContext `
            -Content $strRemovedMarkerContent
        if ($objRemovedMarkerContext.ProseText.Contains(
                $strLiteral,
                [StringComparison]::Ordinal
            )) {
            throw "Could not remove AGENTS normative prose marker for mutation: $strLiteral"
        }
        $strInlineCodeMutation = $strRemovedMarkerContent +
            [Environment]::NewLine + '`' + $strLiteral + '`'
        $strRawHtmlMutation = $strRemovedMarkerContent +
            [Environment]::NewLine + '<pre>' + [Environment]::NewLine +
            $strLiteral + [Environment]::NewLine + '</pre>'
        $strVisibleRelocation = $strRemovedMarkerContent +
            [Environment]::NewLine + [Environment]::NewLine +
            'Unrelated glossary entry: ' + $strLiteral
        foreach ($objMutation in @(
                [pscustomobject]@{
                    Name = 'inline code'
                    Content = $strInlineCodeMutation
                },
                [pscustomobject]@{
                    Name = 'raw HTML'
                    Content = $strRawHtmlMutation
                },
                [pscustomobject]@{
                    Name = 'unrelated visible paragraph'
                    Content = $strVisibleRelocation
                }
            )) {
            Assert-Failure `
                -AgentsContent $objMutation.Content `
                -Failure "AGENTS.md must contain required policy as prose: $strLiteral"
        }
    }

    Assert-Failure `
        -ClaudeContent $strClaudeContent.Replace('review-readiness gate', 'review readiness gate') `
        -Failure 'CLAUDE.md is missing required Claude marker: review-readiness gate'

    Assert-Failure `
        -AgentsContent $strAgentsContent.Replace(
            $script:strStandingPlacementAuthorization,
            'An additional direct-push authorization from the owner is required.'
        ) `
        -Failure 'AGENTS.md must contain the standing direct-placement authorization exactly once.'

    Assert-Failure `
        -ClaudeContent $strClaudeContent.Replace(
            $script:strStandingPlacementAuthorization,
            'An additional direct-push authorization from the owner is required.'
        ) `
        -Failure 'CLAUDE.md must contain the standing direct-placement authorization exactly once.'

    Assert-Failure `
        -AgentsContent ($strAgentsContent + [Environment]::NewLine + $script:arrObsoletePlacementLiterals[0]) `
        -Failure 'AGENTS.md contains obsolete session-specific direct-placement authorization'

    foreach ($strLiteral in $script:arrPlacementStructuralLiterals) {
        $strInlineCodeLiteral = '`' + $strLiteral + '`'
        Assert-Failure `
            -AgentsContent $strAgentsContent.Replace($strLiteral, $strInlineCodeLiteral) `
            -Failure (
                'AGENTS.md is missing required direct-placement safety marker: ' +
                $strLiteral
            )
        Assert-Failure `
            -ClaudeContent $strClaudeContent.Replace($strLiteral, $strInlineCodeLiteral) `
            -Failure (
                'CLAUDE.md is missing required direct-placement safety marker: ' +
                $strLiteral
            )
    }

    foreach ($strLiteral in $script:arrPlacementProseLiterals) {
        $strInlineCodeLiteral = '`' + $strLiteral + '`'
        $strAgentsInlineCodeMutation = $strAgentsContent.Replace(
            $strLiteral,
            'removed direct-placement safety marker'
        ).Replace(
            '**Outgoing-range audit.**',
            '**Outgoing-range audit.** ' + $strInlineCodeLiteral
        )
        Assert-Failure `
            -AgentsContent $strAgentsInlineCodeMutation `
            -Failure (
                'AGENTS.md is missing required direct-placement safety marker: ' +
                $strLiteral
            )

        $strClaudeInlineCodeMutation = $strClaudeContent.Replace(
            $strLiteral,
            'removed direct-placement safety marker'
        ).Replace(
            '**Outgoing-range audit.**',
            '**Outgoing-range audit.** ' + $strInlineCodeLiteral
        )
        Assert-Failure `
            -ClaudeContent $strClaudeInlineCodeMutation `
            -Failure (
                'CLAUDE.md is missing required direct-placement safety marker: ' +
                $strLiteral
            )
    }

    Assert-Failure `
        -AgentsContent $strAgentsContent.Replace(
            $script:arrStyleGuideRoutingLiterals[0],
            'Post the prompt in the review discussion.'
        ) `
        -Failure (
            'AGENTS.md must contain the style-guide routing marker exactly once: ' +
            $script:arrStyleGuideRoutingLiterals[0]
        )

    Assert-Failure `
        -ClaudeContent $strClaudeContent.Replace(
            $script:arrStyleGuideRoutingLiterals[1],
            'Post the prompt in the review discussion.'
        ) `
        -Failure (
            'CLAUDE.md must contain the style-guide routing marker exactly once: ' +
            $script:arrStyleGuideRoutingLiterals[1]
        )

    Assert-Failure `
        -AgentsContent $strAgentsContent.Replace(
            $script:strOnlyGenuineDeferredWork,
            'Every non-fix outcome requires a GitHub Issue.'
        ) `
        -Failure 'AGENTS.md must contain the genuine-deferral Issue rule exactly once.'

    Assert-Failure `
        -ClaudeContent $strClaudeContent.Replace(
            $script:strOnlyGenuineDeferredWork,
            'Every non-fix outcome requires a GitHub Issue.'
        ) `
        -Failure 'CLAUDE.md must contain the genuine-deferral Issue rule exactly once.'

    Assert-Failure `
        -ClaudeContent ($strClaudeContent + [Environment]::NewLine + $script:arrObsoleteDeferralLiterals[0]) `
        -Failure 'CLAUDE.md contains an obsolete blanket Issue rule'

    # Use a known TOML input for mutations that depend on exact source text.
    # The ordinary validator and runtime assertions separately read the real configuration.
    $strCapacityStatement = 'project_doc_max_bytes = 65536'
    $strGitHubPluginTableHeader = '[plugins."github@openai-curated"]'
    $strConfigNewLine = [string][char]10
    $strCapacityFixtureConfig = @(
        $strCapacityStatement
        ''
        $strGitHubPluginTableHeader
        'enabled = true'
        ''
        '[features]'
        'goals = true'
        'multi_agent = true'
    ) -join $strConfigNewLine
    Assert-FixtureAccepted -CodexConfigContent $strCapacityFixtureConfig
    $strInsufficientCapacityConfig = $strCapacityFixtureConfig.Replace(
        $strCapacityStatement, 'project_doc_max_bytes = 32768', [StringComparison]::Ordinal)
    Assert-Failure `
        -CodexConfigContent $strInsufficientCapacityConfig `
        -Failure 'project_doc_max_bytes must be at least 65536.' -ExactDiagnostic

    $arrAcceptedCapacityStatements = @(
        [pscustomobject]@{
            Name = 'decimal capacity with inline comment'
            Statement = 'project_doc_max_bytes = 65536 # reserve'
        },
        [pscustomobject]@{
            Name = 'decimal capacity with underscores'
            Statement = 'project_doc_max_bytes = 65_536'
        },
        [pscustomobject]@{
            Name = 'decimal capacity with explicit plus sign'
            Statement = 'project_doc_max_bytes = +65536'
        },
        [pscustomobject]@{
            Name = 'hexadecimal capacity'
            Statement = 'project_doc_max_bytes = 0x1_0000'
        },
        [pscustomobject]@{
            Name = 'octal capacity'
            Statement = 'project_doc_max_bytes = 0o200000'
        },
        [pscustomobject]@{
            Name = 'binary capacity'
            Statement = 'project_doc_max_bytes = 0b1_0000_0000_0000_0000'
        },
        [pscustomobject]@{
            Name = 'signed underscored capacity with inline comment'
            Statement = 'project_doc_max_bytes = +65_536 # reserve'
        },
        [pscustomobject]@{
            Name = 'basic-quoted capacity key'
            Statement = '"project_doc_max_bytes" = 65536'
        },
        [pscustomobject]@{
            Name = 'literal-quoted capacity key'
            Statement = "'project_doc_max_bytes' = 65536"
        },
        [pscustomobject]@{
            Name = 'escaped basic-quoted capacity key'
            Statement = '"project_doc_max_b\u0079tes" = 65536'
        }
    )
    foreach ($objAcceptedCapacityStatement in $arrAcceptedCapacityStatements) {
        Assert-FixtureAccepted `
            -CodexConfigContent $strCapacityFixtureConfig.Replace(
                $strCapacityStatement,
                $objAcceptedCapacityStatement.Statement
            )
    }

    foreach ($objInvalidCapacityStatement in @(
            [pscustomobject]@{
                Name = 'string capacity'
                Statement = 'project_doc_max_bytes = "65536"'
            },
            [pscustomobject]@{
                Name = 'Boolean capacity'
                Statement = 'project_doc_max_bytes = true'
            },
            [pscustomobject]@{
                Name = 'floating-point capacity'
                Statement = 'project_doc_max_bytes = 65536.0'
            },
            [pscustomobject]@{
                Name = 'array capacity'
                Statement = 'project_doc_max_bytes = [65536]'
            },
            [pscustomobject]@{
                Name = 'inline-table capacity'
                Statement = 'project_doc_max_bytes = { value = 65536 }'
            }
        )) {
        Assert-Failure `
            -CodexConfigContent $strCapacityFixtureConfig.Replace(
                $strCapacityStatement,
                $objInvalidCapacityStatement.Statement
            ) `
            -Failure 'project_doc_max_bytes must be an integer.' -ExactDiagnostic
    }

    Assert-Failure `
        -CodexConfigContent $strCapacityFixtureConfig.Replace(
            $strCapacityStatement,
            'project_doc_max_bytes = 9223372036854775808'
        ) `
        -Failure 'project_doc_max_bytes must fit in a signed 64-bit integer.' -ExactDiagnostic

    Assert-Failure `
        -CodexConfigContent $strCapacityFixtureConfig.Replace(
            $strCapacityStatement,
            'project_doc_max_bytes = 0x8000'
        ) `
        -Failure 'project_doc_max_bytes must be at least 65536.' -ExactDiagnostic

    $strNestedMaximumConfig = @(
        '[codex_self_test]'
        $strCapacityStatement
    ) -join [Environment]::NewLine
    Assert-Failure `
        -CodexConfigContent $strNestedMaximumConfig `
        -Failure 'project_doc_max_bytes must be the first semantic TOML statement.'

    $strMultilineBasicCapacityConfig = $strCapacityFixtureConfig.Replace(
        $strCapacityStatement,
        (@(
                'model = """'
                $strCapacityStatement
                '"""'
            ) -join [Environment]::NewLine)
    )
    Assert-Failure `
        -CodexConfigContent $strMultilineBasicCapacityConfig `
        -Failure 'project_doc_max_bytes must be the first semantic TOML statement.'

    $strMultilineLiteralCapacityConfig = $strCapacityFixtureConfig.Replace(
        $strCapacityStatement,
        (@(
                "model = '''"
                $strCapacityStatement
                "'''"
            ) -join [Environment]::NewLine)
    )
    Assert-Failure `
        -CodexConfigContent $strMultilineLiteralCapacityConfig `
        -Failure 'project_doc_max_bytes must be the first semantic TOML statement.'

    $arrAcceptedPluginTableStatements = @(
        [pscustomobject]@{
            Name = 'canonical plugin table key'
            Statement = $strGitHubPluginTableHeader
        },
        [pscustomobject]@{
            Name = 'literal-quoted plugin table key'
            Statement = "[plugins.'github@openai-curated']"
        },
        [pscustomobject]@{
            Name = 'basic-quoted dotted plugin keys'
            Statement = '["plugins"."github@openai-curated"]'
        },
        [pscustomobject]@{
            Name = 'mixed quoted dotted plugin keys'
            Statement = "['plugins'.`"github@openai-curated`"]"
        },
        [pscustomobject]@{
            Name = 'escaped basic-quoted plugin table key'
            Statement = '[plugins."github\u0040openai-curated"]'
        },
        [pscustomobject]@{
            Name = 'spaced literal-quoted dotted plugin keys'
            Statement = "[ 'plugins' . 'github@openai-curated' ]"
        },
        [pscustomobject]@{
            Name = 'plugin table key with inline comment'
            Statement = '[plugins."github@openai-curated"] # required plugin'
        }
    )
    $arrAcceptedPluginEnablementStatements = @(
        [pscustomobject]@{
            Name = 'bare enabled key'
            Statement = 'enabled = true'
        },
        [pscustomobject]@{
            Name = 'basic-quoted enabled key'
            Statement = '"enabled" = true'
        },
        [pscustomobject]@{
            Name = 'literal-quoted enabled key'
            Statement = "'enabled' = true"
        },
        [pscustomobject]@{
            Name = 'escaped basic-quoted enabled key'
            Statement = '"en\u0061bled" = true'
        }
    )
    foreach ($objPluginTableStatement in $arrAcceptedPluginTableStatements) {
        foreach ($objPluginEnablementStatement in $arrAcceptedPluginEnablementStatements) {
            $strPluginKeyVariantConfig = $strCapacityFixtureConfig.Replace(
                $strGitHubPluginTableHeader,
                $objPluginTableStatement.Statement
            ).Replace(
                'enabled = true',
                $objPluginEnablementStatement.Statement
            )
            $objPluginKeyVariantContext = Get-TomlParseContext `
                -Content $strPluginKeyVariantConfig
            if (-not [string]::IsNullOrEmpty($objPluginKeyVariantContext.Failure) -or
                -not $objPluginKeyVariantContext.CapacityIsFirstStatement -or
                -not $objPluginKeyVariantContext.PluginHeaderIsSecondStatement -or
                -not $objPluginKeyVariantContext.PluginEnablementIsThirdStatement -or
                -not $objPluginKeyVariantContext.PluginTablePresent -or
                -not $objPluginKeyVariantContext.PluginEnabledPresent -or
                -not [string]::Equals(
                    $objPluginKeyVariantContext.PluginEnabledType, 'bool',
                    [StringComparison]::Ordinal
                ) -or
                -not $objPluginKeyVariantContext.PluginEnabledValue) {
                throw (
                    "Accepted plugin key permutation failed parser validation: " +
                    "$($objPluginTableStatement.Name) with " +
                    "$($objPluginEnablementStatement.Name)."
                )
            }
            $objPluginKeyVariantLocation = Get-GitHubPluginEnablementContext `
                -Content $strPluginKeyVariantConfig
            if ($objPluginKeyVariantLocation.TableMatchCount -ne 1 -or
                $objPluginKeyVariantLocation.EnablementMatchCount -ne 1 -or
                -not [string]::Equals(
                    $objPluginKeyVariantLocation.EnabledValue, 'true',
                    [StringComparison]::Ordinal
                ) -or
                $objPluginKeyVariantLocation.EnabledValueIndex -lt 0 -or
                $objPluginKeyVariantLocation.EnabledValueLength -ne 4) {
                throw (
                    "Accepted plugin key permutation did not produce one source location: " +
                    "$($objPluginTableStatement.Name) with " +
                    "$($objPluginEnablementStatement.Name)."
                )
            }
        }
    }

    $strCombinedQuotedKeyConfig = $strCapacityFixtureConfig.Replace(
        $strCapacityStatement,
        '"project_doc_max_b\u0079tes" = 65536'
    ).Replace(
        $strGitHubPluginTableHeader,
        "[ 'plugins' . 'github@openai-curated' ]"
    ).Replace(
        'enabled = true',
        '"en\u0061bled" = true'
    )
    Assert-FixtureAccepted `
        -CodexConfigContent $strCombinedQuotedKeyConfig
    Assert-Failure `
        -CodexConfigContent (ConvertTo-DisabledGitHubPluginMutation `
            -Content $strCombinedQuotedKeyConfig) `
        -Failure 'The github@openai-curated plugin table must declare enabled = true exactly once.'

    foreach ($objNearMissPluginStatement in @(
            [pscustomobject]@{
                Name = 'different escaped plugin table key'
                Search = $strGitHubPluginTableHeader
                Replacement = '[plugins."github\u0041openai-curated"]'
                Failure =
                    'The github@openai-curated plugin table must be the second semantic TOML statement.'
            },
            [pscustomobject]@{
                Name = 'array-of-tables plugin declaration'
                Search = $strGitHubPluginTableHeader
                Replacement = '[[plugins."github@openai-curated"]]'
                Failure =
                    'The github@openai-curated plugin table must be the second semantic TOML statement.'
            },
            [pscustomobject]@{
                Name = 'nested enabled key'
                Search = 'enabled = true'
                Replacement = '"enabled".nested = true'
                Failure =
                    'The github@openai-curated enabled value must be the third semantic TOML statement.'
            },
            [pscustomobject]@{
                Name = 'different escaped enabled key'
                Search = 'enabled = true'
                Replacement = '"en\u0062bled" = true'
                Failure =
                    'The github@openai-curated enabled value must be the third semantic TOML statement.'
            }
        )) {
        Assert-Failure `
            -CodexConfigContent $strCapacityFixtureConfig.Replace(
                $objNearMissPluginStatement.Search,
                $objNearMissPluginStatement.Replacement
            ) `
            -Failure $objNearMissPluginStatement.Failure
    }

    Assert-Failure `
        -CodexConfigContent $strCapacityFixtureConfig.Replace(
            $strGitHubPluginTableHeader,
            '[plugins."github-disabled-for-self-test"]'
        ) `
        -Failure 'The project configuration must declare [plugins."github@openai-curated"] exactly once.'

    $strDisabledGitHubPluginConfig = ConvertTo-DisabledGitHubPluginMutation `
        -Content $strCodexConfigContent
    Assert-Failure `
        -CodexConfigContent $strDisabledGitHubPluginConfig `
        -Failure 'The github@openai-curated plugin table must declare enabled = true exactly once.'

    $strMultiAgentStatement = 'multi_agent = true'
    Assert-Failure `
        -CodexConfigContent $strCapacityFixtureConfig.Replace(
            $strMultiAgentStatement,
            'multi_agent = false'
        ) `
        -Failure 'The [features] table must declare multi_agent = true exactly once.'
    Assert-Failure `
        -CodexConfigContent $strCapacityFixtureConfig.Replace(
            $strMultiAgentStatement,
            'multi_agent = "true"'
        ) `
        -Failure 'The [features] table must declare multi_agent = true exactly once.'
    Assert-Failure `
        -CodexConfigContent $strCapacityFixtureConfig.Replace(
            $strMultiAgentStatement,
            '# multi_agent removed'
        ) `
        -Failure 'The [features] table must declare multi_agent = true exactly once.'
    Assert-Failure `
        -CodexConfigContent $strCapacityFixtureConfig.Replace(
            "[features]$strConfigNewLine" + 'goals = true' +
            "$strConfigNewLine$strMultiAgentStatement",
            '[features.multi_agent]' + "$strConfigNewLine" + 'enabled = true'
        ) `
        -Failure 'The [features] table must declare multi_agent = true exactly once.'
    Assert-Failure `
        -CodexConfigContent $strCapacityFixtureConfig.Replace(
            $strMultiAgentStatement,
            'multi_agent ='
        ) `
        -Failure 'The project configuration must contain valid TOML.' -ExactDiagnostic

    foreach ($objInvalidPluginValue in @(
            [pscustomobject]@{
                Name = 'string GitHub plugin enablement'
                Statement = 'enabled = "true"'
            },
            [pscustomobject]@{
                Name = 'integer GitHub plugin enablement'
                Statement = 'enabled = 1'
            }
        )) {
        Assert-Failure `
            -CodexConfigContent $strCapacityFixtureConfig.Replace(
                'enabled = true',
                $objInvalidPluginValue.Statement
            ) `
            -Failure 'The github@openai-curated plugin table must declare enabled = true exactly once.'
    }

    $strCanonicalConfigPrefix = @(
        $strCapacityStatement
        ''
        $strGitHubPluginTableHeader
        'enabled = true'
    ) -join $strConfigNewLine
    $strReorderedConfigPrefix = @(
        $strGitHubPluginTableHeader
        'enabled = true'
        ''
        $strCapacityStatement
    ) -join $strConfigNewLine
    Assert-Failure `
        -CodexConfigContent $strCapacityFixtureConfig.Replace(
            $strCanonicalConfigPrefix,
            $strReorderedConfigPrefix
        ) `
        -Failure 'project_doc_max_bytes must be the first semantic TOML statement.'

    $objCanonicalPluginContext = Get-GitHubPluginEnablementContext `
        -Content $strCapacityFixtureConfig
    $intEnablementLineStart = $strCapacityFixtureConfig.LastIndexOf(
        "`n",
        $objCanonicalPluginContext.EnabledValueIndex
    ) + 1
    $strAlternativePluginFormattingConfig = $strCapacityFixtureConfig.Insert(
        $intEnablementLineStart,
        "# accepted plugin separator$strConfigNewLine"
    )
    $objAlternativePluginContext = Get-GitHubPluginEnablementContext `
        -Content $strAlternativePluginFormattingConfig
    $strAlternativePluginFormattingConfig = $strAlternativePluginFormattingConfig.Insert(
        $objAlternativePluginContext.EnabledValueIndex,
        ' '
    )
    $arrAlternativePluginFailures = @(Get-AgentInstructionFailure `
            -AgentsContent $strAgentsContent `
            -ClaudeContent $strClaudeContent `
            -CodexConfigContent $strAlternativePluginFormattingConfig)
    if ($arrAlternativePluginFailures.Count -gt 0) {
        throw "Accepted plugin formatting failed validation: $($arrAlternativePluginFailures -join '; ')"
    }
    Assert-Failure `
        -CodexConfigContent (ConvertTo-DisabledGitHubPluginMutation `
            -Content $strAlternativePluginFormattingConfig) `
        -Failure 'The github@openai-curated plugin table must declare enabled = true exactly once.'

    Assert-Failure `
        -CodexConfigContent ($strCapacityFixtureConfig + [Environment]::NewLine +
            $strGitHubPluginTableHeader + [Environment]::NewLine + 'enabled = true') `
        -Failure 'The project configuration must contain valid TOML.' -ExactDiagnostic

    Assert-Failure `
        -CodexConfigContent $strCapacityFixtureConfig.Replace(
            $strGitHubPluginTableHeader,
            '[features.plugins."github@openai-curated"]'
        ) `
        -Failure 'The project configuration must declare [plugins."github@openai-curated"] exactly once.'

    $strBasicStringPluginTableConfig = $strCapacityFixtureConfig.Replace(
        $strGitHubPluginTableHeader,
        "model = `"`"`"$strConfigNewLine$strGitHubPluginTableHeader"
    ).Replace(
        'enabled = true',
        "enabled = true$strConfigNewLine`"`"`""
    )
    Assert-Failure `
        -CodexConfigContent $strBasicStringPluginTableConfig `
        -Failure 'The github@openai-curated plugin table must be the second semantic TOML statement.'

    $strLiteralStringPluginTableConfig = $strCapacityFixtureConfig.Replace(
        $strGitHubPluginTableHeader,
        "model = '''$strConfigNewLine$strGitHubPluginTableHeader"
    ).Replace(
        'enabled = true',
        "enabled = true$strConfigNewLine'''"
    )
    Assert-Failure `
        -CodexConfigContent $strLiteralStringPluginTableConfig `
        -Failure 'The github@openai-curated plugin table must be the second semantic TOML statement.'

    $strBasicStringPluginEnabledConfig = $strCapacityFixtureConfig.Replace(
        'enabled = true',
        "model = `"`"`"$strConfigNewLine" +
            "enabled = true$strConfigNewLine`"`"`""
    )
    Assert-Failure `
        -CodexConfigContent $strBasicStringPluginEnabledConfig `
        -Failure 'The github@openai-curated enabled value must be the third semantic TOML statement.'

    $strLiteralStringPluginEnabledConfig = $strCapacityFixtureConfig.Replace(
        'enabled = true',
        "model = '''$strConfigNewLine" +
            "enabled = true$strConfigNewLine'''"
    )
    Assert-Failure `
        -CodexConfigContent $strLiteralStringPluginEnabledConfig `
        -Failure 'The github@openai-curated enabled value must be the third semantic TOML statement.'

    $strLaterBasicStringConfig = $strCapacityFixtureConfig + $strConfigNewLine +
        (@(
                '[validator_basic_string_fixture]'
                'content = """'
                $strCapacityStatement
                $strGitHubPluginTableHeader
                'enabled = false'
                '"""'
            ) -join $strConfigNewLine)
    Assert-FixtureAccepted `
        -CodexConfigContent $strLaterBasicStringConfig
    Assert-Failure `
        -CodexConfigContent (ConvertTo-DisabledGitHubPluginMutation `
            -Content $strLaterBasicStringConfig) `
        -Failure 'The github@openai-curated plugin table must declare enabled = true exactly once.'

    $strLaterLiteralStringConfig = $strCapacityFixtureConfig + $strConfigNewLine +
        (@(
                '[validator_literal_string_fixture]'
                "content = '''"
                $strCapacityStatement
                $strGitHubPluginTableHeader
                'enabled = false'
                "'''"
            ) -join $strConfigNewLine)
    Assert-FixtureAccepted `
        -CodexConfigContent $strLaterLiteralStringConfig
    Assert-Failure `
        -CodexConfigContent (ConvertTo-DisabledGitHubPluginMutation `
            -Content $strLaterLiteralStringConfig) `
        -Failure 'The github@openai-curated plugin table must declare enabled = true exactly once.'

    # Keep the root-command oracle independent of the implementation helper.
    $arrRootSetupCommands = @(
        "pwsh -NoProfile -Command 'if (`$PSVersionTable.PSVersion.Major -lt 7) { exit 1 }'"
        'py -3.12 -m pip --isolated install --require-hashes --only-binary=:all: --index-url https://pypi.org/simple -r requirements-dev.txt'
        'python3.12 -m pip --isolated install --require-hashes --only-binary=:all: --index-url https://pypi.org/simple -r requirements-dev.txt'
        'py -3.12 -m pre_commit run --all-files'
        'python3.12 -m pre_commit run --all-files'
    )
    foreach ($objRootDocument in @(
            [pscustomobject]@{ Name = 'AGENTS.md'; Parameter = 'AgentsContent'; Content = $strAgentsContent }
            [pscustomobject]@{ Name = 'CLAUDE.md'; Parameter = 'ClaudeContent'; Content = $strClaudeContent }
        )) {
        foreach ($strCommand in $arrRootSetupCommands) {
            $strSpan = [string][char]96 + $strCommand + [string][char]96
            foreach ($strReplacement in @('', "<!-- $strSpan -->", "~~$strSpan~~", "$strSpan $strSpan")) {
                $strMutation = $objRootDocument.Content.Replace($strSpan, $strReplacement)
                if ([string]::Equals($strMutation, $objRootDocument.Content, [StringComparison]::Ordinal)) {
                    throw "Root setup mutation did not change $($objRootDocument.Name): $strCommand"
                }
                $hashtableMutation = @{ Failure = "$($objRootDocument.Name) must contain this setup command exactly once: $strCommand" }
                $hashtableMutation[$objRootDocument.Parameter] = $strMutation
                Assert-Failure @hashtableMutation
            }
        }
        foreach ($arrNearMiss in @(
                ,@('--isolated install', 'install', $arrRootSetupCommands[1])
                ,@('--require-hashes ', '', $arrRootSetupCommands[1])
                ,@('--only-binary=:all: ', '', $arrRootSetupCommands[1])
                ,@('https://pypi.org/simple', 'https://example.invalid/simple', $arrRootSetupCommands[1])
                ,@('-r requirements-dev.txt', '-r other-requirements.txt', $arrRootSetupCommands[1])
                ,@('py -3.12 -m pip', 'py -3.11 -m pip', $arrRootSetupCommands[1])
                ,@('python3.12 -m pip', 'python3.11 -m pip', $arrRootSetupCommands[2])
                ,@('-lt 7', '-lt 6', $arrRootSetupCommands[0])
            )) {
            $strMutation = $objRootDocument.Content.Replace($arrNearMiss[0], $arrNearMiss[1])
            if ([string]::Equals($strMutation, $objRootDocument.Content, [StringComparison]::Ordinal)) {
                throw "Root setup near miss did not change $($objRootDocument.Name): $($arrNearMiss[0])"
            }
            $hashtableMutation = @{ Failure = "$($objRootDocument.Name) must contain this setup command exactly once: $($arrNearMiss[2])" }
            $hashtableMutation[$objRootDocument.Parameter] = $strMutation
            Assert-Failure @hashtableMutation
        }
    }

    $intCurrentBytes = [Text.Encoding]::UTF8.GetByteCount($strAgentsContent)
    $intDefaultFillerLength = [Math]::Max(1, 32768 - $intCurrentBytes + 1)
    Assert-Failure `
        -AgentsContent ($strAgentsContent + ('x' * $intDefaultFillerLength)) `
        -Failure 'AGENTS.md must not exceed the ordinary 32768-byte Codex limit.'

    $intReserveOverflowBytes = 49153
    $intFillerLength = $intReserveOverflowBytes - $intCurrentBytes
    Assert-Failure `
        -AgentsContent ($strAgentsContent + ('x' * $intFillerLength)) `
        -CodexConfigContent $strCapacityFixtureConfig `
        -Failure 'Configured AGENTS.md capacity must retain at least 16384 bytes of reserve.' -ExactDiagnostic

    foreach ($objSafetyLimitContract in $script:arrSafetyLimitContracts) {
        $strSafetyDocumentContent = if ($objSafetyLimitContract.DocumentName -ceq 'AGENTS.md') {
            $strAgentsContent
        } else {
            $strClaudeContent
        }
        $strHtmlOnlySafetyLimit = '<pre>' + [Environment]::NewLine +
            $objSafetyLimitContract.StructuralLiteral + [Environment]::NewLine +
            '</pre>' + [Environment]::NewLine +
            $objSafetyLimitContract.WeakStructuralLiteral
        $strSafetyLimitMutation = $strSafetyDocumentContent.Replace(
            $objSafetyLimitContract.StructuralLiteral,
            $strHtmlOnlySafetyLimit
        )
        if ($objSafetyLimitContract.DocumentName -ceq 'AGENTS.md') {
            Assert-Failure `
                -AgentsContent $strSafetyLimitMutation `
                -Failure $objSafetyLimitContract.Failure
        } else {
            Assert-Failure `
                -ClaudeContent $strSafetyLimitMutation `
                -Failure $objSafetyLimitContract.Failure
        }
    }

    Assert-Failure `
        -AgentsContent $strAgentsContent.Replace('**Maximum rounds:** 8', '**Maximum rounds:** 80') `
        -Failure 'AGENTS.md is missing required Codex marker: **Maximum rounds:** 8'

    Assert-Failure `
        -ClaudeContent $strClaudeContent.Replace('**Maximum rounds:** 80', '**Maximum rounds:** 800') `
        -Failure 'CLAUDE.md is missing the 80-round Claude limit.'

    Assert-Failure `
        -AgentsContent $strAgentsContent.Replace('**Maximum rounds:** 8', '**Maximum rounds:** 8,000') `
        -Failure 'AGENTS.md is missing required Codex marker: **Maximum rounds:** 8'

    Assert-Failure `
        -AgentsContent $strAgentsContent.Replace(
            '**Wall-clock timeout:** 6 hours from cycle start.',
            '**Wall-clock timeout:** 6 hours minimum from cycle start.'
        ) `
        -Failure 'AGENTS.md is missing the 6-hour Codex wall-clock limit.'

    Assert-Failure `
        -ClaudeContent $strClaudeContent.Replace('**Maximum rounds:** 80', '**Maximum rounds:** 80,000') `
        -Failure 'CLAUDE.md is missing the 80-round Claude limit.'

    Assert-Failure `
        -ClaudeContent $strClaudeContent.Replace(
            '**Wall-clock timeout:** 6 hours from loop start.',
            '**Wall-clock timeout:** 6 hours minimum from loop start.'
        ) `
        -Failure 'CLAUDE.md is missing the 6-hour Claude wall-clock limit.'

    & $scriptblockAssertLocalValidationIdentity
    Write-Output 'Agent-instruction mutation self-tests passed.'
    #endregion Mutation self-tests
}
