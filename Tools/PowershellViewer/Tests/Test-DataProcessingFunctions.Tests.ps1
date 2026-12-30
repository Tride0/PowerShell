#region #0 Header and Synopsis
<#
.SYNOPSIS
    Unit test suite for data processing and utility functions in PoShToUIv3.

.DESCRIPTION
    Validates unique property extraction, case-insensitive property lookups,
    comma separated value cell formatting, wrapper tag generation, and
    menu key binding configuration persistence.
#>
#endregion #0 Header and Synopsis

#region #1 Script Configuration Variables
$GlobalCategoryDataProcessingTestTitle = "Data Processing Functions Verification"
$GlobalCategoryExecutionSummaryTitle = "Test Execution Summary"

$GlobalTargetScriptRelativePath = "..\PoShToUIv3.ps1"

$GlobalTargetFunctionNames = @(
    "Get-UniqueByProperty",
    "Get-ObjectPropertyEntryCaseInsensitive",
    "Test-ObjectPropertyCaseInsensitive",
    "Get-ObjectPropertyCaseInsensitive",
    "Format-CommaSeparatedValuesCellValue",
    "New-WrapperTag",
    "Test-MenuActionKeyBindingConflicts",
    "Get-MenuActionKeyBindingsConfiguration",
    "Save-MenuActionKeyBindingsConfiguration",
    "Reset-MenuActionKeyBindingsConfiguration",
    "Convert-ValueToParameterType",
    "ConvertTo-SafeJsonRepresentation",
    "Format-ConstructedObjectReturnHistory"
)

$GlobalPropertyNameIdentifier = "Identifier"
$GlobalPropertyNameTitle = "Title"
$GlobalPropertyMissingName = "NonExistentProperty"

$GlobalSampleStringValue = "SampleDataValue"
$GlobalSampleNumberValue = 42
$GlobalExpectedDefaultArrayItemState = $false
$GlobalExpectedDefaultDisabledState = $false
$GlobalExpectedDefaultLockedState = $false

$GlobalIndentationWhitespace = '    '
$GlobalItemBulletMarker = '- '
$GlobalCategoryBulletMarker = '* '

$GlobalTemporaryConfigurationFileName = "TemporaryTestConfiguration.json"
#endregion #1 Script Configuration Variables

#region #2 Execution Functions

function Start-FunctionMeasurement {
    param($FunctionName)
} # END function Start-FunctionMeasurement

function Stop-FunctionMeasurement {
    param($FunctionName)
} # END function Stop-FunctionMeasurement

