#region #0 Header and Synopsis
<#
.SYNOPSIS
    Unit test suite for array slot item counting, re-indexing, and position reordering.

.DESCRIPTION
    Validates Get-ArraySlotItemCounts, Reset-ArrayIndexes, and Move-ArraySlotItem
    across varied child item states, index shifts, and swap configurations.
#>
#endregion #0 Header and Synopsis

#region #1 Script Configuration Variables
$GlobalCategoryArraySlotTestTitle = "Array Slot Operations Verification"
$GlobalCategoryExecutionSummaryTitle = "Test Execution Summary"

$GlobalTargetScriptRelativePath = "..\PoShToUIv3.ps1"

$GlobalTargetFunctionNames = @(
    "Resolve-TargetElement",
    "Get-ArraySlotItemCounts",
    "Reset-ArrayIndexes",
    "Move-ArraySlotItem"
)

$GlobalTargetItemNameFirst = "FirstChildItem"
$GlobalTargetItemNameSecond = "SecondChildItem"
$GlobalTargetItemNameThird = "ThirdChildItem"

$GlobalIndexBoxSuffix = "IndexBox"
$GlobalIsLockedPropertyName = "IsLocked"

$GlobalIndentationWhitespace = '    '
$GlobalItemBulletMarker = '- '
$GlobalCategoryBulletMarker = '* '
#endregion #1 Script Configuration Variables

#region #2 Execution Functions

function Start-FunctionMeasurement {
    param($FunctionName)
} # END function Start-FunctionMeasurement

function Stop-FunctionMeasurement {
    param($FunctionName)
} # END function Stop-FunctionMeasurement

function Get-IsLocked {
    param($Object)
    $Target = Resolve-TargetElement $Object
    if ($Target -and $Target.Tag -is [hashtable] -and $Target.Tag.ContainsKey($GlobalIsLockedPropertyName)) {
        return [bool]$Target.Tag[$GlobalIsLockedPropertyName]
    }
    return $false
} # END function Get-IsLocked

function Find-ObjectWhere {
    param(
        [ref]$Object,
        [scriptblock]$FindWhere,
        [string[]]$DigProperties = @('Children'),
        [int]$FindMax = -1
    )
    $FoundItems = [System.Collections.ArrayList]@()
    if ($Object.Value.Tag -is [hashtable] -and $Object.Value.Tag.ContainsKey('IndexBox')) {
        [void]$FoundItems.Add($Object.Value.Tag.IndexBox)
    }
    return $FoundItems
} # END function Find-ObjectWhere

