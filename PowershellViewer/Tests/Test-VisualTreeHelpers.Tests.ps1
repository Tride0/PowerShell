#region #0 Header and Synopsis
<#
.SYNOPSIS
    Unit test suite for visual tree and hierarchy traversal helper functions in PoShToUIv3.

.DESCRIPTION
    Validates Resolve-TargetElement and Find-ObjectWhere across object references,
    arrays, multi-level child hierarchies, recursion depth boundaries, and parent traversal.
#>
#endregion #0 Header and Synopsis

#region #1 Script Configuration Variables
$GlobalCategoryTreeTraversalTestTitle = "Visual Tree Traversal Helper Verification"
$GlobalCategoryExecutionSummaryTitle = "Test Execution Summary"

$GlobalTargetScriptRelativePath = "..\PoShToUIv3.ps1"

$GlobalTargetFunctionNames = @(
    "Resolve-TargetElement",
    "Find-ObjectWhere"
)

$GlobalTargetElementNameHeader = "HeaderBorder"
$GlobalTargetElementNameButton = "ActionButton"
$GlobalTargetElementNameDeepLeaf = "DeepLeafElement"
$GlobalTargetElementNameMissing = "NonExistentElement"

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

function Invoke-VisualTreeHelperTests {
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
        $OutputLines.Add($GlobalCategoryBulletMarker + $GlobalCategoryTreeTraversalTestTitle)

        $TotalTestCount = 0
        $PassedTestCount = 0
        $FailedTestCount = 0

        # Test 1: Resolve-TargetElement with raw object
        $TotalTestCount++
        $RawSampleObject = [PSCustomObject]@{ Name = $GlobalTargetElementNameButton }
        $ResolvedRawObject = Resolve-TargetElement -Element $RawSampleObject
        if ($ResolvedRawObject.Name -eq $GlobalTargetElementNameButton) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Raw target element resolution verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Raw target element resolution verification failed')
        }

        # Test 2: Resolve-TargetElement with reference and array unwrapping
        $TotalTestCount++
        $ResolvedReference = Resolve-TargetElement -Element ([ref]$RawSampleObject)
        $ResolvedArrayItem = Resolve-TargetElement -Element @($RawSampleObject)
        if ($ResolvedReference.Name -eq $GlobalTargetElementNameButton -and $ResolvedArrayItem.Name -eq $GlobalTargetElementNameButton) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Reference and array element resolution verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Reference and array element resolution verification failed')
        }

        # Construct in-memory hierarchical tree structure
        $DeepLeafNode = [PSCustomObject]@{
            Name     = $GlobalTargetElementNameDeepLeaf
            Children = @()
            Parent   = $null
        }

        $IntermediateNode = [PSCustomObject]@{
            Name     = 'IntermediateContainer'
            Children = @($DeepLeafNode)
            Parent   = $null
        }
        $DeepLeafNode.Parent = $IntermediateNode

        $SiblingButtonNode = [PSCustomObject]@{
            Name     = $GlobalTargetElementNameButton
            Children = @()
            Parent   = $null
        }

        $RootHeaderNode = [PSCustomObject]@{
            Name     = $GlobalTargetElementNameHeader
            Children = @($IntermediateNode, $SiblingButtonNode)
            Parent   = $null
        }
        $IntermediateNode.Parent = $RootHeaderNode
        $SiblingButtonNode.Parent = $RootHeaderNode

        # Test 3: Find-ObjectWhere single-level child search
        $TotalTestCount++
        $SingleLevelResult = Find-ObjectWhere -Object ([ref]$RootHeaderNode) -FindWhere { $_.Name -eq $GlobalTargetElementNameButton } -FindMax 1
        if ($SingleLevelResult.Count -ge 1 -and $SingleLevelResult[0].Name -eq $GlobalTargetElementNameButton) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Direct child search verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Direct child search verification failed')
        }

        # Test 4: Find-ObjectWhere deep multi-level recursive search
        $TotalTestCount++
        $DeepSearchResult = Find-ObjectWhere -Object ([ref]$RootHeaderNode) -FindWhere { $_.Name -eq $GlobalTargetElementNameDeepLeaf }
        if ($DeepSearchResult.Count -ge 1 -and $DeepSearchResult[0].Name -eq $GlobalTargetElementNameDeepLeaf) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Deep recursive child search verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Deep recursive child search verification failed')
        }

        # Test 5: Find-ObjectWhere depth maximum constraint
        $TotalTestCount++
        $ConstrainedDepthResult = Find-ObjectWhere -Object ([ref]$RootHeaderNode) -FindWhere { $_.Name -eq $GlobalTargetElementNameDeepLeaf } -DepthMax 0
        if ($null -eq $ConstrainedDepthResult -or $ConstrainedDepthResult.Count -eq 0) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Depth boundary constraint verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Depth boundary constraint verification failed')
        }

        # Test 6: Find-ObjectWhere parent property traversal
        $TotalTestCount++
        $ParentSearchResult = Find-ObjectWhere -Object ([ref]$DeepLeafNode) -FindWhere { $_.Name -eq $GlobalTargetElementNameHeader } -DigProperties @('Parent') -FindMax 1
        if ($ParentSearchResult.Count -ge 1 -and $ParentSearchResult[0].Name -eq $GlobalTargetElementNameHeader) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Parent traversal search verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Parent traversal search verification failed')
        }

        # Test 7: Find-ObjectWhere non-existent search criteria
        $TotalTestCount++
        $MissingSearchResult = Find-ObjectWhere -Object ([ref]$RootHeaderNode) -FindWhere { $_.Name -eq $GlobalTargetElementNameMissing }
        if ($null -eq $MissingSearchResult -or $MissingSearchResult.Count -eq 0) {
            $PassedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Non-matching criteria search verified successfully')
        }
        else {
            $FailedTestCount++
            $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + 'Non-matching criteria search verification failed')
        }

        $OutputLines.Add($GlobalCategoryBulletMarker + $GlobalCategoryExecutionSummaryTitle)
        $OutputLines.Add($GlobalIndentationWhitespace + $GlobalItemBulletMarker + $PassedTestCount + ' of ' + $TotalTestCount + ' unit tests passed')

        return $OutputLines
    }
} # END function Invoke-VisualTreeHelperTests

#endregion #2 Execution Functions
