#Requires -Version 7.0

# .SYNOPSIS
# Checks that the blank-line examples communicate distinct, copy-safe behavior.
#
# .DESCRIPTION
# Reads the normative guide section and validates the two examples and their
# warning. Focused mutations prove duplicate examples, whitespace-only lines,
# and unsafe marker guidance are rejected while harmless wording is accepted.
# Linux and macOS require a conforming /usr/bin/find. An unavailable tool
# produces "blank-line source: STYLE_GUIDE.md could not be verified as an allowed regular file."
#
# .OUTPUTS
# System.String. Writes one success message when all semantic checks pass.
#
# .NOTES
# Version: 1.2.20261129.0

[CmdletBinding(PositionalBinding = $false)]
[OutputType([string])]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$strVisibleSpaceMarker = [string][char]0x2420
$strGuideSizeFailure = 'blank-line source: STYLE_GUIDE.md is missing or exceeds the 524288-byte read limit.'
$strGuideReadFailure = 'blank-line source: STYLE_GUIDE.md could not be read.'
$strGuideLinkFailure = 'blank-line source: STYLE_GUIDE.md is a disallowed link.'
$strClassifierFailure = 'blank-line source: STYLE_GUIDE.md could not be verified as an allowed regular file.'
$strGuideMarkFailure = 'blank-line source: STYLE_GUIDE.md has a byte-order mark.'
$strGuideEncodingFailure = 'blank-line source: STYLE_GUIDE.md contains malformed UTF-8.'


