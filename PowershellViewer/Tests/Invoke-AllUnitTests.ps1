#region #0 Header and Synopsis
<#
.SYNOPSIS
    Central test runner for PowerShell viewer unit tests and compliance audits.

.DESCRIPTION
    Executes all discovered unit test suites and validates Gemini specification compliance.
    Returns an exit code of zero when all tests pass, or non-zero upon failure.
#>
#endregion #0 Header and Synopsis

#region #1 Script Configuration Variables
$GlobalCategoryRunnerTitle = "Master Test Runner Execution"
$GlobalCategoryOverallResultTitle = "Master Verification Summary"

$GlobalTargetScriptRelativePath = "..\PoShToUIv3.ps1"
$GlobalTestsFilePattern = "*.Tests.ps1"

$GlobalComplianceAuditScriptPath = "C:\Users\Kylel\.gemini\config\skills\code-analysis-skill\scripts\Test-ScriptGeminiFullAudit.ps1"

$GlobalIndentationWhitespace = '    '
$GlobalItemBulletMarker = '- '
$GlobalCategoryBulletMarker = '* '

$GlobalExitCodeSuccess = 0
$GlobalExitCodeFailure = 1

$GlobalMaximumSuiteExecutionTimeoutSeconds = 30
$GlobalLogsDirectoryName = "Logs"
$GlobalLogFilePrefix = "TestRun_"
$GlobalLogFileExtension = ".log"
$GlobalLogRetentionDays = 30
$GlobalElevatedTestSuffix = ".Elevated.Tests.ps1"
$GlobalIncludeElevatedTests = $false
$GlobalSummaryReportFileName = "TestExecutionSummary.json"
#endregion #1 Script Configuration Variables

#region #2 Execution Functions

