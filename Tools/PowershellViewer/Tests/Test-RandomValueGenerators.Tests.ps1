#region #0 Header and Synopsis
<#
.SYNOPSIS
    Unit test suite for random value generation functions.

.DESCRIPTION
    Validates regular expression generation, character set generation, quantifier bounds,
    and length constraints while enforcing Gemini coding specifications.
#>
#endregion #0 Header and Synopsis

#region #1 Script Configuration Variables
$GlobalCategoryTestExecutionTitle = "Random Value Generator Verification"
$GlobalCategoryResultSummaryTitle = "Test Execution Summary"

$GlobalTargetScriptRelativePath = "..\PoShToUIv3.ps1"
$GlobalTargetFunctionRegularExpressionName = "Get-RandomStringFromRegularExpression"
$GlobalTargetFunctionCustomStringName = "Get-RandomCustomString"

$GlobalTestPatternDigits = '\d{3}-\d{4}'
$GlobalVerificationPatternDigits = '^\d{3}-\d{4}$'

$GlobalTestPatternUppercase = '[A-Z]{5}'
$GlobalVerificationPatternUppercase = '^[A-Z]{5}$'

$GlobalTestPatternNegatedDigits = '[^\d]{4}'
$GlobalVerificationPatternNegatedDigits = '^[^\d]{4}$'

$GlobalTestPatternAlternation = '(Alpha|Beta|Gamma)'
$GlobalVerificationPatternAlternation = '^(Alpha|Beta|Gamma)$'

$GlobalTestPatternRepetitionRange = '[a-z]{3,6}'
$GlobalVerificationPatternRepetitionRange = '^[a-z]{3,6}$'

$GlobalTestLengthValue = 16
$GlobalSampleExecutionIterationCount = 5

$GlobalIndentationWhitespace = '    '
$GlobalItemBulletMarker = '- '
$GlobalCategoryBulletMarker = '* '

$GlobalConsoleColorSuccess = 'Green'
$GlobalConsoleColorFailure = 'Red'
#endregion #1 Script Configuration Variables

#region #2 Execution Functions

function Start-FunctionMeasurement {
    param($FunctionName)
} # END function Start-FunctionMeasurement

function Stop-FunctionMeasurement {
    param($FunctionName)
} # END function Stop-FunctionMeasurement