function Assert-WindowsGuideItem {
    # .SYNOPSIS
    # Checks the physical leaf attributes and provider link observation.
    #
    # .DESCRIPTION
    # A missing observation, provider failure or non-file item refuses admission.
    #
    # .PARAMETER Observation
    # Fresh attributes, item kind and provider link-query result.
    #
    # .EXAMPLE
    # Assert-WindowsGuideItem -Observation $hashtableFile
    # # Accepts an ordinary file with a present, empty LinkType.
    #
    # .EXAMPLE
    # Assert-WindowsGuideItem -Observation $hashtableLink
    # # Throws the fixed link diagnostic for a detected link.
    #
    # .INPUTS
    # None. This function does not accept pipeline input.
    #
    # .OUTPUTS
    # System.Void. Throws for disallowed or indeterminate metadata.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API
    # surface. Parameters, return shape, and positional contract may change
    # without notice.
    #
    # Version: 1.0.20261129.0
    #
    # Positional parameters are not supported.
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param([Parameter(Mandatory = $true)][hashtable] $Observation)

    if (($Observation.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
        throw $strGuideLinkFailure
    }
    if (-not $Observation.IsFile -or
        ($Observation.Attributes -band [IO.FileAttributes]::Directory) -ne 0 -or
        $Observation.LookupFailed -or -not $Observation.HasLinkType) {
        throw $strClassifierFailure
    }
    if ($null -ne $Observation.LinkType -and
        -not [string]::Equals($Observation.LinkType, '', [StringComparison]::Ordinal)) {
        throw $strGuideLinkFailure
    }
}


function Assert-GuideClassifierResult {
    # .SYNOPSIS
    # Checks the status and raw output of the Unix file classifier.
    #
    # .DESCRIPTION
    # The fixed ASCII path and its single line feed must match the successful reply.
    #
    # .PARAMETER Result
    # Completion flags, exit code and bounded byte captures from the classifier.
    #
    # .EXAMPLE
    # Assert-GuideClassifierResult -Result $hashtableMatch
    # # Completes silently when the physical single-link file matched.
    #
    # .EXAMPLE
    # Assert-GuideClassifierResult -Result $hashtableNoMatch
    # # Throws the classifier refusal when stdout is empty.
    #
    # .INPUTS
    # None. This function does not accept pipeline input.
    #
    # .OUTPUTS
    # System.Void. Throws the fixed classifier refusal on any discrepancy.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API
    # surface. Parameters, return shape, and positional contract may change
    # without notice.
    #
    # Version: 1.0.20261129.0
    #
    # Positional parameters are not supported.
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param([Parameter(Mandatory = $true)][hashtable] $Result)

    if ($Result.ProcessError -or $Result.TimedOut -or $Result.Overflow -or
        $Result.ExitCode -ne 0 -or $Result.ErrorLength -ne 0 -or
        -not [string]::Equals(
            [Text.Encoding]::ASCII.GetString($Result.Output, 0, $Result.OutputLength),
            "./STYLE_GUIDE.md`n",
            [StringComparison]::Ordinal
        )) {
        throw $strClassifierFailure
    }
}


function Assert-UnixGuideItem {
    # .SYNOPSIS
    # Classifies the fixed physical guide leaf with the system find utility.
    #
    # .DESCRIPTION
    # Uses two bounded asynchronous pipe reads and one five-second deadline.
    # Startup, pipe or cleanup failures are recorded and refused with a fixed message.
    #
    # .PARAMETER RepositoryRoot
    # Absolute script-derived directory containing STYLE_GUIDE.md.
    #
    # .EXAMPLE
    # Assert-UnixGuideItem -RepositoryRoot $strRepositoryRoot
    # # Returns silently when the installed utility confirms a regular single-link file.
    #
    # .EXAMPLE
    # Assert-UnixGuideItem -RepositoryRoot $strFixtureRoot
    # # Refuses a nonmatching leaf in the fixed fixture directory.
    #
    # .INPUTS
    # None. This function does not accept pipeline input.
    #
    # .OUTPUTS
    # System.Void. Throws if the physical classifier cannot confirm its predicate.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API
    # surface. Parameters, return shape, and positional contract may change
    # without notice.
    #
    # Version: 1.0.20261129.0
    #
    # Positional parameters are not supported.
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param([Parameter(Mandatory = $true)][string] $RepositoryRoot)

    $objProcess = [Diagnostics.Process]::new()
    $objStart = $objProcess.StartInfo
    $objStart.FileName = '/usr/bin/find'
    $objStart.WorkingDirectory = $RepositoryRoot
    $objStart.UseShellExecute = $false
    $objStart.RedirectStandardInput = $true
    $objStart.RedirectStandardOutput = $true
    $objStart.RedirectStandardError = $true
    $objStart.Environment.Clear()
    $objStart.Environment['LANG'] = 'C'
    $objStart.Environment['LC_ALL'] = 'C'
    foreach ($strArgument in @('-P', './STYLE_GUIDE.md', '-prune', '-type', 'f', '-links', '1', '-print')) {
        $objStart.ArgumentList.Add($strArgument)
    }

    $hashtableResult = @{
        ExitCode = -1
        ProcessError = $false
        TimedOut = $false
        Overflow = $false
        Output = [byte[]]::new(128)
        OutputLength = 0
        ErrorLength = 0
    }
    $boolStarted = $false
    $arrPipes = @()
    $objClock = [Diagnostics.Stopwatch]::StartNew()
    try {
        $boolStarted = $objProcess.Start()
        $objProcess.StandardInput.Close()
        $arrPipes = @(
            @{ Stream = $objProcess.StandardOutput.BaseStream; Bytes = $hashtableResult.Output }
            @{ Stream = $objProcess.StandardError.BaseStream; Bytes = [byte[]]::new(128) }
        )
        foreach ($hashtablePipe in $arrPipes) {
            $hashtablePipe.ByteCount = 0
            $hashtablePipe.Task = $hashtablePipe.Stream.ReadAsync($hashtablePipe.Bytes, 0, 128)
        }
        while (-not $hashtableResult.Overflow) {
            $arrPending = @($arrPipes | Where-Object { $null -ne $_.Task })
            if ($arrPending.Count -eq 0) {
                break
            }
            $intRemaining = [int][Math]::Max(0, 5000 - $objClock.ElapsedMilliseconds)
            $intReady = [Threading.Tasks.Task]::WaitAny([Threading.Tasks.Task[]]$arrPending.Task, $intRemaining)
            if ($intReady -lt 0 -or $objClock.ElapsedMilliseconds -ge 5000) {
                $hashtableResult.TimedOut = $true
                break
            }
            $hashtablePipe = $arrPending[$intReady]
            $intCount = $hashtablePipe.Task.GetAwaiter().GetResult()
            if ($intCount -eq 0) {
                $hashtablePipe.Task = $null
            } elseif ($hashtablePipe.ByteCount -eq 128) {
                $hashtableResult.Overflow = $true
            } else {
                $hashtablePipe.ByteCount += $intCount
                if ($hashtablePipe.ByteCount -eq 128) {
                    $hashtablePipe.Task = $hashtablePipe.Stream.ReadAsync([byte[]]::new(1), 0, 1)
                } else {
                    $hashtablePipe.Task = $hashtablePipe.Stream.ReadAsync(
                        $hashtablePipe.Bytes,
                        $hashtablePipe.ByteCount,
                        128 - $hashtablePipe.ByteCount
                    )
                }
            }
        }
        if (-not $hashtableResult.TimedOut -and -not $hashtableResult.Overflow) {
            $intRemaining = [int][Math]::Max(0, 5000 - $objClock.ElapsedMilliseconds)
            if ($intRemaining -eq 0 -or -not $objProcess.WaitForExit($intRemaining)) {
                $hashtableResult.TimedOut = $true
            } else {
                $hashtableResult.ExitCode = $objProcess.ExitCode
                $hashtableResult.OutputLength = $arrPipes[0].ByteCount
                $hashtableResult.ErrorLength = $arrPipes[1].ByteCount
            }
        }
    } catch {
        $hashtableResult.ProcessError = $true
    } finally {
        try {
            if ($boolStarted -and ($hashtableResult.ProcessError -or $hashtableResult.TimedOut -or $hashtableResult.Overflow)) {
                $objClock.Restart()
                if (-not $objProcess.HasExited) {
                    $objProcess.Kill()
                }
                $intRemaining = [int][Math]::Max(0, 2000 - $objClock.ElapsedMilliseconds)
                [void]$objProcess.WaitForExit($intRemaining)
                foreach ($hashtablePipe in $arrPipes) {
                    $hashtablePipe.Stream.Dispose()
                    if ($null -ne $hashtablePipe.Task) {
                        $intRemaining = [int][Math]::Max(0, 2000 - $objClock.ElapsedMilliseconds)
                        [void]$hashtablePipe.Task.Wait($intRemaining)
                    }
                }
            }
        } catch {
            $hashtableResult.ProcessError = $true
        } finally {
            $objProcess.Dispose()
        }
    }
    Assert-GuideClassifierResult -Result $hashtableResult
}


function Assert-GuideItem {
    # .SYNOPSIS
    # Verifies the fixed source leaf before opening and after reading.
    #
    # .DESCRIPTION
    # Classifies the physical path with fresh .NET attributes and host-specific metadata.
    #
    # .PARAMETER RepositoryRoot
    # Script-derived absolute root containing the fixed guide leaf.
    #
    # .EXAMPLE
    # Assert-GuideItem -RepositoryRoot $strRepositoryRoot
    # # Checks current metadata before opening the guide.
    #
    # .EXAMPLE
    # Assert-GuideItem -RepositoryRoot $strFixtureRoot
    # # Throws a fixed refusal when the leaf is absent.
    #
    # .INPUTS
    # None. This function does not accept pipeline input.
    #
    # .OUTPUTS
    # System.Void. Throws when the source cannot be admitted.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API
    # surface. Parameters, return shape, and positional contract may change
    # without notice.
    #
    # Version: 1.0.20261129.0
    #
    # Positional parameters are not supported.
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param([Parameter(Mandatory = $true)][string] $RepositoryRoot)

    $strPath = [IO.Path]::Combine($RepositoryRoot, 'STYLE_GUIDE.md')
    try {
        $objAttributes = [IO.File]::GetAttributes($strPath)
    } catch [IO.FileNotFoundException], [IO.DirectoryNotFoundException] {
        throw $strGuideSizeFailure
    } catch [UnauthorizedAccessException] {
        throw $strGuideReadFailure
    } catch {
        throw $strClassifierFailure
    }
    if (($objAttributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
        throw $strGuideLinkFailure
    }
    if ($IsWindows) {
        $hashtableObservation = @{
            Attributes = $objAttributes
            IsFile = $false
            HasLinkType = $false
            LinkType = $null
            LookupFailed = $false
        }
        try {
            $objItem = Get-Item -LiteralPath $strPath -Force -ErrorAction Stop
            $hashtableObservation.IsFile = $objItem -is [IO.FileInfo]
            $objProperty = $objItem.PSObject.Properties['LinkType']
            $hashtableObservation.HasLinkType = $null -ne $objProperty
            if ($null -ne $objProperty) {
                $hashtableObservation.LinkType = $objProperty.Value
            }
        } catch {
            $hashtableObservation.LookupFailed = $true
        }
        Assert-WindowsGuideItem -Observation $hashtableObservation
    } elseif ($IsLinux -or $IsMacOS) {
        Assert-UnixGuideItem -RepositoryRoot $RepositoryRoot
    } else {
        throw $strClassifierFailure
    }
}


function Read-GuideByte {
    # .SYNOPSIS
    # Reads one bounded snapshot through a private chunk reader.
    #
    # .DESCRIPTION
    # Repeats short reads until EOF and consumes at most one byte beyond the limit.
    #
    # .PARAMETER ReadChunk
    # Internal operation receiving a buffer, its offset and the maximum requested length.
    #
    # .EXAMPLE
    # $arrBytes = Read-GuideByte -ReadChunk $objFileRead
    # # Returns the complete accepted byte array from the open file.
    #
    # .EXAMPLE
    # Read-GuideByte -ReadChunk $objOversizeRead
    # # Throws after the first excess byte.
    #
    # .INPUTS
    # None. This function does not accept pipeline input.
    #
    # .OUTPUTS
    # System.Byte[]. One raw snapshot, including an empty array at EOF.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API
    # surface. Parameters, return shape, and positional contract may change
    # without notice.
    #
    # Version: 1.0.20261129.0
    #
    # Positional parameters are not supported.
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([byte[]])]
    param([Parameter(Mandatory = $true)][scriptblock] $ReadChunk)

    $arrBuffer = [byte[]]::new(524289)
    $intLength = 0
    while ($intLength -lt $arrBuffer.Length) {
        $intRequested = [Math]::Min(65536, $arrBuffer.Length - $intLength)
        $intRead = & $ReadChunk $arrBuffer $intLength $intRequested
        if ($intRead -eq 0) {
            [Array]::Resize([ref]$arrBuffer, $intLength)
            return ,$arrBuffer
        }
        $intLength += $intRead
    }
    throw $strGuideSizeFailure
}


function ConvertFrom-GuideByte {
    # .SYNOPSIS
    # Decodes the accepted snapshot as strict UTF-8.
    #
    # .DESCRIPTION
    # Rejects recognized encoding marks at byte zero before decoding any characters.
    #
    # .PARAMETER Bytes
    # Complete bounded guide snapshot, which may be empty.
    #
    # .EXAMPLE
    # ConvertFrom-GuideByte -Bytes $arrGuideBytes
    # # Returns the decoded guide text.
    #
    # .EXAMPLE
    # ConvertFrom-GuideByte -Bytes ([byte[]](0xFE, 0xFF))
    # # Throws the fixed byte-order-mark refusal.
    #
    # .INPUTS
    # None. This function does not accept pipeline input.
    #
    # .OUTPUTS
    # System.String. Complete decoded text.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API
    # surface. Parameters, return shape, and positional contract may change
    # without notice.
    #
    # Version: 1.0.20261129.0
    #
    # Positional parameters are not supported.
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([string])]
    param([Parameter(Mandatory = $true)][AllowEmptyCollection()][byte[]] $Bytes)

    $intLength = $Bytes.Length
    if (($intLength -ge 2 -and
            (($Bytes[0] -eq 0xFF -and $Bytes[1] -eq 0xFE) -or
            ($Bytes[0] -eq 0xFE -and $Bytes[1] -eq 0xFF))) -or
        ($intLength -ge 3 -and $Bytes[0] -eq 0xEF -and $Bytes[1] -eq 0xBB -and $Bytes[2] -eq 0xBF) -or
        ($intLength -ge 4 -and $Bytes[0] -eq 0 -and $Bytes[1] -eq 0 -and $Bytes[2] -eq 0xFE -and $Bytes[3] -eq 0xFF)) {
        throw $strGuideMarkFailure
    }
    try {
        return [Text.UTF8Encoding]::new($false, $true).GetString($Bytes)
    } catch [Text.DecoderFallbackException] {
        throw $strGuideEncodingFailure
    }
}