function Invoke-ArraySlotOperationTests {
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

        $ContentSlotElementName = "ContentSlot"
        $IndexBoxNameSuffix = $GlobalIndexBoxSuffix

        foreach ($FunctionDefinition in $DiscoveredFunctions) {
            $FunctionScriptBlock = [scriptblock]::Create($FunctionDefinition.Extent.Text)
            . $FunctionScriptBlock
        }

        $OutputLines = [System.Collections.Generic.List[string]]::new()
        $OutputLines.Add($GlobalCategoryBulletMarker + $GlobalCategoryArraySlotTestTitle)

        $TotalTestCount = 0
        $PassedTestCount = 0
        $FailedTestCount = 0

        # Test 1: Get-ArraySlotItemCounts on empty container
        $TotalTestCount++
        $EmptyContainer = [PSCustomObject]@{ Children = [System.Collections.ArrayList]@() }
        $EmptyCountsResult = Get-ArraySlotItemCounts -ContentSlot $EmptyContainer
        if ($EmptyCountsResult.TotalCount -eq 0 -and $EmptyCountsResult.DisabledCount -eq 0 -and $EmptyCountsResult.EnabledCount -eq 0) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Empty array slot counting verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Empty array slot counting verification failed')
        }

        # Test 2: Get-ArraySlotItemCounts with mixed item states
        $TotalTestCount++
        $EnabledChild = [PSCustomObject]@{
            Name = $GlobalTargetItemNameFirst
            Tag  = @{ IsDisabled = $false; IsLocked = $false }
        }
        $DisabledChild = [PSCustomObject]@{
            Name = $GlobalTargetItemNameSecond
            Tag  = @{ IsDisabled = $true; IsLocked = $false }
        }
        $LockedChild = [PSCustomObject]@{
            Name = $GlobalTargetItemNameThird
            Tag  = @{ IsDisabled = $false; IsLocked = $true }
        }

        $MixedContainer = [PSCustomObject]@{
            Children = [System.Collections.ArrayList]@($EnabledChild, $DisabledChild, $LockedChild)
        }
        $MixedCountsResult = Get-ArraySlotItemCounts -ContentSlot $MixedContainer -IncludeLocked
        if ($MixedCountsResult.TotalCount -eq 3 -and $MixedCountsResult.DisabledCount -eq 1 -and $MixedCountsResult.EnabledCount -eq 2 -and $MixedCountsResult.LockedCount -eq 1) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Mixed item states counting verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Mixed item states counting verification failed')
        }

        # Test 3: Reset-ArrayIndexes sequential index number re-assignment
        $TotalTestCount++
        $FirstBox = [PSCustomObject]@{ Text = '99' }
        $SecondBox = [PSCustomObject]@{ Text = '99' }
        $ChildItemOne = [PSCustomObject]@{
            Tag = @{ IndexBox = $FirstBox }
        }
        $ChildItemTwo = [PSCustomObject]@{
            Tag = @{ IndexBox = $SecondBox }
        }
        $ArraySlotContainer = [PSCustomObject]@{
            Name     = "ContentSlot"
            Children = [System.Collections.ArrayList]@($ChildItemOne, $ChildItemTwo)
        }
        Reset-ArrayIndexes -ItemInArray ([ref]$ArraySlotContainer)
        if ($FirstBox.Text -eq '1' -and $SecondBox.Text -eq '2') {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Sequential index re-numbering verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Sequential index re-numbering verification failed')
        }

        # Test 4: Move-ArraySlotItem shift item position
        $TotalTestCount++
        $ItemAlpha = [PSCustomObject]@{ Name = 'Alpha'; Tag = @{} }
        $ItemBravo = [PSCustomObject]@{ Name = 'Bravo'; Tag = @{} }
        $ItemCharlie = [PSCustomObject]@{ Name = 'Charlie'; Tag = @{} }

        $ReorderContainer = [PSCustomObject]@{
            Name     = "ContentSlot"
            Children = [System.Collections.ArrayList]@($ItemAlpha, $ItemBravo, $ItemCharlie)
        }
        Move-ArraySlotItem -ArrayContainer $ReorderContainer -SourceItem $ItemAlpha -TargetIndex 2
        if ($ReorderContainer.Children[0].Name -eq 'Bravo' -and $ReorderContainer.Children[2].Name -eq 'Alpha') {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Item position shift verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Item position shift verification failed')
        }

        # Test 5: Move-ArraySlotItem swap mode
        $TotalTestCount++
        $SwapContainer = [PSCustomObject]@{
            Name     = "ContentSlot"
            Children = [System.Collections.ArrayList]@($ItemBravo, $ItemCharlie, $ItemAlpha)
        }
        Move-ArraySlotItem -ArrayContainer $SwapContainer -SourceItem $ItemBravo -TargetIndex 2 -SwapMode -DestinationItem $ItemAlpha
        if ($SwapContainer.Children[0].Name -eq 'Alpha' -and $SwapContainer.Children[2].Name -eq 'Bravo') {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Item position swap mode verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Item position swap mode verification failed')
        }

        $OutputLines.Add($GlobalCategoryBulletMarker + $GlobalCategoryExecutionSummaryTitle)
        $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + $PassedTestCount + ' of ' + $TotalTestCount + ' unit tests passed')

        return $OutputLines
    }
} # END function Invoke-ArraySlotOperationTests

#endregion #2 Execution Functions