function Invoke-AllUnitTests {
    [CmdletBinding()]
    param()

    process {
        $ScriptDirectoryPath = $PSScriptRoot
        if ([string]::IsNullOrWhiteSpace($ScriptDirectoryPath)) {
            $ScriptDirectoryPath = (Get-Location).Path
        }

        $OutputLines = [System.Collections.Generic.List[string]]::new()
        $OutputLines.Add($GlobalCategoryBulletMarker + $GlobalCategoryRunnerTitle)

        $TotalSuitesExecuted = 0
        $FailedSuitesCount = 0

        # Step 1: Run compliance audit exclusively on staged PowerShell script files
        $GitRepositoryRoot = (git rev-parse --show-toplevel 2>$null)
        $StagedScriptFiles = @()
        if (-not [string]::IsNullOrWhiteSpace($GitRepositoryRoot) -and (Test-Path -LiteralPath $GitRepositoryRoot)) {
            $DiscoveredStagedNames = git diff --cached --name-only --diff-filter=ACM "*.ps1" 2>$null
            if ($DiscoveredStagedNames) {
                foreach ($RelativeStagedName in $DiscoveredStagedNames) {
                    $ResolvedStagedPath = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($GitRepositoryRoot, $RelativeStagedName))
                    if (Test-Path -LiteralPath $ResolvedStagedPath) {
                        $StagedScriptFiles += $ResolvedStagedPath
                    }
                }
            }
        }

        # Fall back to primary script if run manually outside a Git staging context
        if ($StagedScriptFiles.Count -eq 0) {
            $TargetScriptPath = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($ScriptDirectoryPath, $GlobalTargetScriptRelativePath))
            if (Test-Path -LiteralPath $TargetScriptPath) {
                $StagedScriptFiles += $TargetScriptPath
            }
        }

        if (Test-Path -LiteralPath $GlobalComplianceAuditScriptPath) {
            . $GlobalComplianceAuditScriptPath
            foreach ($ScriptFileToAudit in $StagedScriptFiles) {
                $TotalSuitesExecuted++
                $AuditResults = Invoke-ScriptGeminiFullAudit -TargetFilePath $ScriptFileToAudit
                $HasAbbreviationViolation = $false
                foreach ($ResultLine in $AuditResults) {
                    if ($ResultLine -match 'abbreviation appears|\d+ functions lack') {
                        $HasAbbreviationViolation = $true
                        break
                    }
                }

                $AuditedBaseName = [System.IO.Path]::GetFileName($ScriptFileToAudit)
                if (-not $HasAbbreviationViolation) {
                    $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + $AuditedBaseName + ' specification compliance verified')
                }
                else {
                    $FailedSuitesCount++
                    $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + $AuditedBaseName + ' specification compliance reported violations')
                }
            }
        }

        # Step 2: Run all discovered test suites
        $DiscoveredSuites = Get-ChildItem -Path $ScriptDirectoryPath -Filter $GlobalTestsFilePattern
        foreach ($SuiteFile in $DiscoveredSuites) {
            $TotalSuitesExecuted++
            $SuitePath = $SuiteFile.FullName

            if ($SuiteFile.Name -like "*$GlobalElevatedTestSuffix") {
                $IsElevated = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
                if (-not $IsElevated -and -not $GlobalIncludeElevatedTests) {
                    $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + $SuiteFile.BaseName + ' skipped (requires administrator elevation)')
                    continue
                }
            }

            try {
                $SuiteAst = [System.Management.Automation.Language.Parser]::ParseFile($SuitePath, [ref]$null, [ref]$null)
                $SuiteFunctionDefinition = $SuiteAst.FindAll({
                    param($SyntaxNode)
                    $SyntaxNode -is [System.Management.Automation.Language.FunctionDefinitionAst] -and
                    $SyntaxNode.Name -like 'Invoke-*Tests'
                }, $true) | Select-Object -First 1

                if ($SuiteFunctionDefinition) {
                    $ExecutionScriptBlock = [scriptblock]::Create(". '$SuitePath'; & '$($SuiteFunctionDefinition.Name)'")
                    $PowerShellInstance = [System.Management.Automation.PowerShell]::Create()
                    [void]$PowerShellInstance.AddScript($ExecutionScriptBlock)
                    $AsyncResult = $PowerShellInstance.BeginInvoke()

                    $TimeoutMilliseconds = $GlobalMaximumSuiteExecutionTimeoutSeconds * 1000
                    $CompletedInTime = $AsyncResult.AsyncWaitHandle.WaitOne($TimeoutMilliseconds)

                    if (-not $CompletedInTime) {
                        $PowerShellInstance.Stop()
                        $PowerShellInstance.Dispose()
                        $FailedSuitesCount++
                        $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + $SuiteFile.BaseName + ' exceeded timeout limit of 30 seconds')
                    }
                    else {
                        $SuiteOutput = $PowerShellInstance.EndInvoke($AsyncResult)
                        $PowerShellInstance.Dispose()
                        $SuitePassed = $true
                        foreach ($OutputEntry in $SuiteOutput) {
                            if ([string]$OutputEntry -match 'failed') {
                                $SuitePassed = $false
                                break
                            }
                        }

                        if ($SuitePassed) {
                            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + $SuiteFile.BaseName + ' passed all tests')
                        }
                        else {
                            $FailedSuitesCount++
                            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + $SuiteFile.BaseName + ' reported test failures')
                        }
                    }
                }
                else {
                    $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + $SuiteFile.BaseName + ' had no recognized test functions')
                }
            }
            catch {
                $FailedSuitesCount++
                $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + $SuiteFile.BaseName + ' encountered an execution error')
            }
        }

        $OutputLines.Add($GlobalCategoryBulletMarker + $GlobalCategoryOverallResultTitle)
        if ($FailedSuitesCount -eq 0) {
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'All ' + $TotalSuitesExecuted + ' test verification stages passed successfully')
            $Host.SetShouldExit($GlobalExitCodeSuccess)
        }
        else {
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + $FailedSuitesCount + ' verification stages failed')
            $Host.SetShouldExit($GlobalExitCodeFailure)
        }

        # Ensure per-run log directory exists and purge logs older than retention threshold
        $LogsDirectoryPath = [System.IO.Path]::Combine($ScriptDirectoryPath, $GlobalLogsDirectoryName)
        if (-not (Test-Path -LiteralPath $LogsDirectoryPath)) {
            [void][System.IO.Directory]::CreateDirectory($LogsDirectoryPath)
        }

        $ThresholdDate = (Get-Date).AddDays(-$GlobalLogRetentionDays)
        $ExpiredLogFiles = Get-ChildItem -Path $LogsDirectoryPath -Filter "*$GlobalLogFileExtension" -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -lt $ThresholdDate }
        foreach ($ExpiredFile in $ExpiredLogFiles) {
            try {
                Remove-Item -LiteralPath $ExpiredFile.FullName -Force -ErrorAction Stop
            }
            catch {
                # Catch lock exception and continue without failing the run
            }
        }

        # Write dedicated per-run log file
        $TimestampString = [DateTime]::UtcNow.ToString('yyyyMMdd_HHmmss')
        $LogFileName = $GlobalLogFilePrefix + $TimestampString + $GlobalLogFileExtension
        $LogFilePath = [System.IO.Path]::Combine($LogsDirectoryPath, $LogFileName)
        try {
            [System.IO.File]::WriteAllLines($LogFilePath, $OutputLines)
        }
        catch {
            # Continue silently if log writing encounters an exception
        }

        # Generate consolidated JavaScript Object Notation summary report
        $SummaryReportObject = [PSCustomObject]@{
            TimestampUtc        = [DateTime]::UtcNow.ToString('yyyy-MM-dd HH:mm:ss')
            OverallStatus       = if ($FailedSuitesCount -eq 0) { "PASSED" } else { "FAILED" }
            TotalSuitesExecuted = $TotalSuitesExecuted
            FailedSuitesCount   = $FailedSuitesCount
            OutputLines         = $OutputLines
        }
        $SummaryReportJson = ConvertTo-Json -InputObject $SummaryReportObject -Depth 5
        $SummaryReportPath = [System.IO.Path]::Combine($LogsDirectoryPath, $GlobalSummaryReportFileName)
        try {
            [System.IO.File]::WriteAllText($SummaryReportPath, $SummaryReportJson)
        }
        catch {
            # Continue silently if report writing encounters an exception
        }

        return $OutputLines
    }
} # END function Invoke-AllUnitTests

#endregion #2 Execution Functions

Invoke-AllUnitTests