function Assert-GuideRefusal {
    # .SYNOPSIS
    # Checks a silent negative control for its exact admission diagnostic.
    #
    # .DESCRIPTION
    # Returns only for the expected refusal. Other exceptions propagate.
    #
    # .PARAMETER Operation
    # Private control operation with known synthetic input.
    #
    # .PARAMETER ExpectedFailure
    # Fixed admission refusal required for this input.
    #
    # .EXAMPLE
    # Assert-GuideRefusal -Operation $objOversizeRead -ExpectedFailure $strGuideSizeFailure
    # # Checks the byte-limit refusal.
    #
    # .EXAMPLE
    # Assert-GuideRefusal -Operation $objBadEncoding -ExpectedFailure $strGuideEncodingFailure
    # # Checks the strict UTF-8 refusal.
    #
    # .INPUTS
    # None. This function does not accept pipeline input.
    #
    # .OUTPUTS
    # System.Void. Throws if the control succeeded or failed for another reason.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API
    # surface. Parameters, return shape, and positional contract may change
    # without notice.
    #
    # Version: 1.0.20261129.0
    #
    # Positional parameters are not supported.
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory = $true)][scriptblock] $Operation,
        [Parameter(Mandatory = $true)][string] $ExpectedFailure
    )

    try {
        $null = & $Operation
    } catch {
        if ([string]::Equals($_.Exception.Message, $ExpectedFailure, [StringComparison]::Ordinal)) {
            return
        }
        throw
    }
    throw 'blank-line source control: the expected refusal did not occur.'
}