function Invoke-DataProcessingFunctionTests {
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

        foreach ($FunctionDefinition in $DiscoveredFunctions) {
            $FunctionScriptBlock = [scriptblock]::Create($FunctionDefinition.Extent.Text)
            . $FunctionScriptBlock
        }

        $OutputLines = [System.Collections.Generic.List[string]]::new()
        $OutputLines.Add($GlobalCategoryBulletMarker + $GlobalCategoryDataProcessingTestTitle)

        $TotalTestCount = 0
        $PassedTestCount = 0
        $FailedTestCount = 0

        # Test 1: Get-UniqueByProperty deduplication
        $TotalTestCount++
        $SampleItems = @(
            @{ Identifier = 1; Title = 'First' },
            @{ Identifier = 2; Title = 'Second' },
            @{ Identifier = 1; Title = 'DuplicateFirst' }
        )
        $DeduplicationResult = $SampleItems | Get-UniqueByProperty -Property $GlobalPropertyNameIdentifier
        if ($DeduplicationResult.List.Count -eq 2 -and $DeduplicationResult.Removed.Count -eq 1) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Unique property deduplication verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Unique property deduplication verification failed')
        }

        # Test 2: Get-ObjectPropertyEntryCaseInsensitive with dictionary
        $TotalTestCount++
        $TestDictionary = @{ "CaseInsensitiveKey" = $GlobalSampleStringValue }
        $DictionaryEntryResult = Get-ObjectPropertyEntryCaseInsensitive -InputObject $TestDictionary -PropertyName "caseinsensitivekey"
        if ($null -ne $DictionaryEntryResult -and $DictionaryEntryResult.Value -eq $GlobalSampleStringValue) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Dictionary case-insensitive lookup verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Dictionary case-insensitive lookup verification failed')
        }

        # Test 3: Get-ObjectPropertyEntryCaseInsensitive with PSCustomObject
        $TotalTestCount++
        $TestCustomObject = [PSCustomObject]@{ CustomProperty = $GlobalSampleNumberValue }
        $CustomObjectEntryResult = Get-ObjectPropertyEntryCaseInsensitive -InputObject $TestCustomObject -PropertyName "CUSTOMPROPERTY"
        if ($null -ne $CustomObjectEntryResult -and $CustomObjectEntryResult.Value -eq $GlobalSampleNumberValue) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Custom object case-insensitive lookup verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Custom object case-insensitive lookup verification failed')
        }

        # Test 4: Test-ObjectPropertyCaseInsensitive presence check
        $TotalTestCount++
        $PropertyExistsResult = Test-ObjectPropertyCaseInsensitive -InputObject $TestDictionary -PropertyName "CASEINSENSITIVEKEY"
        $PropertyMissingResult = Test-ObjectPropertyCaseInsensitive -InputObject $TestDictionary -PropertyName $GlobalPropertyMissingName
        if ($PropertyExistsResult -and (-not $PropertyMissingResult)) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Case-insensitive property presence verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Case-insensitive property presence verification failed')
        }

        # Test 5: Get-ObjectPropertyCaseInsensitive value retrieval
        $TotalTestCount++
        $RetrievedValue = Get-ObjectPropertyCaseInsensitive -InputObject $TestCustomObject -PropertyName "customproperty"
        $MissingValue = Get-ObjectPropertyCaseInsensitive -InputObject $TestCustomObject -PropertyName $GlobalPropertyMissingName
        if ($RetrievedValue -eq $GlobalSampleNumberValue -and $null -eq $MissingValue) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Case-insensitive value extraction verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Case-insensitive value extraction verification failed')
        }

        # Test 6: Format-CommaSeparatedValuesCellValue scalar preservation and object compression
        $TotalTestCount++
        $ScalarFormatted = Format-CommaSeparatedValuesCellValue -Value $GlobalSampleStringValue
        $ComplexFormatted = Format-CommaSeparatedValuesCellValue -Value @{ SubKey = 'SubValue' }
        if ($ScalarFormatted -eq $GlobalSampleStringValue -and $ComplexFormatted.Contains('SubKey')) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Comma separated value cell formatting verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Comma separated value cell formatting verification failed')
        }

        # Test 7: New-WrapperTag construction defaults
        $TotalTestCount++
        $GeneratedTag = New-WrapperTag -Type 'System.String' -ArrayItem $GlobalExpectedDefaultArrayItemState -OriginalTitle 'Original'
        if ($GeneratedTag.Type -eq 'System.String' -and
            $GeneratedTag.ArrayItem -eq $GlobalExpectedDefaultArrayItemState -and
            $GeneratedTag.IsDisabled -eq $GlobalExpectedDefaultDisabledState -and
            $GeneratedTag.IsLocked -eq $GlobalExpectedDefaultLockedState) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Wrapper tag default properties verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Wrapper tag default properties verification failed')
        }

        # Test 8: Menu action key binding persistence save and reload
        $TotalTestCount++
        $TemporaryConfigurationPath = [System.IO.Path]::Combine([System.IO.Path]::GetTempPath(), $GlobalTemporaryConfigurationFileName)
        $CustomKeyBindingsToSave = @{
            Search    = 'Ctrl+Shift+F'
            Construct = 'F6'
        }
        $SaveSuccess = Save-MenuActionKeyBindingsConfiguration -KeyBindings $CustomKeyBindingsToSave -ConfigurationFilePath $TemporaryConfigurationPath
        $MenuActionKeyBindings = @{
            Search    = 'Ctrl+F'
            Construct = 'F5'
        }
        $LoadedKeyBindings = Get-MenuActionKeyBindingsConfiguration -ConfigurationFilePath $TemporaryConfigurationPath
        if ($SaveSuccess -and $LoadedKeyBindings.Search -eq 'Ctrl+Shift+F' -and $LoadedKeyBindings.Construct -eq 'F6') {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Menu key bindings persistence verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Menu key bindings persistence verification failed')
        }
        if (Test-Path -LiteralPath $TemporaryConfigurationPath) {
            Remove-Item -LiteralPath $TemporaryConfigurationPath -Force -ErrorAction SilentlyContinue
        }

        # Test 9: Test-MenuActionKeyBindingConflicts collision detection and alias normalization
        $TotalTestCount++
        $CollidingKeyBindings = @{
            Search    = 'Ctrl+F'
            Construct = 'Control+F'
            Clear     = 'Ctrl+Add'
            Delete    = 'Ctrl+Plus'
        }
        $DiscoveredConflicts = Test-MenuActionKeyBindingConflicts -KeyBindings $CollidingKeyBindings -WarningAction SilentlyContinue
        if ($DiscoveredConflicts.Count -eq 2) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Key binding collision detection and alias normalization verified')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Key binding collision detection verification failed')
        }

        # Test 10: Reset-MenuActionKeyBindingsConfiguration default restoration
        $TotalTestCount++
        $script:KeyboardShortcutUnboundPlaceholder = 'CUSTOM_PLACEHOLDER'
        $script:MenuActionKeyBindings = @{ Search = 'Custom' }
        Reset-MenuActionKeyBindingsConfiguration
        if ($script:KeyboardShortcutUnboundPlaceholder -eq '[Unbound]' -and $script:MenuActionKeyBindings.Search -eq 'Ctrl+F') {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Menu key bindings reset to defaults verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Menu key bindings reset to defaults verification failed')
        }

        # Test 11: Schema version persistence in configuration file
        $TotalTestCount++
        $TemporaryVersionConfigurationPath = [System.IO.Path]::Combine([System.IO.Path]::GetTempPath(), "TemporaryVersionConfiguration.json")
        $SaveVersionSuccess = Save-MenuActionKeyBindingsConfiguration -KeyBindings @{ Search = 'Ctrl+F' } -ConfigurationFilePath $TemporaryVersionConfigurationPath
        $RawConfigurationContent = if (Test-Path -LiteralPath $TemporaryVersionConfigurationPath) { Get-Content -LiteralPath $TemporaryVersionConfigurationPath -Raw | ConvertFrom-Json } else { $null }
        if ($SaveVersionSuccess -and $RawConfigurationContent -and $RawConfigurationContent.SchemaVersion -eq 1) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Schema version persistence verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Schema version persistence verification failed')
        }
        if (Test-Path -LiteralPath $TemporaryVersionConfigurationPath) {
            Remove-Item -LiteralPath $TemporaryVersionConfigurationPath -Force -ErrorAction SilentlyContinue
        }

        # Test 12: Convert-ValueToParameterType primitive and enumeration conversions
        $TotalTestCount++
        $ConvertedInteger = Convert-ValueToParameterType -InputValue '42' -TargetType ([int])
        $ConvertedBoolean = Convert-ValueToParameterType -InputValue 'True' -TargetType ([bool])
        $ConvertedEnumerationValue = Convert-ValueToParameterType -InputValue 'Warning' -TargetType ([System.Diagnostics.EventLogEntryType])
        if ($ConvertedInteger -eq 42 -and $ConvertedBoolean -eq $true -and $ConvertedEnumerationValue -eq [System.Diagnostics.EventLogEntryType]::Warning) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Parameter type conversions verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Parameter type conversions verification failed')
        }

        # Test 13: Convert-ValueToParameterType null value and type compatibility preservation
        $TotalTestCount++
        $NullConvertedValue = Convert-ValueToParameterType -InputValue $null -TargetType ([string])
        $OriginalObject = [System.Version]::new('1.2.3.4')
        $PreservedObject = Convert-ValueToParameterType -InputValue $OriginalObject -TargetType ([System.Version])
        if ($null -eq $NullConvertedValue -and $PreservedObject -eq $OriginalObject) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Null and type compatibility handling verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Null and type compatibility handling verification failed')
        }

        # Test 14: ConvertTo-SafeJsonRepresentation serialization of standard object
        $TotalTestCount++
        $StandardTestObject = @{ Name = 'Sample'; Value = 123 }
        $SafeJsonOutput = ConvertTo-SafeJsonRepresentation -InputTargetObject $StandardTestObject -SerializationDepth 5
        if ($SafeJsonOutput -match '"Name":\s*"Sample"' -and $SafeJsonOutput -match '"Value":\s*123') {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Safe JSON representation serialization verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Safe JSON representation serialization verification failed')
        }

        # Test 15: ConvertTo-SafeJsonRepresentation circular reference detection and substitution
        $TotalTestCount++
        $CircularObjectPrimary = @{ Name = 'Primary' }
        $CircularObjectSecondary = @{ Name = 'Secondary'; Parent = $CircularObjectPrimary }
        $CircularObjectPrimary['Child'] = $CircularObjectSecondary
        $CircularReferenceResult = ConvertTo-SafeJsonRepresentation -InputTargetObject $CircularObjectPrimary -SerializationDepth 5
        if ($CircularReferenceResult -match '\[Circular Reference Detected:') {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Circular reference detection and label substitution verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Circular reference detection and label substitution verification failed')
        }

        # Test 16: Convert-ValueToParameterType JavaScript Object Notation array parsing
        $TotalTestCount++
        $SampleJsonArrayString = '[10, 20, 30]'
        $ConvertedTypedArray = Convert-ValueToParameterType -InputValue $SampleJsonArrayString -TargetType ([int[]])
        if ($ConvertedTypedArray -is [int[]] -and $ConvertedTypedArray.Count -eq 3 -and $ConvertedTypedArray[1] -eq 20) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'JavaScript Object Notation array parameter conversion verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'JavaScript Object Notation array parameter conversion verification failed')
        }

        # Test 17: Convert-ValueToParameterType malformed array exception throwing
        $TotalTestCount++
        $MalformedJsonArrayString = '[10, 20,'
        $ExceptionThrown = $false
        try {
            [void](Convert-ValueToParameterType -InputValue $MalformedJsonArrayString -TargetType ([int[]]) -ThrowOnConversionFailure)
        }
        catch {
            $ExceptionThrown = $true
        }
        if ($ExceptionThrown) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Malformed array parameter exception throwing verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Malformed array parameter exception throwing verification failed')
        }

        # Test 18: Format-ConstructedObjectReturnHistory truncation threshold enforcement
        $TotalTestCount++
        $script:ReturnDrawerSerializationTruncationThreshold = 50
        $script:ConstructedObjectReturnHistoryList = [System.Collections.Generic.List[string]]::new()
        $LongReturnEntry = 'A' * 100
        $script:ConstructedObjectReturnHistoryList.Add($LongReturnEntry)
        $TruncatedFormattedOutput = Format-ConstructedObjectReturnHistory -Truncate $true
        $FullFormattedOutput = Format-ConstructedObjectReturnHistory -Truncate $false
        if ($TruncatedFormattedOutput -match '\[Truncated: 100 characters total' -and $FullFormattedOutput.Length -eq 100) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Return drawer history truncation threshold verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Return drawer history truncation threshold verification failed')
        }

        # Test 19: Convert-ValueToParameterType empty input to nullable value type throwing
        $TotalTestCount++
        $EmptyNullableExceptionThrown = $false
        try {
            [void](Convert-ValueToParameterType -InputValue '' -TargetType ([System.Nullable[int]]) -ThrowOnConversionFailure)
        }
        catch {
            $EmptyNullableExceptionThrown = $true
        }
        if ($EmptyNullableExceptionThrown) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Empty input to nullable value type exception throwing verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Empty input to nullable value type exception throwing verification failed')
        }

        $OutputLines.Add($GlobalCategoryBulletMarker + $GlobalCategoryExecutionSummaryTitle)
        $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + $PassedTestCount + ' of ' + $TotalTestCount + ' unit tests passed')

        return $OutputLines
    }
} # END function Invoke-DataProcessingFunctionTests

#endregion #2 Execution Functions

