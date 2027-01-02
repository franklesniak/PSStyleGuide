# .SYNOPSIS
# Runs the extracted metadata and bounded-input self-tests.
#
# .DESCRIPTION
# Validates local PR-base dispatch, metadata arithmetic, endpoint handling,
# bounded input readers and linked-path rejection with functions loaded by
# Test-AgentInstructions.ps1.
#
# .PARAMETER RuntimeContext
# The shared runtime state supplied by the validator through the child-script boundary.
#
# .PARAMETER RepositoryRootPath
# The absolute path of the repository that supplies Git and document fixtures.
#
# .PARAMETER Revision
# The exact Git commit used as an authenticated endpoint fixture.
#
# .PARAMETER MaximumBytes
# The maximum permitted byte count for bounded Git path reads.
#
# .PARAMETER MaximumMetadataUtcDate
# The latest trusted UTC calendar date permitted in metadata fixtures.
#
# .PARAMETER StagedValidatorDigest
# Raw SHA-256 identities for both validator scripts admitted by the parent.
#
# .PARAMETER StagedCandidateEntry
# The exact staged path, mode and object map admitted by the parent validator.
# An unchanged staged companion receives the same map through RuntimeContext.
# Omit both staged inputs for ordinary worktree mode.
#
# .PARAMETER CandidateContainsRatingScale
# Whether the parent validator found the exact rating-scale path in the
# tracked candidate, independently of its governed catalog. When omitted,
# this script uses the admitted paths available from its parent validator.
#
# .PARAMETER AgentSetupContent
# The setup input map already admitted by the parent validator. An ordinary
# invocation uses the parent's shared context when this argument is omitted.
# A standalone fixture without either input uses the bounded setup reader.
# Both routes check the workflow source. A staged run requires the admitted map.
#
# .EXAMPLE
# & ./Test-AgentInstructions.SelfTest.ps1 @hashtableArguments
#
# # Omitting AgentSetupContent uses the shared context or bounded setup reads.
# # Both routes include the existing workflow source check.
# # Throws if any fixture or assertion fails.
#
# .EXAMPLE
# $hashtableArguments = @{
#     RuntimeContext = $hashtableRuntimeContext
#     RepositoryRootPath = $strRepositoryRootPath
#     Revision = $strValidatedRevision
#     MaximumBytes = 1048576
#     MaximumMetadataUtcDate = $strMaximumMetadataUtcDate
#     AgentSetupContent = $hashtableParentAdmittedSetup
#     CandidateContainsRatingScale = $boolCandidateContainsRatingScale
# }
# & ./Test-AgentInstructions.SelfTest.ps1 @hashtableArguments
#
# # Output: none when the complete self-test suite passes.
# # Uses the shared runtime context and the authenticated fixture revision.
#
# .INPUTS
# None. This script does not accept pipeline input.
#
# .OUTPUTS
# None. The script throws when a self-test fails.
#
# .NOTES
# Positional parameters are not supported.
#
# Version: 2.0.20261231.0

[CmdletBinding(PositionalBinding = $false)]
[OutputType([void])]
param(
    [Parameter(Mandatory)][hashtable] $RuntimeContext,
    [Parameter(Mandatory)][string] $RepositoryRootPath,
    [Parameter(Mandatory)][string] $Revision,
    [Parameter(Mandatory)]
    [ValidateRange(1, 2147483646)]
    [int] $MaximumBytes,
    [Parameter(Mandatory)]
    [ValidatePattern('^\d{4}-\d{2}-\d{2}$')]
    [string] $MaximumMetadataUtcDate,
    [Parameter()][bool] $CandidateContainsRatingScale = (Test-OrdinalStringArrayMembership `
        -Value $arrTrackedRepositoryPaths -Candidate 'docs/reader-skill-rating-scale.md'),
    [Parameter()][hashtable] $AgentSetupContent,
    [Parameter()][AllowNull()][AllowEmptyCollection()]
    [Collections.Generic.SortedDictionary[string, pscustomobject]] $StagedCandidateEntry,
    [Parameter()][Collections.Generic.Dictionary[string, string]] $StagedValidatorDigest
)

Set-StrictMode -Version Latest
$hashtableRuntimeContext = $RuntimeContext
if (-not $PSBoundParameters.ContainsKey('StagedCandidateEntry') -and
    $RuntimeContext.ContainsKey('AdmittedSelfTestStagedEntry')) {
    $StagedCandidateEntry = $RuntimeContext.AdmittedSelfTestStagedEntry
    $StagedValidatorDigest = $RuntimeContext.AdmittedSelfTestStagedValidatorDigest
}
$arrSelfTestGitRedirectionVariableNames = @(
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
$scriptBlockHasExactGitEnvironmentNameSet = {
    param(
        [string[]] $CandidateNames,
        [string[]] $ExpectedNames
    )

    $setCandidateNames = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    foreach ($strCandidateName in $CandidateNames) {
        [void]($setCandidateNames.Add($strCandidateName))
    }
    if ($setCandidateNames.Count -ne $ExpectedNames.Count) {
        return $false
    }
    foreach ($strExpectedName in $ExpectedNames) {
        if (-not $setCandidateNames.Contains($strExpectedName)) {
            return $false
        }
    }
    return $true
}
$strComposedAccent = [string][char]0x00E9
$strDecomposedAccent = 'e' + [char]0x0301
$setOrdinalStringProbe = [Collections.Generic.HashSet[string]]::new(
    [string[]]@($strDecomposedAccent),
    [StringComparer]::Ordinal
)
if ($setOrdinalStringProbe.Contains($strComposedAccent)) {
    throw 'Ordinal string membership accepted canonically equivalent text.'
}
$arrRuntimeGitRedirectionVariableNames = [string[]]$hashtableRuntimeContext.ValidatorGitEnvironmentVariableNames
if (-not (& $scriptBlockHasExactGitEnvironmentNameSet `
            -CandidateNames $arrRuntimeGitRedirectionVariableNames `
            -ExpectedNames $arrSelfTestGitRedirectionVariableNames)) {
    throw 'The validator Git environment-name inventory differs from the independent expected set.'
}
$arrDeliberatelyOmittedGitEnvironmentNames = @(
    $arrSelfTestGitRedirectionVariableNames | Where-Object {
        -not [string]::Equals([string]$_, 'GIT_DIR', [StringComparison]::Ordinal)
    }
)
if (& $scriptBlockHasExactGitEnvironmentNameSet `
        -CandidateNames $arrDeliberatelyOmittedGitEnvironmentNames `
        -ExpectedNames $arrSelfTestGitRedirectionVariableNames) {
    throw 'The validator Git environment-name assertion accepted a deliberately omitted variable.'
}
$boolSelfTestLinuxPlatform = [bool]$hashtableRuntimeContext.LinuxPlatform
$arrSelfTestGitEnvironmentProbeNames = @(
    $arrSelfTestGitRedirectionVariableNames + 'GIT_TRACE_CODEX_SELFTEST_PROBE'
)
$arrPresentSelfTestGitEnvironmentNames = @(
    Get-ValidatorGitEnvironmentVariable `
        -KnownVariableName $arrSelfTestGitRedirectionVariableNames `
        -LinuxHost:$boolSelfTestLinuxPlatform
)
if ($arrPresentSelfTestGitEnvironmentNames.Count -gt 0) {
    throw (
        'Self-test requires unset Git repository, storage, graft, configuration and trace variables: ' +
        ($arrPresentSelfTestGitEnvironmentNames -join ', ')
    )
}
foreach ($strProbeGitVariableName in $arrSelfTestGitEnvironmentProbeNames) {
    $strPriorProbeGitVariableValue = [Environment]::GetEnvironmentVariable(
        $strProbeGitVariableName, 'Process')
    $boolGitEnvironmentGuardRejected = $false
    try {
        [Environment]::SetEnvironmentVariable(
            $strProbeGitVariableName,
            'codex-selftest-environment-guard-probe',
            'Process')
        $arrPresentSelfTestGitEnvironmentNames = @(
            Get-ValidatorGitEnvironmentVariable `
                -KnownVariableName $arrSelfTestGitRedirectionVariableNames `
                -LinuxHost:$boolSelfTestLinuxPlatform
        )
        $setPresentSelfTestGitEnvironmentNames = [Collections.Generic.HashSet[string]]::new(
            [string[]]$arrPresentSelfTestGitEnvironmentNames,
            [StringComparer]::Ordinal
        )
        $boolGitEnvironmentGuardRejected = $setPresentSelfTestGitEnvironmentNames.Contains(
            $strProbeGitVariableName
        )
        if (-not $boolGitEnvironmentGuardRejected) {
            throw "The self-test Git environment guard ignored $strProbeGitVariableName."
        }
    } finally {
        if ($null -eq $strPriorProbeGitVariableValue) {
            [Environment]::SetEnvironmentVariable(
                $strProbeGitVariableName,
                [System.Management.Automation.Language.NullString]::Value,
                'Process')
        } else {
            [Environment]::SetEnvironmentVariable(
                $strProbeGitVariableName,
                $strPriorProbeGitVariableValue,
                'Process')
        }
    }
}

$strPriorEnvironmentKeysValue = [Environment]::GetEnvironmentVariable('Keys', 'Process')
$strPriorGitTraceValue = [Environment]::GetEnvironmentVariable('GIT_TRACE', 'Process')
try {
    [Environment]::SetEnvironmentVariable('Keys', 'shadow', 'Process')
    [Environment]::SetEnvironmentVariable('GIT_TRACE', '1', 'Process')
    $arrKeysCollisionProbe = @(
        Get-ValidatorGitEnvironmentVariable `
            -KnownVariableName $arrSelfTestGitRedirectionVariableNames `
            -LinuxHost:$boolSelfTestLinuxPlatform
    )
    if (-not (Test-OrdinalStringArrayMembership -Value $arrKeysCollisionProbe -Candidate 'GIT_TRACE')) {
        throw 'An environment variable named Keys hid a Git trace variable.'
    }
} finally {
    $objRestoreEnvironmentKeysValue = if ($null -eq $strPriorEnvironmentKeysValue) {
        [System.Management.Automation.Language.NullString]::Value
    } else {
        $strPriorEnvironmentKeysValue
    }
    [Environment]::SetEnvironmentVariable('Keys', $objRestoreEnvironmentKeysValue, 'Process')
    $objRestoreGitTraceValue = if ($null -eq $strPriorGitTraceValue) {
        [System.Management.Automation.Language.NullString]::Value
    } else {
        $strPriorGitTraceValue
    }
    [Environment]::SetEnvironmentVariable('GIT_TRACE', $objRestoreGitTraceValue, 'Process')
}

$strPriorGitGlobalConfiguration = [Environment]::GetEnvironmentVariable(
    'GIT_CONFIG_GLOBAL', 'Process')
$strPriorGitNoSystemConfiguration = [Environment]::GetEnvironmentVariable(
    'GIT_CONFIG_NOSYSTEM', 'Process')
try {
    [Environment]::SetEnvironmentVariable('GIT_CONFIG_GLOBAL', '/dev/null', 'Process')
    [Environment]::SetEnvironmentVariable('GIT_CONFIG_NOSYSTEM', '1', 'Process')
    $arrPresentSelfTestGitEnvironmentNames = @(
        Get-ValidatorGitEnvironmentVariable `
            -KnownVariableName $arrSelfTestGitRedirectionVariableNames `
            -LinuxHost:$true
    )
    $setPresentSelfTestGitEnvironmentNames = [Collections.Generic.HashSet[string]]::new(
        [string[]]$arrPresentSelfTestGitEnvironmentNames,
        [StringComparer]::Ordinal
    )
    if ($setPresentSelfTestGitEnvironmentNames.Contains('GIT_CONFIG_GLOBAL') -or
        $setPresentSelfTestGitEnvironmentNames.Contains('GIT_CONFIG_NOSYSTEM')) {
        throw 'The exact Linux no-global/no-system Git configuration pair was rejected.'
    }

    $arrPresentSelfTestGitEnvironmentNames = @(
        Get-ValidatorGitEnvironmentVariable `
            -KnownVariableName $arrSelfTestGitRedirectionVariableNames
    )
    $setPresentSelfTestGitEnvironmentNames = [Collections.Generic.HashSet[string]]::new(
        [string[]]$arrPresentSelfTestGitEnvironmentNames,
        [StringComparer]::Ordinal
    )
    if (-not $setPresentSelfTestGitEnvironmentNames.Contains('GIT_CONFIG_GLOBAL') -or
        -not $setPresentSelfTestGitEnvironmentNames.Contains('GIT_CONFIG_NOSYSTEM')) {
        throw 'The Linux no-config pair was incorrectly permitted on a non-Linux host.'
    }

    [Environment]::SetEnvironmentVariable(
        'GIT_CONFIG_NOSYSTEM',
        [System.Management.Automation.Language.NullString]::Value,
        'Process')
    $arrPresentSelfTestGitEnvironmentNames = @(
        Get-ValidatorGitEnvironmentVariable `
            -KnownVariableName $arrSelfTestGitRedirectionVariableNames `
            -LinuxHost:$true
    )
    $setPresentSelfTestGitEnvironmentNames = [Collections.Generic.HashSet[string]]::new(
        [string[]]$arrPresentSelfTestGitEnvironmentNames,
        [StringComparer]::Ordinal
    )
    if (-not $setPresentSelfTestGitEnvironmentNames.Contains('GIT_CONFIG_GLOBAL') -or
        $setPresentSelfTestGitEnvironmentNames.Contains('GIT_CONFIG_NOSYSTEM')) {
        throw 'GIT_CONFIG_GLOBAL was incorrectly permitted without the exact Linux pair.'
    }

    [Environment]::SetEnvironmentVariable(
        'GIT_CONFIG_GLOBAL',
        [System.Management.Automation.Language.NullString]::Value,
        'Process')
    [Environment]::SetEnvironmentVariable('GIT_CONFIG_NOSYSTEM', '1', 'Process')
    $arrPresentSelfTestGitEnvironmentNames = @(
        Get-ValidatorGitEnvironmentVariable `
            -KnownVariableName $arrSelfTestGitRedirectionVariableNames `
            -LinuxHost:$true
    )
    $setPresentSelfTestGitEnvironmentNames = [Collections.Generic.HashSet[string]]::new(
        [string[]]$arrPresentSelfTestGitEnvironmentNames,
        [StringComparer]::Ordinal
    )
    if ($setPresentSelfTestGitEnvironmentNames.Contains('GIT_CONFIG_GLOBAL') -or
        -not $setPresentSelfTestGitEnvironmentNames.Contains('GIT_CONFIG_NOSYSTEM')) {
        throw 'GIT_CONFIG_NOSYSTEM was incorrectly permitted without the exact Linux pair.'
    }

    [Environment]::SetEnvironmentVariable('GIT_CONFIG_GLOBAL', '/tmp/codex-selftest-config', 'Process')
    $arrPresentSelfTestGitEnvironmentNames = @(
        Get-ValidatorGitEnvironmentVariable `
            -KnownVariableName $arrSelfTestGitRedirectionVariableNames `
            -LinuxHost:$true
    )
    $setPresentSelfTestGitEnvironmentNames = [Collections.Generic.HashSet[string]]::new(
        [string[]]$arrPresentSelfTestGitEnvironmentNames,
        [StringComparer]::Ordinal
    )
    if (-not $setPresentSelfTestGitEnvironmentNames.Contains('GIT_CONFIG_GLOBAL')) {
        throw 'The Linux Git configuration exception accepted an arbitrary global config path.'
    }
} finally {
    $objGitGlobalConfigurationRestoreValue = if ($null -eq $strPriorGitGlobalConfiguration) {
        [System.Management.Automation.Language.NullString]::Value
    } else {
        $strPriorGitGlobalConfiguration
    }
    [Environment]::SetEnvironmentVariable(
        'GIT_CONFIG_GLOBAL', $objGitGlobalConfigurationRestoreValue, 'Process')
    $objGitNoSystemConfigurationRestoreValue = if ($null -eq $strPriorGitNoSystemConfiguration) {
        [System.Management.Automation.Language.NullString]::Value
    } else {
        $strPriorGitNoSystemConfiguration
    }
    [Environment]::SetEnvironmentVariable(
        'GIT_CONFIG_NOSYSTEM', $objGitNoSystemConfigurationRestoreValue, 'Process')
}

$arrPresentSelfTestGitEnvironmentNames = @(
    Get-ValidatorGitEnvironmentVariable `
        -KnownVariableName $arrSelfTestGitRedirectionVariableNames `
        -LinuxHost:$boolSelfTestLinuxPlatform
)
if ($arrPresentSelfTestGitEnvironmentNames.Count -gt 0) {
    throw 'The self-test Git environment probe did not restore its process values.'
}

function Assert-GitGraftPathOutputSelfTest {
    # .SYNOPSIS
    # Checks strict parsing of Git's graft-path output.
    #
    # .DESCRIPTION
    # Confirms that one absolute LF-terminated output record is accepted and
    # malformed, relative, unterminated, or multiple records fail closed.
    #
    # .PARAMETER RepositoryRootPath
    # The absolute repository path used to build an absolute path fixture.
    #
    # .EXAMPLE
    # Assert-GitGraftPathOutputSelfTest -RepositoryRootPath $strRepositoryRootPath
    #
    # # Accepts one absolute Git path record, including spaces in the path.
    # # Rejects output that could name a different graft file.
    #
    # .EXAMPLE
    # Assert-GitGraftPathOutputSelfTest @hashtableArguments
    #
    # # Exercises empty, relative, unterminated, and multiple-record output.
    # # Performs no filesystem writes.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. Throws if an invalid path record is accepted.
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
        [ValidateNotNullOrEmpty()]
        [string] $RepositoryRootPath
    )

    $objUtf8Encoding = [Text.UTF8Encoding]::new($false, $true)
    $strExpectedFrameFailure = 'Git did not return one nonempty LF-terminated graft path.'
    $strExpectedRecordFailure = 'Git returned multiple graft-path records or an embedded line break.'
    $strExpectedGitGraftPath = [IO.Path]::GetFullPath(
        (Join-Path $RepositoryRootPath 'grafts with spaces'))
    $arrValidGitGraftPathOutput = $objUtf8Encoding.GetBytes($strExpectedGitGraftPath + "`n")
    $strParsedGitGraftPath = ConvertFrom-GitGraftPathOutput `
        -OutputBytes $arrValidGitGraftPathOutput
    if (-not [string]::Equals(
            $strParsedGitGraftPath, $strExpectedGitGraftPath, [StringComparison]::Ordinal)) {
        throw 'Git graft-path output did not preserve one absolute path record.'
    }
    $arrInvalidGitGraftPathOutput = @(
        @{
            Name = 'multiple path records'
            Expected = $strExpectedRecordFailure
            Bytes = $objUtf8Encoding.GetBytes("$strExpectedGitGraftPath`nsecond-path`n")
        },
        @{
            Name = 'relative path'
            Expected = 'Git returned an empty or non-absolute graft path.'
            Bytes = $objUtf8Encoding.GetBytes("relative/info/grafts`n")
        },
        @{
            Name = 'empty path'
            Expected = $strExpectedFrameFailure
            Bytes = $objUtf8Encoding.GetBytes("`n")
        },
        @{
            Name = 'invalid UTF-8'
            Expected = 'Git graft path must contain valid UTF-8 without a BOM.'
            Bytes = [byte[]]@(255, 10)
        },
        @{
            Name = 'CRLF-terminated record'
            Expected = $strExpectedRecordFailure
            Bytes = $objUtf8Encoding.GetBytes("$strExpectedGitGraftPath`r`n")
        },
        @{
            Name = 'unterminated path'
            Expected = $strExpectedFrameFailure
            Bytes = $objUtf8Encoding.GetBytes($strExpectedGitGraftPath)
        }
    )
    $arrInvalidUnicodeGraftPathOutput = @(
        foreach ($intLineBreakCharacter in @(11, 12, 133, 8232, 8233)) {
            $strSeparatedGitGraftPath = $strExpectedGitGraftPath + [char]$intLineBreakCharacter + 'second-path'
            @{
                Name = "embedded Unicode line break $intLineBreakCharacter"
                Expected = $strExpectedRecordFailure
                Bytes = $objUtf8Encoding.GetBytes($strSeparatedGitGraftPath + "`n")
            }
        }
    )
    $arrInvalidGitGraftPathOutput += $arrInvalidUnicodeGraftPathOutput
    foreach ($hashtableInvalidOutput in $arrInvalidGitGraftPathOutput) {
        $boolGitGraftPathOutputRejected = $false
        try {
            $null = ConvertFrom-GitGraftPathOutput -OutputBytes $hashtableInvalidOutput.Bytes -ErrorAction Stop
        } catch {
            if (-not [string]::Equals(
                    $_.Exception.Message,
                    $hashtableInvalidOutput.Expected,
                    [StringComparison]::Ordinal
                )) {
                throw
            }
            $boolGitGraftPathOutputRejected = $true
        }
        if (-not $boolGitGraftPathOutputRejected) {
            throw "The graft-path parser accepted $($hashtableInvalidOutput.Name)."
        }
    }
}

function Assert-ParserJsonConversionSelfTest {
    # .SYNOPSIS
    # Checks native Markdown conversion against the original strict decoder.
    #
    # .DESCRIPTION
    # Compares exact types, property names and values, type names and array
    # elements. Object property order is immaterial. The object fixtures
    # establish when both decoders must return properties or an empty object.
    # Refusal cases require no partial output from either conversion path.
    #
    # .EXAMPLE
    # Assert-ParserJsonConversionSelfTest
    #
    # # Throws if the structural opt-in changes the JSON contract.
    #
    # .EXAMPLE
    # $arrParserFixtureOutput = @(Assert-ParserJsonConversionSelfTest)
    # $arrParserFixtureOutput.Count
    #
    # # Returns 0 after success. Matching decoded results are inspected internally.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. A failed contract throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - Not a public interface. Parameters, return
    # shape, and positional contract can change without notice.
    # Positional parameters are disabled for internal callers.
    # Version: 1.1.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param()

    $scriptBlockCompare = {
        param($Expected, $Actual, [switch] $ExpectEmptyObject)
        if ($ExpectEmptyObject -and ($Expected -isnot [pscustomobject] -or $Actual -isnot [pscustomobject])) {
            throw 'JSON conversion must return an object for the empty object fixture.'
        }
        if ($null -eq $Expected) {
            if ($null -ne $Actual) {
                throw 'JSON conversion changed a null value.'
            }
            return
        }
        if ($null -eq $Actual -or $Expected.GetType() -ne $Actual.GetType()) {
            throw 'JSON conversion changed a value type.'
        }
        if ($Expected -is [array]) {
            if ($Expected.Count -ne $Actual.Count) {
                throw 'JSON conversion changed array cardinality.'
            }
            for ($intIndex = 0; $intIndex -lt $Expected.Count; $intIndex++) {
                & $scriptBlockCompare -Expected $Expected[$intIndex] -Actual $Actual[$intIndex]
            }
        } elseif ($Expected -is [pscustomobject]) {
            $arrExpectedProperties = @($Expected.PSObject.Properties)
            $arrActualProperties = @($Actual.PSObject.Properties)
            $arrExpectedTypeNames = $Expected.PSObject.TypeNames
            $arrActualTypeNames = $Actual.PSObject.TypeNames
            if ($arrExpectedTypeNames.Count -eq 0 -or $arrActualTypeNames.Count -eq 0 -or
                $arrExpectedProperties.Count -ne $arrActualProperties.Count -or
                $arrExpectedTypeNames.Count -ne $arrActualTypeNames.Count) {
                throw 'JSON conversion changed object properties or type names.'
            }
            for ($intIndex = 0; $intIndex -lt $arrExpectedTypeNames.Count; $intIndex++) {
                if (-not [string]::Equals($arrExpectedTypeNames[$intIndex],
                        $arrActualTypeNames[$intIndex], [StringComparison]::Ordinal)) {
                    throw 'JSON conversion changed object type names.'
                }
            }
            if ($ExpectEmptyObject) {
                if ($arrExpectedProperties.Count -ne 0 -or $arrActualProperties.Count -ne 0) {
                    throw 'JSON conversion must return no properties for the empty object fixture.'
                }
                return
            }
            if ($arrExpectedProperties.Count -eq 0 -or $arrActualProperties.Count -eq 0) {
                throw 'JSON conversion must return properties for a nonempty object fixture.'
            }
            $dictionaryActualValues = [Collections.Generic.Dictionary[string, object]]::new(
                [StringComparer]::Ordinal)
            foreach ($objActualProperty in $arrActualProperties) {
                $dictionaryActualValues.Add($objActualProperty.Name, $objActualProperty.Value)
            }
            foreach ($objExpectedProperty in $arrExpectedProperties) {
                if (-not $dictionaryActualValues.ContainsKey($objExpectedProperty.Name)) {
                    throw 'JSON conversion changed property names.'
                }
                & $scriptBlockCompare -Expected $objExpectedProperty.Value `
                    -Actual $dictionaryActualValues[$objExpectedProperty.Name]
            }
        } elseif ($Expected -is [string]) {
            if (-not [string]::Equals($Expected, $Actual, [StringComparison]::Ordinal)) {
                throw 'JSON conversion changed a string value.'
            }
        } elseif ($Expected -is [double]) {
            if ([BitConverter]::DoubleToInt64Bits($Expected) -ne [BitConverter]::DoubleToInt64Bits($Actual)) {
                throw 'JSON conversion changed a floating-point value.'
            }
        } elseif ($Expected -cne $Actual) {
            throw 'JSON conversion changed a scalar value.'
        }
    }
    & $scriptBlockCompare -Expected ([pscustomobject][ordered]@{ First = 1; Second = $null }) `
        -Actual ([pscustomobject][ordered]@{ Second = $null; First = 1 })
    $arrValidJson = @(
        '{}',
        '{"z":[],"a":[null],"nested":[[1],[],[null]],"object":{"b":true,"a":false}}',
        '{"a":null,"b":1,"c":1.0,"d":-0.0,"e":-9223372036854775808,"f":9223372036854775807,"g":9223372036854775808,"h":1e-300}',
        '{"value":"2026-10-29T23:59:59.123456789+05:45","newline":"a\nb","unicode":"\u00e9\ud83d\ude03"}',
        '{"PSTypeName":"StyleGuide.JsonFixture","value":1}',
        '{"nested":[{"pstypename":"StyleGuide.NestedFixture","value":null}]}',
        '{"PSTypeName":null}', '{"PSTypeName":17}', '{"PSTypeName":[1,2]}',
        '{"Count":1,"Length":2,"value":3}',
        ('{"a":' + ('[' * 63) + '1' + (']' * 63) + '}')
    )
    foreach ($strContent in $arrValidJson) {
        $objExpected = ConvertFrom-ParserJsonContext -Content $strContent -MaximumBytes 16384
        $objActual = ConvertFrom-ParserJsonContext -Content $strContent -MaximumBytes 16384 `
            -UseNativeStructuralConversion
        if ($objExpected -isnot [pscustomobject] -or $objActual -isnot [pscustomobject]) {
            throw 'Both decoders must return an object for a JSON object fixture.'
        }
        $boolExpectEmptyObject = [string]::Equals($strContent, '{}', [StringComparison]::Ordinal)
        & $scriptBlockCompare -Expected $objExpected -Actual $objActual -ExpectEmptyObject:$boolExpectEmptyObject
    }
    $strBoundaryContent = '{"text":"' + [char]0x00e9 + '"}'
    $intExactBytes = [Text.Encoding]::UTF8.GetByteCount($strBoundaryContent)
    foreach ($boolNative in @($false, $true)) {
        $objBoundary = ConvertFrom-ParserJsonContext -Content $strBoundaryContent `
            -MaximumBytes $intExactBytes -UseNativeStructuralConversion:$boolNative
        if (-not [string]::Equals($objBoundary.text, [string][char]0x00e9, [StringComparison]::Ordinal)) {
            throw 'JSON conversion changed exact-boundary Unicode text.'
        }
        $objBoundaryFailure = $null
        try {
            $null = ConvertFrom-ParserJsonContext -ErrorAction Stop -Content $strBoundaryContent `
                -MaximumBytes ($intExactBytes - 1) -UseNativeStructuralConversion:$boolNative
        } catch {
            $objBoundaryFailure = $_
        }
        if ($null -eq $objBoundaryFailure -or
            -not [string]::Equals($objBoundaryFailure.Exception.Message,
                'The parser returned oversized JSON context.', [StringComparison]::Ordinal)) {
            throw 'JSON conversion lost its exact UTF-8 byte bound.'
        }
    }
    $strValidScalar = [char]::ConvertFromUtf32(65536)
    foreach ($boolNative in @($false, $true)) {
        $objScalar = ConvertFrom-ParserJsonContext -Content '{"\uD800\uDC00":"\uD800\uDC00"}' `
            -MaximumBytes 4096 -UseNativeStructuralConversion:$boolNative
        $arrScalarProperties = @($objScalar.PSObject.Properties)
        if ($arrScalarProperties.Count -ne 1 -or
            -not [string]::Equals($arrScalarProperties[0].Name, $strValidScalar, [StringComparison]::Ordinal) -or
            -not [string]::Equals($arrScalarProperties[0].Value, $strValidScalar, [StringComparison]::Ordinal)) {
            throw 'JSON conversion changed a valid escaped surrogate pair.'
        }
        foreach ($strMalformed in @('{"\uD800":1}', '{"a":"\uD800"}')) {
            $listRefusedOutput = [Collections.Generic.List[object]]::new()
            $objUnicodeFailure = $null
            try {
                ConvertFrom-ParserJsonContext -ErrorAction Stop -Content $strMalformed -MaximumBytes 4096 `
                    -UseNativeStructuralConversion:$boolNative | ForEach-Object -ErrorAction Stop {
                        $listRefusedOutput.Add($_)
                    }
            } catch [IO.InvalidDataException] {
                $objUnicodeFailure = $_.Exception
            }
            if ($null -eq $objUnicodeFailure -or $listRefusedOutput.Count -ne 0 -or
                -not [string]::Equals($objUnicodeFailure.Message,
                    'The parser returned invalid JSON Unicode.', [StringComparison]::Ordinal)) {
                throw 'JSON conversion lost the invalid Unicode classification or emitted partial output.'
            }
        }
    }

    # Some reserved names are rejected by PowerShell itself. Preserve that result,
    # as well as successful special-name casts, without inventing an admission rule.
    foreach ($strName in @('PSObject', 'PSBase', 'PSAdapted', 'PSExtended', 'PSTypeNames')) {
        $strContent = '{"first":1,"nested":{"' + $strName + '":"value"},"last":2}'
        $objExpected = $null
        $objExpectedFailure = $null
        $objActual = $null
        $objActualFailure = $null
        try {
            $objExpected = ConvertFrom-ParserJsonContext -ErrorAction Stop -Content $strContent -MaximumBytes 4096
        } catch {
            $objExpectedFailure = $_
        }
        try {
            $objActual = ConvertFrom-ParserJsonContext -ErrorAction Stop -Content $strContent -MaximumBytes 4096 `
                -UseNativeStructuralConversion
        } catch {
            $objActualFailure = $_
        }
        if (($null -eq $objExpectedFailure) -ne ($null -eq $objActualFailure)) {
            throw 'JSON conversion changed reserved-name acceptance.'
        }
        if ($null -ne $objExpectedFailure) {
            if (-not [string]::Equals($objExpectedFailure.Exception.Message,
                    $objActualFailure.Exception.Message, [StringComparison]::Ordinal)) {
                throw 'JSON conversion changed reserved-name failure.'
            }
        } else {
            & $scriptBlockCompare -Expected $objExpected -Actual $objActual
        }
    }
    foreach ($strContent in @(
            '', '[]', 'null', 'true', '1', '"text"',
            '{"":1}', '{"a":1,"a":2}', '{"a":1,"A":2}', '{"a":1,"\u0061":2}',
            '{"items":[{"a":1,"A":2}]}', '{"items":[{"":1}]}',
            '{"first":1,"nested":{"PSTypeName":"Fixture","a":1,"A":2}}',
            '{"first":1,"last":1e400}', '{"first":1,"last":-1e400}',
            '{"a":NaN}', '{"a":Infinity}', '{"a":1,}', '{"a":/*comment*/1}',
            ('{"a":' + ('[' * 64) + '1' + (']' * 64) + '}'),
            ('{"a":"' + ('x' * 4096) + '"}')
        )) {
        $strExpectedFailure = $null
        foreach ($boolNative in @($false, $true)) {
            $listOutput = [Collections.Generic.List[object]]::new()
            $objFailure = $null
            try {
                ConvertFrom-ParserJsonContext -ErrorAction Stop -Content $strContent -MaximumBytes 4096 `
                    -UseNativeStructuralConversion:$boolNative | ForEach-Object -ErrorAction Stop {
                        $listOutput.Add($_)
                    }
            } catch {
                $objFailure = $_
            }
            if ($null -eq $objFailure -or $listOutput.Count -ne 0) {
                throw 'JSON conversion accepted invalid input or emitted partial output.'
            }
            if (-not $boolNative) {
                $strExpectedFailure = $objFailure.Exception.Message
            } elseif (-not [string]::Equals(
                    $objFailure.Exception.Message, $strExpectedFailure, [StringComparison]::Ordinal)) {
                throw 'JSON conversion changed a strict decoder failure.'
            }
        }
    }
}


function Assert-MarkdownStringArrayContextSelfTest {
    # .SYNOPSIS
    # Checks admission and typed output for all six Markdown string arrays.
    #
    # .DESCRIPTION
    # Delegates to the real parser before changing one raw field per case.
    # Requires explicit valid and invalid outcomes, no partial output on refusal,
    # and exact string-array types and values. Nonstring elements, including
    # null, are refused in prose blocks, table cells and top-level list items.
    #
    # .EXAMPLE
    # Assert-MarkdownStringArrayContextSelfTest
    #
    # # Throws if a string-array shortcut changes context admission or output.
    #
    # .EXAMPLE
    # $arrFixtureOutput = @(Assert-MarkdownStringArrayContextSelfTest)
    # $arrFixtureOutput.Count
    #
    # # Returns 0 after the valid empty, singleton, and larger string arrays pass the internal checks.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. A changed result or an unexpected parser fixture throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.1.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param()

    $scriptBlockActualParser = ${function:Invoke-MarkdownParserProcess}
    $hashtableFixture = @{ Family = ''; Field = ''; Json = ''; Remove = $false; Mutate = $false; Processes = 0 }
    function Invoke-MarkdownParserProcess {
        # .SYNOPSIS
        # Changes one string-array field after a fresh real parser call.
        #
        # .DESCRIPTION
        # Forwards the real result unless mutation is enabled. When enabled,
        # returns a fresh fixture result with the selected output mutation and retains
        # AttemptCount. This wrapper is function-local.
        #
        # .PARAMETER StartInfo
        # The validated process start information passed to the real parser.
        #
        # .PARAMETER Content
        # The original Markdown fixture passed unchanged to the real parser.
        #
        # .EXAMPLE
        # $hashtableFixture.Mutate = $false
        # $objResult = Invoke-MarkdownParserProcess -StartInfo $objStartInfo -Content $strMarkdown
        #
        # # Output and AttemptCount equal the values returned by the real parser.
        #
        # .EXAMPLE
        # $hashtableFixture.Mutate = $true
        # $objResult = Invoke-MarkdownParserProcess -StartInfo $objStartInfo -Content $strMarkdown
        #
        # # For a prepared replacement or removal case, Output contains the
        # # modified JSON and AttemptCount retains the real parser's value.
        #
        # .INPUTS
        # None. No pipeline input.
        #
        # .OUTPUTS
        # [pscustomobject] The real result with Output ([string]), original
        # parser text or JSON after the selected mutation, and AttemptCount
        # ([int]), 1 or 2 as reported by the real parser. Parser or fixture
        # failures throw.
        #
        # .NOTES
        # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
        # Parameters, return shape, and positional contract can change without notice.
        # Positional parameters are disabled; internal callers use named arguments.
        # Version: 1.0.20261230.0
        [CmdletBinding(PositionalBinding = $false)]
        [OutputType([pscustomobject])]
        param(
            [Parameter(Mandatory)][Diagnostics.ProcessStartInfo] $StartInfo,
            [Parameter(Mandatory)][AllowEmptyString()][string] $Content
        )

        $objProcessResult = & $scriptBlockActualParser -ErrorAction Stop -StartInfo $StartInfo -Content $Content
        $hashtableFixture.Processes++
        if (-not $hashtableFixture.Mutate) {
            return $objProcessResult
        }
        $hashtableRawContext = $objProcessResult.Output | ConvertFrom-Json -ErrorAction Stop -AsHashtable
        $arrSelectedRecords = $hashtableRawContext[$hashtableFixture.Family]
        if ($null -eq $arrSelectedRecords -or $arrSelectedRecords.Count -eq 0 -or
            $arrSelectedRecords -isnot [array]) {
            throw 'The real parser fixture lacks the selected record family.'
        }
        $hashtableRecord = $arrSelectedRecords[0]
        if ($hashtableFixture.Family -ceq 'tableRows') {
            if ($hashtableRecord -isnot [Collections.IDictionary] -or -not $hashtableRecord.Contains('cells')) {
                throw 'The real parser fixture lacks a table row with cells.'
            }
            $arrCells = $hashtableRecord.cells
            if ($null -eq $arrCells -or $arrCells.Count -eq 0 -or $arrCells -isnot [array]) {
                throw 'The real parser fixture lacks a table cell.'
            }
            $hashtableRecord = $arrCells[0]
        }
        if ($hashtableRecord -isnot [Collections.IDictionary] -or
            -not $hashtableRecord.Contains($hashtableFixture.Field)) {
            throw 'The real parser fixture lacks the selected string-array field.'
        }
        if ($hashtableFixture.Remove) {
            [void]($hashtableRecord.Remove($hashtableFixture.Field))
        } else {
            $objFixtureValue = ConvertFrom-ParserJsonContext -ErrorAction Stop `
                -Content ('{"value":' + $hashtableFixture.Json + '}') -MaximumBytes 4096
            $hashtableRecord[$hashtableFixture.Field] = $objFixtureValue.value
        }
        $strMutatedOutput = ConvertTo-Json -InputObject $hashtableRawContext -ErrorAction Stop -Depth 20 -Compress
        return [pscustomobject]@{
            Output = $strMutatedOutput
            AttemptCount = $objProcessResult.AttemptCount
        }
    }
    $strMarkdown = @(
        '# Title', '', 'Text `code` [link](https://example.invalid).', '',
        '- Item `code` [link](https://example.invalid)', '',
        '| Field | Value |', '| --- | --- |', '| Cell | `code` [link](https://example.invalid) |'
    ) -join "`n"
    $intLineCount = @([regex]::Split($strMarkdown, '\r\n|\r|\n')).Count
    $arrCases = @(
        @{ Name = 'empty'; Json = '[]'; Outcome = 'accept' },
        @{ Name = 'singleton'; Json = '["one"]'; Outcome = 'accept' },
        @{ Name = 'many strings'; Json = '["","one","\u00e9\ud83d\ude03","2026-10-06T23:00:00Z"]'; Outcome = 'accept' },
        @{ Name = 'missing'; Json = ''; Outcome = 'reject' },
        @{ Name = 'null field'; Json = 'null'; Outcome = 'reject' },
        @{ Name = 'scalar string'; Json = '"text"'; Outcome = 'reject' },
        @{ Name = 'scalar number'; Json = '1'; Outcome = 'reject' },
        @{ Name = 'scalar Boolean'; Json = 'true'; Outcome = 'reject' },
        @{ Name = 'object field'; Json = '{}'; Outcome = 'reject' },
        @{ Name = 'nested array'; Json = '[["text"]]'; Outcome = 'reject' },
        @{ Name = 'object element'; Json = '[{}]'; Outcome = 'reject' },
        @{ Name = 'bad first'; Json = '[1,"text"]'; Outcome = 'reject' },
        @{ Name = 'bad last'; Json = '["text",false]'; Outcome = 'reject' },
        @{ Name = 'null element'; Json = '[null]'; Outcome = 'reject' },
        @{ Name = 'null first string'; Json = '[null,"text"]'; Outcome = 'reject' },
        @{ Name = 'null last string'; Json = '["text",null]'; Outcome = 'reject' },
        @{ Name = 'null first number'; Json = '[null,1]'; Outcome = 'reject' },
        @{ Name = 'null last number'; Json = '[1,null]'; Outcome = 'reject' }
    )
    try {
        $strPlainMarkdown = $strMarkdown.Replace('`code`', 'code').Replace(
            '[link](https://example.invalid)', 'link')
        $objPlainContext = Get-MarkdownParseContext -Content $strPlainMarkdown -LineCount $intLineCount
        if ($hashtableFixture.Processes -ne 1) {
            throw 'The plain Markdown fixture lost its fresh parser call.'
        }
        $arrRequiredRecordProperties = @(
            'ProseBlocks', 'TopLevelListItems', 'TableRows', 'TopLevelBlocks', 'Headings'
        )
        foreach ($strArrayName in $arrRequiredRecordProperties) {
            Assert-MarkdownFixtureArrayProperty -Record $objPlainContext -Name $strArrayName `
                -ArrayType ([pscustomobject[]]) -RequireNonempty
        }
        foreach ($objRow in $objPlainContext.TableRows) {
            Assert-MarkdownFixtureArrayProperty -Record $objRow -Name 'Cells' `
                -ArrayType ([pscustomobject[]]) -RequireNonempty
        }
        $arrPlainRecords = @($objPlainContext.ProseBlocks) + @($objPlainContext.TopLevelListItems) +
            @($objPlainContext.TableRows | ForEach-Object {
                $_.Cells
            })
        if ($arrPlainRecords.Count -eq 0) {
            throw 'The plain Markdown fixture returned no combined records.'
        }
        foreach ($objRecord in $arrPlainRecords) {
            foreach ($strField in @('Code', 'Links')) {
                Assert-MarkdownFixtureArrayProperty -Record $objRecord -Name $strField `
                    -ArrayType ([string[]]) -ExpectedCount 0
            }
        }
        $hashtableFixture.Mutate = $true
        foreach ($strFamily in @('proseBlocks', 'tableRows', 'topLevelListItems')) {
            $hashtableFixture.Family = $strFamily
            foreach ($strField in @('code', 'links')) {
                $hashtableFixture.Field = $strField
                foreach ($hashtableCase in $arrCases) {
                    $hashtableFixture.Json = $hashtableCase.Json
                    $hashtableFixture.Remove = $hashtableCase.Name -ceq 'missing'
                    $intPreviousProcesses = $hashtableFixture.Processes
                    $listOutput = [Collections.Generic.List[pscustomobject]]::new()
                    $objFailure = $null
                    try {
                        Get-MarkdownParseContext -ErrorAction Stop -Content $strMarkdown -LineCount $intLineCount |
                            ForEach-Object -ErrorAction Stop {
                                $listOutput.Add($_)
                            }
                    } catch {
                        # Expected refusals are compared below; unrelated failures cannot pass.
                        $objFailure = $_
                    }
                    if (($null -ne $objFailure -and $listOutput.Count -ne 0) -or
                        ($hashtableCase.Outcome -ceq 'accept' -and $null -ne $objFailure) -or
                        ($hashtableCase.Outcome -ceq 'reject' -and $null -eq $objFailure)) {
                        throw ('String-array outcome changed: {0}/{1}/{2}.' -f
                            $strFamily, $strField, $hashtableCase.Name)
                    }
                    if ($null -eq $objFailure) {
                        if ($listOutput.Count -ne 1) {
                            throw 'String-array context lost its single output.'
                        }
                        $objContext = $listOutput[0]
                        foreach ($strArrayName in $arrRequiredRecordProperties) {
                            Assert-MarkdownFixtureArrayProperty -Record $objContext -Name $strArrayName `
                                -ArrayType ([pscustomobject[]]) -RequireNonempty
                        }
                        foreach ($strArrayName in @('CodeBlockRanges', 'LevelTwoHeadings')) {
                            Assert-MarkdownFixtureArrayProperty -Record $objContext -Name $strArrayName `
                                -ArrayType ([pscustomobject[]])
                        }
                        $arrContextListAndProse = @($objContext.ProseBlocks) + @($objContext.TopLevelListItems)
                        if ($arrContextListAndProse.Count -eq 0) {
                            throw 'The Markdown fixture returned no combined prose or list records.'
                        }
                        foreach ($objRecord in $arrContextListAndProse) {
                            foreach ($strProperty in @('Code', 'Links')) {
                                Assert-MarkdownFixtureArrayProperty -Record $objRecord -Name $strProperty `
                                    -ArrayType ([string[]])
                            }
                        }
                        foreach ($objRow in $objContext.TableRows) {
                            Assert-MarkdownFixtureArrayProperty -Record $objRow -Name 'Cells' `
                                -ArrayType ([pscustomobject[]]) -RequireNonempty
                            foreach ($objCell in $objRow.Cells) {
                                foreach ($strProperty in @('Code', 'Links')) {
                                    Assert-MarkdownFixtureArrayProperty -Record $objCell -Name $strProperty `
                                        -ArrayType ([string[]])
                                }
                            }
                        }
                    }
                    if ($null -ne $objFailure) {
                        if ($hashtableFixture.Remove) {
                            # The engine can localize its message and append the pipeline command to the ID.
                            $strFailureId = $objFailure.FullyQualifiedErrorId.Split(',')[0]
                            if (-not [string]::Equals(
                                    $strFailureId, 'PropertyNotFoundStrict', [StringComparison]::Ordinal)) {
                                throw ('Missing string-array field refusal changed: {0}/{1}.' -f $strFamily, $strField)
                            }
                        } else {
                            $strExpectedFailure = switch ($strFamily) {
                                'proseBlocks' {
                                    'The locked Markdown parser returned a malformed prose block.'
                                }
                                'tableRows' {
                                    'The locked Markdown parser returned a malformed table cell.'
                                }
                                'topLevelListItems' {
                                    'The locked Markdown parser returned a malformed top-level list item.'
                                }
                            }
                            if (-not [string]::Equals(
                                    $objFailure.Exception.Message, $strExpectedFailure, [StringComparison]::Ordinal)) {
                                throw ('String-array refusal changed: {0}/{1}/{2}.' -f
                                    $strFamily, $strField, $hashtableCase.Name)
                            }
                        }
                    } else {
                        $objTarget = switch ($strFamily) {
                            'proseBlocks' {
                                $objContext.ProseBlocks[0]
                            }
                            'tableRows' {
                                $objContext.TableRows[0].Cells[0]
                            }
                            'topLevelListItems' {
                                $objContext.TopLevelListItems[0]
                            }
                        }
                        $strOutputField = if ($strField -ceq 'code') {
                            'Code'
                        } else {
                            'Links'
                        }
                        $objExpectedValue = ConvertFrom-ParserJsonContext `
                            -Content ('{"value":' + $hashtableCase.Json + '}') -MaximumBytes 4096
                        $arrExpectedStrings = $objExpectedValue.value
                        $arrActualStrings = $null
                        Assert-MarkdownFixtureArrayProperty -Record $objTarget -Name $strOutputField `
                            -ArrayType ([string[]]) -ExpectedCount $arrExpectedStrings.Count `
                            -ReferenceToArray ([ref]$arrActualStrings)
                        for ($intIndex = 0; $intIndex -lt $arrExpectedStrings.Count; $intIndex++) {
                            if (-not [string]::Equals($arrActualStrings[$intIndex],
                                    $arrExpectedStrings[$intIndex], [StringComparison]::Ordinal)) {
                                throw 'String-array context changed an exact target value.'
                            }
                        }
                    }
                    if ($hashtableFixture.Processes -ne $intPreviousProcesses + 1) {
                        throw 'String-array context skipped its fresh parser call.'
                    }
                }
            }
        }
    } finally {
        Set-Item -LiteralPath Function:Invoke-MarkdownParserProcess -Value $scriptBlockActualParser
    }
}


function Assert-MarkdownParseReuseSelfTest {
    # .SYNOPSIS
    # Tests isolated structural reuse without skipping the real parser.
    #
    # .DESCRIPTION
    # Counts actual parser and decoder calls, changes fresh output and definitions,
    # mutates returned graphs, and exercises bounded retention and owner cleanup.
    # Scoped wrappers delegate to the installed functions and cannot outlive this test.
    #
    # .EXAMPLE
    # Assert-MarkdownParseReuseSelfTest
    #
    # # Writes no output when repeated requests reuse only valid retained data.
    #
    # .EXAMPLE
    # $arrResults = @(Assert-MarkdownParseReuseSelfTest -ErrorAction Stop)
    # if ($arrResults.Count -ne 0) {
    #     throw 'Unexpected success output.'
    # }
    #
    # # With the validator's installed parser, a complete pass leaves the
    # # captured array empty. A reuse or decoder-control failure terminates.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. Throws on an incorrect result.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - Not a public interface. Parameters, return
    # shape, and positional contract can change without notice.
    # Positional parameters are disabled; there are no parameters.
    # Version: 1.1.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param()

    $scriptBlockActualParser = ${function:Invoke-MarkdownParserProcess}
    $scriptBlockActualDecoder = ${function:ConvertFrom-ParserJsonContext}
    $scriptBlockActualNode = ${function:Get-NodeApplicationContext}
    $scriptBlockActualCopy = ${function:Copy-MarkdownParseReuseContext}
    $scriptBlockActualContext = ${function:Get-MarkdownParseContext}
    $hashtableProbe = @{ Processes = 0; Decodes = 0; NativeDecodes = 0; RuntimeDecodes = 0; NodeChecks = 0; Mode = ''; OverrideCalls = 0 }
    function Invoke-MarkdownParserProcess {
        # .SYNOPSIS
        # Tracks parser calls and can inject a controlled parser result.
        #
        # .DESCRIPTION
        # Calls the real parser, updates the enclosing probe counters, and
        # applies the selected bad-JSON, bad-range, or bad-tag test mutation.
        # Ordinary mode forwards the real result unchanged. The native
        # failure control throws before invoking the parser.
        #
        # .PARAMETER StartInfo
        # Process start information passed to the real Markdown parser.
        #
        # .PARAMETER Content
        # Markdown text passed unchanged to the real parser.
        #
        # .EXAMPLE
        # $objResult = Invoke-MarkdownParserProcess -StartInfo $objStartInfo -Content $strMarkdown
        #
        # # In ordinary mode, Output and AttemptCount are the real parser values.
        #
        # .EXAMPLE
        # $hashtableProbe.Mode = 'bad-json'
        # $objResult = Invoke-MarkdownParserProcess -StartInfo $objStartInfo -Content $strMarkdown
        #
        # # Output contains the controlled duplicate-key JSON fixture, and
        # # AttemptCount retains the real parser's value.
        #
        # .INPUTS
        # None. This function does not accept pipeline input.
        #
        # .OUTPUTS
        # [pscustomobject] The real result with Output ([string]), original
        # parser text or text after the selected mutation, and AttemptCount
        # ([int]), 1 or 2 as reported by the real parser. Parser or fixture
        # failures throw.
        #
        # .NOTES
        # PRIVATE/INTERNAL HELPER - This function is not part of the public
        # API surface. Parameters, return shape, and positional contract may
        # change without notice.
        #
        # This function supports positional parameters
        # (internal-caller contract only; subject to change):
        #
        #   Position 0: StartInfo
        #   Position 1: Content
        #
        # Version: 1.0.20261231.0
        [CmdletBinding(PositionalBinding = $false)]
        [OutputType([pscustomobject])]
        param(
            [Parameter(Mandatory, Position = 0)][Diagnostics.ProcessStartInfo] $StartInfo,
            [Parameter(Mandatory, Position = 1)][AllowEmptyString()][string] $Content
        )
        $hashtableProbe.Processes++
        if ($hashtableProbe.Mode -ceq 'native-failure') {
            throw 'Fresh parser failure control.'
        }
        $objResult = & $scriptBlockActualParser -ErrorAction Stop -StartInfo $StartInfo -Content $Content
        $strMutatedOutput = $null
        if ($hashtableProbe.Mode -ceq 'bad-json') {
            $strMutatedOutput = '{"a":1,"a":2}'
        }
        if ($hashtableProbe.Mode -ceq 'bad-range') {
            $hashtableRaw = $objResult.Output | ConvertFrom-Json -ErrorAction Stop -AsHashtable
            $hashtableRaw.codeBlockRanges = ,@(-1, 1)
            $strMutatedOutput = $hashtableRaw | ConvertTo-Json -ErrorAction Stop -Depth 20 -Compress
        } elseif ($hashtableProbe.Mode -in @('bad-heading-tag', 'bad-top-level-heading-tag')) {
            $hashtableRaw = $objResult.Output | ConvertFrom-Json -ErrorAction Stop -AsHashtable
            if ($hashtableProbe.Mode -ceq 'bad-heading-tag') {
                $arrHeadings = $hashtableRaw.headings
            } else {
                $arrHeadings = @($hashtableRaw.topLevelBlocks | Where-Object -ErrorAction Stop {
                    [string]::Equals($_.type, 'heading_open', [StringComparison]::Ordinal)
                })
            }
            if ($null -eq $arrHeadings -or $arrHeadings.Count -eq 0 -or
                $arrHeadings -isnot [array] -or $arrHeadings[0] -isnot [Collections.IDictionary]) {
                throw 'The malformed-tag fixture requires a parser heading.'
            }
            $arrHeadings[0].tag = 'h1' + [char]10
            $strMutatedOutput = $hashtableRaw | ConvertTo-Json -ErrorAction Stop -Depth 20 -Compress
        }
        if ($null -ne $strMutatedOutput) {
            return [pscustomobject]@{
                Output = $strMutatedOutput
                AttemptCount = $objResult.AttemptCount
            }
        }
        return $objResult
    }
    function ConvertFrom-ParserJsonContext {
        # .SYNOPSIS
        # Counts JSON decoder calls before invoking the real decoder.
        #
        # .DESCRIPTION
        # Updates the enclosing probe counters and forwards each argument to
        # the production decoder without changing its result.
        #
        # .PARAMETER Content
        # JSON text supplied to the production decoder.
        #
        # .PARAMETER MaximumBytes
        # Maximum UTF-8 input size accepted by the production decoder.
        #
        # .PARAMETER UseNativeStructuralConversion
        # Selects the production decoder's native structural-conversion path.
        #
        # .EXAMPLE
        # $objContext = ConvertFrom-ParserJsonContext -Content $strJson -MaximumBytes 16777216
        #
        # # $objContext contains the decoded parser context.
        #
        # .EXAMPLE
        # $hashtableArguments = @{
        #     Content = $strJson
        #     MaximumBytes = 16777216
        #     UseNativeStructuralConversion = $true
        # }
        # $objContext = ConvertFrom-ParserJsonContext @hashtableArguments
        #
        # # The probe records a native structural-conversion call.
        #
        # .INPUTS
        # None. This function does not accept pipeline input.
        #
        # .OUTPUTS
        # [pscustomobject]. The parser context returned by the production
        # decoder.
        #
        # .NOTES
        # PRIVATE/INTERNAL HELPER - This function is not part of the public
        # API surface. Parameters, return shape, and positional contract may
        # change without notice.
        #
        # Content and MaximumBytes support positional parameters
        # (internal-caller contract only; subject to change):
        #
        #   Position 0: Content
        #   Position 1: MaximumBytes
        # UseNativeStructuralConversion must be supplied by name.
        #
        # Version: 1.0.20261223.0
        [CmdletBinding(PositionalBinding = $false)]
        [OutputType([pscustomobject])]
        param(
            [Parameter(Mandatory, Position = 0)][AllowEmptyString()][string] $Content,
            [Parameter(Mandatory, Position = 1)][ValidateRange(1, 16777216)][int] $MaximumBytes,
            [Parameter()][switch] $UseNativeStructuralConversion
        )
        if ($MaximumBytes -eq 16777216) {
            $hashtableProbe.Decodes++
            if ($UseNativeStructuralConversion) {
                $hashtableProbe.NativeDecodes++
            }
        } else {
            $hashtableProbe.RuntimeDecodes++
        }
        return & $scriptBlockActualDecoder -Content $Content -MaximumBytes $MaximumBytes `
            -UseNativeStructuralConversion:$UseNativeStructuralConversion
    }
    function Get-NodeApplicationContext {
        # .SYNOPSIS
        # Counts Node application-context checks and delegates the lookup.
        #
        # .DESCRIPTION
        # Returns the production lookup result, or null when the fixture
        # selects the missing-Node control.
        #
        # .EXAMPLE
        # $objNode = Get-NodeApplicationContext
        #
        # # $objNode contains the detected Node application context.
        #
        # .EXAMPLE
        # $hashtableProbe.Mode = 'missing-node'
        # $objNode = Get-NodeApplicationContext
        #
        # # $null indicates that the fixture hid the Node application.
        #
        # .INPUTS
        # None. This function does not accept pipeline input.
        #
        # .OUTPUTS
        # [pscustomobject] when Node is available. The fixture or delegated
        # lookup returns $null when Node is unavailable.
        #
        # .NOTES
        # PRIVATE/INTERNAL HELPER - This function is not part of the public
        # API surface. Parameters, return shape, and positional contract may
        # change without notice.
        #
        # This function supports no positional parameters.
        #
        # Version: 1.0.20261223.0
        [CmdletBinding()]
        [OutputType([pscustomobject])]
        param()
        $hashtableProbe.NodeChecks++
        if ($hashtableProbe.Mode -ceq 'missing-node') {
            return $null
        }
        return & $scriptBlockActualNode
    }
    $scriptBlockCountedDecoder = ${function:ConvertFrom-ParserJsonContext}
    $strMarkdown = @(
        '# Title', '', '## Metadata', '', '- **Status:** Active',
        '- **Owner:** Test', '- **Last Updated:** 2026-10-01', '- **Scope:** Test', '',
        'Text `code` [link](https://example.invalid).', '',
        '| Field | Value |', '| --- | --- |', '| Cell | `code` [link](https://example.invalid) |', '',
        '```text', 'code', '```'
    ) -join "`n"
    $intLineCount = @([regex]::Split($strMarkdown, '\r\n|\r|\n')).Count
    $objBudget = [pscustomobject]@{ Retained = 0 }
    $listSlots = [Collections.Generic.List[pscustomobject]]::new()
    $objSlot = Get-MarkdownParseReuseSlot -Budget $objBudget
    $listSlots.Add($objSlot)
    try {
        $objFirst = Get-MarkdownParseContext -Content $strMarkdown -LineCount $intLineCount -ReuseSlot $objSlot

        $objSecond = Get-MarkdownParseContext -Content $strMarkdown -LineCount $intLineCount -ReuseSlot $objSlot
        if ($hashtableProbe.Processes -ne 2 -or $hashtableProbe.NodeChecks -ne 2 -or
            $hashtableProbe.Decodes -ne 1 -or $hashtableProbe.NativeDecodes -ne 1) {
            throw 'Structural reuse must retain two real parser calls and one interpretation.'
        }
        Assert-MarkdownContextStructure -Expected $objFirst -Actual $objSecond
        # Invoke the production parser without fixture counting and without
        # a reuse slot. This expected object is independent of the copy under test.
        $arrCounterNames = @('Processes', 'NodeChecks', 'Decodes', 'NativeDecodes')
        $hashtableCounterCheckpoint = @{}
        foreach ($strCounter in $arrCounterNames) {
            $hashtableCounterCheckpoint[$strCounter] = $hashtableProbe[$strCounter]
        }
        try {
            $objExpected = & $scriptBlockActualContext -Content $strMarkdown -LineCount $intLineCount
        } finally {
            foreach ($strCounter in $arrCounterNames) {
                $hashtableProbe[$strCounter] = $hashtableCounterCheckpoint[$strCounter]
            }
        }
        Assert-MarkdownContextStructure -Expected $objExpected -Actual $objFirst
        foreach ($objResult in @($objFirst, $objSecond)) {
            foreach ($strArrayName in @('CodeBlockRanges', 'ProseBlocks', 'TableRows',
                    'TopLevelBlocks', 'TopLevelListItems', 'Headings', 'LevelTwoHeadings')) {
                Assert-MarkdownFixtureArrayProperty -Record $objResult -Name $strArrayName `
                    -ArrayType ([pscustomobject[]]) -RequireNonempty
                foreach ($objRecord in $objResult.$strArrayName) {
                    if ($null -eq $objRecord) {
                        throw 'Structural reuse lost a Markdown record.'
                    }
                    $objRecord.Start = -900
                    if ($null -ne $objRecord.PSObject.Properties['Text']) {
                        $objRecord.Text = 'mutated'
                    }
                    foreach ($strStrings in @('Code', 'Links')) {
                        if ($null -ne $objRecord.PSObject.Properties[$strStrings]) {
                            Assert-MarkdownFixtureArrayProperty -Record $objRecord -Name $strStrings `
                                -ArrayType ([string[]])
                            if ($objRecord.$strStrings.Count -gt 0) {
                                $objRecord.$strStrings[0] = 'mutated'
                            }
                        }
                    }
                    if ($null -ne $objRecord.PSObject.Properties['Cells']) {
                        Assert-MarkdownFixtureArrayProperty -Record $objRecord -Name 'Cells' `
                            -ArrayType ([pscustomobject[]]) -RequireNonempty
                        foreach ($objCell in $objRecord.Cells) {
                            foreach ($strProperty in @('Code', 'Links')) {
                                Assert-MarkdownFixtureArrayProperty -Record $objCell -Name $strProperty `
                                    -ArrayType ([string[]])
                            }
                            $objCell.Start = -901
                            $objCell.End = -902
                            $objCell.Text = 'mutated'
                            if ($objCell.Code.Count -gt 0) {
                                $objCell.Code[0] = 'mutated'
                            }
                            if ($objCell.Links.Count -gt 0) {
                                $objCell.Links[0] = 'mutated'
                            }
                        }
                    }
                }
            }
        }
        $objAfterMutation = Get-MarkdownParseContext -Content $strMarkdown -LineCount $intLineCount -ReuseSlot $objSlot
        Assert-MarkdownContextStructure -Expected $objExpected -Actual $objAfterMutation
        if ($hashtableProbe.Decodes -ne 1 -or $hashtableProbe.Processes -ne 3) {
            throw 'Returned-object mutation reached the owned interpretation.'
        }
        $null = Get-MarkdownParseContext -Content $strMarkdown -LineCount ($intLineCount + 1) -ReuseSlot $objSlot
        $null = Get-MarkdownParseContext -Content ($strMarkdown + ' ') -LineCount $intLineCount -ReuseSlot $objSlot
        $null = Get-MarkdownParseContext -Content ($strMarkdown + ' ') -LineCount $intLineCount
        if ($hashtableProbe.Processes -ne 6 -or $hashtableProbe.Decodes -ne 4) {
            throw 'Changed parser input, LineCount or fresh direct call reused stale interpretation.'
        }
        foreach ($strMode in @(
                'native-failure', 'bad-json', 'bad-range', 'bad-heading-tag', 'bad-top-level-heading-tag',
                'missing-node')) {
            $hashtableProbe.Mode = ''
            $null = Get-MarkdownParseContext -Content $strMarkdown -LineCount $intLineCount -ReuseSlot $objSlot
            $hashtableProbe.Mode = $strMode
            $objFailure = $null
            try {
                $null = Get-MarkdownParseContext -ErrorAction Stop -Content $strMarkdown -LineCount $intLineCount -ReuseSlot $objSlot
            } catch {
                $objFailure = $_
            }
            $strFailure = switch ($strMode) {
                'native-failure' {
                    'Fresh parser failure control'
                }
                'bad-json' {
                    'invalid context data'
                }
                'bad-range' {
                    'invalid or overlapping range'
                }
                'bad-heading-tag' {
                    'malformed heading'
                }
                'bad-top-level-heading-tag' {
                    'malformed top-level heading'
                }
                'missing-node' {
                    'trusted Node.js runtime is required'
                }
            }
            if ($null -eq $objFailure -or $objFailure.Exception.Message -notmatch $strFailure -or
                $null -ne $objSlot.Snapshot -or $objBudget.Retained -ne 0) {
                throw "Fresh failure or snapshot release failed: $strMode."
            }
        }
        $hashtableProbe.Mode = ''
        $null = Get-MarkdownParseContext -Content $strMarkdown -LineCount $intLineCount -ReuseSlot $objSlot
        Set-Item -ErrorAction Stop -LiteralPath Function:ConvertFrom-ParserJsonContext -Value {
            # .SYNOPSIS
            # Forces a decoder failure during the Markdown reuse fixture.
            #
            # .DESCRIPTION
            # Records the invocation and throws before a structural context is returned.
            #
            # .PARAMETER Content
            # The captured parser JSON.
            #
            # .PARAMETER MaximumBytes
            # The size bound supplied by the caller.
            #
            # .PARAMETER UseNativeStructuralConversion
            # Accepts the production switch used for Markdown decoding.
            #
            # .EXAMPLE
            # ConvertFrom-ParserJsonContext -Content '{}' -MaximumBytes 4096 -UseNativeStructuralConversion
            #
            # # Counts one invocation and throws InvalidOperationException for the focused control.
            #
            # .EXAMPLE
            # ConvertFrom-ParserJsonContext -Content '{}' -MaximumBytes 1
            #
            # # Counts one invocation and throws ArgumentException for unexpected input.
            #
            # .INPUTS
            # None. No pipeline input.
            #
            # .OUTPUTS
            # None. This fixture replacement always throws.
            #
            # .NOTES
            # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
            # Parameters, return shape, and positional contract can change without notice.
            # Positional parameters are disabled.
            # Version: 1.0.20261230.0
            [CmdletBinding(PositionalBinding = $false)]
            [OutputType([void])]
            param(
                [AllowEmptyString()][string] $Content,
                [int] $MaximumBytes,
                [switch] $UseNativeStructuralConversion
            )
            # The test accepts either production decoding mode and forces the same failure.
            [void]$UseNativeStructuralConversion
            $hashtableProbe.OverrideCalls++
            if ($Content.Length -le $MaximumBytes) {
                throw [InvalidOperationException]::new('Decoder replacement control.')
            }
            throw [ArgumentException]::new('Unexpected decoder replacement input.')
        }
        $objFailure = $null
        try {
            $null = Get-MarkdownParseContext -ErrorAction Stop -Content $strMarkdown -LineCount $intLineCount -ReuseSlot $objSlot
        } catch {
            $objFailure = $_
        } finally {
            try {
                Set-Item -ErrorAction Stop -LiteralPath Function:ConvertFrom-ParserJsonContext -Value $scriptBlockCountedDecoder
            } catch {
                if ($null -eq $objFailure) {
                    throw
                }
                Write-AgentInstructionFailureDetail -Failure $objFailure.Exception -Name 'FixtureDecoderRestoreFailure' `
                    -Value $_.Exception
                throw $objFailure
            }
        }
        if ($null -eq $objFailure -or
            $objFailure.Exception -isnot [InvalidOperationException] -or
            -not [string]::Equals(
                $objFailure.Exception.Message,
                'Decoder replacement control.',
                [StringComparison]::Ordinal
            ) -or
            $hashtableProbe.OverrideCalls -ne 1 -or
            $null -ne $objSlot.Snapshot -or $objBudget.Retained -ne 0) {
            throw 'A decoder replacement lost its operational cause or retained the prior snapshot.'
        }
        foreach ($strDefinition in @('Copy-MarkdownParseReuseContext', 'Get-MarkdownParseContext')) {
            $null = Get-MarkdownParseContext -Content $strMarkdown -LineCount $intLineCount -ReuseSlot $objSlot
            $intPriorDecodes = $hashtableProbe.Decodes
            $intPriorProcesses = $hashtableProbe.Processes
            $objReplacementFailure = $null
            try {
                if ($strDefinition -ceq 'Copy-MarkdownParseReuseContext') {
                    Set-Item -ErrorAction Stop -LiteralPath Function:Copy-MarkdownParseReuseContext -Value {
                        # .SYNOPSIS
                        # Delegates a copy with a distinct function identity.
                        #
                        # .DESCRIPTION
                        # Forwards the validated input to the saved production copy function.
                        # The fixture verifies that the replacement invalidates snapshot reuse.
                        #
                        # .PARAMETER Context
                        # The validated Markdown context.
                        #
                        # .PARAMETER ParserText
                        # The normalized Markdown input used for the retention charge.
                        #
                        # .PARAMETER ParserOutput
                        # The captured parser JSON used for the retention charge.
                        #
                        # .EXAMPLE
                        # $hashtableArguments = @{
                        #     Context = $objValidatedEmptyContext
                        #     ParserText = ''
                        #     ParserOutput = $strEmptyDocumentJson
                        # }
                        # Copy-MarkdownParseReuseContext @hashtableArguments
                        #
                        # # With the matching validated empty context and its captured JSON,
                        # # Characters equals the JSON length and Records and Elements are 0.
                        #
                        # .EXAMPLE
                        # $hashtableArguments = @{
                        #     Context = $objValidatedLargeContext
                        #     ParserText = $strLargeMarkdown
                        #     ParserOutput = $strLargeDocumentJson
                        # }
                        # Copy-MarkdownParseReuseContext @hashtableArguments
                        #
                        # # With a matching validated fixture whose input and output together
                        # # exceed 524288 UTF-16 code units, the function returns $null.
                        #
                        # .INPUTS
                        # None. No pipeline input.
                        #
                        # .OUTPUTS
                        # [pscustomobject] The production copy record, with Context ([pscustomobject]),
                        # Characters ([long]), Records ([int]) and Elements ([long]). Returns $null
                        # when the production copy refuses retention.
                        #
                        # .NOTES
                        # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
                        # Parameters, return shape, and positional contract can change without notice.
                        # Positional parameters are disabled.
                        # Version: 1.0.20261230.0
                        [CmdletBinding(PositionalBinding = $false)]
                        [OutputType([pscustomobject])]
                        param([pscustomobject] $Context, [AllowEmptyString()][string] $ParserText,
                            [AllowEmptyString()][string] $ParserOutput)
                        return & $scriptBlockActualCopy -Context $Context -ParserText $ParserText -ParserOutput $ParserOutput
                    }
                } else {
                    Set-Item -ErrorAction Stop -LiteralPath Function:Get-MarkdownParseContext -Value {
                        # .SYNOPSIS
                        # Delegates a Markdown parse with a distinct function identity.
                        #
                        # .DESCRIPTION
                        # Passes the supplied content, line count and optional slot to the production parser.
                        # The fixture verifies that the replacement invalidates snapshot reuse.
                        #
                        # .PARAMETER Content
                        # The Markdown input, which can be empty.
                        #
                        # .PARAMETER LineCount
                        # The number of input lines used to validate parser ranges.
                        #
                        # .PARAMETER ReuseSlot
                        # The optional fixture retention slot. Use null to omit it.
                        #
                        # .EXAMPLE
                        # $objContext = Get-MarkdownParseContext -Content 'One line.' -LineCount 1 -ReuseSlot $null
                        # $objContext.ProseBlocks[0].Text
                        #
                        # # With the locked parser available, the example outputs the string 'One line.'.
                        #
                        # .EXAMPLE
                        # $objContext = Get-MarkdownParseContext -Content '' -LineCount 1
                        # $objContext.ProseBlocks.Count
                        #
                        # # With the locked parser available, the example outputs 0.
                        #
                        # .INPUTS
                        # None. No pipeline input.
                        #
                        # .OUTPUTS
                        # [pscustomobject] The production parse context. It contains CodeBlockRanges,
                        # ProseBlocks, TableRows, TopLevelBlocks, TopLevelListItems, Headings and
                        # LevelTwoHeadings as [pscustomobject[]] properties. A parse failure propagates.
                        #
                        # .NOTES
                        # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
                        # Parameters, return shape, and positional contract can change without notice.
                        # Positional parameters are disabled.
                        # Version: 1.0.20261230.0
                        [CmdletBinding(PositionalBinding = $false)]
                        [OutputType([pscustomobject])]
                        param([AllowEmptyString()][string] $Content, [int] $LineCount, [AllowNull()][object] $ReuseSlot)
                        return & $scriptBlockActualContext -Content $Content -LineCount $LineCount -ReuseSlot $ReuseSlot
                    }
                }
                $objReplaced = Get-MarkdownParseContext -ErrorAction Stop -Content $strMarkdown -LineCount $intLineCount -ReuseSlot $objSlot
                if ($hashtableProbe.Decodes -ne ($intPriorDecodes + 1) -or
                    $hashtableProbe.Processes -ne ($intPriorProcesses + 1)) {
                    throw "A structural helper replacement reused its former interpretation: $strDefinition."
                }
                Assert-MarkdownContextStructure -ErrorAction Stop -Expected $objExpected -Actual $objReplaced
            } catch {
                $objReplacementFailure = $_
                throw
            } finally {
                try {
                    if ([string]::Equals($strDefinition, 'Copy-MarkdownParseReuseContext', [StringComparison]::Ordinal)) {
                        Set-Item -ErrorAction Stop -LiteralPath Function:Copy-MarkdownParseReuseContext `
                            -Value $scriptBlockActualCopy
                    } else {
                        Set-Item -ErrorAction Stop -LiteralPath Function:Get-MarkdownParseContext `
                            -Value $scriptBlockActualContext
                    }
                } catch {
                    if ($null -eq $objReplacementFailure) {
                        throw
                    }
                    Write-AgentInstructionFailureDetail -Failure $objReplacementFailure.Exception -Name 'FixtureHelperRestoreFailure' `
                        -Value $_.Exception
                }
            }
        }
        $intRetainedBeforeIncompleteSnapshot = $objBudget.Retained
        $intDecodesBeforeIncompleteSnapshot = $hashtableProbe.Decodes
        $objSlot.Snapshot = [pscustomobject]@{
            ParserText = $strMarkdown
            LineCount = $intLineCount
        }
        $null = Get-MarkdownParseContext `
            -Content $strMarkdown `
            -LineCount $intLineCount `
            -ReuseSlot $objSlot
        if ($null -eq $objSlot.Snapshot -or
            $objBudget.Retained -ne $intRetainedBeforeIncompleteSnapshot -or
            $hashtableProbe.Decodes -ne ($intDecodesBeforeIncompleteSnapshot + 1)) {
            throw 'An incomplete snapshot was not replaced within the retained-count budget.'
        }
        $intRetainedAfterReplacement = $objBudget.Retained
        $intDecodesAfterReplacement = $hashtableProbe.Decodes
        $null = Get-MarkdownParseContext `
            -Content $strMarkdown `
            -LineCount $intLineCount `
            -ReuseSlot $objSlot
        if ($objBudget.Retained -ne $intRetainedAfterReplacement -or
            $hashtableProbe.Decodes -ne $intDecodesAfterReplacement) {
            throw 'An exact replacement snapshot hit changed retained or decode counts.'
        }
        foreach ($objExisting in $listSlots) {
            Clear-MarkdownParseReuseSlot -Slot $objExisting
        }
        for ($intSlot = 0; $intSlot -lt 9; $intSlot++) {
            $objNext = Get-MarkdownParseReuseSlot -Budget $objBudget
            $listSlots.Add($objNext)
            $null = Get-MarkdownParseContext -Content '' -LineCount 1 -ReuseSlot $objNext
        }
        if ($objBudget.Retained -ne 8 -or $null -ne $objNext.Snapshot) {
            throw 'Snapshot retention exceeded eight or rejected its fresh fallback.'
        }
        if ($listSlots.Count -lt 2) {
            throw 'The parser reuse fixture needs at least two separate slots.'
        }
        Clear-MarkdownParseReuseSlot -Slot $listSlots[1]
        $null = Get-MarkdownParseContext -Content '' -LineCount 1 -ReuseSlot $objNext
        if ($objBudget.Retained -ne 8 -or $null -eq $objNext.Snapshot) {
            throw 'Released capacity was not available to the next eligible owner.'
        }
        $objEmpty = Get-MarkdownParseContext -Content '' -LineCount 1
        if ($null -eq (Copy-MarkdownParseReuseContext -Context $objEmpty -ParserText (' ' * 524288) -ParserOutput '') -or
            $null -ne (Copy-MarkdownParseReuseContext -Context $objEmpty -ParserText (' ' * 524289) -ParserOutput '')) {
            throw 'UTF-16 retention boundary changed.'
        }
        $objEmpty.CodeBlockRanges = [pscustomobject[]]@(
            for ($intRange = 0; $intRange -lt 2048; $intRange++) {
                [pscustomobject]@{ Start = $intRange * 2; End = $intRange * 2 + 1 }
            })
        if ($null -eq (Copy-MarkdownParseReuseContext -Context $objEmpty -ParserText '' -ParserOutput '')) {
            throw 'Exact structural-record retention limit was rejected.'
        }
        $objEmpty.CodeBlockRanges += [pscustomobject]@{ Start = 4096; End = 4097 }
        if ($null -ne (Copy-MarkdownParseReuseContext -Context $objEmpty -ParserText '' -ParserOutput '')) {
            throw 'Structural-record retention limit was ignored.'
        }
        $objEmpty.CodeBlockRanges = [pscustomobject[]]@()
        $objEmpty.ProseBlocks = [pscustomobject[]]@([pscustomobject]@{
                Start = 0; End = 1; Text = ''; Code = [string[]]@('' * 0); Links = [string[]]@()
            })
        $objEmpty.ProseBlocks[0].Code = [string[]]@(for ($intElement = 0; $intElement -lt 8191; $intElement++) {
            ''
        })
        if ($null -eq (Copy-MarkdownParseReuseContext -Context $objEmpty -ParserText '' -ParserOutput '')) {
            throw 'Exact array-element retention limit was rejected.'
        }
        $objEmpty.ProseBlocks[0].Code += ''
        if ($null -ne (Copy-MarkdownParseReuseContext -Context $objEmpty -ParserText '' -ParserOutput '')) {
            throw 'Array-element retention limit was ignored.'
        }
    } finally {
        foreach ($objExisting in $listSlots) {
            Clear-MarkdownParseReuseSlot -Slot $objExisting
        }
    }
    if ($objBudget.Retained -ne 0) {
        throw 'Document-owned reuse leaked after cleanup.'
    }

    $scriptBlockActualSlot = ${function:Get-MarkdownParseReuseSlot}
    $scriptBlockActualClear = ${function:Clear-MarkdownParseReuseSlot}
    $hashtableOwnerProbe = @{ Allocations = 0; FailSecond = $false; FailCleanup = $false }
    $listOwnedSlots = [Collections.Generic.List[pscustomobject]]::new()
    function Get-MarkdownParseReuseSlot {
        # .SYNOPSIS
        # Creates and records a private test slot for a shared budget.
        #
        # .DESCRIPTION
        # Delegates slot creation to the production helper and retains each
        # returned slot in the fixture-owned list. A configured second call
        # throws before creating or recording that slot.
        #
        # .PARAMETER Budget
        # Shared retained-snapshot counter, or null for a new owner.
        #
        # .EXAMPLE
        # $objSlot = Get-MarkdownParseReuseSlot -Budget $objBudget
        #
        # # $objSlot is a new slot that refers to the supplied budget.
        #
        # .EXAMPLE
        # $objFirstSlot = Get-MarkdownParseReuseSlot -Budget $objBudget
        # $objSecondSlot = Get-MarkdownParseReuseSlot -Budget $objBudget
        #
        # # Each successful call creates and records a distinct slot.
        #
        # .INPUTS
        # None. This function does not accept pipeline input.
        #
        # .OUTPUTS
        # [pscustomobject]. One new document-owned slot with Budget and
        # Snapshot properties.
        #
        # .NOTES
        # PRIVATE/INTERNAL HELPER - This function is not part of the public
        # API surface. Parameters, return shape, and positional contract may
        # change without notice.
        #
        # This function supports positional parameters
        # (internal-caller contract only; subject to change):
        #
        #   Position 0: Budget
        #
        # Version: 1.0.20261222.0
        [CmdletBinding()]
        [OutputType([pscustomobject])]
        param([Parameter()][AllowNull()][pscustomobject] $Budget)
        $hashtableOwnerProbe.Allocations++
        if ($hashtableOwnerProbe.FailSecond -and $hashtableOwnerProbe.Allocations -eq 2) {
            throw 'Second-slot allocation control.'
        }
        $objOwnedSlot = & $scriptBlockActualSlot -Budget $Budget
        $listOwnedSlots.Add($objOwnedSlot)
        return $objOwnedSlot
    }
    function Clear-MarkdownParseReuseSlot {
        # .SYNOPSIS
        # Clears a caller-owned slot and can inject a cleanup failure.
        #
        # .DESCRIPTION
        # Calls the production helper first. It clears Snapshot only when the
        # property exists and is non-null. It reduces Budget.Retained only when
        # that property exists and is a positive integer. An absent or already
        # null Snapshot leaves the slot unchanged. Repeated calls do not reduce
        # the counter again. The cleanup-failure control throws after the clear.
        #
        # .PARAMETER Slot
        # Caller-owned document slot passed to the production clear helper.
        #
        # .EXAMPLE
        # Clear-MarkdownParseReuseSlot -Slot $objSlot
        #
        # # The slot snapshot is null after the call.
        #
        # .EXAMPLE
        # Clear-MarkdownParseReuseSlot -Slot $objSlot
        # Clear-MarkdownParseReuseSlot -Slot $objSlot
        #
        # # The second call leaves the already cleared slot unchanged.
        #
        # .INPUTS
        # None. This function does not accept pipeline input.
        #
        # .OUTPUTS
        # None. Cleanup-control failures throw after the production clear.
        #
        # .NOTES
        # PRIVATE/INTERNAL HELPER - This function is not part of the public
        # API surface. Parameters, return shape, and positional contract may
        # change without notice.
        #
        # This function supports positional parameters
        # (internal-caller contract only; subject to change):
        #
        #   Position 0: Slot
        #
        # Version: 1.0.20261223.0
        [CmdletBinding()]
        [OutputType([void])]
        param([Parameter()][AllowNull()][object] $Slot)
        & $scriptBlockActualClear -Slot $Slot
        if ($hashtableOwnerProbe.FailCleanup) {
            throw 'Cleanup failure control.'
        }
    }
    $strVersioned = "# Fixture`n`n**Version:** 1.0.20261001.0`n`n## Metadata`n`n" +
        "- **Status:** Active`n- **Owner:** Test`n- **Last Updated:** 2026-10-01`n" +
        "- **Scope:** Test`n`n## Procedure`n`nFollow the procedure.`n"
    $objNormalizedSlot = & $scriptBlockActualSlot
    try {
        $hashtableProbe.Processes = 0
        $hashtableProbe.Decodes = 0
        foreach ($strNewline in @("`n", "`r`n", "`r")) {
            $objMetadata = Get-DocumentMetadataContext `
                -Content ($strVersioned.Replace("`n", $strNewline)) -ReuseSlot $objNormalizedSlot
            if ($null -ne $objMetadata.Failure) {
                throw 'A normalized newline metadata fixture failed.'
            }
        }
        if ($hashtableProbe.Processes -ne 3 -or $hashtableProbe.Decodes -ne 1) {
            throw 'Metadata consumers did not bind reuse to actual normalized text and line count.'
        }
    } finally {
        & $scriptBlockActualClear -Slot $objNormalizedSlot
    }
    $hashtableProbe.Processes = 0
    $hashtableProbe.Decodes = 0
    $arrFailure = @(Get-PublishedEndpointMetadataFailure -Name 'fixture.md' `
            -CurrentContent $strVersioned -ParentContent $strVersioned `
            -IsNewDocumentTransition $false -RequireExpectedUtcDateForRenderedChange $false)
    if ($arrFailure.Count -ne 0 -or $hashtableOwnerProbe.Allocations -ne 0 -or
        $hashtableProbe.Processes -ne 2 -or $hashtableProbe.Decodes -ne 2) {
        throw 'A direct required-Version call allocated retention or stopped parsing fresh.'
    }
    $hashtableProbe.Processes = 0
    $hashtableProbe.Decodes = 0
    $arrFailure = @(Get-PublishedEndpointLastUpdatedFailure -Name 'fixture.md' `
            -CurrentContent $strVersioned -BaseContent $strVersioned -TrustedEventUtcDate '')
    if ($arrFailure.Count -ne 0 -or $hashtableOwnerProbe.Allocations -ne 2 -or
        $hashtableProbe.Processes -ne 4 -or $hashtableProbe.Decodes -ne 2 -or
        @($listOwnedSlots | Where-Object {
            $null -ne $_.Snapshot -or $_.Budget.Retained -ne 0
        }).Count -ne 0) {
        throw 'The optional-Version owner did not reuse and release its two interpretations.'
    }
    $objBorrowedCurrent = Get-MarkdownParseReuseSlot
    $objBorrowedParent = Get-MarkdownParseReuseSlot -Budget $objBorrowedCurrent.Budget
    try {
        $hashtableOwnerProbe.Allocations = 0
        $hashtableProbe.Processes = 0
        $hashtableProbe.Decodes = 0
        $arrFailure = @(Get-PublishedEndpointLastUpdatedFailure -Name 'fixture.md' `
                -CurrentContent $strVersioned -BaseContent $strVersioned -TrustedEventUtcDate '' `
                -CurrentParseReuse $objBorrowedCurrent -ParentParseReuse $objBorrowedParent)
        if ($arrFailure.Count -ne 0 -or $hashtableOwnerProbe.Allocations -ne 0 -or
            $hashtableProbe.Processes -ne 4 -or $hashtableProbe.Decodes -ne 2 -or
            $objBorrowedCurrent.Budget.Retained -ne 2) {
            throw 'Nested borrowed slots changed owner count or lost their interpretations.'
        }
        Clear-MarkdownParseReuseSlot -Slot $objBorrowedCurrent
        Clear-MarkdownParseReuseSlot -Slot $objBorrowedParent
        $hashtableProbe.Processes = 0
        $hashtableProbe.Decodes = 0
        $arrFailure = @(Get-PublishedEndpointLastUpdatedFailure -Name 'fixture.md' `
                -CurrentContent $strVersioned -BaseContent $strVersioned -TrustedEventUtcDate '' `
                -CurrentParseReuse $objBorrowedCurrent)
        if ($arrFailure.Count -ne 0 -or $hashtableOwnerProbe.Allocations -ne 0 -or
            $hashtableProbe.Processes -ne 4 -or $hashtableProbe.Decodes -ne 3 -or
            $objBorrowedCurrent.Budget.Retained -ne 1) {
            throw 'A partial borrowed pair allocated an owner or reused its absent slot.'
        }
    } finally {
        Clear-MarkdownParseReuseSlot -Slot $objBorrowedCurrent
        Clear-MarkdownParseReuseSlot -Slot $objBorrowedParent
    }
    $hashtableOwnerProbe.Allocations = 0
    $hashtableOwnerProbe.FailSecond = $true
    $hashtableOwnerProbe.FailCleanup = $true
    $objFailure = $null
    try {
        $null = Get-PublishedEndpointLastUpdatedFailure -ErrorAction Stop -Name 'fixture.md' `
            -CurrentContent $strVersioned -BaseContent $strVersioned -TrustedEventUtcDate ''
    } catch {
        $objFailure = $_
    } finally {
        $hashtableOwnerProbe.FailSecond = $false
        $hashtableOwnerProbe.FailCleanup = $false
    }
    if ($null -eq $objFailure -or $objFailure.Exception.Message -notmatch 'Second-slot allocation control' -or
        @($listOwnedSlots | Where-Object {
            $null -ne $_.Snapshot -or $_.Budget.Retained -ne 0
        }).Count -ne 0) {
        throw 'Partial allocation cleanup replaced the primary failure or retained data.'
    }
}


function Assert-DocumentMetadataClassificationSelfTest {
    # .SYNOPSIS
    # Exercises classification coverage and trusted-baseline exemption safety.
    #
    # .DESCRIPTION
    # Checks malformed data, undiscovered governed documents, and attempted
    # candidate-only exemptions through the actual classification consumers.
    #
    # .PARAMETER MaximumMetadataUtcDate
    # The captured UTC date supplied to this SelfTest script by the validator.
    # Use that same date for the successful coverage-promotion control.
    #
    # .EXAMPLE
    # Assert-DocumentMetadataClassificationSelfTest -MaximumMetadataUtcDate $MaximumMetadataUtcDate
    #
    # # Emits no output on success. Throws if classification permits an unsafe exemption or misses a path.
    #
    # .EXAMPLE
    # $hashtableClassificationArguments = @{ MaximumMetadataUtcDate = $MaximumMetadataUtcDate }
    # Assert-DocumentMetadataClassificationSelfTest @hashtableClassificationArguments
    #
    # # Exercises invalid-path diagnostics, baseline trust and initial coverage.
    # # Success emits no output. A failed assertion throws.
    #
    # .INPUTS
    # None. This function does not accept pipeline input.
    #
    # .OUTPUTS
    # None. The function throws when a security fixture is accepted.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.1.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param([Parameter(Mandatory)][string] $MaximumMetadataUtcDate)

    $strNewVersionedDocument = "# New versioned fixture`n`n**Version:** 1.0.$($MaximumMetadataUtcDate.Replace('-', '')).0`n`n## Metadata`n`n- **Status:** Active`n- **Owner:** Fixture Maintainers`n- **Last Updated:** $MaximumMetadataUtcDate`n- **Scope:** Null-base finalization.`n`n## Procedure`n`nFollow the current procedure.`n"
    if (@(Get-PublishedEndpointMetadataFailure -Name 'new-versioned.md' `
                -CurrentContent $strNewVersionedDocument -ParentContent $null `
                -ExpectedUtcDate $MaximumMetadataUtcDate -IsNewDocumentTransition $true `
                -RequireExpectedUtcDateForRenderedChange $true).Count -ne 0) {
        throw 'Current-date null-base versioned finalization was rejected.'
    }
    $strEarlierVersionedDate = [DateTime]::ParseExact($MaximumMetadataUtcDate, 'yyyy-MM-dd',
        [Globalization.CultureInfo]::InvariantCulture).AddDays(-1).ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
    $strEarlierVersionedDocument = $strNewVersionedDocument.Replace(
        $MaximumMetadataUtcDate, $strEarlierVersionedDate).Replace(
        $MaximumMetadataUtcDate.Replace('-', ''), $strEarlierVersionedDate.Replace('-', ''))
    if (-not (@(Get-PublishedEndpointMetadataFailure -Name 'new-versioned.md' `
                -CurrentContent $strEarlierVersionedDocument -ParentContent $null `
                -ExpectedUtcDate $MaximumMetadataUtcDate -IsNewDocumentTransition $true `
                -RequireExpectedUtcDateForRenderedChange $true) -match 'Last Updated must')) {
        throw 'Stale null-base versioned finalization bypassed the explicit date requirement.'
    }
    $arrTrackedFixturePaths = @(
        'README.md', 'generated.md', '.cursor/rules/operations.mdc',
        'docs/RUNBOOK.md', 'docs/decisions/0001-safety.md')
    $strComposedPathName = 'docs/' + [string][char]0x00E9 + '.md'
    $strDecomposedPathName = 'docs/e' + [char]0x0301 + '.md'
    $arrOrdinalUniquePathValues = @(
        'docs/foo.md', 'docs/Foo.md', $strComposedPathName, $strDecomposedPathName,
        'docs/foo.md'
    )
    $arrOrdinalUniquePathExpected = @(
        'docs/Foo.md', $strDecomposedPathName, 'docs/foo.md', $strComposedPathName
    )
    $arrOrdinalUniquePathActual = @(
        Get-OrdinalUniqueString -Value $arrOrdinalUniquePathValues
    )
    if ($arrOrdinalUniquePathActual.Count -ne $arrOrdinalUniquePathExpected.Count) {
        throw 'Ordinal path deduplication collapsed distinct case or normalization variants.'
    }
    for ($intOrdinalPathIndex = 0;
        $intOrdinalPathIndex -lt $arrOrdinalUniquePathExpected.Count;
        $intOrdinalPathIndex++) {
        if (-not [string]::Equals(
                $arrOrdinalUniquePathActual[$intOrdinalPathIndex],
                $arrOrdinalUniquePathExpected[$intOrdinalPathIndex],
                [StringComparison]::Ordinal
            )) {
            throw 'Ordinal path ordering did not preserve exact path spelling.'
        }
    }
    if (@(Get-OrdinalUniqueString -Value ([string[]]@())).Count -ne 0) {
        throw 'Ordinal path ordering emitted a value for an empty input.'
    }
    $strInvisiblePathCharacter = [char]0x200B
    $strInvisibleAgentPath = 'AGENTS' + $strInvisiblePathCharacter + '.md'
    $hashtableInvisibleAgentPathArguments = @{
        RepositoryRelativePath = $strInvisibleAgentPath
        GovernedRootPaths = @('AGENTS.md')
    }
    if (Test-GovernedInstructionPath @hashtableInvisibleAgentPathArguments) {
        throw 'An invisible path character passed the exact governed-root check.'
    }
    if (Test-GovernedInstructionPathCaseMismatch @hashtableInvisibleAgentPathArguments) {
        throw 'An invisible path character was classified as a case-only root mismatch.'
    }
    $hashtableGovernedCaseMismatchArguments = @{
        RepositoryRelativePath = 'agents.md'
        GovernedRootPaths = @('AGENTS.md')
    }
    if (-not (Test-GovernedInstructionPathCaseMismatch @hashtableGovernedCaseMismatchArguments)) {
        throw 'A case-only governed-root mismatch was not detected.'
    }
    $hashtableInvisibleExactPathArguments = @{
        RepositoryRelativePath = $strInvisibleAgentPath
        CanonicalPaths = @('AGENTS.md')
    }
    if (Test-ExactPathCaseMismatch @hashtableInvisibleExactPathArguments) {
        throw 'An invisible path character was classified as a case-only exact-path mismatch.'
    }
    $hashtableExactCaseMismatchArguments = @{
        RepositoryRelativePath = '.GITHUB/workflows/build.yml'
        CanonicalPaths = @('.github/workflows/build.yml')
    }
    if (-not (Test-ExactPathCaseMismatch @hashtableExactCaseMismatchArguments)) {
        throw 'A case-only exact-path mismatch was not detected.'
    }
    $objOriginalCulture = [System.Globalization.CultureInfo]::CurrentCulture
    try {
        [System.Globalization.CultureInfo]::CurrentCulture =
            [System.Globalization.CultureInfo]::GetCultureInfo('tr-TR')
        foreach ($strTurkishCaseVariant in @('docs/gemini.md', 'docs/agents.OVERRIDE.md')) {
            $hashtableTurkishCaseVariantArguments = @{
                RepositoryRelativePath = $strTurkishCaseVariant
                GovernedRootPaths = [string[]]@()
            }
            if (-not (Test-GovernedInstructionPathCaseMismatch @hashtableTurkishCaseVariantArguments)) {
                throw "An ASCII case-only instruction path escaped under tr-TR: $strTurkishCaseVariant"
            }
        }
        $strUnicodeGeminiLookalikePath =
            'docs/GEM' + [char]0x0130 + 'N' + [char]0x0130 + '.md'
        $hashtableUnicodeGeminiLookalikeArguments = @{
            RepositoryRelativePath = $strUnicodeGeminiLookalikePath
            GovernedRootPaths = [string[]]@()
        }
        if (Test-GovernedInstructionPathCaseMismatch @hashtableUnicodeGeminiLookalikeArguments) {
            throw 'A non-ASCII dotted-I lookalike was classified as a case-only instruction path.'
        }
        if (-not (Test-ProhibitedClaudeLocalPath -RepositoryRelativePath 'docs/claude.local.md')) {
            throw 'An ASCII case-only prohibited Claude local path was not detected under tr-TR.'
        }
    } finally {
        [System.Globalization.CultureInfo]::CurrentCulture = $objOriginalCulture
    }
    $strValidClassification = '{"schemaVersion":2,"authorizedExemptionPaths":[],' +
        '"tier2Paths":["README.md"],"generatedPaths":["generated.md"]}'
    $objValidContext = Get-DocumentMetadataClassificationContext `
        -Content $strValidClassification -TrackedPath $arrTrackedFixturePaths
    if ($null -ne $objValidContext.Failure) {
        throw 'The valid exact classification fixture was rejected.'
    }
    foreach ($strReturnedPathField in @('Tier2Paths', 'GeneratedPaths', 'ExemptPaths', 'AuthorizedExemptionPaths')) {
        $objReturnedPathProperty = $objValidContext.PSObject.Properties[$strReturnedPathField]
        if ($null -eq $objReturnedPathProperty -or $null -eq $objReturnedPathProperty.Value) {
            throw "The classification fixture did not return the path field $strReturnedPathField."
        }
        if (-not [string]::Equals($strReturnedPathField, 'AuthorizedExemptionPaths', [StringComparison]::Ordinal) -and
            $objReturnedPathProperty.Value.Count -eq 0) {
            throw "The classification fixture did not populate the expected path field $strReturnedPathField."
        }
        if ($objReturnedPathProperty.Value -isnot [string[]]) {
            throw "The classification fixture did not return a string array for $strReturnedPathField."
        }
    }
    if ($objValidContext.Tier2Paths.Count -ne 1 -or $objValidContext.GeneratedPaths.Count -ne 1 -or
        $objValidContext.ExemptPaths.Count -ne 2 -or $objValidContext.AuthorizedExemptionPaths.Count -ne 0) {
        throw 'The classification fixture returned unexpected empty or populated path arrays.'
    }
    foreach ($intInvisiblePropertyCharacter in @(0x00AD, 0x200B, 0x0000)) {
        $strInvisiblePropertyCharacter = [string][char]$intInvisiblePropertyCharacter
        $strLookalikeTierTwoProperty = 'tier2' + $strInvisiblePropertyCharacter + 'Paths'
        $dictionaryLookalikePropertyManifest =
            [Collections.Specialized.OrderedDictionary]::new([StringComparer]::Ordinal)
        $dictionaryLookalikePropertyManifest.Add('schemaVersion', 2)
        $dictionaryLookalikePropertyManifest.Add('authorizedExemptionPaths', @())
        $dictionaryLookalikePropertyManifest.Add('tier2Paths', @())
        $dictionaryLookalikePropertyManifest.Add('generatedPaths', @())
        $dictionaryLookalikePropertyManifest.Add($strLookalikeTierTwoProperty, @())
        $strLookalikePropertyManifestJson = ConvertTo-Json `
            -InputObject $dictionaryLookalikePropertyManifest `
            -Depth 4 `
            -Compress
        $objLookalikePropertyContext = Get-DocumentMetadataClassificationContext `
            -Content $strLookalikePropertyManifestJson `
            -TrackedPath $arrTrackedFixturePaths
        if ($null -eq $objLookalikePropertyContext.Failure -or
            $objLookalikePropertyContext.Failure -notmatch 'unknown property') {
            throw "A lookalike classification property passed: U+$($intInvisiblePropertyCharacter.ToString('X4'))."
        }
    }
    $arrDiscoveredFixturePaths = @(Get-DiscoveredGovernedMarkdownDocumentPath `
            -CandidatePath $arrTrackedFixturePaths `
            -KnownGovernedPath @('docs/decisions/0001-safety.md') `
            -ExemptPath $objValidContext.ExemptPaths)
    if ($arrDiscoveredFixturePaths.Count -ne 2 -or
        -not (Test-OrdinalStringArrayMembership -Value $arrDiscoveredFixturePaths `
            -Candidate '.cursor/rules/operations.mdc') -or
        -not (Test-OrdinalStringArrayMembership -Value $arrDiscoveredFixturePaths `
            -Candidate 'docs/RUNBOOK.md')) {
        throw 'New or hidden governed Markdown escaped classification discovery.'
    }
    $arrSuffixPaths = @('docs/RUNBOOK.MD', 'docs/mixed.Md', 'docs/example.MdC',
        '.cursor/rules/operations.MDC', 'docs/exact.md', 'docs/exact.MD')
    foreach ($objRejectedSuffix in @(
            @{ Path = 'docs/synthetic.md '; Display = '"docs/synthetic.md "' },
            @{ Path = 'docs/synthetic.mdc.'; Display = '"docs/synthetic.mdc."' },
            @{ Path = "docs/synthetic.md`n"; Display = '"docs/synthetic.md\n"' },
            @{ Path = ('docs/synthetic.mdc' + [char]0x7F + ' .'); Display = '"docs/synthetic.mdc\u007f ."' }
        )) {
        $strRejectedSuffix = $objRejectedSuffix.Path
        $strOriginalName = $objRejectedSuffix.Display
        $boolOriginalNameRejected = $false
        try {
            $null = Get-DiscoveredGovernedMarkdownDocumentPath -ErrorAction Stop -CandidatePath @($strRejectedSuffix) `
                -KnownGovernedPath @() -ExemptPath @()
        } catch [IO.InvalidDataException] {
            if (-not $_.Exception.Message.Contains($strOriginalName, [StringComparison]::Ordinal)) {
                throw
            }
            $boolOriginalNameRejected = $true
        }
        if (-not $boolOriginalNameRejected) {
            throw 'Discovery did not report the original synthetic invalid filename.'
        }
    }
    $arrSuffixDiscovered = @(Get-DiscoveredGovernedMarkdownDocumentPath `
            -CandidatePath ($arrSuffixPaths + @('notes.txt')) -KnownGovernedPath @() -ExemptPath @())
    if ($arrSuffixDiscovered.Count -ne $arrSuffixPaths.Count) {
        throw 'Markdown suffix discovery lost exact paths.'
    }
    foreach ($strSuffixPath in $arrSuffixPaths) {
        if (-not (Test-OrdinalStringArrayMembership -Value $arrSuffixDiscovered -Candidate $strSuffixPath)) {
            throw "Markdown suffix path changed: $strSuffixPath"
        }
        foreach ($strCategory in @('tier2Paths', 'generatedPaths', 'authorizedExemptionPaths')) {
            $hashtableManifest = @{ schemaVersion = 2; tier2Paths = @(); generatedPaths = @(); authorizedExemptionPaths = @() }
            $hashtableManifest[$strCategory] = @($strSuffixPath)
            $objSuffixContext = Get-DocumentMetadataClassificationContext `
                -Content ($hashtableManifest | ConvertTo-Json -Compress) -TrackedPath $arrSuffixPaths
            if ($objSuffixContext.Failure) {
                throw "Valid Markdown suffix classification failed: $strSuffixPath"
            }
        }
    }
    $strOrdinalTieLookalikePath = 'AGENTS' + [char]0x200B + '.md'
    $arrOrdinalSortedMarkdownPaths = @(Get-DiscoveredGovernedMarkdownDocumentPath `
            -CandidatePath @($strOrdinalTieLookalikePath, 'AGENTS.md') `
            -KnownGovernedPath @() -ExemptPath @())
    if ($arrOrdinalSortedMarkdownPaths.Count -ne 2 -or
        -not [string]::Equals(
            $arrOrdinalSortedMarkdownPaths[0], 'AGENTS.md', [StringComparison]::Ordinal) -or
        -not [string]::Equals(
            $arrOrdinalSortedMarkdownPaths[1], $strOrdinalTieLookalikePath, [StringComparison]::Ordinal)) {
        throw 'Ordinal Markdown path ordering merged or reordered distinct lookalike paths.'
    }
    foreach ($strCaseAlias in @('AGENTS.MD', '.cursor/rules/operations.MDC')) {
        if (-not (Test-GovernedInstructionPathCaseMismatch -RepositoryRelativePath $strCaseAlias `
                    -GovernedRootPaths @('AGENTS.md'))) {
            throw "Existing governed-family casing rule was lost: $strCaseAlias"
        }
    }
    $objUpperCandidate = Get-DocumentMetadataClassificationContext `
        -Content '{"schemaVersion":2,"authorizedExemptionPaths":[],"tier2Paths":["docs/RUNBOOK.MD"],"generatedPaths":[]}' `
        -TrackedPath $arrSuffixPaths
    foreach ($strAuthorizedPath in @('docs/RUNBOOK.MD', 'docs/runbook.md')) {
        $arrSuffixFailures = @(Get-DocumentMetadataClassificationExpansionFailure `
                -HasTrustedBaselineManifest $true -TrustedBaselineExemptPath @() `
                -TrustedBaselineAuthorizedExemptionPath @($strAuthorizedPath) `
                -CandidateExemptPath $objUpperCandidate.ExemptPaths `
                -TrustedBaselineGeneratedPath @() -CandidateGeneratedPath @())
        $boolExactAuthorization = [string]::Equals(
            $strAuthorizedPath, 'docs/RUNBOOK.MD', [StringComparison]::Ordinal
        )
        if ($boolExactAuthorization -ne ($arrSuffixFailures.Count -eq 0)) {
            throw 'Markdown suffix recognition changed exact authorization identity.'
        }
    }
    if (@(Get-DocumentMetadataClassificationExpansionFailure `
            -HasTrustedBaselineManifest $true -TrustedBaselineExemptPath $objUpperCandidate.ExemptPaths `
            -TrustedBaselineAuthorizedExemptionPath @() -CandidateExemptPath $objUpperCandidate.ExemptPaths `
            -TrustedBaselineGeneratedPath @() -CandidateGeneratedPath $objUpperCandidate.ExemptPaths).Count -eq 0) {
        throw 'An uppercase Tier2 path gained unauthenticated generated status.'
    }
    foreach ($strDiscoveredFixturePath in $arrDiscoveredFixturePaths) {
        $objMissingMetadataContext = Get-DocumentMetadataContext `
            -Content "# Operational procedure`n`nRun the reviewed procedure.`n" `
            -RequiresVersion $false
        if ($null -eq $objMissingMetadataContext.Failure) {
            throw "Discovered governed content accepted a missing header: $strDiscoveredFixturePath"
        }
    }

    $arrInvalidClassificationFixtures = @(
        $strValidClassification.Replace('"schemaVersion":2', '"schemaVersion":1'),
        $strValidClassification.Replace('"schemaVersion":2', '"schemaVersion":"2"'),
        $strValidClassification.Replace('"schemaVersion":2,', ''),
        $strValidClassification.Replace('"schemaVersion":2', '"schemaVersion":2,"schemaVersion":2'),
        $strValidClassification.Replace('"schemaVersion":2', '"schemaVersion":2,"unknown":true'),
        $strValidClassification.Replace('"tier2Paths":["README.md"]', '"tier2Paths":null'),
        $strValidClassification.Replace('"README.md"', '42'),
        $strValidClassification.Replace('"README.md"', '"README.md","README.md"'),
        $strValidClassification.Replace('"README.md"', '"generated.md","README.md"'),
        $strValidClassification.Replace('"README.md"', '"untracked.md"'),
        $strValidClassification.Replace('"generated.md"', '"README.md"'),
        $strValidClassification.Replace('"README.md"', '"../README.md"'),
        $strValidClassification.Replace('"README.md"', '"/README.md"'),
        $strValidClassification.Replace('"README.md"', '"docs\\README.md"'),
        $strValidClassification.Replace('"README.md"', '"README\u000a.md"'),
        $strValidClassification.Replace('"README.md"', '"README.txt"'),
        $strValidClassification.Replace('"authorizedExemptionPaths":[]', '"authorizedExemptionPaths":null'),
        $strValidClassification.Replace('"authorizedExemptionPaths":[]', '"authorizedExemptionPaths":["README.md"]'),
        $strValidClassification.Replace('"authorizedExemptionPaths":[]', '"authorizedExemptionPaths":["../future.md"]'),
        $strValidClassification.Replace('"authorizedExemptionPaths":[]', '"authorizedExemptionPaths":["future.md","future.md"]'),
        $strValidClassification.Replace('"authorizedExemptionPaths":[]', '"authorizedExemptionPaths":["z.md","a.md"]'),
        $strValidClassification.Replace('"schemaVersion":2', '"schemaVersion":[[[[[[[[[[2]]]]]]]]]]'),
        $strValidClassification.Replace('"schemaVersion":2', '"schemaVersion":2/*comment*/'),
        $strValidClassification.TrimEnd('}') + ',}'
    )
    foreach ($strInvalidClassification in $arrInvalidClassificationFixtures) {
        $objInvalidContext = Get-DocumentMetadataClassificationContext `
            -Content $strInvalidClassification -TrackedPath $arrTrackedFixturePaths
        if ($null -eq $objInvalidContext.Failure) {
            throw "An unsafe classification fixture was accepted: $strInvalidClassification"
        }
    }

    foreach ($strInvalidUnicodePathManifest in @(
            '{"schemaVersion":2,"authorizedExemptionPaths":[],"tier2Paths":["a\ud800.md"],"generatedPaths":[]}',
            '{"schemaVersion":2,"authorizedExemptionPaths":["a\udfff.md"],"tier2Paths":[],"generatedPaths":[]}')) {
        $hashtableInvalidUnicodePathArguments = @{
            Content = $strInvalidUnicodePathManifest
            TrackedPath = [string[]]@()
        }
        $objInvalidUnicodePathContext =
            Get-DocumentMetadataClassificationContext @hashtableInvalidUnicodePathArguments
        if ($null -eq $objInvalidUnicodePathContext.Failure -or
            -not $objInvalidUnicodePathContext.Failure.Contains(
                'invalid Unicode',
                [StringComparison]::Ordinal
            )) {
            throw 'A path with a lone escaped surrogate did not return a handled input failure.'
        }
    }
    $strInvalidNameManifest = '{"schemaVersion":2,"authorizedExemptionPaths":[],' +
        '"tier2Paths":[],"generatedPaths":[],"\ud800":0}'
    $objInvalidNameContext = Get-DocumentMetadataClassificationContext `
        -Content $strInvalidNameManifest -TrackedPath ([string[]]@())
    if (-not [string]::Equals($objInvalidNameContext.Failure,
            'The document classification contains a property name with invalid Unicode.',
            [StringComparison]::Ordinal)) {
        throw 'A lone escaped surrogate in a property name did not return the expected data failure.'
    }
    $strSupplementaryPath = 'a' + [char]::ConvertFromUtf32(0x1F600) + '.md'
    $strSupplementaryPathManifest = '{"schemaVersion":2,"authorizedExemptionPaths":[],' +
        '"tier2Paths":["a\ud83d\ude00.md"],"generatedPaths":[]}'
    $hashtableSupplementaryPathArguments = @{
        Content = $strSupplementaryPathManifest
        TrackedPath = [string[]]@($strSupplementaryPath)
    }
    $objSupplementaryPathContext =
        Get-DocumentMetadataClassificationContext @hashtableSupplementaryPathArguments
    if ($null -ne $objSupplementaryPathContext.Failure) {
        throw 'A valid supplementary Unicode path was rejected.'
    }

    $scriptBlockSafePathValidator = ${function:Assert-WindowsSafeRepositoryRelativePath}
    $strInjectedPathValidatorFailure = 'Injected path-validator failure.'
    $arrClassificationPathProbe = @(
        [pscustomobject]@{
            Name = 'active category'
            Content = '{"schemaVersion":2,"authorizedExemptionPaths":[],"tier2Paths":["README.md"],"generatedPaths":[]}'
        }
        [pscustomobject]@{
            Name = 'authorization category'
            Content = '{"schemaVersion":2,"authorizedExemptionPaths":["docs/RUNBOOK.md"],"tier2Paths":[],"generatedPaths":[]}'
        }
    )
    $objPathFixtureFailure = $null
    try {
        Set-Item -ErrorAction Stop -LiteralPath Function:\Assert-WindowsSafeRepositoryRelativePath -Value {
            # .SYNOPSIS
            # Forces an unexpected path validation error in the classification fixture.
            #
            # .DESCRIPTION
            # Throws the fixture's diagnostic whenever classification calls the installed validator.
            #
            # .PARAMETER RepositoryRelativePath
            # The candidate path supplied by classification.
            #
            # .EXAMPLE
            # Assert-WindowsSafeRepositoryRelativePath -RepositoryRelativePath 'README.md'
            #
            # # Throws InvalidOperationException with 'Injected path-validator failure.'
            #
            # .EXAMPLE
            # Assert-WindowsSafeRepositoryRelativePath -RepositoryRelativePath 'docs/RUNBOOK.md'
            #
            # # The authorization-path case throws the same InvalidOperationException.
            #
            # .INPUTS
            # None. No pipeline input.
            #
            # .OUTPUTS
            # None. Always throws.
            #
            # .NOTES
            # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
            # Parameters, return shape, and positional contract can change without notice.
            # Positional parameters are disabled.
            # Version: 1.0.20261231.0
            [CmdletBinding(PositionalBinding = $false)]
            [OutputType([void])]
            param([Parameter(Mandatory)][AllowEmptyString()][string] $RepositoryRelativePath)

            [void]$RepositoryRelativePath
            throw [InvalidOperationException]::new('Injected path-validator failure.')
        }
        foreach ($objClassificationPathProbe in $arrClassificationPathProbe) {
            $boolUnexpectedPathFailurePropagated = $false
            try {
                $null = Get-DocumentMetadataClassificationContext -ErrorAction Stop `
                    -Content $objClassificationPathProbe.Content `
                    -TrackedPath $arrTrackedFixturePaths
            } catch [InvalidOperationException] {
                if (-not [string]::Equals(
                        $_.Exception.Message,
                        $strInjectedPathValidatorFailure,
                        [StringComparison]::Ordinal
                    )) {
                    throw
                }
                $boolUnexpectedPathFailurePropagated = $true
            }
            if (-not $boolUnexpectedPathFailurePropagated) {
                throw "An unexpected path-validator exception was swallowed in the $($objClassificationPathProbe.Name) branch."
            }
        }
    } catch {
        $objPathFixtureFailure = $_
        throw
    } finally {
        try {
            Set-Item -ErrorAction Stop -LiteralPath Function:\Assert-WindowsSafeRepositoryRelativePath `
                -Value $scriptBlockSafePathValidator
        } catch {
            if ($null -eq $objPathFixtureFailure) {
                throw
            }
            Write-AgentInstructionFailureDetail -Failure $objPathFixtureFailure.Exception -Name 'FixturePathValidatorRestoreFailure' `
                -Value $_.Exception
        }
    }

    $arrCandidateActivePaths = @('README.md', 'docs/RUNBOOK.md')
    $arrCandidateOnlyFailures = @(Get-DocumentMetadataClassificationExpansionFailure `
            -HasTrustedBaselineManifest $true `
            -TrustedBaselineExemptPath @('README.md') `
            -TrustedBaselineAuthorizedExemptionPath @() `
            -CandidateExemptPath $arrCandidateActivePaths `
            -TrustedBaselineGeneratedPath @() -CandidateGeneratedPath @())
    if ($arrCandidateOnlyFailures.Count -ne 1 -or
        $arrCandidateOnlyFailures[0] -notmatch 'docs/RUNBOOK\.md') {
        throw 'Candidate-only metadata exemption bypassed the trusted baseline.'
    }
    $strCandidateAuthorization = $strValidClassification.Replace(
        '"authorizedExemptionPaths":[]',
        '"authorizedExemptionPaths":["docs/RUNBOOK.md"]')
    $objCandidateAuthorizationContext = Get-DocumentMetadataClassificationContext `
        -Content $strCandidateAuthorization -TrackedPath $arrTrackedFixturePaths
    if ($null -eq $objCandidateAuthorizationContext.AuthorizedExemptionPaths -or
        $objCandidateAuthorizationContext.AuthorizedExemptionPaths.Count -eq 0) {
        throw 'The candidate future authorization fixture did not return an authorization.'
    }
    if ($objCandidateAuthorizationContext.AuthorizedExemptionPaths -isnot [string[]]) {
        throw 'The candidate future authorization fixture did not return a string array.'
    }
    if ($null -ne $objCandidateAuthorizationContext.Failure -or
        $objCandidateAuthorizationContext.AuthorizedExemptionPaths.Count -ne 1 -or
        (Test-OrdinalStringArrayMembership -Value $objCandidateAuthorizationContext.ExemptPaths `
            -Candidate 'docs/RUNBOOK.md')) {
        throw 'A candidate future authorization became an active exemption.'
    }
    $arrAuthorizedFailures = @(Get-DocumentMetadataClassificationExpansionFailure `
            -HasTrustedBaselineManifest $true `
            -TrustedBaselineExemptPath @('README.md') `
            -TrustedBaselineAuthorizedExemptionPath @('docs/RUNBOOK.md') `
            -CandidateExemptPath $arrCandidateActivePaths `
            -TrustedBaselineGeneratedPath @() -CandidateGeneratedPath @())
    if ($arrAuthorizedFailures.Count -ne 0) {
        throw 'The exact trusted baseline authorization was rejected.'
    }
    $arrWrongAuthorizationFailures = @(Get-DocumentMetadataClassificationExpansionFailure `
            -HasTrustedBaselineManifest $true `
            -TrustedBaselineExemptPath @('README.md') `
            -TrustedBaselineAuthorizedExemptionPath @('docs/another.md') `
            -CandidateExemptPath $arrCandidateActivePaths `
            -TrustedBaselineGeneratedPath @() -CandidateGeneratedPath @())
    if ($arrWrongAuthorizationFailures.Count -ne 1) {
        throw 'An authorization for another path permitted the candidate exemption.'
    }
    $arrBootstrapFailures = @(Get-DocumentMetadataClassificationExpansionFailure `
            -HasTrustedBaselineManifest $false `
            -TrustedBaselineExemptPath @() `
            -TrustedBaselineAuthorizedExemptionPath @() `
            -CandidateExemptPath $objValidContext.ExemptPaths `
            -TrustedBaselineGeneratedPath @() -CandidateGeneratedPath $objValidContext.GeneratedPaths)
    if ($arrBootstrapFailures.Count -ne 1) {
        throw 'A missing trusted manifest bypassed the closed initialization proof.'
    }
    $strJoinerPath = 'a' + [char]0x200d + 'b.md'
    $strComposedPath = [string][char]0x00e9 + '.md'
    $strDecomposedPath = 'e' + [char]0x0301 + '.md'
    $arrCategoryTrackedPaths = @('a.md', 'b.md', 'ab.md', $strJoinerPath, $strComposedPath, $strDecomposedPath)
    $arrCategoryCases = @(
        @{ Name = 'unchanged'; BT = @('a.md'); BG = @('b.md'); BA = @(); CT = @('a.md'); CG = @('b.md'); CA = @(); Failure = '' },
        @{ Name = 'Tier2 to generated'; BT = @('a.md'); BG = @(); BA = @(); CT = @(); CG = @('a.md'); CA = @(); Failure = 'unauthenticated generated status: a.md' },
        @{ Name = 'generated to Tier2'; BT = @(); BG = @('a.md'); BA = @(); CT = @('a.md'); CG = @(); CA = @(); Failure = '' },
        @{ Name = 'category swap'; BT = @('a.md'); BG = @('b.md'); BA = @(); CT = @('b.md'); CG = @('a.md'); CA = @(); Failure = 'unauthenticated generated status: a.md' },
        @{ Name = 'remove Tier2'; BT = @('a.md'); BG = @('b.md'); BA = @(); CT = @(); CG = @('b.md'); CA = @(); Failure = '' },
        @{ Name = 'remove generated'; BT = @('a.md'); BG = @('b.md'); BA = @(); CT = @('a.md'); CG = @(); CA = @(); Failure = '' },
        @{ Name = 'remove all'; BT = @('a.md'); BG = @('b.md'); BA = @(); CT = @(); CG = @(); CA = @(); Failure = '' },
        @{ Name = 'new Tier2'; BT = @(); BG = @(); BA = @(); CT = @('a.md'); CG = @(); CA = @(); Failure = 'unauthenticated metadata exemption: a.md' },
        @{ Name = 'new generated'; BT = @(); BG = @(); BA = @(); CT = @(); CG = @('a.md'); CA = @(); Failure = 'unauthenticated generated status: a.md' },
        @{ Name = 'authorized Tier2'; BT = @(); BG = @(); BA = @('a.md'); CT = @('a.md'); CG = @(); CA = @(); Failure = '' },
        @{ Name = 'authorized generated'; BT = @(); BG = @(); BA = @('a.md'); CT = @(); CG = @('a.md'); CA = @(); Failure = '' },
        @{ Name = 'wrong authorization'; BT = @('a.md'); BG = @(); BA = @('b.md'); CT = @(); CG = @('a.md'); CA = @(); Failure = 'unauthenticated generated status: a.md' },
        @{ Name = 'candidate authorization inert'; BT = @('a.md'); BG = @(); BA = @(); CT = @('a.md'); CG = @(); CA = @('b.md'); Failure = '' },
        @{ Name = 'remove and authorize'; BT = @('a.md'); BG = @(); BA = @(); CT = @(); CG = @(); CA = @('a.md'); Failure = '' },
        @{ Name = 'ordinal generated joiner'; BT = @($strJoinerPath); BG = @('ab.md'); BA = @(); CT = @(); CG = @('ab.md', $strJoinerPath); CA = @(); Failure = "unauthenticated generated status: $strJoinerPath" },
        @{ Name = 'ordinal union joiner'; BT = @('ab.md'); BG = @(); BA = @(); CT = @('ab.md', $strJoinerPath); CG = @(); CA = @(); Failure = "unauthenticated metadata exemption: $strJoinerPath" },
        @{ Name = 'ordinal normalization distinction'; BT = @($strComposedPath); BG = @($strDecomposedPath); BA = @(); CT = @(); CG = @($strDecomposedPath, $strComposedPath); CA = @(); Failure = "unauthenticated generated status: $strComposedPath" },
        @{ Name = 'ordinal exact authorization'; BT = @(); BG = @('ab.md'); BA = @($strJoinerPath); CT = @(); CG = @('ab.md', $strJoinerPath); CA = @(); Failure = '' }
    )
    foreach ($objCase in $arrCategoryCases) {
        $strBaseline = @{ schemaVersion = 2; tier2Paths = $objCase.BT; generatedPaths = $objCase.BG; authorizedExemptionPaths = $objCase.BA } | ConvertTo-Json -Compress
        $strCandidate = @{ schemaVersion = 2; tier2Paths = $objCase.CT; generatedPaths = $objCase.CG; authorizedExemptionPaths = $objCase.CA } | ConvertTo-Json -Compress
        $objBaseline = Get-DocumentMetadataClassificationContext -Content $strBaseline -TrackedPath $arrCategoryTrackedPaths
        $objCandidate = Get-DocumentMetadataClassificationContext -Content $strCandidate -TrackedPath $arrCategoryTrackedPaths
        if ($objBaseline.Failure -or $objCandidate.Failure) {
            throw "Invalid category fixture: $($objCase.Name)"
        }
        $arrFailures = @(Get-DocumentMetadataClassificationExpansionFailure `
                -HasTrustedBaselineManifest $true `
                -TrustedBaselineExemptPath $objBaseline.ExemptPaths `
                -TrustedBaselineAuthorizedExemptionPath $objBaseline.AuthorizedExemptionPaths `
                -CandidateExemptPath $objCandidate.ExemptPaths `
                -TrustedBaselineGeneratedPath $objBaseline.GeneratedPaths `
                -CandidateGeneratedPath $objCandidate.GeneratedPaths)
        if (($objCase.Failure -ceq '' -and $arrFailures.Count -ne 0) -or
            ($objCase.Failure -cne '' -and -not ($arrFailures -match [regex]::Escape($objCase.Failure)))) {
            throw "Category transition failed: $($objCase.Name): $($arrFailures -join '; ')"
        }
    }
    $arrInitialTier2 = @('ACKNOWLEDGMENTS.md', 'CONTRIBUTING.md', 'README.md',
        'samples/test-nested-markdown-linting.md', 'samples/test-recursive-nested-markdown.md')
    $arrInitialGenerated = @('STYLE_GUIDE_CHAT.md', 'STYLE_GUIDE_FULL.md',
        'copilot-instructions.md', 'powershell.instructions.md')
    $hashtableInitialMapping = @{
        schemaVersion = 2
        authorizedExemptionPaths = @()
        tier2Paths = $arrInitialTier2
        generatedPaths = $arrInitialGenerated
    }
    $strInitialMapping = $hashtableInitialMapping | ConvertTo-Json -Depth 5
    $objInitialMapping = Get-DocumentMetadataClassificationContext -Content $strInitialMapping `
        -TrackedPath @($arrInitialTier2 + $arrInitialGenerated + @('docs/extra.md'))
    $strInitialBase = 'a71f16a8d76beeca1ba8fdc3b1c95e1958e0973c'
    $strInitialValidatorSha = '5a61845f756be1d1bc4ddb772ffbc6c71ab525f0394d11d8c672f998a05fb4a5'
    if (@(Get-InitialDocumentMetadataClassificationFailure -BaselineRevision $strInitialBase `
                -TrustedBaselineValidatorSha256 $strInitialValidatorSha -CandidateContext $objInitialMapping).Count -ne 0) {
        throw 'The parsed closed initial mapping with harmless formatting was rejected.'
    }
    $strInitialLookalikePath = 'READ' + $strInvisiblePathCharacter + 'ME.md'
    $arrInitialLookalikeTier2 = @(
        foreach ($strInitialPath in $arrInitialTier2) {
            if ([string]::Equals($strInitialPath, 'README.md', [StringComparison]::Ordinal)) {
                $strInitialLookalikePath
            } else {
                $strInitialPath
            }
        }
    )
    $hashtableInitialLookalikeMapping = $hashtableInitialMapping.Clone()
    $hashtableInitialLookalikeMapping.tier2Paths = $arrInitialLookalikeTier2
    $strInitialLookalikeMapping = $hashtableInitialLookalikeMapping | ConvertTo-Json -Depth 5
    $hashtableInitialLookalikeArguments = @{
        Content = $strInitialLookalikeMapping
        TrackedPath = [string[]]@(
            $arrInitialLookalikeTier2 + $arrInitialGenerated + @('docs/extra.md')
        )
    }
    $objInitialLookalikeMapping =
        Get-DocumentMetadataClassificationContext @hashtableInitialLookalikeArguments
    $hashtableInitialLookalikeValidationArguments = @{
        BaselineRevision = $strInitialBase
        TrustedBaselineValidatorSha256 = $strInitialValidatorSha
        CandidateContext = $objInitialLookalikeMapping
    }
    if ($null -ne $objInitialLookalikeMapping.Failure -or
        @(Get-InitialDocumentMetadataClassificationFailure @hashtableInitialLookalikeValidationArguments).Count -eq 0) {
        throw 'An ordinally different path passed the exact initial classification mapping.'
    }
    foreach ($objInitialNegative in @(
            @{ Base = '48f4d8a36c8faceee12afac78aaecea0d176125d'; Sha = $strInitialValidatorSha; Context = $objInitialMapping },
            @{ Base = ('0' * 40); Sha = $strInitialValidatorSha; Context = $objInitialMapping },
            @{ Base = $strInitialBase; Sha = ('0' * 64); Context = $objInitialMapping })) {
        if (@(Get-InitialDocumentMetadataClassificationFailure -BaselineRevision $objInitialNegative.Base `
                    -TrustedBaselineValidatorSha256 $objInitialNegative.Sha -CandidateContext $objInitialNegative.Context).Count -eq 0) {
            throw 'An unsupported initialization identity was accepted.'
        }
    }
    foreach ($strChangedMapping in @(
            $strInitialMapping.Replace('"ACKNOWLEDGMENTS.md",', ''),
            $strInitialMapping.Replace('"README.md",', '"README.md", "docs/extra.md",'),
            $strInitialMapping.Replace('"authorizedExemptionPaths": []', '"authorizedExemptionPaths": ["docs/extra.md"]'),
            $strInitialMapping.Replace('"STYLE_GUIDE_CHAT.md",', '').Replace('"README.md",', '"README.md", "STYLE_GUIDE_CHAT.md",'))) {
        $objChangedMapping = Get-DocumentMetadataClassificationContext -Content $strChangedMapping `
            -TrackedPath @($arrInitialTier2 + $arrInitialGenerated + @('docs/extra.md'))
        if (@(Get-InitialDocumentMetadataClassificationFailure -BaselineRevision $strInitialBase `
                    -TrustedBaselineValidatorSha256 $strInitialValidatorSha -CandidateContext $objChangedMapping).Count -eq 0) {
            throw 'An omitted, expanded, authorized or reclassified initial mapping was accepted.'
        }
    }
    foreach ($strUnsafeDiscoveryPath in @(
            '../escape.md',
            '/root.md',
            'docs\bad.md',
            'docs/NUL .md',
            [string]::Concat('docs/control', [char]0x000A, '.md')
        )) {
        $strEscapedUnsafeDiscoveryPath = ConvertTo-Json `
            -InputObject $strUnsafeDiscoveryPath -Compress
        $boolDiscoveryRejected = $false
        try {
            $null = @(Get-DiscoveredGovernedMarkdownDocumentPath -ErrorAction Stop `
                    -CandidatePath @($strUnsafeDiscoveryPath) `
                    -KnownGovernedPath @() -ExemptPath @())
        } catch {
            if (-not $_.Exception.Message.Contains(
                    $strEscapedUnsafeDiscoveryPath, [StringComparison]::Ordinal)) {
                throw
            }
            $boolDiscoveryRejected = $true
        }
        if (-not $boolDiscoveryRejected) {
            throw "Unsafe tracked document discovery was accepted: $strEscapedUnsafeDiscoveryPath"
        }
    }
    $strUnsafeClassificationPath = 'docs/NUL.md'
    $strEscapedUnsafeClassificationPath = ConvertTo-Json `
        -InputObject $strUnsafeClassificationPath -Compress
    $objUnsafeClassificationContext = Get-DocumentMetadataClassificationContext `
        -Content ('{"schemaVersion":2,"authorizedExemptionPaths":[],"tier2Paths":["' +
            $strUnsafeClassificationPath + '"],"generatedPaths":[]}') `
        -TrackedPath @($strUnsafeClassificationPath)
    if ($null -eq $objUnsafeClassificationContext.Failure -or
        -not $objUnsafeClassificationContext.Failure.Contains(
            $strEscapedUnsafeClassificationPath, [StringComparison]::Ordinal)) {
        throw 'Unsafe classification path rejection omitted the JSON-escaped original path.'
    }
    $boolGovernedExemptionRejected = $false
    try {
        $null = @(Get-DiscoveredGovernedMarkdownDocumentPath -ErrorAction Stop `
                -CandidatePath @('docs/RUNBOOK.md') `
                -KnownGovernedPath @('docs/RUNBOOK.md') `
                -ExemptPath @('docs/RUNBOOK.md'))
    } catch {
        if (-not [string]::Equals($_.Exception.Message,
                'A Markdown path is both governed and exempt: docs/RUNBOOK.md', [StringComparison]::Ordinal)) {
            throw
        }
        $boolGovernedExemptionRejected = $true
    }
    if (-not $boolGovernedExemptionRejected) {
        throw 'A known governed document was allowed to exempt itself.'
    }

    foreach ($objIgnoreFixture in @(
            [pscustomobject]@{ Path = 'CLAUDE.local.md'; Rules = "CLAUDE.local.md`n"; Expected = $true },
            [pscustomobject]@{ Path = 'nested/CLAUDE.local.md'; Rules = "CLAUDE.local.md`n"; Expected = $true },
            [pscustomobject]@{ Path = 'nested/CLAUDE.local.md'; Rules = "/CLAUDE.local.md`n"; Expected = $false },
            [pscustomobject]@{ Path = 'CLAUDE.local.md'; Rules = "CLAUDE.local.md`n!CLAUDE.local.md`n"; Expected = $false },
            [pscustomobject]@{ Path = 'nested/CLAUDE.local.md'; Rules = "CLAUDE.local.md`n!nested/CLAUDE.local.md`n"; Expected = $false },
            [pscustomobject]@{ Path = 'CLAUDE.md'; Rules = "CLAUDE.local.md`n"; Expected = $false },
            [pscustomobject]@{ Path = 'nested/CLAUDE.md'; Rules = "CLAUDE.local.md`n"; Expected = $false },
            [pscustomobject]@{ Path = 'CLAUDE.md'; Rules = "CLAUDE*.md`n"; Expected = $true }
        )) {
        $boolIgnoreResult = Test-GitIgnorePathEffective `
            -GitIgnoreContent $objIgnoreFixture.Rules `
            -RepositoryRelativePath $objIgnoreFixture.Path
        if ($boolIgnoreResult -ne $objIgnoreFixture.Expected) {
            throw "Personal-memory ignore scope fixture failed: $($objIgnoreFixture.Path)"
        }
    }

    $arrTimestampFixtures = @(
        '2026-10-29T23:59:59Z',
        '2026-10-29T23:59:59.123456789+05:45',
        '2026-10-29T23:59:59.000000001-07:30')
    $strTimestampMarkdown = 'Values: ' +
        (($arrTimestampFixtures | ForEach-Object {
            '`' + $_ + '`'
        }) -join ', ') + ".`n"
    $objTimestampContext = Get-MarkdownParseContext -Content $strTimestampMarkdown -LineCount 2
    $arrProseBlocks = $null
    Assert-MarkdownFixtureArrayProperty -Record $objTimestampContext -Name 'ProseBlocks' `
        -ArrayType ([pscustomobject[]]) -ExpectedCount 1 -ReferenceToArray ([ref]$arrProseBlocks)
    $arrActualTimestampValues = $null
    Assert-MarkdownFixtureArrayProperty -Record $arrProseBlocks[0] -Name 'Code' -ArrayType ([string[]]) `
        -ExpectedCount $arrTimestampFixtures.Count -ReferenceToArray ([ref]$arrActualTimestampValues)
    for ($intTimestampIndex = 0; $intTimestampIndex -lt $arrTimestampFixtures.Count; $intTimestampIndex++) {
        if ($arrActualTimestampValues[$intTimestampIndex] -isnot [string] -or
            -not [string]::Equals(
                $arrActualTimestampValues[$intTimestampIndex], $arrTimestampFixtures[$intTimestampIndex],
                [StringComparison]::Ordinal
            )) {
            throw 'The real Markdown parser changed timestamp type, offset or precision.'
        }
    }
    $objTypedJson = ConvertFrom-ParserJsonContext `
        -Content '{"empty":[],"one":[null],"nested":[[1]],"null":null,"true":true,"false":false,"integer":1,"decimal":1.25,"text":"2026-10-29T23:59:59.123456789+05:45"}' `
        -MaximumBytes 4096
    if ($objTypedJson.empty -isnot [array] -or $objTypedJson.empty.Count -ne 0 -or
        $objTypedJson.one -isnot [array] -or $objTypedJson.one.Count -ne 1 -or
        $null -ne $objTypedJson.one[0] -or $objTypedJson.nested -isnot [array] -or
        $objTypedJson.nested.Count -ne 1 -or $objTypedJson.nested[0] -isnot [array] -or
        $null -ne $objTypedJson.null -or $objTypedJson.true -isnot [bool] -or
        -not $objTypedJson.true -or $objTypedJson.false -isnot [bool] -or $objTypedJson.false -or
        $objTypedJson.integer -isnot [int64] -or $objTypedJson.integer -ne 1 -or
        $objTypedJson.decimal -isnot [double] -or $objTypedJson.decimal -ne 1.25 -or
        $objTypedJson.text -isnot [string] -or
        -not [string]::Equals($objTypedJson.text, $arrTimestampFixtures[1], [StringComparison]::Ordinal)) {
        throw 'Parser JSON decoding changed typed context shape.'
    }
    foreach ($strInvalidParserJson in @(
            '[]', '{"a":1,"a":2}', '{"a":1,"A":2}', '{"a":1,}',
            '{"a":/* comment */1}', '{"a":1e400}',
            ('{"a":' + ('[' * 65) + '1' + (']' * 65) + '}'),
            ('{"a":"' + ('x' * 4096) + '"}'))) {
        $boolParserJsonRejected = $false
        try {
            $null = ConvertFrom-ParserJsonContext -ErrorAction Stop -Content $strInvalidParserJson -MaximumBytes 4096
        } catch {
            $boolParserJsonRejected = $true
        }
        if (-not $boolParserJsonRejected) {
            throw 'Parser JSON decoding accepted malformed, ambiguous or unbounded input.'
        }
    }

    foreach ($objRecursiveIgnoreFixture in @(
            [pscustomobject]@{ Name = 'canonical all-depth pattern'; Rules = "CLAUDE.local.md`n"; Paths = @('.gitignore'); Expected = $true },
            [pscustomobject]@{ Name = 'native recursive alias'; Rules = "**/CLAUDE.local.md`n"; Paths = @('.gitignore'); Expected = $true },
            [pscustomobject]@{ Name = 'enumerated root and literal depth'; Rules = "/CLAUDE.local.md`n/nested/CLAUDE.local.md`n"; Paths = @('.gitignore'); Expected = $false },
            [pscustomobject]@{ Name = 'deep later negation'; Rules = "CLAUDE.local.md`n!tools/project/CLAUDE.local.md`n"; Paths = @('.gitignore'); Expected = $false },
            [pscustomobject]@{ Name = 'exclusion restores proof'; Rules = "!tools/project/CLAUDE.local.md`nCLAUDE.local.md`n"; Paths = @('.gitignore'); Expected = $true },
            [pscustomobject]@{ Name = 'broad later negation'; Rules = "CLAUDE.local.md`n!*.md`n"; Paths = @('.gitignore'); Expected = $false },
            [pscustomobject]@{ Name = 'harmless later negation needs reordering'; Rules = "CLAUDE.local.md`n!README.local.md`n"; Paths = @('.gitignore'); Expected = $false },
            [pscustomobject]@{ Name = 'escaped negation is literal'; Rules = "CLAUDE.local.md`n\!example.md`n"; Paths = @('.gitignore'); Expected = $true },
            [pscustomobject]@{ Name = 'comments do not negate'; Rules = "CLAUDE.local.md`n# !*.md`n"; Paths = @('.gitignore'); Expected = $true },
            [pscustomobject]@{ Name = 'leading space remains literal'; Rules = " CLAUDE.local.md`n"; Paths = @('.gitignore'); Expected = $false },
            [pscustomobject]@{ Name = 'native trailing spaces'; Rules = "CLAUDE.local.md  `n"; Paths = @('.gitignore'); Expected = $true },
            [pscustomobject]@{ Name = 'escaped trailing space is literal'; Rules = "CLAUDE.local.md\ `n"; Paths = @('.gitignore'); Expected = $false },
            [pscustomobject]@{ Name = 'nested override invalidates proof'; Rules = "CLAUDE.local.md`n"; Paths = @('.gitignore', 'tools/.gitignore'); Expected = $false },
            [pscustomobject]@{ Name = 'case alias invalidates proof'; Rules = "CLAUDE.local.md`n"; Paths = @('.gitignore', 'tools/.GITIGNORE'); Expected = $false },
            [pscustomobject]@{ Name = 'root ignore is required'; Rules = "CLAUDE.local.md`n"; Paths = @(); Expected = $false }
        )) {
        if ((Test-RecursivePersonalMemoryIgnoreContract `
                -GitIgnoreContent $objRecursiveIgnoreFixture.Rules `
                -TrackedPath $objRecursiveIgnoreFixture.Paths) -ne $objRecursiveIgnoreFixture.Expected) {
            throw "Recursive root-ignore proof failed: $($objRecursiveIgnoreFixture.Name)"
        }
    }
    foreach ($strRecursiveRule in @("CLAUDE.local.md`n", "**/CLAUDE.local.md`n")) {
        foreach ($strPrivatePath in @('CLAUDE.local.md', 'nested/CLAUDE.local.md', 'tools/project/CLAUDE.local.md')) {
            if (-not (Test-GitIgnorePathEffective -GitIgnoreContent $strRecursiveRule `
                    -RepositoryRelativePath $strPrivatePath)) {
                throw "Native Git rejected recursive personal-memory coverage: $strPrivatePath"
            }
        }
        foreach ($strPublicPath in @('CLAUDE.md', 'nested/CLAUDE.md', 'tools/project/CLAUDE.md')) {
            if (Test-GitIgnorePathEffective -GitIgnoreContent $strRecursiveRule `
                    -RepositoryRelativePath $strPublicPath) {
                throw "Native Git hid public instructions: $strPublicPath"
            }
        }
    }

    $strLegacyMetadataContent = "# Procedure`n`nInvalid prior metadata.`n"
    $strInitialGovernedContent = "# Procedure`n`n## Metadata`n`n- **Status:** Active`n- **Owner:** Maintainers`n- **Last Updated:** $MaximumMetadataUtcDate`n- **Scope:** Operational procedure.`n"
    $strLookalikeExemptPath = 'docs/Guida' + [char]0x200B + 'nce.md'
    foreach ($objPromotionFixture in @(
            [pscustomobject]@{ Name = 'trusted exempt promotion'; Path = 'README.md'; Exempt = @('README.md'); Current = $strInitialGovernedContent; Allowed = $true; Fails = $false },
            [pscustomobject]@{
                Name = 'zero-width exemption alias is not prior coverage'
                Path = $strLookalikeExemptPath
                Exempt = @('docs/Guidance.md')
                Current = $strInitialGovernedContent
                Allowed = $false
                Fails = $true
            },
            [pscustomobject]@{ Name = 'stale promoted document'; Path = 'README.md'; Exempt = @('README.md'); Current = $strInitialGovernedContent.Replace($MaximumMetadataUtcDate, '2020-01-01'); Allowed = $true; Fails = $true },
            [pscustomobject]@{ Name = 'invalid promoted header'; Path = 'README.md'; Exempt = @('README.md'); Current = $strLegacyMetadataContent; Allowed = $true; Fails = $true },
            [pscustomobject]@{ Name = 'nonexempt invalid parent'; Path = 'docs/RUNBOOK.md'; Exempt = @('README.md'); Current = $strInitialGovernedContent; Allowed = $false; Fails = $true },
            [pscustomobject]@{ Name = 'candidate-only exemption cannot supply proof'; Path = 'docs/RUNBOOK.md'; Exempt = @(); Current = $strInitialGovernedContent; Allowed = $false; Fails = $true },
            [pscustomobject]@{ Name = 'known governed path wins'; Path = 'AGENTS.md'; Exempt = @('AGENTS.md'); Current = $strInitialGovernedContent; Allowed = $false; Fails = $true },
            [pscustomobject]@{ Name = 'ADR remains previously governed'; Path = 'docs/decisions/0001-safety.md'; Exempt = @('docs/decisions/0001-safety.md'); Current = $strInitialGovernedContent; Allowed = $false; Fails = $true }
        )) {
        $boolPromotedCoverage = Test-InitialMetadataCoveragePath `
            -HasTrustedBaselineManifest $true `
            -TrustedBaselineExemptPath $objPromotionFixture.Exempt `
            -RepositoryRelativePath $objPromotionFixture.Path
        $objPromotionBaseContent = $strLegacyMetadataContent
        if ($boolPromotedCoverage) {
            $objPromotionBaseContent = $null
        }
        $arrPromotionFailures = @(Get-PublishedEndpointLastUpdatedFailure `
                -Name $objPromotionFixture.Path -CurrentContent $objPromotionFixture.Current `
                -BaseContent $objPromotionBaseContent -TrustedEventUtcDate '' `
                -RequireCurrentMaximumDateForRenderedChange $boolPromotedCoverage)
        if ($boolPromotedCoverage -ne $objPromotionFixture.Allowed -or
            ($arrPromotionFailures.Count -gt 0) -ne $objPromotionFixture.Fails) {
            throw "Trusted exemption promotion fixture failed: $($objPromotionFixture.Name)"
        }
    }

    # Candidate classification/catalog choices are not inputs to proved prior coverage.
    foreach ($strPriorGovernedFixturePath in @('AGENTS.md', 'docs/decisions/0001-safety.md', '.github/workflows/scripts-README.md')) {
        if (Test-InitialMetadataCoveragePath -HasTrustedBaselineManifest $false `
                -RepositoryRelativePath $strPriorGovernedFixturePath) {
            throw 'Candidate reclassification escaped proved prior governed coverage.'
        }
    }
    if (Test-InitialMetadataCoveragePath -HasTrustedBaselineManifest $false `
            -RepositoryRelativePath 'docs/RUNBOOK.md') {
        throw 'A missing baseline manifest waived invalid parent metadata.'
    }

}

function Assert-OwnedGitFixtureOutputWriteability {
    # .SYNOPSIS
    # Checks that an exact private fixture output is writable.
    #
    # .DESCRIPTION
    # Resolves one native absolute FileSystem path for both the literal lookup
    # and the writeability check. The check opens an existing regular file
    # without truncating it. It classifies an existing Unix item before opening
    # it. For a confirmed absent leaf, it creates and removes a probe.
    # A failed lookup that does not establish absence throws.
    #
    # .PARAMETER Path
    # The absolute owned fixture output path. Its parent must already exist.
    #
    # .PARAMETER RequireAbsent
    # Refuses any existing leaf before checking its type or running a runtime probe.
    # Use during initial checks of a newly acquired fixture directory.
    #
    # .EXAMPLE
    # Assert-OwnedGitFixtureOutputWriteability -Path $strOutput
    #
    # # Throws if the existing leaf cannot be opened or a probe cannot be removed.
    #
    # .EXAMPLE
    # Assert-OwnedGitFixtureOutputWriteability -Path $strFreshOutput -RequireAbsent
    #
    # # Produces no output if the absent leaf can be created and removed.
    # # Throws if a leaf already exists at the supplied path.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. A failed preflight throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Callers use named arguments.
    # Version: 1.0.20261229.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][string] $Path,
        [Parameter()][switch] $RequireAbsent
    )

    $strResolvedPath = Resolve-ExactFixtureFileSystemPath -Path $Path
    $objDestination = try {
        Microsoft.PowerShell.Management\Get-Item -LiteralPath $strResolvedPath -Force -ErrorAction Stop
    } catch [System.Management.Automation.ItemNotFoundException] {
        $boolConfirmedAbsent = $false
        try {
            [void][IO.File]::GetAttributes($strResolvedPath)
        } catch [IO.FileNotFoundException], [IO.DirectoryNotFoundException] {
            $boolConfirmedAbsent = $true
        }
        if (-not $boolConfirmedAbsent) {
            throw
        }
        $null
    }
    if ($null -ne $objDestination) {
        if ($RequireAbsent) {
            throw 'Fixture output preflight requires an absent destination.'
        }
        $objPathComparison = if ($IsWindows) {
            [StringComparison]::OrdinalIgnoreCase
        } else {
            [StringComparison]::Ordinal
        }
        if ($objDestination -isnot [IO.FileInfo] -or $objDestination.LinkType -or
            ($objDestination.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0 -or
            -not [string]::Equals($objDestination.FullName, $strResolvedPath, $objPathComparison)) {
            throw 'Fixture output preflight refused a nonregular destination.'
        }
        if (-not $IsWindows -and
            -not (Test-UnixRepositoryRegularInput -FileSystemItem $objDestination -Path $strResolvedPath)) {
            throw 'Fixture output preflight refused a nonregular destination.'
        }
        $objProbe = [IO.File]::Open($strResolvedPath, [IO.FileMode]::Open, [IO.FileAccess]::Write, [IO.FileShare]::None)
        $objProbe.Dispose()
        return
    }
    Assert-NewFixtureOutputWriteability -Path $strResolvedPath
}

function Assert-PublishedMetadataGitFixture {
    # .SYNOPSIS
    # Tests final-state metadata on a real three-commit scratch branch.
    #
    # .DESCRIPTION
    # Reads baseline, invalid intermediate and valid final bytes from Git.
    # Proves the published endpoint comparison does not walk topic transitions.
    #
    # .PARAMETER MaximumMetadataUtcDate
    # The captured UTC date supplied to this SelfTest script by the validator.
    # Use that same date for the trusted Git exemption-removal control.
    #
    # .EXAMPLE
    # Assert-PublishedMetadataGitFixture -MaximumMetadataUtcDate $MaximumMetadataUtcDate
    #
    # # Checks that the intermediate revision fails and the final state passes. Success emits no output.
    #
    # .EXAMPLE
    # Assert-PublishedMetadataGitFixture -MaximumMetadataUtcDate $MaximumMetadataUtcDate -Verbose
    #
    # # Reports fixture progress on Verbose and emits no success objects when the final state passes.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. The function throws if a fixture fails.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.1.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param([Parameter(Mandatory)][string] $MaximumMetadataUtcDate)

    $strExemptManifest = '{"schemaVersion":2,"authorizedExemptionPaths":[],"tier2Paths":["README.md"],"generatedPaths":[]}' + "`n"
    $strGovernedManifest = '{"schemaVersion":2,"authorizedExemptionPaths":[],"tier2Paths":[],"generatedPaths":[]}' + "`n"
    $strExemptReadme = "# Onboarding`n`nConsumer setup.`n"
    $strPromotedReadme = "# Procedure`n`n## Metadata`n`n- **Status:** Active`n- **Owner:** Fixture Maintainers`n- **Last Updated:** $MaximumMetadataUtcDate`n- **Scope:** Governed procedure.`n"

    $strPriorDate = [DateTime]::ParseExact($MaximumMetadataUtcDate, 'yyyy-MM-dd',
        [Globalization.CultureInfo]::InvariantCulture).AddDays(-1).ToString(
        'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
    $strBaselineContent = "# Fixture`n`n**Version:** 1.0.$($strPriorDate.Replace('-', '')).0`n`n## Metadata`n`n- **Status:** Active`n- **Owner:** Fixture Maintainers`n- **Last Updated:** $strPriorDate`n- **Scope:** Published endpoint regression.`n`n## Content`n`nPublished baseline.`n"
    $strIntermediateContent = $strBaselineContent.Replace('Published baseline.', 'Intermediate change without metadata advancement.')
    $strFinalContent = $strBaselineContent.Replace($strPriorDate, $MaximumMetadataUtcDate).
        Replace($strPriorDate.Replace('-', ''), $MaximumMetadataUtcDate.Replace('-', '')).
        Replace('Published baseline.', 'Corrected final state.')
    $listRevisions = [Collections.Generic.List[string]]::new()
    $objPrimaryFixtureFailure = $null
    $objProtectedFixture = New-ProtectedAgentTestDirectory -Role 'IntegrationFixtures'
    try {
        $strFixtureRoot = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($objProtectedFixture.Path, 'fixture'))
        $strEmptyHooks = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, 'empty-hooks'))
        $strFixtureFile = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, 'fixture.md'))
        $strPromotionFile = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, 'README.md'))
        $strManifestDirectory = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, '.github'))
        $strManifestFile = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strManifestDirectory, 'document-metadata-classification.json'))
        [void][IO.Directory]::CreateDirectory($strFixtureRoot)
        [void][IO.Directory]::CreateDirectory($strEmptyHooks)
        [void][IO.Directory]::CreateDirectory($strManifestDirectory)
        Write-Verbose 'Preparing the committed metadata and promotion fixture.'
        foreach ($strOutputPath in @($strFixtureFile, $strPromotionFile, $strManifestFile)) {
            Assert-OwnedGitFixtureOutputWriteability -ErrorAction Stop -Path $strOutputPath
        }
        & git -c "init.templateDir=$strEmptyHooks" -C $strFixtureRoot init --quiet --initial-branch=topic
        if ($LASTEXITCODE -ne 0) {
            throw 'Could not initialize the metadata branch fixture.'
        }
        foreach ($strContent in @($strBaselineContent, $strIntermediateContent, $strFinalContent)) {
            [IO.File]::WriteAllText($strFixtureFile, $strContent, [Text.UTF8Encoding]::new($false))
            [IO.File]::WriteAllText($strPromotionFile,
                $(if ($listRevisions.Count -eq 0) {
                    $strExemptReadme
                } else {
                    $strPromotedReadme
                }),
                [Text.UTF8Encoding]::new($false))
            [IO.File]::WriteAllText($strManifestFile,
                $(if ($listRevisions.Count -eq 0) {
                    $strExemptManifest
                } else {
                    $strGovernedManifest
                }),
                [Text.UTF8Encoding]::new($false))
            & git -c core.autocrlf=false -C $strFixtureRoot add -- fixture.md README.md .github/document-metadata-classification.json
            if ($LASTEXITCODE -ne 0) {
                throw 'Could not index the metadata branch fixture.'
            }
            & git -C $strFixtureRoot -c user.name=MetadataFixture `
                -c user.email=metadata-fixture@example.invalid -c commit.gpgsign=false `
                -c "core.hooksPath=$strEmptyHooks" commit --quiet --no-gpg-sign --message=fixture
            if ($LASTEXITCODE -ne 0) {
                throw 'Could not commit the metadata branch fixture.'
            }
            $strRevision = [string](& git -C $strFixtureRoot rev-parse --verify 'HEAD^{commit}')
            if ($LASTEXITCODE -ne 0 -or $strRevision.Trim() -cnotmatch '^[0-9a-f]{40}$') {
                throw 'Could not read the metadata fixture commit identity.'
            }
            $listRevisions.Add($strRevision.Trim())
        }
        if (@($listRevisions | Select-Object -ErrorAction Stop -Unique).Count -ne 3) {
            throw 'The metadata branch fixture did not create three distinct commits.'
        }
        Write-Verbose 'Checking the published endpoints and the intermediate document.'
        $arrCommittedContent = @(foreach ($strRevision in $listRevisions) {
                Read-GitRevisionText -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
                    -Revision $strRevision -RepositoryRelativePath 'fixture.md' `
                    -MaximumBytes 4096 -RequireRegularFile
            })
        if ($arrCommittedContent.Count -ne 3) {
            throw 'The committed metadata fixture must return three documents.'
        }
        $arrIntermediateFailures = @(Get-PublishedEndpointMetadataFailure -ErrorAction Stop `
                -Name 'fixture.md' -CurrentContent $arrCommittedContent[1] `
                -ParentContent $arrCommittedContent[0] -ExpectedUtcDate $MaximumMetadataUtcDate `
                -IsNewDocumentTransition $false)
        $arrFinalFailures = @(Get-PublishedEndpointMetadataFailure -ErrorAction Stop `
                -Name 'fixture.md' -CurrentContent $arrCommittedContent[2] `
                -ParentContent $arrCommittedContent[0] -ExpectedUtcDate $MaximumMetadataUtcDate `
                -IsNewDocumentTransition $false)
        $strPriorLiteralPathspecs = [Environment]::GetEnvironmentVariable('GIT_LITERAL_PATHSPECS', 'Process')
        try {
            [Environment]::SetEnvironmentVariable('GIT_LITERAL_PATHSPECS', '1', 'Process')
            $arrChangedPaths = @(Read-GitPublishedEndpointChangedPath -ErrorAction Stop `
                    -RepositoryRootPath $strFixtureRoot -BaselineRevision $listRevisions[0] `
                    -FinalRevision $listRevisions[2] -MaximumBytes 4096)
        } finally {
            $objRestoreLiteralPathspecs = if ($null -eq $strPriorLiteralPathspecs) {
                [System.Management.Automation.Language.NullString]::Value
            } else {
                $strPriorLiteralPathspecs
            }
            [Environment]::SetEnvironmentVariable('GIT_LITERAL_PATHSPECS', $objRestoreLiteralPathspecs, 'Process')
        }
        if ($arrIntermediateFailures.Count -eq 0 -or $arrFinalFailures.Count -ne 0 -or
            $arrChangedPaths.Count -ne 3 -or
            -not (Test-OrdinalStringArrayMembership -ErrorAction Stop -Value $arrChangedPaths `
                -Candidate '.github/document-metadata-classification.json') -or
            -not (Test-OrdinalStringArrayMembership -ErrorAction Stop -Value $arrChangedPaths -Candidate 'README.md') -or
            -not (Test-OrdinalStringArrayMembership -ErrorAction Stop -Value $arrChangedPaths -Candidate 'fixture.md')) {
            throw ("A real multi-commit endpoint regressed. Intermediate: $($arrIntermediateFailures -join '; '); " +
                "final: $($arrFinalFailures -join '; '); paths: $($arrChangedPaths -join '; ').")
        }
        # Only the Gitlink entry changes between these two local trees.
        $strGitlinkPath = 'link-fixture'
        & git -C $strFixtureRoot update-index --add --cacheinfo "160000,$($listRevisions[0]),$strGitlinkPath"
        if ($LASTEXITCODE -ne 0) {
            throw 'Could not install the baseline gitlink fixture.'
        }
        $strGitlinkBaselineTree = & git -C $strFixtureRoot write-tree
        if ($LASTEXITCODE -ne 0 -or [string]$strGitlinkBaselineTree -cnotmatch '\A[0-9a-f]{40}\z') {
            throw 'Could not write the baseline gitlink tree.'
        }
        & git -C $strFixtureRoot update-index --add --cacheinfo "160000,$($listRevisions[1]),$strGitlinkPath"
        if ($LASTEXITCODE -ne 0) {
            throw 'Could not install the changed gitlink fixture.'
        }
        $strGitlinkFinalTree = & git -C $strFixtureRoot write-tree
        if ($LASTEXITCODE -ne 0 -or [string]$strGitlinkFinalTree -cnotmatch '\A[0-9a-f]{40}\z') {
            throw 'Could not write the changed gitlink tree.'
        }
        & git -C $strFixtureRoot config --local diff.ignoreSubmodules all
        if ($LASTEXITCODE -ne 0) {
            throw 'Could not set the fixture Git submodule-ignore policy.'
        }
        $arrGitlinkChanged = @(Read-GitPublishedEndpointChangedPath -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
                -BaselineRevision $strGitlinkBaselineTree -FinalRevision $strGitlinkFinalTree -MaximumBytes 4096)
        if ($arrGitlinkChanged.Count -ne 1 -or
            -not [string]::Equals($arrGitlinkChanged[0], $strGitlinkPath, [StringComparison]::Ordinal)) {
            throw 'The full tree comparison did not include exactly the changed gitlink.'
        }
        Write-Verbose 'Checking classification promotion from the accepted baseline.'
        $arrFixtureBaselinePaths = @(Read-GitTrackedPath -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
                -Revision $listRevisions[0] -MaximumBytes 4096)
        $arrFixtureFinalPaths = @(Read-GitTrackedPath -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
                -Revision $listRevisions[2] -MaximumBytes 4096)
        $objFixtureBaselineClassification = Get-DocumentMetadataClassificationContext -ErrorAction Stop `
            -Content (Read-GitRevisionText -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
                -Revision $listRevisions[0] -RepositoryRelativePath '.github/document-metadata-classification.json' `
                -MaximumBytes 4096 -RequireRegularFile) -TrackedPath $arrFixtureBaselinePaths
        $objFixtureFinalClassification = Get-DocumentMetadataClassificationContext -ErrorAction Stop `
            -Content (Read-GitRevisionText -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
                -Revision $listRevisions[2] -RepositoryRelativePath '.github/document-metadata-classification.json' `
                -MaximumBytes 4096 -RequireRegularFile) -TrackedPath $arrFixtureFinalPaths
        if ($null -ne $objFixtureBaselineClassification.Failure -or
            $null -ne $objFixtureFinalClassification.Failure) {
            throw 'The real promotion classification fixture is invalid.'
        }
        $boolFixturePromotion = Test-InitialMetadataCoveragePath -ErrorAction Stop `
            -HasTrustedBaselineManifest $true `
            -TrustedBaselineExemptPath $objFixtureBaselineClassification.ExemptPaths `
            -RepositoryRelativePath 'README.md'
        $strCommittedPromotedReadme = Read-GitRevisionText -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
            -Revision $listRevisions[2] -RepositoryRelativePath 'README.md' `
            -MaximumBytes 4096 -RequireRegularFile
        $arrDiscoveredPromotionPaths = @(Get-DiscoveredGovernedMarkdownDocumentPath -ErrorAction Stop `
                -CandidatePath $arrFixtureFinalPaths -KnownGovernedPath @('fixture.md') `
                -ExemptPath $objFixtureFinalClassification.ExemptPaths)
        if (-not $boolFixturePromotion -or
            -not (Test-OrdinalStringArrayMembership -ErrorAction Stop -Value $arrDiscoveredPromotionPaths `
                -Candidate 'README.md') -or
            @(Get-PublishedEndpointLastUpdatedFailure -ErrorAction Stop -Name 'README.md' `
                -CurrentContent $strCommittedPromotedReadme -BaseContent $null `
                -TrustedEventUtcDate '' -RequireCurrentMaximumDateForRenderedChange $true).Count -ne 0) {
            throw 'Trusted Git-object exemption removal did not become valid governed coverage.'
        }

    } catch {
        $objPrimaryFixtureFailure = $_
        throw
    } finally {
        Remove-ProtectedAgentTestFixture -Directory $objProtectedFixture -ChildName 'fixture' `
            -PrimaryFailure $objPrimaryFixtureFailure -Confirm:$false -WhatIf:$false
    }
}

function Assert-BoundedFixtureScriptMatch {
    # .SYNOPSIS
    # Verifies the observed bytes of one installed fixture script.
    #
    # .DESCRIPTION
    # Checks the exact role under its private fixture root. Reads at most the
    # admitted byte count plus one overflow-detection byte, with managed
    # read-ahead disabled. Checks path and file observations around the read.
    # Requires resolution to the same absolute FileSystem path.
    # The caller keeps the enclosing protection through the separate child open.
    #
    # .PARAMETER ProtectedRoot
    # The protected enclosing directory that the caller holds through launch.
    #
    # .PARAMETER FixtureRoot
    # The exact private root created by the author or admission fixture.
    #
    # .PARAMETER Role
    # The author checker, admission checker, or admission self-test checker.
    #
    # .PARAMETER ActualPath
    # The exact absolute path that the fixture will use.
    #
    # .PARAMETER ExpectedBytes
    # The already admitted strict UTF-8 bytes expected at this point.
    #
    # .PARAMETER FileInquiry
    # The fixture's bounded native inquiry for regular-file identity.
    #
    # .PARAMETER PolicyWorktree
    # Selects the fixed nested worktree for the author checker only.
    #
    # .PARAMETER OriginalAuthorByteCount
    # The admitted original author checker size for a generated checker.
    # Generated author checkers may grow by at most 256 bytes.
    #
    # .EXAMPLE
    # # From the admitted policy fixture, after installing the original main script:
    # Assert-BoundedFixtureScriptMatch -FixtureRoot $strFixtureRoot -Role 'AdmissionChecker' -ProtectedRoot $ProtectedRoot `
    #     -ActualPath $strValidatorPath -ExpectedBytes $ValidatorBytes -FileInquiry $InstalledFileInquiry -ErrorAction Stop
    #
    # # Produces no output when the exact role path and the admitted bytes match.
    #
    # .EXAMPLE
    # # From the same fixture, change one admitted byte in a separate expected array:
    # $arrMismatch = [byte[]]$ValidatorBytes.Clone()
    # $arrMismatch[0] = $arrMismatch[0] -bxor 1
    # Assert-BoundedFixtureScriptMatch -FixtureRoot $strFixtureRoot -Role 'AdmissionChecker' -ProtectedRoot $ProtectedRoot `
    #     -ActualPath $strValidatorPath -ExpectedBytes $arrMismatch -FileInquiry $InstalledFileInquiry
    #
    # # Throws a byte-mismatch error because the observed file still has the original bytes.
    #
    # .EXAMPLE
    # # From the same fixture, supply an empty expected array:
    # Assert-BoundedFixtureScriptMatch -FixtureRoot $strFixtureRoot -Role 'AdmissionChecker' -ProtectedRoot $ProtectedRoot `
    #     -ActualPath $strValidatorPath -ExpectedBytes ([byte[]]@()) -FileInquiry $InstalledFileInquiry
    #
    # # The mandatory byte-array parameter rejects the empty input before the read.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. A failed comparison throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Callers use named arguments.
    # Version: 2.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][string] $ProtectedRoot,
        [Parameter(Mandatory)][string] $FixtureRoot,
        [Parameter(Mandatory)]
        [ValidateSet('AuthorChecker', 'AdmissionChecker', 'AdmissionSelfTest', IgnoreCase = $false)]
        [string] $Role,
        [Parameter(Mandatory)][string] $ActualPath,
        [Parameter(Mandatory)][byte[]] $ExpectedBytes,
        [Parameter(Mandatory)][scriptblock] $FileInquiry,
        [Parameter()][switch] $PolicyWorktree,
        [Parameter()][ValidateRange(1, 1048576)][int] $OriginalAuthorByteCount
    )

    $boolAuthorChecker = [string]::Equals($Role, 'AuthorChecker', [StringComparison]::Ordinal)
    $boolAdmissionSelfTest = [string]::Equals($Role, 'AdmissionSelfTest', [StringComparison]::Ordinal)
    if (-not $boolAuthorChecker -and -not $boolAdmissionSelfTest -and
        -not [string]::Equals($Role, 'AdmissionChecker', [StringComparison]::Ordinal)) {
        throw 'Fixture script verification requires an exact fixture role.'
    }

    $intMaximumBytes = 1048576
    $strRootPattern = '\Aagent-classification-admission-[0-9a-f]{32}\z'
    if ($boolAuthorChecker) {
        $strRootPattern = '\Aagent-author-finalization-[0-9a-f]{32}\z'
        if ($OriginalAuthorByteCount -ne 0 -and -not $PolicyWorktree) {
            $intMaximumBytes = $OriginalAuthorByteCount + 256
        }
    } elseif ($PolicyWorktree -or $OriginalAuthorByteCount -ne 0) {
        throw 'Admission fixture reads require the original admission root and role.'
    }
    if ($ExpectedBytes.Length -lt 1 -or $ExpectedBytes.Length -gt $intMaximumBytes) {
        throw 'The admitted fixture script length exceeds its role limit or is empty.'
    }

    $strTemporaryRoot = Get-ExactFixtureTemporaryRoot
    $strProtectedName = [IO.Path]::GetFileName($ProtectedRoot)
    $strRootName = [IO.Path]::GetFileName($FixtureRoot)
    if ($strProtectedName -cnotmatch '\Aagent-fixture-[0-9a-f]{32}\z' -or
        -not [string]::Equals($ProtectedRoot, [IO.Path]::Combine($strTemporaryRoot, $strProtectedName),
            [StringComparison]::Ordinal) -or $strRootName -cnotmatch $strRootPattern -or
        -not [string]::Equals($FixtureRoot, [IO.Path]::Combine($ProtectedRoot, $strRootName), [StringComparison]::Ordinal)) {
        throw 'Fixture script verification requires its exact owned temporary root.'
    }

    $arrComponents = @($strProtectedName, $strRootName)
    $strCheckerRoot = $FixtureRoot
    if ($PolicyWorktree) {
        $arrComponents += 'policy-worktree'
        $strCheckerRoot = [IO.Path]::Combine($FixtureRoot, 'policy-worktree')
    }
    $strFileName = if ($boolAdmissionSelfTest) {
        'Test-AgentInstructions.SelfTest.ps1'
    } else {
        'Test-AgentInstructions.ps1'
    }
    $arrComponents += @('.github', 'workflows', $strFileName)
    if (-not [string]::Equals($ActualPath, [IO.Path]::Combine($strCheckerRoot, '.github', 'workflows', $strFileName), [StringComparison]::Ordinal)) {
        throw 'Fixture script verification requires the exact path for its role.'
    }

    $scriptblockObservePath = {
        $strComponentPath = $strTemporaryRoot
        $objOptions = [IO.EnumerationOptions]::new()
        $objOptions.AttributesToSkip = [IO.FileAttributes]0
        $objOptions.IgnoreInaccessible = $false
        for ($intComponent = 0; $intComponent -lt $arrComponents.Count; $intComponent++) {
            $strName = $arrComponents[$intComponent]
            $objParent = [IO.DirectoryInfo]::new($strComponentPath)
            $objEntry = $null
            foreach ($objCandidate in $objParent.EnumerateFileSystemInfos($strName, $objOptions)) {
                if ([string]::Equals($objCandidate.Name, $strName, [StringComparison]::Ordinal)) {
                    $objEntry = $objCandidate
                    break
                }
            }
            if ($null -eq $objEntry) {
                throw 'Fixture script verification could not find its exact path component.'
            }
            $strComponentPath = $objEntry.FullName
            $objItem = Microsoft.PowerShell.Management\Get-Item -LiteralPath $strComponentPath -Force -ErrorAction Stop
            $boolLeaf = $intComponent -eq ($arrComponents.Count - 1)
            $objLinkType = $objItem.PSObject.Properties['LinkType']
            if (($objEntry.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0 -or
                ($objItem.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0 -or
                ($null -ne $objLinkType -and -not [string]::IsNullOrEmpty($objLinkType.Value)) -or
                ($boolLeaf -and $objItem -isnot [IO.FileInfo]) -or
                (-not $boolLeaf -and $objItem -isnot [IO.DirectoryInfo])) {
                throw 'Fixture script verification refused an unsafe path component.'
            }
            [pscustomobject]@{
                Path = $strComponentPath
                Type = $objItem.GetType()
                Created = $objItem.CreationTimeUtc.Ticks
            }
        }
    }

    $arrBefore = @(& $scriptblockObservePath)
    if ($arrBefore.Count -ne $arrComponents.Count) {
        throw 'The fixture script observation before the read did not match the expected component count.'
    }
    if (-not [string]::Equals($arrBefore[-1].Path, $ActualPath, [StringComparison]::Ordinal)) {
        throw 'The observed fixture file does not have its exact role path.'
    }
    $objFixtureProvider = $null
    $objFixtureDrive = $null
    $strFixtureProviderPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath(
        $ActualPath, [ref]$objFixtureProvider, [ref]$objFixtureDrive
    )
    if ($null -eq $objFixtureProvider -or
        -not [string]::Equals($objFixtureProvider.Name, 'FileSystem', [StringComparison]::Ordinal) -or
        -not [string]::Equals($strFixtureProviderPath, $ActualPath, [StringComparison]::Ordinal)) {
        throw 'The fixture script did not resolve to its exact absolute FileSystem path.'
    }
    $strBeforeIdentity = & $FileInquiry $ActualPath
    # The paired fixture-read exception requires a hard stream byte limit.
    $objStream = [IO.FileStream]::new(
        $strFixtureProviderPath, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::Read, 1)
    try {
        $hashtableReadArguments = @{
            Stream = $objStream
            MaximumBytes = $ExpectedBytes.Length
            DisplayName = 'Installed fixture script'
        }
        $arrActualBytes = Read-BoundedStreamData @hashtableReadArguments
    } finally {
        $objStream.Dispose()
    }

    $strAfterIdentity = & $FileInquiry $ActualPath
    $arrAfter = @(& $scriptblockObservePath)
    if ($arrAfter.Count -ne $arrComponents.Count) {
        throw 'The fixture script observation after the read did not match the expected component count.'
    }
    if (-not [string]::Equals($strAfterIdentity, $strBeforeIdentity, [StringComparison]::Ordinal)) {
        throw 'The fixture script identity changed during the bounded read.'
    }
    for ($intComponent = 0; $intComponent -lt $arrBefore.Length; $intComponent++) {
        $objBefore = $arrBefore[$intComponent]
        $objAfter = $arrAfter[$intComponent]
        if (-not [string]::Equals($objAfter.Path, $objBefore.Path, [StringComparison]::Ordinal) -or
            $objAfter.Type -ne $objBefore.Type -or $objAfter.Created -ne $objBefore.Created) {
            throw 'The fixture script path changed during the bounded read.'
        }
    }
    if (-not [Collections.StructuralComparisons]::StructuralEqualityComparer.Equals(
            $ExpectedBytes, $arrActualBytes)) {
        throw 'The installed fixture script bytes do not match the admitted input.'
    }
}

function Invoke-ValidatorFixtureProcess {
    # .SYNOPSIS
    # Runs an exact private PowerShell fixture and captures its native status.
    #
    # .DESCRIPTION
    # Starts the verified absolute host without a shell. Retains the current
    # FileSystem working directory and passes each argument unchanged. Reads
    # bounded stdout and stderr under one deadline. Emits their full UTF-8
    # text with stdout first and native exit status as data. Disables ANSI
    # decoration for the child so the diagnostic text can be compared exactly.
    #
    # .PARAMETER HostPath
    # The absolute path of the current verified PowerShell executable.
    #
    # .PARAMETER Argument
    # The exact child arguments in native order.
    #
    # .EXAMPLE
    # $objResult = Invoke-ValidatorFixtureProcess -HostPath $strHostPath `
    #     -Argument @('-NoProfile', '-File', $strAcceptedCheckerPath)
    #
    # # A successful quiet fixture produces empty Output and ExitCode 0.
    #
    # .EXAMPLE
    # $objResult = Invoke-ValidatorFixtureProcess -HostPath $strHostPath `
    #     -Argument @('-NoProfile', '-File', $strRefusingCheckerPath)
    #
    # # An expected nonzero child produces diagnostic text and its native exit.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [pscustomobject] Output is the combined UTF-8 string. ExitCode is the
    # native integer result. Transport and decoding failures throw.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][string] $HostPath,
        [Parameter(Mandatory)][string[]] $Argument
    )

    $strVerifiedHostPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path $HostPath
    if (-not [IO.File]::Exists($strVerifiedHostPath)) {
        throw 'The validator fixture requires its verified absolute PowerShell host.'
    }
    $objLocation = Get-Location -ErrorAction Stop
    if (-not [string]::Equals($objLocation.Provider.Name, 'FileSystem', [StringComparison]::Ordinal)) {
        throw 'The validator fixture requires an exact FileSystem working directory.'
    }
    $objStartInfo = [Diagnostics.ProcessStartInfo]::new($strVerifiedHostPath)
    $objStartInfo.WorkingDirectory = $objLocation.ProviderPath
    $objStartInfo.UseShellExecute = $false
    $objStartInfo.CreateNoWindow = $true
    $objStartInfo.RedirectStandardOutput = $true
    $objStartInfo.RedirectStandardError = $true
    $objStartInfo.Environment['NO_COLOR'] = '1'
    foreach ($strArgument in $Argument) {
        $objStartInfo.ArgumentList.Add($strArgument)
    }
    $objProcess = [Diagnostics.Process]::new()
    $objProcess.StartInfo = $objStartInfo
    $objResult = Read-BoundedProcessData -Process $objProcess -MaximumBytes 1048576 `
        -MaximumStandardErrorBytes 1048576 -TimeoutMilliseconds 60000 -DisplayName 'Private PowerShell validator fixture'
    $strOutput = ConvertFrom-StrictUtf8Data -Bytes $objResult.Bytes -DisplayName 'Validator fixture standard output'
    $strError = ConvertFrom-StrictUtf8Data -Bytes $objResult.StandardErrorBytes -DisplayName 'Validator fixture standard error'
    if ($strOutput.Length -gt 0 -and $strError.Length -gt 0 -and
        -not $strOutput.EndsWith([string][char]10, [StringComparison]::Ordinal)) {
        $strOutput += [char]10
    }
    return [pscustomobject]@{ Output = $strOutput + $strError; ExitCode = $objResult.ExitCode }
}


function Assert-ClassificationAdmissionGitFixture {
    # .SYNOPSIS
    # Tests exact accepted-base classification admission without parser dependencies.
    #
    # .DESCRIPTION
    # Runs the installed fixture validator at B against inert H data and rejects
    # mixed policy/data bypasses. Candidate executable bytes must never execute.
    # Verbose reports progress during setup and admission checks.
    #
    # .PARAMETER ProtectedRoot
    # The protected enclosing directory held by the self-test through cleanup.
    #
    # .PARAMETER ValidatorBytes
    # The verified bounded snapshot bytes from the original validator.
    #
    # .PARAMETER SelfTestValidatorBytes
    # The verified bounded snapshot bytes from the original self-test validator.
    #
    # .PARAMETER FileInquiry
    # The bounded native identity inquiry shared with the author fixture.
    #
    # .EXAMPLE
    # $hashtableAdmissionArguments = @{
    #     ProtectedRoot = $objIntegrationDirectory.Path
    #     ValidatorBytes = $arrMainRoles[0].Bytes
    #     SelfTestValidatorBytes = $arrSelfTestRoles[0].Bytes
    #     FileInquiry = $scriptblockFileInquiry
    # }
    # $arrAdmissionOutput = @(Assert-ClassificationAdmissionGitFixture @hashtableAdmissionArguments)
    #
    # # The prepared validator bytes and bounded inquiry pass the
    # # fixture. The returned output array is empty.
    #
    # .EXAMPLE
    # Assert-ClassificationAdmissionGitFixture @hashtableAdmissionArguments -Verbose
    #
    # # Reports fixture setup and admission checks on the Verbose stream.
    # # An admission failure throws.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. The function throws when a fixture fails or the caller stops on a
    # Verbose message.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 2.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][string] $ProtectedRoot,
        [Parameter(Mandatory)][byte[]] $ValidatorBytes,
        [Parameter(Mandatory)][byte[]] $SelfTestValidatorBytes,
        [Parameter(Mandatory)][scriptblock] $FileInquiry
    )
    $intValidatorLimit = 1048576
    if ($ValidatorBytes.Length -gt $intValidatorLimit -or $SelfTestValidatorBytes.Length -gt $intValidatorLimit) {
        throw 'Admission fixture source scripts exceed the executable input limit.'
    }
    $null = ConvertFrom-StrictUtf8Data -Bytes $ValidatorBytes -DisplayName 'Admission fixture validator'
    $null = ConvertFrom-StrictUtf8Data -Bytes $SelfTestValidatorBytes -DisplayName 'Admission fixture self-test validator'

    $strFixtureRoot = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($ProtectedRoot,
            'agent-classification-admission-' + [Guid]::NewGuid().ToString('N')))
    $strWorkflowDirectory = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strFixtureRoot, '.github', 'workflows'))
    $strEmptyHooks = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strFixtureRoot, 'empty-hooks'))
    $strDocsDirectory = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strFixtureRoot, 'docs'))
    $strReadmePath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strFixtureRoot, 'README.md'))
    $strRunbookPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strDocsDirectory, 'RUNBOOK.md'))
    $strValidatorPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strWorkflowDirectory, 'Test-AgentInstructions.ps1'))
    $strSelfTestValidatorPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strWorkflowDirectory, 'Test-AgentInstructions.SelfTest.ps1'))
    $strManifestPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strFixtureRoot, '.github', 'document-metadata-classification.json'))
    $strHostPath = (Get-Process -Id $PID).Path
    $strPlainManifest = '{"schemaVersion":2,"authorizedExemptionPaths":[],"tier2Paths":["README.md"],"generatedPaths":[]}' + "`n"
    $strAuthorizedManifest = $strPlainManifest.Replace('"authorizedExemptionPaths":[]',
        '"authorizedExemptionPaths":["docs/RUNBOOK.md"]')
    $strActivatedManifest = $strPlainManifest.Replace('["README.md"]', '["README.md","docs/RUNBOOK.md"]')
    $scriptblockCommit = {
        & git -C $strFixtureRoot -c core.autocrlf=false add --all
        if ($LASTEXITCODE -ne 0) {
            throw 'Admission fixture indexing failed.'
        }
        & git -C $strFixtureRoot -c user.name=AdmissionFixture `
            -c user.email=admission-fixture@example.invalid -c commit.gpgsign=false `
            -c "core.hooksPath=$strEmptyHooks" commit --quiet --no-gpg-sign --message=fixture
        if ($LASTEXITCODE -ne 0) {
            throw 'Admission fixture commit failed.'
        }
        ([string](& git -C $strFixtureRoot rev-parse --verify 'HEAD^{commit}')).Trim()
    }
    $scriptblockAssertInstalledScripts = {
        param([scriptblock] $InstalledFileInquiry)
        Assert-BoundedFixtureScriptMatch -ProtectedRoot $ProtectedRoot -FixtureRoot $strFixtureRoot -Role 'AdmissionChecker' `
            -ActualPath $strValidatorPath -ExpectedBytes $ValidatorBytes -FileInquiry $InstalledFileInquiry -ErrorAction Stop
        Assert-BoundedFixtureScriptMatch -ProtectedRoot $ProtectedRoot -FixtureRoot $strFixtureRoot -Role 'AdmissionSelfTest' `
            -ActualPath $strSelfTestValidatorPath -ExpectedBytes $SelfTestValidatorBytes -FileInquiry $InstalledFileInquiry -ErrorAction Stop
    }
    $scriptblockCheck = {
        param([string] $Baseline, [string] $Candidate, [bool] $Accept, [string] $Expected)
        $arrBeforeCheckout = @(& git -C $strFixtureRoot status --porcelain --untracked-files=no)
        if ($LASTEXITCODE -ne 0 -or $arrBeforeCheckout.Count -ne 0) {
            throw 'Admission fixture requires tracked worktree and index bytes clean before checkout.'
        }
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $Baseline
        if ($LASTEXITCODE -ne 0) {
            throw 'Admission baseline checkout failed.'
        }
        $strObservedBaseline = [string](& git -C $strFixtureRoot rev-parse --verify HEAD)
        if ($LASTEXITCODE -ne 0 -or -not [string]::Equals($strObservedBaseline, $Baseline, [StringComparison]::Ordinal)) {
            throw 'Admission baseline checkout did not retain the requested revision.'
        }
        & $scriptblockAssertInstalledScripts $FileInquiry
        $objRun = Invoke-ValidatorFixtureProcess -ErrorAction Stop -HostPath $strHostPath -Argument @(
            '-NoProfile', '-File', $strValidatorPath, '-MetadataClassificationOnly',
            '-InputRevision', $Candidate, '-PublishedBaselineRevision', $Baseline)
        $strOutput = $objRun.Output
        $intExitCode = $objRun.ExitCode
        if (($intExitCode -eq 0) -ne $Accept -or $strOutput -notmatch $Expected) {
            throw "Classification CLI fixture failed ($Accept, exit $intExitCode): $strOutput"
        }
    }
    if ([IO.Directory]::Exists($strFixtureRoot) -or [IO.File]::Exists($strFixtureRoot)) {
        throw 'The protected admission fixture child already exists.'
    }
    [void][IO.Directory]::CreateDirectory($strFixtureRoot)
    $objPrimaryFixtureFailure = $null
    try {
        Write-Verbose 'Preparing the classification admission fixture.'
        foreach ($strDirectory in @($strWorkflowDirectory, $strEmptyHooks, $strDocsDirectory)) {
            [void][IO.Directory]::CreateDirectory($strDirectory)
        }
        $strFixtureRootPrefix = $strFixtureRoot + [IO.Path]::DirectorySeparatorChar
        foreach ($strOutputPath in @($strValidatorPath, $strSelfTestValidatorPath, $strManifestPath,
                $strReadmePath, $strRunbookPath)) {
            if (-not [IO.Path]::GetFullPath($strOutputPath).StartsWith(
                    $strFixtureRootPrefix, [StringComparison]::Ordinal)) {
                throw 'Admission fixture preflight refused a path outside its private directory.'
            }
            try {
                Assert-NewFixtureOutputWriteability -Path $strOutputPath -ErrorAction Stop
                if ([IO.File]::Exists($strOutputPath) -or [IO.Directory]::Exists($strOutputPath)) {
                    throw 'The preflight path remained after deletion.'
                }
            } catch {
                throw [IO.IOException]::new(
                    "Admission fixture could not create, write and remove $([IO.Path]::GetFileName($strOutputPath)).",
                    $_.Exception)
            }
        }
        & git -C $strFixtureRoot -c "init.templateDir=$strEmptyHooks" init --quiet --initial-branch=fixture
        if ($LASTEXITCODE -ne 0) {
            throw 'Admission fixture initialization failed.'
        }
        & git -C $strFixtureRoot config --local core.autocrlf false
        if ($LASTEXITCODE -ne 0) {
            throw 'Admission fixture could not set its local checkout normalization.'
        }
        [IO.File]::WriteAllBytes($strValidatorPath, $ValidatorBytes)
        [IO.File]::WriteAllBytes($strSelfTestValidatorPath, $SelfTestValidatorBytes)
        & $scriptblockAssertInstalledScripts $FileInquiry
        [IO.File]::WriteAllText($strManifestPath, $strPlainManifest, [Text.UTF8Encoding]::new($false))
        [IO.File]::WriteAllText($strReadmePath, "# Onboarding`n", [Text.UTF8Encoding]::new($false))
        [IO.File]::WriteAllText($strRunbookPath, "# Procedure`n", [Text.UTF8Encoding]::new($false))
        $strBaseline = & $scriptblockCommit
        Write-Verbose 'Checking baseline and compiled-file name admission.'
        # This accepted fixture installs the proposed checker; it is not native first-install authority.
        & $scriptblockCheck $strBaseline $strBaseline $true 'Metadata classification data validated'
        # Complete-name rejection precedes metadata-only's return and uses H,
        # never historical B or the filesystem's type/existence filters.
        $strArtifactBlob = ([string](& git -C $strFixtureRoot rev-parse 'HEAD:README.md')).Trim()
        if ($LASTEXITCODE -ne 0 -or $strArtifactBlob -cnotmatch '^[0-9a-f]{40}$') {
            throw 'Compiled-name fixture blob identity failed.'
        }
        foreach ($arrArtifact in @(
                ,@('100644', 'compiled.PYC')
                ,@('100755', 'compiled.PYO')
                ,@('120000', 'compiled.PYD')
                ,@('160000', 'pkg/__PYCACHE__/entry')
            )) {
            $strMode = $arrArtifact[0]
            $strArtifactPath = $arrArtifact[1]
            $strArtifactObject = if ($strMode -ceq '160000') {
                $strBaseline
            } else {
                $strArtifactBlob
            }
            & git -C $strFixtureRoot update-index --add --cacheinfo "$strMode,$strArtifactObject,$strArtifactPath"
            if ($LASTEXITCODE -ne 0) {
                throw 'Compiled-name fixture indexing failed.'
            }
            $strIndexedEntry = [string](& git -C $strFixtureRoot ls-files --stage -- $strArtifactPath)
            if ($LASTEXITCODE -ne 0 -or
                -not [string]::Equals($strIndexedEntry, "$strMode $strArtifactObject 0`t$strArtifactPath",
                    [StringComparison]::Ordinal)) {
                throw 'Compiled-name fixture index mode or object changed.'
            }
            $strCandidateArtifactFullPath = Get-WindowsSafeRepositoryPath -ErrorAction Stop `
                -RepositoryRootPath $strFixtureRoot -RepositoryRelativePath $strArtifactPath
            $strArtifactFullPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path $strCandidateArtifactFullPath
            if ([IO.File]::Exists($strArtifactFullPath) -or [IO.Directory]::Exists($strArtifactFullPath)) {
                throw 'Compiled-name fixture unexpectedly materialized a payload.'
            }
            $arrIndexedPaths = @(Read-GitTrackedPath -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -MaximumBytes 1048576)
            if (-not (Test-OrdinalStringArrayMembership -ErrorAction Stop -Value $arrIndexedPaths -Candidate $strArtifactPath)) {
                throw 'Compiled-name fixture omitted an indexed path.'
            }
            $objLocalRun = Invoke-ValidatorFixtureProcess -ErrorAction Stop -HostPath $strHostPath -Argument @(
                '-NoProfile', '-File', $strValidatorPath, '-RequireStagedInputMatch')
            $strLocalOutput = $objLocalRun.Output
            $intLocalExit = $objLocalRun.ExitCode
            if ($intLocalExit -eq 0 -or
                -not $strLocalOutput.Contains('Compiled Python artifacts must not be committed:', [StringComparison]::Ordinal) -or
                -not $strLocalOutput.Contains($strArtifactPath, [StringComparison]::Ordinal)) {
                throw "Local complete-name admission failed for $strMode $strArtifactPath`: $strLocalOutput"
            }
            $strArtifactTree = ([string](& git -C $strFixtureRoot write-tree)).Trim()
            if ($LASTEXITCODE -ne 0 -or $strArtifactTree -cnotmatch '^[0-9a-f]{40}$') {
                throw 'Compiled-name fixture tree identity failed.'
            }
            $strArtifactCandidate = ([string](& git -C $strFixtureRoot -c user.name=AdmissionFixture `
                    -c user.email=admission-fixture@example.invalid -c commit.gpgsign=false `
                    commit-tree $strArtifactTree -p $strBaseline -m compiled-name)).Trim()
            if ($LASTEXITCODE -ne 0 -or $strArtifactCandidate -cnotmatch '^[0-9a-f]{40}$') {
                throw 'Compiled-name fixture candidate identity failed.'
            }
            $strArtifactObjectType = if ($strMode -ceq '160000') {
                'commit'
            } else {
                'blob'
            }
            $strRevisionEntry = [string](& git -C $strFixtureRoot ls-tree $strArtifactCandidate -- $strArtifactPath)
            if ($LASTEXITCODE -ne 0 -or
                -not [string]::Equals(
                    $strRevisionEntry, "$strMode $strArtifactObjectType $strArtifactObject`t$strArtifactPath",
                    [StringComparison]::Ordinal
                )) {
                throw 'Compiled-name fixture exact H mode or object changed.'
            }
            $arrRevisionPaths = @(Read-GitTrackedPath -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
                    -Revision $strArtifactCandidate -MaximumBytes 1048576)
            if (-not (Test-OrdinalStringArrayMembership -ErrorAction Stop -Value $arrRevisionPaths -Candidate $strArtifactPath)) {
                throw 'Compiled-name fixture omitted an exact H path.'
            }
            & git -C $strFixtureRoot read-tree $strBaseline
            if ($LASTEXITCODE -ne 0) {
                throw 'Compiled-name fixture index restoration failed.'
            }
            & $scriptblockCheck $strBaseline $strArtifactCandidate $false `
                ('Compiled Python artifacts must not be committed: ' + [regex]::Escape($strArtifactPath))
            if ($strMode -ceq '100644') {
                # A matching historical B cannot reject a clean target H.
                & $scriptblockCheck $strArtifactCandidate $strBaseline $true 'Metadata classification data validated'
                [IO.File]::Delete($strArtifactFullPath)
                $objUnchangedRun = Invoke-ValidatorFixtureProcess -ErrorAction Stop -HostPath $strHostPath -Argument @(
                    '-NoProfile', '-File', $strValidatorPath, '-RequireStagedInputMatch')
                $strUnchangedOutput = $objUnchangedRun.Output
                $intUnchangedExit = $objUnchangedRun.ExitCode
                if ($intUnchangedExit -eq 0 -or -not $strUnchangedOutput.Contains(
                        'Compiled Python artifacts must not be committed: compiled.PYC', [StringComparison]::Ordinal)) {
                    throw 'An unchanged indexed artifact with an unstaged deletion bypassed the name rule.'
                }
            }
            & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strBaseline
            if ($LASTEXITCODE -ne 0) {
                throw 'Compiled-name fixture baseline restoration failed.'
            }
        }
        Write-Verbose 'Checking generated-file authorization and path case.'
        $strGeneratedManifest = '{"schemaVersion":2,"authorizedExemptionPaths":[],"tier2Paths":[],"generatedPaths":["README.md"]}' + "`n"
        [IO.File]::WriteAllText($strManifestPath, $strGeneratedManifest, [Text.UTF8Encoding]::new($false))
        [IO.File]::WriteAllText($strReadmePath,
            "# Reader`n`n- **Status:** Broken`n- **Last Updated:** 2099-99-99`n", [Text.UTF8Encoding]::new($false))
        [IO.File]::WriteAllText($strValidatorPath, "throw 'CANDIDATE_EXECUTED'`n", [Text.UTF8Encoding]::new($false))
        $strReclassifiedCandidate = & $scriptblockCommit
        & $scriptblockCheck $strBaseline $strReclassifiedCandidate $false '(?s)unauthenticated generated status:.*README[.]md'
        # The existing published path-authorization route still permits activation.
        $strReadmeAuthorization = '{"schemaVersion":2,"authorizedExemptionPaths":["README.md"],"tier2Paths":[],"generatedPaths":[]}' + "`n"
        [IO.File]::WriteAllText($strManifestPath, $strReadmeAuthorization, [Text.UTF8Encoding]::new($false))
        $strReadmeAuthorizedBaseline = & $scriptblockCommit
        & $scriptblockCheck $strBaseline $strReadmeAuthorizedBaseline $true 'Metadata classification data validated'
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strReadmeAuthorizedBaseline
        if ($LASTEXITCODE -ne 0) {
            throw 'Generated authorization baseline checkout failed.'
        }
        [IO.File]::WriteAllText($strManifestPath, $strGeneratedManifest, [Text.UTF8Encoding]::new($false))
        $strGeneratedCandidate = & $scriptblockCommit
        & $scriptblockCheck $strReadmeAuthorizedBaseline $strGeneratedCandidate $true 'Metadata classification data validated'
        & $scriptblockCheck $strGeneratedCandidate $strGeneratedCandidate $true 'Metadata classification data validated'
        # The first pair passed, and the second check verified these installed launchers.
        $strActualCheckout = [string](& git -C $strFixtureRoot rev-parse --verify 'HEAD^{commit}')
        if ($LASTEXITCODE -ne 0 -or
            -not [string]::Equals($strActualCheckout, $strGeneratedCandidate, [StringComparison]::Ordinal) -or
            [string]::Equals($strActualCheckout, $strReadmeAuthorizedBaseline, [StringComparison]::Ordinal)) {
            throw 'The classification fixture requires an observed checkout different from the accepted baseline.'
        }
        $objWrongCheckoutRun = Invoke-ValidatorFixtureProcess -ErrorAction Stop -HostPath $strHostPath -Argument @(
            '-NoProfile', '-File', $strValidatorPath, '-MetadataClassificationOnly',
            '-InputRevision', $strGeneratedCandidate, '-PublishedBaselineRevision', $strReadmeAuthorizedBaseline)
        $strWrongCheckoutOutput = $objWrongCheckoutRun.Output
        $intWrongCheckoutExitCode = $objWrongCheckoutRun.ExitCode
        $strCheckoutDiagnostic = 'The trusted instruction checker must be checked out at the accepted baseline.'
        # The child can render an exact diagnostic over multiple PowerShell error lines.
        $strWordSeparator = '(?: |\r?\n[ \t]*\|[ \t]+)'
        $strDiagnosticText = [regex]::Escape($strCheckoutDiagnostic).Replace('\ ', $strWordSeparator)
        $strDiagnosticPattern = '(?m)^(?:[ \t]*\|[ \t]+|Exception:[ \t]+)?' + $strDiagnosticText + '(?=\r?$)'
        if ($intWrongCheckoutExitCode -eq 0 -or -not [regex]::IsMatch($strWrongCheckoutOutput, $strDiagnosticPattern)) {
            throw "The classification fixture did not report the expected checkout mismatch: $strWrongCheckoutOutput"
        }
        # Existing generated provenance cannot authorize a nonregular Git entry.
        # Keep these candidate objects out of the regular baseline checkout.
        foreach ($strMode in @('100755', '120000', '160000')) {
            & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strGeneratedCandidate
            if ($LASTEXITCODE -ne 0) {
                throw 'Generated type baseline checkout failed.'
            }
            $strObject = if ($strMode -ceq '160000') {
                $strGeneratedCandidate
            } else {
                ([string](& git -C $strFixtureRoot rev-parse 'HEAD:README.md')).Trim()
            }
            & git -C $strFixtureRoot update-index --cacheinfo "$strMode,$strObject,README.md"
            if ($LASTEXITCODE -ne 0) {
                throw 'Generated type fixture indexing failed.'
            }
            $strModeTree = & git -C $strFixtureRoot write-tree
            if ($LASTEXITCODE -ne 0 -or $strModeTree -cnotmatch '^[0-9a-f]{40}$') {
                throw 'Generated type fixture tree failed.'
            }
            $strModeCandidate = & git -C $strFixtureRoot -c user.name=AdmissionFixture `
                -c user.email=admission-fixture@example.invalid -c commit.gpgsign=false `
                commit-tree $strModeTree -p $strGeneratedCandidate -m mode
            if ($LASTEXITCODE -ne 0 -or $strModeCandidate -cnotmatch '^[0-9a-f]{40}$') {
                throw 'Generated type fixture commit failed.'
            }
            $strCandidateTree = & git -C $strFixtureRoot rev-parse "$strModeCandidate^{tree}"
            if ($LASTEXITCODE -ne 0 -or
                -not [string]::Equals($strCandidateTree, $strModeTree, [StringComparison]::Ordinal)) {
                throw 'Generated type fixture tree identity changed.'
            }
            $strCandidateParent = & git -C $strFixtureRoot rev-parse "$strModeCandidate^"
            if ($LASTEXITCODE -ne 0 -or
                -not [string]::Equals($strCandidateParent, $strGeneratedCandidate, [StringComparison]::Ordinal)) {
                throw 'Generated type fixture parent changed.'
            }
            $strObjectType = if ($strMode -ceq '160000') {
                'commit'
            } else {
                'blob'
            }
            $strCandidateEntry = & git -C $strFixtureRoot ls-tree $strModeCandidate -- README.md
            if ($LASTEXITCODE -ne 0 -or
                -not [string]::Equals($strCandidateEntry, "$strMode $strObjectType $strObject`tREADME.md",
                    [StringComparison]::Ordinal)) {
                throw 'Generated type fixture entry changed.'
            }
            & git -C $strFixtureRoot read-tree $strGeneratedCandidate
            if ($LASTEXITCODE -ne 0) {
                throw 'Generated type fixture index restoration failed.'
            }
            $strRestoredHead = & git -C $strFixtureRoot rev-parse HEAD
            if ($LASTEXITCODE -ne 0 -or
                -not [string]::Equals($strRestoredHead, $strGeneratedCandidate, [StringComparison]::Ordinal)) {
                throw 'Generated type fixture changed the baseline checkout.'
            }
            $arrRestoredStatus = @(& git -C $strFixtureRoot status --porcelain --untracked-files=no)
            if ($LASTEXITCODE -ne 0 -or $arrRestoredStatus.Count -ne 0) {
                throw 'Generated type fixture did not restore a clean baseline index and worktree.'
            }
            & $scriptblockCheck $strGeneratedCandidate $strModeCandidate $false 'not one regular 100644 blob'
            & $scriptblockCheck $strReadmeAuthorizedBaseline $strModeCandidate $false 'not one regular 100644 blob'
        }
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strGeneratedCandidate
        if ($LASTEXITCODE -ne 0) {
            throw 'Generated type fixture restoration failed.'
        }

        [IO.File]::WriteAllText($strManifestPath, $strPlainManifest, [Text.UTF8Encoding]::new($false))
        $strTier2Candidate = & $scriptblockCommit
        & $scriptblockCheck $strGeneratedCandidate $strTier2Candidate $true 'Metadata classification data validated'
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strBaseline
        if ($LASTEXITCODE -ne 0) {
            throw 'Category fixture baseline restoration failed.'
        }
        [IO.File]::WriteAllText($strManifestPath, $strActivatedManifest, [Text.UTF8Encoding]::new($false))
        [IO.File]::WriteAllText($strValidatorPath,
            "throw 'CANDIDATE_EXECUTED'`n", [Text.UTF8Encoding]::new($false))
        $strMixedCandidate = & $scriptblockCommit
        & $scriptblockCheck $strBaseline $strMixedCandidate $false 'docs/RUNBOOK.md'
        [IO.File]::WriteAllText($strManifestPath,
            $strActivatedManifest.Replace('"authorizedExemptionPaths":[]',
                '"authorizedExemptionPaths":["docs/RUNBOOK.md"]'), [Text.UTF8Encoding]::new($false))
        $strCombinedCandidate = & $scriptblockCommit
        & $scriptblockCheck $strBaseline $strCombinedCandidate $false 'docs/RUNBOOK.md'
        [IO.File]::WriteAllText($strManifestPath, $strAuthorizedManifest, [Text.UTF8Encoding]::new($false))
        $strAuthorizationCandidate = & $scriptblockCommit
        & $scriptblockCheck $strBaseline $strAuthorizationCandidate $true 'Metadata classification data validated'
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strAuthorizationCandidate
        if ($LASTEXITCODE -ne 0) {
            throw 'Authorization baseline checkout failed.'
        }
        $strAuthorizedBaseline = $strAuthorizationCandidate
        [IO.File]::WriteAllText($strManifestPath, $strActivatedManifest, [Text.UTF8Encoding]::new($false))
        $strActivatedCandidate = & $scriptblockCommit
        & $scriptblockCheck $strAuthorizedBaseline $strActivatedCandidate $true 'Metadata classification data validated'
        [IO.File]::WriteAllText($strManifestPath, ('{"schemaVersion":1}' + [char]10), [Text.UTF8Encoding]::new($false))
        $strMalformedCandidate = & $scriptblockCommit
        & $scriptblockCheck $strBaseline $strMalformedCandidate $false 'classification manifest'
        [IO.File]::WriteAllText($strManifestPath, (' ' * 32769), [Text.UTF8Encoding]::new($false))
        $strOversizeCandidate = & $scriptblockCommit
        & $scriptblockCheck $strBaseline $strOversizeCandidate $false 'byte|bytes'
        Remove-Item -LiteralPath $strManifestPath -Force -ErrorAction Stop
        $strMissingManifestCandidate = & $scriptblockCommit
        & $scriptblockCheck $strBaseline $strMissingManifestCandidate $false 'document-metadata-classification.json'
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strBaseline
        if ($LASTEXITCODE -ne 0) {
            throw 'Admission fixture baseline restoration failed.'
        }
        $strModeDiagnostic = 'MetadataClassificationOnly requires exact B/H endpoints and cannot run with SelfTest.'
        $arrInvalidClassificationCases = @(
            @{ Arguments = @('-MetadataClassificationOnly'); Diagnostic = $strModeDiagnostic }
            @{
                Arguments = @('-MetadataClassificationOnly', '-SelfTest',
                    '-InputRevision', $strBaseline, '-PublishedBaselineRevision', $strBaseline)
                Diagnostic = $strModeDiagnostic
            }
            @{
                Arguments = @('-MetadataClassificationOnly',
                    '-InputRevision', 'abc', '-PublishedBaselineRevision', $strBaseline)
                Diagnostic = 'Instruction validation requires a full lowercase commit hash.'
            }
        )
        foreach ($objInvalidClassification in $arrInvalidClassificationCases) {
            $arrNativeArguments = @('-NoProfile', '-File', $strValidatorPath) + $objInvalidClassification.Arguments
            $objInvalidRun = Invoke-ValidatorFixtureProcess -ErrorAction Stop -HostPath $strHostPath -Argument $arrNativeArguments
            # The native host can wrap an error message across its display lines.
            $strEscapedDiagnostic = [regex]::Escape($objInvalidClassification.Diagnostic)
            $strWrappedSpace = '(?:[ ]|\r?\n[ \t]*[|][ \t]*)'
            $strRenderedPattern = '(?m)^[ \t]*(?:[|][ \t]*)?' +
                $strEscapedDiagnostic.Replace('\ ', $strWrappedSpace) + '[ \t]*\r?$'
            if ($objInvalidRun.ExitCode -eq 0 -or
                -not [regex]::IsMatch($objInvalidRun.Output, $strRenderedPattern)) {
                throw "The invalid classification command did not report its expected failure: $($objInvalidRun.Output)"
            }
        }
    } catch {
        $objPrimaryFixtureFailure = $_
        throw
    } finally {
        try {
            $objFixtureRootAttributes = try {
                [IO.File]::GetAttributes($strFixtureRoot)
            } catch [IO.FileNotFoundException], [IO.DirectoryNotFoundException] {
                $null
            }
            if ($null -ne $objFixtureRootAttributes) {
                if (($objFixtureRootAttributes -band [IO.FileAttributes]::Directory) -eq 0 -or
                    ($objFixtureRootAttributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
                    throw [IO.IOException]::new('The owned fixture cleanup path is no longer an ordinary directory.')
                }
                Remove-Item -LiteralPath $strFixtureRoot -Recurse -Force -Confirm:$false -WhatIf:$false -ErrorAction Stop
            }
        } catch {
            if ($null -eq $objPrimaryFixtureFailure) {
                throw
            }
            Write-AgentInstructionFailureDetail -Failure $objPrimaryFixtureFailure.Exception -Name 'FixtureRootCleanupFailure' `
                -Value $_.Exception
        }
    }
}

function Assert-AcceptedWorkflowAdmissionFixture {
    # .SYNOPSIS
    # Tests the admission syntax in the workflow's bounded source text.
    #
    # .DESCRIPTION
    # Finds the named validation step in the supported source layout.
    # Parses that PowerShell without executing it. Checks the exact admission
    # marker, endpoint expressions, conditional ancestry, fatal guard, and
    # classifier order.
    # Effective YAML, endpoint values and workflow execution require separate
    # verification of the exact workflow.
    #
    # .PARAMETER WorkflowContent
    # The admitted workflow source used by the existing fixture.
    #
    # .EXAMPLE
    # Assert-AcceptedWorkflowAdmissionFixture -WorkflowContent $strAdmittedWorkflow
    #
    # # Writes no output when the local syntax check and its controls pass.
    #
    # .EXAMPLE
    # Assert-AcceptedWorkflowAdmissionFixture -WorkflowContent $strAdmittedWorkflow -Verbose
    #
    # # Reports that the admission syntax check is running. Failure throws.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. Invalid admission evidence throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param([Parameter(Mandatory)][string] $WorkflowContent)

    Write-Verbose 'Checking the existing accepted workflow admission syntax.'
    $objRunMatch = [regex]::Match($WorkflowContent,
        '(?ms)^      - name: Classify exact PR input and validate ordinary content\r?\n.*?^        run: \|\r?\n(?<run>(?:          [^\r\n]*\r?\n)+)')
    if (-not $objRunMatch.Success) {
        throw 'The accepted-policy validation run block is unavailable.'
    }
    $strRun = [regex]::Replace($objRunMatch.Groups['run'].Value, '(?m)^          ', '')
    $scriptblockCallProof = {
        param([string] $Run)
        $arrTokens = $null
        $arrErrors = $null
        $objAst = [Management.Automation.Language.Parser]::ParseInput($Run, [ref]$arrTokens, [ref]$arrErrors)
        if ($arrErrors.Count -ne 0) {
            return $false
        }
        $arrCalls = @($objAst.FindAll({
                param([Management.Automation.Language.Ast] $objNode)
                if ($objNode -isnot [Management.Automation.Language.CommandAst]) {
                    return $false
                }
                foreach ($objElement in $objNode.CommandElements) {
                    if ([string]::Equals($objElement.Extent.Text, '-MetadataClassificationOnly',
                            [StringComparison]::Ordinal)) {
                        return $true
                    }
                }
                return $false
            }, $true))
        if ($arrCalls.Count -ne 1) {
            return $false
        }
        $objCall = $arrCalls[0]
        if ($objCall.Extent.Text -notmatch '-InputRevision \$env:EXPECTED_HEAD -PublishedBaselineRevision \$env:EXPECTED_BASE') {
            return $false
        }
        $objParent = $objCall.Parent
        while ($null -ne $objParent) {
            if ($objParent -is [Management.Automation.Language.IfStatementAst]) {
                return $false
            }
            $objParent = $objParent.Parent
        }
        $intClassify = $Run.IndexOf('$strResult = & node .github/workflows/Classify-InstructionMaintenance.mjs', [StringComparison]::Ordinal)
        if ($intClassify -lt $objCall.Extent.EndOffset) {
            return $false
        }
        $strFollowing = $Run.Substring($objCall.Extent.EndOffset)
        return $strFollowing -match '^\r?\nif \(\$LASTEXITCODE -ne 0\) \{ throw ''Accepted metadata classification rejected PR data\.''' -and
            $Run -match '\$ErrorActionPreference = ''Stop'''
    }
    if (-not (& $scriptblockCallProof $strRun)) {
        throw 'The selected workflow source lacks the expected accepted-base admission syntax.'
    }
    $strCall = '& ./.github/workflows/Test-AgentInstructions.ps1 -MetadataClassificationOnly -InputRevision $env:EXPECTED_HEAD -PublishedBaselineRevision $env:EXPECTED_BASE'
    foreach ($strMutation in @(
            $strRun.Replace($strCall, '# removed admission'),
            $strRun.Replace($strCall, "if (`$objResult.classification -ceq 'ordinary') { $strCall }"),
            $strRun.Replace("throw 'Accepted metadata classification rejected PR data.'", "Write-Output 'ignored classification failure'"))) {
        if (& $scriptblockCallProof $strMutation) {
            throw 'An unsafe workflow admission mutation passed.'
        }
    }
}

function Get-AgentInstructionFixtureClockAnchor {
    # .SYNOPSIS
    # Locates the exact lines that the private fixture clock observes.
    #
    # .DESCRIPTION
    # Requires one initialization and one local-date anchor in existing text.
    #
    # .PARAMETER CheckerContent
    # The strict admitted, generated, or already loaded checker text.
    #
    # .EXAMPLE
    # Get-AgentInstructionFixtureClockAnchor -CheckerContent $strCheckerContent
    #
    # # Given a checker whose anchors end at lines 19 and 79, writes integers 20 and 80 in that order.
    #
    # .EXAMPLE
    # Get-AgentInstructionFixtureClockAnchor -CheckerContent '# No anchors'
    # # Throws for missing anchors and writes no line numbers.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [int] Two one-based breakpoint lines, initialization first and local date second.
    # A missing or ambiguous anchor throws before any line number is written.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Use named arguments.
    # Version: 1.0.20261228.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([int])]
    param([Parameter(Mandatory)][AllowEmptyString()][string] $CheckerContent)

    $strInitialization = @'
$script:objValidationUtcNow = [DateTimeOffset]::UtcNow
$script:strMaximumMetadataUtcDate = $script:objValidationUtcNow.ToString(
    'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
$script:objMaximumCommitUtcTimestamp = $script:objValidationUtcNow.AddMinutes(5)
'@
    $strLocal = @'
    $strExpectedUtcDate = if ($boolTransition) {
        $script:strMaximumMetadataUtcDate
    } else {
        ''
    }
'@
    $strIndentedLocal = $strLocal -replace '(?m)^ {4}', '        '
    $strInitializationPattern = [regex]::Escape(
        $strInitialization.Replace("`r`n", "`n")).Replace('\n', '\r?\n')
    $arrInitializationMatches = @([regex]::Matches(
            $CheckerContent,
            '(?m)^' + $strInitializationPattern + '\r?$'))
    $arrLocalMatches = foreach ($strAnchor in @($strLocal, $strIndentedLocal)) {
        $strLocalPattern = [regex]::Escape($strAnchor.Replace("`r`n", "`n")).Replace('\n', '\r?\n')
        [regex]::Matches($CheckerContent, '(?m)^' + $strLocalPattern + '\r?$')
    }
    if ($arrInitializationMatches.Count -ne 1 -or @($arrLocalMatches).Count -ne 1) {
        throw 'Fixture clock requires one exact initialization and local-date anchor.'
    }
    $intInitializationEnd = $arrInitializationMatches[0].Index + $arrInitializationMatches[0].Length
    $intLocalEnd = $arrLocalMatches[0].Index + $arrLocalMatches[0].Length
    $strInitializationText = $CheckerContent.Substring(0, $intInitializationEnd)
    $intInitializationLine = [regex]::Matches($strInitializationText, "`n").Count + 2
    $intLocalLine = [regex]::Matches($CheckerContent.Substring(0, $intLocalEnd), "`n").Count + 2
    Write-Output $intInitializationLine
    Write-Output $intLocalLine
}

function Invoke-AgentInstructionFixtureClock {
    # .SYNOPSIS
    # Runs a private fixture action with checked debugger clock controls.
    #
    # .DESCRIPTION
    # Pins the exact validator's two UTC date consumers without changing its
    # bytes or production interface. Reads the local transition decision and
    # supports both function indentations.
    # Breakpoints exist only for this action.
    #
    # .PARAMETER CheckerPath
    # The absolute path of the actual validator supplying both clock anchors.
    #
    # .PARAMETER UtcNow
    # The private fixture timestamp shared by related synthetic documents.
    #
    # .PARAMETER AnchorLines
    # The two debugger lines derived from the exact checker text, in order.
    #
    # .PARAMETER Action
    # The actual validator invocation or in-process local-context call.
    #
    # .PARAMETER LocalOnly
    # Observes only an already-loaded local-context function without changing its date.
    #
    # .PARAMETER RequireLocal
    # Requires the local-context breakpoint to fire during the action.
    #
    # .EXAMPLE
    # $arrLines = @(Get-AgentInstructionFixtureClockAnchor -CheckerContent $strCheckerContent)
    # Invoke-AgentInstructionFixtureClock -CheckerPath $strChecker -UtcNow $objNow -AnchorLines $arrLines -Action { & $strChecker }
    #
    # # Runs the exact checker with the private fixture date.
    #
    # .EXAMPLE
    # $hashtableClockArguments = @{
    #     CheckerPath = $strCheckerPath
    #     UtcNow = $objCapturedInvocationUtc
    #     AnchorLines = $arrLoadedCheckerLines
    #     Action = $scriptBlockInvokeLoadedContext
    #     LocalOnly = $true
    #     RequireLocal = $true
    # }
    # Invoke-AgentInstructionFixtureClock @hashtableClockArguments
    #
    # # Runs the already-loaded context operation using its captured invocation date.
    # # Returns that operation's output when the observed date agrees.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # Zero or more [object] results emitted by the fixture action, in order.
    # The action or a later clock, receipt, or cleanup check can throw.
    # The function does not retract results it already emitted.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 2.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([object])]
    param(
        [Parameter(Mandatory)][string] $CheckerPath,
        [Parameter(Mandatory)][DateTimeOffset] $UtcNow,
        [Parameter(Mandatory)][ValidateCount(2, 2)][ValidateRange(1, 2147483647)][int[]] $AnchorLines,
        [Parameter(Mandatory)][scriptblock] $Action,
        [Parameter()][switch] $LocalOnly,
        [Parameter()][switch] $RequireLocal
    )

    $objCheckerProvider = $null
    $objCheckerDrive = $null
    $strCheckerProviderPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath(
        $CheckerPath,
        [ref]$objCheckerProvider,
        [ref]$objCheckerDrive
    )
    if ($null -eq $objCheckerProvider -or
        -not [string]::Equals($objCheckerProvider.Name, 'FileSystem', [StringComparison]::Ordinal) -or
        -not [IO.Path]::IsPathFullyQualified($strCheckerProviderPath) -or
        -not [IO.File]::Exists($strCheckerProviderPath)) {
        throw 'The clock fixture requires an existing FileSystem checker script.'
    }
    $strBreakpointPath = [regex]::Replace($strCheckerProviderPath, '[\x60*?\[\]]', {
            param([Text.RegularExpressions.Match] $Match)
            [string][char]96 + $Match.Value
        })
    $arrResolvedScriptPath = @(Resolve-Path -Path $strBreakpointPath -ErrorAction Stop)
    if ($arrResolvedScriptPath.Count -ne 1 -or
        -not [string]::Equals(
            $arrResolvedScriptPath[0].ProviderPath, $strCheckerProviderPath, [StringComparison]::Ordinal)) {
        throw 'The clock fixture path must resolve to the exact checker file.'
    }
    $strTimestamp = $UtcNow.ToUniversalTime().ToString('o')
    $strDate = $UtcNow.ToUniversalTime().ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
    $strStateName = 'hashtableFixtureClock' + [Guid]::NewGuid().ToString('N')
    $hashtableClockState = @{ InitializationReadbacks = 0; LocalReadbacks = 0 }
    $scriptblockInitialize = [scriptblock]::Create(@'
$script:objValidationUtcNow = [DateTimeOffset]::Parse('TIMESTAMP')
$script:strMaximumMetadataUtcDate = 'DATE'
$script:objMaximumCommitUtcTimestamp = [DateTimeOffset]::Parse('TIMESTAMP').AddMinutes(5)
if (-not [string]::Equals($script:strMaximumMetadataUtcDate, 'DATE', [StringComparison]::Ordinal) -or
    $script:objValidationUtcNow -ne [DateTimeOffset]::Parse('TIMESTAMP') -or
    $script:objMaximumCommitUtcTimestamp -ne [DateTimeOffset]::Parse('TIMESTAMP').AddMinutes(5)) {
    throw 'Fixture initialization clock readback failed.'
}
$global:STATE.InitializationReadbacks++
'@.Replace('TIMESTAMP', $strTimestamp).Replace('DATE', $strDate).Replace('STATE', $strStateName))
    $scriptblockLocal = [scriptblock]::Create(@'
$strFixtureExpectedDate = if (Get-Variable -Name boolTransition -Scope 1 -ValueOnly -ErrorAction Stop) {
    'DATE'
} else {
    ''
}
if (-not [string]::Equals((Get-Variable -Name strExpectedUtcDate -Scope 1 -ValueOnly -ErrorAction Stop),
        $strFixtureExpectedDate, [StringComparison]::Ordinal)) {
    throw 'Fixture transition did not use the captured invocation date.'
}
$global:STATE.LocalReadbacks++
'@.Replace('DATE', $strDate).Replace('STATE', $strStateName))
    $objInitializationBreakpoint = $null
    $objLocalBreakpoint = $null
    $objPrimaryFailure = $null
    $listClockFailures = [Collections.Generic.List[string]]::new()
    # Debugger action exceptions do not reliably escape the debugger. A unique
    # runspace-local receipt records completed readbacks, checked outside it.
    Set-Variable -Name $strStateName -Scope Global -Value $hashtableClockState
    try {
        if (-not $LocalOnly) {
            $objInitializationBreakpoint = Set-PSBreakpoint -Script $strBreakpointPath -Line $AnchorLines[0] -Action $scriptblockInitialize -ErrorAction Stop
        }
        $objLocalBreakpoint = Set-PSBreakpoint -Script $strBreakpointPath -Line $AnchorLines[1] -Action $scriptblockLocal -ErrorAction Stop
        & $Action
    } catch {
        $objPrimaryFailure = $_
    } finally {
        foreach ($objBreakpoint in @($objInitializationBreakpoint, $objLocalBreakpoint)) {
            if ($null -ne $objBreakpoint) {
                try {
                    Remove-PSBreakpoint -Breakpoint $objBreakpoint -ErrorAction Stop
                } catch {
                    $listClockFailures.Add($_.Exception.Message)
                }
            }
        }
        try {
            Remove-Variable -Name $strStateName -Scope Global -ErrorAction Stop
        } catch {
            $listClockFailures.Add($_.Exception.Message)
        }
        if (-not $LocalOnly -and ($null -eq $objInitializationBreakpoint -or
                ($objInitializationBreakpoint.HitCount -eq 0 -and $null -eq $objPrimaryFailure) -or
                $hashtableClockState.InitializationReadbacks -ne $objInitializationBreakpoint.HitCount)) {
            $listClockFailures.Add('Initialization clock did not fire with a successful readback.')
        }
        if (($RequireLocal -and ($null -eq $objLocalBreakpoint -or $objLocalBreakpoint.HitCount -eq 0)) -or
            ($null -ne $objLocalBreakpoint -and $hashtableClockState.LocalReadbacks -ne $objLocalBreakpoint.HitCount)) {
            $listClockFailures.Add('Local clock did not fire with a successful readback.')
        }
    }
    if ($listClockFailures.Count -gt 0) {
        $strFailure = 'Fixture clock control failed: ' + ($listClockFailures -join ' ')
        if ($null -ne $objPrimaryFailure) {
            Write-AgentInstructionFailureDetail -Failure $objPrimaryFailure.Exception -Name 'FixtureClockSecondaryFailure' `
                -Value $strFailure
        } else {
            throw $strFailure
        }
    }
    if ($null -ne $objPrimaryFailure) {
        throw $objPrimaryFailure
    }
}

function Get-AgentFinalizationDateMutant {
    # .SYNOPSIS
    # Changes the two actual document finalization arguments for private tests.
    #
    # .DESCRIPTION
    # Parses the checker and requires one script-level named argument for each
    # endpoint. Verifies the original member expressions, replaces only their
    # distinct source extents, and rejects unchanged or malformed output.
    # Function-local callers are not the main document dispatch under test.
    #
    # .PARAMETER Content
    # Exact checker source to mutate without changing any file.
    #
    # .PARAMETER Replacement
    # The deliberate private fault expression to insert at both argument spans.
    #
    # .EXAMPLE
    # $strOriginal = @(
    #     'Get-PublishedEndpointMetadataFailure -Name $objDocumentContext.Path -RequireExpectedUtcDateForRenderedChange $objDocumentContext.RequireFinalizationDate'
    #     'Get-PublishedEndpointLastUpdatedFailure -Name $objDocumentContext.Path -RequireCurrentMaximumDateForRenderedChange $objDocumentContext.RequireFinalizationDate'
    # ) -join [Environment]::NewLine
    # Get-AgentFinalizationDateMutant -Content $strOriginal -Replacement '$false'
    #
    # # Returns the same two commands with the two date arguments changed to '$false'.
    # # The '-Name $objDocumentContext.Path' arguments stay unchanged.
    #
    # .EXAMPLE
    # Get-AgentFinalizationDateMutant -Content 'Write-Output "unrelated script"' -Replacement '$false'
    #
    # # Throws because the source lacks both named endpoint calls. No files are changed.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [string] The checked source with both date arguments replaced. Failure throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - Not a public interface. Parameters, return
    # shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.1.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][AllowEmptyString()][string] $Content,
        [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string] $Replacement
    )

    $arrTokens = $null
    $arrErrors = $null
    $objAst = [Management.Automation.Language.Parser]::ParseInput($Content, [ref]$arrTokens, [ref]$arrErrors)
    if ($arrErrors.Count -ne 0) {
        throw 'Finalization mutant source must parse without errors.'
    }
    $listArguments = [Collections.Generic.List[Management.Automation.Language.ExpressionAst]]::new()
    foreach ($objTarget in @(
            @{ Command = 'Get-PublishedEndpointMetadataFailure'; Parameter = 'RequireExpectedUtcDateForRenderedChange' },
            @{ Command = 'Get-PublishedEndpointLastUpdatedFailure'; Parameter = 'RequireCurrentMaximumDateForRenderedChange' })) {
        $listTargetArguments = [Collections.Generic.List[Management.Automation.Language.ExpressionAst]]::new()
        foreach ($objCommand in $objAst.FindAll({
                    param([Management.Automation.Language.Ast] $AstNode)
                    $AstNode -is [Management.Automation.Language.CommandAst]
                }, $true)) {
            if (-not [string]::Equals($objCommand.GetCommandName(), $objTarget.Command, [StringComparison]::Ordinal)) {
                continue
            }
            $objAncestor = $objCommand.Parent
            while ($null -ne $objAncestor -and
                $objAncestor -isnot [Management.Automation.Language.FunctionDefinitionAst]) {
                $objAncestor = $objAncestor.Parent
            }
            if ($null -ne $objAncestor) {
                continue
            }
            $boolDocumentContextPath = $false
            for ($intNameIndex = 1; $intNameIndex -lt $objCommand.CommandElements.Count; $intNameIndex++) {
                $objNameParameter = $objCommand.CommandElements[$intNameIndex]
                if ($objNameParameter -isnot [Management.Automation.Language.CommandParameterAst] -or
                    -not [string]::Equals($objNameParameter.ParameterName, 'Name', [StringComparison]::Ordinal)) {
                    continue
                }
                $objNameArgument = $objNameParameter.Argument
                if ($null -eq $objNameArgument) {
                    if ($intNameIndex + 1 -ge $objCommand.CommandElements.Count -or
                        $objCommand.CommandElements[$intNameIndex + 1] -is [Management.Automation.Language.CommandParameterAst]) {
                        break
                    }
                    $objNameArgument = $objCommand.CommandElements[$intNameIndex + 1]
                }
                while ($objNameArgument -is [Management.Automation.Language.ParenExpressionAst] -and
                    $objNameArgument.Pipeline -is [Management.Automation.Language.PipelineAst] -and
                    $objNameArgument.Pipeline.PipelineElements.Count -eq 1 -and
                    $objNameArgument.Pipeline.PipelineElements[0] -is [Management.Automation.Language.CommandExpressionAst]) {
                    $objNameArgument = $objNameArgument.Pipeline.PipelineElements[0].Expression
                }
                if ($objNameArgument -is [Management.Automation.Language.MemberExpressionAst] -and
                    $objNameArgument -isnot [Management.Automation.Language.InvokeMemberExpressionAst] -and
                    -not $objNameArgument.Static -and
                    $objNameArgument.Expression -is [Management.Automation.Language.VariableExpressionAst] -and
                    [string]::Equals($objNameArgument.Expression.VariablePath.UserPath, 'objDocumentContext', [StringComparison]::Ordinal) -and
                    $objNameArgument.Member -is [Management.Automation.Language.StringConstantExpressionAst] -and
                    [string]::Equals($objNameArgument.Member.Value, 'Path', [StringComparison]::Ordinal)) {
                    $boolDocumentContextPath = $true
                }
                break
            }
            if (-not $boolDocumentContextPath) {
                continue
            }
            for ($intIndex = 1; $intIndex -lt $objCommand.CommandElements.Count; $intIndex++) {
                $objParameter = $objCommand.CommandElements[$intIndex]
                if ($objParameter -isnot [Management.Automation.Language.CommandParameterAst] -or
                    -not [string]::Equals($objParameter.ParameterName, $objTarget.Parameter, [StringComparison]::Ordinal)) {
                    continue
                }
                $objArgument = $objParameter.Argument
                if ($null -eq $objArgument) {
                    if ($intIndex + 1 -ge $objCommand.CommandElements.Count -or
                        $objCommand.CommandElements[$intIndex + 1] -is [Management.Automation.Language.CommandParameterAst]) {
                        throw "Finalization mutant argument is absent: $($objTarget.Parameter)."
                    }
                    $objArgument = $objCommand.CommandElements[$intIndex + 1]
                }
                $objExpression = $objArgument
                while ($objExpression -is [Management.Automation.Language.ParenExpressionAst] -and
                    $objExpression.Pipeline -is [Management.Automation.Language.PipelineAst] -and
                    $objExpression.Pipeline.PipelineElements.Count -eq 1 -and
                    $objExpression.Pipeline.PipelineElements[0] -is [Management.Automation.Language.CommandExpressionAst]) {
                    $objExpression = $objExpression.Pipeline.PipelineElements[0].Expression
                }
                if ($objExpression -isnot [Management.Automation.Language.MemberExpressionAst] -or
                    $objExpression -is [Management.Automation.Language.InvokeMemberExpressionAst] -or
                    $objExpression.Static -or
                    $objExpression.Expression -isnot [Management.Automation.Language.VariableExpressionAst] -or
                    -not [string]::Equals($objExpression.Expression.VariablePath.UserPath, 'objDocumentContext', [StringComparison]::Ordinal) -or
                    $objExpression.Member -isnot [Management.Automation.Language.StringConstantExpressionAst] -or
                    -not [string]::Equals($objExpression.Member.Value, 'RequireFinalizationDate', [StringComparison]::Ordinal)) {
                    throw "Finalization mutant argument has an unexpected expression: $($objTarget.Parameter)."
                }
                $listTargetArguments.Add($objArgument)
            }
        }
        if ($listTargetArguments.Count -ne 1) {
            throw "Finalization mutant requires exactly one script-level argument: $($objTarget.Command)/$($objTarget.Parameter)."
        }
        $listArguments.Add($listTargetArguments[0])
    }
    $arrArguments = @($listArguments | Sort-Object {
        $_.Extent.StartOffset
    })
    if ($arrArguments.Count -ne 2 -or
        $arrArguments[0].Extent.EndOffset -gt $arrArguments[1].Extent.StartOffset -or
        $arrArguments[0].Extent.StartOffset -eq $arrArguments[1].Extent.StartOffset) {
        throw 'Finalization mutant requires two distinct non-overlapping argument spans.'
    }
    $strMutant = $Content
    foreach ($objArgument in @($arrArguments | Sort-Object {
        $_.Extent.StartOffset
    } -Descending)) {
        $strMutant = $strMutant.Remove($objArgument.Extent.StartOffset,
            $objArgument.Extent.EndOffset - $objArgument.Extent.StartOffset).
            Insert($objArgument.Extent.StartOffset, $Replacement)
    }
    if ([string]::Equals($strMutant, $Content, [StringComparison]::Ordinal)) {
        throw 'Finalization mutant construction must change the checker.'
    }
    $arrTokens = $null
    $arrErrors = $null
    $null = [Management.Automation.Language.Parser]::ParseInput($strMutant, [ref]$arrTokens, [ref]$arrErrors)
    if ($arrErrors.Count -ne 0) {
        throw 'Finalization mutant output must parse without errors.'
    }
    return $strMutant
}

function Assert-AgentFinalizationDateMutationSelfTest {
    # .SYNOPSIS
    # Checks exact mutation construction and rejects ineffective target changes.
    #
    # .DESCRIPTION
    # Uses small parsed source fixtures with the actual command and parameter
    # identities. Checks formatting, extra arguments, comments and private
    # function decoys without executing a checker or changing a file.
    #
    # .EXAMPLE
    # Assert-AgentFinalizationDateMutationSelfTest
    #
    # # Writes no output after each of the two intended call arguments changes
    # # once while the copied invocation in Test-PrivateDecoy stays unchanged.
    #
    # .EXAMPLE
    # $arrResults = @(Assert-AgentFinalizationDateMutationSelfTest -ErrorAction Stop)
    # if ($arrResults.Count -ne 0) { throw 'Unexpected success output.' }
    #
    # # The method returns no success objects. It throws if it accepts an
    # # ineffective mutation or changes the copied call in Test-PrivateDecoy.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. Throws when construction or refusal changes.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - Not a public interface. Parameters, return
    # shape, and positional contract can change without notice.
    # Positional parameters are disabled; there are no parameters.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param()

    $strMember = '$objDocumentContext.RequireFinalizationDate'
    $strVersioned = 'Get-PublishedEndpointMetadataFailure -Name $objDocumentContext.Path -RequireExpectedUtcDateForRenderedChange ' + $strMember
    $strOptional = 'Get-PublishedEndpointLastUpdatedFailure -Name $objDocumentContext.Path -RequireCurrentMaximumDateForRenderedChange ' + $strMember
    $strSource = $strVersioned + "`n" + $strOptional
    $strMutant = Get-AgentFinalizationDateMutant -Content $strSource -Replacement '$false'
    $strExpectedMutant = $strSource.Replace($strMember, '$false')
    if (-not [string]::Equals($strMutant, $strExpectedMutant, [StringComparison]::Ordinal)) {
        throw 'The date mutation did not change exactly its two source arguments.'
    }
    $strExtra = '-CurrentParseReuse $objSlot -ParentParseReuse $objPrior'
    $strComment = '# ' + $strMember
    $strDecoy = 'function Test-PrivateDecoy { ' + $strVersioned + ' }'
    $strLiteralDecoy = 'Get-PublishedEndpointLastUpdatedFailure -Name ''fixture.md'' ' +
        '-RequireCurrentMaximumDateForRenderedChange $false'
    $strFormatted = $strComment + "`n" + $strDecoy + "`n" + $strLiteralDecoy + "`n" +
        $strVersioned.Replace(' ' + $strMember, ':(' + $strMember + ')') + " `n" +
        $strOptional.Replace(' -Require', " $strExtra -Require") + ' ' + $strExtra
    $strExpected = $strFormatted.Replace(':(' + $strMember + ')', ':$false').
        Replace('-RequireCurrentMaximumDateForRenderedChange ' + $strMember,
            '-RequireCurrentMaximumDateForRenderedChange $false')
    $strFormattedMutant = Get-AgentFinalizationDateMutant -Content $strFormatted -Replacement '$false'
    if (-not [string]::Equals($strFormattedMutant, $strExpected, [StringComparison]::Ordinal)) {
        throw 'Formatting or extra arguments changed mutation scope or a private decoy.'
    }
    foreach ($objCase in @(
            @{ Content = $strVersioned; Replacement = '$false'; Expected = 'exactly one'; Name = 'missing target' },
            @{ Content = $strSource + "`n" + $strVersioned; Replacement = '$false'; Expected = 'exactly one'; Name = 'duplicate command' },
            @{ Content = $strSource.Replace($strVersioned, $strVersioned + ' -RequireExpectedUtcDateForRenderedChange ' + $strMember); Replacement = '$false'; Expected = 'exactly one'; Name = 'duplicate parameter' },
            @{ Content = $strSource.Replace(' -RequireExpectedUtcDateForRenderedChange ' + $strMember, ' -RequireExpectedUtcDateForRenderedChange'); Replacement = '$false'; Expected = 'argument is absent'; Name = 'absent argument' },
            @{ Content = $strSource.Replace($strMember, '$objOther.RequireFinalizationDate'); Replacement = '$false'; Expected = 'unexpected expression'; Name = 'incorrect owner' },
            @{ Content = $strSource.Replace($strMember, $strMember + '()'); Replacement = '$false'; Expected = 'unexpected expression'; Name = 'method invocation' },
            @{ Content = $strSource.Replace(' ' + $strMember, ' $false'); Replacement = '$false'; Expected = 'unexpected expression'; Name = 'already changed' },
            @{ Content = $strSource; Replacement = $strMember; Expected = 'must change'; Name = 'no-op' },
            @{ Content = $strSource + '('; Replacement = '$false'; Expected = 'source must parse'; Name = 'invalid source' },
            @{ Content = $strSource; Replacement = '('; Expected = 'output must parse'; Name = 'invalid replacement' })) {
        $objFailure = $null
        try {
            $null = Get-AgentFinalizationDateMutant -ErrorAction Stop -Content $objCase.Content -Replacement $objCase.Replacement
        } catch {
            $objFailure = $_
        }
        if ($null -eq $objFailure -or $objFailure.Exception.Message -notmatch $objCase.Expected) {
            throw "Finalization mutation refusal failed: $($objCase.Name)."
        }
    }
}

function Copy-AuthorFixtureParserPackage {
    # .SYNOPSIS
    # Copies the fixture's known installed Markdown parser packages.
    #
    # .DESCRIPTION
    # Checks the exact source directories below the repository root and each
    # child before traversal or copy. Refuses links and nonregular files.
    # Creates missing ordinary directories and installs files under the
    # caller's node_modules directory. Reuses existing ordinary directories.
    # Refuses any occupied planned file destination without overwriting it.
    # A repeat fails if a planned file destination is already occupied.
    # Failure can leave directories, completed new files, and a partial new
    # file. The caller owns their cleanup.
    # Checks every concrete destination before the first file copy. A verified
    # native process binds source observations to open file descriptors and
    # checks the destination before returning. Linux and macOS allow links at
    # or above the trusted source root. Descendants must remain ordinary.
    # Allows at most 512 files, 1 MiB
    # per file and 8 MiB total.
    #
    # .PARAMETER RepositoryRootPath
    # The trusted root containing the installed Markdown parser packages.
    #
    # .PARAMETER DestinationRootPath
    # The owned checkout whose node_modules directories may be created or reused.
    #
    # .PARAMETER PackageName
    # The caller-approved exact directory names beneath node_modules.
    #
    # .EXAMPLE
    # Copy-AuthorFixtureParserPackage -RepositoryRootPath $strRoot `
    #     -DestinationRootPath $strOwnedRoot -PackageName $arrNodePackages
    #
    # # Copies ordinary package entries into the fresh owned checkout without output.
    #
    # .EXAMPLE
    # Copy-AuthorFixtureParserPackage -RepositoryRootPath $strLinkedPackageFixture `
    #     -DestinationRootPath $strOwnedRoot -PackageName @('markdown-it')
    #
    # # Throws if the provisioned source node_modules is a link.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. Invalid source entries throw.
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
        [Parameter(Mandatory)][string] $DestinationRootPath,
        [Parameter(Mandatory)][ValidatePattern('\A[a-z][a-z0-9.-]+\z')][string[]] $PackageName
    )

    $strSourceRoot = Resolve-ExactFixtureFileSystemPath -Path $RepositoryRootPath
    Write-Verbose 'Copying ordinary Markdown parser package entries into the owned checkout.'
    $strPackageDestination = Resolve-ExactFixtureFileSystemPath -Path (
        [IO.Path]::Combine($DestinationRootPath, 'node_modules'))
    [void][IO.Directory]::CreateDirectory($strPackageDestination)
    $null = Get-RepositoryPathComponentObservation -RepositoryRootPath $DestinationRootPath `
        -Components @('node_modules') -DisplayName 'Author fixture parser destination'
    $listFilePlan = [Collections.Generic.List[string[]]]::new()
    $intDirectoryCount = 0
    foreach ($strName in $PackageName) {
        Assert-WindowsSafeRepositoryRelativePath -RepositoryRelativePath $strName
        $arrSource = @(Get-RepositoryPathComponentObservation -RepositoryRootPath $strSourceRoot `
                -Components @('node_modules', $strName) -DisplayName 'Author fixture parser package')
        if ($arrSource.Count -ne 2 -or $arrSource[0].Item -isnot [IO.DirectoryInfo] -or
            $arrSource[1].Item -isnot [IO.DirectoryInfo]) {
            throw 'The author fixture requires ordinary parser package directories.'
        }
        $stackEntry = [Collections.Generic.Stack[pscustomobject]]::new()
        $stackEntry.Push([pscustomobject]@{
                Directory = $arrSource[1].Item
                Destination = [IO.Path]::Combine($strPackageDestination, $strName)
                Components = @('node_modules', $strName)
            })
        while ($stackEntry.Count -gt 0) {
            $objRecord = $stackEntry.Pop()
            $intDirectoryCount++
            if ($intDirectoryCount -gt 1024 -or $objRecord.Components.Count -ge 32) {
                throw 'The author fixture parser package directory plan exceeds its limit.'
            }
            $null = Get-RepositoryPathComponentObservation -RepositoryRootPath $strSourceRoot `
                -Components $objRecord.Components -DisplayName 'Author fixture parser source'
            if (($objRecord.Directory.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
                throw 'The parser package source directory cannot be a link.'
            }
            $strDirectoryDestination = Resolve-ExactFixtureFileSystemPath -Path $objRecord.Destination
            [void][IO.Directory]::CreateDirectory($strDirectoryDestination)
            $null = Get-RepositoryPathComponentObservation -RepositoryRootPath $DestinationRootPath `
                -Components $objRecord.Components -DisplayName 'Author fixture parser destination'
            foreach ($objEntry in $objRecord.Directory.EnumerateFileSystemInfos()) {
                Assert-WindowsSafeRepositoryRelativePath -RepositoryRelativePath ('node_modules/' + $objEntry.Name)
                if (($objEntry.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
                    throw 'The parser package source contains a linked entry.'
                }
                $strDestination = Resolve-ExactFixtureFileSystemPath -Path (
                    [IO.Path]::Combine($strDirectoryDestination, $objEntry.Name))
                if ($objEntry -is [IO.DirectoryInfo]) {
                    $stackEntry.Push([pscustomobject]@{
                            Directory = $objEntry
                            Destination = $strDestination
                            Components = @($objRecord.Components) + $objEntry.Name
                        })
                    continue
                }
                if ($objEntry -isnot [IO.FileInfo]) {
                    throw 'The parser package source must contain only ordinary regular files.'
                }
                $objNativeItem = Microsoft.PowerShell.Management\Get-Item -LiteralPath $objEntry.FullName -ErrorAction Stop
                if ($objNativeItem -isnot [IO.FileInfo] -or
                    ($objNativeItem.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0 -or
                    (-not $IsWindows -and
                        -not (Test-UnixRepositoryRegularInput -FileSystemItem $objNativeItem -Path $objEntry.FullName))) {
                    throw 'The parser package source must contain only ordinary regular files.'
                }
                Assert-OwnedGitFixtureOutputWriteability -Path $strDestination -RequireAbsent
                if ($listFilePlan.Count -ge 512) {
                    throw 'The author fixture parser package file plan exceeds its limit.'
                }
                $listFilePlan.Add([string[]](@($objRecord.Components) + $objEntry.Name))
            }
        }
    }
    $strPlan = ConvertTo-Json -InputObject $listFilePlan -Depth 4 -Compress -ErrorAction Stop
    if ([Text.Encoding]::UTF8.GetByteCount($strPlan) -gt 262144) {
        throw 'The author fixture parser package transfer plan exceeds its input limit.'
    }
    $objNode = Get-NodeApplicationContext -ErrorAction Stop
    if ($null -eq $objNode) {
        throw 'The author fixture parser package transfer requires the verified Node application.'
    }
    $strTargetRoot = Resolve-ExactFixtureFileSystemPath -Path $DestinationRootPath
    $strPackageCopyProgram = @'
'use strict';
const fs = require('node:fs');
const path = require('node:path');
const maximumFiles = 512;
const maximumFileBytes = 1024 * 1024;
const maximumTotalBytes = 8 * 1024 * 1024;
const bytes = Buffer.allocUnsafe(65536);
const fields = ['dev', 'ino', 'mode', 'size', 'mtimeNs', 'ctimeNs'];

function requireState(condition) {
  if (!condition) throw new Error('package state');
}

function identity(stat) {
  return fields.map(key => stat[key].toString()).join('|');
}

function ordinaryPath(root, names) {
  let current = root;
  const ancestors = [];
  for (const name of names.slice(0, -1)) {
    current = path.join(current, name);
    const stat = fs.lstatSync(current, { bigint: true });
    requireState(stat.isDirectory());
    ancestors.push([stat.dev, stat.ino, stat.mode].join('|'));
  }
  return { file: path.join(current, names[names.length - 1]), ancestors: ancestors.join('/') };
}

function rootChain(root) {
  const parts = path.parse(root);
  requireState(path.isAbsolute(root) && path.normalize(root) === root);
  let current = parts.root;
  const ancestors = [current];
  for (const name of root.slice(parts.root.length).split(path.sep).filter(Boolean)) {
    current = path.join(current, name);
    ancestors.push(current);
  }
  return ancestors.map(entry => {
    const stat = fs.lstatSync(entry, { bigint: true });
    requireState(stat.isDirectory());
    return [stat.dev, stat.ino, stat.mode].join('|');
  }).join('/');
}

function trustedSourceRootIdentity(root) {
  if (process.platform === 'win32') return rootChain(root);
  requireState(path.isAbsolute(root) && path.normalize(root) === root);
  // Follow the already trusted Unix root as a directory. No link-resolved
  // spelling is used to check below-root entries or sent to PowerShell.
  const stat = fs.statSync(root, { bigint: true });
  requireState(stat.isDirectory());
  return [stat.dev, stat.ino, stat.mode].join('|');
}

function exactRegular(file) {
  const stat = fs.lstatSync(file, { bigint: true });
  requireState(stat.isFile());
  return stat;
}

function boundedPlanText() {
  const input = Buffer.allocUnsafe(262145);
  let length = 0;
  for (;;) {
    requireState(length < input.length);
    const count = fs.readSync(0, input, length, input.length - length, null);
    if (count === 0) return new TextDecoder('utf-8', { fatal: true }).decode(input.subarray(0, length));
    length += count;
  }
}

function validName(value) {
  return typeof value === 'string' && value.length > 0 &&
    !/[\/\\<>:"|?*\p{Cc}]/u.test(value) && !/[. ]$/u.test(value) &&
    !/^(?:con|prn|aux|nul|conin\$|conout\$|com[1-9\u00b9\u00b2\u00b3]|lpt[1-9\u00b9\u00b2\u00b3])(?: *\..*)?$/iu.test(value);
}

try {
  const sourceRoot = process.argv[1];
  const targetRoot = process.argv[2];
  const sourceRootIdentity = trustedSourceRootIdentity(sourceRoot);
  const targetRootIdentity = rootChain(targetRoot);
  const files = JSON.parse(boundedPlanText());
  requireState(Array.isArray(files) && files.length > 0 && files.length <= maximumFiles);
  const paths = new Set();
  let total = 0n;

  const planned = files.map(names => {
    requireState(Array.isArray(names) && names.length >= 3 && names.length <= 32 &&
      names[0] === 'node_modules' && names.every(validName));
    const key = names.join('/');
    requireState(!paths.has(key));
    paths.add(key);
    const source = ordinaryPath(sourceRoot, names);
    const target = ordinaryPath(targetRoot, names);
    const stat = exactRegular(source.file);
    total += stat.size;
    requireState(stat.size <= BigInt(maximumFileBytes) && total <= BigInt(maximumTotalBytes));
    return { names, source, target, size: Number(stat.size), inputIdentity: identity(stat) };
  });

  function verifyAncestors(entry) {
    requireState(trustedSourceRootIdentity(sourceRoot) === sourceRootIdentity &&
      rootChain(targetRoot) === targetRootIdentity);
    requireState(ordinaryPath(sourceRoot, entry.names).ancestors === entry.source.ancestors &&
      ordinaryPath(targetRoot, entry.names).ancestors === entry.target.ancestors);
  }

  const flags = fs.constants;
  const readFlags = flags.O_RDONLY | (flags.O_NOFOLLOW ?? 0) | (flags.O_NONBLOCK ?? 0);
  const writeFlags = flags.O_WRONLY | flags.O_CREAT | flags.O_EXCL | (flags.O_NOFOLLOW ?? 0);
  for (const entry of planned) {
    verifyAncestors(entry);
    requireState(identity(exactRegular(entry.source.file)) === entry.inputIdentity);
    const input = fs.openSync(entry.source.file, readFlags);
    try {
      const observed = fs.fstatSync(input, { bigint: true });
      requireState(observed.isFile() && identity(observed) === entry.inputIdentity);
      verifyAncestors(entry);
      requireState(identity(exactRegular(entry.source.file)) === entry.inputIdentity);
      const output = fs.openSync(entry.target.file, writeFlags, 0o600);
      try {
        let remaining = entry.size;
        while (remaining > 0) {
          const count = fs.readSync(input, bytes, 0, Math.min(remaining, bytes.length), null);
          requireState(count > 0);
          let offset = 0;
          while (offset < count) {
            const written = fs.writeSync(output, bytes, offset, count - offset, null);
            requireState(written > 0);
            offset += written;
          }
          remaining -= count;
        }
        requireState(fs.readSync(input, bytes, 0, 1, null) === 0);
        verifyAncestors(entry);
        const completed = fs.fstatSync(output, { bigint: true });
        requireState(identity(fs.fstatSync(input, { bigint: true })) === entry.inputIdentity &&
          identity(exactRegular(entry.source.file)) === entry.inputIdentity &&
          completed.isFile() && completed.size === BigInt(entry.size) &&
          identity(exactRegular(entry.target.file)) === identity(completed));
      } finally {
        fs.closeSync(output);
      }
    } finally {
      fs.closeSync(input);
    }
  }
  process.stdout.write('package-copy-pass');
} catch {
  process.exitCode = 1;
}
'@
    $objStartInfo = [Diagnostics.ProcessStartInfo]::new($objNode.Path)
    $objStartInfo.UseShellExecute = $false
    $objStartInfo.CreateNoWindow = $true
    $objStartInfo.RedirectStandardInput = $true
    $objStartInfo.RedirectStandardOutput = $true
    $objStartInfo.RedirectStandardError = $true
    [void]$objStartInfo.Environment.Remove('NODE_OPTIONS')
    [void]$objStartInfo.Environment.Remove('NODE_PATH')
    foreach ($strArgument in @('-e', $strPackageCopyProgram, '--', $strSourceRoot, $strTargetRoot)) {
        $objStartInfo.ArgumentList.Add($strArgument)
    }
    $objCopy = Invoke-BoundedParserAttempt -StartInfo $objStartInfo -Content $strPlan `
        -MaximumOutputBytes 64 -TimeoutMilliseconds 10000 -ErrorAction Stop
    foreach ($objFailure in @($objCopy.Failure, $objCopy.InputFailure, $objCopy.CleanupFailure)) {
        if ($null -ne $objFailure) {
            throw [IO.IOException]::new('The author fixture parser package transfer failed.', $objFailure)
        }
    }
    if ($objCopy.ExitCode -ne 0 -or $objCopy.StandardErrorPresent -or
        -not [string]::Equals($objCopy.Output, 'package-copy-pass', [StringComparison]::Ordinal)) {
        throw 'The author fixture parser package transfer refused the source or destination.'
    }
}

function Write-ProtectedAuthorFixtureFile {
    # .SYNOPSIS
    # Creates or replaces one exact author fixture file.
    #
    # .DESCRIPTION
    # Resolves an exact ordinary parent under the caller's protected checkout.
    # Creates a new file exclusively, or when ReplaceExisting is supplied,
    # requires the exact ordinary existing file and replaces its contents.
    # An alias or a missing required existing file throws before writing.
    # Repeating creation at an existing name throws. Repeating an authorized
    # replacement of the exact regular file writes the newly supplied bytes.
    #
    # .PARAMETER FixtureRoot
    # The already protected repository or proof directory.
    #
    # .PARAMETER Path
    # One exact absolute file path strictly below FixtureRoot.
    #
    # .PARAMETER Bytes
    # The exact fixture payload, including an empty byte array.
    #
    # .PARAMETER ReplaceExisting
    # Requires and replaces an existing exact regular file.
    #
    # .EXAMPLE
    # Write-ProtectedAuthorFixtureFile -FixtureRoot $strFixtureRoot -Path $strNewFixture -Bytes ([byte[]]@(1))
    #
    # # A previously absent exact file contains one byte. The command emits no output.
    #
    # .EXAMPLE
    # Write-ProtectedAuthorFixtureFile -FixtureRoot $strFixtureRoot -Path $strExistingFixture -Bytes ([byte[]]@()) -ReplaceExisting
    #
    # # Empties the exact existing ordinary fixture file. A missing path throws.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. Invalid path, collision, I/O, or declined operation throws.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false, SupportsShouldProcess = $true, ConfirmImpact = 'Low')]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][string] $FixtureRoot,
        [Parameter(Mandatory)][string] $Path,
        [Parameter(Mandatory)][AllowEmptyCollection()][byte[]] $Bytes,
        [Parameter()][switch] $ReplaceExisting
    )

    $strRoot = Resolve-ExactFixtureFileSystemPath -Path $FixtureRoot
    $strPath = Resolve-ExactFixtureFileSystemPath -Path $Path
    $strRootPrefix = $strRoot + [IO.Path]::DirectorySeparatorChar
    if (-not $strPath.StartsWith($strRootPrefix, [StringComparison]::Ordinal)) {
        throw 'An author fixture output must belong to its exact protected root.'
    }
    $arrPathComponents = $strPath.Substring($strRootPrefix.Length).Split([IO.Path]::DirectorySeparatorChar)
    $intObservedCount = $arrPathComponents.Count
    if (-not $ReplaceExisting) {
        $intObservedCount--
    }
    if ($intObservedCount -gt 0) {
        $arrObservation = @(Get-RepositoryPathComponentObservation -RepositoryRootPath $strRoot `
                -Components $arrPathComponents[0 .. ($intObservedCount - 1)] -DisplayName 'Author fixture output')
        if ($arrObservation.Count -ne $intObservedCount) {
            throw 'The author fixture output did not have its exact observed path.'
        }
        if ($ReplaceExisting) {
            if ($arrObservation[-1].Item -isnot [IO.FileInfo] -or
                (-not $IsWindows -and -not (Test-UnixRepositoryRegularInput -FileSystemItem $arrObservation[-1].Item -Path $strPath))) {
                throw 'An author fixture replacement requires its exact ordinary existing file.'
            }
        } elseif ($arrObservation[-1].Item -isnot [IO.DirectoryInfo]) {
            throw 'An author fixture output requires its exact ordinary parent directory.'
        }
    }

    $objFileMode = if ($ReplaceExisting) {
        [IO.FileMode]::Truncate
    } else {
        [IO.FileMode]::CreateNew
    }
    if (-not $PSCmdlet.ShouldProcess('owned author fixture file', 'Write protected author fixture payload')) {
        throw 'The author fixture output write was declined.'
    }
    $objStream = [IO.FileStream]::new($strPath, $objFileMode, [IO.FileAccess]::Write, [IO.FileShare]::None)
    $objPrimaryFailure = $null
    try {
        $objStream.Write($Bytes, 0, $Bytes.Length)
    } catch {
        $objPrimaryFailure = $_
        throw
    } finally {
        try {
            $objStream.Dispose()
        } catch {
            if ($null -eq $objPrimaryFailure) {
                throw
            }
            Write-AgentInstructionFailureDetail -Failure $objPrimaryFailure.Exception `
                -Name 'AuthorFixturePayloadCloseFailure' -Value $_.Exception
        }
    }
}


function Assert-AuthorFixtureSnapshotContract {
    # .SYNOPSIS
    # Tests canonical staged and literal ordinary snapshot installation.
    #
    # .DESCRIPTION
    # Creates two controlled Git layouts under the existing owned hooks
    # directory. Checks path membership, mode, canonical bytes, case aliases,
    # tracked ignored files, and layout transitions. The caller owns cleanup.
    #
    # .PARAMETER HooksRoot
    # Existing private hook directory hosting the two proof repositories.
    #
    # .PARAMETER Snapshot
    # Reads the fixture snapshot through the actual bounded snapshot routine.
    #
    # .PARAMETER SnapshotIdentity
    # Returns the comparable exact snapshot identities.
    #
    # .PARAMETER GetAttributesPath
    # Preflights the owned canonical Git attributes role and returns its path.
    #
    # .PARAMETER SetCanonicalBytes
    # Installs exact canonical Git attributes under the supplied owned root.
    #
    # .PARAMETER WritePayload
    # Creates the selected payload at its exact name.
    #
    # .PARAMETER PrepareLayout
    # Preflights and resets the owned destination layout.
    #
    # .PARAMETER InstallStagedIndex
    # Installs selected canonical Git blobs.
    #
    # .PARAMETER InstallOrdinaryIndex
    # Installs selected literal ordinary paths.
    #
    # .EXAMPLE
    # Assert-AuthorFixtureSnapshotContract @hashtableSnapshotControl
    #
    # # With the exact named author fixture callbacks, returns no output.
    #
    # .EXAMPLE
    # Assert-AuthorFixtureSnapshotContract @hashtableSnapshotControl -Verbose
    #
    # # Reports both completed snapshot checks. Incorrect results throw.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. Throws on a setup, snapshot, or installation failure.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][string] $HooksRoot,
        [Parameter(Mandatory)][scriptblock] $Snapshot,
        [Parameter(Mandatory)][scriptblock] $SnapshotIdentity,
        [Parameter(Mandatory)][scriptblock] $GetAttributesPath,
        [Parameter(Mandatory)][scriptblock] $SetCanonicalBytes,
        [Parameter(Mandatory)][scriptblock] $WritePayload,
        [Parameter(Mandatory)][scriptblock] $PrepareLayout,
        [Parameter(Mandatory)][scriptblock] $InstallStagedIndex,
        [Parameter(Mandatory)][scriptblock] $InstallOrdinaryIndex
    )

    $strStagedProofRoot = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($HooksRoot, 'staged-author-snapshot'))
    [void][IO.Directory]::CreateDirectory($strStagedProofRoot)
    $strStagedProofAttributes = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strStagedProofRoot, '.gitattributes'))
    $strStagedProofIgnore = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strStagedProofRoot, '.gitignore'))
    $strDifferingFixturePath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strStagedProofRoot, 'encoded.txt'))
    $strEmptyFixturePath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strStagedProofRoot, 'empty.txt'))
    $strIntentFixturePath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strStagedProofRoot, 'intent-only.txt'))
    foreach ($strProofPath in @($strStagedProofAttributes, $strStagedProofIgnore, $strDifferingFixturePath,
            $strEmptyFixturePath, $strIntentFixturePath)) {
        Assert-OwnedGitFixtureOutputWriteability -ErrorAction Stop -Path $strProofPath -RequireAbsent
    }
    & git -c "init.templateDir=$HooksRoot" -C $strStagedProofRoot init --quiet --object-format=sha1
    if ($LASTEXITCODE -ne 0) {
        throw 'Could not initialize the staged author snapshot control.'
    }
    $strProofCanonicalAttributes = & $GetAttributesPath -OwnedRoot $strStagedProofRoot
    $strOrderProofPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strStagedProofRoot, '.git', 'author-review-order'))
    Assert-OwnedGitFixtureOutputWriteability -ErrorAction Stop -Path $strOrderProofPath -RequireAbsent
    $objSnapshotProofUtf8 = [Text.UTF8Encoding]::new($false)
    [IO.File]::WriteAllText($strOrderProofPath, "encoded.txt`n", $objSnapshotProofUtf8)
    & git -C $strStagedProofRoot config --local diff.orderFile $strOrderProofPath
    if ($LASTEXITCODE -ne 0) {
        throw 'Could not configure the author snapshot ordering control.'
    }
    $objSnapshotProofUtf16 = [Text.UnicodeEncoding]::new($false, $true, $true)
    $strSnapshotProofBody = "Canonical staged text.`n"
    [IO.File]::WriteAllText($strStagedProofAttributes,
        "encoded.txt -text working-tree-encoding=UTF-16`n", $objSnapshotProofUtf8)
    [IO.File]::WriteAllText($strStagedProofIgnore, "encoded.txt`n", $objSnapshotProofUtf8)
    [IO.File]::WriteAllText($strDifferingFixturePath, $strSnapshotProofBody, $objSnapshotProofUtf16)
    [IO.File]::WriteAllBytes($strEmptyFixturePath, [byte[]]::new(0))
    [IO.File]::WriteAllText($strIntentFixturePath, "Not in the staged snapshot.`n", $objSnapshotProofUtf8)
    $arrCaseFixtureOriginalBytes = [byte[]]@(91)
    $strCaseFixtureOriginalName = 'Case-control.txt'
    $strCaseFixtureAlternateName = 'case-control.txt'
    $objCaseFixtureOriginal = [pscustomobject]@{ Path = $strCaseFixtureOriginalName; Bytes = $arrCaseFixtureOriginalBytes }
    $objCaseFixtureAlternate = [pscustomobject]@{ Path = $strCaseFixtureAlternateName; Bytes = [byte[]]@(92) }
    $objLeadingDashFixture = [pscustomobject]@{ Path = '-tracked-ordinal.fixture'; Bytes = [byte[]]@(93) }
    # Valid Git paths can have the same names as dictionary properties.
    $arrMemberNameFixtures = @(
        [pscustomobject]@{ Path = 'Count'; Bytes = [byte[]]@(95) }
        [pscustomobject]@{ Path = 'Keys'; Bytes = [byte[]]@(96) }
        [pscustomobject]@{ Path = 'Values'; Bytes = [byte[]]@(97) }
    )
    foreach ($objNameFixture in (@($objCaseFixtureOriginal, $objLeadingDashFixture) + $arrMemberNameFixtures)) {
        $strCandidatePath = Get-WindowsSafeRepositoryPath -ErrorAction Stop `
            -RepositoryRootPath $strStagedProofRoot -RepositoryRelativePath $objNameFixture.Path
        $strNameFixturePath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path $strCandidatePath
        Assert-OwnedGitFixtureOutputWriteability -ErrorAction Stop -Path $strNameFixturePath -RequireAbsent
        & $WritePayload -OwnedRoot $strStagedProofRoot -Entry $objNameFixture
    }
    $strSyntheticCollisionCandidate = Get-WindowsSafeRepositoryPath -ErrorAction Stop `
        -RepositoryRootPath $strStagedProofRoot -RepositoryRelativePath $strCaseFixtureOriginalName
    $strSyntheticCollisionPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path $strSyntheticCollisionCandidate
    $boolSyntheticCollisionRejected = $false
    try {
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strStagedProofRoot -Path $strSyntheticCollisionPath -Bytes ([byte[]]@(94))
    } catch [IO.IOException] {
        $boolSyntheticCollisionRejected = $true
    }
    if (-not $boolSyntheticCollisionRejected -or -not [Collections.StructuralComparisons]::StructuralEqualityComparer.Equals(
            [IO.File]::ReadAllBytes($strSyntheticCollisionPath), $arrCaseFixtureOriginalBytes)) {
        throw 'A synthetic author fixture create replaced an existing payload.'
    }
    $arrProofSelectedPaths = @('.gitattributes', '.gitignore', 'empty.txt', 'encoded.txt',
        $objLeadingDashFixture.Path, $strCaseFixtureOriginalName) + $arrMemberNameFixtures.Path
    $strAlternateCandidate = Get-WindowsSafeRepositoryPath -ErrorAction Stop `
        -RepositoryRootPath $strStagedProofRoot -RepositoryRelativePath $strCaseFixtureAlternateName
    $strCaseFixtureAlternatePath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path $strAlternateCandidate
    if ([IO.File]::Exists($strCaseFixtureAlternatePath)) {
        $boolCaseAliasRejected = $false
        try {
            & $WritePayload -OwnedRoot $strStagedProofRoot -Entry $objCaseFixtureAlternate
        } catch [IO.IOException] {
            $boolCaseAliasRejected = $true
        }
        if (-not $boolCaseAliasRejected -or -not [Collections.StructuralComparisons]::StructuralEqualityComparer.Equals(
                [IO.File]::ReadAllBytes($strSyntheticCollisionPath), $arrCaseFixtureOriginalBytes)) {
            throw 'A destination case alias did not refuse creation and preserve the existing bytes.'
        }
    } else {
        Assert-OwnedGitFixtureOutputWriteability -ErrorAction Stop -Path $strCaseFixtureAlternatePath -RequireAbsent
        & $WritePayload -OwnedRoot $strStagedProofRoot -Entry $objCaseFixtureAlternate
        $arrProofSelectedPaths += $strCaseFixtureAlternateName
    }
    & git -C $strStagedProofRoot -c core.autocrlf=false add --force -- @arrProofSelectedPaths
    if ($LASTEXITCODE -ne 0) {
        throw 'Could not stage the author snapshot control files.'
    }
    & git -C $strStagedProofRoot add --intent-to-add -- 'intent-only.txt'
    if ($LASTEXITCODE -ne 0) {
        throw 'Could not add intent-only metadata to the author snapshot control.'
    }
    [IO.File]::WriteAllText($strDifferingFixturePath, "Different worktree text.`n", $objSnapshotProofUtf16)
    $arrStagedProof = @(& $Snapshot -Root $strStagedProofRoot `
        -AdmittedStagedPath $arrProofSelectedPaths)
    if ($arrStagedProof.Count -ne $arrProofSelectedPaths.Count) {
        throw 'The author snapshot control returned an unexpected number of selected Git paths.'
    }
    $objStagedProofByPath = [Collections.Generic.Dictionary[string, pscustomobject]]::new(
        [StringComparer]::Ordinal)
    foreach ($objProofEntry in $arrStagedProof) {
        $objStagedProofByPath.Add($objProofEntry.Path, $objProofEntry)
    }
    if ($objStagedProofByPath.psbase.Count -ne $arrProofSelectedPaths.Count -or
        $objStagedProofByPath.ContainsKey('intent-only.txt') -or
        -not [string]::Equals(
            $objSnapshotProofUtf8.GetString($objStagedProofByPath['encoded.txt'].Bytes),
            $strSnapshotProofBody, [StringComparison]::Ordinal) -or
        $objStagedProofByPath['empty.txt'].Bytes.Length -ne 0) {
        throw 'The author snapshot did not retain exact selected and empty Git bytes.'
    }
    foreach ($objMemberName in $arrMemberNameFixtures) {
        if (-not $objStagedProofByPath.ContainsKey($objMemberName.Path) -or
            -not [Collections.StructuralComparisons]::StructuralEqualityComparer.Equals(
                $objStagedProofByPath[$objMemberName.Path].Bytes, $objMemberName.Bytes)) {
            throw 'The staged author snapshot changed a dictionary-member-named Git path.'
        }
    }
    & $SetCanonicalBytes -OwnedRoot $strStagedProofRoot -AttributesPath $strProofCanonicalAttributes
    & $PrepareLayout -OwnedRoot $strStagedProofRoot -Snapshot $arrStagedProof
    $objProofInstalledLength = [Collections.Generic.Dictionary[string, int]]::new([StringComparer]::Ordinal)
    foreach ($objProofEntry in $arrStagedProof) {
        & $WritePayload -OwnedRoot $strStagedProofRoot -Entry $objProofEntry
        $objProofInstalledLength.Add($objProofEntry.Path, $objProofEntry.Bytes.Length)
    }
    & $InstallStagedIndex -OwnedRoot $strStagedProofRoot -Snapshot $arrStagedProof
    $strProofExpectedIdentity = & $SnapshotIdentity $arrStagedProof
    $arrProofInstalled = @(& $Snapshot -Root $strStagedProofRoot `
        -OwnedCopyLength $objProofInstalledLength)
    if (-not [string]::Equals((& $SnapshotIdentity $arrProofInstalled),
            $strProofExpectedIdentity, [StringComparison]::Ordinal)) {
        throw 'The author snapshot control did not install exact selected Git entries.'
    }
    & git -C $strStagedProofRoot -c core.autocrlf=false add --all
    if ($LASTEXITCODE -ne 0) {
        throw 'The author snapshot control reapplied a worktree transformation.'
    }
    $arrProofInstalled = @(& $Snapshot -Root $strStagedProofRoot `
        -OwnedCopyLength $objProofInstalledLength)
    if (-not [string]::Equals((& $SnapshotIdentity $arrProofInstalled),
            $strProofExpectedIdentity, [StringComparison]::Ordinal)) {
        throw 'The installed author snapshot control did not preserve canonical bytes or Git identity.'
    }
    Write-Verbose 'Author snapshot retained staged bytes, staged empty file and intent-only exclusion.'
    $strLayoutProofRoot = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($HooksRoot, 'author-layout'))
    [void][IO.Directory]::CreateDirectory($strLayoutProofRoot)
    $strLayoutStablePath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strLayoutProofRoot, 'stable.txt'))
    $strLayoutIgnorePath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strLayoutProofRoot, '.gitignore'))
    $strLayoutAttributesPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strLayoutProofRoot, '.gitattributes'))
    $strLayoutTrackedIgnoreName = '-saved [1].fixture'
    $strLayoutTrackedIgnorePath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strLayoutProofRoot, $strLayoutTrackedIgnoreName))
    $strLayoutUntrackedIgnoreName = 'unknown.fixture'
    $strLayoutUntrackedIgnorePath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strLayoutProofRoot, $strLayoutUntrackedIgnoreName))
    $objLayoutEncoding = [Text.UTF8Encoding]::new($false, $true)
    $arrLayoutIgnore = $objLayoutEncoding.GetBytes('*.fixture' + [char]10)
    $arrLayoutAttributes = $objLayoutEncoding.GetBytes('*.fixture text eol=lf' + [char]10)
    $arrInitialTrackedText = $objLayoutEncoding.GetBytes('baseline' + [char]13 + [char]10)
    $arrCandidateTrackedText = $objLayoutEncoding.GetBytes('candidate' + [char]13 + [char]10)
    $strLayoutOldLeaf = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strLayoutProofRoot, 'old-file'))
    $strLayoutOldChild = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strLayoutProofRoot, 'old-directory', 'child'))
    $strLayoutOldParent = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path ([IO.Path]::GetDirectoryName($strLayoutOldChild))
    [void][IO.Directory]::CreateDirectory($strLayoutOldParent)
    foreach ($strLayoutOutput in @($strLayoutOldLeaf, $strLayoutOldChild, $strLayoutStablePath,
            $strLayoutIgnorePath, $strLayoutAttributesPath, $strLayoutTrackedIgnorePath,
            $strLayoutUntrackedIgnorePath)) {
        Assert-OwnedGitFixtureOutputWriteability -ErrorAction Stop -Path $strLayoutOutput -RequireAbsent
    }
    & git -c "init.templateDir=$HooksRoot" -C $strLayoutProofRoot init --quiet --object-format=sha1
    if ($LASTEXITCODE -ne 0) {
        throw 'Could not initialize the staged author layout control.'
    }
    $arrInitialLayout = @(
        [pscustomobject]@{ Path = 'old-file'; OutputPath = $strLayoutOldLeaf; Bytes = [byte[]]@(1) }
        [pscustomobject]@{ Path = 'old-directory/child'; OutputPath = $strLayoutOldChild; Bytes = [byte[]]@(2) }
        [pscustomobject]@{ Path = 'stable.txt'; OutputPath = $strLayoutStablePath; Bytes = [byte[]]@(5) }
        [pscustomobject]@{ Path = '.gitignore'; OutputPath = $strLayoutIgnorePath; Bytes = $arrLayoutIgnore }
        [pscustomobject]@{ Path = '.gitattributes'; OutputPath = $strLayoutAttributesPath; Bytes = $arrLayoutAttributes }
        [pscustomobject]@{
            Path = $strLayoutTrackedIgnoreName
            OutputPath = $strLayoutTrackedIgnorePath
            Bytes = $arrInitialTrackedText
        }
    )
    $objInitialLayoutLength = [Collections.Generic.Dictionary[string, int]]::new([StringComparer]::Ordinal)
    foreach ($objLayoutEntry in $arrInitialLayout) {
        [IO.File]::WriteAllBytes($objLayoutEntry.OutputPath, $objLayoutEntry.Bytes)
        $objInitialLayoutLength.Add($objLayoutEntry.Path, $objLayoutEntry.Bytes.Length)
    }
    & $InstallOrdinaryIndex -OwnedRoot $strLayoutProofRoot -Snapshot $arrInitialLayout
    & git -C $strLayoutProofRoot check-ignore --no-index --quiet -- $strLayoutTrackedIgnoreName
    if ($LASTEXITCODE -ne 0) {
        throw 'The ordinary layout control requires an ignored but tracked source file.'
    }
    $null = Get-GitRegularFileBlobId -RepositoryRootPath $strLayoutProofRoot `
        -RepositoryRelativePath $strLayoutTrackedIgnoreName
    & git -C $strLayoutProofRoot -c user.name=LayoutFixture -c user.email=layout@example.invalid `
        -c commit.gpgsign=false -c "core.hooksPath=$strStagedProofRoot/.git" commit --quiet --message='Layout baseline'
    if ($LASTEXITCODE -ne 0) {
        throw 'Could not commit the initial owned layout control.'
    }
    $strLayoutBaseline = Resolve-GitCommitRevision -RepositoryRootPath $strLayoutProofRoot -Revision 'HEAD'
    $arrInitialLayoutSnapshot = @(& $Snapshot -Root $strLayoutProofRoot `
        -OwnedCopyLength $objInitialLayoutLength)
    $arrInitialDashEntry = @($arrInitialLayoutSnapshot | Where-Object -ErrorAction Stop {
            [string]::Equals($_.Path, $strLayoutTrackedIgnoreName, [StringComparison]::Ordinal)
        })
    if ($arrInitialDashEntry.Count -ne 1 -or
        -not [Collections.StructuralComparisons]::StructuralEqualityComparer.Equals(
            $arrInitialDashEntry[0].Bytes, $arrInitialTrackedText)) {
        throw 'The ordinary snapshot did not admit the exact ignored tracked name beginning with a dash.'
    }
    $arrReplacementLayout = @(
        [pscustomobject]@{ Path = 'old-directory'; Bytes = [byte[]]@(3) }
        [pscustomobject]@{ Path = 'old-file/child'; Bytes = [byte[]]@(4) }
        [pscustomobject]@{ Path = 'stable.txt'; Bytes = [byte[]]@(6) }
        [pscustomobject]@{ Path = '.gitignore'; Bytes = $arrLayoutIgnore }
        [pscustomobject]@{ Path = '.gitattributes'; Bytes = $arrLayoutAttributes }
        [pscustomobject]@{ Path = $strLayoutTrackedIgnoreName; Bytes = $arrCandidateTrackedText }
    )
    & $PrepareLayout -OwnedRoot $strLayoutProofRoot -Snapshot $arrReplacementLayout
    $objReplacementLayoutLength = [Collections.Generic.Dictionary[string, int]]::new([StringComparer]::Ordinal)
    foreach ($objLayoutEntry in $arrReplacementLayout) {
        $strLayoutPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strLayoutProofRoot, $objLayoutEntry.Path))
        & $WritePayload -OwnedRoot $strLayoutProofRoot -Entry $objLayoutEntry
        if (-not [Collections.StructuralComparisons]::StructuralEqualityComparer.Equals(
                [IO.File]::ReadAllBytes($strLayoutPath), $objLayoutEntry.Bytes)) {
            throw 'The author fixture did not preserve the expected replacement layout.'
        }
        $objReplacementLayoutLength.Add($objLayoutEntry.Path, $objLayoutEntry.Bytes.Length)
    }
    [IO.File]::WriteAllBytes($strLayoutUntrackedIgnorePath, $arrCandidateTrackedText)
    & $InstallOrdinaryIndex -OwnedRoot $strLayoutProofRoot -Snapshot $arrReplacementLayout
    $arrInstalledLayout = @(Read-GitTrackedPath -RepositoryRootPath $strLayoutProofRoot -MaximumBytes 4096)
    $setInstalledLayout = [Collections.Generic.HashSet[string]]::new(
        [string[]]$arrInstalledLayout, [StringComparer]::Ordinal)
    if (-not $setInstalledLayout.SetEquals([string[]]$arrReplacementLayout.Path)) {
        throw 'The ordinary author fixture index does not match the admitted layout.'
    }
    $strIndexedLayoutBlob = Get-GitRegularFileBlobId -RepositoryRootPath $strLayoutProofRoot `
        -RepositoryRelativePath $strLayoutTrackedIgnoreName
    $arrIndexedLayoutText = Read-ExactGitBlobData -RepositoryRootPath $strLayoutProofRoot `
        -BlobId $strIndexedLayoutBlob -MaximumBytes 32 -DisplayName 'Ignored layout control' `
        -ReadFailureMessage 'Could not read the ignored layout control from the fixture index.'
    if (-not [Collections.StructuralComparisons]::StructuralEqualityComparer.Equals(
            $arrIndexedLayoutText, $objLayoutEncoding.GetBytes('candidate' + [char]10))) {
        throw 'The ordinary author fixture lost its native clean transformation.'
    }
    $arrReplacementLayoutSnapshot = @(& $Snapshot -Root $strLayoutProofRoot `
        -OwnedCopyLength $objReplacementLayoutLength)
    $arrInstalledDashEntry = @($arrReplacementLayoutSnapshot | Where-Object -ErrorAction Stop {
            [string]::Equals($_.Path, $strLayoutTrackedIgnoreName, [StringComparison]::Ordinal)
        })
    if ($arrInstalledDashEntry.Count -ne 1 -or $arrInstalledDashEntry[0].Mode -cne '100644' -or
        -not [Collections.StructuralComparisons]::StructuralEqualityComparer.Equals(
            $arrInstalledDashEntry[0].Bytes, $arrCandidateTrackedText)) {
        throw 'The ordinary install did not preserve the exact tracked name, mode, and raw bytes.'
    }
    $strLayoutCurrentHead = Resolve-GitCommitRevision -RepositoryRootPath $strLayoutProofRoot -Revision 'HEAD'
    if (-not [string]::Equals($strLayoutCurrentHead, $strLayoutBaseline, [StringComparison]::Ordinal)) {
        throw 'The author fixture layout preflight changed HEAD.'
    }
    Write-Verbose 'The ordinary author fixture retained both layout changes, tracked ignored input and clean bytes.'
}

function Assert-AuthorFinalizationGitFixture {
    # .SYNOPSIS
    # Tests the deliberate finalization caller and unchanged delayed verification.
    #
    # .DESCRIPTION
    # Installs proposed checker code in a scratch accepted B, reads candidate H
    # as Git data, and exercises new, promoted and versioned document consumers.
    # Reuses the same owned checkout for the separate local dispatch fixture.
    # A debugger clock shim changes only the test clock, never repository bytes.
    # Uses the verified Node executable and exact, bounded tracked-file observations.
    # Keeps the preflight repository and hook directories exclusively owned
    # until cleanup. It empties the repository directory again after preflight
    # so Git can clone into it.
    # Attempts cleanup of both owned roots after failure and retains the first
    # fixture error when cleanup also fails.
    #
    # .PARAMETER ProtectedRoot
    # The protected enclosing directory held through both fixture trees.
    #
    # .PARAMETER RepositoryRootPath
    # The repository supplying proposed code and locked Markdown dependencies.
    #
    # .PARAMETER SourceCheckoutRevision
    # The exact checkout commit captured by the parent validator. If omitted,
    # the standalone fixture captures its current checkout before reading it.
    #
    # .PARAMETER OnAdmittedValidatorScripts
    # The test callback receives the protected enclosing root, the Main and
    # SelfTest byte arrays, and the owned-file inquiry scriptblock. It may
    # create and remove fixture content under that root. It treats the source
    # repository and both admitted byte arrays as read-only.
    #
    # .PARAMETER StagedValidatorDigest
    # The parent's exact raw SHA-256 identities for staged validator scripts.
    #
    # .PARAMETER StagedCandidateEntry
    # Exact admitted source path, mode and object map. Omit for ordinary worktree
    # mode. Fixture-owned clone and mutation snapshots use their own index.
    #
    # .EXAMPLE
    # $scriptblockCheckAdmission = { param($ProtectedRoot, $MainBytes, $TestBytes, $Inquiry) }
    # $hashtableFinalizationArguments = @{
    #     ProtectedRoot = $objIntegrationDirectory.Path
    #     RepositoryRootPath = $strRoot
    #     OnAdmittedValidatorScripts = $scriptblockCheckAdmission
    # }
    # $arrFinalizationOutput = @(Assert-AuthorFinalizationGitFixture @hashtableFinalizationArguments)
    #
    # # Passing caller and mutation checks leave the output array empty.
    #
    # .EXAMPLE
    # Assert-AuthorFinalizationGitFixture @hashtableFinalizationArguments -StagedCandidateEntry $dictionaryStagedEntries -StagedValidatorDigest $dictionaryStagedValidatorDigest
    #
    # # Uses the already admitted staged paths to prepare the sandbox. No
    # # pipeline output is expected. An incorrect caller or mutation outcome throws.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. The function throws if a production caller fixture fails.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 2.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][string] $ProtectedRoot,
        [Parameter(Mandatory)][string] $RepositoryRootPath,
        [Parameter(Mandatory)][scriptblock] $OnAdmittedValidatorScripts,
        [Parameter()][ValidatePattern('\A[0-9a-f]{40}\z')][string] $SourceCheckoutRevision,
        [Parameter()][AllowNull()][AllowEmptyCollection()]
        [Collections.Generic.SortedDictionary[string, pscustomobject]] $StagedCandidateEntry,
        [Parameter()][Collections.Generic.Dictionary[string, string]] $StagedValidatorDigest
    )

    $strFixtureRoot = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($ProtectedRoot,
            'agent-author-finalization-' + [Guid]::NewGuid().ToString('N')))
    $strEmptyHooks = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($ProtectedRoot,
            'agent-finalization-hooks-' + [Guid]::NewGuid().ToString('N')))
    $strClockProbeName = 'clock-probe' + [char]96 + '[fixture].ps1'
    $strCandidateClockProbePath = Get-WindowsSafeRepositoryPath -ErrorAction Stop `
        -RepositoryRootPath $strEmptyHooks -RepositoryRelativePath $strClockProbeName
    $strClockProbePath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path $strCandidateClockProbePath
    $strClockDecoyPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strEmptyHooks, 'clock-probef.ps1'))
    $strInquiryControlPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strEmptyHooks, 'inquiry-control.dat'))
    $strLocalStopRelativePath = 'docs/local-pr-base-stop.md'
    $strLocalHarnessRelativePath = '.github/workflows/Test-AgentInstructions.SelfTest.ps1'
    $strPolicyDirectory = 'policy-worktree'
    $strPolicyPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strFixtureRoot, $strPolicyDirectory))
    $strPolicyCheckerRelativePath = $strPolicyDirectory + '/.github/workflows/Test-AgentInstructions.ps1'
    $strPolicyChecker = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strPolicyPath, '.github', 'workflows', 'Test-AgentInstructions.ps1'))
    $arrNodePackages = @('markdown-it', 'argparse', 'entities', 'linkify-it', 'mdurl', 'punycode.js', 'uc.micro')
    $arrFixedFixtureOutput = @(
        $strLocalStopRelativePath
        $strLocalHarnessRelativePath
        $strPolicyCheckerRelativePath
        '.github/workflows/Test-AgentInstructions.ps1'
        '.github/document-metadata-classification.json'
        '.github/copilot-instructions.md'
        '.github/instructions/yaml.instructions.md'
        'README.md'
        'STYLE_GUIDE.md'
        'docs/finalization-fixture.md'
        'docs/RUNBOOK.MD'
        'docs/UNAUTHORIZED.md'
        'docs/local-pr-base-fixture.md'
        ('docs/caf' + [char]0x00e9 + '.md')
        foreach ($strPackage in $arrNodePackages) {
            'node_modules/' + $strPackage + '/.fixture-write-test'
            $strPolicyDirectory + '/node_modules/' + $strPackage + '/.fixture-write-test'
        }
    )
    $listOwnedFixtureRoots = [Collections.Generic.List[string]]::new()
    $objPrimaryFixtureFailure = $null
    try {
        foreach ($strOwnedRoot in @($strFixtureRoot, $strEmptyHooks)) {
            if ([IO.Directory]::Exists($strOwnedRoot) -or [IO.File]::Exists($strOwnedRoot)) {
                throw 'A protected author fixture child already exists.'
            }
            [void][IO.Directory]::CreateDirectory($strOwnedRoot)
            $listOwnedFixtureRoots.Add($strOwnedRoot)
        }
        foreach ($strOutputPath in @($strClockProbePath, $strClockDecoyPath, $strInquiryControlPath)) {
            Assert-OwnedGitFixtureOutputWriteability -ErrorAction Stop -Path $strOutputPath -RequireAbsent
        }
        $setProbeDirectories = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
        foreach ($strRelativeProbe in $arrFixedFixtureOutput) {
            $strCandidateOutput = Get-WindowsSafeRepositoryPath -ErrorAction Stop `
                -RepositoryRootPath $strFixtureRoot -RepositoryRelativePath $strRelativeProbe
            $strOutputPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path $strCandidateOutput
            $strParentPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
                [IO.Path]::GetDirectoryName($strOutputPath))
            [void][IO.Directory]::CreateDirectory($strParentPath)
            while (-not [string]::Equals($strParentPath, $strFixtureRoot, [StringComparison]::Ordinal)) {
                [void]$setProbeDirectories.Add($strParentPath)
                $strParentPath = [IO.Path]::GetDirectoryName($strParentPath)
            }
            Assert-OwnedGitFixtureOutputWriteability -ErrorAction Stop -Path $strOutputPath -RequireAbsent
        }
        $listProbeDirectoryOrder = [Collections.Generic.List[string]]::new($setProbeDirectories)
        $listProbeDirectoryOrder.Sort([Comparison[string]]{
                param([string] $Left, [string] $Right)
                $intLengthOrder = $Right.Length.CompareTo($Left.Length)
                if ($intLengthOrder -ne 0) {
                    return $intLengthOrder
                }
                return [string]::CompareOrdinal($Left, $Right)
        })
        foreach ($strProbeDirectory in $listProbeDirectoryOrder) {
            $strOwnedProbeDirectory = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path $strProbeDirectory
            [IO.Directory]::Delete($strOwnedProbeDirectory)
        }
        # Leave the acquired directory empty for Git clone to use.
        $strProcessPath = (Get-Process -Id $PID -ErrorAction Stop).Path
        if ([string]::IsNullOrEmpty($strProcessPath)) {
            throw 'Finalization fixture requires the absolute path of the current PowerShell host.'
        }
        $strHostPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path $strProcessPath
        if (-not [IO.File]::Exists($strHostPath)) {
            throw 'Finalization fixture requires the absolute path of the current PowerShell host.'
        }
        $objFixtureNodeContext = Get-NodeApplicationContext -ErrorAction Stop
        if ($null -eq $objFixtureNodeContext -or $objFixtureNodeContext.Path -isnot [string]) {
            throw 'Finalization fixture requires the verified direct Node application.'
        }
        $strFixtureNodePath = $objFixtureNodeContext.Path
        $objFixtureUtcNow = [DateTimeOffset]::UtcNow
        $objInvariantCulture = [Globalization.CultureInfo]::InvariantCulture
        $strCurrentDate = $objFixtureUtcNow.ToString('yyyy-MM-dd', $objInvariantCulture)
        $strPriorDate = $objFixtureUtcNow.AddDays(-1).ToString('yyyy-MM-dd', $objInvariantCulture)
        $strBaselineDate = $objFixtureUtcNow.AddDays(-2).ToString('yyyy-MM-dd', $objInvariantCulture)
        $strFutureDate = $objFixtureUtcNow.AddDays(1).ToString('yyyy-MM-dd', $objInvariantCulture)
        $strValidatorPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, '.github', 'workflows', 'Test-AgentInstructions.ps1'))
        $strRunbookPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, 'docs', 'finalization-fixture.md'))
        $strMetadataDocument = "# Finalization fixture`n`n## Metadata`n`n- **Status:** Active`n- **Owner:** Fixture Maintainers`n- **Last Updated:** DATE`n- **Scope:** Author finalization tests.`n`n## Procedure`n`nFollow the current procedure.`n"
        # Private installed-policy setup uses only current tracked regular files.
        # Bound index output, each file and aggregate bytes; keep dependencies separate.
        # Native lstat supplies the type and identity immediately around each read.
        # The source repository is outside the private fixture boundary. Reads
        # there remain bounded and use separate observations instead of assuming
        # that fixture ownership also protects source files.
        $strFixtureInquiryProgram = @(
            'const fs = require("node:fs");'
            'const st = fs.lstatSync(process.argv[1], { bigint: true });'
            'if (!st.isFile()) { process.stdout.write("nonregular"); }'
            'else { process.stdout.write(["regular", st.dev, st.ino, st.mode, st.size, st.mtimeNs, st.ctimeNs].join("|")); }'
        ) -join "`n"
        $scriptblockFileInquiry = {
            param([string] $Path)
            if (-not [IO.Path]::IsPathRooted($Path)) {
                throw 'Finalization file inquiry requires an absolute path.'
            }
            $objStartInfo = [Diagnostics.ProcessStartInfo]::new($strFixtureNodePath)
            $objStartInfo.UseShellExecute = $false
            $objStartInfo.CreateNoWindow = $true
            $objStartInfo.RedirectStandardOutput = $true
            $objStartInfo.RedirectStandardError = $true
            [void]$objStartInfo.Environment.Remove('NODE_OPTIONS')
            [void]$objStartInfo.Environment.Remove('NODE_PATH')
            foreach ($strArgument in @('-e', $strFixtureInquiryProgram, $Path)) {
                $objStartInfo.ArgumentList.Add($strArgument)
            }
            $objProcess = [Diagnostics.Process]::new()
            $objProcess.StartInfo = $objStartInfo
            $objResult = Read-BoundedProcessData -ErrorAction Stop -Process $objProcess -MaximumBytes 4096 `
                -TimeoutMilliseconds 5000 -DisplayName 'Finalization authoritative file inquiry'
            if ($objResult.ExitCode -ne 0) {
                throw 'Finalization authoritative file inquiry failed.'
            }
            $strRecord = ConvertFrom-StrictUtf8Data -ErrorAction Stop -Bytes $objResult.Bytes -DisplayName 'Finalization authoritative file inquiry'
            if ([string]::Equals($strRecord, 'nonregular', [StringComparison]::Ordinal)) {
                throw 'Finalization fixture input is authoritatively nonregular.'
            }
            if ($strRecord -cnotmatch ('\Aregular(?:\|(?:0|[1-9][0-9]{0,39})){4}' +
                    '(?:\|(?:0|-?[1-9][0-9]{0,39})){2}\z')) {
                throw 'Finalization authoritative file inquiry returned a malformed identity record.'
            }
            return $strRecord
        }
        $scriptblockGetCanonicalFixtureAttributesPath = {
            param([string] $OwnedRoot)
            $strInfoRoot = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path ([IO.Path]::Combine($OwnedRoot, '.git', 'info'))
            [void][IO.Directory]::CreateDirectory($strInfoRoot)
            $strInfoAttributes = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
                [IO.Path]::Combine($strInfoRoot, 'attributes'))
            Assert-OwnedGitFixtureOutputWriteability -ErrorAction Stop -Path $strInfoAttributes -RequireAbsent
            return $strInfoAttributes
        }
        $scriptblockUseCanonicalFixtureBytes = {
            param([string] $OwnedRoot, [string] $AttributesPath)
            # The staged fixture is installed from Git blobs. Keep private
            # native staging and checkout from reapplying worktree transforms.
            $strResolvedAttributesPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path $AttributesPath
            Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $OwnedRoot -Path $strResolvedAttributesPath `
                -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes("* -text -crlf -filter -ident !eol !working-tree-encoding`n"))
        }
        $scriptblockResetAuthorFixtureLayout = {
            param([string] $OwnedRoot)
            # Reset only the exclusively owned checkout. Retain HEAD and Git objects.
            $strEmptyTree = '4b825dc642cb6eb9a060e54bf8d69288fbee4904'
            & git -C $OwnedRoot read-tree --reset -u $strEmptyTree
            if ($LASTEXITCODE -ne 0) {
                throw 'Could not clear the exclusively owned author fixture checkout.'
            }
            if (@(Read-GitTrackedPath -ErrorAction Stop -RepositoryRootPath $OwnedRoot -MaximumBytes 1048576).Count -ne 0) {
                throw 'The author fixture index remained nonempty after its owned checkout reset.'
            }
            $arrRemainingItems = @(Get-ChildItem -LiteralPath $OwnedRoot -Force -ErrorAction Stop)
            if ($arrRemainingItems.Count -ne 1 -or $arrRemainingItems[0] -isnot [IO.DirectoryInfo] -or
                -not [string]::Equals($arrRemainingItems[0].Name, '.git', [StringComparison]::Ordinal)) {
                throw 'The author fixture checkout must be empty before materialization.'
            }
        }
        $scriptblockPreflightSnapshotLayout = {
            param([string] $OwnedRoot, [object[]] $Snapshot)
            foreach ($objSourceInput in $Snapshot) {
                $strDestination = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
                    [IO.Path]::Combine($OwnedRoot, $objSourceInput.Path))
                $strParentDestination = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path ([IO.Path]::GetDirectoryName($strDestination))
                [void][IO.Directory]::CreateDirectory($strParentDestination)
                Assert-OwnedGitFixtureOutputWriteability -ErrorAction Stop -Path $strDestination -RequireAbsent
            }
        }
        $scriptblockWriteFixturePayload = {
            param([string] $OwnedRoot, [pscustomobject] $Entry)
            $strPayloadPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path ([IO.Path]::Combine($OwnedRoot, $Entry.Path))
            Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $OwnedRoot -Path $strPayloadPath -Bytes $Entry.Bytes
        }
        $scriptblockPrepareAuthorFixtureLayout = {
            param([string] $OwnedRoot, [object[]] $Snapshot)
            & $scriptblockResetAuthorFixtureLayout -OwnedRoot $OwnedRoot
            & $scriptblockPreflightSnapshotLayout -OwnedRoot $OwnedRoot -Snapshot $Snapshot
        }
        $scriptblockInstallOrdinaryFixtureIndex = {
            param([string] $OwnedRoot, [object[]] $Snapshot)
            $objEncoding = [Text.UTF8Encoding]::new($false, $true)
            $strPathRecords = [string]::Join([string][char]0, [string[]]$Snapshot.Path) + [char]0
            $intPathBytes = $objEncoding.GetByteCount($strPathRecords)
            if ($Snapshot.Count -eq 0 -or $intPathBytes -gt 1048576) {
                throw 'The ordinary author fixture path inventory is empty or exceeds its byte limit.'
            }
            $objAddStart = [Diagnostics.ProcessStartInfo]::new('git')
            $objAddStart.UseShellExecute = $false
            $objAddStart.CreateNoWindow = $true
            $objAddStart.RedirectStandardInput = $true
            $objAddStart.RedirectStandardOutput = $true
            $objAddStart.RedirectStandardError = $true
            $objAddStart.Environment['GIT_NO_REPLACE_OBJECTS'] = '1'
            # The admitted literal paths come from the tracked source inventory.
            foreach ($strArgument in @('--literal-pathspecs', '-C', $OwnedRoot, '-c', 'core.autocrlf=false',
                    'add', '--force', '--pathspec-from-file=-', '--pathspec-file-nul')) {
                $objAddStart.ArgumentList.Add($strArgument)
            }
            $objAddResult = Invoke-BoundedParserAttempt -ErrorAction Stop -StartInfo $objAddStart `
                -InputBytes $objEncoding.GetBytes($strPathRecords) -MaximumOutputBytes 16 -TimeoutMilliseconds 10000
            # Git may warn about an expected clean transformation on stderr.
            if ($null -ne $objAddResult.Failure -or $null -ne $objAddResult.InputFailure -or
                $null -ne $objAddResult.CleanupFailure -or $objAddResult.ExitCode -ne 0 -or
                $null -eq $objAddResult.Output -or $objAddResult.Output.Length -ne 0) {
                throw 'Could not stage the admitted ordinary author fixture paths.'
            }
        }
        $scriptblockInstallStagedFixtureIndex = {
            param([string] $OwnedRoot, [object[]] $Snapshot)
            $objIndexRecords = [Text.StringBuilder]::new()
            foreach ($objTrackedEntry in $Snapshot) {
                [void]$objIndexRecords.Append(
                    "$($objTrackedEntry.Mode) $($objTrackedEntry.IndexBlob)`t$($objTrackedEntry.Path)")
                [void]$objIndexRecords.Append([char]0)
            }
            $objIndexEncoding = [Text.UTF8Encoding]::new($false, $true)
            $arrIndexBytes = $objIndexEncoding.GetBytes($objIndexRecords.ToString())
            if ($arrIndexBytes.Length -eq 0 -or $arrIndexBytes.Length -gt 1048576) {
                throw 'The staged author installation exceeds its admitted index bounds.'
            }
            & git -C $OwnedRoot read-tree --empty
            if ($LASTEXITCODE -ne 0) {
                throw 'Could not clear the exclusively owned staged author fixture index.'
            }
            $objIndexStart = [Diagnostics.ProcessStartInfo]::new('git')
            $objIndexStart.UseShellExecute = $false
            $objIndexStart.CreateNoWindow = $true
            $objIndexStart.RedirectStandardInput = $true
            $objIndexStart.RedirectStandardOutput = $true
            $objIndexStart.RedirectStandardError = $true
            $objIndexStart.StandardInputEncoding = $objIndexEncoding
            $objIndexStart.Environment['GIT_NO_REPLACE_OBJECTS'] = '1'
            foreach ($strArgument in @('-C', $OwnedRoot, 'update-index', '-z', '--index-info')) {
                $objIndexStart.ArgumentList.Add($strArgument)
            }
            $objIndexResult = Invoke-BoundedParserAttempt -ErrorAction Stop -StartInfo $objIndexStart -InputBytes $arrIndexBytes `
                -MaximumOutputBytes 16 -TimeoutMilliseconds 10000
            if ($null -ne $objIndexResult.Failure -or $null -ne $objIndexResult.InputFailure -or
                $null -ne $objIndexResult.CleanupFailure -or $objIndexResult.ExitCode -ne 0 -or
                $objIndexResult.StandardErrorPresent -or $objIndexResult.Output.Length -ne 0) {
                throw 'Could not materialize exact Git entries in the staged author fixture index.'
            }
        }
        $strSnapshotIndexEntryPattern =
            '\A(?<mode>100644|100755) (?<blob>[0-9a-f]{40}) 0\t(?<path>[^\x00]+)\z'
        $scriptblockSnapshot = {
            param(
                [string] $Root,
                [AllowNull()][string[]] $AdmittedStagedPath,
                [Collections.Generic.Dictionary[string, int]] $OwnedCopyLength
            )
            $boolUseStagedTree = $null -ne $AdmittedStagedPath
            $arrTrackedPaths = @(Read-GitTrackedPath -ErrorAction Stop -RepositoryRootPath $Root -MaximumBytes 1048576 `
                -RequireStagedTreeMembership:$boolUseStagedTree)
            if ($boolUseStagedTree) {
                $setAdmittedStagedPaths = [Collections.Generic.HashSet[string]]::new(
                    $AdmittedStagedPath, [StringComparer]::Ordinal)
                if (-not $setAdmittedStagedPaths.SetEquals([string[]]$arrTrackedPaths)) {
                    throw 'The author fixture staged selection changed after validator admission.'
                }
            }
            if ($arrTrackedPaths.Count -eq 0 -or $arrTrackedPaths.Count -gt 4096) {
                throw 'Finalization fixture tracked input count is outside its admitted range.'
            }
            if ($null -ne $OwnedCopyLength -and $OwnedCopyLength.psbase.Count -ne $arrTrackedPaths.Count) {
                throw 'Finalization owned fixture copy count does not match the source snapshot.'
            }
            $arrIndexArguments = if ($boolUseStagedTree) {
                # The author fixture requires SHA-1, including its checked source HEAD and report IDs.
                @('--no-optional-locks', '-C', $Root, 'diff-index', '--cached', '--ita-invisible-in-index',
                    '--ignore-submodules=none', '--raw', '--no-abbrev', '--no-renames', '--no-ext-diff',
                    '--no-textconv', '-z', '4b825dc642cb6eb9a060e54bf8d69288fbee4904', '--')
            } else {
                @('--no-optional-locks', '-C', $Root, 'ls-files', '--stage', '-z')
            }
            $objStartInfo = [Diagnostics.ProcessStartInfo]::new('git')
            $objStartInfo.UseShellExecute = $false
            $objStartInfo.CreateNoWindow = $true
            $objStartInfo.RedirectStandardOutput = $true
            $objStartInfo.RedirectStandardError = $true
            foreach ($strArgument in $arrIndexArguments) {
                $objStartInfo.ArgumentList.Add($strArgument)
            }
            $objProcess = [Diagnostics.Process]::new()
            $objProcess.StartInfo = $objStartInfo
            $objResult = Read-BoundedProcessData -ErrorAction Stop -Process $objProcess -MaximumBytes 1048576 `
                -TimeoutMilliseconds 10000 -DisplayName 'Finalization fixture index' -RejectStandardError
            if ($objResult.ExitCode -ne 0) {
                throw 'Finalization fixture index acquisition failed.'
            }
            $strEntries = ConvertFrom-StrictUtf8Data -ErrorAction Stop -Bytes $objResult.Bytes -DisplayName 'Finalization fixture index'
            if (-not $strEntries.EndsWith([string][char]0, [StringComparison]::Ordinal)) {
                throw 'Finalization fixture index must have terminal NUL.'
            }
            $arrEntries = $strEntries.Substring(0, $strEntries.Length - 1).Split([char]0)
            $intFieldsPerRecord = if ($boolUseStagedTree) {
                2
            } else {
                1
            }
            if ($arrEntries.Count -ne ($arrTrackedPaths.Count * $intFieldsPerRecord)) {
                throw 'Finalization fixture index has an unsupported count or unresolved stages.'
            }
            $strStagedEntryPattern = '\A:000000 (?<mode>100644|100755) 0{40} (?<blob>[0-9a-f]{40}) A\z'
            $setTrackedPathIdentity = [Collections.Generic.HashSet[string]]::new(
                [string[]]$arrTrackedPaths, [StringComparer]::Ordinal)
            $setPaths = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
            $objSnapshotByPath = [Collections.Generic.SortedDictionary[string, pscustomobject]]::new(
                [StringComparer]::Ordinal)
            $longTotalBytes = 0L
            for ($intEntry = 0; $intEntry -lt $arrEntries.Count; $intEntry += $intFieldsPerRecord) {
                if ($boolUseStagedTree) {
                    $objEntry = [regex]::Match($arrEntries[$intEntry], $strStagedEntryPattern)
                    $strPath = $arrEntries[$intEntry + 1]
                } else {
                    $objEntry = [regex]::Match($arrEntries[$intEntry], $strSnapshotIndexEntryPattern)
                    $strPath = $objEntry.Groups['path'].Value
                }
                if (-not $objEntry.Success) {
                    throw 'Finalization fixture requires exact stage-zero regular Git files.'
                }
                Assert-WindowsSafeRepositoryRelativePath -ErrorAction Stop -RepositoryRelativePath $strPath
                if ([IO.Path]::IsPathRooted($strPath) -or $strPath -match '[\\:\x00-\x1f\x7f]' -or
                    $strPath -match '(?:^|/)(?:\.{1,2}|\.git|node_modules)(?:/|$)' -or
                    $strPath.Contains('//', [StringComparison]::Ordinal) -or -not $setPaths.Add($strPath) -or
                    -not $setTrackedPathIdentity.Contains($strPath)) {
                    throw 'Finalization fixture contains an unsafe or colliding tracked path.'
                }
                $longRemainingBytes = 67108864L - $longTotalBytes
                $intReadLimit = [int][Math]::Min(16777216L, $longRemainingBytes)
                $strReadLabel = if ($longRemainingBytes -lt 16777216L) {
                    'Finalization fixture tracked snapshot remaining input'
                } else {
                    'Finalization fixture tracked input'
                }
                $strIndexBlob = $objEntry.Groups['blob'].Value
                if ($boolUseStagedTree -and $null -ne $StagedCandidateEntry -and
                    [string]::Equals($Root, $RepositoryRootPath, [StringComparison]::Ordinal)) {
                    $objExpectedEntry = $null
                    if (-not $StagedCandidateEntry.TryGetValue($strPath, [ref]$objExpectedEntry) -or
                        -not [string]::Equals($objExpectedEntry.Mode, $objEntry.Groups['mode'].Value,
                            [StringComparison]::Ordinal) -or
                        -not [string]::Equals($objExpectedEntry.ObjectId, $strIndexBlob, [StringComparison]::Ordinal)) {
                        throw 'A staged source entry changed after parent admission.'
                    }
                }
                if ($boolUseStagedTree) {
                    # The exact empty blob needs no body read when the aggregate budget is exhausted.
                    if ($intReadLimit -eq 0) {
                        if (-not [string]::Equals($strIndexBlob, 'e69de29bb2d1d6434b8b29ae775ad8c2e48c5391',
                                [StringComparison]::Ordinal)) {
                            throw 'Finalization staged fixture exhausted its snapshot byte limit.'
                        }
                        Read-ExactGitBlobData -ErrorAction Stop -RepositoryRootPath $Root -BlobId $strIndexBlob -MaximumBytes 1 `
                            -DisplayName $strReadLabel -ReadFailureMessage 'Finalization staged blob is unavailable.' `
                            -TypeOnly
                        $arrBytes = [byte[]]::new(0)
                    } else {
                        $arrBytes = Read-ExactGitBlobData -ErrorAction Stop -RepositoryRootPath $Root -BlobId $strIndexBlob `
                            -MaximumBytes $intReadLimit -DisplayName $strReadLabel `
                            -ReadFailureMessage 'Finalization staged blob is unavailable.'
                    }
                } else {
                    $arrPathComponents = $strPath.Split('/')
                    $hashtablePathArguments = @{
                        RepositoryRootPath = $Root
                        Components = $arrPathComponents
                        DisplayName = 'Finalization fixture tracked input'
                    }
                    $arrBefore = @(Get-RepositoryPathComponentObservation -ErrorAction Stop @hashtablePathArguments)
                    if ($arrBefore.Count -ne $arrPathComponents.Count) {
                        throw 'The snapshot observation before the read did not match the expected component count.'
                    }
                    $objItem = $arrBefore[-1].Item
                    $strFilePath = $arrBefore[-1].Path
                    if ($objItem -isnot [IO.FileInfo]) {
                        throw 'Finalization fixture input is not a regular file.'
                    }
                    $objUnixModeProperty = $objItem.PSObject.Properties['UnixMode']
                    $strUnixMode = if ($null -eq $objUnixModeProperty) {
                        ''
                    } else {
                        [string]$objUnixModeProperty.Value
                    }
                    if (-not [string]::IsNullOrEmpty($strUnixMode) -and $strUnixMode[0] -cne '-') {
                        throw 'Finalization fixture input has a non-regular Unix file type.'
                    }
                    if ($null -ne $OwnedCopyLength) {
                        if (-not $OwnedCopyLength.ContainsKey($strPath) -or
                            $objItem.Length -ne $OwnedCopyLength[$strPath] -or
                            $objItem.Length -gt $intReadLimit) {
                            throw 'Finalization owned fixture copy path or length does not match the source.'
                        }
                        $arrBytes = [IO.File]::ReadAllBytes($strFilePath)
                        if ($arrBytes.Length -ne $OwnedCopyLength[$strPath]) {
                            throw 'Finalization owned fixture copy length changed during the read.'
                        }
                    } else {
                        $strAuthoritativeIdentity = & $scriptblockFileInquiry $strFilePath
                        # Disable managed read-ahead beyond the smaller input cap.
                        $objStream = [IO.FileStream]::new($strFilePath, [IO.FileMode]::Open,
                            [IO.FileAccess]::Read, [IO.FileShare]::Read, 1)
                        try {
                            $arrBytes = Read-BoundedStreamData -ErrorAction Stop -Stream $objStream -MaximumBytes $intReadLimit `
                                -DisplayName $strReadLabel
                        } finally {
                            $objStream.Dispose()
                        }
                        $strRecheckedAuthoritativeIdentity = & $scriptblockFileInquiry $strFilePath
                        if (-not [string]::Equals(
                                $strRecheckedAuthoritativeIdentity, $strAuthoritativeIdentity, [StringComparison]::Ordinal
                            )) {
                            throw 'Finalization fixture authoritative file identity changed during its bounded read.'
                        }
                        $arrAfter = @(Get-RepositoryPathComponentObservation -ErrorAction Stop @hashtablePathArguments)
                        if ($arrAfter.Count -ne $arrPathComponents.Count) {
                            throw 'The snapshot observation after the read did not match the expected component count.'
                        }
                        for ($intComponent = 0; $intComponent -lt $arrBefore.Count; $intComponent++) {
                            $objBefore = $arrBefore[$intComponent]
                            $objAfter = $arrAfter[$intComponent]
                            if (-not [string]::Equals($objBefore.Path, $objAfter.Path, [StringComparison]::Ordinal) -or
                                -not [string]::Equals($objBefore.Type, $objAfter.Type, [StringComparison]::Ordinal) -or
                                $objBefore.CreationTimeUtcTicks -ne $objAfter.CreationTimeUtcTicks) {
                                throw 'Finalization fixture path changed during its bounded read.'
                            }
                        }
                        $objItem = $arrAfter[-1].Item
                        $objUnixModeProperty = $objItem.PSObject.Properties['UnixMode']
                        $strRecheckedUnixMode = if ($null -eq $objUnixModeProperty) {
                            ''
                        } else {
                            [string]$objUnixModeProperty.Value
                        }
                        if (-not [string]::Equals($strRecheckedUnixMode, $strUnixMode, [StringComparison]::Ordinal)) {
                            throw 'Finalization fixture Unix type or mode changed during its bounded read.'
                        }
                    }
                }
                $longTotalBytes += $arrBytes.Length
                $arrBlobHeader = [Text.Encoding]::ASCII.GetBytes("blob $($arrBytes.Length)$([char]0)")
                $objBlobDigest = $null
                $objRawDigest = $null
                try {
                    $objBlobDigest = [Security.Cryptography.SHA1]::Create()
                    $objRawDigest = [Security.Cryptography.SHA256]::Create()
                    $strRawBlob = [BitConverter]::ToString($objBlobDigest.ComputeHash(
                            [byte[]]($arrBlobHeader + $arrBytes))).Replace('-', '').ToLowerInvariant()
                    $strRawSha256 = [BitConverter]::ToString($objRawDigest.ComputeHash($arrBytes)).Replace('-', '')
                } finally {
                    if ($null -ne $objBlobDigest) {
                        $objBlobDigest.Dispose()
                    }
                    if ($null -ne $objRawDigest) {
                        $objRawDigest.Dispose()
                    }
                }
                if ($boolUseStagedTree -and
                    -not [string]::Equals($strRawBlob, $strIndexBlob, [StringComparison]::Ordinal)) {
                    throw 'Finalization staged blob bytes did not match the exact index object ID.'
                }
                $objSnapshotByPath.Add($strPath, [pscustomobject]@{ Path = $strPath; Mode = $objEntry.Groups['mode'].Value
                        IndexBlob = $strIndexBlob; Blob = $strRawBlob; Bytes = $arrBytes
                        Sha256 = $strRawSha256 })
            }
            if ($objSnapshotByPath.psbase.Count -ne $setTrackedPathIdentity.Count) {
                throw 'The finalization fixture snapshot omitted an admitted Git path.'
            }
            return $objSnapshotByPath.psbase.Values
        }
        $scriptblockSnapshotIdentity = {
            param([object[]] $Snapshot)
            @($Snapshot | ForEach-Object -ErrorAction Stop {
                "$($_.Path)`t$($_.Mode)`t$($_.IndexBlob)`t$($_.Blob)`t$($_.Sha256)"
            }) -join "`n"
        }
        # Check intended index/tree modes after every staging/commit boundary.
        # Physical permissions are not consumed by this fixture's explicit callers.
        $scriptblockAssertModes = {
            param([string] $Revision = '')
            $arrArguments = if ([string]::IsNullOrEmpty($Revision)) {
                @('-C', $strFixtureRoot, 'ls-files', '--stage', '-z')
            } else {
                @('-C', $strFixtureRoot, 'ls-tree', '-r', '-z', $Revision)
            }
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
            $objResult = Read-BoundedProcessData -ErrorAction Stop -Process $objProcess -MaximumBytes 1048576 `
                -TimeoutMilliseconds 10000 -DisplayName 'Finalization intended modes'
            if ($objResult.ExitCode -ne 0) {
                throw 'Finalization intended-mode acquisition failed.'
            }
            $strEntries = ConvertFrom-StrictUtf8Data -ErrorAction Stop -Bytes $objResult.Bytes -DisplayName 'Finalization intended modes'
            if (-not $strEntries.EndsWith([string][char]0, [StringComparison]::Ordinal)) {
                throw 'Finalization intended modes must have terminal NUL.'
            }
            $setSeen = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
            foreach ($strEntry in $strEntries.TrimEnd([char]0).Split([char]0)) {
                $objEntry = [regex]::Match($strEntry,
                    '\A(?<mode>100644|100755) (?:blob [0-9a-f]{40}|[0-9a-f]{40} 0)\t(?<path>[^\x00]+)\z')
                if (-not $objEntry.Success -or -not $setSeen.Add($objEntry.Groups['path'].Value)) {
                    throw 'Finalization intended modes contain unsafe or unresolved entries.'
                }
                $strPath = $objEntry.Groups['path'].Value
                $strExpectedMode = if ($objExpectedModes.ContainsKey($strPath)) {
                    $objExpectedModes[$strPath]
                } else {
                    '100644'
                }
                if ($objEntry.Groups['mode'].Value -cne $strExpectedMode) {
                    throw "Finalization intended Git mode changed: $strPath."
                }
            }
            foreach ($strPath in $objExpectedModes.psbase.Keys) {
                if (-not $setSeen.Contains($strPath)) {
                    throw "Finalization installed path disappeared: $strPath."
                }
            }
        }
        $scriptblockCommit = {
            & git -C $strFixtureRoot -c core.autocrlf=false add --all
            if ($LASTEXITCODE -ne 0) {
                throw 'Finalization fixture indexing failed.'
            }
            & $scriptblockAssertModes
            & git -C $strFixtureRoot -c user.name=FinalizationFixture `
                -c user.email=finalization-fixture@example.invalid -c commit.gpgsign=false `
                -c "core.hooksPath=$strEmptyHooks" commit --quiet --no-gpg-sign --message=fixture
            if ($LASTEXITCODE -ne 0) {
                throw 'Finalization fixture commit failed.'
            }
            $strCommittedHead = ([string](& git -C $strFixtureRoot rev-parse --verify 'HEAD^{commit}')).Trim()
            if ($LASTEXITCODE -ne 0 -or $strCommittedHead -cnotmatch '^[0-9a-f]{40}$') {
                throw 'Finalization committed HEAD resolution failed.'
            }
            & $scriptblockAssertModes $strCommittedHead
            return $strCommittedHead
        }
        $scriptblockInvokeCheck = {
            param(
                [string[]] $Argument,
                [DateTimeOffset] $Clock,
                [string] $Checker,
                [bool] $RequireLocal,
                [bool] $LocalBaseProbe,
                [string] $LocalPullRequestBase,
                [byte[]] $ExpectedCheckerBytes = $arrFixtureValidatorBytes,
                [switch] $PolicyWorktree
            )
            $hashtableFixtureArguments = @{
                ProtectedRoot = $ProtectedRoot
                FixtureRoot = $strFixtureRoot
                Role = 'AuthorChecker'
                ActualPath = $Checker
                ExpectedBytes = $ExpectedCheckerBytes
                FileInquiry = $scriptblockFileInquiry
                PolicyWorktree = $PolicyWorktree
            }
            if (-not [object]::ReferenceEquals($ExpectedCheckerBytes, $arrFixtureValidatorBytes)) {
                $hashtableFixtureArguments.OriginalAuthorByteCount = $arrFixtureValidatorBytes.Length
            }
            Assert-BoundedFixtureScriptMatch @hashtableFixtureArguments -ErrorAction Stop
            # The wrapper preserves actual checker bytes, arguments, native exit and
            # exception text. It is not a literal -File launch of the documented command.
            $arrParameterTokens = @('-ProposedPolicy', '-InputRevision', '-PublishedBaselineRevision',
                '-SelfTest', '-MetadataClassificationOnly', '-FinalizeMetadataNow', '-RequireStagedInputMatch')
            $strCommandArguments = (@($Argument | ForEach-Object -ErrorAction Stop {
                        if ((Test-OrdinalStringArrayMembership -ErrorAction Stop -Value $arrParameterTokens -Candidate $_)) {
                            $_
                        } else {
                            "'" + $_.Replace("'", "''") + "'"
                        }
                    }) -join ' ')
            $strAdmittedCheckerContent = ConvertFrom-StrictUtf8Data -ErrorAction Stop -Bytes $ExpectedCheckerBytes -DisplayName 'Finalization fixture checker'
            $arrCheckerLines = @(Get-AgentInstructionFixtureClockAnchor -ErrorAction Stop -CheckerContent $strAdmittedCheckerContent)
            $objPathEncoding = [Text.UTF8Encoding]::new($false, $true)
            $strEncodedChecker = [Convert]::ToBase64String($objPathEncoding.GetBytes($Checker))
            $strCommand = 'Set-StrictMode -Version Latest' + "`n" +
                '$ErrorActionPreference = ''Stop''' + "`n"
            if ($LocalBaseProbe) {
                # Exercise a local caller without changing the parent CI environment.
                $strCommand += @'
$setLocalProbeNames = [Collections.Generic.HashSet[string]]::new(
    [string[]]@('CI', 'GITHUB_ACTIONS', 'AGENT_INSTRUCTIONS_LOCAL_PR_BASE_REVISION'),
    [StringComparer]::OrdinalIgnoreCase)
foreach ($objEntry in [Environment]::GetEnvironmentVariables('Process').GetEnumerator()) {
    if ($setLocalProbeNames.Contains($objEntry.Key)) {
        [Environment]::SetEnvironmentVariable(
            $objEntry.Key, [System.Management.Automation.Language.NullString]::Value, 'Process')
    }
}
'@ + "`n"
                if (-not [string]::IsNullOrEmpty($LocalPullRequestBase)) {
                    if ($LocalPullRequestBase -cnotmatch '\A[0-9a-f]{40}\z') {
                        throw 'The local dispatch fixture base is invalid.'
                    }
                    $strCommand += '[Environment]::SetEnvironmentVariable(' +
                        "'AGENT_INSTRUCTIONS_LOCAL_PR_BASE_REVISION', '$LocalPullRequestBase', 'Process')`n"
                }
            }
            $strCommand += 'function Write-AgentInstructionFailureDetail {' +
                ${function:Write-AgentInstructionFailureDetail}.ToString() + "};" + [char]10
            $strCommand += 'function Invoke-AgentInstructionFixtureClock {' +
                ${function:Invoke-AgentInstructionFixtureClock}.ToString() + "};`n"
            $strCommand += '$strCheckerData = ' + [char]39 + $strEncodedChecker + [char]39 + "`n"
            $strCommand += @'
$arrCheckerBytes = [Convert]::FromBase64String($strCheckerData)
if (-not [string]::Equals([Convert]::ToBase64String($arrCheckerBytes), $strCheckerData, [StringComparison]::Ordinal)) {
    throw 'The checker path encoding is not canonical.'
}
$strChecker = [Text.UTF8Encoding]::new($false, $true).GetString($arrCheckerBytes)
'@ + "`n"
            $strCommand += "try {`n    " +
                'Invoke-AgentInstructionFixtureClock -ErrorAction Stop -CheckerPath $strChecker -AnchorLines ' +
                ($arrCheckerLines -join ',') + ' -UtcNow ''' + $Clock.ToString('o') +
                ''' ' + $(if ($RequireLocal) {
                    '-RequireLocal '
                } else {
                    ''
                }) +
                "-Action {`n        " + '& $strChecker -ErrorAction Stop ' + $strCommandArguments +
                "`n    }`n} catch {`n    " +
                '[Console]::Out.WriteLine($_.Exception.Message)' + "`n" +
                '    if ($_.Exception.Data.Contains(''FixtureClockSecondaryFailure'')) {' + "`n" +
                '        [Console]::Out.WriteLine($_.Exception.Data[''FixtureClockSecondaryFailure''])' + "`n" +
                "    }`n    exit 1`n}"
            $strEncodedCommand = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($strCommand))
            $intNativeCommandUnits = $strHostPath.Length + $strEncodedCommand.Length +
                '"" -NoLogo -NoProfile -NonInteractive -EncodedCommand '.Length + 1
            if ($IsWindows -and $intNativeCommandUnits -gt 32767) {
                throw 'The finalization fixture command exceeds the Windows process limit.'
            }
            $objFixtureRun = Invoke-ValidatorFixtureProcess -ErrorAction Stop -HostPath $strHostPath -Argument @(
                '-NoLogo', '-NoProfile', '-NonInteractive', '-EncodedCommand', $strEncodedCommand)
            $strOutput = $objFixtureRun.Output
            $intExit = $objFixtureRun.ExitCode
            if ($strOutput -match 'Fixture clock control failed:|Fixture clock requires one exact') {
                throw "The private caller clock failed: $strOutput"
            }
            [pscustomobject]@{ Output = $strOutput; ExitCode = $intExit }
        }
        $scriptblockCheck = {
            param([string] $Candidate, [bool] $Now, [bool] $Later, [bool] $Accept, [string] $Expected,
                [byte[]] $ExpectedCheckerBytes = $arrFixtureValidatorBytes)
            & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strBaseline
            if ($LASTEXITCODE -ne 0) {
                throw 'Finalization policy checkout failed.'
            }
            $arrArguments = @('-InputRevision', $Candidate, '-PublishedBaselineRevision', $strBaseline)
            if ($Now) {
                $arrArguments += '-FinalizeMetadataNow'
            }
            $objClock = if ($Later) {
                $objFixtureUtcNow.AddDays(1)
            } else {
                $objFixtureUtcNow
            }
            $objResult = & $scriptblockInvokeCheck $arrArguments $objClock $strValidatorPath $false `
                -ExpectedCheckerBytes $ExpectedCheckerBytes
            if (($objResult.ExitCode -eq 0) -ne $Accept -or $objResult.Output -notmatch $Expected) {
                throw "Author finalization caller failed (Now=$Now Later=$Later Accept=$Accept exit=$($objResult.ExitCode)): $($objResult.Output)"
            }
        }
        $scriptblockInvokeProposedCheck = {
            param([string[]] $Argument)
            & $scriptblockInvokeCheck $Argument $objFixtureUtcNow $strValidatorPath $false
        }
        # A fixed synthetic clock makes omission and scope regressions visible
        # on every day. Only this private probe file contains synthetic code;
        # the real installed checker remains byte-for-byte source-qualified.
        $strClockProbeContent = @'
# .SYNOPSIS
# Reports the fixture's current UTC date and optional transition date.
#
# .DESCRIPTION
# Reads UTC at invocation. The parent test can set a debugger action at the
# two clock anchors to prove how the script handles a fixed invocation date.
#
# .PARAMETER Difference
# Use 1 to produce a transition date. Other values leave that date empty.
#
# .EXAMPLE
# $objClock = & $strClockProbePath -Difference 1
#
# # The object contains identical Captured and Local date strings.
#
# .EXAMPLE
# $objClock = & $strClockProbePath -Difference 0
#
# # Captured reports the invocation date and Local is an empty string.
#
# .INPUTS
# None. No pipeline input.
#
# .OUTPUTS
# [pscustomobject] Captured and Local contain the UTC calendar date or the
# documented empty Local string.
#
# .NOTES
# Positional parameters are disabled. Use Difference by name when needed.
# Version: 1.0.20261230.0
[CmdletBinding(PositionalBinding = $false)]
[OutputType([pscustomobject])]
param([Parameter()][int] $Difference = 1)
Set-StrictMode -Version Latest
$script:objValidationUtcNow = [DateTimeOffset]::UtcNow
$script:strMaximumMetadataUtcDate = $script:objValidationUtcNow.ToString(
    'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
$script:objMaximumCommitUtcTimestamp = $script:objValidationUtcNow.AddMinutes(5)
function Read-FixtureClock {
    # .SYNOPSIS
    # Reads the captured fixture clock and conditional local date.
    #
    # .DESCRIPTION
    # Returns the captured date with or without a local transition date.
    #
    # .PARAMETER Transition
    # True to return the captured date as the local transition date.
    #
    # .EXAMPLE
    # Read-FixtureClock -Transition $true
    #
    # # Returns one object with the same value in Captured and Local.
    #
    # .EXAMPLE
    # Read-FixtureClock -Transition $false
    #
    # # Returns one object with the captured date and an empty Local value.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [pscustomobject] The captured date and the conditional local date.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; use the named parameter.
    # Version: 1.0.20261230.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)][bool] $Transition)
    $boolTransition = $Transition
    $strExpectedUtcDate = if ($boolTransition) {
        $script:strMaximumMetadataUtcDate
    } else {
        ''
    }
    [pscustomobject]@{ Captured = $script:strMaximumMetadataUtcDate; Local = $strExpectedUtcDate }
}
Read-FixtureClock -Transition ($Difference -eq 1)
'@ + "`n"
        $arrInitialBreakpoints = @(Get-PSBreakpoint -ErrorAction Stop |
                Select-Object -ErrorAction Stop -ExpandProperty Id)
        $arrInitialClockState = @(Get-Variable -ErrorAction Stop -Name 'hashtableFixtureClock*' -Scope Global |
                Select-Object -ErrorAction Stop -ExpandProperty Name)
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strEmptyHooks -Path $strClockProbePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strClockProbeContent))
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strEmptyHooks -Path $strClockDecoyPath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strClockProbeContent))
        foreach ($intDifference in @(0, 1)) {
            $arrClockProbeLines = @(Get-AgentInstructionFixtureClockAnchor -ErrorAction Stop -CheckerContent $strClockProbeContent)
            $objClockProbe = Invoke-AgentInstructionFixtureClock -ErrorAction Stop -CheckerPath $strClockProbePath -AnchorLines $arrClockProbeLines `
                -UtcNow ([DateTimeOffset]::Parse('2000-01-02T23:59:59Z')) -RequireLocal -Action {
                $arrClockBreakpoints = @(Get-PSBreakpoint -ErrorAction Stop | Where-Object -ErrorAction Stop {
                    $_.Id -notin $arrInitialBreakpoints
                })
                if ($arrClockBreakpoints.Count -ne 2 -or
                    @($arrClockBreakpoints | Where-Object -ErrorAction Stop {
                        -not [string]::Equals($_.Script, $strClockProbePath, [StringComparison]::Ordinal)
                    }).Count -ne 0) {
                    throw 'The fixture clock registered breakpoints outside the exact probe path.'
                }
                & $strClockProbePath -ErrorAction Stop -Difference $intDifference
            }
            $strExpectedLocal = if ($intDifference -eq 1) {
                '2000-01-02'
            } else {
                ''
            }
            if (-not [string]::Equals($objClockProbe.Captured, '2000-01-02', [StringComparison]::Ordinal) -or
                -not [string]::Equals($objClockProbe.Local, $strExpectedLocal, [StringComparison]::Ordinal)) {
                throw 'The fixture clock lost its initialization, local scope or unchanged-path branch.'
            }
        }
        foreach ($objClockCase in @(
                @{ Content = $strClockProbeContent.Replace('$script:objValidationUtcNow =', '$script:objOtherNow ='); Action = {
                    & $strClockProbePath -ErrorAction Stop
                }; Expected = 'requires one exact' },
                @{ Content = $strClockProbeContent + "`n" + $strClockProbeContent; Action = {
                    & $strClockProbePath -ErrorAction Stop
                }; Expected = 'requires one exact' },
                @{ Content = $strClockProbeContent; Action = { }; Expected = 'Initialization clock did not fire' },
                @{ Content = $strClockProbeContent; Action = {
                    throw 'Expected primary fixture error.'
                }; Expected = 'Expected primary fixture error.'; ExactDiagnostic = $true }
            )) {
            Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strEmptyHooks -Path $strClockProbePath `
                -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($objClockCase.Content)) -ReplaceExisting
            $objExpectedClockFailure = $null
            try {
                $arrClockCaseLines = @(Get-AgentInstructionFixtureClockAnchor -ErrorAction Stop -CheckerContent $objClockCase.Content)
                Invoke-AgentInstructionFixtureClock -ErrorAction Stop -CheckerPath $strClockProbePath -AnchorLines $arrClockCaseLines `
                    -UtcNow ([DateTimeOffset]::Parse('2000-01-02T23:59:59Z')) -Action $objClockCase.Action
            } catch {
                $objExpectedClockFailure = $_
            }
            $boolClockFailureMatches = if ($null -eq $objExpectedClockFailure) {
                $false
            } elseif ($objClockCase.ContainsKey('ExactDiagnostic')) {
                [string]::Equals(
                    $objExpectedClockFailure.Exception.Message, $objClockCase.Expected,
                    [StringComparison]::Ordinal)
            } else {
                $objExpectedClockFailure.Exception.Message -match $objClockCase.Expected
            }
            if (-not $boolClockFailureMatches) {
                throw 'A missing/duplicate/inactive clock anchor or primary-error regression escaped its control.'
            }
        }
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strEmptyHooks -Path $strClockProbePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strClockProbeContent)) -ReplaceExisting
        $arrCombinedClockAnchors = @(Get-AgentInstructionFixtureClockAnchor -ErrorAction Stop -CheckerContent $strClockProbeContent)
        $objTypedClockFailure = [InvalidOperationException]::new('Expected typed primary clock failure.')
        $objCombinedClockFailure = $null
        try {
            Invoke-AgentInstructionFixtureClock -ErrorAction Stop -CheckerPath $strClockProbePath -AnchorLines $arrCombinedClockAnchors `
                -UtcNow ([DateTimeOffset]::Parse('2000-01-02T23:59:59Z')) -RequireLocal -Action {
                throw $objTypedClockFailure
            }
        } catch {
            $objCombinedClockFailure = $_
        }
        if ($null -eq $objCombinedClockFailure -or
            -not [object]::ReferenceEquals($objCombinedClockFailure.Exception, $objTypedClockFailure) -or
            -not $objTypedClockFailure.Data.Contains('FixtureClockSecondaryFailure') -or
            -not ([string]$objTypedClockFailure.Data['FixtureClockSecondaryFailure']).Contains(
                'Local clock did not fire with a successful readback.', [StringComparison]::Ordinal)) {
            throw 'The clock did not preserve its typed primary failure with secondary evidence.'
        }
        $objUninstrumentedProbe = & $strClockProbePath -ErrorAction Stop
        $setInitialClockNames = [Collections.Generic.HashSet[string]]::new(
            [string[]]$arrInitialClockState, [StringComparer]::Ordinal)
        $arrCurrentClockNames = @(Get-Variable -ErrorAction Stop -Name 'hashtableFixtureClock*' -Scope Global |
                Select-Object -ErrorAction Stop -ExpandProperty Name)
        if ([string]::Equals($objUninstrumentedProbe.Captured, '2000-01-02', [StringComparison]::Ordinal) -or
            [string]::Equals($objUninstrumentedProbe.Local, '2000-01-02', [StringComparison]::Ordinal) -or
            @(Compare-Object -ErrorAction Stop -ReferenceObject (@('sentinel') + $arrInitialBreakpoints) `
                -DifferenceObject (@('sentinel') + @(Get-PSBreakpoint -ErrorAction Stop |
                        Select-Object -ErrorAction Stop -ExpandProperty Id))).Count -ne 0 -or
            -not $setInitialClockNames.SetEquals([string[]]$arrCurrentClockNames)) {
            throw 'The fixture clock leaked into an ordinary invocation or failed scoped cleanup.'
        }

        # Exercise the actual bounded inquiry before the longer installed-policy
        # scenarios. Controlled programs replace only the native response producer.
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strEmptyHooks -Path $strInquiryControlPath `
            -Bytes ([byte[]]@(0, 255, 1, 0))
        [void](& $scriptblockFileInquiry $strInquiryControlPath)
        $strSavedInquiryProgram = $strFixtureInquiryProgram
        try {
            foreach ($objInquiryCase in @(
                    @{ Program = 'process.stdout.write("regular|1|2|3|4|5");'; Expected = 'malformed identity record' },
                    @{ Program = 'process.stdout.write("regular|1|2|3|4|5|6|7");'; Expected = 'malformed identity record' },
                    @{ Program = 'process.stdout.write("regular|-1|2|3|4|5|6");'; Expected = 'malformed identity record' },
                    @{ Program = 'process.stdout.write("regular|1|2|3|4|1e3|6");'; Expected = 'malformed identity record' },
                    @{ Program = 'process.stdout.write("nonregular");'; Expected = 'authoritatively nonregular' },
                    @{ Program = 'process.exit(42);'; Expected = 'authoritative file inquiry failed' },
                    @{ Program = 'process.stdout.write("x".repeat(4097));'; Expected = 'must not exceed|exceeded|output bound' },
                    @{ Program = 'setInterval(() => {}, 1000);'; Expected = 'timeout|timed out|deadline' }
                )) {
                $strFixtureInquiryProgram = $objInquiryCase.Program
                $boolRejected = $false
                try {
                    [void](& $scriptblockFileInquiry $strInquiryControlPath)
                } catch {
                    if ($_.Exception.Message -notmatch $objInquiryCase.Expected) {
                        throw
                    }
                    $boolRejected = $true
                }
                if (-not $boolRejected) {
                    throw 'A malformed or failed authoritative inquiry was accepted.'
                }
            }
        } finally {
            $strFixtureInquiryProgram = $strSavedInquiryProgram
        }
        [IO.File]::Delete($strInquiryControlPath)
        Write-Verbose 'Finalization authoritative inquiry shape/native-exit/bound/timeout/identity controls passed.'
        & git -c "init.templateDir=$strEmptyHooks" clone --quiet --shared --no-hardlinks --no-checkout -- $RepositoryRootPath $strFixtureRoot
        if ($LASTEXITCODE -ne 0) {
            throw 'Finalization fixture acquisition failed.'
        }
        & git -C $strFixtureRoot config --local core.fileMode false
        if ($LASTEXITCODE -ne 0) {
            throw 'Finalization private file-mode configuration failed.'
        }
        $strPrivateFileMode = ([string](& git -C $strFixtureRoot config --local --bool --get core.fileMode)).Trim()
        if ($LASTEXITCODE -ne 0 -or $strPrivateFileMode -cne 'false') {
            throw 'Finalization private file-mode configuration readback failed.'
        }
        $strSourceHead = if ([string]::IsNullOrEmpty($SourceCheckoutRevision)) {
            Resolve-GitCommitRevision -ErrorAction Stop -RepositoryRootPath $RepositoryRootPath -Revision 'HEAD'
        } else {
            $SourceCheckoutRevision
        }
        if ($null -ne $StagedCandidateEntry) {
            $strAuthorAttributesPath = & $scriptblockGetCanonicalFixtureAttributesPath -OwnedRoot $strFixtureRoot
            & $scriptblockUseCanonicalFixtureBytes -OwnedRoot $strFixtureRoot -AttributesPath $strAuthorAttributesPath
        }
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strSourceHead
        if ($LASTEXITCODE -ne 0) {
            throw 'Finalization fixture source checkout failed.'
        }
        $scriptblockSavedFileInquiry = $scriptblockFileInquiry
        $script:boolFixtureInquiryChanged = $false
        try {
            $scriptblockFileInquiry = {
                param([string] $Path)
                if (-not [IO.Path]::IsPathRooted($Path)) {
                    throw 'Controlled identity inquiry requires an absolute path.'
                }
                if ($script:boolFixtureInquiryChanged) {
                    return 'regular|1|2|3|4|5|7'
                }
                $script:boolFixtureInquiryChanged = $true
                return 'regular|1|2|3|4|5|6'
            }
            $boolRejected = $false
            try {
                $null = & $scriptblockSnapshot -Root $strFixtureRoot
            } catch {
                if ($_.Exception.Message -notmatch 'authoritative file identity changed') {
                    throw
                }
                $boolRejected = $true
            }
            if (-not $boolRejected) {
                throw 'An authoritative before/after identity change was accepted.'
            }
        } finally {
            $scriptblockFileInquiry = $scriptblockSavedFileInquiry
            Remove-Variable -Name boolFixtureInquiryChanged -Scope Script -ErrorAction SilentlyContinue
        }
        $strUnsafeSnapshotBlobOutput = & git -C $strFixtureRoot rev-parse --verify 'HEAD:STYLE_GUIDE.md'
        if ($LASTEXITCODE -ne 0) {
            throw 'Finalization unsafe-path fixture blob lookup failed.'
        }
        $strUnsafeSnapshotBlob = ([string]$strUnsafeSnapshotBlobOutput).Trim()
        if ($strUnsafeSnapshotBlob -cnotmatch '^[0-9a-f]{40}$') {
            throw 'Finalization unsafe-path fixture blob is invalid.'
        }
        $strTrailingLineFeedPath = "docs/report.txt`n"
        $strTrailingLineFeedEntry =
            "100644 $strUnsafeSnapshotBlob 0`t$strTrailingLineFeedPath"
        $objTrailingLineFeedMatch = [regex]::Match(
            $strTrailingLineFeedEntry, $strSnapshotIndexEntryPattern)
        if (-not $objTrailingLineFeedMatch.Success -or
            -not [string]::Equals(
                $objTrailingLineFeedMatch.Groups['path'].Value,
                $strTrailingLineFeedPath,
                [StringComparison]::Ordinal
            )) {
            throw 'Finalization Git path parser changed the original trailing line feed.'
        }
        $strEscapedTrailingLineFeedPath = ConvertTo-Json -ErrorAction Stop `
            -InputObject $strTrailingLineFeedPath -Compress
        $boolTrailingLineFeedRejected = $false
        try {
            Assert-WindowsSafeRepositoryRelativePath -ErrorAction Stop `
                -RepositoryRelativePath $objTrailingLineFeedMatch.Groups['path'].Value
        } catch {
            if (-not $_.Exception.Message.Contains(
                    $strEscapedTrailingLineFeedPath, [StringComparison]::Ordinal) -or
                -not $_.Exception.Message.Contains('is unsafe', [StringComparison]::Ordinal)) {
                throw
            }
            $boolTrailingLineFeedRejected = $true
        }
        if (-not $boolTrailingLineFeedRejected) {
            throw 'Finalization Git path validation accepted an original trailing line feed.'
        }
        $strUnsafeSnapshotPath = 'docs/NUL .txt'
        $arrUnsafeSnapshotIndexArguments = @('-C', $strFixtureRoot)
        if ($IsWindows) {
            $arrUnsafeSnapshotIndexArguments += @('-c', 'core.protectNTFS=false')
        }
        $arrUnsafeSnapshotIndexArguments += @(
            'update-index',
            '--add',
            '--cacheinfo',
            "100644,$strUnsafeSnapshotBlob,$strUnsafeSnapshotPath"
        )
        & git @arrUnsafeSnapshotIndexArguments
        if ($LASTEXITCODE -ne 0) {
            throw 'Finalization unsafe-path fixture index setup failed.'
        }
        $boolUnsafeSnapshotPathRejected = $false
        $strEscapedUnsafeSnapshotPath = ConvertTo-Json -ErrorAction Stop `
            -InputObject $strUnsafeSnapshotPath -Compress
        try {
            $null = & $scriptblockSnapshot $strFixtureRoot
        } catch {
            if (-not $_.Exception.Message.Contains(
                    $strEscapedUnsafeSnapshotPath, [StringComparison]::Ordinal) -or
                -not $_.Exception.Message.Contains('is unsafe', [StringComparison]::Ordinal)) {
                throw
            }
            $boolUnsafeSnapshotPathRejected = $true
        }
        if (-not $boolUnsafeSnapshotPathRejected) {
            throw 'Finalization snapshot accepted an unsafe original Git path.'
        }
        & git -C $strFixtureRoot read-tree --reset $strSourceHead
        if ($LASTEXITCODE -ne 0) {
            throw 'Finalization unsafe-path fixture index cleanup failed.'
        }
        $hashtableSnapshotControl = @{
            HooksRoot = $strEmptyHooks
            Snapshot = $scriptblockSnapshot
            SnapshotIdentity = $scriptblockSnapshotIdentity
            GetAttributesPath = $scriptblockGetCanonicalFixtureAttributesPath
            SetCanonicalBytes = $scriptblockUseCanonicalFixtureBytes
            WritePayload = $scriptblockWriteFixturePayload
            PrepareLayout = $scriptblockPrepareAuthorFixtureLayout
            InstallStagedIndex = $scriptblockInstallStagedFixtureIndex
            InstallOrdinaryIndex = $scriptblockInstallOrdinaryFixtureIndex
        }
        Assert-AuthorFixtureSnapshotContract -ErrorAction Stop @hashtableSnapshotControl
        $arrAdmittedStagedSourcePath = $null
        if ($null -ne $StagedCandidateEntry) {
            $arrAdmittedStagedSourcePath = [string[]]@($StagedCandidateEntry.psbase.Keys)
        }
        $hashtableSourceSnapshot = @{
            Root = $RepositoryRootPath
            AdmittedStagedPath = $arrAdmittedStagedSourcePath
        }
        $arrSourceSnapshot = @(& $scriptblockSnapshot @hashtableSourceSnapshot)
        if ($arrSourceSnapshot.Count -eq 0) {
            throw 'Finalization requires a nonempty source snapshot.'
        }
        $arrMainRoles = @($arrSourceSnapshot | Where-Object -ErrorAction Stop {
                [string]::Equals($_.Path, '.github/workflows/Test-AgentInstructions.ps1', [StringComparison]::Ordinal)
            })
        $arrSelfTestRoles = @($arrSourceSnapshot | Where-Object -ErrorAction Stop {
                [string]::Equals($_.Path, '.github/workflows/Test-AgentInstructions.SelfTest.ps1', [StringComparison]::Ordinal)
            })
        if ($arrMainRoles.Count -ne 1 -or $arrSelfTestRoles.Count -ne 1 -or
            -not [string]::Equals($arrMainRoles[0].Mode, '100644', [StringComparison]::Ordinal) -or
            -not [string]::Equals($arrSelfTestRoles[0].Mode, '100644', [StringComparison]::Ordinal)) {
            throw 'The source snapshot must contain both exact regular validator roles.'
        }
        if ($null -ne $StagedCandidateEntry) {
            if ($null -eq $StagedValidatorDigest -or $StagedValidatorDigest.Count -ne 2) {
                throw 'Both parent-admitted staged validator identities are required.'
            }
            foreach ($objValidatorRole in @($arrMainRoles[0], $arrSelfTestRoles[0])) {
                if (-not $StagedValidatorDigest.ContainsKey($objValidatorRole.Path) -or
                    -not [string]::Equals($StagedValidatorDigest[$objValidatorRole.Path],
                        $objValidatorRole.Sha256.ToLowerInvariant(), [StringComparison]::Ordinal)) {
                    throw 'A staged validator role changed after parent admission.'
                }
            }
        }
        $arrFixtureValidatorBytes = $arrMainRoles[0].Bytes
        $strValidatorContent = ConvertFrom-StrictUtf8Data -ErrorAction Stop -Bytes $arrFixtureValidatorBytes -DisplayName 'Finalization fixture validator'
        $objFixtureScriptEncoding = [Text.UTF8Encoding]::new($false, $true)
        $scriptblockEncodeCheckerVariant = {
            param([string] $Content)
            $intVariantByteCount = $objFixtureScriptEncoding.GetByteCount($Content)
            if ($intVariantByteCount -lt 1 -or $intVariantByteCount -gt ($arrFixtureValidatorBytes.Length + 256) -or
                $intVariantByteCount -gt 1048832) {
                throw 'The generated fixture checker exceeds its admitted size or is empty.'
            }
            return ,$objFixtureScriptEncoding.GetBytes($Content)
        }
        Assert-AgentFinalizationDateMutationSelfTest -ErrorAction Stop
        $strRequireDateMutant = Get-AgentFinalizationDateMutant -ErrorAction Stop -Content $strValidatorContent -Replacement '$false'
        $strInitialCoverageMutant = Get-AgentFinalizationDateMutant -ErrorAction Stop -Content $strValidatorContent -Replacement '($objDocumentContext.RequireFinalizationDate -or $objDocumentContext.IsInitialMetadataCoverage)'
        $null = & $OnAdmittedValidatorScripts $ProtectedRoot $arrMainRoles[0].Bytes `
            $arrSelfTestRoles[0].Bytes $scriptblockFileInquiry
        $strSourceIdentity = & $scriptblockSnapshotIdentity $arrSourceSnapshot
        $objExpectedModes = [Collections.Generic.Dictionary[string, string]]::new([StringComparer]::Ordinal)
        foreach ($objSourceInput in $arrSourceSnapshot) {
            $objExpectedModes.Add($objSourceInput.Path, $objSourceInput.Mode)
        }
        if ($null -eq $StagedCandidateEntry) {
            $arrCloneTrackedPath = @(Read-GitTrackedPath -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -MaximumBytes 1048576)
            if ($arrCloneTrackedPath.Count -eq 0 -or $arrCloneTrackedPath.Count -gt 4096) {
                throw 'Finalization clone input count is outside its admitted range.'
            }
        }
        & $scriptblockPrepareAuthorFixtureLayout -OwnedRoot $strFixtureRoot -Snapshot $arrSourceSnapshot
        $objInstalledLength = [Collections.Generic.Dictionary[string, int]]::new([StringComparer]::Ordinal)
        foreach ($objSourceInput in $arrSourceSnapshot) {
            & $scriptblockWriteFixturePayload -OwnedRoot $strFixtureRoot -Entry $objSourceInput
            $objInstalledLength.Add($objSourceInput.Path, $objSourceInput.Bytes.Length)
        }
        if ($null -ne $StagedCandidateEntry) {
            & $scriptblockInstallStagedFixtureIndex -OwnedRoot $strFixtureRoot -Snapshot $arrSourceSnapshot
        } else {
            & $scriptblockInstallOrdinaryFixtureIndex -OwnedRoot $strFixtureRoot -Snapshot $arrSourceSnapshot
            foreach ($objSourceInput in $arrSourceSnapshot) {
                $strModeArgument = if ($objSourceInput.Mode -ceq '100755') {
                    '--chmod=+x'
                } else {
                    '--chmod=-x'
                }
                & git -C $strFixtureRoot update-index $strModeArgument -- $objSourceInput.Path
                if ($LASTEXITCODE -ne 0) {
                    throw 'Finalization installed snapshot mode indexing failed.'
                }
            }
        }
        $arrInstalledSnapshot = @(& $scriptblockSnapshot -Root $strFixtureRoot `
            -OwnedCopyLength $objInstalledLength)
        $strExpectedInstalledIdentity = if ($null -ne $StagedCandidateEntry) {
            $strSourceIdentity
        } else {
            # Supply the admitted source bytes so the clean-filter check cannot reopen the installed file.
            $arrExpectedInstalledIdentityRecords = @(
                foreach ($objSourceInput in $arrSourceSnapshot) {
                    $objGitHashStart = [Diagnostics.ProcessStartInfo]::new('git')
                    $objGitHashStart.UseShellExecute = $false
                    $objGitHashStart.CreateNoWindow = $true
                    $objGitHashStart.RedirectStandardInput = $true
                    $objGitHashStart.RedirectStandardOutput = $true
                    $objGitHashStart.RedirectStandardError = $true
                    $objGitHashStart.StandardInputEncoding = [Text.UTF8Encoding]::new($false)
                    $objGitHashStart.Environment['GIT_NO_REPLACE_OBJECTS'] = '1'
                    foreach ($strArgument in @(
                            '-C', $strFixtureRoot, '-c', 'core.autocrlf=false',
                            'hash-object', '--stdin', "--path=$($objSourceInput.Path)"
                        )) {
                        $objGitHashStart.ArgumentList.Add($strArgument)
                    }
                    $objGitHashResult = Invoke-BoundedParserAttempt -ErrorAction Stop -StartInfo $objGitHashStart `
                        -InputBytes $objSourceInput.Bytes -MaximumOutputBytes 42 -TimeoutMilliseconds 10000
                    if ($null -ne $objGitHashResult.Failure -or $null -ne $objGitHashResult.InputFailure -or
                        $null -ne $objGitHashResult.CleanupFailure -or $objGitHashResult.ExitCode -ne 0 -or
                        $objGitHashResult.Output -cnotmatch '\A[0-9a-f]{40}\r?\n\z') {
                        throw "Finalization expected Git blob calculation failed: $($objSourceInput.Path)"
                    }
                    $strExpectedIndexBlob = $objGitHashResult.Output.TrimEnd([char]13, [char]10)
                    @(
                        $objSourceInput.Path
                        $objSourceInput.Mode
                        $strExpectedIndexBlob
                        $objSourceInput.Blob
                        $objSourceInput.Sha256
                    ) -join "`t"
                }
            )
            $arrExpectedInstalledIdentityRecords -join "`n"
        }
        if (-not [string]::Equals((& $scriptblockSnapshotIdentity $arrInstalledSnapshot),
                $strExpectedInstalledIdentity, [StringComparison]::Ordinal)) {
            throw 'Finalization installed snapshot path/blob/mode/raw comparison failed.'
        }
        $arrRecheckedSourceSnapshot = @(& $scriptblockSnapshot @hashtableSourceSnapshot)
        if (-not [string]::Equals((& $scriptblockSnapshotIdentity $arrRecheckedSourceSnapshot),
                $strSourceIdentity, [StringComparison]::Ordinal)) {
            throw 'Finalization fixture source changed during materialization.'
        }
        $strRecheckedHead = Resolve-GitCommitRevision -ErrorAction Stop -RepositoryRootPath $RepositoryRootPath -Revision 'HEAD'
        if (-not [string]::Equals($strRecheckedHead, $strSourceHead, [StringComparison]::Ordinal)) {
            throw 'Finalization fixture source HEAD changed.'
        }
        Write-Verbose "Finalization verified the installed snapshot for $($arrSourceSnapshot.Count) tracked paths."
        $strGuidePath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, 'STYLE_GUIDE.md'))
        $strGuide = [IO.File]::ReadAllText($strGuidePath)
        $arrGuideVersions = @([regex]::Matches($strGuide, '(?m)^\*\*Version:\*\* (?<prefix>\d+\.\d+\.)(?<date>\d{8})\.\d+$'))
        $arrGuideDates = @([regex]::Matches($strGuide, '(?m)^- \*\*Last Updated:\*\* \d{4}-\d{2}-\d{2}$'))
        if ($arrGuideVersions.Count -ne 1 -or $arrGuideDates.Count -ne 1) {
            throw 'Finalization installed guide requires exactly one supported Version and Last Updated field.'
        }
        $strGuide = [regex]::Replace($strGuide,
            '(?m)^(?<prefix>\*\*Version:\*\* \d+\.\d+\.)\d{8}\.\d+$',
            '${prefix}' + $strBaselineDate.Replace('-', '') + '.0')
        $strGuide = [regex]::Replace($strGuide,
            '(?m)^- \*\*Last Updated:\*\* \d{4}-\d{2}-\d{2}$', '- **Last Updated:** ' + $strBaselineDate)
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strGuidePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strGuide)) -ReplaceExisting
        & git -C $strFixtureRoot -c core.autocrlf=false add --all
        if ($LASTEXITCODE -ne 0) {
            throw 'Finalization normalized setup indexing failed.'
        }
        & $scriptblockAssertModes
        $strInstalledTree = ([string](& git -C $strFixtureRoot write-tree)).Trim()
        if ($LASTEXITCODE -ne 0) {
            throw 'Finalization installed tree resolution failed.'
        }
        $strSourceTree = ([string](& git -C $strFixtureRoot rev-parse --verify 'HEAD^{tree}')).Trim()
        if ($LASTEXITCODE -ne 0) {
            throw 'Finalization source tree resolution failed.'
        }
        if ([string]::Equals($strInstalledTree, $strSourceTree, [StringComparison]::Ordinal)) {
            $strBaseline = $strSourceHead
            Write-Verbose 'Finalization used the verified source commit as the installed baseline.'
        } else {
            $strBaseline = & $scriptblockCommit
            Write-Verbose 'Finalization committed the verified installed baseline.'
        }
        & $scriptblockAssertModes $strBaseline
        Write-Verbose "Finalization intended Git modes verified after normalization/B and every candidate commit; private core.fileMode=$strPrivateFileMode"
        Copy-AuthorFixtureParserPackage -ErrorAction Stop -RepositoryRootPath $RepositoryRootPath `
            -DestinationRootPath $strFixtureRoot -PackageName $arrNodePackages
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strRunbookPath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strMetadataDocument.Replace('DATE', $strCurrentDate)))
        $strCurrentCandidate = & $scriptblockCommit
        & $scriptblockCheck $strCurrentCandidate $true $false $true "Author finalization UTC date checked: $strCurrentDate; B=$strBaseline H=$strCurrentCandidate"
        & $scriptblockCheck $strCurrentCandidate $false $true $true 'Finalization date not verified by this invocation'
        # Execute the contributor guide's accepted-base worktree caller, using
        # installed fixture B and exact locally committed H. This is fixture
        # evidence; native pre-install B cannot execute this new mode.
        if (Test-Path -LiteralPath $strPolicyPath -ErrorAction Stop) {
            throw 'The documented policy worktree destination already exists.'
        }
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" worktree add --quiet --detach $strPolicyPath $strBaseline
        if ($LASTEXITCODE -ne 0) {
            throw 'Documented policy worktree creation failed.'
        }
        Assert-OwnedGitFixtureOutputWriteability -ErrorAction Stop -Path $strPolicyChecker
        Copy-AuthorFixtureParserPackage -ErrorAction Stop -RepositoryRootPath $RepositoryRootPath `
            -DestinationRootPath $strPolicyPath -PackageName $arrNodePackages
        Push-Location -LiteralPath $strPolicyPath -ErrorAction Stop
        $objPolicyWorktreeFailure = $null
        try {
            Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strPolicyPath -Path $strPolicyChecker `
                -Bytes $arrFixtureValidatorBytes -ReplaceExisting
            $objDocumentedResult = & $scriptblockInvokeCheck @('-InputRevision', $strCurrentCandidate,
                '-PublishedBaselineRevision', $strBaseline, '-FinalizeMetadataNow') $objFixtureUtcNow $strPolicyChecker $false -PolicyWorktree
            if ($objDocumentedResult.ExitCode -ne 0 -or $objDocumentedResult.Output -notmatch "B=$strBaseline H=$strCurrentCandidate") {
                throw "Documented accepted-worktree finalization caller failed: $($objDocumentedResult.Output)"
            }
        } catch {
            $objPolicyWorktreeFailure = $_
            throw
        } finally {
            try {
                Pop-Location -ErrorAction Stop
            } catch {
                if ($null -eq $objPolicyWorktreeFailure) {
                    throw
                }
                Write-AgentInstructionFailureDetail -Failure $objPolicyWorktreeFailure.Exception -Name 'FixtureLocationRestoreFailure' `
                    -Value $_.Exception
            }
        }
        # Ignore the fixture-only nested policy checkout in subsequent commits.
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" worktree remove --force $strPolicyPath
        if ($LASTEXITCODE -ne 0) {
            throw 'Documented fixture worktree cleanup failed.'
        }
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strRunbookPath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strMetadataDocument.Replace('DATE', $strPriorDate)))
        $strEarlierCandidate = & $scriptblockCommit
        & $scriptblockCheck $strEarlierCandidate $true $false $false 'Last Updated must|must use'
        & $scriptblockCheck $strEarlierCandidate $false $true $true 'Finalization date not verified by this invocation'
        foreach ($strInvalidDate in @($strFutureDate, '2026-99-99')) {
            Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strRunbookPath `
                -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strMetadataDocument.Replace('DATE', $strInvalidDate)))
            $strInvalidCandidate = & $scriptblockCommit
            & $scriptblockCheck $strInvalidCandidate $true $false $false 'later than trusted UTC|valid|calendar'
        }
        # Optional coverage uses an explicit private installed-policy baseline.
        # This setup is independent of whether future source docs opt in.
        $strBeforeOptionalBaseline = $strBaseline
        $strOptionalReadmePath = [IO.Path]::Combine($strFixtureRoot, 'README.md')
        $strOptionalCatalogPath = [IO.Path]::Combine($strFixtureRoot, '.github', 'copilot-instructions.md')
        $strNoHeaderFixture = "# Reader fixture`n`nNo optional metadata header.`n"
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strOptionalReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strNoHeaderFixture)) -ReplaceExisting
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strOptionalCatalogPath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strNoHeaderFixture)) -ReplaceExisting
        & git -C $strFixtureRoot -c core.autocrlf=false add --all
        if ($LASTEXITCODE -ne 0) {
            throw 'Optional metadata baseline indexing failed.'
        }
        $arrOptionalDiffArguments = @('-C', $strFixtureRoot, 'diff', '--cached', '--quiet')
        $objOptionalDiffStart = [Diagnostics.ProcessStartInfo]::new('git')
        $objOptionalDiffStart.UseShellExecute = $false
        $objOptionalDiffStart.CreateNoWindow = $true
        $objOptionalDiffStart.RedirectStandardOutput = $true
        $objOptionalDiffStart.RedirectStandardError = $true
        foreach ($strGitArgument in $arrOptionalDiffArguments) {
            $objOptionalDiffStart.ArgumentList.Add($strGitArgument)
        }
        $objOptionalDiffProcess = [Diagnostics.Process]::new()
        $objOptionalDiffProcess.StartInfo = $objOptionalDiffStart
        $objOptionalBaselineDiff = Read-BoundedProcessData -ErrorAction Stop -Process $objOptionalDiffProcess -MaximumBytes 1 `
            -TimeoutMilliseconds 10000 -DisplayName 'Git optional metadata baseline comparison'
        $intOptionalBaselineDifference = $objOptionalBaselineDiff.ExitCode
        if ($intOptionalBaselineDifference -eq 1) {
            $strBaseline = & $scriptblockCommit
        } elseif ($intOptionalBaselineDifference -ne 0) {
            throw 'Optional metadata baseline comparison failed.'
        }
        foreach ($strOptionalPath in @($strOptionalReadmePath, $strOptionalCatalogPath)) {
            Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strOptionalPath `
                -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strMetadataDocument.Replace('DATE', $strPriorDate))) -ReplaceExisting
            $strOptionalStaleCandidate = & $scriptblockCommit
            & $scriptblockCheck $strOptionalStaleCandidate $true $false $false 'Last Updated must'
            & $scriptblockCheck $strOptionalStaleCandidate $false $true $true 'Finalization date not verified by this invocation'
            Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strOptionalPath `
                -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strMetadataDocument.Replace('DATE', $strCurrentDate).Replace('Status:** Active', 'Status:** Broken'))) -ReplaceExisting
            $strOptionalMalformedCandidate = & $scriptblockCommit
            & $scriptblockCheck $strOptionalMalformedCandidate $false $false $false 'exact top-level Status'
        }
        $strOptionalVersionedDocument = $strMetadataDocument.Replace('DATE', $strCurrentDate).Replace(
            "# Finalization fixture`n", "# Finalization fixture`n`n**Version:** 1.0.$($strCurrentDate.Replace('-', '')).0`n")
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strOptionalReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strOptionalVersionedDocument)) -ReplaceExisting
        $strOptionalVersionCandidate = & $scriptblockCommit
        & $scriptblockCheck $strOptionalVersionCandidate $true $false $true 'Author finalization UTC date checked'
        # A present empty optional baseline is distinct from a headerless one.
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strOptionalReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes('')) -ReplaceExisting
        $strHeaderlessBaseline = $strBaseline
        $strBaseline = & $scriptblockCommit
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strOptionalReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strMetadataDocument.Replace('DATE', $strCurrentDate))) -ReplaceExisting
        $strOptionalEmptyParentCandidate = & $scriptblockCommit
        & $scriptblockCheck $strOptionalEmptyParentCandidate $false $false $false (
            'README\.md parent content must not be empty when a published baseline entry exists')
        $strBaseline = $strHeaderlessBaseline
        # A malformed prior opt-in is data to reject, not new coverage to erase.
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strOptionalReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strMetadataDocument.Replace('DATE', $strPriorDate).Replace('Status:** Active', 'Status:** Broken'))) -ReplaceExisting
        $strBaseline = & $scriptblockCommit
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strOptionalReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strMetadataDocument.Replace('DATE', $strCurrentDate))) -ReplaceExisting
        $strOptionalParentCandidate = & $scriptblockCommit
        & $scriptblockCheck $strOptionalParentCandidate $false $false $false 'parent of README.md .*Status'
        # Full optional-header removal is allowed; malformed remnants are not.
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strOptionalReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strNoHeaderFixture)) -ReplaceExisting
        $strOptionalRemovalCandidate = & $scriptblockCommit
        & $scriptblockCheck $strOptionalRemovalCandidate $true $false $true 'Author finalization UTC date checked'
        $strBaseline = $strBeforeOptionalBaseline
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strBaseline
        if ($LASTEXITCODE -ne 0) {
            throw 'Optional metadata fixture baseline restoration failed.'
        }
        Write-Verbose 'Optional retained Tier2/catalog and invalid-prior caller controls passed.'
        # A generated-to-Tier2 move must gain the same real metadata checks.
        $strGeneratedReadmeManifestPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, '.github', 'document-metadata-classification.json'))
        $strOriginalReadmeManifest = [IO.File]::ReadAllText($strGeneratedReadmeManifestPath)
        $objGeneratedReadmeManifest = $strOriginalReadmeManifest | ConvertFrom-Json -ErrorAction Stop
        $objGeneratedReadmeManifest.tier2Paths = @($objGeneratedReadmeManifest.tier2Paths | Where-Object -ErrorAction Stop {
            -not [string]::Equals($_, 'README.md', [StringComparison]::Ordinal)
        })
        $objGeneratedReadmeManifest.generatedPaths = [string[]]@($objGeneratedReadmeManifest.generatedPaths) + @('README.md')
        [Array]::Sort($objGeneratedReadmeManifest.generatedPaths, [StringComparer]::Ordinal)
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strGeneratedReadmeManifestPath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes((($objGeneratedReadmeManifest | ConvertTo-Json -ErrorAction Stop -Depth 5).Replace("`r`n", "`n") + "`n"))) -ReplaceExisting
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strOptionalReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strMetadataDocument.Replace('DATE', $strPriorDate))) -ReplaceExisting
        $strBaseline = & $scriptblockCommit
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strGeneratedReadmeManifestPath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strOriginalReadmeManifest)) -ReplaceExisting
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strOptionalReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strMetadataDocument.Replace('DATE', $strCurrentDate))) -ReplaceExisting
        $strGeneratedToTier2Candidate = & $scriptblockCommit
        & $scriptblockCheck $strGeneratedToTier2Candidate $true $false $true 'Author finalization UTC date checked'
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strGeneratedReadmeManifestPath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strOriginalReadmeManifest)) -ReplaceExisting
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strOptionalReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strMetadataDocument.Replace('DATE', $strCurrentDate).Replace('Status:** Active', 'Status:** Broken'))) -ReplaceExisting
        $strMalformedTier2Candidate = & $scriptblockCommit
        & $scriptblockCheck $strMalformedTier2Candidate $false $false $false 'exact top-level Status'
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strOptionalReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strMetadataDocument.Replace('DATE', $strPriorDate).Replace('Status:** Active', 'Status:** Broken'))) -ReplaceExisting
        $strBaseline = & $scriptblockCommit
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strGeneratedReadmeManifestPath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strOriginalReadmeManifest)) -ReplaceExisting
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strOptionalReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strMetadataDocument.Replace('DATE', $strCurrentDate))) -ReplaceExisting
        $strInvalidGeneratedParentCandidate = & $scriptblockCommit
        & $scriptblockCheck $strInvalidGeneratedParentCandidate $false $false $false 'parent of README.md .*Status'
        $strBaseline = $strBeforeOptionalBaseline
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strBaseline
        if ($LASTEXITCODE -ne 0) {
            throw 'Generated-to-Tier2 fixture baseline restoration failed.'
        }
        Write-Verbose 'Generated-to-Tier2 actual content and prior-header controls passed.'
        # Version-like labels and mixed suffixes must reach the actual B/H checks.
        $strBeforeCaseBaseline = $strBaseline
        $strCaseReadmePath = [IO.Path]::Combine($strFixtureRoot, 'README.md')
        $strCaseRunbookPath = [IO.Path]::Combine($strFixtureRoot, 'docs', 'RUNBOOK.MD')
        $strCaseMetadata = $strMetadataDocument.Replace('DATE', $strCurrentDate)
        $strInvalidCaseVersion = $strCaseMetadata.Replace('## Procedure',
            "**version:** 1.0.20200101.7`n`n## Procedure")
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strCaseReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strInvalidCaseVersion)) -ReplaceExisting
        $strInvalidCaseCandidate = & $scriptblockCommit
        & $scriptblockCheck $strInvalidCaseCandidate $false $false $false 'exact document-level Version'
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strCaseReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strInvalidCaseVersion)) -ReplaceExisting
        $strBaseline = & $scriptblockCommit
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strCaseReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strCaseMetadata)) -ReplaceExisting
        $strPriorCaseCandidate = & $scriptblockCommit
        & $scriptblockCheck $strPriorCaseCandidate $false $false $false '(?s)parent of README[.]md.*Version'
        $strBaseline = $strBeforeCaseBaseline
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strBaseline
        if ($LASTEXITCODE -ne 0) {
            throw 'Version-case fixture baseline restoration failed.'
        }
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strCaseRunbookPath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes("# Missing metadata`n"))
        $strUpperMissingCandidate = & $scriptblockCommit
        & $scriptblockCheck $strUpperMissingCandidate $false $false $false '(?s)RUNBOOK[.]MD.*metadata'
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strCaseRunbookPath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strCaseMetadata))
        $strUpperValidCandidate = & $scriptblockCommit
        & $scriptblockCheck $strUpperValidCandidate $true $false $true 'Author finalization UTC date checked'
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strBaseline
        if ($LASTEXITCODE -ne 0) {
            throw 'Suffix fixture baseline restoration failed.'
        }
        Write-Verbose 'Version-like header and uppercase Markdown actual caller controls passed.'
        # A peer Metadata section remains operative when its placement is wrong.
        $strBeforeLateMetadataBaseline = $strBaseline
        $strLateMetadata = "`n`n## Metadata`n`n- **Status:** Broken`n- **Owner:** Fixture`n" +
            "- **Last Updated:** 2026-99-99`n- **Scope:** Optional metadata.`n"
        foreach ($strOptionalPath in @('README.md', '.github/copilot-instructions.md')) {
            $strCandidateOptionalFullPath = Get-WindowsSafeRepositoryPath -ErrorAction Stop `
                -RepositoryRootPath $strFixtureRoot -RepositoryRelativePath $strOptionalPath
            $strOptionalFullPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path $strCandidateOptionalFullPath
            Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strOptionalFullPath `
                -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes([IO.File]::ReadAllText($strOptionalFullPath) + $strLateMetadata)) -ReplaceExisting
            $strLateMetadataHead = & $scriptblockCommit
            & $scriptblockCheck $strLateMetadataHead $false $false $false 'must place one document-level metadata list'
        }
        $strReadmePath = [IO.Path]::Combine($strFixtureRoot, 'README.md')
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes("# Reader`n`n## Intro`n`nBody.`n" + $strLateMetadata)) -ReplaceExisting
        $strBaseline = & $scriptblockCommit
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strMetadataDocument.Replace('DATE', $strCurrentDate))) -ReplaceExisting
        $strValidAfterLateMetadataHead = & $scriptblockCommit
        & $scriptblockCheck $strValidAfterLateMetadataHead $false $false $false '(?s)parent of README[.]md.*metadata list'
        $strBaseline = $strBeforeLateMetadataBaseline
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strBaseline
        if ($LASTEXITCODE -ne 0) {
            throw 'Late metadata baseline restoration failed.'
        }
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes("# Reader`n`n## Examples`n`n### Metadata`n`n- **Status:** Broken`n")) -ReplaceExisting
        $strNestedMetadataExampleHead = & $scriptblockCommit
        & $scriptblockCheck $strNestedMetadataExampleHead $false $false $true 'content contract passed'
        Write-Verbose 'Later peer Metadata current/prior rejection and nested example caller controls passed.'

        # Proposed code at H validates B/H without claiming accepted-policy authority.
        $strBeforeProposedBaseline = $strBaseline
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strBaseline
        if ($LASTEXITCODE -ne 0) {
            throw 'Proposed transition baseline checkout failed.'
        }
        $strProposedReadmePath = [IO.Path]::Combine($strFixtureRoot, 'README.md')
        $strProposedReadme = "# Proposed transition baseline`n`nThis fixture has no optional metadata.`n"
        $objProposedReadmeEncoding = [Text.UTF8Encoding]::new($false)
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strProposedReadmePath `
            -Bytes ($objProposedReadmeEncoding.GetBytes($strProposedReadme)) -ReplaceExisting
        $strBaseline = & $scriptblockCommit
        $strProposedReadme += "`nProposed transition fixture.`n"
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strProposedReadmePath `
            -Bytes ($objProposedReadmeEncoding.GetBytes($strProposedReadme)) -ReplaceExisting
        $strProposedHead = & $scriptblockCommit
        $objProposedResult = & $scriptblockInvokeProposedCheck -Argument @('-ProposedPolicy',
            '-InputRevision', $strProposedHead, '-PublishedBaselineRevision', $strBaseline)
        $strProposedOutput = $objProposedResult.Output
        if ($objProposedResult.ExitCode -ne 0 -or $strProposedOutput -notmatch 'PROPOSED_POLICY_TRANSITION' -or
            $strProposedOutput -notmatch 'not accepted-policy, owner or merge authority' -or
            $strProposedOutput -notmatch 'Proposed-policy transition checks passed') {
            throw "Proposed transition positive failed: $strProposedOutput"
        }
        foreach ($arrArguments in @(
                @('-InputRevision', $strProposedHead, '-PublishedBaselineRevision', $strBaseline),
                @('-ProposedPolicy'),
                @('-ProposedPolicy', '-InputRevision', $strProposedHead, '-PublishedBaselineRevision', $strProposedHead),
                @('-ProposedPolicy', '-InputRevision', $strProposedHead, '-PublishedBaselineRevision', ('0' * 40)),
                @('-ProposedPolicy', '-InputRevision', $strProposedHead, '-PublishedBaselineRevision', ('f' * 40)),
                @('-ProposedPolicy', '-SelfTest', '-InputRevision', $strProposedHead, '-PublishedBaselineRevision', $strBaseline),
                @('-ProposedPolicy', '-MetadataClassificationOnly', '-InputRevision', $strProposedHead, '-PublishedBaselineRevision', $strBaseline),
                @('-ProposedPolicy', '-FinalizeMetadataNow', '-InputRevision', $strProposedHead, '-PublishedBaselineRevision', $strBaseline))) {
            $objRejectedResult = & $scriptblockInvokeProposedCheck -Argument $arrArguments
            $strRejectedOutput = $objRejectedResult.Output
            if ($objRejectedResult.ExitCode -eq 0 -or $strRejectedOutput -notmatch 'accepted baseline|requires distinct|unavailable') {
                throw "Proposed transition mode boundary failed: $strRejectedOutput"
            }
        }
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strBaseline
        if ($LASTEXITCODE -ne 0) {
            throw 'Could not restore the baseline for the proposed-policy wrong-checkout fixture.'
        }
        $objWrongCheckoutResult = & $scriptblockInvokeProposedCheck -Argument @('-ProposedPolicy',
            '-InputRevision', $strProposedHead, '-PublishedBaselineRevision', $strBaseline)
        $strWrongCheckoutOutput = $objWrongCheckoutResult.Output
        if ($objWrongCheckoutResult.ExitCode -eq 0 -or $strWrongCheckoutOutput -notmatch 'exact candidate head') {
            throw "Proposed transition wrong checkout was accepted: $strWrongCheckoutOutput"
        }
        $strProposedManifestPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, '.github', 'document-metadata-classification.json'))
        $objProposedManifest = [IO.File]::ReadAllText($strProposedManifestPath) | ConvertFrom-Json -ErrorAction Stop
        $objProposedManifest.tier2Paths = @($objProposedManifest.tier2Paths) + @('docs/UNAUTHORIZED.md')
        [Array]::Sort($objProposedManifest.tier2Paths, [StringComparer]::Ordinal)
        $strProposedManifestOutput = ($objProposedManifest | ConvertTo-Json -ErrorAction Stop -Depth 4).Replace("`r`n", "`n") + "`n"
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strProposedManifestPath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strProposedManifestOutput)) -ReplaceExisting
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path ([IO.Path]::Combine($strFixtureRoot, 'docs', 'UNAUTHORIZED.md')) `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes("# Unapproved`n"))
        $strUnauthorizedHead = & $scriptblockCommit
        $objUnauthorizedResult = & $scriptblockInvokeProposedCheck -Argument @('-ProposedPolicy',
            '-InputRevision', $strUnauthorizedHead, '-PublishedBaselineRevision', $strBaseline)
        $strUnauthorizedOutput = $objUnauthorizedResult.Output
        if ($objUnauthorizedResult.ExitCode -eq 0 -or $strUnauthorizedOutput -notmatch 'unauthenticated metadata') {
            throw "Proposed transition admitted an unapproved exemption: $strUnauthorizedOutput"
        }
        $strBaseline = $strBeforeProposedBaseline
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strBaseline
        if ($LASTEXITCODE -ne 0) {
            throw 'Proposed transition fixture restoration failed.'
        }
        Write-Verbose 'Proposed-policy H checkout, exact endpoints, ordinary success and unauthorized transition controls passed.'

        # Proposed transition diagnostics retain the actual published Version baseline.
        $strBackwardGuidePath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, 'STYLE_GUIDE.md'))
        $strEarlierDate = [DateTime]::ParseExact($strBaselineDate, 'yyyy-MM-dd',
            [Globalization.CultureInfo]::InvariantCulture).AddDays(-1).ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
        $strBackwardGuide = [IO.File]::ReadAllText($strBackwardGuidePath).
            Replace($strBaselineDate, $strEarlierDate).
            Replace($strBaselineDate.Replace('-', ''), $strEarlierDate.Replace('-', ''))
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strBackwardGuidePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strBackwardGuide)) -ReplaceExisting
        $strBackwardHead = & $scriptblockCommit
        $objBackwardResult = & $scriptblockInvokeProposedCheck -Argument @('-ProposedPolicy',
            '-InputRevision', $strBackwardHead, '-PublishedBaselineRevision', $strBaseline)
        $strBackwardOutput = $objBackwardResult.Output
        if ($objBackwardResult.ExitCode -eq 0 -or $strBackwardOutput -notmatch 'Version date must not move backward') {
            throw "Proposed transition lost the actual published Version baseline: $strBackwardOutput"
        }
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strBaseline
        if ($LASTEXITCODE -ne 0) {
            throw 'Proposed backward-date fixture restoration failed.'
        }
        Write-Verbose 'Proposed transition actual published Version backward-date rejection passed.'

        # Spaced emphasized optional remnants remain invalid current and prior headers.
        $strBeforeSpacedBaseline = $strBaseline
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strBaseline
        if ($LASTEXITCODE -ne 0) {
            throw 'Spaced metadata baseline checkout failed.'
        }
        $strReadmePath = [IO.Path]::Combine($strFixtureRoot, 'README.md')
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes("# Reader`n`n- **Owner :** Fixture`n")) -ReplaceExisting
        $strSpacedHead = & $scriptblockCommit
        & $scriptblockCheck $strSpacedHead $false $false $false 'one exact top-level Status'
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strSpacedHead
        if ($LASTEXITCODE -ne 0) {
            throw 'Spaced metadata prior checkout failed.'
        }
        $strBaseline = $strSpacedHead
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strMetadataDocument.Replace('DATE', $strCurrentDate))) -ReplaceExisting
        $strAfterSpacedHead = & $scriptblockCommit
        & $scriptblockCheck $strAfterSpacedHead $false $false $false '(?s)parent of README[.]md.*one exact top-level Status'
        $strBaseline = $strBeforeSpacedBaseline
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strBaseline
        if ($LASTEXITCODE -ne 0) {
            throw 'Spaced metadata fixture restoration failed.'
        }
        Write-Verbose 'Spaced emphasized optional current/prior caller rejections passed.'

        # Conflicting reserved fields and raw Unicode paths reach real B/H checks.
        $strBeforeFieldBaseline = $strBaseline
        $strReadmePath = [IO.Path]::Combine($strFixtureRoot, 'README.md')
        $strConflictingMetadata = $strMetadataDocument.Replace('DATE', $strCurrentDate).
            Replace('## Procedure', "- **last updated:** 2026-99-99`n`n## Procedure")
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strConflictingMetadata)) -ReplaceExisting
        $strConflictingHead = & $scriptblockCommit
        & $scriptblockCheck $strConflictingHead $false $false $false 'one exact top-level Last Updated list item'
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strConflictingMetadata)) -ReplaceExisting
        $strBaseline = & $scriptblockCommit
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strReadmePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strMetadataDocument.Replace('DATE', $strCurrentDate))) -ReplaceExisting
        $strValidAfterConflictHead = & $scriptblockCommit
        & $scriptblockCheck $strValidAfterConflictHead $false $false $false '(?s)parent of README[.]md.*Last Updated list item'
        $strBaseline = $strBeforeFieldBaseline
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strBaseline
        if ($LASTEXITCODE -ne 0) {
            throw 'Conflicting-field baseline restoration failed.'
        }
        $strUnicodePath = [IO.Path]::Combine($strFixtureRoot, 'docs', ('caf' + [char]0x00e9 + '.md'))
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strUnicodePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strMetadataDocument.Replace('DATE', $strCurrentDate)))
        $strValidUnicodeHead = & $scriptblockCommit
        & $scriptblockCheck $strValidUnicodeHead $true $false $true 'content contract passed'
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strUnicodePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes("# Procedure without metadata`n"))
        $strInvalidUnicodeHead = & $scriptblockCommit
        & $scriptblockCheck $strInvalidUnicodeHead $false $false $false 'must place one document-level metadata list'
        Write-Verbose 'Reserved field current/prior and Unicode current-document caller controls passed.'

        # Use an admitted exempt baseline with no optional README metadata.
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strBaseline
        if ($LASTEXITCODE -ne 0) {
            throw 'Could not restore the baseline for the promotion fixture.'
        }
        $strPromotionFixturePath = [IO.Path]::Combine($strFixtureRoot, 'README.md')
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strPromotionFixturePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes("# Promotion baseline`n`nThis fixture has no optional metadata.`n")) -ReplaceExisting
        $strBaseline = & $scriptblockCommit
        $strManifestPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, '.github', 'document-metadata-classification.json'))
        $objManifest = [IO.File]::ReadAllText($strManifestPath) | ConvertFrom-Json -ErrorAction Stop
        if (-not (Test-OrdinalStringArrayMembership -ErrorAction Stop -Value @($objManifest.tier2Paths) -Candidate 'README.md')) {
            throw 'The promotion fixture baseline must exempt its exact README path.'
        }
        $objManifest.tier2Paths = @($objManifest.tier2Paths | Where-Object -ErrorAction Stop {
            -not [string]::Equals($_, 'README.md', [StringComparison]::Ordinal)
        })
        $strPromotionManifestOutput = ($objManifest | ConvertTo-Json -ErrorAction Stop -Depth 5).Replace("`r`n", "`n") + "`n"
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strManifestPath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strPromotionManifestOutput)) -ReplaceExisting
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path ([IO.Path]::Combine($strFixtureRoot, 'README.md')) `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strMetadataDocument.Replace('DATE', $strCurrentDate))) -ReplaceExisting
        $strPromotionCandidate = & $scriptblockCommit
        & $scriptblockCheck $strPromotionCandidate $true $false $true 'Author finalization UTC date checked'
        & $scriptblockCheck $strPromotionCandidate $false $true $true 'Finalization date not verified by this invocation'
        # The existing versioned source consumer must receive the require-date flag.
        $strGuide = [IO.File]::ReadAllText($strGuidePath)
        $objOldVersionMatch = [regex]::Match($strGuide, '(?m)^\*\*Version:\*\* (?<prefix>\d+\.\d+\.)(?<date>\d{8})\.(?<revision>\d+)$')
        if (-not $objOldVersionMatch.Success) {
            throw 'Versioned fixture source has no exact version.'
        }
        $strNewGuide = [regex]::Replace($strGuide,
            '(?m)^(?<prefix>\*\*Version:\*\* \d+\.\d+\.)\d{8}\.\d+$',
            '${prefix}' + $strPriorDate.Replace('-', '') + '.0')
        $strNewGuide = [regex]::Replace($strNewGuide, '(?m)^(?<prefix>- \*\*Last Updated:\*\* )\d{4}-\d{2}-\d{2}$', '${prefix}' + $strPriorDate)
        $strNewGuide += "`n<!-- Author-finalization versioned fixture. -->`n"
        # Use rendered prose, not an ignored comment, to exercise the transition.
        $strNewGuide += "`nAuthor finalization fixture procedure applies.`n"
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strGuidePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strNewGuide)) -ReplaceExisting
        $strVersionedEarlierCandidate = & $scriptblockCommit
        & $scriptblockCheck $strVersionedEarlierCandidate $true $false $false 'Last Updated must'
        & $scriptblockCheck $strVersionedEarlierCandidate $false $true $true 'Finalization date not verified by this invocation'
        $strCurrentGuide = [regex]::Replace($strNewGuide,
            '(?m)^(?<prefix>\*\*Version:\*\* \d+\.\d+\.)\d{8}\.\d+$',
            '${prefix}' + $strCurrentDate.Replace('-', '') + '.0')
        $strCurrentGuide = [regex]::Replace($strCurrentGuide,
            '(?m)^- \*\*Last Updated:\*\* \d{4}-\d{2}-\d{2}$', '- **Last Updated:** ' + $strCurrentDate)
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strGuidePath `
            -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strCurrentGuide)) -ReplaceExisting
        $strVersionedCurrentCandidate = & $scriptblockCommit
        & $scriptblockCheck $strVersionedCurrentCandidate $true $false $true 'Author finalization UTC date checked'
        & git -C $strFixtureRoot -c "core.hooksPath=$strEmptyHooks" checkout --quiet --detach $strBaseline
        if ($LASTEXITCODE -ne 0) {
            throw 'Could not restore the baseline for local staged-date validation.'
        }
        # Test each admission mode on the fixture it materialized.
        $boolStagedDateCheck = $null -ne $StagedCandidateEntry
        $arrLocalDateArguments = @(if ($boolStagedDateCheck) {
                '-RequireStagedInputMatch'
            })
        $strLocalDateDiagnostic = "docs/finalization-fixture.md Last Updated must be $strCurrentDate"
        $boolLocalRunbookCreated = $false
        foreach ($strLocalDate in @($strPriorDate, $strCurrentDate)) {
            Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strRunbookPath `
                -Bytes (([Text.UTF8Encoding]::new($false)).GetBytes($strMetadataDocument.Replace('DATE', $strLocalDate))) -ReplaceExisting:$boolLocalRunbookCreated
            $boolLocalRunbookCreated = $true
            & git -C $strFixtureRoot -c core.autocrlf=false add -- docs/finalization-fixture.md
            if ($LASTEXITCODE -ne 0) {
                throw 'Local finalization fixture staging failed.'
            }
            & $scriptblockAssertModes
            $objLocalResult = & $scriptblockInvokeCheck -Argument $arrLocalDateArguments -Clock $objFixtureUtcNow `
                -Checker $strValidatorPath -RequireLocal $true
            if (($objLocalResult.ExitCode -eq 0) -ne ($strLocalDate -ceq $strCurrentDate) -or
                ($strLocalDate -ceq $strPriorDate -and -not $objLocalResult.Output.Contains(
                    $strLocalDateDiagnostic, [StringComparison]::Ordinal))) {
                throw "Local creation date regression (staged=$boolStagedDateCheck): $($objLocalResult.Output)"
            }
        }
        & git -C $strFixtureRoot restore --staged -- docs/finalization-fixture.md
        if ($LASTEXITCODE -ne 0) {
            throw 'Local fixture index cleanup failed.'
        }
        Remove-Item -LiteralPath $strRunbookPath -Force -ErrorAction Stop
        foreach ($arrMode in @(@('-FinalizeMetadataNow'), @('-FinalizeMetadataNow', '-SelfTest'),
                @('-FinalizeMetadataNow', '-MetadataClassificationOnly', '-InputRevision', $strCurrentCandidate, '-PublishedBaselineRevision', $strBaseline))) {
            $objModeResult = & $scriptblockInvokeCheck $arrMode $objFixtureUtcNow $strValidatorPath $false
            if ($objModeResult.ExitCode -eq 0 -or $objModeResult.Output -notmatch 'FinalizeMetadataNow') {
                throw "An invalid finalization mode combination lost its refusal: $($objModeResult.Output)"
            }
        }
        # Mutations execute the same accepted-B caller against the meaningful negative.
        $arrExpectedMutationBytes = & $scriptblockEncodeCheckerVariant $strRequireDateMutant
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strValidatorPath `
            -Bytes $arrExpectedMutationBytes -ReplaceExisting
        & $scriptblockCheck $strVersionedEarlierCandidate $true $false $true 'Author finalization UTC date checked' -ExpectedCheckerBytes $arrExpectedMutationBytes
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strValidatorPath `
            -Bytes $arrFixtureValidatorBytes -ReplaceExisting
        $scriptblockReplaceExactSpan = {
            param([string] $Content, [string] $Original, [string] $Replacement)

            $intStart = $Content.IndexOf($Original, [StringComparison]::Ordinal)
            if ($intStart -lt 0 -or
                $Content.IndexOf($Original, $intStart + 1, [StringComparison]::Ordinal) -ge 0) {
                throw 'The finalization fixture expected one exact source span.'
            }
            return $Content.Remove($intStart, $Original.Length).Insert($intStart, $Replacement)
        }
        $strClockAnchor = @'
        if ($FinalizeMetadataNow) {
            $objParentContext.ExpectedUtcDate = $script:strMaximumMetadataUtcDate
        }
'@
        $strClockReplacement = $strClockAnchor.Replace(
            'if ($FinalizeMetadataNow) {', 'if ($FinalizeMetadataNow -or $boolPublishedEndpointsRequested) {')
        $strClockMutant = & $scriptblockReplaceExactSpan $strValidatorContent $strClockAnchor $strClockReplacement
        $strClockMutant = & $scriptblockReplaceExactSpan $strClockMutant `
            'RequireFinalizationDate = ($objParentContext.IsWorktreeTransition -or $FinalizeMetadataNow)' `
            'RequireFinalizationDate = ($objParentContext.IsWorktreeTransition -or $FinalizeMetadataNow -or $boolPublishedEndpointsRequested)'
        $strStatusAnchor = @'
if ($FinalizeMetadataNow) {
    Write-Output ("Author finalization UTC date checked: $script:strMaximumMetadataUtcDate; " +
        "B=$PublishedBaselineRevision H=$InputRevision.")
} elseif ($boolPublishedEndpointsRequested) {
    Write-Output ("Finalization date not verified by this invocation; " +
        "structural, calendar, baseline and version checks passed: B=$PublishedBaselineRevision H=$InputRevision.")
} else {
    Write-Output 'Finalization date not verified for committed input; local changed-worktree date checks remain applicable.'
}
'@
        if (-not $strClockMutant.Contains($strStatusAnchor, [StringComparison]::Ordinal)) {
            throw 'The clock mutation must preserve the finalization status branch.'
        }
        foreach ($strClockMutation in @($strInitialCoverageMutant, $strClockMutant)) {
            $arrExpectedMutationBytes = & $scriptblockEncodeCheckerVariant $strClockMutation
            Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strValidatorPath `
                -Bytes $arrExpectedMutationBytes -ReplaceExisting
            $boolDelayedMutationRejected = $false
            try {
                & $scriptblockCheck $strPromotionCandidate $false $true $true 'Finalization date not verified by this invocation' -ExpectedCheckerBytes $arrExpectedMutationBytes
            } catch {
                if ($_.Exception.Message -notmatch 'Last Updated must') {
                    throw
                }
                $boolDelayedMutationRejected = $true
            }
            if (-not $boolDelayedMutationRejected) {
                throw 'A delayed-clock regression mutation escaped its caller test.'
            }
            Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strValidatorPath `
                -Bytes $arrFixtureValidatorBytes -ReplaceExisting
        }
        $strStatusReplacement = $strStatusAnchor.Replace('Finalization date not verified by this invocation',
            'No explicit date status')
        $strStatusMutant = & $scriptblockReplaceExactSpan $strValidatorContent $strStatusAnchor $strStatusReplacement
        $arrExpectedMutationBytes = & $scriptblockEncodeCheckerVariant $strStatusMutant
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strValidatorPath `
            -Bytes $arrExpectedMutationBytes -ReplaceExisting
        $boolStatusMutationRejected = $false
        try {
            & $scriptblockCheck $strCurrentCandidate $false $true $true 'Finalization date not verified by this invocation' -ExpectedCheckerBytes $arrExpectedMutationBytes
        } catch {
            if ($_.Exception.Message -notmatch '(?s)exit=0.*No explicit date status') {
                throw
            }
            $boolStatusMutationRejected = $true
        }
        if (-not $boolStatusMutationRejected) {
            throw 'The missing limited-status mutation escaped its caller test.'
        }
        Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $strFixtureRoot -Path $strValidatorPath `
            -Bytes $arrFixtureValidatorBytes -ReplaceExisting

        $hashtableLocalFixtureArguments = @{
            FixtureRoot = $strFixtureRoot
            ExpectedModes = $objExpectedModes
            HooksPath = $strEmptyHooks
            OriginalClassification = $strOriginalReadmeManifest
            SourceSnapshot = $arrSourceSnapshot
            CurrentDate = $strCurrentDate
            MetadataDocument = $strMetadataDocument
            CurrentGuide = $strCurrentGuide
            GuidePath = $strGuidePath
            ValidatorPath = $strValidatorPath
            Commit = $scriptblockCommit
            InvokeChecker = $scriptblockInvokeCheck
            FixtureUtcNow = $objFixtureUtcNow
            LocalDateArguments = $arrLocalDateArguments
        }
        Assert-InstalledLocalPullRequestBaseDispatch -ErrorAction Stop @hashtableLocalFixtureArguments

    } catch {
        $objPrimaryFixtureFailure = $_
        throw
    } finally {
        $listCleanupErrors = [Collections.Generic.List[Exception]]::new()
        foreach ($strCleanupPath in $listOwnedFixtureRoots) {
            try {
                try {
                    $objCleanupAttributes = [IO.File]::GetAttributes($strCleanupPath)
                } catch [IO.FileNotFoundException], [IO.DirectoryNotFoundException] {
                    continue
                }
                if (($objCleanupAttributes -band [IO.FileAttributes]::Directory) -eq 0 -or
                    ($objCleanupAttributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
                    throw [IO.IOException]::new('An owned author fixture cleanup path is no longer an ordinary directory.')
                }
                Remove-Item -LiteralPath $strCleanupPath -Recurse -Force -Confirm:$false -WhatIf:$false -ErrorAction Stop
            } catch {
                $listCleanupErrors.Add($_.Exception)
            }
        }
        if ($listCleanupErrors.Count -gt 0) {
            if ($null -eq $objPrimaryFixtureFailure) {
                throw [AggregateException]::new(
                    'One or more owned author fixture directories could not be removed.', $listCleanupErrors)
            }
            Write-AgentInstructionFailureDetail -Failure $objPrimaryFixtureFailure.Exception -Name 'AuthorFixtureCleanupErrors' `
                -Value $listCleanupErrors.ToArray()
        }
    }
}

function Assert-InstalledLocalPullRequestBaseDispatch {
    # .SYNOPSIS
    # Tests the installed validator's default and explicit local baselines.
    #
    # .DESCRIPTION
    # Uses the owned checkout and its verified commit and launcher callbacks.
    # Checks endpoint incompatibility, staged classification bytes and revision resets.
    # Mutates only the disposable checkout provided by the caller.
    #
    # .PARAMETER FixtureRoot
    # The exclusively owned Git checkout prepared by this suite.
    #
    # .PARAMETER ExpectedModes
    # The owned mode map. Its original YAML entry is required and is
    # removed while the synthetic base lacks the file. Adds the original
    # mode back when the file returns. If that key already exists during the
    # add, the dictionary rejects the collision without replacing its value.
    # A failed invocation may leave the map changed. The caller disposes of
    # the owned fixture. Recreate the original fixture and map before a repeat.
    #
    # .PARAMETER HooksPath
    # The owned empty hook directory for the synthetic checkout.
    #
    # .PARAMETER OriginalClassification
    # The earlier admitted classification manifest text.
    #
    # .PARAMETER SourceSnapshot
    # The source records supplying admitted YAML instruction bytes.
    #
    # .PARAMETER CurrentDate
    # The observed UTC date in yyyy-MM-dd form.
    #
    # .PARAMETER MetadataDocument
    # The prepared fixture document with a DATE placeholder.
    #
    # .PARAMETER CurrentGuide
    # The current-date normative guide supplied as fixture data.
    #
    # .PARAMETER GuidePath
    # The exact guide path under the owned checkout.
    #
    # .PARAMETER ValidatorPath
    # The installed validator in the owned checkout.
    #
    # .PARAMETER Commit
    # The callback that stages and verifies an owned fixture commit.
    #
    # .PARAMETER InvokeChecker
    # The checked child launch with local clock and environment settings.
    #
    # .PARAMETER FixtureUtcNow
    # The instant observed by the fixture clock.
    #
    # .PARAMETER LocalDateArguments
    # The inherited ordinary or staged validation mode arguments.
    #
    # .EXAMPLE
    # Assert-InstalledLocalPullRequestBaseDispatch @hashtableLocalFixtureArguments
    #
    # # After the caller provisions the owned checkout, passes with no output.
    #
    # .EXAMPLE
    # Assert-InstalledLocalPullRequestBaseDispatch @hashtableLocalFixtureArguments -Verbose
    #
    # # Reports the same dispatch check on Verbose and throws for an incorrect result.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. Throws if a checked dispatch has the wrong result.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled. Callers use named arguments.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][string] $FixtureRoot,
        [Parameter(Mandatory)][Collections.Generic.Dictionary[string, string]] $ExpectedModes,
        [Parameter(Mandatory)][string] $HooksPath,
        [Parameter(Mandatory)][string] $OriginalClassification,
        [Parameter(Mandatory)][pscustomobject[]] $SourceSnapshot,
        [Parameter(Mandatory)][string] $CurrentDate,
        [Parameter(Mandatory)][string] $MetadataDocument,
        [Parameter(Mandatory)][string] $CurrentGuide,
        [Parameter(Mandatory)][string] $GuidePath,
        [Parameter(Mandatory)][string] $ValidatorPath,
        [Parameter(Mandatory)][scriptblock] $Commit,
        [Parameter(Mandatory)][scriptblock] $InvokeChecker,
        [Parameter(Mandatory)][DateTimeOffset] $FixtureUtcNow,
        [Parameter(Mandatory)][AllowEmptyCollection()][string[]] $LocalDateArguments
    )

    # Build two published bases, one with an authorization and one with the
    # active exemption. Local HEAD removes both and has a later guide date.
    Write-Verbose 'Checking default and explicit local PR-base dispatch.'
    $strLocalStopRelativePath = 'docs/local-pr-base-stop.md'
    $strLocalHarnessRelativePath = '.github/workflows/Test-AgentInstructions.SelfTest.ps1'
    $strLocalManifestPath = [IO.Path]::Combine(
        $FixtureRoot, '.github', 'document-metadata-classification.json')
    $strOriginalLocalManifest = $OriginalClassification
    $strLocalClassificationSubject = 'docs/local-pr-base-fixture.md'
    $strLocalSubjectPath = [IO.Path]::Combine($FixtureRoot, $strLocalClassificationSubject)
    $strLocalNewRelativePath = '.github/instructions/yaml.instructions.md'
    $strLocalNewCandidate = Get-WindowsSafeRepositoryPath -ErrorAction Stop `
        -RepositoryRootPath $FixtureRoot -RepositoryRelativePath $strLocalNewRelativePath
    $strLocalNewPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path $strLocalNewCandidate
    $arrLocalNewSource = @($SourceSnapshot | Where-Object -ErrorAction Stop {
        [string]::Equals($_.Path, $strLocalNewRelativePath, [StringComparison]::Ordinal)
    })
    if ($arrLocalNewSource.Count -ne 1) {
        throw 'The finalization fixture requires the exact YAML instructions in its source snapshot.'
    }
    $strLocalNewSource = ConvertFrom-StrictUtf8Data -ErrorAction Stop -Bytes $arrLocalNewSource[0].Bytes `
        -DisplayName $strLocalNewRelativePath
    # The installed checkout uses LF for the tracked Markdown.
    $strLocalNewSource = $strLocalNewSource.Replace("`r`n", "`n")
    $strLocalNewVersionBuild = $CurrentDate.Replace('-', '')
    $strLocalNewDocument = [regex]::Replace(
        $strLocalNewSource,
        '(?m)^(?<prefix>\*\*Version:\*\* \d+\.\d+\.)\d{8}\.\d+$',
        '${prefix}' + $strLocalNewVersionBuild + '.0')
    $strLocalNewDocument = [regex]::Replace($strLocalNewDocument,
        '(?m)^(?<prefix>- \*\*Last Updated:\*\* )\d{4}-\d{2}-\d{2}$', '${prefix}' + $CurrentDate)
    if (-not $ExpectedModes.ContainsKey($strLocalNewRelativePath)) {
        throw 'The owned fixture lacks its initial YAML instruction mode.'
    }
    $arrLocalExistingInstructions = @(Get-RepositoryPathComponentObservation -ErrorAction Stop -RepositoryRootPath $FixtureRoot `
            -Components $strLocalNewRelativePath.Split('/') -DisplayName 'Original fixture YAML instructions')
    if ($arrLocalExistingInstructions.Count -ne 3 -or $arrLocalExistingInstructions[-1].Item -isnot [IO.FileInfo]) {
        throw 'The local fixture requires existing ordinary YAML instructions before removal.'
    }
    $strObservedYamlPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop `
        -Path $arrLocalExistingInstructions[-1].Path
    if (-not [string]::Equals($strLocalNewPath, $strObservedYamlPath, [StringComparison]::Ordinal) -or
        (-not $IsWindows -and -not (Test-UnixRepositoryRegularInput -ErrorAction Stop `
                -FileSystemItem $arrLocalExistingInstructions[-1].Item -Path $strObservedYamlPath))) {
        throw 'The local fixture requires existing ordinary YAML instructions before removal.'
    }
    [IO.File]::Delete($strObservedYamlPath)
    $objLocalManifest = ConvertFrom-Json -ErrorAction Stop -InputObject $strOriginalLocalManifest
    $arrOriginalAuthorizations = [string[]]@($objLocalManifest.authorizedExemptionPaths)
    $objLocalManifest.authorizedExemptionPaths = $arrOriginalAuthorizations + $strLocalClassificationSubject
    [Array]::Sort($objLocalManifest.authorizedExemptionPaths, [StringComparer]::Ordinal)
    $objLocalUtf8 = [Text.UTF8Encoding]::new($false)
    Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $FixtureRoot -Path $strLocalSubjectPath `
        -Bytes ($objLocalUtf8.GetBytes($MetadataDocument.Replace('DATE', $CurrentDate)))
    $strLocalAuthorizedManifest = (ConvertTo-Json -ErrorAction Stop -InputObject $objLocalManifest -Depth 5).Replace("`r`n", "`n") + "`n"
    Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $FixtureRoot -Path $strLocalManifestPath `
        -Bytes ($objLocalUtf8.GetBytes($strLocalAuthorizedManifest)) -ReplaceExisting
    # The ordinary fixture mode assertion expects every original source path.
    $strLocalNewMode = $ExpectedModes[$strLocalNewRelativePath]
    [void]$ExpectedModes.Remove($strLocalNewRelativePath)
    $strLocalAuthorizedBase = & $Commit
    $objLocalManifest.authorizedExemptionPaths = $arrOriginalAuthorizations
    $objLocalManifest.tier2Paths = [string[]]@($objLocalManifest.tier2Paths) + $strLocalClassificationSubject
    [Array]::Sort($objLocalManifest.tier2Paths, [StringComparer]::Ordinal)
    $strLocalActivatedManifest = (ConvertTo-Json -ErrorAction Stop -InputObject $objLocalManifest -Depth 5).Replace("`r`n", "`n") + "`n"
    Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $FixtureRoot -Path $strLocalManifestPath `
        -Bytes ($objLocalUtf8.GetBytes($strLocalActivatedManifest)) -ReplaceExisting
    $strLocalExemptBase = & $Commit
    Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $FixtureRoot -Path $strLocalManifestPath `
        -Bytes ($objLocalUtf8.GetBytes($strOriginalLocalManifest)) -ReplaceExisting
    Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $FixtureRoot -Path $strLocalNewPath `
        -Bytes ($objLocalUtf8.GetBytes($strLocalNewDocument))
    $ExpectedModes.Add($strLocalNewRelativePath, $strLocalNewMode)
    $strNonzeroRevisionGuide = $CurrentGuide.Replace($CurrentDate.Replace('-', '') + '.0',
        $CurrentDate.Replace('-', '') + '.7')
    Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $FixtureRoot -Path $GuidePath `
        -Bytes ($objLocalUtf8.GetBytes($strNonzeroRevisionGuide)) -ReplaceExisting
    $null = & $Commit

    # Stop the child after repository validation. The harmless metadata
    # failure gives both branches a known diagnostic. The scratch harness
    # traps a surprise success before it can run the same fixture again.
    $strLocalStopPath = [IO.Path]::Combine($FixtureRoot, $strLocalStopRelativePath)
    Assert-OwnedGitFixtureOutputWriteability -ErrorAction Stop -Path $strLocalStopPath -RequireAbsent
    Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $FixtureRoot -Path $strLocalStopPath `
        -Bytes ($objLocalUtf8.GetBytes("# Metadata fixture`n"))
    $strLocalHarnessPath = [IO.Path]::Combine($FixtureRoot, $strLocalHarnessRelativePath)
    Assert-OwnedGitFixtureOutputWriteability -ErrorAction Stop -Path $strLocalHarnessPath
    $strLocalHarnessContent = @'
# .SYNOPSIS
# Stops a local PR-base fixture before it can repeat the mutation suite.
#
# .DESCRIPTION
# Accepts the caller's normal SelfTest arguments. Reaching this script means
# the outer fixture missed its expected earlier diagnostic.
#
# .PARAMETER RuntimeContext
# The runtime lookup state from the caller.
#
# .PARAMETER RepositoryRootPath
# The parent validator's owned fixture root.
#
# .PARAMETER Revision
# The exact selected Git revision.
#
# .PARAMETER MaximumBytes
# The parent validator's bounded Git path limit.
#
# .PARAMETER MaximumMetadataUtcDate
# The parent validator's captured UTC calendar date.
#
# .PARAMETER AgentSetupContent
# The setup contents already admitted by the validator.
#
# .PARAMETER CandidateContainsRatingScale
# Whether the selected candidate contains the reader scale path.
#
# .PARAMETER StagedValidatorDigest
# The parent's fixture-bound validator digest map for staged mode.
#
# .PARAMETER StagedCandidateEntry
# Optional exact admitted staged path, mode and object map.
#
# .EXAMPLE
# & $strLocalHarnessPath @hashtableExtractedSelfTestArguments
#
# # With the valid ordinary invocation map, throws the fixture guard diagnostic.
#
# .EXAMPLE
# & $strLocalHarnessPath @hashtableExtractedSelfTestArguments -StagedCandidateEntry $dictionaryStagedEntries
#
# # With the ordinary arguments plus the admitted staged map, throws the same guard.
#
# .INPUTS
# None. No pipeline input.
#
# .OUTPUTS
# None. A successfully bound invocation always throws the guard diagnostic.
#
# .NOTES
# Positional parameters are disabled. Use the named SelfTest arguments.
# Version: 1.0.20261231.0
[CmdletBinding(PositionalBinding = $false)]
[OutputType([void])]
param(
    [Parameter(Mandatory)][hashtable] $RuntimeContext,
    [Parameter(Mandatory)][string] $RepositoryRootPath,
    [Parameter(Mandatory)][AllowEmptyString()][string] $Revision,
    [Parameter(Mandatory)][int] $MaximumBytes,
    [Parameter(Mandatory)][string] $MaximumMetadataUtcDate,
    [Parameter()][hashtable] $AgentSetupContent,
    [Parameter()][bool] $CandidateContainsRatingScale,
    [Parameter()][AllowEmptyCollection()]
    [Collections.Generic.SortedDictionary[string, pscustomobject]] $StagedCandidateEntry,
    [Parameter()][Collections.Generic.Dictionary[string, string]] $StagedValidatorDigest
)
Set-StrictMode -Version Latest
throw 'The local PR-base fixture entered the mutation suite.'
'@ + "`n"
    Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $FixtureRoot -Path $strLocalHarnessPath `
        -Bytes ($objLocalUtf8.GetBytes($strLocalHarnessContent)) -ReplaceExisting
    $arrLocalStopInputs = @($strLocalStopRelativePath, $strLocalHarnessRelativePath)
    & git -C $FixtureRoot -c core.autocrlf=false add -- @arrLocalStopInputs
    if ($LASTEXITCODE -ne 0) {
        throw 'Local PR-base fixture staging failed.'
    }
    $arrLocalBaseArguments = @('-SelfTest') + $LocalDateArguments
    $arrEndpointSelfTestCases = @(
        @{ Arguments = @('-SelfTest', '-InputRevision', $strLocalAuthorizedBase); Staged = $false }
        @{ Arguments = @('-SelfTest', '-InputRevision', $strLocalExemptBase,
                '-PublishedBaselineRevision', $strLocalAuthorizedBase); Staged = $false }
        @{ Arguments = @('-SelfTest', '-InputRevision', ''); Staged = $false }
        @{ Arguments = @('-SelfTest', '-PublishedBaselineRevision', ''); Staged = $false }
        @{ Arguments = @('-RequireStagedInputMatch', '-InputRevision', ''); Staged = $true }
        @{ Arguments = @('-RequireStagedInputMatch', '-PublishedBaselineRevision', ''); Staged = $true }
        @{ Arguments = @('-SelfTest', '-RequireStagedInputMatch', '-PublishedBaselineRevision', ''); Staged = $true }
    )
    foreach ($objEndpointCase in $arrEndpointSelfTestCases) {
        $arrIncompatibleArguments = $objEndpointCase.Arguments
        $strIncompatibleModeDiagnostic = if ($objEndpointCase.Staged) {
            'Staged-input matching cannot be combined with revision validation or endpoint modes.'
        } else {
            'SelfTest cannot be combined with revision validation or endpoint modes.'
        }
        $objRejectedMode = & $InvokeChecker -Argument $arrIncompatibleArguments `
            -Clock $FixtureUtcNow -Checker $ValidatorPath -RequireLocal $false -LocalBaseProbe $true
        if ($objRejectedMode.ExitCode -eq 0 -or -not $objRejectedMode.Output.Contains(
                $strIncompatibleModeDiagnostic, [StringComparison]::Ordinal)) {
            throw 'The validator did not refuse incompatible local and revision arguments at entry.'
        }
    }
    $arrEmptyRevisionCases = @(
        @{ Arguments = @('-InputRevision', '')
            Diagnostic = 'InputRevision requires a nonempty full lowercase commit hash when supplied.' }
        @{ Arguments = @('-InputRevision', $strLocalAuthorizedBase, '-PublishedBaselineRevision', '')
            Diagnostic = 'PublishedBaselineRevision requires a nonempty full lowercase commit hash when supplied.' }
        @{ Arguments = @('-InputRevision', '', '-PublishedBaselineRevision', $strLocalAuthorizedBase)
            Diagnostic = 'An exact published baseline requires an exact input commit.' }
        @{ Arguments = @('-SelfTest', '-MetadataClassificationOnly')
            Diagnostic = 'MetadataClassificationOnly requires exact B/H endpoints and cannot run with SelfTest.' }
        @{ Arguments = @('-SelfTest', '-FinalizeMetadataNow')
            Diagnostic = 'FinalizeMetadataNow requires exact B/H endpoints and cannot run with other modes.' }
        @{ Arguments = @('-SelfTest', '-ProposedPolicy')
            Diagnostic = 'ProposedPolicy requires distinct nonzero exact B/H endpoints and cannot combine other modes.' }
    )
    foreach ($objEmptyRevision in $arrEmptyRevisionCases) {
        $objRejectedRevision = & $InvokeChecker -Argument $objEmptyRevision.Arguments `
            -Clock $FixtureUtcNow -Checker $ValidatorPath -RequireLocal $false -LocalBaseProbe $true
        if ($objRejectedRevision.ExitCode -eq 0 -or -not $objRejectedRevision.Output.Contains(
                $objEmptyRevision.Diagnostic, [StringComparison]::Ordinal)) {
            throw 'The validator accepted an invalid mode or changed its exact diagnostic.'
        }
    }
    $strStopDiagnostic = "$strLocalStopRelativePath must place one document-level metadata list"
    $strRevisionDiagnostic = 'STYLE_GUIDE.md Version revision must be exactly 0 when a published-baseline'
    $objLocalHead = & $InvokeChecker -Argument $arrLocalBaseArguments -Clock $FixtureUtcNow `
        -Checker $ValidatorPath -RequireLocal $true -LocalBaseProbe $true
    if ($objLocalHead.ExitCode -eq 0 -or
        -not $objLocalHead.Output.Contains($strStopDiagnostic, [StringComparison]::Ordinal) -or
        $objLocalHead.Output.Contains($strRevisionDiagnostic, [StringComparison]::Ordinal)) {
        throw "Default local metadata baseline did not match HEAD: $($objLocalHead.Output)"
    }

    Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $FixtureRoot -Path $strLocalManifestPath `
        -Bytes ($objLocalUtf8.GetBytes($strLocalActivatedManifest)) -ReplaceExisting
    & git -C $FixtureRoot -c core.autocrlf=false add -- .github/document-metadata-classification.json
    if ($LASTEXITCODE -ne 0) {
        throw 'Local classification fixture staging failed.'
    }
    $strClassificationDiagnostic = "unauthenticated metadata exemption: $strLocalClassificationSubject."
    $objLocalHead = & $InvokeChecker -Argument $arrLocalBaseArguments -Clock $FixtureUtcNow `
        -Checker $ValidatorPath -RequireLocal $false -LocalBaseProbe $true
    if ($objLocalHead.ExitCode -eq 0 -or
        -not $objLocalHead.Output.Contains($strClassificationDiagnostic, [StringComparison]::Ordinal)) {
        throw "Default local classification baseline did not match HEAD: $($objLocalHead.Output)"
    }
    $objDetachedOverride = & $InvokeChecker -Argument $arrLocalBaseArguments -Clock $FixtureUtcNow `
        -Checker $ValidatorPath -RequireLocal $false -LocalBaseProbe $true `
        -LocalPullRequestBase $strLocalAuthorizedBase
    if ($objDetachedOverride.ExitCode -eq 0 -or -not $objDetachedOverride.Output.Contains(
            'The local PR-base revision requires a checked-out local branch.', [StringComparison]::Ordinal)) {
        throw 'A valid ancestor override was not rejected on the detached checkout.'
    }
    & git -C $FixtureRoot -c "core.hooksPath=$HooksPath" checkout --quiet -b local-pr-base-fixture
    if ($LASTEXITCODE -ne 0) {
        throw 'Could not create the checked-out branch for the local PR-base fixture.'
    }
    foreach ($strExplicitLocalBase in @($strLocalAuthorizedBase, $strLocalExemptBase)) {
        $objLocalBase = & $InvokeChecker -Argument $arrLocalBaseArguments -Clock $FixtureUtcNow `
            -Checker $ValidatorPath -RequireLocal $true -LocalBaseProbe $true `
            -LocalPullRequestBase $strExplicitLocalBase
        if ($objLocalBase.ExitCode -eq 0 -or
            -not $objLocalBase.Output.Contains($strStopDiagnostic, [StringComparison]::Ordinal) -or
            -not $objLocalBase.Output.Contains($strRevisionDiagnostic, [StringComparison]::Ordinal) -or
            $objLocalBase.Output.Contains($strLocalNewRelativePath, [StringComparison]::Ordinal)) {
            throw "Explicit local PR base missed a dispatch contract: $($objLocalBase.Output)"
        }
    }
    $strLocalNewInvalid = $strLocalNewDocument.Replace(
        "$strLocalNewVersionBuild.0", "$strLocalNewVersionBuild.7")
    Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $FixtureRoot -Path $strLocalNewPath `
        -Bytes ($objLocalUtf8.GetBytes($strLocalNewInvalid)) -ReplaceExisting
    & git -C $FixtureRoot -c core.autocrlf=false add -- $strLocalNewRelativePath
    if ($LASTEXITCODE -ne 0) {
        throw 'The invalid new-document fixture could not be staged.'
    }
    $objLocalNew = & $InvokeChecker -Argument $arrLocalBaseArguments -Clock $FixtureUtcNow `
        -Checker $ValidatorPath -RequireLocal $true -LocalBaseProbe $true `
        -LocalPullRequestBase $strLocalAuthorizedBase
    $strNewDiagnostic = "$strLocalNewRelativePath Version revision must be exactly 0 " +
        'when no published baseline exists.'
    if ($objLocalNew.ExitCode -eq 0 -or
        -not $objLocalNew.Output.Contains($strNewDiagnostic, [StringComparison]::Ordinal)) {
        throw "The real local SelfTest accepted a nonzero initial revision: $($objLocalNew.Output)"
    }

    # The classification is now committed and unchanged in the staged index.
    # It still differs from the authorized PR base and must match staged bytes.
    & git -C $FixtureRoot -c "core.hooksPath=$HooksPath" -c core.autocrlf=false `
        -c 'user.name=Agent instruction fixture' -c 'user.email=fixture@example.invalid' `
        -c commit.gpgsign=false commit --quiet --only -m 'Commit local classification fixture' -- `
        .github/document-metadata-classification.json
    if ($LASTEXITCODE -ne 0) {
        throw 'Could not commit the selected classification fixture.'
    }
    $strClassificationRelativePath = '.github/document-metadata-classification.json'
    $strHeadClassificationBlob = & git -C $FixtureRoot rev-parse "HEAD:$strClassificationRelativePath"
    if ($LASTEXITCODE -ne 0) {
        throw 'Could not read the committed classification fixture object.'
    }
    $strBaseClassificationBlob = & git -C $FixtureRoot rev-parse "${strLocalAuthorizedBase}:$strClassificationRelativePath"
    if ($LASTEXITCODE -ne 0 -or $strHeadClassificationBlob -ceq $strBaseClassificationBlob) {
        throw 'The committed classification fixture must differ from the explicit PR base.'
    }
    $strStagedClassificationBlob = & git -C $FixtureRoot rev-parse ":$strClassificationRelativePath"
    if ($LASTEXITCODE -ne 0 -or $strHeadClassificationBlob -cne $strStagedClassificationBlob) {
        throw 'The committed classification fixture is unexpectedly selected against HEAD.'
    }

    $arrStagedClassificationTestArguments = @('-SelfTest', '-RequireStagedInputMatch')
    Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $FixtureRoot -Path $strLocalManifestPath `
        -Bytes ($objLocalUtf8.GetBytes($strOriginalLocalManifest)) -ReplaceExisting
    $objClassificationMismatch = & $InvokeChecker -Argument $arrStagedClassificationTestArguments `
        -Clock $FixtureUtcNow -Checker $ValidatorPath -RequireLocal $false -LocalBaseProbe $true `
        -LocalPullRequestBase $strLocalAuthorizedBase
    $strStagedMatchDiagnostic = "$strClassificationRelativePath worktree content must match its staged Git index blob."
    $strExactCheckoutBase = Resolve-GitCommitRevision -RepositoryRootPath $FixtureRoot -Revision 'HEAD' -ErrorAction Stop
    $objEqualBaseMismatch = & $InvokeChecker -Argument $arrStagedClassificationTestArguments `
        -Clock $FixtureUtcNow -Checker $ValidatorPath -RequireLocal $false -LocalBaseProbe $true `
        -LocalPullRequestBase $strExactCheckoutBase
    $objNoOverrideMismatch = & $InvokeChecker -Argument $arrStagedClassificationTestArguments `
        -Clock $FixtureUtcNow -Checker $ValidatorPath -RequireLocal $false -LocalBaseProbe $true
    foreach ($objManifestDrift in @($objEqualBaseMismatch, $objNoOverrideMismatch)) {
        if ($objManifestDrift.ExitCode -eq 0 -or -not $objManifestDrift.Output.Contains(
                $strStagedMatchDiagnostic, [StringComparison]::Ordinal)) {
            throw "Staged SelfTest accepted classification worktree drift with equal base and index: $($objManifestDrift.Output)"
        }
    }
    if ($objClassificationMismatch.ExitCode -eq 0 -or -not $objClassificationMismatch.Output.Contains(
            $strStagedMatchDiagnostic, [StringComparison]::Ordinal)) {
        throw "PR-base SelfTest missed committed classification worktree drift: $($objClassificationMismatch.Output)"
    }

    Write-ProtectedAuthorFixtureFile -ErrorAction Stop -FixtureRoot $FixtureRoot -Path $strLocalManifestPath `
        -Bytes ($objLocalUtf8.GetBytes($strLocalActivatedManifest)) -ReplaceExisting
    $objClassificationRestored = & $InvokeChecker -Argument $arrStagedClassificationTestArguments `
        -Clock $FixtureUtcNow -Checker $ValidatorPath -RequireLocal $true -LocalBaseProbe $true `
        -LocalPullRequestBase $strLocalAuthorizedBase
    if ($objClassificationRestored.ExitCode -eq 0 -or -not $objClassificationRestored.Output.Contains(
            $strNewDiagnostic, [StringComparison]::Ordinal) -or $objClassificationRestored.Output.Contains(
            $strStagedMatchDiagnostic, [StringComparison]::Ordinal)) {
        throw "PR-base SelfTest did not accept restored staged classification bytes: $($objClassificationRestored.Output)"
    }
}

function Assert-DocumentMetadataPlacementSelfTest {
    # .SYNOPSIS
    # Tests policy placement and optional-Version transitions.
    #
    # .DESCRIPTION
    # Uses actual bounded Markdown parsing and published transition helpers.
    # Checks available exact-checkout documents and their input-size bounds.
    # Historical native-baseline comparisons are separate acceptance evidence.
    #
    # .PARAMETER RepositoryRootPath
    # The trusted repository containing the available exact checkout objects.
    #
    # .PARAMETER SourceCheckoutRevision
    # The exact checkout commit captured by the parent validator. If omitted,
    # the standalone fixture captures its current checkout before reading it.
    #
    # .PARAMETER MaximumMetadataUtcDate
    # The captured current validation date in yyyy-MM-dd format.
    #
    # .EXAMPLE
    # Assert-DocumentMetadataPlacementSelfTest -RepositoryRootPath $strRoot `
    #     -MaximumMetadataUtcDate $strCurrentUtcDate
    #
    # # Writes no output when exact-checkout metadata and size checks pass.
    # # Throws if placement, published comparison, or input-size checks fail.
    #
    # .EXAMPLE
    # $arrPlacementOutput = @(Assert-DocumentMetadataPlacementSelfTest -RepositoryRootPath $strRoot -MaximumMetadataUtcDate $strCurrentUtcDate)
    # $arrPlacementOutput.Count
    #
    # # Returns 0 when the local checkout metadata placement and optional-version controls pass.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. Throws when a contract fixture fails.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.1.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][string] $RepositoryRootPath,
        [Parameter(Mandatory)][string] $MaximumMetadataUtcDate,
        [Parameter()][ValidatePattern('\A[0-9a-f]{40}\z')][string] $SourceCheckoutRevision
    )

    $strFields = "- **Status:** Active`n- **Owner:** Maintainers`n- **Last Updated:** $MaximumMetadataUtcDate`n- **Scope:** Procedure.`n"
    $strVersion = '**Version:** 1.0.' + $MaximumMetadataUtcDate.Replace('-', '') + '.0'
    $strDirect = "# Procedure`n`n$strFields"
    $strHeaded = "# Procedure`n`n## Metadata`n`n$strFields"
    $strVersionedDirect = "# Procedure`n`n$strVersion`n`n$strFields"
    $strVersionedHeaded = "# Procedure`n`n$strVersion`n`n## Metadata`n`n$strFields"
    $strFrontMatter = "---`ntitle: Procedure`n---`n"
    foreach ($objPlacementFixture in @(
            [pscustomobject]@{ Name = 'direct list'; Content = $strDirect; Version = $false },
            [pscustomobject]@{ Name = 'headed list'; Content = $strHeaded; Version = $false },
            [pscustomobject]@{ Name = 'required Version direct'; Content = $strVersionedDirect; Version = $true },
            [pscustomobject]@{ Name = 'required Version headed'; Content = $strVersionedHeaded; Version = $true },
            [pscustomobject]@{ Name = 'optional Version direct'; Content = $strVersionedDirect; Version = $false },
            [pscustomobject]@{ Name = 'optional Version headed'; Content = $strVersionedHeaded; Version = $false },
            [pscustomobject]@{ Name = 'no H1 body start'; Content = $strFields; Version = $false },
            [pscustomobject]@{ Name = 'frontmatter title fallback'; Content = $strFrontMatter + $strFields; Version = $false },
            [pscustomobject]@{ Name = 'leading directive fallback'; Content = $strFrontMatter + "<!-- markdownlint-disable MD013 -->`n`n" + $strFields; Version = $false },
            [pscustomobject]@{ Name = 'late H1 fallback'; Content = $strFields + ("`n" * 30) + '# Late title'; Version = $false },
            [pscustomobject]@{ Name = 'H1 body line 30 direct'; Content = $strFrontMatter + ("`n" * 29) + $strDirect; Version = $false },
            [pscustomobject]@{ Name = 'H1 body line 30 headed'; Content = ("`n" * 29) + $strHeaded; Version = $false },
            [pscustomobject]@{ Name = 'H1 body line 30 Version'; Content = ("`n" * 29) + $strVersionedHeaded; Version = $true },
            [pscustomobject]@{ Name = 'later body Version prose'; Content = $strHeaded + "`n## Procedure`n`n**Version:** 2.0.0`n"; Version = $false },
            [pscustomobject]@{ Name = 'late H1 body examples'; Content = $strFields + ("`n" * 30) + "# Late title`n`n$strFields`n`n**Version:** 2.0.0`n"; Version = $false },
            [pscustomobject]@{ Name = 'later body field examples'; Content = $strHeaded + "`n## Body examples`n`n$strFields"; Version = $false },
            [pscustomobject]@{ Name = 'fields beyond line 30'; Content = $strHeaded.Replace($strFields, ("`n" * 40) + $strFields); Version = $false }
        )) {
        $objContext = Get-DocumentMetadataContext -Content $objPlacementFixture.Content `
            -RequiresVersion $objPlacementFixture.Version
        if ($null -ne $objContext.Failure) {
            throw "Valid placement rejected ($($objPlacementFixture.Name)): $($objContext.Failure)"
        }
        if ($objPlacementFixture.Name -like 'optional Version*' -and
            (-not [string]::Equals($objContext.VersionDate, $MaximumMetadataUtcDate.Replace('-', ''),
                    [StringComparison]::Ordinal) -or
                $objContext.VersionLineIndex -lt 0)) {
            throw 'Optional Version was accepted but ignored.'
        }
    }
    $strFence = '```'
    foreach ($objInvalidPlacement in @(
            [pscustomobject]@{ Name = 'intervening prose'; Content = $strDirect.Replace($strFields, "Prose.`n`n$strFields"); Failure = 'must place' },
            [pscustomobject]@{ Name = 'intervening prose after Version'; Content = $strVersionedHeaded.Replace('## Metadata', "Prose.`n`n## Metadata"); Failure = 'must place' },
            [pscustomobject]@{ Name = 'earlier H2'; Content = $strHeaded.Replace('## Metadata', "## Earlier`n`n## Metadata"); Failure = 'must place' },
            [pscustomobject]@{ Name = 'duplicate section'; Content = $strHeaded + "`n## Metadata`n`n$strFields"; Failure = 'must place' },
            [pscustomobject]@{ Name = 'duplicate direct blocks'; Content = $strDirect + "`nProse.`n`n$strFields"; Failure = 'one exact top-level Status' },
            [pscustomobject]@{ Name = 'mixed direct and section'; Content = $strDirect + "`n## Metadata`n`n$strFields"; Failure = 'must place' },
            [pscustomobject]@{ Name = 'duplicate field'; Content = $strDirect.Replace('- **Owner:** Maintainers', "- **Owner:** Maintainers`n- **Owner:** Other"); Failure = 'one exact top-level Owner' },
            [pscustomobject]@{ Name = 'nested fields'; Content = "# Procedure`n`n- Wrapper`n" + ($strFields -replace '(?m)^', '  '); Failure = 'one exact top-level Status' },
            [pscustomobject]@{ Name = 'quoted fields'; Content = "# Procedure`n`n" + ($strFields -replace '(?m)^', '> '); Failure = 'must place' },
            [pscustomobject]@{ Name = 'fenced fields'; Content = "# Procedure`n`n$strFence`n$strFields$strFence"; Failure = 'must place' },
            [pscustomobject]@{ Name = 'mixed fake field'; Content = $strDirect.Replace('- **Owner:** Maintainers', '> - **Owner:** Maintainers'); Failure = 'one exact top-level Owner' },
            [pscustomobject]@{ Name = 'invalid status'; Content = $strDirect.Replace('Status:** Active', 'Status:** Unknown'); Failure = 'one exact top-level Status' },
            [pscustomobject]@{ Name = 'unclosed front matter'; Content = "---`ntitle: Procedure`n" + $strDirect; Failure = 'close leading YAML' },
            [pscustomobject]@{ Name = 'Version misplaced within header'; Content = $strDirect + "`n$strVersion`n"; Failure = 'Version paragraph' },
            [pscustomobject]@{ Name = 'malformed optional Version'; Content = $strVersionedDirect.Replace($strVersion, '**Version:** invalid'); Failure = 'Version paragraph' },
            [pscustomobject]@{ Name = 'duplicate optional Version'; Content = $strVersionedDirect.Replace($strVersion, "$strVersion`n`n$strVersion"); Failure = 'Version paragraph' },
            [pscustomobject]@{ Name = 'Version outside early H1'; Content = $strVersion + "`n`n" + $strFields; Failure = 'Version paragraph' },
            [pscustomobject]@{ Name = 'nonleading directive prose'; Content = "Intro.`n`n<!-- markdownlint-disable MD013 -->`n`n$strFields"; Failure = 'must place' }
        )) {
        $objContext = Get-DocumentMetadataContext -Content $objInvalidPlacement.Content -RequiresVersion $false
        if ($null -eq $objContext.Failure -or $objContext.Failure -notmatch $objInvalidPlacement.Failure) {
            throw "Invalid placement not rejected at intended boundary ($($objInvalidPlacement.Name)): $($objContext.Failure)"
        }
    }
    $strPriorDate = [DateTime]::ParseExact($MaximumMetadataUtcDate, 'yyyy-MM-dd',
        [Globalization.CultureInfo]::InvariantCulture).AddDays(-1).ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
    $strEarlierDate = [DateTime]::ParseExact($strPriorDate, 'yyyy-MM-dd',
        [Globalization.CultureInfo]::InvariantCulture).AddDays(-1).ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
    $strPriorUnversioned = $strDirect.Replace($MaximumMetadataUtcDate, $strPriorDate)
    $strPriorVersioned = $strVersionedDirect.Replace($MaximumMetadataUtcDate, $strPriorDate).
        Replace($MaximumMetadataUtcDate.Replace('-', ''), $strPriorDate.Replace('-', ''))
    foreach ($objTransitionFixture in @(
            [pscustomobject]@{ Name = 'new optional tuple'; Current = $strVersionedDirect; Parent = $strPriorUnversioned; Failure = '' },
            [pscustomobject]@{ Name = 'same-day new optional tuple'; Current = $strVersionedDirect; Parent = $strDirect; Failure = '' },
            [pscustomobject]@{ Name = 'optional tuple nonzero introduction'; Current = $strVersionedDirect.Replace($strVersion, ($strVersion -replace '\.0$', '.1'));  Parent = $strPriorUnversioned; Failure = 'revision must be exactly 0' },
            [pscustomobject]@{ Name = 'optional date mismatch'; Current = $strVersionedDirect.Replace($strVersion, $strVersion.Replace($MaximumMetadataUtcDate.Replace('-', ''), $strPriorDate.Replace('-', ''))); Parent = $strPriorUnversioned; Failure = 'matching calendar date' },
            [pscustomobject]@{ Name = 'backward introduction'; Current = $strVersionedDirect.Replace($MaximumMetadataUtcDate, $strEarlierDate).Replace($MaximumMetadataUtcDate.Replace('-', ''), $strEarlierDate.Replace('-', '')); Parent = $strPriorUnversioned; Failure = 'must not move backward' },
            [pscustomobject]@{ Name = 'invalid governed parent introduction'; Current = $strVersionedDirect; Parent = '# Invalid parent'; Failure = 'The parent of' },
            [pscustomobject]@{ Name = 'invalid parent calendar introduction'; Current = $strVersionedDirect; Parent = $strPriorUnversioned.Replace($strPriorDate, '2026-99-99'); Failure = 'parent.*calendar date' },
            [pscustomobject]@{ Name = 'old optional tuple new date'; Current = $strVersionedDirect; Parent = $strPriorVersioned; Failure = '' },
            [pscustomobject]@{ Name = 'same tuple rendered change no increment'; Current = $strVersionedDirect + "`nChanged prose.`n"; Parent = $strVersionedDirect; Failure = 'revision must be exactly 1' },
            [pscustomobject]@{ Name = 'same tuple proper increment'; Current = $strVersionedDirect.Replace($strVersion, ($strVersion -replace '\.0$', '.1')) + "`nChanged prose.`n"; Parent = $strVersionedDirect; Failure = '' },
            [pscustomobject]@{ Name = 'optional removal'; Current = $strDirect; Parent = $strPriorVersioned; Failure = '' },
            [pscustomobject]@{ Name = 'optional removal backward date'; Current = $strDirect.Replace($MaximumMetadataUtcDate, $strEarlierDate); Parent = $strPriorVersioned; Failure = 'must not move backward' },
            [pscustomobject]@{ Name = 'invalid optional parent removal'; Current = $strDirect; Parent = $strPriorVersioned.Replace($strPriorDate.Replace('-', ''), '20269999'); Failure = 'parent.*matching calendar date' },
            [pscustomobject]@{ Name = 'invalid optional integer'; Current = $strVersionedDirect.Replace('1.0.', '999999999999999999999999.0.'); Parent = $null; Failure = '64-bit' },
            [pscustomobject]@{ Name = 'invalid optional calendar'; Current = $strVersionedDirect.Replace($MaximumMetadataUtcDate, '2026-02-30').Replace($MaximumMetadataUtcDate.Replace('-', ''), '20260230'); Parent = $null; Failure = 'calendar date' },
            [pscustomobject]@{ Name = 'stale optional new document'; Current = $strPriorVersioned; Parent = $null; Failure = 'Last Updated must be' }
        )) {
        $arrFailures = @(Get-PublishedEndpointLastUpdatedFailure -Name $objTransitionFixture.Name `
                -CurrentContent $objTransitionFixture.Current -BaseContent $objTransitionFixture.Parent `
                -TrustedEventUtcDate $MaximumMetadataUtcDate -RequireCurrentMaximumDateForRenderedChange $true)
        if (($objTransitionFixture.Failure -eq '' -and $arrFailures.Count -ne 0) -or
            ($objTransitionFixture.Failure -ne '' -and -not ($arrFailures -match $objTransitionFixture.Failure))) {
            throw "Optional Version transition failed ($($objTransitionFixture.Name)): $($arrFailures -join '; ')"
        }
    }
    if (-not (@(Get-PublishedEndpointMetadataFailure -Name 'required-removal' `
            -CurrentContent $strDirect -ParentContent $strVersionedDirect -ExpectedUtcDate $MaximumMetadataUtcDate `
            -IsNewDocumentTransition $false) -match 'Version paragraph')) {
        throw 'A required Version could be removed.'
    }
    $strCheckoutRevision = if ([string]::IsNullOrEmpty($SourceCheckoutRevision)) {
        Resolve-GitCommitRevision -RepositoryRootPath $RepositoryRootPath -Revision 'HEAD'
    } else {
        $SourceCheckoutRevision
    }
    foreach ($strCheckoutPath in @('.claude/commands/review-loop.md', 'docs/ISSUE_EVALUATION_PROMPT.md', 'docs/dependency-maintenance.md', '.github/instructions/docs.instructions.md')) {
        $strCheckoutContent = Read-GitRevisionText -RepositoryRootPath $RepositoryRootPath `
            -Revision $strCheckoutRevision -RepositoryRelativePath $strCheckoutPath `
            -MaximumBytes 196608 -RequireRegularFile
        $boolOversizedCheckoutRejected = $false
        try {
            $null = Read-GitRevisionText -ErrorAction Stop -RepositoryRootPath $RepositoryRootPath `
                -Revision $strCheckoutRevision -RepositoryRelativePath $strCheckoutPath `
                -MaximumBytes 8 -RequireRegularFile
        } catch {
            if ($_.Exception.Message -notmatch 'must not exceed 8 bytes') {
                throw
            }
            $boolOversizedCheckoutRejected = $true
        }
        if (-not $boolOversizedCheckoutRejected) {
            throw 'An oversized governed document passed its input bound.'
        }
        $arrFailures = @(Get-PublishedEndpointLastUpdatedFailure -Name $strCheckoutPath `
                -CurrentContent $strCheckoutContent -BaseContent $strCheckoutContent -TrustedEventUtcDate '')
        if ($arrFailures.Count -ne 0 -or
            (Test-InitialMetadataCoveragePath -HasTrustedBaselineManifest $false -RepositoryRelativePath $strCheckoutPath)) {
            throw "An available-checkout document failed ordinary comparison: $strCheckoutPath; $($arrFailures -join '; ')"
        }
    }
}

$arrDeclaredOutputTypes = @($MyInvocation.MyCommand.OutputType.Name)
if ($arrDeclaredOutputTypes.Count -ne 1 -or
    -not [string]::Equals($arrDeclaredOutputTypes[0], 'System.Void', [StringComparison]::Ordinal)) {
    throw 'The extracted self-test must declare one void output contract.'
}
$script:strMaximumMetadataUtcDate = $MaximumMetadataUtcDate
function Assert-OptionalMetadataSelfTest {
    # .SYNOPSIS
    # Checks optional header intent and retained metadata transitions.
    #
    # .DESCRIPTION
    # Uses the production parser and metadata helpers. Intent selects strict
    # validation even when fields are malformed; examples remain non-operative.
    #
    # .PARAMETER MaximumMetadataUtcDate
    # The captured latest UTC date used by the validator.
    #
    # .EXAMPLE
    # Assert-OptionalMetadataSelfTest -MaximumMetadataUtcDate $strDate
    #
    # # Runs optional metadata positive and negative controls.
    #
    # .EXAMPLE
    # $hashtableArguments = @{ MaximumMetadataUtcDate = '2026-10-03' }
    # Assert-OptionalMetadataSelfTest @hashtableArguments
    #
    # # With a matching validator clock, writes no output after checking that a
    # # malformed prior header still produces a diagnostic.
    #
    # .INPUTS
    # None. This function does not accept pipeline input.
    #
    # .OUTPUTS
    # None. Failed controls throw.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.1.20261230.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param([Parameter(Mandatory)][string] $MaximumMetadataUtcDate)

    $objDate = [DateTime]::ParseExact($MaximumMetadataUtcDate, 'yyyy-MM-dd',
        [Globalization.CultureInfo]::InvariantCulture)
    $strPriorDate = $objDate.AddDays(-1).ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
    $strFutureDate = $objDate.AddDays(1).ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
    $strFields = "- **Status:** Active`n- **Owner:** Fixture`n- **Last Updated:** $MaximumMetadataUtcDate`n- **Scope:** Optional metadata.`n"
    $strDirect = "# Reader`n`n$strFields`n## Content`n`nCurrent text.`n"
    $strVersion = '**Version:** 1.0.' + $MaximumMetadataUtcDate.Replace('-', '') + '.0'
    $strVersioned = $strDirect.Replace("# Reader`n", "# Reader`n`n$strVersion`n")
    $strComposedAccent = [string][char]0x00E9
    $strDecomposedAccent = 'e' + [char]0x0301
    $strOrdinalBase = $strDirect.Replace($MaximumMetadataUtcDate, $strPriorDate).
        Replace('Current text.', $strComposedAccent + '.')
    $strOrdinalCurrent = $strOrdinalBase.Replace($strComposedAccent, $strDecomposedAccent)
    $arrOrdinalDateFailures = @(Get-PublishedEndpointLastUpdatedFailure -Name 'ordinal.md' `
            -CurrentContent $strOrdinalCurrent -BaseContent $strOrdinalBase `
            -TrustedEventUtcDate $MaximumMetadataUtcDate)
    if ($arrOrdinalDateFailures.Count -ne 1 -or
        $arrOrdinalDateFailures[0] -notmatch 'after the current event input changes rendered content') {
        throw 'The metadata date check did not detect ordinally distinct rendered text.'
    }

    $strOrdinalVersion = $strVersion.Replace(
        $MaximumMetadataUtcDate.Replace('-', ''), $strPriorDate.Replace('-', ''))
    $strOrdinalVersionedBase = $strOrdinalBase.Replace(
        "# Reader`n", "# Reader`n`n$strOrdinalVersion`n`n")
    $strOrdinalVersionedCurrent = $strOrdinalVersionedBase.Replace(
        $strComposedAccent, $strDecomposedAccent)
    $arrOrdinalRevisionFailures = @(Get-PublishedEndpointMetadataFailure -Name 'ordinal.md' `
            -CurrentContent $strOrdinalVersionedCurrent `
            -ParentContent $strOrdinalVersionedBase -ExpectedUtcDate '' -IsNewDocumentTransition $false `
            -RequireExpectedUtcDateForRenderedChange $false)
    if ($arrOrdinalRevisionFailures.Count -ne 1 -or
        $arrOrdinalRevisionFailures[0] -notmatch 'Version revision must be exactly 1') {
        throw 'The metadata revision check did not detect ordinally distinct rendered text.'
    }
    $listIntentCases = [Collections.Generic.List[hashtable]]::new()
    $listIntentCases.AddRange([hashtable[]]@(
        @{ Name = 'direct'; Content = $strDirect; Expected = $true },
        @{ Name = 'headed'; Content = $strDirect.Replace('- **Status:', "## Metadata`n`n- **Status:"); Expected = $true },
        @{ Name = 'optional version'; Content = $strVersioned; Expected = $true },
        @{ Name = 'missing fields'; Content = "# Reader`n`n## Metadata`n"; Expected = $true },
        @{ Name = 'malformed status'; Content = $strDirect.Replace('Status:** Active', 'Status:** Broken'); Expected = $true },
        @{ Name = 'malformed emphasis'; Content = "# Reader`n`n- **Owner** Fixture`n"; Expected = $true },
        @{ Name = 'wrong placement'; Content = $strDirect.Replace("# Reader`n", "# Reader`n`nIntervening prose.`n"); Expected = $true },
        @{ Name = 'direct before early title'; Content = $strFields + "`n# Reader`n`nBody.`n"; Expected = $true },
        @{ Name = 'headed before early title'; Content = "## Metadata`n`n$strFields`n# Reader`n`nBody.`n"; Expected = $true },
        @{ Name = 'malformed section before early title'; Content = "### Metadata`n`n# Reader`n`nBody.`n"; Expected = $true },
        @{ Name = 'quoted before early title'; Content = "> - **Status:** Active`n`n# Reader`n`nBody.`n"; Expected = $false },
        @{ Name = 'Metadata title without fields'; Content = "# Metadata`n`nReader overview.`n"; Expected = $false },
        @{ Name = 'Metadata title with fields'; Content = $strDirect.Replace('# Reader', '# Metadata'); Expected = $true },
        @{ Name = 'late Metadata title without fields'; Content = ("`n" * 31) + '# Metadata'; Expected = $false },
        @{ Name = 'late Metadata title with fallback fields'; Content = $strFields + ("`n" * 31) + '# Metadata'; Expected = $true },
        @{ Name = 'Version title without fields'; Content = "# Version`n`nReader overview.`n"; Expected = $false },
        @{ Name = 'Version title with fields'; Content = $strDirect.Replace('# Reader', '# Version'); Expected = $true },
        @{ Name = 'plain Version paragraph'; Content = "# Reader`n`nVersion: malformed`n"; Expected = $true },
        @{ Name = 'Version paragraph before title'; Content = "$strVersion`n`n# Reader`n"; Expected = $true },
        @{ Name = 'Metadata example after ordinary section'; Content = "# Reader`n`n## Examples`n`n### Metadata`n`n$strFields"; Expected = $false },
        @{ Name = 'later peer Metadata'; Content = "# Reader`n`n## Intro`n`nText.`n`n## Metadata`n`n$strFields"; Expected = $true },
        @{ Name = 'later peer missing fields'; Content = "# Reader`n`n## Intro`n`n## Metadata`n"; Expected = $true },
        @{ Name = 'later peer malformed fields'; Content = "# Reader`n`n## Intro`n`n## Metadata`n`n- **Status:** Broken`n- **Last Updated:** 2026-99-99`n"; Expected = $true },
        @{ Name = 'later peer stale fields'; Content = "# Reader`n`n## Intro`n`n## Metadata`n`n" + $strFields.Replace($MaximumMetadataUtcDate, $strPriorDate); Expected = $true },
        @{ Name = 'later peer after several sections'; Content = "# Reader`n`n## One`n`n### Detail`n`n## Two`n`n## Metadata`n`n$strFields"; Expected = $true },
        @{ Name = 'later peer before early title'; Content = "## Intro`n`n## Metadata`n`n$strFields`n# Reader`n"; Expected = $true },
        @{ Name = 'later peer fallback'; Content = "Overview.`n`n## Intro`n`n## Metadata`n`n$strFields"; Expected = $true },
        @{ Name = 'later peer setext'; Content = "# Reader`n`n## Intro`n`nMetadata`n--------`n`n$strFields"; Expected = $true },
        @{ Name = 'later noncanonical peer'; Content = "# Reader`n`n## Intro`n`n## metadata:`n`n$strFields"; Expected = $true },
        @{ Name = 'later quoted peer'; Content = "# Reader`n`n## Examples`n`n> ## Metadata`n> - **Status:** Broken`n"; Expected = $false },
        @{ Name = 'later fenced peer'; Content = "# Reader`n`n## Examples`n`n~~~~markdown`n## Metadata`n$strFields~~~~`n"; Expected = $false },
        @{ Name = 'later list-nested peer'; Content = "# Reader`n`n## Examples`n`n- Example:`n`n  ## Metadata`n`n  - **Status:** Broken`n"; Expected = $false },
        @{ Name = 'later HTML peer'; Content = "# Reader`n`n## Examples`n`n<div>`n## Metadata`n$strFields</div>`n"; Expected = $false },
        @{ Name = 'frontmatter peer'; Content = "---`n## Metadata`n---`n# Reader`n`nNo header.`n"; Expected = $false },
        @{ Name = 'later Metadata H1'; Content = "# Reader`n`n## Examples`n`n# Metadata`n"; Expected = $false },
        @{ Name = 'no H1 fallback'; Content = $strFields; Expected = $true },
        @{ Name = 'directive fallback'; Content = "<!-- markdownlint-disable MD013 -->`n`n$strFields"; Expected = $true },
        @{ Name = 'late H1 fallback'; Content = $strFields + ("`n" * 31) + '# Late title'; Expected = $true },
        @{ Name = 'no header'; Content = "# Reader`n`nGetting started.`n"; Expected = $false },
        @{ Name = 'generic labels'; Content = "# Reader`n`n- Owner: project team`n- Scope: user examples`n"; Expected = $false },
        @{ Name = 'fenced'; Content = "# Reader`n`n~~~~markdown`n$strFields~~~~`n"; Expected = $false },
        @{ Name = 'quoted'; Content = "# Reader`n`n" + (($strFields.TrimEnd() -split "`n" | ForEach-Object {
            '> ' + $_
        }) -join "`n"); Expected = $false },
        @{ Name = 'front matter'; Content = "---`n$strFields---`n# Reader`n`nNo header.`n"; Expected = $false },
        @{ Name = 'unclosed marked front matter'; Content = "---`n$strFields"; Expected = $true },
        @{ Name = 'example section'; Content = "# Reader`n`n## Example`n`n$strFields"; Expected = $false },
        @{ Name = 'inline code'; Content = '# Reader' + "`n`n- ``**Status:** Active```n"; Expected = $false },
        @{ Name = 'HTML example'; Content = "# Reader`n`n<div>`n$strFields</div>`n"; Expected = $false }
    ))
    foreach ($strLabel in @('Owner', 'Scope', 'OWNER', 'sCoPe')) {
        foreach ($strSpace in @(' ', '  ', "`t")) {
            $strMarker = "- **$strLabel${strSpace}:** Fixture"
            $listIntentCases.Add(@{ Name = "spaced emphasized $strLabel"; Content = "# Reader`n`n$strMarker`n"; Expected = $true })
            $listIntentCases.Add(@{ Name = "quoted spaced $strLabel"; Content = "# Reader`n`n> $strMarker`n"; Expected = $false })
            $listIntentCases.Add(@{ Name = "fenced spaced $strLabel"; Content = "# Reader`n`n~~~~markdown`n$strMarker`n~~~~`n"; Expected = $false })
            $listIntentCases.Add(@{ Name = "generic spaced $strLabel"; Content = "# Reader`n`n- $strLabel${strSpace}: prose`n"; Expected = $false })
        }
    }
    foreach ($strLineEnding in @([string][char]10, [string]([char]13 + [string][char]10), [string][char]13)) {
        # The published raw fallback advances its start anchor on LF.
        $boolPublishedLineBreak = $strLineEnding.Contains([char]10)
        $arrUnclosedIntentCases = @(
            @{ Marker = '**Version:** 1.0.20200101.0'; Expected = $boolPublishedLineBreak },
            @{ Marker = '**VERSION :** 1.0.20200101.0'; Expected = $false },
            @{ Marker = 'Version : 1.0.20200101.0'; Expected = $false },
            @{ Marker = '## Metadata'; Expected = $boolPublishedLineBreak },
            @{ Marker = '## Metadata: ##'; Expected = $boolPublishedLineBreak },
            @{ Marker = '- **Owner :** Fixture'; Expected = $boolPublishedLineBreak },
            @{ Marker = '- Last Updated: 2020-01-01'; Expected = $false },
            @{ Marker = 'Ordinary content.'; Expected = $false },
            @{ Marker = '## Metadata references'; Expected = $boolPublishedLineBreak },
            @{ Marker = '- **Status report:** Ready'; Expected = $boolPublishedLineBreak },
            @{ Marker = '- **Scope notes:** Notes'; Expected = $boolPublishedLineBreak },
            @{ Marker = '- Owner: Read this section.'; Expected = $false },
            @{ Marker = '> **Version:** 1.0.20200101.0'; Expected = $false },
            @{ Marker = ('~~~~' + $strLineEnding + '## Metadata' + $strLineEnding + '~~~~'); Expected = $boolPublishedLineBreak }
        )
        foreach ($objIntentCase in $arrUnclosedIntentCases) {
            $strMalformedOptionalHeader = @('---', $objIntentCase.Marker) -join $strLineEnding
            if ((Test-DocumentMetadataHeaderIntent -Content $strMalformedOptionalHeader) -ne $objIntentCase.Expected) {
                throw "Published unclosed optional metadata selection changed: $($objIntentCase.Marker)"
            }
        }
        $strUnclosedMarked = @('---', '**Version:** 1.0.20200101.0') -join $strLineEnding
        $objUnclosed = Get-DocumentMetadataContext -Content $strUnclosedMarked -RequiresVersion $false
        if (-not [string]::Equals($objUnclosed.Failure,
                'must close leading YAML front matter with an exact --- delimiter.', [StringComparison]::Ordinal)) {
            throw 'The marked optional metadata did not reach its strict unclosed-front-matter diagnostic.'
        }
    }
    $objOriginalCulture = [Globalization.CultureInfo]::CurrentCulture
    try {
        [Globalization.CultureInfo]::CurrentCulture = [Globalization.CultureInfo]::GetCultureInfo('tr-TR')
        $strLocaleVersionText = "# Reader`n`n**VERSION:** 1.0.20200101.7`n"
        if (-not (Test-DocumentMetadataHeaderIntent -Content $strLocaleVersionText)) {
            throw 'A marked optional Version paragraph was not recognized under Turkish culture.'
        }
        $objLocaleVersionContext = Get-DocumentMetadataContext -Content $strLocaleVersionText -RequiresVersion $false
        if ($null -eq $objLocaleVersionContext.Failure -or
            -not $objLocaleVersionContext.Failure.Contains('one exact document-level Version paragraph',
                [StringComparison]::Ordinal)) {
            throw 'Optional metadata did not report the noncanonical Version paragraph under Turkish culture.'
        }
    } finally {
        [Globalization.CultureInfo]::CurrentCulture = $objOriginalCulture
    }
    foreach ($objCase in $listIntentCases) {
        if ((Test-DocumentMetadataHeaderIntent -Content $objCase.Content) -ne $objCase.Expected) {
            throw "Optional metadata intent failed: $($objCase.Name)"
        }
    }
    foreach ($objCase in @(
            @{ Name = 'initial'; Current = $strDirect; Base = $null; Strict = $true; Pattern = '' },
            @{ Name = 'initial version'; Current = $strVersioned; Base = $null; Strict = $true; Pattern = '' },
            @{ Name = 'initial nonzero revision'; Current = $strVersioned.Replace('.0' + "`n", '.2' + "`n"); Base = $null; Strict = $true; Pattern = 'revision must be exactly 0' },
            @{ Name = 'stale finalization'; Current = $strDirect.Replace($MaximumMetadataUtcDate, $strPriorDate); Base = $null; Strict = $true; Pattern = 'Last Updated must be' },
            @{ Name = 'delayed ordinary'; Current = $strDirect.Replace($MaximumMetadataUtcDate, $strPriorDate); Base = $null; Strict = $false; Pattern = '' },
            @{ Name = 'future'; Current = $strDirect.Replace($MaximumMetadataUtcDate, $strFutureDate); Base = $null; Strict = $false; Pattern = 'later than trusted UTC' },
            @{ Name = 'calendar'; Current = $strDirect.Replace($MaximumMetadataUtcDate, '2026-99-99'); Base = $null; Strict = $false; Pattern = 'real calendar date' },
            @{ Name = 'invalid parent'; Current = $strDirect; Base = $strDirect.Replace('Status:** Active', 'Status:** Broken'); Strict = $false; Pattern = 'parent of .*Status' },
            @{ Name = 'backward'; Current = $strDirect.Replace($MaximumMetadataUtcDate, $strPriorDate); Base = $strDirect; Strict = $false; Pattern = 'must not move backward' },
            @{ Name = 'version introduction'; Current = $strVersioned; Base = $strDirect; Strict = $false; Pattern = '' },
            @{ Name = 'version removal'; Current = $strDirect; Base = $strVersioned; Strict = $false; Pattern = '' },
            @{ Name = 'invalid prior version removal'; Current = $strDirect; Base = $strVersioned.Replace($strVersion, $strVersion.Replace($MaximumMetadataUtcDate.Replace('-', ''), '20269999')); Strict = $false; Pattern = 'matching calendar date' }
        )) {
        $arrFailures = @(Get-PublishedEndpointLastUpdatedFailure -Name 'optional.md' `
                -CurrentContent $objCase.Current -BaseContent $objCase.Base -TrustedEventUtcDate '' `
                -RequireCurrentMaximumDateForRenderedChange $objCase.Strict)
        if (($objCase.Pattern -ceq '' -and $arrFailures.Count -ne 0) -or
            ($objCase.Pattern -cne '' -and -not ($arrFailures -match $objCase.Pattern))) {
            throw "Optional metadata transition failed: $($objCase.Name): $($arrFailures -join '; ')"
        }
    }
    foreach ($strLabel in @('version:', 'VERSION:', 'vErSiOn:', 'Version :', "Version`t:")) {
        $strMalformedVersion = "**${strLabel}** 1.0.20200101.7"
        foreach ($strContent in @(
                $strDirect.Replace("# Reader`n", "# Reader`n`n$strMalformedVersion`n"),
                $strDirect.Replace('## Content', "$strMalformedVersion`n`n## Content"),
                $strVersioned.Replace('## Content', "$strMalformedVersion`n`n## Content"))) {
            foreach ($boolRequiresVersion in @($false, $true)) {
                $objMalformedContext = Get-DocumentMetadataContext -Content $strContent -RequiresVersion $boolRequiresVersion
                if ($objMalformedContext.Failure -notmatch 'one exact document-level Version paragraph') {
                    throw "A noncanonical Version-like header was ignored: $strLabel"
                }
            }
        }
    }
    $strNoncanonicalVersion = '**version:** 1.0.20200101.7'
    foreach ($strContent in @(
            $strDirect.Replace('## Content', "~~~~text`n$strNoncanonicalVersion`n~~~~`n`n## Content"),
            $strDirect.Replace('## Content', "> $strNoncanonicalVersion`n`n## Content"),
            ($strDirect + "`n$strNoncanonicalVersion`n"),
            "---`nversion: 1.0.20200101.7`n---`n$strDirect")) {
        if ((Get-DocumentMetadataContext -Content $strContent -RequiresVersion $false).Failure) {
            throw 'A Version-like example outside operative header paragraphs was promoted.'
        }
    }
    $strInvalidPriorVersion = $strDirect.Replace('## Content', "$strNoncanonicalVersion`n`n## Content")
    if (-not (@(Get-PublishedEndpointLastUpdatedFailure -Name 'optional.md' -CurrentContent $strDirect `
                -BaseContent $strInvalidPriorVersion -TrustedEventUtcDate '') -match 'parent of .*Version')) {
        throw 'A noncanonical prior Version-like header was erased.'
    }
    foreach ($strFieldName in @('Status', 'Owner', 'Last Updated', 'Scope')) {
        foreach ($strLabel in @($strFieldName.ToLowerInvariant(), $strFieldName.ToUpperInvariant(),
                ($strFieldName + ' '), $strFieldName.Replace(' ', '  '))) {
            foreach ($boolRequiresVersion in @($false, $true)) {
                $strBase = if ($boolRequiresVersion) {
                    $strVersioned
                } else {
                    $strDirect
                }
                $arrMalformed = @($strBase.Replace('## Content', "- **${strLabel}:** conflicting value`n`n## Content"))
                if ($strLabel -cne $strFieldName) {
                    $arrMalformed += $strBase.Replace("**${strFieldName}:**", "**${strLabel}:**")
                }
                foreach ($strMalformed in $arrMalformed) {
                    $strFailure = (Get-DocumentMetadataContext -Content $strMalformed -RequiresVersion $boolRequiresVersion).Failure
                    if ($strFailure -notmatch ('one exact top-level ' + [regex]::Escape($strFieldName) + ' list item')) {
                        throw "A reserved field variant escaped exact validation: $strLabel"
                    }
                }
            }
        }
    }
    foreach ($strExample in @(
            "~~~~text`n- **status:** Broken`n~~~~`n",
            "> - **status:** Broken`n",
            "- Example:`n  - **status:** Broken`n",
            '- `status: Broken`',
            '- **Related:** Useful reference.',
            '- StatusCode: ordinary extra field.')) {
        if ((Get-DocumentMetadataContext -Content $strDirect.Replace('## Content', "$strExample`n`n## Content") -RequiresVersion $false).Failure) {
            throw 'An excluded example or unrelated metadata label was promoted.'
        }
    }
    if ((Get-DocumentMetadataContext -Content ($strDirect + "`n- **status:** Broken`n") -RequiresVersion $false).Failure) {
        throw 'A later-section field example was promoted.'
    }
    $strInvalidPriorField = $strDirect.Replace('## Content', "- **last updated:** 2026-99-99`n`n## Content")
    if (-not (@(Get-PublishedEndpointLastUpdatedFailure -Name 'optional.md' -CurrentContent $strDirect `
                -BaseContent $strInvalidPriorField -TrustedEventUtcDate '') -match 'parent of .*Last Updated')) {
        throw 'A conflicting noncanonical prior field was erased.'
    }
}

function Assert-GitRevisionTextSelfTest {
    # .SYNOPSIS
    # Checks exact raw Git entry framing and bounded revision content reads.
    #
    # .DESCRIPTION
    # Uses disposable native Git objects and controlled child-process output.
    # Retains exact path, mode, object type, UTF-8 and transport failure checks.
    #
    # .EXAMPLE
    # Assert-GitRevisionTextSelfTest
    #
    # # Throws when a revision reader control fails.
    #
    # .EXAMPLE
    # Assert-GitRevisionTextSelfTest -Verbose
    #
    # # Reports the native revision checks on Verbose. Passing controls emit no success objects.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. Failed controls throw.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; there are no parameters.
    # Version: 1.1.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param()

    $objProtectedFixture = New-ProtectedAgentTestDirectory -Role 'IntegrationFixtures'
    $arrNames = @('docs/caf' + [char]0x00e9 + '.md') + @('docs/space name.md', 'docs/[literal].md', 'docs/UPPER.md')
    $objPrimaryFixtureFailure = $null
    try {
        $strFixtureRoot = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($objProtectedFixture.Path, 'fixture'))
        $strFixtureDocs = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, 'docs'))
        $strEmptyHooks = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, 'empty-hooks'))
        $strGitModulesPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, '.gitmodules'))
        [void][IO.Directory]::CreateDirectory($strFixtureRoot)
        [void][IO.Directory]::CreateDirectory($strFixtureDocs)
        [void][IO.Directory]::CreateDirectory($strEmptyHooks)
        Write-Verbose 'Preparing regular and nonregular Git revision input fixtures.'
        Assert-OwnedGitFixtureOutputWriteability -ErrorAction Stop -Path $strGitModulesPath
        $dictionaryOutputPath = [Collections.Generic.Dictionary[string, string]]::new([StringComparer]::Ordinal)
        foreach ($strOutput in ($arrNames + @('docs/invalid.md', 'docs/executable.md'))) {
            $strCandidateOutput = Get-WindowsSafeRepositoryPath -ErrorAction Stop `
                -RepositoryRootPath $strFixtureRoot -RepositoryRelativePath $strOutput
            $strOutputPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path $strCandidateOutput
            Assert-OwnedGitFixtureOutputWriteability -ErrorAction Stop -Path $strOutputPath
            $dictionaryOutputPath.Add($strOutput, $strOutputPath)
        }
        & git -C $strFixtureRoot -c "init.templateDir=$strEmptyHooks" init --quiet
        if ($LASTEXITCODE -ne 0) {
            throw 'Git entry fixture initialization failed.'
        }
        foreach ($strName in $arrNames) {
            [IO.File]::WriteAllText($dictionaryOutputPath[$strName], "content:$strName", [Text.UTF8Encoding]::new($false))
        }
        [IO.File]::WriteAllBytes($dictionaryOutputPath['docs/invalid.md'], [byte[]]@(255))
        [IO.File]::WriteAllText($dictionaryOutputPath['docs/executable.md'], ('executable' + [char]10), [Text.UTF8Encoding]::new($false))
        & git -C $strFixtureRoot -c core.autocrlf=false add --all
        if ($LASTEXITCODE -ne 0) {
            throw 'Git entry fixture indexing failed.'
        }
        & git -C $strFixtureRoot update-index --chmod=+x -- docs/executable.md
        if ($LASTEXITCODE -ne 0) {
            throw 'Git entry fixture mode setup failed.'
        }
        & git -C $strFixtureRoot -c user.name=Fixture -c user.email=fixture@example.invalid `
            -c commit.gpgsign=false -c "core.hooksPath=$strEmptyHooks" commit --quiet --no-gpg-sign --message=fixture
        if ($LASTEXITCODE -ne 0) {
            throw 'Git entry fixture commit failed.'
        }
        $strRevision = ([string](& git -C $strFixtureRoot rev-parse HEAD)).Trim()
        $strBlob = ([string](& git -C $strFixtureRoot rev-parse "${strRevision}:docs/UPPER.md")).Trim()
        & git -C $strFixtureRoot update-index --add --cacheinfo "120000,$strBlob,docs/link.md"
        if ($LASTEXITCODE -ne 0) {
            throw 'Git entry symlink-mode setup failed.'
        }
        & git -C $strFixtureRoot update-index --add --cacheinfo "160000,$strRevision,docs/submodule"
        if ($LASTEXITCODE -ne 0) {
            throw 'Git entry gitlink-mode setup failed.'
        }
        $strIgnoredGitlink = @(
            '[submodule "sample"]'
            '    path = docs/submodule'
            '    ignore = all'
        ) -join [char]10
        [IO.File]::WriteAllText($strGitModulesPath, $strIgnoredGitlink + [char]10, [Text.UTF8Encoding]::new($false))
        & git -C $strFixtureRoot -c core.autocrlf=false add -- .gitmodules
        if ($LASTEXITCODE -ne 0) {
            throw 'Git entry submodule policy fixture indexing failed.'
        }
        $arrStagedGitlinkPaths = @(Read-GitTrackedPath -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
            -MaximumBytes 4096 -RequireStagedTreeMembership)
        if (-not (Test-OrdinalStringArrayMembership -ErrorAction Stop -Value $arrStagedGitlinkPaths -Candidate 'docs/submodule') -or
            -not (Test-OrdinalStringArrayMembership -ErrorAction Stop -Value $arrStagedGitlinkPaths -Candidate 'docs/UPPER.md')) {
            throw 'Submodule ignore policy changed the exact staged Git path inventory.'
        }
        & git -C $strFixtureRoot -c user.name=Fixture -c user.email=fixture@example.invalid `
            -c commit.gpgsign=false -c "core.hooksPath=$strEmptyHooks" commit --quiet --no-gpg-sign --message=modes
        if ($LASTEXITCODE -ne 0) {
            throw 'Git entry mode fixture commit failed.'
        }
        $strRevision = ([string](& git -C $strFixtureRoot rev-parse HEAD)).Trim()
        Write-Verbose 'Checking native Git revision content and index admission.'
        foreach ($strName in $arrNames) {
            $strRead = Read-GitRevisionText -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -Revision $strRevision `
                -RepositoryRelativePath $strName -MaximumBytes 4096 -RequireRegularFile
            if (-not [string]::Equals($strRead, "content:$strName", [StringComparison]::Ordinal)) {
                throw "Git entry exact content failed: $strName"
            }
        }
        foreach ($objCase in @(
                @{ Path = 'docs/missing.md'; Limit = 4096; Revision = $strRevision; Failure = 'not one regular 100644 blob' },
                @{ Path = 'docs/upper.md'; Limit = 4096; Revision = $strRevision; Failure = 'not one regular 100644 blob' },
                @{ Path = 'docs/executable.md'; Limit = 4096; Revision = $strRevision; Failure = 'not one regular 100644 blob' },
                @{ Path = 'docs/link.md'; Limit = 4096; Revision = $strRevision; Failure = 'not one regular 100644 blob' },
                @{ Path = 'docs/submodule'; Limit = 4096; Revision = $strRevision; Failure = 'not one regular 100644 blob' },
                @{ Path = 'docs'; Limit = 4096; Revision = $strRevision; Failure = 'not one regular 100644 blob' },
                @{ Path = 'docs/invalid.md'; Limit = 4096; Revision = $strRevision; Failure = 'UTF-8' },
                @{ Path = 'docs/UPPER.md'; Limit = 1; Revision = $strRevision; Failure = 'must not exceed 1 byte' },
                @{ Path = 'docs/UPPER.md'; Limit = 4096; Revision = ('0' * 40); Failure = 'Could not inspect' }
            )) {
            $boolRejected = $false
            try {
                $null = Read-GitRevisionText -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -Revision $objCase.Revision `
                    -RepositoryRelativePath $objCase.Path -MaximumBytes $objCase.Limit -RequireRegularFile
            } catch {
                if ($_.Exception.Message -notmatch $objCase.Failure) {
                    throw
                }
                $boolRejected = $true
            }
            if (-not $boolRejected) {
                throw "Git entry negative control was accepted: $($objCase.Path)"
            }
        }
        # Metadata-only generated inspection must not decode even an invalid UTF-8 body.
        $strBinaryObject = Get-GitRegularFileBlobId -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
            -Revision $strRevision -RepositoryRelativePath 'docs/invalid.md'
        if ($strBinaryObject -cnotmatch '^[0-9a-f]{40}$') {
            throw 'Generated binary metadata-only inspection failed.'
        }
        foreach ($strName in $arrNames) {
            $strIndexObject = Get-GitRegularFileBlobId -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -RepositoryRelativePath $strName
            $strTreeObject = Get-GitRegularFileBlobId -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -Revision $strRevision -RepositoryRelativePath $strName
            if (-not [string]::Equals($strIndexObject, $strTreeObject, [StringComparison]::Ordinal)) {
                throw 'Exact generated index/tree identity mismatch.'
            }
        }
        foreach ($strName in @('docs/executable.md', 'docs/link.md', 'docs/submodule', 'docs/missing.md', 'docs/upper.md')) {
            $boolRejected = $false
            try {
                $null = Get-GitRegularFileBlobId -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -RepositoryRelativePath $strName
            } catch {
                if ($_.Exception.Message -notmatch 'not one regular 100644 blob') {
                    throw
                }
                $boolRejected = $true
            }
            if (-not $boolRejected) {
                throw "Generated index mode/path admitted: $strName"
            }
        }
        $strStageObject = Get-GitRegularFileBlobId -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
            -Revision $strRevision -RepositoryRelativePath 'docs/UPPER.md'
        $objIndexStartInfo = [Diagnostics.ProcessStartInfo]::new('git')
        $objIndexStartInfo.UseShellExecute = $false
        $objIndexStartInfo.RedirectStandardInput = $true
        foreach ($strArgument in @('-C', $strFixtureRoot, 'update-index', '--index-info')) {
            $objIndexStartInfo.ArgumentList.Add($strArgument)
        }
        $objIndexProcess = [Diagnostics.Process]::Start($objIndexStartInfo)
        try {
            $objIndexProcess.StandardInput.Write("0 $('0' * 40)`tdocs/UPPER.md`n100644 $strStageObject 1`tdocs/UPPER.md`n")
            $objIndexProcess.StandardInput.Close()
            if (-not $objIndexProcess.WaitForExit(10000) -or $objIndexProcess.ExitCode -ne 0) {
                throw 'Generated unmerged-index fixture setup failed.'
            }
        } finally {
            $objIndexProcess.Dispose()
        }
        $strStagedEntry = [string](& git -C $strFixtureRoot ls-files --stage -- docs/UPPER.md)
        if ($LASTEXITCODE -ne 0 -or
            -not [string]::Equals(
                $strStagedEntry, "100644 $strStageObject 1`tdocs/UPPER.md",
                [StringComparison]::Ordinal
            )) {
            throw 'Generated unmerged-index fixture did not create its exact stage1 entry.'
        }
        $boolStageRejected = $false
        try {
            $null = Get-GitRegularFileBlobId -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -RepositoryRelativePath 'docs/UPPER.md'
        } catch {
            if ($_.Exception.Message -notmatch 'not one regular 100644 blob') {
                throw
            }
            $boolStageRejected = $true
        }
        if (-not $boolStageRejected) {
            throw 'Generated nonzero index stage was admitted.'
        }
        & git -C $strFixtureRoot reset --quiet $strRevision -- docs/UPPER.md
        if ($LASTEXITCODE -ne 0) {
            throw 'Generated index fixture restoration failed.'
        }
        # HEAD is an ordinary commit object. It must not be read as a blob.
        $boolWrongTypeRejected = $false
        try {
            $null = Read-ExactGitBlobData -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -BlobId $strRevision `
                -MaximumBytes 4096 -DisplayName 'Git type fixture' -ReadFailureMessage 'Git fixture object unavailable.'
        } catch {
            if (-not [string]::Equals($_.Exception.Message,
                    'Git type fixture points to a stored Git object that is not a blob.',
                    [StringComparison]::Ordinal)) {
                throw
            }
            $boolWrongTypeRejected = $true
        }
        if (-not $boolWrongTypeRejected) {
            throw 'The Git object reader admitted an ordinary commit as a blob.'
        }
        $strRegularTypeProof = Get-GitRegularFileBlobId -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
            -Revision $strRevision -RepositoryRelativePath 'docs/UPPER.md'
        $arrTypeOnlyOutput = @(Read-ExactGitBlobData -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
            -BlobId $strRegularTypeProof -MaximumBytes 1 -DisplayName 'Git type-only fixture' `
            -ReadFailureMessage 'Git fixture object unavailable.' -TypeOnly)
        if ($arrTypeOnlyOutput.Count -ne 0) {
            throw 'Git type-only validation read or returned a blob body.'
        }
        Write-Verbose 'Checking malformed records and bounded native reads.'
        $scriptBlockActualProcessReader = ${function:Read-BoundedProcessData}
        $strProbePath = 'docs/probe.md'
        $strRecord = '100644 blob ' + ('a' * 40) + "`t$strProbePath" + [char]0
        $arrRecordCases = @(
            @{ Name = 'exact 40'; Data = $strRecord; Failure = '' },
            @{ Name = 'exact 64'; Data = $strRecord.Replace(('a' * 40), ('a' * 64)); Failure = '' },
            @{ Name = 'empty'; Data = ''; Failure = 'not one regular 100644 blob' },
            @{ Name = 'no NUL'; Data = $strRecord.TrimEnd([char]0); Failure = 'not one regular 100644 blob' },
            @{ Name = 'extra record'; Data = $strRecord + [char]0; Failure = 'not one regular 100644 blob' },
            @{ Name = 'wrong case'; Data = $strRecord.Replace('probe.md', 'PROBE.md'); Failure = 'not one regular 100644 blob' },
            @{ Name = 'wrong mode'; Data = $strRecord.Replace('100644', '100755'); Failure = 'not one regular 100644 blob' },
            @{ Name = 'wrong type'; Data = $strRecord.Replace('blob', 'tree'); Failure = 'not one regular 100644 blob' },
            @{ Name = 'bad object'; Data = $strRecord.Replace(('a' * 40), ('g' * 40)); Failure = 'not one regular 100644 blob' },
            @{ Name = 'invalid UTF8'; Data = ''; Bytes = [byte[]]@(255); Failure = 'UTF-8' },
            @{ Name = 'native failure'; Data = $strRecord; Program = 'exit 42'; Failure = 'Could not inspect' },
            @{ Name = 'overflow'; Data = ('x' * 256); Failure = 'must not exceed|exceeded' },
            @{ Name = 'timeout'; Data = ''; Program = 'Start-Sleep -Seconds 30'; Failure = 'timed out|canceled' }
        )
        foreach ($objRecordCase in $arrRecordCases) {
            & {
                function Read-BoundedProcessData {
                    # .SYNOPSIS
                    # Runs a bounded process fixture through the real reader.
                    #
                    # .DESCRIPTION
                    # Replaces Process.StartInfo.FileName and its complete
                    # ArgumentList with the current fixture command, then calls
                    # the production reader. It replaces caller settings
                    # instead of merging them. A wrapper or production preflight
                    # error before the reader's protected run leaves Process
                    # undisposed and caller-owned. The reader disposes Process
                    # after the protected run, so a later call needs a new one.
                    #
                    # .PARAMETER Process
                    # Caller-owned process instance to configure for this fixture.
                    #
                    # .PARAMETER MaximumBytes
                    # Maximum output size accepted by the production reader.
                    #
                    # .PARAMETER TimeoutMilliseconds
                    # The ordinary reader's shared time allowance for collecting
                    # stdout, waiting for child exit, and draining stderr. It does
                    # not preempt synchronous work. On failure, the reader can
                    # wait separately for up to five seconds to reap the child.
                    #
                    # .PARAMETER DisplayName
                    # Trusted label supplied to the production reader.
                    #
                    # .EXAMPLE
                    # $hashtableArguments = @{
                    #     Process = $objProcess
                    #     MaximumBytes = 91
                    #     TimeoutMilliseconds = 10000
                    #     DisplayName = 'probe'
                    # }
                    # $objResult = Read-BoundedProcessData @hashtableArguments
                    # $objResult | Select-Object Bytes, ExitCode
                    #
                    # # In the ordinary tree-record fixture, Bytes contains the
                    # # configured record and ExitCode is 0.
                    #
                    # .EXAMPLE
                    # $objResult = Read-BoundedProcessData @hashtableArguments
                    # $objResult | Select-Object Bytes, ExitCode
                    #
                    # # With the native-failure tree fixture selected and its
                    # # prepared process and arguments, Bytes is empty and
                    # # ExitCode is 42. The caller handles this status.
                    #
                    # .EXAMPLE
                    # Read-BoundedProcessData @hashtableArguments
                    #
                    # # With the prepared tree process and timeout fixture,
                    # # the reader throws instead of returning a result.
                    #
                    # .EXAMPLE
                    # $hashtableFirstArguments = @{
                    #     Process = $objFirstProcess
                    #     MaximumBytes = 91
                    #     TimeoutMilliseconds = 10000
                    #     DisplayName = 'first probe'
                    # }
                    # $objFirstResult = Read-BoundedProcessData @hashtableFirstArguments
                    # $hashtableNextArguments = @{
                    #     Process = $objNextProcess
                    #     MaximumBytes = 91
                    #     TimeoutMilliseconds = 10000
                    #     DisplayName = 'next probe'
                    # }
                    # $objNextResult = Read-BoundedProcessData @hashtableNextArguments
                    #
                    # # Repeated calls use separate process instances.
                    #
                    # .INPUTS
                    # None. This function does not accept pipeline input.
                    #
                    # .OUTPUTS
                    # [pscustomobject] One result with Bytes ([byte[]]), the
                    # bounded stdout bytes, and ExitCode ([int]), the child's
                    # native status. The child defines the status. A nonzero
                    # status can be returned when the reader succeeds. A
                    # wrapper or reader failure throws.
                    #
                    # .NOTES
                    # PRIVATE/INTERNAL HELPER - This function is not part of the
                    # public API surface. Parameters, return shape, and positional
                    # contract may change without notice.
                    #
                    # This function supports positional parameters
                    # (internal-caller contract only; subject to change):
                    #
                    #   Position 0: Process
                    #   Position 1: MaximumBytes
                    #   Position 2: TimeoutMilliseconds
                    #   Position 3: DisplayName
                    #
                    # Version: 1.0.20261229.0
                    [CmdletBinding()]
                    [OutputType([pscustomobject])]
                    param(
                        [Parameter(Mandatory)][Diagnostics.Process] $Process,
                        [Parameter(Mandatory)][ValidateRange(1, 2147483646)][int] $MaximumBytes,
                        [Parameter(Mandatory)][ValidateRange(1, 60000)][int] $TimeoutMilliseconds,
                        [Parameter(Mandatory)][string] $DisplayName
                    )
                    $arrArguments = @($Process.StartInfo.ArgumentList)
                    $boolTree = (Test-OrdinalStringArrayMembership -ErrorAction Stop -Value $arrArguments -Candidate 'ls-tree')
                    $intExpectedArgumentCount = if ($boolTree) {
                        9
                    } else {
                        5
                    }
                    if ($arrArguments.Count -ne $intExpectedArgumentCount) {
                        throw 'The stored Git fixture requires its exact native argument count.'
                    }
                    $boolTypeQuery = (Test-OrdinalStringArrayMembership -ErrorAction Stop -Value $arrArguments -Candidate '-t')
                    if ($boolTypeQuery -and ($MaximumBytes -ne 16 -or $TimeoutMilliseconds -ne 10000)) {
                        throw 'The stored Git type query exceeded its protocol bound.'
                    }
                    if ($boolTree -and (
                            -not [string]::Equals(
                                $arrArguments[0], '--literal-pathspecs',
                                [StringComparison]::Ordinal
                            ) -or
                            -not (Test-OrdinalStringArrayMembership -ErrorAction Stop -Value $arrArguments -Candidate '-z') -or
                            -not (Test-OrdinalStringArrayMembership -ErrorAction Stop -Value $arrArguments `
                                -Candidate '--full-tree') -or
                            -not [string]::Equals(
                                $arrArguments[-1], $strProbePath,
                                [StringComparison]::Ordinal
                            ) -or
                            $MaximumBytes -ne 91 -or $TimeoutMilliseconds -ne 10000)) {
                        throw 'Git entry bounded invocation contract changed.'
                    }
                    if (-not $boolTree -and ($arrArguments[-1] -cnotmatch '\Aa{40}(?:a{24})?\z')) {
                        throw 'Git content was not bound to the inspected object.'
                    }
                    $arrData = [byte[]]@(if ($boolTypeQuery) {
                        [Text.Encoding]::ASCII.GetBytes("blob`n")
                    } elseif (-not $boolTree) {
                        [Text.Encoding]::UTF8.GetBytes('content')
                    } elseif ($objRecordCase.ContainsKey('Bytes')) {
                        $objRecordCase.Bytes
                    } else {
                        [Text.Encoding]::UTF8.GetBytes($objRecordCase.Data)
                    })
                    $strProgram = if ($boolTree -and $objRecordCase.ContainsKey('Program')) {
                        $objRecordCase.Program
                    } else {
                        '$arrRecordBytes = [Convert]::FromBase64String(''' + [Convert]::ToBase64String($arrData) + ''');[Console]::OpenStandardOutput().Write($arrRecordBytes, 0, $arrRecordBytes.Length)'
                    }
                    $Process.StartInfo.FileName = (Get-Process -Id $PID -ErrorAction Stop).Path
                    $Process.StartInfo.ArgumentList.Clear()
                    foreach ($strArgument in @('-NoProfile', '-NonInteractive', '-Command', $strProgram)) {
                        $Process.StartInfo.ArgumentList.Add($strArgument)
                    }
                    & $scriptBlockActualProcessReader -ErrorAction Stop -Process $Process -MaximumBytes $MaximumBytes `
                        -TimeoutMilliseconds $TimeoutMilliseconds -DisplayName $DisplayName
                }
                $objReadFailure = $null
                try {
                    $strRead = Read-GitRevisionText -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -Revision $strRevision `
                        -RepositoryRelativePath $strProbePath -MaximumBytes 4096 -RequireRegularFile
                    if (-not [string]::Equals($strRead, 'content', [StringComparison]::Ordinal)) {
                        throw 'Controlled Git content changed.'
                    }
                } catch {
                    $objReadFailure = $_
                }
                $boolExpectedFailure = -not [string]::IsNullOrEmpty($objRecordCase.Failure)
                if ($boolExpectedFailure -ne ($null -ne $objReadFailure) -or
                    ($boolExpectedFailure -and $objReadFailure.Exception.Message -notmatch $objRecordCase.Failure)) {
                    throw "Git entry transport control failed ($($objRecordCase.Name)): $objReadFailure"
                }
            }
        }
    } catch {
        $objPrimaryFixtureFailure = $_
        throw
    } finally {
        Remove-ProtectedAgentTestFixture -Directory $objProtectedFixture -ChildName 'fixture' `
            -PrimaryFailure $objPrimaryFixtureFailure -Confirm:$false -WhatIf:$false
    }
}

function Invoke-AgentEnvironmentFixtureChild {
    # .SYNOPSIS
    # Runs one private environment fixture with its own process variables.
    #
    # .DESCRIPTION
    # Loads an explicit set of existing fixture definitions from this runspace.
    # One bounded child receives the definitions and fixture inputs over stdin.
    # The child starts without the four named PR-base and Git test variables.
    # The calling process retains the exact names and values it already has.
    #
    # .PARAMETER Action
    # The repository-owned fixture program to run after loading its definitions.
    #
    # .PARAMETER Context
    # Named fixture variables with string values or arrays of strings.
    # The values are serialized as JSON, then decoded and assigned to
    # variables with the same names in the child process.
    #
    # .PARAMETER DefinitionName
    # The exact names of loaded private validator functions used by the fixture.
    #
    # .EXAMPLE
    # $hashtableInputContext = @{
    #     strFixtureRoot = 'fixture'
    #     arrProbeName = @('first', 'second')
    # }
    # Invoke-AgentEnvironmentFixtureChild -Context $hashtableInputContext `
    #     -DefinitionName @('Read-BoundedProcessData') -Action {
    #         $null = $strFixtureRoot
    #         $null = $arrProbeName.Count
    #     }
    #
    # # Emits no output when the child fixture finishes.
    #
    # .EXAMPLE
    # Invoke-AgentEnvironmentFixtureChild -Action { throw 'fixture refused' } `
    #     -Context @{ strFixtureRoot = 'fixture' } -DefinitionName @('Read-BoundedProcessData')
    #
    # # Throws when the child reports the supplied failure.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. Throws if the child fails or returns an unexpected result.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.1.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][scriptblock] $Action,
        [Parameter(Mandatory)][hashtable] $Context,
        [Parameter(Mandatory)][string[]] $DefinitionName
    )

    $strProcessPath = (Get-Process -Id $PID -ErrorAction Stop).Path
    if ([string]::IsNullOrEmpty($strProcessPath)) {
        throw 'The environment fixture requires the absolute path of the current PowerShell host.'
    }
    $strHostPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path $strProcessPath
    if (-not [IO.File]::Exists($strHostPath)) {
        throw 'The environment fixture requires the absolute path of the current PowerShell host.'
    }
    $arrDefinitions = foreach ($strName in $DefinitionName) {
        $objFunction = Get-Command -Name $strName -CommandType Function -ErrorAction Stop
        $objDefinition = $objFunction.ScriptBlock.Ast
        if ($objDefinition -isnot [Management.Automation.Language.FunctionDefinitionAst] -or
            -not [string]::Equals($objDefinition.Name, $strName, [StringComparison]::Ordinal)) {
            throw "The environment fixture could not locate its exact loaded helper: $strName"
        }
        $objDefinition.Extent.Text
    }
    $strContextJson = ConvertTo-Json -ErrorAction Stop -InputObject $Context -Compress
    $strContextBase64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($strContextJson))
    $strChildSource = @(
        'Set-StrictMode -Version Latest'
        '$ErrorActionPreference = ''Stop'''
        $arrDefinitions
        '$strContextJson = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String(''' +
            $strContextBase64 + '''))'
        '$hashtableFixtureInput = ConvertFrom-Json -ErrorAction Stop -AsHashtable -InputObject $strContextJson'
        'foreach ($objField in $hashtableFixtureInput.GetEnumerator()) {'
        '    Set-Variable -ErrorAction Stop -Name $objField.Key -Value $objField.Value'
        '}'
        $Action.ToString()
    ) -join [char]10
    if ([Text.Encoding]::UTF8.GetByteCount($strChildSource) -gt 262144) {
        throw 'The environment fixture exceeds its source input limit.'
    }
    $objStartInfo = [Diagnostics.ProcessStartInfo]::new($strHostPath)
    $objStartInfo.UseShellExecute = $false
    $objStartInfo.CreateNoWindow = $true
    $objStartInfo.RedirectStandardInput = $true
    $objStartInfo.RedirectStandardOutput = $true
    $objStartInfo.RedirectStandardError = $true
    $strDriver = @'
Set-StrictMode -Version Latest
[Console]::InputEncoding = [Text.UTF8Encoding]::new($false, $true)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false, $true)
$strInputSource = [Console]::In.ReadToEnd()
try {
    & ([scriptblock]::Create($strInputSource))
    [Console]::Write('environment-fixture-pass')
} catch {
    [Console]::Write($_.Exception.Message)
    exit 1
}
'@
    foreach ($strArgument in @('-NoLogo', '-NoProfile', '-NonInteractive', '-Command', $strDriver)) {
        $objStartInfo.ArgumentList.Add($strArgument)
    }
    $setFixtureVariables = [Collections.Generic.HashSet[string]]::new(
        [string[]]@('AGENT_INSTRUCTIONS_LOCAL_PR_BASE_REVISION', 'CI', 'GITHUB_ACTIONS', 'GIT_NO_REPLACE_OBJECTS'),
        [StringComparer]::OrdinalIgnoreCase)
    $arrFixtureEnvironmentName = foreach ($objEnvironmentEntry in $objStartInfo.Environment.GetEnumerator()) {
        if ($setFixtureVariables.Contains($objEnvironmentEntry.Key)) {
            $objEnvironmentEntry.Key
        }
    }
    foreach ($strEnvironmentName in $arrFixtureEnvironmentName) {
        [void]$objStartInfo.Environment.Remove($strEnvironmentName)
    }
    $objRun = Invoke-BoundedParserAttempt -StartInfo $objStartInfo -Content $strChildSource `
        -MaximumOutputBytes 4096
    foreach ($objTransportFailure in @($objRun.Failure, $objRun.InputFailure, $objRun.CleanupFailure)) {
        if ($null -ne $objTransportFailure) {
            throw [InvalidOperationException]::new(
                "Environment fixture transport failed ($($objTransportFailure.GetType().Name)).",
                $objTransportFailure)
        }
    }
    if ($objRun.ExitCode -ne 0 -or
        -not [string]::Equals($objRun.Output, 'environment-fixture-pass', [StringComparison]::Ordinal)) {
        $strDetail = if ([string]::IsNullOrEmpty($objRun.Output)) {
            'No child result.'
        } else {
            $objRun.Output
        }
        throw "Environment fixture failed (exit $($objRun.ExitCode)): $strDetail"
    }
}

function Assert-LocalPullRequestBaseProcessFixture {
    # .SYNOPSIS
    # Checks the local PR-base reader with its default process environment.
    #
    # .DESCRIPTION
    # Runs the unset, valid, empty, CI and case-variant checks in one child.
    # Temporarily seeds inherited markers and checks that only the intended
    # names are cleared in the child. Restores the parent process values.
    # Tests the resolver directly when this runtime cannot set an empty value.
    #
    # .PARAMETER RepositoryRootPath
    # The owned Git fixture root.
    #
    # .PARAMETER Revision
    # The fixture's known base commit.
    #
    # .EXAMPLE
    # Assert-LocalPullRequestBaseProcessFixture -RepositoryRootPath $strFixtureRoot -Revision $strRevision
    #
    # # Emits no output when the process cases pass.
    #
    # .EXAMPLE
    # $hashtableArguments = @{
    #     RepositoryRootPath = $strFixtureRoot
    #     Revision = ('0' * 40)
    # }
    # Assert-LocalPullRequestBaseProcessFixture @hashtableArguments
    #
    # # Throws because the all-zero revision does not name a commit.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. Throws when a process case fails.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.1.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][string] $RepositoryRootPath,
        [Parameter(Mandatory)][string] $Revision
    )
    $scriptblockProcessBase = {
        $objChildEnvironment = [Environment]::GetEnvironmentVariables('Process')
        foreach ($strFixtureProbeName in $arrFixtureProbeName) {
            if (@(Get-ProcessEnvironmentVariableEntry -EnvironmentDictionary $objChildEnvironment `
                    -Name $strFixtureProbeName).Count -ne 0) {
                throw "The environment fixture child inherited a scrubbed name: $strFixtureProbeName"
            }
        }
        if (-not [string]::Equals([Environment]::GetEnvironmentVariable('Keys', 'Process'),
                $strFixtureEnvironmentMarker, [StringComparison]::Ordinal)) {
            throw 'The environment fixture child did not preserve the unrelated Keys marker.'
        }
        $strLocalBaseVariableName = 'AGENT_INSTRUCTIONS_LOCAL_PR_BASE_REVISION'
        if ($null -ne [Environment]::GetEnvironmentVariable(
                $strLocalBaseVariableName, 'Process')) {
            throw 'The local PR-base process variable could not be unset.'
        }
        $strUnsetEnvironmentBase = Get-LocalPullRequestBaseRevisionFromEnvironment `
            -RepositoryRootPath $strFixtureRoot `
            -SelfTest $true `
            -HasOtherMode $false
        if (-not [string]::IsNullOrEmpty($strUnsetEnvironmentBase)) {
            throw 'An unset local PR-base process variable did not select local HEAD.'
        }
        [Environment]::SetEnvironmentVariable(
            $strLocalBaseVariableName, $strRevision, 'Process')
        [Environment]::SetEnvironmentVariable('GIT_NO_REPLACE_OBJECTS', 'caller-value', 'Process')
        $strEnvironmentSelectedBase = Get-LocalPullRequestBaseRevisionFromEnvironment `
            -RepositoryRootPath $strFixtureRoot -SelfTest $true -HasOtherMode $false
        if (-not [string]::Equals(
                $strEnvironmentSelectedBase,
                $strRevision,
                [StringComparison]::Ordinal
            ) -or
            -not [string]::Equals(
                [Environment]::GetEnvironmentVariable('GIT_NO_REPLACE_OBJECTS', 'Process'),
                'caller-value',
                [StringComparison]::Ordinal
            )) {
            throw 'The process environment did not preserve an eligible PR base or caller Git setting.'
        }
        [Environment]::SetEnvironmentVariable($strLocalBaseVariableName, '', 'Process')
        $boolEmptyOverrideRejected = $false
        $strEmptyOverrideReadback = [Environment]::GetEnvironmentVariable(
            $strLocalBaseVariableName, 'Process')
        if ($null -ne $strEmptyOverrideReadback -and $strEmptyOverrideReadback.Length -eq 0) {
            try {
                $null = Get-LocalPullRequestBaseRevisionFromEnvironment -ErrorAction Stop `
                    -RepositoryRootPath $strFixtureRoot -SelfTest $true -HasOtherMode $false
            } catch {
                if ($_.Exception.Message -notmatch 'must not be empty') {
                    throw
                }
                $boolEmptyOverrideRejected = $true
            }
        } else {
            $hashtableEmptyOverrideArguments = @{
                RepositoryRootPath = $strFixtureRoot
                Revision = ''
                RevisionIsPresent = $true
                SelfTest = $true
                HasOtherMode = $false
                IsCIEnvironment = $false
            }
            try {
                $null = Resolve-LocalPullRequestBaseRevision -ErrorAction Stop @hashtableEmptyOverrideArguments
            } catch {
                if ($_.Exception.Message -notmatch 'must not be empty') {
                    throw
                }
                $boolEmptyOverrideRejected = $true
            }
        }
        if (-not $boolEmptyOverrideRejected) {
            throw 'A present empty local PR-base value was accepted as unset.'
        }
        foreach ($strCIMarker in @('CI', 'GITHUB_ACTIONS')) {
            [Environment]::SetEnvironmentVariable($strLocalBaseVariableName, $strRevision, 'Process')
            [Environment]::SetEnvironmentVariable($strCIMarker, '', 'Process')
            $strEmptyCIMarkerReadback = [Environment]::GetEnvironmentVariable($strCIMarker, 'Process')
            if ($null -ne $strEmptyCIMarkerReadback -and $strEmptyCIMarkerReadback.Length -eq 0) {
                $boolEmptyCIMarkerRejected = $false
                try {
                    $null = Get-LocalPullRequestBaseRevisionFromEnvironment -ErrorAction Stop `
                        -RepositoryRootPath $strFixtureRoot -SelfTest $true -HasOtherMode $false
                } catch {
                    if ($_.Exception.Message -notmatch 'only to a local SelfTest outside CI') {
                        throw
                    }
                    $boolEmptyCIMarkerRejected = $true
                }
                if (-not $boolEmptyCIMarkerRejected) {
                    throw "A present empty CI marker was ignored: $strCIMarker"
                }
            }
            [Environment]::SetEnvironmentVariable($strCIMarker, '1', 'Process')
            $boolCIMarkerRejected = $false
            try {
                $null = Get-LocalPullRequestBaseRevisionFromEnvironment -ErrorAction Stop `
                    -RepositoryRootPath $strFixtureRoot -SelfTest $true -HasOtherMode $false
            } catch {
                if ($_.Exception.Message -notmatch 'only to a local SelfTest outside CI') {
                    throw
                }
                $boolCIMarkerRejected = $true
            }
            if (-not $boolCIMarkerRejected) {
                throw "A present CI marker was ignored: $strCIMarker"
            }
            [Environment]::SetEnvironmentVariable(
                $strCIMarker,
                [System.Management.Automation.Language.NullString]::Value,
                'Process')
        }
        try {
            foreach ($strProbeName in @(
                    $strLocalBaseVariableName, 'CI', 'GITHUB_ACTIONS'
                )) {
                foreach ($objEntry in @(Get-ProcessEnvironmentVariableEntry `
                        -EnvironmentDictionary ([Environment]::GetEnvironmentVariables('Process')) `
                        -Name $strProbeName)) {
                    [Environment]::SetEnvironmentVariable(
                        $objEntry.Name,
                        [System.Management.Automation.Language.NullString]::Value,
                        'Process')
                }
            }
            [Environment]::SetEnvironmentVariable(
                $strLocalBaseVariableName, $strRevision, 'Process')
            [Environment]::SetEnvironmentVariable(
                'agent_instructions_local_pr_base_revision', $strRevision, 'Process')
            $objDistinctBaseProcessEntries = [Environment]::GetEnvironmentVariables('Process')
            $setDistinctBaseSpellings = [Collections.Generic.HashSet[string]]::new(
                [StringComparer]::Ordinal)
            foreach ($objEntry in @(Get-ProcessEnvironmentVariableEntry `
                    -EnvironmentDictionary $objDistinctBaseProcessEntries `
                    -Name $strLocalBaseVariableName)) {
                [void]$setDistinctBaseSpellings.Add($objEntry.Name)
            }
            if ($setDistinctBaseSpellings.Count -gt 1) {
                $strProcessCaseVariantBase = Get-LocalPullRequestBaseRevisionFromEnvironment `
                    -RepositoryRootPath $strFixtureRoot `
                    -SelfTest $true `
                    -HasOtherMode $false
                if (-not [string]::Equals(
                        $strProcessCaseVariantBase, $strRevision, [StringComparison]::Ordinal)) {
                    throw 'Matching process case variants did not resolve to their common revision.'
                }
                [Environment]::SetEnvironmentVariable(
                    'agent_instructions_local_pr_base_revision', ('0' * 40), 'Process')
                $boolProcessConflictRejected = $false
                try {
                    $null = Get-LocalPullRequestBaseRevisionFromEnvironment -ErrorAction Stop `
                        -RepositoryRootPath $strFixtureRoot `
                        -SelfTest $true `
                        -HasOtherMode $false
                } catch {
                    if (-not [string]::Equals(
                            $_.Exception.Message,
                            'Case variants of the local PR-base environment variable contain conflicting values.',
                            [StringComparison]::Ordinal
                        )) {
                        throw
                    }
                    $boolProcessConflictRejected = $true
                }
                if (-not $boolProcessConflictRejected) {
                    throw 'Conflicting process case variants were accepted.'
                }
            }

            foreach ($strMarkerName in @('CI', 'GITHUB_ACTIONS')) {
                foreach ($objEntry in @(Get-ProcessEnvironmentVariableEntry `
                        -EnvironmentDictionary ([Environment]::GetEnvironmentVariables('Process')) `
                        -Name $strMarkerName)) {
                    [Environment]::SetEnvironmentVariable(
                        $objEntry.Name,
                        [System.Management.Automation.Language.NullString]::Value,
                        'Process')
                }
            }
            foreach ($objEntry in @(Get-ProcessEnvironmentVariableEntry `
                    -EnvironmentDictionary ([Environment]::GetEnvironmentVariables('Process')) `
                    -Name $strLocalBaseVariableName)) {
                [Environment]::SetEnvironmentVariable(
                    $objEntry.Name,
                    [System.Management.Automation.Language.NullString]::Value,
                    'Process')
            }
            [Environment]::SetEnvironmentVariable(
                $strLocalBaseVariableName, $strRevision, 'Process')
            [Environment]::SetEnvironmentVariable('ci', '', 'Process')
            $objEmptyCIProcessEnvironment = [Environment]::GetEnvironmentVariables('Process')
            $arrEmptyCIProcessEntries = @(Get-ProcessEnvironmentVariableEntry `
                -EnvironmentDictionary $objEmptyCIProcessEnvironment -Name 'CI')
            if (@($arrEmptyCIProcessEntries | Where-Object {
                        [string]::Equals($_.Value, '', [StringComparison]::Ordinal)
                    }).Count -gt 0) {
                $boolLowercaseEmptyCIRejected = $false
                try {
                    $null = Get-LocalPullRequestBaseRevisionFromEnvironment -ErrorAction Stop `
                        -RepositoryRootPath $strFixtureRoot `
                        -SelfTest $true `
                        -HasOtherMode $false
                } catch {
                    if (-not $_.Exception.Message.Contains(
                            'only to a local SelfTest outside CI',
                            [StringComparison]::Ordinal
                        )) {
                        throw
                    }
                    $boolLowercaseEmptyCIRejected = $true
                }
                if (-not $boolLowercaseEmptyCIRejected) {
                    throw 'The production reader ignored a lowercase empty CI process marker.'
                }
            }

            foreach ($strMarkerName in @('CI', 'GITHUB_ACTIONS')) {
                foreach ($objEntry in @(Get-ProcessEnvironmentVariableEntry `
                        -EnvironmentDictionary ([Environment]::GetEnvironmentVariables('Process')) `
                        -Name $strMarkerName)) {
                    [Environment]::SetEnvironmentVariable(
                        $objEntry.Name,
                        [System.Management.Automation.Language.NullString]::Value,
                        'Process')
                }
            }
            [Environment]::SetEnvironmentVariable(
                $strLocalBaseVariableName, $strRevision, 'Process')
            [Environment]::SetEnvironmentVariable('github_actions', '1', 'Process')
            $boolLowercaseGitHubActionsRejected = $false
            try {
                $null = Get-LocalPullRequestBaseRevisionFromEnvironment -ErrorAction Stop `
                    -RepositoryRootPath $strFixtureRoot `
                    -SelfTest $true `
                    -HasOtherMode $false
            } catch {
                if (-not $_.Exception.Message.Contains(
                        'only to a local SelfTest outside CI',
                        [StringComparison]::Ordinal
                    )) {
                    throw
                }
                $boolLowercaseGitHubActionsRejected = $true
            }
            if (-not $boolLowercaseGitHubActionsRejected) {
                throw 'The production reader ignored a lowercase GitHub Actions process marker.'
            }
        } finally {
            $objProcessEnvironmentAfterProbe = [Environment]::GetEnvironmentVariables('Process')
            foreach ($strProbeName in @(
                    $strLocalBaseVariableName, 'CI', 'GITHUB_ACTIONS'
                )) {
                foreach ($objEntry in @(Get-ProcessEnvironmentVariableEntry `
                        -EnvironmentDictionary $objProcessEnvironmentAfterProbe `
                        -Name $strProbeName)) {
                    [Environment]::SetEnvironmentVariable(
                        $objEntry.Name,
                        [System.Management.Automation.Language.NullString]::Value,
                        'Process')
                }
            }
        }
    }
    $arrFixtureProbeName = @('AGENT_INSTRUCTIONS_LOCAL_PR_BASE_REVISION', 'CI', 'GITHUB_ACTIONS', 'GIT_NO_REPLACE_OBJECTS')
    $strFixtureEnvironmentMarker = 'local-pr-base-fixture-marker'
    $hashtableBaseFixture = @{
        strFixtureRoot = $RepositoryRootPath
        strRevision = $Revision
        arrFixtureProbeName = $arrFixtureProbeName
        strFixtureEnvironmentMarker = $strFixtureEnvironmentMarker
    }
    $arrBaseFixtureFunctions = @(
        'Get-LocalPullRequestBaseRevisionFromEnvironment', 'Get-ProcessEnvironmentVariableEntry',
        'Resolve-ExactFixtureFileSystemPath', 'Assert-WindowsSafeRepositoryRelativePath', 'Format-RepositoryPathDiagnostic',
        'Resolve-LocalPullRequestBaseRevision', 'Resolve-GitCommitRevision', 'Assert-NoActiveGitGraftFile', 'Get-GitGraftPath',
        'ConvertFrom-GitGraftPathOutput', 'ConvertFrom-StrictUtf8Data', 'Read-BoundedProcessData',
        'Close-AgentInstructionProcessResource', 'Read-BoundedStreamData', 'Write-AgentInstructionFailureDetail'
    )
    $arrFixtureSeedName = @('Keys') + $arrFixtureProbeName
    if (-not $IsWindows) {
        $arrFixtureSeedName += 'cI'
    }
    $objPriorFixtureEnvironment = [Collections.Generic.Dictionary[string, object]]::new([StringComparer]::Ordinal)
    try {
        foreach ($strFixtureSeedName in $arrFixtureSeedName) {
            $objPriorFixtureEnvironment.Add(
                $strFixtureSeedName, [Environment]::GetEnvironmentVariable($strFixtureSeedName, 'Process'))
            [Environment]::SetEnvironmentVariable($strFixtureSeedName, $strFixtureEnvironmentMarker, 'Process')
        }
        Invoke-AgentEnvironmentFixtureChild -Action $scriptblockProcessBase -Context $hashtableBaseFixture `
            -DefinitionName $arrBaseFixtureFunctions
    } finally {
        foreach ($objPriorFixtureEntry in $objPriorFixtureEnvironment.GetEnumerator()) {
            $objRestoreFixtureValue = if ($null -eq $objPriorFixtureEntry.Value) {
                [System.Management.Automation.Language.NullString]::Value
            } else {
                $objPriorFixtureEntry.Value
            }
            [Environment]::SetEnvironmentVariable($objPriorFixtureEntry.Key, $objRestoreFixtureValue, 'Process')
        }
    }
}

function Assert-PublishedBaselineCapacitySelfTest {
    # .SYNOPSIS
    # Separates current instruction capacity from complete historical metadata.
    #
    # .DESCRIPTION
    # Uses real Git commits and the process environment to compare local HEAD,
    # explicit PR-base and supported case-variant contexts. Checks revision
    # transitions, invalid baselines and existing reader bounds.
    #
    # .PARAMETER MaximumMetadataUtcDate
    # The UTC date already captured by the loaded validator in yyyy-MM-dd form.
    # The initial local clock control requires this date to agree with Main.
    #
    # .EXAMPLE
    # Assert-PublishedBaselineCapacitySelfTest -MaximumMetadataUtcDate $script:strMaximumMetadataUtcDate
    #
    # # Passes the date already captured by the loaded validator.
    # # Output: none when all baseline and metadata controls pass.
    #
    # .EXAMPLE
    # $hashtableArguments = @{ MaximumMetadataUtcDate = $script:strMaximumMetadataUtcDate }
    # Assert-PublishedBaselineCapacitySelfTest @hashtableArguments
    #
    # # Output: none when local and PR-base transitions pass.
    # # Throws if a baseline or metadata control fails.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. Failed controls throw.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract may change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.2.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param([Parameter(Mandatory)][string] $MaximumMetadataUtcDate)

    $strAgentsZeroWidthLookalikePath = 'AGENTS' + [char]0x200B + '.md'
    $arrHistoricalPaths = @('AGENTS.md', 'OTHER.md', $strAgentsZeroWidthLookalikePath)
    $strNewDocumentRelativePath = 'docs/new-versioned.md'
    $strStagedProbePath = 'docs/staged-probe.md'
    $strReplacementProbePath = 'replacement-probe.md'

    $scriptblockAssertFixtureGraftPath = {
        if (-not [IO.Directory]::Exists($strFixtureGitDirectory)) {
            throw 'The Git ancestry fixture does not use its expected ordinary .git directory.'
        }
        $strResolvedGitGraftPath = Get-GitGraftPath -ErrorAction Stop -RepositoryRootPath $strFixtureRoot
        if (-not [string]::Equals([IO.Path]::GetFullPath($strResolvedGitGraftPath),
                $strGitGraftPath, [StringComparison]::Ordinal)) {
            throw 'Git resolved the fixture graft path outside its expected .git/info/grafts path.'
        }
        Assert-NoActiveGitGraftFile -ErrorAction Stop -RepositoryRootPath $strFixtureRoot
    }
    $scriptblockStagedProof = {
        Set-Variable -Name 'hashtableRuntimeContext' -Value @{ NodeApplicationContext = $null } -ErrorAction Stop
        Write-Verbose 'Testing staged Git input against a temporary blob replacement.'
        $strCandidateStagedProbeFullPath = Get-WindowsSafeRepositoryPath -ErrorAction Stop `
            -RepositoryRootPath $strFixtureRoot -RepositoryRelativePath $strStagedProbePath
        $strStagedProbeFullPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path $strCandidateStagedProbeFullPath
        $strCandidateReplacementProbeFullPath = Get-WindowsSafeRepositoryPath -ErrorAction Stop `
            -RepositoryRootPath $strFixtureRoot -RepositoryRelativePath $strReplacementProbePath
        $strReplacementProbeFullPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path $strCandidateReplacementProbeFullPath
        $strStagedProbeContent = "Staged source content.`n"
        $strReplacementProbeContent = "Replacement content.`n"
        $strStagedBlobId = $null
        $boolStagedReplacementCreated = $false
        $boolStagedProbeIndexed = $false
        try {
            [IO.File]::WriteAllText(
                $strStagedProbeFullPath,
                $strStagedProbeContent,
                [Text.UTF8Encoding]::new($false))
            [IO.File]::WriteAllText(
                $strReplacementProbeFullPath,
                $strReplacementProbeContent,
                [Text.UTF8Encoding]::new($false))
            & git -C $strFixtureRoot -c core.autocrlf=false add -- $strStagedProbePath
            if ($LASTEXITCODE -ne 0) {
                throw 'Staged replacement fixture indexing failed.'
            }
            $boolStagedProbeIndexed = $true
            $strStagedBlobId = Get-GitRegularFileBlobId -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
                -RepositoryRelativePath $strStagedProbePath
            $strReplacementBlobId = ([string](& git -C $strFixtureRoot hash-object -w -- `
                    $strReplacementProbeFullPath)).Trim()
            if ($LASTEXITCODE -ne 0 -or $strStagedBlobId -cnotmatch '\A[0-9a-f]{40}\z' -or
                $strReplacementBlobId -cnotmatch '\A[0-9a-f]{40}\z') {
                throw 'Staged replacement fixture blob identities were invalid.'
            }
            $null = & git -C $strFixtureRoot replace $strStagedBlobId $strReplacementBlobId
            if ($LASTEXITCODE -ne 0) {
                throw 'Staged replacement fixture reference creation failed.'
            }
            $boolStagedReplacementCreated = $true
            $strUnprotectedStagedContent = [string](& git -C $strFixtureRoot `
                    cat-file blob $strStagedBlobId)
            if ($LASTEXITCODE -ne 0 -or -not $strUnprotectedStagedContent.Contains(
                    'Replacement content.', [StringComparison]::Ordinal)) {
                throw 'The staged replacement fixture did not expose replacement content.'
            }
            $arrStagedReplacementPaths = @(Read-GitStagedInputPath -ErrorAction Stop `
                -RepositoryRootPath $strFixtureRoot -MaximumBytes 32768)
            $setExactReplacementPathNames = [Collections.Generic.HashSet[string]]::new(
                [string[]]$arrStagedReplacementPaths,
                [StringComparer]::Ordinal
            )
            if (-not $setExactReplacementPathNames.Contains($strStagedProbePath)) {
                throw 'Staged replacement input discovery omitted the fixture path.'
            }
            if (-not $IsWindows) {
                $objStagedFixtureItem = Microsoft.PowerShell.Management\Get-Item `
                    -LiteralPath $strStagedProbeFullPath -Force -ErrorAction Stop
                if (-not (Test-UnixRepositoryRegularInput -ErrorAction Stop `
                        -FileSystemItem $objStagedFixtureItem -Path $strStagedProbeFullPath -UseNativeProbe)) {
                    throw 'The staged fixture child did not classify its regular file with the native probe.'
                }
            }
            $arrStagedReplacementBytes = Read-RepositoryInputData -ErrorAction Stop `
                -Path $strStagedProbeFullPath `
                -RepositoryRootPath $strFixtureRoot `
                -RepositoryRelativePath $strStagedProbePath `
                -DisplayName 'staged replacement fixture' `
                -MaximumBytes 32768 `
                -RequireIndexContentMatch
            $strProtectedStagedContent = ConvertFrom-StrictUtf8Data -ErrorAction Stop `
                -Bytes $arrStagedReplacementBytes -DisplayName 'staged replacement fixture'
            if (-not [string]::Equals(
                    $strProtectedStagedContent,
                    $strStagedProbeContent,
                    [StringComparison]::Ordinal)) {
                throw 'A Git replacement ref altered staged validator input.'
            }
        } finally {
            if ($boolStagedReplacementCreated) {
                $null = & git -C $strFixtureRoot replace -d $strStagedBlobId
                if ($LASTEXITCODE -ne 0) {
                    throw 'Staged replacement fixture reference cleanup failed.'
                }
            }
            if ($boolStagedProbeIndexed) {
                & git -C $strFixtureRoot update-index --force-remove -- $strStagedProbePath
                if ($LASTEXITCODE -ne 0) {
                    throw 'Staged replacement fixture index cleanup failed.'
                }
            }
            foreach ($strTemporaryPath in @($strStagedProbeFullPath, $strReplacementProbeFullPath)) {
                if ([IO.File]::Exists($strTemporaryPath)) {
                    [IO.File]::Delete($strTemporaryPath)
                }
            }
        }
    }
    $scriptblockReplacementProof = {
        $script:strMaximumMetadataUtcDate = $MaximumMetadataUtcDate
        Set-Variable -Name 'hashtableRuntimeContext' -Value @{ NodeApplicationContext = $null } -ErrorAction Stop
        $boolBaseReplacementCreated = $false
        $boolHeadReplacementCreated = $false
        $null = & git -C $strFixtureRoot replace $strRevision $strUnrelatedRevision
        if ($LASTEXITCODE -ne 0) {
            throw 'Git replacement-ref fixture creation failed.'
        }
        $boolBaseReplacementCreated = $true
        $strGitNoReplaceObjectsName = 'GIT_NO_REPLACE_OBJECTS'
        $objReplacementProofFailure = $null
        try {
            if ($null -ne [Environment]::GetEnvironmentVariable(
                    $strGitNoReplaceObjectsName, 'Process')) {
                throw 'Git replacement-ref fixture could not clear the process setting.'
            }
            $arrUnprotectedReplacementReadArguments = @(
                '-C', $strFixtureRoot,
                'cat-file', 'blob', "$strRevision`:$strNewDocumentRelativePath"
            )
            $strUnprotectedReplacementContent = [string](& git @arrUnprotectedReplacementReadArguments)
            if ($LASTEXITCODE -ne 0 -or -not $strUnprotectedReplacementContent.Contains(
                    'Follow the current procedure.', [StringComparison]::Ordinal)) {
                throw 'The Git replacement-ref fixture did not expose replacement content.'
            }
            $hashtableReplacementProofArguments = @{
                RepositoryRootPath = $strFixtureRoot
                Revision = $strRevision
                SelfTest = $true
                HasOtherMode = $false
                IsCIEnvironment = $false
            }
            $strReplacementProofRevision =
                Resolve-LocalPullRequestBaseRevision -ErrorAction Stop @hashtableReplacementProofArguments
            if ($null -ne [Environment]::GetEnvironmentVariable(
                    $strGitNoReplaceObjectsName, 'Process')) {
                throw 'Explicit PR-base resolution did not restore the Git environment.'
            }
            $hashtableReplacementBaselineArguments = @{
                RepositoryRootPath = $strFixtureRoot
                RepositoryRelativePath = 'AGENTS.md'
                MaximumBytes = 32768
                BaselineRevision = $strRevision
            }
            $objReplacementProofContext =
                Get-PublishedBaselineDocumentContext @hashtableReplacementBaselineArguments -ErrorAction Stop
            if (-not [string]::Equals(
                    $strReplacementProofRevision, $strRevision, [StringComparison]::Ordinal) -or
                -not [string]::Equals(
                    $objReplacementProofContext.ParentContent,
                    $strParent,
                    [StringComparison]::Ordinal)) {
                throw 'A Git replacement ref altered explicit PR-base resolution or content.'
            }
            if ($null -ne [Environment]::GetEnvironmentVariable(
                    $strGitNoReplaceObjectsName, 'Process')) {
                throw 'Explicit baseline reading did not restore the Git environment.'
            }
            $null = & git -C $strFixtureRoot replace -d $strRevision
            if ($LASTEXITCODE -ne 0) {
                throw 'Baseline replacement fixture cleanup failed before ancestry testing.'
            }
            $boolBaseReplacementCreated = $false
            $strCurrentAgentsPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
                [IO.Path]::Combine($strFixtureRoot, 'AGENTS.md'))
            $strCurrentAgentsBlobId = ([string](& git -C $strFixtureRoot `
                    hash-object -w -- $strCurrentAgentsPath)).Trim()
            if ($LASTEXITCODE -ne 0 -or $strCurrentAgentsBlobId -cnotmatch '\A[0-9a-f]{40}\z') {
                throw 'Current-content HEAD replacement blob creation failed.'
            }
            & git -C $strFixtureRoot update-index --cacheinfo `
                "100644,$strCurrentAgentsBlobId,AGENTS.md"
            if ($LASTEXITCODE -ne 0) {
                throw 'Current-content HEAD replacement index setup failed.'
            }
            $strCurrentAgentsTreeId = ([string](& git -C $strFixtureRoot write-tree)).Trim()
            if ($LASTEXITCODE -ne 0 -or $strCurrentAgentsTreeId -cnotmatch '\A[0-9a-f]{40}\z') {
                throw 'Current-content HEAD replacement tree creation failed.'
            }
            & git -C $strFixtureRoot reset --quiet HEAD -- AGENTS.md
            if ($LASTEXITCODE -ne 0) {
                throw 'Current-content HEAD replacement index restoration failed.'
            }
            $arrCurrentContentReplacementCommitArguments = @(
                '-C', $strFixtureRoot,
                '-c', 'user.name=Fixture',
                '-c', 'user.email=fixture@example.invalid',
                '-c', 'commit.gpgsign=false',
                'commit-tree', $strCurrentAgentsTreeId, '-m', 'current-content-replacement'
            )
            $strCurrentContentReplacementRevision = (
                [string](& git @arrCurrentContentReplacementCommitArguments)
            ).Trim()
            if ($LASTEXITCODE -ne 0 -or
                $strCurrentContentReplacementRevision -cnotmatch '\A[0-9a-f]{40}\z') {
                throw 'Current-content HEAD replacement commit creation failed.'
            }
            $null = & git -C $strFixtureRoot replace `
                $strTaskHeadRevision $strCurrentContentReplacementRevision
            if ($LASTEXITCODE -ne 0) {
                throw 'Current-content HEAD replacement-ref fixture creation failed.'
            }
            $boolHeadReplacementCreated = $true
            $null = & git -C $strFixtureRoot diff --quiet HEAD -- AGENTS.md
            if ($LASTEXITCODE -ne 0) {
                throw 'The unprotected HEAD diff control did not follow replacement content.'
            }
            $null = & git -C $strFixtureRoot replace `
                $strRevision $strCurrentContentReplacementRevision
            if ($LASTEXITCODE -ne 0) {
                throw 'Current-content explicit-base replacement-ref fixture creation failed.'
            }
            $boolBaseReplacementCreated = $true
            $null = & git -C $strFixtureRoot diff --quiet $strRevision -- AGENTS.md
            if ($LASTEXITCODE -ne 0) {
                throw 'The unprotected explicit-base diff control did not follow replacement content.'
            }
            $hashtableCurrentContentBaselineArguments = @{
                RepositoryRootPath = $strFixtureRoot
                RepositoryRelativePath = 'AGENTS.md'
                MaximumBytes = 32768
                BaselineRevision = $strRevision
            }
            $objExplicitReplacementProofContext =
                Get-PublishedBaselineDocumentContext -ErrorAction Stop @hashtableCurrentContentBaselineArguments
            if (-not [string]::Equals(
                    $objExplicitReplacementProofContext.ParentContent,
                    $strParent,
                    [StringComparison]::Ordinal) -or
                -not $objExplicitReplacementProofContext.IsWorktreeTransition -or
                $null -ne [Environment]::GetEnvironmentVariable(
                    $strGitNoReplaceObjectsName, 'Process')) {
                throw 'An explicit-base replacement ref altered baseline content or transition state.'
            }
            $null = & git -C $strFixtureRoot diff --quiet HEAD -- AGENTS.md
            if ($LASTEXITCODE -ne 0) {
                throw 'The unprotected default-base diff control did not follow replacement content.'
            }
            $objDefaultReplacementProofContext = Get-PublishedBaselineDocumentContext -ErrorAction Stop `
                -RepositoryRootPath $strFixtureRoot `
                -RepositoryRelativePath 'AGENTS.md' `
                -MaximumBytes 32768
            if (-not [string]::Equals(
                    $objDefaultReplacementProofContext.ParentContent,
                    $strTaskBranchDraft,
                    [StringComparison]::Ordinal) -or
                -not $objDefaultReplacementProofContext.IsWorktreeTransition -or
                $null -ne [Environment]::GetEnvironmentVariable(
                    $strGitNoReplaceObjectsName, 'Process')) {
                throw 'A replacement ref altered the default HEAD baseline or transition state.'
            }
            $objIndexProofFailure = $null
            try {
                & git -C $strFixtureRoot update-index --cacheinfo `
                    "100644,$strCurrentAgentsBlobId,AGENTS.md"
                if ($LASTEXITCODE -ne 0) {
                    throw 'The indexed baseline comparison fixture could not stage its input.'
                }
                foreach ($objIndexedBase in @(
                        @{ Revision = $strRevision; Content = $strParent },
                        @{ Revision = 'HEAD'; Content = $strTaskBranchDraft }
                    )) {
                    $null = & git -C $strFixtureRoot diff --cached --quiet $objIndexedBase.Revision -- AGENTS.md
                    if ($LASTEXITCODE -ne 0) {
                        throw 'The staged comparison fixture did not observe its control tree.'
                    }
                    $hashtableIndexedArguments = @{
                        RepositoryRootPath = $strFixtureRoot
                        RepositoryRelativePath = 'AGENTS.md'
                        MaximumBytes = 32768
                        UseIndexForWorkingTreeTransition = $true
                    }
                    if ($objIndexedBase.Revision -cne 'HEAD') {
                        $hashtableIndexedArguments.BaselineRevision = $objIndexedBase.Revision
                    }
                    $objIndexedBaseline = Get-PublishedBaselineDocumentContext -ErrorAction Stop @hashtableIndexedArguments
                    if (-not $objIndexedBaseline.IsWorktreeTransition -or
                        -not [string]::Equals(
                            $objIndexedBaseline.ParentContent,
                            $objIndexedBase.Content,
                            [StringComparison]::Ordinal
                        ) -or
                        $null -ne [Environment]::GetEnvironmentVariable(
                            $strGitNoReplaceObjectsName, 'Process')) {
                        throw 'The indexed baseline comparison did not preserve the original content and transition.'
                    }
                }
            } catch {
                $objIndexProofFailure = $_
                throw
            } finally {
                try {
                    & git --no-replace-objects -C $strFixtureRoot reset --quiet $strTaskHeadRevision -- AGENTS.md
                    if ($LASTEXITCODE -ne 0) {
                        throw 'The staged comparison fixture could not restore the original index.'
                    }
                } catch {
                    if ($null -eq $objIndexProofFailure) {
                        throw
                    }
                    Write-AgentInstructionFailureDetail -Failure $objIndexProofFailure.Exception -Name 'FixtureIndexRestoreFailure' `
                        -Value $_.Exception
                }
            }
            [Environment]::SetEnvironmentVariable(
                $strGitNoReplaceObjectsName, 'caller-value', 'Process')
            $objRestorationReplacementProofContext = Get-PublishedBaselineDocumentContext -ErrorAction Stop `
                -RepositoryRootPath $strFixtureRoot `
                -RepositoryRelativePath 'AGENTS.md' `
                -MaximumBytes 32768
            if (-not [string]::Equals(
                    $objRestorationReplacementProofContext.ParentContent,
                    $strTaskBranchDraft,
                    [StringComparison]::Ordinal) -or
                -not $objRestorationReplacementProofContext.IsWorktreeTransition -or
                -not [string]::Equals([Environment]::GetEnvironmentVariable(
                        $strGitNoReplaceObjectsName, 'Process'), 'caller-value', [StringComparison]::Ordinal)) {
                throw 'Successful default baseline reading did not restore the caller Git value.'
            }
            [Environment]::SetEnvironmentVariable(
                $strGitNoReplaceObjectsName,
                [System.Management.Automation.Language.NullString]::Value,
                'Process')
            $null = & git -C $strFixtureRoot replace -d $strRevision
            if ($LASTEXITCODE -ne 0) {
                throw 'Current-content explicit-base replacement-ref cleanup failed before ancestry testing.'
            }
            $boolBaseReplacementCreated = $false
            $null = & git -C $strFixtureRoot replace -d $strTaskHeadRevision
            if ($LASTEXITCODE -ne 0) {
                throw 'Current-content HEAD replacement-ref cleanup failed before ancestry testing.'
            }
            $boolHeadReplacementCreated = $false
            [Environment]::SetEnvironmentVariable(
                $strGitNoReplaceObjectsName,
                [System.Management.Automation.Language.NullString]::Value,
                'Process')
            $null = & git -C $strFixtureRoot replace $strTaskHeadRevision $strUnrelatedRevision
            if ($LASTEXITCODE -ne 0) {
                throw 'Git replacement-ref ancestry fixture creation failed.'
            }
            $boolHeadReplacementCreated = $true
            # Keep this negative control in the fixture with its replacement refs visible.
            $intUnprotectedAncestryExitCode = try {
                $null = & git -C $strFixtureRoot merge-base --is-ancestor $strRevision HEAD
                $LASTEXITCODE
            } catch {
                $typeNativeExit = 'System.Management.Automation.NativeCommandExitException' -as [type]
                if ($null -eq $typeNativeExit -or -not $typeNativeExit.IsInstanceOfType($_.Exception) -or
                    $_.Exception.ExitCode -ne 1) {
                    throw
                }
                $_.Exception.ExitCode
            }
            if ($intUnprotectedAncestryExitCode -ne 1) {
                throw 'The unprotected ancestry control did not reject the replaced task head.'
            }
            $strProtectedAncestryRevision = Resolve-LocalPullRequestBaseRevision -ErrorAction Stop `
                @hashtableReplacementProofArguments
            if (-not [string]::Equals(
                    $strProtectedAncestryRevision, $strRevision, [StringComparison]::Ordinal) -or
                $null -ne [Environment]::GetEnvironmentVariable(
                    $strGitNoReplaceObjectsName, 'Process')) {
                throw 'Replacement refs altered protected PR-base ancestry or leaked Git environment state.'
            }
            [Environment]::SetEnvironmentVariable(
                $strGitNoReplaceObjectsName, 'caller-value', 'Process')
            $boolFailedResolutionRejected = $false
            try {
                $hashtableInvalidReplacementArguments = @{
                    RepositoryRootPath = $strFixtureRoot
                    Revision = $strUnrelatedRevision
                    SelfTest = $true
                    HasOtherMode = $false
                    IsCIEnvironment = $false
                }
                $null = Resolve-LocalPullRequestBaseRevision -ErrorAction Stop @hashtableInvalidReplacementArguments
            } catch {
                if ($_.Exception.Message -notmatch 'must be an ancestor') {
                    throw
                }
                $boolFailedResolutionRejected = $true
            }
            $strRestoredGitNoReplaceObjects = [Environment]::GetEnvironmentVariable(
                $strGitNoReplaceObjectsName, 'Process')
            if (-not $boolFailedResolutionRejected -or
                -not [string]::Equals($strRestoredGitNoReplaceObjects, 'caller-value', [StringComparison]::Ordinal)) {
                throw 'A failed ancestry check did not restore the prior Git process value.'
            }

            $strUnavailableBaseline = 'absent-fixture-tree-' + [Guid]::NewGuid().ToString('N')
            $boolBaselineReadFailed = $false
            try {
                $null = Get-PublishedBaselineDocumentContext -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
                    -RepositoryRelativePath 'AGENTS.md' -MaximumBytes 32768 -BaselineRevision $strUnavailableBaseline
            } catch {
                if (-not [string]::Equals($_.Exception.Message,
                        "Could not inspect $strUnavailableBaseline`:AGENTS.md in Git.", [StringComparison]::Ordinal)) {
                    throw
                }
                $boolBaselineReadFailed = $true
            }
            if (-not $boolBaselineReadFailed -or -not [string]::Equals(
                    [Environment]::GetEnvironmentVariable($strGitNoReplaceObjectsName, 'Process'),
                    'caller-value', [StringComparison]::Ordinal)) {
                throw 'An unavailable baseline did not preserve the caller Git process value.'
            }

            # A regular file is not a Git working directory. The path argument
            # remains valid so the native index read produces the failure.
            $strNonRepository = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
                [IO.Path]::Combine($strFixtureRoot, 'AGENTS.md'))
            $boolIndexReadFailed = $false
            try {
                $null = Read-RepositoryInputData -ErrorAction Stop -Path $strNonRepository -RepositoryRootPath $strNonRepository `
                    -RepositoryRelativePath 'AGENTS.md' -DisplayName 'index failure fixture' -MaximumBytes 32768 -RequireIndexContentMatch
            } catch {
                if (-not $_.Exception.Message.StartsWith(
                        'Could not inspect the Git index entry for index failure fixture:',
                        [StringComparison]::Ordinal)) {
                    throw
                }
                $boolIndexReadFailed = $true
            }
            if (-not $boolIndexReadFailed -or -not [string]::Equals(
                    [Environment]::GetEnvironmentVariable($strGitNoReplaceObjectsName, 'Process'),
                    'caller-value', [StringComparison]::Ordinal)) {
                throw 'A failed native index read did not preserve the caller Git process value.'
            }

            if (-not [IO.Directory]::Exists($strFixtureGitDirectory)) {
                throw 'The Git ancestry fixture does not use its expected ordinary .git directory.'
            }
            $strResolvedGitGraftPath = Get-GitGraftPath -ErrorAction Stop -RepositoryRootPath $strFixtureRoot
            if (-not [string]::Equals([IO.Path]::GetFullPath($strResolvedGitGraftPath),
                    $strGitGraftPath, [StringComparison]::Ordinal)) {
                throw 'Git resolved the fixture graft path outside its expected .git/info/grafts path.'
            }
            Assert-NoActiveGitGraftFile -ErrorAction Stop -RepositoryRootPath $strFixtureRoot
            $boolGitGraftDirectoryCreated = $false
            $objGraftDirectoryProofFailure = $null
            try {
                [void]([IO.Directory]::CreateDirectory($strGitGraftPath))
                $boolGitGraftDirectoryCreated = $true
                $boolGraftDirectoryRejected = $false
                try {
                    $null = Resolve-LocalPullRequestBaseRevision -ErrorAction Stop @hashtableReplacementProofArguments
                } catch {
                    if (-not [string]::Equals(
                            $_.Exception.Message,
                            'The repository-local Git graft path is a directory, not an absent file.',
                            [StringComparison]::Ordinal
                        )) {
                        throw
                    }
                    $boolGraftDirectoryRejected = $true
                }
                if (-not $boolGraftDirectoryRejected -or
                    -not [string]::Equals([Environment]::GetEnvironmentVariable(
                            $strGitNoReplaceObjectsName, 'Process'), 'caller-value', [StringComparison]::Ordinal)) {
                    throw 'A directory at info/grafts was accepted or leaked Git environment state.'
                }
            } catch {
                $objGraftDirectoryProofFailure = $_
                throw
            } finally {
                try {
                    if ($boolGitGraftDirectoryCreated -and [IO.Directory]::Exists($strGitGraftPath)) {
                        [IO.Directory]::Delete($strGitGraftPath, $false)
                    }
                } catch {
                    if ($null -eq $objGraftDirectoryProofFailure) {
                        throw
                    }
                    Write-AgentInstructionFailureDetail -Failure $objGraftDirectoryProofFailure.Exception -Name 'FixtureGraftDirectoryCleanupFailure' `
                        -Value $_.Exception
                }
            }

            $boolGitGraftFileCreated = $false
            $objGraftFileProofFailure = $null
            try {
                [IO.File]::WriteAllText(
                    $strGitGraftPath,
                    "$strTaskHeadRevision $strUnrelatedRevision`n",
                    [Text.UTF8Encoding]::new($false))
                $boolGitGraftFileCreated = $true
                $boolGraftRejected = $false
                try {
                    $null = Resolve-LocalPullRequestBaseRevision -ErrorAction Stop @hashtableReplacementProofArguments
                } catch {
                    if ($_.Exception.Message -notmatch 'repository-local Git graft file') {
                        throw
                    }
                    $boolGraftRejected = $true
                }
                if (-not $boolGraftRejected -or
                    -not [string]::Equals(
                        [Environment]::GetEnvironmentVariable(
                            $strGitNoReplaceObjectsName, 'Process'),
                        'caller-value',
                        [StringComparison]::Ordinal
                    )) {
                    throw 'A repository-local graft changed PR-base ancestry or leaked Git environment state.'
                }
            } catch {
                $objGraftFileProofFailure = $_
                throw
            } finally {
                try {
                    if ($boolGitGraftFileCreated -and [IO.File]::Exists($strGitGraftPath)) {
                        [IO.File]::Delete($strGitGraftPath)
                    }
                } catch {
                    if ($null -eq $objGraftFileProofFailure) {
                        throw
                    }
                    Write-AgentInstructionFailureDetail -Failure $objGraftFileProofFailure.Exception -Name 'FixtureGraftFileCleanupFailure' `
                        -Value $_.Exception
                }
            }
        } catch {
            $objReplacementProofFailure = $_
            throw
        } finally {
            $listRefCleanupFailures = [Collections.Generic.List[Exception]]::new()
            foreach ($objRef in @(
                    @{ Created = $boolBaseReplacementCreated; Commit = $strRevision; Name = 'baseline' },
                    @{ Created = $boolHeadReplacementCreated; Commit = $strTaskHeadRevision; Name = 'task head' }
                )) {
                if ($objRef.Created) {
                    try {
                        $null = & git -C $strFixtureRoot replace -d $objRef.Commit
                        if ($LASTEXITCODE -ne 0) {
                            throw "Git $($objRef.Name) replacement-ref fixture cleanup failed."
                        }
                    } catch {
                        $listRefCleanupFailures.Add($_.Exception)
                    }
                }
            }
            if ($listRefCleanupFailures.Count -gt 0) {
                if ($null -eq $objReplacementProofFailure) {
                    throw [AggregateException]::new('The replacement-ref fixture could not remove its owned refs.',
                        $listRefCleanupFailures.ToArray())
                }
                Write-AgentInstructionFailureDetail -Failure $objReplacementProofFailure.Exception `
                    -Name 'FixtureRefCleanupFailures' -Value $listRefCleanupFailures.ToArray()
            }
        }
    }
    $objPrimaryFixtureFailure = $null
    $objProtectedFixture = New-ProtectedAgentTestDirectory -Role 'IntegrationFixtures'
    try {
        $strFixtureRoot = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($objProtectedFixture.Path, 'fixture'))
        Write-Verbose 'Testing local PR-base metadata in an isolated temporary Git repository.'
        $strEmptyHooks = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, 'empty-hooks'))
        $strFixtureGitDirectory = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, '.git'))
        $strGitInfoDirectory = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureGitDirectory, 'info'))
        $strGitGraftPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strGitInfoDirectory, 'grafts'))
        [void][IO.Directory]::CreateDirectory($strFixtureRoot)
        [void][IO.Directory]::CreateDirectory($strEmptyHooks)
        $dictionaryFixturePath = [Collections.Generic.Dictionary[string, string]]::new([StringComparer]::Ordinal)
        foreach ($strRelativeOutput in $arrHistoricalPaths + @(
                $strNewDocumentRelativePath, $strStagedProbePath, $strReplacementProbePath)) {
            $strCandidateOutput = Get-WindowsSafeRepositoryPath -ErrorAction Stop `
                -RepositoryRootPath $strFixtureRoot -RepositoryRelativePath $strRelativeOutput
            $strOutput = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path $strCandidateOutput
            $strOutputParent = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
                [IO.Path]::GetDirectoryName($strOutput))
            [void][IO.Directory]::CreateDirectory($strOutputParent)
            Assert-OwnedGitFixtureOutputWriteability -ErrorAction Stop -Path $strOutput
            $dictionaryFixturePath.Add($strRelativeOutput, $strOutput)
        }
        & git -C $strFixtureRoot -c "init.templateDir=$strEmptyHooks" init --quiet
        if ($LASTEXITCODE -ne 0) {
            throw 'Parent capacity fixture initialization failed.'
        }
        & $scriptblockAssertFixtureGraftPath
        [void][IO.Directory]::CreateDirectory($strGitInfoDirectory)
        Assert-OwnedGitFixtureOutputWriteability -ErrorAction Stop -Path $strGitGraftPath
        $strHeader = "# Historical instructions`n`n**Version:** 1.7.20261001.0`n`n## Metadata`n`n" +
            "- **Status:** Active`n- **Owner:** Fixture`n- **Last Updated:** 2026-10-01`n" +
            "- **Scope:** Parent comparison.`n`n## Procedure`n`n"
        $strParent = $strHeader + ('x' * (65536 - [Text.Encoding]::UTF8.GetByteCount($strHeader)))
        foreach ($strPath in $arrHistoricalPaths) {
            [IO.File]::WriteAllText(
                $dictionaryFixturePath[$strPath],
                $strParent,
                [Text.UTF8Encoding]::new($false)
            )
        }
        & git -C $strFixtureRoot -c core.autocrlf=false add --all
        if ($LASTEXITCODE -ne 0) {
            throw 'Parent capacity fixture indexing failed.'
        }
        $strParentBlob = [string](& git -C $strFixtureRoot hash-object -- AGENTS.md)
        if ($LASTEXITCODE -ne 0) {
            throw 'Parent capacity blob lookup failed.'
        }
        & git -C $strFixtureRoot update-index --add --cacheinfo "100644,$($strParentBlob.Trim()),agents.md"
        if ($LASTEXITCODE -ne 0) {
            throw 'Case-variant parent fixture indexing failed.'
        }
        $arrParentCapacityCommitArguments = @(
            '-C', $strFixtureRoot,
            '-c', 'user.name=Fixture',
            '-c', 'user.email=fixture@example.invalid',
            '-c', 'commit.gpgsign=false',
            '-c', "core.hooksPath=$strEmptyHooks",
            'commit', '--quiet', '--no-gpg-sign', '--message=parent'
        )
        & git @arrParentCapacityCommitArguments
        if ($LASTEXITCODE -ne 0) {
            throw 'Parent capacity fixture commit failed.'
        }
        $strRevision = [string](& git -C $strFixtureRoot rev-parse HEAD)
        if ($LASTEXITCODE -ne 0) {
            throw 'Parent capacity revision lookup failed.'
        }
        $strRevision = $strRevision.Trim()
        Assert-LocalPullRequestBaseProcessFixture -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -Revision $strRevision
        $strLocalBaseVariableName = 'AGENT_INSTRUCTIONS_LOCAL_PR_BASE_REVISION'

        $objLowercaseBaseEnvironment = [Collections.Specialized.OrderedDictionary]::new(
            [StringComparer]::Ordinal)
        $objLowercaseBaseEnvironment.Add(
            'agent_instructions_local_pr_base_revision', $strRevision)
        $strLowercaseEnvironmentBase = Get-LocalPullRequestBaseRevisionFromEnvironment -ErrorAction Stop `
            -RepositoryRootPath $strFixtureRoot `
            -SelfTest $true `
            -HasOtherMode $false `
            -EnvironmentDictionary $objLowercaseBaseEnvironment
        if (-not [string]::Equals(
                $strLowercaseEnvironmentBase, $strRevision, [StringComparison]::Ordinal)) {
            throw 'A lowercase local PR-base variable name was not recognized.'
        }

        $objSameValueBaseEnvironment = [Collections.Specialized.OrderedDictionary]::new(
            [StringComparer]::Ordinal)
        $objSameValueBaseEnvironment.Add($strLocalBaseVariableName, $strRevision)
        $objSameValueBaseEnvironment.Add(
            'agent_instructions_local_pr_base_revision', $strRevision)
        $strSameValueEnvironmentBase = Get-LocalPullRequestBaseRevisionFromEnvironment -ErrorAction Stop `
            -RepositoryRootPath $strFixtureRoot `
            -SelfTest $true `
            -HasOtherMode $false `
            -EnvironmentDictionary $objSameValueBaseEnvironment
        if (-not [string]::Equals(
                $strSameValueEnvironmentBase, $strRevision, [StringComparison]::Ordinal)) {
            throw 'Identical case-variant local PR-base values were not accepted.'
        }

        $objConflictingBaseEnvironment = [Collections.Specialized.OrderedDictionary]::new(
            [StringComparer]::Ordinal)
        $objConflictingBaseEnvironment.Add($strLocalBaseVariableName, $strRevision)
        $objConflictingBaseEnvironment.Add(
            'agent_instructions_local_pr_base_revision', ('0' * 40))
        $boolConflictingBaseValuesRejected = $false
        try {
            $null = Get-LocalPullRequestBaseRevisionFromEnvironment -ErrorAction Stop `
                -RepositoryRootPath $strFixtureRoot `
                -SelfTest $true `
                -HasOtherMode $false `
                -EnvironmentDictionary $objConflictingBaseEnvironment
        } catch {
            if (-not [string]::Equals(
                    $_.Exception.Message,
                    'Case variants of the local PR-base environment variable contain conflicting values.',
                    [StringComparison]::Ordinal
                )) {
                throw
            }
            $boolConflictingBaseValuesRejected = $true
        }
        if (-not $boolConflictingBaseValuesRejected) {
            throw 'Conflicting case-variant local PR-base values were accepted.'
        }

        $objLowercaseCIMarkerEnvironment = [Collections.Specialized.OrderedDictionary]::new(
            [StringComparer]::Ordinal)
        $objLowercaseCIMarkerEnvironment.Add($strLocalBaseVariableName, $strRevision)
        $objLowercaseCIMarkerEnvironment.Add('ci', '')
        $boolLowercaseEmptyCIMarkerRejected = $false
        try {
            $null = Get-LocalPullRequestBaseRevisionFromEnvironment -ErrorAction Stop `
                -RepositoryRootPath $strFixtureRoot `
                -SelfTest $true `
                -HasOtherMode $false `
                -EnvironmentDictionary $objLowercaseCIMarkerEnvironment
        } catch {
            if (-not $_.Exception.Message.Contains(
                    'only to a local SelfTest outside CI',
                    [StringComparison]::Ordinal
                )) {
                throw
            }
            $boolLowercaseEmptyCIMarkerRejected = $true
        }
        if (-not $boolLowercaseEmptyCIMarkerRejected) {
            throw 'A lowercase empty CI marker was ignored for the local PR-base setting.'
        }
        $strCurrent = $strHeader.Replace('2026-10-01', $MaximumMetadataUtcDate).Replace('20261001', $MaximumMetadataUtcDate.Replace('-', '')) + "Current procedure.`n"
        [IO.File]::WriteAllText($dictionaryFixturePath['AGENTS.md'], $strCurrent, [Text.UTF8Encoding]::new($false))
        $strExplicitParent = Read-PublishedBaselineDocumentText -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
            -Revision $strRevision -RepositoryRelativePath 'AGENTS.md' -CurrentMaximumBytes 32768
        $objLoadedCheckerFunction = Get-Command -Name Get-PublishedBaselineDocumentContext `
            -CommandType Function -ErrorAction Stop
        $strCheckerPath = $objLoadedCheckerFunction.ScriptBlock.File
        $objLoadedCheckerAst = $objLoadedCheckerFunction.ScriptBlock.Ast
        while ($null -ne $objLoadedCheckerAst.Parent) {
            $objLoadedCheckerAst = $objLoadedCheckerAst.Parent
        }
        if ($objLoadedCheckerAst -isnot [Management.Automation.Language.ScriptBlockAst] -or
            -not [string]::Equals($objLoadedCheckerAst.Extent.File, $strCheckerPath, [StringComparison]::Ordinal)) {
            throw 'The local fixture clock requires the exact loaded validator script.'
        }
        $arrLoadedCheckerLines = @(Get-AgentInstructionFixtureClockAnchor -ErrorAction Stop -CheckerContent $objLoadedCheckerAst.Extent.Text)
        $objLocalParent = Invoke-AgentInstructionFixtureClock -ErrorAction Stop -CheckerPath $strCheckerPath -AnchorLines $arrLoadedCheckerLines `
            -UtcNow ([DateTimeOffset]::Parse($MaximumMetadataUtcDate + 'T00:00:00Z')) -LocalOnly -RequireLocal -Action {
            Get-PublishedBaselineDocumentContext -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
                -RepositoryRelativePath 'AGENTS.md' -MaximumBytes 32768
        }
        if (-not [string]::Equals($strExplicitParent, $strParent, [StringComparison]::Ordinal) -or
            -not [string]::Equals($objLocalParent.ParentContent, $strParent, [StringComparison]::Ordinal) -or
            -not $objLocalParent.IsWorktreeTransition -or
            -not [string]::Equals($objLocalParent.ExpectedUtcDate, $MaximumMetadataUtcDate,
                [StringComparison]::Ordinal)) {
            throw 'Complete historical metadata did not survive both parent callers.'
        }
        if (@(Get-PublishedEndpointMetadataFailure -ErrorAction Stop -Name 'AGENTS.md' -CurrentContent $strCurrent `
                    -ParentContent $strExplicitParent -ExpectedUtcDate $MaximumMetadataUtcDate -IsNewDocumentTransition $false).Count -ne 0) {
            throw 'Valid shrinking metadata transition was rejected.'
        }
        foreach ($objCase in @(
                @{ Current = $strCurrent.Replace('1.7.', '0.7.'); Parent = $strExplicitParent },
                @{ Current = $strCurrent; Parent = $strExplicitParent.Replace('2026-10-01', 'invalid-date') }
            )) {
            $hashtableParentMetadataArguments = @{
                Name = 'AGENTS.md'
                CurrentContent = $objCase.Current
                ParentContent = $objCase.Parent
                ExpectedUtcDate = $MaximumMetadataUtcDate
                IsNewDocumentTransition = $false
            }
            $arrParentMetadataFailures = @(
                Get-PublishedEndpointMetadataFailure -ErrorAction Stop @hashtableParentMetadataArguments
            )
            if ($arrParentMetadataFailures.Count -eq 0) {
                throw 'Historical compatibility discarded a real parent metadata failure.'
            }
        }
        $hashtableEmptyPullRequestBaseArguments = @{
            RepositoryRootPath = $strFixtureRoot
            Revision = ''
            RevisionIsPresent = $false
            SelfTest = $false
            HasOtherMode = $false
            IsCIEnvironment = $false
        }
        $strEmptyPullRequestBaseRevision =
            Resolve-LocalPullRequestBaseRevision -ErrorAction Stop @hashtableEmptyPullRequestBaseArguments
        if (-not [string]::Equals(
                $strEmptyPullRequestBaseRevision, '', [StringComparison]::Ordinal)) {
            throw 'An unset local PR-base revision did not preserve the default baseline.'
        }
        $hashtableValidPullRequestBaseArguments = @{
            RepositoryRootPath = $strFixtureRoot
            Revision = $strRevision
            SelfTest = $true
            HasOtherMode = $false
            IsCIEnvironment = $false
        }
        $strResolvedPullRequestBaseRevision =
            Resolve-LocalPullRequestBaseRevision -ErrorAction Stop @hashtableValidPullRequestBaseArguments
        if (-not [string]::Equals(
                $strResolvedPullRequestBaseRevision, $strRevision, [StringComparison]::Ordinal)) {
            throw 'A valid local PR-base revision was not preserved exactly.'
        }
        & git -C $strFixtureRoot update-index --force-remove -- agents.md
        if ($LASTEXITCODE -ne 0) {
            throw 'Case-variant parent fixture cleanup failed before task-branch commits.'
        }
        $strTaskBranchDraft = $strCurrent.Replace('Current procedure.', 'Earlier unmerged draft.')
        [IO.File]::WriteAllText(
            $dictionaryFixturePath['AGENTS.md'],
            $strTaskBranchDraft,
            [Text.UTF8Encoding]::new($false)
        )
        & git -C $strFixtureRoot -c core.autocrlf=false add -- AGENTS.md
        if ($LASTEXITCODE -ne 0) {
            throw 'Task-branch draft fixture indexing failed.'
        }
        $arrDraftCommitArguments = @(
            '-C', $strFixtureRoot,
            '-c', 'user.name=Fixture',
            '-c', 'user.email=fixture@example.invalid',
            '-c', 'commit.gpgsign=false',
            '-c', "core.hooksPath=$strEmptyHooks",
            'commit', '--quiet', '--no-gpg-sign', '--message=draft'
        )
        & git @arrDraftCommitArguments
        if ($LASTEXITCODE -ne 0) {
            throw 'Task-branch draft fixture commit failed.'
        }
        $strTaskHeadRevision = ([string](& git -C $strFixtureRoot rev-parse HEAD)).Trim()
        if ($LASTEXITCODE -ne 0 -or $strTaskHeadRevision -cnotmatch '^[0-9a-f]{40}$') {
            throw 'Task-branch draft fixture revision lookup failed.'
        }
        [IO.File]::WriteAllText(
            $dictionaryFixturePath['AGENTS.md'],
            $strCurrent,
            [Text.UTF8Encoding]::new($false)
        )
        $strNewVersionedDocument = "# New versioned fixture`n`n**Version:** " +
            "1.0.$($MaximumMetadataUtcDate.Replace('-', '')).0`n`n## Metadata`n`n" +
            "- **Status:** Active`n- **Owner:** Fixture Maintainers`n" +
            "- **Last Updated:** $MaximumMetadataUtcDate`n- **Scope:** PR-base transition.`n`n" +
            "## Procedure`n`nFollow the current procedure.`n"
        [IO.File]::WriteAllText(
            $dictionaryFixturePath[$strNewDocumentRelativePath],
            $strNewVersionedDocument,
            [Text.UTF8Encoding]::new($false)
        )
        & git -C $strFixtureRoot -c core.autocrlf=false add -- $strNewDocumentRelativePath
        if ($LASTEXITCODE -ne 0) {
            throw 'New-document PR-base fixture indexing failed.'
        }
        $arrStagedPaths = @(Read-GitStagedInputPath -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -MaximumBytes 32768)
        $setExactStagedPathNames = [Collections.Generic.HashSet[string]]::new(
            [string[]]$arrStagedPaths,
            [StringComparer]::Ordinal
        )
        if (-not $setExactStagedPathNames.Contains($strNewDocumentRelativePath)) {
            throw 'The staged PR-base fixture path was not discovered.'
        }
        $arrNewDocumentCommitArguments = @(
            '-C', $strFixtureRoot,
            '-c', 'user.name=Fixture',
            '-c', 'user.email=fixture@example.invalid',
            '-c', 'commit.gpgsign=false',
            '-c', "core.hooksPath=$strEmptyHooks",
            'commit', '--quiet', '--no-gpg-sign', '--message=new-document'
        )
        & git @arrNewDocumentCommitArguments
        if ($LASTEXITCODE -ne 0) {
            throw 'New-document task-branch fixture commit failed.'
        }
        $strTaskHeadRevision = ([string](& git -C $strFixtureRoot rev-parse HEAD)).Trim()
        if ($LASTEXITCODE -ne 0 -or $strTaskHeadRevision -cnotmatch '^[0-9a-f]{40}$') {
            throw 'New-document task-branch fixture revision lookup failed.'
        }
        $hashtablePullRequestBaseDocumentArguments = @{
            RepositoryRootPath = $strFixtureRoot
            RepositoryRelativePath = 'AGENTS.md'
            MaximumBytes = 32768
            BaselineRevision = $strRevision
        }
        $scriptblockPullRequestBaseDocumentContext = {
            Get-PublishedBaselineDocumentContext -ErrorAction Stop @hashtablePullRequestBaseDocumentArguments
        }
        $hashtablePullRequestBaseClockArguments = @{
            CheckerPath = $strCheckerPath
            UtcNow = [DateTimeOffset]::Parse($MaximumMetadataUtcDate + 'T00:00:00Z')
            AnchorLines = $arrLoadedCheckerLines
            LocalOnly = $true
            RequireLocal = $true
            Action = $scriptblockPullRequestBaseDocumentContext
        }
        $objExplicitPullRequestBaseContext =
            Invoke-AgentInstructionFixtureClock -ErrorAction Stop @hashtablePullRequestBaseClockArguments
        $hashtableTaskHeadDocumentArguments = @{
            RepositoryRootPath = $strFixtureRoot
            RepositoryRelativePath = 'AGENTS.md'
            MaximumBytes = 32768
        }
        $scriptblockTaskHeadDocumentContext = {
            Get-PublishedBaselineDocumentContext -ErrorAction Stop @hashtableTaskHeadDocumentArguments
        }
        $hashtableTaskHeadClockArguments = @{
            CheckerPath = $strCheckerPath
            UtcNow = [DateTimeOffset]::Parse($MaximumMetadataUtcDate + 'T00:00:00Z')
            AnchorLines = $arrLoadedCheckerLines
            LocalOnly = $true
            RequireLocal = $true
            Action = $scriptblockTaskHeadDocumentContext
        }
        $objTaskHeadContext = Invoke-AgentInstructionFixtureClock -ErrorAction Stop @hashtableTaskHeadClockArguments
        if (-not [string]::Equals(
                $objExplicitPullRequestBaseContext.ParentRevision, $strRevision, [StringComparison]::Ordinal) -or
            -not [string]::Equals(
                $objExplicitPullRequestBaseContext.ParentContent, $strParent, [StringComparison]::Ordinal) -or
            -not $objExplicitPullRequestBaseContext.IsWorktreeTransition -or
            -not [string]::Equals(
                $objExplicitPullRequestBaseContext.ExpectedUtcDate,
                $MaximumMetadataUtcDate,
                [StringComparison]::Ordinal) -or
            -not [string]::Equals(
                $objTaskHeadContext.ParentRevision, 'HEAD', [StringComparison]::Ordinal) -or
            -not [string]::Equals(
                $objTaskHeadContext.ParentContent, $strTaskBranchDraft, [StringComparison]::Ordinal)) {
            throw 'Local PR-base selection did not separate the explicit base from task-branch HEAD.'
        }
        $hashtablePullRequestBaseMetadataArguments = @{
            Name = 'AGENTS.md'
            CurrentContent = $strCurrent
            ParentContent = $objExplicitPullRequestBaseContext.ParentContent
            ExpectedUtcDate = $MaximumMetadataUtcDate
            IsNewDocumentTransition = $false
        }
        $arrPullRequestBaseMetadataFailures = @(
            Get-PublishedEndpointMetadataFailure -ErrorAction Stop @hashtablePullRequestBaseMetadataArguments
        )
        if ($arrPullRequestBaseMetadataFailures.Count -ne 0) {
            throw 'A date-reset revision valid against the explicit PR base was rejected.'
        }
        $strNonzeroDateResetRevision = [regex]::Replace(
            $strCurrent, '(?m)(^\*\*Version:\*\* [0-9]+\.[0-9]+\.[0-9]{8})\.0$', '$1.1')
        $hashtableNonzeroDateResetArguments = @{
            Name = 'AGENTS.md'
            CurrentContent = $strNonzeroDateResetRevision
            ParentContent = $objExplicitPullRequestBaseContext.ParentContent
            ExpectedUtcDate = $MaximumMetadataUtcDate
            IsNewDocumentTransition = $false
        }
        $arrNonzeroDateResetFailures = @(
            Get-PublishedEndpointMetadataFailure -ErrorAction Stop @hashtableNonzeroDateResetArguments
        )
        if (-not ($arrNonzeroDateResetFailures -match 'Version revision must be exactly 0')) {
            throw 'A nonzero revision after a PR-base date change did not fail closed.'
        }
        $hashtableNewDocumentContextArguments = @{
            RepositoryRootPath = $strFixtureRoot
            RepositoryRelativePath = $strNewDocumentRelativePath
            MaximumBytes = 32768
            BaselineRevision = $strRevision
        }
        $objNewDocumentContext = Get-PublishedBaselineDocumentContext -ErrorAction Stop @hashtableNewDocumentContextArguments
        if ($null -ne $objNewDocumentContext.ParentContent -or
            -not $objNewDocumentContext.IsWorktreeTransition -or
            -not [string]::Equals(
                $objNewDocumentContext.ParentRevision, $strRevision, [StringComparison]::Ordinal)) {
            throw 'A task-branch document absent from the explicit PR base had an unexpected parent.'
        }
        $hashtableNewDocumentMetadataArguments = @{
            Name = $strNewDocumentRelativePath
            CurrentContent = $strNewVersionedDocument
            ParentContent = $objNewDocumentContext.ParentContent
            ExpectedUtcDate = $MaximumMetadataUtcDate
            IsNewDocumentTransition = $true
        }
        if (@(Get-PublishedEndpointMetadataFailure -ErrorAction Stop @hashtableNewDocumentMetadataArguments).Count -ne 0) {
            throw 'A baseline-absent new document with revision zero was rejected.'
        }
        $strNonzeroNewDocumentRevision = $strNewVersionedDocument.Replace(
            "**Version:** 1.0.$($MaximumMetadataUtcDate.Replace('-', '')).0",
            "**Version:** 1.0.$($MaximumMetadataUtcDate.Replace('-', '')).1"
        )
        $hashtableNonzeroNewDocumentArguments = @{
            Name = $strNewDocumentRelativePath
            CurrentContent = $strNonzeroNewDocumentRevision
            ParentContent = $objNewDocumentContext.ParentContent
            ExpectedUtcDate = $MaximumMetadataUtcDate
            IsNewDocumentTransition = $true
        }
        if (-not (@(Get-PublishedEndpointMetadataFailure -ErrorAction Stop @hashtableNonzeroNewDocumentArguments) -match
                'Version revision must be exactly 0 when no published baseline exists')) {
            throw 'A baseline-absent new document with a nonzero revision did not fail closed.'
        }
        $strTaskHeadTree = ([string](& git -C $strFixtureRoot rev-parse 'HEAD^{tree}')).Trim()
        if ($LASTEXITCODE -ne 0 -or $strTaskHeadTree -cnotmatch '^[0-9a-f]{40}$') {
            throw 'Unrelated-commit fixture tree lookup failed.'
        }
        $arrUnrelatedCommitArguments = @(
            '-C', $strFixtureRoot,
            '-c', 'user.name=Fixture',
            '-c', 'user.email=fixture@example.invalid',
            '-c', 'commit.gpgsign=false',
            'commit-tree', $strTaskHeadTree, '-m', 'unrelated'
        )
        $strUnrelatedRevision = ([string](& git @arrUnrelatedCommitArguments)).Trim()
        if ($LASTEXITCODE -ne 0 -or $strUnrelatedRevision -cnotmatch '^[0-9a-f]{40}$') {
            throw 'Unrelated-commit fixture creation failed.'
        }
        Write-Verbose 'Testing staged and baseline input with isolated fixture environment changes.'
        $hashtableReplacementFixture = @{
            strFixtureRoot = $strFixtureRoot
            strFixtureGitDirectory = $strFixtureGitDirectory
            strGitGraftPath = $strGitGraftPath
            strReplacementProbePath = $strReplacementProbePath
            strStagedProbePath = $strStagedProbePath
            strNewDocumentRelativePath = $strNewDocumentRelativePath
            strRevision = $strRevision
            strTaskHeadRevision = $strTaskHeadRevision
            strUnrelatedRevision = $strUnrelatedRevision
            strParent = $strParent
            strTaskBranchDraft = $strTaskBranchDraft
            MaximumMetadataUtcDate = $MaximumMetadataUtcDate
        }
        $arrReplacementFixtureFunctions = @(
            'Get-GitRegularFileBlobId', 'Read-GitStagedInputPath', 'Read-RepositoryInputData',
            'Get-PublishedBaselineDocumentContext', 'Resolve-LocalPullRequestBaseRevision', 'Resolve-GitCommitRevision',
            'Read-BoundedProcessData', 'ConvertFrom-StrictUtf8Data', 'ConvertFrom-GitPathListData',
            'Assert-WindowsSafeRepositoryRelativePath', 'Get-RepositoryPathComponentObservation',
            'Get-RepositoryInputMetadataFailure', 'Test-UnixRepositoryRegularInput', 'Read-BoundedStreamData',
            'Read-ExactGitBlobData', 'Read-OptionalPublishedBaselineDocumentText', 'Get-WindowsSafeRepositoryPath',
            'Assert-NoActiveGitGraftFile', 'Close-AgentInstructionProcessResource', 'Format-RepositoryPathDiagnostic',
            'Write-AgentInstructionFailureDetail',
            'Resolve-ExactFixtureFileSystemPath',
            'Get-NodeApplicationContext', 'Read-PublishedBaselineDocumentText', 'Get-GitGraftPath',
            'Invoke-NodeRuntimeProbe', 'ConvertFrom-ParserJsonContext', 'Read-GitRevisionText',
            'ConvertFrom-GitGraftPathOutput'
        )
        Invoke-AgentEnvironmentFixtureChild -ErrorAction Stop -Action $scriptblockStagedProof `
            -Context $hashtableReplacementFixture -DefinitionName $arrReplacementFixtureFunctions
        Invoke-AgentEnvironmentFixtureChild -ErrorAction Stop -Action $scriptblockReplacementProof `
            -Context $hashtableReplacementFixture -DefinitionName $arrReplacementFixtureFunctions
        foreach ($objInvalidPullRequestBase in @(
                @{
                    Revision = 'abc'
                    SelfTest = $true
                    OtherMode = $false
                    IsCIEnvironment = $false
                    Failure = 'full lowercase commit hash'
                },
                @{
                    Revision = ('A' * 40)
                    SelfTest = $true
                    OtherMode = $false
                    IsCIEnvironment = $false
                    Failure = 'full lowercase commit hash'
                },
                @{
                    Revision = ('0' * 40)
                    SelfTest = $true
                    OtherMode = $false
                    IsCIEnvironment = $false
                    Failure = 'unavailable'
                },
                @{
                    Revision = $strUnrelatedRevision
                    SelfTest = $true
                    OtherMode = $false
                    IsCIEnvironment = $false
                    Failure = 'ancestor'
                },
                @{
                    Revision = $strRevision
                    SelfTest = $false
                    OtherMode = $false
                    IsCIEnvironment = $false
                    Failure = 'only to a local SelfTest'
                },
                @{
                    Revision = $strRevision
                    SelfTest = $true
                    OtherMode = $true
                    IsCIEnvironment = $false
                    Failure = 'only to a local SelfTest'
                },
                @{
                    Revision = $strRevision
                    SelfTest = $true
                    OtherMode = $false
                    IsCIEnvironment = $true
                    Failure = 'only to a local SelfTest'
                }
            )) {
            $boolRejected = $false
            try {
                $hashtableInvalidPullRequestBaseArguments = @{
                    RepositoryRootPath = $strFixtureRoot
                    Revision = $objInvalidPullRequestBase.Revision
                    SelfTest = $objInvalidPullRequestBase.SelfTest
                    HasOtherMode = $objInvalidPullRequestBase.OtherMode
                    IsCIEnvironment = $objInvalidPullRequestBase.IsCIEnvironment
                }
                $null = Resolve-LocalPullRequestBaseRevision -ErrorAction Stop @hashtableInvalidPullRequestBaseArguments
            } catch {
                if ($_.Exception.Message -notmatch [regex]::Escape($objInvalidPullRequestBase.Failure)) {
                    throw
                }
                $boolRejected = $true
            }
            if (-not $boolRejected) {
                throw 'An invalid or ineligible local PR-base revision was accepted.'
            }
        }
        foreach ($objCase in @(
                @{ Path = 'OTHER.md'; Failure = 'must not exceed 32768' },
                @{ Path = 'agents.md'; Failure = 'must not exceed 32768' },
                @{ Path = $strAgentsZeroWidthLookalikePath; Failure = 'must not exceed 32768' },
                @{ Path = 'missing.md'; Failure = 'not one regular 100644 blob' }
            )) {
            $boolRejected = $false
            try {
                $null = Read-PublishedBaselineDocumentText -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
                    -Revision $strRevision -RepositoryRelativePath $objCase.Path -CurrentMaximumBytes 32768
            } catch {
                if ($_.Exception.Message -notmatch $objCase.Failure) {
                    throw
                }
                $boolRejected = $true
            }
            if (-not $boolRejected) {
                throw "Historical capacity expanded another path: $($objCase.Path)"
            }
        }
        # The current revision reader still rejects the larger historical blob.
        $boolCurrentRejected = $false
        try {
            $null = Read-GitRevisionText -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -Revision $strRevision `
                -RepositoryRelativePath 'AGENTS.md' -MaximumBytes $intAgentsMaximumInputBytes -RequireRegularFile
        } catch {
            if ($_.Exception.Message -notmatch 'must not exceed 32768') {
                throw
            }
            $boolCurrentRejected = $true
        }
        if (-not $boolCurrentRejected) {
            throw 'Historical capacity widened the current instruction reader.'
        }
        foreach ($strMode in @('current-overflow', 'parent-overflow', 'invalid-utf8', 'executable')) {
            [byte[]] $arrBytes = if ($strMode -ceq 'invalid-utf8') {
                [byte[]]@(255)
            } else {
                $intFixtureByteCount = if ($strMode -ceq 'parent-overflow') {
                    65537
                } else {
                    32769
                }
                [Text.Encoding]::UTF8.GetBytes('x' * $intFixtureByteCount)
            }
            [IO.File]::WriteAllBytes($dictionaryFixturePath['AGENTS.md'], $arrBytes)
            & git -C $strFixtureRoot -c core.autocrlf=false add -- AGENTS.md
            if ($LASTEXITCODE -ne 0) {
                throw 'Capacity negative fixture indexing failed.'
            }
            if ($strMode -ceq 'executable') {
                & git -C $strFixtureRoot update-index --chmod=+x -- AGENTS.md
                if ($LASTEXITCODE -ne 0) {
                    throw 'Capacity negative fixture mode setup failed.'
                }
            }
            & git -C $strFixtureRoot -c user.name=Fixture -c user.email=fixture@example.invalid `
                -c commit.gpgsign=false -c "core.hooksPath=$strEmptyHooks" commit --quiet --no-gpg-sign --message=$strMode
            if ($LASTEXITCODE -ne 0) {
                throw 'Capacity negative fixture commit failed.'
            }
            $strNegativeRevision = [string](& git -C $strFixtureRoot rev-parse HEAD)
            if ($LASTEXITCODE -ne 0) {
                throw 'Capacity negative revision lookup failed.'
            }
            $strNegativeRevision = $strNegativeRevision.Trim()
            $intBlobSize = [int](& git -C $strFixtureRoot cat-file -s "${strNegativeRevision}:AGENTS.md")
            if ($LASTEXITCODE -ne 0 -or $intBlobSize -ne $arrBytes.Length) {
                throw 'Capacity negative fixture did not publish the intended raw bytes.'
            }
            $boolRejected = $false
            try {
                if ($strMode -ceq 'current-overflow') {
                    $null = Read-RepositoryInputData -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
                        -Path ([IO.Path]::Combine($strFixtureRoot, 'AGENTS.md')) -RepositoryRelativePath 'AGENTS.md' `
                        -DisplayName 'current AGENTS.md' -MaximumBytes $intAgentsMaximumInputBytes -RequireIndexContentMatch
                } else {
                    $null = Read-PublishedBaselineDocumentText -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
                        -Revision $strNegativeRevision -RepositoryRelativePath 'AGENTS.md' -CurrentMaximumBytes 32768
                }
            } catch {
                $strExpected = switch ($strMode) {
                    'current-overflow' {
                        'must not exceed 32768'
                    }
                    'parent-overflow' {
                        'must not exceed 65536'
                    }
                    'invalid-utf8' {
                        'UTF-8'
                    }
                    'executable' {
                        'not one regular 100644 blob'
                    }
                }
                if ($_.Exception.Message -notmatch $strExpected) {
                    throw
                }
                $boolRejected = $true
            }
            if (-not $boolRejected) {
                throw "Historical capacity negative control was accepted: $strMode"
            }
        }
        $hashtableMissingBaselineArguments = @{
            RepositoryRootPath = $strFixtureRoot
            Revision = $strRevision
            RepositoryRelativePath = $strNewDocumentRelativePath
            CurrentMaximumBytes = 32768
        }
        $strMissingBaselineContent = Read-OptionalPublishedBaselineDocumentText -ErrorAction Stop `
            @hashtableMissingBaselineArguments
        if ($null -ne $strMissingBaselineContent) {
            throw 'A successfully absent baseline path returned document content.'
        }
        $strSyntheticObjectMaterial = [guid]::NewGuid().ToString('N') + [guid]::NewGuid().ToString('N')
        $strUnavailableBaselineBlobId = $strSyntheticObjectMaterial.Substring(0, 40)
        if ($strUnavailableBaselineBlobId -cnotmatch '\A[0-9a-f]{40}\z') {
            throw 'Unreadable baseline fixture requires one synthetic 40-character object ID.'
        }
        & git -C $strFixtureRoot update-index --add --cacheinfo `
            "100644,$strUnavailableBaselineBlobId,AGENTS.md"
        if ($LASTEXITCODE -ne 0) {
            throw 'Unreadable baseline index fixture setup failed.'
        }
        $objUnavailableBaselineTreeStartInfo = [Diagnostics.ProcessStartInfo]::new('git')
        $objUnavailableBaselineTreeStartInfo.UseShellExecute = $false
        $objUnavailableBaselineTreeStartInfo.CreateNoWindow = $true
        $objUnavailableBaselineTreeStartInfo.RedirectStandardOutput = $true
        $objUnavailableBaselineTreeStartInfo.RedirectStandardError = $true
        foreach ($strArgument in @('-C', $strFixtureRoot, 'write-tree', '--missing-ok')) {
            $objUnavailableBaselineTreeStartInfo.ArgumentList.Add($strArgument)
        }
        $objUnavailableBaselineTreeProcess = [Diagnostics.Process]::new()
        $objUnavailableBaselineTreeProcess.StartInfo = $objUnavailableBaselineTreeStartInfo
        $objUnavailableBaselineTreeResult = Read-BoundedProcessData -ErrorAction Stop `
            -Process $objUnavailableBaselineTreeProcess `
            -MaximumBytes 64 `
            -TimeoutMilliseconds 10000 `
            -DisplayName 'unreadable baseline tree fixture'
        $strUnavailableBaselineTreeOutput = ConvertFrom-StrictUtf8Data -ErrorAction Stop `
            -Bytes $objUnavailableBaselineTreeResult.Bytes `
            -DisplayName 'unreadable baseline tree fixture'
        if ($objUnavailableBaselineTreeResult.ExitCode -ne 0 -or
            $strUnavailableBaselineTreeOutput -cnotmatch '\A[0-9a-f]{40}\r?\n\z') {
            throw 'Unreadable baseline tree fixture setup failed.'
        }
        $strUnavailableBaselineTreeId = $strUnavailableBaselineTreeOutput.Trim()
        $strListedUnavailableBaselineBlobId = Get-GitRegularFileBlobId -ErrorAction Stop `
            -RepositoryRootPath $strFixtureRoot -Revision $strUnavailableBaselineTreeId `
            -RepositoryRelativePath 'AGENTS.md' -AllowMissing
        if (-not [string]::Equals($strListedUnavailableBaselineBlobId, $strUnavailableBaselineBlobId,
                [StringComparison]::Ordinal)) {
            throw 'An unreadable tracked baseline entry was mistaken for an absent path.'
        }
        $boolUnreadableBaselineRejected = $false
        try {
            $null = Read-OptionalPublishedBaselineDocumentText -ErrorAction Stop `
                -RepositoryRootPath $strFixtureRoot -Revision $strUnavailableBaselineTreeId `
                -RepositoryRelativePath 'AGENTS.md' -CurrentMaximumBytes 32768
        } catch {
            if ($_.Exception.Message -notmatch 'Could not read .*AGENTS\.md from Git') {
                throw
            }
            $boolUnreadableBaselineRejected = $true
        }
        if (-not $boolUnreadableBaselineRejected) {
            throw 'A tracked baseline document with an unavailable blob was treated as absent.'
        }
    } catch {
        $objPrimaryFixtureFailure = $_
        throw
    } finally {
        Remove-ProtectedAgentTestFixture -Directory $objProtectedFixture -ChildName 'fixture' `
            -PrimaryFailure $objPrimaryFixtureFailure -Confirm:$false -WhatIf:$false
    }
}

function Assert-AgentSetupSelfTest {
    # .SYNOPSIS
    # Tests actual setup inputs, finite contracts and staged-reader closure.
    #
    # .DESCRIPTION
    # Runs positive and weakening controls through production helpers from the
    # separate SelfTest child. Private Git fixtures never mutate the source.
    #
    # .PARAMETER RepositoryRootPath
    # The FileSystem repository containing the original fixture inputs.
    #
    # .PARAMETER SetupContent
    # Setup texts already admitted by the parent, with absence preserved.
    # Omission selects a direct working-tree read for a standalone fixture call.
    #
    # .EXAMPLE
    # $arrSetupOutput = @(Assert-AgentSetupSelfTest -RepositoryRootPath $RepositoryRootPath)
    #
    # # Reads the setup inputs directly. Passing tests leave the array empty.
    #
    # .EXAMPLE
    # Assert-AgentSetupSelfTest -RepositoryRootPath $RepositoryRootPath -SetupContent $hashtableAdmittedSetup
    #
    # # Uses the admitted setup map. An empty map or failed fixture throws.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [void] No output. Throws when a control fails.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.5.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][string] $RepositoryRootPath,
        [Parameter()][hashtable] $SetupContent
    )

    $hashtableContent = if ($PSBoundParameters.ContainsKey('SetupContent')) {
        $SetupContent.Clone()
    } else {
        Read-AgentSetupInputContent -RepositoryRootPath $RepositoryRootPath -Revision ''
    }
    $arrSetupSpecifications = @(Get-AgentSetupInputSpec)
    if ($arrSetupSpecifications.Count -eq 0) {
        throw 'Setup fixture requires a nonempty input specification.'
    }
    $setSetupPaths = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    foreach ($objSetupSpecification in $arrSetupSpecifications) {
        [void]$setSetupPaths.Add($objSetupSpecification.Path)
    }
    if ($null -eq $hashtableContent -or $hashtableContent.Count -eq 0) {
        throw 'Setup fixture requires a nonempty admitted input map.'
    }
    foreach ($strInputPath in $hashtableContent.Keys) {
        if (-not $setSetupPaths.Contains($strInputPath)) {
            throw "Setup fixture received an unexpected input path: $strInputPath"
        }
    }
    $objProtectedFixture = New-ProtectedAgentTestDirectory -Role 'IntegrationFixtures'
    $strFixtureRoot = [IO.Path]::Combine($objProtectedFixture.Path, 'fixture')
    $objEncoding = [Text.UTF8Encoding]::new($false)
    $objPrimaryFixtureFailure = $null
    try {
        $strFixtureRoot = Resolve-ExactFixtureFileSystemPath -Path $strFixtureRoot -ErrorAction Stop
        [void][IO.Directory]::CreateDirectory($strFixtureRoot)
        Write-Verbose 'Preparing fixtures and checking the admitted setup inputs.'
        $listIgnoredPaths = [Collections.Generic.List[string]]::new()
        foreach ($strSuffix in @('pyc', 'pyo', 'pyd')) {
            for ($intCase = 0; $intCase -lt 8; $intCase++) {
                $arrLetters = $strSuffix.ToCharArray()
                for ($intLetter = 0; $intLetter -lt 3; $intLetter++) {
                    if (($intCase -band (1 -shl $intLetter)) -ne 0) {
                        $arrLetters[$intLetter] = [char]::ToUpperInvariant($arrLetters[$intLetter])
                    }
                }
                $listIgnoredPaths.Add('compiled-ignore-fixture/suffix-' + $strSuffix + '-' + $intCase + '.' + (-join $arrLetters))
            }
        }
        for ($intCase = 0; $intCase -lt 128; $intCase++) {
            $arrLetters = 'pycache'.ToCharArray()
            for ($intLetter = 0; $intLetter -lt 7; $intLetter++) {
                if (($intCase -band (1 -shl $intLetter)) -ne 0) {
                    $arrLetters[$intLetter] = [char]::ToUpperInvariant($arrLetters[$intLetter])
                }
            }
            $listIgnoredPaths.Add('compiled-ignore-fixture/cache-' + $intCase + '/__' + (-join $arrLetters) + '__/entry')
        }
        $listIgnoredPaths.Add('compiled-ignore-fixture/bundle.PYC/__PyCaChE__/entry')
        $listIgnoredPaths.Add('compiled-ignore-fixture/CLAUDE.local.md')
        $listIgnoredPaths.Add('compiled-ignore-fixture/nested/CLAUDE.local.md')
        $arrVisibleFiles = @('compiled-ignore-fixture/safe.py', 'compiled-ignore-fixture/module.pyc.txt',
            'compiled-ignore-fixture/standalone/__pycache__', 'compiled-ignore-fixture/__pycache__-source/entry',
            'compiled-ignore-fixture/bundle.PYC/readme.txt', 'compiled-ignore-fixture/CLAUDE.md',
            'compiled-ignore-fixture/nested/CLAUDE.md')
        $arrIgnoreFilePaths = @($listIgnoredPaths.ToArray()) + $arrVisibleFiles
        $arrOutputPaths = @($setSetupPaths) + $arrIgnoreFilePaths + @('compiled-ignore-fixture/empty-excludes')
        $dictionaryOutputPath = [Collections.Generic.Dictionary[string, string]]::new([StringComparer]::Ordinal)
        foreach ($strRelativeOutput in $arrOutputPaths) {
            $strCandidateOutput = Get-WindowsSafeRepositoryPath -ErrorAction Stop `
                -RepositoryRootPath $strFixtureRoot -RepositoryRelativePath $strRelativeOutput
            $strOutput = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path $strCandidateOutput
            [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($strOutput))
            Assert-OwnedGitFixtureOutputWriteability -Path $strOutput -ErrorAction Stop
            $dictionaryOutputPath.Add($strRelativeOutput, $strOutput)
        }

        $arrPositive = @(Get-AgentSetupContractFailure -ErrorAction Stop -Content $hashtableContent)
        if ($arrPositive.Count) {
            throw "Actual setup positive control failed: $($arrPositive -join '; ')"
        }
        $scriptblockReject = {
            param([string] $Name, [string] $Path, [string] $Text, [string] $Expected)
            if ([string]::Equals($Text, $hashtableContent[$Path], [StringComparison]::Ordinal)) {
                throw "Setup mutation did not change input: $Name"
            }
            $hashtableMutation = $hashtableContent.Clone()
            $hashtableMutation[$Path] = $Text
            $arrFailures = @(Get-AgentSetupContractFailure -ErrorAction Stop -Content $hashtableMutation)
            if (-not ($arrFailures -match $Expected)) {
                throw "Setup mutation was not rejected by its contract: $Name ($($arrFailures -join '; '))"
            }
        }
        foreach ($arrMutation in @(
                ,@('package.json', 'node .github/workflows/NpmTools.mjs install', 'npm ci', 'Setup package command')
                ,@('package.json', 'npm --prefix .github/workflows run lint:md"', 'node bypass.mjs"', 'Setup package command')
                ,@('package.json', 'npm --prefix .github/workflows run lint:md:nested', 'node bypass.mjs', 'Setup package command')
                ,@('package.json', '.github/workflows/Test-AgentInstructions.ps1 -SelfTest', 'true', 'Setup package command')
                ,@('package.json', '"scripts": {', '"Scripts": {', 'exact scripts object')
                ,@('package.json', '"scripts": {', '"scripts": null, "scripts": {', 'strict unambiguous JSON')
                ,@('package.json', '"scripts": {', '"scripts": null, "Scripts": {', 'strict unambiguous JSON')
                ,@('package.json', '"devDependencies": {', '"devDependencies": {"markdownlint":"0.41.1",', 'must not declare direct markdownlint')
                ,@('package.json', '"devDependencies": {', '"devDependencies": {"markdownlint-cli2":"0.23.2",', 'must not declare direct markdownlint-cli2')
                ,@('.github/workflows/package.json', 'node lint-markdown.mjs', 'node lint-nested-markdown.js --outer', 'Setup package command')
                ,@('.github/workflows/package.json', '"lint:md:nested": "node lint-nested-markdown.js",', '', 'Setup package command.*\.github/workflows/package\.json scripts\.lint:md:nested')
                ,@('.github/workflows/package.json', 'node lint-nested-markdown.js', 'node -e 0', 'Setup package command.*\.github/workflows/package\.json scripts\.lint:md:nested')
                ,@('.github/workflows/package.json', 'node install-husky.mjs', 'node install-husky.mjs || true', 'Setup package command')
                ,@('.husky/pre-commit', " '*.mdc'", '', 'reviewed guard/lint phase')
                ,@('.husky/pre-commit', '--diff-filter=ACMR', '--diff-filter=ACM', 'reviewed guard/lint phase')
                ,@('.husky/pre-commit', 'if node .github/workflows/lint-staged-markdown.mjs; then', 'if true; then', 'reviewed guard/lint phase')
                ,@('.husky/pre-commit', 'if npm --prefix .github/workflows run lint:md:nested; then', 'if true; then', 'reviewed guard/lint phase')
                ,@('.pre-commit-config.yaml', '011a6d15e749bb3f2d771eed9c7aa0e7e3e10ee7', 'v1.7.12', 'full lowercase commit pin')
                ,@('.pre-commit-config.yaml', 'repo: local', 'repo: https://example.invalid/python-hooks', 'two local groups')
                ,@('.pre-commit-config.yaml', 'language: system', 'language: python', 'separate dependency environment')
                ,@('.pre-commit-config.yaml', '-Module yamllint', '-Module pip', 'reviewed system launcher/module')
                ,@('.pre-commit-config.yaml', 'files: ^.*\.ya?ml$', 'files: ^docs/.*\.ya?ml$', 'all repository YAML')
                ,@('.pre-commit-config.yaml', '\.github/document-metadata-classification\.json', 'unrelated\.json', 'select the classification manifest')
                ,@('.pre-commit-config.yaml', 'files: ^(\.github/workflows/lint-staged-markdown\.mjs|.*\.(md|mdc))$', 'files: ^.*\.(md|mdc)$', 'reviewed activation and selector')
                ,@('.pre-commit-config.yaml', ' -RequireStagedInputMatch', '', 'reviewed activation and selector')
                ,@('requirements-dev.txt', 'pre-commit==4.6.2', 'pre-commit>=4.6.2', 'Python requirements')
                ,@('requirements-dev.txt', '--require-hashes', '', 'Python requirements')
                ,@('requirements-dev.txt', '--only-binary=:all:', '', 'Python requirements')
                ,@('requirements-dev.txt', '    --hash=sha256:a8dc6b26ad22ff227d2634a65cb388215ce6cc96bbcc5cfde7641ae87e8dacc0', '', 'Python requirements')
                ,@('requirements-dev.txt', 'check-jsonschema==', 'other-package==', 'Python requirements')
                ,@('requirements-dev.txt', 'attrs==26.1.0', 'cfgv==26.1.0', 'Python requirements')
            )) {
            & $scriptblockReject ($arrMutation[1] + ' near miss') $arrMutation[0] `
                ($hashtableContent[$arrMutation[0]].Replace($arrMutation[1], $arrMutation[2])) $arrMutation[3]
        }
        $strPackage = $hashtableContent['package.json']
        $strLinguisticScriptsKey = $strPackage.Replace(
            '"scripts": {', ('"scri' + [char]0x00AD + 'pts": {'))
        & $scriptblockReject 'linguistic scripts property near miss' 'package.json' `
            $strLinguisticScriptsKey 'exact scripts object'
        & $scriptblockReject 'nonobject package' 'package.json' '[]' 'strict unambiguous JSON'
        & $scriptblockReject 'non-string command' 'package.json' `
            ($strPackage.Replace('"npm --prefix .github/workflows run lint:md"', 'true')) 'Setup package command'
        & $scriptblockReject 'extra unparsed lock data' 'requirements-dev.txt' `
            ($hashtableContent['requirements-dev.txt'] + "`n--extra-index-url https://example.invalid/simple`n") 'Python requirements'
        $strHook = $hashtableContent['.husky/pre-commit']
        $strOuter = 'if npm --prefix .github/workflows run lint:md; then'
        $strNested = 'if npm --prefix .github/workflows run lint:md:nested; then'
        & $scriptblockReject 'reordered phases' '.husky/pre-commit' `
            ($strHook.Replace($strOuter, 'SWAP_PHASE').Replace($strNested, $strOuter).Replace('SWAP_PHASE', $strNested)) `
            'reviewed guard/lint phase'
        & $scriptblockReject 'duplicate phase' '.husky/pre-commit' ($strHook + "`n$strOuter`n") 'reviewed guard/lint phase'
        & $scriptblockReject 'separate extra dependencies' '.pre-commit-config.yaml' `
            ($hashtableContent['.pre-commit-config.yaml'] + "`n        additional_dependencies: []`n") 'separate dependency environment'
        & $scriptblockReject 'extra hook group' '.pre-commit-config.yaml' `
            ($hashtableContent['.pre-commit-config.yaml'] + "`n  - repo: local`n    hooks: []`n") 'two local groups'
        $strConfig = $hashtableContent['.pre-commit-config.yaml'].Replace("`r`n", "`n")
        foreach ($strCanonicalConfig in @($strConfig, $strConfig.Replace("`n", "`r`n"))) {
            $hashtableCanonical = $hashtableContent.Clone()
            $hashtableCanonical['.pre-commit-config.yaml'] = $strCanonicalConfig
            $arrCanonicalFailures = @(Get-AgentSetupContractFailure -ErrorAction Stop -Content $hashtableCanonical)
            if ($arrCanonicalFailures.Count -ne 0) {
                throw "Canonical LF or CRLF configuration was rejected: $($arrCanonicalFailures -join '; ')"
            }
        }
        $objHookContext = Get-AgentPreCommitHookContext -ErrorAction Stop -Content $strConfig
        if ($null -ne $objHookContext.Failure -or $objHookContext.HookBodies.Count -ne 11 -or
            -not $objHookContext.HookBodies.ContainsKey('agent-instruction-contract')) {
            throw 'Active instruction-hook mutation fixture is unavailable.'
        }
        $strInstructionHook = '      - id: agent-instruction-contract' + "`n" +
            $objHookContext.HookBodies['agent-instruction-contract'] + "`n"
        if (-not $strConfig.Contains($strInstructionHook, [StringComparison]::Ordinal)) {
            throw 'Active instruction-hook mutation fixture does not match the source configuration.'
        }
        $strCommentedConfig = $strConfig.Replace('    hooks:', "    # reviewed hooks`n`n    hooks:").Replace(
            '        language: system', "`n        # reviewed runtime`n`n        language: system")
        $hashtableCommented = @{}
        foreach ($strKey in $hashtableContent.Keys) {
            $hashtableCommented[$strKey] = $hashtableContent[$strKey]
        }
        $hashtableCommented['.pre-commit-config.yaml'] = $strCommentedConfig
        if (@(Get-AgentSetupContractFailure -ErrorAction Stop -Content $hashtableCommented).Count -ne 0) {
            throw 'Ordinary configuration comments and blank lines were rejected.'
        }
        # Exercise complete behavior fields through the unchanged finite envelope.
        # These tests mutate actual input; they do not copy the production contracts.
        $scriptblockRejectBehavior = {
            param([string] $Name, [string] $Text, [string] $Id, [string] $Field)
            if ([string]::Equals($Text, $strConfig, [StringComparison]::Ordinal)) {
                throw "Behavior mutation did not change input: $Name"
            }
            $objMutatedContext = Get-AgentPreCommitHookContext -ErrorAction Stop -Content $Text
            if ($null -ne $objMutatedContext.Failure) {
                throw "Behavior mutation failed before its field contract: $Name"
            }
            $arrFailures = @(Get-AgentPreCommitBehaviorFailure -ErrorAction Stop -HookBodies $objMutatedContext.HookBodies)
            if (-not ($arrFailures -cmatch ([regex]::Escape('reviewed behavior: ' + $Id + ' (') +
                        '[^)]*' + [regex]::Escape($Field) + '\)'))) {
                throw "Behavior mutation was not rejected for its field: $Name ($($arrFailures -join '; '))"
            }
        }
        $hashtableOverrides = @{
            entry = "        entry: >-`n          node .github/workflows/lint-staged-markdown.mjs`n          --help"
            language = '        language: system'
            files = '        files: ^$'
            types = "        types:`n          - python"
            stages = "        stages:`n          - manual"
            minimum_pre_commit_version = '        minimum_pre_commit_version: "999.0.0"'
            args = "        args:`n          - --help"
            pass_filenames = '        pass_filenames: false'
            always_run = '        always_run: false'
        }
        foreach ($strId in $objHookContext.HookBodies.Keys) {
            $strBody = $objHookContext.HookBodies[$strId]
            $strOriginalHook = '      - id: ' + $strId + "`n" + $strBody
            if (-not $strConfig.Contains($strOriginalHook, [StringComparison]::Ordinal)) {
                throw "Hook behavior fixture does not match source: $strId"
            }
            $arrFields = @([regex]::Matches($strBody, '(?m)^        (?<Key>[a-z_]+):'))
            $hashtableFields = @{}
            $listFields = [Collections.Generic.List[string]]::new()
            for ($intField = 0; $intField -lt $arrFields.Count; $intField++) {
                $intEnd = if ($intField + 1 -lt $arrFields.Count) {
                    $arrFields[$intField + 1].Index
                } else {
                    $strBody.Length
                }
                $strField = $strBody.Substring($arrFields[$intField].Index, $intEnd - $arrFields[$intField].Index).TrimEnd([char]10)
                $strKey = $arrFields[$intField].Groups['Key'].Value
                $hashtableFields[$strKey] = $strField
                $listFields.Add($strField)
                if ($strKey -cne 'name') {
                    $strMutation = $strConfig.Replace($strOriginalHook, $strOriginalHook.Replace($strField, ''))
                    & $scriptblockRejectBehavior ('missing ' + $strId + ' ' + $strKey) $strMutation $strId $strKey
                }
            }
            foreach ($strKey in $hashtableOverrides.Keys) {
                $strReplacement = $hashtableOverrides[$strKey]
                if ($hashtableFields.ContainsKey($strKey)) {
                    if ($strKey -ceq 'language') {
                        continue
                    } # Only system is in the finite grammar; removal is tested above.
                    if ($strKey -ceq 'pass_filenames' -and [string]::Equals(
                            $hashtableFields[$strKey], $strReplacement, [StringComparison]::Ordinal
                        )) {
                        $strReplacement = '        pass_filenames: true'
                    }
                    $strMutatedBody = $strBody.Replace($hashtableFields[$strKey], $strReplacement)
                } else {
                    $strMutatedBody = $strBody + "`n" + $strReplacement
                }
                $strMutation = $strConfig.Replace($strOriginalHook, '      - id: ' + $strId + "`n" + $strMutatedBody)
                & $scriptblockRejectBehavior ('override ' + $strId + ' ' + $strKey) $strMutation $strId $strKey
                if ($strKey -ceq 'stages') {
                    # All eleven also pass through the actual setup caller. This
                    # catches removal of the behavior checker from that caller.
                    & $scriptblockReject ('manual activation ' + $strId) '.pre-commit-config.yaml' $strMutation `
                        ('reviewed behavior: ' + [regex]::Escape($strId) + ' .*stages')
                }
            }
            if ($strId -cne 'agent-instruction-contract') {
                $arrReordered = $listFields.ToArray()
                [array]::Reverse($arrReordered)
                $strReordered = $arrReordered -join "`n"
                if ($hashtableFields.ContainsKey('name')) {
                    $strReordered = $strReordered.Replace($hashtableFields['name'], '        name: harmless display name')
                } else {
                    $strReordered += "`n        name: harmless display name"
                }
                $hashtableLayout = $hashtableContent.Clone()
                $hashtableLayout['.pre-commit-config.yaml'] = $strConfig.Replace($strOriginalHook,
                    '      - id: ' + $strId + "`n" + $strReordered)
                if (@(Get-AgentSetupContractFailure -ErrorAction Stop -Content $hashtableLayout).Count -ne 0) {
                    throw "Harmless hook field order or name was rejected: $strId"
                }
            }
            foreach ($strKey in @('types', 'stages')) {
                if (-not $hashtableFields.ContainsKey($strKey)) {
                    continue
                }
                $arrTokens = $hashtableFields[$strKey] -split "`n"
                if ($arrTokens.Count -lt 2) {
                    throw "The setup fixture needs at least one token for $strId $strKey."
                }
                $strDuplicate = $hashtableFields[$strKey] + "`n" + $arrTokens[1]
                & $scriptblockRejectBehavior ('duplicate token ' + $strId + ' ' + $strKey) `
                    ($strConfig.Replace($strOriginalHook, $strOriginalHook.Replace($hashtableFields[$strKey], $strDuplicate))) `
                    $strId $strKey
                if ($arrTokens.Count -gt 2) {
                    $arrReversedTokens = $arrTokens[1 .. ($arrTokens.Count - 1)]
                    [array]::Reverse($arrReversedTokens)
                    $strReversed = $arrTokens[0] + "`n" + ($arrReversedTokens -join "`n")
                    $objSetContext = Get-AgentPreCommitHookContext -ErrorAction Stop -Content ($strConfig.Replace($strOriginalHook,
                            $strOriginalHook.Replace($hashtableFields[$strKey], $strReversed)))
                    if ($null -ne $objSetContext.Failure -or
                        @(Get-AgentPreCommitBehaviorFailure -ErrorAction Stop -HookBodies $objSetContext.HookBodies).Count -ne 0) {
                        throw "Equivalent type/stage set order was rejected: $strId $strKey"
                    }
                }
            }
        }
        & $scriptblockReject 'extra entry text retains launcher anchors' '.pre-commit-config.yaml' `
            ($strConfig.Replace('          -Module pre_commit_hooks.check_json' + "`n",
                    '          -Module pre_commit_hooks.check_json' + "`n          --help`n")) `
            'reviewed behavior: check-json .*entry'
        & $scriptblockReject 'comment-looking command scalar data' '.pre-commit-config.yaml' `
            ($strConfig.Replace('          -Module pre_commit_hooks.check_yaml' + "`n",
                    '          -Module pre_commit_hooks.check_yaml' + "`n          # literal command data`n")) `
            'reviewed behavior: check-yaml .*entry'
        & $scriptblockReject 'extra arguments retain schema anchors' '.pre-commit-config.yaml' `
            ($strConfig.Replace('          - vendor.dependabot' + "`n",
                    '          - vendor.dependabot' + "`n          - --help`n")) `
            'reviewed behavior: check-dependabot .*args'
        & $scriptblockReject 'argument order is significant' '.pre-commit-config.yaml' `
            ($strConfig.Replace("          - --builtin-schema`n          - vendor.dependabot",
                    "          - vendor.dependabot`n          - --builtin-schema")) `
            'reviewed behavior: check-dependabot .*args'
        & $scriptblockReject 'empty selector retains manifest anchor' '.pre-commit-config.yaml' `
            ($strConfig.Replace('          (?x)^(', '          (?x)^(?!)( ')) `
            'reviewed behavior: check-json .*files'
        foreach ($strScalarKey in @('description', 'unreviewed')) {
            & $scriptblockReject ('scalar-hidden guard ' + $strScalarKey) '.pre-commit-config.yaml' `
                ($strConfig.Replace($strInstructionHook, "    $strScalarKey`: |`n$strInstructionHook")) 'finite active-hook envelope'
        }
        & $scriptblockReject 'quoted scalar hides guard in prior hook' '.pre-commit-config.yaml' `
            ($strConfig.Replace($strInstructionHook, '        description: "' + "`n" +
                    $strInstructionHook + '        #"' + "`n")) 'finite active-hook envelope'
        # Move the prior hook's existing name, so duplicate-key rejection cannot
        # substitute for rejecting a multiline quoted scalar in a known field.
        $strWithoutPriorName = $strConfig.Replace('        name: workflow policy contract' + "`n", '')
        if ([string]::Equals($strWithoutPriorName, $strConfig, [StringComparison]::Ordinal)) {
            throw 'Known prior-name mutation fixture did not remove the existing field.'
        }
        foreach ($intSeparator in @(0x000D, 0x0085, 0x2028, 0x2029)) {
            $strSeparator = [string][char]$intSeparator
            & $scriptblockReject ('hidden known-name opener after YAML line break U+' + $intSeparator.ToString('X4')) `
                '.pre-commit-config.yaml' `
                ($strWithoutPriorName.Replace($strInstructionHook, '        # comment' + $strSeparator +
                        '        name: "' + "`n" + $strInstructionHook + '        #"' + "`n")) `
                'only LF or CRLF line endings'
        }
        foreach ($arrScalarForm in @(
                ,@('        name: "', '        #"')
                ,@("        name: '", "        #'")
                ,@('        name: [', '        #]')
                ,@('        name: {', '        #}')
                ,@('        name: &alias "', '        #"')
                ,@('        name: !tag "', '        #"')
            )) {
            & $scriptblockReject ('known prior field hides guard ' + $arrScalarForm[0]) '.pre-commit-config.yaml' `
                ($strWithoutPriorName.Replace($strInstructionHook, $arrScalarForm[0] + "`n" +
                        $strInstructionHook + $arrScalarForm[1] + "`n")) 'finite active-hook envelope'
        }
        & $scriptblockReject 'comment-looking literal data changes guard entry' '.pre-commit-config.yaml' `
            ($strConfig.Replace('        entry: >-' + "`n" +
                    '          pwsh -NoLogo -NoProfile -NonInteractive -File' + "`n" +
                    '          .github/workflows/Test-AgentInstructions.ps1',
                    '        entry: >-' + "`n" + '          # literal scalar data' + "`n" +
                    '          pwsh -NoLogo -NoProfile -NonInteractive -File' + "`n" +
                    '          .github/workflows/Test-AgentInstructions.ps1')) 'exact active always-run instruction guard'
        & $scriptblockReject 'missing active guard' '.pre-commit-config.yaml' `
            ($strConfig.Replace($strInstructionHook, '')) 'finite active-hook envelope'
        & $scriptblockReject 'duplicate active guard' '.pre-commit-config.yaml' `
            ($strConfig + $strInstructionHook) 'finite active-hook envelope'
        & $scriptblockReject 'active guard case alias' '.pre-commit-config.yaml' `
            ($strConfig.Replace('id: agent-instruction-contract', 'id: AGENT-INSTRUCTION-CONTRACT')) 'finite active-hook envelope'
        & $scriptblockReject 'active guard wrong indentation' '.pre-commit-config.yaml' `
            ($strConfig.Replace('      - id: agent-instruction-contract', '        - id: agent-instruction-contract')) `
            'finite active-hook envelope'
        & $scriptblockReject 'active guard in a comment' '.pre-commit-config.yaml' `
            ($strConfig.Replace($strInstructionHook, '# ' + $strInstructionHook.Replace("`n", "`n# "))) `
            'finite active-hook envelope'
        & $scriptblockReject 'active guard in remote group' '.pre-commit-config.yaml' `
            ($strConfig.Replace($strInstructionHook, '').Replace('      - id: actionlint',
                    $strInstructionHook + '      - id: actionlint')) 'finite active-hook envelope'
        foreach ($strReplacement in @('    description: |', '    hooks: &alias', '    hooks: *alias',
                '    hooks: !tag', '    hooks: []', '    hooks: {}', "    hooks:`n    hooks:",
                "    rev: local`n    hooks:", '    <<: *alias')) {
            & $scriptblockReject ('invalid hooks envelope ' + $strReplacement) '.pre-commit-config.yaml' `
                ($strConfig.Replace('    hooks:', $strReplacement)) 'finite active-hook envelope'
        }
        foreach ($strReplacement in @('repos: []', 'repos: &alias', "repos:`nrepos:", "---`nrepos:")) {
            & $scriptblockReject ('invalid root envelope ' + $strReplacement) '.pre-commit-config.yaml' `
                ($strConfig.Replace('repos:', $strReplacement)) 'finite active-hook envelope'
        }
        foreach ($arrNearMiss in @(
                ,@('language: system', 'language: fail')
                ,@('always_run: true', 'always_run: false')
                ,@('pass_filenames: false', 'pass_filenames: true')
                ,@(' -SelfTest', '')
                ,@(' -RequireStagedInputMatch', '')
                ,@('entry: >-', 'entry: |')
                ,@('agent instruction contract and mutation tests', 'compiled Python check')
                ,@('        language: system', "        language: system`n        language: system")
            )) {
            & $scriptblockReject ('active guard ' + $arrNearMiss[0]) '.pre-commit-config.yaml' `
                ($strConfig.Replace($strInstructionHook, $strInstructionHook.Replace($arrNearMiss[0], $arrNearMiss[1]))) `
                'exact active always-run instruction guard'
        }
        foreach ($strOverride in @(
                '        exclude: .*'
                "        types:`n          - python"
                "        types_or:`n          - python"
                "        stages:`n          - manual"
                '        description: ignored'
                '        pass_filenames: false'
                '        files: ^source\.py$'
            )) {
            & $scriptblockReject ('active guard override ' + $strOverride) '.pre-commit-config.yaml' `
                ($strConfig.Replace($strInstructionHook, $strInstructionHook.TrimEnd([char]10) + "`n$strOverride`n")) `
                'exact active always-run instruction guard'
        }
        foreach ($strOverride in @(
                'files: ^docs/'
                'exclude: .*'
                "'exclude': .*"
                "default_stages:`n  - manual"
                "default_install_hook_types:`n  - manual"
            )) {
            & $scriptblockReject ('global instruction-guard override ' + $strOverride) '.pre-commit-config.yaml' `
                ("$strOverride`n$strConfig") 'reviewed root mapping'
        }
        $strIgnore = $hashtableContent['.gitignore'].Replace("`r`n", "`n")
        $arrCompiledIgnoreRules = @('*.[pP][yY][cCoOdD]', '!*.[pP][yY][cCoOdD]/',
            '__[pP][yY][cC][aA][cC][hH][eE]__/')
        foreach ($strRequiredRule in $arrCompiledIgnoreRules) {
            & $scriptblockReject ('missing ignore rule ' + $strRequiredRule) '.gitignore' `
                ([regex]::Replace($strIgnore, '(?m)^' + [regex]::Escape($strRequiredRule) + '$',
                        '# disabled compiled-artifact rule')) 'compiled-artifact rule'
            & $scriptblockReject ('duplicate ignore rule ' + $strRequiredRule) '.gitignore' `
                ($strIgnore + "$strRequiredRule`n") 'compiled-artifact rule'
        }
        foreach ($strLateRule in @('!*.PYC', '*.PYC', '!CLAUDE.local.md')) {
            & $scriptblockReject ('late ignore override ' + $strLateRule) '.gitignore' `
                ($strIgnore + $strLateRule + "`n") 'must end with the reviewed compiled-artifact rules'
        }
        & $scriptblockReject 'reordered compiled ignore rules' '.gitignore' `
            ($strIgnore.Replace(($arrCompiledIgnoreRules -join "`n"),
                    (@($arrCompiledIgnoreRules[0], $arrCompiledIgnoreRules[2], $arrCompiledIgnoreRules[1]) -join "`n"))) `
            'must end with the reviewed compiled-artifact rules'
        $hashtableIgnoreLayout = $hashtableContent.Clone()
        $hashtableIgnoreLayout['.gitignore'] = 'unrelated-cache/' + "`n" +
            [regex]::Replace($strIgnore, '(?m)^' + [regex]::Escape($arrCompiledIgnoreRules[0]) + '$',
                '# compiled rules' + "`n`n" + $arrCompiledIgnoreRules[0]) +
            "`n# final comment`n"
        if (@(Get-AgentSetupContractFailure -ErrorAction Stop -Content $hashtableIgnoreLayout).Count -ne 0 -or
            -not (Test-RecursivePersonalMemoryIgnoreContract -ErrorAction Stop -GitIgnoreContent $hashtableIgnoreLayout['.gitignore'] `
                -TrackedPath @('.gitignore'))) {
            throw 'Harmless ignore rules, comments or personal-memory ordering were rejected.'
        }
        foreach ($strForbiddenPath in @('module.pyc', 'module.PYC', 'module.pyo', 'module.PYO', 'module.pyd', 'module.PYD',
                '__pycache__/entry', 'pkg/__PYCACHE__/entry', 'nested/module.pyd')) {
            $arrFailures = @(Get-TrackedCompiledPythonFailure -ErrorAction Stop -TrackedPath @('safe.py', $strForbiddenPath))
            if ($arrFailures.Count -ne 1 -or -not $arrFailures[0].Contains($strForbiddenPath, [StringComparison]::Ordinal) -or
                -not $arrFailures[0].Contains('Remove the tracked artifact;', [StringComparison]::Ordinal)) {
                throw "Complete tracked-name predicate missed its corrective failure: $strForbiddenPath"
            }
        }
        foreach ($arrSafePaths in @(
                ,@()
                ,@('safe.py', 'module.pyc.txt', 'pkg/__pycache__-source/entry',
                    '__pycache__', 'module.py', 'nested/example.pyd.md')
            )) {
            if (@(Get-TrackedCompiledPythonFailure -ErrorAction Stop -TrackedPath $arrSafePaths).Count -ne 0) {
                throw 'The complete tracked-name predicate rejected a valid near-match or empty inventory.'
            }
        }
        $strReviewSetupPath = '.github/workflows/copilot-code-review.yml'
        if (-not $hashtableContent.ContainsKey($strReviewSetupPath)) {
            # Historical absence is valid, but both present-file security contracts
            # must still be tested in the private fixture on historical source trees.
            $hashtableContent[$strReviewSetupPath] = $hashtableContent['.github/workflows/copilot-setup-steps.yml']
            if ($null -ne $SetupContent -and $SetupContent.ContainsKey($strReviewSetupPath)) {
                throw 'A synthetic optional workflow changed the supplied setup inputs.'
            }
        }
        foreach ($strSetupPath in @('.github/workflows/copilot-setup-steps.yml', $strReviewSetupPath)) {
            $strSetup = $hashtableContent[$strSetupPath]
            foreach ($strProjection in @(
                    'GITHUB_TOKEN: value', 'GH_TOKEN: value', 'ACTIONS_RUNTIME_TOKEN: value'
                    'ALIAS: ${{ github.token }}', "ALIAS: `${{ github['token'] }}"
                    'ALIAS: ${{ secrets.TOKEN }}', 'ALIAS: ${{ toJSON(github) }}'
                )) {
                & $scriptblockReject 'credential projection' $strSetupPath `
                    ($strSetup + "`n        env:`n          $strProjection`n") 'must not project credentials'
            }
            & $scriptblockReject 'action step' $strSetupPath `
                ($strSetup + "`n      - uses: actions/checkout@v4`n") 'must not execute an action'
            $hashtableHarmless = $hashtableContent.Clone()
            $hashtableHarmless[$strSetupPath] += "`n        env:`n          REVISION: `${{ github.sha }}`n"
            if (@(Get-AgentSetupContractFailure -ErrorAction Stop -Content $hashtableHarmless).Count) {
                throw 'Harmless setup revision expression was rejected.'
            }
        }
        $strIndex = $hashtableContent['.github/workflows/scripts-README.md']
        foreach ($arrNearMiss in @(
                ,@('--isolated install', 'install')
                ,@('--require-hashes ', '')
                ,@('--only-binary=:all: ', '')
                ,@('https://pypi.org/simple', 'https://example.invalid/simple')
                ,@('-r requirements-dev.txt', '-r other-requirements.txt')
                ,@('py -3.12 -m pip', 'py -3.11 -m pip')
                ,@('python3.12 -m pip', 'python3.11 -m pip')
                ,@('py -3.12 -m pre_commit run --all-files', 'pre-commit run --all-files')
                ,@('python3.12 -m pre_commit run --all-files', 'pre-commit run --all-files')
                ,@('-lt 7', '-lt 6')
            )) {
            & $scriptblockReject ('bootstrap ' + $arrNearMiss[0]) '.github/workflows/scripts-README.md' `
                ($strIndex.Replace($arrNearMiss[0], $arrNearMiss[1])) 'Script index must contain'
        }
        $strRunSpan = '`py -3.12 -m pre_commit run --all-files`'
        foreach ($strReplacement in @('', "<!-- $strRunSpan -->", "~~$strRunSpan~~", "$strRunSpan $strRunSpan")) {
            & $scriptblockReject 'missing hidden deleted or duplicate span' '.github/workflows/scripts-README.md' `
                ($strIndex.Replace($strRunSpan, $strReplacement)) 'Script index must contain'
        }
        Write-Verbose 'Checking ignore rules and setup inputs with a private Git repository.'
        & git -C $strFixtureRoot init --quiet --template=
        if ($LASTEXITCODE -ne 0) {
            throw 'Setup fixture initialization failed.'
        }
        foreach ($strPath in $hashtableContent.Keys) {
            $strTarget = $dictionaryOutputPath[$strPath]
            [IO.File]::WriteAllText($strTarget, $hashtableContent[$strPath], $objEncoding)
        }
        # One finite native batch covers all ASCII case spellings, not a copy
        # of the filename predicate. Remove the private prefix before creating
        # any source-fixture index or historical revision.
        $strIgnoreProbePath = Get-WindowsSafeRepositoryPath -ErrorAction Stop `
            -RepositoryRootPath $strFixtureRoot -RepositoryRelativePath 'compiled-ignore-fixture'
        $strIgnoreProbeRoot = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path $strIgnoreProbePath
        [void][IO.Directory]::CreateDirectory($strIgnoreProbeRoot)
        $strEmptyExcludes = $dictionaryOutputPath['compiled-ignore-fixture/empty-excludes']
        [IO.File]::WriteAllText($strEmptyExcludes, '', $objEncoding)
        foreach ($strProbePath in $arrIgnoreFilePaths) {
            $strTarget = $dictionaryOutputPath[$strProbePath]
            [IO.File]::WriteAllText($strTarget, ('inert' + [char]10), $objEncoding)
        }
        $arrIgnoredOutput = @(& git -C $strFixtureRoot -c core.ignoreCase=false `
                -c "core.excludesFile=$strEmptyExcludes" check-ignore --no-index -- $listIgnoredPaths.ToArray())
        if ($LASTEXITCODE -ne 0 -or $arrIgnoredOutput.Count -ne $listIgnoredPaths.Count -or
            -not [string]::Equals(
                ($arrIgnoredOutput -join "`n"), ($listIgnoredPaths -join "`n"),
                [StringComparison]::Ordinal
            )) {
            throw 'Native compiled-artifact or personal-memory case coverage failed.'
        }
        $arrVisiblePaths = @($arrVisibleFiles) + @('compiled-ignore-fixture/bundle.PYC')
        $arrVisibleArguments = @(
            '-C', $strFixtureRoot, '-c', 'core.ignoreCase=false',
            '-c', "core.excludesFile=$strEmptyExcludes", 'check-ignore', '--no-index', '--'
        ) + $arrVisiblePaths
        $objVisibleProbeStart = [Diagnostics.ProcessStartInfo]::new('git')
        $objVisibleProbeStart.UseShellExecute = $false
        $objVisibleProbeStart.CreateNoWindow = $true
        $objVisibleProbeStart.RedirectStandardOutput = $true
        $objVisibleProbeStart.RedirectStandardError = $true
        foreach ($strGitArgument in $arrVisibleArguments) {
            $objVisibleProbeStart.ArgumentList.Add($strGitArgument)
        }
        $objVisibleProbeProcess = [Diagnostics.Process]::new()
        $objVisibleProbeProcess.StartInfo = $objVisibleProbeStart
        $objVisibleResult = Read-BoundedProcessData -ErrorAction Stop -Process $objVisibleProbeProcess -MaximumBytes 1 `
            -TimeoutMilliseconds 10000 -DisplayName 'Git visible setup fixture paths'
        if ($objVisibleResult.ExitCode -ne 1 -or $objVisibleResult.Bytes.Length -ne 0) {
            throw 'Native ignore rules hid a legitimate file or suffix-named directory.'
        }
        if (-not [string]::Equals(
                [IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($strIgnoreProbeRoot)),
                [IO.Path]::GetFullPath($strFixtureRoot),
                [StringComparison]::Ordinal
            )) {
            throw 'Refusing ignore-probe cleanup outside the owned setup fixture.'
        }
        Remove-Item -LiteralPath $strIgnoreProbeRoot -Recurse -Force -Confirm:$false -WhatIf:$false -ErrorAction Stop
        & git -C $strFixtureRoot -c core.autocrlf=false add --all
        if ($LASTEXITCODE -ne 0) {
            throw 'Setup fixture indexing failed.'
        }
        & git -C $strFixtureRoot -c user.name=Fixture -c user.email=fixture@example.invalid `
            -c core.hooksPath=/dev/null -c commit.gpgsign=false commit --quiet -m setup
        if ($LASTEXITCODE -ne 0) {
            throw 'Setup fixture baseline failed.'
        }
        $strBaseline = ([string](& git -C $strFixtureRoot rev-parse HEAD)).Trim()
        if ($LASTEXITCODE -ne 0) {
            throw 'Setup fixture revision failed.'
        }
        $hashtableRevision = Read-AgentSetupInputContent -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
            -Revision $strBaseline
        foreach ($strPath in $hashtableContent.Keys) {
            if (-not [string]::Equals(
                    $hashtableRevision[$strPath], $hashtableContent[$strPath], [StringComparison]::Ordinal)) {
                throw "Setup immutable revision did not preserve input: $strPath"
            }
            $strTarget = $dictionaryOutputPath[$strPath]
            [IO.File]::AppendAllText($strTarget, "`n", $objEncoding)
            & git -C $strFixtureRoot -c core.autocrlf=false add -- $strPath
            if ($LASTEXITCODE -ne 0) {
                throw 'Setup staged change failed.'
            }
            $arrStagedPaths = @(Read-GitStagedInputPath -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -MaximumBytes 1048576)
            if ($arrStagedPaths.Count -ne 1 -or
                -not [string]::Equals($arrStagedPaths[0], $strPath, [StringComparison]::Ordinal)) {
                throw "Setup helper-only staged set differs: $strPath"
            }
            $null = Read-AgentSetupInputContent -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
                -Revision '' -RequireStagedInputMatch
            [IO.File]::AppendAllText($strTarget, "worktree-only`n", $objEncoding)
            $boolRejected = $false
            try {
                $null = Read-AgentSetupInputContent -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
                    -Revision '' -RequireStagedInputMatch
            } catch {
                if (-not $_.Exception.Message.Contains('must match its staged Git index blob.', [StringComparison]::Ordinal)) {
                    throw
                }
                $boolRejected = $true
            }
            if (-not $boolRejected) {
                throw "Setup partial staging was accepted: $strPath"
            }
            $null = Read-AgentSetupInputContent -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -Revision ''
            [IO.File]::WriteAllText($strTarget, $hashtableContent[$strPath], $objEncoding)
            & git -C $strFixtureRoot -c core.autocrlf=false add -- $strPath
            if ($LASTEXITCODE -ne 0) {
                throw 'Setup fixture restoration failed.'
            }
        }
        foreach ($strMissing in @('requirements-dev.txt', '.github/workflows/Invoke-LockedPythonHook.ps1', '.gitignore')) {
            $strTarget = $dictionaryOutputPath[$strMissing]
            [IO.File]::Delete($strTarget)
            $strMissingLeaf = [IO.Path]::GetFileName($strMissing)
            $strExpectedFailure = "$strMissing does not exist as an exact directory entry for '$strMissingLeaf'."
            $boolRejected = $false
            try {
                $null = Read-AgentSetupInputContent -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -Revision ''
            } catch {
                if (-not [string]::Equals($_.Exception.Message, $strExpectedFailure, [StringComparison]::Ordinal)) {
                    throw
                }
                $boolRejected = $true
            }
            if (-not $boolRejected) {
                throw "Required installed setup input was silently omitted: $strMissing"
            }
            [IO.File]::WriteAllText($strTarget, $hashtableContent[$strMissing], $objEncoding)
        }
        [IO.File]::Delete($dictionaryOutputPath['.gitignore'])
        & git -C $strFixtureRoot add --all
        if ($LASTEXITCODE -ne 0) {
            throw 'Missing ignore fixture indexing failed.'
        }
        & git -C $strFixtureRoot -c user.name=Fixture -c user.email=fixture@example.invalid `
            -c core.hooksPath=/dev/null -c commit.gpgsign=false commit --quiet -m missing-ignore
        if ($LASTEXITCODE -ne 0) {
            throw 'Missing ignore fixture revision failed.'
        }
        $strMissingRevision = ([string](& git -C $strFixtureRoot rev-parse HEAD)).Trim()
        if ($LASTEXITCODE -ne 0) {
            throw 'Missing ignore fixture identity failed.'
        }
        $boolRejected = $false
        try {
            $null = Read-AgentSetupInputContent -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
                -Revision $strMissingRevision
        } catch {
            if (-not $_.Exception.Message.Contains('Git revision input is not one regular 100644 blob:', [StringComparison]::Ordinal) -or
                -not $_.Exception.Message.Contains('.gitignore', [StringComparison]::Ordinal)) {
                throw
            }
            $boolRejected = $true
        }
        if (-not $boolRejected) {
            throw 'Missing immutable ignore input was accepted.'
        }
        [IO.File]::WriteAllText($dictionaryOutputPath['.gitignore'], $hashtableContent['.gitignore'], $objEncoding)
        & git -C $strFixtureRoot -c core.autocrlf=false add -- .gitignore
        if ($LASTEXITCODE -ne 0) {
            throw 'Ignore fixture restoration indexing failed.'
        }
        & git -C $strFixtureRoot -c user.name=Fixture -c user.email=fixture@example.invalid `
            -c core.hooksPath=/dev/null -c commit.gpgsign=false commit --quiet -m restore-ignore
        if ($LASTEXITCODE -ne 0) {
            throw 'Ignore fixture restoration revision failed.'
        }
        Write-Verbose 'Checking the independent limits for setup input readers.'
        # Expected limits are independent of the production specification.
        foreach ($hashtableBoundCase in @(
                @{ Path = '.github/workflows/copilot-setup-steps.yml'; MaximumBytes = 131072 }
                @{ Path = '.github/workflows/copilot-code-review.yml'; MaximumBytes = 131072 }
                @{ Path = '.gitignore'; MaximumBytes = 65536 }
            )) {
            [string]$strBoundPath = $hashtableBoundCase.Path
            [int]$intBoundMaximumBytes = $hashtableBoundCase.MaximumBytes
            $arrBoundSpecifications = @($arrSetupSpecifications | Where-Object -ErrorAction Stop {
                [string]::Equals($_.Path, $strBoundPath, [StringComparison]::Ordinal)
            })
            if ($arrBoundSpecifications.Count -ne 1 -or $arrBoundSpecifications[0].MaximumBytes -ne $intBoundMaximumBytes) {
                throw "Setup input read bound changed: $strBoundPath"
            }
            foreach ($intExtra in @(0, 1)) {
                [IO.File]::WriteAllText($dictionaryOutputPath[$strBoundPath],
                    ('a' * ($intBoundMaximumBytes + $intExtra)), $objEncoding)
                $boolRejected = $false
                try {
                    $hashtableBound = Read-AgentSetupInputContent -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
                        -Revision ''
                    if ($hashtableBound[$strBoundPath].Length -ne $intBoundMaximumBytes) {
                        throw "Setup bound did not preserve bytes: $strBoundPath"
                    }
                } catch {
                    if ($intExtra -eq 0 -or $_.Exception.Message -notmatch 'must not exceed' -or
                        -not $_.Exception.Message.Contains($strBoundPath, [StringComparison]::Ordinal)) {
                        throw
                    }
                    $boolRejected = $true
                }
                if ($intExtra -eq 1 -and -not $boolRejected) {
                    throw "One-byte oversized setup input was accepted: $strBoundPath"
                }
                & git -C $strFixtureRoot -c core.autocrlf=false add -- $strBoundPath
                if ($LASTEXITCODE -ne 0) {
                    throw "Bounded setup fixture indexing failed: $strBoundPath"
                }
                & git -C $strFixtureRoot -c user.name=Fixture -c user.email=fixture@example.invalid `
                    -c core.hooksPath=/dev/null -c commit.gpgsign=false commit --quiet -m bounded-setup
                if ($LASTEXITCODE -ne 0) {
                    throw "Bounded setup fixture revision failed: $strBoundPath"
                }
                $strBoundRevision = ([string](& git -C $strFixtureRoot rev-parse HEAD)).Trim()
                if ($LASTEXITCODE -ne 0) {
                    throw "Bounded setup fixture identity failed: $strBoundPath"
                }
                $boolRevisionRejected = $false
                try {
                    $hashtableBound = Read-AgentSetupInputContent -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
                        -Revision $strBoundRevision
                    if ($hashtableBound[$strBoundPath].Length -ne $intBoundMaximumBytes) {
                        throw "Immutable setup bound did not preserve bytes: $strBoundPath"
                    }
                } catch {
                    if ($intExtra -eq 0 -or $_.Exception.Message -notmatch 'must not exceed' -or
                        -not $_.Exception.Message.Contains($strBoundPath, [StringComparison]::Ordinal)) {
                        throw
                    }
                    $boolRevisionRejected = $true
                }
                if ($intExtra -eq 1 -and -not $boolRevisionRejected) {
                    throw "One-byte oversized immutable setup input was accepted: $strBoundPath"
                }
            }
            [IO.File]::WriteAllText($dictionaryOutputPath[$strBoundPath], $hashtableContent[$strBoundPath], $objEncoding)
            # Each later fixture revision must inherit the restored input.
            & git -C $strFixtureRoot -c core.autocrlf=false add -- $strBoundPath
            if ($LASTEXITCODE -ne 0) {
                throw "Bounded setup fixture index restoration failed: $strBoundPath"
            }
        }
        $strReviewTarget = $dictionaryOutputPath[$strReviewSetupPath]
        $scriptblockRejectRead = {
            param([string] $Name, [string] $Revision, [string] $Expected)
            $boolRejected = $false
            try {
                $null = Read-AgentSetupInputContent -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
                    -Revision $Revision
            } catch {
                if ($_.Exception.Message -notmatch $Expected) {
                    throw
                }
                $boolRejected = $true
            }
            if (-not $boolRejected) {
                throw "Optional setup negative control was accepted: $Name"
            }
        }
        [IO.File]::Delete($strReviewTarget)
        $strMissingOptionalLeaf = [IO.Path]::GetFileName($strReviewSetupPath)
        $strExpectedOptionalFailure = "$strReviewSetupPath does not exist as an exact directory entry for '$strMissingOptionalLeaf'."
        $boolMissingOptionalRejected = $false
        try {
            $null = Read-AgentSetupInputContent -RepositoryRootPath $strFixtureRoot -Revision '' -ErrorAction Stop
        } catch {
            if (-not [string]::Equals($_.Exception.Message, $strExpectedOptionalFailure, [StringComparison]::Ordinal)) {
                throw
            }
            $boolMissingOptionalRejected = $true
        }
        if (-not $boolMissingOptionalRejected) {
            throw 'An indexed optional workflow with a missing worktree file passed.'
        }
        & git -C $strFixtureRoot rm --quiet --cached -- $strReviewSetupPath
        if ($LASTEXITCODE -ne 0) {
            throw 'Optional setup fixture index removal failed.'
        }
        $hashtableAbsent = Read-AgentSetupInputContent -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
            -Revision ''
        if ($hashtableAbsent.ContainsKey($strReviewSetupPath)) {
            throw 'Absent review setup produced content.'
        }
        $boolStrictRejected = $false
        try {
            $null = Get-GitRegularFileBlobId -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
                -RepositoryRelativePath $strReviewSetupPath
        } catch {
            if ($_.Exception.Message -notmatch 'not one regular 100644 blob') {
                throw
            }
            $boolStrictRejected = $true
        }
        if (-not $boolStrictRejected) {
            throw 'Default Git entry admission silently allowed absence.'
        }
        [IO.File]::WriteAllText($strReviewTarget, $hashtableContent[$strReviewSetupPath], $objEncoding)
        $hashtableStagedAbsent = Read-AgentSetupInputContent -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
            -Revision '' -RequireStagedInputMatch
        if ($hashtableStagedAbsent.ContainsKey($strReviewSetupPath)) {
            throw 'An optional setup file absent from the staged index was read from the worktree.'
        }
        & git -C $strFixtureRoot add --intent-to-add --chmod=+x -- $strReviewSetupPath
        if ($LASTEXITCODE -ne 0) {
            throw 'Could not make the non-regular intent-only setup entry.'
        }
        $hashtableIntentAbsent = Read-AgentSetupInputContent -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
            -Revision '' -RequireStagedInputMatch
        if ($hashtableIntentAbsent.ContainsKey($strReviewSetupPath)) {
            throw 'An executable intent-only setup entry became a staged member.'
        }
        & git -C $strFixtureRoot add --chmod=+x -- $strReviewSetupPath
        if ($LASTEXITCODE -ne 0) {
            throw 'Could not stage the executable setup entry.'
        }
        $boolRejectedExecutableSetup = $false
        try {
            $null = Read-AgentSetupInputContent -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
                -Revision '' -RequireStagedInputMatch
        } catch {
            if ($_.Exception.Message -notmatch 'not one regular 100644 blob') {
                throw
            }
            $boolRejectedExecutableSetup = $true
        }
        if (-not $boolRejectedExecutableSetup) {
            throw 'A real staged executable setup file passed the regular-file requirement.'
        }
        & git -C $strFixtureRoot update-index --force-remove -- $strReviewSetupPath
        if ($LASTEXITCODE -ne 0) {
            throw 'Executable setup fixture index cleanup failed.'
        }
        [IO.File]::Delete($strReviewTarget)
        & git -C $strFixtureRoot -c user.name=Fixture -c user.email=fixture@example.invalid `
            -c core.hooksPath=/dev/null -c commit.gpgsign=false commit --quiet -m historical-absence
        if ($LASTEXITCODE -ne 0) {
            throw 'Historical setup fixture commit failed.'
        }
        $strAbsentRevision = ([string](& git -C $strFixtureRoot rev-parse HEAD)).Trim()
        if ($LASTEXITCODE -ne 0) {
            throw 'Historical setup fixture revision failed.'
        }
        $hashtableAbsentRevision = Read-AgentSetupInputContent -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
            -Revision $strAbsentRevision
        if ($hashtableAbsentRevision.ContainsKey($strReviewSetupPath)) {
            throw 'Historical absent review setup produced content.'
        }
        $hashtableOriginalRevision = Read-AgentSetupInputContent -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
            -Revision $strBaseline
        if (-not [string]::Equals(
                $hashtableOriginalRevision[$strReviewSetupPath],
                $hashtableContent[$strReviewSetupPath],
                [StringComparison]::Ordinal
            )) {
            throw 'Historical absence changed the immutable present-file input.'
        }
        [IO.File]::WriteAllText($strReviewTarget, $hashtableContent[$strReviewSetupPath], $objEncoding)
        $strMissingOptionalIndexEntry = "Git revision input is not one regular 100644 blob: :$strReviewSetupPath"
        & $scriptblockRejectRead 'present optional file without an index entry' '' $strMissingOptionalIndexEntry
        [IO.File]::Delete($strReviewTarget)
        [void][IO.Directory]::CreateDirectory($strReviewTarget)
        & $scriptblockRejectRead 'directory instead of absent optional file' '' $strMissingOptionalIndexEntry
        [IO.Directory]::Delete($strReviewTarget)
        [IO.File]::WriteAllText($strReviewTarget, $hashtableContent[$strReviewSetupPath], $objEncoding)
        & git -C $strFixtureRoot -c core.autocrlf=false add -- $strReviewSetupPath
        if ($LASTEXITCODE -ne 0) {
            throw 'Optional setup fixture restoration failed.'
        }
        [IO.File]::WriteAllBytes($strReviewTarget, [byte[]]@(255))
        & $scriptblockRejectRead 'invalid UTF-8' '' 'UTF-8'
        [IO.File]::WriteAllText($strReviewTarget, $hashtableContent[$strReviewSetupPath], $objEncoding)
        $strReviewBlob = Get-GitRegularFileBlobId -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
            -RepositoryRelativePath $strReviewSetupPath
        & git -C $strFixtureRoot update-index --cacheinfo "120000,$strReviewBlob,$strReviewSetupPath"
        if ($LASTEXITCODE -ne 0) {
            throw 'Optional setup nonregular fixture index failed.'
        }
        & $scriptblockRejectRead 'nonregular index entry' '' 'not one regular 100644 blob'
        $strNonregularTree = ([string](& git -C $strFixtureRoot write-tree)).Trim()
        if ($LASTEXITCODE -ne 0) {
            throw 'Optional setup nonregular fixture tree failed.'
        }
        & $scriptblockRejectRead 'nonregular immutable entry' $strNonregularTree 'not one regular 100644 blob'
        & git -C $strFixtureRoot update-index --cacheinfo "100644,$strReviewBlob,$strReviewSetupPath"
        if ($LASTEXITCODE -ne 0) {
            throw 'Optional setup regular fixture index restoration failed.'
        }
    } catch {
        $objPrimaryFixtureFailure = $_
        throw
    } finally {
        Remove-ProtectedAgentTestFixture -Directory $objProtectedFixture -ChildName 'fixture' `
            -PrimaryFailure $objPrimaryFixtureFailure -Confirm:$false -WhatIf:$false
    }
}

function Assert-RatingScaleGitCacheSelfTest {
    # .SYNOPSIS
    # Verifies real cache reads for the exact scale path and a case variant.
    #
    # .DESCRIPTION
    # Acquires a private fixture directory before probing the three output
    # files. Git trees hold both case-distinct document paths without a
    # checkout. Each passes at its exact limit and fails one byte over.
    # Removes only the acquired directory. A directory cleanup failure does
    # not replace an error from the fixture body.
    #
    # .EXAMPLE
    # Assert-RatingScaleGitCacheSelfTest
    #
    # # Runs the bounded reads and ordinal cache assertions.
    #
    # .EXAMPLE
    # Assert-RatingScaleGitCacheSelfTest -Verbose
    #
    # # Reports fixture preparation on Verbose. Exact-limit inputs and the one-byte over-limit controls must pass.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # None. The function throws when a boundary or cache assertion fails.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; there are no parameters.
    # Version: 1.0.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param()

    $objProtectedFixture = New-ProtectedAgentTestDirectory -Role 'IntegrationFixtures'
    $objPrimaryFixtureFailure = $null
    try {
        $strFixtureRoot = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($objProtectedFixture.Path, 'fixture'))
        [void][IO.Directory]::CreateDirectory($strFixtureRoot)
        Write-Verbose 'Preparing rating-scale cache fixtures.'
        $strWorktreeEmpty = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, 'local-empty.md'))
        $strWorktreeSample = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, 'local-sample.md'))
        $strBlobPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, 'document-data'))
        $arrFixtureFiles = @($strWorktreeEmpty, $strWorktreeSample, $strBlobPath)
        foreach ($strFixtureFile in $arrFixtureFiles) {
            $objFile = [IO.File]::Open($strFixtureFile, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write)
            try {
                $objFile.WriteByte(0)
            } finally {
                $objFile.Dispose()
            }
        }
        foreach ($strFixtureFile in $arrFixtureFiles) {
            [IO.File]::Delete($strFixtureFile)
        }
        & git -C $strFixtureRoot init --quiet --template=
        if ($LASTEXITCODE -ne 0) {
            throw 'Could not initialize the rating-scale cache fixture.'
        }

        [IO.File]::WriteAllBytes($strWorktreeEmpty, [byte[]]::new(0))
        [IO.File]::WriteAllBytes($strWorktreeSample, [Text.Encoding]::UTF8.GetBytes("sample`n"))
        & git -C $strFixtureRoot -c core.autocrlf=false add -- local-empty.md local-sample.md
        if ($LASTEXITCODE -ne 0) {
            throw 'Could not stage the local cache fixture documents.'
        }
        Write-Verbose 'Checking worktree and staged cache content.'
        foreach ($boolRequireIndex in @($false, $true)) {
            $dictionaryLocal = Get-GovernedInstructionContentDictionary -ErrorAction Stop `
                -AgentsContent $null -ClaudeContent $null -DocsInstructionsContent $null
            Add-DiscoveredGovernedDocumentContent -ErrorAction Stop -ContentCache $dictionaryLocal `
                -RepositoryRootPath $strFixtureRoot -RepositoryRelativePath 'local-empty.md' `
                -MaximumBytes 16 -RequireStagedInputMatch:$boolRequireIndex
            Add-DiscoveredGovernedDocumentContent -ErrorAction Stop -ContentCache $dictionaryLocal `
                -RepositoryRootPath $strFixtureRoot -RepositoryRelativePath 'local-sample.md' `
                -MaximumBytes 16 -RequireStagedInputMatch:$boolRequireIndex
            Add-DiscoveredGovernedDocumentContent -ErrorAction Stop -ContentCache $dictionaryLocal `
                -RepositoryRootPath $strFixtureRoot -RepositoryRelativePath 'local-absent.md' `
                -MaximumBytes 16 -PublishedBaselineOnly -RequireStagedInputMatch:$boolRequireIndex
            if ($dictionaryLocal.Count -ne 2 -or
                -not $dictionaryLocal.ContainsKey('local-empty.md') -or
                $null -eq $dictionaryLocal['local-empty.md'] -or
                $dictionaryLocal['local-empty.md'].Length -ne 0 -or
                $dictionaryLocal.ContainsKey('local-absent.md') -or
                -not [string]::Equals($dictionaryLocal['local-sample.md'], "sample`n", [StringComparison]::Ordinal)) {
                throw 'Local cache loading changed empty, absent, or nonempty document identity.'
            }
        }

        $arrDocuments = @(
            @{ Name = 'reader-skill-rating-scale.md'; Size = 196608; Fill = 'a' },
            @{ Name = 'reader-skill-Rating-scale.md'; Size = 131072; Fill = 'b' }
        )
        foreach ($objDocument in $arrDocuments) {
            $objDocument.Content = $objDocument.Fill * ($objDocument.Size - 1) + "`n"
            foreach ($intExtra in 0 .. 1) {
                $strContent = if ($intExtra -eq 0) {
                    $objDocument.Content
                } else {
                    $objDocument.Content + "`n"
                }
                [IO.File]::WriteAllBytes($strBlobPath, [Text.Encoding]::UTF8.GetBytes($strContent))
                $strBlob = [string](& git -C $strFixtureRoot hash-object -w --no-filters -- $strBlobPath)
                if ($LASTEXITCODE -ne 0 -or $strBlob -cnotmatch '\A[0-9a-f]{40,64}\z') {
                    throw 'Could not write a rating-scale fixture blob.'
                }
                $objDocument["Blob$intExtra"] = $strBlob
            }
        }

        $strMissingPath = 'docs/historical.md'
        $strEmptyPath = 'docs/empty.md'
        [IO.File]::WriteAllBytes($strBlobPath, [byte[]]::new(0))
        $strEmptyBlob = [string](& git -C $strFixtureRoot hash-object -w --no-filters -- $strBlobPath)
        if ($LASTEXITCODE -ne 0 -or $strEmptyBlob -cnotmatch '\A[0-9a-f]{40,64}\z') {
            throw 'Could not write the empty cache fixture blob.'
        }
        $scriptBlockWriteTree = {
            param([string] $Records)
            $objTreeStart = [Diagnostics.ProcessStartInfo]::new('git')
            $objTreeStart.UseShellExecute = $false
            $objTreeStart.CreateNoWindow = $true
            $objTreeStart.RedirectStandardInput = $true
            $objTreeStart.RedirectStandardOutput = $true
            $objTreeStart.RedirectStandardError = $true
            $objTreeStart.StandardInputEncoding = [Text.UTF8Encoding]::new($false)
            $objTreeStart.Environment['GIT_NO_REPLACE_OBJECTS'] = '1'
            foreach ($strArgument in @('-C', $strFixtureRoot, 'mktree', '-z')) {
                $objTreeStart.ArgumentList.Add($strArgument)
            }
            $objTreeResult = Invoke-BoundedParserAttempt -ErrorAction Stop -StartInfo $objTreeStart -Content $Records `
                -TimeoutMilliseconds 10000 -MaximumOutputBytes 128
            if ($null -ne $objTreeResult.Failure -or $null -ne $objTreeResult.InputFailure -or
                $null -ne $objTreeResult.CleanupFailure -or $objTreeResult.ExitCode -ne 0 -or
                $objTreeResult.StandardErrorPresent -ne $false -or
                $objTreeResult.Output -cnotmatch '\A(?:[0-9a-f]{40}|[0-9a-f]{64})\r?\n\z') {
                throw 'Could not create an exact case-distinct cache fixture tree.'
            }
            return $objTreeResult.Output.TrimEnd([char]13, [char]10)
        }
        Write-Verbose 'Checking committed cache content and size limits.'
        foreach ($intOverflowIndex in -1 .. 1) {
            $listTreeInput = [Collections.Generic.List[string]]::new()
            $listTreeInput.Add("100644 blob $strEmptyBlob`tempty.md")
            for ($intDocument = 0; $intDocument -lt $arrDocuments.Count; $intDocument++) {
                $objDocument = $arrDocuments[$intDocument]
                $strBlob = if ($intDocument -eq $intOverflowIndex) {
                    $objDocument.Blob1
                } else {
                    $objDocument.Blob0
                }
                $listTreeInput.Add("100644 blob $strBlob`t$($objDocument.Name)")
            }
            $strDocsTree = & $scriptBlockWriteTree (($listTreeInput -join "`0") + "`0")
            $strRevision = & $scriptBlockWriteTree "040000 tree $strDocsTree`tdocs`0"

            $dictionaryCache = Get-GovernedInstructionContentDictionary -ErrorAction Stop `
                -AgentsContent $null -ClaudeContent $null -DocsInstructionsContent $null
            $arrPaths = @(Read-GitTrackedPath -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
                    -Revision $strRevision -MaximumBytes 4096)
            $arrDiscovered = @(Get-DiscoveredGovernedMarkdownDocumentPath -ErrorAction Stop `
                    -CandidatePath $arrPaths -KnownGovernedPath @() -ExemptPath @())
            if ($arrDiscovered.Count -ne 3) {
                throw ("Expected all three fixture paths. Git returned [$($arrPaths -join ', ')]. Discovered [$($arrDiscovered -join ', ')].")
            }
            $boolOverflowObserved = $false
            foreach ($strPath in $arrDiscovered) {
                $intLimit = Get-DiscoveredGovernedMarkdownInputLimit -ErrorAction Stop -RepositoryRelativePath $strPath `
                    -DefaultMaximumBytes 131072 -RatingScaleMaximumBytes 196608
                try {
                    Add-DiscoveredGovernedDocumentContent -ContentCache $dictionaryCache `
                        -RepositoryRootPath $strFixtureRoot -RepositoryRelativePath $strPath `
                        -MaximumBytes $intLimit -Revision $strRevision -ErrorAction Stop
                } catch [IO.InvalidDataException] {
                    if ($intOverflowIndex -lt 0 -or
                        -not [string]::Equals(
                            "docs/$($arrDocuments[$intOverflowIndex].Name)", $strPath,
                            [StringComparison]::Ordinal
                        ) -or
                        -not $_.Exception.Message.EndsWith(
                            "must not exceed $intLimit bytes.",
                            [StringComparison]::Ordinal
                        )) {
                        throw
                    }
                    $boolOverflowObserved = $true
                }
            }
            Add-DiscoveredGovernedDocumentContent -ErrorAction Stop -ContentCache $dictionaryCache `
                -RepositoryRootPath $strFixtureRoot -RepositoryRelativePath $strMissingPath `
                -MaximumBytes 131072 -Revision $strRevision -PublishedBaselineOnly
            if ($boolOverflowObserved -ne ($intOverflowIndex -ge 0) -or
                $dictionaryCache.ContainsKey($strMissingPath) -or
                -not $dictionaryCache.ContainsKey($strEmptyPath) -or
                $null -eq $dictionaryCache[$strEmptyPath] -or
                $dictionaryCache[$strEmptyPath].Length -ne 0) {
                throw 'The production cache changed the capacity failure, absent entry, or empty entry.'
            }
            for ($intDocument = 0; $intDocument -lt $arrDocuments.Count; $intDocument++) {
                $objDocument = $arrDocuments[$intDocument]
                $strPath = "docs/$($objDocument.Name)"
                if ($intDocument -eq $intOverflowIndex) {
                    if ($dictionaryCache.ContainsKey($strPath)) {
                        throw 'The production cache retained a rejected document.'
                    }
                    continue
                }
                if (-not $dictionaryCache.ContainsKey($strPath) -or
                    -not [string]::Equals(
                        $dictionaryCache[$strPath],
                        $objDocument.Content,
                        [StringComparison]::Ordinal
                    )) {
                    throw "The production cache did not retain the exact content for $strPath."
                }
            }
        }
    } catch {
        $objPrimaryFixtureFailure = $_
        throw
    } finally {
        Remove-ProtectedAgentTestFixture -Directory $objProtectedFixture -ChildName 'fixture' `
            -PrimaryFailure $objPrimaryFixtureFailure -Confirm:$false -WhatIf:$false
    }
}

function Assert-StyleGuideCapacitySelfTest {
    # .SYNOPSIS
    # Checks the exact guide role and complete bounded UTF-8 reads.
    #
    # .DESCRIPTION
    # Uses the production catalog, stream reader and content-cache factory.
    # Independent byte fixtures cover the old cap, the new cap and overflow.
    # Case-distinct paths retain separate cache entries and original limits.
    # The tracked candidate determines whether the exact rating-scale role is
    # required or whether the catalog should have no such entry.
    #
    # .PARAMETER DocumentSpecs
    # The complete governed-document catalog constructed by the validator.
    #
    # .PARAMETER CandidateContainsRatingScale
    # Whether the exact rating-scale path is present in the tracked candidate.
    # If omitted, uses the candidate presence already established by the caller.
    #
    # .EXAMPLE
    # $hashtableArguments = @{
    #     DocumentSpecs = $arrGovernedMetadataDocuments
    #     CandidateContainsRatingScale = $boolCandidateContainsRatingScale
    # }
    # Assert-StyleGuideCapacitySelfTest @hashtableArguments
    #
    # # Throws if the role binding or any whole-input boundary changes.
    #
    # .EXAMPLE
    # $arrDocumentSpecs = @(
    #     [pscustomobject]@{
    #         Path = 'STYLE_GUIDE.md'
    #         MaximumBytes = 524288
    #         RequiresMetadata = $true
    #         RequiresVersion = $true
    #     }
    #     [pscustomobject]@{
    #         Path = 'docs/reader-skill-rating-scale.md'
    #         MaximumBytes = 196608
    #         RequiresMetadata = $true
    #         RequiresVersion = $false
    #     }
    # )
    # Assert-StyleGuideCapacitySelfTest -DocumentSpecs $arrDocumentSpecs -CandidateContainsRatingScale $true
    #
    # # Throws if the exact path, its cache entry, or the byte limits change.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [void] No output. Throws on a catalog, byte or refusal mismatch.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.2.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][object[]] $DocumentSpecs,
        [Parameter()][bool] $CandidateContainsRatingScale = $script:CandidateContainsRatingScale
    )

    $arrGuideSpecifications = @($DocumentSpecs | Where-Object {
            [string]::Equals([string]$_.Path, 'STYLE_GUIDE.md', [StringComparison]::Ordinal)
        })
    if ($arrGuideSpecifications.Count -ne 1 -or $arrGuideSpecifications[0].MaximumBytes -ne 524288 -or
        -not $arrGuideSpecifications[0].RequiresMetadata -or -not $arrGuideSpecifications[0].RequiresVersion) {
        throw 'The canonical guide lacks its exact bounded metadata role.'
    }
    $strRatingScalePath = 'docs/reader-skill-rating-scale.md'
    $arrRatingScaleSpecifications = @($DocumentSpecs | Where-Object {
            [string]::Equals([string]$_.Path, $strRatingScalePath, [StringComparison]::Ordinal)
        })
    if ($CandidateContainsRatingScale) {
        if ($arrRatingScaleSpecifications.Count -ne 1 -or $arrRatingScaleSpecifications[0].MaximumBytes -ne 196608 -or
            -not $arrRatingScaleSpecifications[0].RequiresMetadata -or $arrRatingScaleSpecifications[0].RequiresVersion) {
            throw 'The tracked rating scale lacks its exact bounded metadata role.'
        }
    } elseif ($arrRatingScaleSpecifications.Count -ne 0) {
        throw 'The governed catalog contains an untracked rating-scale role.'
    }

    $dictionaryExpectedCaps = [Collections.Generic.Dictionary[string, int]]::new(
        [StringComparer]::Ordinal)
    $dictionaryExpectedCaps.Add('AGENTS.md', 32768)
    $dictionaryExpectedCaps.Add('CLAUDE.md', 131072)
    $dictionaryExpectedCaps.Add('.github/copilot-instructions.md', 131072)
    $dictionaryExpectedCaps.Add('.github/instructions/docs.instructions.md', 131072)
    $dictionaryExpectedCaps.Add('.github/instructions/yaml.instructions.md', 131072)
    $dictionaryExpectedCaps.Add($strRatingScalePath, 196608)
    $dictionaryExpectedCaps.Add('STYLE_GUIDE_RATIONALE.md', 196608)
    foreach ($objDocumentSpecification in $DocumentSpecs) {
        if ([string]::Equals(
                [string]$objDocumentSpecification.Path,
                'STYLE_GUIDE.md',
                [StringComparison]::Ordinal
            )) {
            continue
        }
        if (Test-OrdinalStringArrayMembership -Value @('copilot-instructions.md', 'powershell.instructions.md',
                'terraform.instructions.md', 'STYLE_GUIDE_CHAT.md', 'STYLE_GUIDE_FULL.md') -Candidate $objDocumentSpecification.Path) {
            throw 'A generated consumer entered the governed document catalog.'
        }
        $strDocumentPath = [string]$objDocumentSpecification.Path
        $intExpectedCap = if ($dictionaryExpectedCaps.ContainsKey($strDocumentPath)) {
            $dictionaryExpectedCaps[$strDocumentPath]
        } else {
            131072
        }
        if ($objDocumentSpecification.MaximumBytes -ne $intExpectedCap) {
            throw 'The guide capacity change altered another document role.'
        }
    }

    $strExactRatingScalePath = 'docs/reader-skill-rating-scale.md'
    $strZeroWidthRatingScaleLookalike = [string]::Concat(
        'docs/reader-skill-rating-s', [char]0x200B, 'cale.md')
    $strCaseVariantRatingScaleLookalike = 'docs/reader-skill-Rating-scale.md'
    $arrRatingScalePathCases = @(
        @{ Path = $strExactRatingScalePath; ExpectedMaximumBytes = 196608 },
        @{ Path = $strZeroWidthRatingScaleLookalike; ExpectedMaximumBytes = 131072 },
        @{ Path = $strCaseVariantRatingScaleLookalike; ExpectedMaximumBytes = 131072 }
    )
    if ($intInstructionDocumentMaximumInputBytes -ne 131072 -or
        $intReaderSkillRatingScaleMaximumInputBytes -ne 196608) {
        throw 'The production governed-document input limits are not the expected values.'
    }
    $dictionaryRatingScaleSelectedLimits = [Collections.Generic.Dictionary[string, int]]::new(
        [StringComparer]::Ordinal)
    foreach ($objRatingScalePathCase in $arrRatingScalePathCases) {
        $hashtableRatingScaleMaximumArguments = @{
            RepositoryRelativePath = $objRatingScalePathCase.Path
            DefaultMaximumBytes = $intInstructionDocumentMaximumInputBytes
            RatingScaleMaximumBytes = $intReaderSkillRatingScaleMaximumInputBytes
        }
        $intSelectedRatingScaleMaximumBytes = Get-DiscoveredGovernedMarkdownInputLimit `
            @hashtableRatingScaleMaximumArguments
        if ($intSelectedRatingScaleMaximumBytes -ne $objRatingScalePathCase.ExpectedMaximumBytes) {
            throw 'The rating-scale input exception did not use an exact ordinal path.'
        }
        $dictionaryRatingScaleSelectedLimits.Add(
            $objRatingScalePathCase.Path,
            $intSelectedRatingScaleMaximumBytes)
    }
    foreach ($strSafeRepositoryRelativePath in @(
            $strExactRatingScalePath,
            $strCaseVariantRatingScaleLookalike,
            'docs/decisions/0001-safe-path.md'
        )) {
        Assert-WindowsSafeRepositoryRelativePath `
            -RepositoryRelativePath $strSafeRepositoryRelativePath
    }
    $arrUnsafeRepositoryRelativePaths = @(
        'docs/NUL.txt',
        'docs/NUL .md',
        'docs/conin$.md',
        'docs/COM1.md',
        'docs/COM1 .md',
        [string]::Concat('docs/COM', [char]0x00B9, '.md'),
        'docs/trailing./item.md',
        'docs/trailing /item.md',
        'docs/name:stream.md',
        'docs/name<bad>.md',
        'docs/name>bad.md',
        'docs/name"bad.md',
        'docs/name|bad.md',
        'docs/name?bad.md',
        'docs/name*bad.md',
        'docs/../escape.md',
        'docs\escape.md',
        '/docs/rooted.md',
        'C:/docs/drive.md',
        'docs//empty-component.md',
        [string]::Concat('docs/control', [char]0x0001, '.md')
    )
    foreach ($strUnsafeRepositoryRelativePath in $arrUnsafeRepositoryRelativePaths) {
        $boolUnsafeRepositoryRelativePathRejected = $false
        try {
            Assert-WindowsSafeRepositoryRelativePath -ErrorAction Stop `
                -RepositoryRelativePath $strUnsafeRepositoryRelativePath
        } catch {
            $strEscapedUnsafePath = ConvertTo-Json `
                -InputObject $strUnsafeRepositoryRelativePath -Compress
            if (-not $_.Exception.Message.Contains(
                    $strEscapedUnsafePath, [StringComparison]::Ordinal) -or
                -not $_.Exception.Message.Contains('is unsafe', [StringComparison]::Ordinal)) {
                throw
            }
            $boolUnsafeRepositoryRelativePathRejected = $true
        }
        if (-not $boolUnsafeRepositoryRelativePathRejected) {
            throw 'An unsafe Windows repository-relative path was accepted.'
        }
    }
    $arrPathFunctionDefinitions = foreach ($strFunctionName in @(
            'Format-RepositoryPathDiagnostic', 'Assert-WindowsSafeRepositoryRelativePath')) {
        $objLoadedFunction = Get-Command -Name $strFunctionName -CommandType Function -ErrorAction Stop
        $objDefinition = $objLoadedFunction.ScriptBlock.Ast
        if ($objDefinition -isnot [Management.Automation.Language.FunctionDefinitionAst] -or
            -not [string]::Equals($objDefinition.Name, $strFunctionName, [StringComparison]::Ordinal)) {
            throw 'The locale-isolated path test requires the exact loaded path functions.'
        }
        $objDefinition.Extent.Text
    }
    $strTurkishPathProbeCommand = @(
        "[System.Globalization.CultureInfo]::CurrentCulture = [System.Globalization.CultureInfo]::GetCultureInfo('tr-TR')"
        $arrPathFunctionDefinitions
        'try {'
        "    Assert-WindowsSafeRepositoryRelativePath -ErrorAction Stop -RepositoryRelativePath 'docs/conin`$.md'"
        '    exit 23'
        '} catch [System.IO.InvalidDataException] {'
        '    exit 0'
        '}'
        'exit 24'
    ) -join [Environment]::NewLine
    $strEncodedTurkishPathProbeCommand = [Convert]::ToBase64String(
        [Text.Encoding]::Unicode.GetBytes($strTurkishPathProbeCommand))
    $strPowerShellPath = (Get-Command pwsh -ErrorAction Stop).Source
    & $strPowerShellPath -NoLogo -NoProfile -NonInteractive `
        -EncodedCommand $strEncodedTurkishPathProbeCommand
    if ($LASTEXITCODE -ne 0) {
        throw 'The validator accepted a reserved device-name path in a fresh tr-TR process.'
    }
    $boolUnsafePathPrecededProviderCheck = $false
    try {
        $null = Get-WindowsSafeRepositoryPath -ErrorAction Stop `
            -RepositoryRootPath 'CodexMissingProvider:\root' `
            -RepositoryRelativePath 'docs/NUL.md'
    } catch {
        $strEscapedProviderPath = ConvertTo-Json -InputObject 'docs/NUL.md' -Compress
        if (-not $_.Exception.Message.Contains(
                $strEscapedProviderPath, [StringComparison]::Ordinal) -or
            -not $_.Exception.Message.Contains('is unsafe', [StringComparison]::Ordinal)) {
            throw
        }
        $boolUnsafePathPrecededProviderCheck = $true
    }
    if (-not $boolUnsafePathPrecededProviderCheck) {
        throw 'Unsafe path validation did not precede the provider path operation.'
    }
    $intExactRatingScaleMaximumBytes = $dictionaryRatingScaleSelectedLimits[$strExactRatingScalePath]
    $intZeroWidthRatingScaleMaximumBytes =
        $dictionaryRatingScaleSelectedLimits[$strZeroWidthRatingScaleLookalike]
    $intCaseVariantRatingScaleMaximumBytes =
        $dictionaryRatingScaleSelectedLimits[$strCaseVariantRatingScaleLookalike]
    $arrRatingScaleBoundaryCases = @(
        @{
            Path = $strExactRatingScalePath
            Bytes = $intExactRatingScaleMaximumBytes
            Rejected = $false
            Maximum = $intExactRatingScaleMaximumBytes
        },
        @{
            Path = $strExactRatingScalePath
            Bytes = ($intExactRatingScaleMaximumBytes + 1)
            Rejected = $true
            Maximum = $intExactRatingScaleMaximumBytes
        },
        @{
            Path = $strZeroWidthRatingScaleLookalike
            Bytes = $intZeroWidthRatingScaleMaximumBytes
            Rejected = $false
            Maximum = $intZeroWidthRatingScaleMaximumBytes
        },
        @{
            Path = $strZeroWidthRatingScaleLookalike
            Bytes = ($intZeroWidthRatingScaleMaximumBytes + 1)
            Rejected = $true
            Maximum = $intZeroWidthRatingScaleMaximumBytes
        },
        @{
            Path = $strCaseVariantRatingScaleLookalike
            Bytes = $intCaseVariantRatingScaleMaximumBytes
            Rejected = $false
            Maximum = $intCaseVariantRatingScaleMaximumBytes
        },
        @{
            Path = $strCaseVariantRatingScaleLookalike
            Bytes = ($intCaseVariantRatingScaleMaximumBytes + 1)
            Rejected = $true
            Maximum = $intCaseVariantRatingScaleMaximumBytes
        }
    )
    foreach ($objRatingScaleBoundaryCase in $arrRatingScaleBoundaryCases) {
        $objRatingScaleStream = [IO.MemoryStream]::new(
            [byte[]]::new($objRatingScaleBoundaryCase.Bytes), $false)
        $boolRatingScaleBoundaryRejected = $false
        try {
            $arrRatingScaleBytes = Read-BoundedStreamData -ErrorAction Stop `
                -Stream $objRatingScaleStream `
                -MaximumBytes $objRatingScaleBoundaryCase.Maximum `
                -DisplayName 'Reader rating-scale capacity fixture'
            if ($arrRatingScaleBytes.Length -ne $objRatingScaleBoundaryCase.Bytes) {
                throw 'The rating-scale capacity reader changed a boundary input.'
            }
        } catch [IO.InvalidDataException] {
            $strExpectedRatingScaleFailure = [string]::Format(
                'Reader rating-scale capacity fixture must not exceed {0} bytes.',
                $objRatingScaleBoundaryCase.Maximum
            )
            if (-not [string]::Equals(
                    $_.Exception.Message, $strExpectedRatingScaleFailure, [StringComparison]::Ordinal)) {
                throw
            }
            $boolRatingScaleBoundaryRejected = $true
        } finally {
            $objRatingScaleStream.Dispose()
        }
        if ($boolRatingScaleBoundaryRejected -ne $objRatingScaleBoundaryCase.Rejected) {
            throw "The exact rating-scale capacity boundary was not enforced: $($objRatingScaleBoundaryCase.Path)"
        }
    }

    Assert-RatingScaleGitCacheSelfTest
    $dictionaryContentCache = Get-GovernedInstructionContentDictionary `
        -AgentsContent $null `
        -ClaudeContent 'claude fixture' `
        -DocsInstructionsContent 'docs fixture'
    if ($dictionaryContentCache -isnot [Collections.Generic.Dictionary[string, string]]) {
        throw 'The governed-content cache did not use string values.'
    }

    $boolNonStringCachedDocumentRejected = $false
    try {
        Add-GovernedInstructionContentIfPresent -ErrorAction Stop `
            -ContentCache $dictionaryContentCache `
            -RepositoryRelativePath 'docs/non-string-baseline.md' `
            -Content 1
    } catch [IO.InvalidDataException] {
        $boolNonStringCachedDocumentRejected = $true
    }
    if (-not $boolNonStringCachedDocumentRejected) {
        throw 'The governed-content cache accepted a non-string document.'
    }
    Add-GovernedInstructionContentIfPresent `
        -ContentCache $dictionaryContentCache `
        -RepositoryRelativePath 'docs/empty-baseline.md' `
        -Content ''
    $boolDuplicateCachedDocumentRejected = $false
    try {
        Add-GovernedInstructionContentIfPresent -ErrorAction Stop `
            -ContentCache $dictionaryContentCache `
            -RepositoryRelativePath 'docs/empty-baseline.md' `
            -Content 'replacement'
    } catch [ArgumentException] {
        $boolDuplicateCachedDocumentRejected = $true
    }
    if (-not $boolDuplicateCachedDocumentRejected -or
        -not [string]::Equals(
            $dictionaryContentCache['docs/empty-baseline.md'],
            '',
            [StringComparison]::Ordinal)) {
        throw 'A duplicate governed document replaced its existing cache entry.'
    }
    $boolNonStringContentRejected = $false
    try {
        $null = Get-GovernedInstructionContentDictionary -ErrorAction Stop `
            -AgentsContent 1 `
            -ClaudeContent 'claude fixture' `
            -DocsInstructionsContent 'docs fixture'
    } catch [IO.InvalidDataException] {
        $boolNonStringContentRejected = $true
    }
    if (-not $boolNonStringContentRejected) {
        throw 'The governed-content cache accepted a non-string value.'
    }

    $objEncoding = [Text.UTF8Encoding]::new($false, $true)
    foreach ($intInputBytes in @(262144, 262145, 458620, 524288, 524289)) {
        # U+00E9 occupies two bytes, so character-count admission is not equivalent.
        $strExpected = [string][char]0x00E9 + ('g' * ($intInputBytes - 3)) + 'Z'
        $arrExpectedBytes = $objEncoding.GetBytes($strExpected)
        if ($arrExpectedBytes.Length -ne $intInputBytes) {
            throw 'The guide fixture has the wrong byte size.'
        }
        $objStream = [IO.MemoryStream]::new($arrExpectedBytes, $false)
        $boolRejected = $false
        try {
            if ($intInputBytes -gt 524288) {
                Read-BoundedStreamData -ErrorAction Stop -Stream $objStream -MaximumBytes $arrGuideSpecifications[0].MaximumBytes `
                    -DisplayName 'Guide capacity fixture' |
                    ForEach-Object -ErrorAction Stop {
                        throw 'The guide capacity reader emitted overflow output.'
                    }
            } else {
                $arrActualBytes = Read-BoundedStreamData -ErrorAction Stop -Stream $objStream `
                    -MaximumBytes $arrGuideSpecifications[0].MaximumBytes -DisplayName 'Guide capacity fixture'
                $strActual = ConvertFrom-StrictUtf8Data -ErrorAction Stop `
                    -Bytes $arrActualBytes -DisplayName 'Guide capacity fixture'
                if ($arrActualBytes.Length -ne $intInputBytes -or
                    -not [string]::Equals($strActual, $strExpected, [StringComparison]::Ordinal)) {
                    throw 'The guide capacity reader did not preserve the complete input.'
                }
            }
        } catch [IO.InvalidDataException] {
            if (-not [string]::Equals(
                    $_.Exception.Message, 'Guide capacity fixture must not exceed 524288 bytes.',
                    [StringComparison]::Ordinal)) {
                throw
            }
            $boolRejected = $true
        } finally {
            $objStream.Dispose()
        }
        if ($boolRejected -ne ($intInputBytes -gt 524288)) {
            throw 'The guide capacity reader did not refuse overflow without output.'
        }
    }
    foreach ($objOtherRole in @(
            @{ Name = 'unrelated Markdown'; MaximumBytes = 131072 },
            @{ Name = 'AGENTS'; MaximumBytes = 32768 },
            @{ Name = 'rationale'; MaximumBytes = 196608 }
        )) {
        $objStream = [IO.MemoryStream]::new([byte[]]::new($objOtherRole.MaximumBytes + 1))
        $boolRejected = $false
        try {
            $null = Read-BoundedStreamData -ErrorAction Stop -Stream $objStream -MaximumBytes $objOtherRole.MaximumBytes `
                -DisplayName $objOtherRole.Name
        } catch [IO.InvalidDataException] {
            $strExpectedFailure = '{0} must not exceed {1} bytes.' -f
            $objOtherRole.Name, $objOtherRole.MaximumBytes
            if (-not [string]::Equals($_.Exception.Message, $strExpectedFailure, [StringComparison]::Ordinal)) {
                throw
            }
            $boolRejected = $true
        } finally {
            $objStream.Dispose()
        }
        if (-not $boolRejected) {
            throw 'An unrelated role lost its bounded refusal.'
        }
    }
}

function Assert-StagedInputSelfTest {
    # .SYNOPSIS
    # Tests staged matching against a real private Git index.
    #
    # .DESCRIPTION
    # Checks partial staging, helper-only changes, index-authoritative content and
    # transitions, ordinal content, index modes, native failure and byte bounds.
    #
    # .EXAMPLE
    # Assert-StagedInputSelfTest
    #
    # # Throws if a retained staged-input boundary fails.
    #
    # .EXAMPLE
    # Assert-StagedInputSelfTest -Verbose
    #
    # # Reports staged input, worktree changes and input bounds on the Verbose
    # # stream. The staged-refusal controls still write no success output.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [void] No output. Throws on a failed fixture.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; there are no parameters.
    # Version: 1.2.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param()
    $objProtectedFixture = New-ProtectedAgentTestDirectory -Role 'IntegrationFixtures'
    $objPrimaryFixtureFailure = $null
    try {
        $strFixtureRoot = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($objProtectedFixture.Path, 'fixture'))
        $strFixturePath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, 'input name.md'))
        $strHelperPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, 'helper.ps1'))
        $strGuidePath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
            [IO.Path]::Combine($strFixtureRoot, 'STYLE_GUIDE.md'))
        $strIntentOnlyName = 'intent only.md'
        $strStagedEmptyName = 'staged empty.md'
        $strCandidateIntentOnlyPath = Get-WindowsSafeRepositoryPath -ErrorAction Stop `
            -RepositoryRootPath $strFixtureRoot -RepositoryRelativePath $strIntentOnlyName
        $strIntentOnlyPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path $strCandidateIntentOnlyPath
        $strCandidateStagedEmptyPath = Get-WindowsSafeRepositoryPath -ErrorAction Stop `
            -RepositoryRootPath $strFixtureRoot -RepositoryRelativePath $strStagedEmptyName
        $strStagedEmptyPath = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path $strCandidateStagedEmptyPath
        $objEncoding = [Text.UTF8Encoding]::new($false)
        $hashtableReader = @{
            Path = $strFixturePath; RepositoryRootPath = $strFixtureRoot
            RepositoryRelativePath = 'input name.md'; DisplayName = 'staged fixture'; MaximumBytes = 128
        }
        [void][IO.Directory]::CreateDirectory($strFixtureRoot)
        Write-Verbose 'Preparing the staged input fixture.'
        foreach ($strOutputPath in @(
                $strFixturePath, $strHelperPath, $strGuidePath, $strIntentOnlyPath, $strStagedEmptyPath)) {
            Assert-OwnedGitFixtureOutputWriteability -ErrorAction Stop -Path $strOutputPath
        }
        & git -C $strFixtureRoot init --quiet --template=
        if ($LASTEXITCODE -ne 0) {
            throw 'Staged fixture initialization failed.'
        }
        [IO.File]::WriteAllText($strFixturePath, "accepted`n", $objEncoding)
        & git -C $strFixtureRoot -c core.autocrlf=false add -- 'input name.md'
        if ($LASTEXITCODE -ne 0) {
            throw 'Staged fixture indexing failed.'
        }
        if (-not $IsWindows) {
            $objFixtureFile = Microsoft.PowerShell.Management\Get-Item -LiteralPath $strFixturePath -ErrorAction Stop
            $objFixtureDirectory = Microsoft.PowerShell.Management\Get-Item -LiteralPath $strFixtureRoot -ErrorAction Stop
            foreach ($boolUseNativeProbe in @($false, $true)) {
                if (-not (Test-UnixRepositoryRegularInput -ErrorAction Stop -FileSystemItem $objFixtureFile -Path $strFixturePath `
                            -UseNativeProbe:$boolUseNativeProbe) -or
                    (Test-UnixRepositoryRegularInput -ErrorAction Stop -FileSystemItem $objFixtureDirectory -Path $strFixtureRoot `
                        -UseNativeProbe:$boolUseNativeProbe)) {
                    throw 'Unix regular-file classification did not distinguish the safe fixture file and directory.'
                }
            }
        }
        Write-Verbose 'Checking staged input and independent worktree changes.'
        foreach ($strEmptyPath in @($strIntentOnlyPath, $strStagedEmptyPath)) {
            [IO.File]::WriteAllBytes($strEmptyPath, [byte[]]@())
        }
        & git -C $strFixtureRoot add -N -- $strIntentOnlyName
        if ($LASTEXITCODE -ne 0) {
            throw 'Intent-only path setup failed.'
        }
        & git -C $strFixtureRoot add -- $strStagedEmptyName
        if ($LASTEXITCODE -ne 0) {
            throw 'Staged empty path setup failed.'
        }
        $arrCommitTreePaths = @(Read-GitTrackedPath -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
            -MaximumBytes 4096 -RequireStagedTreeMembership)
        if ($arrCommitTreePaths.Count -ne 2 -or
            -not (Test-OrdinalStringArrayMembership -ErrorAction Stop -Value $arrCommitTreePaths -Candidate $strStagedEmptyName) -or
            (Test-OrdinalStringArrayMembership -ErrorAction Stop -Value $arrCommitTreePaths -Candidate $strIntentOnlyName)) {
            throw 'The staged inventory did not distinguish an empty file from intent to add.'
        }
        $strIntentOnlyBlob = Get-GitRegularFileBlobId -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
            -RepositoryRelativePath $strIntentOnlyName -AllowMissing -RequireStagedTreeMembership
        $strEmptyBlob = Get-GitRegularFileBlobId -ErrorAction Stop -RepositoryRootPath $strFixtureRoot `
            -RepositoryRelativePath $strStagedEmptyName -RequireStagedTreeMembership
        if ($null -ne $strIntentOnlyBlob -or [string]::IsNullOrEmpty($strEmptyBlob)) {
            throw 'Stage-zero blob admission treated intent to add as an empty staged file.'
        }
        & git -C $strFixtureRoot update-index --force-remove -- $strIntentOnlyName $strStagedEmptyName
        if ($LASTEXITCODE -ne 0) {
            throw 'Staged empty and intent-only fixture restoration failed.'
        }
        $arrStagedPaths = @(Read-GitStagedInputPath -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -MaximumBytes 4096)
        if ($arrStagedPaths.Count -ne 1 -or -not [string]::Equals($arrStagedPaths[0], 'input name.md', [StringComparison]::Ordinal)) {
            throw 'The staged query did not retain the exact added path.'
        }
        $arrMatchedBytes = Read-RepositoryInputData -ErrorAction Stop @hashtableReader -RequireIndexContentMatch
        if (-not [Collections.StructuralComparisons]::StructuralEqualityComparer.Equals($arrMatchedBytes, $objEncoding.GetBytes("accepted`n"))) {
            throw 'Matching staged content was not returned intact.'
        }
        foreach ($strPartialContent in @("ACCEPTED`n", "worktree-only repair`n")) {
            [IO.File]::WriteAllText($strFixturePath, $strPartialContent, $objEncoding)
            $boolRejected = $false
            try {
                $null = Read-RepositoryInputData -ErrorAction Stop @hashtableReader -RequireIndexContentMatch
            } catch {
                if (-not $_.Exception.Message.Contains('must match its staged Git index blob.', [StringComparison]::Ordinal)) {
                    throw
                }
                $boolRejected = $true
            }
            if (-not $boolRejected) {
                throw 'Partial staging or ordinal content mismatch was accepted.'
            }
            $arrUnmatchedBytes = Read-RepositoryInputData -ErrorAction Stop @hashtableReader
            $strUnmatchedContent = ConvertFrom-StrictUtf8Data -ErrorAction Stop -Bytes $arrUnmatchedBytes -DisplayName 'Ordinary local fixture'
            if (-not [string]::Equals($strUnmatchedContent, $strPartialContent, [StringComparison]::Ordinal)) {
                throw 'Ordinary local validation lost its worktree input semantics.'
            }
        }
        [IO.File]::WriteAllText($strFixturePath, "accepted`n", $objEncoding)
        & git -C $strFixtureRoot -c user.name=Fixture -c user.email=fixture@example.invalid `
            -c core.hooksPath=/dev/null -c commit.gpgsign=false commit --quiet -m baseline
        if ($LASTEXITCODE -ne 0) {
            throw 'Private staged fixture baseline failed.'
        }
        if (@(Read-GitStagedInputPath -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -MaximumBytes 4096).Count -ne 0) {
            throw 'An unchanged index reported a staged input.'
        }
        [IO.File]::WriteAllText($strFixturePath, "unstaged`n", $objEncoding)
        if (@(Read-GitStagedInputPath -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -MaximumBytes 4096).Count -ne 0) {
            throw 'A worktree-only change became a staged input.'
        }
        [IO.File]::WriteAllText($strFixturePath, "accepted`n", $objEncoding)
        [IO.File]::WriteAllText($strHelperPath, "Write-Output 'fixture'`n", $objEncoding)
        & git -C $strFixtureRoot -c core.autocrlf=false add -- helper.ps1
        if ($LASTEXITCODE -ne 0) {
            throw 'The helper-only fixture was not indexed.'
        }
        $arrHelperPaths = @(Read-GitStagedInputPath -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -MaximumBytes 4096)
        if ($arrHelperPaths.Count -ne 1 -or -not [string]::Equals($arrHelperPaths[0], 'helper.ps1', [StringComparison]::Ordinal)) {
            throw 'The staged query omitted a helper-only change.'
        }
        [IO.File]::WriteAllText($strFixturePath, "worktree-only repair`n", $objEncoding)
        $boolStagedReadRejected = $false
        try {
            $null = Read-RepositoryInputData -ErrorAction Stop @hashtableReader -RequireIndexContentMatch
        } catch {
            if (-not $_.Exception.Message.Contains(
                    'must match its staged Git index blob.',
                    [StringComparison]::Ordinal
                )) {
                throw
            }
            $boolStagedReadRejected = $true
        }
        if (-not $boolStagedReadRejected) {
            throw 'An unstaged repair replaced the indexed candidate while only a helper was staged.'
        }
        $objIndexedTransition = Get-PublishedBaselineDocumentContext -ErrorAction Stop `
            -RepositoryRootPath $strFixtureRoot `
            -RepositoryRelativePath 'input name.md' `
            -MaximumBytes 128 `
            -UseIndexForWorkingTreeTransition
        $objWorktreeTransition = Get-PublishedBaselineDocumentContext -ErrorAction Stop `
            -RepositoryRootPath $strFixtureRoot `
            -RepositoryRelativePath 'input name.md' `
            -MaximumBytes 128
        if ($objIndexedTransition.IsWorktreeTransition -or
            -not $objWorktreeTransition.IsWorktreeTransition) {
            throw 'Staged transition state did not use the index independently of worktree repair.'
        }
        [IO.File]::WriteAllText($strFixturePath, "accepted`n", $objEncoding)
        Write-Verbose 'Checking staged query failures and input size limits.'
        $boolBoundRejected = $false
        try {
            $null = Read-GitStagedInputPath -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -MaximumBytes 1
        } catch {
            if (-not $_.Exception.Message.Contains('must not exceed', [StringComparison]::Ordinal)) {
                throw
            }
            $boolBoundRejected = $true
        }
        if (-not $boolBoundRejected) {
            throw 'Oversized staged path output was accepted.'
        }
        $strIndexBlob = Get-GitRegularFileBlobId -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -RepositoryRelativePath 'input name.md'
        foreach ($strMode in @('100755', '120000')) {
            & git -C $strFixtureRoot update-index --cacheinfo "$strMode,$strIndexBlob,input name.md"
            if ($LASTEXITCODE -ne 0) {
                throw 'The unsafe index-mode fixture was not installed.'
            }
            $boolModeRejected = $false
            try {
                $null = Read-RepositoryInputData -ErrorAction Stop @hashtableReader -RequireIndexContentMatch
            } catch {
                if (-not [string]::Equals(
                        $_.Exception.Message, 'Git revision input is not one regular 100644 blob: :input name.md',
                        [StringComparison]::Ordinal)) {
                    throw
                }
                $boolModeRejected = $true
            }
            if (-not $boolModeRejected) {
                throw 'An unsafe staged index mode was accepted.'
            }
        }
        $boolNativeRejected = $false
        try {
            $null = Read-GitStagedInputPath -ErrorAction Stop -RepositoryRootPath $strFixturePath -MaximumBytes 4096
        } catch {
            if (-not $_.Exception.Message.Contains('Could not inspect staged', [StringComparison]::Ordinal)) {
                throw
            }
            $boolNativeRejected = $true
        }
        if (-not $boolNativeRejected) {
            throw 'A failed native staged query was accepted.'
        }

        $arrGuideSpecifications = @($arrGovernedMetadataDocuments | Where-Object -ErrorAction Stop {
            [string]::Equals($_.Path, 'STYLE_GUIDE.md', [StringComparison]::Ordinal)
        })
        if ($arrGuideSpecifications.Count -ne 1) {
            throw 'The guide reader fixture has no unique production role.'
        }
        foreach ($intInputBytes in @(262144, 262145, 458620, 524288, 524289)) {
            $strExpected = [string][char]0x00E9 + ('g' * ($intInputBytes - 3)) + 'Z'
            [IO.File]::WriteAllText($strGuidePath, $strExpected, $objEncoding)
            & git -C $strFixtureRoot -c core.autocrlf=false add -- STYLE_GUIDE.md
            if ($LASTEXITCODE -ne 0) {
                throw 'The private guide boundary could not be staged.'
            }
            & git -C $strFixtureRoot -c user.name=Fixture -c user.email=fixture@example.invalid `
                -c core.hooksPath=/dev/null -c commit.gpgsign=false commit --quiet -m guide-boundary
            if ($LASTEXITCODE -ne 0) {
                throw 'The private guide boundary could not be committed.'
            }
            foreach ($strReaderKind in @('local', 'staged', 'revision')) {
                $boolRejected = $false
                try {
                    $strActual = if ($strReaderKind -ceq 'revision') {
                        Read-GitRevisionText -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -Revision HEAD `
                            -RepositoryRelativePath 'STYLE_GUIDE.md' `
                            -MaximumBytes $arrGuideSpecifications[0].MaximumBytes -RequireRegularFile
                    } else {
                        $arrReadBytes = Read-RepositoryInputData -ErrorAction Stop -Path $strGuidePath `
                            -RepositoryRootPath $strFixtureRoot -RepositoryRelativePath 'STYLE_GUIDE.md' `
                            -DisplayName 'Guide repository fixture' -MaximumBytes $arrGuideSpecifications[0].MaximumBytes `
                            -RequireIndexContentMatch:($strReaderKind -ceq 'staged')
                        ConvertFrom-StrictUtf8Data -ErrorAction Stop -Bytes $arrReadBytes -DisplayName 'Guide repository fixture'
                    }
                    if (-not [string]::Equals($strActual, $strExpected, [StringComparison]::Ordinal) -or
                        [Text.Encoding]::UTF8.GetByteCount($strActual) -ne $intInputBytes) {
                        throw 'A repository guide reader lost complete byte content.'
                    }
                } catch [IO.InvalidDataException] {
                    $strExpectedFailure = if ($strReaderKind -ceq 'revision') {
                        'HEAD:STYLE_GUIDE.md must not exceed 524288 bytes.'
                    } else {
                        'Guide repository fixture must not exceed 524288 bytes.'
                    }
                    if (-not [string]::Equals(
                            $_.Exception.Message, $strExpectedFailure, [StringComparison]::Ordinal)) {
                        throw
                    }
                    $boolRejected = $true
                }
                if ($boolRejected -ne ($intInputBytes -gt 524288)) {
                    throw 'A repository guide reader changed the exact byte boundary.'
                }
            }
        }
        Write-Verbose 'Checking that staged gitlinks survive a local ignore setting.'
        & git -C $strFixtureRoot config --local diff.ignoreSubmodules all
        if ($LASTEXITCODE -ne 0) {
            throw 'The private staged gitlink ignore setting could not be installed.'
        }
        $strGitlinkPath = 'staged-fixture-gitlink'
        $strGitlinkFrom = Resolve-GitCommitRevision -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -Revision 'HEAD^'
        $strGitlinkTo = Resolve-GitCommitRevision -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -Revision 'HEAD'
        foreach ($strGitlinkCommit in @($strGitlinkFrom, $strGitlinkTo)) {
            & git -C $strFixtureRoot update-index --add --cacheinfo "160000,$strGitlinkCommit,$strGitlinkPath"
            if ($LASTEXITCODE -ne 0) {
                throw 'The private staged gitlink could not be indexed.'
            }
            $arrGitlinkPaths = @(Read-GitStagedInputPath -ErrorAction Stop -RepositoryRootPath $strFixtureRoot -MaximumBytes 4096)
            if ($arrGitlinkPaths.Count -ne 1 -or
                -not [string]::Equals($arrGitlinkPaths[0], $strGitlinkPath, [StringComparison]::Ordinal)) {
                throw 'The staged query lost a gitlink under the local ignore setting.'
            }
            if ([string]::Equals($strGitlinkCommit, $strGitlinkFrom, [StringComparison]::Ordinal)) {
                & git -C $strFixtureRoot -c user.name=Fixture -c user.email=fixture@example.invalid `
                    -c core.hooksPath=/dev/null -c commit.gpgsign=false commit --quiet -m staged-gitlink
                if ($LASTEXITCODE -ne 0) {
                    throw 'The added gitlink could not be committed as a baseline.'
                }
            }
        }
    } catch {
        $objPrimaryFixtureFailure = $_
        throw
    } finally {
        Remove-ProtectedAgentTestFixture -Directory $objProtectedFixture -ChildName 'fixture' `
            -PrimaryFailure $objPrimaryFixtureFailure -Confirm:$false -WhatIf:$false
    }
}

function Assert-ApplicationRuntimeSelfTest {
    # .SYNOPSIS
    # Tests application-only runtime selection and bounded live probes.
    #
    # .DESCRIPTION
    # Uses explicit resolver fixtures for unavailable, shadowed, malformed and
    # fallback identities. Live probes retain exact Python and Node execution.
    # Runs the cache check as a protected native child script.
    #
    # .EXAMPLE
    # $arrRuntimeOutput = @(Assert-ApplicationRuntimeSelfTest)
    #
    # # A passing runtime selection and probe test leaves the array empty.
    #
    # .EXAMPLE
    # Assert-ApplicationRuntimeSelfTest -Verbose
    #
    # # Reports the fixture and live runtime checks. An unexpected result throws.
    #
    # .INPUTS
    # None. No pipeline input.
    #
    # .OUTPUTS
    # [void] No output. Throws on a failed fixture.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; there are no parameters.
    # Version: 1.1.20261231.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param()

    Write-Verbose 'Preparing the runtime selection fixtures.'
    $objSavedPythonContext = $hashtableRuntimeContext.PythonCommandContext
    $objSavedNodeContext = $hashtableRuntimeContext.NodeApplicationContext
    $strSavedPythonKey = $hashtableRuntimeContext.PythonResolutionKey
    $strApplicationPath = (Get-Command pwsh -CommandType Application -ErrorAction Stop | Select-Object -First 1).Path
    $strOtherPath = [IO.Path]::Combine([IO.Path]::GetDirectoryName($strApplicationPath), 'other-runtime')
    foreach ($objFixture in @(
            @{ Name = 'launcher'; Windows = $true; Type = 'Application'; Version = $true; Expected = $true }
            @{ Name = 'PATH'; Windows = $false; Type = 'Application'; Version = $true; Expected = $true }
            @{ Name = 'alias'; Windows = $false; Type = 'Alias'; Version = $true; Expected = $false }
            @{ Name = 'function'; Windows = $false; Type = 'Function'; Version = $true; Expected = $false }
            @{ Name = 'wrong version'; Windows = $false; Type = 'Application'; Version = $false; Expected = $false }
        )) {
        $strExpectedName = if ($objFixture.Windows) {
            'py'
        } else {
            'python3.12'
        }
        $scriptblockResolver = {
            param([string] $Name)
            if ([string]::Equals($Name, $strExpectedName, [StringComparison]::Ordinal)) {
                [pscustomobject]@{ CommandType = $objFixture.Type; Path = $strApplicationPath }
            }
        }.GetNewClosure()
        $scriptblockProbe = {
            param([string] $Path, [string[]] $PrefixArgument)
            if (-not [string]::Equals($Path, $strApplicationPath, [StringComparison]::Ordinal)) {
                throw 'Unexpected Python fixture path.'
            }
            if ($objFixture.Windows -and ($PrefixArgument.Count -ne 1 -or -not [string]::Equals(
                        $PrefixArgument[0], '-3.12',
                        [StringComparison]::Ordinal
                    ))) {
                throw 'The Windows launcher prefix was lost.'
            }
            return $objFixture.Version
        }.GetNewClosure()
        $objResolved = Get-Python312CommandContext -WindowsPlatform $objFixture.Windows `
            -CommandResolver $scriptblockResolver -VersionProbe $scriptblockProbe
        if (($null -ne $objResolved) -ne $objFixture.Expected) {
            throw "Python runtime fixture failed: $($objFixture.Name)."
        }
    }
    $scriptblockFallback = {
        param([string] $Name)
        if ([string]::Equals($Name, 'python3.12', [StringComparison]::Ordinal)) {
            [pscustomobject]@{ CommandType = 'Application'; Path = $strOtherPath }
        }
        if ([string]::Equals($Name, 'python', [StringComparison]::Ordinal)) {
            [pscustomobject]@{ CommandType = 'Application'; Path = $strApplicationPath }
        }
    }.GetNewClosure()
    $scriptblockCompatible = {
        param([string] $Path)

        [string]::Equals($Path, $strApplicationPath, [StringComparison]::Ordinal)
    }.GetNewClosure()
    $objFallback = Get-Python312CommandContext -WindowsPlatform $false `
        -CommandResolver $scriptblockFallback -VersionProbe $scriptblockCompatible
    if ($null -eq $objFallback -or -not [string]::Equals(
            $objFallback.Path, $strApplicationPath,
            [StringComparison]::Ordinal
        )) {
        throw 'Python resolution lost its supported fallback.'
    }
    $scriptblockNodeCandidates = {
        param([string] $Name)
        if ([string]::Equals($Name, 'node', [StringComparison]::Ordinal)) {
            [pscustomobject]@{ CommandType = 'Application'; Path = $strOtherPath }
        }
    }.GetNewClosure()
    foreach ($objFixture in @(
            @{ Name = 'wrapper to direct'; Type = 'Application'; Version = '24.18.1'; Output = ''; Expected = $true }
            @{ Name = 'minimum version'; Type = 'Application'; Version = '22.0.0'; Output = ''; Expected = $true }
            @{ Name = 'old version'; Type = 'Application'; Version = '20.0.0'; Output = ''; Expected = $false }
            @{ Name = 'malformed version'; Type = 'Application'; Version = '24.0'; Output = ''; Expected = $false }
            @{ Name = 'reported alias'; Type = 'Alias'; Version = '24.18.1'; Output = ''; Expected = $false }
            @{ Name = 'reported function'; Type = 'Function'; Version = '24.18.1'; Output = ''; Expected = $false }
            @{ Name = 'invalid JSON'; Type = 'Application'; Version = '24.18.1'; Output = '{'; Expected = $false }
            @{ Name = 'duplicate identity'; Type = 'Application'; Version = '24.18.1'; Output = '{"execPath":"node","execPath":"node","nodeVersion":"24.18.1"}'; Expected = $false }
            @{ Name = 'wrong version type'; Type = 'Application'; Version = '24.18.1'; Output = '{"execPath":"node","nodeVersion":24}'; Expected = $false }
            @{ Name = 'oversized JSON'; Type = 'Application'; Version = '24.18.1'; Output = (' ' * 4097); Expected = $false }
            @{ Name = 'relative executable'; Type = 'Application'; Version = '24.18.1'; Output = '{"execPath":"node","nodeVersion":"24.18.1"}'; Expected = $false }
        )) {
        $scriptblockProbe = {
            param([string] $Path)
            if (-not [string]::Equals($Path, $strOtherPath, [StringComparison]::Ordinal)) {
                throw 'Unexpected Node fixture path.'
            }
            if ($objFixture.Output) {
                return $objFixture.Output
            }
            return @{ execPath = $strApplicationPath; nodeVersion = $objFixture.Version } | ConvertTo-Json -Compress
        }.GetNewClosure()
        $scriptblockDirect = {
            param([string] $Path)
            [pscustomobject]@{ CommandType = $objFixture.Type; Path = $Path }
        }.GetNewClosure()
        $objResolved = Get-NodeApplicationContext -CommandResolver $scriptblockNodeCandidates `
            -RuntimeProbe $scriptblockProbe -ApplicationResolver $scriptblockDirect
        if (($null -ne $objResolved) -ne $objFixture.Expected) {
            throw "Node runtime fixture failed: $($objFixture.Name)."
        }
        if ($null -ne $objResolved -and -not [string]::Equals(
                $objResolved.Path, $strApplicationPath,
                [StringComparison]::Ordinal
            )) {
            throw 'Node resolution retained a wrapper instead of its direct executable.'
        }
    }
    if (-not [object]::ReferenceEquals($objSavedPythonContext, $hashtableRuntimeContext.PythonCommandContext) -or
        -not [object]::ReferenceEquals($objSavedNodeContext, $hashtableRuntimeContext.NodeApplicationContext) -or
        -not [string]::Equals(
            $strSavedPythonKey, $hashtableRuntimeContext.PythonResolutionKey,
            [StringComparison]::Ordinal
        )) {
        throw 'Injected runtime fixtures changed the live application cache.'
    }
    Write-Verbose 'Checking the verified Python and Node applications.'
    $objPython = Get-Python312CommandContext
    if ($null -eq $objPython -or -not (Test-Python312Application -Path $objPython.Path -PrefixArgument $objPython.Arguments)) {
        throw 'The actual Python 3.12 application was rejected.'
    }
    if (Test-Python312Application -Path $strApplicationPath) {
        throw 'PowerShell was accepted as Python.'
    }
    $objNode = Get-NodeApplicationContext
    if ($null -eq $objNode -or $null -eq (Invoke-NodeRuntimeProbe -Path $objNode.Path)) {
        throw 'The actual Node application was rejected.'
    }
    if (-not [object]::ReferenceEquals($objPython, (Get-Python312CommandContext)) -or
        -not [object]::ReferenceEquals($objNode, (Get-NodeApplicationContext))) {
        throw 'Live application resolution did not retain its verified cache.'
    }
    $strChildProgram = @'
# .SYNOPSIS
# Checks runtime cache reuse from the parent test runspace.
#
# .DESCRIPTION
# Confirms that verified Python and Node identities remain available in
# script scope. It temporarily substitutes a different Python lookup and
# restores the parent's invocation context before returning.
#
# .PARAMETER RuntimeContext
# The verified runtime state provided by the parent test.
#
# .EXAMPLE
# $arrChildOutput = @(& $strChildPath -RuntimeContext $hashtableRuntimeContext)
#
# # The prepared parent context passes and the output array is empty.
#
# .EXAMPLE
# $hashtableMissingRuntime = @{}
# & $strChildPath -RuntimeContext $hashtableMissingRuntime
#
# # The script throws because the input lacks the verified cached identities.
#
# .INPUTS
# None. No pipeline input.
#
# .OUTPUTS
# None. Missing cache state or a runtime contract failure throws.
#
# .NOTES
# Positional parameters are disabled. Pass the parent context by name.
# Version: 1.0.20261230.0
[CmdletBinding(PositionalBinding = $false)]
[OutputType([void])]
param([Parameter(Mandatory)][hashtable] $RuntimeContext)
Set-StrictMode -Version Latest
$hashtableRuntimeContext = $RuntimeContext
$objExpectedPython = $RuntimeContext.PythonCommandContext
$objExpectedNode = $RuntimeContext.NodeApplicationContext
if (-not [object]::ReferenceEquals($objExpectedPython, (Get-Python312CommandContext)) -or
    -not [object]::ReferenceEquals($objExpectedNode, (Get-NodeApplicationContext))) {
    throw 'The runtime child did not reuse the verified parent cache.'
}
$boolSavedPlatform = $RuntimeContext.WindowsPlatform
$arrSavedNames = $RuntimeContext.PythonPathNames
try {
    $RuntimeContext.WindowsPlatform = $false
    $RuntimeContext.PythonPathNames = @('missing-runtime-scope-python')
    if ($null -ne (Get-Python312CommandContext)) {
        throw 'The runtime child reused a cache for different Python names.'
    }
} finally {
    $RuntimeContext.WindowsPlatform = $boolSavedPlatform
    $RuntimeContext.PythonPathNames = $arrSavedNames
}
if (-not [object]::ReferenceEquals($objExpectedPython, (Get-Python312CommandContext))) {
    throw 'The runtime child failed to restore the parent resolution contract.'
}
'@ + "`n"
    $arrRuntimeScriptBytes = [Text.UTF8Encoding]::new($false, $true).GetBytes($strChildProgram)
    Invoke-ProtectedAgentTestScript -ScriptBytes $arrRuntimeScriptBytes -Role 'RuntimeCache' `
        -Arguments @{ RuntimeContext = $hashtableRuntimeContext; ErrorAction = 'Stop' }
    $strSavedNodeOptions = $env:NODE_OPTIONS
    $strSavedNodePath = $env:NODE_PATH
    try {
        $env:NODE_OPTIONS = '--require=nonexistent-a21-probe-preload'
        $env:NODE_PATH = 'nonexistent-a21-probe-module-path'
        if ($null -eq (Invoke-NodeRuntimeProbe -Path $objNode.Path)) {
            throw 'The Node identity probe inherited preload environment variables.'
        }
    } finally {
        $env:NODE_OPTIONS = $strSavedNodeOptions
        $env:NODE_PATH = $strSavedNodePath
    }
    Write-Verbose 'Checking bounded process failures.'
    foreach ($objProcessFixture in @(
            @{ Name = 'stderr'; Program = '[Console]::Error.Write("noise")'; Bytes = 16; Milliseconds = 10000; Failure = 'returned unexpected error output.' }
            @{ Name = 'oversized stdout'; Program = '[Console]::Write("x" * 100)'; Bytes = 16; Milliseconds = 10000; Failure = 'must not exceed 16 bytes.' }
            @{ Name = 'timeout'; Program = 'Start-Sleep -Seconds 30'; Bytes = 16; Milliseconds = 100; Failure = 'timed out.' }
        )) {
        $objStartInfo = [Diagnostics.ProcessStartInfo]::new($strApplicationPath)
        $objStartInfo.UseShellExecute = $false
        $objStartInfo.CreateNoWindow = $true
        $objStartInfo.RedirectStandardOutput = $true
        $objStartInfo.RedirectStandardError = $true
        foreach ($strArgument in @('-NoProfile', '-NonInteractive', '-Command', $objProcessFixture.Program)) {
            $objStartInfo.ArgumentList.Add($strArgument)
        }
        $objProcess = [Diagnostics.Process]::new()
        $objProcess.StartInfo = $objStartInfo
        $boolRejected = $false
        try {
            $null = Read-BoundedProcessData -ErrorAction Stop -Process $objProcess -MaximumBytes $objProcessFixture.Bytes `
                -TimeoutMilliseconds $objProcessFixture.Milliseconds -DisplayName $objProcessFixture.Name `
                -RejectStandardError
        } catch {
            if (-not $_.Exception.Message.Contains($objProcessFixture.Failure, [StringComparison]::Ordinal)) {
                throw
            }
            $boolRejected = $true
        }
        if (-not $boolRejected) {
            throw "An invalid process probe was accepted: $($objProcessFixture.Name)."
        }
    }
}


Assert-GitGraftPathOutputSelfTest -RepositoryRootPath $RepositoryRootPath
Assert-ParserJsonConversionSelfTest
Assert-MarkdownStringArrayContextSelfTest
Assert-MarkdownParseReuseSelfTest
$hashtableAdmittedSetup = if ($PSBoundParameters.ContainsKey('AgentSetupContent')) {
    $AgentSetupContent
} elseif ($RuntimeContext.ContainsKey('AdmittedSelfTestSetupContent')) {
    $RuntimeContext.AdmittedSelfTestSetupContent
} else {
    if ($null -ne $StagedCandidateEntry) {
        throw 'The staged fixtures require the parent-admitted setup inputs.'
    }
    Read-AgentSetupInputContent -RepositoryRootPath $RepositoryRootPath -Revision ''
}
Assert-AgentSetupSelfTest -RepositoryRootPath $RepositoryRootPath -SetupContent $hashtableAdmittedSetup

Assert-StyleGuideCapacitySelfTest -DocumentSpecs $arrGovernedMetadataDocuments `
    -CandidateContainsRatingScale $CandidateContainsRatingScale
Assert-StagedInputSelfTest
Assert-ApplicationRuntimeSelfTest
Assert-GitRevisionTextSelfTest
Assert-PublishedBaselineCapacitySelfTest -MaximumMetadataUtcDate $MaximumMetadataUtcDate
Assert-DocumentMetadataClassificationSelfTest -MaximumMetadataUtcDate $MaximumMetadataUtcDate
Assert-OptionalMetadataSelfTest -MaximumMetadataUtcDate $MaximumMetadataUtcDate
Assert-DocumentMetadataPlacementSelfTest -RepositoryRootPath $RepositoryRootPath -MaximumMetadataUtcDate $MaximumMetadataUtcDate `
    -SourceCheckoutRevision $Revision
Assert-PublishedMetadataGitFixture -MaximumMetadataUtcDate $MaximumMetadataUtcDate
$strWorkflowPath = '.github/workflows/agent-instructions.yml'
if ($null -eq $hashtableAdmittedSetup -or
    $hashtableAdmittedSetup[$strWorkflowPath] -isnot [string] -or
    [string]::IsNullOrEmpty($hashtableAdmittedSetup[$strWorkflowPath])) {
    throw 'The workflow syntax check requires parent-admitted workflow text.'
}
Assert-AcceptedWorkflowAdmissionFixture -WorkflowContent $hashtableAdmittedSetup[$strWorkflowPath]
$scriptblockCheckAdmission = {
    param([string] $ProtectedRoot, [byte[]] $ValidatorBytes, [byte[]] $SelfTestValidatorBytes,
        [scriptblock] $FileInquiry)
    Assert-ClassificationAdmissionGitFixture -ProtectedRoot $ProtectedRoot -ValidatorBytes $ValidatorBytes `
        -SelfTestValidatorBytes $SelfTestValidatorBytes -FileInquiry $FileInquiry
}
$objIntegrationDirectory = New-ProtectedAgentTestDirectory -Role 'IntegrationFixtures'
$objIntegrationFailure = $null
try {
    Assert-AuthorFinalizationGitFixture -ErrorAction Stop -ProtectedRoot $objIntegrationDirectory.Path `
        -RepositoryRootPath $RepositoryRootPath -SourceCheckoutRevision $Revision -OnAdmittedValidatorScripts $scriptblockCheckAdmission `
        -StagedCandidateEntry $StagedCandidateEntry -StagedValidatorDigest $StagedValidatorDigest
} catch {
    $objIntegrationFailure = $_
    throw
} finally {
    $arrIntegrationCleanupFailures = @(Close-ProtectedAgentTestDirectory -Directory $objIntegrationDirectory)
    if ($arrIntegrationCleanupFailures.Count -gt 0) {
        if ($null -eq $objIntegrationFailure) {
            throw [AggregateException]::new(
                'Could not close the protected integration fixture directory.', [Exception[]]$arrIntegrationCleanupFailures)
        }
        Write-AgentInstructionFailureDetail -Failure $objIntegrationFailure.Exception `
            -Name 'IntegrationFixtureDirectoryCleanupFailures' -Value $arrIntegrationCleanupFailures
    }
}

$intCapacityMaximumBytes = 573440
# Check the byte-array shape for small payloads and both sides of the finite role cap.
foreach ($intBoundaryBytes in @(
        0, 1, $intCapacityMaximumBytes, ($intCapacityMaximumBytes + 1)
    )) {
    $objBoundaryStream = [IO.MemoryStream]::new([byte[]]::new($intBoundaryBytes))
    $boolBoundaryRejected = $false
    try {
        $arrBoundaryBytes = Read-BoundedStreamData -ErrorAction Stop -Stream $objBoundaryStream `
            -MaximumBytes $intCapacityMaximumBytes `
            -DisplayName 'Validator capacity boundary'
        if ($arrBoundaryBytes -isnot [byte[]] -or $arrBoundaryBytes.Length -ne $intBoundaryBytes) {
            throw 'The validator boundary reader did not return one complete byte array.'
        }
    } catch [IO.InvalidDataException] {
        $strExpectedFailure = "Validator capacity boundary must not exceed $intCapacityMaximumBytes bytes."
        if (-not [string]::Equals($_.Exception.Message, $strExpectedFailure, [StringComparison]::Ordinal)) {
            throw
        }
        $boolBoundaryRejected = $true
    } finally {
        $objBoundaryStream.Dispose()
    }
    if ($boolBoundaryRejected -ne
        ($intBoundaryBytes -gt $intCapacityMaximumBytes)) {
        throw 'The validator capacity boundary did not fail closed exactly.'
    }
}
# These input-reader fixtures need no candidate code or parent-scope mutation.
Assert-RepositoryInputMetadataMutationRejected `
    -Name 'missing Git index entry mutation' `
    -GitIndexEntryCount 0 `
    -Failure 'missing Git index entry mutation must have exactly one Git index entry.'

Assert-RepositoryInputMetadataMutationRejected `
    -Name 'Git symlink mode mutation' `
    -GitMode '120000' `
    -Failure 'Git symlink mode mutation must be a stage-0 regular file with Git mode 100644.'

Assert-RepositoryInputMetadataMutationRejected `
    -Name 'nonzero Git stage mutation' `
    -GitStage '2' `
    -Failure 'nonzero Git stage mutation must be a stage-0 regular file with Git mode 100644.'

Assert-RepositoryInputMetadataMutationRejected `
    -Name 'non-file worktree item mutation' `
    -IsFileInfo $false `
    -Failure 'non-file worktree item mutation must be a regular worktree file.'

Assert-RepositoryInputMetadataMutationRejected `
    -Name 'reparse-point mutation' `
    -Attributes ([System.IO.FileAttributes]::Normal -bor [System.IO.FileAttributes]::ReparsePoint) `
    -Failure 'reparse-point mutation must not be a symbolic link or reparse point.'

Assert-RepositoryInputMetadataMutationRejected `
    -Name 'link-type mutation' `
    -LinkType 'SymbolicLink' `
    -Failure 'link-type mutation must not have a link type.'

Assert-RepositoryInputMetadataMutationRejected `
    -Name 'Unix device mutation' `
    -UnixMode 'crw-rw-rw-' `
    -Failure 'Unix device mutation must have a regular Unix file type.'

$objPathSafetyDirectory = New-ProtectedAgentTestDirectory -Role 'IntegrationFixtures'
$strPathSafetyLinkedDirectory = $null
$objPrimaryPathSafetyFailure = $null
try {
    $strPathSafetyRoot = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($objPathSafetyDirectory.Path, 'fixture'))
    $strPathSafetyRepository = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strPathSafetyRoot, 'repository'))
    $strPathSafetyLinkedDirectory = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strPathSafetyRepository, 'linked'))
    $strPathSafetyOutsideDirectory = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strPathSafetyRoot, 'outside'))
    $strPathSafetyInput = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strPathSafetyLinkedDirectory, 'input.md'))
    $strPathSafetyOutsideInput = Resolve-ExactFixtureFileSystemPath -ErrorAction Stop -Path (
        [IO.Path]::Combine($strPathSafetyOutsideDirectory, 'input.md'))
    [void][IO.Directory]::CreateDirectory($strPathSafetyRoot)
    [void][IO.Directory]::CreateDirectory($strPathSafetyLinkedDirectory)
    [void][IO.Directory]::CreateDirectory($strPathSafetyOutsideDirectory)
    Assert-OwnedGitFixtureOutputWriteability -ErrorAction Stop -Path $strPathSafetyInput
    Assert-OwnedGitFixtureOutputWriteability -ErrorAction Stop -Path $strPathSafetyOutsideInput
    [IO.File]::WriteAllText($strPathSafetyInput, 'safe', [Text.UTF8Encoding]::new($false))
    & git -C $strPathSafetyRepository init --quiet --template=
    if ($LASTEXITCODE -ne 0) {
        throw 'Could not initialize the repository-input path fixture.'
    }
    & git -C $strPathSafetyRepository add -- linked/input.md
    if ($LASTEXITCODE -ne 0) {
        throw 'Could not create the repository-input path fixture index.'
    }
    $arrSafeRepositoryInput = Read-RepositoryInputData -ErrorAction Stop `
        -Path $strPathSafetyInput `
        -RepositoryRootPath $strPathSafetyRepository `
        -RepositoryRelativePath 'linked/input.md' `
        -DisplayName 'safe path fixture' `
        -MaximumBytes 64
    if (-not [string]::Equals(
            [Text.Encoding]::UTF8.GetString($arrSafeRepositoryInput), 'safe',
            [StringComparison]::Ordinal
        )) {
        throw 'The safe repository-input path fixture returned unexpected bytes.'
    }

    [IO.File]::Delete($strPathSafetyInput)
    [IO.Directory]::Delete($strPathSafetyLinkedDirectory)
    [IO.File]::WriteAllText($strPathSafetyOutsideInput, ('outside' + [char]10), [Text.UTF8Encoding]::new($false))
    if ([IO.Path]::DirectorySeparatorChar -eq '\') {
        [void](New-Item -ItemType Junction `
                -Path $strPathSafetyLinkedDirectory `
                -Target $strPathSafetyOutsideDirectory -ErrorAction Stop)
    } else {
        [void](New-Item -ItemType SymbolicLink `
                -Path $strPathSafetyLinkedDirectory `
                -Target $strPathSafetyOutsideDirectory -ErrorAction Stop)
    }
    $boolLinkedComponentRejected = $false
    try {
        [void](Read-RepositoryInputData -ErrorAction Stop `
                -Path $strPathSafetyInput `
                -RepositoryRootPath $strPathSafetyRepository `
                -RepositoryRelativePath 'linked/input.md' `
                -DisplayName 'linked path fixture' `
                -MaximumBytes 64)
    } catch {
        $boolLinkedComponentRejected = $_.Exception.Message.Contains(
            'unsafe linked path component: linked.',
            [StringComparison]::Ordinal
        )
    }
    if (-not $boolLinkedComponentRejected) {
        throw 'An intermediate linked repository-input component was accepted.'
    }
} catch {
    $objPrimaryPathSafetyFailure = $_
    throw
} finally {
    $boolPathSafetyLinkCleared = $false
    try {
        if ($null -ne $strPathSafetyLinkedDirectory) {
            $objLinkedFixtureItem = try {
                Get-Item -Force -LiteralPath $strPathSafetyLinkedDirectory -ErrorAction Stop
            } catch [System.Management.Automation.ItemNotFoundException] {
                $null
            }
            if ($null -ne $objLinkedFixtureItem -and
                ($objLinkedFixtureItem.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
                Remove-Item -Force -LiteralPath $strPathSafetyLinkedDirectory -ErrorAction Stop
            }
        }
        $boolPathSafetyLinkCleared = $true
    } catch {
        if ($null -eq $objPrimaryPathSafetyFailure) {
            throw
        }
        Write-AgentInstructionFailureDetail -Failure $objPrimaryPathSafetyFailure.Exception -Name 'FixtureLinkedPathCleanupFailure' `
            -Value $_.Exception
    } finally {
        if ($boolPathSafetyLinkCleared) {
            Remove-ProtectedAgentTestFixture -Directory $objPathSafetyDirectory -ChildName 'fixture' `
                -PrimaryFailure $objPrimaryPathSafetyFailure -Confirm:$false -WhatIf:$false
        } else {
            $arrPathSafetyCleanupFailures = @(Close-ProtectedAgentTestDirectory -Directory $objPathSafetyDirectory)
            if ($arrPathSafetyCleanupFailures.Count -gt 0) {
                if ($null -eq $objPrimaryPathSafetyFailure) {
                    throw [AggregateException]::new('Could not release the protected path safety fixture.', [Exception[]]$arrPathSafetyCleanupFailures)
                }
                Write-AgentInstructionFailureDetail -Failure $objPrimaryPathSafetyFailure.Exception `
                    -Name 'PathSafetyDirectoryCleanupFailures' -Value $arrPathSafetyCleanupFailures
            }
        }
    }
}


function ConvertTo-CreatedPushCommitEvidenceObject {
    # .SYNOPSIS
    # Creates one Actions-shaped created-push commit evidence object.
    #
    # .DESCRIPTION
    # Returns the exact bounded property shape that the created-push evidence
    # parser accepts, with optional timestamp data for focused self-tests.
    #
    # .PARAMETER Id
    # The full Git object ID used for both commit and tree fixture fields.
    #
    # .PARAMETER Distinct
    # Whether the fixture commit is distinct from every retained remote ref.
    #
    # .PARAMETER Timestamp
    # The optional timestamp string included in the inert evidence object.
    #
    # .EXAMPLE
    # ConvertTo-CreatedPushCommitEvidenceObject -Id $strId -Distinct $true
    #
    # # Returns one bounded created-push evidence fixture.
    #
    # .INPUTS
    # None. This helper does not accept pipeline input.
    #
    # .OUTPUTS
    # [System.Management.Automation.PSCustomObject] One evidence fixture object.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API.
    # Parameters, return shape, and positional contract can change without notice.
    # Positional parameters are disabled; internal callers use named arguments.
    # Version: 1.0.20261005.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)][string] $Id,
        [Parameter(Mandatory)][bool] $Distinct,
        [string] $Timestamp = ''
    )

    return [pscustomobject]@{
        id = $Id
        tree_id = $Id
        distinct = $Distinct
        message = ''
        timestamp = $Timestamp
        url = ''
        author = [pscustomobject]@{
            name = ''
            email = ''
            username = $null
        }
        committer = [pscustomobject]@{
            name = ''
            email = ''
            username = $null
        }
    }
}

$strBaseline = @(
    '# Endpoint fixture'
    '**Version:** 1.0.20260830.0'
    '## Metadata'
    '- **Status:** Active'
    '- **Owner:** Repository Maintainers'
    '- **Last Updated:** 2026-08-30'
    '- **Scope:** Extracted final-state regression.'
    '## Content'
    'Published baseline.'
) -join "`n"
$strFinal = @(
    '# Endpoint fixture'
    '**Version:** 1.0.20260831.0'
    '## Metadata'
    '- **Status:** Accepted'
    '- **Owner:** Repository Maintainers'
    '- **Last Updated:** 2026-08-31'
    '- **Scope:** Extracted final-state regression.'
    '## Content'
    'Corrected published final.'
) -join "`n"
if (@(Get-PublishedEndpointMetadataFailure -Name 'fixture.md' `
        -CurrentContent $strFinal -ParentContent $strBaseline `
        -ExpectedUtcDate '2026-08-31' `
        -IsNewDocumentTransition $false).Count -ne 0) {
    throw 'The extracted published-final regression was rejected.'
}

$strHigherTerminalRevision = $strFinal.Replace(
    '**Version:** 1.0.20260831.0',
    '**Version:** 1.0.20260831.3'
)
$arrRevisionFailures = @(Get-PublishedEndpointMetadataFailure `
    -Name 'fixture.md' -CurrentContent $strHigherTerminalRevision `
    -ParentContent $strBaseline -ExpectedUtcDate '2026-08-31' `
    -IsNewDocumentTransition $false)
if (-not (Test-OrdinalStringArrayMembership -Value $arrRevisionFailures -Candidate `
    ('fixture.md Version revision must be exactly 0 when a published-baseline ' +
        'major, minor, or date segment changes.'))) {
    throw 'The extracted higher-order revision reset did not fail closed.'
}

$strMetadataOnlyHigherRevision = $strBaseline.Replace(
    '**Version:** 1.0.20260830.0',
    '**Version:** 1.0.20260902.5'
).Replace(
    '- **Last Updated:** 2026-08-30',
    '- **Last Updated:** 2026-09-02'
)
$arrRevisionFailures = @(Get-PublishedEndpointMetadataFailure `
    -Name 'fixture.md' -CurrentContent $strMetadataOnlyHigherRevision `
    -ParentContent $strBaseline -ExpectedUtcDate '2026-09-02' `
    -IsNewDocumentTransition $false)
if (-not (Test-OrdinalStringArrayMembership -Value $arrRevisionFailures -Candidate `
    ('fixture.md Version revision must be exactly 0 when a published-baseline ' +
        'major, minor, or date segment changes.'))) {
    throw 'The extracted metadata-only higher-order reset did not fail closed.'
}
$strMetadataOnlyHigherReset = $strMetadataOnlyHigherRevision.Replace(
    '**Version:** 1.0.20260902.5',
    '**Version:** 1.0.20260902.0'
)
if (@(Get-PublishedEndpointMetadataFailure `
        -Name 'fixture.md' -CurrentContent $strMetadataOnlyHigherReset `
        -ParentContent $strBaseline -ExpectedUtcDate '2026-09-02' `
        -IsNewDocumentTransition $false).Count -ne 0) {
    throw 'The extracted metadata-only higher-order reset was rejected.'
}

$strMetadataOnlySameTupleIncrement = $strBaseline.Replace(
    '**Version:** 1.0.20260830.0',
    '**Version:** 1.0.20260830.1'
)
if (@(Get-PublishedEndpointMetadataFailure `
        -Name 'fixture.md' -CurrentContent $strMetadataOnlySameTupleIncrement `
        -ParentContent $strBaseline -ExpectedUtcDate '2026-08-30' `
        -IsNewDocumentTransition $false).Count -ne 0) {
    throw 'The extracted metadata-only same-tuple increment was rejected.'
}
$strMetadataOnlySameTupleSkip = $strMetadataOnlySameTupleIncrement.Replace(
    '**Version:** 1.0.20260830.1',
    '**Version:** 1.0.20260830.2'
)
$arrRevisionFailures = @(Get-PublishedEndpointMetadataFailure `
    -Name 'fixture.md' -CurrentContent $strMetadataOnlySameTupleSkip `
    -ParentContent $strBaseline -ExpectedUtcDate '2026-08-30' `
    -IsNewDocumentTransition $false)
if (-not (Test-OrdinalStringArrayMembership -Value $arrRevisionFailures -Candidate `
    ('fixture.md Version revision must be exactly 1 after a published change ' +
        'with an unchanged published-baseline major, minor, and date tuple.'))) {
    throw 'The extracted metadata-only same-tuple skip did not fail closed.'
}

$strSameTupleFinal = $strBaseline.Replace(
    '**Version:** 1.0.20260830.0',
    '**Version:** 1.0.20260830.1'
).Replace('Published baseline.', 'Published final on the same tuple.')
if (@(Get-PublishedEndpointMetadataFailure `
    -Name 'fixture.md' -CurrentContent $strSameTupleFinal `
    -ParentContent $strBaseline -ExpectedUtcDate '2026-08-30' `
    -IsNewDocumentTransition $false).Count -ne 0) {
    throw 'The extracted exact same-tuple revision increment was rejected.'
}
$strSkippedSameTupleRevision = $strSameTupleFinal.Replace(
    '**Version:** 1.0.20260830.1',
    '**Version:** 1.0.20260830.2'
)
$arrRevisionFailures = @(Get-PublishedEndpointMetadataFailure `
    -Name 'fixture.md' -CurrentContent $strSkippedSameTupleRevision `
    -ParentContent $strBaseline -ExpectedUtcDate '2026-08-30' `
    -IsNewDocumentTransition $false)
if (-not (Test-OrdinalStringArrayMembership -Value $arrRevisionFailures -Candidate `
    ('fixture.md Version revision must be exactly 1 after a published change ' +
        'with an unchanged published-baseline major, minor, and date tuple.'))) {
    throw 'The extracted skipped same-tuple revision did not fail closed.'
}

if (@(Get-PublishedEndpointMetadataFailure -Name 'fixture.md' `
        -CurrentContent $strFinal -ParentContent $null -ExpectedUtcDate '' `
        -IsNewDocumentTransition $true `
        -RequireExpectedUtcDateForRenderedChange $false).Count -ne 0) {
    throw 'The extracted baseline-absent revision zero was rejected.'
}
$strNewDocumentNonzeroRevision = $strFinal.Replace(
    '**Version:** 1.0.20260831.0',
    '**Version:** 1.0.20260831.1'
)
$arrRevisionFailures = @(Get-PublishedEndpointMetadataFailure -Name 'fixture.md' `
        -CurrentContent $strNewDocumentNonzeroRevision -ParentContent $null `
        -ExpectedUtcDate '' -IsNewDocumentTransition $true `
        -RequireExpectedUtcDateForRenderedChange $false)
if (-not (Test-OrdinalStringArrayMembership -Value $arrRevisionFailures -Candidate `
    'fixture.md Version revision must be exactly 0 when no published baseline exists.')) {
    throw 'The extracted baseline-absent nonzero revision did not fail closed.'
}

$strSameTupleRollback = $strBaseline.Replace(
    '**Version:** 1.0.20260830.0',
    '**Version:** 1.0.20260830.4'
)
$arrRollbackFailures = @(Get-PublishedEndpointMetadataFailure `
    -Name 'fixture.md' -CurrentContent $strBaseline `
    -ParentContent $strSameTupleRollback -ExpectedUtcDate '2026-08-30' `
    -IsNewDocumentTransition $false)
if (-not (Test-OrdinalStringArrayMembership -Value $arrRollbackFailures -Candidate `
    'fixture.md Version revision must not decrease from 4 to 0.')) {
    throw 'The extracted same-tuple revision rollback did not fail closed.'
}

$strDateRollback = $strFinal.Replace(
    '**Version:** 1.0.20260831.0',
    '**Version:** 2.0.20260829.0'
).Replace('- **Last Updated:** 2026-08-31',
    '- **Last Updated:** 2026-08-29')
if (-not (@(Get-PublishedEndpointMetadataFailure `
        -Name 'fixture.md' -CurrentContent $strDateRollback `
        -ParentContent $strBaseline -ExpectedUtcDate '2026-08-29' `
        -IsNewDocumentTransition $false) -match
        'Version date must not move backward')) {
    throw 'The extracted independent date rollback did not fail closed.'
}

$strTupleRollback = $strFinal.Replace(
    '**Version:** 1.0.20260831.0',
    '**Version:** 0.9.20260831.0'
)
if (-not (@(Get-PublishedEndpointMetadataFailure `
        -Name 'fixture.md' -CurrentContent $strTupleRollback `
        -ParentContent $strBaseline -ExpectedUtcDate '2026-08-31' `
        -IsNewDocumentTransition $false) -match
        'Version major and minor tuple must not move backward')) {
    throw 'The extracted independent major/minor rollback did not fail closed.'
}

$strUnversionedBaseline = @(
    '# Unversioned endpoint fixture'
    '## Metadata'
    '- **Status:** Active'
    '- **Owner:** Repository Maintainers'
    '- **Last Updated:** 2026-08-30'
    '- **Scope:** Extracted unversioned final-state regression.'
    '## Content'
    'Published baseline.'
) -join "`n"
$strUnversionedFinal = $strUnversionedBaseline.Replace(
    '- **Last Updated:** 2026-08-30',
    '- **Last Updated:** 2026-08-31'
).Replace('Published baseline.', 'Published final.')
if (@(Get-PublishedEndpointLastUpdatedFailure -Name 'fixture.md' `
        -CurrentContent $strUnversionedFinal `
        -BaseContent $strUnversionedBaseline `
        -TrustedEventUtcDate '2026-08-31' `
        -RequireCurrentMaximumDateForRenderedChange $false).Count -ne 0) {
    throw 'The extracted unversioned published-final regression was rejected.'
}
$arrStaleFailures = @(Get-PublishedEndpointLastUpdatedFailure `
    -Name 'fixture.md' `
    -CurrentContent ($strUnversionedBaseline + "`nRendered final change.") `
    -BaseContent $strUnversionedBaseline `
    -TrustedEventUtcDate '2026-08-31')
if (-not ($arrStaleFailures -match 'Last Updated must be 2026-08-31')) {
    throw 'The extracted stale unversioned final did not fail closed.'
}

$strSameDayFinal = $strUnversionedBaseline.Replace('Published baseline.', 'Second edit on the same day.')
if (@(Get-PublishedEndpointLastUpdatedFailure -Name 'same-day.md' `
        -CurrentContent $strSameDayFinal -BaseContent $strUnversionedBaseline `
        -TrustedEventUtcDate '' -RequireCurrentMaximumDateForRenderedChange $false).Count -ne 0) {
    throw 'A valid same-day final document was rejected.'
}
if (-not (@(Get-PublishedEndpointLastUpdatedFailure -Name 'backward-date.md' `
        -CurrentContent $strSameDayFinal.Replace('2026-08-30', '2026-08-29') `
        -BaseContent $strUnversionedBaseline -TrustedEventUtcDate '') -match 'must not move backward')) {
    throw 'A backward final date was accepted.'
}
if (-not (@(Get-PublishedEndpointLastUpdatedFailure -Name 'stale-authoring.md' `
        -CurrentContent $strSameDayFinal -BaseContent $strUnversionedBaseline `
        -TrustedEventUtcDate '' -RequireCurrentMaximumDateForRenderedChange $true) -match 'Last Updated must be')) {
    throw 'The local authoring date check was lost.'
}

if (@(Read-GitPublishedEndpointChangedPath `
        -RepositoryRootPath $RepositoryRootPath `
        -BaselineRevision $Revision -FinalRevision $Revision `
        -MaximumBytes $MaximumBytes).Count -ne 0) {
    throw 'Identical endpoint trees reported changed paths.'
}
