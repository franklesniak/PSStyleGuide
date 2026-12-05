#Requires -Version 5.1

# .SYNOPSIS
# Exercises actual generation and focused composition/publication controls.
#
# .DESCRIPTION
# Uses disposable repositories and the current PowerShell executable. Actual
# publication tests are separate from synthetic platform and failure controls.
# Does not change execution policy or claim protection against competing writers.
#
# .PARAMETER ExpectedHost
# Optional hosted-cell identity. LinuxPowerShell7 also requires native ext4.
#
# .EXAMPLE
# ./.github/workflows/Test-StyleGuideGenerator.ps1
#
# # Runs the focused suite on the current supported host.
# # The success message is one line, shown here across two lines:
# # Generator tests passed: <count> assertions; edition=<edition>; version=<version>;
# # executable=<path>; storage=not-required; image=<image OS>/<image version>.
#
# .EXAMPLE
# ./.github/workflows/Test-StyleGuideGenerator.ps1 -ExpectedHost LinuxPowerShell7
#
# # Run from the repository root on Linux PowerShell 7. The repository and
# # temporary storage must both use native ext4. The success message is one
# # line, shown here across two lines:
# # Generator tests passed: <count> assertions; edition=Core; version=<version>;
# # executable=<path>; storage=ext4; image=<image OS>/<image version>.
#
# .INPUTS
# None. Pipeline input is not supported.
#
# .OUTPUTS
# System.String. A final summary; a failed assertion terminates the script.
#
# .NOTES
# All parameters are named. Version: 1.1.20261205.0
[CmdletBinding(PositionalBinding = $false)]
[OutputType([string])]
param (
    [ValidateSet('Current', 'WindowsPowerShell51', 'WindowsPowerShell7', 'LinuxPowerShell7')]
    [string]$ExpectedHost = 'Current'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
if (Test-Path Variable:PSNativeCommandUseErrorActionPreference) {
    $PSNativeCommandUseErrorActionPreference = $false
}
$strPowerShell = [System.Diagnostics.Process]::GetCurrentProcess().MainModule.FileName
$boolWindows = [Environment]::OSVersion.Platform -eq [PlatformID]::Win32NT
if (($ExpectedHost -eq 'WindowsPowerShell51' -and
        (-not $boolWindows -or $PSVersionTable.PSEdition -cne 'Desktop' -or $PSVersionTable.PSVersion.Major -ne 5)) -or
    ($ExpectedHost -eq 'WindowsPowerShell7' -and (-not $boolWindows -or $PSVersionTable.PSVersion.Major -ne 7)) -or
    ($ExpectedHost -eq 'LinuxPowerShell7' -and ($boolWindows -or $PSVersionTable.PSVersion.Major -ne 7))) {
    throw 'generator-test: wrong platform or PowerShell edition'
}
$strGit = (Microsoft.PowerShell.Core\Get-Command -Name git -CommandType Application -All -TotalCount 1 -ErrorAction Stop).Source
$strRepository = Split-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -Parent
$strRepository = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($strRepository)
$strScratchParent = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath([IO.Path]::GetTempPath())
$strScratch = Join-Path -Path $strScratchParent -ChildPath ('styleguide-generator-' + [Guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($strScratch)
$objEncoding = New-Object System.Text.UTF8Encoding($false, $true)
$strGeneratorPath = Join-Path -Path $PSScriptRoot -ChildPath 'Generate-StyleGuideArtifacts.ps1'
$strGenerator = [IO.File]::ReadAllText($strGeneratorPath, $objEncoding)
$strStorage = 'not-required'
if ($ExpectedHost -eq 'LinuxPowerShell7') {
    foreach ($strStoragePath in @($strRepository, $strScratch)) {
        $arrStorage = @(& /usr/bin/findmnt --noheadings --output FSTYPE --target $strStoragePath)
        if ($LASTEXITCODE -ne 0 -or $arrStorage.Count -ne 1 -or $arrStorage[0].Trim() -cne 'ext4') {
            throw 'generator-test: native ext4 is required for source and fixture storage'
        }
    }
    $strStorage = 'ext4'
}
$script:intAssertions = 0


function Assert-GeneratorCondition {
    # .SYNOPSIS
    # Requires a focused test condition.
    #
    # .DESCRIPTION
    # Counts successful assertions and terminates on a failed assertion.
    #
    # .PARAMETER Condition
    # The condition required to be true.
    #
    # .PARAMETER Label
    # Fixed diagnostic describing the violated expectation.
    #
    # .EXAMPLE
    # Assert-GeneratorCondition -Condition $true -Label 'expected condition'
    #
    # # In the generator test fixture, increments the assertion count
    # # and emits no object.
    #
    # .EXAMPLE
    # Assert-GeneratorCondition -Condition $false -Label 'expected condition'
    #
    # # Throws generator-test: expected condition and does not count
    # # the failed assertion.
    #
    # .INPUTS
    # None. Pipeline input is not supported.
    #
    # .OUTPUTS
    # None. Failure terminates.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - Not public API. Parameters, return shape and
    # positional contract may change without notice. All parameters are named.
    #
    # Version: 1.0.20261205.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param ([bool]$Condition, [string]$Label)

    if (-not $Condition) {
        throw ('generator-test: ' + $Label)
    }
    $script:intAssertions++
}


function Invoke-GeneratorFixture {
    # .SYNOPSIS
    # Runs the real fixture generator in a separate process.
    #
    # .DESCRIPTION
    # Keeps native status and streams separate from the parsed JSON object.
    # The deliberate argument-rejection probe returns the raw streams.
    #
    # .PARAMETER Root
    # Absolute fixture repository directory.
    #
    # .PARAMETER ExplainCompositionFailure
    # Enable the fixture generator composition diagnostic.
    #
    # .PARAMETER UnexpectedNamedArgument
    # Pass one fixed unrecognized named argument to test parameter binding.
    #
    # .EXAMPLE
    # $objRun = Invoke-GeneratorFixture -Root $strFixture
    #
    # # In the generator test, strFixture names a disposable repository.
    # # For valid generator output, objRun holds the native ExitCode, parsed
    # # Result, and separate StandardOutput and StandardError strings.
    #
    # .EXAMPLE
    # $objProbe = Invoke-GeneratorFixture -Root $strFixture -UnexpectedNamedArgument
    #
    # # The fixture passes the fixed unsupported argument to the generator.
    # # objProbe preserves the native status and both raw streams. Result is null.
    #
    # .INPUTS
    # None. Pipeline input is not supported.
    #
    # .OUTPUTS
    # System.Management.Automation.PSCustomObject. Native exit and raw streams.
    # Ordinary calls include the parsed result and terminate on invalid output.
    # The argument-rejection probe has a null Result.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - Not public API. Parameters, return shape and
    # positional contract may change without notice. All parameters are named.
    #
    # Version: 1.1.20261205.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([pscustomobject])]
    param ([string]$Root, [switch]$ExplainCompositionFailure, [switch]$UnexpectedNamedArgument)

    $objStart = [System.Diagnostics.ProcessStartInfo]::new()
    $objStart.FileName = $strPowerShell
    $objStart.WorkingDirectory = $Root
    $objStart.Arguments = '-NoLogo -NoProfile -NonInteractive -File ./.github/workflows/Generate-StyleGuideArtifacts.ps1'
    if ($ExplainCompositionFailure) {
        $objStart.Arguments += ' -ExplainCompositionFailure'
    }
    if ($UnexpectedNamedArgument) {
        $objStart.Arguments += ' -FullGuideUnexpectedFixtureArgument'
    }
    $objStart.UseShellExecute = $false
    $objStart.RedirectStandardOutput = $true
    $objStart.RedirectStandardError = $true
    $objStart.CreateNoWindow = $true

    $objProcess = [System.Diagnostics.Process]::Start($objStart)
    try {
        # Read both streams concurrently, including on Windows PowerShell 5.1.
        $objOutput = $objProcess.StandardOutput.ReadToEndAsync()
        $objError = $objProcess.StandardError.ReadToEndAsync()
        $objProcess.WaitForExit()
        $intExit = $objProcess.ExitCode
        $strOutput = $objOutput.GetAwaiter().GetResult()
        $strError = $objError.GetAwaiter().GetResult()
    } finally {
        $objProcess.Dispose()
    }
    $objResult = $null
    if (-not $UnexpectedNamedArgument) {
        $arrOutput = @($strOutput.TrimEnd([char[]]@([char]10, [char]13)) -split '\r\n|\n|\r')
        Assert-GeneratorCondition -Condition ($arrOutput.Count -eq 1) -Label 'result cardinality'
        $objResult = $arrOutput[0] | ConvertFrom-Json -ErrorAction Stop
        Assert-GeneratorCondition -Condition ($objResult -is [pscustomobject] -and
            $objResult.Schema -ceq 'StyleGuide.GeneratorResult.v2' -and $objResult.Artifacts.Count -eq 4) -Label 'result schema'
    }
    [pscustomobject]@{ ExitCode = $intExit; Result = $objResult; StandardOutput = $strOutput; StandardError = $strError }
}


function Assert-GeneratorByteSequence {
    # .SYNOPSIS
    # Compares all four fixture outputs with independent golden bytes.
    #
    # .DESCRIPTION
    # Byte comparison includes encoding, newline and complete payload identity.
    #
    # .PARAMETER Root
    # Absolute fixture repository directory.
    #
    # .PARAMETER Golden
    # Independently captured path-to-byte map.
    #
    # .EXAMPLE
    # Assert-GeneratorByteSequence -Root $strFixture -Golden $hashtableGolden
    #
    # # In the generator test, strFixture is disposable and hashtableGolden
    # # contains the four independently captured artifact byte arrays.
    # # When they match the fixture output, emits no object.
    #
    # .EXAMPLE
    # Assert-GeneratorByteSequence -Root $strFixture -Golden @{}
    #
    # # Throws generator-test: golden cardinality before reading artifacts.
    # # The golden map must contain four entries.
    #
    # .INPUTS
    # None. Pipeline input is not supported.
    #
    # .OUTPUTS
    # None. A mismatch terminates.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - Not public API. Parameters, return shape and
    # positional contract may change without notice. All parameters are named.
    #
    # Version: 1.0.20261205.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param ([string]$Root, [hashtable]$Golden)

    Assert-GeneratorCondition -Condition ($Golden.Count -eq 4) -Label 'golden cardinality'
    foreach ($strName in $Golden.Keys) {
        $arrBytes = [IO.File]::ReadAllBytes((Join-Path -Path $Root -ChildPath $strName))
        Assert-GeneratorCondition -Condition ([Convert]::ToBase64String($arrBytes) -ceq
            [Convert]::ToBase64String($Golden[$strName])) -Label ('golden ' + $strName)
    }
}


function Test-FullGuideRoleFixture {
    # .SYNOPSIS
    # Checks a static classification vector or precise source refusal.
    #
    # .DESCRIPTION
    # Passes the supplied rows to the source classifier and compares their roles
    # or the refusal ID with the expected result.
    #
    # .PARAMETER Fixture
    # Rows and independently specified roles or refusal data.
    #
    # .EXAMPLE
    # $hashtableVector = @{ Name = 'heading'; Rows = @('## Topic'); Context = 'Guide'; Roles = 'H2' }
    # Test-FullGuideRoleFixture -Fixture $hashtableVector
    #
    # # Passes silently when the source line has the H2 role.
    #
    # .EXAMPLE
    # $hashtableVector = @{
    #     Name = 'closing hashes'
    #     Rows = @('## Topic ##')
    #     Context = 'Guide'
    #     Fault = 'heading-format'
    # }
    # Test-FullGuideRoleFixture -Fixture $hashtableVector
    #
    # # Passes silently when the classifier refuses the closing hashes with heading-format.
    #
    # .INPUTS
    # None. Pipeline input is not supported.
    #
    # .OUTPUTS
    # None. A difference terminates the suite.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API
    # surface. Parameters, return shape, and positional contract may change
    # without notice. All parameters are named.
    #
    # Version: 1.1.20261130.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param ([hashtable]$Fixture)

    $arrRows = @(Get-FullGuideSourceRow -Content ($Fixture.Rows -join "`n") -Path 'STYLE_GUIDE.md')
    try {
        $arrObserved = @(Get-FullGuideLineRole -Rows $arrRows -Context $Fixture.Context)
    } catch {
        if (-not $Fixture.ContainsKey('Fault')) {
            throw
        }
        Assert-GeneratorCondition -Condition ($_.Exception.Data['CompositionId'] -ceq $Fixture.Fault) -Label $Fixture.Name
        if ($Fixture.ContainsKey('Closers')) {
            Assert-GeneratorCondition -Condition ($_.Exception.Data['CompositionAt'].Line -eq $Fixture.Closers[0] -and
                $_.Exception.Data['CompositionRelated'].Line -eq $Fixture.Closers[1]) -Label 'fence closer and opener lines'
        }
        return
    }
    Assert-GeneratorCondition -Condition ($Fixture.ContainsKey('Roles') -and
        ($arrObserved -join ' ') -ceq $Fixture.Roles) -Label $Fixture.Name
}


function Assert-FullGuideRefusal {
    # .SYNOPSIS
    # Requires a specific composition refusal before publication.
    #
    # .DESCRIPTION
    # Calls the in-memory Full guide composer and checks the diagnostic ID.
    # Successful composition or a different ID fails the assertion.
    #
    # .PARAMETER Guide
    # Synthetic normative source.
    #
    # .PARAMETER Rationale
    # Synthetic rationale source.
    #
    # .PARAMETER Id
    # Required diagnostic ID.
    #
    # .EXAMPLE
    # $hashtableInput = @{ Guide = '## Topic'; Rationale = '## Summary'; Id = 'missing-declaration' }
    # Assert-FullGuideRefusal @hashtableInput
    #
    # # Passes silently when the rationale is missing both declarations and triggers missing-declaration.
    #
    # .EXAMPLE
    # $hashtableInput = @{ Guide = '## Topic'; Rationale = '## Summary'; Id = 'missing-boundary' }
    # Assert-FullGuideRefusal @hashtableInput
    #
    # # Fails the assertion because the composer reports missing-declaration.
    #
    # .INPUTS
    # None. Pipeline input is not supported.
    #
    # .OUTPUTS
    # None. An unrelated failure does not satisfy the expectation.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API
    # surface. Parameters, return shape, and positional contract may change
    # without notice. All parameters are named.
    #
    # Version: 1.1.20261130.0
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param ([string]$Guide, [string]$Rationale, [string]$Id)

    $strObserved = ''
    try {
        $null = New-FullPayload -GuideContent $Guide -RationaleContent $Rationale
    } catch {
        $strObserved = $_.Exception.Data['CompositionId']
    }
    Assert-GeneratorCondition -Condition ($strObserved -ceq $Id) -Label ('expected composition refusal ' + $Id)
}


$boolPrimaryFailure = $false
try {
    # Load only the actual function declarations and fixed initialization. Never
    # dot-source the entry point, which would publish into the source checkout.
    $arrTokens = $null
    $arrErrors = $null
    $objSyntax = [System.Management.Automation.Language.Parser]::ParseInput($strGenerator, [ref]$arrTokens, [ref]$arrErrors)
    Assert-GeneratorCondition -Condition ($arrErrors.Count -eq 0) -Label 'generator parser'
    $arrFunctions = @($objSyntax.FindAll({ param($objNode)
                $objNode -is [System.Management.Automation.Language.FunctionDefinitionAst]
            }, $false))
    Assert-GeneratorCondition -Condition ($arrFunctions.Count -gt 0) -Label 'actual function extraction'
    . ([scriptblock]::Create($strGenerator.Substring(0, $arrFunctions[0].Extent.StartOffset)))
    foreach ($objFunction in $arrFunctions) {
        . ([scriptblock]::Create($objFunction.Extent.Text))
    }
    $strFixture = Join-Path -Path $strScratch -ChildPath 'actual'
    $strScripts = Join-Path -Path $strFixture -ChildPath '.github/workflows'
    [void][IO.Directory]::CreateDirectory($strScripts)
    [IO.File]::WriteAllText((Join-Path -Path $strScripts -ChildPath 'Generate-StyleGuideArtifacts.ps1'), $strGenerator, $objEncoding)
    $hashtableGolden = @{}
    $arrOutputNames = @('copilot-instructions.md', $script:hashtableLanguage.ScopedPath, 'STYLE_GUIDE_CHAT.md', 'STYLE_GUIDE_FULL.md')
    foreach ($strName in @('STYLE_GUIDE.md', 'STYLE_GUIDE_RATIONALE.md') + $arrOutputNames) {
        $arrBytes = [IO.File]::ReadAllBytes((Join-Path -Path $strRepository -ChildPath $strName))
        [IO.File]::WriteAllBytes((Join-Path -Path $strFixture -ChildPath $strName), $arrBytes)
        if ($arrOutputNames -ccontains $strName) {
            $hashtableGolden[$strName] = $arrBytes
        }
    }
    & $strGit -c core.hooksPath= -c core.autocrlf=false init --quiet $strFixture
    Assert-GeneratorCondition -Condition ($LASTEXITCODE -eq 0) -Label 'fixture init'
    & $strGit -C $strFixture -c core.autocrlf=false add --all
    Assert-GeneratorCondition -Condition ($LASTEXITCODE -eq 0) -Label 'fixture tracking'
    $objRun = Invoke-GeneratorFixture -Root $strFixture
    Assert-GeneratorCondition -Condition ($objRun.ExitCode -eq 0 -and $objRun.Result.Overall -ceq 'NoChange') -Label 'real no-change'
    Assert-GeneratorByteSequence -Root $strFixture -Golden $hashtableGolden
    $strCopilot = Join-Path -Path $strFixture -ChildPath 'copilot-instructions.md'
    foreach ($strMethod in @('File.Replace', 'File.Move')) {
        if ($strMethod -eq 'File.Replace') {
            [IO.File]::WriteAllText($strCopilot, "stale`n", $objEncoding)
        } else {
            [IO.File]::Delete($strCopilot)
        }
        $objRun = Invoke-GeneratorFixture -Root $strFixture
        Assert-GeneratorCondition -Condition ($objRun.ExitCode -eq 0 -and $objRun.Result.Overall -ceq 'Success') -Label 'real publication'
        $objArtifact = $objRun.Result.Artifacts[0]
        Assert-GeneratorCondition -Condition ($objArtifact.PublicationMethod -ceq $strMethod -and
            $objArtifact.CandidateOrdinaryIdentity -ceq $objArtifact.FinalOrdinaryIdentity -and
            $objArtifact.CandidateSha256 -ceq $objArtifact.FinalSha256) -Label 'candidate-final identity'
        Assert-GeneratorByteSequence -Root $strFixture -Golden $hashtableGolden
    }
    $objRun = Invoke-GeneratorFixture -Root $strFixture
    Assert-GeneratorCondition -Condition ($objRun.ExitCode -eq 0 -and $objRun.Result.Overall -ceq 'NoChange') -Label 'real determinism'
    Assert-GeneratorByteSequence -Root $strFixture -Golden $hashtableGolden

    $objRun = Invoke-GeneratorFixture -Root $strFixture -UnexpectedNamedArgument
    Assert-GeneratorCondition -Condition ($objRun.ExitCode -eq 1 -and $objRun.StandardOutput -ceq '') -Label 'unexpected argument refuses before result'
    Assert-GeneratorByteSequence -Root $strFixture -Golden $hashtableGolden

    $strZone = '<!-- full-guide-v1 appendices-start -->'
    $strDeclaration = '<!-- full-guide-v1 summary-before=Version Requirements -->'
    $strGuideBoundary = '## Version Requirements'
    $strBoundaryNavigation = '- [Version Requirements](#version-requirements)'
    $strSummaryTitle = 'Executive Summary: Fixture'
    $strSummaryHeading = '## ' + $strSummaryTitle
    $strSummaryToc = '- [Executive Summary: Fixture](#executive-summary-fixture)'
    $strLegacy = '<!-- RATIONALE: IDENTITY -->'
    $strRationaleStart = @($strSummaryHeading, $strDeclaration, '', 'summary body') -join "`n"
    $strRationale = @($strRationaleStart, '## Group Rationale', '### IDENTITY', 'leaf body', '### Extra', 'extra body',
        $strZone, '## Recovery', 'recover [guide](STYLE_GUIDE.md)', '## Appendix', 'appendix body') -join "`n"
    $strGuide = @('# Guide', $strBoundaryNavigation, '', '---', '', $strGuideBoundary, $strLegacy,
        '<!-- rationale-toc: - [Extra](#extra) -->', '<!-- rationale-anchor: extra -->') -join "`n"
    $strFull = New-FullPayload -GuideContent $strGuide -RationaleContent $strRationale
    Assert-GeneratorCondition -Condition ($strFull.Contains($strSummaryToc + "`n" + $strBoundaryNavigation) -and
        $strFull.IndexOf($strSummaryHeading) -lt $strFull.IndexOf($strGuideBoundary) -and
        $strFull.IndexOf('## Recovery') -lt $strFull.IndexOf('## Appendix') -and
        $strFull.Contains("### Extra`n`nextra body") -and $strFull.Contains("## Version Requirements`nleaf body") -and
        -not $strFull.Contains('STYLE_GUIDE.md') -and -not $strFull.Contains('full-guide-v1')) -Label 'summary and appendix placement'

    $strCaseVariantBoundary = '## version requirements'
    $strCaseVariantNavigation = '- [VERSION REQUIREMENTS](#version-requirements)'
    $strCaseVariantGuide = $strGuide.Replace($strGuideBoundary, $strCaseVariantBoundary)
    $strCaseVariantGuide = $strCaseVariantGuide.Replace($strBoundaryNavigation, $strCaseVariantNavigation)
    $strCaseVariantFull = New-FullPayload -GuideContent $strCaseVariantGuide -RationaleContent $strRationale
    $intSummaryPosition = $strCaseVariantFull.IndexOf($strSummaryHeading, [StringComparison]::Ordinal)
    $intBoundaryPosition = $strCaseVariantFull.IndexOf($strCaseVariantBoundary, [StringComparison]::Ordinal)
    Assert-GeneratorCondition -Condition ($intSummaryPosition -ge 0 -and $intSummaryPosition -lt $intBoundaryPosition -and
        [regex]::Matches($strCaseVariantFull, [regex]::Escape($strSummaryHeading)).Count -eq 1) -Label 'case-variant summary boundary'
    Assert-GeneratorCondition -Condition ($strCaseVariantFull.Contains($strSummaryToc + "`n" + $strCaseVariantNavigation) -and
        [regex]::Matches($strCaseVariantFull, [regex]::Escape($strSummaryToc)).Count -eq 1) -Label 'case-variant summary navigation'

    $arrSummaryCases = @(
        @{ Prefix = "$strSummaryTitle is discussed here."; TocCount = 0; BodyCount = 1 },
        @{ Prefix = $strSummaryHeading; TocCount = 0; BodyCount = 0 },
        @{ Prefix = '<!-- rationale-toc: ' + $strSummaryToc + ' -->'; TocCount = 1; BodyCount = 1 },
        @{ Prefix = '<!-- rationale-anchor: executive-summary-fixture -->'; TocCount = 0; BodyCount = 1 },
        @{ Prefix = "# Guide`n" + ("`n---`n" * 100); TocCount = 1; BodyCount = 1 }
    )
    foreach ($hashtableCase in $arrSummaryCases) {
        $strRepeatedNavigation = $hashtableCase.Prefix + "`n" + (($strBoundaryNavigation + "`n") * 100) + $strGuideBoundary
        $strFull = New-FullPayload -GuideContent $strRepeatedNavigation -RationaleContent $strRationale
        Assert-GeneratorCondition -Condition (
            [regex]::Matches($strFull, [regex]::Escape($strSummaryToc)).Count -eq $hashtableCase.TocCount -and
            [regex]::Matches($strFull, '(?m)^' + [regex]::Escape($strSummaryHeading) + '$').Count -eq 1 -and
            [regex]::Matches($strFull, 'summary body').Count -eq $hashtableCase.BodyCount
        ) -Label 'summary presence across repeated navigation rows'
    }

    $strLate = @($strBoundaryNavigation, $strGuideBoundary, '<!-- rationale-anchor: EXECUTIVE-SUMMARY-FIXTURE -->') -join "`n"
    $strFull = New-FullPayload -GuideContent $strLate -RationaleContent $strRationale
    Assert-GeneratorCondition -Condition ($strFull.IndexOf($strSummaryHeading) -gt $strFull.IndexOf($strGuideBoundary) -and
        [regex]::Matches($strFull, 'summary body').Count -eq 1 -and $strFull.Contains($strSummaryToc)) -Label 'explicit late summary'
    $strBodyOnly = $strLate.Replace('rationale-anchor', 'rationale')
    $strFull = New-FullPayload -GuideContent $strBodyOnly -RationaleContent $strRationale
    Assert-GeneratorCondition -Condition ($strFull.Contains("## Version Requirements`nsummary body") -and
        -not $strFull.Contains($strSummaryHeading) -and -not $strFull.Contains($strSummaryToc)) -Label 'explicit body-only summary'

    $objPreviousCulture = [Threading.Thread]::CurrentThread.CurrentCulture
    try {
        [Threading.Thread]::CurrentThread.CurrentCulture = [Globalization.CultureInfo]::GetCultureInfo('tr-TR')
        $strExplicit = @($strGuideBoundary, '### Identity', $strLegacy, $strLegacy) -join "`n"
        $strFull = New-FullPayload -GuideContent $strExplicit -RationaleContent $strRationale
        Assert-GeneratorCondition -Condition ($strFull.Contains("### Identity`nleaf body`nleaf body") -and
            [regex]::Matches($strFull, 'leaf body').Count -eq 2) -Label 'ordinal explicit precedence with repeated markers'
        $strInference = @($strGuideBoundary, '### IDENTITY') -join "`n"
        $strFull = New-FullPayload -GuideContent $strInference -RationaleContent $strRationale
        Assert-GeneratorCondition -Condition ($strFull.Contains("### IDENTITY`n`nleaf body")) -Label 'culture-invariant inferred key'
    } finally {
        [Threading.Thread]::CurrentThread.CurrentCulture = $objPreviousCulture
    }

    $strWithAppendixLeaf = $strRationale + "`n### Owned Detail`nappended leaf"
    $strFull = New-FullPayload -GuideContent ($strGuideBoundary + "`n### Owned Detail") -RationaleContent $strWithAppendixLeaf
    Assert-GeneratorCondition -Condition ([regex]::Matches($strFull, 'appended leaf').Count -eq 2) -Label 'appendix descendant also eligible for inference'
    $strBeforeZone = $strRationale.Replace($strZone, "## Internal Example`ninternal body`n$strZone")
    $strFull = New-FullPayload -GuideContent $strGuideBoundary -RationaleContent $strBeforeZone
    Assert-GeneratorCondition -Condition (-not $strFull.Contains('internal body') -and $strFull.Contains('appendix body')) -Label 'appendix zone governs publication'
    $strInert = $strRationale.Replace($strZone, "## Appendix`nprivate duplicate`n$strZone")
    $strFull = New-FullPayload -GuideContent $strGuideBoundary -RationaleContent $strInert
    Assert-GeneratorCondition -Condition ($strFull.Contains('appendix body') -and -not $strFull.Contains('private duplicate')) -Label 'appendix occurrence determines body'

    $strUnicodeTitle = [string][char]0x96EA
    $strNoKeyBoundary = $strDeclaration.Replace('Version Requirements', $strUnicodeTitle)
    $strFull = New-FullPayload -GuideContent ("## " + $strUnicodeTitle) -RationaleContent ($strRationale.Replace($strDeclaration, $strNoKeyBoundary))
    Assert-GeneratorCondition -Condition ($strFull.Contains('summary body')) -Label 'literal boundary with no key'
    $strCollisionLeaves = $strRationale.Replace($strZone, "### IDENTITY $strUnicodeTitle`nlater body`n$strZone")
    $strFull = New-FullPayload -GuideContent $strGuide -RationaleContent $strCollisionLeaves
    Assert-GeneratorCondition -Condition ($strFull.Contains('later body') -and -not $strFull.Contains('leaf body')) -Label 'last occurrence of a leaf key'

    Assert-FullGuideRefusal -Guide (($strGuideBoundary + "`n") * 100) -Rationale $strRationale -Id 'duplicate-boundary'
    Assert-FullGuideRefusal -Guide $strBoundaryNavigation -Rationale $strRationale -Id 'missing-boundary'
    Assert-FullGuideRefusal -Guide ($strGuideBoundary + ' Additional') -Rationale $strRationale -Id 'missing-boundary'
    Assert-FullGuideRefusal -Guide $strGuideBoundary -Rationale ($strRationale.Replace($strZone, '')) -Id 'missing-declaration'
    Assert-FullGuideRefusal -Guide $strGuideBoundary -Rationale ($strRationale.Replace($strDeclaration, '')) -Id 'missing-declaration'
    Assert-FullGuideRefusal -Guide $strGuideBoundary -Rationale ($strRationale.Replace($strDeclaration, $strDeclaration.ToUpperInvariant())) -Id 'malformed-declaration'
    Assert-FullGuideRefusal -Guide $strGuideBoundary -Rationale ($strRationale.Replace($strDeclaration, ("`n" + $strDeclaration))) -Id 'summary-declaration'
    $strDuplicateSummary = $strRationale.Replace($strZone, "## Second Summary`n$strDeclaration`nsecond summary body`n$strZone")
    Assert-FullGuideRefusal -Guide $strGuideBoundary -Rationale $strDuplicateSummary -Id 'summary-declaration'
    $strPostZoneSummary = @($strZone, $strSummaryHeading, $strDeclaration, 'summary body') -join "`n"
    Assert-FullGuideRefusal -Guide $strGuideBoundary -Rationale $strPostZoneSummary -Id 'summary-declaration'
    Assert-FullGuideRefusal -Guide $strGuideBoundary -Rationale ($strRationale + "`n" + $strZone) -Id 'duplicate-zone'
    $intInsideCommand = $strZone.IndexOf('appendices-start', [StringComparison]::Ordinal) + 1
    $strInvisibleCharacter = [string][char]0x200D
    $strLookalikeZone = $strZone.Insert($intInsideCommand, $strInvisibleCharacter)
    Assert-FullGuideRefusal -Guide $strGuideBoundary -Rationale ($strRationale.Replace($strZone, $strLookalikeZone)) -Id 'malformed-declaration'
    Assert-FullGuideRefusal -Guide $strGuideBoundary -Rationale ($strRationale.Replace($strZone, "$strZone`nordinary text")) -Id 'zone-location'
    Assert-FullGuideRefusal -Guide $strGuideBoundary -Rationale ($strRationale.Replace('summary body', '')) -Id 'empty-summary'
    Assert-FullGuideRefusal -Guide $strGuideBoundary -Rationale ($strRationale.Replace('### IDENTITY', '### ' + $strSummaryTitle)) -Id 'ambiguous-summary-key'
    $strDuplicateSummaryHeading = $strRationale.Replace($strZone, "$strSummaryHeading`nduplicate summary body`n$strZone")
    Assert-FullGuideRefusal -Guide $strGuideBoundary -Rationale $strDuplicateSummaryHeading -Id 'ambiguous-summary-key'
    Assert-FullGuideRefusal -Guide $strGuideBoundary -Rationale ($strRationale.Replace('### IDENTITY', '### ' + $strUnicodeTitle)) -Id 'empty-leaf-key'
    Assert-FullGuideRefusal -Guide ($strGuideBoundary + "`n<!-- RATIONALE: absent -->") -Rationale $strRationale -Id 'missing-rationale-anchor'
    Assert-FullGuideRefusal -Guide ($strGuideBoundary + "`n<!-- rationale: -->") -Rationale $strRationale -Id 'malformed-marker'
    Assert-FullGuideRefusal -Guide ($strGuideBoundary + "`n<!-- rationale-toc: ~~~ -->") -Rationale $strRationale -Id 'unclosed-fence'
    Assert-FullGuideRefusal -Guide ($strGuideBoundary + "`n## APPENDIX") -Rationale $strRationale -Id 'appendix-collision'
    Assert-FullGuideRefusal -Guide $strGuideBoundary -Rationale ($strRationale + "`n## recovery`nsecond body") -Id 'appendix-collision'

    $strClosingGuide = @('~~~text', '## hidden', ' ~~~', $strGuideBoundary, '~~~') -join "`n"
    Assert-FullGuideRefusal -Guide $strClosingGuide -Rationale $strRationale -Id 'fence-close-prefix'
    $strGuideWithFence = @('~~~text', '## hidden', $strZone, $strLegacy, '~~~', $strGuideBoundary, '### IDENTITY') -join "`n"
    $strFull = New-FullPayload -GuideContent $strGuideWithFence -RationaleContent $strRationale
    Assert-GeneratorCondition -Condition ($strFull.Contains($strZone) -and $strFull.Contains($strLegacy) -and
        $strFull.Contains("### IDENTITY`n`nleaf body")) -Label 'fenced commands are literal and cursor recovers'

    $arrRoleFixtures = @(
        @{ Name = 'backtick in fence info'; Rows = @('```lang`'); Context = 'Guide'; Fault = 'fence-info' },
        @{ Name = 'unclosed comment'; Rows = @('<!-- ordinary'); Context = 'Guide'; Fault = 'unclosed-comment' },
        @{ Name = 'single-line comment tail'; Rows = @('<!-- ordinary --> trailing'); Context = 'Guide'; Fault = 'comment-tail' },
        @{ Name = 'multiline comment tail'; Rows = @('<!-- ordinary', '--> trailing'); Context = 'Guide'; Fault = 'comment-tail' },
        @{ Name = 'active declaration in guide'; Rows = @($strZone); Context = 'Guide'; Fault = 'reserved-guide' },
        @{ Name = 'quoted heading'; Rows = @('> ## Title'); Context = 'Guide'; Fault = 'container-heading' },
        @{ Name = 'list marker'; Rows = @('  ' + $strLegacy); Context = 'Guide'; Fault = 'container-comment' },
        @{ Name = 'opaque multiline comment'; Rows = @('<!--', '', '### Example', '-->', '## Real'); Context = 'Guide'; Roles = 'Comment Comment Comment Comment H2' },
        @{ Name = 'multiline reserved token'; Rows = @('<!--', ' full-guide-v1', '-->'); Context = 'Rationale'; Fault = 'multiline-command' },
        @{ Name = 'nested command'; Rows = @('<!-- ordinary', $strLegacy, '-->'); Context = 'Rationale'; Fault = 'nested-command' },
        @{ Name = 'active declarations'; Rows = @($strSummaryHeading, $strDeclaration, 'body'); Context = 'Rationale'; Roles = 'H2 Declaration Plain' },
        @{ Name = 'legacy rationale comment'; Rows = @($strLegacy, '## Real'); Context = 'Rationale'; Roles = 'Comment H2' },
        @{ Name = 'closing hashes'; Rows = @('## Title ##'); Context = 'Guide'; Fault = 'heading-format' },
        @{ Name = 'unsupported fence prefix'; Rows = @('>~~~'); Context = 'Guide'; Fault = 'unsupported-fence-prefix' },
        @{ Name = 'fence prefix dedent'; Rows = @('> ~~~', '', '> ~~~'); Context = 'Guide'; Fault = 'fence-dedent' },
        @{ Name = 'compact quoted blank'; Rows = @('> ~~~', '>', '> ~~~', '## Real'); Context = 'Fragment'; Roles = 'Fence Literal Fence H2' },
        @{ Name = 'shorter and other-character closers'; Rows = @('~~~~', ' ~~~', ' ````', '~~~~', '## Real'); Context = 'Guide'; Roles = 'Fence Literal Literal Fence H2' },
        @{ Name = 'raw declaration'; Rows = @('<!lowercase value>'); Context = 'Guide'; Fault = 'raw-html' },
        @{ Name = 'unfenced tag-like example'; Rows = @('<Verb>-<Noun>'); Context = 'Guide'; Fault = 'raw-html' },
        @{ Name = 'raw closing tag'; Rows = @('</tag>'); Context = 'Guide'; Fault = 'raw-html' },
        @{ Name = 'autolink'; Rows = @('<https://example.test>'); Context = 'Guide'; Roles = 'Plain' }
    )
    foreach ($hashtableRoleFixture in $arrRoleFixtures) {
        Test-FullGuideRoleFixture -Fixture $hashtableRoleFixture
    }

    $arrOpeningPrefixes = @('', '  ', '> ', '> > ', '>   ')
    $arrClosingPrefixes = @('', ' ', '  ', '   ', '    ', "`t", '> ', '>  ', '> > ', '> >  ', '>   ', ' > ')
    foreach ($strContext in @('Guide', 'Rationale', 'Fragment')) {
        foreach ($strOpen in $arrOpeningPrefixes) {
            foreach ($strClose in $arrClosingPrefixes) {
                foreach ($strCharacter in @('~', '`')) {
                    foreach ($intWidth in @(3, 5)) {
                        foreach ($intIncrease in @(0, 1)) {
                            $strFenceRun = $strCharacter * $intWidth
                            $arrRows = @(
                                $strOpen + $strFenceRun + 'text'
                                $strOpen + 'body'
                                $strClose + ($strCharacter * ($intWidth + $intIncrease)) + " `t"
                                '## Recovered'
                                $strLegacy
                                $strBoundaryNavigation
                                '### Recovered Leaf'
                            )
                            $hashtableRoleFixture = @{ Name = 'fence prefix matrix'; Rows = $arrRows; Context = $strContext }
                            if ($strOpen -cne $strClose) {
                                $hashtableRoleFixture.Fault = 'fence-close-prefix'
                                $hashtableRoleFixture.Closers = @(3, 1)
                            } else {
                                $strMarkerRole = if ($strContext -ceq 'Guide') { 'Legacy' } else { 'Comment' }
                                $hashtableRoleFixture.Roles = 'Fence Literal Fence H2 ' + $strMarkerRole + ' Navigation H3'
                            }
                            Test-FullGuideRoleFixture -Fixture $hashtableRoleFixture
                        }
                    }
                }
            }
        }
    }


    # Each mutant changes one decision in a child scope, leaving the production
    # function intact for the other cases.
    $arrMutationCases = @(
        @{
            Function = 'Get-FullGuideLineRole'
            Before = '-not $objCloser.Groups[1].Value.Equals($strFencePrefix, [StringComparison]::Ordinal)'
            After = '$false'
            Guide = $strClosingGuide
            Fault = 'unclosed-fence'
        },
        @{
            Function = 'Get-FullGuideAnchor'
            Before = '.ToLowerInvariant()'
            After = '.ToLower()'
            Guide = $strGuide
            Fault = 'missing-rationale-anchor'
        },
        @{
            Function = 'New-FullPayload'
            Before = '$boolExplicitSummary = $objExplicitKeys.Contains($strSummaryKey)'
            After = '$boolExplicitSummary = $false'
            Guide = $strLate
            Fault = ''
            ExpectedText = 'summary body'
            Copies = 2
        },
        @{
            Function = 'Get-FullGuideRationale'
            Before = 'IsAppendix = ($null -ne $hashtableZone)'
            After = 'IsAppendix = $false'
            Guide = $strGuide
            Fault = ''
            ExpectedText = 'appendix body'
            Copies = 0
        }
    )
    $objPreviousCulture = [Threading.Thread]::CurrentThread.CurrentCulture
    try {
        [Threading.Thread]::CurrentThread.CurrentCulture = [Globalization.CultureInfo]::GetCultureInfo('tr-TR')
        foreach ($hashtableMutation in $arrMutationCases) {
            $strFunction = ($arrFunctions | Where-Object Name -ceq $hashtableMutation.Function).Extent.Text
            $intMatches = [regex]::Matches($strFunction, [regex]::Escape($hashtableMutation.Before)).Count
            Assert-GeneratorCondition -Condition ($intMatches -eq 1) -Label 'one mutation site'
            $strMutant = $strFunction.Replace($hashtableMutation.Before, $hashtableMutation.After)
            $strMutantOutput = ''
            $strMutantFault = ''
            try {
                $strMutantOutput = & {
                    . ([scriptblock]::Create($strMutant))
                    New-FullPayload -GuideContent $hashtableMutation.Guide -RationaleContent $strRationale
                }
            } catch {
                $strMutantFault = [string]$_.Exception.Data['CompositionId']
            }
            Assert-GeneratorCondition -Condition ($strMutantFault -ceq $hashtableMutation.Fault) -Label ('mutation result ' + $hashtableMutation.Function)
            if ($hashtableMutation.ContainsKey('ExpectedText')) {
                Assert-GeneratorCondition -Condition ([regex]::Matches($strMutantOutput, $hashtableMutation.ExpectedText).Count -eq
                    $hashtableMutation.Copies) -Label ('placement mutation detected ' + $hashtableMutation.Function)
            }
        }
    } finally {
        [Threading.Thread]::CurrentThread.CurrentCulture = $objPreviousCulture
    }

    $strFixtureGuide = Join-Path -Path $strFixture -ChildPath 'STYLE_GUIDE.md'
    $strFixtureRationale = Join-Path -Path $strFixture -ChildPath 'STYLE_GUIDE_RATIONALE.md'
    $arrFixtureGuide = [IO.File]::ReadAllBytes($strFixtureGuide)
    $arrFixtureRationale = [IO.File]::ReadAllBytes($strFixtureRationale)
    $strPrivateTitle = 'PRIVATE_FIXTURE_TITLE'
    $strDiagnosticRationale = @('## Summary', $strDeclaration, 'summary', $strZone, ('## ' + $strPrivateTitle), 'appendix') -join "`n"
    $strCollisionDiagnostic = 'Full guide appendix-collision STYLE_GUIDE_RATIONALE.md:5, STYLE_GUIDE.md:2. Give the appendix a title distinct from the other heading.'
    $strSummaryKeyRemedy = ' Give the selected summary a unique nonempty rationale key.'
    $arrDiagnosticCases = @(
        @{
            Guide = $strClosingGuide
            Rationale = $strDiagnosticRationale
            Diagnostic = 'Full guide fence-close-prefix STYLE_GUIDE.md:3, STYLE_GUIDE.md:1. Close the fence with the opening prefix.'
        },
        @{
            Guide = $strGuideBoundary + "`n## " + $strPrivateTitle
            Rationale = $strDiagnosticRationale
            Diagnostic = $strCollisionDiagnostic
        },
        @{
            Guide = $strGuideBoundary + "`n<!-- rationale-toc: ## " + $strPrivateTitle + " -->"
            Rationale = $strDiagnosticRationale
            Diagnostic = $strCollisionDiagnostic
        },
        @{
            Guide = '## Version--Requirements'
            Rationale = $strDiagnosticRationale.Replace('Version Requirements', 'Version--Requirements')
            Diagnostic = 'Full guide summary-boundary-title STYLE_GUIDE_RATIONALE.md:2. Use a boundary title without leading or trailing whitespace, control characters, angle brackets or consecutive hyphens.'
        },
        @{
            Guide = $strGuideBoundary
            Rationale = @('## SU!MMARY', 'earlier body', '## Summary', $strDeclaration, 'summary',
                '### SU!MMARY', 'later body', $strZone) -join "`n"
            Diagnostic = 'Full guide ambiguous-summary-key STYLE_GUIDE_RATIONALE.md:3, STYLE_GUIDE_RATIONALE.md:1.' +
                $strSummaryKeyRemedy
        },
        @{
            Guide = $strGuideBoundary
            Rationale = @('## Summary', $strDeclaration, 'summary', '### SU!MMARY', 'leaf body', $strZone) -join "`n"
            Diagnostic = 'Full guide ambiguous-summary-key STYLE_GUIDE_RATIONALE.md:1, STYLE_GUIDE_RATIONALE.md:4.' +
                $strSummaryKeyRemedy
        }
    )
    try {
        foreach ($hashtableDiagnostic in $arrDiagnosticCases) {
            [IO.File]::WriteAllText($strFixtureGuide, $hashtableDiagnostic.Guide, $objEncoding)
            [IO.File]::WriteAllText($strFixtureRationale, $hashtableDiagnostic.Rationale, $objEncoding)
            foreach ($boolExplain in @($false, $true)) {
                $objRun = Invoke-GeneratorFixture -Root $strFixture -ExplainCompositionFailure:$boolExplain
                Assert-GeneratorCondition -Condition ($objRun.ExitCode -eq 1 -and $objRun.Result.ExitCode -eq 1 -and
                    $objRun.Result.Overall -ceq 'Failed' -and $objRun.Result.Phase -ceq 'compute-complete-payloads' -and
                    $objRun.Result.Category -ceq 'validation-failure' -and
                    $objRun.Result.NativeOutcome -ceq 'System.IO.InvalidDataException') -Label 'native composition refusal contract'
                $strExpectedStderr = if ($boolExplain) {
                    $hashtableDiagnostic.Diagnostic + [Environment]::NewLine
                } else {
                    ''
                }
                Assert-GeneratorCondition -Condition ($objRun.StandardError -ceq $strExpectedStderr) -Label 'safe default and opt-in native diagnostics'
                Assert-GeneratorByteSequence -Root $strFixture -Golden $hashtableGolden
            }
        }
    } finally {
        [IO.File]::WriteAllBytes($strFixtureGuide, $arrFixtureGuide)
        [IO.File]::WriteAllBytes($strFixtureRationale, $arrFixtureRationale)
    }

    $strFence = '`' * 4096
    $strChat = New-ChatPayload -GuideContent ($strFence + "`n")
    Assert-GeneratorCondition -Condition ($strChat.Contains(('`' * 4097) + 'markdown')) -Label 'large fence sizing'
    $arrNormalized = ConvertTo-NormalizedUtf8 -CompleteFinalPayload "a`r`nb`rc`n"
    Assert-GeneratorCondition -Condition ($objEncoding.GetString($arrNormalized) -ceq "a`nb`nc`n") -Label 'LF serialization'

    $strGuidePath = Join-Path -Path $strFixture -ChildPath 'STYLE_GUIDE.md'
    $arrGuideBytes = [IO.File]::ReadAllBytes($strGuidePath)
    foreach ($arrBadBytes in @([byte[]]@(239, 187, 191, 65), [byte[]]@(195, 40))) {
        [IO.File]::WriteAllBytes($strGuidePath, $arrBadBytes)
        $objRun = Invoke-GeneratorFixture -Root $strFixture
        Assert-GeneratorCondition -Condition ($objRun.ExitCode -ne 0 -and $objRun.Result.Overall -ceq 'Failed') -Label 'invalid source encoding'
        Assert-GeneratorByteSequence -Root $strFixture -Golden $hashtableGolden
    }
    [IO.File]::WriteAllBytes($strGuidePath, $arrGuideBytes)
    $strAlias = Join-Path -Path $strFixture -ChildPath 'alias.md'
    $null = New-Item -ItemType HardLink -Path $strAlias -Value $strGuidePath
    $objRun = Invoke-GeneratorFixture -Root $strFixture
    Assert-GeneratorCondition -Condition ($objRun.ExitCode -ne 0) -Label 'real hard-link refusal'
    [IO.File]::Delete($strAlias)

    # A post-publication identity failure is injected into a scratch copy only.
    $strMutation = $strGenerator.Replace('$strFinalIdentityBeforeRead = Get-OrdinaryFileIdentity -LiteralPath $strDestinationPath',
        "throw 'injected-final-identity-failure'")
    Assert-GeneratorCondition -Condition ($strMutation -cne $strGenerator) -Label 'publication mutation applied'
    [IO.File]::WriteAllText((Join-Path -Path $strScripts -ChildPath 'Generate-StyleGuideArtifacts.ps1'), $strMutation, $objEncoding)
    [IO.File]::WriteAllText($strCopilot, "stale`n", $objEncoding)
    $objRun = Invoke-GeneratorFixture -Root $strFixture
    Assert-GeneratorCondition -Condition ($objRun.ExitCode -ne 0 -and
        $objRun.Result.Overall -ceq 'ReplacementStateUncertain' -and
        $objRun.Result.Artifacts[0].PublicationReturned) -Label 'uncertain publication fails closed'

    # Inject stable final observations that differ from the candidate. The bytes
    # and publication are real; this is not a native substitution or race test.
    $strBeforeIdentityRead = '$strFinalIdentityBeforeRead = Get-OrdinaryFileIdentity -LiteralPath $strDestinationPath'
    $strAfterIdentityRead = '$hashtableRecord.FinalOrdinaryIdentity = Get-OrdinaryFileIdentity -LiteralPath $strDestinationPath'
    $strCandidateEqualityGuard = 'if ($hashtableRecord.FinalOrdinaryIdentity -cne $strCandidateIdentity) {'
    foreach ($strTarget in @($strBeforeIdentityRead, $strAfterIdentityRead, $strCandidateEqualityGuard)) {
        Assert-GeneratorCondition -Condition (
            ([regex]::Matches($strGenerator, [regex]::Escape($strTarget))).Count -eq 1
        ) -Label 'candidate equality injection target'
    }
    $strIdentityInjection = $strGenerator.Replace($strBeforeIdentityRead,
        '$strFinalIdentityBeforeRead = $strCandidateIdentity + '':injected-final''').Replace($strAfterIdentityRead,
        '$hashtableRecord.FinalOrdinaryIdentity = $strFinalIdentityBeforeRead')
    foreach ($boolDisableCandidateEquality in @($false, $true)) {
        $strControlledGenerator = $strIdentityInjection
        if ($boolDisableCandidateEquality) {
            $strControlledGenerator = $strIdentityInjection.Replace($strCandidateEqualityGuard, 'if ($false) {')
        }
        [IO.File]::WriteAllText((Join-Path -Path $strScripts -ChildPath 'Generate-StyleGuideArtifacts.ps1'),
            $strControlledGenerator, $objEncoding)
        foreach ($strMethod in @('File.Replace', 'File.Move')) {
            if ($strMethod -eq 'File.Replace') {
                [IO.File]::WriteAllText($strCopilot, "stale`n", $objEncoding)
            } else {
                [IO.File]::Delete($strCopilot)
            }
            $objRun = Invoke-GeneratorFixture -Root $strFixture
            $objArtifact = $objRun.Result.Artifacts[0]
            Assert-GeneratorCondition -Condition ($objArtifact.PublicationReturned -and
                $objArtifact.PublicationMethod -ceq $strMethod -and $objArtifact.FinalState -ceq 'Existing' -and
                $objArtifact.FinalOrdinaryIdentity -ceq ($objArtifact.CandidateOrdinaryIdentity + ':injected-final') -and
                $objArtifact.CandidateOrdinaryIdentity -cne $objArtifact.FinalOrdinaryIdentity -and
                $objArtifact.CandidateLength -eq $objArtifact.FinalLength -and
                $objArtifact.CandidateSha256 -ceq $objArtifact.FinalSha256) -Label 'injected same-byte different-identity publication'
            $boolIdentityRefusal = $objRun.ExitCode -ne 0 -and
                $objRun.Result.Overall -ceq 'ReplacementStateUncertain' -and
                $objArtifact.Status -ceq 'ReplacementStateUncertain' -and
                $objRun.Result.Phase -ceq 'verify-publication' -and
                $objRun.Result.Category -ceq 'filesystem-state-uncertain'
            if ($boolDisableCandidateEquality) {
                Assert-GeneratorCondition -Condition (-not $boolIdentityRefusal -and $objRun.ExitCode -eq 0 -and
                    $objRun.Result.Overall -ceq 'Success' -and $objArtifact.Status -ceq 'Success') -Label 'candidate equality mutation killed'
            } else {
                Assert-GeneratorCondition -Condition $boolIdentityRefusal -Label 'candidate identity mismatch fails closed'
            }
            Assert-GeneratorByteSequence -Root $strFixture -Golden $hashtableGolden
        }
    }
    [IO.File]::WriteAllText((Join-Path -Path $strScripts -ChildPath 'Generate-StyleGuideArtifacts.ps1'), $strGenerator, $objEncoding)

    # Synthetic Unix dispatch controls execute the actual identity function.
    $strIdentityFunction = ($arrFunctions | Where-Object { $_.Name -eq 'Get-OrdinaryFileIdentity' }).Extent.Text
    foreach ($strPlatform in @('Linux', 'MacOS', 'FreeBsd', 'Unknown')) {
        foreach ($strMode in @('clean', 'native-failure', 'empty', 'multiline', 'hardlink')) {
            $strControlled = [regex]::Replace($strIdentityFunction,
                '(?s)\$boolHostIs(Linux|MacOS|FreeBsd) = \[System.Runtime.InteropServices.RuntimeInformation\]::IsOSPlatform\(.+?\n    \)',
                { param($objMatch) '$boolHostIs' + $objMatch.Groups[1].Value + ' = $' +
                    ($objMatch.Groups[1].Value -eq $strPlatform).ToString().ToLowerInvariant() })
            $objProbe = & {
                $script:boolHostIsWindows = $false
                $script:arrStatArguments = @()
                function stat {
                    $script:arrStatArguments = @($args)
                    $global:LASTEXITCODE = if ($strMode -eq 'native-failure') { 7 } else { 0 }
                    if ($strMode -ne 'empty') {
                        if ($strMode -eq 'hardlink') { '2:123:456' } else { '1:123:456' }
                    }
                    if ($strMode -eq 'multiline') { '1:123:456' }
                }
                . ([scriptblock]::Create($strControlled))
                $strOutcome = $null
                try { $strOutcome = Get-OrdinaryFileIdentity -LiteralPath '/fixture' } catch { $strOutcome = $_.Exception.Message }
                [pscustomobject]@{ Outcome = $strOutcome; Arguments = $script:arrStatArguments }
            }
            $strExpected = if ($strPlatform -eq 'Unknown') { 'unsupported-platform' }
            elseif ($strMode -eq 'clean') { '123:456' }
            elseif ($strMode -eq 'hardlink') { 'hardlink-alias' }
            else { 'identity-failure' }
            Assert-GeneratorCondition -Condition ($objProbe.Outcome -ceq $strExpected) -Label 'synthetic identity result'
            if ($strPlatform -ne 'Unknown') {
                $strExpectedFlag = if ($strPlatform -eq 'Linux') { '-Lc' } else { '-f' }
                Assert-GeneratorCondition -Condition ($objProbe.Arguments.Count -ge 3 -and
                    $objProbe.Arguments[0] -ceq $strExpectedFlag) -Label 'synthetic identity dispatch'
            }
            # Each guard is removed independently; its own existing refusal oracle
            # must then fail. These are synthetic function probes, not native stat.
            if ($strPlatform -eq 'Linux' -and $strMode -in @('native-failure', 'multiline', 'hardlink')) {
                $strGuard = switch ($strMode) {
                    'native-failure' { '$intStatExit -ne 0 -or ' }
                    'multiline' { '$arrStatOutput.Count -ne 1 -or' }
                    'hardlink' { '[uint64]$Matches[1] -ne 1' }
                }
                $strReplacement = if ($strMode -eq 'hardlink') { '$false' } else { '' }
                $strMutant = $strControlled.Replace($strGuard, $strReplacement)
                Assert-GeneratorCondition -Condition ($strMutant -cne $strControlled) -Label 'identity guard mutation applied'
                $strMutantOutcome = & {
                    $script:boolHostIsWindows = $false
                    function stat {
                        $global:LASTEXITCODE = if ($strMode -eq 'native-failure') { 7 } else { 0 }
                        if ($strMode -eq 'hardlink') { '2:123:456' } else { '1:123:456' }
                        if ($strMode -eq 'multiline') { '1:123:456' }
                    }
                    . ([scriptblock]::Create($strMutant))
                    try { Get-OrdinaryFileIdentity -LiteralPath '/fixture' } catch { $_.Exception.Message }
                }
                Assert-GeneratorCondition -Condition ($strMutantOutcome -ceq '123:456' -and
                    $strMutantOutcome -cne $strExpected) -Label 'independent identity guard mutation killed'
            }
        }
    }
} catch {
    $boolPrimaryFailure = $true
    throw
} finally {
    $strCleanupFailure = $null
    try {
        # Only this invocation's independently named child may be removed.
        $strResolvedScratch = [IO.Path]::GetFullPath($strScratch)
        if ([IO.Path]::GetDirectoryName($strResolvedScratch).TrimEnd('\', '/') -cne $strScratchParent.TrimEnd('\', '/') -or
            [IO.Path]::GetFileName($strResolvedScratch) -cnotmatch '^styleguide-generator-[0-9a-f]{32}$') {
            $strCleanupFailure = 'generator-test: cleanup containment failure'
        } else {
            Remove-Item -LiteralPath $strResolvedScratch -Recurse -Force
        }
    } catch {
        # Classify cleanup without exposing its details or replacing the primary error.
        $strCleanupFailure = 'generator-test: cleanup failed'
    }
    if ($null -ne $strCleanupFailure) {
        if ($boolPrimaryFailure) {
            Write-Warning -Message $strCleanupFailure -WarningAction Continue
        } else {
            throw $strCleanupFailure
        }
    }
}
'Generator tests passed: {0} assertions; edition={1}; version={2}; executable={3}; storage={4}; image={5}/{6}.' -f
    $script:intAssertions, $PSVersionTable.PSEdition, $PSVersionTable.PSVersion, $strPowerShell, $strStorage,
    $env:ImageOS, $env:ImageVersion