function Test-GuideAdmission {
    # .SYNOPSIS
    # Exercises the reader, decoder and classification decisions in memory.
    #
    # .DESCRIPTION
    # Uses synthetic metadata and process outcomes. The normal invocation separately
    # classifies the physical guide before and after reading.
    #
    # .EXAMPLE
    # Test-GuideAdmission
    # # Returns silently when each synthetic outcome matches its contract.
    #
    # .EXAMPLE
    # Test-GuideAdmission -ErrorAction Stop
    # # Stops validation on a failed control.
    #
    # .INPUTS
    # None. This function does not accept pipeline input.
    #
    # .OUTPUTS
    # System.Void. Throws if a source-admission control fails.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API
    # surface. Parameters, return shape, and positional contract may change
    # without notice.
    #
    # Version: 1.0.20261129.0
    #
    # Positional parameters are not supported.
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param()

    foreach ($arrMark in @(
        ,[byte[]](0xEF, 0xBB, 0xBF)
        ,[byte[]](0xFF, 0xFE)
        ,[byte[]](0xFE, 0xFF)
        ,[byte[]](0xFF, 0xFE, 0, 0)
        ,[byte[]](0, 0, 0xFE, 0xFF)
    )) {
        Assert-GuideRefusal -Operation { ConvertFrom-GuideByte -Bytes $arrMark } -ExpectedFailure $strGuideMarkFailure
    }
    Assert-GuideRefusal -Operation {
        ConvertFrom-GuideByte -Bytes ([byte[]](0xC3, 0x28))
    } -ExpectedFailure $strGuideEncodingFailure
    if ((ConvertFrom-GuideByte -Bytes ([byte[]](0xC3, 0xA9))) -cne [string][char]0xE9 -or
        (ConvertFrom-GuideByte -Bytes ([byte[]]::new(0))) -cne '') {
        throw 'blank-line source control: valid UTF-8 changed during decoding.'
    }

    $arrOffered = [byte[]]::new(524388)
    [Array]::Fill($arrOffered, [byte]0x61)
    foreach ($intOffered in @(524288, 524289, $arrOffered.Length)) {
        $objStream = [IO.MemoryStream]::new($arrOffered, 0, $intOffered, $true)
        try {
            if ($intOffered -gt 524289) {
                $objStream.SetLength(524288)
            }
            $objShortRead = {
                param([byte[]] $Buffer, [int] $Offset, [int] $Length)
                if ($intOffered -gt 524289 -and $objStream.Position -eq 524288) {
                    $objStream.SetLength($intOffered)
                }
                $objStream.Read($Buffer, $Offset, [Math]::Min(997, $Length))
            }
            if ($intOffered -eq 524288) {
                $arrActual = Read-GuideByte -ReadChunk $objShortRead
                if ($arrActual.Length -ne $intOffered -or
                    -not [string]::Equals(
                        [Convert]::ToBase64String($arrActual),
                        [Convert]::ToBase64String($arrOffered, 0, $intOffered),
                        [StringComparison]::Ordinal
                    )) {
                    throw 'blank-line source control: short reads lost bytes at the limit.'
                }
            } else {
                Assert-GuideRefusal -Operation { Read-GuideByte -ReadChunk $objShortRead } -ExpectedFailure $strGuideSizeFailure
            }
            if ($objStream.Position -ne [Math]::Min(524289, $intOffered)) {
                throw 'blank-line source control: incorrect number of bytes consumed.'
            }
        } finally {
            $objStream.Dispose()
        }
    }

    $hashtableOrdinary = @{
        Attributes = [IO.FileAttributes]::Normal
        IsFile = $true
        HasLinkType = $true
        LinkType = $null
        LookupFailed = $false
    }
    Assert-WindowsGuideItem -Observation $hashtableOrdinary
    $hashtableOrdinary.LinkType = ''
    Assert-WindowsGuideItem -Observation $hashtableOrdinary
    foreach ($arrCase in @(
        ,@('Attributes', [IO.FileAttributes]::Directory, $strClassifierFailure)
        ,@('Attributes', [IO.FileAttributes]::ReparsePoint, $strGuideLinkFailure)
        ,@('LinkType', 'HardLink', $strGuideLinkFailure)
        ,@('HasLinkType', $false, $strClassifierFailure)
        ,@('LookupFailed', $true, $strClassifierFailure)
        ,@('IsFile', $false, $strClassifierFailure)
    )) {
        $hashtableObservation = $hashtableOrdinary.Clone()
        $hashtableObservation[$arrCase[0]] = $arrCase[1]
        Assert-GuideRefusal -Operation { Assert-WindowsGuideItem -Observation $hashtableObservation } -ExpectedFailure $arrCase[2]
    }

    $arrMatch = [Text.Encoding]::ASCII.GetBytes("./STYLE_GUIDE.md`n")
    $hashtableMatch = @{
        ExitCode = 0
        ProcessError = $false
        TimedOut = $false
        Overflow = $false
        Output = $arrMatch
        OutputLength = $arrMatch.Length
        ErrorLength = 0
    }
    Assert-GuideClassifierResult -Result $hashtableMatch
    foreach ($arrCase in @(
        ,@('OutputLength', 0)
        ,@('OutputLength', ($arrMatch.Length - 1))
        ,@('Output', [byte[]]::new($arrMatch.Length))
        ,@('ErrorLength', 1)
        ,@('ExitCode', 1)
        ,@('ProcessError', $true)
        ,@('TimedOut', $true)
        ,@('Overflow', $true)
    )) {
        $hashtableObservation = $hashtableMatch.Clone()
        $hashtableObservation[$arrCase[0]] = $arrCase[1]
        Assert-GuideRefusal -Operation { Assert-GuideClassifierResult -Result $hashtableObservation } -ExpectedFailure $strClassifierFailure
    }
}