function Invoke-RandomValueGeneratorTests {
    [CmdletBinding()]
    param()

    process {
        $ScriptDirectoryPath = $PSScriptRoot
        if ([string]::IsNullOrWhiteSpace($ScriptDirectoryPath)) {
            $ScriptDirectoryPath = (Get-Location).Path
        }

        $TargetScriptPath = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($ScriptDirectoryPath, $GlobalTargetScriptRelativePath))
        if (-not (Test-Path -LiteralPath $TargetScriptPath)) {
            Write-Error -Message "Target script not located at $TargetScriptPath"
            return $null
        }

        # Parse AST to extract target functions cleanly without running User Interface dialog
        $ParserErrors = $null
        $TokenCollection = $null
        $AbstractSyntaxTree = [System.Management.Automation.Language.Parser]::ParseFile(
            $TargetScriptPath,
            [ref]$TokenCollection,
            [ref]$ParserErrors
        )

        $FunctionFilter = {
            param($SyntaxNode)
            $SyntaxNode -is [System.Management.Automation.Language.FunctionDefinitionAst] -and
            ($SyntaxNode.Name -eq $GlobalTargetFunctionRegularExpressionName -or $SyntaxNode.Name -eq $GlobalTargetFunctionCustomStringName)
        }
        $DiscoveredFunctions = $AbstractSyntaxTree.FindAll($FunctionFilter, $true)

        foreach ($FunctionDefinition in $DiscoveredFunctions) {
            $FunctionScriptBlock = [scriptblock]::Create($FunctionDefinition.Extent.Text)
            . $FunctionScriptBlock
        }

        $OutputLines = [System.Collections.Generic.List[string]]::new()
        $OutputLines.Add($GlobalCategoryBulletMarker + $GlobalCategoryTestExecutionTitle)

        $TotalTestCount = 0
        $PassedTestCount = 0
        $FailedTestCount = 0

        # Test 1: Digit pattern generation
        $TotalTestCount++
        $DigitTestPassed = $true
        for ($IterationIndex = 0; $IterationIndex -lt $GlobalSampleExecutionIterationCount; $IterationIndex++) {
            $GeneratedDigits = Get-RandomStringFromRegularExpression -Pattern $GlobalTestPatternDigits
            if ($GeneratedDigits -notmatch $GlobalVerificationPatternDigits) {
                $DigitTestPassed = $false
                break
            }
        }
        if ($DigitTestPassed) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Digit pattern generation verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Digit pattern generation verification failed')
        }

        # Test 2: Character class uppercase pattern
        $TotalTestCount++
        $UppercaseTestPassed = $true
        for ($IterationIndex = 0; $IterationIndex -lt $GlobalSampleExecutionIterationCount; $IterationIndex++) {
            $GeneratedUppercase = Get-RandomStringFromRegularExpression -Pattern $GlobalTestPatternUppercase
            if ($GeneratedUppercase -notmatch $GlobalVerificationPatternUppercase) {
                $UppercaseTestPassed = $false
                break
            }
        }
        if ($UppercaseTestPassed) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Uppercase character class verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Uppercase character class verification failed')
        }

        # Test 3: Negated character class pattern
        $TotalTestCount++
        $NegatedTestPassed = $true
        for ($IterationIndex = 0; $IterationIndex -lt $GlobalSampleExecutionIterationCount; $IterationIndex++) {
            $GeneratedNegated = Get-RandomStringFromRegularExpression -Pattern $GlobalTestPatternNegatedDigits
            if ($GeneratedNegated -notmatch $GlobalVerificationPatternNegatedDigits) {
                $NegatedTestPassed = $false
                break
            }
        }
        if ($NegatedTestPassed) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Negated character class verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Negated character class verification failed')
        }

        # Test 4: Alternation branch pattern
        $TotalTestCount++
        $AlternationTestPassed = $true
        for ($IterationIndex = 0; $IterationIndex -lt $GlobalSampleExecutionIterationCount; $IterationIndex++) {
            $GeneratedAlternation = Get-RandomStringFromRegularExpression -Pattern $GlobalTestPatternAlternation
            if ($GeneratedAlternation -notmatch $GlobalVerificationPatternAlternation) {
                $AlternationTestPassed = $false
                break
            }
        }
        if ($AlternationTestPassed) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Alternation branch selection verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Alternation branch selection verification failed')
        }

        # Test 5: Repetition range quantifier pattern
        $TotalTestCount++
        $RangeTestPassed = $true
        for ($IterationIndex = 0; $IterationIndex -lt $GlobalSampleExecutionIterationCount; $IterationIndex++) {
            $GeneratedRange = Get-RandomStringFromRegularExpression -Pattern $GlobalTestPatternRepetitionRange
            if ($GeneratedRange -notmatch $GlobalVerificationPatternRepetitionRange) {
                $RangeTestPassed = $false
                break
            }
        }
        if ($RangeTestPassed) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Repetition range quantifier verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Repetition range quantifier verification failed')
        }

        # Test 6: Custom character set generator with explicit length
        $TotalTestCount++
        $CustomConfiguration = @{
            GenerationMode   = 'CharacterSets'
            IncludeUppercase = $true
            IncludeLowercase = $true
            IncludeNumbers   = $false
            IncludeSymbols   = $false
            Length           = $GlobalTestLengthValue
        }
        $GeneratedCustomString = Get-RandomCustomString -Configuration $CustomConfiguration -Length $GlobalTestLengthValue
        if ($GeneratedCustomString.Length -eq $GlobalTestLengthValue) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Custom string length constraint verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Custom string length constraint verification failed')
        }

        # Test 7: Custom character set generator in regular expression mode
        $TotalTestCount++
        $RegularExpressionModeConfiguration = @{
            GenerationMode             = 'RegularExpression'
            RegularExpressionPattern   = $GlobalTestPatternDigits
            UnboundedRepetitionMaximum = 5
        }
        $GeneratedModeString = Get-RandomCustomString -Configuration $RegularExpressionModeConfiguration
        if ($GeneratedModeString -match $GlobalVerificationPatternDigits) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Custom generator regular expression mode verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Custom generator regular expression mode verification failed')
        }

        $OutputLines.Add($GlobalCategoryBulletMarker + $GlobalCategoryResultSummaryTitle)
        $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + $PassedTestCount + ' of ' + $TotalTestCount + ' unit tests passed')

        return $OutputLines
    }
} # END function Invoke-RandomValueGeneratorTests

#endregion #2 Execution Functions
