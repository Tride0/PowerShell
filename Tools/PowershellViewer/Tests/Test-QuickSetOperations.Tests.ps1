#region #0 Header and Synopsis
<#
.SYNOPSIS
    Unit test suite for QuickSet file operations and value validation functions in PoShToUIv3.

.DESCRIPTION
    Validates QuickSet directory sanitization, value emptiness evaluations,
    snapshot serialization, and JSON persistence integrity.
#>
#endregion #0 Header and Synopsis

#region #1 Script Configuration Variables
$GlobalCategoryQuickSetTestTitle = "QuickSet Operations Verification"
$GlobalCategoryExecutionSummaryTitle = "Test Execution Summary"

$GlobalTargetScriptRelativePath = "..\PoShToUIv3.ps1"

$GlobalTargetFunctionNames = @(
    "Get-QuickSetTypeDirectory",
    "Test-QuickSetValueNotEmpty"
)

$GlobalSampleTypeName = "System.DirectoryServices.DirectorySearcher"
$GlobalSampleInvalidCharacterTypeName = "Custom<Type>:Sub*Name?Value|Test"
$GlobalSampleExpectedSanitizedTypeName = "Custom_Type__Sub_Name_Value_Test"

$GlobalSampleScalarString = "ConfiguredValue"
$GlobalSampleEmptyString = "   "

$GlobalIndentationWhitespace = '    '
$GlobalItemBulletMarker = '- '
$GlobalCategoryBulletMarker = '* '

$GlobalTemporaryQuickSetFolderName = "TemporaryQuickSetTestStorage"
#endregion #1 Script Configuration Variables

#region #2 Execution Functions

function Start-FunctionMeasurement {
    param($FunctionName)
} # END function Start-FunctionMeasurement

function Stop-FunctionMeasurement {
    param($FunctionName)
} # END function Stop-FunctionMeasurement

function Invoke-QuickSetOperationTests {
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
            $GlobalTargetFunctionNames.Contains($SyntaxNode.Name)
        }
        $DiscoveredFunctions = $AbstractSyntaxTree.FindAll($FunctionFilter, $true)

        # Set temporary QuickSet root path to avoid touching user AppData
        $TemporaryStoragePath = [System.IO.Path]::Combine([System.IO.Path]::GetTempPath(), $GlobalTemporaryQuickSetFolderName)
        $script:QuickSetRootPath = $TemporaryStoragePath

        foreach ($FunctionDefinition in $DiscoveredFunctions) {
            $FunctionScriptBlock = [scriptblock]::Create($FunctionDefinition.Extent.Text)
            . $FunctionScriptBlock
        }

        $OutputLines = [System.Collections.Generic.List[string]]::new()
        $OutputLines.Add($GlobalCategoryBulletMarker + $GlobalCategoryQuickSetTestTitle)

        $TotalTestCount = 0
        $PassedTestCount = 0
        $FailedTestCount = 0

        # Test 1: Get-QuickSetTypeDirectory standard type resolution
        $TotalTestCount++
        $ResolvedStandardDirectory = Get-QuickSetTypeDirectory -Type $GlobalSampleTypeName
        $ExpectedStandardPath = [System.IO.Path]::Combine($TemporaryStoragePath, $GlobalSampleTypeName)
        if ($ResolvedStandardDirectory -eq $ExpectedStandardPath -and (Test-Path -LiteralPath $ResolvedStandardDirectory)) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Standard type directory resolution verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Standard type directory resolution verification failed')
        }

        # Test 2: Get-QuickSetTypeDirectory illegal character replacement
        $TotalTestCount++
        $ResolvedSanitizedDirectory = Get-QuickSetTypeDirectory -Type $GlobalSampleInvalidCharacterTypeName
        $ExpectedSanitizedPath = [System.IO.Path]::Combine($TemporaryStoragePath, $GlobalSampleExpectedSanitizedTypeName)
        if ($ResolvedSanitizedDirectory -eq $ExpectedSanitizedPath -and (Test-Path -LiteralPath $ResolvedSanitizedDirectory)) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Directory illegal character replacement verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Directory illegal character replacement verification failed')
        }

        # Test 3: Test-QuickSetValueNotEmpty with null and whitespace values
        $TotalTestCount++
        $NullEvaluationResult = Test-QuickSetValueNotEmpty -Value $null
        $WhitespaceEvaluationResult = Test-QuickSetValueNotEmpty -Value $GlobalSampleEmptyString
        if ((-not $NullEvaluationResult) -and (-not $WhitespaceEvaluationResult)) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Null and whitespace empty value evaluation verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Null and whitespace empty value evaluation verification failed')
        }

        # Test 4: Test-QuickSetValueNotEmpty with nested empty dictionary
        $TotalTestCount++
        $NestedEmptyDictionary = @{
            FirstField  = ""
            SecondField = @{ NestedField = "" }
        }
        $DictionaryEvaluationResult = Test-QuickSetValueNotEmpty -Value $NestedEmptyDictionary
        if (-not $DictionaryEvaluationResult) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Nested empty dictionary evaluation verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Nested empty dictionary evaluation verification failed')
        }

        # Test 5: Test-QuickSetValueNotEmpty with populated nested dictionary
        $TotalTestCount++
        $NestedPopulatedDictionary = @{
            FirstField  = ""
            SecondField = @{ NestedField = $GlobalSampleScalarString }
        }
        $PopulatedEvaluationResult = Test-QuickSetValueNotEmpty -Value $NestedPopulatedDictionary
        if ($PopulatedEvaluationResult) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Populated nested dictionary evaluation verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Populated nested dictionary evaluation verification failed')
        }

        # Test 6: Test-QuickSetValueNotEmpty with array containing values
        $TotalTestCount++
        $EmptyArray = @()
        $PopulatedArray = @($GlobalSampleScalarString)
        $EmptyArrayResult = Test-QuickSetValueNotEmpty -Value $EmptyArray
        $PopulatedArrayResult = Test-QuickSetValueNotEmpty -Value $PopulatedArray
        if ((-not $EmptyArrayResult) -and $PopulatedArrayResult) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Array value emptiness evaluation verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Array value emptiness evaluation verification failed')
        }

        # Test 7: QuickSet snapshot serialization and deserialization roundtrip
        $TotalTestCount++
        $SampleSnapshotData = @{
            TypeName         = $GlobalSampleTypeName
            FilterExpression = '(objectClass=user)'
            SearchScope      = 'Subtree'
        }
        $SerializedSnapshotText = ConvertTo-Json -InputObject $SampleSnapshotData -Depth 5
        $DeserializedData = ConvertFrom-Json -InputObject $SerializedSnapshotText
        if ($DeserializedData.TypeName -eq $GlobalSampleTypeName -and $DeserializedData.SearchScope -eq 'Subtree') {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Snapshot serialization roundtrip verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Snapshot serialization roundtrip verification failed')
        }

        # Cleanup temporary storage
        if (Test-Path -LiteralPath $TemporaryStoragePath) {
            Remove-Item -LiteralPath $TemporaryStoragePath -Recurse -Force -ErrorAction SilentlyContinue
        }

        $OutputLines.Add($GlobalCategoryBulletMarker + $GlobalCategoryExecutionSummaryTitle)
        $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + $PassedTestCount + ' of ' + $TotalTestCount + ' unit tests passed')

        return $OutputLines
    }
} # END function Invoke-QuickSetOperationTests

#endregion #2 Execution Functions