function Get-BlankLineExampleContract {
    # .SYNOPSIS
    # Reads the semantic contract from the paired blank-line examples.
    #
    # .DESCRIPTION
    # Locates the non-compliant example by its unique visible-space warning,
    # then reads the nearest preceding compliant example. Headings and caption
    # wording are not part of the extraction contract.
    #
    # .PARAMETER Content
    # Complete UTF-8 source text of the normative style guide.
    #
    # .EXAMPLE
    # $objExamples = Get-BlankLineExampleContract -Content $strGuide
    # # Returns both example bodies, the warning, and source spans.
    #
    # .EXAMPLE
    # (Get-BlankLineExampleContract -Content $strGuide).NonCompliantCode
    # # Returns the non-compliant code body as one string.
    #
    # .INPUTS
    # None. This function does not accept pipeline input.
    #
    # .OUTPUTS
    # System.Management.Automation.PSCustomObject. The two example bodies,
    # warning text, and their source spans.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API
    # surface. Parameters, return shape, and positional contract may change
    # without notice.
    #
    # Version: 1.0.20261001.0
    #
    # Positional parameters are not supported.
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([System.Management.Automation.PSCustomObject])]
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyString()]
        [string] $Content
    )

    $strLabelPattern = '(?im)^\*\*(?<kind>Compliant|Non-Compliant)\b[^\r\n]*'
    $strFencePattern = '(?ms)^```powershell[ \t]*\r?\n(?<code>.*?)^```[ \t]*$'
    $listCandidatePairs = [System.Collections.Generic.List[System.Management.Automation.PSObject]]::new()
    foreach ($objNonCompliantLabel in [regex]::Matches($Content, $strLabelPattern)) {
        if ($objNonCompliantLabel.Groups['kind'].Value -cne 'Non-Compliant') {
            continue
        }
        $strAfterNonCompliantLabel = $Content.Substring(
            $objNonCompliantLabel.Index + $objNonCompliantLabel.Length
        )
        $objNonCompliantFence = [regex]::Match($strAfterNonCompliantLabel, $strFencePattern)
        if (-not $objNonCompliantFence.Success) {
            continue
        }
        $strWarning = $strAfterNonCompliantLabel.Substring(0, $objNonCompliantFence.Index)
        if (-not $strWarning.Contains($strVisibleSpaceMarker)) {
            continue
        }

        $arrEarlierCompliantLabels = @(
            [regex]::Matches(
                $Content.Substring(0, $objNonCompliantLabel.Index),
                $strLabelPattern
            ) | Where-Object {
                $_.Groups['kind'].Value -ceq 'Compliant'
            }
        )
        if ($arrEarlierCompliantLabels.Count -eq 0) {
            continue
        }
        $objCompliantLabel = $arrEarlierCompliantLabels[-1]
        $intCompliantTailStart = $objCompliantLabel.Index + $objCompliantLabel.Length
        $strCompliantTail = $Content.Substring(
            $intCompliantTailStart,
            $objNonCompliantLabel.Index - $intCompliantTailStart
        )
        $objCompliantFence = [regex]::Match($strCompliantTail, $strFencePattern)
        if (-not $objCompliantFence.Success) {
            continue
        }

        $arrEarlierHeadings = @(
            [regex]::Matches(
                $Content.Substring(0, $objCompliantLabel.Index),
                '(?im)^#{1,6}[ \t]+[^\r\n]+'
            )
        )
        if ($arrEarlierHeadings.Count -eq 0) {
            continue
        }
        $objHeading = $arrEarlierHeadings[-1]

        $strCompliantCode = $objCompliantFence.Groups['code'].Value -replace '\r\n?', "`n"
        $strNonCompliantCode = $objNonCompliantFence.Groups['code'].Value -replace '\r\n?', "`n"
        $listCandidatePairs.Add([pscustomobject]@{
            HeadingIndex = $objHeading.Index
            HeadingLength = $objHeading.Length
            CompliantLabelIndex = $objCompliantLabel.Index
            CompliantLabelLength = $objCompliantLabel.Length
            CompliantCode = $strCompliantCode
            CompliantCodeIndex = $intCompliantTailStart + $objCompliantFence.Groups['code'].Index
            CompliantCodeLength = $objCompliantFence.Groups['code'].Length
            NonCompliantLabelIndex = $objNonCompliantLabel.Index
            NonCompliantLabelLength = $objNonCompliantLabel.Length
            NonCompliantCode = $strNonCompliantCode
            NonCompliantCodeIndex = $objNonCompliantLabel.Index + $objNonCompliantLabel.Length +
                $objNonCompliantFence.Groups['code'].Index
            NonCompliantCodeLength = $objNonCompliantFence.Groups['code'].Length
            Warning = $strWarning
            WarningIndex = $objNonCompliantLabel.Index + $objNonCompliantLabel.Length
            WarningLength = $objNonCompliantFence.Index
        })
    }
    if ($listCandidatePairs.Count -ne 1) {
        throw 'blank-line examples: the visible-marker example pair is missing or ambiguous.'
    }

    $objPair = $listCandidatePairs[0]
    if ([string]::Equals($objPair.CompliantCode, $objPair.NonCompliantCode, [StringComparison]::Ordinal)) {
        throw 'blank-line examples: the compliant and non-compliant examples are identical.'
    }
    if ($objPair.Warning -notmatch '(?is)\u2420.{0,200}(?:marker|illustrat).{0,200}(?:not|is not|isn''t)\s+(?:PowerShell\s+)?syntax' -or
        $objPair.Warning -notmatch '(?i)do not copy|must not copy|not copyable|should not be copied') {
        throw 'blank-line warning: explain that the marker is illustrative, is not PowerShell syntax, and must not be copied.'
    }

    $arrCompliantLines = @($objPair.CompliantCode -split "`n")
    $arrWhitespaceOnlyCompliantLines = @(
        $arrCompliantLines | Where-Object {
            $_.Length -gt 0 -and [string]::IsNullOrWhiteSpace($_)
        }
    )
    if ($arrWhitespaceOnlyCompliantLines.Count -ne 0) {
        throw 'blank-line examples: the compliant example contains a whitespace-only line.'
    }
    $boolHasTrulyEmptyLine = $false
    for ($intIndex = 1; $intIndex -lt ($arrCompliantLines.Count - 1); $intIndex++) {
        if ($arrCompliantLines[$intIndex].Length -eq 0 -and
            -not [string]::IsNullOrWhiteSpace($arrCompliantLines[$intIndex - 1]) -and
            -not [string]::IsNullOrWhiteSpace($arrCompliantLines[$intIndex + 1])) {
            $boolHasTrulyEmptyLine = $true
            break
        }
    }
    if (-not $boolHasTrulyEmptyLine) {
        throw 'blank-line examples: the compliant example needs a truly empty line between code lines.'
    }

    $arrNonCompliantLines = @($objPair.NonCompliantCode -split "`n")
    $arrWhitespaceOnlyNonCompliantLines = @(
        $arrNonCompliantLines | Where-Object {
            $_.Length -gt 0 -and [string]::IsNullOrWhiteSpace($_)
        }
    )
    if ($arrWhitespaceOnlyNonCompliantLines.Count -ne 0) {
        throw 'blank-line examples: the non-compliant example must use a visible marker, not literal whitespace-only lines.'
    }
    $boolHasVisibleMarker = $false
    for ($intIndex = 1; $intIndex -lt ($arrNonCompliantLines.Count - 1); $intIndex++) {
        if ($arrNonCompliantLines[$intIndex] -match '^\u2420+$' -and
            -not [string]::IsNullOrWhiteSpace($arrNonCompliantLines[$intIndex - 1]) -and
            -not [string]::IsNullOrWhiteSpace($arrNonCompliantLines[$intIndex + 1])) {
            $boolHasVisibleMarker = $true
            break
        }
    }
    if (-not $boolHasVisibleMarker) {
        throw 'blank-line examples: the non-compliant example needs a visible space marker between code lines.'
    }

    return $objPair
}

