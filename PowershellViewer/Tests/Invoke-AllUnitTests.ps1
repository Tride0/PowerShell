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
$GlobalLogFileName = "TestExecutionHistory.log"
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
            try {
                $SuiteAst = [System.Management.Automation.Language.Parser]::ParseFile($SuitePath, [ref]$null, [ref]$null)
                $SuiteFunctionDefinition = $SuiteAst.FindAll({
                    param($SyntaxNode)
                    $SyntaxNode -is [System.Management.Automation.Language.FunctionDefinitionAst] -and
                    $SyntaxNode.Name -like 'Invoke-*Tests'
                }, $true) | Select-Object -First 1

                if ($SuiteFunctionDefinition) {
                    . $SuitePath
                    $SuiteOutput = & $SuiteFunctionDefinition.Name
                    $SuitePassed = $true
                    foreach ($OutputEntry in $SuiteOutput) {
                        if ($OutputEntry -match 'failed') {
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

        $LogFilePath = [System.IO.Path]::Combine($ScriptDirectoryPath, $GlobalLogFileName)
        $StatusText = if ($FailedSuitesCount -eq 0) { "PASSED" } else { "FAILED" }
        $TimestampString = [DateTime]::UtcNow.ToString('yyyy-MM-dd HH:mm:ss')
        $LogEntry = "[$TimestampString UTC] Status: $StatusText | Total Stages: $TotalSuitesExecuted | Failed: $FailedSuitesCount"
        try {
            [System.IO.File]::AppendAllText($LogFilePath, $LogEntry + [System.Environment]::NewLine)
        }
        catch {
            # Continue silently if log writing encounters an exception
        }

        return $OutputLines
    }
} # END function Invoke-AllUnitTests

#endregion #2 Execution Functions

Invoke-AllUnitTests