function Assert-MutationRejected {
    # .SYNOPSIS
    # Confirms a focused semantic mutation is rejected.
    #
    # .DESCRIPTION
    # Verifies the mutation changed its input and then requires the example
    # contract to reject it with the expected semantic failure.
    #
    # .PARAMETER OriginalContent
    # Unmodified style-guide source text.
    #
    # .PARAMETER MutatedContent
    # Source text after the focused in-memory mutation.
    #
    # .PARAMETER ExpectedFailure
    # Stable diagnostic fragment identifying the violated semantic rule.
    #
    # .EXAMPLE
    # Assert-MutationRejected -OriginalContent $strGuide -MutatedContent $strMutant -ExpectedFailure 'identical'
    # # Completes without output when the duplicate examples are rejected.
    #
    # .EXAMPLE
    # Assert-MutationRejected -OriginalContent $strGuide -MutatedContent $strBadWarning -ExpectedFailure 'blank-line warning'
    # # Completes without output when unsafe marker guidance is rejected.
    #
    # .INPUTS
    # None. This function does not accept pipeline input.
    #
    # .OUTPUTS
    # System.Void. Throws when the mutation is a no-op or is accepted.
    #
    # .NOTES
    # PRIVATE/INTERNAL HELPER - This function is not part of the public API
    # surface. Parameters, return shape, and positional contract may change
    # without notice.
    #
    # Version: 1.0.20261001.0
    #
    # Positional parameters are not supported.
    [CmdletBinding(PositionalBinding = $false)]
    [OutputType([void])]
    param(
        [Parameter(Mandatory = $true)][string] $OriginalContent,
        [Parameter(Mandatory = $true)][string] $MutatedContent,
        [Parameter(Mandatory = $true)][string] $ExpectedFailure
    )

    if ([string]::Equals($OriginalContent, $MutatedContent, [StringComparison]::Ordinal)) {
        throw 'blank-line mutation: the fixture mutation did not change its input.'
    }
    try {
        $null = Get-BlankLineExampleContract -Content $MutatedContent
    } catch {
        if ($_.Exception.Message -like ('*{0}*' -f $ExpectedFailure)) {
            return
        }
        throw
    }
    throw "blank-line mutation: a mutation expected to fail was accepted ($ExpectedFailure)."
}

$strRepositoryRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))
$strGuidePath = Join-Path $strRepositoryRoot 'STYLE_GUIDE.md'
Assert-GuideItem -RepositoryRoot $strRepositoryRoot
$objGuideStream = $null
try {
    # Disable file-stream read-ahead so the last probe consumes at most one byte.
    $objGuideStream = [IO.FileStream]::new(
        $strGuidePath,
        [IO.FileMode]::Open,
        [IO.FileAccess]::Read,
        [IO.FileShare]::Read,
        1
    )
    $arrGuideBytes = Read-GuideByte -ReadChunk {
        param([byte[]] $Buffer, [int] $Offset, [int] $Length)
        $objGuideStream.Read($Buffer, $Offset, $Length)
    }
} catch [IO.FileNotFoundException], [IO.DirectoryNotFoundException] {
    throw $strGuideSizeFailure
} catch [UnauthorizedAccessException], [IO.IOException] {
    throw $strGuideReadFailure
} finally {
    if ($null -ne $objGuideStream) {
        $objGuideStream.Dispose()
    }
}
Assert-GuideItem -RepositoryRoot $strRepositoryRoot
$strGuideContent = ConvertFrom-GuideByte -Bytes $arrGuideBytes
$objExamples = Get-BlankLineExampleContract -Content $strGuideContent
Test-GuideAdmission

$strIdenticalMutation = $strGuideContent.Remove(
    $objExamples.NonCompliantCodeIndex,
    $objExamples.NonCompliantCodeLength
).Insert(
    $objExamples.NonCompliantCodeIndex,
    $objExamples.CompliantCode
)
Assert-MutationRejected -OriginalContent $strGuideContent `
    -MutatedContent $strIdenticalMutation -ExpectedFailure 'identical'

$arrCompliantLines = @($objExamples.CompliantCode -split "`n")
$strWhitespaceLineMutationCode = $arrCompliantLines[0] + "`n    `n" +
    ($arrCompliantLines[1..($arrCompliantLines.Count - 1)] -join "`n")
$strWhitespaceLineMutation = $strGuideContent.Remove(
    $objExamples.CompliantCodeIndex,
    $objExamples.CompliantCodeLength
).Insert(
    $objExamples.CompliantCodeIndex,
    $strWhitespaceLineMutationCode
)
Assert-MutationRejected -OriginalContent $strGuideContent `
    -MutatedContent $strWhitespaceLineMutation -ExpectedFailure 'whitespace-only line'

$strNonBreakingSpace = [string][char]0x00A0
$strNonBreakingSpaceMutationCode = $arrCompliantLines[0] + "`n$strNonBreakingSpace`n" +
    ($arrCompliantLines[1..($arrCompliantLines.Count - 1)] -join "`n")
$strNonBreakingSpaceMutation = $strGuideContent.Remove(
    $objExamples.CompliantCodeIndex,
    $objExamples.CompliantCodeLength
).Insert(
    $objExamples.CompliantCodeIndex,
    $strNonBreakingSpaceMutationCode
)
Assert-MutationRejected -OriginalContent $strGuideContent `
    -MutatedContent $strNonBreakingSpaceMutation -ExpectedFailure 'whitespace-only line'

$strUnclearWarning = 'The `{0}` marker is shown below.' -f $strVisibleSpaceMarker
$strUnclearWarningMutation = $strGuideContent.Remove(
    $objExamples.WarningIndex,
    $objExamples.WarningLength
).Insert(
    $objExamples.WarningIndex,
    "`n`n$strUnclearWarning`n`n"
)
Assert-MutationRejected -OriginalContent $strGuideContent `
    -MutatedContent $strUnclearWarningMutation -ExpectedFailure 'blank-line warning'

$strUnsafeWarning = 'The `{0}` glyph is an illustration marker and is not PowerShell syntax. Copy the marker.' -f $strVisibleSpaceMarker
$strUnsafeWarningMutation = $strGuideContent.Remove(
    $objExamples.WarningIndex,
    $objExamples.WarningLength
).Insert(
    $objExamples.WarningIndex,
    "`n`n$strUnsafeWarning`n`n"
)
Assert-MutationRejected -OriginalContent $strGuideContent `
    -MutatedContent $strUnsafeWarningMutation -ExpectedFailure 'blank-line warning'

$strHarmlessWarning = 'The `{0}` glyph is an illustration marker and is not PowerShell syntax. It is not copyable.' -f $strVisibleSpaceMarker
$strHarmlessCaption = '**Compliant example:**'
$strDoubleMarker = '{0}{0}' -f $strVisibleSpaceMarker
$strDoubleMarkerCode = $objExamples.NonCompliantCode.Replace($strVisibleSpaceMarker, $strDoubleMarker)
$strDoubleMarkerMutation = $strGuideContent.Remove(
    $objExamples.NonCompliantCodeIndex,
    $objExamples.NonCompliantCodeLength
).Insert(
    $objExamples.NonCompliantCodeIndex,
    $strDoubleMarkerCode
)
if ([string]::Equals($strGuideContent, $strDoubleMarkerMutation, [StringComparison]::Ordinal)) {
    throw 'blank-line mutation: the doubled-marker fixture did not change its input.'
}
$null = Get-BlankLineExampleContract -Content $strDoubleMarkerMutation

$strHarmlessHeading = '### Example Group'
$strHarmlessWordingMutation = $strGuideContent.Remove(
    $objExamples.WarningIndex,
    $objExamples.WarningLength
).Insert(
    $objExamples.WarningIndex,
    "`n`n$strHarmlessWarning`n`n"
).Remove(
    $objExamples.CompliantLabelIndex,
    $objExamples.CompliantLabelLength
).Insert(
    $objExamples.CompliantLabelIndex,
    $strHarmlessCaption
).Remove(
    $objExamples.HeadingIndex,
    $objExamples.HeadingLength
).Insert(
    $objExamples.HeadingIndex,
    $strHarmlessHeading
)
if ([string]::Equals($strGuideContent, $strHarmlessWordingMutation, [StringComparison]::Ordinal)) {
    throw 'blank-line mutation: the harmless wording fixture did not change its input.'
}
$null = Get-BlankLineExampleContract -Content $strHarmlessWordingMutation

Write-Output 'Blank-line example semantics passed, including focused mutation checks.'
