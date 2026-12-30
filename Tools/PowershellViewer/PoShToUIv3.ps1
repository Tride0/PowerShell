<# PowerShellToUserInterface
    Project:
        - Dynamic PowerShell Object Viewer
        - User Interface is created using PowerShell
        - No hardcoded User Interface
        - No Abbreviations
        - Tag property should be used to store information that is used often or later.

    To Do
        6. Array - AsBlock (Delimiter*) - * Default is Comma; NewLine is always an additional delimiter (NewLine explanation in ToolTip); When AsBlock is clicked it changes to 'Default' and vice versa
        7. Dropdown - Sort, Search, Filter
        8. Construct Button - Indicators
            Turns Green when it's created
                Clears error, where ever that goes
            Turns Red when it errors
                Tooltip should show error, or somewhere
            Turns Yellow when something changes inside the form to indiciate the Object doesn't match the fields.
            Fields with values will be highlighted.
            Fields get marked as required (*) when the object requires additional fields with filled in fields.
        10. Password - How to save securely?
        11. Menu to Select Type from a DropDown that Dynamically searches available types

    Test Types:
        System.String[]
        System.Windows.Automation.DockPosition
        System.DirectoryServices.Protocols.LdapConnection
        System.DirectoryServices.DirectorySearcher
        System.Diagnostics.EventLog
#>

#region #0 Variables

[string]$TypeToShow = 'System.Text.StringBuilder[]'
[string]$Title = ($TypeToShow.Split('.')[-1] + $(if ($TypeToShow -like '*`[`]') { 's' })) -replace '\[\]', ''

[double]$script:FunctionMeasurementConsoleMinimumMilliseconds = 100.0
[bool]$script:EnableFunctionProfiling = $false

[string]$SettingsRoot = "$env:APPDATA\PoshToUI"
[string]$QuickSetRootPath = "$SettingsRoot\QuickSet"
[string]$RandomValuesConfigurationFilePath = "$SettingsRoot\RandomValuesConfiguration.json"
$script:GlobalRandomValuesConfiguration = $null

[string[]]$PasswordFields = @(
    'password'
)

[hashtable]$FontSizes = @{
    Default     = 10
    Header      = 16
    MiniHeader  = 12
    Description = 10
    Button      = 14
    Dialog      = 11
    Indicator   = 11
}
$FontFamily = 'Cascadia Mono'
$MonospaceFontFamily = 'Consolas'
$ColorSequence = @(
    '#8879A1'
    '#A194BA'
    '#C1B8D1'
    '#EDEAFA'
)
$HeaderTitleMaximizedForeground = 'Black'
$HeaderDescriptionMaximizedForeground = '#0B132B'
$HeaderTitleMinimizedForeground = '#4E4660'
$HeaderDescriptionMinimizedForeground = '#635978'
[double]$SubMenuOverlapOffset = 0
[string]$DragDropIndicatorBrush = 'DodgerBlue'

# Search Highlight Variables
$SearchMatchHighlightColor = '#F1C40F'
$SearchMatchTextColor = '#1E1E1E'
[double]$SearchMatchBorderThickness = 2.5
$SearchActiveHighlightColor = '#E67E22'
$SearchActiveTextColor = '#FFFFFF'
[double]$SearchActiveBorderThickness = 3.5
$SearchErrorTextColor = '#FF7675'
$SearchFilteredCountTextColor = '#F1C40F'
$SearchBarBorderBrush = '#6C6288'

# Theme Palette Variables
$DialogDarkBackgroundColor = '#2E273D'
$PopupDarkBackgroundColor = '#251F33'
$InputDarkBackgroundColor = '#3D3452'
$ButtonPrimaryBackgroundColor = '#504368'
$ButtonPrimaryBorderBrush = '#8879A1'
$ControlSecondaryBorderBrush = '#7A6E94'
$ControlForegroundLightColor = '#EDEAFA'
$MainWindowBackgroundColor = '#4C435E'
$DefaultBorderBrushColor = 'Black'
$DefaultForegroundTextColor = 'Black'
$TransparentColorBrush = 'Transparent'
$DisabledControlColor = 'DarkGray'
$ExecutionErrorConsoleColor = 'Red'
$ExecutionWarningConsoleColor = 'DarkYellow'
$ExecutionTraceConsoleColor = 'DarkGray'
$ExecutionDividerConsoleColor = 'DarkRed'

# Dialog & Accent Color Variables
$DialogSuccessTextColor = '#98FB98'
$DialogFeedbackTextColor = '#FFD700'
$DialogErrorTextColor = '#FF6B6B'
$ControlForegroundMutedColor = '#C4B8DE'
$ControlForegroundInfoColor = '#87CEEB'
$PresetActiveHighlightColor = '#A29BFE'

# Window & Layout Dimensions
[double]$MainWindowDefaultWidth = 500
[double]$MainWindowDefaultHeight = 500
[double]$MainWindowMinimumWidth = 500
[double]$MainWindowMinimumHeight = 200

# Small Icon Button & Indicator Dimensions
[double]$IndicatorButtonDimension = 18
[double]$SmallButtonDimension = 20

# Modal Dialog Dimensions
[double]$QuickSetDialogDefaultWidth = 380
[double]$QuickSetDialogDefaultHeight = 160
[double]$ModalDialogButtonHeight = 26
[double]$ModalDialogMargin = 12


# External Format Aliases
[string]$FormatNameJavaScriptObjectNotation = 'JSON'
[string]$FormatNameExtensibleMarkupLanguage = 'XML'
[string]$FormatNameCommaSeparatedValues = 'CSV'

# Legacy Compatibility Aliases
[string]$LegacyViewUserInterfaceAliasName = 'ViewUI'

# Configurable Menu Action Key Binding Definitions
[hashtable]$DefaultMenuActionKeyBindings = @{
    Search                  = 'Ctrl+F'
    CloseSearch             = 'Esc'
    NextMatch               = 'Enter'
    PreviousMatch           = 'Shift+Enter'
    ToggleRegularExpression = 'Alt+R'
    AlternateBehavior       = 'Shift'
    SwapPositions           = 'Shift'
    Copy                    = 'Ctrl+C'
    Paste                   = 'Ctrl+V'
    Clear                   = 'Ctrl+Delete'
    Randomize               = 'Ctrl+R'
    Lock                    = 'Ctrl+L'
    Disable                 = 'Ctrl+D'
    Delete                  = 'Delete'
    Construct               = 'F5'
    QuickSetSave            = 'Ctrl+S'
    QuickSetRefresh         = 'Ctrl+Shift+R'
}
[hashtable]$MenuActionKeyBindings = $DefaultMenuActionKeyBindings.Clone()

# Key Binding Validation Exemption Definitions
[string[]]$KeyBindingExemptActionNames = @(
    'AlternateBehavior',
    'SwapPositions'
)

# Key Binding Validation Dialog Configurations
[string]$KeyBindingConflictDialogTitle = 'Keyboard Shortcut Conflict'
[string]$KeyBindingConflictDialogMessageFormat = "The following keyboard shortcut conflict was detected:`n{0}"

# Key Binding Configuration Property Names
[string]$ConfigurationPropertyKeyBindings = 'KeyBindings'
[string]$ConfigurationPropertyUnboundPlaceholder = 'UnboundPlaceholder'
[string]$ConfigurationPropertySchemaVersion = 'SchemaVersion'

# Key Binding Configuration Schema Version
[int]$KeyBindingConfigurationSchemaVersion = 1

# Keyboard Shortcut Unbound Placeholder
[string]$DefaultKeyboardShortcutUnboundPlaceholder = '[Unbound]'
[string]$KeyboardShortcutUnboundPlaceholder = $DefaultKeyboardShortcutUnboundPlaceholder

$ResolveKeyboardShortcutDisplayText = {
    param([string]$ShortcutSequence)
    if ([string]::IsNullOrWhiteSpace($ShortcutSequence)) {
        return $KeyboardShortcutUnboundPlaceholder
    }
    return $ShortcutSequence
}

# Keyboard Shortcut Display Text
[string]$KeyboardShortcutSearchText = & $ResolveKeyboardShortcutDisplayText $MenuActionKeyBindings.Search
[string]$KeyboardShortcutCloseSearchText = & $ResolveKeyboardShortcutDisplayText $MenuActionKeyBindings.CloseSearch
[string]$KeyboardShortcutNextMatchText = & $ResolveKeyboardShortcutDisplayText $MenuActionKeyBindings.NextMatch
[string]$KeyboardShortcutPreviousMatchText = & $ResolveKeyboardShortcutDisplayText $MenuActionKeyBindings.PreviousMatch
[string]$KeyboardShortcutToggleRegularExpressionText = & $ResolveKeyboardShortcutDisplayText $MenuActionKeyBindings.ToggleRegularExpression
[string]$KeyboardShortcutAlternateBehaviorText = & $ResolveKeyboardShortcutDisplayText $MenuActionKeyBindings.AlternateBehavior
[string]$KeyboardShortcutSwapPositionsText = & $ResolveKeyboardShortcutDisplayText $MenuActionKeyBindings.SwapPositions
[string]$KeyboardShortcutAlternateBehaviorDisplayText = "[$($KeyboardShortcutAlternateBehaviorText)] Alternate Behavior"
[string]$KeyboardShortcutSwapPositionsDisplayText = "[$($KeyboardShortcutSwapPositionsText)] Swap positions"
[string]$KeyboardShortcutCopyText = & $ResolveKeyboardShortcutDisplayText $MenuActionKeyBindings.Copy
[string]$KeyboardShortcutPasteText = & $ResolveKeyboardShortcutDisplayText $MenuActionKeyBindings.Paste
[string]$KeyboardShortcutClearText = & $ResolveKeyboardShortcutDisplayText $MenuActionKeyBindings.Clear
[string]$KeyboardShortcutRandomizeText = & $ResolveKeyboardShortcutDisplayText $MenuActionKeyBindings.Randomize
[string]$KeyboardShortcutLockText = & $ResolveKeyboardShortcutDisplayText $MenuActionKeyBindings.Lock
[string]$KeyboardShortcutDisableText = & $ResolveKeyboardShortcutDisplayText $MenuActionKeyBindings.Disable
[string]$KeyboardShortcutDeleteText = & $ResolveKeyboardShortcutDisplayText $MenuActionKeyBindings.Delete
[string]$KeyboardShortcutConstructText = & $ResolveKeyboardShortcutDisplayText $MenuActionKeyBindings.Construct
[string]$KeyboardShortcutQuickSetSaveText = & $ResolveKeyboardShortcutDisplayText $MenuActionKeyBindings.QuickSetSave
[string]$KeyboardShortcutQuickSetRefreshText = & $ResolveKeyboardShortcutDisplayText $MenuActionKeyBindings.QuickSetRefresh

# Shared User Interface Configuration Values
[hashtable]$UserInterfaceConfiguration = @{
    AlignmentCenter        = 'Center'
    AlignmentLeft          = 'Left'
    AlignmentRight         = 'Right'
    AlignmentStretch       = 'Stretch'
    OrientationVertical    = 'Vertical'
    OrientationHorizontal  = 'Horizontal'
    VisibilityVisible      = 'Visible'
    VisibilityCollapsed    = 'Collapsed'
    ActionPromptSave       = 'Save'
    ActionPromptCancel     = 'Cancel'
    TagPropertyIsDisabled  = 'IsDisabled'
    TagPropertyIsLocked    = 'IsLocked'
    TagPropertyActiveQuick = 'ActiveQuickSet'
    TagPropertyArrayItem   = 'ArrayItem'
    ControlCursorHand      = 'Hand'
    FontWeightBold         = 'Bold'
}

# Frequently Referenced User Interface Values
[string]$AlignmentCenterValue = $UserInterfaceConfiguration.AlignmentCenter
[string]$AlignmentLeftValue = $UserInterfaceConfiguration.AlignmentLeft
[string]$AlignmentRightValue = $UserInterfaceConfiguration.AlignmentRight
[string]$AlignmentStretchValue = $UserInterfaceConfiguration.AlignmentStretch
[string]$OrientationVerticalValue = $UserInterfaceConfiguration.OrientationVertical
[string]$OrientationHorizontalValue = $UserInterfaceConfiguration.OrientationHorizontal
[string]$VisibilityVisibleValue = $UserInterfaceConfiguration.VisibilityVisible
[string]$VisibilityCollapsedValue = $UserInterfaceConfiguration.VisibilityCollapsed
[string]$ActionPromptResultSave = $UserInterfaceConfiguration.ActionPromptSave
[string]$ActionPromptResultCancel = $UserInterfaceConfiguration.ActionPromptCancel
[string]$TagPropertyIsDisabled = $UserInterfaceConfiguration.TagPropertyIsDisabled
[string]$TagPropertyIsLocked = $UserInterfaceConfiguration.TagPropertyIsLocked
[string]$TagPropertyActiveQuickSet = $UserInterfaceConfiguration.TagPropertyActiveQuick
[string]$TagPropertyArrayItem = $UserInterfaceConfiguration.TagPropertyArrayItem
[string]$ControlCursorHandValue = $UserInterfaceConfiguration.ControlCursorHand
[string]$FontWeightBoldValue = $UserInterfaceConfiguration.FontWeightBold

# User Interface Element Names
$WindowName = 'Window'
$WindowScrollViewerName = 'Window_ScrollViewer'
$WindowScrollViewerStackPanelName = 'Window_ScrollViewer_StackPanel'

$ContentBorderName = 'Wrapper_Border'
$ContentBorderDockName = 'Content_Border_Dock'

$ContentHeaderBorderName = 'Wrapper_Header'
$ContentHeaderBorderStackName = 'Content_Header_Border_Stack'
$ContentHeaderTitleValueName = 'Content_Header_Title_Value'
$ContentHeaderDescriptionValueName = 'Content_Header_Description_Value'
$ContentHeaderTitleBorderName = 'Content_Header_Title_Border'
$ContentHeaderTitleBorderDockName = 'Content_Header_Title_Border_Dock'
$ContentHeaderTitleBorderDockStackName = 'Content_Header_Title_Border_Dock_Stack'

$ContentSlotElementName = 'ContentSlot'
$ContentElementName = 'Content'

$ArrayItemStackName = 'ArrayItemStack'
$ConstructName = 'Construct'

$MenuName = 'Menu'
$ButtonMenuName = 'ButtonMenu'
$UniversalMenuTriggerButtonName = 'UniversalMenuTriggerButton'
$UniversalMenuLockIndicatorButtonName = 'UniversalMenuLockIndicatorButton'
$UniversalMenuDisableIndicatorButtonName = 'UniversalMenuDisableIndicatorButton'
$script:UniversalSharedMenu = $null

$MinimizeMaximizeButtonName = 'MinMaxButton'
$AddArrayItemButtonName = 'AddArrayItemButton'

$RandomValuesButtonNameSuffix = 'RandomValuesButton'
$SortMenuNameSuffix = 'SortMenu'
$DragHandleNameSuffix = 'DragHandle'
$LockUnlockButtonName = 'LockUnlockButton'
$ClearButtonNameSuffix = 'ClearButton'
$DisableEnableButtonNameSuffix = 'DisableEnableButton'
$DeleteButtonNameSuffix = 'DeleteButton'

$ConstructButtonNameSuffix = 'ConstructButton'
$IndexBoxNameSuffix = 'IndexBox'

$CustomDateTimePickerName = 'CustomDateTimePicker'
$ContentDateTimeDisplayTextBoxName = 'DisplayTextBox'

$SearchButtonNameSuffix = 'SearchButton'
$SearchBarNameSuffix = 'SearchBar'
$SearchInputNameSuffix = 'SearchInput'
$SearchCountNameSuffix = 'SearchCount'
$SearchPreviousButtonNameSuffix = 'SearchPrevButton'
$SearchNextButtonNameSuffix = 'SearchNextButton'
$SearchCloseButtonNameSuffix = 'SearchCloseButton'
$SearchRegularExpressionButtonNameSuffix = 'SearchRegexButton'
$SearchActionsButtonNameSuffix = 'SearchActionsButton'

$QuickSetMenuNameSuffix = 'QuickSetMenu'
$QuickSetBadgeNameSuffix = 'QuickSetBadge'
$QuickSetSetMenuNameSuffix = 'QuickSet_Set'
$QuickSetRefreshButtonNameSuffix = 'QuickSet_Refresh'
$QuickSetSaveButtonNameSuffix = 'QuickSet_Save'
$QuickSetRenameButtonNameSuffix = 'QuickSet_Rename'
$QuickSetSaveAsButtonNameSuffix = 'QuickSet_SaveAs'
$QuickSetClearButtonNameSuffix = 'QuickSet_Clear'
$QuickSetCloseButtonNameSuffix = 'QuickSet_Close'
$QuickSetDeleteButtonNameSuffix = 'QuickSet_Delete'

$CopyButtonNameSuffix = 'CopyButton'
$CopyAsMenuNameSuffix = 'CopyAsMenu'
$CopyAsJsonButtonNameSuffix = 'CopyAs_Json'
$CopyAsXmlButtonNameSuffix = 'CopyAs_Xml'
$CopyAsCsvButtonNameSuffix = 'CopyAs_Csv'
$PasteButtonNameSuffix = 'PasteButton'

# User Interface Element Headers, Icons, and Tool Tips
$MinimizeMaximizeButtonMaximizedIcon = '🔽'
$MinimizeMaximizeButtonMaximizedToolTip = "Minimize`n$KeyboardShortcutAlternateBehaviorDisplayText"
$MinimizeMaximizeButtonMinimizedIcon = '🔼'
$MinimizeMaximizeButtonMinimizedToolTip = "Maximize`n$KeyboardShortcutAlternateBehaviorDisplayText"

$AddArrayItemButtonIcon = '➕'
$AddArrayItemButtonToolTip = "Add a new item to this array"
$ClearButtonHeader = 'Clear Value'
$ClearButtonIcon = '🧹'
$ClearButtonToolTip = "Clear this value"
$ClearButtonAllToolTip = "Clear the value of every item in this array"
$RandomValuesButtonHeader = 'Random Value'
$RandomValuesButtonIcon = '🎲'
$RandomValuesButtonToolTip = "Fill this value with a random value"
$RandomValuesButtonAllToolTip = "Fill every item in this array with random values"
$RandomValuesSettingsButtonIcon = '⚙'
$RandomValuesSettingsButtonToolTip = "Customize random value generation"
$SortMenuHeader = 'Sort'
$SortMenuIcon = '⇅'
$SortMenuToolTip = "Sort the items in this array"
$SortAscendingHeader = 'Ascending'
$SortAscendingIcon = '🔼'
$SortAscendingToolTip = "Sort items in ascending order (A to Z, lowest to highest)"
$SortDescendingHeader = 'Descending'
$SortDescendingIcon = '🔽'
$SortDescendingToolTip = "Sort items in descending order (Z to A, highest to lowest)"
$SortByTitleHeader = 'Title'
$SortByTitleIcon = '🏷️'
$SortByTitleToolTip = "Sort by item title (display name)"
$SortArrayValuesHeader = 'Values'
$SortArrayValuesIcon = '🔤'
$SortArrayValuesToolTip = "Sort by the combined values in this array"
$SortArrayCountHeader = 'Count'
$SortArrayCountIcon = '#️⃣'
$SortArrayCountToolTip = "Sort by the number of items in this array"
$SortMinItemsButtonToolTip = "Requires at least 2 items to sort"
$DisableEnableButtonHeaderDisabled = '❌'
$DisableEnableButtonIconDisabled = $null
$DisableEnableButtonHeaderEnabled = 'Disable'
$DisableEnableButtonIconEnabled = '❌'
$DisableEnableButtonToolTipEnabled = "Disable this item so it is not used when constructing the object"
$DisableEnableButtonToolTipDisabled = "Enable this item so it is used when constructing the object"
$DisableEnableButtonAllToolTipEnabled = "Disable every item in this array so they are not used when constructing the object"
$DisableEnableButtonAllToolTipDisabled = "Enable every item in this array so they are used when constructing the object"
$DeleteButtonHeader = 'Delete'
$DeleteButtonIcon = '🗑'
$DeleteButtonToolTip = "Remove this item from the array"
$DeleteButtonAllToolTip = "Remove every item from this array"
$LockUnlockButtonHeaderLocked = '🔒'
$LockUnlockButtonIconLocked = $null
$LockUnlockButtonHeaderUnlocked = 'Lock'
$LockUnlockButtonIconUnlocked = '🔓'
$LockUnlockButtonToolTipUnlocked = "Lock to protect from Paste, Random Value, and Clear"
$LockUnlockButtonToolTipLocked = "Unlock to allow Paste, Random Value, and Clear"
$LockUnlockButtonItemToolTipUnlocked = "Lock to protect from Paste, Random Value, Clear, Disable, and Delete"
$LockUnlockButtonItemToolTipLocked = "Unlock to allow Paste, Random Value, Clear, Disable, and Delete"
$LockUnlockButtonAllToolTipUnlocked = "Lock to protect from Add, Sort, Paste, Random Values, Clear, Disable, and Delete"
$LockUnlockButtonAllToolTipLocked = "Unlock to allow Add, Sort, Paste, Random Values, Clear, Disable, and Delete"
$LockedButtonToolTip = "Unlock to use"
$EmptyArrayButtonToolTip = "Add an item to this array first"
$EmptyClipboardButtonToolTip = "Copy an item of this type first"

$CopyButtonHeader = 'Copy'
$CopyButtonIcon = '📋'
$CopyButtonToolTip = "Copy this item to its type clipboard"
$CopyFullItemHeader = 'Full Item'
$CopyFullItemIcon = '📦'
$CopyFullItemToolTip = "Copy values, title, and User Interface states (minimized, locked, disabled)"
$CopyValuesOnlyHeader = 'Values Only'
$CopyValuesOnlyIcon = '🔤'
$CopyValuesOnlyToolTip = "Copy only the field values without User Interface states"
$CopyAsMenuHeader = 'Copy As'
$CopyAsMenuIcon = '📄'
$CopyAsMenuToolTip = "Copy this item to its type clipboard and as formatted text to the Windows Clipboard"
$CopyAsJsonHeader = $FormatNameJavaScriptObjectNotation
$CopyAsJsonIcon = '🧾'
$CopyAsJsonToolTip = "Copy as $FormatNameJavaScriptObjectNotation to the Windows Clipboard and type clipboard"
$CopyAsXmlHeader = $FormatNameExtensibleMarkupLanguage
$CopyAsXmlIcon = '🏷️'
$CopyAsXmlToolTip = "Copy as $FormatNameExtensibleMarkupLanguage to the Windows Clipboard and type clipboard"
$CopyAsCsvHeader = $FormatNameCommaSeparatedValues
$CopyAsCsvIcon = '📊'
$CopyAsCsvToolTip = "Copy as $FormatNameCommaSeparatedValues to the Windows Clipboard and type clipboard"
$PasteButtonHeader = 'Paste'
$PasteButtonIcon = '📥'
$PasteButtonToolTip = "Paste the copied value for this type"
$PasteFullItemToolTip = "Paste values, title, and User Interface states (minimized, locked, disabled)"
$PasteValuesOnlyToolTip = "Paste only the field values and preserve existing User Interface states"

$ButtonMenuHeader = '⋮'
$ButtonMenuToolTip = "More actions"

$ConstructButtonHeader = 'Construct'
$ConstructButtonIcon = '🔨'
$ConstructButtonToolTip = "Construct object from populated form fields.`n[$KeyboardShortcutConstructText] Construct"
$ConstructButtonAllToolTip = "Construct every object in this array.`n[$KeyboardShortcutConstructText] Construct All"

$DragHandleIcon = '☰'
$DragHandleToolTip = "Drag to reorder array items.`n$KeyboardShortcutSwapPositionsDisplayText"

$SearchButtonHeader = 'Search'
$SearchButtonIcon = '🔍'
$SearchButtonToolTip = "Search items in the form.`n[$KeyboardShortcutSearchText] Search"
$SearchButtonToolTipActive = "Close active search bar.`n[$KeyboardShortcutCloseSearchText] Close Search"
$SearchBarIcon = '🔍 '
$SearchCloseButtonHeader = '✖'
$SearchCloseButtonToolTip = "Close search bar.`n[$KeyboardShortcutCloseSearchText] Close Search"
$SearchNextButtonHeader = '▼'
$SearchNextButtonToolTip = "Jump to next match.`n[$KeyboardShortcutNextMatchText] Next Match"
$SearchPreviousButtonHeader = '▲'
$SearchPreviousButtonToolTip = "Jump to previous match.`n[$KeyboardShortcutPreviousMatchText] Previous Match"
$SearchRegularExpressionButtonHeader = '.*'
$SearchRegularExpressionButtonToolTipEnabled = "Regular Expression Mode: ON`n[$KeyboardShortcutToggleRegularExpressionText] Toggle Regular Expression"
$SearchRegularExpressionButtonToolTipDisabled = "Regular Expression Mode: OFF`n[$KeyboardShortcutToggleRegularExpressionText] Toggle Regular Expression"
$SearchActionsButtonHeader = '⚡ Actions ▾'
$SearchActionsButtonToolTip = "Actions on Matches"
$SearchActionShowMatchesHeader = '👁️  Show Matches'
$SearchActionShowMatchesToolTip = "Show matching items"
$SearchActionHideMatchesHeader = '🙈  Hide Matches'
$SearchActionHideMatchesToolTip = "Hide matching items"
$SearchActionShowAllHeader = '🔄  Show All'
$SearchActionShowAllToolTip = "Restore all items"
$SearchActionSortAscendingHeader = '🔼  Sort Matches Ascending'
$SearchActionSortAscendingToolTip = "Sort matching array items in ascending order"
$SearchActionSortDescendingHeader = '🔽  Sort Matches Descending'
$SearchActionSortDescendingToolTip = "Sort matching array items in descending order"
$SearchActionLockMatchesHeader = '🔒  Lock Matches'
$SearchActionLockMatchesToolTip = "Lock matching items"
$SearchActionUnlockMatchesHeader = '🔓  Unlock Matches'
$SearchActionUnlockMatchesToolTip = "Unlock matching items"
$SearchActionRandomizeMatchesHeader = '🎲  Randomize Matches'
$SearchActionRandomizeMatchesToolTip = "Randomize matching items"
$SearchActionClearMatchesHeader = '🧹  Clear Matches'
$SearchActionClearMatchesToolTip = "Clear matching items"
$SearchActionDisableMatchesHeader = '❌  Disable Matches'
$SearchActionDisableMatchesToolTip = "Disable matching items"
$SearchActionEnableMatchesHeader = '✔️  Enable Matches'
$SearchActionEnableMatchesToolTip = "Enable matching items"
$SearchActionDeleteMatchesHeader = '🗑️  Delete Matches'
$SearchActionDeleteMatchesToolTip = "Delete matching items"

$QuickSetHeader = 'QuickSet'
$QuickSetIcon = '⚡'
$QuickSetToolTip = "Save and load named sets of values for this item"
$QuickSetSetMenuHeader = 'Set'
$QuickSetSetMenuIcon = '📁'
$QuickSetSetMenuToolTip = "Load a saved QuickSet"
$QuickSetRefreshButtonHeader = 'Refresh'
$QuickSetRefreshButtonIcon = '🔄'
$QuickSetRefreshButtonToolTip = "Reload saved QuickSets from disk.`n[$KeyboardShortcutQuickSetRefreshText] Refresh"
$QuickSetSaveButtonHeader = 'Save'
$QuickSetSaveButtonIcon = '💾'
$QuickSetSaveButtonToolTip = "Save changes to active QuickSet.`n[$KeyboardShortcutQuickSetSaveText] Save`nLoad a QuickSet first"
$QuickSetRenameButtonHeader = 'Rename'
$QuickSetRenameButtonIcon = '✏️'
$QuickSetRenameButtonToolTip = "Rename the active QuickSet`nLoad a QuickSet first"
$QuickSetSaveAsButtonHeader = 'Save As'
$QuickSetSaveAsButtonIcon = '📑'
$QuickSetSaveAsButtonToolTip = "Save the current values as a new QuickSet"
$QuickSetClearButtonHeader = 'Clear'
$QuickSetClearButtonIcon = '🧹'
$QuickSetClearButtonToolTip = "Save the current values to the active QuickSet, then clear the values`nLoad a QuickSet first"
$QuickSetCloseButtonHeader = 'Close'
$QuickSetCloseButtonIcon = '❌'
$QuickSetCloseButtonToolTip = "Close the active QuickSet and clear the values without saving`nLoad a QuickSet first"
$QuickSetDeleteButtonHeader = 'Delete'
$QuickSetDeleteButtonIcon = '🗑'
$QuickSetDeleteButtonToolTip = "Permanently delete the active QuickSet file`nLoad a QuickSet first"

$SearchOriginalStyles = @{}
$TypeClipboard = @{}
$script:TypeConstructorsCache = @{}
$script:FunctionMeasurements = @{}

$script:FunctionMeasurementHistory = @{}
$script:FunctionMeasurementDurations = @{}
[int]$script:FunctionExecutionSequence = 0

$script:ScriptExecutionErrors = [System.Collections.Generic.List[object]]::new()

# Main Menu & Window Layout Definitions
[string]$MainMenuHeaderFile = '_File'
[string]$MainMenuHeaderEdit = '_Edit'
[string]$MainMenuHeaderView = '_View'
[string]$MainMenuHeaderOptions = '_Options'
[string]$MainMenuHeaderHelp = '_Help'
[string]$MainMenuOptionsItemKeyBindings = 'Key Bindings Configuration...'
[string]$MainMenuOptionsItemResetKeyBindings = 'Reset Key Bindings to Defaults'
[string]$MainMenuFileItemExit = 'E_xit'
[string]$MainMenuViewItemToggleObjectViewer = 'Toggle Object Viewer'
[string]$MainMenuHelpItemAbout = 'About'

# Status Bar Configuration Definitions
[string]$StatusBarDefaultBackgroundBrush = '#1E1E2E'
[string]$StatusBarSegmentBorderBrush = '#313244'
[string]$StatusBarTextForegroundBrush = '#CDD6F4'
[string]$StatusBarErrorBadgeBackgroundBrush = '#F38BA8'
[string]$StatusBarDurationGreenBrush = '#A6E3A1'
[string]$StatusBarDurationYellowBrush = '#F9E2AF'
[string]$StatusBarDurationRedBrush = '#F38BA8'

[double]$StatusBarSegmentCornerRadius = 3
[double]$StatusBarSegmentBorderThickness = 1
[double]$StatusBarSegmentMargin = 2
[double]$StatusBarSegmentPadding = 4
[double]$StatusBarDefaultExecutionDuration = 0
[double]$StatusBarGreenDurationThreshold = 15
[double]$StatusBarYellowDurationThreshold = 50

[string]$StatusBarErrorCountPrefix = '⚠️ Errors: '
[string]$StatusBarErrorCleanText = '✓ Clean'
[string]$StatusBarQuickSetPrefix = '📁 QuickSet: '
[string]$StatusBarQuickSetNoneText = '[None]'
[string]$StatusBarTargetPrefix = 'Target: '
[string]$StatusBarTargetNoneText = '[None]'
[string]$StatusBarDurationPrefix = '⏱️ '
[string]$StatusBarDurationUnitText = 'ms'
[string]$StatusBarHotkeyHint = 'F5: Construct | Ctrl+F: Search'

# Hierarchical Modification Tracking and Shell Controls
[string]$ModificationIndicatorAsterisk = ' *'
[string]$WorkbenchGridName = 'Workbench_Grid'
[string]$ConstructedObjectViewerSplitterName = 'Constructed_Object_Viewer_Splitter'
[string]$ConstructedObjectViewerContainerName = 'Constructed_Object_Viewer_Container'
[string]$ConstructedObjectViewerStackPanelName = 'Constructed_Object_Viewer_Stack_Panel'

$script:ModifiedFormItemSet = [System.Collections.Generic.HashSet[string]]::new()
[bool]$script:SuppressModificationTracking = $false

$script:ApplicationMainMenuBar = $null
$script:ApplicationStatusBar = $null
$script:StatusBarActivityBadgeBorder = $null
$script:StatusBarActivityBadge = $null
$script:StatusBarQuickSetIndicator = $null
$script:StatusBarTargetIndicator = $null
$script:StatusBarDurationIndicator = $null
$script:StatusBarHotkeyIndicator = $null
$script:WorkbenchGrid = $null
$script:ConstructedObjectViewerSplitter = $null
$script:ConstructedObjectViewerContainer = $null
$script:ConstructedObject = $null

# Object Construction Engine Definitions
[string]$StatusMessageNoParameterlessConstructor = 'No parameterless constructor available'
[string]$StatusMessageConstructSuccess = 'Constructed successfully'
[string]$StatusMessageNoMatchingConstructor = 'No matching constructor signature found'
[string]$StatusMessageMissingParametersPrefix = 'Missing parameters: '
[string]$ConstructorMissingParameterBorderBrush = '#F38BA8'

# Constructed Object Viewer Definitions
[string]$ObjectMenuHeader = 'ObjectMenu'
[string]$ObjectMenuHeaderRefresh = '_Refresh'
[string]$ObjectMenuHeaderCopy = '_Copy'
[string]$ObjectMenuHeaderExport = '_Export'
[string]$ConstructedViewerPropertiesHeader = 'Properties'
[string]$ConstructedViewerMethodsHeader = 'Methods'
[string]$ConstructedViewerInvokeButtonText = '▶ Invoke'
[string]$ConstructedViewerReturnDrawerHeader = 'Return Result'
[string]$ConstructedViewerReadOnlyIndicator = '(Read-Only)'
[string]$ConstructedViewerVoidReturnText = '(Void - Method executed successfully)'
[string]$ConstructedViewerHeaderPrefix = 'Constructed: '
[string]$ObjectViewerPropertyRowBorderBrush = '#313244'
[string]$ObjectViewerMethodRowBorderBrush = '#45475A'
[string]$ObjectViewerReturnDrawerBackgroundBrush = '#181825'
[string]$ObjectViewerMethodButtonBackgroundBrush = '#89B4FA'
[string]$ObjectViewerMethodButtonForegroundBrush = '#11111B'
[string]$ConstructedViewerInspectCollectionButtonText = '🔍 View Collection'
[string]$ConstructedViewerClearReturnDrawerButtonText = 'Clear Output'
[string]$ConstructedViewerSaveCollectionButtonText = 'Save Collection Changes'
[string]$ConstructedViewerCloseButtonText = 'Close'
[string]$CollectionCountPrefix = 'Count: '
[int]$MaximumJsonSerializationDepth = 100
[int]$ReturnDrawerSerializationTruncationThreshold = 4000
[string]$ReturnDrawerExpandButtonText = 'Expand Full Output'
[string]$ReturnDrawerCollapseButtonText = 'Collapse Output'
[string]$ConstructedViewerReadOnlyPadlockBadge = '🔒 ReadOnly'
[string]$ValidationBorderErrorBrush = '#FF6B6B'
[double]$ValidationBorderErrorThickness = 2.0
[double]$ConstructedViewerPropertyLabelWidth = 160
[double]$ConstructedViewerMethodParameterLabelWidth = 120
[double]$CollectionViewerIndexLabelWidth = 45
[double]$CollectionViewerItemTypeLabelWidth = 90
[string]$CollectionViewerEmptyCollectionPlaceholderText = '(Collection is empty or null - zero items to display)'
[string]$CollectionViewerSaveButtonDisabledEmptyToolTip = 'Saving is disabled because this collection contains zero items.'
[string]$CollectionViewerSaveButtonDisabledReadOnlyToolTip = 'Saving is disabled because this collection property lacks a public setter.'
[string]$CollectionViewerItemReadOnlyToolTip = 'This collection is read-only and cannot be modified.'

# Constructed Object Viewer ToolTips
[string]$ConstructedViewerRefreshToolTip = "Refresh all properties from current object instance.`n[Ctrl+Shift+R] Refresh"
[string]$ConstructedViewerCopyToolTip = "Copy serialized JavaScript Object Notation to clipboard.`n[Ctrl+Shift+C] Copy"
[string]$ConstructedViewerExportToolTip = "Export constructed object to file on disk.`n[Ctrl+E] Export"
[string]$ConstructedViewerInspectCollectionButtonToolTip = "View and edit collection elements in dialog."
[string]$ConstructedViewerClearReturnDrawerButtonToolTip = "Clear all method return entries from history drawer."
[string]$ConstructedViewerToggleTruncationButtonToolTip = "Toggle between full output and truncated preview."
[string]$ConstructedViewerInvokeButtonToolTip = "Invoke method with specified parameter arguments on object."
[string]$ConstructedViewerSaveCollectionButtonToolTip = "Save modified elements back to collection property."
[string]$ConstructedViewerCloseButtonToolTip = "Close this dialog window without saving."
[string]$ConstructedViewerPropertiesExpanderToolTip = "Expand or collapse object properties view."
[string]$ConstructedViewerMethodsExpanderToolTip = "Expand or collapse object methods invoker."
[string]$ConstructedViewerReturnDrawerExpanderToolTip = "Expand or collapse method execution return drawer."
[string]$ConstructedViewerObjectMenuToolTip = "Open menu of actions for the constructed object."
[string]$ConstructedViewerEnumComboBoxToolTip = "Select an enumeration value from the dropdown list to update this property."

[string]$DarkThemeComboBoxControlTemplateXaml = @"
<ControlTemplate xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                 xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
                 TargetType="ComboBox">
    <Grid>
        <ToggleButton Name="ToggleButton"
                      Background="{TemplateBinding Background}"
                      Foreground="{TemplateBinding Foreground}"
                      BorderBrush="{TemplateBinding BorderBrush}"
                      BorderThickness="{TemplateBinding BorderThickness}"
                      Focusable="false"
                      IsChecked="{Binding Path=IsDropDownOpen, Mode=TwoWay, RelativeSource={RelativeSource TemplatedParent}}"
                      ClickMode="Press">
            <ToggleButton.Template>
                <ControlTemplate TargetType="ToggleButton">
                    <Border Background="{TemplateBinding Background}"
                            BorderBrush="{TemplateBinding BorderBrush}"
                            BorderThickness="{TemplateBinding BorderThickness}"
                            CornerRadius="2">
                        <Grid>
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition />
                                <ColumnDefinition Width="20" />
                            </Grid.ColumnDefinitions>
                            <Path Grid.Column="1"
                                  HorizontalAlignment="Center"
                                  VerticalAlignment="Center"
                                  Data="M 0 0 L 4 4 L 8 0 Z"
                                  Fill="#EDEAFA" />
                        </Grid>
                    </Border>
                </ControlTemplate>
            </ToggleButton.Template>
        </ToggleButton>
        <ContentPresenter Name="ContentSite"
                          IsHitTestVisible="False"
                          Content="{TemplateBinding SelectionBoxItem}"
                          ContentTemplate="{TemplateBinding SelectionBoxItemTemplate}"
                          ContentTemplateSelector="{TemplateBinding ItemTemplateSelector}"
                          Margin="6,3,23,3"
                          VerticalAlignment="Center"
                          HorizontalAlignment="Left" />
        <Popup Name="Popup"
               Placement="Bottom"
               IsOpen="{TemplateBinding IsDropDownOpen}"
               AllowsTransparency="True"
               Focusable="False"
               PopupAnimation="Slide">
            <Grid Name="DropDown"
                  SnapsToDevicePixels="True"
                  MinWidth="{TemplateBinding ActualWidth}"
                  MaxHeight="{TemplateBinding MaxDropDownHeight}">
                <Border x:Name="DropDownBorder"
                        Background="#2E273D"
                        BorderBrush="#7A6E94"
                        BorderThickness="1"
                        CornerRadius="2" />
                <ScrollViewer Margin="2" SnapsToDevicePixels="True">
                    <StackPanel IsItemsHost="True" KeyboardNavigation.DirectionalNavigation="Contained" />
                </ScrollViewer>
            </Grid>
        </Popup>
    </Grid>
</ControlTemplate>
"@

[string]$DarkThemeComboBoxItemContainerStyleXaml = @"
<Style xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
       xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
       TargetType="ComboBoxItem">
    <Setter Property="Background" Value="#2E273D" />
    <Setter Property="Foreground" Value="#EDEAFA" />
    <Setter Property="Padding" Value="6,4,6,4" />
    <Setter Property="Cursor" Value="Hand" />
    <Setter Property="Template">
        <Setter.Value>
            <ControlTemplate TargetType="ComboBoxItem">
                <Border x:Name="ItemBorder"
                        Background="{TemplateBinding Background}"
                        Padding="{TemplateBinding Padding}">
                    <ContentPresenter />
                </Border>
                <ControlTemplate.Triggers>
                    <Trigger Property="IsMouseOver" Value="True">
                        <Setter TargetName="ItemBorder" Property="Background" Value="#504368" />
                        <Setter Property="Foreground" Value="#FFFFFF" />
                    </Trigger>
                    <Trigger Property="IsSelected" Value="True">
                        <Setter TargetName="ItemBorder" Property="Background" Value="#655580" />
                        <Setter Property="Foreground" Value="#FFFFFF" />
                    </Trigger>
                </ControlTemplate.Triggers>
            </ControlTemplate>
        </Setter.Value>
    </Setter>
</Style>
"@

$script:ConstructedObjectViewerStackPanel = $null
$script:ConstructedObjectPropertiesContainer = $null
$script:ConstructedObjectMethodsContainer = $null
$script:ConstructedObjectReturnDrawer = $null
$script:ConstructedObjectToggleTruncationButton = $null
$script:ConstructedObjectReturnHistoryList = [System.Collections.Generic.List[string]]::new()
$script:ConstructedObjectIsReturnDrawerTruncated = $false

#endregion #0 Variables


#region #0 Setup

Clear-Host
$Error.Clear()

Add-Type -AssemblyName PresentationFramework -ErrorAction Stop
Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop

#endregion #0 Setup


#region #0 PowerShell Helper Functions

function Start-FunctionMeasurement {
    param([Parameter(Mandatory = $true)][string]$FunctionName)
    if (-not $script:EnableFunctionProfiling) { return }
    if (-not $script:FunctionMeasurements.ContainsKey($FunctionName)) {
        $script:FunctionMeasurements[$FunctionName] = [System.Collections.ArrayList]@()
    }
    [void]$script:FunctionMeasurements[$FunctionName].Add([System.Diagnostics.Stopwatch]::GetTimestamp())
} # END function Start-FunctionMeasurement

function Stop-FunctionMeasurement {
    param([Parameter(Mandatory = $true)][string]$FunctionName)
    if (-not $script:EnableFunctionProfiling) { return }

    if (-not $script:FunctionMeasurements.ContainsKey($FunctionName)) { return }
    $Times = $script:FunctionMeasurements[$FunctionName]
    if ($null -eq $Times -or $Times.Count -eq 0) { return }

    $StartTime = $Times[-1]
    $Times.RemoveAt($Times.Count - 1)

    $ElapsedMilliseconds = (([System.Diagnostics.Stopwatch]::GetTimestamp() - $StartTime) / [System.Diagnostics.Stopwatch]::Frequency) * 1000

    # Aggregate measurement history for summary reporting
    if (-not $script:FunctionMeasurementDurations.ContainsKey($FunctionName)) {
        $script:FunctionMeasurementDurations[$FunctionName] = [System.Collections.Generic.List[double]]::new()
    }
    $script:FunctionMeasurementDurations[$FunctionName].Add($ElapsedMilliseconds)

    if (-not $script:FunctionMeasurementHistory.ContainsKey($FunctionName)) {
        $script:FunctionExecutionSequence++
        $script:FunctionMeasurementHistory[$FunctionName] = [PSCustomObject]@{
            Sequence            = [int]$script:FunctionExecutionSequence
            Function            = $FunctionName
            Calls               = [int]0
            TotalMilliseconds   = [double]0
            AverageMilliseconds = [double]0
            MedianMilliseconds  = [double][Math]::Round($ElapsedMilliseconds, 3)
            MinMilliseconds     = [double][Math]::Round($ElapsedMilliseconds, 3)
            MaxMilliseconds     = [double][Math]::Round($ElapsedMilliseconds, 3)
        }
    }
    $History = $script:FunctionMeasurementHistory[$FunctionName]
    $History.Calls++
    $History.TotalMilliseconds = [Math]::Round(($History.TotalMilliseconds + $ElapsedMilliseconds), 3)
    $History.AverageMilliseconds = [Math]::Round(($History.TotalMilliseconds / $History.Calls), 3)
    if ($History.Calls -eq 1) { $History.MedianMilliseconds = [Math]::Round($ElapsedMilliseconds, 3) }
    if ($ElapsedMilliseconds -lt $History.MinMilliseconds) { $History.MinMilliseconds = [Math]::Round($ElapsedMilliseconds, 3) }
    if ($ElapsedMilliseconds -gt $History.MaxMilliseconds) { $History.MaxMilliseconds = [Math]::Round($ElapsedMilliseconds, 3) }

    $TierColor = if ($ElapsedMilliseconds -gt 100) { 'Red' } elseif ($ElapsedMilliseconds -ge 15) { 'Yellow' } else { 'DarkGreen' }
    if ($ElapsedMilliseconds -gt $script:FunctionMeasurementConsoleMinimumMilliseconds) {
        Write-Host ("[{0,4}] [{1,-35}] Duration: {2,9:N3} milliseconds" -f $History.Sequence, $FunctionName, $ElapsedMilliseconds) -ForegroundColor $TierColor
    }
} # END function Stop-FunctionMeasurement

function Get-FunctionMeasurementSummary {
    [CmdletBinding()]
    param(
        [string]$SortBy = 'TotalMilliseconds',
        [switch]$Descending = $true,
        [switch]$Clear
    )
    if ($Clear) {
        $script:FunctionMeasurementHistory.Clear()
        if ($script:FunctionMeasurementDurations) { $script:FunctionMeasurementDurations.Clear() }
        $script:FunctionExecutionSequence = 0
        Write-Host "Function measurement history cleared." -ForegroundColor Cyan
        return
    }
    if ($script:FunctionMeasurementHistory.Count -eq 0) {
        Write-Host "No function measurements recorded." -ForegroundColor Gray
        return
    }
    foreach ($Item in $script:FunctionMeasurementHistory.Values) {
        $FnName = $Item.Function
        if ($script:FunctionMeasurementDurations.ContainsKey($FnName)) {
            $Durations = $script:FunctionMeasurementDurations[$FnName]
            $Count = $Durations.Count
            if ($Count -gt 0) {
                $Sorted = [double[]]$Durations.ToArray()
                [System.Array]::Sort($Sorted)
                if ($Count % 2 -eq 1) {
                    $MiddleIndex = [int][Math]::Floor($Count / 2)
                    $Item.MedianMilliseconds = [Math]::Round($Sorted[$MiddleIndex], 3)
                }
                else {
                    $MiddleIndex = [int]($Count / 2)
                    $Item.MedianMilliseconds = [Math]::Round((($Sorted[$MiddleIndex - 1] + $Sorted[$MiddleIndex]) / 2.0), 3)
                }
            }
        }
    }
    $Results = @($script:FunctionMeasurementHistory.Values) | Sort-Object -Property $SortBy -Descending:$Descending
    return $Results
} # END function Get-FunctionMeasurementSummary

function Add-ScriptExecutionError {
    param(
        [Parameter(Mandatory = $true)][string]$Context,
        [Parameter(Mandatory = $true)]$ErrorRecord
    )
    if ($null -eq $script:ScriptExecutionErrors) {
        $script:ScriptExecutionErrors = [System.Collections.Generic.List[object]]::new()
    }
    $script:ScriptExecutionErrors.Add([PSCustomObject]@{
            Timestamp = (Get-Date)
            Context   = $Context
            Error     = $ErrorRecord
        })
} # END function Add-ScriptExecutionError

function Show-ScriptExecutionErrors {
    [CmdletBinding()]
    param()

    $GetTruncatedStackTrace = {
        param([string]$Trace)
        if ([string]::IsNullOrWhiteSpace($Trace)) { return $Trace }
        $TraceLines = $Trace.Trim() -split "`r?`n"
        if ($TraceLines.Count -le 10) {
            return ($TraceLines -join "`n")
        }
        $SelectedLines = $TraceLines[0..9] -join "`n"
        $OmittedLinesCount = $TraceLines.Count - 10
        return "$SelectedLines`n... [truncated $OmittedLinesCount lines]"
    }

    $AutomaticErrors = [System.Collections.ArrayList]@()
    if ($Error.Count -gt 0) {
        foreach ($AutomaticError in $Error) {
            [void]$AutomaticErrors.Add($AutomaticError)
        }
    }

    $HasLoggedErrors = ($null -ne $script:ScriptExecutionErrors -and $script:ScriptExecutionErrors.Count -gt 0)
    $HasAutomaticErrors = ($AutomaticErrors.Count -gt 0)

    if (-not $HasLoggedErrors -and -not $HasAutomaticErrors) {
        return
    }

    Write-Host "`n============================================================" -ForegroundColor $ExecutionErrorConsoleColor
    Write-Host "Script Execution Errors" -ForegroundColor $ExecutionErrorConsoleColor
    Write-Host "============================================================" -ForegroundColor $ExecutionErrorConsoleColor

    if ($HasLoggedErrors) {
        foreach ($LoggedError in $script:ScriptExecutionErrors) {
            Write-Host ("[{0:HH:mm:ss.fff}] Context: {1}" -f $LoggedError.Timestamp, $LoggedError.Context) -ForegroundColor $ExecutionErrorConsoleColor
            $ErrorObject = $LoggedError.Error
            if ($ErrorObject -is [System.Management.Automation.ErrorRecord]) {
                Write-Host ("Message: {0}" -f $ErrorObject.Exception.Message) -ForegroundColor $ExecutionErrorConsoleColor
                if ($ErrorObject.InvocationInfo -and $ErrorObject.InvocationInfo.PositionMessage) {
                    Write-Host ("Invocation Position:`n{0}" -f $ErrorObject.InvocationInfo.PositionMessage.Trim()) -ForegroundColor $ExecutionWarningConsoleColor
                }
                if ($ErrorObject.ScriptStackTrace) {
                    $FormattedScriptTrace = & $GetTruncatedStackTrace $ErrorObject.ScriptStackTrace
                    Write-Host ("Script Stack Trace:`n{0}" -f $FormattedScriptTrace) -ForegroundColor $ExecutionTraceConsoleColor
                }
                if ($ErrorObject.Exception -and $ErrorObject.Exception.StackTrace) {
                    $FormattedExceptionTrace = & $GetTruncatedStackTrace $ErrorObject.Exception.StackTrace
                    Write-Host ("Exception Stack Trace:`n{0}" -f $FormattedExceptionTrace) -ForegroundColor $ExecutionTraceConsoleColor
                }
            }
            else {
                Write-Host ("Message: {0}" -f $ErrorObject) -ForegroundColor $ExecutionErrorConsoleColor
            }
            Write-Host "------------------------------------------------------------" -ForegroundColor $ExecutionDividerConsoleColor
        }
    }

    if ($HasAutomaticErrors) {
        $UnreportedAutomaticErrors = [System.Collections.ArrayList]@()
        foreach ($AutomaticError in $AutomaticErrors) {
            $AutoMessage = if ($AutomaticError -is [System.Management.Automation.ErrorRecord]) { $AutomaticError.Exception.Message } else { [string]$AutomaticError }
            $AlreadyLogged = $false
            if ($HasLoggedErrors) {
                foreach ($Logged in $script:ScriptExecutionErrors) {
                    $LoggedMessage = if ($Logged.Error -is [System.Management.Automation.ErrorRecord]) { $Logged.Error.Exception.Message } else { [string]$Logged.Error }
                    if ($LoggedMessage -and $AutoMessage -and ($LoggedMessage.Contains($AutoMessage) -or $AutoMessage.Contains($LoggedMessage))) {
                        $AlreadyLogged = $true
                        break
                    }
                }
            }
            if (-not $AlreadyLogged) {
                [void]$UnreportedAutomaticErrors.Add($AutomaticError)
            }
        }

        if ($UnreportedAutomaticErrors.Count -gt 0) {
            Write-Host "--- PowerShell Automatic Errors ---" -ForegroundColor $ExecutionErrorConsoleColor
            foreach ($AutomaticError in $UnreportedAutomaticErrors) {
                if ($AutomaticError -is [System.Management.Automation.ErrorRecord]) {
                    Write-Host ("Message: {0}" -f $AutomaticError.Exception.Message) -ForegroundColor $ExecutionErrorConsoleColor
                    if ($AutomaticError.InvocationInfo -and $AutomaticError.InvocationInfo.PositionMessage) {
                        Write-Host ("Invocation Position:`n{0}" -f $AutomaticError.InvocationInfo.PositionMessage.Trim()) -ForegroundColor $ExecutionWarningConsoleColor
                    }
                    if ($AutomaticError.ScriptStackTrace) {
                        $FormattedScriptTrace = & $GetTruncatedStackTrace $AutomaticError.ScriptStackTrace
                        Write-Host ("Script Stack Trace:`n{0}" -f $FormattedScriptTrace) -ForegroundColor $ExecutionTraceConsoleColor
                    }
                    if ($AutomaticError.Exception -and $AutomaticError.Exception.StackTrace) {
                        $FormattedExceptionTrace = & $GetTruncatedStackTrace $AutomaticError.Exception.StackTrace
                        Write-Host ("Exception Stack Trace:`n{0}" -f $FormattedExceptionTrace) -ForegroundColor $ExecutionTraceConsoleColor
                    }
                }
                else {
                    Write-Host ("Message: {0}" -f $AutomaticError) -ForegroundColor $ExecutionErrorConsoleColor
                }
                Write-Host "------------------------------------------------------------" -ForegroundColor $ExecutionDividerConsoleColor
            }
        }
    }

    Write-Host "============================================================`n" -ForegroundColor $ExecutionErrorConsoleColor
} # END function Show-ScriptExecutionErrors

function View-UserInterface {
    param(
        [Parameter(ValueFromPipeline = $true)][array]$UIElement,
        [string[]]$PropertiesToLookAt = @('Name', 'Tag', 'DataContext', 'Header', 'Child', 'Content', 'Children', 'Items', 'ToolBars', 'Text', 'SelectedItem', 'Password')
    )
    begin {
        $Results = @()
    }
    process {
        Foreach ($Element in $UIElement) {
            $Hash = [Ordered]@{}
            $Hash.Parent = $Element.Parent.GetType().Name
            $Hash.Type = $Element.GetType().Name
            Foreach ($Property in $PropertiesToLookAt) {
                if ($null -ne $Element.$Property) {
                    $Hash.$Property = $Element.$Property
                }
            }
            $Results += [PSCustomObject]$Hash
            Remove-Variable Hash -ErrorAction SilentlyContinue
        }
    }
    end {
        if ($Results.Count -gt 1) { $Results | Format-Table -AutoSize }
        else { $Results }
    }
} # END function View-UserInterface

Set-Alias -Name $LegacyViewUserInterfaceAliasName -Value 'View-UserInterface'

function Get-UniqueByProperty {
    param(
        $Property,
        [Parameter(ValueFromPipeline)]$HashArray
    )
    begin {
        Start-FunctionMeasurement -FunctionName "Get-UniqueByProperty"
        $PropertyArray = [System.Collections.ArrayList]@()
        $Return = @{
            List    = [System.Collections.ArrayList]@()
            Removed = [System.Collections.ArrayList]@()
        }
    }
    process {
        $Object = $_

        if (!$PropertyArray.Contains($Object.$Property)) {
            [Void]$PropertyArray.Add($Object.$Property)
            [Void]$Return.List.Add($_)
        }
        else {
            [Void]$Return.Removed.Add($_)
        }
    }
    end {
        if ($Return.List.count -eq 0) { $Return.list.Clear() }
        if ($Return.Removed.count -eq 0) { $Return.Removed.clear() }
        Stop-FunctionMeasurement -FunctionName "Get-UniqueByProperty"
        return $Return
    }
} # END function Get-UniqueByProperty

function Resolve-TargetElement {
    param($Element)
    Start-FunctionMeasurement -FunctionName "Resolve-TargetElement"
    $Target = if ($Element -is [System.Management.Automation.PSReference]) { $Element.Value } else { $Element }
    if ($Target -is [array]) { $Target = $Target[0] }
    Stop-FunctionMeasurement -FunctionName "Resolve-TargetElement"
    return $Target
} # END function Resolve-TargetElement

function Get-ObjectPropertyEntryCaseInsensitive {
    param(
        $InputObject,
        [Parameter(Mandatory = $true)][string]$PropertyName
    )
    Start-FunctionMeasurement -FunctionName "Get-ObjectPropertyEntryCaseInsensitive"
    if ($null -eq $InputObject) { return $null }

    if ($InputObject -is [System.Collections.IDictionary]) {
        foreach ($Key in $InputObject.Keys) {
            if ($Key.ToString() -ieq $PropertyName) {
                return @{ Exists = $true; Value = $InputObject[$Key]; Name = $Key.ToString() }
            }
        }
        return $null
    }

    if ($InputObject -is [System.Management.Automation.PSObject] -or $InputObject -is [System.Management.Automation.PSCustomObject]) {
        foreach ($Property in $InputObject.PSObject.Properties) {
            if ($Property.Name -ieq $PropertyName) {
                return @{ Exists = $true; Value = $Property.Value; Name = $Property.Name }
            }
        }
    }

    Stop-FunctionMeasurement -FunctionName "Get-ObjectPropertyEntryCaseInsensitive"
    return $null
} # END function Get-ObjectPropertyEntryCaseInsensitive

function Test-ObjectPropertyCaseInsensitive {
    param(
        $InputObject,
        [Parameter(Mandatory = $true)][string]$PropertyName
    )
    Start-FunctionMeasurement -FunctionName "Test-ObjectPropertyCaseInsensitive"
    Stop-FunctionMeasurement -FunctionName "Test-ObjectPropertyCaseInsensitive"
    return ($null -ne (Get-ObjectPropertyEntryCaseInsensitive -InputObject $InputObject -PropertyName $PropertyName))
} # END function Test-ObjectPropertyCaseInsensitive

function Get-ObjectPropertyCaseInsensitive {
    param(
        $InputObject,
        [Parameter(Mandatory = $true)][string]$PropertyName
    )
    Start-FunctionMeasurement -FunctionName "Get-ObjectPropertyCaseInsensitive"
    $Entry = Get-ObjectPropertyEntryCaseInsensitive -InputObject $InputObject -PropertyName $PropertyName
    if ($null -ne $Entry) { return $Entry.Value }
    Stop-FunctionMeasurement -FunctionName "Get-ObjectPropertyCaseInsensitive"
    return $null
} # END function Get-ObjectPropertyCaseInsensitive

function Test-IsQuickSetWrapper {
    param($Element)
    Start-FunctionMeasurement -FunctionName "Test-IsQuickSetWrapper"
    # A wrapper is any element whose Tag was stamped with 'IsArray' by New-TypeContent
    Stop-FunctionMeasurement -FunctionName "Test-IsQuickSetWrapper"
    return ($null -ne $Element -and $Element.Tag -is [hashtable] -and $Element.Tag.ContainsKey('IsArray'))
} # END function Test-IsQuickSetWrapper

function Resolve-QuickSetWrapper {
    param($Element)
    Start-FunctionMeasurement -FunctionName "Resolve-QuickSetWrapper"
    $Target = Resolve-TargetElement $Element
    if (-not $Target) { return $null }

    # 1. The element is the wrapper itself
    if (Test-IsQuickSetWrapper $Target) { return $Target }

    # 2. The element is inside a wrapper: walk up to the nearest one
    $Found = Find-ObjectWhere -Object ([ref]$Target) -FindWhere { Test-IsQuickSetWrapper $_ } -DigProperties 'Parent' -FindMax 1
    if ($Found) { return (Resolve-TargetElement $Found) }

    # 3. The element is above a wrapper: search down for the first one
    $Found = Find-ObjectWhere -Object ([ref]$Target) -FindWhere { Test-IsQuickSetWrapper $_ } -FindMax 1
    if ($Found) { return (Resolve-TargetElement $Found) }

    # 4. Nothing stamped was found; fall back to the element given
    Stop-FunctionMeasurement -FunctionName "Resolve-QuickSetWrapper"
    return $Target
} # END function Resolve-QuickSetWrapper

function Test-MenuActionKeyBindingConflicts {
    [CmdletBinding()]
    param(
        [hashtable]$KeyBindings = $MenuActionKeyBindings
    )
    Start-FunctionMeasurement -FunctionName 'Test-MenuActionKeyBindingConflicts'
    $KeyAliasMap = [ordered]@{
        'CONTROL\+'   = 'CTRL+'
        'ESCAPE$'     = 'ESC'
        'RETURN$'     = 'ENTER'
        '\+ADD$'      = '+PLUS'
        '\+\+$'       = '+PLUS'
        '\+SUBTRACT$' = '+MINUS'
        '\+-$'        = '+MINUS'
        'DELETE$'     = 'DEL'
    }

    $StandardInvariantPattern = '^(?:(?:CTRL|ALT|SHIFT)\+)*(?:F[1-9]|F1[0-9]|F2[0-4]|ENTER|ESC|DEL|BACKSPACE|TAB|SPACE|UP|DOWN|LEFT|RIGHT|HOME|END|PAGEUP|PAGEDOWN|INSERT|PLUS|MINUS|STAR|SLASH|[A-Z0-9])$'
    $GroupedShortcuts = @{}
    $DiscoveredConflicts = [System.Collections.Generic.List[object]]::new()

    foreach ($ActionName in $KeyBindings.Keys) {
        if ($KeyBindingExemptActionNames -contains $ActionName) {
            continue
        }
        $ShortcutSequence = [string]$KeyBindings[$ActionName]
        if ([string]::IsNullOrWhiteSpace($ShortcutSequence)) { continue }
        $NormalizedShortcut = $ShortcutSequence.Replace(' ', '').ToUpperInvariant()
        foreach ($AliasPattern in $KeyAliasMap.Keys) {
            $NormalizedShortcut = [regex]::Replace($NormalizedShortcut, $AliasPattern, [string]$KeyAliasMap[$AliasPattern])
        }

        if ($NormalizedShortcut -notmatch $StandardInvariantPattern) {
            $NonStandardWarningMessage = "Key binding validation detected non-standard symbol in shortcut '$ShortcutSequence' for action '$ActionName'"
            Write-Warning -Message $NonStandardWarningMessage
            $DiscoveredConflicts.Add([PSCustomObject]@{
                    ShortcutKey       = $NormalizedShortcut
                    AssociatedActions = @($ActionName)
                    WarningMessage    = $NonStandardWarningMessage
                })
        }

        if (-not $GroupedShortcuts.ContainsKey($NormalizedShortcut)) {
            $GroupedShortcuts[$NormalizedShortcut] = [System.Collections.ArrayList]@()
        }
        [void]$GroupedShortcuts[$NormalizedShortcut].Add($ActionName)
    }

    foreach ($ShortcutKey in $GroupedShortcuts.Keys) {
        $AssociatedActions = $GroupedShortcuts[$ShortcutKey]
        if ($AssociatedActions.Count -gt 1) {
            $ActionListString = $AssociatedActions -join ', '
            $WarningMessage = "Key binding collision detected: Shortcut key '$ShortcutKey' is mapped to multiple actions: $ActionListString"
            Write-Warning -Message $WarningMessage
            $DiscoveredConflicts.Add([PSCustomObject]@{
                    ShortcutKey       = $ShortcutKey
                    AssociatedActions = $AssociatedActions
                    WarningMessage    = $WarningMessage
                })
        }
    }
    Stop-FunctionMeasurement -FunctionName 'Test-MenuActionKeyBindingConflicts'
    return $DiscoveredConflicts
} # END function Test-MenuActionKeyBindingConflicts

function Get-MenuActionKeyBindingsConfiguration {
    [CmdletBinding()]
    param(
        [string]$ConfigurationFilePath = $RandomValuesConfigurationFilePath
    )
    Start-FunctionMeasurement -FunctionName 'Get-MenuActionKeyBindingsConfiguration'
    $EffectiveKeyBindingsPropertyName = if (-not [string]::IsNullOrWhiteSpace($ConfigurationPropertyKeyBindings)) { $ConfigurationPropertyKeyBindings } else { 'KeyBindings' }
    $EffectivePlaceholderPropertyName = if (-not [string]::IsNullOrWhiteSpace($ConfigurationPropertyUnboundPlaceholder)) { $ConfigurationPropertyUnboundPlaceholder } else { 'UnboundPlaceholder' }
    $EffectiveSchemaVersionPropertyName = if (-not [string]::IsNullOrWhiteSpace($ConfigurationPropertySchemaVersion)) { $ConfigurationPropertySchemaVersion } else { 'SchemaVersion' }
    $ResolveDisplayText = {
        param([string]$KeySequence)
        if (-not [string]::IsNullOrWhiteSpace($KeySequence)) { return $KeySequence }
        if (-not [string]::IsNullOrWhiteSpace($script:KeyboardShortcutUnboundPlaceholder)) { return $script:KeyboardShortcutUnboundPlaceholder }
        if (-not [string]::IsNullOrWhiteSpace($KeyboardShortcutUnboundPlaceholder)) { return $KeyboardShortcutUnboundPlaceholder }
        return '[Unbound]'
    }

    if ($ConfigurationFilePath -and (Test-Path -LiteralPath $ConfigurationFilePath)) {
        try {
            $FileContent = Get-Content -LiteralPath $ConfigurationFilePath -Raw -ErrorAction Stop
            $Parsed = ConvertFrom-Json -InputObject $FileContent -ErrorAction Stop
            if ($Parsed.PSObject.Properties[$EffectivePlaceholderPropertyName]) {
                $LoadedPlaceholder = [string]$Parsed.$EffectivePlaceholderPropertyName
                if ([string]::IsNullOrWhiteSpace($LoadedPlaceholder)) {
                    $script:KeyboardShortcutUnboundPlaceholder = if (-not [string]::IsNullOrWhiteSpace($DefaultKeyboardShortcutUnboundPlaceholder)) { $DefaultKeyboardShortcutUnboundPlaceholder } else { '[Unbound]' }
                }
                else {
                    $script:KeyboardShortcutUnboundPlaceholder = $LoadedPlaceholder
                }
            }
            if ($Parsed.PSObject.Properties[$EffectiveKeyBindingsPropertyName] -and $Parsed.$EffectiveKeyBindingsPropertyName) {
                foreach ($Property in $Parsed.$EffectiveKeyBindingsPropertyName.PSObject.Properties) {
                    if ($MenuActionKeyBindings.ContainsKey($Property.Name)) {
                        $PropertyValue = [string]$Property.Value
                        if ($Property.Name -eq 'QuickSetRefresh' -and $PropertyValue -eq 'F5') {
                            $PropertyValue = 'Ctrl+Shift+R'
                        }
                        $MenuActionKeyBindings[$Property.Name] = $PropertyValue
                    }
                }
                $script:KeyboardShortcutSearchText = & $ResolveDisplayText $MenuActionKeyBindings.Search
                $script:KeyboardShortcutCloseSearchText = & $ResolveDisplayText $MenuActionKeyBindings.CloseSearch
                $script:KeyboardShortcutNextMatchText = & $ResolveDisplayText $MenuActionKeyBindings.NextMatch
                $script:KeyboardShortcutPreviousMatchText = & $ResolveDisplayText $MenuActionKeyBindings.PreviousMatch
                $script:KeyboardShortcutToggleRegularExpressionText = & $ResolveDisplayText $MenuActionKeyBindings.ToggleRegularExpression
                $script:KeyboardShortcutAlternateBehaviorText = & $ResolveDisplayText $MenuActionKeyBindings.AlternateBehavior
                $script:KeyboardShortcutSwapPositionsText = & $ResolveDisplayText $MenuActionKeyBindings.SwapPositions
                $script:KeyboardShortcutAlternateBehaviorDisplayText = "[$($script:KeyboardShortcutAlternateBehaviorText)] Alternate Behavior"
                $script:KeyboardShortcutSwapPositionsDisplayText = "[$($script:KeyboardShortcutSwapPositionsText)] Swap positions"
                $script:KeyboardShortcutCopyText = & $ResolveDisplayText $MenuActionKeyBindings.Copy
                $script:KeyboardShortcutPasteText = & $ResolveDisplayText $MenuActionKeyBindings.Paste
                $script:KeyboardShortcutClearText = & $ResolveDisplayText $MenuActionKeyBindings.Clear
                $script:KeyboardShortcutRandomizeText = & $ResolveDisplayText $MenuActionKeyBindings.Randomize
                $script:KeyboardShortcutLockText = & $ResolveDisplayText $MenuActionKeyBindings.Lock
                $script:KeyboardShortcutDisableText = & $ResolveDisplayText $MenuActionKeyBindings.Disable
                $script:KeyboardShortcutDeleteText = & $ResolveDisplayText $MenuActionKeyBindings.Delete
                $script:KeyboardShortcutConstructText = & $ResolveDisplayText $MenuActionKeyBindings.Construct
                $script:KeyboardShortcutQuickSetSaveText = & $ResolveDisplayText $MenuActionKeyBindings.QuickSetSave
                $script:KeyboardShortcutQuickSetRefreshText = & $ResolveDisplayText $MenuActionKeyBindings.QuickSetRefresh
            }
        }
        catch {
            # Continue with defaults if configuration reading encounters an exception
        }
    }
    Stop-FunctionMeasurement -FunctionName 'Get-MenuActionKeyBindingsConfiguration'
    return $MenuActionKeyBindings
} # END function Get-MenuActionKeyBindingsConfiguration

function Save-MenuActionKeyBindingsConfiguration {
    [CmdletBinding()]
    param(
        [hashtable]$KeyBindings = $MenuActionKeyBindings,
        [string]$ConfigurationFilePath = $RandomValuesConfigurationFilePath
    )
    Start-FunctionMeasurement -FunctionName 'Save-MenuActionKeyBindingsConfiguration'
    $EffectiveKeyBindingsPropertyName = if (-not [string]::IsNullOrWhiteSpace($ConfigurationPropertyKeyBindings)) { $ConfigurationPropertyKeyBindings } else { 'KeyBindings' }
    $EffectivePlaceholderPropertyName = if (-not [string]::IsNullOrWhiteSpace($ConfigurationPropertyUnboundPlaceholder)) { $ConfigurationPropertyUnboundPlaceholder } else { 'UnboundPlaceholder' }
    $EffectiveSchemaVersionPropertyName = if (-not [string]::IsNullOrWhiteSpace($ConfigurationPropertySchemaVersion)) { $ConfigurationPropertySchemaVersion } else { 'SchemaVersion' }
    $EffectiveSchemaVersion = if ($KeyBindingConfigurationSchemaVersion -gt 0) { $KeyBindingConfigurationSchemaVersion } else { 1 }
    $EffectiveUnboundPlaceholder = if (-not [string]::IsNullOrWhiteSpace($KeyboardShortcutUnboundPlaceholder)) { $KeyboardShortcutUnboundPlaceholder } else { '[Unbound]' }

    try {
        $DetectedConflicts = Test-MenuActionKeyBindingConflicts -KeyBindings $KeyBindings
        if ($DetectedConflicts -and $DetectedConflicts.Count -gt 0) {
            $ConflictDescriptions = ($DetectedConflicts | ForEach-Object { $_.WarningMessage }) -join "`n`n"
            $DialogMessage = $KeyBindingConflictDialogMessageFormat -f $ConflictDescriptions
            if ('System.Windows.MessageBox' -as [type]) {
                [void][System.Windows.MessageBox]::Show($DialogMessage, $KeyBindingConflictDialogTitle, [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning)
            }
        }
        $ConfigurationDirectory = [System.IO.Path]::GetDirectoryName($ConfigurationFilePath)
        if ($ConfigurationDirectory -and (-not (Test-Path -LiteralPath $ConfigurationDirectory))) {
            [void][System.IO.Directory]::CreateDirectory($ConfigurationDirectory)
        }

        $ExistingConfigurationData = @{}
        if (Test-Path -LiteralPath $ConfigurationFilePath) {
            try {
                $RawContent = Get-Content -LiteralPath $ConfigurationFilePath -Raw -ErrorAction Stop
                $ConvertedData = ConvertFrom-Json -InputObject $RawContent -AsHashtable -ErrorAction Stop
                if ($ConvertedData -is [hashtable]) {
                    $ExistingConfigurationData = $ConvertedData
                }
            }
            catch {
                $ExistingConfigurationData = @{}
            }
        }

        $ExistingConfigurationData[$EffectiveSchemaVersionPropertyName] = $EffectiveSchemaVersion
        $ExistingConfigurationData[$EffectiveKeyBindingsPropertyName] = $KeyBindings
        $ExistingConfigurationData[$EffectivePlaceholderPropertyName] = $EffectiveUnboundPlaceholder
        $SerializedConfigurationContent = ConvertTo-Json -InputObject $ExistingConfigurationData -Depth 4
        [System.IO.File]::WriteAllText($ConfigurationFilePath, $SerializedConfigurationContent)
        Stop-FunctionMeasurement -FunctionName 'Save-MenuActionKeyBindingsConfiguration'
        return $true
    }
    catch {
        Stop-FunctionMeasurement -FunctionName 'Save-MenuActionKeyBindingsConfiguration'
        return $false
    }
} # END function Save-MenuActionKeyBindingsConfiguration

function Reset-MenuActionKeyBindingsConfiguration {
    [CmdletBinding()]
    param(
        [switch]$PersistToConfigurationFile,
        [string]$ConfigurationFilePath = $RandomValuesConfigurationFilePath
    )
    Start-FunctionMeasurement -FunctionName 'Reset-MenuActionKeyBindingsConfiguration'
    $DefaultPlaceholderValue = if (-not [string]::IsNullOrWhiteSpace($DefaultKeyboardShortcutUnboundPlaceholder)) { $DefaultKeyboardShortcutUnboundPlaceholder } else { '[Unbound]' }
    $script:KeyboardShortcutUnboundPlaceholder = $DefaultPlaceholderValue
    if ($DefaultMenuActionKeyBindings -is [hashtable]) {
        $script:MenuActionKeyBindings = $DefaultMenuActionKeyBindings.Clone()
    }
    else {
        $script:MenuActionKeyBindings = @{
            Search    = 'Ctrl+F'
            Construct = 'F5'
        }
    }

    $ResolveDisplayText = {
        param([string]$KeySequence)
        if (-not [string]::IsNullOrWhiteSpace($KeySequence)) { return $KeySequence }
        if (-not [string]::IsNullOrWhiteSpace($script:KeyboardShortcutUnboundPlaceholder)) { return $script:KeyboardShortcutUnboundPlaceholder }
        return '[Unbound]'
    }

    $script:KeyboardShortcutSearchText = & $ResolveDisplayText $script:MenuActionKeyBindings.Search
    $script:KeyboardShortcutCloseSearchText = & $ResolveDisplayText $script:MenuActionKeyBindings.CloseSearch
    $script:KeyboardShortcutNextMatchText = & $ResolveDisplayText $script:MenuActionKeyBindings.NextMatch
    $script:KeyboardShortcutPreviousMatchText = & $ResolveDisplayText $script:MenuActionKeyBindings.PreviousMatch
    $script:KeyboardShortcutToggleRegularExpressionText = & $ResolveDisplayText $script:MenuActionKeyBindings.ToggleRegularExpression
    $script:KeyboardShortcutAlternateBehaviorText = & $ResolveDisplayText $script:MenuActionKeyBindings.AlternateBehavior
    $script:KeyboardShortcutSwapPositionsText = & $ResolveDisplayText $script:MenuActionKeyBindings.SwapPositions
    $script:KeyboardShortcutAlternateBehaviorDisplayText = "[$($script:KeyboardShortcutAlternateBehaviorText)] Alternate Behavior"
    $script:KeyboardShortcutSwapPositionsDisplayText = "[$($script:KeyboardShortcutSwapPositionsText)] Swap positions"
    $script:KeyboardShortcutCopyText = & $ResolveDisplayText $script:MenuActionKeyBindings.Copy
    $script:KeyboardShortcutPasteText = & $ResolveDisplayText $script:MenuActionKeyBindings.Paste
    $script:KeyboardShortcutClearText = & $ResolveDisplayText $script:MenuActionKeyBindings.Clear
    $script:KeyboardShortcutRandomizeText = & $ResolveDisplayText $script:MenuActionKeyBindings.Randomize
    $script:KeyboardShortcutLockText = & $ResolveDisplayText $script:MenuActionKeyBindings.Lock
    $script:KeyboardShortcutDisableText = & $ResolveDisplayText $script:MenuActionKeyBindings.Disable
    $script:KeyboardShortcutDeleteText = & $ResolveDisplayText $script:MenuActionKeyBindings.Delete
    $script:KeyboardShortcutConstructText = & $ResolveDisplayText $script:MenuActionKeyBindings.Construct
    $script:KeyboardShortcutQuickSetSaveText = & $ResolveDisplayText $script:MenuActionKeyBindings.QuickSetSave
    $script:KeyboardShortcutQuickSetRefreshText = & $ResolveDisplayText $script:MenuActionKeyBindings.QuickSetRefresh

    if ($PersistToConfigurationFile) {
        [void](Save-MenuActionKeyBindingsConfiguration -KeyBindings $script:MenuActionKeyBindings -ConfigurationFilePath $ConfigurationFilePath)
    }

    Stop-FunctionMeasurement -FunctionName 'Reset-MenuActionKeyBindingsConfiguration'
    return $script:MenuActionKeyBindings
} # END function Reset-MenuActionKeyBindingsConfiguration

Get-MenuActionKeyBindingsConfiguration | Out-Null

#endregion #0 PowerShell Helper Functions


#region #0 User Interface Controls

#region #1 User Interface Helper Functions

function Find-ObjectWhere {
    param(
        [parameter(ValueFromPipeline, Mandatory)]
        [ref]$Object,
        [parameter(Mandatory)]
        [scriptblock]$FindWhere,
        [string[]]$DigProperties = @('Children', 'Content', 'Child', 'ToolBars', 'Items'),
        [int]$DepthMax = -1,
        [scriptblock]$DepthWhere,
        [int]$Depth = 0,
        [int]$FindMax = -1,
        [int]$AlreadyFound = 0
    )
    Start-FunctionMeasurement -FunctionName "Find-ObjectWhere: $FindWhere"
    $Found = @()
    $RecurseCount = 0
    :DigProperties foreach ($DigProperty in $DigProperties) {
        [array]$ObjectChildren = $Object.Value.$DigProperty
        if ($ObjectChildren.Count -eq 0) { continue DigProperties }

        :ObjectChildren foreach ($ObjectChild in $ObjectChildren) {
            $_ = $ObjectChild

            if ($FindWhere.Invoke()) {
                $Found += $ObjectChild
                $AlreadyFound ++
            }

            if ($FindMax -ne -1) {
                if ($AlreadyFound -ge $FindMax) { return $Found }
            }

            $ShouldRecurse = $true
            $NextDepth = $Depth
            if ($DepthMax -ne -1) {
                if ($null -eq $DepthWhere -or $DepthWhere.Invoke()) {
                    $NextDepth = $Depth + 1
                }
                if ($NextDepth -gt $DepthMax) {
                    $ShouldRecurse = $false
                }
            }

            if ($ShouldRecurse) {
                $ObjectGrandChild = Find-ObjectWhere -Object ([ref]$ObjectChild) `
                    -FindWhere $FindWhere -FindMax $FindMax -AlreadyFound $AlreadyFound `
                    -DigProperties $DigProperties -DepthWhere $DepthWhere -DepthMax $DepthMax -Depth $NextDepth
                $RecurseCount ++

                if ([bool]$ObjectGrandChild) {
                    $Found += $ObjectGrandChild
                    $AlreadyFound += $ObjectGrandChild.count
                }
            }
        } # ObjectChildren
    } # DigProperties
    if ($Found.count -gt 0) {
        Stop-FunctionMeasurement -FunctionName "Find-ObjectWhere: $FindWhere"
        return $Found
    }
    Stop-FunctionMeasurement -FunctionName "Find-ObjectWhere: $FindWhere"
} # END function Find-ObjectWhere

function Find-Title {
    param(
        [Parameter(ValueFromPipeline, Mandatory)]
        $Object
    )
    process {
        Start-FunctionMeasurement -FunctionName "Find-Title"
        if ($Object.Name -eq $ContentHeaderBorderName) { $ContentHeaderBorder = $Object }
        else {
            $ContentHeaderBorder = Find-ObjectWhere -Object ([ref]$Object) -FindWhere { $_.Name -eq $ContentHeaderBorderName } -DigProperties 'Parent' -FindMax 1
        }
        $ContentHeaderTitleBorderDock = Get-WrapperTitleDock -Wrapper $ContentHeaderBorder
        $ContentHeaderTitleValue = Find-ObjectWhere -Object ([ref]$ContentHeaderTitleBorderDock) -FindWhere { $_.Name -eq $ContentHeaderTitleValueName } -FindMax 1
        $ContentHeaderDescriptionValue = Find-ObjectWhere -Object ([ref]$ContentHeaderTitleBorderDock) -FindWhere { $_.Name -eq $ContentHeaderDescriptionValueName } -FindMax 1
        $TitleResult = "$($ContentHeaderTitleValue.Text) - $($ContentHeaderDescriptionValue.Text)"
        Stop-FunctionMeasurement -FunctionName "Find-Title"
        $TitleResult
    }
} # END function Find-Title

function Get-ContentWrapperFromButton {
    param(
        [Parameter(Mandatory)]$Button,
        [Parameter(Mandatory)][string]$Suffix
    )
    Start-FunctionMeasurement -FunctionName "Get-ContentWrapperFromButton"
    $TargetButton = Resolve-TargetElement $Button
    if (-not $TargetButton) { return $null }
    if ($script:UniversalSharedMenu -and $script:UniversalSharedMenu.Tag -is [hashtable] -and $script:UniversalSharedMenu.Tag.ContainsKey('ActiveWrapper') -and $script:UniversalSharedMenu.Tag.ActiveWrapper) {
        $IsSharedMenuButton = $false
        $CheckElement = $TargetButton
        while ($CheckElement) {
            if ($CheckElement -eq $script:UniversalSharedMenu) {
                $IsSharedMenuButton = $true
                break
            }
            $CheckElement = $CheckElement.Parent
        }
        if ($IsSharedMenuButton) {
            Stop-FunctionMeasurement -FunctionName "Get-ContentWrapperFromButton"
            return $script:UniversalSharedMenu.Tag.ActiveWrapper
        }
    }
    if (-not $TargetButton.Name) { return $null }
    $ExpectedWrapperName = $TargetButton.Name.Replace("_$Suffix", '')
    $ContentWrapper = Find-ObjectWhere -Object ([ref]$TargetButton) -FindWhere { $_.Name -eq $ExpectedWrapperName } -DigProperties 'Parent' -FindMax 1
    Stop-FunctionMeasurement -FunctionName "Get-ContentWrapperFromButton"
    return (Resolve-TargetElement $ContentWrapper)
} # END function Get-ContentWrapperFromButton

function Get-ParentWrapperBorder {
    param(
        [Parameter(Mandatory)]$Element,
        [switch]$HeaderOnly
    )
    Start-FunctionMeasurement -FunctionName "Get-ParentWrapperBorder"
    $Target = Resolve-TargetElement $Element
    if (-not $Target) { return $null }
    $TargetNames = if ($HeaderOnly) { @($ContentHeaderBorderName) } else { @($ContentHeaderBorderName, $ContentBorderName) }

    $Current = $Target.Parent
    while ($null -ne $Current) {
        if ($TargetNames -contains $Current.Name) {
            Stop-FunctionMeasurement -FunctionName "Get-ParentWrapperBorder"
            return (Resolve-TargetElement $Current)
        }
        $Current = $Current.Parent
    }

    $Found = Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $TargetNames -contains $_.Name } -DigProperties 'Parent' -FindMax 1
    Stop-FunctionMeasurement -FunctionName "Get-ParentWrapperBorder"
    return (Resolve-TargetElement $Found)
} # END function Get-ParentWrapperBorder

function Get-WrapperMenu {
    param([Parameter(Mandatory)]$Wrapper)
    Start-FunctionMeasurement -FunctionName "Get-WrapperMenu"
    $Target = Resolve-TargetElement $Wrapper
    if (-not $Target) { return $null }
    if ($Target.Name -eq $MenuName) { return $Target }
    if ($Target.Name -eq $ButtonMenuName) { return $Target.Parent }
    if ($Target.Tag -is [hashtable] -and $Target.Tag.ContainsKey('Menu') -and $Target.Tag.Menu) {
        return (Resolve-TargetElement $Target.Tag.Menu)
    }
    $Found = Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -eq $MenuName } -DepthMax 1 -DepthWhere { $_.Name -eq $ContentSlotElementName } -FindMax 1
    $ResolvedMenu = Resolve-TargetElement $Found
    if ($ResolvedMenu -and ($Target.Tag -is [hashtable])) {
        $Target.Tag.Menu = $ResolvedMenu
    }
    Stop-FunctionMeasurement -FunctionName "Get-WrapperMenu"
    return $ResolvedMenu
} # END function Get-WrapperMenu

function Get-WrapperContentSlot {
    param([Parameter(Mandatory)]$Wrapper)
    Start-FunctionMeasurement -FunctionName "Get-WrapperContentSlot"
    $Target = Resolve-TargetElement $Wrapper
    if (-not $Target) { return $null }
    if ($Target.Name -eq $ContentSlotElementName) { return $Target }
    if ($Target.Tag -is [hashtable] -and $Target.Tag.ContainsKey('ContentSlot') -and $Target.Tag.ContentSlot) {
        return (Resolve-TargetElement $Target.Tag.ContentSlot)
    }
    $Found = Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -eq $ContentSlotElementName } -DepthMax 1 -DepthWhere { $_.Name -eq $ContentSlotElementName } -FindMax 1
    $ResolvedSlot = Resolve-TargetElement $Found
    if ($ResolvedSlot -and ($Target.Tag -is [hashtable])) {
        $Target.Tag.ContentSlot = $ResolvedSlot
    }
    Stop-FunctionMeasurement -FunctionName "Get-WrapperContentSlot"
    return $ResolvedSlot
} # END function Get-WrapperContentSlot

function Get-WrapperIndicatorButton {
    param(
        [Parameter(Mandatory)]$Wrapper,
        [Parameter(Mandatory)][string]$TagPropertyName,
        [Parameter(Mandatory)][string]$IndicatorButtonNameConstant
    )
    Start-FunctionMeasurement -FunctionName "Get-WrapperIndicatorButton"
    $Target = Resolve-TargetElement $Wrapper
    if (-not $Target) {
        Stop-FunctionMeasurement -FunctionName "Get-WrapperIndicatorButton"
        return $null
    }
    if ($Target.Tag -is [hashtable] -and $Target.Tag.ContainsKey($TagPropertyName) -and $Target.Tag[$TagPropertyName]) {
        Stop-FunctionMeasurement -FunctionName "Get-WrapperIndicatorButton"
        return $Target.Tag[$TagPropertyName]
    }
    $Button = Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -like "*$IndicatorButtonNameConstant*" } -DepthMax 2 -FindMax 1
    $ResolvedButton = Resolve-TargetElement $Button
    if ($Target.Tag -is [hashtable]) {
        $Target.Tag[$TagPropertyName] = $ResolvedButton
    }
    Stop-FunctionMeasurement -FunctionName "Get-WrapperIndicatorButton"
    return $ResolvedButton
} # END function Get-WrapperIndicatorButton

function Get-WrapperLockIndicatorButton {
    param([Parameter(Mandatory)]$Wrapper)
    Start-FunctionMeasurement -FunctionName "Get-WrapperLockIndicatorButton"
    $ReturnValue = Get-WrapperIndicatorButton -Wrapper $Wrapper -TagPropertyName 'LockIndicatorButton' -IndicatorButtonNameConstant $UniversalMenuLockIndicatorButtonName
    Stop-FunctionMeasurement -FunctionName "Get-WrapperLockIndicatorButton"
    return $ReturnValue
} # END function Get-WrapperLockIndicatorButton

function Get-WrapperDisableIndicatorButton {
    param([Parameter(Mandatory)]$Wrapper)
    Start-FunctionMeasurement -FunctionName "Get-WrapperDisableIndicatorButton"
    $ReturnValue = Get-WrapperIndicatorButton -Wrapper $Wrapper -TagPropertyName 'DisableIndicatorButton' -IndicatorButtonNameConstant $UniversalMenuDisableIndicatorButtonName
    Stop-FunctionMeasurement -FunctionName "Get-WrapperDisableIndicatorButton"
    return $ReturnValue
} # END function Get-WrapperDisableIndicatorButton

function Set-WrapperIndicatorVisualState {
    param(
        [Parameter(Mandatory)]$Wrapper,
        [Parameter(Mandatory)][bool]$IsActive,
        [Parameter(Mandatory)][string]$IndicatorButtonNameConstant,
        [Parameter(Mandatory)][string]$TagPropertyName,
        [Parameter(Mandatory)][string]$Content,
        [Parameter(Mandatory)][string]$ToolTip,
        [Parameter(Mandatory)][scriptblock]$OnClick,
        [scriptblock]$GetInsertIndex
    )
    Start-FunctionMeasurement -FunctionName "Set-WrapperIndicatorVisualState"
    $Target = Resolve-TargetElement $Wrapper
    if (-not $Target) {
        Stop-FunctionMeasurement -FunctionName "Set-WrapperIndicatorVisualState"
        return
    }

    $Dock = Get-WrapperTitleDock -Wrapper $Target
    if (-not $Dock) {
        Stop-FunctionMeasurement -FunctionName "Set-WrapperIndicatorVisualState"
        return
    }

    $ExistingButton = Get-WrapperIndicatorButton -Wrapper $Target -TagPropertyName $TagPropertyName -IndicatorButtonNameConstant $IndicatorButtonNameConstant
    if ($IsActive) {
        if (-not $ExistingButton) {
            $Button = New-BaseButton @{
                Name                       = "$($Target.Name)_$IndicatorButtonNameConstant"
                Content                    = $Content
                ToolTip                    = $ToolTip
                Background                 = $TransparentColorBrush
                BorderBrush                = $TransparentColorBrush
                BorderThickness            = 0
                Cursor                     = 'Hand'
                VerticalAlignment          = 'Center'
                HorizontalAlignment        = 'Left'
                VerticalContentAlignment   = 'Center'
                HorizontalContentAlignment = 'Center'
                Width                      = $IndicatorButtonDimension
                Height                     = $IndicatorButtonDimension
                Padding                    = 0
                Margin                     = '2,0,2,0'
                FontSize                   = $FontSizes.Indicator
                Foreground                 = $DefaultForegroundTextColor
                Focusable                  = $true
            }
            $Button.Add_Click($OnClick)

            $InsertIndex = if ($null -ne $GetInsertIndex) {
                & $GetInsertIndex $Dock $Target
            }
            else {
                0
            }

            if ($InsertIndex -ge $Dock.Children.Count) {
                [void]$Dock.Children.Add($Button)
            }
            else {
                $Dock.Children.Insert($InsertIndex, $Button)
            }
            [System.Windows.Controls.DockPanel]::SetDock($Button, 'Left')
            if ($Target.Tag -is [hashtable]) {
                $Target.Tag[$TagPropertyName] = $Button
            }
        }
        else {
            $ExistingButton.Visibility = 'Visible'
        }
    }
    else {
        $AllIndicators = Find-ObjectWhere -Object ([ref]$Dock) -FindWhere { $_.Name -like "*$IndicatorButtonNameConstant*" }
        if ($AllIndicators) {
            foreach ($Indicator in @($AllIndicators)) {
                $ResolvedInd = Resolve-TargetElement $Indicator
                if ($ResolvedInd -and $ResolvedInd.Parent) {
                    $ResolvedInd.Parent.Children.Remove($ResolvedInd)
                }
            }
        }
        if ($Target.Tag -is [hashtable]) {
            $Target.Tag[$TagPropertyName] = $null
        }
    }
    Stop-FunctionMeasurement -FunctionName "Set-WrapperIndicatorVisualState"
} # END function Set-WrapperIndicatorVisualState

function Set-WrapperLockVisualState {
    param(
        [Parameter(Mandatory)]$Wrapper,
        [Parameter(Mandatory)][bool]$IsLocked
    )
    Start-FunctionMeasurement -FunctionName 'Set-WrapperLockVisualState'
    Set-WrapperIndicatorVisualState `
        -Wrapper $Wrapper `
        -IsActive $IsLocked `
        -IndicatorButtonNameConstant $UniversalMenuLockIndicatorButtonName `
        -TagPropertyName 'LockIndicatorButton' `
        -Content '🔒' `
        -ToolTip $LockUnlockButtonItemToolTipLocked `
        -OnClick {
        param($Sender, $EventArgs)
        $ParentTarget = Get-ParentWrapperBorder -Element $Sender
        if ($ParentTarget) {
            Set-TargetLockedState -Target $ParentTarget -IsLocked $false
        }
    } `
        -GetInsertIndex { 0 }
    Stop-FunctionMeasurement -FunctionName 'Set-WrapperLockVisualState'
} # END function Set-WrapperLockVisualState

function Set-WrapperDisabledVisualState {
    param(
        [Parameter(Mandatory)]$Wrapper,
        [Parameter(Mandatory)][bool]$IsDisabled
    )
    Start-FunctionMeasurement -FunctionName 'Set-WrapperDisabledVisualState'
    Set-WrapperIndicatorVisualState `
        -Wrapper $Wrapper `
        -IsActive $IsDisabled `
        -IndicatorButtonNameConstant $UniversalMenuDisableIndicatorButtonName `
        -TagPropertyName 'DisableIndicatorButton' `
        -Content '❌' `
        -ToolTip $DisableEnableButtonToolTipDisabled `
        -OnClick {
        param($Sender, $EventArgs)
        $ParentTarget = Get-ParentWrapperBorder -Element $Sender
        if ($ParentTarget) {
            if (Get-IsLocked $ParentTarget) { return }
            Set-TargetDisabledState -Target $ParentTarget -IsDisabled $false
        }
    } `
        -GetInsertIndex {
        param($Dock, $Target)
        $ExistingLock = Get-WrapperLockIndicatorButton -Wrapper $Target
        if ($ExistingLock -and $ExistingLock.Parent -eq $Dock) {
            $Dock.Children.IndexOf($ExistingLock) + 1
        }
        else {
            0
        }
    }
    Stop-FunctionMeasurement -FunctionName 'Set-WrapperDisabledVisualState'
} # END function Set-WrapperDisabledVisualState

function Set-RichTextBoxText {
    param(
        [Parameter(Mandatory)]$RichTextBox,
        [string]$Text = $null
    )
    Start-FunctionMeasurement -FunctionName 'Set-RichTextBoxText'
    $Paragraph = New-Object System.Windows.Documents.Paragraph
    $Paragraph.Margin = '0'
    if (-not [string]::IsNullOrEmpty($Text)) {
        $Paragraph.Inlines.Add($Text) | Out-Null
    }
    $RichTextBox.Document.Blocks.Clear()
    $RichTextBox.Document.Blocks.Add($Paragraph)

    Stop-FunctionMeasurement -FunctionName 'Set-RichTextBoxText'
} # END function Set-RichTextBoxText

function Get-CustomDateTimePickers {
    param(
        [Parameter(Mandatory)]$Wrapper
    )
    Start-FunctionMeasurement -FunctionName "Get-CustomDateTimePickers"
    $Target = Resolve-TargetElement $Wrapper
    if (-not $Target) { return @() }
    $Pickers = [System.Collections.ArrayList]@()
    if ($Target.Name -eq $CustomDateTimePickerName) {
        [void]$Pickers.Add($Target)
    }
    $ChildPickers = Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -eq $CustomDateTimePickerName }
    if ($ChildPickers) {
        foreach ($Picker in @($ChildPickers)) {
            [void]$Pickers.Add($Picker)
        }
    }
    Stop-FunctionMeasurement -FunctionName "Get-CustomDateTimePickers"
    return @($Pickers)
} # END function Get-CustomDateTimePickers

function Get-WrapperTitleDock {
    param([Parameter(Mandatory)]$Wrapper)
    Start-FunctionMeasurement -FunctionName "Get-WrapperTitleDock"
    $Target = Resolve-TargetElement $Wrapper
    if (-not $Target) {
        Stop-FunctionMeasurement -FunctionName "Get-WrapperTitleDock"
        return $null
    }
    $DockName = if ($Target.Name -eq $ContentHeaderBorderName) {
        $ContentHeaderTitleBorderDockName
    }
    else {
        $ContentBorderDockName
    }
    $Dock = Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -eq $DockName } -FindMax 1
    if ($Dock -is [array]) { $Dock = $Dock[0] }
    $ResolvedDock = Resolve-TargetElement $Dock
    Stop-FunctionMeasurement -FunctionName "Get-WrapperTitleDock"
    return $ResolvedDock
} # END function Get-WrapperTitleDock

function Resolve-ActionTargetWrapper {
    param(
        [Parameter(Mandatory)]$Sender,
        [string]$ActionFrom,
        [string]$FallbackSuffix
    )
    Start-FunctionMeasurement -FunctionName "Resolve-ActionTargetWrapper"
    $TargetSender = Resolve-TargetElement $Sender
    if (-not $TargetSender) {
        Stop-FunctionMeasurement -FunctionName "Resolve-ActionTargetWrapper"
        return $null
    }

    if ($script:UniversalSharedMenu -and $script:UniversalSharedMenu.Tag -is [hashtable] -and $script:UniversalSharedMenu.Tag.ActiveWrapper) {
        $CheckElement = $TargetSender
        while ($CheckElement) {
            if ($CheckElement -eq $script:UniversalSharedMenu) {
                Stop-FunctionMeasurement -FunctionName "Resolve-ActionTargetWrapper"
                return $script:UniversalSharedMenu.Tag.ActiveWrapper
            }
            $CheckElement = $CheckElement.Parent
        }
    }

    if (-not [string]::IsNullOrWhiteSpace($ActionFrom)) {
        $Found = Resolve-TargetElement (Find-ObjectWhere -Object ([ref]$TargetSender) -FindWhere { $_.Name -eq $ActionFrom } -DigProperties 'Parent' -FindMax 1)
        if ($Found) {
            Stop-FunctionMeasurement -FunctionName "Resolve-ActionTargetWrapper"
            return $Found
        }
    }
    elseif (-not [string]::IsNullOrWhiteSpace($FallbackSuffix)) {
        $FoundFromButton = Get-ContentWrapperFromButton -Button $TargetSender -Suffix $FallbackSuffix
        if ($FoundFromButton) {
            Stop-FunctionMeasurement -FunctionName "Resolve-ActionTargetWrapper"
            return $FoundFromButton
        }
    }

    $ParentBorder = Get-ParentWrapperBorder -Element $TargetSender
    Stop-FunctionMeasurement -FunctionName "Resolve-ActionTargetWrapper"
    return $ParentBorder
} # END function Resolve-ActionTargetWrapper

function Get-ArraySlotItemCounts {
    param(
        [Parameter(Mandatory)]$ContentSlot,
        [switch]$IncludeLocked
    )
    Start-FunctionMeasurement -FunctionName "Get-ArraySlotItemCounts"
    $Slot = Resolve-TargetElement $ContentSlot
    $TotalCount = if ($Slot -and $Slot.Children) { $Slot.Children.Count } else { 0 }
    $DisabledCount = 0
    $LockedCount = 0

    if ($TotalCount -gt 0) {
        foreach ($Child in @($Slot.Children)) {
            if ($IncludeLocked -and (Get-IsLocked $Child)) {
                $LockedCount++
            }
            if ($Child.Tag -is [hashtable] -and $Child.Tag.ContainsKey('IsDisabled')) {
                if ($Child.Tag.IsDisabled) { $DisabledCount++ }
            }
            elseif ($Child.Tag -is [hashtable] -and $Child.Tag.ContainsKey('DisableEnableButton') -and $Child.Tag.DisableEnableButton) {
                if ($null -eq $Child.Tag.DisableEnableButton.Icon) { $DisabledCount++ }
            }
        }
    }

    $Result = [pscustomobject]@{
        TotalCount    = $TotalCount
        DisabledCount = $DisabledCount
        EnabledCount  = ($TotalCount - $DisabledCount)
        LockedCount   = $LockedCount
    }
    Stop-FunctionMeasurement -FunctionName "Get-ArraySlotItemCounts"
    return $Result
} # END function Get-ArraySlotItemCounts

function Reset-DragDropTargetVisuals {
    param([Parameter(Mandatory)]$Target)
    Start-FunctionMeasurement -FunctionName "Reset-DragDropTargetVisuals"
    $Element = Resolve-TargetElement $Target
    if (-not $Element) {
        Stop-FunctionMeasurement -FunctionName "Reset-DragDropTargetVisuals"
        return
    }

    if ($Element.Tag -is [hashtable] -and $Element.Tag.ContainsKey('PreDragBorderBrush') -and $null -ne $Element.Tag.PreDragBorderBrush) {
        $Element.BorderBrush = $Element.Tag.PreDragBorderBrush
        $Element.BorderThickness = $Element.Tag.PreDragBorderThickness
        $Element.Tag.PreDragBorderBrush = $null
        $Element.Tag.PreDragBorderThickness = $null
    }
    else {
        $Element.BorderBrush = $DefaultBorderBrushColor
        $OriginalThickness = if ($Element.Tag -is [hashtable] -and $Element.Tag.ContainsKey('OriginalBorderThickness') -and $Element.Tag.OriginalBorderThickness) {
            $Element.Tag.OriginalBorderThickness
        }
        else {
            [System.Windows.Thickness]::new(1)
        }
        $Element.BorderThickness = $OriginalThickness
    }
    Stop-FunctionMeasurement -FunctionName "Reset-DragDropTargetVisuals"
} # END function Reset-DragDropTargetVisuals

function Test-DragDropValidTarget {
    param(
        [Parameter(Mandatory)]$TargetElement,
        [Parameter(Mandatory)]$DragEventArgs,
        $DraggingItem
    )
    Start-FunctionMeasurement -FunctionName "Test-DragDropValidTarget"
    $Target = Resolve-TargetElement $TargetElement
    if (-not $Target) {
        Stop-FunctionMeasurement -FunctionName "Test-DragDropValidTarget"
        return $false
    }

    $SourceUid = $DragEventArgs.Data.GetData([String])
    if ($SourceUid -and $SourceUid -eq $Target.Uid) {
        Stop-FunctionMeasurement -FunctionName "Test-DragDropValidTarget"
        return $false
    }

    $Array = $Target.Parent
    if (-not $Array -or -not $Array.Children) {
        Stop-FunctionMeasurement -FunctionName "Test-DragDropValidTarget"
        return $false
    }

    $DraggingItemIndex = $Array.Children.IndexOf($DraggingItem)
    if ($DraggingItemIndex -eq -1) {
        Stop-FunctionMeasurement -FunctionName "Test-DragDropValidTarget"
        return $false
    }

    Stop-FunctionMeasurement -FunctionName "Test-DragDropValidTarget"
    return $true
} # END function Test-DragDropValidTarget

function Move-ArraySlotItem {
    param(
        [Parameter(Mandatory)]$ArrayContainer,
        [Parameter(Mandatory)]$SourceItem,
        [Parameter(Mandatory)][int]$TargetIndex,
        [switch]$SwapMode,
        $DestinationItem = $null
    )
    Start-FunctionMeasurement -FunctionName "Move-ArraySlotItem"
    $Array = Resolve-TargetElement $ArrayContainer
    $Source = Resolve-TargetElement $SourceItem
    if (-not $Array -or -not $Source) {
        Stop-FunctionMeasurement -FunctionName "Move-ArraySlotItem"
        return
    }

    $SourceIndex = $Array.Children.IndexOf($Source)
    if ($SourceIndex -eq -1) {
        Stop-FunctionMeasurement -FunctionName "Move-ArraySlotItem"
        return
    }

    $Target = if ($DestinationItem) { Resolve-TargetElement $DestinationItem } else { $null }

    $Array.Children.Remove($Source)
    $Array.Children.Insert($TargetIndex, $Source)

    if ($SwapMode -and $Target -and $SourceIndex -ge 0) {
        $Array.Children.Remove($Target)
        $Array.Children.Insert($SourceIndex, $Target)
    }

    Reset-ArrayIndexes ([ref]$Array)
    Stop-FunctionMeasurement -FunctionName "Move-ArraySlotItem"
} # END function Move-ArraySlotItem

function New-RandomConfigurationCharacterSetRow {
    param(
        [Parameter(Mandatory)][string]$LabelText,
        [Parameter(Mandatory)][bool]$IsChecked,
        [Parameter(Mandatory)][string]$DefaultCharacters,
        [string]$CurrentCharacters,
        [Parameter(Mandatory)][scriptblock]$NewResetButtonScriptBlock,
        [Parameter(Mandatory)][scriptblock]$UpdatePreviewScriptBlock,
        [Parameter(Mandatory)][string]$ToolTipDescription
    )
    Start-FunctionMeasurement -FunctionName "New-RandomConfigurationCharacterSetRow"

    $Dock = New-BaseDockPanel @{
        LastChildFill = $true
        Margin        = '0,2,0,2'
    }

    $CheckBox = New-BaseCheckBox @{
        Content           = $LabelText
        IsChecked         = $IsChecked
        Width             = 95
        FontSize          = $FontSizes.Dialog
        VerticalAlignment = 'Center'
    }
    [System.Windows.Controls.DockPanel]::SetDock($CheckBox, 'Left')
    $Dock.Children.Add($CheckBox) | Out-Null

    $InitialText = if ($null -ne $CurrentCharacters) { [string]$CurrentCharacters } else { $DefaultCharacters }

    $TextBox = New-BaseTextBox @{
        Text              = $InitialText
        Background        = $InputDarkBackgroundColor
        Foreground        = $ControlForegroundLightColor
        BorderBrush       = $ControlSecondaryBorderBrush
        BorderThickness   = 1
        FontSize          = $FontSizes.Dialog
        FontFamily        = $FontFamily
        Padding           = '3'
        Margin            = '4,0,0,0'
        VerticalAlignment = 'Center'
    }

    $ResetButton = & $NewResetButtonScriptBlock -ToolTipText $ToolTipDescription -OnClickAction {
        $TextBox.Text = $DefaultCharacters
        & $UpdatePreviewScriptBlock
    }
    [System.Windows.Controls.DockPanel]::SetDock($ResetButton, 'Right')
    $Dock.Children.Add($ResetButton) | Out-Null
    $Dock.Children.Add($TextBox) | Out-Null

    $Result = [pscustomobject]@{
        DockPanel   = $Dock
        CheckBox    = $CheckBox
        TextBox     = $TextBox
        ResetButton = $ResetButton
    }

    Stop-FunctionMeasurement -FunctionName "New-RandomConfigurationCharacterSetRow"
    return $Result
} # END function New-RandomConfigurationCharacterSetRow

function Format-CommaSeparatedValuesCellValue {
    param($Value)
    Start-FunctionMeasurement -FunctionName "Format-CommaSeparatedValuesCellValue"
    $FormattedValue = if ($Value -is [array] -or $Value -is [System.Collections.IDictionary] -or $Value -is [System.Management.Automation.PSCustomObject]) {
        ConvertTo-Json -InputObject $Value -Compress -Depth 10
    }
    else {
        $Value
    }
    Stop-FunctionMeasurement -FunctionName "Format-CommaSeparatedValuesCellValue"
    return $FormattedValue
} # END function Format-CommaSeparatedValuesCellValue

function New-WrapperTag {
    param(
        $Type,
        [bool]$ArrayItem = $false,
        [string]$OriginalTitle = $null
    )
    Start-FunctionMeasurement -FunctionName "New-WrapperTag"
    $Tag = @{
        Type           = $Type
        ActiveQuickSet = $null
        OriginalTitle  = $OriginalTitle
        ArrayItem      = $ArrayItem
        IsDisabled     = $false
        IsLocked       = $false
    }
    Stop-FunctionMeasurement -FunctionName "New-WrapperTag"
    return $Tag
} # END function New-WrapperTag

function Get-WrapperActiveContentElements {
    param(
        [Parameter(Mandatory)]$Wrapper,
        [switch]$IncludeDateTimeBoxes
    )
    Start-FunctionMeasurement -FunctionName "Get-WrapperActiveContentElements"
    $TargetWrapper = Resolve-TargetElement $Wrapper
    if (-not $TargetWrapper) {
        Stop-FunctionMeasurement -FunctionName "Get-WrapperActiveContentElements"
        return @()
    }

    if ((Get-IsLocked $TargetWrapper)) {
        Stop-FunctionMeasurement -FunctionName "Get-WrapperActiveContentElements"
        return @()
    }

    $ResultElements = [System.Collections.ArrayList]@()

    $Contents = @()
    if ($TargetWrapper.Name -eq $ContentElementName) {
        $Contents += $TargetWrapper
    }
    $ChildContents = Find-ObjectWhere -Object ([ref]$TargetWrapper) -FindWhere { $_.Name -eq $ContentElementName }
    if ($ChildContents) {
        $Contents += $ChildContents
    }

    :Contents foreach ($Content in $Contents) {
        if ((Get-IsLocked ([ref]$Content))) { continue Contents }
        [void]$ResultElements.Add($Content)
    }

    if ($IncludeDateTimeBoxes) {
        $DateTimePickers = Get-CustomDateTimePickers -Wrapper $TargetWrapper
        :DateTimePickers foreach ($DateTimePicker in $DateTimePickers) {
            if ((Get-IsLocked ([ref]$DateTimePicker))) { continue DateTimePickers }
            $DateBox = Find-ObjectWhere -Object ([ref]$DateTimePicker) -FindWhere { $_.Name -eq $ContentDateTimeDisplayTextBoxName } -FindMax 1
            if ($DateBox) {
                [void]$ResultElements.Add($DateBox)
            }
        }
    }

    Stop-FunctionMeasurement -FunctionName "Get-WrapperActiveContentElements"
    return @($ResultElements)
} # END function Get-WrapperActiveContentElements

function New-ContentElement {
    param(
        [Parameter(Mandatory)][ValidateSet('TextBox', 'PasswordBox', 'RichTextBox', 'ComboBox')]
        [string]$ControlType,
        $TargetType = $null,
        $Tag = $null,
        $Margin = 2,
        [hashtable]$AdditionalParameters = @{}
    )
    Start-FunctionMeasurement -FunctionName "New-ContentElement"
    $Parameters = @{
        Name   = $ContentElementName
        Margin = $Margin
    }

    if ($null -ne $TargetType) {
        $Parameters.Tag = @{ TargetType = $TargetType }
    }
    elseif ($null -ne $Tag) {
        $Parameters.Tag = $Tag
    }

    foreach ($Key in $AdditionalParameters.Keys) {
        $Parameters[$Key] = $AdditionalParameters[$Key]
    }

    $Element = switch ($ControlType) {
        'TextBox' { New-BaseTextBox $Parameters }
        'PasswordBox' { New-BasePasswordBox $Parameters }
        'RichTextBox' { New-BaseRichTextBox $Parameters }
        'ComboBox' { New-BaseComboBox $Parameters }
    }

    Stop-FunctionMeasurement -FunctionName "New-ContentElement"
    return $Element
} # END function New-ContentElement

#endregion #1 User Interface Helper Functions

#region #1 Base User Interface Controls

#region #2 Base User Interface Control Actions

function Add-BaseStackPanelChild {
    param( [ref]$StackPanel, [ref]$Child )
    Start-FunctionMeasurement -FunctionName "Add-BaseStackPanelChild"
    try {
        $StackPanel.Value.AddChild($Child.Value)
    }
    catch {
        Add-ScriptExecutionError -Context 'Add-BaseStackPanelChild' -ErrorRecord $_
    }
    Stop-FunctionMeasurement -FunctionName "Add-BaseStackPanelChild"
} # END function Add-BaseStackPanelChild

function Add-BaseDockPanelChild {
    param( [ref]$DockPanel, [ref]$Child, [System.Windows.Controls.Dock]$DockTo )
    Start-FunctionMeasurement -FunctionName "Add-BaseDockPanelChild"
    try {
        $DockPanel.Value.AddChild($Child.Value)
        if ($DockTo) { [System.Windows.Controls.DockPanel]::SetDock($Child.Value, $DockTo) }
    }
    catch {
        Add-ScriptExecutionError -Context 'Add-BaseDockPanelChild' -ErrorRecord $_
    }
    Stop-FunctionMeasurement -FunctionName "Add-BaseDockPanelChild"
} # END function Add-BaseDockPanelChild

function Add-BaseMenuChild {
    param( [ref]$Menu, [ref]$Child, [int]$Index = 0 )
    Start-FunctionMeasurement -FunctionName "Add-BaseMenuChild"
    try {
        $Menu.Value.Items.Insert($Index, $Child.Value)
    }
    catch {
        Add-ScriptExecutionError -Context 'Add-BaseMenuChild' -ErrorRecord $_
    }
    Stop-FunctionMeasurement -FunctionName "Add-BaseMenuChild"
} # END function Add-BaseMenuChild

function Add-HoverVisualState {
    param(
        [Parameter(Mandatory)]$Element,
        $HoverBackground = $null,
        $NormalBackground = $null,
        $HoverForeground = $null,
        $NormalForeground = $null
    )
    Start-FunctionMeasurement -FunctionName "Add-HoverVisualState"
    $Target = Resolve-TargetElement $Element
    if (-not $Target) {
        Stop-FunctionMeasurement -FunctionName "Add-HoverVisualState"
        return
    }

    $BrushConverter = [System.Windows.Media.BrushConverter]::new()
    $ResolvedHoverBg = if ($null -ne $HoverBackground) {
        if ($HoverBackground -is [System.Windows.Media.Brush]) { $HoverBackground } else { $BrushConverter.ConvertFromString([string]$HoverBackground) }
    }
    else { $null }

    $ResolvedNormalBg = if ($null -ne $NormalBackground) {
        if ($NormalBackground -is [System.Windows.Media.Brush]) { $NormalBackground } else { $BrushConverter.ConvertFromString([string]$NormalBackground) }
    }
    else { $null }

    $ResolvedHoverForeground = if ($null -ne $HoverForeground) {
        if ($HoverForeground -is [System.Windows.Media.Brush]) { $HoverForeground } else { $BrushConverter.ConvertFromString([string]$HoverForeground) }
    }
    else { $null }

    $ResolvedNormalForeground = if ($null -ne $NormalForeground) {
        if ($NormalForeground -is [System.Windows.Media.Brush]) { $NormalForeground } else { $BrushConverter.ConvertFromString([string]$NormalForeground) }
    }
    else { $null }

    $Target.Add_MouseEnter(({
                param($Sender, $EventArgs)
                if ($null -ne $ResolvedHoverBg) { $Sender.Background = $ResolvedHoverBg }
                if ($null -ne $ResolvedHoverForeground) { $Sender.Foreground = $ResolvedHoverForeground }
            }).GetNewClosure())

    $Target.Add_MouseLeave(({
                param($Sender, $EventArgs)
                if ($null -ne $ResolvedNormalBg) { $Sender.Background = $ResolvedNormalBg }
                if ($null -ne $ResolvedNormalForeground) { $Sender.Foreground = $ResolvedNormalForeground }
            }).GetNewClosure())

    Stop-FunctionMeasurement -FunctionName "Add-HoverVisualState"
} # END function Add-HoverVisualState

#endregion #2 Base User Interface Control Actions

#region #2 Base User Interface Control Elements

function New-BaseControl {
    param(
        [Parameter(Mandatory)][type]$TargetType,
        [Parameter(Mandatory)][string]$FunctionName,
        [hashtable]$Parameters = @{},
        [switch]$ApplyDefaultInputStyle
    )
    Start-FunctionMeasurement -FunctionName $FunctionName
    if ($ApplyDefaultInputStyle) {
        $Parameters.FontFamily = $FontFamily
        $Parameters.Foreground = $ControlForegroundLightColor
        $Parameters.Cursor = 'Hand'
    }
    $ReturnValue = [System.Management.Automation.LanguagePrimitives]::ConvertTo($Parameters, $TargetType)
    Stop-FunctionMeasurement -FunctionName $FunctionName
    return $ReturnValue
} # END function New-BaseControl

function New-BaseWindow {
    param( [hashtable]$Parameters = @{} )
    return (New-BaseControl -TargetType ([System.Windows.Window]) -FunctionName 'New-BaseWindow' -Parameters $Parameters)
} # END function New-BaseWindow

function New-BaseBorder {
    param( [hashtable]$Parameters = @{} )
    return (New-BaseControl -TargetType ([System.Windows.Controls.Border]) -FunctionName 'New-BaseBorder' -Parameters $Parameters)
} # END function New-BaseBorder

function New-BaseStackPanel {
    param( [hashtable]$Parameters = @{} )
    return (New-BaseControl -TargetType ([System.Windows.Controls.StackPanel]) -FunctionName 'New-BaseStackPanel' -Parameters $Parameters)
} # END function New-BaseStackPanel

function New-BaseScrollViewer {
    param( [hashtable]$Parameters = @{} )
    return (New-BaseControl -TargetType ([System.Windows.Controls.ScrollViewer]) -FunctionName 'New-BaseScrollViewer' -Parameters $Parameters)
} # END function New-BaseScrollViewer

function New-BaseDockPanel {
    param( [hashtable]$Parameters = @{} )
    return (New-BaseControl -TargetType ([System.Windows.Controls.DockPanel]) -FunctionName 'New-BaseDockPanel' -Parameters $Parameters)
} # END function New-BaseDockPanel

function New-BaseGrid {
    param( [hashtable]$Parameters = @{} )
    return (New-BaseControl -TargetType ([System.Windows.Controls.Grid]) -FunctionName 'New-BaseGrid' -Parameters $Parameters)
} # END function New-BaseGrid

function New-BaseGridSplitter {
    param( [hashtable]$Parameters = @{} )
    return (New-BaseControl -TargetType ([System.Windows.Controls.GridSplitter]) -FunctionName 'New-BaseGridSplitter' -Parameters $Parameters)
} # END function New-BaseGridSplitter

function New-BaseTextBox {
    param( [hashtable]$Parameters = @{} )
    return (New-BaseControl -TargetType ([System.Windows.Controls.TextBox]) -FunctionName 'New-BaseTextBox' -Parameters $Parameters)
} # END function New-BaseTextBox

function New-BaseTextBlock {
    param( [hashtable]$Parameters = @{} )
    Start-FunctionMeasurement -FunctionName 'New-BaseTextBlock'
    try {
        [System.Windows.Controls.TextBlock]$Parameters
    }
    catch {
        Add-ScriptExecutionError -Context 'New-BaseTextBlock' -ErrorRecord $_
    }

    Stop-FunctionMeasurement -FunctionName 'New-BaseTextBlock'
} # END function New-BaseTextBlock

function New-BaseRichTextBox {
    param( [hashtable]$Parameters = @{} )
    Start-FunctionMeasurement -FunctionName 'New-BaseRichTextBox'

    # 1. Intercept 'Text' so WPF doesn't break trying to convert it to blocks
    $InitialText = $null
    if ($Parameters.ContainsKey('Text')) {
        $InitialText = $Parameters['Text']
        $Parameters.Remove('Text')
    }

    # 2. Create the RichTextBox with the remaining parameters
    $RichTextBox = [System.Windows.Controls.RichTextBox]$Parameters

    # 3. Force it to behave like a single-line TextBox
    $RichTextBox.AcceptsReturn = $false
    $RichTextBox.AcceptsTab = $false
    $RichTextBox.VerticalScrollBarVisibility = 'Auto'
    $RichTextBox.HorizontalScrollBarVisibility = 'Disabled'
    $RichTextBox.MinWidth = 150

    # 4. Remove default RichTextBox padding and margins and insert initial text if any was provided
    $RichTextBox.Document.PagePadding = '0'
    Set-RichTextBoxText -RichTextBox $RichTextBox -Text $InitialText

    $ReturnValue = $RichTextBox
    Stop-FunctionMeasurement -FunctionName 'New-BaseRichTextBox'
    return $ReturnValue
} # END function New-BaseRichTextBox

function New-BaseButton {
    param( [hashtable]$Parameters = @{} )
    return (New-BaseControl -TargetType ([System.Windows.Controls.Button]) -FunctionName 'New-BaseButton' -Parameters $Parameters)
} # END function New-BaseButton

function New-BaseCheckBox {
    param( [hashtable]$Parameters = @{} )
    return (New-BaseControl -TargetType ([System.Windows.Controls.CheckBox]) -FunctionName 'New-BaseCheckBox' -Parameters $Parameters -ApplyDefaultInputStyle)
} # END function New-BaseCheckBox

function New-BaseRadioButton {
    param( [hashtable]$Parameters = @{} )
    return (New-BaseControl -TargetType ([System.Windows.Controls.RadioButton]) -FunctionName 'New-BaseRadioButton' -Parameters $Parameters -ApplyDefaultInputStyle)
} # END function New-BaseRadioButton

function New-BaseSeparator {
    param( [hashtable]$Parameters = @{} )
    return (New-BaseControl -TargetType ([System.Windows.Controls.Separator]) -FunctionName 'New-BaseSeparator' -Parameters $Parameters)
} # END function New-BaseSeparator

function New-BaseComboBox {
    param( [hashtable]$Parameters = @{} )
    Start-FunctionMeasurement -FunctionName 'New-BaseComboBox'
    if (-not $Parameters.ContainsKey('Background')) {
        $Parameters.Background = $InputDarkBackgroundColor
    }
    if (-not $Parameters.ContainsKey('Foreground')) {
        $Parameters.Foreground = $ControlForegroundLightColor
    }
    if (-not $Parameters.ContainsKey('BorderBrush')) {
        $Parameters.BorderBrush = $ControlSecondaryBorderBrush
    }
    if (-not $Parameters.ContainsKey('BorderThickness')) {
        $Parameters.BorderThickness = 1
    }
    $ComboBox = New-BaseControl -TargetType ([System.Windows.Controls.ComboBox]) -FunctionName 'New-BaseComboBox' -Parameters $Parameters
    if ($ComboBox -is [System.Windows.Controls.ComboBox]) {
        try {
            $ComboBox.Template = [System.Windows.Markup.XamlReader]::Parse($DarkThemeComboBoxControlTemplateXaml)
            $ComboBox.ItemContainerStyle = [System.Windows.Markup.XamlReader]::Parse($DarkThemeComboBoxItemContainerStyleXaml)
        }
        catch {
            Add-ScriptExecutionError -Context 'New-BaseComboBox.ApplyStyle' -ErrorRecord $_
        }
    }
    Stop-FunctionMeasurement -FunctionName 'New-BaseComboBox'
    return $ComboBox
} # END function New-BaseComboBox

function New-BaseMenu {
    param( [hashtable]$Parameters = @{} )
    return (New-BaseControl -TargetType ([System.Windows.Controls.Menu]) -FunctionName 'New-BaseMenu' -Parameters $Parameters)
} # END function New-BaseMenu

function New-BaseMenuItem {
    param( [hashtable]$Parameters = @{} )
    Start-FunctionMeasurement -FunctionName 'New-BaseMenuItem'
    $Parameters.FontFamily = $FontFamily
    $Parameters.Cursor = 'Hand'
    if (-not $Parameters.ContainsKey('Foreground')) {
        $Parameters.Foreground = $ControlForegroundLightColor
    }
    try {
        $MenuItem = [System.Windows.Controls.MenuItem]$Parameters
        $MenuItem.Add_SubmenuOpened({
                param($Sender, $EventArgs)
                if ($EventArgs.Source -ne $Sender) { return }
                $Popup = $Sender.Template.FindName('PART_Popup', $Sender)
                if ($Popup) {
                    $Popup.HorizontalOffset = $SubMenuOverlapOffset
                    if ($Popup.Child -is [System.Windows.Controls.Border]) {
                        $Popup.Child.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString($PopupDarkBackgroundColor)
                        $Popup.Child.BorderBrush = [System.Windows.Media.BrushConverter]::new().ConvertFromString($ControlSecondaryBorderBrush)
                    }
                }
                foreach ($SubItem in $Sender.Items) {
                    if ($SubItem -is [System.Windows.Controls.MenuItem]) {
                        $SubItem.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString($ControlForegroundLightColor)
                    }
                }
            })
        return $MenuItem
    }
    catch {
        Add-ScriptExecutionError -Context 'New-BaseMenuItem' -ErrorRecord $_
    }

    Stop-FunctionMeasurement -FunctionName 'New-BaseMenuItem'
} # END function New-BaseMenuItem

function New-BasePasswordBox {
    param( [hashtable]$Parameters = @{} )
    return (New-BaseControl -TargetType ([System.Windows.Controls.PasswordBox]) -FunctionName 'New-BasePasswordBox' -Parameters $Parameters)
} # END function New-BasePasswordBox

function New-BaseExpander {
    param( [hashtable]$Parameters = @{} )
    return (New-BaseControl -TargetType ([System.Windows.Controls.Expander]) -FunctionName 'New-BaseExpander' -Parameters $Parameters)
} # END function New-BaseExpander

#endregion #2 Base User Interface Control Elements

#endregion #1 Base User Interface Controls

#region #1 Content Controls

#region #2 Content Wrappers

#region #3 Content Wrapper Actions

function Reset-ArrayIndexes {
    param(
        [ref]$ItemInArray
    )
    Start-FunctionMeasurement -FunctionName "Reset-ArrayIndexes"
    $Array = $ItemInArray.Value
    if ($Array.Name -ne $ContentSlotElementName) {
        $Array = Find-ObjectWhere -Object $ItemInArray -FindWhere { $_.Name -eq $ContentSlotElementName } -DigProperties 'Parent' -FindMax 1
    }

    $IndexCounter = 1
    if ($Array -and $Array.Children.Count -gt 0) {
        foreach ($Child in @($Array.Children)) {
            if (-not ($Child.Tag -is [hashtable])) {
                $Child.Tag = @{}
            }
            $Box = if ($Child.Tag.ContainsKey('IndexBox') -and $Child.Tag.IndexBox) {
                $Child.Tag.IndexBox
            }
            else {
                $FoundBox = Find-ObjectWhere -Object ([ref]$Child) -FindWhere { $_.Name -like "*$IndexBoxNameSuffix" } -FindMax 1
                $Child.Tag.IndexBox = $FoundBox
                $FoundBox
            }
            if ($Box) {
                $Box.Text = "$IndexCounter"
                $IndexCounter++
            }
        }
    }
    Stop-FunctionMeasurement -FunctionName "Reset-ArrayIndexes"
} # END function Reset-ArrayIndexes

function Convert-ValueToParameterType {
    param(
        $InputValue,
        [Parameter(Mandatory)][type]$TargetType,
        [switch]$ThrowOnConversionFailure
    )
    Start-FunctionMeasurement -FunctionName 'Convert-ValueToParameterType'

    if ($null -eq $InputValue -or ([string]::IsNullOrWhiteSpace([string]$InputValue) -and ($TargetType.IsValueType -or $null -ne [System.Nullable]::GetUnderlyingType($TargetType)))) {
        if ($ThrowOnConversionFailure -and ($TargetType.IsValueType -or $null -ne [System.Nullable]::GetUnderlyingType($TargetType))) {
            throw [System.ArgumentException]::new("Cannot convert empty input to value type '$($TargetType.Name)'.")
        }
        Stop-FunctionMeasurement -FunctionName 'Convert-ValueToParameterType'
        return $null
    }

    if ($TargetType.IsAssignableFrom($InputValue.GetType())) {
        Stop-FunctionMeasurement -FunctionName 'Convert-ValueToParameterType'
        return $InputValue
    }

    try {
        if ($TargetType.IsEnum) {
            $ConvertedEnumValue = [System.Enum]::Parse($TargetType, [string]$InputValue, $true)
            Stop-FunctionMeasurement -FunctionName 'Convert-ValueToParameterType'
            return $ConvertedEnumValue
        }

        if ($TargetType -eq [bool]) {
            $ConvertedBooleanValue = [System.Convert]::ToBoolean($InputValue)
            Stop-FunctionMeasurement -FunctionName 'Convert-ValueToParameterType'
            return $ConvertedBooleanValue
        }

        if ($TargetType -eq [string]) {
            $ConvertedStringValue = [string]$InputValue
            Stop-FunctionMeasurement -FunctionName 'Convert-ValueToParameterType'
            return $ConvertedStringValue
        }

        if ($TargetType -eq [int]) {
            $ConvertedIntegerValue = [System.Convert]::ToInt32($InputValue)
            Stop-FunctionMeasurement -FunctionName 'Convert-ValueToParameterType'
            return $ConvertedIntegerValue
        }

        if ($TargetType -eq [long]) {
            $ConvertedLongValue = [System.Convert]::ToInt64($InputValue)
            Stop-FunctionMeasurement -FunctionName 'Convert-ValueToParameterType'
            return $ConvertedLongValue
        }

        if ($TargetType -eq [double]) {
            $ConvertedDoubleValue = [System.Convert]::ToDouble($InputValue)
            Stop-FunctionMeasurement -FunctionName 'Convert-ValueToParameterType'
            return $ConvertedDoubleValue
        }

        if ($TargetType -eq [datetime]) {
            $ConvertedDateTimeValue = [datetime]::Parse([string]$InputValue)
            Stop-FunctionMeasurement -FunctionName 'Convert-ValueToParameterType'
            return $ConvertedDateTimeValue
        }

        if ($TargetType.IsArray -and $InputValue -is [string]) {
            $TrimmedInputString = ([string]$InputValue).Trim()
            if ($TrimmedInputString.StartsWith('[') -or $TrimmedInputString.StartsWith('{')) {
                $DeserializedElements = ConvertFrom-Json -InputObject $TrimmedInputString -ErrorAction Stop
                $TargetElementType = $TargetType.GetElementType()
                $ElementCount = if ($DeserializedElements -is [array]) { $DeserializedElements.Count } else { 1 }
                $TypedTargetArray = [System.Array]::CreateInstance($TargetElementType, $ElementCount)
                for ($Index = 0; $Index -lt $ElementCount; $Index++) {
                    $CurrentElement = if ($DeserializedElements -is [array]) { $DeserializedElements[$Index] } else { $DeserializedElements }
                    $ConvertedElement = Convert-ValueToParameterType -InputValue $CurrentElement -TargetType $TargetElementType -ThrowOnConversionFailure:$ThrowOnConversionFailure
                    $TypedTargetArray.SetValue($ConvertedElement, $Index)
                }
                Stop-FunctionMeasurement -FunctionName 'Convert-ValueToParameterType'
                return , $TypedTargetArray
            }
        }

        $ConvertedFallbackValue = [System.Management.Automation.LanguagePrimitives]::ConvertTo($InputValue, $TargetType)
        Stop-FunctionMeasurement -FunctionName 'Convert-ValueToParameterType'
        return $ConvertedFallbackValue
    }
    catch {
        Add-ScriptExecutionError -Context 'Convert-ValueToParameterType' -ErrorRecord $_
        Stop-FunctionMeasurement -FunctionName 'Convert-ValueToParameterType'
        if ($ThrowOnConversionFailure) {
            throw
        }
        return $null
    }
} # END function Convert-ValueToParameterType

function Mark-MissingConstructorParameters {
    param(
        [Parameter(Mandatory)]$TargetWrapper,
        [Parameter(Mandatory)][string[]]$MissingParameterNames
    )
    Start-FunctionMeasurement -FunctionName 'Mark-MissingConstructorParameters'
    Clear-MissingConstructorParameterIndicators -TargetWrapper $TargetWrapper

    $MissingBrush = [System.Windows.Media.BrushConverter]::new().ConvertFromString($ConstructorMissingParameterBorderBrush)
    foreach ($MissingName in $MissingParameterNames) {
        $MatchingWrappers = Find-ObjectWhere -Object ([ref]$TargetWrapper) -FindWhere {
            $_.Name -in @($ContentHeaderBorderName, $ContentBorderName)
        }
        if ($MatchingWrappers) {
            foreach ($WrapperCandidate in @($MatchingWrappers)) {
                $ResolvedWrapper = Resolve-TargetElement $WrapperCandidate
                $TitleElement = Get-WrapperHeaderTitleElement -Wrapper $ResolvedWrapper
                if ($TitleElement) {
                    $CleanTitle = $TitleElement.Text.TrimEnd(' *')
                    if ($CleanTitle -eq $MissingName) {
                        $ResolvedWrapper.BorderBrush = $MissingBrush
                    }
                }
            }
        }
    }
    Stop-FunctionMeasurement -FunctionName 'Mark-MissingConstructorParameters'
} # END function Mark-MissingConstructorParameters

function Clear-MissingConstructorParameterIndicators {
    param([Parameter(Mandatory)]$TargetWrapper)
    Start-FunctionMeasurement -FunctionName 'Clear-MissingConstructorParameterIndicators'
    $DefaultBorder = [System.Windows.Media.BrushConverter]::new().ConvertFromString($DefaultBorderBrushColor)
    $MatchingWrappers = Find-ObjectWhere -Object ([ref]$TargetWrapper) -FindWhere {
        $_.Name -in @($ContentHeaderBorderName, $ContentBorderName)
    }
    if ($MatchingWrappers) {
        foreach ($WrapperCandidate in @($MatchingWrappers)) {
            $ResolvedWrapper = Resolve-TargetElement $WrapperCandidate
            if ($ResolvedWrapper -and $ResolvedWrapper.BorderBrush -ne $DefaultBorder) {
                $ResolvedWrapper.BorderBrush = $DefaultBorder
            }
        }
    }
    Stop-FunctionMeasurement -FunctionName 'Clear-MissingConstructorParameterIndicators'
} # END function Clear-MissingConstructorParameterIndicators

function Build-Object {
    param(
        [Parameter(Mandatory)][ref]$Object,
        [switch]$DoNotCreateIfNoParameters
    )
    Start-FunctionMeasurement -FunctionName 'Build-Object'
    $ExecutionStopwatch = [System.Diagnostics.Stopwatch]::StartNew()

    $ConstructTarget = Resolve-TargetElement $Object.Value
    if (-not $ConstructTarget) {
        Stop-FunctionMeasurement -FunctionName 'Build-Object'
        return $null
    }

    $TargetWrapper = Get-ParentWrapperBorder -Element $ConstructTarget
    if (-not $TargetWrapper) {
        if ($ConstructTarget.Name -in @($ContentHeaderBorderName, $ContentBorderName)) {
            $TargetWrapper = $ConstructTarget
        }
        else {
            $TargetWrapper = $ConstructTarget
        }
    }

    Clear-MissingConstructorParameterIndicators -TargetWrapper $TargetWrapper

    $TargetType = Get-WrapperTargetType -Wrapper $TargetWrapper
    if (-not ($TargetType -is [type])) {
        try {
            $TargetType = [type]$TargetType
        }
        catch {
            Add-ScriptExecutionError -Context 'Build-Object' -ErrorRecord "Cannot resolve type for construction: $TargetType"
            Stop-FunctionMeasurement -FunctionName 'Build-Object'
            return $null
        }
    }

    $ConstructContainer = Find-ObjectWhere -Object ([ref]$TargetWrapper) -FindWhere { $_.Name -eq $ConstructName } -FindMax 1
    if ($ConstructContainer -is [array]) { $ConstructContainer = $ConstructContainer[0] }
    if (-not $ConstructContainer) { $ConstructContainer = $TargetWrapper }

    $FilledParameters = [ordered]@{}
    $AllDiscoveredParameters = [ordered]@{}

    $ChildWrappers = Find-ObjectWhere -Object ([ref]$ConstructContainer) -FindWhere {
        $_.Name -in @($ContentHeaderBorderName, $ContentBorderName)
    } -DepthMax 0

    if ($ChildWrappers) {
        foreach ($ChildWrapperElement in @($ChildWrappers)) {
            $ChildWrapper = Resolve-TargetElement $ChildWrapperElement
            if (-not $ChildWrapper) { continue }

            if (Get-IsElementDisabledSelf $ChildWrapper) { continue }

            $TitleElement = Get-WrapperHeaderTitleElement -Wrapper $ChildWrapper
            $ParameterName = if ($TitleElement) { $TitleElement.Text.TrimEnd(' *') } else { '' }
            if ([string]::IsNullOrWhiteSpace($ParameterName)) { continue }

            $AllDiscoveredParameters[$ParameterName] = $ChildWrapper

            $IsChildConstruct = ($ChildWrapper.Tag -is [hashtable] -and $ChildWrapper.Tag.ContainsKey('IsConstruct') -and $ChildWrapper.Tag.IsConstruct)
            $ParameterValue = $null

            if ($IsChildConstruct) {
                $ParameterValue = Build-Object -Object ([ref]$ChildWrapper) -DoNotCreateIfNoParameters
            }
            else {
                $ContentControl = Find-ObjectWhere -Object ([ref]$ChildWrapper) -FindWhere {
                    $_.Name -in @($ContentElementName, $CustomDateTimePickerName)
                } -DepthMax 0 -FindMax 1
                if ($ContentControl -is [array]) { $ContentControl = $ContentControl[0] }

                if ($ContentControl) {
                    $ResolvedContentControl = Resolve-TargetElement $ContentControl
                    $ParameterValue = Get-ContentValue -Object $ResolvedContentControl
                }
            }

            if ($null -ne $ParameterValue -and -not ([string]::IsNullOrWhiteSpace([string]$ParameterValue))) {
                $FilledParameters[$ParameterName] = $ParameterValue
            }
        }
    }

    if ($DoNotCreateIfNoParameters -and $FilledParameters.Count -eq 0) {
        Stop-FunctionMeasurement -FunctionName 'Build-Object'
        return $null
    }

    $AvailableConstructors = try {
        $TargetType.GetConstructors()
    }
    catch {
        Add-ScriptExecutionError -Context 'Build-Object' -ErrorRecord "Failed to inspect constructors for type $($TargetType.FullName): $_"
        @()
    }

    $ConstructedInstance = $null

    if ($FilledParameters.Count -eq 0) {
        $ParameterlessConstructor = $AvailableConstructors | Where-Object { $_.GetParameters().Count -eq 0 } | Select-Object -First 1
        if ($ParameterlessConstructor) {
            try {
                $ConstructedInstance = $ParameterlessConstructor.Invoke(@())
            }
            catch {
                Add-ScriptExecutionError -Context 'Build-Object' -ErrorRecord "Parameterless construction failed for $($TargetType.FullName): $_"
            }
        }
        else {
            Update-StatusBarStatus -StatusText $StatusMessageNoParameterlessConstructor -ErrorCount 1
            Add-ScriptExecutionError -Context 'Build-Object' -ErrorRecord "[$($TargetType.FullName)] $StatusMessageNoParameterlessConstructor"
            Stop-FunctionMeasurement -FunctionName 'Build-Object'
            return $null
        }
    }
    else {
        $ExactMatches = [System.Collections.Generic.List[object]]::new()
        $CandidatesWithMissing = [System.Collections.Generic.List[object]]::new()

        foreach ($CandidateConstructor in $AvailableConstructors) {
            $Parameters = $CandidateConstructor.GetParameters()
            $ParameterNames = @($Parameters | ForEach-Object { $_.Name })

            $AllFilledMatch = $true
            foreach ($FilledKey in $FilledParameters.Keys) {
                $FoundMatch = $false
                foreach ($ConstructorParameterName in $ParameterNames) {
                    if ($ConstructorParameterName.Equals($FilledKey, [System.StringComparison]::OrdinalIgnoreCase)) {
                        $FoundMatch = $true
                        break
                    }
                }
                if (-not $FoundMatch) {
                    $AllFilledMatch = $false
                    break
                }
            }

            if ($AllFilledMatch) {
                $MissingFromConstructor = [System.Collections.Generic.List[string]]::new()
                foreach ($ConstructorParameter in $Parameters) {
                    $FoundInFilled = $false
                    foreach ($FilledKey in $FilledParameters.Keys) {
                        if ($ConstructorParameter.Name.Equals($FilledKey, [System.StringComparison]::OrdinalIgnoreCase)) {
                            $FoundInFilled = $true
                            break
                        }
                    }
                    if (-not $FoundInFilled) {
                        $MissingFromConstructor.Add($ConstructorParameter.Name)
                    }
                }

                if ($MissingFromConstructor.Count -eq 0) {
                    $ExactMatches.Add([PSCustomObject]@{
                            Constructor = $CandidateConstructor
                            Parameters  = $Parameters
                        })
                }
                else {
                    $CandidatesWithMissing.Add([PSCustomObject]@{
                            Constructor       = $CandidateConstructor
                            Parameters        = $Parameters
                            MissingParameters = @($MissingFromConstructor)
                        })
                }
            }
        }

        if ($ExactMatches.Count -gt 0) {
            $SelectedCandidate = $ExactMatches[0]
            $ArgumentList = [System.Collections.Generic.List[object]]::new()

            foreach ($TargetParameter in $SelectedCandidate.Parameters) {
                $MatchingFilledKey = $null
                foreach ($FilledKey in $FilledParameters.Keys) {
                    if ($TargetParameter.Name.Equals($FilledKey, [System.StringComparison]::OrdinalIgnoreCase)) {
                        $MatchingFilledKey = $FilledKey
                        break
                    }
                }
                $RawValue = $FilledParameters[$MatchingFilledKey]
                $ConvertedValue = Convert-ValueToParameterType -InputValue $RawValue -TargetType $TargetParameter.ParameterType
                $ArgumentList.Add($ConvertedValue)
            }

            try {
                $ConstructedInstance = $SelectedCandidate.Constructor.Invoke($ArgumentList.ToArray())
            }
            catch {
                Add-ScriptExecutionError -Context 'Build-Object' -ErrorRecord "Constructor invocation failed for $($TargetType.FullName): $_"
            }
        }
        elseif ($CandidatesWithMissing.Count -gt 0) {
            $SortedCandidates = $CandidatesWithMissing | Sort-Object { $_.MissingParameters.Count }
            $ClosestCandidate = $SortedCandidates[0]
            $MissingNames = @($ClosestCandidate.MissingParameters)

            Mark-MissingConstructorParameters -TargetWrapper $TargetWrapper -MissingParameterNames $MissingNames
            $MissingText = "$($StatusMessageMissingParametersPrefix)$($MissingNames -join ', ')"
            Update-StatusBarStatus -StatusText $MissingText -ErrorCount 1
            Add-ScriptExecutionError -Context 'Build-Object' -ErrorRecord "[$($TargetType.FullName)] $MissingText"
            Stop-FunctionMeasurement -FunctionName 'Build-Object'
            return $null
        }
        else {
            Update-StatusBarStatus -StatusText $StatusMessageNoMatchingConstructor -ErrorCount 1
            Add-ScriptExecutionError -Context 'Build-Object' -ErrorRecord "[$($TargetType.FullName)] $StatusMessageNoMatchingConstructor"
            Stop-FunctionMeasurement -FunctionName 'Build-Object'
            return $null
        }
    }

    $ExecutionStopwatch.Stop()
    $ElapsedMilliseconds = $ExecutionStopwatch.Elapsed.TotalMilliseconds

    if ($null -ne $ConstructedInstance) {
        $script:ConstructedObject = $ConstructedInstance
        Update-StatusBarStatus -StatusText $StatusMessageConstructSuccess -ErrorCount 0
        Update-StatusBarDuration -DurationMilliseconds $ElapsedMilliseconds

        New-ConstructedObjectViewer -TargetObject $ConstructedInstance
        Set-ConstructedObjectViewerPaneVisibility -IsVisible $true
    }

    Stop-FunctionMeasurement -FunctionName 'Build-Object'
    return $ConstructedInstance
} # END function Build-Object

function Add-ContentToWrapper {
    param( [ref]$Wrapper, [ref]$Content )
    Start-FunctionMeasurement -FunctionName "Add-ContentToWrapper"

    $ContentSlot = Find-ObjectWhere -Object $Wrapper -FindWhere { $_.Name -eq $ContentSlotElementName } -FindMax 1

    try {
        $ContentSlot.AddChild($Content.Value) | Out-Null
    }
    catch {
        Add-ScriptExecutionError -Context 'Add-ContentToWrapper' -ErrorRecord "$($Wrapper.Name) $($Content.Value.Name) $($_)"
    }
    Stop-FunctionMeasurement -FunctionName "Add-ContentToWrapper"
} # END function Add-ContentToWrapper

function Add-CustomMenuChild {
    param( [ref]$Wrapper, [ref]$Child, [int]$Index = 0 )
    Start-FunctionMeasurement -FunctionName "Add-CustomMenuChild"

    $Menu = Get-WrapperMenu -Wrapper $Wrapper

    try {
        $Menu.Items.Insert($Index, $Child.Value) | Out-Null
    }
    catch {
        Add-ScriptExecutionError -Context 'Add-CustomMenuChild' -ErrorRecord $_
    }
    Stop-FunctionMeasurement -FunctionName "Add-CustomMenuChild"
} # END function Add-CustomMenuChild

function Remove-CustomMenuChild {
    param( [ref]$Wrapper, [ref]$Child )
    Start-FunctionMeasurement -FunctionName "Remove-CustomMenuChild"
    $Menu = Get-WrapperMenu -Wrapper $Wrapper
    try {
        $Menu.Items.Remove($Child.Value) | Out-Null
    }
    catch {
        Add-ScriptExecutionError -Context 'Remove-CustomMenuChild' -ErrorRecord $_
    }
    Stop-FunctionMeasurement -FunctionName "Remove-CustomMenuChild"
} # END function Remove-CustomMenuChild

function Add-ChildToItemsButtonMenu {
    param( [ref]$Item, [ref]$Child, [int]$Index = -1 )
    Start-FunctionMeasurement -FunctionName "Add-ChildToItemsButtonMenu"

    $ResolvedItem = Resolve-TargetElement $Item.Value
    if (-not $ResolvedItem) {
        Stop-FunctionMeasurement -FunctionName "Add-ChildToItemsButtonMenu"
        return
    }

    $ButtonMenu = Find-ObjectWhere -Object ([ref]$ResolvedItem) -FindWhere { $_.Name -eq $ButtonMenuName } -FindMax 1

    if ($ButtonMenu) {
        if ($Index -lt 0 -or $Index -gt $ButtonMenu.Items.Count) { $Index = $ButtonMenu.Items.Count }
        try {
            $ButtonMenu.Items.Insert($Index, $Child.Value) | Out-Null
        }
        catch {
            Add-ScriptExecutionError -Context 'Add-ChildToItemsButtonMenu' -ErrorRecord $_
        }
        $ButtonMenu.Visibility = 'Visible'
    }
    else {
        if (-not ($ResolvedItem.Tag -is [hashtable])) { $ResolvedItem.Tag = @{} }
        if (-not ($ResolvedItem.Tag.ContainsKey('ExtraMenuItems')) -or -not ($ResolvedItem.Tag.ExtraMenuItems -is [System.Collections.ArrayList])) {
            $ResolvedItem.Tag.ExtraMenuItems = [System.Collections.ArrayList]@()
        }
        if ($Index -lt 0 -or $Index -gt $ResolvedItem.Tag.ExtraMenuItems.Count) {
            $Index = $ResolvedItem.Tag.ExtraMenuItems.Count
        }
        $ResolvedItem.Tag.ExtraMenuItems.Insert($Index, $Child.Value) | Out-Null
    }
    Stop-FunctionMeasurement -FunctionName "Add-ChildToItemsButtonMenu"
} # END function Add-ChildToItemsButtonMenu

function Add-ChildrenToItemsButtonMenu {
    param(
        [Parameter(Mandatory)][ref]$Item,
        [Parameter(Mandatory)][array]$Children
    )
    Start-FunctionMeasurement -FunctionName "Add-ChildrenToItemsButtonMenu"
    foreach ($Child in $Children) {
        if ($Child) {
            Add-ChildToItemsButtonMenu $Item ([ref]$Child)
        }
    }
    Stop-FunctionMeasurement -FunctionName "Add-ChildrenToItemsButtonMenu"
} # END function Add-ChildrenToItemsButtonMenu

function Remove-ChildToItemsButtonMenu {
    param( [ref]$Item, [ref]$Child )
    Start-FunctionMeasurement -FunctionName "Remove-ChildToItemsButtonMenu"
    if ($Item.Value.Name -eq $ButtonMenuName) { $ButtonMenu = $Item.Value }
    else {
        $ButtonMenu = Find-ObjectWhere -Object $Item -FindWhere { $_.Name -eq $ButtonMenuName } -FindMax 1
    }

    try {
        $ButtonMenu.Items.Remove($Child.Value) | Out-Null
    }
    catch {
        Add-ScriptExecutionError -Context 'Remove-ChildToItemsButtonMenu' -ErrorRecord $_
    }
    Stop-FunctionMeasurement -FunctionName "Remove-ChildToItemsButtonMenu"
} # END function Remove-ChildToItemsButtonMenu

function Get-MenuItemRelativePriority {
    param(
        [Parameter(Mandatory)]$MenuItem,
        [Parameter(Mandatory)][ValidateSet('CustomMenu', 'ButtonMenu')][string]$MenuType
    )
    Start-FunctionMeasurement -FunctionName "Get-MenuItemRelativePriority"
    if ($MenuItem -is [System.Windows.Controls.Separator]) {
        if ($MenuItem.Tag -is [int]) { return $MenuItem.Tag }
        return 15
    }
    $ItemName = $MenuItem.Name

    if ($MenuType -eq 'CustomMenu') {
        if ($ItemName -like "*$QuickSetBadgeNameSuffix") { return 10 }
        if ($ItemName -like "*$SearchButtonNameSuffix") { return 20 }
        if ($ItemName -eq $LockUnlockButtonName) { return 30 }
        if ($ItemName -like "*$DisableEnableButtonNameSuffix") { return 40 }
        if ($ItemName -like "*$ConstructButtonNameSuffix" -or $ItemName -eq $AddArrayItemButtonName) { return 50 }
        if ($ItemName -eq $ButtonMenuName) { return 60 }
        if ($ItemName -eq $MinimizeMaximizeButtonName) { return 70 }
        return 100
    }

    if ($ItemName -like "*$ConstructButtonNameSuffix") { return 10 }
    if ($ItemName -like "*$QuickSetMenuNameSuffix") { return 20 }
    if ($ItemName -like "*$SortMenuNameSuffix") { return 25 }
    if ($ItemName -like "*$SearchButtonNameSuffix") { return 30 }
    if ($ItemName -like "*$CopyButtonNameSuffix") { return 32 }
    if ($ItemName -like "*$CopyAsMenuNameSuffix") { return 34 }
    if ($ItemName -like "*$PasteButtonNameSuffix") { return 36 }
    if ($ItemName -eq $LockUnlockButtonName) { return 40 }
    if ($ItemName -like "*$RandomValuesButtonNameSuffix") { return 50 }
    if ($ItemName -like "*$ClearButtonNameSuffix") { return 60 }
    if ($ItemName -like "*$DisableEnableButtonNameSuffix") { return 70 }
    if ($ItemName -like "*$DeleteButtonNameSuffix") { return 80 }
    Stop-FunctionMeasurement -FunctionName "Get-MenuItemRelativePriority"
    return 100
} # END function Get-MenuItemRelativePriority

function Get-MenuRelativeInsertIndex {
    param(
        [Parameter(Mandatory)]$MenuContainer,
        [Parameter(Mandatory)]$Item,
        [Parameter(Mandatory)][ValidateSet('CustomMenu', 'ButtonMenu')][string]$MenuType
    )
    Start-FunctionMeasurement -FunctionName "Get-MenuRelativeInsertIndex"
    $TargetPriority = Get-MenuItemRelativePriority -MenuItem $Item -MenuType $MenuType
    for ($Index = 0; $Index -lt $MenuContainer.Items.Count; $Index++) {
        $ExistingPriority = Get-MenuItemRelativePriority -MenuItem $MenuContainer.Items[$Index] -MenuType $MenuType
        if ($ExistingPriority -gt $TargetPriority) {
            return $Index
        }
    }
    Stop-FunctionMeasurement -FunctionName "Get-MenuRelativeInsertIndex"
    return $MenuContainer.Items.Count
} # END function Get-MenuRelativeInsertIndex

function Move-MenuItemBetweenMenus {
    param(
        [Parameter(Mandatory)]$Item,
        [Parameter(Mandatory)][ValidateSet('ToCustomMenu', 'ToButtonMenu')][string]$Direction
    )
    Start-FunctionMeasurement -FunctionName "Move-MenuItemBetweenMenus"
    $Parent = $Item.Parent
    if (-not $Parent) { return }

    if ($Direction -eq 'ToCustomMenu') {
        $Menu = Get-WrapperMenu -Wrapper $Parent
        Remove-ChildToItemsButtonMenu ([ref]$Parent) ([ref]$Item)
        $InsertIndex = if ($Menu) { Get-MenuRelativeInsertIndex -MenuContainer $Menu -Item $Item -MenuType 'CustomMenu' } else { 0 }
        Add-CustomMenuChild ([ref]$Parent) ([ref]$Item) $InsertIndex
    }
    else {
        $ButtonMenu = if ($Parent.Name -eq $ButtonMenuName) { $Parent } else {
            Resolve-TargetElement (Find-ObjectWhere -Object ([ref]$Parent) -FindWhere { $_.Name -eq $ButtonMenuName } -FindMax 1)
        }
        Remove-CustomMenuChild ([ref]$Parent) ([ref]$Item)
        $InsertIndex = if ($ButtonMenu) { Get-MenuRelativeInsertIndex -MenuContainer $ButtonMenu -Item $Item -MenuType 'ButtonMenu' } else { -1 }
        Add-ChildToItemsButtonMenu ([ref]$Parent) ([ref]$Item) $InsertIndex
    }
    Stop-FunctionMeasurement -FunctionName "Move-MenuItemBetweenMenus"
} # END function Move-MenuItemBetweenMenus

function Clear-SingleContentElement {
    param(
        [Parameter(Mandatory)]$Element,
        [switch]$UseEmptyString
    )
    Start-FunctionMeasurement -FunctionName "Clear-SingleContentElement"
    $EmptyValue = if ($UseEmptyString) { '' } else { $null }
    Restore-ElementSearchStyle -Element $Element

    switch ($Element.GetType().Name) {
        'TextBox' { $Element.Text = $EmptyValue }
        'ComboBox' {
            $Element.SelectedItem = $null
            if ($UseEmptyString) { $Element.Text = '' }
        }
        'PasswordBox' { $Element.Password = $EmptyValue }
        'RichTextBox' { Set-RichTextBoxText -RichTextBox $Element }
        default {
            Write-Host "What is this? ($($Element.GetType().Name))" -ForegroundColor $ExecutionErrorConsoleColor -BackgroundColor Yellow
        }
    }
    Stop-FunctionMeasurement -FunctionName "Clear-SingleContentElement"
} # END function Clear-SingleContentElement

function Clear-WrapperContent {
    param(
        [ref]$Wrapper
    )
    Start-FunctionMeasurement -FunctionName "Clear-WrapperContent"
    $Elements = Get-WrapperActiveContentElements -Wrapper $Wrapper.Value -IncludeDateTimeBoxes
    foreach ($Element in $Elements) {
        Clear-SingleContentElement -Element $Element
    }
    Stop-FunctionMeasurement -FunctionName "Clear-WrapperContent"
} # END function Clear-WrapperContent

function Get-RandomValuesConfiguration {
    param(
        $Wrapper = $null
    )
    Start-FunctionMeasurement -FunctionName 'Get-RandomValuesConfiguration'
    $TargetWrapper = if ($Wrapper) { Resolve-TargetElement $Wrapper } else { $null }
    if ($TargetWrapper -and $TargetWrapper.Tag -is [hashtable] -and $TargetWrapper.Tag.ContainsKey('RandomValuesConfiguration') -and $TargetWrapper.Tag.RandomValuesConfiguration) {
        Stop-FunctionMeasurement -FunctionName 'Get-RandomValuesConfiguration'
        return $TargetWrapper.Tag.RandomValuesConfiguration
    }

    if ($script:GlobalRandomValuesConfiguration -is [hashtable]) {
        Stop-FunctionMeasurement -FunctionName 'Get-RandomValuesConfiguration'
        return $script:GlobalRandomValuesConfiguration
    }

    if ($RandomValuesConfigurationFilePath -and (Test-Path -LiteralPath $RandomValuesConfigurationFilePath)) {
        try {
            $FileContent = Get-Content -LiteralPath $RandomValuesConfigurationFilePath -Raw -ErrorAction Stop
            $Parsed = ConvertFrom-Json -InputObject $FileContent -ErrorAction Stop
            $Configuration = @{
                GenerationMode             = if ($Parsed.GenerationMode) { [string]$Parsed.GenerationMode } else { 'CharacterSets' }
                RegularExpressionPattern   = if ($Parsed.RegularExpressionPattern) { [string]$Parsed.RegularExpressionPattern } else { '\(\d{3}\) \d{3}-\d{4}' }
                UnboundedRepetitionMaximum = if ($Parsed.UnboundedRepetitionMaximum -gt 0) { [int]$Parsed.UnboundedRepetitionMaximum } else { 5 }
                Length                     = if ($Parsed.Length -gt 0) { [int]$Parsed.Length } else { 10 }
                IncludeUppercase           = if ($null -ne $Parsed.IncludeUppercase) { [bool]$Parsed.IncludeUppercase } else { $true }
                UppercaseCharacters        = if ($null -ne $Parsed.UppercaseCharacters) { [string]$Parsed.UppercaseCharacters } else { 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' }
                IncludeLowercase           = if ($null -ne $Parsed.IncludeLowercase) { [bool]$Parsed.IncludeLowercase } else { $true }
                LowercaseCharacters        = if ($null -ne $Parsed.LowercaseCharacters) { [string]$Parsed.LowercaseCharacters } else { 'abcdefghijklmnopqrstuvwxyz' }
                IncludeNumbers             = if ($null -ne $Parsed.IncludeNumbers) { [bool]$Parsed.IncludeNumbers } else { $true }
                NumberCharacters           = if ($null -ne $Parsed.NumberCharacters) { [string]$Parsed.NumberCharacters } else { '0123456789' }
                IncludeSymbols             = if ($null -ne $Parsed.IncludeSymbols) { [bool]$Parsed.IncludeSymbols } else { $false }
                SymbolCharacters           = if ($null -ne $Parsed.SymbolCharacters) { [string]$Parsed.SymbolCharacters } else { '!@#$%^&*()_+-=[]{}|;:,.<>?' }
            }
            $script:GlobalRandomValuesConfiguration = $Configuration
            Stop-FunctionMeasurement -FunctionName 'Get-RandomValuesConfiguration'
            return $Configuration
        }
        catch {
            Add-ScriptExecutionError -Context 'Get-RandomValuesConfiguration' -ErrorRecord "Error reading configuration file: $_"
        }
    }

    $DefaultConfiguration = @{
        GenerationMode             = 'CharacterSets'
        RegularExpressionPattern   = '\(\d{3}\) \d{3}-\d{4}'
        UnboundedRepetitionMaximum = 5
        Length                     = 10
        IncludeUppercase           = $true
        UppercaseCharacters        = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
        IncludeLowercase           = $true
        LowercaseCharacters        = 'abcdefghijklmnopqrstuvwxyz'
        IncludeNumbers             = $true
        NumberCharacters           = '0123456789'
        IncludeSymbols             = $false
        SymbolCharacters           = '!@#$%^&*()_+-=[]{}|;:,.<>?'
    }
    Stop-FunctionMeasurement -FunctionName 'Get-RandomValuesConfiguration'
    return $DefaultConfiguration
} # END function Get-RandomValuesConfiguration

function Get-RandomStringFromRegularExpression {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Pattern,
        [int]$UnboundedRepetitionMaximum = 5
    )
    Start-FunctionMeasurement -FunctionName 'Get-RandomStringFromRegularExpression'

    $Digits = '0123456789'.ToCharArray()
    $Words = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_'.ToCharArray()
    $Spaces = @([char]32)
    $Printable = (32..126 | ForEach-Object { [char]$_ })

    $Index = 0
    $Length = $Pattern.Length

    $ParseClass = {
        $Negated = $false
        if ($Index -lt $Length -and $Pattern[$Index] -eq '^') {
            $Negated = $true
            $Index++
        }
        $ClassCharacters = New-Object System.Collections.Generic.HashSet[char]
        while ($Index -lt $Length -and $Pattern[$Index] -ne ']') {
            $CurrentCharacter = $Pattern[$Index]
            $Index++
            if ($CurrentCharacter -eq '\' -and $Index -lt $Length) {
                $EscapedCharacter = $Pattern[$Index]
                $Index++
                switch ($EscapedCharacter) {
                    'd' { $Digits | ForEach-Object { [void]$ClassCharacters.Add($_) } }
                    'w' { $Words | ForEach-Object { [void]$ClassCharacters.Add($_) } }
                    's' { $Spaces | ForEach-Object { [void]$ClassCharacters.Add($_) } }
                    default { [void]$ClassCharacters.Add($EscapedCharacter) }
                }
            }
            elseif ($Index + 1 -lt $Length -and $Pattern[$Index] -eq '-' -and $Pattern[$Index + 1] -ne ']') {
                $Index++
                $EndCharacter = $Pattern[$Index]
                $Index++
                $StartAscii = [int][char]$CurrentCharacter
                $EndAscii = [int][char]$EndCharacter
                if ($StartAscii -le $EndAscii) {
                    for ($CharacterCode = $StartAscii; $CharacterCode -le $EndAscii; $CharacterCode++) {
                        [void]$ClassCharacters.Add([char]$CharacterCode)
                    }
                }
                else {
                    [void]$ClassCharacters.Add($CurrentCharacter)
                    [void]$ClassCharacters.Add($EndCharacter)
                }
            }
            else {
                [void]$ClassCharacters.Add($CurrentCharacter)
            }
        }
        if ($Index -lt $Length -and $Pattern[$Index] -eq ']') { $Index++ }

        if ($Negated) {
            $Remaining = New-Object System.Collections.Generic.List[char]
            foreach ($PrintableCharacter in $Printable) {
                if (-not $ClassCharacters.Contains($PrintableCharacter)) { $Remaining.Add($PrintableCharacter) }
            }
            return $Remaining
        }
        return (New-Object System.Collections.Generic.List[char] $ClassCharacters)
    }

    $ParseQuantifier = {
        if ($Index -ge $Length) { return 1 }
        $Next = $Pattern[$Index]
        if ($Next -eq '?') {
            $Index++
            return (Get-Random -Minimum 0 -Maximum 2)
        }
        if ($Next -eq '*') {
            $Index++
            return (Get-Random -Minimum 0 -Maximum ($UnboundedRepetitionMaximum + 1))
        }
        if ($Next -eq '+') {
            $Index++
            return (Get-Random -Minimum 1 -Maximum ($UnboundedRepetitionMaximum + 1))
        }
        if ($Next -eq '{') {
            $EndBracket = $Pattern.IndexOf('}', $Index)
            if ($EndBracket -gt $Index) {
                $Specifier = $Pattern.Substring($Index + 1, $EndBracket - $Index - 1)
                $Index = $EndBracket + 1
                if ($Specifier.Contains(',')) {
                    $Parts = $Specifier.Split(',')
                    $Minimum = [int]$Parts[0]
                    $Maximum = if ($Parts[1].Trim().Length -gt 0) { [int]$Parts[1] } else { $Minimum + $UnboundedRepetitionMaximum }
                    return (Get-Random -Minimum $Minimum -Maximum ($Maximum + 1))
                }
                else {
                    return [int]$Specifier
                }
            }
        }
        return 1
    }

    $ParseSequence = $null
    $ParseSequence = {
        $Result = New-Object System.Text.StringBuilder
        while ($Index -lt $Length) {
            $Character = $Pattern[$Index]
            if ($Character -eq ')' -or $Character -eq '|') { break }
            if ($Character -eq '^' -or $Character -eq '$') { $Index++; continue }

            $Generator = $null
            if ($Character -eq '(') {
                $Index++
                $SubPatternIndex = $Index
                $NestingLevel = 1
                $GroupBranches = New-Object System.Collections.Generic.List[string]
                $CurrentBranchStart = $Index
                while ($Index -lt $Length -and $NestingLevel -gt 0) {
                    if ($Pattern[$Index] -eq '\' -and $Index + 1 -lt $Length) { $Index += 2; continue }
                    if ($Pattern[$Index] -eq '(') { $NestingLevel++ }
                    elseif ($Pattern[$Index] -eq ')') {
                        $NestingLevel--
                        if ($NestingLevel -eq 0) {
                            $GroupBranches.Add($Pattern.Substring($CurrentBranchStart, $Index - $CurrentBranchStart))
                            $Index++
                            break
                        }
                    }
                    elseif ($Pattern[$Index] -eq '|' -and $NestingLevel -eq 1) {
                        $GroupBranches.Add($Pattern.Substring($CurrentBranchStart, $Index - $CurrentBranchStart))
                        $CurrentBranchStart = $Index + 1
                    }
                    $Index++
                }
                $CapturedBranches = $GroupBranches.ToArray()
                $Generator = {
                    $Selected = $CapturedBranches[(Get-Random -Minimum 0 -Maximum $CapturedBranches.Length)]
                    Get-RandomStringFromRegularExpression -Pattern $Selected -UnboundedRepetitionMaximum $UnboundedRepetitionMaximum
                }
            }
            elseif ($Character -eq '[') {
                $Index++
                $ClassPool = . $ParseClass
                $Generator = {
                    if ($ClassPool.Count -gt 0) {
                        $ClassPool[(Get-Random -Minimum 0 -Maximum $ClassPool.Count)]
                    }
                    else { '' }
                }
            }
            elseif ($Character -eq '\') {
                $Index++
                if ($Index -lt $Length) {
                    $Escaped = $Pattern[$Index]
                    $Index++
                    switch ($Escaped) {
                        'd' { $Generator = { $Digits[(Get-Random -Minimum 0 -Maximum $Digits.Length)] } }
                        'w' { $Generator = { $Words[(Get-Random -Minimum 0 -Maximum $Words.Length)] } }
                        's' { $Generator = { ' ' } }
                        default { $LiteralEscaped = [string]$Escaped; $Generator = { $LiteralEscaped } }
                    }
                }
            }
            elseif ($Character -eq '.') {
                $Index++
                $Generator = { $Printable[(Get-Random -Minimum 0 -Maximum $Printable.Length)] }
            }
            else {
                $Index++
                $LiteralCharacter = [string]$Character
                $Generator = { $LiteralCharacter }
            }

            $Count = . $ParseQuantifier
            for ($RepetitionIndex = 0; $RepetitionIndex -lt $Count; $RepetitionIndex++) {
                [void]$Result.Append((& $Generator))
            }
        }
        return $Result.ToString()
    }

    $BranchesTop = New-Object System.Collections.Generic.List[string]
    $TopStart = 0
    $Nesting = 0
    for ($Index = 0; $Index -lt $Length; $Index++) {
        if ($Pattern[$Index] -eq '\' -and $Index + 1 -lt $Length) { $Index++; continue }
        if ($Pattern[$Index] -eq '(') { $Nesting++ }
        elseif ($Pattern[$Index] -eq ')') { $Nesting-- }
        elseif ($Pattern[$Index] -eq '|' -and $Nesting -eq 0) {
            $BranchesTop.Add($Pattern.Substring($TopStart, $Index - $TopStart))
            $TopStart = $Index + 1
        }
    }
    $BranchesTop.Add($Pattern.Substring($TopStart, $Length - $TopStart))

    $SelectedTop = if ($BranchesTop.Count -gt 1) {
        $BranchesTop[(Get-Random -Minimum 0 -Maximum $BranchesTop.Count)]
    }
    else {
        $Pattern
    }

    $Pattern = $SelectedTop
    $Length = $Pattern.Length
    $Index = 0
    $Output = . $ParseSequence

    Stop-FunctionMeasurement -FunctionName 'Get-RandomStringFromRegularExpression'
    return $Output
} # END function Get-RandomStringFromRegularExpression

function Get-RandomCustomString {
    param(
        [hashtable]$Configuration,
        [int]$Length = 0
    )
    Start-FunctionMeasurement -FunctionName 'Get-RandomCustomString'
    if (-not $Configuration) {
        $Configuration = Get-RandomValuesConfiguration
    }

    if ($Configuration.ContainsKey('GenerationMode') -and $Configuration.GenerationMode -eq 'RegularExpression') {
        $Pattern = if ($Configuration.ContainsKey('RegularExpressionPattern') -and -not [string]::IsNullOrWhiteSpace($Configuration.RegularExpressionPattern)) {
            [string]$Configuration.RegularExpressionPattern
        }
        else {
            '\(\d{3}\) \d{3}-\d{4}'
        }
        $MaximumRepetition = if ($Configuration.ContainsKey('UnboundedRepetitionMaximum') -and $Configuration.UnboundedRepetitionMaximum -gt 0) {
            [int]$Configuration.UnboundedRepetitionMaximum
        }
        else {
            5
        }
        $GeneratedRegularExpressionString = Get-RandomStringFromRegularExpression -Pattern $Pattern -UnboundedRepetitionMaximum $MaximumRepetition
        Stop-FunctionMeasurement -FunctionName 'Get-RandomCustomString'
        return $GeneratedRegularExpressionString
    }

    $TargetLength = if ($Length -gt 0) {
        $Length
    }
    elseif ($Configuration.ContainsKey('Length') -and $Configuration.Length -gt 0) {
        [int]$Configuration.Length
    }
    else {
        10
    }

    $UniqueCharacterSet = New-Object System.Collections.Generic.HashSet[char]
    if ($Configuration.IncludeUppercase) {
        $Characters = if ($Configuration.ContainsKey('UppercaseCharacters') -and $null -ne $Configuration.UppercaseCharacters) { [string]$Configuration.UppercaseCharacters } else { 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' }
        $Characters.ToCharArray() | ForEach-Object { [void]$UniqueCharacterSet.Add($_) }
    }
    if ($Configuration.IncludeLowercase) {
        $Characters = if ($Configuration.ContainsKey('LowercaseCharacters') -and $null -ne $Configuration.LowercaseCharacters) { [string]$Configuration.LowercaseCharacters } else { 'abcdefghijklmnopqrstuvwxyz' }
        $Characters.ToCharArray() | ForEach-Object { [void]$UniqueCharacterSet.Add($_) }
    }
    if ($Configuration.IncludeNumbers) {
        $Characters = if ($Configuration.ContainsKey('NumberCharacters') -and $null -ne $Configuration.NumberCharacters) { [string]$Configuration.NumberCharacters } else { '0123456789' }
        $Characters.ToCharArray() | ForEach-Object { [void]$UniqueCharacterSet.Add($_) }
    }
    if ($Configuration.IncludeSymbols) {
        $Characters = if ($Configuration.ContainsKey('SymbolCharacters') -and $null -ne $Configuration.SymbolCharacters) { [string]$Configuration.SymbolCharacters } else { '!@#$%^&*()_+-=[]{}|;:,.<>?' }
        $Characters.ToCharArray() | ForEach-Object { [void]$UniqueCharacterSet.Add($_) }
    }

    if ($UniqueCharacterSet.Count -eq 0) {
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789'.ToCharArray() | ForEach-Object { [void]$UniqueCharacterSet.Add($_) }
    }

    $CharacterPool = New-Object System.Collections.Generic.List[char] $UniqueCharacterSet

    $RandomCharacters = [char[]](1..$TargetLength | ForEach-Object {
            $CharacterPool[(Get-Random -Minimum 0 -Maximum $CharacterPool.Count)]
        })
    $GeneratedString = -join $RandomCharacters

    Stop-FunctionMeasurement -FunctionName 'Get-RandomCustomString'
    return $GeneratedString
} # END function Get-RandomCustomString

function Set-WrapperRandomContent {
    param(
        [ref]$Wrapper
    )
    Start-FunctionMeasurement -FunctionName 'Set-WrapperRandomContent'
    if (Get-IsLocked $Wrapper) {
        Stop-FunctionMeasurement -FunctionName 'Set-WrapperRandomContent'
        return
    }

    $RandomConfiguration = Get-RandomValuesConfiguration -Wrapper $Wrapper.Value
    $Elements = Get-WrapperActiveContentElements -Wrapper $Wrapper.Value

    foreach ($Content in $Elements) {
        Restore-ElementSearchStyle -Element $Content

        switch ($Content.GetType().Name) {
            'TextBox' {
                if ($Content.MaxLength -eq 1) {
                    $Content.Text = Get-RandomCustomString -Configuration $RandomConfiguration -Length 1
                }
                elseif ($Content.Tag -is [hashtable] -and $Content.Tag.ContainsKey('TargetType') -and $Content.Tag.TargetType -and $Content.Tag.TargetType -ne [string]) {
                    $Content.Text = (Get-Random -Minimum 0 -Maximum 100).ToString()
                }
                else {
                    $Content.Text = Get-RandomCustomString -Configuration $RandomConfiguration
                }
            }
            'ComboBox' {
                if ($Content.ItemsSource -and @($Content.ItemsSource).Count -gt 0) {
                    $Content.SelectedItem = Get-Random -InputObject @($Content.ItemsSource)
                }
            }
            'PasswordBox' {
                $Content.Password = Get-RandomCustomString -Configuration $RandomConfiguration
            }
            'RichTextBox' {
                Set-RichTextBoxText -RichTextBox $Content -Text (Get-RandomCustomString -Configuration $RandomConfiguration)
            }
            default {
                Write-Host "What is this? ($($Content.GetType().Name))" -ForegroundColor $ExecutionErrorConsoleColor -BackgroundColor Yellow
            }
        }
    }

    $DateTimePickers = Get-CustomDateTimePickers -Wrapper $Wrapper
    :DateTimePickers foreach ($DateTimePicker in $DateTimePickers) {
        if ((Get-IsLocked ([ref]$DateTimePicker))) { continue DateTimePickers }
        $DateBox = Find-ObjectWhere -Object ([ref]$DateTimePicker) -FindWhere { $_.Name -eq $ContentDateTimeDisplayTextBoxName } -FindMax 1
        if ($DateBox) {
            Restore-ElementSearchStyle -Element $DateBox
            $DateBox.Text = (Get-Date).AddDays((Get-Random -Minimum -30 -Maximum 30)).ToString('yyyy-MM-dd HH:mm:ss')
        }
    }

    Stop-FunctionMeasurement -FunctionName 'Set-WrapperRandomContent'
} # END function Set-WrapperRandomContent

function Set-DisableEnableButtonVisualState {
    param(
        [Parameter(Mandatory)]$Button,
        [Parameter(Mandatory)][bool]$IsDisabled
    )
    Start-FunctionMeasurement -FunctionName 'Set-DisableEnableButtonVisualState'
    $IsAll = $Button.Header -like '* All' -or ($Button.Tag -is [hashtable] -and $Button.Tag.IsAll)
    if ($IsDisabled) {
        if ($Button.Icon -eq $DisableEnableButtonIconEnabled) {
            $Button.Tag = if ($IsAll) { @{ IsAll = $true } } else { $null }
            $Button.Header = if ($IsAll) { $DisableEnableButtonHeaderDisabled + ' All' } else { $DisableEnableButtonHeaderDisabled }
            $Button.Icon = $DisableEnableButtonIconDisabled
            Move-MenuItemBetweenMenus -Item $Button -Direction 'ToCustomMenu'
        }
    }
    else {
        if ($Button.Icon -eq $DisableEnableButtonIconDisabled) {
            $Button.Header = if ($IsAll) { $DisableEnableButtonHeaderEnabled + ' All' } else { $DisableEnableButtonHeaderEnabled }
            $Button.Icon = $DisableEnableButtonIconEnabled
            Move-MenuItemBetweenMenus -Item $Button -Direction 'ToButtonMenu'
            $Button.Tag = $null
        }
    }

    Stop-FunctionMeasurement -FunctionName 'Set-DisableEnableButtonVisualState'
} # END function Set-DisableEnableButtonVisualState

function Confirm-ArrayEnableButton {
    param( [ref]$Item )
    Start-FunctionMeasurement -FunctionName "Confirm-ArrayEnableButton"
    $Target = Resolve-TargetElement $Item
    if ($Target.Name -eq $ContentHeaderBorderName) {
        $ContentHeaderBorder = $Target
    }
    else {
        $ContentHeaderBorder = Get-ParentWrapperBorder -Element $Target -HeaderOnly
    }
    
    if (-not $ContentHeaderBorder) { return }

    $ContentHeaderBorderTitle = Find-Title $ContentHeaderBorder

    # If Wrapper is not an Array, Get GrandWrapper
    $CleanBorderTitle = if ($ContentHeaderBorderTitle) { [System.Text.RegularExpressions.Regex]::Replace($ContentHeaderBorderTitle, '\[.*?\]', '[]') } else { $ContentHeaderBorderTitle }
    if ($CleanBorderTitle -notlike '*`[]') {
        $GrandWrapper = Get-ParentWrapperBorder -Element $ContentHeaderBorder -HeaderOnly
        if ($GrandWrapper) { $ContentHeaderBorder = $GrandWrapper }
    }

    # If the resolved wrapper is known to not be an array, exit immediately
    if ($ContentHeaderBorder.Tag -is [hashtable] -and $ContentHeaderBorder.Tag.ContainsKey('IsArray') -and -not $ContentHeaderBorder.Tag.IsArray) {
        Stop-FunctionMeasurement -FunctionName "Confirm-ArrayEnableButton"
        return
    }

    $ArrayButton = if ($ContentHeaderBorder.Tag -is [hashtable] -and $ContentHeaderBorder.Tag.ContainsKey('DisableEnableButton')) {
        $ContentHeaderBorder.Tag.DisableEnableButton
    }
    else {
        $SearchRoot = Get-WrapperMenu -Wrapper $ContentHeaderBorder
        $FoundArrayButton = if ($SearchRoot) {
            Find-ObjectWhere -Object ([ref]$SearchRoot) -FindWhere { $_.Name -like "*$DisableEnableButtonNameSuffix" } -FindMax 1
        }
        else {
            Find-ObjectWhere -Object ([ref]$ContentHeaderBorder) -FindWhere { $_.Name -like "*$DisableEnableButtonNameSuffix" } -DepthMax 1 -DepthWhere { $_.Name -eq $ContentSlotElementName }
        }
        if ($ContentHeaderBorder.Tag -is [hashtable]) {
            $ContentHeaderBorder.Tag.DisableEnableButton = $FoundArrayButton
        }
        $FoundArrayButton
    }
    if (-not $ArrayButton) {
        Stop-FunctionMeasurement -FunctionName "Confirm-ArrayEnableButton"
        return
    }

    $ContentSlot = Get-WrapperContentSlot -Wrapper $ContentHeaderBorder
    $SlotCounts = if ($ContentSlot) { Get-ArraySlotItemCounts -ContentSlot $ContentSlot } else { $null }
    $DisabledCount = if ($SlotCounts) { $SlotCounts.DisabledCount } else { 0 }

    if (-not $SlotCounts -or ($SlotCounts.TotalCount -eq 0 -and $ContentSlot -and $ContentSlot.Children.Count -gt 0)) {
        $ItemButtons = Find-ObjectWhere -Object ([ref]$ContentHeaderBorder) -FindWhere { $_.Name -like "*$DisableEnableButtonNameSuffix" -and $_ -ne $ArrayButton }
        $DisabledButtons = $ItemButtons | Where-Object { $null -eq $_.Icon }
        $DisabledCount = if ($DisabledButtons) { @($DisabledButtons).Count } else { 0 }
    }

    if ($DisabledCount -gt 0) {
        Set-DisableEnableButtonVisualState -Button $ArrayButton -IsDisabled $true
    }
    else {
        Set-DisableEnableButtonVisualState -Button $ArrayButton -IsDisabled $false
    }
    Stop-FunctionMeasurement -FunctionName "Confirm-ArrayEnableButton"
} # END function Confirm-ArrayEnableButton

function Update-ArrayHeaderDescription {
    param(
        [Parameter(Mandatory)]$Wrapper
    )
    Start-FunctionMeasurement -FunctionName 'Update-ArrayHeaderDescription'
    $Target = Resolve-TargetElement $Wrapper
    if (-not $Target) { return }

    if ($Target.Name -eq $ContentSlotElementName) {
        $Target = Get-ParentWrapperBorder -Element $Target -HeaderOnly
    }
    if (-not $Target -or $Target.Name -ne $ContentHeaderBorderName) { return }

    $TitleDock = Get-WrapperTitleDock -Wrapper $Target
    $DescBlock = if ($TitleDock) {
        Find-ObjectWhere -Object ([ref]$TitleDock) -FindWhere { $_.Name -eq $ContentHeaderDescriptionValueName } -FindMax 1
    }
    else {
        Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -eq $ContentHeaderDescriptionValueName } -FindMax 1
    }
    if ($DescBlock -is [array]) { $DescBlock = $DescBlock[0] }
    if (-not $DescBlock) { return }

    $CurrentText = $DescBlock.Text
    if (-not ($CurrentText -match '\[.*?\]')) { return }

    if (-not ($Target.Tag -is [hashtable])) { $Target.Tag = @{} }
    if (-not $Target.Tag.ContainsKey('BaseDescription') -or [string]::IsNullOrWhiteSpace($Target.Tag.BaseDescription)) {
        $Target.Tag.BaseDescription = [System.Text.RegularExpressions.Regex]::Replace($CurrentText, '\[.*?\]', '')
    }
    $BaseDescription = $Target.Tag.BaseDescription

    $ContentSlot = Get-WrapperContentSlot -Wrapper $Target
    $SlotCounts = if ($ContentSlot) { Get-ArraySlotItemCounts -ContentSlot $ContentSlot } else { $null }
    $TotalCount = if ($SlotCounts) { $SlotCounts.TotalCount } else { 0 }

    if ($TotalCount -eq 0) {
        $DescBlock.Text = "$BaseDescription`[]"
    }
    else {
        $EnabledCount = $SlotCounts.EnabledCount
        $DescBlock.Text = "$BaseDescription`[$EnabledCount/$TotalCount]"
    }
    Stop-FunctionMeasurement -FunctionName 'Update-ArrayHeaderDescription'
} # END function Update-ArrayHeaderDescription

function Update-ArrayButtonsState {
    param(
        [Parameter(Mandatory)]$Wrapper
    )
    Start-FunctionMeasurement -FunctionName 'Update-ArrayButtonsState'
    $Target = Resolve-TargetElement $Wrapper
    if (-not $Target) { return }

    if ($Target.Name -eq $ContentSlotElementName) {
        $Target = Get-ParentWrapperBorder -Element $Target -HeaderOnly
    }
    if (-not $Target) { return }

    $IsArrayWrapper = ($Target.Tag -is [hashtable] -and $Target.Tag.ContainsKey('IsArray') -and $Target.Tag.IsArray)
    if (-not $IsArrayWrapper) {
        $TitleText = Find-Title $Target
        $CleanTitleText = if ($TitleText) { [System.Text.RegularExpressions.Regex]::Replace($TitleText, '\[.*?\]', '[]') } else { $TitleText }
        $IsArrayWrapper = ($CleanTitleText -like '*`[]')
    }
    if (-not $IsArrayWrapper) { return }

    $ContentSlot = Get-WrapperContentSlot -Wrapper $Target

    $ItemCount = if ($ContentSlot -and $ContentSlot.Children) { $ContentSlot.Children.Count } else { 0 }
    $HasItems = ($ItemCount -gt 0)
    $IsLocked = Get-IsElementLockedSelf $Target

    $Menu = Get-WrapperMenu -Wrapper $Target
    if (-not $Menu) { return }

    Set-MenuButtonsEnabledState -Menu $Menu -Suffixes @($SearchButtonNameSuffix, $QuickSetSaveButtonNameSuffix, $CopyButtonNameSuffix, $CopyAsMenuNameSuffix, $ConstructButtonNameSuffix) -IsEnabled $HasItems

    $LockableBatchSuffixes = @(
        $ClearButtonNameSuffix
        $DisableEnableButtonNameSuffix
        $DeleteButtonNameSuffix
    )
    Set-MenuButtonsEnabledState -Menu $Menu -Suffixes $LockableBatchSuffixes -IsEnabled ($HasItems -and (-not $IsLocked))
    Set-MenuButtonsEnabledState -Menu $Menu -Suffixes @($RandomValuesButtonNameSuffix, $AddArrayItemButtonName) -IsEnabled (-not $IsLocked)
    Set-MenuButtonsEnabledState -Menu $Menu -Suffixes @($SortMenuNameSuffix) -IsEnabled (($ItemCount -gt 1) -and (-not $IsLocked))
    Update-WrapperPasteButtonState -Wrapper $Target

    if (-not $HasItems) {
        $SearchBar = Resolve-TargetElement (Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -like "*$SearchBarNameSuffix" } -DepthMax 1 -DepthWhere { $_.Name -eq $ContentSlotElementName } -FindMax 1)
        if ($SearchBar -and $SearchBar.Visibility -eq 'Visible') {
            Close-SearchBar -ChildElement $SearchBar
        }
    }

    Update-ArrayHeaderDescription -Wrapper $Target

    Stop-FunctionMeasurement -FunctionName 'Update-ArrayButtonsState'
} # END function Update-ArrayButtonsState

function Synchronize-ArraySlotState {
    param(
        [Parameter(Mandatory)]$ContentSlot,
        $ContainerWrapper = $null
    )
    Start-FunctionMeasurement -FunctionName "Synchronize-ArraySlotState"
    $TargetSlot = Resolve-TargetElement $ContentSlot
    if (-not $TargetSlot) { return }
    Reset-ArrayIndexes ([ref]$TargetSlot)
    $SyncTarget = if ($ContainerWrapper) { $ContainerWrapper } else { $TargetSlot }
    Confirm-ArrayEnableButton -Item ([ref]$SyncTarget)
    Update-ArrayButtonsState -Wrapper $SyncTarget
    Stop-FunctionMeasurement -FunctionName "Synchronize-ArraySlotState"
} # END function Synchronize-ArraySlotState

function Remove-ArraySlotItem {
    param(
        [Parameter(Mandatory)]$TargetItem,
        $ArrayContainer = $null,
        [switch]$SyncSlotState,
        $ContainerWrapper = $null
    )
    Start-FunctionMeasurement -FunctionName "Remove-ArraySlotItem"
    $Item = Resolve-TargetElement $TargetItem
    if (-not $Item) {
        Stop-FunctionMeasurement -FunctionName "Remove-ArraySlotItem"
        return $false
    }

    if ((Get-IsLocked $Item)) {
        Stop-FunctionMeasurement -FunctionName "Remove-ArraySlotItem"
        return $false
    }

    Detach-UniversalSharedMenu -TargetWrapper $Item

    $ParentSlot = if ($ArrayContainer) {
        Resolve-TargetElement $ArrayContainer
    }
    else {
        $Item.Parent
    }

    if ($ParentSlot -and $ParentSlot.Children) {
        $ParentSlot.Children.Remove($Item)
        if ($SyncSlotState) {
            Synchronize-ArraySlotState -ContentSlot $ParentSlot -ContainerWrapper $ContainerWrapper
        }
    }

    Stop-FunctionMeasurement -FunctionName "Remove-ArraySlotItem"
    return $true
} # END function Remove-ArraySlotItem

function Clear-ContentSlotArrayItems {
    param(
        [Parameter(Mandatory = $true)]
        $ContentSlot,
        $ContainerWrapper = $null
    )
    Start-FunctionMeasurement -FunctionName "Clear-ContentSlotArrayItems"
    $TargetSlot = Resolve-TargetElement $ContentSlot
    if (-not $TargetSlot) { return }

    foreach ($Child in @($TargetSlot.Children)) {
        [void](Remove-ArraySlotItem -TargetItem $Child -ArrayContainer $TargetSlot)
    }
    Synchronize-ArraySlotState -ContentSlot $TargetSlot -ContainerWrapper $ContainerWrapper
    Stop-FunctionMeasurement -FunctionName "Clear-ContentSlotArrayItems"
} # END function Clear-ContentSlotArrayItems

#endregion #3 Content Wrapper Actions

#region #3 Content Wrapper Elements

function New-CustomMenu {
    Start-FunctionMeasurement -FunctionName 'New-CustomMenu'
    $Menu = New-BaseMenu @{
        Name                = $MenuName
        Background          = 'Transparent'
        VerticalAlignment   = 'Center'
        HorizontalAlignment = 'Right'
        Cursor              = 'Hand'
    }

    $MenuItem = New-BaseMenuItem @{
        Name       = $ButtonMenuName
        Header     = '⋮'
        ToolTip    = $ButtonMenuToolTip
        Visibility = 'Collapsed'
    }
    $MenuItem.Add_SubmenuOpened({
            param($Sender, $EventArgs)
            if ($EventArgs.Source -ne $Sender) { return }
            $ParentWrapper = Get-ParentWrapperBorder -Element $Sender
            if ($ParentWrapper) {
                Ensure-WrapperActionButtons -Element $Sender
                Update-WrapperPasteButtonState -Wrapper $ParentWrapper
            }
        })
    
    Add-BaseMenuChild ([ref]$Menu) ([ref]$MenuItem)

    $Menu

    Stop-FunctionMeasurement -FunctionName 'New-CustomMenu'
} # END function New-CustomMenu

function New-MenuTriggerButton {
    param(
        [Parameter(Mandatory = $true)][string]$ActionFrom
    )
    Start-FunctionMeasurement -FunctionName 'New-MenuTriggerButton'
    $TriggerButton = New-BaseButton @{
        Name                       = "$ActionFrom_$UniversalMenuTriggerButtonName"
        Content                    = $ButtonMenuHeader
        ToolTip                    = $ButtonMenuToolTip
        Background                 = $TransparentColorBrush
        BorderBrush                = $TransparentColorBrush
        BorderThickness            = 0
        Cursor                     = 'Hand'
        VerticalAlignment          = 'Center'
        HorizontalAlignment        = 'Right'
        VerticalContentAlignment   = 'Center'
        HorizontalContentAlignment = 'Center'
        Width                      = $SmallButtonDimension
        Height                     = $IndicatorButtonDimension
        Padding                    = 0
        Margin                     = 0
        FontSize                   = 12
        Foreground                 = $DefaultForegroundTextColor
        Focusable                  = $true
    }
    Add-HoverVisualState -Element $TriggerButton `
        -HoverBackground ([System.Windows.Media.SolidColorBrush]::new([System.Windows.Media.Color]::FromArgb(0x3D, 0x7E, 0xBA, 0xED))) `
        -NormalBackground ([System.Windows.Media.Brushes]::Transparent)

    $TriggerButton.Add_Click({
            param($Sender, $EventArgs)
            Invoke-UniversalMenuTriggerClick -TriggerButton $Sender
        })
    $ReturnValue = $TriggerButton
    Stop-FunctionMeasurement -FunctionName 'New-MenuTriggerButton'
    return $ReturnValue
} # END function New-MenuTriggerButton

function Get-UniversalSharedMenu {
    Start-FunctionMeasurement -FunctionName 'Get-UniversalSharedMenu'
    if ($script:UniversalSharedMenu) {
        Stop-FunctionMeasurement -FunctionName 'Get-UniversalSharedMenu'
        return $script:UniversalSharedMenu
    }

    $Menu = New-BaseMenu @{
        Name                = $MenuName
        Background          = 'Transparent'
        VerticalAlignment   = 'Center'
        HorizontalAlignment = 'Right'
        Cursor              = 'Hand'
        Width               = 20
        Height              = 18
        Padding             = 0
        Margin              = 0
        BorderThickness     = 0
    }

    $MenuItem = New-BaseMenuItem @{
        Name                       = $ButtonMenuName
        Header                     = $ButtonMenuHeader
        ToolTip                    = $ButtonMenuToolTip
        Visibility                 = 'Visible'
        VerticalAlignment          = 'Center'
        HorizontalAlignment        = 'Center'
        VerticalContentAlignment   = 'Center'
        HorizontalContentAlignment = 'Center'
        Width                      = 20
        Height                     = 18
        Padding                    = '7,0,7,0'
        Margin                     = 0
        FontSize                   = 12
    }

    $ActionFrom = 'Universal'
    $Buttons = Get-StandardActionButtons `
        -ActionFrom $ActionFrom `
        -IsBatch `
        -IsConstruct `
        -IncludeSearch `
        -IncludeArrayItemActions

    $ButtonsByName = @{}
    foreach ($Button in $Buttons) {
        if ($Button) {
            [void]$MenuItem.Items.Add($Button)
            if ($Button.Name) {
                $ButtonsByName[$Button.Name] = $Button
            }
        }
    }

    $MenuItem.Add_SubmenuOpened({
            param($Sender, $EventArgs)
            if ($EventArgs.Source -ne $Sender) { return }
            if ($script:UniversalSharedMenu -and $script:UniversalSharedMenu.Tag -is [hashtable] -and $script:UniversalSharedMenu.Tag.ActiveWrapper) {
                $ActiveWrapper = $script:UniversalSharedMenu.Tag.ActiveWrapper
                Update-WrapperPasteButtonState -Wrapper $ActiveWrapper
            }
        })

    Add-BaseMenuChild ([ref]$Menu) ([ref]$MenuItem)
    $Menu.Tag = @{
        ActiveWrapper       = $null
        ActiveTriggerButton = $null
        ButtonsByName       = $ButtonsByName
    }

    $script:UniversalSharedMenu = $Menu
    Stop-FunctionMeasurement -FunctionName 'Get-UniversalSharedMenu'
    return $script:UniversalSharedMenu
} # END function Get-UniversalSharedMenu

function Update-UniversalMenuActionsVisibility {
    param(
        [Parameter(Mandatory = $true)]$TargetWrapper
    )
    Start-FunctionMeasurement -FunctionName 'Update-UniversalMenuActionsVisibility'
    $SharedMenu = Get-UniversalSharedMenu
    $ButtonMenuItem = Find-ObjectWhere -Object ([ref]$SharedMenu) -FindWhere { $_.Name -eq $ButtonMenuName } -FindMax 1
    if (-not $ButtonMenuItem) {
        Stop-FunctionMeasurement -FunctionName 'Update-UniversalMenuActionsVisibility'
        return
    }

    $ResolvedWrapper = Resolve-TargetElement $TargetWrapper
    $IsHeader = ($ResolvedWrapper.Name -eq $ContentHeaderBorderName)
    $IsArrayItem = ($ResolvedWrapper.Tag -is [hashtable] -and $ResolvedWrapper.Tag.ContainsKey('ArrayItem') -and $ResolvedWrapper.Tag.ArrayItem)
    $IsBatch = ($IsHeader -and $ResolvedWrapper.Tag -is [hashtable] -and $ResolvedWrapper.Tag.ContainsKey('TargetType') -and $ResolvedWrapper.Tag.TargetType)

    $QuickSetItem = Find-ObjectWhere -Object ([ref]$ButtonMenuItem) -FindWhere { $_.Name -like "*QuickSet*" } -FindMax 1
    if ($QuickSetItem) {
        Update-QuickSetSubMenu -QuickSetMenuItem $QuickSetItem -Wrapper $ResolvedWrapper
    }

    $PreviousExtraItems = @($ButtonMenuItem.Items | Where-Object { $_ -and ($_.Tag -is [hashtable] -and $_.Tag.ContainsKey('IsDynamicExtraItem')) })
    foreach ($OldExtra in $PreviousExtraItems) {
        [void]$ButtonMenuItem.Items.Remove($OldExtra)
    }

    if ($ResolvedWrapper.Tag -is [hashtable] -and $ResolvedWrapper.Tag.ContainsKey('ExtraMenuItems') -and $ResolvedWrapper.Tag.ExtraMenuItems) {
        $InsertIndex = 0
        foreach ($ExtraItem in $ResolvedWrapper.Tag.ExtraMenuItems) {
            if ($ExtraItem) {
                if (-not ($ExtraItem.Tag -is [hashtable])) { $ExtraItem.Tag = @{} }
                $ExtraItem.Tag.IsDynamicExtraItem = $true
                $ExtraItem.Visibility = 'Visible'
                $ButtonMenuItem.Items.Insert($InsertIndex, $ExtraItem) | Out-Null
                $InsertIndex++
            }
        }
    }

    $ContentSlot = Get-WrapperContentSlot -Wrapper $ResolvedWrapper
    $ItemCount = if ($ContentSlot -and $ContentSlot.Children) { $ContentSlot.Children.Count } else { 0 }
    $HasItems = ($ItemCount -gt 0)
    $IsLocked = Get-IsElementLockedSelf $ResolvedWrapper

    foreach ($Item in $ButtonMenuItem.Items) {
        if (-not $Item) { continue }
        $Name = $Item.Name

        if ($Name -like "*$DeleteButtonNameSuffix*") {
            $Item.Visibility = if ($IsArrayItem -or $IsBatch) { 'Visible' } else { 'Collapsed' }
            if ($IsBatch) {
                $Item.Header = "$DeleteButtonHeader All"
                $Item.ToolTip = $DeleteButtonAllToolTip
                $Item.IsEnabled = ($HasItems -and (-not $IsLocked))
            }
            else {
                $Item.Header = $DeleteButtonHeader
                $Item.ToolTip = $DeleteButtonToolTip
                $Item.IsEnabled = (-not $IsLocked)
            }
        }
        elseif ($Name -like "*$DisableEnableButtonNameSuffix*") {
            $Item.Visibility = if ($IsArrayItem -or $IsBatch) { 'Visible' } else { 'Collapsed' }
            $IsDisabled = ($ResolvedWrapper.Tag -is [hashtable] -and $ResolvedWrapper.Tag.ContainsKey('IsDisabled') -and $ResolvedWrapper.Tag.IsDisabled)
            if ($IsBatch) {
                $TotalCount = if ($ContentSlot -and $ContentSlot.Children) { $ContentSlot.Children.Count } else { 0 }
                $LockedCount = 0
                $DisabledChildCount = 0
                if ($ContentSlot -and $ContentSlot.Children.Count -gt 0) {
                    foreach ($Child in @($ContentSlot.Children)) {
                        if (Get-IsLocked $Child) { $LockedCount++ }
                        elseif ($Child.Tag -is [hashtable] -and $Child.Tag.ContainsKey('IsDisabled') -and $Child.Tag.IsDisabled) { $DisabledChildCount++ }
                    }
                }
                $ActiveCount = [Math]::Max(0, ($TotalCount - $LockedCount))
                $AllDisabled = ($ActiveCount -gt 0 -and $DisabledChildCount -ge $ActiveCount)
                $BatchDisabled = ($AllDisabled -or $IsDisabled)
                $Item.Header = if ($BatchDisabled) { 'Enable All' } else { 'Disable All' }
                $Item.Icon = '❌'
                $Item.IsEnabled = ($HasItems -and (-not $IsLocked))
                $BaseTip = if ($BatchDisabled) { $DisableEnableButtonAllToolTipDisabled } else { $DisableEnableButtonAllToolTipEnabled }
                $EnabledChildCount = [Math]::Max(0, ($ActiveCount - $DisabledChildCount))
                $Item.ToolTip = "$BaseTip`nItems: $TotalCount total ($EnabledChildCount enabled, $DisabledChildCount disabled, $LockedCount locked)"
            }
            else {
                $Item.Header = if ($IsDisabled) { 'Enable' } else { 'Disable' }
                $Item.Icon = '❌'
                $Item.ToolTip = if ($IsDisabled) { $DisableEnableButtonToolTipDisabled } else { $DisableEnableButtonToolTipEnabled }
                $Item.IsEnabled = (-not $IsLocked)
            }
        }
        elseif ($Name -like "*$SearchButtonNameSuffix*") {
            $Item.Visibility = if ($IsHeader) { 'Visible' } else { 'Collapsed' }
            $Item.IsEnabled = if ($IsBatch) { $HasItems } else { $true }
        }
        elseif ($Name -like "*$CopyButtonNameSuffix*" -or $Name -like "*$CopyAsMenuNameSuffix*") {
            if ($IsBatch) {
                $Item.IsEnabled = $HasItems
            }
        }
        elseif ($Name -like "*$ConstructButtonNameSuffix*") {
            if ($IsBatch) {
                $Item.IsEnabled = $HasItems
            }
        }
        elseif ($Name -like "*$SortMenuNameSuffix*") {
            $Item.Visibility = if ($IsBatch) { 'Visible' } else { 'Collapsed' }
            $Item.IsEnabled = (($ItemCount -gt 1) -and (-not $IsLocked))
        }
        elseif ($Name -like "*$RandomValuesButtonNameSuffix*") {
            $Item.Visibility = 'Visible'
            $TargetHeaderText = if ($IsBatch) { "$($RandomValuesButtonHeader + 's')" } else { $RandomValuesButtonHeader }
            $TargetToolTip = if ($IsBatch) { $RandomValuesButtonAllToolTip } else { $RandomValuesButtonToolTip }

            $Item.Header = $TargetHeaderText
            $Item.ToolTip = $TargetToolTip
            $Item.IsEnabled = (-not $IsLocked)
        }
        elseif ($Name -like "*$ClearButtonNameSuffix*") {
            $Item.Visibility = 'Visible'
            if ($IsBatch) {
                $Item.Header = "$($ClearButtonHeader + 's')"
                $Item.ToolTip = $ClearButtonAllToolTip
                $Item.IsEnabled = ($HasItems -and (-not $IsLocked))
            }
            else {
                $Item.Header = $ClearButtonHeader
                $Item.ToolTip = $ClearButtonToolTip
                $Item.IsEnabled = (-not $IsLocked)
            }
        }
        elseif ($Name -like "*$LockUnlockButtonName*") {
            $Item.Visibility = 'Visible'
            $IsLocked = ($ResolvedWrapper.Tag -is [hashtable] -and $ResolvedWrapper.Tag.ContainsKey('IsLocked') -and $ResolvedWrapper.Tag.IsLocked)
            $Item.Header = if ($IsLocked) { 'Unlock' } else { 'Lock' }
            $Item.Icon = if ($IsLocked) { '🔓' } else { '🔒' }
            $Item.ToolTip = if ($IsLocked) { $LockUnlockButtonItemToolTipLocked } else { $LockUnlockButtonItemToolTipUnlocked }
        }
    }

    Update-WrapperPasteButtonState -Wrapper $ResolvedWrapper

    Stop-FunctionMeasurement -FunctionName 'Update-UniversalMenuActionsVisibility'
} # END function Update-UniversalMenuActionsVisibility

function Invoke-UniversalMenuTriggerClick {
    param(
        [Parameter(Mandatory = $true)]$TriggerButton
    )
    Start-FunctionMeasurement -FunctionName 'Invoke-UniversalMenuTriggerClick'
    $TargetButton = Resolve-TargetElement $TriggerButton
    if (-not $TargetButton) {
        Stop-FunctionMeasurement -FunctionName 'Invoke-UniversalMenuTriggerClick'
        return
    }

    $TargetWrapper = Get-ParentWrapperBorder -Element $TargetButton
    if (-not $TargetWrapper) {
        Stop-FunctionMeasurement -FunctionName 'Invoke-UniversalMenuTriggerClick'
        return
    }

    $SharedMenu = Get-UniversalSharedMenu

    if ($SharedMenu.Tag -is [hashtable] -and $SharedMenu.Tag.ActiveWrapper -eq $TargetWrapper) {
        $ButtonMenuItem = Find-ObjectWhere -Object ([ref]$SharedMenu) -FindWhere { $_.Name -eq $ButtonMenuName } -FindMax 1
        if ($ButtonMenuItem) {
            $ButtonMenuItem.IsSubmenuOpen = -not $ButtonMenuItem.IsSubmenuOpen
        }
        Stop-FunctionMeasurement -FunctionName 'Invoke-UniversalMenuTriggerClick'
        return
    }

    if ($SharedMenu.Parent) {
        $PreviousParent = $SharedMenu.Parent
        $PreviousParent.Children.Remove($SharedMenu)
        if ($SharedMenu.Tag -is [hashtable] -and $SharedMenu.Tag.ActiveTriggerButton) {
            $SharedMenu.Tag.ActiveTriggerButton.Visibility = 'Visible'
        }
    }

    $TargetDock = if ($TargetWrapper.Name -eq $ContentHeaderBorderName) {
        Find-ObjectWhere -Object ([ref]$TargetWrapper) -FindWhere { $_.Name -eq $ContentHeaderTitleBorderDockName } -FindMax 1
    }
    else {
        Find-ObjectWhere -Object ([ref]$TargetWrapper) -FindWhere { $_.Name -eq $ContentBorderDockName } -FindMax 1
    }

    if ($TargetDock) {
        $ButtonIndex = $TargetDock.Children.IndexOf($TargetButton)
        if ($ButtonIndex -ge 0) {
            $TargetDock.Children.Insert($ButtonIndex, $SharedMenu)
        }
        else {
            $TargetDock.Children.Insert(0, $SharedMenu)
        }
        [System.Windows.Controls.DockPanel]::SetDock($SharedMenu, 'Right')
    }

    $TargetButton.Visibility = 'Collapsed'

    $SharedMenu.Tag.ActiveWrapper = $TargetWrapper
    $SharedMenu.Tag.ActiveTriggerButton = $TargetButton
    $SharedMenu.DataContext = $TargetWrapper

    Update-UniversalMenuActionsVisibility -TargetWrapper $TargetWrapper

    $ButtonMenuItem = Find-ObjectWhere -Object ([ref]$SharedMenu) -FindWhere { $_.Name -eq $ButtonMenuName } -FindMax 1
    if ($ButtonMenuItem) {
        $ButtonMenuItem.IsSubmenuOpen = $true
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-UniversalMenuTriggerClick'
} # END function Invoke-UniversalMenuTriggerClick

function Detach-UniversalSharedMenu {
    param(
        $TargetWrapper = $null
    )
    Start-FunctionMeasurement -FunctionName 'Detach-UniversalSharedMenu'
    if (-not $script:UniversalSharedMenu) {
        Stop-FunctionMeasurement -FunctionName 'Detach-UniversalSharedMenu'
        return
    }

    if ($TargetWrapper -and $script:UniversalSharedMenu.Tag -is [hashtable]) {
        if ($script:UniversalSharedMenu.Tag.ActiveWrapper -ne $TargetWrapper) {
            Stop-FunctionMeasurement -FunctionName 'Detach-UniversalSharedMenu'
            return
        }
    }

    if ($script:UniversalSharedMenu.Parent) {
        $Parent = $script:UniversalSharedMenu.Parent
        $Parent.Children.Remove($script:UniversalSharedMenu)
    }

    if ($script:UniversalSharedMenu.Tag -is [hashtable]) {
        if ($script:UniversalSharedMenu.Tag.ActiveTriggerButton) {
            $script:UniversalSharedMenu.Tag.ActiveTriggerButton.Visibility = 'Visible'
        }
        $script:UniversalSharedMenu.Tag.ActiveWrapper = $null
        $script:UniversalSharedMenu.Tag.ActiveTriggerButton = $null
    }

    Stop-FunctionMeasurement -FunctionName 'Detach-UniversalSharedMenu'
} # END function Detach-UniversalSharedMenu

function New-ContentHeader {
    param(
        [ValidateSet('Header', 'MiniHeader')]
        [string]$TitleType,
        [string]$Title,
        [string]$Description,
        [Type]$Type,
        [bool]$ArrayItemHeader = $false,
        [int]$Depth = 0
    )
    Start-FunctionMeasurement -FunctionName 'New-ContentHeader'

    if (-not $WrapperType) { $WrapperType = $TitleType }

    $ContentHeaderBorder = New-BaseBorder @{
        Name            = $ContentHeaderBorderName
        Margin          = 2
        BorderThickness = 2
        BorderBrush     = $DefaultBorderBrushColor
        Background      = $ColorSequence[$Depth % $ColorSequence.Count]
    }
    $ContentHeaderBorder.Tag = New-WrapperTag -Type $Type -ArrayItem $ArrayItemHeader -OriginalTitle $(if ($ArrayItemHeader) { $Title } else { $null })

    $ContentHeaderBorderStack = New-BaseStackPanel @{
        Name        = $ContentHeaderBorderStackName
        Orientation = 'Vertical'
    }
    $ContentHeaderBorder.AddChild($ContentHeaderBorderStack)

    #region Header

    $ContentHeaderTitleBorder = New-BaseBorder @{
        Name            = $ContentHeaderTitleBorderName
        Margin          = 1
        BorderThickness = '0,0,0,2'
        BorderBrush     = $DefaultBorderBrushColor
    }
    # Double-click title bar toggles minimize/maximize
    $ContentHeaderTitleBorder.Add_MouseLeftButtonDown({
            param($Sender, $EventArgs)
            if ($EventArgs.ClickCount -eq 2) {
                $ParentBorder = Get-ParentWrapperBorder -Element $Sender -HeaderOnly
                if ($ParentBorder) {
                    $MinimizeMaximizeButton = Get-WrapperOwnActionButton -Element $ParentBorder -Name $MinimizeMaximizeButtonName
                    if ($MinimizeMaximizeButton) {
                        Invoke-MinimizeMaximizeButtonClick $MinimizeMaximizeButton $EventArgs
                        $EventArgs.Handled = $true
                    }
                }
            }
        })
    Add-BaseStackPanelChild ([ref]$ContentHeaderBorderStack) ([ref]$ContentHeaderTitleBorder)

    $ContentHeaderTitleBorderDock = New-BaseDockPanel @{
        Name       = $ContentHeaderTitleBorderDockName
        Background = $ColorSequence[$Depth % $ColorSequence.Count]
    }
    Add-BaseStackPanelChild ([ref]$ContentHeaderTitleBorder) ([ref]$ContentHeaderTitleBorderDock)

    $ContentHeaderTitleBorderDockStack = New-BaseStackPanel @{
        Name                = $ContentHeaderTitleBorderDockStackName
        HorizontalAlignment = 'Left'
        VerticalAlignment   = 'Center'
        Orientation         = 'Horizontal'
    }
    Add-BaseStackPanelChild ([ref]$ContentHeaderTitleBorderDock) ([ref]$ContentHeaderTitleBorderDockStack)

    $HeaderTitleValues = @{
        Margin              = 2
        Text                = $Title
        Name                = $ContentHeaderTitleValueName
        FontSize            = $FontSizes.$WrapperType
        Foreground          = $HeaderTitleMaximizedForeground
        HorizontalAlignment = 'Center'
        VerticalAlignment   = 'Center'
        FontWeight          = 'Bold'
    }

    if (-not $ArrayItemHeader) {
        $HeaderTitle = New-BaseTextBlock $HeaderTitleValues
    }
    else {
        $HeaderTitle = New-BaseTextBox $HeaderTitleValues
        $HeaderTitle.MinWidth = 50
        $HeaderTitle.Background = $TransparentColorBrush
        $HeaderTitle.BorderBrush = $TransparentColorBrush
    }
    Add-BaseStackPanelChild ([ref]$ContentHeaderTitleBorderDockStack) ([ref]$HeaderTitle)

    $HeaderDescription = New-BaseTextBlock @{
        Margin              = 2
        Text                = $Description
        Name                = $ContentHeaderDescriptionValueName
        FontSize            = $FontSizes.Description
        Foreground          = $HeaderDescriptionMaximizedForeground
        HorizontalAlignment = 'Center'
        VerticalAlignment   = 'Center'
    }
    Add-BaseStackPanelChild ([ref]$ContentHeaderTitleBorderDockStack) ([ref]$HeaderDescription)

    #endregion Header

    #region Buttons

    $ContentHeaderButtonMenu = New-BaseMenu @{
        Name                = $MenuName
        Background          = 'Transparent'
        VerticalAlignment   = 'Center'
        HorizontalAlignment = 'Right'
        Cursor              = 'Hand'
    }

    $MinimizeMaximizeButton = New-MinimizeMaximizeButton
    Add-BaseMenuChild ([ref]$ContentHeaderButtonMenu) ([ref]$MinimizeMaximizeButton) 0
    $TriggerButton = New-MenuTriggerButton -ActionFrom $ContentHeaderBorderName
    Add-BaseDockPanelChild ([ref]$ContentHeaderTitleBorderDock) ([ref]$TriggerButton) 'Right'
    Add-BaseDockPanelChild ([ref]$ContentHeaderTitleBorderDock) ([ref]$ContentHeaderButtonMenu) 'Right'

    #endregion Buttons

    # Search Bar (Deferred/Lazy initialization via Get-OrCreateSearchBar)
    $ContentHeaderBorder.Tag.SearchBar = $null
    $ContentHeaderBorder.Tag.Menu = $ContentHeaderButtonMenu
    $ContentHeaderBorder.Tag.Depth = $Depth

    # Content Slot
    $ContentSlot = New-BaseStackPanel @{
        Name       = $ContentSlotElementName
        Background = $ColorSequence[ ($Depth + 1) % $ColorSequence.Count ]
    }
    $ContentHeaderBorderStack.AddChild($ContentSlot)
    $ContentHeaderBorder.Tag.ContentSlot = $ContentSlot

    # MiniHeader Setting Differences
    if ($WrapperType -eq 'MiniHeader') {
        $ContentHeaderBorder.Margin = 1.5
        $ContentHeaderBorder.BorderThickness = 1.5
        $ContentHeaderTitleBorder.BorderThickness = '0,0,0,1.5'
        $ContentHeaderTitleBorder.BorderBrush = 'White'
        $MinimizeMaximizeButton.Header = $MinimizeMaximizeButtonMaximizedIcon
        $ContentSlot.Visibility = 'Collapsed'
    }

    $ReturnValue = $ContentHeaderBorder
    Stop-FunctionMeasurement -FunctionName 'New-ContentHeader'
    return $ReturnValue
} # END function New-ContentHeader

function New-ContentBorder {
    param(
        [Type]$Type,
        [bool]$ArrayItem = $false,
        [int]$Depth = 0
    )
    Start-FunctionMeasurement -FunctionName 'New-ContentBorder'
    $Border = New-BaseBorder @{
        Name            = $ContentBorderName
        Margin          = 1
        BorderThickness = 1
        BorderBrush     = $DefaultBorderBrushColor
    }
    $Border.Tag = New-WrapperTag -Type $Type -ArrayItem $ArrayItem

    $BorderDock = New-BaseDockPanel @{
        Name       = $ContentBorderDockName
        Background = $ColorSequence[$Depth % $ColorSequence.Count]
    }
    $Border.AddChild($BorderDock) | Out-Null

    $BorderDockStack = New-BaseStackPanel @{
        Name                = $ContentSlotElementName
        Orientation         = 'Vertical'
        HorizontalAlignment = 'Stretch'
    }
    $BorderDock.AddChild($BorderDockStack) | Out-Null
    $Border.Tag.ContentSlot = $BorderDockStack
    $Border.Tag.Depth = $Depth

    Stop-FunctionMeasurement -FunctionName 'New-ContentBorder'
    return $Border
} # END function New-ContentBorder

#endregion #3 Content Wrapper Elements

#endregion #2 Content Wrappers

#region #2 Content Controls

#region #3 Content Controls Processes

function Invoke-ConstructButtonClick {
    param($Sender, $EventArgs)
    Start-FunctionMeasurement -FunctionName 'Invoke-ConstructButtonClick'
    if ($Sender.Header -eq ($ConstructButtonHeader + ' All')) {
        $ContentHeaderBorder = Find-ObjectWhere -Object ([ref]$Sender) -FindWhere { $_.Name -eq $ContentHeaderBorderName } -DigProperties 'Parent' -FindMax 1
        if ($ContentHeaderBorder -is [array]) { $ContentHeaderBorder = $ContentHeaderBorder[0] }
        $Constructs = if ($ContentHeaderBorder) {
            Find-ObjectWhere -Object ([ref]$ContentHeaderBorder) -FindWhere { $_.Name -eq $ConstructName }
        }
        else { @() }
        :Constructs foreach ($Construct in $Constructs) {
            Build-Object -Object ([ref]$Construct)
        } # Constructs
    }
    else {
        Build-Object -Object ([ref]$Sender)
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-ConstructButtonClick'
} # END function Invoke-ConstructButtonClick

function New-TypeContent {
    param(
        [ValidateSet('Header', 'MiniHeader', 'Border', 'None')]
        [string]$WrapperType = 'Header',
        [Type]$Type,
        [string]$Title = $Type.Name.TrimEnd('[]'),
        [string]$Description = $Type.Name,
        [ValidateSet('ArrayItem', 'Array', 'None')]
        [string]$ArrayType = 'None',
        [int]$Index = 0,
        [int]$Depth = 0
    )
    Start-FunctionMeasurement -FunctionName 'New-TypeContent'
    $ConstructArray = $False

    if ($Type.IsArray) {
        $TargetType = $Type.GetElementType()
        $ArrayType = 'Array'
    }
    else {
        $TargetType = $Type
    }

    $Content = :TypeSwitch switch ($Type.FullName.TrimEnd('[]')) {
        'System.Object' { return $null }
        { ($Type.IsArray -and $Type.GetElementType().IsEnum) -or $Type.IsEnum } {
            New-ContentEnum -EnumType $TargetType
        }
        'System.String' {
            if ($PasswordFields -contains $Title) { New-ContentPassword }
            else { New-ContentString }
        }
        { $_ -like 'System.Int*' -or $_ -like 'System.UInt*' -or @('System.Single', 'System.Double', 'System.Decimal') -contains $_ } {
            New-ContentNumber -TargetType $TargetType
        }
        'System.Boolean' { New-ContentBoolean }
        'System.DateTime' { New-ContentDateTime }
        'System.Char' { New-ContentCharacter }
        default {
            if ($Type.IsArray) {
                $WrapperType = 'Header'
                $ConstructArray = $True
            }
            else {
                $Parameters = Get-TypeConstructors -Type $TargetType
                $StackPanel = New-BaseStackPanel @{
                    Name                = $ConstructName
                    Orientation         = 'Vertical'
                    HorizontalAlignment = 'Stretch'
                }
                $UniqueParameters = $Parameters | Get-UniqueByProperty -Property 'Name'
                :UniqueParameters foreach ($Parameter in $UniqueParameters.List) {
                    $ParameterUIElement = New-TypeContent -WrapperType 'MiniHeader' -Type $Parameter.Type -Title $Parameter.Name -Description $Parameter.Type.split('.')[-1] -Depth ($Depth + 1)
                    if ($null -ne $ParameterUIElement) {
                        $StackPanel.AddChild($ParameterUIElement)
                    }
                } # UniqueParameters
                $StackPanel

                $WrapperType = 'Header'
            }
        }
    }

    $ContentWrapper = New-ContentWrapper -WrapperType $WrapperType -Type $Type -Title $Title -Description $Description -ArrayItem ($ArrayType -eq 'ArrayItem') -Depth $Depth

    if ($null -ne $ContentWrapper) { $Top = $ContentWrapper }
    elseif ($null -ne $Content) { $Top = $Content }

    if ($ArrayType -eq 'ArrayItem') {
        Add-ArrayFunctionality -ArrayItemType 'ArrayItem' -Wrapper ([ref]$Top) -Index $Index -WrapperType $WrapperType
        Add-DragDropLogic ([ref]$Top)
    }
    elseif ($Type.IsArray) {
        if (-not ($Top.Tag -is [hashtable])) { $Top.Tag = @{} }
        $Top.Tag.TargetType = $TargetType
        Add-ArrayFunctionality -ArrayItemType 'Array' -Wrapper ([ref]$Top) -WrapperType $WrapperType
    }

    # Must be placed after Add-ArrayFunctionality because we're using a DockPanel for Content with a 'Border' Wrapper. Last Item Fills the space and we want the Content to do that.
    if ($null -ne $ContentWrapper -and $null -ne $Content -and -not $Type.IsArray) {
        Add-ContentToWrapper ([ref]$ContentWrapper) ([ref]$Content)
    }

    $IsConstruct = ($null -ne $Content -and $Content.Name -eq $ConstructName) -or $ConstructArray
    $IsArrayType = $Type.IsArray -or ($ArrayType -eq 'Array')

    # Record the wrapper's kind and key elements so QuickSet code reads them instead of searching.
    # IsConstruct is only a real Construct panel; an array of constructable objects is an array.
    if ($null -ne $Top -and ($null -eq $Top.Tag -or $Top.Tag -is [hashtable])) {
        if ($null -eq $Top.Tag) { $Top.Tag = @{} }
        $Top.Tag.IsArray = [bool]$Type.IsArray
        $Top.Tag.IsConstruct = ($null -ne $Content -and $Content.Name -eq $ConstructName)
        $Top.Tag.Construct = if ($Top.Tag.IsConstruct) { $Content } else { $null }
        if (-not ($Top.Tag.ContainsKey('ContentSlot') -and $Top.Tag.ContentSlot)) {
            $Top.Tag.ContentSlot = Find-ObjectWhere -Object ([ref]$Top) -FindWhere { $_.Name -eq $ContentSlotElementName } -DepthMax 0 -DepthWhere { @($ContentHeaderBorderName, $ContentBorderName) -contains $_.Name } -FindMax 1
        }
        if (-not $Top.Tag.ContainsKey('AddButton')) { $Top.Tag.AddButton = $null }
        $Top.Tag.Content = if ($null -ne $Content -and $Content.Name -eq $ContentElementName) { $Content } else { $null }
        $Top.Tag.CustomDateTimePicker = if ($null -ne $Content -and $Content.Name -eq $CustomDateTimePickerName) { $Content } else { $null }
        $Top.Tag.Depth = $Depth
    }

    if (-not $IsArrayType -and $ArrayType -ne 'ArrayItem') {
        Set-WrapperActionButtonsLazy -Wrapper ([ref]$Top) -ActionFrom $Top.Name -IncludeSearch -IsConstruct:$IsConstruct
    }

    if ($Content.Name -eq $ConstructName -or $ConstructArray) {
        $ConstructButton = New-BaseMenuItem @{
            Name    = $ContentWrapper.Value.Name + $ConstructButtonNameSuffix
            Header  = $(if ($ConstructArray) { $ConstructButtonHeader + ' All' } else { $ConstructButtonIcon })
            Icon    = $(if ($ConstructArray) { $ConstructButtonIcon } else { $null })
            ToolTip = $(if ($ConstructArray) { $ConstructButtonAllToolTip } else { $ConstructButtonToolTip })
        }

        $ConstructButton.Add_Click({ param($Sender, $EventArgs) Invoke-ConstructButtonClick $Sender $EventArgs })

        if ($ConstructArray) {
            Add-LockableButtonToolTip -Button $ConstructButton -ToolTip $ConstructButtonAllToolTip
            Add-ChildToItemsButtonMenu ([ref]$Top) ([ref]$(New-BaseSeparator)) 0
            Add-ChildToItemsButtonMenu ([ref]$Top) ([ref]$ConstructButton) 0
        }
        else {
            Add-CustomMenuChild ([ref]$Top) ([ref]$ConstructButton)
        }
    }

    if ($IsArrayType) {
        Update-ArrayButtonsState -Wrapper $Top
    }

    $ReturnValue = $Top
    Stop-FunctionMeasurement -FunctionName 'New-TypeContent'
    return $ReturnValue
} # END function New-TypeContent

function New-ContentWrapper {
    param(
        [ValidateSet('Header', 'MiniHeader', 'Border', 'None')]
        [string]$WrapperType = 'Header',
        [Type]$Type,
        [string]$Title = $Type.Name.TrimEnd('[]'),
        [string]$Description = $Type.Name,
        [bool]$ArrayItem = $false,
        [int]$Depth = 0
    )
    Start-FunctionMeasurement -FunctionName 'New-ContentWrapper'

    if ($WrapperType -eq 'None') { return $null }

    if ($WrapperType -eq 'Border') {
        $Border = New-ContentBorder -Type $Type -ArrayItem $ArrayItem -Depth $Depth
        Stop-FunctionMeasurement -FunctionName 'New-ContentWrapper'
        return $Border
    }

    $Wrapper = New-ContentHeader -TitleType $WrapperType -Title $Title -Description $Description -Type $Type -ArrayItemHeader $ArrayItem -Depth $Depth
    $ReturnValue = $Wrapper
    Stop-FunctionMeasurement -FunctionName 'New-ContentWrapper'
    return $ReturnValue
} # END function New-ContentWrapper

function Add-ArrayFunctionality {
    param(
        [ValidateSet('Array', 'ArrayItem')]
        $ArrayItemType,
        [ValidateSet('Header', 'MiniHeader', 'Border', 'None')]
        $WrapperType,
        [ref]$Wrapper,
        $Index
    )
    Start-FunctionMeasurement -FunctionName "Add-ArrayFunctionality"
    if ($ArrayItemType -eq 'Array') {
        # Button: Add
        $TargetType = if ($Wrapper.Value.Tag -is [hashtable] -and $Wrapper.Value.Tag.ContainsKey('TargetType')) {
            $Wrapper.Value.Tag.TargetType
        }
        else {
            $Wrapper.Value.DataContext
        }
        $AddButton = New-AddArrayItemButton -Type $TargetType
        Add-CustomMenuChild $Wrapper ([ref]$AddButton)

        # Remember the Add button so QuickSet code can grow the array without searching for it
        if (-not ($Wrapper.Value.Tag -is [hashtable])) { $Wrapper.Value.Tag = @{} }
        $Wrapper.Value.Tag.AddButton = $AddButton

        # Buttons: QuickSet, Sort, Search, Lock, Random, Clear, Enable/Disable, Delete
        Set-WrapperActionButtonsLazy -Wrapper $Wrapper -ActionFrom $Wrapper.Value.Name -IsBatch -IncludeSearch -TargetType $TargetType
    }
    elseif ($ArrayItemType -eq 'ArrayItem') {
        if (@('Header', 'MiniHeader') -contains $WrapperType) {
            $ContentBorderDock = Find-ObjectWhere -Object $Wrapper -FindWhere { $_.Name -eq $ContentHeaderTitleBorderDockName } -FindMax 1
        }
        elseif ($WrapperType -eq 'Border') {
            $ContentBorderDock = Find-ObjectWhere -Object $Wrapper -FindWhere { $_.Name -eq $ContentBorderDockName } -FindMax 1
            $TriggerButton = New-MenuTriggerButton -ActionFrom $Wrapper.Value.Name
            $ContentBorderDock.Children.Insert(0, $TriggerButton)
            [System.Windows.Controls.DockPanel]::SetDock($TriggerButton, 'Right')
        }
        else {
            Write-Host '{Add-ArrayFunctionality} $_' -ForegroundColor $ExecutionErrorConsoleColor
        }

        #region Array Item Controls

        $DragHandle = New-DragHandle -WrapperName $Wrapper.Value.Name
        $IndexBlock = New-IndexBox -WrapperName $Wrapper.Value.Name -Index ($Index + 1)
        if (-not ($Wrapper.Value.Tag -is [hashtable])) { $Wrapper.Value.Tag = @{} }
        $Wrapper.Value.Tag.IndexBox = $IndexBlock
        $ArrayItemStack = New-BaseStackPanel @{
            Name                = $ArrayItemStackName
            Orientation         = 'Horizontal'
            HorizontalAlignment = 'Stretch'
        }
        $ArrayItemStack.AddChild($DragHandle) | Out-Null
        $ArrayItemStack.AddChild($IndexBlock) | Out-Null

        $ContentBorderDock.Children.Insert(0, $ArrayItemStack)

        #endregion Array Item Controls

        #region Array Item Buttons

        # Header vs Border configuration
        if ($WrapperType -eq 'Border') {
            if (-not ($Wrapper.Value.Tag -is [hashtable])) { $Wrapper.Value.Tag = @{} }
            $Wrapper.Value.Tag.ActionButtonsConfiguration = @{
                ActionFrom              = $Wrapper.Value.Name
                IsBatch                 = $false
                IsConstruct             = $false
                IncludeSearch           = $false
                IncludeArrayItemActions = $true
                TargetType              = $null
            }
            $Wrapper.Value.Tag.ActionButtonsPopulated = $false
        }
        else {
            $HasHeaderMenu = ($WrapperType -ne 'None')
            Set-WrapperActionButtonsLazy -Wrapper $Wrapper -ActionFrom $Wrapper.Value.Name -IncludeArrayItemActions -IncludeSearch:$HasHeaderMenu -IsConstruct:$HasHeaderMenu
        }

        #endregion Array Item Buttons
    }
    else {
        Write-Host "[Add-ArrayFunctionality] Unknown ArrayItemType: $ArrayItemType" -ForegroundColor $ExecutionErrorConsoleColor
    }

    Stop-FunctionMeasurement -FunctionName "Add-ArrayFunctionality"
} # END function Add-ArrayFunctionality

#endregion #3 Content Controls Processes

#region #3 Content Controls Actions

#region #4 Content Value

function Get-ContentValue {
    param($Object)
    Start-FunctionMeasurement -FunctionName "Get-ContentValue"

    Try {
        $ObjectName = $Object.GetType().Name
    }
    Catch {
        Add-ScriptExecutionError -Context 'Get-ContentValue' -ErrorRecord $_
    }

    $Value = switch ($Object.GetType().Name) {
        'PasswordBox' { $Object.Password }
        'TextBox' { $Object.Text }
        'ComboBox' { $Object.SelectedItem }
        'Button' { $Object.Content }
        'MenuItem' { $Object.Header }
        'TextBlock' { $Object.Text }
        'RichTextBox' {
            $Range = New-Object System.Windows.Documents.TextRange($Object.Document.ContentStart, $Object.Document.ContentEnd)
            $Range.Text.TrimEnd("`r`n")
        }
        'Grid' {
            if ($Object.Name -eq $CustomDateTimePickerName) {
                $DateBox = Find-ObjectWhere -Object ([ref]$Object) -FindWhere { $_.Name -eq $ContentDateTimeDisplayTextBoxName } -FindMax 1
                if ($DateBox) { $DateBox.Text }
            }
        }
    }

    if ($null -ne $Value) {
        if ($Value.GetType().IsEnum) {
            Stop-FunctionMeasurement -FunctionName "Get-ContentValue"
            return $Value.ToString()
        }
        if ($Value -is [string] -and [string]::IsNullOrEmpty($Value)) {
            return $null
        }
        Stop-FunctionMeasurement -FunctionName "Get-ContentValue"
        return $Value
    }
    else { return $null }
} # END function Get-ContentValue

#endregion #4 Content Value

#region #4 QuickSet

function New-ModalDialogButton {
    param(
        [Parameter(Mandatory)][string]$Content,
        [switch]$IsSecondary,
        [switch]$IsDefault,
        [switch]$IsCancel,
        [int]$CustomMinimumWidth = 70
    )
    Start-FunctionMeasurement -FunctionName "New-ModalDialogButton"
    $CalculatedWidth = if ($Content.Length -gt 8) {
        if ($CustomMinimumWidth -gt 70) { 100 } else { 90 }
    }
    else {
        $CustomMinimumWidth
    }

    $Parameters = @{
        Content         = $Content
        Width           = $CalculatedWidth
        Height          = $ModalDialogButtonHeight
        Foreground      = $ControlForegroundLightColor
        BorderThickness = 1
        Cursor          = 'Hand'
    }

    if ($IsSecondary) {
        $Parameters.Background = $TransparentColorBrush
        $Parameters.BorderBrush = $ControlSecondaryBorderBrush
    }
    else {
        $Parameters.Background = $ButtonPrimaryBackgroundColor
        $Parameters.BorderBrush = $ButtonPrimaryBorderBrush
        $Parameters.Margin = '0,0,8,0'
    }

    if ($IsDefault) {
        $Parameters.IsDefault = $true
    }
    if ($IsCancel) {
        $Parameters.IsCancel = $true
    }

    $Button = New-BaseButton $Parameters
    Stop-FunctionMeasurement -FunctionName "New-ModalDialogButton"
    return $Button
} # END function New-ModalDialogButton

function New-DialogMessageTextBlock {
    param([Parameter(Mandatory)][string]$Message)
    Start-FunctionMeasurement -FunctionName "New-DialogMessageTextBlock"
    $TextBlock = New-BaseTextBlock @{
        Text              = $Message
        Foreground        = $ControlForegroundLightColor
        FontSize          = 11
        TextWrapping      = 'Wrap'
        VerticalAlignment = 'Center'
    }
    Stop-FunctionMeasurement -FunctionName "New-DialogMessageTextBlock"
    return $TextBlock
} # END function New-DialogMessageTextBlock

function New-QuickSetModalDialog {
    param(
        [string]$Title = 'QuickSet',
        [int]$Width = $QuickSetDialogDefaultWidth,
        [int]$Height = $QuickSetDialogDefaultHeight,
        [Parameter(Mandatory = $true)]
        [System.Windows.FrameworkElement[]]$ContentControls,
        [string]$AffirmativeButtonText = 'OK',
        [string]$AlternativeButtonText = $null,
        [string]$NegativeButtonText = 'Cancel',
        [string]$AuxiliaryButtonText = $null,
        [scriptblock]$AuxiliaryResultProvider = $null,
        [scriptblock]$ResultProvider,
        [scriptblock]$OnLoadedCallback
    )
    Start-FunctionMeasurement -FunctionName 'New-QuickSetModalDialog'

    $Dialog = New-Object System.Windows.Window
    $Dialog.Title = $Title
    $Dialog.Width = $Width
    $Dialog.Height = $Height
    $Dialog.ResizeMode = 'NoResize'
    $Dialog.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString($DialogDarkBackgroundColor)
    if ($FontFamily) {
        $Dialog.FontFamily = New-Object System.Windows.Media.FontFamily($FontFamily)
    }

    $OwnerWindow = $null
    if ($BaseWindow -and ($BaseWindow -is [System.Windows.Window]) -and $BaseWindow.IsVisible) {
        $OwnerWindow = $BaseWindow
    }
    elseif ([System.Windows.Application]::Current -and [System.Windows.Application]::Current.MainWindow) {
        $OwnerWindow = [System.Windows.Application]::Current.MainWindow
    }
    if ($OwnerWindow) {
        $Dialog.Owner = $OwnerWindow
        $Dialog.WindowStartupLocation = 'CenterOwner'
    }
    else {
        $Dialog.WindowStartupLocation = 'CenterScreen'
    }

    $Dock = New-Object System.Windows.Controls.DockPanel
    $Dock.Margin = New-Object System.Windows.Thickness($ModalDialogMargin)
    $Dialog.Content = $Dock

    $ButtonStack = New-Object System.Windows.Controls.StackPanel
    $ButtonStack.Orientation = 'Horizontal'
    $ButtonStack.HorizontalAlignment = 'Right'
    $ButtonStack.Margin = New-Object System.Windows.Thickness(0, 10, 0, 0)
    [System.Windows.Controls.DockPanel]::SetDock($ButtonStack, 'Bottom')
    $Dock.Children.Add($ButtonStack) | Out-Null

    if (-not [string]::IsNullOrWhiteSpace($AuxiliaryButtonText)) {
        $AuxiliaryButton = New-ModalDialogButton -Content $AuxiliaryButtonText -CustomMinimumWidth 70
        $ButtonStack.Children.Add($AuxiliaryButton) | Out-Null
    }

    $AffirmativeButton = New-ModalDialogButton -Content $AffirmativeButtonText -IsDefault
    $ButtonStack.Children.Add($AffirmativeButton) | Out-Null

    if (-not [string]::IsNullOrWhiteSpace($AlternativeButtonText)) {
        $AlternativeButton = New-ModalDialogButton -Content $AlternativeButtonText
        $ButtonStack.Children.Add($AlternativeButton) | Out-Null
    }

    $NegativeButton = New-ModalDialogButton -Content $NegativeButtonText -IsSecondary -IsCancel
    $ButtonStack.Children.Add($NegativeButton) | Out-Null

    foreach ($Control in $ContentControls) {
        $Dock.Children.Add($Control) | Out-Null
    }

    $DialogResultContainer = [PSCustomObject]@{ Value = $null }

    if (-not [string]::IsNullOrWhiteSpace($AuxiliaryButtonText)) {
        $AuxiliaryButton.Add_Click({
                if ($AuxiliaryResultProvider) {
                    $ResultValue = & $AuxiliaryResultProvider
                    if ($null -eq $ResultValue) { return }
                    $DialogResultContainer.Value = $ResultValue
                }
                else {
                    $DialogResultContainer.Value = 'Auxiliary'
                }
                $Dialog.DialogResult = $true
                $Dialog.Close()
            })
    }

    $AffirmativeButton.Add_Click({
            if ($AlternativeButtonText) {
                $DialogResultContainer.Value = 'Save'
            }
            elseif ($ResultProvider) {
                $ResultValue = & $ResultProvider
                if ($null -eq $ResultValue) { return }
                $DialogResultContainer.Value = $ResultValue
            }
            else {
                $DialogResultContainer.Value = $true
            }
            $Dialog.DialogResult = $true
            $Dialog.Close()
        })

    if (-not [string]::IsNullOrWhiteSpace($AlternativeButtonText)) {
        $AlternativeButton.Add_Click({
                $DialogResultContainer.Value = 'Discard'
                $Dialog.DialogResult = $false
                $Dialog.Close()
            })
    }

    $NegativeButton.Add_Click({
            $DialogResultContainer.Value = if ($AlternativeButtonText) { 'Cancel' } elseif ($AffirmativeButtonText -eq 'Yes') { $false } else { $null }
            $Dialog.DialogResult = $false
            $Dialog.Close()
        })

    if ($OnLoadedCallback) {
        $Dialog.Add_Loaded($OnLoadedCallback)
    }

    $null = $Dialog.ShowDialog()
    $ReturnValue = $DialogResultContainer.Value
    Stop-FunctionMeasurement -FunctionName 'New-QuickSetModalDialog'
    return $ReturnValue
} # END function New-QuickSetModalDialog


function Show-QuickSetInputDialog {
    param(
        [string]$Title = 'QuickSet',
        [string]$Prompt = 'Enter name:',
        [string]$DefaultValue = ''
    )
    Start-FunctionMeasurement -FunctionName "Show-QuickSetInputDialog"

    $PromptLabel = New-BaseTextBlock @{
        Text       = $Prompt
        Foreground = $ControlForegroundLightColor
        FontSize   = $FontSizes.Dialog
        Margin     = '0,0,0,6'
    }
    [System.Windows.Controls.DockPanel]::SetDock($PromptLabel, 'Top')

    $InputBox = New-BaseTextBox @{
        Text              = $DefaultValue
        Background        = $InputDarkBackgroundColor
        Foreground        = $ControlForegroundLightColor
        BorderBrush       = $ControlSecondaryBorderBrush
        BorderThickness   = 1
        FontSize          = $FontSizes.Dialog
        Padding           = '3'
        VerticalAlignment = 'Center'
    }

    $ReturnValue = New-QuickSetModalDialog `
        -Title $Title `
        -Width $QuickSetDialogDefaultWidth `
        -Height $QuickSetDialogDefaultHeight `
        -ContentControls @($PromptLabel, $InputBox) `
        -AffirmativeButtonText 'OK' `
        -NegativeButtonText 'Cancel' `
        -ResultProvider { $InputBox.Text } `
        -OnLoadedCallback {
        $InputBox.Focus() | Out-Null
        $InputBox.SelectAll()
    }
    Stop-FunctionMeasurement -FunctionName "Show-QuickSetInputDialog"
    return $ReturnValue
} # END function Show-QuickSetInputDialog


function Show-QuickSetConfirmDialog {
    param(
        [string]$Title = 'Confirm',
        [string]$Message = 'Are you sure?'
    )
    Start-FunctionMeasurement -FunctionName "Show-QuickSetConfirmDialog"

    $MessageBlock = New-DialogMessageTextBlock -Message $Message

    $Result = New-QuickSetModalDialog `
        -Title $Title `
        -Width 380 `
        -Height 150 `
        -ContentControls @($MessageBlock) `
        -AffirmativeButtonText 'Yes' `
        -NegativeButtonText 'No' `
        -ResultProvider { $true }

    $ReturnValue = ($Result -eq $true)
    Stop-FunctionMeasurement -FunctionName "Show-QuickSetConfirmDialog"
    return $ReturnValue
} # END function Show-QuickSetConfirmDialog

function Show-QuickSetErrorMessageBox {
    param(
        [Parameter(Mandatory)][string]$Action,
        [Parameter(Mandatory)]$ErrorRecord
    )
    Start-FunctionMeasurement -FunctionName "Show-QuickSetErrorMessageBox"
    [System.Windows.MessageBox]::Show("Error $Action QuickSet: $ErrorRecord", "QuickSet Error") | Out-Null
    Stop-FunctionMeasurement -FunctionName "Show-QuickSetErrorMessageBox"
} # END function Show-QuickSetErrorMessageBox

function Show-QuickSetSavePromptDialog {
    param(
        [string]$Title = 'QuickSet - Save Changes',
        [string]$Message = 'Do you want to save changes before closing?'
    )
    Start-FunctionMeasurement -FunctionName "Show-QuickSetSavePromptDialog"

    $MessageBlock = New-DialogMessageTextBlock -Message $Message

    $Result = New-QuickSetModalDialog `
        -Title $Title `
        -Width 420 `
        -Height 150 `
        -ContentControls @($MessageBlock) `
        -AffirmativeButtonText 'Save' `
        -AlternativeButtonText 'Do Not Save' `
        -NegativeButtonText 'Cancel'

    if ($null -eq $Result) {
        $Result = 'Cancel'
    }

    Stop-FunctionMeasurement -FunctionName "Show-QuickSetSavePromptDialog"
    return $Result
} # END function Show-QuickSetSavePromptDialog

function Show-RandomValuesConfigurationDialog {
    param(
        $Wrapper = $null
    )
    Start-FunctionMeasurement -FunctionName 'Show-RandomValuesConfigurationDialog'
    $TargetWrapper = if ($Wrapper) { Resolve-TargetElement $Wrapper } else { $null }
    $CurrentConfiguration = Get-RandomValuesConfiguration -Wrapper $TargetWrapper
    $CurrentMode = if ($CurrentConfiguration.ContainsKey('GenerationMode') -and $CurrentConfiguration.GenerationMode -eq 'RegularExpression') { 'RegularExpression' } else { 'CharacterSets' }
    $CurrentRegularExpressionPattern = if ($CurrentConfiguration.ContainsKey('RegularExpressionPattern') -and -not [string]::IsNullOrWhiteSpace($CurrentConfiguration.RegularExpressionPattern)) { [string]$CurrentConfiguration.RegularExpressionPattern } else { '\(\d{3}\) \d{3}-\d{4}' }

    $MainStackPanel = New-BaseStackPanel @{
        Orientation = 'Vertical'
        Margin      = 5
    }

    # Mode Selection (RadioButtons)
    $ModeDock = New-BaseDockPanel @{
        LastChildFill = $true
        Margin        = '0,0,0,8'
    }
    $ModeLabel = New-BaseTextBlock @{
        Text              = 'Mode: '
        Foreground        = '#EDEAFA'
        FontSize          = 11
        FontWeight        = 'Bold'
        VerticalAlignment = 'Center'
        Width             = 50
    }
    [System.Windows.Controls.DockPanel]::SetDock($ModeLabel, 'Left')
    $ModeDock.Children.Add($ModeLabel) | Out-Null

    $ModeRadioStack = New-BaseStackPanel @{
        Orientation       = 'Horizontal'
        VerticalAlignment = 'Center'
    }
    $ModeCharacterSetsRadioButton = New-BaseRadioButton @{
        Content           = 'Character Sets'
        GroupName         = 'GenerationModeGroup'
        IsChecked         = ($CurrentMode -eq 'CharacterSets')
        FontSize          = 11
        Margin            = '0,0,20,0'
        VerticalAlignment = 'Center'
    }
    $ModeRadioStack.Children.Add($ModeCharacterSetsRadioButton) | Out-Null

    $ModeRegularExpressionRadioButton = New-BaseRadioButton @{
        Content           = 'Regular Expression'
        GroupName         = 'GenerationModeGroup'
        IsChecked         = ($CurrentMode -eq 'RegularExpression')
        FontSize          = 11
        VerticalAlignment = 'Center'
    }
    $ModeRadioStack.Children.Add($ModeRegularExpressionRadioButton) | Out-Null
    $ModeDock.Children.Add($ModeRadioStack) | Out-Null
    $MainStackPanel.Children.Add($ModeDock) | Out-Null

    # Character Sets Section Container
    $CharacterSetContainer = New-BaseStackPanel @{
        Orientation = 'Vertical'
        Visibility  = if ($CurrentMode -eq 'CharacterSets') { 'Visible' } else { 'Collapsed' }
    }

    # Length row
    $LengthDock = New-BaseDockPanel @{
        LastChildFill = $true
        Margin        = '0,0,0,8'
    }
    $LengthLabel = New-BaseTextBlock @{
        Text              = 'Length (characters): '
        Foreground        = '#EDEAFA'
        FontSize          = 11
        VerticalAlignment = 'Center'
        Width             = 140
    }
    [System.Windows.Controls.DockPanel]::SetDock($LengthLabel, 'Left')
    $LengthDock.Children.Add($LengthLabel) | Out-Null

    $LengthTextBox = New-BaseTextBox @{
        Text              = $CurrentConfiguration.Length.ToString()
        Background        = $InputDarkBackgroundColor
        Foreground        = $ControlForegroundLightColor
        BorderBrush       = $ControlSecondaryBorderBrush
        BorderThickness   = 1
        FontSize          = 11
        Padding           = '3'
        VerticalAlignment = 'Center'
    }
    $LengthDock.Children.Add($LengthTextBox) | Out-Null
    $CharacterSetContainer.Children.Add($LengthDock) | Out-Null

    # Character Types Header
    $TypesHeaderDock = New-BaseDockPanel @{
        LastChildFill = $true
        Margin        = '0,4,0,4'
    }

    $TypesHeaderLabel = New-BaseTextBlock @{
        Text              = 'Character Types:'
        Foreground        = '#EDEAFA'
        FontSize          = 11
        FontWeight        = 'Bold'
        VerticalAlignment = 'Center'
    }
    $TypesHeaderDock.Children.Add($TypesHeaderLabel) | Out-Null
    $CharacterSetContainer.Children.Add($TypesHeaderDock) | Out-Null

    # Reset Button Factory Helper
    $NewResetButton = {
        param(
            [string]$ToolTipText,
            [scriptblock]$OnClickAction
        )
        $Button = New-BaseButton @{
            Content           = '↺'
            ToolTip           = $ToolTipText
            Background        = 'Transparent'
            Foreground        = $ControlForegroundMutedColor
            BorderBrush       = 'Transparent'
            BorderThickness   = 0
            Cursor            = 'Hand'
            Width             = 22
            Height            = 22
            Padding           = 0
            FontSize          = 14
            FontWeight        = 'Bold'
            VerticalAlignment = 'Center'
            Margin            = '4,0,0,0'
        }
        Add-HoverVisualState -Element $Button -HoverForeground '#FFFFFF' -NormalForeground $ControlForegroundMutedColor
        $Button.Add_Click($OnClickAction)
        return $Button
    }

    # Character Set Rows
    $UppercaseRow = New-RandomConfigurationCharacterSetRow -LabelText 'Uppercase:' -IsChecked ([bool]$CurrentConfiguration.IncludeUppercase) -DefaultCharacters 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' -CurrentCharacters $CurrentConfiguration.UppercaseCharacters -NewResetButtonScriptBlock $NewResetButton -UpdatePreviewScriptBlock $UpdatePreview -ToolTipDescription 'Reset uppercase characters to default'
    $UppercaseDock = $UppercaseRow.DockPanel
    $UppercaseCheckBox = $UppercaseRow.CheckBox
    $UppercaseTextBox = $UppercaseRow.TextBox
    $UppercaseResetButton = $UppercaseRow.ResetButton
    $CharacterSetContainer.Children.Add($UppercaseDock) | Out-Null

    $LowercaseRow = New-RandomConfigurationCharacterSetRow -LabelText 'Lowercase:' -IsChecked ([bool]$CurrentConfiguration.IncludeLowercase) -DefaultCharacters 'abcdefghijklmnopqrstuvwxyz' -CurrentCharacters $CurrentConfiguration.LowercaseCharacters -NewResetButtonScriptBlock $NewResetButton -UpdatePreviewScriptBlock $UpdatePreview -ToolTipDescription 'Reset lowercase characters to default'
    $LowercaseDock = $LowercaseRow.DockPanel
    $LowercaseCheckBox = $LowercaseRow.CheckBox
    $LowercaseTextBox = $LowercaseRow.TextBox
    $LowercaseResetButton = $LowercaseRow.ResetButton
    $CharacterSetContainer.Children.Add($LowercaseDock) | Out-Null

    $NumbersRow = New-RandomConfigurationCharacterSetRow -LabelText 'Numbers:' -IsChecked ([bool]$CurrentConfiguration.IncludeNumbers) -DefaultCharacters '0123456789' -CurrentCharacters $CurrentConfiguration.NumberCharacters -NewResetButtonScriptBlock $NewResetButton -UpdatePreviewScriptBlock $UpdatePreview -ToolTipDescription 'Reset number characters to default'
    $NumbersDock = $NumbersRow.DockPanel
    $NumbersCheckBox = $NumbersRow.CheckBox
    $NumbersTextBox = $NumbersRow.TextBox
    $NumbersResetButton = $NumbersRow.ResetButton
    $CharacterSetContainer.Children.Add($NumbersDock) | Out-Null

    $SymbolsRow = New-RandomConfigurationCharacterSetRow -LabelText 'Symbols:' -IsChecked ([bool]$CurrentConfiguration.IncludeSymbols) -DefaultCharacters '!@#$%^&*()_+-=[]{}|;:,.<>?' -CurrentCharacters $CurrentConfiguration.SymbolCharacters -NewResetButtonScriptBlock $NewResetButton -UpdatePreviewScriptBlock $UpdatePreview -ToolTipDescription 'Reset symbol characters to default'
    $SymbolsDock = $SymbolsRow.DockPanel
    $SymbolsCheckBox = $SymbolsRow.CheckBox
    $SymbolsTextBox = $SymbolsRow.TextBox
    $SymbolsResetButton = $SymbolsRow.ResetButton
    $CharacterSetContainer.Children.Add($SymbolsDock) | Out-Null

    $MainStackPanel.Children.Add($CharacterSetContainer) | Out-Null

    # Regular Expression Section Container
    $RegularExpressionContainer = New-BaseStackPanel @{
        Orientation = 'Vertical'
        Visibility  = if ($CurrentMode -eq 'RegularExpression') { 'Visible' } else { 'Collapsed' }
    }

    $RegularExpressionHeaderDock = New-BaseDockPanel @{
        LastChildFill = $true
        Margin        = '0,4,0,4'
    }

    # Left: Label + Information Button
    $RegexTitleStack = New-BaseStackPanel @{
        Orientation       = 'Horizontal'
        VerticalAlignment = 'Center'
    }
    $RegexHeaderLabel = New-BaseTextBlock @{
        Text              = 'Regular Expression:'
        Foreground        = '#EDEAFA'
        FontSize          = 11
        FontWeight        = 'Bold'
        VerticalAlignment = 'Center'
    }
    $RegexTitleStack.Children.Add($RegexHeaderLabel) | Out-Null

    $RegexInfoButton = New-BaseButton @{
        Content           = 'ℹ'
        ToolTip           = "Supported Regular Expression Features:`n• Character classes: [a-z], [A-Z], [0-9], [aeiou]`n• Negated classes: [^0-9], [^a-z]`n• Shorthands: \d (digit), \w (word), \s (space), . (printable)`n• Quantifiers: {n}, {minimum,maximum}, ? (zero or one), * (zero or more), + (one or more)`n• Alternation: option1|option2|option3`n• Groups: (pattern)`n• Escaped characters: \., \-, \(, \), \[, \], \{, \}, \\, \|"
        Background        = 'Transparent'
        BorderBrush       = 'Transparent'
        BorderThickness   = 0
        Foreground        = $ControlForegroundInfoColor
        Cursor            = 'Help'
        Width             = 20
        Height            = 20
        Padding           = 0
        FontSize          = 13
        FontWeight        = 'Bold'
        VerticalAlignment = 'Center'
        Margin            = '6,0,0,0'
    }
    $RegexTitleStack.Children.Add($RegexInfoButton) | Out-Null
    [System.Windows.Controls.DockPanel]::SetDock($RegexTitleStack, 'Left')
    $RegularExpressionHeaderDock.Children.Add($RegexTitleStack) | Out-Null

    # Right: Presets ComboBox
    $PresetDock = New-BaseDockPanel @{
        LastChildFill       = $true
        HorizontalAlignment = 'Right'
        VerticalAlignment   = 'Center'
    }
    $PresetLabel = New-BaseTextBlock @{
        Text              = 'Presets: '
        Foreground        = $ControlForegroundMutedColor
        FontSize          = 11
        VerticalAlignment = 'Center'
        Margin            = '0,0,4,0'
    }
    [System.Windows.Controls.DockPanel]::SetDock($PresetLabel, 'Left')
    $PresetDock.Children.Add($PresetLabel) | Out-Null

    $PresetComboBox = New-BaseComboBox @{
        Width             = 175
        Height            = 22
        FontSize          = 11
        VerticalAlignment = 'Center'
    }

    $PresetPatterns = [ordered]@{
        'Telephone Number'              = '\(\d{3}\) \d{3}-\d{4}'
        'Electronic Mail Address'       = '[a-z]{4,8}@(gmail|yahoo|outlook)\.(com|org|net)'
        'Product Key'                   = '[A-Z0-9]{4}-[A-Z0-9]{4}-[A-Z0-9]{4}'
        'Postal Code'                   = '[A-Z]\d[A-Z] \d[A-Z]\d'
        'Hexadecimal Color'             = '#[0-9A-Fa-f]{6}'
        'Universally Unique Identifier' = '[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}'
        'Internet Protocol Address'     = '\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}'
        'Date (YYYY-MM-DD)'             = '202[4-9]-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])'
    }

    $null = $PresetComboBox.Items.Add('(Select a preset...)')
    foreach ($PresetKey in $PresetPatterns.Keys) {
        $null = $PresetComboBox.Items.Add($PresetKey)
    }
    $PresetComboBox.SelectedIndex = 0
    $PresetDock.Children.Add($PresetComboBox) | Out-Null
    [System.Windows.Controls.DockPanel]::SetDock($PresetDock, 'Right')
    $RegularExpressionHeaderDock.Children.Add($PresetDock) | Out-Null
    $RegularExpressionContainer.Children.Add($RegularExpressionHeaderDock) | Out-Null

    # Pattern Row
    $PatternDock = New-BaseDockPanel @{
        LastChildFill = $true
        Margin        = '0,4,0,4'
    }
    $PatternLabel = New-BaseTextBlock @{
        Text              = 'Pattern: '
        Foreground        = '#EDEAFA'
        FontSize          = 11
        VerticalAlignment = 'Center'
        Width             = 60
    }
    [System.Windows.Controls.DockPanel]::SetDock($PatternLabel, 'Left')
    $PatternDock.Children.Add($PatternLabel) | Out-Null

    $RegexTextBox = New-BaseTextBox @{
        Text              = $CurrentRegularExpressionPattern
        Background        = $InputDarkBackgroundColor
        Foreground        = $ControlForegroundLightColor
        BorderBrush       = $ControlSecondaryBorderBrush
        BorderThickness   = 1
        FontSize          = $FontSizes.Dialog
        FontFamily        = $MonospaceFontFamily
        Padding           = '3'
        VerticalAlignment = 'Center'
    }
    $PatternDock.Children.Add($RegexTextBox) | Out-Null
    $RegularExpressionContainer.Children.Add($PatternDock) | Out-Null

    $MainStackPanel.Children.Add($RegularExpressionContainer) | Out-Null

    # Mode switching handlers
    $ModeCharacterSetsRadioButton.Add_Checked({
            $CharacterSetContainer.Visibility = 'Visible'
            $RegularExpressionContainer.Visibility = 'Collapsed'
            & $UpdatePreview
        })
    $ModeRegularExpressionRadioButton.Add_Checked({
            $CharacterSetContainer.Visibility = 'Collapsed'
            $RegularExpressionContainer.Visibility = 'Visible'
            & $UpdatePreview
        })

    # Preset selection handler
    $PresetComboBox.Add_SelectionChanged({
            if ($PresetComboBox.SelectedIndex -gt 0) {
                $SelectedName = [string]$PresetComboBox.SelectedItem
                if ($PresetPatterns.Contains($SelectedName)) {
                    $RegexTextBox.Text = $PresetPatterns[$SelectedName]
                    & $UpdatePreview
                }
                $PresetComboBox.SelectedIndex = 0
            }
        })

    # Scope Option
    $GlobalCheckBox = New-BaseCheckBox @{
        Content    = 'Save as Global Default'
        IsChecked  = $false
        Margin     = '0,8,0,4'
        FontSize   = 11
        FontWeight = 'SemiBold'
    }
    $MainStackPanel.Children.Add($GlobalCheckBox) | Out-Null

    # Live Preview Section
    $PreviewDock = New-BaseDockPanel @{
        LastChildFill = $true
        Margin        = '0,6,0,0'
    }
    $PreviewLabel = New-BaseTextBlock @{
        Text              = 'Preview: '
        Foreground        = $ControlForegroundMutedColor
        FontSize          = 11
        VerticalAlignment = 'Center'
        Width             = 60
    }
    [System.Windows.Controls.DockPanel]::SetDock($PreviewLabel, 'Left')
    $PreviewDock.Children.Add($PreviewLabel) | Out-Null

    $PreviewTextBlock = New-BaseTextBlock @{
        Text              = ''
        Foreground        = $DialogSuccessTextColor
        FontFamily        = $MonospaceFontFamily
        FontSize          = $FontSizes.Dialog
        VerticalAlignment = 'Center'
        TextTrimming      = 'CharacterEllipsis'
        Cursor            = 'Hand'
        ToolTip           = 'Click to copy preview text'
    }
    $PreviewDock.Children.Add($PreviewTextBlock) | Out-Null

    $PreviewFeedbackTextBlock = New-BaseTextBlock @{
        Text              = ''
        Foreground        = $DialogFeedbackTextColor
        FontSize          = 10
        Margin            = '8,0,0,0'
        VerticalAlignment = 'Center'
    }
    $PreviewDock.Children.Add($PreviewFeedbackTextBlock) | Out-Null
    $MainStackPanel.Children.Add($PreviewDock) | Out-Null

    $PreviewTextBlock.Add_PreviewMouseLeftButtonDown({
            param($Sender, $EventArgs)
            if (-not [string]::IsNullOrEmpty($Sender.Text) -and $Sender.Text -ne '(empty pattern)' -and $Sender.Text -ne '(invalid pattern)') {
                [System.Windows.Clipboard]::SetText($Sender.Text)
                $PreviewFeedbackTextBlock.Text = 'Copied!'
            }
        })

    $ValidationWarningTextBlock = New-BaseTextBlock @{
        Text                = ''
        Foreground          = $DialogErrorTextColor
        FontSize            = 11
        Margin              = '0,6,0,0'
        HorizontalAlignment = 'Center'
    }
    $MainStackPanel.Children.Add($ValidationWarningTextBlock) | Out-Null

    $UpdatePreview = {
        $ValidationWarningTextBlock.Text = ''
        $PreviewFeedbackTextBlock.Text = ''
        if ($ModeRegularExpressionRadioButton.IsChecked) {
            $PatternValue = [string]$RegexTextBox.Text
            if ([string]::IsNullOrWhiteSpace($PatternValue)) {
                $PreviewTextBlock.Text = '(empty pattern)'
                return
            }
            try {
                $PreviewTextBlock.Text = Get-RandomStringFromRegularExpression -Pattern $PatternValue
            }
            catch {
                $PreviewTextBlock.Text = '(invalid pattern)'
            }
        }
        else {
            $ParsedLength = 10
            if (-not [int]::TryParse($LengthTextBox.Text, [ref]$ParsedLength) -or $ParsedLength -le 0) {
                $ParsedLength = 10
            }
            $TemporaryConfiguration = @{
                GenerationMode      = 'CharacterSets'
                Length              = $ParsedLength
                IncludeUppercase    = [bool]$UppercaseCheckBox.IsChecked
                UppercaseCharacters = [string]$UppercaseTextBox.Text
                IncludeLowercase    = [bool]$LowercaseCheckBox.IsChecked
                LowercaseCharacters = [string]$LowercaseTextBox.Text
                IncludeNumbers      = [bool]$NumbersCheckBox.IsChecked
                NumberCharacters    = [string]$NumbersTextBox.Text
                IncludeSymbols      = [bool]$SymbolsCheckBox.IsChecked
                SymbolCharacters    = [string]$SymbolsTextBox.Text
            }
            $PreviewTextBlock.Text = Get-RandomCustomString -Configuration $TemporaryConfiguration
        }
    }

    $LengthTextBox.Add_TextChanged({ & $UpdatePreview })
    $UppercaseCheckBox.Add_Click({ & $UpdatePreview })
    $UppercaseTextBox.Add_TextChanged({ & $UpdatePreview })
    $LowercaseCheckBox.Add_Click({ & $UpdatePreview })
    $LowercaseTextBox.Add_TextChanged({ & $UpdatePreview })
    $NumbersCheckBox.Add_Click({ & $UpdatePreview })
    $NumbersTextBox.Add_TextChanged({ & $UpdatePreview })
    $SymbolsCheckBox.Add_Click({ & $UpdatePreview })
    $SymbolsTextBox.Add_TextChanged({ & $UpdatePreview })
    $RegexTextBox.Add_TextChanged({ & $UpdatePreview })

    & $UpdatePreview

    $SaveAction = {
        param([bool]$SaveAndUse = $false)
        $IsRegularExpression = [bool]$ModeRegularExpressionRadioButton.IsChecked

        if ($IsRegularExpression) {
            $PatternValue = [string]$RegexTextBox.Text
            if ([string]::IsNullOrWhiteSpace($PatternValue)) {
                $ValidationWarningTextBlock.Text = 'Please provide a regular expression pattern.'
                return $null
            }
            try {
                [void][regex]::new($PatternValue)
                $null = Get-RandomStringFromRegularExpression -Pattern $PatternValue
            }
            catch {
                $ValidationWarningTextBlock.Text = 'The regular expression pattern contains syntax errors.'
                return $null
            }
        }
        else {
            $ActiveCharactersCount = 0
            if ($UppercaseCheckBox.IsChecked) { $ActiveCharactersCount += $UppercaseTextBox.Text.Length }
            if ($LowercaseCheckBox.IsChecked) { $ActiveCharactersCount += $LowercaseTextBox.Text.Length }
            if ($NumbersCheckBox.IsChecked) { $ActiveCharactersCount += $NumbersTextBox.Text.Length }
            if ($SymbolsCheckBox.IsChecked) { $ActiveCharactersCount += $SymbolsTextBox.Text.Length }

            if ($ActiveCharactersCount -eq 0) {
                $ValidationWarningTextBlock.Text = 'Please provide at least one character in an enabled character type.'
                return $null
            }
        }

        $ValidLength = 10
        if (-not [int]::TryParse($LengthTextBox.Text, [ref]$ValidLength) -or $ValidLength -le 0) {
            $ValidLength = 10
        }
        if ($ValidLength -gt 4096) { $ValidLength = 4096 }

        $HasAnyType = ($UppercaseCheckBox.IsChecked -or $LowercaseCheckBox.IsChecked -or $NumbersCheckBox.IsChecked -or $SymbolsCheckBox.IsChecked)
        $NewConfiguration = @{
            GenerationMode             = if ($IsRegularExpression) { 'RegularExpression' } else { 'CharacterSets' }
            RegularExpressionPattern   = [string]$RegexTextBox.Text
            UnboundedRepetitionMaximum = 5
            Length                     = $ValidLength
            IncludeUppercase           = if ($HasAnyType) { [bool]$UppercaseCheckBox.IsChecked } else { $true }
            UppercaseCharacters        = [string]$UppercaseTextBox.Text
            IncludeLowercase           = if ($HasAnyType) { [bool]$LowercaseCheckBox.IsChecked } else { $true }
            LowercaseCharacters        = [string]$LowercaseTextBox.Text
            IncludeNumbers             = if ($HasAnyType) { [bool]$NumbersCheckBox.IsChecked } else { $true }
            NumberCharacters           = [string]$NumbersTextBox.Text
            IncludeSymbols             = [bool]$SymbolsCheckBox.IsChecked
            SymbolCharacters           = [string]$SymbolsTextBox.Text
            SaveAndUse                 = $SaveAndUse
        }

        if ($TargetWrapper) {
            if (-not ($TargetWrapper.Tag -is [hashtable])) { $TargetWrapper.Tag = @{} }
            $TargetWrapper.Tag.RandomValuesConfiguration = $NewConfiguration
        }

        if ($GlobalCheckBox.IsChecked) {
            $script:GlobalRandomValuesConfiguration = $NewConfiguration
            try {
                $ConfigurationDirectory = [System.IO.Path]::GetDirectoryName($RandomValuesConfigurationFilePath)
                if ($ConfigurationDirectory -and (-not (Test-Path -LiteralPath $ConfigurationDirectory))) {
                    [void][System.IO.Directory]::CreateDirectory($ConfigurationDirectory)
                }
                $JsonData = ConvertTo-Json -InputObject $NewConfiguration
                [System.IO.File]::WriteAllText($RandomValuesConfigurationFilePath, $JsonData)
            }
            catch {
                Write-Host "{Show-RandomValuesConfigurationDialog} Error saving configuration: $_" -ForegroundColor Yellow
            }
        }

        return $NewConfiguration
    }

    $Result = New-QuickSetModalDialog `
        -Title 'Random Values Customization' `
        -Width 520 `
        -Height 430 `
        -ContentControls @($MainStackPanel) `
        -AffirmativeButtonText 'Save' `
        -NegativeButtonText 'Cancel' `
        -AuxiliaryButtonText 'Save and Use' `
        -AuxiliaryResultProvider { & $SaveAction -SaveAndUse $true } `
        -ResultProvider { & $SaveAction -SaveAndUse $false }

    Stop-FunctionMeasurement -FunctionName 'Show-RandomValuesConfigurationDialog'
    return $Result
} # END function Show-RandomValuesConfigurationDialog

function Get-QuickSetTypeDirectory {
    param($Type)
    Start-FunctionMeasurement -FunctionName "Get-QuickSetTypeDirectory"
    if (-not (Test-Path -LiteralPath $QuickSetRootPath)) {
        [void][System.IO.Directory]::CreateDirectory($QuickSetRootPath)
    }

    $TypeName = if ($Type -is [type]) {
        $Type.FullName
    }
    elseif ($Type -is [string]) {
        $Type
    }
    elseif ($null -ne $Type) {
        $Type.ToString()
    }
    else {
        'System.Object'
    }

    if ([string]::IsNullOrWhiteSpace($TypeName)) { $TypeName = 'System.Object' }

    $CleanTypeName = $TypeName -replace '[\\/:*?"<>|]', '_'
    $TypeDirectory = Join-Path $QuickSetRootPath $CleanTypeName
    if (-not (Test-Path -LiteralPath $TypeDirectory)) {
        [void][System.IO.Directory]::CreateDirectory($TypeDirectory)
    }
    Stop-FunctionMeasurement -FunctionName "Get-QuickSetTypeDirectory"
    return $TypeDirectory
} # END function Get-QuickSetTypeDirectory

function Get-WrapperTargetType {
    param([Parameter(Mandatory)]$Wrapper)
    Start-FunctionMeasurement -FunctionName "Get-WrapperTargetType"
    $Target = Resolve-TargetElement $Wrapper
    if (-not $Target) { return [object] }

    if ($Target.Tag -is [hashtable]) {
        if ($Target.Tag.ContainsKey('TargetType') -and $null -ne $Target.Tag.TargetType) {
            return $Target.Tag.TargetType
        }
        if ($Target.Tag.ContainsKey('Type') -and $null -ne $Target.Tag.Type) {
            return $Target.Tag.Type
        }
    }
    if ($Target.DataContext) {
        if ($Target.DataContext -is [type]) { return $Target.DataContext }
        if ($Target.DataContext -is [string]) {
            try { return [type]$Target.DataContext } catch { return $Target.DataContext }
        }
    }
    $DescBlock = Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -eq $ContentHeaderDescriptionValueName } -FindMax 1
    if ($DescBlock -and -not [string]::IsNullOrWhiteSpace($DescBlock.Text)) {
        $CleanText = [System.Text.RegularExpressions.Regex]::Replace($DescBlock.Text, '\[.*?\]', '[]')
        try { return [type]$CleanText } catch { return $CleanText }
    }
    $Content = Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -eq $ContentElementName } -FindMax 1
    if ($Content) {
        if ($Content.Tag -is [hashtable] -and $Content.Tag.ContainsKey('TargetType') -and $null -ne $Content.Tag.TargetType) {
            return $Content.Tag.TargetType
        }
        if ($Content.DataContext) {
            if ($Content.DataContext -is [type]) { return $Content.DataContext }
            try { return [type]$Content.DataContext } catch { return $Content.DataContext }
        }
        switch ($Content.GetType().Name) {
            'TextBox' { return [string] }
            'ComboBox' { return [string] }
            'PasswordBox' { return [string] }
            'RichTextBox' { return [string] }
            default { return [string] }
        }
    }
    Stop-FunctionMeasurement -FunctionName "Get-WrapperTargetType"
    return [object]
} # END function Get-WrapperTargetType

function Get-QuickSetMenuFromSender {
    param($Sender)
    Start-FunctionMeasurement -FunctionName "Get-QuickSetMenuFromSender"
    if (-not $Sender) { return $null }
    $Target = Resolve-TargetElement $Sender
    if ($Target -is [System.Windows.Controls.MenuItem] -and $Target.Name -like "*$QuickSetMenuNameSuffix") {
        return $Target
    }

    $Current = $Target.Parent
    while ($null -ne $Current) {
        if ($Current.Name -like "*$QuickSetMenuNameSuffix") {
            Stop-FunctionMeasurement -FunctionName "Get-QuickSetMenuFromSender"
            return $Current
        }
        $Current = $Current.Parent
    }

    $Found = Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -like "*$QuickSetMenuNameSuffix" } -DigProperties 'Parent' -FindMax 1
    if ($Found -is [array]) { return $Found[0] }
    Stop-FunctionMeasurement -FunctionName "Get-QuickSetMenuFromSender"
    return $Found
} # END function Get-QuickSetMenuFromSender

function Get-QuickSetWrapper {
    param(
        [Parameter(Mandatory)]$Sender,
        [string]$ActionFrom
    )
    Start-FunctionMeasurement -FunctionName "Get-QuickSetWrapper"
    $TargetSender = Resolve-TargetElement $Sender

    if (-not $ActionFrom) {
        if ($TargetSender.Name -like "*$QuickSetBadgeNameSuffix") {
            $ActionFrom = $TargetSender.Name.Replace("_$QuickSetBadgeNameSuffix", '')
        }
        else {
            $QSMenu = Get-QuickSetMenuFromSender $TargetSender
            if ($QSMenu -and $QSMenu.Name) {
                $ActionFrom = $QSMenu.Name.Replace("_$QuickSetMenuNameSuffix", '')
            }
        }
    }

    $ContentWrapper = Resolve-ActionTargetWrapper -Sender $TargetSender -ActionFrom $ActionFrom
    Stop-FunctionMeasurement -FunctionName "Get-QuickSetWrapper"
    return $ContentWrapper
} # END function Get-QuickSetWrapper

function Get-WrapperHeaderTitleElement {
    param([Parameter(Mandatory)]$Wrapper)
    Start-FunctionMeasurement -FunctionName "Get-WrapperHeaderTitleElement"
    $Target = Resolve-TargetElement $Wrapper
    if (-not $Target) { return $null }

    $TitleDock = Get-WrapperTitleDock -Wrapper $Target
    if (-not $TitleDock) { return $null }

    $TitleElem = Find-ObjectWhere -Object ([ref]$TitleDock) -FindWhere { $_.Name -eq $ContentHeaderTitleValueName } -FindMax 1
    if ($TitleElem -is [array]) { $TitleElem = $TitleElem[0] }
    Stop-FunctionMeasurement -FunctionName "Get-WrapperHeaderTitleElement"
    return $TitleElem
} # END function Get-WrapperHeaderTitleElement

function Get-IsArrayItem {
    param([Parameter(Mandatory)]$Wrapper)
    Start-FunctionMeasurement -FunctionName "Get-IsArrayItem"
    $Target = Resolve-TargetElement $Wrapper
    if (-not $Target) { return $false }

    if ($Target.Tag -is [hashtable] -and $Target.Tag.ContainsKey('ArrayItem') -and $Target.Tag.ArrayItem) {
        return $true
    }

    $ItemStack = Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -eq $ArrayItemStackName } -DepthMax 2 -FindMax 1
    Stop-FunctionMeasurement -FunctionName "Get-IsArrayItem"
    return ($null -ne $ItemStack)
} # END function Get-IsArrayItem

function Get-WrapperDisplayName {
    param([Parameter(Mandatory)]$Wrapper)
    Start-FunctionMeasurement -FunctionName "Get-WrapperDisplayName"
    $Target = Resolve-TargetElement $Wrapper
    if (-not $Target) { return $null }

    # 1. If Header has an editable Title TextBox that was modified
    $TitleElement = Get-WrapperHeaderTitleElement $Target
    if ($TitleElement -is [System.Windows.Controls.TextBox] -and -not [string]::IsNullOrWhiteSpace($TitleElement.Text)) {
        $DefaultTitle = if ($Target.Tag -is [hashtable] -and $Target.Tag.ContainsKey('OriginalTitle') -and -not [string]::IsNullOrWhiteSpace($Target.Tag.OriginalTitle)) {
            $Target.Tag.OriginalTitle
        }
        else {
            $Type = Get-WrapperTargetType -Wrapper $Target
            if ($Type -is [type]) { $Type.Name.TrimEnd('[]') } else { $null }
        }

        if (-not $DefaultTitle -or $TitleElement.Text -ne $DefaultTitle) {
            return $TitleElement.Text
        }
    }

    # 2. Check ActiveQuickSet in Tag
    if ($Target.Tag -is [hashtable] -and $Target.Tag.ContainsKey('ActiveQuickSet') -and -not [string]::IsNullOrWhiteSpace($Target.Tag.ActiveQuickSet)) {
        return $Target.Tag.ActiveQuickSet
    }

    # 3. Check Badge tooltip if present
    $BadgeName = "$($Target.Name)_$QuickSetBadgeNameSuffix"
    $Menu = Get-WrapperMenu -Wrapper $Target
    if ($Menu) {
        $ExistingBadge = Resolve-TargetElement (Find-ObjectWhere -Object ([ref]$Menu) -FindWhere { $_.Name -eq $BadgeName } -FindMax 1)
        if ($ExistingBadge -and -not [string]::IsNullOrWhiteSpace($ExistingBadge.ToolTip)) {
            return $ExistingBadge.ToolTip
        }
    }

    Stop-FunctionMeasurement -FunctionName "Get-WrapperDisplayName"
    return $null
} # END function Get-WrapperDisplayName

function Set-WrapperDisplayName {
    param(
        [Parameter(Mandatory)]$Wrapper,
        [string]$DisplayName
    )
    Start-FunctionMeasurement -FunctionName 'Set-WrapperDisplayName'
    $Target = Resolve-TargetElement $Wrapper
    if (-not $Target) { return }

    $TitleElement = Get-WrapperHeaderTitleElement $Target
    $CanUpdateTitle = ($TitleElement -is [System.Windows.Controls.TextBox] -and -not $TitleElement.IsReadOnly) -or ($TitleElement -is [System.Windows.Controls.TextBlock])

    if (-not [string]::IsNullOrWhiteSpace($DisplayName)) {
        if (-not ($Target.Tag -is [hashtable])) { $Target.Tag = @{} }
        $Target.Tag.ActiveQuickSet = $DisplayName

        if ($CanUpdateTitle) {
            if (-not $Target.Tag.ContainsKey('OriginalTitle')) {
                $Target.Tag.OriginalTitle = $TitleElement.Text
            }
            $TitleElement.Text = $DisplayName
        }

        Update-QuickSetBadge -Wrapper $Target -DisplayName $DisplayName

        $QSMenu = Resolve-TargetElement (Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -like "*$QuickSetMenuNameSuffix" } -FindMax 1)
        if ($QSMenu) {
            Update-QuickSetSubMenu -QuickSetMenuItem $QSMenu -Wrapper $Target
        }
    }
    else {
        if ($CanUpdateTitle -and $Target.Tag -is [hashtable] -and $Target.Tag.ContainsKey('OriginalTitle') -and -not [string]::IsNullOrWhiteSpace($Target.Tag.OriginalTitle)) {
            $TitleElement.Text = $Target.Tag.OriginalTitle
        }
        if ($Target.Tag -is [hashtable]) {
            $Target.Tag.ActiveQuickSet = $null
        }
        Update-QuickSetBadge -Wrapper $Target -DisplayName $null
    }

    Stop-FunctionMeasurement -FunctionName 'Set-WrapperDisplayName'
} # END function Set-WrapperDisplayName

function Save-QuickSetFile {
    param(
        [Parameter(Mandatory)]$Wrapper,
        [Parameter(Mandatory)][string]$QuickSetName
    )
    Start-FunctionMeasurement -FunctionName "Save-QuickSetFile"
    $TargetWrapper = Resolve-QuickSetWrapper $Wrapper
    if (-not $TargetWrapper) { return $false }

    $SanitizedName = $QuickSetName.Trim() -replace '[\\/:*?"<>|]', '_'
    if ([string]::IsNullOrWhiteSpace($SanitizedName)) { return $false }

    $Type = Get-WrapperTargetType -Wrapper $TargetWrapper
    $TypeDirectory = Get-QuickSetTypeDirectory -Type $Type
    $FilePath = Join-Path $TypeDirectory "$SanitizedName.json"

    $CurrentValue = Get-WrapperQuickSetValue -Wrapper $TargetWrapper
    $JsonText = ConvertTo-Json -InputObject $CurrentValue -Depth 20
    Set-Content -LiteralPath $FilePath -Value $JsonText -Encoding UTF8

    if (-not ($TargetWrapper.Tag -is [hashtable])) { $TargetWrapper.Tag = @{} }
    $TargetWrapper.Tag.ActiveQuickSet = $SanitizedName
    $TargetWrapper.Tag.QuickSetSnapshot = $JsonText
    Update-QuickSetBadge -Wrapper $TargetWrapper -DisplayName $SanitizedName
    Clear-FormItemModificationIndicators

    Stop-FunctionMeasurement -FunctionName "Save-QuickSetFile"
    return $true
} # END function Save-QuickSetFile

function Get-WrapperQuickSetValue {
    param(
        [Parameter(Mandatory)]$Wrapper,
        [switch]$ValuesOnly
    )
    Start-FunctionMeasurement -FunctionName "Get-WrapperQuickSetValue"
    $Target = Resolve-QuickSetWrapper $Wrapper
    if (-not $Target) { return $null }

    $Tag = if ($Target.Tag -is [hashtable]) { $Target.Tag } else { @{} }

    # -DepthMax 0 with this DepthWhere means a search never goes inside a child wrapper
    $StopAtChild = { @($ContentHeaderBorderName, $ContentBorderName) -contains $_.Name }

    $RawValue = $null

    if ($Tag.IsArray) {
        # Array wrapper: one value per item in its own ContentSlot
        $List = [System.Collections.ArrayList]@()
        if ($Tag.ContentSlot) {
            foreach ($Child in @($Tag.ContentSlot.Children)) {
                $ChildValue = Get-WrapperQuickSetValue -Wrapper $Child -ValuesOnly:$ValuesOnly
                [void]$List.Add($ChildValue)
            }
        }
        $RawValue = @($List)
    }
    elseif ($Tag.IsConstruct -and $Tag.Construct) {
        # Construct wrapper: one entry per parameter wrapper in the Construct panel
        $ObjectMap = [ordered]@{}
        foreach ($Child in @($Tag.Construct.Children)) {
            $Title = Find-Title $Child
            $ParamName = if ($Title) { ($Title.Split('-')[0]).Trim() } else { $Child.Name }
            $ObjectMap[$ParamName] = Get-WrapperQuickSetValue -Wrapper $Child -ValuesOnly:$ValuesOnly
        }
        $RawValue = $ObjectMap
    }
    else {
        # Simple wrapper: read its own Content control (or the wrapper is the Content control)
        $Content = if ($Tag.ContainsKey('Content') -and $Tag.Content) { $Tag.Content } elseif ($Target.Name -eq $ContentElementName) { $Target } else {
            Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -eq $ContentElementName } -DepthMax 0 -DepthWhere $StopAtChild -FindMax 1
        }
        if ($Content) {
            $RawValue = (Get-ContentValue -Object $Content)
        }
        else {
            $DateTimePicker = if ($Tag.ContainsKey('CustomDateTimePicker') -and $Tag.CustomDateTimePicker) { $Tag.CustomDateTimePicker } else { Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -eq $CustomDateTimePickerName } -DepthMax 0 -DepthWhere $StopAtChild -FindMax 1 }
            if ($DateTimePicker) {
                $RawValue = (Get-ContentValue -Object $DateTimePicker)
            }
        }
    }

    if (-not $ValuesOnly) {
        $IsArrayItem = Get-IsArrayItem -Wrapper $Target
        $TitleElement = Get-WrapperHeaderTitleElement $Target
        $HasHeader = ($null -ne $TitleElement)
        $SelfLocked = Get-IsElementLockedSelf $Target
        $SelfDisabled = Get-IsElementDisabledSelf $Target
        $SelfMinimizeMaximizeState = Get-WrapperMinimizeMaximizeState $Target
        $SearchState = Get-WrapperSearchState -Wrapper $Target

        if (($IsArrayItem -and $HasHeader) -or $SelfLocked -or $SelfDisabled -or ($null -ne $SelfMinimizeMaximizeState) -or ($null -ne $SearchState)) {
            $Envelope = [ordered]@{}
            if ($IsArrayItem -and $HasHeader) {
                $Envelope['displayName'] = Get-WrapperDisplayName -Wrapper $Target
            }
            if ($null -ne $SelfMinimizeMaximizeState) { $Envelope['isMinimized'] = [bool]$SelfMinimizeMaximizeState }
            if ($SelfLocked) { $Envelope['isLocked'] = $true }
            if ($SelfDisabled) { $Envelope['isDisabled'] = $true }
            if ($null -ne $SearchState) { $Envelope['search'] = $SearchState }
            $Envelope['value'] = $RawValue
            return $Envelope
        }
    }

    # The leading comma stops PowerShell from unrolling an array result
    if ($Tag.IsArray) { return , $RawValue }

    Stop-FunctionMeasurement -FunctionName "Get-WrapperQuickSetValue"
    return $RawValue
} # END function Get-WrapperQuickSetValue

function Set-WrapperQuickSetValue {
    param(
        [Parameter(Mandatory)]$Wrapper,
        $Value,
        [switch]$ValuesOnly
    )
    Start-FunctionMeasurement -FunctionName 'Set-WrapperQuickSetValue'
    $Target = Resolve-QuickSetWrapper $Wrapper
    if (-not $Target) { return }

    if ($ValuesOnly -and (Get-IsElementLockedSelf $Target)) { return }

    $script:SuppressModificationTracking = $true

    $Tag = if ($Target.Tag -is [hashtable]) { $Target.Tag } else { @{} }

    Restore-ElementSearchStyle -Element $Target

    # -DepthMax 0 with this DepthWhere means a search never goes inside a child wrapper
    $StopAtChild = { @($ContentHeaderBorderName, $ContentBorderName) -contains $_.Name }

    $SearchBar = if ($Tag.ContainsKey('SearchBar')) { $Tag.SearchBar } else { Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -like "*$SearchBarNameSuffix" } -DepthMax 0 -DepthWhere $StopAtChild -FindMax 1 }
    if ($SearchBar -and $SearchBar.Visibility -eq 'Visible') {
        Close-SearchBar -ChildElement $SearchBar
    }

    $ActualValue = $Value
    $DesiredLocked = $false
    $DesiredDisabled = $false
    $HasDesiredMinimized = $false
    $DesiredMinimized = $false
    $HasEnvelopeMetadata = $false
    $DesiredSearchData = $null
    $HasDesiredSearch = $false

    if (($Value -is [System.Collections.IDictionary] -or $Value -is [System.Management.Automation.PSObject] -or $Value -is [System.Management.Automation.PSCustomObject]) -and $Value -isnot [array]) {
        $ValueEntry = Get-ObjectPropertyEntryCaseInsensitive -InputObject $Value -PropertyName 'Value'
        $DisplayNameEntry = Get-ObjectPropertyEntryCaseInsensitive -InputObject $Value -PropertyName 'DisplayName'
        $MinimizedEntry = Get-ObjectPropertyEntryCaseInsensitive -InputObject $Value -PropertyName 'IsMinimized'
        $LockedEntry = Get-ObjectPropertyEntryCaseInsensitive -InputObject $Value -PropertyName 'IsLocked'
        $DisabledEntry = Get-ObjectPropertyEntryCaseInsensitive -InputObject $Value -PropertyName 'IsDisabled'
        $SearchEntry = Get-ObjectPropertyEntryCaseInsensitive -InputObject $Value -PropertyName 'Search'

        if ($null -ne $ValueEntry -and ($null -ne $DisplayNameEntry -or $null -ne $MinimizedEntry -or $null -ne $LockedEntry -or $null -ne $DisabledEntry -or $null -ne $SearchEntry)) {
            $HasEnvelopeMetadata = $true
            $ActualValue = $ValueEntry.Value

            if (-not $ValuesOnly) {
                if ($null -ne $DisplayNameEntry) {
                    Set-WrapperDisplayName -Wrapper $Target -DisplayName $DisplayNameEntry.Value
                }
                if ($null -ne $LockedEntry) {
                    $DesiredLocked = [bool]$LockedEntry.Value
                }
                if ($null -ne $DisabledEntry) {
                    $DesiredDisabled = [bool]$DisabledEntry.Value
                }
                if ($null -ne $SearchEntry) {
                    $HasDesiredSearch = $true
                    $DesiredSearchData = $SearchEntry.Value
                }
            }

            if ($null -ne $MinimizedEntry -and $null -ne $MinimizedEntry.Value) {
                $HasDesiredMinimized = $true
                $DesiredMinimized = [bool]$MinimizedEntry.Value
            }
        }
        elseif ($null -ne $DisplayNameEntry -and -not $ValuesOnly) {
            Set-WrapperDisplayName -Wrapper $Target -DisplayName $DisplayNameEntry.Value
        }
    }

    # Unlock control first to permit value updates when applying Full Item
    if (-not $ValuesOnly) {
        Set-TargetLockedState -Target $Target -IsLocked $false
    }

    $Value = $ActualValue

    # Array wrapper: grow/shrink the item list to match, then set each item
    if ($Tag.IsArray) {
        $ContentSlot = $Tag.ContentSlot
        $AddButton = $Tag.AddButton
        if ($ContentSlot -and $AddButton) {
            $List = if ($null -eq $Value) { @() } else { @($Value) }
            $TargetType = if ($Tag.ContainsKey('TargetType') -and $Tag.TargetType) { $Tag.TargetType } elseif ($AddButton.Tag) { [string]$AddButton.Tag.TrimEnd('[]') } else { $Target.DataContext }
            $BaseDepth = if ($Tag.ContainsKey('Depth')) { $Tag.Depth } else { 0 }
            while ($ContentSlot.Children.Count -lt $List.Count) {
                $CountBefore = $ContentSlot.Children.Count
                # Direct construction bypasses routed menu event overhead
                $NewItem = New-TypeContent -WrapperType 'Border' -Type $TargetType -ArrayType 'ArrayItem' -Index $ContentSlot.Children.Count -Depth ($BaseDepth + 1)
                $ContentSlot.AddChild($NewItem) | Out-Null

                # Stop if the Add button didn't add an item, instead of looping forever
                if ($ContentSlot.Children.Count -le $CountBefore) { break }
            }
            while ($ContentSlot.Children.Count -gt $List.Count) {
                $LastChild = $ContentSlot.Children[$ContentSlot.Children.Count - 1]
                $DelButton = Find-ObjectWhere -Object ([ref]$LastChild) -FindWhere { $_.Name -like "*$DeleteButtonNameSuffix" } -FindMax 1
                if ($DelButton) {
                    $ContentSlot.Children.Remove($LastChild)
                }
                else {
                    $ContentSlot.Children.RemoveAt($ContentSlot.Children.Count - 1)
                }
            }
            Reset-ArrayIndexes ([ref]$ContentSlot)

            $SetCount = [Math]::Min($List.Count, $ContentSlot.Children.Count)
            for ($Index = 0; $Index -lt $SetCount; $Index++) {
                Set-WrapperQuickSetValue -Wrapper $ContentSlot.Children[$Index] -Value $List[$Index] -ValuesOnly:$ValuesOnly
            }

            # Dispatcher frame yielding: renders all items onto the screen once after batch population
            [System.Windows.Threading.Dispatcher]::CurrentDispatcher.Invoke([System.Action] {}, [System.Windows.Threading.DispatcherPriority]::Background)

            # Batch array button states and enable confirmation once for the container after all child elements are populated
            Confirm-ArrayEnableButton -Item ([ref]$Target)
            Update-ArrayButtonsState -Wrapper $Target
        }
    }
    elseif ($Tag.IsConstruct -and $Tag.Construct) {
        # Object constructor: recurse on each parameter wrapper
        foreach ($Child in @($Tag.Construct.Children)) {
            $Title = Find-Title $Child
            $ParamName = if ($Title) { ($Title.Split('-')[0]).Trim() } else { $Child.Name }
            $MatchEntry = Get-ObjectPropertyEntryCaseInsensitive -InputObject $Value -PropertyName $ParamName
            if ($null -ne $MatchEntry -and $MatchEntry.Exists) {
                Set-WrapperQuickSetValue -Wrapper $Child -Value $MatchEntry.Value -ValuesOnly:$ValuesOnly
            }
        }
    }
    else {
        # Direct content controls
        $Content = if ($Target.Name -eq $ContentElementName) { $Target }
        elseif ($Tag.ContainsKey('Content') -and $Tag.Content) { $Tag.Content }
        else {
            Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -eq $ContentElementName } -DepthMax 0 -DepthWhere $StopAtChild -FindMax 1
        }
        if ($Content) {
            Restore-ElementSearchStyle -Element $Content

            switch ($Content.GetType().Name) {
                'TextBox' {
                    $Content.Text = if ($null -ne $Value) { [string]$Value } else { '' }
                }
                'ComboBox' {
                    if ($null -ne $Value -and $Value -ne '') {
                        $Content.SelectedItem = $Value
                        if ($null -eq $Content.SelectedItem -and $Content.ItemsSource) {
                            $MatchItem = @($Content.ItemsSource) | Where-Object { $_.ToString() -eq $Value.ToString() } | Select-Object -First 1
                            if ($MatchItem) { $Content.SelectedItem = $MatchItem }
                        }
                    }
                    else {
                        $Content.SelectedItem = $null
                        $Content.Text = ''
                    }
                }
                'PasswordBox' {
                    $Content.Password = if ($null -ne $Value) { [string]$Value } else { '' }
                }
                'RichTextBox' {
                    Set-RichTextBoxText -RichTextBox $Content -Text ([string]$Value)
                }
            }
        }
        else {
            $DateTimePicker = if ($Tag.ContainsKey('CustomDateTimePicker') -and $Tag.CustomDateTimePicker) { $Tag.CustomDateTimePicker }
            else {
                Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -eq $CustomDateTimePickerName } -DepthMax 0 -DepthWhere $StopAtChild -FindMax 1
            }
            if ($DateTimePicker) {
                $DateBox = if ($DateTimePicker.Tag -is [hashtable] -and $DateTimePicker.Tag.ContainsKey('DisplayTextBox') -and $DateTimePicker.Tag.DisplayTextBox) {
                    $DateTimePicker.Tag.DisplayTextBox
                }
                else {
                    Find-ObjectWhere -Object ([ref]$DateTimePicker) -FindWhere { $_.Name -eq $ContentDateTimeDisplayTextBoxName } -FindMax 1
                }
                if ($DateBox) {
                    Restore-ElementSearchStyle -Element $DateBox
                    $DateBox.Text = if ($null -ne $Value) { [string]$Value } else { '' }
                }
            }
        }
    }

    if ($HasDesiredMinimized) {
        Set-TargetMinimizeMaximizeState -Target $Target -IsMinimized $DesiredMinimized
    }
    if (-not $ValuesOnly) {
        Set-TargetDisabledState -Target $Target -IsDisabled $DesiredDisabled -SkipParentSync
        Set-TargetLockedState -Target $Target -IsLocked $DesiredLocked
        if ($HasDesiredSearch) {
            Set-WrapperSearchState -Wrapper $Target -SearchData $DesiredSearchData
        }
        else {
            Set-WrapperSearchState -Wrapper $Target -SearchData $null
        }
    }

    $script:SuppressModificationTracking = $false
    Clear-FormItemModificationIndicators

    Stop-FunctionMeasurement -FunctionName 'Set-WrapperQuickSetValue'
} # END function Set-WrapperQuickSetValue

function Clear-WrapperQuickSetValue {
    param([Parameter(Mandatory)]$Wrapper)
    Start-FunctionMeasurement -FunctionName "Clear-WrapperQuickSetValue"
    $Target = Resolve-QuickSetWrapper $Wrapper
    if (-not $Target) { return }

    $Tag = if ($Target.Tag -is [hashtable]) { $Target.Tag } else { @{} }

    if ((Get-IsLocked ([ref]$Target))) { return }

    Restore-ElementSearchStyle -Element $Target

    $StopAtChild = { @($ContentHeaderBorderName, $ContentBorderName) -contains $_.Name }

    $SearchBar = if ($Tag.ContainsKey('SearchBar')) { $Tag.SearchBar } else { Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -like "*$SearchBarNameSuffix" } -DepthMax 0 -DepthWhere $StopAtChild -FindMax 1 }
    if ($SearchBar -and $SearchBar.Visibility -eq 'Visible') {
        Close-SearchBar -ChildElement $SearchBar
    }

    # If Header has a change-able Title that was set by QuickSet, revert it
    $TitleElement = Get-WrapperHeaderTitleElement $Target
    if ($TitleElement -is [System.Windows.Controls.TextBox] -and -not $TitleElement.IsReadOnly) {
        if ($Target.Tag -is [hashtable] -and $Target.Tag.ContainsKey('OriginalTitle') -and -not [string]::IsNullOrWhiteSpace($Target.Tag.OriginalTitle)) {
            $TitleElement.Text = $Target.Tag.OriginalTitle
        }
    }

    if ($Target.Tag -is [hashtable]) {
        $Target.Tag.ActiveQuickSet = $null
    }
    Update-QuickSetBadge -Wrapper $Target -DisplayName $null

    # 1. Array wrapper: remove all array item children from content slot
    $ContentSlot = $Tag.ContentSlot
    if ($Tag.IsArray -and $ContentSlot) {
        Clear-ContentSlotArrayItems -ContentSlot $ContentSlot -ContainerWrapper $Target
        return
    }

    # 2. Object constructor: recurse on each parameter wrapper
    $Construct = if ($Tag.IsConstruct) { $Tag.Construct } else { $null }
    if ($Construct) {
        foreach ($Child in @($Construct.Children)) {
            Clear-WrapperQuickSetValue -Wrapper $Child
        }
        return
    }

    # 3. Direct content controls
    $Content = if ($Target.Name -eq $ContentElementName) { $Target } else {
        Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -eq $ContentElementName } -DepthMax 0 -DepthWhere $StopAtChild -FindMax 1
    }
    if ($Content) {
        if ((Get-IsLocked ([ref]$Content))) { return }
        Clear-SingleContentElement -Element $Content -UseEmptyString
        return
    }

    $DateTimePicker = Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -eq $CustomDateTimePickerName } -DepthMax 0 -DepthWhere $StopAtChild -FindMax 1
    if ($DateTimePicker) {
        if ((Get-IsLocked ([ref]$DateTimePicker))) { return }
        $DateBox = Find-ObjectWhere -Object ([ref]$DateTimePicker) -FindWhere { $_.Name -eq $ContentDateTimeDisplayTextBoxName } -FindMax 1
        if ($DateBox) {
            Clear-SingleContentElement -Element $DateBox -UseEmptyString
        }
        return
    }
    Stop-FunctionMeasurement -FunctionName "Clear-WrapperQuickSetValue"
} # END function Clear-WrapperQuickSetValue

function Set-QuickSetActiveButtonsState {
    param(
        [Parameter(Mandatory)]$QuickSetMenuItem,
        [Parameter(Mandatory)][bool]$IsEnabled
    )
    Start-FunctionMeasurement -FunctionName 'Set-QuickSetActiveButtonsState'
    $QSMenu = Resolve-TargetElement $QuickSetMenuItem
    if (-not $QSMenu) { return }

    $ActiveOnlyButtonSuffixes = @(
        $QuickSetSaveButtonNameSuffix

        $QuickSetRenameButtonNameSuffix
        $QuickSetClearButtonNameSuffix
        $QuickSetCloseButtonNameSuffix
        $QuickSetDeleteButtonNameSuffix
    )

    Set-MenuButtonsEnabledState -Menu $QSMenu -Suffixes $ActiveOnlyButtonSuffixes -IsEnabled $IsEnabled

    Stop-FunctionMeasurement -FunctionName 'Set-QuickSetActiveButtonsState'
} # END function Set-QuickSetActiveButtonsState

function Reset-WrapperQuickSet {
    param(
        [Parameter(Mandatory)]$Wrapper,
        [switch]$SaveCurrentValues,
        $QuickSetMenuItem = $null
    )
    Start-FunctionMeasurement -FunctionName "Reset-WrapperQuickSet"
    $TargetWrapper = Resolve-TargetElement $Wrapper
    if (-not $TargetWrapper) { return }

    if ($SaveCurrentValues) {
        $ActiveName = if ($TargetWrapper.Tag -is [hashtable] -and $TargetWrapper.Tag.ContainsKey('ActiveQuickSet') -and -not [string]::IsNullOrWhiteSpace($TargetWrapper.Tag.ActiveQuickSet)) {
            $TargetWrapper.Tag.ActiveQuickSet
        }
        else { $null }

        if (-not [string]::IsNullOrWhiteSpace($ActiveName)) {
            $null = Save-QuickSetFile -Wrapper $TargetWrapper -QuickSetName $ActiveName
        }
    }

    Clear-WrapperQuickSetValue -Wrapper $TargetWrapper

    if ($TargetWrapper.Tag -is [hashtable] -and $null -ne $TargetWrapper.Tag.ActiveQuickSet) {
        $TargetWrapper.Tag.ActiveQuickSet = $null
        $TargetWrapper.Tag.QuickSetSnapshot = $null
        Update-QuickSetBadge -Wrapper $TargetWrapper -DisplayName $null
    }

    $QSMenu = if ($QuickSetMenuItem) { Resolve-TargetElement $QuickSetMenuItem } else {
        $Menu = Get-WrapperMenu -Wrapper $TargetWrapper
        if ($Menu -and $Menu.Tag -is [hashtable] -and $Menu.Tag.ButtonsByName) {
            $FoundQS = $null
            foreach ($Key in $Menu.Tag.ButtonsByName.Keys) {
                if ($Key -like "*$QuickSetMenuNameSuffix") { $FoundQS = $Menu.Tag.ButtonsByName[$Key]; break }
            }
            if ($FoundQS) { $FoundQS } else { Resolve-TargetElement (Find-ObjectWhere -Object ([ref]$TargetWrapper) -FindWhere { $_.Name -like "*$QuickSetMenuNameSuffix" } -FindMax 1) }
        }
        else {
            Resolve-TargetElement (Find-ObjectWhere -Object ([ref]$TargetWrapper) -FindWhere { $_.Name -like "*$QuickSetMenuNameSuffix" } -FindMax 1)
        }
    }
    if ($QSMenu) {
        Set-QuickSetActiveButtonsState -QuickSetMenuItem $QSMenu -IsEnabled $false
        Update-QuickSetSubMenu -QuickSetMenuItem $QSMenu -Wrapper $TargetWrapper
    }
    Stop-FunctionMeasurement -FunctionName "Reset-WrapperQuickSet"
} # END function Reset-WrapperQuickSet

function Get-WrapperQuickSetSnapshot {
    param([Parameter(Mandatory)]$Wrapper)
    Start-FunctionMeasurement -FunctionName "Get-WrapperQuickSetSnapshot"
    $Target = Resolve-QuickSetWrapper $Wrapper
    if (-not $Target) { return $null }
    $CurrentValue = Get-WrapperQuickSetValue -Wrapper $Target
    $Snapshot = ConvertTo-Json -InputObject $CurrentValue -Depth 20
    Stop-FunctionMeasurement -FunctionName "Get-WrapperQuickSetSnapshot"
    return $Snapshot
} # END function Get-WrapperQuickSetSnapshot

function Test-QuickSetValueNotEmpty {
    param($Value)
    if ($null -eq $Value) { return $false }
    if ($Value -is [string]) {
        return (-not [string]::IsNullOrWhiteSpace($Value))
    }
    if ($Value -is [System.Collections.IDictionary]) {
        foreach ($Key in $Value.Keys) {
            if (Test-QuickSetValueNotEmpty -Value $Value[$Key]) { return $true }
        }
        return $false
    }
    if ($Value -is [System.Collections.IEnumerable] -and -not ($Value -is [string])) {
        $Items = @($Value)
        if ($Items.Count -eq 0) { return $false }
        foreach ($Item in $Items) {
            if (Test-QuickSetValueNotEmpty -Value $Item) { return $true }
        }
        return $false
    }
    return $true
} # END function Test-QuickSetValueNotEmpty

function Test-WrapperHasQuickSetValue {
    param([Parameter(Mandatory)]$Wrapper)
    Start-FunctionMeasurement -FunctionName "Test-WrapperHasQuickSetValue"
    $Target = Resolve-QuickSetWrapper $Wrapper
    if (-not $Target) { return $false }
    $Value = Get-WrapperQuickSetValue -Wrapper $Target -ValuesOnly
    $HasValue = Test-QuickSetValueNotEmpty -Value $Value
    Stop-FunctionMeasurement -FunctionName "Test-WrapperHasQuickSetValue"
    return $HasValue
} # END function Test-WrapperHasQuickSetValue

function Test-IsActiveQuickSetWrapper {
    param($Element)
    Start-FunctionMeasurement -FunctionName "Test-IsActiveQuickSetWrapper"
    if ($null -eq $Element) {
        Stop-FunctionMeasurement -FunctionName "Test-IsActiveQuickSetWrapper"
        return $false
    }
    $Tag = $Element.Tag
    if (-not ($Tag -is [hashtable])) {
        Stop-FunctionMeasurement -FunctionName "Test-IsActiveQuickSetWrapper"
        return $false
    }
    if (-not $Tag.ContainsKey('IsArray')) {
        Stop-FunctionMeasurement -FunctionName "Test-IsActiveQuickSetWrapper"
        return $false
    }
    $ActiveName = $Tag['ActiveQuickSet']
    if ([string]::IsNullOrWhiteSpace($ActiveName)) {
        Stop-FunctionMeasurement -FunctionName "Test-IsActiveQuickSetWrapper"
        return $false
    }

    if (-not [string]::IsNullOrWhiteSpace($Tag['QuickSetSnapshot'])) {
        Stop-FunctionMeasurement -FunctionName "Test-IsActiveQuickSetWrapper"
        return $true
    }

    $Type = Get-WrapperTargetType -Wrapper $Element
    $TypeDirectory = Get-QuickSetTypeDirectory -Type $Type
    $FilePath = Join-Path $TypeDirectory "$ActiveName.json"
    $IsActive = (Test-Path -LiteralPath $FilePath)
    Stop-FunctionMeasurement -FunctionName "Test-IsActiveQuickSetWrapper"
    return $IsActive
} # END function Test-IsActiveQuickSetWrapper

function Test-IsWrapperQuickSetModified {
    param([Parameter(Mandatory)]$Wrapper)
    Start-FunctionMeasurement -FunctionName "Test-IsWrapperQuickSetModified"
    $Target = Resolve-QuickSetWrapper $Wrapper
    if (-not $Target) { return $false }

    $Tag = $Target.Tag
    if (-not ($Tag -is [hashtable])) { return $false }

    $ActiveName = $Tag['ActiveQuickSet']
    if ([string]::IsNullOrWhiteSpace($ActiveName)) {
        Stop-FunctionMeasurement -FunctionName "Test-IsWrapperQuickSetModified"
        return $false
    }

    $CurrentSnapshot = Get-WrapperQuickSetSnapshot -Wrapper $Target

    if (-not [string]::IsNullOrWhiteSpace($Tag['QuickSetSnapshot'])) {
        $IsModified = ($CurrentSnapshot -ne $Tag['QuickSetSnapshot'])
        Stop-FunctionMeasurement -FunctionName "Test-IsWrapperQuickSetModified"
        return $IsModified
    }

    $Type = Get-WrapperTargetType -Wrapper $Target
    $TypeDirectory = Get-QuickSetTypeDirectory -Type $Type
    $FilePath = Join-Path $TypeDirectory "$ActiveName.json"
    if (Test-Path -LiteralPath $FilePath) {
        $DiskRaw = Get-Content -LiteralPath $FilePath -Raw -Encoding UTF8
        $DiskNormalized = try { ConvertTo-Json -InputObject ($DiskRaw | ConvertFrom-Json) -Depth 20 } catch { $DiskRaw }
        $IsModified = ($CurrentSnapshot -ne $DiskNormalized)
        Stop-FunctionMeasurement -FunctionName "Test-IsWrapperQuickSetModified"
        return $IsModified
    }

    Stop-FunctionMeasurement -FunctionName "Test-IsWrapperQuickSetModified"
    return $false
} # END function Test-IsWrapperQuickSetModified

function Get-ActiveQuickSetWrappers {
    param([Parameter(Mandatory)]$Window)
    Start-FunctionMeasurement -FunctionName "Get-ActiveQuickSetWrappers"
    $FoundWrappers = [System.Collections.ArrayList]@()
    $AllWrappers = Find-ObjectWhere -Object ([ref]$Window) -FindWhere {
        Test-IsActiveQuickSetWrapper $_
    }
    if ($AllWrappers) {
        foreach ($Wrapper in @($AllWrappers)) {
            $Resolved = Resolve-TargetElement $Wrapper
            if ($Resolved -and -not $FoundWrappers.Contains($Resolved)) {
                [void]$FoundWrappers.Add($Resolved)
            }
        }
    }
    Stop-FunctionMeasurement -FunctionName "Get-ActiveQuickSetWrappers"
    return @($FoundWrappers)
} # END function Get-ActiveQuickSetWrappers

function Get-ModifiedQuickSetWrappers {
    param([Parameter(Mandatory)]$Window)
    Start-FunctionMeasurement -FunctionName "Get-ModifiedQuickSetWrappers"
    $FoundWrappers = [System.Collections.ArrayList]@()
    $ActiveWrappers = Get-ActiveQuickSetWrappers -Window $Window
    if ($ActiveWrappers) {
        foreach ($Wrapper in $ActiveWrappers) {
            if (Test-IsWrapperQuickSetModified -Wrapper $Wrapper) {
                [void]$FoundWrappers.Add($Wrapper)
            }
        }
    }
    Stop-FunctionMeasurement -FunctionName "Get-ModifiedQuickSetWrappers"
    return @($FoundWrappers)
} # END function Get-ModifiedQuickSetWrappers

function Invoke-ExistingBadgeClick {
    param($Sender, $EventArgs)
    Start-FunctionMeasurement -FunctionName 'Invoke-ExistingBadgeClick'
    if ($EventArgs) { $EventArgs.Handled = $true }
    try {
        $TargetWrapper = if ($Sender.Tag) { $Sender.Tag } else { Get-QuickSetWrapper $Sender }
        if (-not $TargetWrapper) { return }
        Reset-WrapperQuickSet -Wrapper $TargetWrapper -SaveCurrentValues
    }
    catch {
        Show-QuickSetErrorMessageBox -Action 'saving' -ErrorRecord $_
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-ExistingBadgeClick'
} # END function Invoke-ExistingBadgeClick

function Update-QuickSetBadge {
    param(
        [Parameter(Mandatory)]$Wrapper,
        [string]$DisplayName
    )
    Start-FunctionMeasurement -FunctionName 'Update-QuickSetBadge'
    $Target = Resolve-TargetElement $Wrapper
    if (-not $Target) { return }

    $Menu = Get-WrapperMenu -Wrapper $Target
    if (-not $Menu) { return }

    $BadgeName = "$($Target.Name)_$QuickSetBadgeNameSuffix"
    $ExistingBadge = Resolve-TargetElement (Find-ObjectWhere -Object ([ref]$Menu) -FindWhere { $_.Name -eq $BadgeName } -FindMax 1)

    if ([string]::IsNullOrWhiteSpace($DisplayName)) {
        if ($ExistingBadge) {
            $Menu.Items.Remove($ExistingBadge) | Out-Null
        }
        return
    }

    if (-not $ExistingBadge) {
        $ExistingBadge = New-BaseMenuItem @{
            Name            = $BadgeName
            Header          = $QuickSetIcon
            ToolTip         = $DisplayName
            Foreground      = $ControlForegroundLightColor
            Background      = $ButtonPrimaryBackgroundColor
            BorderBrush     = $ButtonPrimaryBorderBrush
            BorderThickness = 1
            FontWeight      = 'Bold'
            FontSize        = 10
            Padding         = '4,1,4,1'
            Margin          = '2,0,2,0'
            Cursor          = 'Hand'
        }
        $ExistingBadge.Tag = $Target

        $ExistingBadge.Add_Click({ param($Sender, $EventArgs) Invoke-ExistingBadgeClick $Sender $EventArgs })

        $Menu.Items.Insert(0, $ExistingBadge) | Out-Null
    }
    else {
        $ExistingBadge.Header = $QuickSetIcon
        $ExistingBadge.ToolTip = $DisplayName
        $ExistingBadge.Tag = $Target
        $ExistingBadge.Visibility = 'Visible'
        if ($Menu.Items.IndexOf($ExistingBadge) -ne 0) {
            $Menu.Items.Remove($ExistingBadge) | Out-Null
            $Menu.Items.Insert(0, $ExistingBadge) | Out-Null
        }
    }

    Stop-FunctionMeasurement -FunctionName 'Update-QuickSetBadge'
} # END function Update-QuickSetBadge

function Invoke-QuickSetSetItemClick {
    param($Sender, $EventArgs, $TargetWrapper, $TargetFile, $TargetName, $CurrentQuickSetMenu)
    Start-FunctionMeasurement -FunctionName 'Invoke-QuickSetSetItemClick'
    try {
        $MenuToUpdate = if ($CurrentQuickSetMenu) { $CurrentQuickSetMenu } else { Get-QuickSetMenuFromSender $Sender }
        $WrapperToUpdate = if ($TargetWrapper) { $TargetWrapper } else { Get-QuickSetWrapper $Sender }
        if (-not $WrapperToUpdate) { return }

        $RawJson = Get-Content -LiteralPath $TargetFile -Raw -Encoding UTF8
        $LoadedValue = try { $RawJson | ConvertFrom-Json } catch { $RawJson }
        Set-WrapperQuickSetValue -Wrapper $WrapperToUpdate -Value $LoadedValue

        if (-not ($WrapperToUpdate.Tag -is [hashtable])) { $WrapperToUpdate.Tag = @{} }
        $WrapperToUpdate.Tag.ActiveQuickSet = $TargetName
        $CurrentValue = Get-WrapperQuickSetValue -Wrapper $WrapperToUpdate
        $WrapperToUpdate.Tag.QuickSetSnapshot = (ConvertTo-Json -InputObject $CurrentValue -Depth 20)
        Update-QuickSetBadge -Wrapper $WrapperToUpdate -DisplayName $TargetName

        if ($MenuToUpdate) {
            Set-QuickSetActiveButtonsState -QuickSetMenuItem $MenuToUpdate -IsEnabled $true
            Update-QuickSetSubMenu -QuickSetMenuItem $MenuToUpdate -Wrapper $WrapperToUpdate
        }
    }
    catch {
        Show-QuickSetErrorMessageBox -Action 'loading' -ErrorRecord $_
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-QuickSetSetItemClick'
} # END function Invoke-QuickSetSetItemClick

function Update-QuickSetSubMenu {
    param(
        [Parameter(Mandatory)]$QuickSetMenuItem,
        [Parameter(Mandatory)]$Wrapper
    )
    Start-FunctionMeasurement -FunctionName 'Update-QuickSetSubMenu'
    $TargetWrapper = Resolve-TargetElement $Wrapper
    if (-not $TargetWrapper) { return }

    $QSMenu = Resolve-TargetElement $QuickSetMenuItem
    if (-not $QSMenu) { return }

    $SetMenu = Find-ObjectWhere -Object ([ref]$QSMenu) -FindWhere { $_.Name -like "*_$QuickSetSetMenuNameSuffix" } -FindMax 1
    if ($SetMenu -is [array]) { $SetMenu = $SetMenu[0] }
    if (-not $SetMenu -or $SetMenu.IsSubmenuOpen) { return }

    $Type = Get-WrapperTargetType -Wrapper $TargetWrapper
    $TypeDirectory = Get-QuickSetTypeDirectory -Type $Type

    $Files = @(Get-ChildItem -LiteralPath $TypeDirectory -Filter "*.json" -File -ErrorAction SilentlyContinue | Sort-Object Name)
    $SetMenu.Items.Clear()

    if ($Files.Count -eq 0) {
        $NoItems = New-BaseMenuItem @{
            Header        = '(No sets found)'
            IsEnabled     = $false
            FlowDirection = 'LeftToRight'
        }
        $SetMenu.Items.Add($NoItems) | Out-Null
        return
    }

    $ActiveSet = if ($TargetWrapper.Tag -is [hashtable] -and $TargetWrapper.Tag.ContainsKey('ActiveQuickSet')) {
        $TargetWrapper.Tag.ActiveQuickSet
    }
    else { $null }

    :files foreach ($File in $Files) {
        $DisplayName = $File.BaseName
        $IsActive = ($DisplayName -eq $ActiveSet)

        $SetItem = New-BaseMenuItem @{
            Header        = $DisplayName
            Icon          = if ($IsActive) { '✓' } else { $null }
            ToolTip       = $File.FullName
            FlowDirection = 'LeftToRight'
        }
        if ($IsActive) {
            $SetItem.FontWeight = 'Bold'
            $SetItem.Foreground = $PresetActiveHighlightColor
        }

        $TargetFile = $File.FullName
        $TargetName = $DisplayName
        $CurrentQuickSetMenu = $QSMenu
        $SetItem.Add_Click(({ param($Sender, $EventArgs) Invoke-QuickSetSetItemClick $Sender $EventArgs $TargetWrapper $TargetFile $TargetName $CurrentQuickSetMenu }).GetNewClosure())

        $SetMenu.Items.Add($SetItem) | Out-Null
    } # files foreach

    Stop-FunctionMeasurement -FunctionName 'Update-QuickSetSubMenu'
} # END function Update-QuickSetSubMenu

#endregion #4 QuickSet

#region #4 Search

function Restore-ElementSearchStyle {
    param(
        [Parameter(Mandatory)]$Element
    )
    Start-FunctionMeasurement -FunctionName "Restore-ElementSearchStyle"
    $Target = Resolve-TargetElement $Element
    if (-not $Target -or [string]::IsNullOrEmpty($Target.Uid)) { return }
    if (-not $SearchOriginalStyles.ContainsKey($Target.Uid)) { return }

    $Entry = $SearchOriginalStyles[$Target.Uid]
    if ($Entry.Type -eq 'TextBlock') {
        $Target.Background = $Entry.Background
        $Target.Foreground = $Entry.Foreground
        $Target.FontWeight = $Entry.FontWeight
    }
    elseif ($Entry.Type -eq 'RichTextBox') {
        $Target.BorderBrush = $Entry.BorderBrush
        $Target.BorderThickness = $Entry.BorderThickness
        if ($null -ne $Entry.OriginalText) {
            Set-RichTextBoxText -RichTextBox $Target -Text $Entry.OriginalText
        }
    }
    else {
        $Target.BorderBrush = $Entry.BorderBrush
        $Target.BorderThickness = $Entry.BorderThickness
    }
    $SearchOriginalStyles.Remove($Target.Uid)
    Stop-FunctionMeasurement -FunctionName "Restore-ElementSearchStyle"
} # END function Restore-ElementSearchStyle

function Resolve-SearchBar {
    param(
        [Parameter(Mandatory)]$ChildElement
    )
    Start-FunctionMeasurement -FunctionName "Resolve-SearchBar"
    $Target = Resolve-TargetElement $ChildElement
    if (-not $Target) { return $null }
    if ($Target.Name -like "*$SearchBarNameSuffix") { return $Target }

    $Current = $Target.Parent
    while ($null -ne $Current) {
        if ($Current.Name -like "*$SearchBarNameSuffix") {
            Stop-FunctionMeasurement -FunctionName "Resolve-SearchBar"
            return $Current
        }
        $Current = $Current.Parent
    }

    $Found = Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -like "*$SearchBarNameSuffix" } -DigProperties 'Parent' -FindMax 1
    if ($Found -is [array]) { return $Found[0] }
    Stop-FunctionMeasurement -FunctionName "Resolve-SearchBar"
    return $Found
} # END function Resolve-SearchBar

function Get-SearchBarInput {
    param([Parameter(Mandatory)]$SearchBar)
    Start-FunctionMeasurement -FunctionName "Get-SearchBarInput"
    $Bar = Resolve-SearchBar $SearchBar
    if (-not $Bar) {
        Stop-FunctionMeasurement -FunctionName "Get-SearchBarInput"
        return $null
    }

    if ($Bar.Tag -is [hashtable] -and $Bar.Tag.ContainsKey('SearchInput') -and $Bar.Tag.SearchInput) {
        Stop-FunctionMeasurement -FunctionName "Get-SearchBarInput"
        return $Bar.Tag.SearchInput
    }

    $InputBox = Find-ObjectWhere -Object ([ref]$Bar) -FindWhere { $_.Name -like "*$SearchInputNameSuffix" } -FindMax 1
    if ($InputBox -and ($Bar.Tag -is [hashtable])) {
        $Bar.Tag.SearchInput = $InputBox
    }

    Stop-FunctionMeasurement -FunctionName "Get-SearchBarInput"
    return $InputBox
} # END function Get-SearchBarInput

function Expand-ElementParents {
    param([Parameter(Mandatory)]$Element)
    Start-FunctionMeasurement -FunctionName "Expand-ElementParents"
    $Current = $Element
    while ($Current -and $Current -ne $BaseWindow) {
        $Parent = $Current.Parent
        if (-not $Parent) { break }

        if ($Parent.Name -eq $ContentSlotElementName -and $Parent.Visibility -ne 'Visible') {
            $HeaderBorder = Get-ParentWrapperBorder -Element $Parent
            $MinimizeMaximizeButton = if ($HeaderBorder) { Resolve-TargetElement (Find-ObjectWhere -Object ([ref]$HeaderBorder) -FindWhere { $_.Name -eq $MinimizeMaximizeButtonName } -FindMax 1) } else { $null }
            if ($MinimizeMaximizeButton) {
                Set-ContentSlotCollapseState -ContentSlotElement $Parent -MinimizeMaximizeButton $MinimizeMaximizeButton -ContentHeaderBorder $HeaderBorder -Collapse $false
            }
            else {
                $Parent.Visibility = 'Visible'
            }
        }
        $Current = $Parent
    }
    Stop-FunctionMeasurement -FunctionName "Expand-ElementParents"
} # END function Expand-ElementParents

function Set-BorderHighlight {
    param(
        [Parameter(Mandatory)]$Target,
        [ValidateSet('Match', 'Active')][string]$HighlightType = 'Match'
    )
    Start-FunctionMeasurement -FunctionName 'Set-BorderHighlight'
    if (-not $Target) { return }

    if ([string]::IsNullOrEmpty($Target.Uid)) {
        $Target.Uid = [guid]::NewGuid().ToString()
    }

    if (-not $SearchOriginalStyles.ContainsKey($Target.Uid)) {
        $SearchOriginalStyles[$Target.Uid] = @{
            Element         = $Target
            Type            = 'Control'
            BorderBrush     = $Target.BorderBrush
            BorderThickness = $Target.BorderThickness
        }
    }

    $BrushConverter = [System.Windows.Media.BrushConverter]::new()
    if ($HighlightType -eq 'Active') {
        $Target.BorderBrush = $BrushConverter.ConvertFromString($SearchActiveHighlightColor)
        $Target.BorderThickness = [System.Windows.Thickness]::new($SearchActiveBorderThickness)
    }
    else {
        $Target.BorderBrush = $BrushConverter.ConvertFromString($SearchMatchHighlightColor)
        $Target.BorderThickness = [System.Windows.Thickness]::new($SearchMatchBorderThickness)
    }

    Stop-FunctionMeasurement -FunctionName 'Set-BorderHighlight'
} # END function Set-BorderHighlight

function Set-ElementHighlight {
    param(
        [Parameter(Mandatory)][ref]$Element,
        [ValidateSet('Match', 'Active')][string]$HighlightType = 'Match',
        [string]$Query = '',
        [Alias('CompiledRegex')][regex]$CompiledRegularExpression = $null
    )
    Start-FunctionMeasurement -FunctionName 'Set-ElementHighlight'
    $Target = Resolve-TargetElement $Element
    if (-not $Target) { return }

    if ([string]::IsNullOrEmpty($Target.Uid)) {
        $Target.Uid = [guid]::NewGuid().ToString()
    }

    # Expand any collapsed parent container so this item is visible
    Expand-ElementParents -Element $Target

    $BrushConverter = [System.Windows.Media.BrushConverter]::new()
    $ShouldHighlightParentBorder = $false

    if ($Target -is [System.Windows.Controls.TextBlock]) {
        if (-not $SearchOriginalStyles.ContainsKey($Target.Uid)) {
            $SearchOriginalStyles[$Target.Uid] = @{
                Element    = $Target
                Type       = 'TextBlock'
                Background = $Target.Background
                Foreground = $Target.Foreground
                FontWeight = $Target.FontWeight
            }
        }

        if ($HighlightType -eq 'Active') {
            $Target.Background = $BrushConverter.ConvertFromString($SearchActiveHighlightColor)
            $Target.Foreground = $BrushConverter.ConvertFromString($SearchActiveTextColor)
            $Target.FontWeight = [System.Windows.FontWeights]::Bold
        }
        else {
            $Target.Background = $BrushConverter.ConvertFromString($SearchMatchHighlightColor)
            $Target.Foreground = $BrushConverter.ConvertFromString($SearchMatchTextColor)
            $Target.FontWeight = [System.Windows.FontWeights]::Bold
        }

        $ShouldHighlightParentBorder = $true
    }
    elseif ($Target -is [System.Windows.Controls.RichTextBox]) {
        # RichTextBox: Highlight control border AND matching text in document
        if (-not $SearchOriginalStyles.ContainsKey($Target.Uid)) {
            $Range = New-Object System.Windows.Documents.TextRange($Target.Document.ContentStart, $Target.Document.ContentEnd)
            $SearchOriginalStyles[$Target.Uid] = @{
                Element         = $Target
                Type            = 'RichTextBox'
                BorderBrush     = $Target.BorderBrush
                BorderThickness = $Target.BorderThickness
                OriginalText    = $Range.Text.TrimEnd("`r`n")
            }
        }

        Set-BorderHighlight -Target $Target -HighlightType $HighlightType

        $OrigText = $SearchOriginalStyles[$Target.Uid].OriginalText
        if ((-not [string]::IsNullOrEmpty($Query) -or $CompiledRegularExpression) -and -not [string]::IsNullOrEmpty($OrigText)) {
            $BgBrush = if ($HighlightType -eq 'Active') { $BrushConverter.ConvertFromString($SearchActiveHighlightColor) } else { $BrushConverter.ConvertFromString($SearchMatchHighlightColor) }
            $FgBrush = if ($HighlightType -eq 'Active') { $BrushConverter.ConvertFromString($SearchActiveTextColor) } else { $BrushConverter.ConvertFromString($SearchMatchTextColor) }

            $Paragraph = New-Object System.Windows.Documents.Paragraph
            $Paragraph.Margin = [System.Windows.Thickness]::new(0)

            $CurrentIndex = 0
            if ($CompiledRegularExpression) {
                $RMatches = $CompiledRegularExpression.Matches($OrigText)
                foreach ($RMatch in $RMatches) {
                    if ($RMatch.Length -eq 0) { continue }
                    if ($RMatch.Index -ge $CurrentIndex) {
                        if ($RMatch.Index -gt $CurrentIndex) {
                            $Before = $OrigText.Substring($CurrentIndex, $RMatch.Index - $CurrentIndex)
                            $Paragraph.Inlines.Add((New-Object System.Windows.Documents.Run($Before))) | Out-Null
                        }
                        $MatchedText = $RMatch.Value
                        $MatchedRun = New-Object System.Windows.Documents.Run($MatchedText)
                        $MatchedRun.Background = $BgBrush
                        $MatchedRun.Foreground = $FgBrush
                        $MatchedRun.FontWeight = [System.Windows.FontWeights]::Bold
                        $Paragraph.Inlines.Add($MatchedRun) | Out-Null
                        $CurrentIndex = $RMatch.Index + $RMatch.Length
                    }
                }
                if ($CurrentIndex -lt $OrigText.Length) {
                    $Remaining = $OrigText.Substring($CurrentIndex)
                    $Paragraph.Inlines.Add((New-Object System.Windows.Documents.Run($Remaining))) | Out-Null
                }
            }
            else {
                $QueryLen = $Query.Length
                while ($CurrentIndex -lt $OrigText.Length) {
                    $MatchIndex = $OrigText.IndexOf($Query, $CurrentIndex, [System.StringComparison]::CurrentCultureIgnoreCase)
                    if ($MatchIndex -eq -1) {
                        $Remaining = $OrigText.Substring($CurrentIndex)
                        $Paragraph.Inlines.Add((New-Object System.Windows.Documents.Run($Remaining))) | Out-Null
                        break
                    }

                    if ($MatchIndex -gt $CurrentIndex) {
                        $Before = $OrigText.Substring($CurrentIndex, $MatchIndex - $CurrentIndex)
                        $Paragraph.Inlines.Add((New-Object System.Windows.Documents.Run($Before))) | Out-Null
                    }

                    $MatchedText = $OrigText.Substring($MatchIndex, $QueryLen)
                    $MatchedRun = New-Object System.Windows.Documents.Run($MatchedText)
                    $MatchedRun.Background = $BgBrush
                    $MatchedRun.Foreground = $FgBrush
                    $MatchedRun.FontWeight = [System.Windows.FontWeights]::Bold
                    $Paragraph.Inlines.Add($MatchedRun) | Out-Null

                    $CurrentIndex = $MatchIndex + $QueryLen
                }
            }

            $Target.Document.Blocks.Clear()
            $Target.Document.Blocks.Add($Paragraph)
        }

        $ShouldHighlightParentBorder = $true
    }
    else {
        Set-BorderHighlight -Target $Target -HighlightType $HighlightType
        if ($Target.Name -eq $ContentElementName -or $Target.Name -eq $ContentDateTimeDisplayTextBoxName) {
            $ShouldHighlightParentBorder = $true
        }
    }

    if ($ShouldHighlightParentBorder) {
        $ParentFieldBorder = Get-ParentWrapperBorder -Element $Target
        if ($ParentFieldBorder) {
            Set-BorderHighlight -Target $ParentFieldBorder -HighlightType $HighlightType
        }
    }

    Stop-FunctionMeasurement -FunctionName 'Set-ElementHighlight'
} # END function Set-ElementHighlight

function Reset-ElementHighlight {
    param([Parameter(Mandatory)][ref]$Element)
    Start-FunctionMeasurement -FunctionName "Reset-ElementHighlight"
    $Target = Resolve-TargetElement $Element
    if (-not $Target) { return }

    Restore-ElementSearchStyle -Element $Target

    # Reset parent field border if it was highlighted
    $ParentFieldBorder = Get-ParentWrapperBorder -Element $Target
    if ($ParentFieldBorder) {
        Restore-ElementSearchStyle -Element $ParentFieldBorder
    }
    Stop-FunctionMeasurement -FunctionName "Reset-ElementHighlight"
} # END function Reset-ElementHighlight

function Test-ElementMatchesQuery {
    param(
        [Parameter(Mandatory)]$Element,
        [Parameter(Mandatory)][string]$Query,
        [Alias('CompiledRegex')][regex]$CompiledRegularExpression = $null
    )
    Start-FunctionMeasurement -FunctionName "Test-ElementMatchesQuery"
    if ([string]::IsNullOrWhiteSpace($Query) -and $null -eq $CompiledRegularExpression) { return $false }

    $TestString = {
        param($Text)
        if ([string]::IsNullOrEmpty($Text)) { return $false }
        if ($CompiledRegularExpression) {
            return $CompiledRegularExpression.IsMatch($Text)
        }
        else {
            return ($Text.IndexOf($Query, [System.StringComparison]::CurrentCultureIgnoreCase) -ge 0)
        }
    }

    $MatchedParts = [System.Collections.ArrayList]@()

    # Unified single-pass match across all search candidates inside element
    $AllItemsToTest = [System.Collections.ArrayList]@()
    [void]$AllItemsToTest.Add($Element)
    $CandidateElements = Find-ObjectWhere -Object ([ref]$Element) -FindWhere {
        $_.Name -eq $ContentHeaderTitleValueName -or
        $_.Name -eq $ContentHeaderDescriptionValueName -or
        $_.Name -eq $ContentElementName -or
        $_.Name -eq $CustomDateTimePickerName -or
        $_.Name -like "*$IndexBoxNameSuffix"
    }
    if ($CandidateElements) {
        foreach ($Candidate in $CandidateElements) {
            [void]$AllItemsToTest.Add($Candidate)
        }
    }

    foreach ($Item in $AllItemsToTest) {
        $ItemName = $Item.Name
        if ($ItemName -eq $ContentHeaderTitleValueName) {
            if (& $TestString $Item.Text) {
                [void]$MatchedParts.Add($Item)
            }
        }
        elseif ($ItemName -eq $ContentHeaderDescriptionValueName) {
            if (& $TestString $Item.Text) {
                [void]$MatchedParts.Add($Item)
            }
        }
        elseif ($ItemName -eq $ContentElementName) {
            $Value = Get-ContentValue $Item
            if ($null -ne $Value) {
                $StringValue = "$Value"
                if (& $TestString $StringValue) {
                    [void]$MatchedParts.Add($Item)
                }
            }
            if ($Item -is [System.Windows.Controls.ComboBox] -and $Item.ItemsSource) {
                foreach ($Option in $Item.ItemsSource) {
                    if ($Option -and (& $TestString "$Option")) {
                        if (-not $MatchedParts.Contains($Item)) {
                            [void]$MatchedParts.Add($Item)
                        }
                        break
                    }
                }
            }
        }
        elseif ($ItemName -eq $CustomDateTimePickerName) {
            $DateBox = if ($Item.Tag -is [hashtable] -and $Item.Tag.ContainsKey('DisplayTextBox') -and $Item.Tag.DisplayTextBox) {
                $Item.Tag.DisplayTextBox
            }
            else {
                Find-ObjectWhere -Object ([ref]$Item) -FindWhere { $_.Name -eq $ContentDateTimeDisplayTextBoxName } -FindMax 1
            }
            if ($DateBox -and (& $TestString $DateBox.Text)) {
                [void]$MatchedParts.Add($DateBox)
            }
        }
        elseif ($ItemName -like "*$IndexBoxNameSuffix") {
            if ($Item.Text) {
                $IVal = $Item.Text.Trim()
                if ($CompiledRegularExpression) {
                    if ($CompiledRegularExpression.IsMatch($IVal)) {
                        [void]$MatchedParts.Add($Item)
                    }
                }
                elseif ($IVal -eq $Query.Trim()) {
                    [void]$MatchedParts.Add($Item)
                }
            }
        }
    }

    if ($MatchedParts.Count -gt 0) {
        return $MatchedParts
    }
    Stop-FunctionMeasurement -FunctionName "Test-ElementMatchesQuery"
    return $null
} # END function Test-ElementMatchesQuery

function Clear-SearchHighlights {
    param([Parameter(Mandatory)][ref]$SearchBar)
    Start-FunctionMeasurement -FunctionName "Clear-SearchHighlights"

    # Clean up all highlighted elements in $SearchOriginalStyles
    if ($SearchOriginalStyles.Count -gt 0) {
        $Uids = @($SearchOriginalStyles.Keys)
        foreach ($UniqueIdentifier in $Uids) {
            $Entry = $SearchOriginalStyles[$UniqueIdentifier]
            if ($Entry -and $Entry.Element) {
                Restore-ElementSearchStyle -Element $Entry.Element
            }
        }
        $SearchOriginalStyles.Clear()
    }

    if ($SearchBar.Value.Tag) {
        if ($SearchBar.Value.Tag.Matches) {
            $SearchBar.Value.Tag.Matches.Clear()
        }
        $SearchBar.Value.Tag.CurrentIndex = -1
        $SearchBar.Value.Tag.Query = ''
        $SearchBar.Value.Tag.CompiledRegex = $null
    }

    $CountBlock = Find-ObjectWhere -Object $SearchBar -FindWhere { $_.Name -like "*$SearchCountNameSuffix" } -FindMax 1
    if ($CountBlock) { $CountBlock.Text = '' }
    Stop-FunctionMeasurement -FunctionName "Clear-SearchHighlights"
} # END function Clear-SearchHighlights

function Close-SearchBar {
    param([Parameter(Mandatory)]$ChildElement)
    Start-FunctionMeasurement -FunctionName "Close-SearchBar"
    $SearchBar = Resolve-SearchBar $ChildElement
    if (-not $SearchBar) { return }

    $ActionsButton = Find-ObjectWhere -Object ([ref]$SearchBar) -FindWhere { $_.Name -like "*$SearchActionsButtonNameSuffix" } -FindMax 1
    if ($ActionsButton -and $ActionsButton.Tag) {
        $ActionsButton.Tag.IsOpen = $false
    }

    # Restore visibility on any filtered items
    $SlotInfo = Get-MatchedSlotItems -ChildElement $SearchBar
    if ($SlotInfo -and $SlotInfo.ContentSlot) {
        foreach ($Child in $SlotInfo.ContentSlot.Children) {
            $Child.Visibility = 'Visible'
        }
    }

    Clear-SearchHighlights -SearchBar ([ref]$SearchBar)
    $SearchBar.Visibility = 'Collapsed'

    $ContentHeaderBorder = Get-ParentWrapperBorder -Element $SearchBar -HeaderOnly
    if ($ContentHeaderBorder) {
        $Menu = Get-WrapperMenu -Wrapper $ContentHeaderBorder
        if ($Menu) {
            Ensure-WrapperActionButtons -Element $ContentHeaderBorder
            $SearchButton = Resolve-TargetElement (Find-ObjectWhere -Object ([ref]$Menu) -FindWhere { $_.Name -like "*$SearchButtonNameSuffix" } -FindMax 1)
            if ($SearchButton) {
                if ($SearchButton.Parent -eq $Menu) {
                    $Menu.Items.Remove($SearchButton)
                }
                elseif ($SearchButton.Parent -and $SearchButton.Parent.Name -eq $MenuName) {
                    $SearchButton.Header = $SearchButtonHeader
                    $SearchButton.Icon = $SearchButtonIcon
                    $SearchButton.ToolTip = $SearchButtonToolTip
                    Move-MenuItemBetweenMenus -Item $SearchButton -Direction 'ToButtonMenu'
                    $SearchButton.Tag = $null
                }
            }
        }
        Detach-UniversalSharedMenu -TargetWrapper $ContentHeaderBorder
    }
    Stop-FunctionMeasurement -FunctionName "Close-SearchBar"
} # END function Close-SearchBar

function Invoke-SearchExecution {
    param([Parameter(Mandatory)]$SearchBox)
    Start-FunctionMeasurement -FunctionName 'Invoke-SearchExecution'

    $SearchBar = Resolve-SearchBar $SearchBox
    if (-not $SearchBar) { return }

    $ContentHeaderBorder = Get-ParentWrapperBorder -Element $SearchBar -HeaderOnly
    if (-not $ContentHeaderBorder) { return }

    $ContentSlot = Get-WrapperContentSlot -Wrapper $ContentHeaderBorder
    if (-not $ContentSlot) { return }

    Clear-SearchHighlights -SearchBar ([ref]$SearchBar)

    $Query = $SearchBox.Text
    $CountBlock = Find-ObjectWhere -Object ([ref]$SearchBar) -FindWhere { $_.Name -like "*$SearchCountNameSuffix" } -FindMax 1

    if ([string]::IsNullOrWhiteSpace($Query)) {
        if ($CountBlock) { $CountBlock.Text = '' }
        return
    }

    $UseRegularExpression = if ($SearchBar.Tag -and $SearchBar.Tag.ContainsKey('UseRegex')) { [bool]$SearchBar.Tag.UseRegex } else { $true }
    $CompiledRegularExpression = $null

    try {
        $RegexOptions = [System.Text.RegularExpressions.RegexOptions]::IgnoreCase
        if ($UseRegularExpression) {
            $CompiledRegularExpression = [regex]::new($Query, $RegexOptions)
        }
        else {
            $CompiledRegularExpression = [regex]::new([regex]::Escape($Query), $RegexOptions)
        }
    }
    catch {
        if ($CountBlock) {
            $CountBlock.Text = 'Invalid regex'
            $CountBlock.Foreground = $SearchErrorTextColor
        }
        return
    }

    $MatchedElements = [System.Collections.ArrayList]@()
    :Children foreach ($Child in @($ContentSlot.Children)) {
        $Matches = Test-ElementMatchesQuery -Element $Child -Query $Query -CompiledRegularExpression $CompiledRegularExpression
        if ($Matches) {
            :Matches foreach ($MatchItem in $Matches) {
                if (-not $MatchedElements.Contains($MatchItem)) {
                    [void]$MatchedElements.Add($MatchItem)
                }
            }
        }
    }

    if ($MatchedElements.Count -eq 0) {
        if ($CountBlock) {
            $CountBlock.Text = '0 / 0'
            $CountBlock.Foreground = $SearchErrorTextColor
        }
        return
    }

    $SearchBar.Tag.Query = $Query
    $SearchBar.Tag.CompiledRegex = $CompiledRegularExpression
    $IsSearchBarVisible = ($SearchBar.Visibility -eq 'Visible')
    if ($IsSearchBarVisible) {
        :Matches foreach ($Match in $MatchedElements) {
            Set-ElementHighlight -Element ([ref]$Match) -HighlightType 'Match' -Query $Query -CompiledRegularExpression $CompiledRegularExpression
        }

    }

    $SearchBar.Tag.Matches = $MatchedElements
    $SearchBar.Tag.CurrentIndex = 0
    if ($IsSearchBarVisible) {
        Set-ElementHighlight -Element ([ref]$MatchedElements[0]) -HighlightType 'Active' -Query $Query -CompiledRegularExpression $CompiledRegularExpression
        $MatchedElements[0].BringIntoView()
    
    }


    if ($CountBlock) {
        $CountBlock.Text = "1 / $($MatchedElements.Count)"
        $CountBlock.Foreground = '#C1B8D1'
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-SearchExecution'
} # END function Invoke-SearchExecution

function Step-SearchMatch {
    param(
        [Parameter(Mandatory)]$ChildElement,
        [ValidateSet('Next', 'Prev')][string]$Direction = 'Next'
    )
    Start-FunctionMeasurement -FunctionName "Step-SearchMatch"

    $SearchBar = Resolve-SearchBar $ChildElement
    if (-not $SearchBar -or -not $SearchBar.Tag -or $SearchBar.Tag.Matches.Count -eq 0) { return }

    $ValidMatches = [System.Collections.ArrayList]@($SearchBar.Tag.Matches | Where-Object { $null -ne $_.Parent })
    if ($ValidMatches.Count -eq 0) {
        Clear-SearchHighlights -SearchBar ([ref]$SearchBar)
        return
    }
    $SearchBar.Tag.Matches = $ValidMatches

    $Matches = $SearchBar.Tag.Matches
    $CurrentIndex = $SearchBar.Tag.CurrentIndex
    $Query = if ($SearchBar.Tag -and $SearchBar.Tag.Query) { $SearchBar.Tag.Query } else { '' }
    $CompiledRegularExpression = if ($SearchBar.Tag -and $SearchBar.Tag.ContainsKey('CompiledRegex')) { $SearchBar.Tag.CompiledRegex } else { $null }

    if ($CurrentIndex -ge 0 -and $CurrentIndex -lt $Matches.Count) {
        Set-ElementHighlight -Element ([ref]$Matches[$CurrentIndex]) -HighlightType 'Match' -Query $Query -CompiledRegularExpression $CompiledRegularExpression
    }

    if ($Direction -eq 'Next') {
        $NewIndex = ($CurrentIndex + 1) % $Matches.Count
    }
    else {
        $NewIndex = ($CurrentIndex - 1 + $Matches.Count) % $Matches.Count
    }

    $SearchBar.Tag.CurrentIndex = $NewIndex
    Set-ElementHighlight -Element ([ref]$Matches[$NewIndex]) -HighlightType 'Active' -Query $Query -CompiledRegularExpression $CompiledRegularExpression
    $Matches[$NewIndex].BringIntoView()

    $CountBlock = if ($SearchBar.Tag -is [hashtable] -and $SearchBar.Tag.ContainsKey('SearchCount') -and $SearchBar.Tag.SearchCount) {
        $SearchBar.Tag.SearchCount
    }
    else {
        Find-ObjectWhere -Object ([ref]$SearchBar) -FindWhere { $_.Name -like "*$SearchCountNameSuffix" } -FindMax 1
    }
    if ($CountBlock) {
        $CountBlock.Text = "$($NewIndex + 1) / $($Matches.Count)"
        $CountBlock.Foreground = '#C1B8D1'
    }
    Stop-FunctionMeasurement -FunctionName "Step-SearchMatch"
} # END function Step-SearchMatch

function Get-WrapperSearchState {
    param(
        [Parameter(Mandatory)]$Wrapper
    )
    Start-FunctionMeasurement -FunctionName "Get-WrapperSearchState"
    $Target = Resolve-TargetElement $Wrapper
    if (-not $Target) { return $null }

    # Stop at child wrappers so we only inspect the search bar of this wrapper
    $StopAtChild = { @($ContentHeaderBorderName, $ContentBorderName) -contains $_.Name }
    $SearchBar = if ($Target.Tag -is [hashtable] -and $Target.Tag.ContainsKey('SearchBar') -and $Target.Tag.SearchBar) { $Target.Tag.SearchBar } else { Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -like "*$SearchBarNameSuffix" } -DepthMax 0 -DepthWhere $StopAtChild -FindMax 1 }
    if ($SearchBar -is [array]) { $SearchBar = $SearchBar[0] }
    if (-not $SearchBar) { return $null }

    $SearchInput = Get-SearchBarInput -SearchBar $SearchBar
    if (-not $SearchInput) { return $null }

    $QueryText = if ($SearchInput.Text) { $SearchInput.Text } else { '' }
    if ([string]::IsNullOrWhiteSpace($QueryText)) { return $null }

    $UseRegularExpression = if ($SearchBar.Tag -is [hashtable] -and $SearchBar.Tag.ContainsKey('UseRegex')) {
        [bool]$SearchBar.Tag.UseRegex
    }
    else {
        $true
    }

    $IsOpen = ($SearchBar.Visibility -eq 'Visible')
    $CurrentIndex = if ($SearchBar.Tag -is [hashtable] -and $SearchBar.Tag.ContainsKey('CurrentIndex') -and $null -ne $SearchBar.Tag.CurrentIndex) {
        [int]$SearchBar.Tag.CurrentIndex
    }
    else {
        -1
    }

    $SearchData = [ordered]@{
        query        = $QueryText
        useRegex     = $UseRegularExpression
        isOpen       = $IsOpen
        currentIndex = $CurrentIndex
    }

    Stop-FunctionMeasurement -FunctionName "Get-WrapperSearchState"
    return $SearchData
} # END function Get-WrapperSearchState

function Set-WrapperSearchState {
    param(
        [Parameter(Mandatory)]$Wrapper,
        $SearchData
    )
    Start-FunctionMeasurement -FunctionName 'Set-WrapperSearchState'
    $Target = Resolve-TargetElement $Wrapper
    if (-not $Target) { return }

    $TargetTag = if ($Target.Tag -is [hashtable]) { $Target.Tag } else { @{} }
    if ($null -eq $SearchData) {
        if ($TargetTag.ContainsKey('SearchBar') -and $TargetTag.SearchBar -and $TargetTag.SearchBar.Visibility -eq 'Visible') {
            Close-SearchBar -ChildElement $TargetTag.SearchBar
        }
        return
    }

    $SearchBar = if ($TargetTag.ContainsKey('SearchBar') -and $TargetTag.SearchBar) { $TargetTag.SearchBar } else { Get-OrCreateSearchBar -ContentHeaderBorder $Target }
    if (-not $SearchBar) { return }

    $QueryEntry = Get-ObjectPropertyEntryCaseInsensitive -InputObject $SearchData -PropertyName 'Query'
    $UseRegexEntry = Get-ObjectPropertyEntryCaseInsensitive -InputObject $SearchData -PropertyName 'UseRegex'
    $IsOpenEntry = Get-ObjectPropertyEntryCaseInsensitive -InputObject $SearchData -PropertyName 'IsOpen'
    $CurrentIndexEntry = Get-ObjectPropertyEntryCaseInsensitive -InputObject $SearchData -PropertyName 'CurrentIndex'

    $Query = if ($null -ne $QueryEntry -and $null -ne $QueryEntry.Value) { [string]$QueryEntry.Value } else { '' }
    if ([string]::IsNullOrWhiteSpace($Query)) {
        if ($SearchBar.Visibility -eq 'Visible') {
            Close-SearchBar -ChildElement $SearchBar
        }
        return
    }

    $UseRegularExpression = if ($null -ne $UseRegexEntry -and $null -ne $UseRegexEntry.Value) { [bool]$UseRegexEntry.Value } else { $true }
    $IsOpen = if ($null -ne $IsOpenEntry -and $null -ne $IsOpenEntry.Value) { [bool]$IsOpenEntry.Value } else { $true }
    $TargetCurrentIndex = if ($null -ne $CurrentIndexEntry -and $null -ne $CurrentIndexEntry.Value) { [int]$CurrentIndexEntry.Value } else { 0 }

    # Validate regular expression pattern; if invalid, fall back to literal matching
    if ($UseRegularExpression) {
        try {
            $null = [regex]::new($Query, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
        }
        catch {
            $UseRegularExpression = $false
        }
    }

    # Update regular expression button visual state
    if (-not ($SearchBar.Tag -is [hashtable])) {
        $SearchBar.Tag = @{}
    }
    $SearchBar.Tag.UseRegex = $UseRegularExpression

    $RegularExpressionButton = Find-ObjectWhere -Object ([ref]$SearchBar) -FindWhere { $_.Name -like "*$SearchRegularExpressionButtonNameSuffix" } -FindMax 1
    if ($RegularExpressionButton -is [array]) { $RegularExpressionButton = $RegularExpressionButton[0] }
    if ($RegularExpressionButton) {
        if ($UseRegularExpression) {
            $RegularExpressionButton.Background = $ButtonPrimaryBackgroundColor
            $RegularExpressionButton.BorderBrush = $ButtonPrimaryBorderBrush
            $RegularExpressionButton.ToolTip = $SearchRegularExpressionButtonToolTipEnabled
        }
        else {
            $RegularExpressionButton.Background = $TransparentColorBrush
            $RegularExpressionButton.BorderBrush = $TransparentColorBrush
            $RegularExpressionButton.ToolTip = $SearchRegularExpressionButtonToolTipDisabled
        }
    }

    # Open search bar if desired
    if ($IsOpen) {
        $StopAtChild = { @($ContentHeaderBorderName, $ContentBorderName) -contains $_.Name }
        $ContentSlot = Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -eq $ContentSlotElementName } -DepthMax 0 -DepthWhere $StopAtChild -FindMax 1
        if ($ContentSlot -and $ContentSlot.Visibility -ne 'Visible') {
            $MinimizeMaximizeButton = Resolve-TargetElement (Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -eq $MinimizeMaximizeButtonName } -FindMax 1)
            if ($MinimizeMaximizeButton) {
                Set-ContentSlotCollapseState -ContentSlotElement $ContentSlot -MinimizeMaximizeButton $MinimizeMaximizeButton -ContentHeaderBorder $Target -Collapse $false
            }
            else {
                $ContentSlot.Visibility = 'Visible'
            }
        }

        $Menu = Get-WrapperMenu -Wrapper $Target
        if ($Menu) {
            $SearchButton = Resolve-TargetElement (Find-ObjectWhere -Object ([ref]$Menu) -FindWhere { $_.Name -like "*$SearchButtonNameSuffix" } -FindMax 1)
            if (-not $SearchButton) {
                $SearchButton = New-SearchButton -ActionFrom $Target.Name -Header $SearchButtonIcon -Icon $null
                $SearchButton.ToolTip = $SearchButtonToolTipActive
                $InsertIndex = Get-MenuRelativeInsertIndex -MenuContainer $Menu -Item $SearchButton -MenuType 'CustomMenu'
                [void]$Menu.Items.Insert($InsertIndex, $SearchButton)
            }
            else {
                $SearchButton.Header = $SearchButtonIcon
                $SearchButton.Icon = $null
                $SearchButton.ToolTip = $SearchButtonToolTipActive
                $SearchButton.Visibility = 'Visible'
            }
        }

        $SearchBar.Visibility = 'Visible'
        Detach-UniversalSharedMenu -TargetWrapper $Target
    }
    else {
        $SearchBar.Visibility = 'Collapsed'
    }

    # Update query text and execute search
    $SearchInput = Get-SearchBarInput -SearchBar $SearchBar
    if ($SearchInput) {
        $SearchInput.Text = $Query

        # Defer execution to background dispatcher frame so User Interface renders immediately
        $DeferredSearchAction = ({
                if (-not $SearchInput) { return }
                Invoke-SearchExecution -SearchBox $SearchInput

                # If a specific match index was saved and matches exist, navigate to that index
                if ($IsOpen -and $SearchBar.Tag -and $SearchBar.Tag.Matches -and $SearchBar.Tag.Matches.Count -gt 0) {
                    $MatchCount = $SearchBar.Tag.Matches.Count
                    if ($TargetCurrentIndex -lt 0) { $TargetCurrentIndex = 0 }
                    if ($TargetCurrentIndex -ge $MatchCount) { $TargetCurrentIndex = $MatchCount - 1 }

                    if ($TargetCurrentIndex -ne $SearchBar.Tag.CurrentIndex) {
                        $OldIndex = $SearchBar.Tag.CurrentIndex
                        $CompiledRegularExpression = if ($SearchBar.Tag.ContainsKey('CompiledRegex')) { $SearchBar.Tag.CompiledRegex } else { $null }

                        if ($OldIndex -ge 0 -and $OldIndex -lt $MatchCount) {
                            Set-ElementHighlight -Element ([ref]$SearchBar.Tag.Matches[$OldIndex]) -HighlightType 'Match' -Query $Query -CompiledRegularExpression $CompiledRegularExpression
                        }

                        $SearchBar.Tag.CurrentIndex = $TargetCurrentIndex
                        Set-ElementHighlight -Element ([ref]$SearchBar.Tag.Matches[$TargetCurrentIndex]) -HighlightType 'Active' -Query $Query -CompiledRegularExpression $CompiledRegularExpression
                        $SearchBar.Tag.Matches[$TargetCurrentIndex].BringIntoView()

                        $CountBlock = Find-ObjectWhere -Object ([ref]$SearchBar) -FindWhere { $_.Name -like "*$SearchCountNameSuffix" } -FindMax 1
                        if ($CountBlock) {
                            $CountBlock.Text = "$($TargetCurrentIndex + 1) / $MatchCount"
                            $CountBlock.Foreground = '#C1B8D1'
                        }
                    }
                }
            }).GetNewClosure()

        [System.Windows.Threading.Dispatcher]::CurrentDispatcher.BeginInvoke(
            [System.Windows.Threading.DispatcherPriority]::Background,
            [System.Action]$DeferredSearchAction
        ) | Out-Null
    }

    Stop-FunctionMeasurement -FunctionName 'Set-WrapperSearchState'
} # END function Set-WrapperSearchState

#endregion #4 Search

#region #4 Filter

function Get-MatchedSlotItems {
    param(
        [Parameter(Mandatory)]$ChildElement
    )
    Start-FunctionMeasurement -FunctionName "Get-MatchedSlotItems"
    $SearchBar = Resolve-SearchBar $ChildElement
    if (-not $SearchBar) { return $null }

    $ContentHeaderBorder = Get-ParentWrapperBorder -Element $SearchBar -HeaderOnly
    if (-not $ContentHeaderBorder) { return $null }

    $ContentSlot = Get-WrapperContentSlot -Wrapper $ContentHeaderBorder
    if (-not $ContentSlot -or $ContentSlot.Children.Count -eq 0) { return $null }

    $MatchedElements = if ($SearchBar.Tag -and $SearchBar.Tag.Matches) { $SearchBar.Tag.Matches } else { @() }

    $MatchedItems = [System.Collections.ArrayList]@()
    $NonMatchedItems = [System.Collections.ArrayList]@()

    foreach ($ChildItem in @($ContentSlot.Children)) {
        $HasMatch = $false
        foreach ($MatchEl in $MatchedElements) {
            $Current = $MatchEl
            while ($Current -and $Current -ne $ContentSlot) {
                if ($Current -eq $ChildItem) {
                    $HasMatch = $true
                    break
                }
                $Current = $Current.Parent
            }
            if ($HasMatch) { break }
        }

        if ($HasMatch) {
            [void]$MatchedItems.Add($ChildItem)
        }
        else {
            [void]$NonMatchedItems.Add($ChildItem)
        }
    }

    $ReturnValue = @{
        SearchBar   = $SearchBar
        ContentSlot = $ContentSlot
        Matched     = $MatchedItems
        NonMatched  = $NonMatchedItems
    }
    Stop-FunctionMeasurement -FunctionName "Get-MatchedSlotItems"
    return $ReturnValue
} # END function Get-MatchedSlotItems

function Set-SearchFilterVisibility {
    param(
        [Parameter(Mandatory)]$VisibleItems,
        [Parameter(Mandatory)]$CollapsedItems,
        [Parameter(Mandatory)][int]$TotalCount,
        $CountBlock
    )
    Start-FunctionMeasurement -FunctionName "Set-SearchFilterVisibility"
    foreach ($Item in $CollapsedItems) { $Item.Visibility = 'Collapsed' }
    foreach ($Item in $VisibleItems) { $Item.Visibility = 'Visible' }
    $VisibleCount = @($VisibleItems).Count
    if ($CountBlock) {
        $CountBlock.Text = "Filtered: $VisibleCount / $TotalCount"
        $CountBlock.Foreground = $SearchFilteredCountTextColor
    }
    Stop-FunctionMeasurement -FunctionName "Set-SearchFilterVisibility"
} # END function Set-SearchFilterVisibility

function Invoke-SearchFilterAction {
    param(
        [Parameter(Mandatory)]$ChildElement,
        [ValidateSet('ShowOnly', 'Hide', 'ShowAll')][string]$Action = 'ShowOnly'
    )
    Start-FunctionMeasurement -FunctionName 'Invoke-SearchFilterAction'
    $SlotInfo = Get-MatchedSlotItems -ChildElement $ChildElement
    if (-not $SlotInfo) { return }

    $SearchBar = $SlotInfo.SearchBar
    $CountBlock = Find-ObjectWhere -Object ([ref]$SearchBar) -FindWhere { $_.Name -like "*$SearchCountNameSuffix" } -FindMax 1

    switch ($Action) {
        'ShowOnly' {
            Set-SearchFilterVisibility -VisibleItems $SlotInfo.Matched -CollapsedItems $SlotInfo.NonMatched -TotalCount $SlotInfo.ContentSlot.Children.Count -CountBlock $CountBlock
        }
        'Hide' {
            Set-SearchFilterVisibility -VisibleItems $SlotInfo.NonMatched -CollapsedItems $SlotInfo.Matched -TotalCount $SlotInfo.ContentSlot.Children.Count -CountBlock $CountBlock
        }
        'ShowAll' {
            foreach ($Item in $SlotInfo.ContentSlot.Children) { $Item.Visibility = 'Visible' }
            if ($CountBlock -and $SearchBar.Tag -and $SearchBar.Tag.Matches) {
                $MatchCount = $SearchBar.Tag.Matches.Count
                $CurrentIndex = $SearchBar.Tag.CurrentIndex
                if ($MatchCount -gt 0) {
                    $CountBlock.Text = "$($CurrentIndex + 1) / $MatchCount"
                    $CountBlock.Foreground = '#C1B8D1'
                }
                else {
                    $CountBlock.Text = ''
                }
            }
        }
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-SearchFilterAction'
} # END function Invoke-SearchFilterAction

#endregion #4 Filter

#region #4 Batch

function Get-MatchedWrappers {
    param(
        [Parameter(Mandatory)]$ChildElement
    )
    Start-FunctionMeasurement -FunctionName "Get-MatchedWrappers"
    $SearchBar = Resolve-SearchBar $ChildElement
    if (-not $SearchBar) { return $null }

    $MatchedElements = if ($SearchBar.Tag -and $SearchBar.Tag.Matches) { @($SearchBar.Tag.Matches) } else { @() }
    $MatchedWrappers = [System.Collections.ArrayList]@()

    foreach ($MatchEl in $MatchedElements) {
        if (-not $MatchEl) { continue }
        $Wrapper = Get-ParentWrapperBorder -Element $MatchEl
        if ($Wrapper -and -not $MatchedWrappers.Contains($Wrapper)) {
            [void]$MatchedWrappers.Add($Wrapper)
        }
    }

    $ReturnValue = @{
        SearchBar = $SearchBar
        Matched   = $MatchedWrappers
    }
    Stop-FunctionMeasurement -FunctionName "Get-MatchedWrappers"
    return $ReturnValue
} # END function Get-MatchedWrappers

function Invoke-SearchMatchesSort {
    param(
        [Parameter(Mandatory)]$SearchBar,
        [ValidateSet('Ascending', 'Descending')][string]$Direction = 'Ascending'
    )
    Start-FunctionMeasurement -FunctionName 'Invoke-SearchMatchesSort'
    $MatchedElements = if ($SearchBar.Tag -and $SearchBar.Tag.Matches) { @($SearchBar.Tag.Matches) } else { @() }
    if ($MatchedElements.Count -eq 0) { return }

    $SearchContainer = Get-ParentWrapperBorder -Element $SearchBar -HeaderOnly
    $PrimarySlot = if ($SearchContainer -and $SearchContainer.Tag -is [hashtable] -and $SearchContainer.Tag.IsArray) {
        Get-WrapperContentSlot -Wrapper $SearchContainer
    }
    else { $null }

    $SlotGroups = [ordered]@{}

    foreach ($MatchEl in $MatchedElements) {
        if (-not $MatchEl) { continue }

        $ArrayItemWrapper = $null
        $Current = $MatchEl
        while ($Current -and $Current -ne $BaseWindow) {
            $Parent = $Current.Parent
            if ($PrimarySlot) {
                if ($Parent -eq $PrimarySlot) {
                    $ArrayItemWrapper = $Current
                    break
                }
            }
            elseif ($Parent -and $Parent.Name -eq $ContentSlotElementName -and (Get-IsArrayItem -Wrapper $Current)) {
                $ArrayItemWrapper = $Current
                break
            }
            $Current = $Parent
        }

        if (-not $ArrayItemWrapper -or -not $ArrayItemWrapper.Parent) { continue }
        $ParentSlot = $ArrayItemWrapper.Parent
        $SlotKey = if (-not [string]::IsNullOrEmpty($ParentSlot.Uid)) { $ParentSlot.Uid } else { $ParentSlot.GetHashCode().ToString() }

        if (-not $SlotGroups.Contains($SlotKey)) {
            $SlotGroups[$SlotKey] = @{
                Slot  = $ParentSlot
                Items = [ordered]@{}
            }
        }

        $ItemKey = if (-not [string]::IsNullOrEmpty($ArrayItemWrapper.Uid)) { $ArrayItemWrapper.Uid } else { $ArrayItemWrapper.GetHashCode().ToString() }
        $CandidateKey = $null
        if ($MatchEl.Name -eq $ContentHeaderTitleValueName -and -not [string]::IsNullOrWhiteSpace($MatchEl.Text)) {
            $CandidateKey = $MatchEl.Text.Trim()
        }
        else {
            $ImmediateWrapper = Get-ParentWrapperBorder -Element $MatchEl
            if ($ImmediateWrapper -and -not ($ImmediateWrapper.Tag -is [hashtable] -and $ImmediateWrapper.Tag.IsConstruct)) {
                $CandidateKey = Get-WrapperSortableScalarValue -Wrapper $ImmediateWrapper
            }
            if ($null -eq $CandidateKey) {
                $CandidateKey = Get-WrapperSortableScalarValue -Wrapper $ArrayItemWrapper
            }
            if ($null -eq $CandidateKey) {
                $CandidateKey = Get-WrapperDisplayName -Wrapper $ArrayItemWrapper
            }
            if ($null -eq $CandidateKey) {
                $CandidateKey = Get-ArrayItemSortKey -ItemWrapper $ArrayItemWrapper
            }
        }

        if (-not $SlotGroups[$SlotKey].Items.Contains($ItemKey)) {
            $SlotGroups[$SlotKey].Items[$ItemKey] = [PSCustomObject]@{
                Wrapper       = $ArrayItemWrapper
                SortKey       = $CandidateKey
                OriginalIndex = $ParentSlot.Children.IndexOf($ArrayItemWrapper)
            }
        }
        elseif ($null -eq $SlotGroups[$SlotKey].Items[$ItemKey].SortKey -and $null -ne $CandidateKey) {
            $SlotGroups[$SlotKey].Items[$ItemKey].SortKey = $CandidateKey
        }
    }

    $IsDescending = ($Direction -eq 'Descending')

    foreach ($GroupEntry in $SlotGroups.Values) {
        $ContentSlot = $GroupEntry.Slot
        $MatchedEntries = @($GroupEntry.Items.Values)
        if ($MatchedEntries.Count -eq 0) { continue }
        if (-not $ContentSlot.Children -or $ContentSlot.Children.Count -le 1) { continue }

        $ArrayBorder = Get-ParentWrapperBorder -Element $ContentSlot -HeaderOnly
        if ($ArrayBorder -and (Get-IsElementLockedSelf $ArrayBorder)) { continue }

        $MatchedWrappersList = [System.Collections.ArrayList]@()
        $NonEmptyEntries = [System.Collections.ArrayList]@()
        $EmptyEntries = [System.Collections.ArrayList]@()

        foreach ($Entry in $MatchedEntries) {
            [void]$MatchedWrappersList.Add($Entry.Wrapper)
            $IsEmpty = ($null -eq $Entry.SortKey) -or ($Entry.SortKey -is [string] -and [string]::IsNullOrWhiteSpace($Entry.SortKey))
            if ($IsEmpty) {
                [void]$EmptyEntries.Add($Entry)
            }
            else {
                [void]$NonEmptyEntries.Add($Entry)
            }
        }

        $SortedNonEmpty = if ($NonEmptyEntries.Count -gt 1) {
            @($NonEmptyEntries | Sort-Object -Property @{ Expression = { $_.SortKey }; Descending = $IsDescending }, @{ Expression = { $_.OriginalIndex }; Descending = $false })
        }
        else {
            @($NonEmptyEntries)
        }

        $FinalMatchedWrappers = @(($SortedNonEmpty + $EmptyEntries) | ForEach-Object { $_.Wrapper })
        $UnmatchedWrappers = [System.Collections.ArrayList]@()
        foreach ($ExistingChild in @($ContentSlot.Children)) {
            if (-not $MatchedWrappersList.Contains($ExistingChild)) {
                [void]$UnmatchedWrappers.Add($ExistingChild)
            }
        }

        $UpdatedChildren = @($FinalMatchedWrappers) + @($UnmatchedWrappers)

        $ContentSlot.Children.Clear()
        foreach ($ChildElem in $UpdatedChildren) {
            [void]$ContentSlot.Children.Add($ChildElem)
        }

        Reset-ArrayIndexes ([ref]$ContentSlot)
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-SearchMatchesSort'
} # END function Invoke-SearchMatchesSort

function Invoke-SearchBatchAction {
    param(
        [Parameter(Mandatory)]$ChildElement,
        [ValidateSet('SortAscending', 'SortDescending', 'Random', 'Clear', 'Disable', 'Enable', 'Delete', 'Lock', 'Unlock')][string]$Action = 'Random'
    )
    Start-FunctionMeasurement -FunctionName 'Invoke-SearchBatchAction'
    $MatchInfo = Get-MatchedWrappers -ChildElement $ChildElement
    if (-not $MatchInfo -or $MatchInfo.Matched.Count -eq 0) { return }

    $SearchBar = $MatchInfo.SearchBar
    $SearchInput = Get-SearchBarInput -SearchBar $SearchBar

    switch ($Action) {
        { $_ -in @('SortAscending', 'SortDescending') } {
            $Direction = if ($Action -eq 'SortAscending') { 'Ascending' } else { 'Descending' }
            Invoke-SearchMatchesSort -SearchBar $SearchBar -Direction $Direction
        }
        { $_ -in @('Lock', 'Unlock') } {
            $IsLocked = ($Action -eq 'Lock')
            foreach ($Item in $MatchInfo.Matched) {
                Set-TargetLockedState -Target $Item -IsLocked $IsLocked
            }
        }
        { $_ -in @('Random', 'Clear') } {
            $IsRandom = ($Action -eq 'Random')
            foreach ($Item in $MatchInfo.Matched) {
                if ($Item.Tag -is [hashtable] -and ($Item.Tag.IsArray -or $Item.Tag.IsConstruct)) { continue }
                if ($IsRandom) {
                    Set-WrapperRandomContent -Wrapper ([ref]$Item)
                }
                else {
                    Clear-WrapperContent -Wrapper ([ref]$Item)
                }
            }
        }
        { $_ -in @('Disable', 'Enable') } {
            $IsDisabled = ($Action -eq 'Disable')
            foreach ($Item in $MatchInfo.Matched) {
                if (Get-IsLocked $Item) { continue }
                if ($Item.Tag -is [hashtable] -and $Item.Tag.IsArray) { continue }
                Set-TargetDisabledState -Target $Item -IsDisabled $IsDisabled
            }
        }
        'Delete' {
            $AffectedSlots = [System.Collections.ArrayList]@()
            foreach ($Item in @($MatchInfo.Matched)) {
                $DelButton = Get-WrapperOwnActionButton -Element $Item -Suffix $DeleteButtonNameSuffix
                if ($DelButton -and $DelButton.Header -notlike '* All' -and $Item.Parent -and $Item.Parent.Name -eq $ContentSlotElementName) {
                    $ParentSlot = $Item.Parent
                    $Removed = Remove-ArraySlotItem -TargetItem $Item -ArrayContainer $ParentSlot
                    if ($Removed -and -not $AffectedSlots.Contains($ParentSlot)) {
                        [void]$AffectedSlots.Add($ParentSlot)
                    }
                }
            }
            foreach ($Slot in $AffectedSlots) {
                Synchronize-ArraySlotState -ContentSlot $Slot
            }
            if ($SearchBar.Visibility -ne 'Visible') {
                return
            }
        }
    }

    if ($SearchInput) {
        Invoke-SearchExecution -SearchBox $SearchInput
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-SearchBatchAction'
} # END function Invoke-SearchBatchAction

#endregion #4 Batch

#endregion #3 Content Controls Actions

#region #3 Content Controls Elements

function Invoke-DateTimeNowButtonClick {
    param($Calendar, $HourCombo, $MinuteCombo, $SecondCombo)
    Start-FunctionMeasurement -FunctionName 'Invoke-DateTimeNowButtonClick'
    $now = Get-Date
    $Calendar.SelectedDate = $now.Date
    $Calendar.DisplayDate = $now.Date
    $HourCombo.SelectedItem = $now.ToString('HH')
    $MinuteCombo.SelectedItem = $now.ToString('mm')
    $SecondCombo.SelectedItem = $now.ToString('ss')

    Stop-FunctionMeasurement -FunctionName 'Invoke-DateTimeNowButtonClick'
} # END function Invoke-DateTimeNowButtonClick

function Invoke-DateTimeOkButtonClick {
    param($Calendar, $HourCombo, $MinuteCombo, $SecondCombo, $PickButton, $Dialog)
    Start-FunctionMeasurement -FunctionName 'Invoke-DateTimeOkButtonClick'
    $SelectedDate = if ($Calendar.SelectedDate) { $Calendar.SelectedDate } else { (Get-Date).Date }
    $Hour = [int]($HourCombo.SelectedItem -as [int])
    $Minute = [int]($MinuteCombo.SelectedItem -as [int])
    $Second = [int]($SecondCombo.SelectedItem -as [int])

    $finalDateTime = [DateTime]::new($SelectedDate.Year, $SelectedDate.Month, $SelectedDate.Day, $Hour, $Minute, $Second)
    $CustomDateTimePicker = Find-ObjectWhere -Object ([ref]$PickButton) -FindWhere { $_.Name -eq $CustomDateTimePickerName }
    $ContentDateTimeDisplayTextBox = Find-ObjectWhere -Object ([ref]$CustomDateTimePicker) -FindWhere { $_.Name -eq $ContentDateTimeDisplayTextBoxName }
    $ContentDateTimeDisplayTextBox.Text = $finalDateTime.ToString('yyyy-MM-dd HH:mm:ss')
    $Dialog.Close()

    Stop-FunctionMeasurement -FunctionName 'Invoke-DateTimeOkButtonClick'
} # END function Invoke-DateTimeOkButtonClick

function Invoke-DateTimeCancelButtonClick {
    param($Dialog)
    Start-FunctionMeasurement -FunctionName 'Invoke-DateTimeCancelButtonClick'
    $Dialog.Close()

    Stop-FunctionMeasurement -FunctionName 'Invoke-DateTimeCancelButtonClick'
} # END function Invoke-DateTimeCancelButtonClick

function New-DateTimeUnitComboBox {
    param(
        [Parameter(Mandatory)][int]$MaximumValue,
        [Parameter(Mandatory)][string]$SelectedValue,
        [double]$Width = 50
    )
    Start-FunctionMeasurement -FunctionName "New-DateTimeUnitComboBox"
    $Combo = New-BaseComboBox @{ Width = $Width }
    0..$MaximumValue | ForEach-Object { [void]$Combo.Items.Add($_.ToString('D2')) }
    $Combo.SelectedItem = $SelectedValue
    Stop-FunctionMeasurement -FunctionName "New-DateTimeUnitComboBox"
    return $Combo
} # END function New-DateTimeUnitComboBox

function Invoke-SearchItemButtonClick {
    param($Sender, $EventArgs, $TargetButton, $ActionType, $ActionName)
    Start-FunctionMeasurement -FunctionName 'Invoke-SearchItemButtonClick'
    if ($TargetButton.Tag) {
        $TargetButton.Tag.IsOpen = $false
    }
    if ($ActionType -eq 'Filter') {
        Invoke-SearchFilterAction -ChildElement $TargetButton -Action $ActionName
    }
    else {
        Invoke-SearchBatchAction -ChildElement $TargetButton -Action $ActionName
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-SearchItemButtonClick'
} # END function Invoke-SearchItemButtonClick

function Invoke-SearchActionsButtonClick {
    param($Sender, $EventArgs)
    Start-FunctionMeasurement -FunctionName 'Invoke-SearchActionsButtonClick'
    if ($Sender.Tag) {
        $Sender.Tag.IsOpen = -not $Sender.Tag.IsOpen
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-SearchActionsButtonClick'
} # END function Invoke-SearchActionsButtonClick

function New-ContentEnum {
    param([type]$EnumType)
    Start-FunctionMeasurement -FunctionName 'New-ContentEnum'
    $ReturnValue = New-ContentElement -ControlType 'ComboBox' -AdditionalParameters @{
        ItemsSource = $EnumType.GetEnumNames()
    }
    Stop-FunctionMeasurement -FunctionName 'New-ContentEnum'
    return $ReturnValue
} # END function New-ContentEnum

function New-ContentPassword {
    Start-FunctionMeasurement -FunctionName 'New-ContentPassword'
    $ReturnValue = New-ContentElement -ControlType 'PasswordBox'
    Stop-FunctionMeasurement -FunctionName 'New-ContentPassword'
    return $ReturnValue
} # END function New-ContentPassword

function New-ContentString {
    Start-FunctionMeasurement -FunctionName 'New-ContentString'
    $ReturnValue = New-ContentElement -ControlType 'RichTextBox' -AdditionalParameters @{
        AllowDrop = $false
    }
    Stop-FunctionMeasurement -FunctionName 'New-ContentString'
    return $ReturnValue
} # END function New-ContentString

function Add-TypeParseValidationHandler {
    param(
        [Parameter(Mandatory)]$TextBox,
        [Parameter(Mandatory)][type]$TargetType,
        [switch]$AllowNegativeSign
    )
    Start-FunctionMeasurement -FunctionName "Add-TypeParseValidationHandler"
    $TargetControl = Resolve-TargetElement $TextBox
    $BoundTargetType = $TargetType
    $BoundAllowNegativeSign = [bool]$AllowNegativeSign

    $TargetControl.Add_TextChanged(({
                param($Sender, $EventArgs)
                $Value = $Sender.Text
                if ([string]::IsNullOrWhiteSpace($Value) -or ($BoundAllowNegativeSign -and $Value -eq '-')) {
                    return
                }

                try {
                    $null = $BoundTargetType::Parse($Value)
                    $Sender.ToolTip = $null
                }
                catch {
                    $Sender.ToolTip = "Invalid value for $($BoundTargetType.FullName)"
                }
            }).GetNewClosure())

    Stop-FunctionMeasurement -FunctionName "Add-TypeParseValidationHandler"
} # END function Add-TypeParseValidationHandler

function Add-NumericInputFilterHandler {
    param(
        [Parameter(Mandatory)]$TextBox,
        [Parameter(Mandatory)][type]$TargetType
    )
    Start-FunctionMeasurement -FunctionName "Add-NumericInputFilterHandler"
    $TargetControl = Resolve-TargetElement $TextBox
    $IsSigned = -not $TargetType.Name.StartsWith('U')
    $IsFloatingPoint = @('System.Single', 'System.Double', 'System.Decimal') -contains $TargetType.FullName

    $TargetControl.Add_PreviewTextInput(({
                param($Sender, $EventArgs)
                $currentText = $Sender.Text
                $caretIndex = $Sender.CaretIndex
                $selectionLength = $Sender.SelectionLength

                $predictedText = $currentText.Remove($caretIndex, $selectionLength).Insert($caretIndex, $EventArgs.Text)

                # ^ means "start of string"
                $RegularExpression = '^'
                if ($IsSigned) { $RegularExpression += '-?' }
                $RegularExpression += '\d*'
                if ($IsFloatingPoint) { $RegularExpression += '\.?\d*' }
                $RegularExpression += '$'
                $EventArgs.Handled = -not ($predictedText -match $RegularExpression)
            }).GetNewClosure())

    Stop-FunctionMeasurement -FunctionName "Add-NumericInputFilterHandler"
} # END function Add-NumericInputFilterHandler

function New-ContentNumber {
    param( [type]$TargetType )
    Start-FunctionMeasurement -FunctionName 'New-ContentNumber'
    $TextBox = New-ContentElement -ControlType 'TextBox' -TargetType $TargetType

    Add-NumericInputFilterHandler -TextBox $TextBox -TargetType $TargetType
    Add-TypeParseValidationHandler -TextBox $TextBox -TargetType $TargetType -AllowNegativeSign

    $ReturnValue = $TextBox
    Stop-FunctionMeasurement -FunctionName 'New-ContentNumber'
    return $ReturnValue
} # END function New-ContentNumber

function New-ContentBoolean {
    Start-FunctionMeasurement -FunctionName 'New-ContentBoolean'
    $ReturnValue = New-ContentElement -ControlType 'ComboBox' -AdditionalParameters @{
        ItemsSource = @($true, $false)
    }
    Stop-FunctionMeasurement -FunctionName 'New-ContentBoolean'
    return $ReturnValue
} # END function New-ContentBoolean

function New-ContentDateTime {
    param(
        [hashtable]$Parameters = @{},
        $SelectedDateTime = (Get-Date)
    )
    Start-FunctionMeasurement -FunctionName 'New-ContentDateTime'

    $Grid = [System.Windows.Controls.Grid]@{
        Name                = $CustomDateTimePickerName
        HorizontalAlignment = if ($Parameters.HorizontalAlignment) { $Parameters.HorizontalAlignment } else { 'Stretch' }
        VerticalAlignment   = if ($Parameters.VerticalAlignment) { $Parameters.VerticalAlignment } else { 'Center' }
        Margin              = if ($Parameters.Margin) { $Parameters.Margin } else { '0' }
    }

    $Column1 = [System.Windows.Controls.ColumnDefinition]@{ Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star) }
    $Column2 = [System.Windows.Controls.ColumnDefinition]@{ Width = [System.Windows.GridLength]::Auto }
    $Grid.ColumnDefinitions.Add($Column1) | Out-Null
    $Grid.ColumnDefinitions.Add($Column2) | Out-Null

    $formattedInitialDate = ''
    if ($SelectedDateTime) {
        try {
            $formattedInitialDate = ([DateTime]$SelectedDateTime).ToString('yyyy-MM-dd HH:mm:ss')
        }
        catch {
            $formattedInitialDate = "$SelectedDateTime"
        }
    }

    $TextBox = New-BaseTextBox @{
        Text                = $formattedInitialDate
        Name                = $ContentDateTimeDisplayTextBoxName
        VerticalAlignment   = 'Stretch'
        HorizontalAlignment = 'Stretch'
    }
    [System.Windows.Controls.Grid]::SetColumn($TextBox, 0)
    $Grid.Children.Add($TextBox) | Out-Null
    $Grid.Tag = @{ DateBox = $TextBox; DisplayTextBox = $TextBox }

    $PickButton = New-BaseButton @{
        Content           = ' 📅 '
        Margin            = '2,0,0,0'
        Padding           = '5,2,5,2'
        VerticalAlignment = 'Stretch'
        FocusAble         = $false
    }
    [System.Windows.Controls.Grid]::SetColumn($PickButton, 1)
    $Grid.Children.Add($PickButton) | Out-Null

    $PickButton.Add_Click({
            $PickButton = $this
            $currentDate = Get-Date
            if (-not [DateTime]::TryParse($TextBox.Text, [ref]$currentDate)) {
                $currentDate = Get-Date
            }

            $Dialog = New-BaseWindow @{
                Title                 = 'Select Date & Time'
                SizeToContent         = 'WidthAndHeight'
                WindowStartupLocation = 'CenterScreen'
                ResizeMode            = 'NoResize'
                WindowStyle           = 'ToolWindow'
                ShowInTaskbar         = $false
            }

            $MainStack = New-BaseStackPanel @{
                Margin      = 10
                Orientation = 'Vertical'
            }

            $Calendar = [System.Windows.Controls.Calendar]@{
                SelectedDate       = $currentDate.Date
                DisplayDate        = $currentDate.Date
                Margin             = '0,0,0,10'
                IsTodayHighlighted = $true
            }
            $MainStack.Children.Add($Calendar) | Out-Null

            $TimeHeader = New-BaseTextBlock @{
                Text       = 'Time (HH : MM : SS):'
                FontWeight = 'SemiBold'
                Margin     = '0,0,0,4'
            }
            $MainStack.Children.Add($TimeHeader) | Out-Null

            $TimeStack = New-BaseStackPanel @{
                Orientation = 'Horizontal'
                Margin      = '0,0,0,10'
            }

            $HourCombo = New-DateTimeUnitComboBox -MaximumValue 23 -SelectedValue ($currentDate.ToString('HH'))
            $MinuteCombo = New-DateTimeUnitComboBox -MaximumValue 59 -SelectedValue ($currentDate.ToString('mm'))
            $SecondCombo = New-DateTimeUnitComboBox -MaximumValue 59 -SelectedValue ($currentDate.ToString('ss'))

            $Colon1 = New-BaseTextBlock @{ Text = ' : '; VerticalAlignment = 'Center' }
            $Colon2 = New-BaseTextBlock @{ Text = ' : '; VerticalAlignment = 'Center' }

            $TimeStack.Children.Add($HourCombo)
            $TimeStack.Children.Add($Colon1)
            $TimeStack.Children.Add($MinuteCombo)
            $TimeStack.Children.Add($Colon2)
            $TimeStack.Children.Add($SecondCombo)
            $MainStack.Children.Add($TimeStack)

            $ButtonStack = New-BaseStackPanel @{
                Orientation         = 'Horizontal'
                HorizontalAlignment = 'Right'
            }

            $NowButton = New-BaseButton @{
                Content = 'Now'
                Width   = 55
                Margin  = '0,0,6,0'
            }
            $NowButton.Add_Click({ Invoke-DateTimeNowButtonClick $Calendar $HourCombo $MinuteCombo $SecondCombo })

            $OkButton = New-BaseButton @{
                Content   = 'OK'
                Width     = 55
                Margin    = '0,0,6,0'
                IsDefault = $true
            }
            $OkButton.Add_Click({ Invoke-DateTimeOkButtonClick $Calendar $HourCombo $MinuteCombo $SecondCombo $PickButton $Dialog })

            $CancelButton = New-BaseButton @{
                Content  = 'Cancel'
                Width    = 55
                IsCancel = $true
            }
            $CancelButton.Add_Click({ Invoke-DateTimeCancelButtonClick $Dialog })

            $ButtonStack.Children.Add($NowButton)
            $ButtonStack.Children.Add($OkButton)
            $ButtonStack.Children.Add($CancelButton)
            $MainStack.Children.Add($ButtonStack)

            $Dialog.Content = $MainStack
            [void]$Dialog.ShowDialog()
        })

    $ReturnValue = $Grid
    Stop-FunctionMeasurement -FunctionName 'New-ContentDateTime'
    return $ReturnValue
} # END function New-ContentDateTime

function New-ContentCharacter {
    Start-FunctionMeasurement -FunctionName 'New-ContentCharacter'
    $CharacterBox = New-ContentElement -ControlType 'TextBox' -TargetType ([char]) -AdditionalParameters @{
        MaxLength = 1
    }
    Add-TypeParseValidationHandler -TextBox $CharacterBox -TargetType ([char])

    $ReturnValue = $CharacterBox
    Stop-FunctionMeasurement -FunctionName 'New-ContentCharacter'
    return $ReturnValue
} # END function New-ContentCharacter

function New-DragHandle {
    param($WrapperName)
    Start-FunctionMeasurement -FunctionName 'New-DragHandle'

    $DragHandle = New-BaseTextBlock @{
        Text              = $DragHandleIcon
        Foreground        = 'Black'
        VerticalAlignment = 'Center'
        Cursor            = 'SizeNS'
        Name              = "$WrapperName`_$DragHandleNameSuffix"
        ToolTip           = $DragHandleToolTip
    }
    $DragHandle.Add_PreviewMouseLeftButtonDown({
            param($Sender, $EventArgs)
            $DraggingItem = Find-ObjectWhere -Object ([ref]$Sender) -FindWhere { $_.Name -eq "$($Sender.Name.Replace("_$DragHandleNameSuffix", ''))" } -DigProperties 'Parent' -FindMax 1
            [System.Windows.DragDrop]::DoDragDrop($DraggingItem, $DraggingItem.uid, [System.Windows.DragDropEffects]::Move) | Out-Null
        }
    )
    $DragHandle

    Stop-FunctionMeasurement -FunctionName 'New-DragHandle'
} # END function New-DragHandle

function Add-DragDropLogic {
    param([ref]$DragDropTarget)
    Start-FunctionMeasurement -FunctionName "Add-DragDropLogic"

    $Target = $DragDropTarget.Value
    $Target.AllowDrop = $true
    $Target.Uid = [guid]::NewGuid().ToString()

    if (-not ($Target.Tag -is [hashtable])) { $Target.Tag = @{} }
    if (-not $Target.Tag.ContainsKey('OriginalBorderThickness')) {
        $Target.Tag.OriginalBorderThickness = $Target.BorderThickness
    }

    $Target.Add_DragEnter({
            param($Sender, $EventArgs)
            $EventArgs.Effects = [System.Windows.DragDropEffects]::Move
            $EventArgs.Handled = $true

            if (-not (Test-DragDropValidTarget -TargetElement $Sender -DragEventArgs $EventArgs -DraggingItem $DraggingItem)) { return }

            $Array = $Sender.Parent
            $DraggingItemIndex = $Array.Children.IndexOf($DraggingItem)
            $SourceIndex = $Array.Children.IndexOf($Sender)

            if (-not ($Sender.Tag -is [hashtable])) { $Sender.Tag = @{} }
            if (-not $Sender.Tag.ContainsKey('PreDragBorderBrush') -or $null -eq $Sender.Tag.PreDragBorderBrush) {
                $Sender.Tag.PreDragBorderBrush = $Sender.BorderBrush
                $Sender.Tag.PreDragBorderThickness = $Sender.BorderThickness
            }

            $Sender.BorderBrush = $DragDropIndicatorBrush

            $OriginalThickness = if ($Sender.Tag -is [hashtable] -and $Sender.Tag.ContainsKey('OriginalBorderThickness') -and $Sender.Tag.OriginalBorderThickness) {
                $Sender.Tag.OriginalBorderThickness
            }
            else {
                1
            }
            $ThicknessValue = if ($OriginalThickness -is [System.Windows.Thickness]) {
                if ($OriginalThickness.Bottom -gt 0) { $OriginalThickness.Bottom } elseif ($OriginalThickness.Top -gt 0) { $OriginalThickness.Top } else { 1 }
            }
            else {
                try { [double]$OriginalThickness } catch { 1 }
            }

            if ($SourceIndex -gt $DraggingItemIndex) {
                $Sender.BorderThickness = [System.Windows.Thickness]::new(0, 0, 0, $ThicknessValue)
            }
            else {
                $Sender.BorderThickness = [System.Windows.Thickness]::new(0, $ThicknessValue, 0, 0)
            }
        })
    $Target.Add_DragLeave({
            param($Sender, $EventArgs)
            $EventArgs.Effects = [System.Windows.DragDropEffects]::Move
            $EventArgs.Handled = $true

            if (-not (Test-DragDropValidTarget -TargetElement $Sender -DragEventArgs $EventArgs -DraggingItem $DraggingItem)) { return }

            Reset-DragDropTargetVisuals -Target $Sender
        })
    $Target.Add_DragOver({
            param($Sender, $EventArgs)
            $EventArgs.Effects = [System.Windows.DragDropEffects]::Move
            $EventArgs.Handled = $true
        })
    $Target.Add_Drop({
            param($Sender, $EventArgs)
            $EventArgs.Effects = [System.Windows.DragDropEffects]::Move
            $EventArgs.Handled = $true

            if (-not (Test-DragDropValidTarget -TargetElement $Sender -DragEventArgs $EventArgs -DraggingItem $DraggingItem)) { return }

            Reset-DragDropTargetVisuals -Target $Sender

            $Array = $Sender.Parent
            $TargetIndex = $Array.Children.IndexOf($Sender)
            $IsShiftPressed = [bool]([System.Windows.Forms.Control]::ModifierKeys -match 'Shift')

            Move-ArraySlotItem -ArrayContainer $Array -SourceItem $DraggingItem -TargetIndex $TargetIndex -SwapMode:$IsShiftPressed -DestinationItem $Sender
        })
    Stop-FunctionMeasurement -FunctionName "Add-DragDropLogic"
} # END function Add-DragDropLogic

function New-IndexBox {
    param(
        $WrapperName,
        [int]$Index = $Index + 1
    )
    Start-FunctionMeasurement -FunctionName 'New-IndexBox'
    $IndexBlock = New-BaseTextBox @{
        Text              = "$Index"
        Margin            = '1,0,1,0'
        Foreground        = 'Black'
        VerticalAlignment = 'Center'
        Name              = "$WrapperName`_$IndexBoxNameSuffix"
        Background        = 'Transparent'
        BorderBrush       = 'Transparent'
        MinWidth          = 12
        AllowDrop         = $false
    }
    $IndexBlock.Add_KeyDown({
            param($Sender, $EventArgs)
            if ($EventArgs.Key -eq 'Enter' -or $EventArgs.Key -eq 'Return') {
                $ExpectedName = $Sender.Name.Replace("_$IndexBoxNameSuffix", '')
                $IndexBlockParent = $null
                $Current = $Sender.Parent
                while ($null -ne $Current) {
                    if ($Current.Name -eq $ExpectedName) { $IndexBlockParent = $Current; break }
                    $Current = $Current.Parent
                }
                if (-not $IndexBlockParent) {
                    $IndexBlockParent = Find-ObjectWhere -Object ([ref]$Sender) -FindWhere { $_.Name -eq $ExpectedName } -DigProperties 'Parent' -FindMax 1
                }
                $Content = if ($IndexBlockParent -and $IndexBlockParent.Tag -is [hashtable] -and $IndexBlockParent.Tag.ContainsKey('Content') -and $IndexBlockParent.Tag.Content) {
                    $IndexBlockParent.Tag.Content
                }
                else {
                    Find-ObjectWhere -Object ([ref]$IndexBlockParent) -FindWhere { $_.Name -eq $ContentElementName } -FindMax 1
                }
                if ($Content) { $Content.Focus() }
            }
        }
    )
    $IndexBlock.Add_LostFocus({
            param($Sender, $EventArgs)

            # This section moves the item to the new index if the user has changed it.
            $ExpectedName = $Sender.Name.Replace("_$IndexBoxNameSuffix", '')
            $ArrayItem = $null
            $Current = $Sender.Parent
            while ($null -ne $Current) {
                if ($Current.Name -eq $ExpectedName) { $ArrayItem = $Current; break }
                $Current = $Current.Parent
            }
            if (-not $ArrayItem) {
                $ArrayItem = Find-ObjectWhere -Object ([ref]$Sender) -FindWhere { $_.Name -eq $ExpectedName } -DigProperties 'Parent' -FindMax 1
            }
            $Array = $ArrayItem.Parent
            $CurrentIndex = $Array.Children.IndexOf($ArrayItem)
            $NewIndexText = $Sender.Text
            if ($ArrayItem -and $Array) {
                if ([int]::TryParse($NewIndexText, [ref]$null)) {
                    $NewIndex = [int]$NewIndexText

                    $TargetIndex = $NewIndex - 1
                    if ($TargetIndex -lt 0) { $TargetIndex = 0 }
                    if ($TargetIndex -ge $Array.Children.Count) { $TargetIndex = $Array.Children.Count - 1 }
                    $Sender.Text = "$($TargetIndex + 1)"

                    if ($TargetIndex -ne $CurrentIndex -and $TargetIndex -ge 0) {
                        Move-ArraySlotItem -ArrayContainer $Array -SourceItem $ArrayItem -TargetIndex $TargetIndex
                    }
                }
                else {
                    Reset-ArrayIndexes ([ref]$Array)
                }
            }
        }
    )
    $IndexBlock

    Stop-FunctionMeasurement -FunctionName 'New-IndexBox'
} # END function New-IndexBox

function New-SearchBar {
    param(
        [string]$WrapperName = $ContentHeaderBorderName
    )
    Start-FunctionMeasurement -FunctionName 'New-SearchBar'

    $SearchBarBorder = New-BaseBorder @{
        Name            = "$WrapperName`_$SearchBarNameSuffix"
        Margin          = '2,1,2,3'
        Padding         = '3'
        BorderThickness = 1
        BorderBrush     = $SearchBarBorderBrush
        Background      = $DialogDarkBackgroundColor
        Visibility      = 'Collapsed'
    }

    $SearchDock = New-BaseDockPanel @{
        LastChildFill = $true
    }
    $SearchBarBorder.AddChild($SearchDock) | Out-Null

    # Close button (Dock Right)
    $CloseButton = New-BaseButton @{
        Content           = $SearchCloseButtonHeader
        Name              = "$WrapperName`_$SearchCloseButtonNameSuffix"
        Width             = 22
        Height            = 20
        Margin            = '2,0,0,0'
        Padding           = '0'
        Background        = 'Transparent'
        Foreground        = $ControlForegroundLightColor
        BorderThickness   = 0
        Cursor            = 'Hand'
        ToolTip           = $SearchCloseButtonToolTip
        VerticalAlignment = 'Center'
        Focusable         = $false
    }
    [System.Windows.Controls.DockPanel]::SetDock($CloseButton, 'Right')
    $SearchDock.Children.Add($CloseButton) | Out-Null

    # Actions Menu Button & Dark-Themed Dropdown Popup (Dock Right)
    $ActionsButton = New-BaseButton @{
        Content           = $SearchActionsButtonHeader
        Name              = "$WrapperName`_$SearchActionsButtonNameSuffix"
        ToolTip           = $SearchActionsButtonToolTip
        Foreground        = $ControlForegroundLightColor
        Background        = $ButtonPrimaryBackgroundColor
        BorderBrush       = $ButtonPrimaryBorderBrush
        BorderThickness   = 1
        Padding           = '4,1,4,1'
        Margin            = '2,0,2,0'
        FontSize          = 10
        FontFamily        = $FontFamily
        Cursor            = 'Hand'
        VerticalAlignment = 'Center'
        Focusable         = $false
    }
    [System.Windows.Controls.DockPanel]::SetDock($ActionsButton, 'Right')
    $SearchDock.Children.Add($ActionsButton) | Out-Null

    $ActionsPopup = New-Object System.Windows.Controls.Primitives.Popup
    $ActionsPopup.PlacementTarget = $ActionsButton
    $ActionsPopup.Placement = [System.Windows.Controls.Primitives.PlacementMode]::Bottom
    $ActionsPopup.StaysOpen = $false
    $ActionsPopup.AllowsTransparency = $true
    $ActionsButton.Tag = $ActionsPopup

    $PopupBorder = New-BaseBorder @{
        Background      = $PopupDarkBackgroundColor
        BorderBrush     = $ControlSecondaryBorderBrush
        BorderThickness = 1
        CornerRadius    = 4
        Padding         = 2
    }
    $ActionsPopup.Child = $PopupBorder

    $PopupStack = New-BaseStackPanel @{
        Orientation = 'Vertical'
    }
    $PopupBorder.Child = $PopupStack

    $MenuItems = @(
        @{ Header = $SearchActionShowMatchesHeader; ToolTip = $SearchActionShowMatchesToolTip; Action = 'ShowOnly'; Type = 'Filter' },
        @{ Header = $SearchActionHideMatchesHeader; ToolTip = $SearchActionHideMatchesToolTip; Action = 'Hide'; Type = 'Filter' },
        @{ Header = $SearchActionShowAllHeader; ToolTip = $SearchActionShowAllToolTip; Action = 'ShowAll'; Type = 'Filter' },
        @{ Separator = $true },
        @{ Header = $SearchActionSortAscendingHeader; ToolTip = $SearchActionSortAscendingToolTip; Action = 'SortAscending'; Type = 'Batch' },
        @{ Header = $SearchActionSortDescendingHeader; ToolTip = $SearchActionSortDescendingToolTip; Action = 'SortDescending'; Type = 'Batch' },
        @{ Separator = $true },
        @{ Header = $SearchActionLockMatchesHeader; ToolTip = $SearchActionLockMatchesToolTip; Action = 'Lock'; Type = 'Batch' },
        @{ Header = $SearchActionUnlockMatchesHeader; ToolTip = $SearchActionUnlockMatchesToolTip; Action = 'Unlock'; Type = 'Batch' },
        @{ Separator = $true },
        @{ Header = $SearchActionRandomizeMatchesHeader; ToolTip = $SearchActionRandomizeMatchesToolTip; Action = 'Random'; Type = 'Batch' },
        @{ Header = $SearchActionClearMatchesHeader; ToolTip = $SearchActionClearMatchesToolTip; Action = 'Clear'; Type = 'Batch' },
        @{ Separator = $true },
        @{ Header = $SearchActionDisableMatchesHeader; ToolTip = $SearchActionDisableMatchesToolTip; Action = 'Disable'; Type = 'Batch' },
        @{ Header = $SearchActionEnableMatchesHeader; ToolTip = $SearchActionEnableMatchesToolTip; Action = 'Enable'; Type = 'Batch' },
        @{ Header = $SearchActionDeleteMatchesHeader; ToolTip = $SearchActionDeleteMatchesToolTip; Action = 'Delete'; Type = 'Batch' }
    )

    :MenuItems foreach ($Item in $MenuItems) {
        if ($Item.ContainsKey('Separator') -and $Item.Separator) {
            $Separator = New-BaseBorder @{
                Height     = 1
                Background = $MainWindowBackgroundColor
                Margin     = '2,3,2,3'
            }
            $PopupStack.Children.Add($Separator) | Out-Null
            continue
        }

        $ItemButton = New-BaseButton @{
            Content                    = $Item.Header
            ToolTip                    = $Item.ToolTip
            Foreground                 = $ControlForegroundLightColor
            Background                 = $TransparentColorBrush
            BorderThickness            = 0
            HorizontalContentAlignment = 'Left'
            Padding                    = '10,5,10,5'
            FontFamily                 = $FontFamily
            FontSize                   = $FontSizes.Dialog
            Cursor                     = 'Hand'
        }

        Add-HoverVisualState -Element $ItemButton `
            -HoverBackground $ButtonPrimaryBackgroundColor `
            -NormalBackground 'Transparent' `
            -HoverForeground '#FFFFFF' `
            -NormalForeground $ControlForegroundLightColor

        $ActionName = $Item.Action
        $ActionType = $Item.Type
        $TargetButton = $ActionsButton
        $ItemButton.Add_Click(({ param($Sender, $EventArgs) Invoke-SearchItemButtonClick $Sender $EventArgs $TargetButton $ActionType $ActionName }).GetNewClosure())

        $PopupStack.Children.Add($ItemButton) | Out-Null
    } # MenuItems foreach

    $ActionsButton.Add_Click({ param($Sender, $EventArgs) Invoke-SearchActionsButtonClick $Sender $EventArgs })

    # Next button (Dock Right)
    $NextButton = New-BaseButton @{
        Content           = $SearchNextButtonHeader
        Name              = "$WrapperName`_$SearchNextButtonNameSuffix"
        Width             = $SmallButtonDimension
        Height            = $SmallButtonDimension
        Margin            = '1,0,1,0'
        Padding           = '0'
        Background        = 'Transparent'
        Foreground        = $ControlForegroundLightColor
        BorderThickness   = 0
        Cursor            = 'Hand'
        ToolTip           = $SearchNextButtonToolTip
        VerticalAlignment = 'Center'
        Focusable         = $false
    }
    [System.Windows.Controls.DockPanel]::SetDock($NextButton, 'Right')
    $SearchDock.Children.Add($NextButton) | Out-Null

    # Previous button (Dock Right)
    $PreviousButton = New-BaseButton @{
        Content           = $SearchPreviousButtonHeader
        Name              = "$WrapperName`_$SearchPrevButtonNameSuffix"
        Width             = $SmallButtonDimension
        Height            = $SmallButtonDimension
        Margin            = '1,0,1,0'
        Padding           = '0'
        Background        = 'Transparent'
        Foreground        = $ControlForegroundLightColor
        BorderThickness   = 0
        Cursor            = 'Hand'
        ToolTip           = $SearchPreviousButtonToolTip
        VerticalAlignment = 'Center'
        Focusable         = $false
    }
    [System.Windows.Controls.DockPanel]::SetDock($PreviousButton, 'Right')
    $SearchDock.Children.Add($PreviousButton) | Out-Null

    # Regular expression toggle button (Dock Right)
    $RegularExpressionButton = New-BaseButton @{
        Content           = $SearchRegularExpressionButtonHeader
        Name              = "$WrapperName`_$SearchRegexButtonNameSuffix"
        Width             = 24
        Height            = $SmallButtonDimension
        Margin            = '2,0,2,0'
        Padding           = '0'
        Background        = $ButtonPrimaryBackgroundColor
        Foreground        = $ControlForegroundLightColor
        BorderBrush       = $ButtonPrimaryBorderBrush
        BorderThickness   = 1
        Cursor            = 'Hand'
        ToolTip           = $SearchRegularExpressionButtonToolTipEnabled
        VerticalAlignment = 'Center'
        Focusable         = $false
        FontWeight        = 'Bold'
        FontSize          = $FontSizes.Dialog
    }
    [System.Windows.Controls.DockPanel]::SetDock($RegularExpressionButton, 'Right')
    $SearchDock.Children.Add($RegularExpressionButton) | Out-Null

    # Match Counter (Dock Right)
    $MatchCount = New-BaseTextBlock @{
        Name              = "$WrapperName`_$SearchCountNameSuffix"
        Text              = ''
        Foreground        = '#C1B8D1'
        FontSize          = 10
        FontFamily        = $FontFamily
        Margin            = '4,0,6,0'
        VerticalAlignment = 'Center'
    }
    [System.Windows.Controls.DockPanel]::SetDock($MatchCount, 'Right')
    $SearchDock.Children.Add($MatchCount) | Out-Null

    # Search Icon (Dock Left)
    $SearchIcon = New-BaseTextBlock @{
        Text              = $SearchBarIcon
        Foreground        = '#EDEAFA'
        VerticalAlignment = 'Center'
        Margin            = '4,0,2,0'
        FontSize          = 11
    }
    [System.Windows.Controls.DockPanel]::SetDock($SearchIcon, 'Left')
    $SearchDock.Children.Add($SearchIcon) | Out-Null

    # Search Input TextBox (Fill Center)
    $SearchInput = New-BaseTextBox @{
        Name              = "$WrapperName`_$SearchInputNameSuffix"
        Background        = $InputDarkBackgroundColor
        Foreground        = $ControlForegroundLightColor
        BorderBrush       = $ControlSecondaryBorderBrush
        BorderThickness   = 1
        FontFamily        = $FontFamily
        FontSize          = 11
        VerticalAlignment = 'Center'
        Padding           = '2'
    }
    $SearchDock.Children.Add($SearchInput) | Out-Null

    # State tracking on Border Tag
    $SearchBarBorder.Tag = @{
        Matches       = [System.Collections.ArrayList]@()
        CurrentIndex  = -1
        UseRegex      = $true
        CompiledRegex = $null
        Query         = ''
        SearchInput   = $SearchInput
        SearchCount   = $MatchCount
        RegexButton   = $RegularExpressionButton
    }

    $SearchInput.Add_TextChanged({
            param($Sender, $EventArgs)
            Invoke-SearchExecution -SearchBox $Sender
        })

    $SearchInput.Add_KeyDown({
            param($Sender, $EventArgs)
            if ($EventArgs.Key -eq 'Escape') {
                Close-SearchBar -ChildElement $Sender
                $EventArgs.Handled = $true
            }
            elseif ($EventArgs.Key -eq 'Enter' -or $EventArgs.Key -eq 'Return') {
                $SearchBar = Resolve-SearchBar $Sender
                if (-not $SearchBar) { $SearchBar = $SearchBarBorder }
                $IsShift = ([System.Windows.Forms.Control]::ModifierKeys -match 'Shift') -or ([System.Windows.Input.Keyboard]::Modifiers -match 'Shift')
                $HasMatches = $SearchBar -and $SearchBar.Tag -and $SearchBar.Tag.Matches -and ($SearchBar.Tag.Matches.Count -gt 0)
                $HasSearchedCurrent = $HasMatches -and ($SearchBar.Tag.Query -eq $Sender.Text) -and ($SearchBar.Tag.CurrentIndex -ge 0)

                if (-not $HasSearchedCurrent) {
                    Invoke-SearchExecution -SearchBox $Sender
                    if ($IsShift) {
                        Step-SearchMatch -ChildElement $Sender -Direction 'Prev'
                    }
                }
                else {
                    if ($IsShift) {
                        Step-SearchMatch -ChildElement $Sender -Direction 'Prev'
                    }
                    else {
                        Step-SearchMatch -ChildElement $Sender -Direction 'Next'
                    }
                }
                $EventArgs.Handled = $true
            }
            elseif ($EventArgs.Key -eq 'R' -and ([System.Windows.Forms.Control]::ModifierKeys -match 'Alt' -or [System.Windows.Input.Keyboard]::Modifiers -match 'Alt')) {
                $RButton = Find-ObjectWhere -Object ([ref]$Sender) -FindWhere { $_.Name -like "*$SearchRegularExpressionButtonNameSuffix" } -DigProperties 'Parent' -FindMax 1
                if ($RButton) {
                    $RButton.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Button]::ClickEvent)))
                    $EventArgs.Handled = $true
                }
            }
        })

    $RegularExpressionButton.Add_Click({ param($Sender, $EventArgs) Invoke-SearchRegularExpressionButtonClick $Sender $EventArgs })
    $NextButton.Add_Click({ param($Sender, $EventArgs) Invoke-SearchStepButtonClick $Sender $EventArgs -Direction 'Next' })
    $PreviousButton.Add_Click({ param($Sender, $EventArgs) Invoke-SearchStepButtonClick $Sender $EventArgs -Direction 'Prev' })
    $CloseButton.Add_Click({ param($Sender, $EventArgs) Invoke-SearchCloseButtonClick $Sender $EventArgs })

    $ReturnValue = $SearchBarBorder
    Stop-FunctionMeasurement -FunctionName 'New-SearchBar'
    return $ReturnValue
} # END function New-SearchBar

function Get-OrCreateSearchBar {
    param([Parameter(Mandatory = $true)]$ContentHeaderBorder)
    Start-FunctionMeasurement -FunctionName "Get-OrCreateSearchBar"
    $TargetBorder = Resolve-TargetElement $ContentHeaderBorder
    if (-not $TargetBorder) { return $null }
    if ($TargetBorder.Tag -is [hashtable] -and $TargetBorder.Tag.ContainsKey('SearchBar') -and $TargetBorder.Tag.SearchBar) {
        return $TargetBorder.Tag.SearchBar
    }

    $ContentHeaderBorderStack = Find-ObjectWhere -Object ([ref]$TargetBorder) -FindWhere { $_.Name -eq $ContentHeaderBorderStackName } -FindMax 1
    if (-not $ContentHeaderBorderStack) { return $null }

    $SearchBar = $ContentHeaderBorderStack.Children | Where-Object { $_.Name -like "*$SearchBarNameSuffix" }
    if ($SearchBar) {
        if ($TargetBorder.Tag -is [hashtable]) { $TargetBorder.Tag.SearchBar = $SearchBar }
        return $SearchBar
    }

    $SearchBar = New-SearchBar -WrapperName $TargetBorder.Name
    $SlotIndex = -1
    for ($Index = 0; $Index -lt $ContentHeaderBorderStack.Children.Count; $Index++) {
        if ($ContentHeaderBorderStack.Children[$Index].Name -eq $ContentSlotElementName) {
            $SlotIndex = $Index
            break
        }
    }
    if ($SlotIndex -ge 0) {
        $ContentHeaderBorderStack.Children.Insert($SlotIndex, $SearchBar)
    }
    else {
        $ContentHeaderBorderStack.Children.Add($SearchBar) | Out-Null
    }

    if (-not ($TargetBorder.Tag -is [hashtable])) { $TargetBorder.Tag = @{} }
    $TargetBorder.Tag.SearchBar = $SearchBar
    Stop-FunctionMeasurement -FunctionName "Get-OrCreateSearchBar"
    return $SearchBar
} # END function Get-OrCreateSearchBar

#endregion #3 Content Controls Elements

#region #3 Button Elements

function Invoke-SearchRegularExpressionButtonClick {
    param($Sender, $EventArgs)
    Start-FunctionMeasurement -FunctionName 'Invoke-SearchRegularExpressionButtonClick'
    $SearchBarBorder = Resolve-SearchBar $Sender
    if (-not $SearchBarBorder) { return }

    $CurrentUseRegularExpression = if ($SearchBarBorder.Tag.ContainsKey('UseRegex')) { $SearchBarBorder.Tag.UseRegex } else { $true }
    $NewUseRegularExpression = -not $CurrentUseRegularExpression
    $SearchBarBorder.Tag.UseRegex = $NewUseRegularExpression

    if ($NewUseRegularExpression) {
        $Sender.Background = $ButtonPrimaryBackgroundColor
        $Sender.BorderBrush = $ButtonPrimaryBorderBrush
        $Sender.ToolTip = $SearchRegularExpressionButtonToolTipEnabled
    }
    else {
        $Sender.Background = $TransparentColorBrush
        $Sender.BorderBrush = $TransparentColorBrush
        $Sender.ToolTip = $SearchRegularExpressionButtonToolTipDisabled
    }

    $SearchInput = Get-SearchBarInput -SearchBar $SearchBarBorder
    if ($SearchInput) {
        Invoke-SearchExecution -SearchBox $SearchInput
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-SearchRegularExpressionButtonClick'
} # END function Invoke-SearchRegularExpressionButtonClick

function Invoke-SearchStepButtonClick {
    param(
        $Sender,
        $EventArgs,
        [ValidateSet('Next', 'Prev')][string]$Direction = 'Next'
    )
    Start-FunctionMeasurement -FunctionName 'Invoke-SearchStepButtonClick'
    Step-SearchMatch -ChildElement $Sender -Direction $Direction

    Stop-FunctionMeasurement -FunctionName 'Invoke-SearchStepButtonClick'
} # END function Invoke-SearchStepButtonClick

function Invoke-SearchCloseButtonClick {
    param($Sender, $EventArgs)
    Start-FunctionMeasurement -FunctionName 'Invoke-SearchCloseButtonClick'
    Close-SearchBar -ChildElement $Sender

    Stop-FunctionMeasurement -FunctionName 'Invoke-SearchCloseButtonClick'
} # END function Invoke-SearchCloseButtonClick

function Set-ContentSlotCollapseState {
    param(
        [Parameter(Mandatory = $true)]$ContentSlotElement,
        [Parameter(Mandatory = $true)][Alias('MinMaxButton')]$MinimizeMaximizeButton,
        $ContentHeaderBorder,
        [Parameter(Mandatory = $true)][bool]$Collapse
    )
    Start-FunctionMeasurement -FunctionName 'Set-ContentSlotCollapseState'
    if (-not $ContentHeaderBorder -and $MinimizeMaximizeButton) {
        $ContentHeaderBorder = Find-ObjectWhere -Object ([ref]$MinimizeMaximizeButton) -FindWhere { $_.Name -eq $ContentHeaderBorderName } -DigProperties 'Parent' -FindMax 1
    }

    if ($Collapse) {
        $ContentSlotElement.Visibility = 'Collapsed'
        $MinimizeMaximizeButton.Header = $MinimizeMaximizeButtonMaximizedIcon
        $MinimizeMaximizeButton.ToolTip = $MinimizeMaximizeButtonMaximizedToolTip
        if ($ContentHeaderBorder) {
            $SearchBar = Find-ObjectWhere -Object ([ref]$ContentHeaderBorder) -FindWhere { $_.Name -like "*$SearchBarNameSuffix" } -FindMax 1
            if ($SearchBar -and $SearchBar.Visibility -eq 'Visible') {
                Close-SearchBar -ChildElement $SearchBar
            }
        }
    }
    else {
        $ContentSlotElement.Visibility = 'Visible'
        $MinimizeMaximizeButton.Header = $MinimizeMaximizeButtonMinimizedIcon
        $MinimizeMaximizeButton.ToolTip = $MinimizeMaximizeButtonMinimizedToolTip
    }

    if ($ContentHeaderBorder) {
        $TitleDock = Find-ObjectWhere -Object ([ref]$ContentHeaderBorder) -FindWhere { $_.Name -eq $ContentHeaderTitleBorderDockName } -FindMax 1
        if ($TitleDock -is [array]) { $TitleDock = $TitleDock[0] }
        if ($TitleDock) {
            $HeaderTitle = Find-ObjectWhere -Object ([ref]$TitleDock) -FindWhere { $_.Name -eq $ContentHeaderTitleValueName } -FindMax 1
            if ($HeaderTitle -is [array]) { $HeaderTitle = $HeaderTitle[0] }
            $HeaderDesc = Find-ObjectWhere -Object ([ref]$TitleDock) -FindWhere { $_.Name -eq $ContentHeaderDescriptionValueName } -FindMax 1
            if ($HeaderDesc -is [array]) { $HeaderDesc = $HeaderDesc[0] }

            $TargetTitleForeground = if ($Collapse) { $HeaderTitleMinimizedForeground } else { $HeaderTitleMaximizedForeground }
            $TargetDescriptionForeground = if ($Collapse) { $HeaderDescriptionMinimizedForeground } else { $HeaderDescriptionMaximizedForeground }

            if ($HeaderTitle) {
                if (-not [string]::IsNullOrEmpty($HeaderTitle.Uid) -and $SearchOriginalStyles.ContainsKey($HeaderTitle.Uid) -and $SearchOriginalStyles[$HeaderTitle.Uid].Type -eq 'TextBlock') {
                    $SearchOriginalStyles[$HeaderTitle.Uid].Foreground = $TargetTitleForeground
                }
                else {
                    $HeaderTitle.Foreground = $TargetTitleForeground
                }
            }
            if ($HeaderDesc) {
                if (-not [string]::IsNullOrEmpty($HeaderDesc.Uid) -and $SearchOriginalStyles.ContainsKey($HeaderDesc.Uid) -and $SearchOriginalStyles[$HeaderDesc.Uid].Type -eq 'TextBlock') {
                    $SearchOriginalStyles[$HeaderDesc.Uid].Foreground = $TargetDescriptionForeground
                }
                else {
                    $HeaderDesc.Foreground = $TargetDescriptionForeground
                }
            }
        }
    }

    Stop-FunctionMeasurement -FunctionName 'Set-ContentSlotCollapseState'
} # END function Set-ContentSlotCollapseState

function Invoke-MinimizeMaximizeButtonClick {
    param($Sender, $EventArgs)
    Start-FunctionMeasurement -FunctionName 'Invoke-MinimizeMaximizeButtonClick'
    if ([System.Windows.Forms.Control]::ModifierKeys -match 'Shift') {
        $AlternateBehavior = $true
    }
    $ChangedChild = $false

    $ContentHeaderBorder = Find-ObjectWhere -Object ([ref]$Sender) -FindWhere { $_.Name -eq $ContentHeaderBorderName } -DigProperties 'Parent' -FindMax 1
    $ContentSlotElement = Find-ObjectWhere -Object ([ref]$ContentHeaderBorder) -FindWhere { $_.Name -eq $ContentSlotElementName } -DepthMax 1 -DepthWhere { $_.Name -eq $ContentSlotElementName } -FindMax 1
    if ($AlternateBehavior) {
        [array]$MinimizeMaximizeButtons = Find-ObjectWhere -Object ([ref]$ContentSlotElement) -FindWhere { $_.Name -eq $MinimizeMaximizeButtonName } -DepthMax 1 -DepthWhere { $_.Name -eq $ContentSlotElementName }
        :MinMaxButtons foreach ($MinimizeMaximizeButton in $MinimizeMaximizeButtons) {
            if ($MinimizeMaximizeButton.Header -eq $Sender.Header) { $ChangedChild = $true }

            $ButtonsContentHeaderBorder = Find-ObjectWhere -Object ([ref]$MinimizeMaximizeButton) -FindWhere { $_.Name -eq $ContentHeaderBorderName } -DigProperties 'Parent' -FindMax 1
            $ButtonsContentSlotElement = Find-ObjectWhere -Object ([ref]$ButtonsContentHeaderBorder) -FindWhere { $_.Name -eq $ContentSlotElementName } -FindMax 1

            Set-ContentSlotCollapseState -ContentSlotElement $ButtonsContentSlotElement `
                -MinimizeMaximizeButton $MinimizeMaximizeButton `
                -ContentHeaderBorder $ButtonsContentHeaderBorder `
                -Collapse ($Sender.Header -eq $MinimizeMaximizeButtonMinimizedIcon)
        } # MinMaxButtons
    }

    if (!$AlternateBehavior -or ($AlternateBehavior -and (-not $ChangedChild -or $Sender.Header -eq $MinimizeMaximizeButtonMaximizedIcon))) {
        Set-ContentSlotCollapseState -ContentSlotElement $ContentSlotElement `
            -MinimizeMaximizeButton $Sender `
            -ContentHeaderBorder $ContentHeaderBorder `
            -Collapse ($Sender.Header -eq $MinimizeMaximizeButtonMinimizedIcon)
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-MinimizeMaximizeButtonClick'
} # END function Invoke-MinimizeMaximizeButtonClick

function Invoke-AddArrayItemButtonClick {
    param($Sender, $EventArgs)
    Start-FunctionMeasurement -FunctionName 'Invoke-AddArrayItemButtonClick'
    if ($Sender -and -not $Sender.IsEnabled) { return }
    $ContentHeaderBorder = Find-ObjectWhere -Object ([ref]$Sender) -FindWhere { $_.Name -eq $ContentHeaderBorderName } -DigProperties 'Parent' -FindMax 1
    if ($ContentHeaderBorder) {
        $Color = '#' + $ContentHeaderBorder.Background.Color.ToString().Substring(3)
        $IndexOfColorSequence = $ColorSequence.IndexOf($Color)

        $ContentSlotElement = Find-ObjectWhere -Object ([ref]$ContentHeaderBorder) -FindWhere { $_.Name -eq $ContentSlotElementName } -FindMax 1

        $NewItem = New-TypeContent -WrapperType 'Border' -Type $Sender.Tag.TrimEnd('[]') -ArrayType 'ArrayItem' -Index $ContentSlotElement.Children.Count -Depth ($IndexOfColorSequence + 1)
        Add-ContentToWrapper ([ref]$ContentHeaderBorder) ([ref]$NewItem)
        Update-ArrayButtonsState -Wrapper $ContentHeaderBorder
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-AddArrayItemButtonClick'
} # END function Invoke-AddArrayItemButtonClick

function Get-QuickSetActionContext {
    param(
        [Parameter(Mandatory)]$Sender,
        [string]$RequireActiveForAction,
        [switch]$IncludeTypeDirectory,
        [switch]$FallbackToDisplayName
    )
    Start-FunctionMeasurement -FunctionName "Get-QuickSetActionContext"
    $TargetWrapper = Get-QuickSetWrapper $Sender
    if (-not $TargetWrapper) { return $null }
    $QSMenu = Get-QuickSetMenuFromSender $Sender

    $ActiveName = if ($TargetWrapper.Tag -is [hashtable] -and $TargetWrapper.Tag.ContainsKey('ActiveQuickSet') -and -not [string]::IsNullOrWhiteSpace($TargetWrapper.Tag.ActiveQuickSet)) {
        $TargetWrapper.Tag.ActiveQuickSet
    }
    elseif ($FallbackToDisplayName) {
        Get-WrapperDisplayName -Wrapper $TargetWrapper
    }
    else {
        $null
    }

    if (-not [string]::IsNullOrWhiteSpace($RequireActiveForAction) -and [string]::IsNullOrWhiteSpace($ActiveName)) {
        $ActionTitle = $RequireActiveForAction.Substring(0, 1).ToUpper() + $RequireActiveForAction.Substring(1)
        [System.Windows.MessageBox]::Show("Please select a QuickSet first to $RequireActiveForAction.", "QuickSet - $ActionTitle", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information) | Out-Null
        return $null
    }

    $Type = $null
    $TypeDirectory = $null
    $ActiveFilePath = $null
    if ($IncludeTypeDirectory) {
        $Type = Get-WrapperTargetType -Wrapper $TargetWrapper
        $TypeDirectory = Get-QuickSetTypeDirectory -Type $Type
        if (-not [string]::IsNullOrWhiteSpace($ActiveName)) {
            $ActiveFilePath = Join-Path $TypeDirectory "$ActiveName.json"
        }
    }

    $ReturnValue = [pscustomobject]@{
        QuickSetMenu   = $QuickSetMenu
        TargetWrapper  = $TargetWrapper
        ActiveName     = $ActiveName
        Type           = $Type
        TypeDirectory  = $TypeDirectory
        ActiveFilePath = $ActiveFilePath
    }
    Stop-FunctionMeasurement -FunctionName "Get-QuickSetActionContext"
    return $ReturnValue
} # END function Get-QuickSetActionContext

function Request-ValidatedQuickSetTarget {
    param(
        [Parameter(Mandatory)][string]$Title,
        [Parameter(Mandatory)][string]$Prompt,
        [string]$DefaultValue,
        [Parameter(Mandatory)][string]$TypeDirectory,
        [string]$RejectIfSameAs,
        [string]$SkipConfirmForName
    )
    Start-FunctionMeasurement -FunctionName "Request-ValidatedQuickSetTarget"
    $RawName = Show-QuickSetInputDialog -Title $Title -Prompt $Prompt -DefaultValue $DefaultValue
    if ([string]::IsNullOrWhiteSpace($RawName)) {
        Stop-FunctionMeasurement -FunctionName "Request-ValidatedQuickSetTarget"
        return $null
    }

    $SanitizedName = ($RawName.Trim() -replace '[\\/:*?"<>|]', '_')
    if ([string]::IsNullOrWhiteSpace($SanitizedName)) {
        Stop-FunctionMeasurement -FunctionName "Request-ValidatedQuickSetTarget"
        return $null
    }
    if (-not [string]::IsNullOrWhiteSpace($RejectIfSameAs) -and $SanitizedName -eq $RejectIfSameAs) {
        Stop-FunctionMeasurement -FunctionName "Request-ValidatedQuickSetTarget"
        return $null
    }

    $TargetFilePath = Join-Path $TypeDirectory "$SanitizedName.json"
    if (Test-Path -LiteralPath $TargetFilePath) {
        $Confirm = if ($SkipConfirmForName -and $SanitizedName -ieq $SkipConfirmForName) { $true } else { Show-QuickSetConfirmDialog -Title "Overwrite QuickSet" -Message "A QuickSet named '$SanitizedName' already exists. Overwrite it?" }
        if (-not $Confirm) {
            Stop-FunctionMeasurement -FunctionName "Request-ValidatedQuickSetTarget"
            return $null
        }
    }

    $ReturnValue = [pscustomobject]@{
        Name     = $SanitizedName
        FilePath = $TargetFilePath
    }
    Stop-FunctionMeasurement -FunctionName "Request-ValidatedQuickSetTarget"
    return $ReturnValue
} # END function Request-ValidatedQuickSetTarget

function Invoke-QuickSetRefreshButtonClick {
    param($Sender, $EventArgs)
    Start-FunctionMeasurement -FunctionName 'Invoke-QuickSetRefreshButtonClick'
    $ActionContext = Get-QuickSetActionContext -Sender $Sender
    if ($ActionContext -and $ActionContext.QSMenu) {
        Update-QuickSetSubMenu -QuickSetMenuItem $ActionContext.QSMenu -Wrapper $ActionContext.TargetWrapper
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-QuickSetRefreshButtonClick'
} # END function Invoke-QuickSetRefreshButtonClick

function Invoke-QuickSetSaveButtonClick {
    param($Sender, $EventArgs)
    Start-FunctionMeasurement -FunctionName 'Invoke-QuickSetSaveButtonClick'
    $ActionContext = Get-QuickSetActionContext -Sender $Sender -RequireActiveForAction 'save'
    if (-not $ActionContext) { return }

    if (-not [string]::IsNullOrWhiteSpace($ActionContext.ActiveName)) {
        $null = Save-QuickSetFile -Wrapper $ActionContext.TargetWrapper -QuickSetName $ActionContext.ActiveName
        if ($ActionContext.QSMenu) {
            Update-QuickSetSubMenu -QuickSetMenuItem $ActionContext.QSMenu -Wrapper $ActionContext.TargetWrapper
        }
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-QuickSetSaveButtonClick'
} # END function Invoke-QuickSetSaveButtonClick

function Invoke-QuickSetRenameButtonClick {
    param($Sender, $EventArgs)
    Start-FunctionMeasurement -FunctionName 'Invoke-QuickSetRenameButtonClick'
    $ActionContext = Get-QuickSetActionContext -Sender $Sender -RequireActiveForAction 'rename' -IncludeTypeDirectory
    if (-not $ActionContext) { return }

    if (-not (Test-Path -LiteralPath $ActionContext.ActiveFilePath)) {
        [System.Windows.MessageBox]::Show("QuickSet file not found on disk: $($ActionContext.ActiveName).json", "QuickSet", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Warning) | Out-Null
        return
    }

    $Target = Request-ValidatedQuickSetTarget -Title "Rename QuickSet" -Prompt "Enter new name for '$($ActionContext.ActiveName)':" -DefaultValue $ActionContext.ActiveName -TypeDirectory $ActionContext.TypeDirectory -RejectIfSameAs $ActionContext.ActiveName
    if (-not $Target) { return }

    Move-Item -LiteralPath $ActionContext.ActiveFilePath -Destination $Target.FilePath -Force
    $null = Save-QuickSetFile -Wrapper $ActionContext.TargetWrapper -QuickSetName $Target.Name


    if ($ActionContext.QuickSetMenu) {
        Update-QuickSetSubMenu -QuickSetMenuItem $ActionContext.QuickSetMenu -Wrapper $ActionContext.TargetWrapper
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-QuickSetRenameButtonClick'
} # END function Invoke-QuickSetRenameButtonClick

function Invoke-QuickSetSaveAsButtonClick {
    param($Sender, $EventArgs)
    Start-FunctionMeasurement -FunctionName 'Invoke-QuickSetSaveAsButtonClick'
    $ActionContext = Get-QuickSetActionContext -Sender $Sender -IncludeTypeDirectory -FallbackToDisplayName
    if (-not $ActionContext) { return }

    $TypeNameDisplay = if ($ActionContext.Type -is [type]) { $ActionContext.Type.Name } else { $ActionContext.Type.ToString().Split('.')[-1] }
    $Target = Request-ValidatedQuickSetTarget -Title "Save QuickSet As" -Prompt "Enter QuickSet name for $($TypeNameDisplay):" -DefaultValue $ActionContext.ActiveName -TypeDirectory $ActionContext.TypeDirectory -SkipConfirmForName $ActionContext.ActiveName
    if (-not $Target) { return }

    $null = Save-QuickSetFile -Wrapper $ActionContext.TargetWrapper -QuickSetName $Target.Name

    if ($ActionContext.QuickSetMenu) {
        Set-QuickSetActiveButtonsState -QuickSetMenuItem $ActionContext.QuickSetMenu -IsEnabled $true
        Update-QuickSetSubMenu -QuickSetMenuItem $ActionContext.QuickSetMenu -Wrapper $ActionContext.TargetWrapper
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-QuickSetSaveAsButtonClick'
} # END function Invoke-QuickSetSaveAsButtonClick

function Invoke-QuickSetDeleteButtonClick {
    param($Sender, $EventArgs)
    Start-FunctionMeasurement -FunctionName 'Invoke-QuickSetDeleteButtonClick'
    $ActionContext = Get-QuickSetActionContext -Sender $Sender -RequireActiveForAction 'delete' -IncludeTypeDirectory
    if (-not $ActionContext) { return }

    $Confirm = Show-QuickSetConfirmDialog -Title "Delete QuickSet" -Message "Are you sure you want to delete QuickSet '$($ActionContext.ActiveName)'?"
    if (-not $Confirm) { return }

    if (Test-Path -LiteralPath $ActionContext.ActiveFilePath) {
        Remove-Item -LiteralPath $ActionContext.ActiveFilePath -Force -ErrorAction SilentlyContinue
    }

    $ActionContext.TargetWrapper.Tag.ActiveQuickSet = $null
    Update-QuickSetBadge -Wrapper $ActionContext.TargetWrapper -DisplayName $null
    if ($ActionContext.QSMenu) {
        Set-QuickSetActiveButtonsState -QuickSetMenuItem $ActionContext.QSMenu -IsEnabled $false
        Update-QuickSetSubMenu -QuickSetMenuItem $ActionContext.QSMenu -Wrapper $ActionContext.TargetWrapper
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-QuickSetDeleteButtonClick'
} # END function Invoke-QuickSetDeleteButtonClick

function Invoke-QuickSetClearButtonClick {
    param($Sender, $EventArgs)
    Start-FunctionMeasurement -FunctionName 'Invoke-QuickSetClearButtonClick'
    try {
        $ActionContext = Get-QuickSetActionContext -Sender $Sender
        if (-not $ActionContext) { return }
        Reset-WrapperQuickSet -Wrapper $ActionContext.TargetWrapper -SaveCurrentValues -QuickSetMenuItem $ActionContext.QSMenu
    }
    catch {
        Show-QuickSetErrorMessageBox -Action 'saving' -ErrorRecord $_
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-QuickSetClearButtonClick'
} # END function Invoke-QuickSetClearButtonClick

function Invoke-QuickSetCloseButtonClick {
    param($Sender, $EventArgs)
    Start-FunctionMeasurement -FunctionName 'Invoke-QuickSetCloseButtonClick'
    try {
        $ActionContext = Get-QuickSetActionContext -Sender $Sender
        if (-not $ActionContext) { return }
        Reset-WrapperQuickSet -Wrapper $ActionContext.TargetWrapper -QuickSetMenuItem $ActionContext.QSMenu
    }
    catch {
        Show-QuickSetErrorMessageBox -Action 'closing' -ErrorRecord $_
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-QuickSetCloseButtonClick'
} # END function Invoke-QuickSetCloseButtonClick

function Invoke-ClearButtonClick {
    param($Sender, $EventArgs)
    Start-FunctionMeasurement -FunctionName 'Invoke-ClearButtonClick'
    $ContentWrapper = Get-ContentWrapperFromButton -Button $Sender -Suffix $ClearButtonNameSuffix
    if ($ContentWrapper) { Clear-WrapperContent ([ref]$ContentWrapper) }

    Stop-FunctionMeasurement -FunctionName 'Invoke-ClearButtonClick'
} # END function Invoke-ClearButtonClick

function Invoke-RandomValuesButtonClick {
    param($Sender, $EventArgs)
    Start-FunctionMeasurement -FunctionName 'Invoke-RandomValuesButtonClick'
    $ContentWrapper = Get-ContentWrapperFromButton -Button $Sender -Suffix $RandomValuesButtonNameSuffix
    if ($ContentWrapper) { Set-WrapperRandomContent ([ref]$ContentWrapper) }

    Stop-FunctionMeasurement -FunctionName 'Invoke-RandomValuesButtonClick'
} # END function Invoke-RandomValuesButtonClick

function Invoke-RandomValuesSettingsButtonClick {
    param($Sender, $EventArgs)
    Start-FunctionMeasurement -FunctionName 'Invoke-RandomValuesSettingsButtonClick'
    $TargetElement = if ($Sender -and $Sender.TemplatedParent) { $Sender.TemplatedParent } else { $Sender }
    $ContentWrapper = Get-ContentWrapperFromButton -Button $TargetElement -Suffix $RandomValuesButtonNameSuffix
    if (-not $ContentWrapper -and $script:UniversalSharedMenu -and $script:UniversalSharedMenu.Tag -is [hashtable]) {
        $ContentWrapper = $script:UniversalSharedMenu.Tag.ActiveWrapper
    }

    if ($script:UniversalSharedMenu) {
        $ButtonMenuItem = Find-ObjectWhere -Object ([ref]$script:UniversalSharedMenu) -FindWhere { $_.Name -eq $ButtonMenuName } -FindMax 1
        if ($ButtonMenuItem) { $ButtonMenuItem.IsSubmenuOpen = $false }
    }

    $ConfigurationResult = Show-RandomValuesConfigurationDialog -Wrapper $ContentWrapper
    if ($ConfigurationResult -and $ConfigurationResult.SaveAndUse -and $ContentWrapper) {
        Set-WrapperRandomContent -Wrapper ([ref]$ContentWrapper)
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-RandomValuesSettingsButtonClick'
} # END function Invoke-RandomValuesSettingsButtonClick

function Invoke-DisableEnableButtonClick {
    param($Sender, $EventArgs)
    Start-FunctionMeasurement -FunctionName 'Invoke-DisableEnableButtonClick'
    $TargetWrapper = Resolve-ActionTargetWrapper -Sender $Sender
    if (-not $TargetWrapper) {
        Stop-FunctionMeasurement -FunctionName 'Invoke-DisableEnableButtonClick'
        return
    }

    if ((Get-IsLocked $TargetWrapper)) {
        Stop-FunctionMeasurement -FunctionName 'Invoke-DisableEnableButtonClick'
        return
    }

    $IsAll = ($Sender.Header -like '* All') -or ($Sender.Tag -is [hashtable] -and $Sender.Tag.IsAll)
    $IsDisableAction = ($Sender.Header -like 'Disable*')

    if ($IsAll) {
        $NewDisabledState = $IsDisableAction
        $ContentSlot = Get-WrapperContentSlot -Wrapper $TargetWrapper
        if ($ContentSlot) {
            foreach ($Child in @($ContentSlot.Children)) {
                if (Get-IsLocked $Child) { continue }
                Set-TargetDisabledState -Target $Child -IsDisabled $NewDisabledState
            }
        }
        if (-not ($TargetWrapper.Tag -is [hashtable])) { $TargetWrapper.Tag = @{} }
        $TargetWrapper.Tag.IsDisabled = $NewDisabledState
        $Sender.Header = if ($NewDisabledState) { 'Enable All' } else { 'Disable All' }
        $Sender.ToolTip = if ($NewDisabledState) { $DisableEnableButtonAllToolTipDisabled } else { $DisableEnableButtonAllToolTipEnabled }
    }
    else {
        $CurrentlyDisabled = ($TargetWrapper.Tag -is [hashtable] -and $TargetWrapper.Tag.ContainsKey('IsDisabled') -and $TargetWrapper.Tag.IsDisabled)
        $NewDisabledState = if ($IsDisableAction) { $true } elseif ($Sender.Header -like 'Enable*') { $false } else { -not $CurrentlyDisabled }
        Set-TargetDisabledState -Target $TargetWrapper -IsDisabled $NewDisabledState
        $Sender.Header = if ($NewDisabledState) { 'Enable' } else { 'Disable' }
        $Sender.ToolTip = if ($NewDisabledState) { $DisableEnableButtonToolTipDisabled } else { $DisableEnableButtonToolTipEnabled }
    }

    if ($script:UniversalSharedMenu -and $script:UniversalSharedMenu.Tag -is [hashtable] -and $script:UniversalSharedMenu.Tag.ActiveWrapper -eq $TargetWrapper) {
        Update-UniversalMenuActionsVisibility -TargetWrapper $TargetWrapper
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-DisableEnableButtonClick'
} # END function Invoke-DisableEnableButtonClick

function Invoke-DeleteButtonClick {
    param($Sender, $EventArgs)
    Start-FunctionMeasurement -FunctionName 'Invoke-DeleteButtonClick'
    if ((Get-IsLocked $Sender)) { return }
    $ContentWrapper = Get-ContentWrapperFromButton -Button $Sender -Suffix $DeleteButtonNameSuffix
    if (-not $ContentWrapper) { return }

    $IsAll = $Sender.Header -like '* All'
    if ($IsAll) {
        $ContentSlotElement = Get-WrapperContentSlot -Wrapper $ContentWrapper
        if ($ContentSlotElement) {
            Clear-ContentSlotArrayItems -ContentSlot $ContentSlotElement -ContainerWrapper $ContentWrapper
        }
    }
    else {
        [void](Remove-ArraySlotItem -TargetItem $ContentWrapper -SyncSlotState)
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-DeleteButtonClick'
} # END function Invoke-DeleteButtonClick

function Invoke-SearchButtonClick {
    param($Sender, $EventArgs)
    Start-FunctionMeasurement -FunctionName 'Invoke-SearchButtonClick'
    if ($Sender -and -not $Sender.IsEnabled) { return }
    $ContentHeaderBorder = Get-ParentWrapperBorder -Element $Sender -HeaderOnly
    if (-not $ContentHeaderBorder) { return }

    $ContentHeaderBorderStack = Find-ObjectWhere -Object ([ref]$ContentHeaderBorder) -FindWhere { $_.Name -eq $ContentHeaderBorderStackName } -FindMax 1
    if (-not $ContentHeaderBorderStack) { return }

    $SearchBar = if ($ContentHeaderBorder.Tag -is [hashtable] -and $ContentHeaderBorder.Tag.SearchBar) { $ContentHeaderBorder.Tag.SearchBar } else { Get-OrCreateSearchBar -ContentHeaderBorder $ContentHeaderBorder }
    if (-not $SearchBar) { return }

    if ($SearchBar.Visibility -eq 'Visible') {
        Close-SearchBar -ChildElement $SearchBar
    }
    else {
        $ContentSlot = $ContentHeaderBorderStack.Children | Where-Object { $_.Name -eq $ContentSlotElementName }
        if ($ContentSlot -and $ContentSlot.Visibility -ne 'Visible') {
            $MinimizeMaximizeButton = Resolve-TargetElement (Find-ObjectWhere -Object ([ref]$ContentHeaderBorder) -FindWhere { $_.Name -eq $MinimizeMaximizeButtonName } -FindMax 1)
            if ($MinimizeMaximizeButton) {
                Set-ContentSlotCollapseState -ContentSlotElement $ContentSlot -MinimizeMaximizeButton $MinimizeMaximizeButton -ContentHeaderBorder $ContentHeaderBorder -Collapse $false
            }
            else {
                $ContentSlot.Visibility = 'Visible'
            }
        }

        $Menu = Get-WrapperMenu -Wrapper $ContentHeaderBorder
        if ($Menu) {
            $SearchButton = Resolve-TargetElement (Find-ObjectWhere -Object ([ref]$Menu) -FindWhere { $_.Name -like "*$SearchButtonNameSuffix" } -FindMax 1)
            if (-not $SearchButton) {
                $SearchButton = New-SearchButton -ActionFrom $ContentHeaderBorder.Name -Header $SearchButtonIcon -Icon $null
                $SearchButton.ToolTip = $SearchButtonToolTipActive
                $InsertIndex = Get-MenuRelativeInsertIndex -MenuContainer $Menu -Item $SearchButton -MenuType 'CustomMenu'
                [void]$Menu.Items.Insert($InsertIndex, $SearchButton)
            }
            else {
                $SearchButton.Header = $SearchButtonIcon
                $SearchButton.Icon = $null
                $SearchButton.ToolTip = $SearchButtonToolTipActive
                $SearchButton.Visibility = 'Visible'
            }
        }

        Detach-UniversalSharedMenu -TargetWrapper $ContentHeaderBorder

        $SearchBar.Visibility = 'Visible'
        $SearchInput = Get-SearchBarInput -SearchBar $SearchBar
        if ($SearchInput) {
            if (-not [string]::IsNullOrWhiteSpace($SearchInput.Text)) { Invoke-SearchExecution -SearchBox $SearchInput }
            $SearchInput.Focus()
            $SearchInput.SelectAll()
        }
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-SearchButtonClick'
} # END function Invoke-SearchButtonClick

function Invoke-LockUnlockButtonClick {
    param($Sender, $EventArgs)
    Start-FunctionMeasurement -FunctionName 'Invoke-LockUnlockButtonClick'
    $TargetWrapper = Resolve-ActionTargetWrapper -Sender $Sender
    if (-not $TargetWrapper) {
        Stop-FunctionMeasurement -FunctionName 'Invoke-LockUnlockButtonClick'
        return
    }

    $CurrentlyLocked = ($TargetWrapper.Tag -is [hashtable] -and $TargetWrapper.Tag.ContainsKey('IsLocked') -and $TargetWrapper.Tag.IsLocked)
    $NewLockedState = -not $CurrentlyLocked

    Set-TargetLockedState -Target $TargetWrapper -IsLocked $NewLockedState

    Stop-FunctionMeasurement -FunctionName 'Invoke-LockUnlockButtonClick'
} # END function Invoke-LockUnlockButtonClick

function New-ActionMenuItem {
    param(
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)]$Header,
        $Icon,
        $ToolTip,
        $Tag,
        [scriptblock]$OnClick,
        [switch]$IsLockable,
        [switch]$ShowOnDisabled,
        [scriptblock]$OnToolTipOpening
    )
    Start-FunctionMeasurement -FunctionName "New-ActionMenuItem"
    $Parameters = @{
        Name   = $Name
        Header = $Header
    }
    if ($null -ne $Icon) {
        $Parameters.Icon = $Icon
    }
    if ($null -ne $ToolTip) {
        $Parameters.ToolTip = $ToolTip
    }
    if ($null -ne $Tag) {
        $Parameters.Tag = $Tag
    }
    $MenuItem = New-BaseMenuItem $Parameters
    if ($ShowOnDisabled) {
        [System.Windows.Controls.ToolTipService]::SetShowOnDisabled($MenuItem, $true)
    }
    if ($null -ne $OnClick) {
        $MenuItem.Add_Click($OnClick)
    }
    if ($IsLockable) {
        Add-LockableButtonToolTip -Button $MenuItem -ToolTip $ToolTip
    }
    if ($null -ne $OnToolTipOpening) {
        $MenuItem.Add_ToolTipOpening($OnToolTipOpening)
    }
    $ReturnValue = $MenuItem
    Stop-FunctionMeasurement -FunctionName "New-ActionMenuItem"
    return $ReturnValue
} # END function New-ActionMenuItem

function New-MinimizeMaximizeButton {
    Start-FunctionMeasurement -FunctionName 'New-MinimizeMaximizeButton'
    $ReturnValue = New-ActionMenuItem `
        -Name $MinimizeMaximizeButtonName `
        -Header $MinimizeMaximizeButtonMinimizedIcon `
        -ToolTip $MinimizeMaximizeButtonMinimizedToolTip `
        -OnClick { param($Sender, $EventArgs) Invoke-MinimizeMaximizeButtonClick $Sender $EventArgs }
    Stop-FunctionMeasurement -FunctionName 'New-MinimizeMaximizeButton'
    return $ReturnValue
} # END function New-MinimizeMaximizeButton

function New-AddArrayItemButton {
    param( [type]$Type )
    Start-FunctionMeasurement -FunctionName 'New-AddArrayItemButton'
    $ReturnValue = New-ActionMenuItem `
        -Name $AddArrayItemButtonName `
        -Header $AddArrayItemButtonIcon `
        -ToolTip $AddArrayItemButtonToolTip `
        -Tag $Type.FullName `
        -OnClick { param($Sender, $EventArgs) Invoke-AddArrayItemButtonClick $Sender $EventArgs } `
        -IsLockable
    Stop-FunctionMeasurement -FunctionName 'New-AddArrayItemButton'
    return $ReturnValue
} # END function New-AddArrayItemButton

function New-QuickSetMenuItem {
    param(
        [string]$ActionFrom = $ContentHeaderBorderName,
        [bool]$IsConstruct = $false
    )
    Start-FunctionMeasurement -FunctionName 'New-QuickSetMenuItem'

    $QuickSetMenu = New-BaseMenuItem @{
        Name    = "$ActionFrom`_$QuickSetMenuNameSuffix"
        Header  = $QuickSetHeader
        Icon    = $QuickSetIcon
        ToolTip = $QuickSetToolTip
    }

    $SetMenu = New-BaseMenuItem @{
        Name    = "$ActionFrom`_$QuickSetSetMenuNameSuffix"
        Header  = $QuickSetSetMenuHeader
        Icon    = $QuickSetSetMenuIcon
        ToolTip = $QuickSetSetMenuToolTip
    }
    [System.Windows.Controls.ToolTipService]::SetShowOnDisabled($SetMenu, $true)
    $QuickSetMenu.Items.Add($SetMenu) | Out-Null

    $RefreshButton = New-ActionMenuItem `
        -Name "$ActionFrom`_$QuickSetRefreshButtonNameSuffix" `
        -Header $QuickSetRefreshButtonHeader `
        -Icon $QuickSetRefreshButtonIcon `
        -ToolTip $QuickSetRefreshButtonToolTip `
        -OnClick { param($Sender, $EventArgs) Invoke-QuickSetRefreshButtonClick $Sender $EventArgs } `
        -ShowOnDisabled
    $QuickSetMenu.Items.Add($RefreshButton) | Out-Null
    $QuickSetMenu.Items.Add((New-BaseSeparator)) | Out-Null

    $SaveButton = New-ActionMenuItem `
        -Name "$ActionFrom`_$QuickSetSaveButtonNameSuffix" `
        -Header $QuickSetSaveButtonHeader `
        -Icon $QuickSetSaveButtonIcon `
        -ToolTip $QuickSetSaveButtonToolTip `
        -OnClick { param($Sender, $EventArgs) Invoke-QuickSetSaveButtonClick $Sender $EventArgs } `
        -ShowOnDisabled
    $SaveButton.IsEnabled = $false
    $QuickSetMenu.Items.Add($SaveButton) | Out-Null

    $SaveAsButton = New-ActionMenuItem `
        -Name "$ActionFrom`_$QuickSetSaveAsButtonNameSuffix" `
        -Header $QuickSetSaveAsButtonHeader `
        -Icon $QuickSetSaveAsButtonIcon `
        -ToolTip $QuickSetSaveAsButtonToolTip `
        -OnClick { param($Sender, $EventArgs) Invoke-QuickSetSaveAsButtonClick $Sender $EventArgs } `
        -ShowOnDisabled
    $SaveAsButton.IsEnabled = $IsConstruct
    $QuickSetMenu.Items.Add($SaveAsButton) | Out-Null

    $RenameButton = New-ActionMenuItem `
        -Name "$ActionFrom`_$QuickSetRenameButtonNameSuffix" `
        -Header $QuickSetRenameButtonHeader `
        -Icon $QuickSetRenameButtonIcon `
        -ToolTip $QuickSetRenameButtonToolTip `
        -OnClick { param($Sender, $EventArgs) Invoke-QuickSetRenameButtonClick $Sender $EventArgs } `
        -ShowOnDisabled
    $RenameButton.IsEnabled = $false
    $QuickSetMenu.Items.Add($RenameButton) | Out-Null
    $QuickSetMenu.Items.Add((New-BaseSeparator)) | Out-Null

    $ClearButton = New-ActionMenuItem `
        -Name "$ActionFrom`_$QuickSetClearButtonNameSuffix" `
        -Header $QuickSetClearButtonHeader `
        -Icon $QuickSetClearButtonIcon `
        -ToolTip $QuickSetClearButtonToolTip `
        -OnClick { param($Sender, $EventArgs) Invoke-QuickSetClearButtonClick $Sender $EventArgs } `
        -ShowOnDisabled
    $ClearButton.IsEnabled = $false
    $QuickSetMenu.Items.Add($ClearButton) | Out-Null

    $CloseButton = New-ActionMenuItem `
        -Name "$ActionFrom`_$QuickSetCloseButtonNameSuffix" `
        -Header $QuickSetCloseButtonHeader `
        -Icon $QuickSetCloseButtonIcon `
        -ToolTip $QuickSetCloseButtonToolTip `
        -OnClick { param($Sender, $EventArgs) Invoke-QuickSetCloseButtonClick $Sender $EventArgs } `
        -ShowOnDisabled
    $CloseButton.IsEnabled = $false
    $QuickSetMenu.Items.Add($CloseButton) | Out-Null

    $DeleteButton = New-ActionMenuItem `
        -Name "$ActionFrom`_$QuickSetDeleteButtonNameSuffix" `
        -Header $QuickSetDeleteButtonHeader `
        -Icon $QuickSetDeleteButtonIcon `
        -ToolTip $QuickSetDeleteButtonToolTip `
        -OnClick { param($Sender, $EventArgs) Invoke-QuickSetDeleteButtonClick $Sender $EventArgs } `
        -ShowOnDisabled
    $DeleteButton.IsEnabled = $false
    $QuickSetMenu.Items.Add($DeleteButton) | Out-Null

    # Populate the Set submenu once, the first time the QuickSet menu is opened
    $LoadedState = @{ HasRefreshed = $false }
    $QuickSetMenu.Add_SubmenuOpened(({
                param($Sender, $EventArgs)
                if ($EventArgs.Source -ne $Sender) { return }
                if ($LoadedState.HasRefreshed) { return }
                $LoadedState.HasRefreshed = $true
                Invoke-QuickSetRefreshButtonClick $Sender $EventArgs
            }).GetNewClosure())

    $ReturnValue = $QuickSetMenu
    Stop-FunctionMeasurement -FunctionName 'New-QuickSetMenuItem'
    return $ReturnValue
} # END function New-QuickSetMenuItem

function Test-IsSimpleContentType {
    param($Type)
    Start-FunctionMeasurement -FunctionName "Test-IsSimpleContentType"
    if (-not $Type) { return $true }
    $ResolvedType = if ($Type -is [type]) { $Type } else { $Type -as [type] }
    if (-not $ResolvedType) { return $true }
    if ($ResolvedType.IsArray) {
        $ResolvedType = $ResolvedType.GetElementType()
    }
    if ($ResolvedType.IsEnum) { return $true }
    $FullName = $ResolvedType.FullName.TrimEnd('[]')
    if (@('System.String', 'System.Boolean', 'System.DateTime', 'System.Char', 'System.Single', 'System.Double', 'System.Decimal') -contains $FullName) {
        return $true
    }
    if ($FullName -like 'System.Int*' -or $FullName -like 'System.UInt*') {
        return $true
    }
    Stop-FunctionMeasurement -FunctionName "Test-IsSimpleContentType"
    return $false
} # END function Test-IsSimpleContentType

function Get-WrapperSortableScalarValue {
    param(
        [Parameter(Mandatory)]$Wrapper,
        [switch]$SortByArrayCount
    )
    Start-FunctionMeasurement -FunctionName "Get-WrapperSortableScalarValue"
    $Target = Resolve-TargetElement $Wrapper
    if (-not $Target) { return $null }

    $Tag = if ($Target.Tag -is [hashtable]) { $Target.Tag } else { @{} }
    if ($Tag.IsArray -and $Tag.ContentSlot) {
        if ($SortByArrayCount) {
            $NestedCount = if ($Tag.ContentSlot.Children) { [int]$Tag.ContentSlot.Children.Count } else { 0 }
            if ($NestedCount -le 0) { return $null }
            return $NestedCount
        }
        $Parts = [System.Collections.ArrayList]@()
        foreach ($Child in @($Tag.ContentSlot.Children)) {
            $ChildValue = Get-WrapperSortableScalarValue -Wrapper $Child
            if ($null -ne $ChildValue -and -not ($ChildValue -is [string] -and [string]::IsNullOrWhiteSpace($ChildValue))) {
                [void]$Parts.Add($ChildValue.ToString())
            }
        }
        if ($Parts.Count -eq 0) { return $null }
        return ($Parts -join ', ')
    }

    $StopAtChild = { @($ContentHeaderBorderName, $ContentBorderName) -contains $_.Name }
    $Content = if ($Target.Name -eq $ContentElementName) { $Target } else {
        Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -eq $ContentElementName } -DepthMax 0 -DepthWhere $StopAtChild -FindMax 1
    }
    if ($Content -is [array]) { $Content = $Content[0] }

    if ($Content) {
        $RawValue = Get-ContentValue -Object $Content
        if ($null -eq $RawValue -or ($RawValue -is [string] -and [string]::IsNullOrWhiteSpace($RawValue))) {
            return $null
        }
        if ($RawValue -is [bool]) {
            return [int]$RawValue
        }
        if ($Content.Tag -is [hashtable] -and $Content.Tag.ContainsKey('TargetType') -and $Content.Tag.TargetType) {
            $TargetTypeName = $Content.Tag.TargetType.FullName
            if ($TargetTypeName -like 'System.Int*' -or $TargetTypeName -like 'System.UInt*' -or @('System.Single', 'System.Double', 'System.Decimal') -contains $TargetTypeName) {
                $ParsedNumber = [decimal]0
                if ([decimal]::TryParse($RawValue.ToString().Trim(), [ref]$ParsedNumber)) {
                    return $ParsedNumber
                }
            }
        }
        return $RawValue.ToString()
    }

    $DateTimePicker = Find-ObjectWhere -Object ([ref]$Target) -FindWhere { $_.Name -eq $CustomDateTimePickerName } -DepthMax 0 -DepthWhere $StopAtChild -FindMax 1
    if ($DateTimePicker -is [array]) { $DateTimePicker = $DateTimePicker[0] }
    if ($DateTimePicker) {
        $RawDate = Get-ContentValue -Object $DateTimePicker
        if ($null -eq $RawDate -or ($RawDate -is [string] -and [string]::IsNullOrWhiteSpace($RawDate))) {
            return $null
        }
        $ParsedDate = [DateTime]::MinValue
        if ([DateTime]::TryParse($RawDate.ToString().Trim(), [ref]$ParsedDate)) {
            return $ParsedDate
        }
        return $RawDate.ToString()
    }

    Stop-FunctionMeasurement -FunctionName "Get-WrapperSortableScalarValue"
    return $null
} # END function Get-WrapperSortableScalarValue

function Get-ArrayItemSortKey {
    param(
        [Parameter(Mandatory)]$ItemWrapper,
        [string[]]$PropertyPath = @(),
        [switch]$SortByTitle,
        [switch]$SortByArrayCount
    )
    Start-FunctionMeasurement -FunctionName "Get-ArrayItemSortKey"
    $TargetItem = Resolve-TargetElement $ItemWrapper
    if (-not $TargetItem) { return $null }

    $CurrentWrapper = $TargetItem
    if ($PropertyPath -and $PropertyPath.Count -gt 0) {
        foreach ($StepName in $PropertyPath) {
            if (-not $CurrentWrapper) { return $null }
            $CurrentTag = if ($CurrentWrapper.Tag -is [hashtable]) { $CurrentWrapper.Tag } else { @{} }
            $ConstructPanel = if ($CurrentTag.IsConstruct -and $CurrentTag.Construct) {
                $CurrentTag.Construct
            }
            else {
                Find-ObjectWhere -Object ([ref]$CurrentWrapper) -FindWhere { $_.Name -eq $ConstructName } -DepthMax 1 -DepthWhere { $_.Name -eq $ConstructName } -FindMax 1
            }
            if ($ConstructPanel -is [array]) { $ConstructPanel = $ConstructPanel[0] }
            if (-not $ConstructPanel -or -not $ConstructPanel.Children) { return $null }

            $MatchedChild = $null
            foreach ($Child in @($ConstructPanel.Children)) {
                $ChildTitle = Find-Title $Child
                $ParamName = if ($ChildTitle) { ($ChildTitle.Split('-')[0]).Trim() } else { $Child.Name }
                if ($ParamName -eq $StepName) {
                    $MatchedChild = $Child
                    break
                }
            }
            $CurrentWrapper = $MatchedChild
        }
        if (-not $CurrentWrapper) { return $null }
        Stop-FunctionMeasurement -FunctionName "Get-ArrayItemSortKey"
        return (Get-WrapperSortableScalarValue -Wrapper $CurrentWrapper -SortByArrayCount:$SortByArrayCount)
    }

    $TitleElement = Get-WrapperHeaderTitleElement -Wrapper $TargetItem
    if (-not $TitleElement -and $TargetItem.Name -eq $ContentHeaderBorderName) {
        $FoundTitleElement = Find-ObjectWhere -Object ([ref]$TargetItem) -FindWhere { $_.Name -eq $ContentHeaderTitleValueName } -FindMax 1
        if ($FoundTitleElement -is [array]) { $FoundTitleElement = $FoundTitleElement[0] }
        $TitleElement = $FoundTitleElement
    }
    $HasHeader = ($null -ne $TitleElement) -or ($TargetItem.Name -eq $ContentHeaderBorderName)

    if ($SortByTitle -or $HasHeader) {
        $TitleValue = if ($TitleElement -and -not [string]::IsNullOrWhiteSpace($TitleElement.Text)) {
            $TitleElement.Text
        }
        elseif ($TargetItem.Tag -is [hashtable] -and $TargetItem.Tag.ContainsKey('OriginalTitle') -and -not [string]::IsNullOrWhiteSpace($TargetItem.Tag.OriginalTitle)) {
            $TargetItem.Tag.OriginalTitle
        }
        else {
            $DisplayName = Get-WrapperDisplayName -Wrapper $TargetItem
            if (-not [string]::IsNullOrWhiteSpace($DisplayName)) {
                $DisplayName
            }
            else {
                $FoundTitle = Find-Title $TargetItem
                if ($FoundTitle) { ($FoundTitle.Split('-')[0]).Trim() } else { $null }
            }
        }

        if ([string]::IsNullOrWhiteSpace($TitleValue)) {
            Stop-FunctionMeasurement -FunctionName "Get-ArrayItemSortKey"
            return $null
        }

        $TrimmedTitle = $TitleValue.Trim()
        $ParsedNumber = [decimal]0
        if ([decimal]::TryParse($TrimmedTitle, [ref]$ParsedNumber)) {
            Stop-FunctionMeasurement -FunctionName "Get-ArrayItemSortKey"
            return $ParsedNumber
        }

        Stop-FunctionMeasurement -FunctionName "Get-ArrayItemSortKey"
        return $TrimmedTitle
    }

    Stop-FunctionMeasurement -FunctionName "Get-ArrayItemSortKey"
    return (Get-WrapperSortableScalarValue -Wrapper $TargetItem -SortByArrayCount:$SortByArrayCount)
} # END function Get-ArrayItemSortKey

function Invoke-ArraySort {
    param(
        [Parameter(Mandatory)]$Sender,
        [Parameter(Mandatory)][string]$ActionFrom,
        [ValidateSet('Ascending', 'Descending')][string]$Direction = 'Ascending',
        [string[]]$PropertyPath = @(),
        [switch]$SortByTitle,
        [switch]$SortByArrayCount
    )
    Start-FunctionMeasurement -FunctionName 'Invoke-ArraySort'
    $TargetSender = Resolve-TargetElement $Sender
    if (-not $TargetSender) { return }

    $ArrayWrapper = Resolve-TargetElement (Find-ObjectWhere -Object ([ref]$TargetSender) -FindWhere { $_.Name -eq $ActionFrom } -DigProperties 'Parent' -FindMax 1)
    if (-not $ArrayWrapper) {
        $ArrayWrapper = Get-ParentWrapperBorder -Element $TargetSender -HeaderOnly
    }
    if (-not $ArrayWrapper -and $script:UniversalSharedMenu -and $script:UniversalSharedMenu.Tag -is [hashtable]) {
        $ArrayWrapper = $script:UniversalSharedMenu.Tag.ActiveWrapper
    }
    if (-not $ArrayWrapper) { return }
    if (Get-IsElementLockedSelf $ArrayWrapper) { return }

    $ContentSlot = Get-WrapperContentSlot -Wrapper $ArrayWrapper
    if (-not $ContentSlot -or -not $ContentSlot.Children -or $ContentSlot.Children.Count -le 1) { return }

    $NonEmptyEntries = [System.Collections.ArrayList]@()
    $EmptyEntries = [System.Collections.ArrayList]@()
    $Index = 0

    foreach ($ChildWrapper in @($ContentSlot.Children)) {
        $SortKey = Get-ArrayItemSortKey -ItemWrapper $ChildWrapper -PropertyPath $PropertyPath -SortByTitle:$SortByTitle -SortByArrayCount:$SortByArrayCount
        $IsEmpty = ($null -eq $SortKey) -or ($SortKey -is [string] -and [string]::IsNullOrWhiteSpace($SortKey))
        $Entry = [PSCustomObject]@{
            Wrapper       = $ChildWrapper
            SortKey       = $SortKey
            OriginalIndex = $Index
        }
        if ($IsEmpty) {
            [void]$EmptyEntries.Add($Entry)
        }
        else {
            [void]$NonEmptyEntries.Add($Entry)
        }
        $Index++
    }

    $IsDescending = ($Direction -eq 'Descending')
    $SortedNonEmpty = if ($NonEmptyEntries.Count -gt 1) {
        @($NonEmptyEntries | Sort-Object -Property @{ Expression = { $_.SortKey }; Descending = $IsDescending }, @{ Expression = { $_.OriginalIndex }; Descending = $false })
    }
    else {
        @($NonEmptyEntries)
    }

    $FinalOrder = @($SortedNonEmpty) + @($EmptyEntries)

    $ContentSlot.Children.Clear()
    foreach ($Entry in $FinalOrder) {
        [void]$ContentSlot.Children.Add($Entry.Wrapper)
    }

    Reset-ArrayIndexes ([ref]$ContentSlot)

    Stop-FunctionMeasurement -FunctionName 'Invoke-ArraySort'
} # END function Invoke-ArraySort

function Add-SortDirectionMenuItems {
    param(
        [Parameter(Mandatory)]$ParentMenuItem,
        [Parameter(Mandatory)][string]$ActionFrom,
        [string[]]$PropertyPath = @(),
        [switch]$SortByTitle,
        [switch]$SortByArrayCount
    )
    Start-FunctionMeasurement -FunctionName "Add-SortDirectionMenuItems"
    $AscItem = New-BaseMenuItem @{
        Header        = $SortAscendingHeader
        Icon          = $SortAscendingIcon
        ToolTip       = $SortAscendingToolTip
        FlowDirection = 'LeftToRight'
    }
    $DescItem = New-BaseMenuItem @{
        Header        = $SortDescendingHeader
        Icon          = $SortDescendingIcon
        ToolTip       = $SortDescendingToolTip
        FlowDirection = 'LeftToRight'
    }

    $BoundActionFrom = $ActionFrom
    $BoundPath = @($PropertyPath)
    $BoundByTitle = [bool]$SortByTitle
    $BoundByArrayCount = [bool]$SortByArrayCount

    $AscItem.Add_Click(({
                param($Sender, $EventArgs)
                Invoke-ArraySort -Sender $Sender -ActionFrom $BoundActionFrom -Direction 'Ascending' -PropertyPath $BoundPath -SortByTitle:$BoundByTitle -SortByArrayCount:$BoundByArrayCount
            }).GetNewClosure())

    $DescItem.Add_Click(({
                param($Sender, $EventArgs)
                Invoke-ArraySort -Sender $Sender -ActionFrom $BoundActionFrom -Direction 'Descending' -PropertyPath $BoundPath -SortByTitle:$BoundByTitle -SortByArrayCount:$BoundByArrayCount
            }).GetNewClosure())

    $ParentMenuItem.Items.Add($AscItem) | Out-Null
    $ParentMenuItem.Items.Add($DescItem) | Out-Null
    Stop-FunctionMeasurement -FunctionName "Add-SortDirectionMenuItems"
} # END function Add-SortDirectionMenuItems

function Add-ConstructSortPropertyMenuItems {
    param(
        [Parameter(Mandatory)]$ParentMenuItem,
        [Parameter(Mandatory)][string]$ActionFrom,
        [Parameter(Mandatory)]$ConstructType,
        [string[]]$ParentPath = @(),
        [int]$Depth = 0
    )
    Start-FunctionMeasurement -FunctionName "Add-ConstructSortPropertyMenuItems"
    if ($Depth -gt 3) { return }
    $ResolvedType = if ($ConstructType -is [type]) { $ConstructType } else { $ConstructType -as [type] }
    if (-not $ResolvedType) { return }

    $Parameters = Get-TypeConstructors -Type $ResolvedType
    if (-not $Parameters) { return }

    $UniqueParameters = $Parameters | Get-UniqueByProperty -Property 'Name'
    foreach ($Parameter in $UniqueParameters.List) {
        if (-not $Parameter -or [string]::IsNullOrWhiteSpace($Parameter.Name)) { continue }
        if ($Parameter.Type -eq 'System.Object') { continue }

        $ParamType = $Parameter.Type -as [type]
        $TypeShortName = $Parameter.Type.ToString().Split('.')[-1]
        $CurrentPath = @($ParentPath) + @($Parameter.Name)
        $IsArrayProperty = ($ParamType -and $ParamType.IsArray) -or ($Parameter.Type.ToString() -like '*`[]')

        $PropertyMenuItem = New-BaseMenuItem @{
            Header        = $Parameter.Name
            ToolTip       = "Sort by $($Parameter.Name) ($TypeShortName)"
            FlowDirection = 'LeftToRight'
        }

        if ($IsArrayProperty) {
            $ValuesMenuItem = New-BaseMenuItem @{
                Header        = $SortArrayValuesHeader
                Icon          = $SortArrayValuesIcon
                ToolTip       = $SortArrayValuesToolTip
                FlowDirection = 'LeftToRight'
            }
            Add-SortDirectionMenuItems -ParentMenuItem $ValuesMenuItem -ActionFrom $ActionFrom -PropertyPath $CurrentPath
            $PropertyMenuItem.Items.Add($ValuesMenuItem) | Out-Null

            $CountMenuItem = New-BaseMenuItem @{
                Header        = $SortArrayCountHeader
                Icon          = $SortArrayCountIcon
                ToolTip       = $SortArrayCountToolTip
                FlowDirection = 'LeftToRight'
            }
            Add-SortDirectionMenuItems -ParentMenuItem $CountMenuItem -ActionFrom $ActionFrom -PropertyPath $CurrentPath -SortByArrayCount
            $PropertyMenuItem.Items.Add($CountMenuItem) | Out-Null
        }
        elseif ($ParamType -and -not (Test-IsSimpleContentType -Type $ParamType)) {
            Add-ConstructSortPropertyMenuItems -ParentMenuItem $PropertyMenuItem -ActionFrom $ActionFrom -ConstructType $ParamType -ParentPath $CurrentPath -Depth ($Depth + 1)
        }
        else {
            Add-SortDirectionMenuItems -ParentMenuItem $PropertyMenuItem -ActionFrom $ActionFrom -PropertyPath $CurrentPath
        }

        if ($PropertyMenuItem.Items.Count -gt 0) {
            $ParentMenuItem.Items.Add($PropertyMenuItem) | Out-Null
        }
    }
    Stop-FunctionMeasurement -FunctionName "Add-ConstructSortPropertyMenuItems"
} # END function Add-ConstructSortPropertyMenuItems

function New-SortMenuItem {
    param(
        [string]$ActionFrom = $ContentHeaderBorderName,
        $TargetType = $null
    )
    Start-FunctionMeasurement -FunctionName 'New-SortMenuItem'
    $SortMenu = New-BaseMenuItem @{
        Name    = "$ActionFrom`_$SortMenuNameSuffix"
        Header  = $SortMenuHeader
        Icon    = $SortMenuIcon
        ToolTip = $SortMenuToolTip
    }
    Add-LockableButtonToolTip -Button $SortMenu -ToolTip $SortMenuToolTip

    $ResolvedElementType = if ($TargetType -is [type]) { $TargetType } elseif ($TargetType) { $TargetType -as [type] } else { $null }
    if ($ResolvedElementType -and $ResolvedElementType.IsArray) {
        $ResolvedElementType = $ResolvedElementType.GetElementType()
    }

    if ($ResolvedElementType -and -not (Test-IsSimpleContentType -Type $ResolvedElementType)) {
        $TitleMenuItem = New-BaseMenuItem @{
            Header        = $SortByTitleHeader
            Icon          = $SortByTitleIcon
            ToolTip       = $SortByTitleToolTip
            FlowDirection = 'LeftToRight'
        }
        Add-SortDirectionMenuItems -ParentMenuItem $TitleMenuItem -ActionFrom $ActionFrom -SortByTitle
        $SortMenu.Items.Add($TitleMenuItem) | Out-Null

        $SortMenu.Items.Add((New-BaseSeparator)) | Out-Null
        Add-ConstructSortPropertyMenuItems -ParentMenuItem $SortMenu -ActionFrom $ActionFrom -ConstructType $ResolvedElementType
    }
    else {
        Add-SortDirectionMenuItems -ParentMenuItem $SortMenu -ActionFrom $ActionFrom
    }

    $ReturnValue = $SortMenu
    Stop-FunctionMeasurement -FunctionName 'New-SortMenuItem'
    return $ReturnValue
} # END function New-SortMenuItem

function Get-WrapperTypeClipboardKey {
    param([Parameter(Mandatory)]$Wrapper)
    Start-FunctionMeasurement -FunctionName "Get-WrapperTypeClipboardKey"
    $Target = Resolve-QuickSetWrapper $Wrapper
    if (-not $Target) { return 'System.Object' }

    $Type = Get-WrapperTargetType -Wrapper $Target
    $TypeName = if ($Type -is [type]) {
        $Type.FullName.TrimEnd('[]')
    }
    elseif ($Type -is [string] -and -not [string]::IsNullOrWhiteSpace($Type)) {
        $Type.TrimEnd('[]')
    }
    else {
        'System.Object'
    }

    $IsArray = ($Target.Tag -is [hashtable] -and $Target.Tag.IsArray)
    if (-not $IsArray) {
        $TitleText = Find-Title $Target
        $CleanTitleText = if ($TitleText) { [System.Text.RegularExpressions.Regex]::Replace($TitleText, '\[.*?\]', '[]') } else { $TitleText }
        $IsArray = ($CleanTitleText -like '*`[]')
    }

    if ($IsArray) {
        return "$TypeName`[]"
    }
    Stop-FunctionMeasurement -FunctionName "Get-WrapperTypeClipboardKey"
    return $TypeName
} # END function Get-WrapperTypeClipboardKey

function Test-HasClipboardForWrapper {
    param([Parameter(Mandatory)]$Wrapper)
    Start-FunctionMeasurement -FunctionName "Test-HasClipboardForWrapper"
    $Target = Resolve-QuickSetWrapper $Wrapper
    if (-not $Target) { return $false }
    $TypeKey = Get-WrapperTypeClipboardKey -Wrapper $Target
    Stop-FunctionMeasurement -FunctionName "Test-HasClipboardForWrapper"
    return ($TypeClipboard -is [hashtable] -and $TypeClipboard.ContainsKey($TypeKey))
} # END function Test-HasClipboardForWrapper

function Update-WrapperPasteButtonState {
    param([Parameter(Mandatory)]$Wrapper)
    Start-FunctionMeasurement -FunctionName 'Update-WrapperPasteButtonState'
    $Target = Resolve-TargetElement $Wrapper
    if (-not $Target) { return }

    $Menu = Get-WrapperMenu -Wrapper $Target
    if (-not $Menu) { return }

    $IsLocked = Get-IsElementLockedSelf $Target
    $HasClipboard = Test-HasClipboardForWrapper -Wrapper $Target
    Set-MenuButtonsEnabledState -Menu $Menu -Suffixes @($PasteButtonNameSuffix) -IsEnabled ($HasClipboard -and (-not $IsLocked))

    Stop-FunctionMeasurement -FunctionName 'Update-WrapperPasteButtonState'
} # END function Update-WrapperPasteButtonState

function Save-WrapperToTypeClipboard {
    param(
        [Parameter(Mandatory)]$Wrapper,
        [switch]$ValuesOnly
    )
    Start-FunctionMeasurement -FunctionName "Save-WrapperToTypeClipboard"
    $Target = Resolve-QuickSetWrapper $Wrapper
    if (-not $Target) { return $null }

    $TypeKey = Get-WrapperTypeClipboardKey -Wrapper $Target
    $CurrentValue = Get-WrapperQuickSetValue -Wrapper $Target -ValuesOnly:$ValuesOnly
    $JsonSnapshot = ConvertTo-Json -InputObject $CurrentValue -Depth 20
    $TypeClipboard[$TypeKey] = @{
        Json       = $JsonSnapshot
        ValuesOnly = [bool]$ValuesOnly
    }

    if ($BaseWindow) {
        $AllPasteButtons = Find-ObjectWhere -Object ([ref]$BaseWindow) -FindWhere { $_.Name -like "*_$PasteButtonNameSuffix" }
        foreach ($PasteButton in @($AllPasteButtons)) {
            if ($PasteButton) {
                $OwnerWrapper = Get-ParentWrapperBorder -Element $PasteButton
                if ($OwnerWrapper) {
                    Update-WrapperPasteButtonState -Wrapper $OwnerWrapper
                }
            }
        }
    }

    Stop-FunctionMeasurement -FunctionName "Save-WrapperToTypeClipboard"
    return $CurrentValue
} # END function Save-WrapperToTypeClipboard

function Get-TypeClipboardSnapshot {
    param(
        [Parameter(Mandatory)][string]$TypeKey,
        [switch]$ValuesOnly
    )
    Start-FunctionMeasurement -FunctionName "Get-TypeClipboardSnapshot"
    if (-not ($TypeClipboard -is [hashtable]) -or -not $TypeClipboard.ContainsKey($TypeKey)) {
        Stop-FunctionMeasurement -FunctionName "Get-TypeClipboardSnapshot"
        return $null
    }

    $Entry = $TypeClipboard[$TypeKey]
    $JsonSnapshot = if ($Entry -is [hashtable] -and $Entry.ContainsKey('Json')) { $Entry.Json } else { [string]$Entry }
    $IsSnapshotValuesOnly = if ($Entry -is [hashtable] -and $Entry.ContainsKey('ValuesOnly')) { [bool]$Entry.ValuesOnly } else { $false }
    $EffectiveValuesOnly = ([bool]$ValuesOnly) -or $IsSnapshotValuesOnly

    $ClonedValue = if ([string]::IsNullOrEmpty($JsonSnapshot)) { $null } else { ConvertFrom-Json -InputObject $JsonSnapshot }

    $Result = @{
        Value      = $ClonedValue
        ValuesOnly = $EffectiveValuesOnly
    }
    Stop-FunctionMeasurement -FunctionName "Get-TypeClipboardSnapshot"
    return $Result
} # END function Get-TypeClipboardSnapshot

function Convert-QuickSetNodeToCommaSeparatedValuesRowObject {
    param($Node)
    Start-FunctionMeasurement -FunctionName "Convert-QuickSetNodeToCommaSeparatedValuesRowObject"
    $Row = [ordered]@{}
    if ($null -eq $Node) {
        $Row['value'] = ''
        return [PSCustomObject]$Row
    }

    if (($Node -is [System.Collections.IDictionary] -or $Node -is [System.Management.Automation.PSCustomObject]) -and $Node -isnot [array]) {
        $PropertyNames = if ($Node -is [System.Collections.IDictionary]) { @($Node.Keys) } else { @($Node.PSObject.Properties.Name) }
        $HasValueEnvelope = ($PropertyNames -contains 'value') -and (($PropertyNames -contains 'displayName') -or ($PropertyNames -contains 'isMinimized') -or ($PropertyNames -contains 'isLocked') -or ($PropertyNames -contains 'isDisabled'))

        if ($HasValueEnvelope) {
            foreach ($MetaKey in @('displayName', 'isMinimized', 'isLocked', 'isDisabled')) {
                if ($PropertyNames -contains $MetaKey) {
                    $Row[$MetaKey] = if ($Node -is [System.Collections.IDictionary]) { $Node[$MetaKey] } else { $Node.$MetaKey }
                }
            }
            $Inner = if ($Node -is [System.Collections.IDictionary]) { $Node['value'] } else { $Node.value }
            if (($Inner -is [System.Collections.IDictionary] -or $Inner -is [System.Management.Automation.PSCustomObject]) -and $Inner -isnot [array]) {
                $InnerProperties = if ($Inner -is [System.Collections.IDictionary]) { @($Inner.Keys) } else { @($Inner.PSObject.Properties.Name) }
                foreach ($Key in $InnerProperties) {
                    $Value = if ($Inner -is [System.Collections.IDictionary]) { $Inner[$Key] } else { $Inner.$Key }
                    $Row[$Key] = Format-CommaSeparatedValuesCellValue -Value $Value
                }
            }
            else {
                $Row['value'] = Format-CommaSeparatedValuesCellValue -Value $Inner
            }
        }
        else {
            foreach ($Key in $PropertyNames) {
                $Value = if ($Node -is [System.Collections.IDictionary]) { $Node[$Key] } else { $Node.$Key }
                $Row[$Key] = Format-CommaSeparatedValuesCellValue -Value $Value
            }
        }
        return [PSCustomObject]$Row
    }

    $Row['value'] = $Node
    Stop-FunctionMeasurement -FunctionName "Convert-QuickSetNodeToCommaSeparatedValuesRowObject"
    return [PSCustomObject]$Row
} # END function Convert-QuickSetNodeToCommaSeparatedValuesRowObject

function Convert-WrapperValueToTextFormat {
    param(
        $Value,
        [Parameter(Mandatory)][ValidateSet('JSON', 'XML', 'CSV')][string]$Format
    )
    Start-FunctionMeasurement -FunctionName "Convert-WrapperValueToTextFormat"
    switch ($Format) {
        'JSON' {
            return (ConvertTo-Json -InputObject $Value -Depth 20)
        }
        'XML' {
            $XmlDocument = ConvertTo-Xml -InputObject $Value -Depth 20 -NoTypeInformation
            $StringWriter = New-Object System.IO.StringWriter
            $XmlWriter = New-Object System.Xml.XmlTextWriter($StringWriter)
            $XmlWriter.Formatting = [System.Xml.Formatting]::Indented
            $XmlDocument.WriteContentTo($XmlWriter)
            $XmlWriter.Flush()
            return $StringWriter.ToString()
        }
        'CSV' {
            $TargetItems = $null
            if ($Value -is [array] -or $Value -is [System.Collections.IList]) {
                $TargetItems = @($Value)
            }
            elseif (($Value -is [System.Collections.IDictionary]) -and $Value.Contains('value') -and ($Value['value'] -is [array] -or $Value['value'] -is [System.Collections.IList])) {
                $TargetItems = @($Value['value'])
            }

            if ($null -ne $TargetItems) {
                $RowObjects = [System.Collections.ArrayList]@()
                foreach ($Element in $TargetItems) {
                    [void]$RowObjects.Add((Convert-QuickSetNodeToCommaSeparatedValuesRowObject -Node $Element))
                }
                if ($RowObjects.Count -eq 0) { return '' }
                return ((@($RowObjects) | ConvertTo-Csv -NoTypeInformation) -join [Environment]::NewLine)
            }

            $SingleRow = Convert-QuickSetNodeToCommaSeparatedValuesRowObject -Node $Value
            return ((@($SingleRow) | ConvertTo-Csv -NoTypeInformation) -join [Environment]::NewLine)
        }
    }
    Stop-FunctionMeasurement -FunctionName "Convert-WrapperValueToTextFormat"
} # END function Convert-WrapperValueToTextFormat

function Invoke-CopyButtonClick {
    param($Sender, $EventArgs, [string]$ActionFrom)
    Start-FunctionMeasurement -FunctionName 'Invoke-CopyButtonClick'
    $TargetSender = Resolve-TargetElement $Sender
    if (-not $TargetSender) { return }

    $ContentWrapper = Resolve-ActionTargetWrapper -Sender $TargetSender -ActionFrom $ActionFrom -FallbackSuffix $CopyButtonNameSuffix
    if (-not $ContentWrapper) { return }
    $null = Save-WrapperToTypeClipboard -Wrapper $ContentWrapper

    Stop-FunctionMeasurement -FunctionName 'Invoke-CopyButtonClick'
} # END function Invoke-CopyButtonClick

function Invoke-CopyAsButtonClick {
    param(
        $Sender,
        $EventArgs,
        [Parameter(Mandatory)][string]$ActionFrom,
        [Parameter(Mandatory)][ValidateSet('JSON', 'XML', 'CSV')][string]$Format,
        [switch]$ValuesOnly
    )
    Start-FunctionMeasurement -FunctionName 'Invoke-CopyAsButtonClick'
    $TargetSender = Resolve-TargetElement $Sender
    if (-not $TargetSender) { return }

    $ContentWrapper = Resolve-ActionTargetWrapper -Sender $TargetSender -ActionFrom $ActionFrom
    if (-not $ContentWrapper) { return }

    $CapturedValue = Save-WrapperToTypeClipboard -Wrapper $ContentWrapper -ValuesOnly:$ValuesOnly
    $FormattedText = Convert-WrapperValueToTextFormat -Value $CapturedValue -Format $Format
    if ($null -eq $FormattedText) { $FormattedText = '' }
    [System.Windows.Clipboard]::SetText([string]$FormattedText)

    Stop-FunctionMeasurement -FunctionName 'Invoke-CopyAsButtonClick'
} # END function Invoke-CopyAsButtonClick

function Invoke-PasteButtonClick {
    param(
        $Sender,
        $EventArgs,
        [string]$ActionFrom,
        [switch]$ValuesOnly
    )
    Start-FunctionMeasurement -FunctionName 'Invoke-PasteButtonClick'
    $TargetSender = Resolve-TargetElement $Sender
    if (-not $TargetSender) { return }

    $ContentWrapper = Resolve-ActionTargetWrapper -Sender $TargetSender -ActionFrom $ActionFrom -FallbackSuffix $PasteButtonNameSuffix
    if (-not $ContentWrapper) { return }
    if (Get-IsElementLockedSelf $ContentWrapper) { return }

    $TypeKey = Get-WrapperTypeClipboardKey -Wrapper $ContentWrapper
    $Snapshot = Get-TypeClipboardSnapshot -TypeKey $TypeKey -ValuesOnly:$ValuesOnly
    if ($null -eq $Snapshot) { return }

    Set-WrapperQuickSetValue -Wrapper $ContentWrapper -Value $Snapshot.Value -ValuesOnly:$Snapshot.ValuesOnly

    Stop-FunctionMeasurement -FunctionName 'Invoke-PasteButtonClick'
} # END function Invoke-PasteButtonClick

function Get-PasteButtonToolTip {
    param([Parameter(Mandatory)]$Button)
    Start-FunctionMeasurement -FunctionName "Get-PasteButtonToolTip"
    if ($Button.IsEnabled) { return $PasteButtonToolTip }
    $ParentBorder = Get-ParentWrapperBorder -Element $Button
    if ($ParentBorder -and (Get-IsElementLockedSelf $ParentBorder)) {
        return "$PasteButtonToolTip`n$LockedButtonToolTip"
    }
    Stop-FunctionMeasurement -FunctionName "Get-PasteButtonToolTip"
    return "$PasteButtonToolTip`n$EmptyClipboardButtonToolTip"
} # END function Get-PasteButtonToolTip

function Add-ScopeMenuItems {
    param(
        [Parameter(Mandatory)]$ParentMenuItem,
        [Parameter(Mandatory)][scriptblock]$OnClick,
        [string]$FullToolTip = $CopyFullItemToolTip,
        [string]$ValuesToolTip = $CopyValuesOnlyToolTip
    )
    Start-FunctionMeasurement -FunctionName "Add-ScopeMenuItems"
    $FullItem = New-BaseMenuItem @{
        Header        = $CopyFullItemHeader
        Icon          = $CopyFullItemIcon
        ToolTip       = $FullToolTip
        FlowDirection = 'LeftToRight'
    }
    $ValuesMenuItem = New-BaseMenuItem @{
        Header        = $CopyValuesOnlyHeader
        Icon          = $CopyValuesOnlyIcon
        ToolTip       = $ValuesToolTip
        FlowDirection = 'LeftToRight'
    }

    $FullItem.Add_Click(({
                param($Sender, $EventArgs)
                & $OnClick $Sender $EventArgs $false
            }).GetNewClosure())

    $ValuesMenuItem.Add_Click(({
                param($Sender, $EventArgs)
                & $OnClick $Sender $EventArgs $true
            }).GetNewClosure())

    $ParentMenuItem.Items.Add($FullItem) | Out-Null
    $ParentMenuItem.Items.Add($ValuesMenuItem) | Out-Null
    Stop-FunctionMeasurement -FunctionName "Add-ScopeMenuItems"
} # END function Add-ScopeMenuItems

function Add-CopyScopeMenuItems {
    param(
        [Parameter(Mandatory)]$ParentMenuItem,
        [Parameter(Mandatory)][string]$ActionFrom,
        [string]$Format = $null
    )
    Start-FunctionMeasurement -FunctionName "Add-CopyScopeMenuItems"
    $BoundActionFrom = $ActionFrom
    $BoundFormat = $Format

    Add-ScopeMenuItems `
        -ParentMenuItem $ParentMenuItem `
        -FullToolTip $CopyFullItemToolTip `
        -ValuesToolTip $CopyValuesOnlyToolTip `
        -OnClick ({
            param($Sender, $EventArgs, [bool]$ValuesOnly)
            if ([string]::IsNullOrEmpty($BoundFormat)) {
                if ($ValuesOnly) {
                    Invoke-CopyButtonClick -s $Sender -e $EventArgs -ActionFrom $BoundActionFrom -ValuesOnly
                }
                else {
                    Invoke-CopyButtonClick -s $Sender -e $EventArgs -ActionFrom $BoundActionFrom
                }
            }
            else {
                if ($ValuesOnly) {
                    Invoke-CopyAsButtonClick -s $Sender -e $EventArgs -ActionFrom $BoundActionFrom -Format $BoundFormat -ValuesOnly
                }
                else {
                    Invoke-CopyAsButtonClick -s $Sender -e $EventArgs -ActionFrom $BoundActionFrom -Format $BoundFormat
                }
            }
        }).GetNewClosure()

    Stop-FunctionMeasurement -FunctionName "Add-CopyScopeMenuItems"
} # END function Add-CopyScopeMenuItems

function New-CopyButton {
    param([string]$ActionFrom = $ContentHeaderBorderName)
    Start-FunctionMeasurement -FunctionName 'New-CopyButton'
    $ReturnValue = New-ActionMenuItem `
        -Name "$ActionFrom`_$CopyButtonNameSuffix" `
        -Header $CopyButtonHeader `
        -Icon $CopyButtonIcon `
        -ToolTip $CopyButtonToolTip `
        -OnClick { param($Sender, $EventArgs) Invoke-CopyButtonClick $Sender $EventArgs } `
        -IsLockable
    Stop-FunctionMeasurement -FunctionName 'New-CopyButton'
    return $ReturnValue
} # END function New-CopyButton

function New-CopyAsMenuItem {
    param([string]$ActionFrom = $ContentHeaderBorderName)
    Start-FunctionMeasurement -FunctionName 'New-CopyAsMenuItem'
    $CopyAsMenu = New-BaseMenuItem @{
        Name    = "$ActionFrom`_$CopyAsMenuNameSuffix"
        Header  = $CopyAsMenuHeader
        Icon    = $CopyAsMenuIcon
        ToolTip = $CopyAsMenuToolTip
    }
    Add-LockableButtonToolTip -Button $CopyAsMenu -ToolTip $CopyAsMenuToolTip

    # Placeholder child to enable WPF submenu expansion arrow
    $DummyItem = New-BaseMenuItem @{ Header = 'Loading...' }
    $CopyAsMenu.Items.Add($DummyItem) | Out-Null

    $PopulatedState = @{ IsPopulated = $false }
    $CopyAsMenu.Add_SubmenuOpened(({
                param($Sender, $EventArgs)
                if ($EventArgs.Source -ne $Sender) { return }
                if ($PopulatedState.IsPopulated) { return }
                $PopulatedState.IsPopulated = $true
                $Sender.Items.Clear()

                $Formats = @(
                    @{ Format = 'JSON'; NameSuffix = $CopyAsJsonButtonNameSuffix; Header = $CopyAsJsonHeader; Icon = $CopyAsJsonIcon; ToolTip = $CopyAsJsonToolTip },
                    @{ Format = 'XML'; NameSuffix = $CopyAsXmlButtonNameSuffix; Header = $CopyAsXmlHeader; Icon = $CopyAsXmlIcon; ToolTip = $CopyAsXmlToolTip },
                    @{ Format = 'CSV'; NameSuffix = $CopyAsCsvButtonNameSuffix; Header = $CopyAsCsvHeader; Icon = $CopyAsCsvIcon; ToolTip = $CopyAsCsvToolTip }
                )

                foreach ($Format in $Formats) {
                    $FormatMenuItem = New-BaseMenuItem @{
                        Name          = "$ActionFrom`_$($Format.NameSuffix)"
                        Header        = $Format.Header
                        Icon          = $Format.Icon
                        ToolTip       = $Format.ToolTip
                        FlowDirection = 'LeftToRight'
                    }
                    Add-CopyScopeMenuItems -ParentMenuItem $FormatMenuItem -ActionFrom $ActionFrom -Format $Format.Format
                    $Sender.Items.Add($FormatMenuItem) | Out-Null
                }
            }).GetNewClosure())

    $ReturnValue = $CopyAsMenu
    Stop-FunctionMeasurement -FunctionName 'New-CopyAsMenuItem'
    return $ReturnValue
} # END function New-CopyAsMenuItem

function New-PasteButton {
    param([string]$ActionFrom = $ContentHeaderBorderName)
    Start-FunctionMeasurement -FunctionName 'New-PasteButton'
    $PasteButton = New-ActionMenuItem `
        -Name "$ActionFrom`_$PasteButtonNameSuffix" `
        -Header $PasteButtonHeader `
        -Icon $PasteButtonIcon `
        -ToolTip $PasteButtonToolTip `
        -ShowOnDisabled `
        -OnToolTipOpening {
        param($Sender, $EventArgs)
        $Sender.ToolTip = Get-PasteButtonToolTip -Button $Sender
    }
    $PasteButton.IsEnabled = $false

    $BoundActionFrom = $ActionFrom
    Add-ScopeMenuItems `
        -ParentMenuItem $PasteButton `
        -FullToolTip $PasteFullItemToolTip `
        -ValuesToolTip $PasteValuesOnlyToolTip `
        -OnClick ({
            param($Sender, $EventArgs, [bool]$ValuesOnly)
            if ($ValuesOnly) {
                Invoke-PasteButtonClick -s $Sender -e $EventArgs -ActionFrom $BoundActionFrom -ValuesOnly
            }
            else {
                Invoke-PasteButtonClick -s $Sender -e $EventArgs -ActionFrom $BoundActionFrom
            }
        }).GetNewClosure()

    $ReturnValue = $PasteButton
    Stop-FunctionMeasurement -FunctionName 'New-PasteButton'
    return $ReturnValue
} # END function New-PasteButton

function Get-StandardActionButtons {
    param(
        [Parameter(Mandatory = $true)]
        [string]$ActionFrom,
        [switch]$IsBatch,
        [switch]$IsConstruct,
        [switch]$IncludeSearch,
        [switch]$IncludeArrayItemActions,
        $TargetType = $null
    )
    Start-FunctionMeasurement -FunctionName "Get-StandardActionButtons"

    $Buttons = [System.Collections.ArrayList]@()
    [void]$Buttons.Add((New-QuickSetMenuItem -ActionFrom $ActionFrom -IsConstruct $IsConstruct))
    if ($IsBatch) {
        [void]$Buttons.Add((New-SortMenuItem -ActionFrom $ActionFrom -TargetType $TargetType))
    }
    if ($IncludeSearch) {
        [void]$Buttons.Add((New-SearchButton -ActionFrom $ActionFrom))
    }

    [void]$Buttons.Add((New-BaseSeparator @{ Tag = 31 }))
    [void]$Buttons.Add((New-CopyButton -ActionFrom $ActionFrom))
    [void]$Buttons.Add((New-CopyAsMenuItem -ActionFrom $ActionFrom))
    [void]$Buttons.Add((New-PasteButton -ActionFrom $ActionFrom))
    [void]$Buttons.Add((New-BaseSeparator @{ Tag = 38 }))

    [void]$Buttons.Add((New-LockButton -ActionFrom $ActionFrom))

    if ($IsBatch) {
        [void]$Buttons.Add((New-RandomValuesButton -Header "$($RandomValuesButtonHeader + 's')" -ToolTip $RandomValuesButtonAllToolTip -ActionFrom $ActionFrom))
        [void]$Buttons.Add((New-ClearButton -Header "$($ClearButtonHeader + 's')" -ToolTip $ClearButtonAllToolTip -ActionFrom $ActionFrom))
        [void]$Buttons.Add((New-BaseSeparator @{ Tag = 65 }))
        [void]$Buttons.Add((New-DisableEnableButton -Header ($DisableEnableButtonHeaderEnabled + ' All') -ActionFrom $ActionFrom))
        [void]$Buttons.Add((New-DeleteButton -Header ($DeleteButtonHeader + ' All') -ToolTip $DeleteButtonAllToolTip -ActionFrom $ActionFrom))
    }
    else {
        [void]$Buttons.Add((New-RandomValuesButton -ActionFrom $ActionFrom))
        [void]$Buttons.Add((New-ClearButton -ActionFrom $ActionFrom))
        if ($IncludeArrayItemActions) {
            [void]$Buttons.Add((New-BaseSeparator @{ Tag = 65 }))
            [void]$Buttons.Add((New-DisableEnableButton -ActionFrom $ActionFrom))
            [void]$Buttons.Add((New-DeleteButton -ActionFrom $ActionFrom))
        }
    }

    Stop-FunctionMeasurement -FunctionName "Get-StandardActionButtons"
    return @($Buttons)
} # END function Get-StandardActionButtons

function Set-WrapperActionButtonsLazy {
    param(
        [Parameter(Mandatory = $true)][ref]$Wrapper,
        [Parameter(Mandatory = $true)][string]$ActionFrom,
        [switch]$IsBatch,
        [switch]$IsConstruct,
        [switch]$IncludeSearch,
        [switch]$IncludeArrayItemActions,
        $TargetType = $null
    )
    Start-FunctionMeasurement -FunctionName "Set-WrapperActionButtonsLazy"
    $TargetElement = Resolve-TargetElement $Wrapper.Value
    if (-not $TargetElement) {
        Stop-FunctionMeasurement -FunctionName "Set-WrapperActionButtonsLazy"
        return
    }

    if (-not ($TargetElement.Tag -is [hashtable])) { $TargetElement.Tag = @{} }
    $TargetElement.Tag.ActionButtonsConfiguration = @{
        ActionFrom              = $ActionFrom
        IsBatch                 = [bool]$IsBatch
        IsConstruct             = [bool]$IsConstruct
        IncludeSearch           = [bool]$IncludeSearch
        IncludeArrayItemActions = [bool]$IncludeArrayItemActions
        TargetType              = $TargetType
    }
    $TargetElement.Tag.ActionButtonsPopulated = $false

    $Menu = Get-WrapperMenu -Wrapper $TargetElement
    if (-not $Menu) {
        Stop-FunctionMeasurement -FunctionName "Set-WrapperActionButtonsLazy"
        return
    }

    $ButtonMenu = Find-ObjectWhere -Object ([ref]$Menu) -FindWhere { $_.Name -eq $ButtonMenuName } -FindMax 1
    if (-not $ButtonMenu) {
        Stop-FunctionMeasurement -FunctionName "Set-WrapperActionButtonsLazy"
        return
    }

    if (-not ($ButtonMenu.Tag -is [hashtable])) { $ButtonMenu.Tag = @{} }
    $ButtonMenu.Tag.ActionButtonsConfiguration = @{
        ActionFrom              = $ActionFrom
        IsBatch                 = [bool]$IsBatch
        IsConstruct             = [bool]$IsConstruct
        IncludeSearch           = [bool]$IncludeSearch
        IncludeArrayItemActions = [bool]$IncludeArrayItemActions
        TargetType              = $TargetType
    }
    $ButtonMenu.Tag.ActionButtonsPopulated = $false
    $ButtonMenu.Visibility = 'Visible'

    Stop-FunctionMeasurement -FunctionName "Set-WrapperActionButtonsLazy"
} # END function Set-WrapperActionButtonsLazy

function Ensure-WrapperActionButtons {
    param(
        [Parameter(Mandatory = $true)]$Element
    )
    Start-FunctionMeasurement -FunctionName "Ensure-WrapperActionButtons"
    $TargetElement = Resolve-TargetElement $Element
    if (-not $TargetElement) {
        Stop-FunctionMeasurement -FunctionName "Ensure-WrapperActionButtons"
        return
    }

    $Wrapper = if ($TargetElement.Name -eq $ContentHeaderBorderName -or $TargetElement.Name -eq $ContentBorderName) {
        $TargetElement
    }
    else {
        $Parent = Get-ParentWrapperBorder -Element $TargetElement
        if ($Parent) { $Parent } else { $TargetElement }
    }

    $Menu = Get-WrapperMenu -Wrapper $Wrapper
    if (-not $Menu) {
        Stop-FunctionMeasurement -FunctionName "Ensure-WrapperActionButtons"
        return
    }

    $ButtonMenu = Find-ObjectWhere -Object ([ref]$Menu) -FindWhere { $_.Name -eq $ButtonMenuName } -FindMax 1
    if (-not $ButtonMenu) {
        Stop-FunctionMeasurement -FunctionName "Ensure-WrapperActionButtons"
        return
    }

    if ($ButtonMenu.Tag -is [hashtable] -and $ButtonMenu.Tag.ActionButtonsPopulated) {
        Stop-FunctionMeasurement -FunctionName "Ensure-WrapperActionButtons"
        return
    }

    if ($ButtonMenu.Tag -is [hashtable] -and $ButtonMenu.Tag.ActionButtonsConfiguration) {
        $Configuration = $ButtonMenu.Tag.ActionButtonsConfiguration
        $Buttons = Get-StandardActionButtons `
            -ActionFrom $Configuration.ActionFrom `
            -IsBatch:$Configuration.IsBatch `
            -IsConstruct:$Configuration.IsConstruct `
            -IncludeSearch:$Configuration.IncludeSearch `
            -IncludeArrayItemActions:$Configuration.IncludeArrayItemActions `
            -TargetType $Configuration.TargetType

        Add-ChildrenToItemsButtonMenu ([ref]$Wrapper) $Buttons
        $ButtonMenu.Tag.ActionButtonsPopulated = $true
        if (-not $ButtonMenu.Tag.ButtonsByName) { $ButtonMenu.Tag.ButtonsByName = @{} }
        foreach ($Button in $Buttons) {
            if ($Button -and $Button.Name) {
                $ButtonMenu.Tag.ButtonsByName[$Button.Name] = $Button
            }
        }

        if ($Configuration.IsBatch) {
            Update-ArrayButtonsState -Wrapper $Wrapper
        }
    }

    Stop-FunctionMeasurement -FunctionName "Ensure-WrapperActionButtons"
} # END function Ensure-WrapperActionButtons

function New-ClearButton {
    param(
        [string]$Header = $ClearButtonHeader,
        [string]$ToolTip = $ClearButtonToolTip,
        [string]$ActionFrom = $ContentHeaderBorderName
    )
    Start-FunctionMeasurement -FunctionName 'New-ClearButton'
    $ReturnValue = New-ActionMenuItem `
        -Name "$ActionFrom`_$ClearButtonNameSuffix" `
        -Header $Header `
        -Icon $ClearButtonIcon `
        -ToolTip $ToolTip `
        -OnClick { param($Sender, $EventArgs) Invoke-ClearButtonClick $Sender $EventArgs } `
        -IsLockable
    Stop-FunctionMeasurement -FunctionName 'New-ClearButton'
    return $ReturnValue
} # END function New-ClearButton

function Attach-RandomValuesGearHandler {
    param($TargetItem)
    Start-FunctionMeasurement -FunctionName 'Attach-RandomValuesGearHandler'
    if (-not $TargetItem -or -not $TargetItem.Template) {
        Stop-FunctionMeasurement -FunctionName 'Attach-RandomValuesGearHandler'
        return
    }
    $Gear = $TargetItem.Template.FindName('PART_GearButton', $TargetItem)
    if ($Gear -and -not $Gear.Tag) {
        $Gear.Tag = $true
        $Gear.Add_PreviewMouseLeftButtonDown({
                param($Sender, $EventArgs)
                $EventArgs.Handled = $true
                Invoke-RandomValuesSettingsButtonClick $Sender $EventArgs
            })
        $Gear.Add_Click({
                param($Sender, $EventArgs)
                $EventArgs.Handled = $true
                Invoke-RandomValuesSettingsButtonClick $Sender $EventArgs
            })
    }
    Stop-FunctionMeasurement -FunctionName 'Attach-RandomValuesGearHandler'
} # END function Attach-RandomValuesGearHandler

function New-RandomValuesButton {
    param(
        [string]$Header = $RandomValuesButtonHeader,
        [string]$ToolTip = $RandomValuesButtonToolTip,
        [string]$ActionFrom = $ContentHeaderBorderName
    )
    Start-FunctionMeasurement -FunctionName 'New-RandomValuesButton'

    $RandomValuesMenuItemTemplateXaml = @"
<ControlTemplate TargetType="MenuItem" xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
    <Border Name="templateRoot" BorderThickness="1" BorderBrush="Transparent" Background="Transparent" SnapsToDevicePixels="True">
        <Grid Margin="-1,-1,-1,-1">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="Auto" MinWidth="22" SharedSizeGroup="MenuItemIconColumnGroup" />
                <ColumnDefinition Width="13" />
                <ColumnDefinition Width="*" />
                <ColumnDefinition Width="30" />
                <ColumnDefinition Width="Auto" SharedSizeGroup="MenuItemIGTColumnGroup" />
                <ColumnDefinition Width="20" />
            </Grid.ColumnDefinitions>
            <ContentPresenter ContentSource="Icon" Margin="3" HorizontalAlignment="Center" VerticalAlignment="Center" SnapsToDevicePixels="True" />
            <ContentPresenter ContentSource="Header" Grid.Column="2" HorizontalAlignment="Left" VerticalAlignment="Center" SnapsToDevicePixels="True" />
            <Button Name="PART_GearButton" Content="$RandomValuesSettingsButtonIcon" ToolTip="$RandomValuesSettingsButtonToolTip" Grid.Column="4" Grid.ColumnSpan="2" HorizontalAlignment="Right" VerticalAlignment="Center" Width="20" Height="20" Background="Transparent" BorderThickness="0" Margin="0,0,4,0" Cursor="Hand" FontSize="12" FontFamily="$FontFamily" Foreground="{Binding RelativeSource={RelativeSource AncestorType=MenuItem}, Path=Foreground}" />
        </Grid>
    </Border>
    <ControlTemplate.Triggers>
        <Trigger Property="IsHighlighted" Value="True">
            <Setter TargetName="templateRoot" Property="Background" Value="#3D26A0DA" />
            <Setter TargetName="templateRoot" Property="BorderBrush" Value="#FF26A0DA" />
        </Trigger>
        <Trigger Property="IsEnabled" Value="False">
            <Setter TargetName="templateRoot" Property="TextElement.Foreground" Value="#FF707070" />
        </Trigger>
    </ControlTemplate.Triggers>
</ControlTemplate>
"@

    $Template = [System.Windows.Markup.XamlReader]::Parse($RandomValuesMenuItemTemplateXaml)

    $RandomValuesButton = New-BaseMenuItem @{
        Name     = "$ActionFrom`_$RandomValuesButtonNameSuffix"
        Header   = $Header
        Icon     = $RandomValuesButtonIcon
        ToolTip  = $ToolTip
        Template = $Template
    }

    $RandomValuesButton.ApplyTemplate() | Out-Null
    Attach-RandomValuesGearHandler -TargetItem $RandomValuesButton

    $RandomValuesButton.Add_Loaded({
            param($Sender, $EventArgs)
            Attach-RandomValuesGearHandler -TargetItem $Sender
        })

    $RandomValuesButton.Add_Click({ param($Sender, $EventArgs) Invoke-RandomValuesButtonClick $Sender $EventArgs })
    Add-LockableButtonToolTip -Button $RandomValuesButton -ToolTip $ToolTip
    $ReturnValue = $RandomValuesButton
    Stop-FunctionMeasurement -FunctionName 'New-RandomValuesButton'
    return $ReturnValue
} # END function New-RandomValuesButton

function New-DisableEnableButton {
    param(
        [string]$Header = $DisableEnableButtonHeaderEnabled,
        [string]$ActionFrom = $ContentHeaderBorderName
    )
    Start-FunctionMeasurement -FunctionName 'New-DisableEnableButton'
    $ReturnValue = New-ActionMenuItem `
        -Name "$ActionFrom`_$DisableEnableButtonNameSuffix" `
        -Header $Header `
        -Icon $DisableEnableButtonIconEnabled `
        -ShowOnDisabled `
        -OnClick { param($Sender, $EventArgs) Invoke-DisableEnableButtonClick $Sender $EventArgs } `
        -OnToolTipOpening {
        param($Sender, $EventArgs)
        $Sender.ToolTip = Get-LockableToolTip -Button $Sender -ToolTip (Get-DisableEnableButtonToolTip -Button $Sender)
    }
    $ReturnValue.ToolTip = Get-DisableEnableButtonToolTip -Button $ReturnValue
    Stop-FunctionMeasurement -FunctionName 'New-DisableEnableButton'
    return $ReturnValue
} # END function New-DisableEnableButton

function New-DeleteButton {
    param(
        [string]$Header = $DeleteButtonHeader,
        [string]$ToolTip = $DeleteButtonToolTip,
        [string]$ActionFrom = $ContentHeaderBorderName
    )
    Start-FunctionMeasurement -FunctionName 'New-DeleteButton'
    $ReturnValue = New-ActionMenuItem `
        -Name "$ActionFrom`_$DeleteButtonNameSuffix" `
        -Header $Header `
        -Icon $DeleteButtonIcon `
        -ToolTip $ToolTip `
        -OnClick { param($Sender, $EventArgs) Invoke-DeleteButtonClick $Sender $EventArgs } `
        -IsLockable
    Stop-FunctionMeasurement -FunctionName 'New-DeleteButton'
    return $ReturnValue
} # END function New-DeleteButton

function New-SearchButton {
    param(
        [string]$Header = $SearchButtonHeader,
        $Icon = $SearchButtonIcon,
        [string]$ActionFrom = $ContentHeaderBorderName,
        [bool]$IsEnabled = $true
    )
    Start-FunctionMeasurement -FunctionName 'New-SearchButton'
    $ReturnValue = New-ActionMenuItem `
        -Name "$ActionFrom`_$SearchButtonNameSuffix" `
        -Header $Header `
        -Icon $Icon `
        -ToolTip $SearchButtonToolTip `
        -ShowOnDisabled `
        -OnClick { param($Sender, $EventArgs) Invoke-SearchButtonClick $Sender $EventArgs } `
        -OnToolTipOpening {
        param($Sender, $EventArgs)
        $Sender.ToolTip = Get-SearchButtonToolTip -Button $Sender
    }
    $ReturnValue.IsEnabled = $IsEnabled
    Stop-FunctionMeasurement -FunctionName 'New-SearchButton'
    return $ReturnValue
} # END function New-SearchButton

function New-LockButton {
    param($ActionFrom)
    Start-FunctionMeasurement -FunctionName 'New-LockButton'
    $ReturnValue = New-ActionMenuItem `
        -Name $LockUnlockButtonName `
        -Header $LockUnlockButtonHeaderUnlocked `
        -Icon $LockUnlockButtonIconUnlocked `
        -ToolTip $LockUnlockButtonToolTipUnlocked `
        -OnClick { param($Sender, $EventArgs) Invoke-LockUnlockButtonClick $Sender $EventArgs } `
        -OnToolTipOpening {
        param($Sender, $EventArgs)
        $Sender.ToolTip = Get-LockUnlockButtonToolTip -Button $Sender
    }
    Stop-FunctionMeasurement -FunctionName 'New-LockButton'
    return $ReturnValue
} # END function New-LockButton

function Add-LockableButtonToolTip {
    param(
        [Parameter(Mandatory)]$Button,
        [Parameter(Mandatory)][string]$ToolTip
    )
    Start-FunctionMeasurement -FunctionName "Add-LockableButtonToolTip"
    [System.Windows.Controls.ToolTipService]::SetShowOnDisabled($Button, $true)
    $BaseToolTip = $ToolTip
    $Button.Add_ToolTipOpening(({
                param($Sender, $EventArgs)
                $Sender.ToolTip = Get-LockableToolTip -Button $Sender -ToolTip $BaseToolTip
            }).GetNewClosure())
    Stop-FunctionMeasurement -FunctionName "Add-LockableButtonToolTip"
} # END function Add-LockableButtonToolTip

function Get-LockableToolTip {
    param(
        [Parameter(Mandatory)]$Button,
        [string]$ToolTip
    )
    Start-FunctionMeasurement -FunctionName "Get-LockableToolTip"
    if ($Button.IsEnabled) { return $ToolTip }
    if ($Button.Name -like "*$ConstructButtonNameSuffix") {
        return "$ToolTip`n$EmptyArrayButtonToolTip"
    }
    $ParentBorder = Get-ParentWrapperBorder -Element $Button
    if ($ParentBorder -and (Get-IsElementLockedSelf $ParentBorder)) {
        return "$ToolTip`n$LockedButtonToolTip"
    }
    if ($ParentBorder -and $ParentBorder.Tag -is [hashtable] -and $ParentBorder.Tag.IsArray) {
        $Slot = $ParentBorder.Tag.ContentSlot
        if (-not $Slot -or $Slot.Children.Count -eq 0) {
            return "$ToolTip`n$EmptyArrayButtonToolTip"
        }
        if ($Button.Name -like "*$SortMenuNameSuffix" -and $Slot.Children.Count -lt 2) {
            return "$ToolTip`n$SortMinItemsButtonToolTip"
        }
    }
    Stop-FunctionMeasurement -FunctionName "Get-LockableToolTip"
    return "$ToolTip`n$LockedButtonToolTip"
} # END function Get-LockableToolTip

function Get-DisableEnableButtonToolTip {
    param([Parameter(Mandatory)]$Button)
    Start-FunctionMeasurement -FunctionName "Get-DisableEnableButtonToolTip"
    $IsAll = $Button.Header -like '* All' -or ($Button.Tag -is [hashtable] -and $Button.Tag.IsAll)
    $IsDisabled = $Button.Icon -eq $DisableEnableButtonIconDisabled
    if ($IsAll) {
        $BaseToolTip = if ($IsDisabled) { $DisableEnableButtonAllToolTipDisabled } else { $DisableEnableButtonAllToolTipEnabled }
        $ParentWrapper = Get-ParentWrapperBorder -Element $Button -HeaderOnly
        if ($ParentWrapper) {
            $ContentSlot = Get-WrapperContentSlot -Wrapper $ParentWrapper
            if ($ContentSlot) {
                $SlotCounts = Get-ArraySlotItemCounts -ContentSlot $ContentSlot -IncludeLocked
                if ($SlotCounts.TotalCount -gt 0) {
                    $CountsNote = "Items: $($SlotCounts.TotalCount) total ($($SlotCounts.EnabledCount) enabled, $($SlotCounts.DisabledCount) disabled, $($SlotCounts.LockedCount) locked)"
                    Stop-FunctionMeasurement -FunctionName "Get-DisableEnableButtonToolTip"
                    return "$BaseToolTip`n$CountsNote"
                }
            }
        }
        Stop-FunctionMeasurement -FunctionName "Get-DisableEnableButtonToolTip"
        return $BaseToolTip
    }
    if ($IsDisabled) { return $DisableEnableButtonToolTipDisabled }
    Stop-FunctionMeasurement -FunctionName "Get-DisableEnableButtonToolTip"
    return $DisableEnableButtonToolTipEnabled
} # END function Get-DisableEnableButtonToolTip

function Get-LockUnlockButtonToolTip {
    param([Parameter(Mandatory)]$Button)
    Start-FunctionMeasurement -FunctionName "Get-LockUnlockButtonToolTip"
    $ParentBorder = Get-ParentWrapperBorder -Element $Button
    $IsArrayWrapper = ($ParentBorder -and $ParentBorder.Tag -is [hashtable] -and $ParentBorder.Tag.IsArray)
    $IsArrayItemWrapper = ($ParentBorder -and (Get-IsArrayItem -Wrapper $ParentBorder))
    if ($Button.Icon -eq $LockUnlockButtonIconLocked) {
        if ($IsArrayWrapper) { return $LockUnlockButtonAllToolTipLocked }
        if ($IsArrayItemWrapper) { return $LockUnlockButtonItemToolTipLocked }
        return $LockUnlockButtonToolTipLocked
    }
    if ($IsArrayWrapper) { return $LockUnlockButtonAllToolTipUnlocked }
    if ($IsArrayItemWrapper) { return $LockUnlockButtonItemToolTipUnlocked }
    Stop-FunctionMeasurement -FunctionName "Get-LockUnlockButtonToolTip"
    return $LockUnlockButtonToolTipUnlocked
} # END function Get-LockUnlockButtonToolTip

function Get-SearchButtonToolTip {
    param([Parameter(Mandatory)]$Button)
    Start-FunctionMeasurement -FunctionName "Get-SearchButtonToolTip"
    if (-not $Button.IsEnabled) { return "$SearchButtonToolTip`n$EmptyArrayButtonToolTip" }
    if ($null -eq $Button.Icon) { return $SearchButtonToolTipActive }
    Stop-FunctionMeasurement -FunctionName "Get-SearchButtonToolTip"
    return $SearchButtonToolTip
} # END function Get-SearchButtonToolTip

function Set-MenuButtonsEnabledState {
    param(
        [Parameter(Mandatory = $true)]$Menu,
        [Parameter(Mandatory = $true)][string[]]$Suffixes,
        [Parameter(Mandatory = $true)][bool]$IsEnabled
    )
    Start-FunctionMeasurement -FunctionName 'Set-MenuButtonsEnabledState'
    $TargetMenu = Resolve-TargetElement $Menu
    if (-not $TargetMenu) { return }

    if ($TargetMenu.Tag -is [hashtable] -and $TargetMenu.Tag.ButtonsByName) {
        $ButtonMap = $TargetMenu.Tag.ButtonsByName
        foreach ($Suffix in $Suffixes) {
            foreach ($Key in $ButtonMap.Keys) {
                if ($Key -like "*_$Suffix" -or $Key -eq $Suffix) {
                    $Button = $ButtonMap[$Key]
                    if ($Button) { $Button.IsEnabled = $IsEnabled }
                }
            }
        }
    }
    else {
        :Suffixes foreach ($Suffix in $Suffixes) {
            $Buttons = Find-ObjectWhere -Object ([ref]$TargetMenu) -FindWhere { $_.Name -like "*_$Suffix" -or $_.Name -eq $Suffix }
            :Buttons foreach ($Button in @($Buttons)) {
                if ($Button) { $Button.IsEnabled = $IsEnabled }
            }
        }
    }

    Stop-FunctionMeasurement -FunctionName 'Set-MenuButtonsEnabledState'
} # END function Set-MenuButtonsEnabledState

function Set-LockableButtonsState {
    param(
        [Parameter(Mandatory)]$LockButton,
        [Parameter(Mandatory)][bool]$IsEnabled
    )
    Start-FunctionMeasurement -FunctionName 'Set-LockableButtonsState'
    # Only search this item's own menu, so nested child items keep their own state
    $Menu = Find-ObjectWhere -Object ([ref]$LockButton) -FindWhere { $_.Name -eq $MenuName } -DigProperties 'Parent' -FindMax 1
    if (-not $Menu) { return }

    $ParentBorder = Get-ParentWrapperBorder -Element $Menu
    if ($ParentBorder -and $ParentBorder.Tag -is [hashtable] -and $ParentBorder.Tag.IsArray) {
        Update-ArrayButtonsState -Wrapper $ParentBorder
        return
    }

    $LockableButtonSuffixes = @(
        $AddArrayItemButtonName
        $SortMenuNameSuffix
        $RandomValuesButtonNameSuffix
        $ClearButtonNameSuffix
        $DisableEnableButtonNameSuffix
        $DeleteButtonNameSuffix
    )

    Set-MenuButtonsEnabledState -Menu $Menu -Suffixes $LockableButtonSuffixes -IsEnabled $IsEnabled
    if ($ParentBorder) {
        Update-WrapperPasteButtonState -Wrapper $ParentBorder
    }

    Stop-FunctionMeasurement -FunctionName 'Set-LockableButtonsState'
} # END function Set-LockableButtonsState

function Get-IsLocked {
    param($Object)
    Start-FunctionMeasurement -FunctionName "Get-IsLocked"
    $Target = Resolve-TargetElement $Object
    if (-not $Target) {
        Stop-FunctionMeasurement -FunctionName "Get-IsLocked"
        return $false
    }

    $Wrapper = if (@($ContentHeaderBorderName, $ContentBorderName) -contains $Target.Name) {
        $Target
    }
    else {
        $Resolved = Resolve-ActionTargetWrapper -Sender $Target
        if ($Resolved) { $Resolved } else { $Target }
    }

    $IsLocked = Get-IsElementLockedSelf $Wrapper
    Stop-FunctionMeasurement -FunctionName "Get-IsLocked"
    return [bool]$IsLocked
} # END function Get-IsLocked

function Get-WrapperOwnActionButton {
    param(
        [Parameter(Position = 0)]
        [Alias('Wrapper')]
        $Element,
        [switch]$IsDisableButton,
        [string]$Name,
        [string]$Suffix
    )
    Start-FunctionMeasurement -FunctionName "Get-WrapperOwnActionButton"
    $TargetElement = Resolve-TargetElement $Element
    if (-not $TargetElement) { return $null }
    Ensure-WrapperActionButtons -Element $TargetElement
    $SearchRoot = if ($script:UniversalSharedMenu -and $script:UniversalSharedMenu.Tag -is [hashtable] -and $script:UniversalSharedMenu.Tag.ActiveWrapper -eq $TargetElement) { $script:UniversalSharedMenu } else { Get-WrapperMenu -Wrapper $TargetElement }
    if (-not $SearchRoot) { $SearchRoot = $TargetElement }

    $Found = $null
    if ($SearchRoot.Tag -is [hashtable] -and $SearchRoot.Tag.ButtonsByName) {
        $ButtonMap = $SearchRoot.Tag.ButtonsByName
        if (-not [string]::IsNullOrWhiteSpace($Name) -and $ButtonMap.ContainsKey($Name)) {
            $Found = $ButtonMap[$Name]
        }
        elseif (-not [string]::IsNullOrWhiteSpace($Suffix)) {
            foreach ($Key in $ButtonMap.Keys) {
                if ($Key -like "*$Suffix") {
                    $Found = $ButtonMap[$Key]
                    break
                }
            }
        }
        elseif ($IsDisableButton) {
            foreach ($Key in $ButtonMap.Keys) {
                if ($Key -like "*$DisableEnableButtonNameSuffix" -and $Key -notlike "*All*") {
                    $Found = $ButtonMap[$Key]
                    break
                }
            }
        }
        else {
            if ($ButtonMap.ContainsKey($LockUnlockButtonName)) {
                $Found = $ButtonMap[$LockUnlockButtonName]
            }
        }
    }

    if (-not $Found) {
        if (-not [string]::IsNullOrWhiteSpace($Name)) {
            $Found = Find-ObjectWhere -Object ([ref]$SearchRoot) -FindWhere { $_.Name -eq $Name } -FindMax 1
        }
        elseif (-not [string]::IsNullOrWhiteSpace($Suffix)) {
            $Found = Find-ObjectWhere -Object ([ref]$SearchRoot) -FindWhere { $_.Name -like "*$Suffix" } -FindMax 1
        }
        elseif ($IsDisableButton) {
            $Found = Find-ObjectWhere -Object ([ref]$SearchRoot) -FindWhere { $_.Name -like "*$DisableEnableButtonNameSuffix" -and $_.Name -notlike "*All*" } -FindMax 1
        }
        else {
            $Found = Find-ObjectWhere -Object ([ref]$SearchRoot) -FindWhere { $_.Name -eq $LockUnlockButtonName } -FindMax 1
        }
    }
    Stop-FunctionMeasurement -FunctionName "Get-WrapperOwnActionButton"
    return (Resolve-TargetElement $Found)
} # END function Get-WrapperOwnActionButton

function Test-WrapperSelfState {
    param(
        [Parameter(Mandatory)]$Element,
        [Parameter(Mandatory)][string]$TagPropertyName,
        [Parameter(Mandatory)][scriptblock]$IndicatorResolver,
        [Parameter(Mandatory)][AllowNull()]$ActiveIcon,
        [switch]$IsDisableButton
    )
    Start-FunctionMeasurement -FunctionName "Test-WrapperSelfState"
    $Target = Resolve-TargetElement $Element
    if ($Target -and $Target.Tag -is [hashtable] -and $Target.Tag.ContainsKey($TagPropertyName) -and $Target.Tag[$TagPropertyName]) {
        Stop-FunctionMeasurement -FunctionName "Test-WrapperSelfState"
        return $true
    }
    $Indicator = & $IndicatorResolver $Element
    if ($Indicator) {
        Stop-FunctionMeasurement -FunctionName "Test-WrapperSelfState"
        return $true
    }
    $ActionButton = if ($IsDisableButton) {
        Get-WrapperOwnActionButton -Element $Element -IsDisableButton
    }
    else {
        Get-WrapperOwnActionButton -Element $Element
    }
    if ($ActionButton) {
        $IsActive = ($ActionButton.Icon -eq $ActiveIcon)
        Stop-FunctionMeasurement -FunctionName "Test-WrapperSelfState"
        return $IsActive
    }
    Stop-FunctionMeasurement -FunctionName "Test-WrapperSelfState"
    return $false
} # END function Test-WrapperSelfState

function Get-IsElementLockedSelf {
    param($Element)
    Start-FunctionMeasurement -FunctionName "Get-IsElementLockedSelf"
    $ReturnValue = Test-WrapperSelfState `
        -Element $Element `
        -TagPropertyName 'IsLocked' `
        -IndicatorResolver { param($Item) Get-WrapperLockIndicatorButton -Wrapper $Item } `
        -ActiveIcon $LockUnlockButtonIconLocked
    Stop-FunctionMeasurement -FunctionName "Get-IsElementLockedSelf"
    return $ReturnValue
} # END function Get-IsElementLockedSelf

function Get-IsElementDisabledSelf {
    param($Element)
    Start-FunctionMeasurement -FunctionName "Get-IsElementDisabledSelf"
    $ReturnValue = Test-WrapperSelfState `
        -Element $Element `
        -TagPropertyName 'IsDisabled' `
        -IndicatorResolver { param($Item) Get-WrapperDisableIndicatorButton -Wrapper $Item } `
        -ActiveIcon $DisableEnableButtonIconDisabled `
        -IsDisableButton
    Stop-FunctionMeasurement -FunctionName "Get-IsElementDisabledSelf"
    return $ReturnValue
} # END function Get-IsElementDisabledSelf

function Set-TargetLockedState {
    param(
        $Target,
        [bool]$IsLocked
    )
    Start-FunctionMeasurement -FunctionName 'Set-TargetLockedState'
    $TargetElement = Resolve-TargetElement $Target
    if (-not $TargetElement) {
        Stop-FunctionMeasurement -FunctionName 'Set-TargetLockedState'
        return
    }

    if (-not ($TargetElement.Tag -is [hashtable])) { $TargetElement.Tag = @{} }
    $TargetElement.Tag.IsLocked = $IsLocked

    Set-WrapperLockVisualState -Wrapper $TargetElement -IsLocked $IsLocked

    $OwnMenu = Get-WrapperMenu -Wrapper $TargetElement
    if ($OwnMenu) {
        Set-MenuButtonsEnabledState -Menu $OwnMenu -Suffixes @($RandomValuesButtonNameSuffix, $ClearButtonNameSuffix, $DisableEnableButtonNameSuffix, $DeleteButtonNameSuffix) -IsEnabled (-not $IsLocked)
    }

    if ($script:UniversalSharedMenu -and $script:UniversalSharedMenu.Tag -is [hashtable] -and $script:UniversalSharedMenu.Tag.ActiveWrapper -eq $TargetElement) {
        Update-UniversalMenuActionsVisibility -TargetWrapper $TargetElement
    }

    Stop-FunctionMeasurement -FunctionName 'Set-TargetLockedState'
} # END function Set-TargetLockedState

function Get-WrapperMinimizeMaximizeState {
    param($Element)
    Start-FunctionMeasurement -FunctionName "Get-WrapperMinimizeMaximizeState"
    $TargetElement = Resolve-TargetElement $Element
    if (-not $TargetElement -or $TargetElement.Name -ne $ContentHeaderBorderName) { return $null }
    $MinimizeMaximizeButton = Get-WrapperOwnActionButton -Element $TargetElement -Name $MinimizeMaximizeButtonName
    if (-not $MinimizeMaximizeButton) { return $null }
    $ContentSlot = Get-WrapperContentSlot -Wrapper $TargetElement
    if ($ContentSlot) {
        return ($ContentSlot.Visibility -eq 'Collapsed')
    }
    Stop-FunctionMeasurement -FunctionName "Get-WrapperMinimizeMaximizeState"
    return ($MinimizeMaximizeButton.Header -eq $MinimizeMaximizeButtonMaximizedIcon)
} # END function Get-WrapperMinimizeMaximizeState

function Set-TargetMinimizeMaximizeState {
    param(
        $Target,
        [bool]$IsMinimized
    )
    Start-FunctionMeasurement -FunctionName 'Set-TargetMinimizeMaximizeState'
    $TargetElement = Resolve-TargetElement $Target
    if (-not $TargetElement -or $TargetElement.Name -ne $ContentHeaderBorderName) { return }
    $MinimizeMaximizeButton = Get-WrapperOwnActionButton -Element $TargetElement -Name $MinimizeMaximizeButtonName
    $ContentSlot = Get-WrapperContentSlot -Wrapper $TargetElement
    if (-not $MinimizeMaximizeButton -or -not $ContentSlot) { return }

    Set-ContentSlotCollapseState -ContentSlotElement $ContentSlot -MinimizeMaximizeButton $MinimizeMaximizeButton -ContentHeaderBorder $TargetElement -Collapse $IsMinimized

    Stop-FunctionMeasurement -FunctionName 'Set-TargetMinimizeMaximizeState'
} # END function Set-TargetMinimizeMaximizeState

function Set-TargetDisabledState {
    param(
        $Target,
        [bool]$IsDisabled,
        [switch]$SkipParentSynchronization
    )
    Start-FunctionMeasurement -FunctionName 'Set-TargetDisabledState'
    $TargetElement = Resolve-TargetElement $Target
    if (-not $TargetElement) {
        Stop-FunctionMeasurement -FunctionName 'Set-TargetDisabledState'
        return
    }

    if (-not ($TargetElement.Tag -is [hashtable])) { $TargetElement.Tag = @{} }
    $TargetElement.Tag.IsDisabled = $IsDisabled

    Set-WrapperDisabledVisualState -Wrapper $TargetElement -IsDisabled $IsDisabled

    $ContentSlot = Get-WrapperContentSlot -Wrapper $TargetElement
    if ($ContentSlot) {
        $ContentSlot.IsEnabled = (-not $IsDisabled)
    }
    $OwnContent = if ($TargetElement.Tag -is [hashtable] -and $TargetElement.Tag.ContainsKey('Content') -and $TargetElement.Tag.Content) {
        $TargetElement.Tag.Content
    }
    else {
        Find-ObjectWhere -Object ([ref]$TargetElement) -FindWhere { $_.Name -eq $ContentElementName } -DepthMax 2 -FindMax 1
    }
    if ($OwnContent) {
        $OwnContent.IsEnabled = (-not $IsDisabled)
    }
    $DateTimePicker = if ($TargetElement.Tag -is [hashtable] -and $TargetElement.Tag.ContainsKey('CustomDateTimePicker') -and $TargetElement.Tag.CustomDateTimePicker) {
        $TargetElement.Tag.CustomDateTimePicker
    }
    else {
        Find-ObjectWhere -Object ([ref]$TargetElement) -FindWhere { $_.Name -eq $CustomDateTimePickerName } -DepthMax 2 -FindMax 1
    }
    if ($DateTimePicker) {
        $DateTimePicker.IsEnabled = (-not $IsDisabled)
    }

    if (-not $SkipParentSynchronization) {
        Confirm-ArrayEnableButton -Item ([ref]$TargetElement)
        $ParentBorder = Get-ParentWrapperBorder -Element $TargetElement -HeaderOnly
        if ($ParentBorder) {
            $ParentSlot = Get-WrapperContentSlot -Wrapper $ParentBorder
            if ($ParentSlot) {
                Synchronize-ArraySlotState -ContentSlot $ParentSlot -ContainerWrapper $ParentBorder
            }
        }
    }

    if ($script:UniversalSharedMenu -and $script:UniversalSharedMenu.Tag -is [hashtable] -and $script:UniversalSharedMenu.Tag.ActiveWrapper -eq $TargetElement) {
        Update-UniversalMenuActionsVisibility -TargetWrapper $TargetElement
    }

    Stop-FunctionMeasurement -FunctionName 'Set-TargetDisabledState'
} # END function Set-TargetDisabledState

#endregion #3 Button Elements

#endregion #2 Content Controls

#endregion #1 Content Controls

#endregion #0 User Interface Controls


#region #0 Functions

function Get-TypeConstructors {
    param($Type)
    Start-FunctionMeasurement -FunctionName "Get-TypeConstructors"
    if (-not $Type) { return $null }
    $ResolvedType = if ($Type -is [type]) { $Type } else { try { [type]$Type } catch { return $null } }
    if (-not $ResolvedType) { return $null }
    $TypeName = $ResolvedType.FullName
    if ($script:TypeConstructorsCache.ContainsKey($TypeName)) {
        return $script:TypeConstructorsCache[$TypeName]
    }
    $ConstructorIndex = 0
    try {
        $Constructors = $ResolvedType.GetConstructors()
        $Results = [System.Collections.ArrayList]@()
    }
    catch {
        Add-ScriptExecutionError -Context 'Get-TypeConstructors' -ErrorRecord $_
        return $null
    }
    :Constructors foreach ($Constructor in $Constructors) {
        $ConstructorIndex++
        $Parameters = $Constructor.GetParameters()
        :Parameters foreach ($Parameter in $Parameters) {
            [void]$Results.Add([PSCustomObject]@{
                    Constructor  = $ConstructorIndex
                    Name         = $Parameter.Name
                    Type         = $Parameter.ParameterType.FullName
                    DefaultValue = $Parameter.DefaultValue
                })
            if ($Parameter.HasDefaultValue) {
                Write-Host "HasDefaultValue: $($Parameter.DefaultValue)" -ForegroundColor Yellow
            }
        } # Parameters
    } # Constructors
    $script:TypeConstructorsCache[$TypeName] = @($Results)
    Stop-FunctionMeasurement -FunctionName "Get-TypeConstructors"
    return @($Results)
} # END function Get-TypeConstructors

function New-MainMenuBar {
    Start-FunctionMeasurement -FunctionName 'New-MainMenuBar'

    $MainMenuBar = New-BaseMenu @{
        Name       = 'Application_Main_Menu_Bar'
        Background = $StatusBarDefaultBackgroundBrush
        Foreground = $StatusBarTextForegroundBrush
    }

    # File Menu
    $FileMenuItem = New-BaseMenuItem @{
        Header = $MainMenuHeaderFile
    }
    $ExitMenuItem = New-BaseMenuItem @{
        Header = $MainMenuFileItemExit
    }
    $ExitMenuItem.Add_Click({
            if ($BaseWindow) {
                $BaseWindow.Close()
            }
        })
    [void]$FileMenuItem.Items.Add($ExitMenuItem)
    [void]$MainMenuBar.Items.Add($FileMenuItem)

    # Edit Menu
    $EditMenuItem = New-BaseMenuItem @{
        Header = $MainMenuHeaderEdit
    }
    [void]$MainMenuBar.Items.Add($EditMenuItem)

    # View Menu
    $ViewMenuItem = New-BaseMenuItem @{
        Header = $MainMenuHeaderView
    }
    $ToggleObjectViewerMenuItem = New-BaseMenuItem @{
        Header = $MainMenuViewItemToggleObjectViewer
    }
    $ToggleObjectViewerMenuItem.Add_Click({
            Toggle-ConstructedObjectViewerPane
        })
    [void]$ViewMenuItem.Items.Add($ToggleObjectViewerMenuItem)
    [void]$MainMenuBar.Items.Add($ViewMenuItem)

    # Options Menu
    $OptionsMenu = New-BaseMenuItem @{
        Header = $MainMenuHeaderOptions
    }
    $KeyBindingsMenuItem = New-BaseMenuItem @{
        Header = $MainMenuOptionsItemKeyBindings
    }
    $KeyBindingsMenuItem.Add_Click({
            # Reserved for interactive key bindings configuration dialog
        })
    $ResetKeyBindingsMenuItem = New-BaseMenuItem @{
        Header = $MainMenuOptionsItemResetKeyBindings
    }
    $ResetKeyBindingsMenuItem.Add_Click({
            Reset-MenuActionKeyBindingsConfiguration -PersistToConfigurationFile
        })
    [void]$OptionsMenu.Items.Add($KeyBindingsMenuItem)
    [void]$OptionsMenu.Items.Add($ResetKeyBindingsMenuItem)
    [void]$MainMenuBar.Items.Add($OptionsMenu)

    # Help Menu
    $HelpMenuItem = New-BaseMenuItem @{
        Header = $MainMenuHeaderHelp
    }
    $AboutMenuItem = New-BaseMenuItem @{
        Header = $MainMenuHelpItemAbout
    }
    $AboutMenuItem.Add_Click({
            if ('System.Windows.MessageBox' -as [type]) {
                [System.Windows.MessageBox]::Show("PowerShell Viewer`nVersion 3.0", $MainMenuHelpItemAbout)
            }
        })
    [void]$HelpMenuItem.Items.Add($AboutMenuItem)
    [void]$MainMenuBar.Items.Add($HelpMenuItem)

    $script:ApplicationMainMenuBar = $MainMenuBar
    Stop-FunctionMeasurement -FunctionName 'New-MainMenuBar'
    return $MainMenuBar
} # END function New-MainMenuBar

function New-ApplicationStatusBar {
    Start-FunctionMeasurement -FunctionName 'New-ApplicationStatusBar'

    $StatusBarPanel = New-BaseDockPanel @{
        Name          = 'Application_Status_Bar'
        Background    = $StatusBarDefaultBackgroundBrush
        Height        = 26
        LastChildFill = $true
    }

    $CreateSegmentBorder = {
        param([string]$BorderName, [string]$DockPosition)
        $BorderElement = New-BaseBorder @{
            Name            = $BorderName
            BorderBrush     = $StatusBarSegmentBorderBrush
            BorderThickness = $StatusBarSegmentBorderThickness
            CornerRadius    = $StatusBarSegmentCornerRadius
            Margin          = $StatusBarSegmentMargin
            Padding         = $StatusBarSegmentPadding
            Background      = 'Transparent'
        }
        [System.Windows.Controls.DockPanel]::SetDock($BorderElement, $DockPosition)
        return $BorderElement
    }

    # Segment 1: Activity & Error Badge (Left)
    $script:StatusBarActivityBadgeBorder = & $CreateSegmentBorder 'Status_Bar_Activity_Border' 'Left'
    $script:StatusBarActivityBadgeBorder.Cursor = 'Hand'
    $script:StatusBarActivityBadgeBorder.Add_MouseDown({
            Show-ScriptExecutionErrors
        })
    $script:StatusBarActivityBadge = New-BaseTextBlock @{
        Name       = 'Status_Bar_Activity_Text'
        Text       = $StatusBarErrorCleanText
        Foreground = $StatusBarTextForegroundBrush
        FontSize   = 11
        FontFamily = $FontFamily
    }
    $script:StatusBarActivityBadgeBorder.Child = $script:StatusBarActivityBadge
    [void]$StatusBarPanel.Children.Add($script:StatusBarActivityBadgeBorder)

    # Segment 2: QuickSet State (Left)
    $QuickSetBorder = & $CreateSegmentBorder 'Status_Bar_QuickSet_Border' 'Left'
    $script:StatusBarQuickSetIndicator = New-BaseTextBlock @{
        Name       = 'Status_Bar_QuickSet_Text'
        Text       = "$($StatusBarQuickSetPrefix)$($StatusBarQuickSetNoneText)"
        Foreground = $StatusBarTextForegroundBrush
        FontSize   = 11
        FontFamily = $FontFamily
    }
    $QuickSetBorder.Child = $script:StatusBarQuickSetIndicator
    [void]$StatusBarPanel.Children.Add($QuickSetBorder)

    # Segment 5: Hotkey Guidance (Right)
    $HotkeyBorder = & $CreateSegmentBorder 'Status_Bar_Hotkey_Border' 'Right'
    $script:StatusBarHotkeyIndicator = New-BaseTextBlock @{
        Name       = 'Status_Bar_Hotkey_Text'
        Text       = $StatusBarHotkeyHint
        Foreground = $StatusBarTextForegroundBrush
        FontSize   = 11
        FontFamily = $FontFamily
    }
    $HotkeyBorder.Child = $script:StatusBarHotkeyIndicator
    [void]$StatusBarPanel.Children.Add($HotkeyBorder)

    # Segment 4: Execution Duration (Right)
    $DurationBorder = & $CreateSegmentBorder 'Status_Bar_Duration_Border' 'Right'
    $DurationBorder.Cursor = 'Hand'
    $DurationBorder.Add_MouseDown({
            $SummaryData = Get-FunctionMeasurementSummary
            if ($SummaryData) {
                $SummaryData | Out-GridView -Title 'Function Measurement Summary'
            }
        })
    $script:StatusBarDurationIndicator = New-BaseTextBlock @{
        Name       = 'Status_Bar_Duration_Text'
        Text       = "$($StatusBarDurationPrefix)0.0 $($StatusBarDurationUnitText)"
        Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString($StatusBarDurationGreenBrush)
        FontSize   = 11
        FontFamily = $FontFamily
    }
    $DurationBorder.Child = $script:StatusBarDurationIndicator
    [void]$StatusBarPanel.Children.Add($DurationBorder)

    # Segment 3: Target Type (Fill - Remaining space)
    $TargetTypeBorder = & $CreateSegmentBorder 'Status_Bar_Target_Border' 'Left'
    $script:StatusBarTargetIndicator = New-BaseTextBlock @{
        Name       = 'Status_Bar_Target_Text'
        Text       = "$($StatusBarTargetPrefix)$($StatusBarTargetNoneText)"
        Foreground = $StatusBarTextForegroundBrush
        FontSize   = 11
        FontFamily = $FontFamily
    }
    $TargetTypeBorder.Child = $script:StatusBarTargetIndicator
    [void]$StatusBarPanel.Children.Add($TargetTypeBorder)

    $script:ApplicationStatusBar = $StatusBarPanel
    Stop-FunctionMeasurement -FunctionName 'New-ApplicationStatusBar'
    return $StatusBarPanel
} # END function New-ApplicationStatusBar

function Update-StatusBarStatus {
    param(
        [string]$StatusText,
        [int]$ErrorCount = -1
    )
    Start-FunctionMeasurement -FunctionName 'Update-StatusBarStatus'
    if (-not $script:StatusBarActivityBadge) {
        Stop-FunctionMeasurement -FunctionName 'Update-StatusBarStatus'
        return
    }

    $ResolvedErrorCount = if ($ErrorCount -ge 0) {
        $ErrorCount
    }
    elseif ($script:ScriptExecutionErrors) {
        $script:ScriptExecutionErrors.Count
    }
    else {
        0
    }

    if ($ResolvedErrorCount -gt 0) {
        $script:StatusBarActivityBadge.Text = "$($StatusBarErrorCountPrefix)$($ResolvedErrorCount)"
        if ($script:StatusBarActivityBadgeBorder) {
            $script:StatusBarActivityBadgeBorder.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString($StatusBarErrorBadgeBackgroundBrush)
        }
    }
    else {
        $script:StatusBarActivityBadge.Text = if (-not [string]::IsNullOrWhiteSpace($StatusText)) { $StatusText } else { $StatusBarErrorCleanText }
        if ($script:StatusBarActivityBadgeBorder) {
            $script:StatusBarActivityBadgeBorder.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString($StatusBarSegmentBorderBrush)
        }
    }
    Stop-FunctionMeasurement -FunctionName 'Update-StatusBarStatus'
} # END function Update-StatusBarStatus

function Update-StatusBarDuration {
    param([double]$DurationMilliseconds)
    Start-FunctionMeasurement -FunctionName 'Update-StatusBarDuration'
    if (-not $script:StatusBarDurationIndicator) {
        Stop-FunctionMeasurement -FunctionName 'Update-StatusBarDuration'
        return
    }

    $script:StatusBarDurationIndicator.Text = "$($StatusBarDurationPrefix)$([math]::Round($DurationMilliseconds, 1)) $($StatusBarDurationUnitText)"
    $TargetColor = if ($DurationMilliseconds -lt $StatusBarGreenDurationThreshold) {
        $StatusBarDurationGreenBrush
    }
    elseif ($DurationMilliseconds -le $StatusBarYellowDurationThreshold) {
        $StatusBarDurationYellowBrush
    }
    else {
        $StatusBarDurationRedBrush
    }
    $script:StatusBarDurationIndicator.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString($TargetColor)
    Stop-FunctionMeasurement -FunctionName 'Update-StatusBarDuration'
} # END function Update-StatusBarDuration

function Update-StatusBarQuickSet {
    param([string]$QuickSetName)
    Start-FunctionMeasurement -FunctionName 'Update-StatusBarQuickSet'
    if (-not $script:StatusBarQuickSetIndicator) {
        Stop-FunctionMeasurement -FunctionName 'Update-StatusBarQuickSet'
        return
    }

    $ResolvedQuickSetName = if (-not [string]::IsNullOrWhiteSpace($QuickSetName)) {
        $QuickSetName
    }
    else {
        $ActiveWrappers = if ($BaseWindow) { Get-ActiveQuickSetWrappers -Window $BaseWindow } else { $null }
        if ($ActiveWrappers -and $ActiveWrappers.Count -gt 0) {
            $ActiveWrappers[0].Tag['ActiveQuickSet']
        }
        else {
            $StatusBarQuickSetNoneText
        }
    }

    $IsDirty = $script:ModifiedFormItemSet.Count -gt 0
    $DirtySuffix = if ($IsDirty) { $ModificationIndicatorAsterisk } else { '' }
    $script:StatusBarQuickSetIndicator.Text = "$($StatusBarQuickSetPrefix)$($ResolvedQuickSetName)$($DirtySuffix)"
    Stop-FunctionMeasurement -FunctionName 'Update-StatusBarQuickSet'
} # END function Update-StatusBarQuickSet

function Update-StatusBarTarget {
    param([string]$TargetTypeName)
    Start-FunctionMeasurement -FunctionName 'Update-StatusBarTarget'
    if (-not $script:StatusBarTargetIndicator) {
        Stop-FunctionMeasurement -FunctionName 'Update-StatusBarTarget'
        return
    }
    $DisplayTarget = if (-not [string]::IsNullOrWhiteSpace($TargetTypeName)) { $TargetTypeName } else { $StatusBarTargetNoneText }
    $script:StatusBarTargetIndicator.Text = "$($StatusBarTargetPrefix)$($DisplayTarget)"
    Stop-FunctionMeasurement -FunctionName 'Update-StatusBarTarget'
} # END function Update-StatusBarTarget

function Add-FormItemModificationIndicator {
    param([Parameter(Mandatory)]$OriginatingElement)
    Start-FunctionMeasurement -FunctionName 'Add-FormItemModificationIndicator'
    if ($script:SuppressModificationTracking) {
        Stop-FunctionMeasurement -FunctionName 'Add-FormItemModificationIndicator'
        return
    }

    $ResolvedElement = Resolve-TargetElement $OriginatingElement
    if (-not $ResolvedElement) {
        Stop-FunctionMeasurement -FunctionName 'Add-FormItemModificationIndicator'
        return
    }

    $CurrentWrapper = Get-ParentWrapperBorder -Element $ResolvedElement
    if (-not $CurrentWrapper) {
        if ($ResolvedElement.Name -in @($ContentHeaderBorderName, $ContentBorderName)) {
            $CurrentWrapper = $ResolvedElement
        }
    }

    while ($null -ne $CurrentWrapper) {
        $WrapperIdentity = if ($CurrentWrapper.Tag -is [hashtable] -and $CurrentWrapper.Tag.ContainsKey('Identity')) {
            [string]$CurrentWrapper.Tag.Identity
        }
        else {
            [string]$CurrentWrapper.GetHashCode()
        }
        [void]$script:ModifiedFormItemSet.Add($WrapperIdentity)

        $TitleElement = Get-WrapperHeaderTitleElement -Wrapper $CurrentWrapper
        if ($TitleElement -and -not $TitleElement.Text.EndsWith($ModificationIndicatorAsterisk)) {
            $TitleElement.Text = $TitleElement.Text + $ModificationIndicatorAsterisk
        }

        if ($CurrentWrapper.Parent) {
            $CurrentWrapper = Get-ParentWrapperBorder -Element $CurrentWrapper.Parent
        }
        else {
            $CurrentWrapper = $null
        }
    }

    Update-StatusBarQuickSet
    Stop-FunctionMeasurement -FunctionName 'Add-FormItemModificationIndicator'
} # END function Add-FormItemModificationIndicator

function Clear-FormItemModificationIndicators {
    Start-FunctionMeasurement -FunctionName 'Clear-FormItemModificationIndicators'
    $script:ModifiedFormItemSet.Clear()

    if ($BaseWindow) {
        $AllTitleElements = Find-ObjectWhere -Object ([ref]$BaseWindow) -FindWhere {
            $_.Name -eq $ContentHeaderTitleValueName
        }
        if ($AllTitleElements) {
            foreach ($TitleElement in @($AllTitleElements)) {
                $ResolvedTitle = Resolve-TargetElement $TitleElement
                if ($ResolvedTitle -and $ResolvedTitle.Text -and $ResolvedTitle.Text.EndsWith($ModificationIndicatorAsterisk)) {
                    $ResolvedTitle.Text = $ResolvedTitle.Text.Substring(0, $ResolvedTitle.Text.Length - $ModificationIndicatorAsterisk.Length)
                }
            }
        }
    }

    Update-StatusBarQuickSet
    Stop-FunctionMeasurement -FunctionName 'Clear-FormItemModificationIndicators'
} # END function Clear-FormItemModificationIndicators

function ConvertTo-SafeJsonRepresentation {
    param(
        [Parameter(Mandatory)]$InputTargetObject,
        [int]$SerializationDepth = 100
    )
    Start-FunctionMeasurement -FunctionName 'ConvertTo-SafeJsonRepresentation'
    try {
        $JsonResult = ConvertTo-Json -InputObject $InputTargetObject -Depth $SerializationDepth -WarningAction Stop -ErrorAction Stop
        Stop-FunctionMeasurement -FunctionName 'ConvertTo-SafeJsonRepresentation'
        return $JsonResult
    }
    catch {
        $ExceptionMessage = $_.Exception.Message
        if ($ExceptionMessage -match 'circular reference' -or $ExceptionMessage -match 'cycle' -or $ExceptionMessage -match 'exceeded the set depth') {
            $TargetType = if ($null -ne $InputTargetObject) { $InputTargetObject.GetType().FullName } else { 'null' }
            $TargetHashCode = if ($null -ne $InputTargetObject) { $InputTargetObject.GetHashCode() } else { 0 }
            $ReferenceLabel = "[Circular Reference Detected: $TargetType (Identifier: $TargetHashCode)]"
            Stop-FunctionMeasurement -FunctionName 'ConvertTo-SafeJsonRepresentation'
            return $ReferenceLabel
        }
        else {
            $FallbackText = if ($null -ne $InputTargetObject) { [string]$InputTargetObject } else { '' }
            Stop-FunctionMeasurement -FunctionName 'ConvertTo-SafeJsonRepresentation'
            return $FallbackText
        }
    }
} # END function ConvertTo-SafeJsonRepresentation

function Show-CollectionViewerDialog {
    param(
        [Parameter(Mandatory)][string]$PropertyName,
        $CollectionValue,
        $TargetObject = $null,
        [System.Reflection.PropertyInfo]$PropertyInformation = $null
    )
    Start-FunctionMeasurement -FunctionName 'Show-CollectionViewerDialog'

    $CollectionItems = [System.Collections.ArrayList]::new()
    if ($null -ne $CollectionValue) {
        foreach ($Item in $CollectionValue) {
            [void]$CollectionItems.Add($Item)
        }
    }

    $DialogWindow = New-BaseWindow -Parameters @{
        Title                 = "Collection Viewer - $PropertyName"
        Width                 = 700
        Height                = 500
        WindowStartupLocation = 'CenterOwner'
        Owner                 = $BaseWindow
        Background            = $MainWindowBackgroundColor
    }

    $RootGrid = [System.Windows.Controls.Grid]::new()
    $HeaderRowDefinition = [System.Windows.Controls.RowDefinition]::new()
    $HeaderRowDefinition.Height = [System.Windows.GridLength]::Auto
    $ContentRowDefinition = [System.Windows.Controls.RowDefinition]::new()
    $ContentRowDefinition.Height = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
    $FooterRowDefinition = [System.Windows.Controls.RowDefinition]::new()
    $FooterRowDefinition.Height = [System.Windows.GridLength]::Auto
    $RootGrid.RowDefinitions.Add($HeaderRowDefinition)
    $RootGrid.RowDefinitions.Add($ContentRowDefinition)
    $RootGrid.RowDefinitions.Add($FooterRowDefinition)

    $IsPropertyReadOnly = ($null -ne $PropertyInformation -and -not $PropertyInformation.CanWrite)
    if (-not $IsPropertyReadOnly -and $null -ne $CollectionValue) {
        if ($CollectionValue -is [System.Collections.IList] -and $CollectionValue.IsReadOnly) {
            $IsPropertyReadOnly = $true
        }
        elseif ($CollectionValue -is [System.Collections.IDictionary] -and $CollectionValue.IsReadOnly) {
            $IsPropertyReadOnly = $true
        }
    }

    $HeaderTitleText = if ($null -eq $CollectionValue) {
        "Collection: $PropertyName (Null Collection - 0 items)"
    }
    else {
        "Collection: $PropertyName ($($CollectionItems.Count) items)"
    }
    if ($IsPropertyReadOnly) {
        $HeaderTitleText += " $ConstructedViewerReadOnlyPadlockBadge"
    }

    $HeaderBlock = New-BaseTextBlock @{
        Text              = $HeaderTitleText
        Foreground        = $StatusBarTextForegroundBrush
        FontWeight        = 'Bold'
        FontSize          = 13
        Margin            = 8
        VerticalAlignment = 'Center'
    }
    [System.Windows.Controls.Grid]::SetRow($HeaderBlock, 0)
    [void]$RootGrid.Children.Add($HeaderBlock)

    $DialogScrollViewer = New-BaseScrollViewer @{
        VerticalScrollBarVisibility   = 'Auto'
        HorizontalScrollBarVisibility = 'Auto'
        Margin                        = 4
    }
    [System.Windows.Controls.Grid]::SetRow($DialogScrollViewer, 1)

    $ItemsStackPanel = New-BaseStackPanel @{
        Orientation = 'Vertical'
        Margin      = 4
    }

    $ItemInputEntries = [System.Collections.ArrayList]::new()

    if ($CollectionItems.Count -eq 0) {
        $EmptyPlaceholderBlock = New-BaseTextBlock @{
            Text                = $CollectionViewerEmptyCollectionPlaceholderText
            Foreground          = $ControlForegroundMutedColor
            FontSize            = 12
            HorizontalAlignment = 'Center'
            VerticalAlignment   = 'Center'
            Margin              = 24
        }
        [void]$ItemsStackPanel.Children.Add($EmptyPlaceholderBlock)
    }
    else {
        for ($Index = 0; $Index -lt $CollectionItems.Count; $Index++) {
            $CurrentItem = $CollectionItems[$Index]

            $ItemRowBorder = New-BaseBorder @{
                BorderBrush     = $ObjectViewerPropertyRowBorderBrush
                BorderThickness = 1
                CornerRadius    = 2
                Margin          = 2
                Padding         = 4
            }

            $ItemRowDockPanel = New-BaseDockPanel @{
                LastChildFill = $true
            }

            $IndexLabel = New-BaseTextBlock @{
                Text              = "[$Index]"
                Foreground        = $ControlForegroundMutedColor
                FontSize          = 11
                FontWeight        = 'Bold'
                Width             = $CollectionViewerIndexLabelWidth
                VerticalAlignment = 'Center'
            }
            [System.Windows.Controls.DockPanel]::SetDock($IndexLabel, [System.Windows.Controls.Dock]::Left)
            [void]$ItemRowDockPanel.Children.Add($IndexLabel)

            $ItemTypeFullName = if ($null -ne $CurrentItem) { $CurrentItem.GetType().FullName } else { 'Null' }
            $ItemTypeLabel = New-BaseTextBlock @{
                Text              = if ($null -ne $CurrentItem) { "[$($CurrentItem.GetType().Name)]" } else { '[Null]' }
                ToolTip           = "Item Type: $ItemTypeFullName"
                Foreground        = $ControlForegroundMutedColor
                FontSize          = 10
                Width             = $CollectionViewerItemTypeLabelWidth
                VerticalAlignment = 'Center'
                Margin            = 4
            }
            [System.Windows.Controls.DockPanel]::SetDock($ItemTypeLabel, [System.Windows.Controls.Dock]::Right)
            [void]$ItemRowDockPanel.Children.Add($ItemTypeLabel)

            $ItemValueText = if ($null -eq $CurrentItem) {
                ''
            }
            elseif ($CurrentItem -is [string]) {
                $CurrentItem
            }
            else {
                ConvertTo-SafeJsonRepresentation -InputTargetObject $CurrentItem -SerializationDepth 10
            }

            $ItemTextBox = New-BaseTextBox @{
                Text                        = $ItemValueText
                Foreground                  = if ($IsPropertyReadOnly) { $ControlForegroundMutedColor } else { $ControlForegroundLightColor }
                Background                  = $StatusBarDefaultBackgroundBrush
                BorderBrush                 = $ObjectViewerPropertyRowBorderBrush
                BorderThickness             = 1
                FontSize                    = 11
                Padding                     = 4
                Margin                      = 2
                AcceptsReturn               = $true
                MaxHeight                   = 80
                VerticalScrollBarVisibility = 'Auto'
                IsReadOnly                  = $IsPropertyReadOnly
                ToolTip                     = if ($IsPropertyReadOnly) { $CollectionViewerItemReadOnlyToolTip } else { $null }
            }
            [void]$ItemRowDockPanel.Children.Add($ItemTextBox)

            $ItemRowBorder.Child = $ItemRowDockPanel
            [void]$ItemsStackPanel.Children.Add($ItemRowBorder)

            [void]$ItemInputEntries.Add([PSCustomObject]@{
                    Index        = $Index
                    TextBox      = $ItemTextBox
                    OriginalItem = $CurrentItem
                })
        }
    }

    $DialogScrollViewer.Content = $ItemsStackPanel
    [void]$RootGrid.Children.Add($DialogScrollViewer)

    $FooterDockPanel = New-BaseDockPanel @{
        LastChildFill = $false
        Margin        = 6
    }
    [System.Windows.Controls.Grid]::SetRow($FooterDockPanel, 2)

    $CloseButton = New-BaseButton @{
        Content             = $ConstructedViewerCloseButtonText
        ToolTip             = $ConstructedViewerCloseButtonToolTip
        Foreground          = $ControlForegroundLightColor
        Background          = $StatusBarDefaultBackgroundBrush
        Padding             = 6
        Margin              = 4
        HorizontalAlignment = 'Right'
    }
    [System.Windows.Controls.DockPanel]::SetDock($CloseButton, [System.Windows.Controls.Dock]::Right)
    $CloseButton.Add_Click({
            $DialogWindow.Close()
        })
    [void]$FooterDockPanel.Children.Add($CloseButton)

    $SaveButton = New-BaseButton @{
        Content             = $ConstructedViewerSaveCollectionButtonText
        ToolTip             = $ConstructedViewerSaveCollectionButtonToolTip
        Foreground          = [System.Windows.Media.BrushConverter]::new().ConvertFromString($ObjectViewerMethodButtonForegroundBrush)
        Background          = [System.Windows.Media.BrushConverter]::new().ConvertFromString($ObjectViewerMethodButtonBackgroundBrush)
        FontWeight          = 'Bold'
        Padding             = 6
        Margin              = 4
        HorizontalAlignment = 'Right'
    }
    [System.Windows.Controls.DockPanel]::SetDock($SaveButton, [System.Windows.Controls.Dock]::Right)

    if ($IsPropertyReadOnly) {
        $SaveButton.IsEnabled = $false
        $SaveButton.ToolTip = $CollectionViewerSaveButtonDisabledReadOnlyToolTip
    }
    elseif ($CollectionItems.Count -eq 0) {
        $SaveButton.IsEnabled = $false
        $SaveButton.ToolTip = $CollectionViewerSaveButtonDisabledEmptyToolTip
    }

    $SaveButton.Add_Click({
            if ($IsPropertyReadOnly) { return }
            try {
                $TargetElementType = if ($PropertyInformation -and $PropertyInformation.PropertyType.IsArray) {
                    $PropertyInformation.PropertyType.GetElementType()
                }
                elseif ($PropertyInformation -and $PropertyInformation.PropertyType.IsGenericType) {
                    $PropertyInformation.PropertyType.GetGenericArguments()[0]
                }
                else {
                    [object]
                }

                $UpdatedItemsList = [System.Collections.ArrayList]::new()
                for ($Index = 0; $Index -lt $ItemInputEntries.Count; $Index++) {
                    $Entry = $ItemInputEntries[$Index]
                    $RawText = $Entry.TextBox.Text
                    $ConvertedItem = Convert-ValueToParameterType -InputValue $RawText -TargetType $TargetElementType
                    [void]$UpdatedItemsList.Add($ConvertedItem)
                }

                if ($CollectionValue -is [System.Collections.IList] -and -not $CollectionValue.IsReadOnly) {
                    for ($Index = 0; $Index -lt [math]::Min($CollectionValue.Count, $UpdatedItemsList.Count); $Index++) {
                        $CollectionValue[$Index] = $UpdatedItemsList[$Index]
                    }
                }

                if ($TargetObject -and $PropertyInformation -and $PropertyInformation.CanWrite) {
                    $TargetPropertyType = $PropertyInformation.PropertyType
                    if ($TargetPropertyType.IsArray) {
                        $TypedArray = [System.Array]::CreateInstance($TargetElementType, $UpdatedItemsList.Count)
                        for ($Index = 0; $Index -lt $UpdatedItemsList.Count; $Index++) {
                            $TypedArray.SetValue($UpdatedItemsList[$Index], $Index)
                        }
                        $PropertyInformation.SetValue($TargetObject, $TypedArray, $null)
                    }
                    elseif ($TargetPropertyType.IsAssignableFrom($UpdatedItemsList.GetType())) {
                        $PropertyInformation.SetValue($TargetObject, $UpdatedItemsList, $null)
                    }
                }

                Update-StatusBarStatus -StatusText "Updated collection '$PropertyName'" -ErrorCount 0
                if ('System.Windows.MessageBox' -as [type]) {
                    [void][System.Windows.MessageBox]::Show("Collection '$PropertyName' saved successfully.", $PropertyName)
                }
            }
            catch {
                Add-ScriptExecutionError -Context 'Show-CollectionViewerDialog.Save' -ErrorRecord $_
                Update-StatusBarStatus -StatusText "Error saving collection '$PropertyName'" -ErrorCount 1
                if ('System.Windows.MessageBox' -as [type]) {
                    [void][System.Windows.MessageBox]::Show("Error saving collection: $($_.Exception.Message)", 'Error')
                }
            }
        })
    [void]$FooterDockPanel.Children.Add($SaveButton)

    [void]$RootGrid.Children.Add($FooterDockPanel)
    $DialogWindow.Content = $RootGrid
    [void]$DialogWindow.ShowDialog()

    Stop-FunctionMeasurement -FunctionName 'Show-CollectionViewerDialog'
} # END function Show-CollectionViewerDialog

function Format-ConstructedObjectReturnHistory {
    param([bool]$Truncate = $true)
    Start-FunctionMeasurement -FunctionName 'Format-ConstructedObjectReturnHistory'

    if (-not $script:ConstructedObjectReturnHistoryList -or $script:ConstructedObjectReturnHistoryList.Count -eq 0) {
        Stop-FunctionMeasurement -FunctionName 'Format-ConstructedObjectReturnHistory'
        return ''
    }

    $FormattedEntries = [System.Collections.Generic.List[string]]::new()
    foreach ($Entry in $script:ConstructedObjectReturnHistoryList) {
        if ($Truncate -and $Entry.Length -gt $ReturnDrawerSerializationTruncationThreshold) {
            $TruncatedEntry = $Entry.Substring(0, $ReturnDrawerSerializationTruncationThreshold) + "`n... [Truncated: $($Entry.Length) characters total - Click Expand Full Output to view all]"
            $FormattedEntries.Add($TruncatedEntry)
        }
        else {
            $FormattedEntries.Add($Entry)
        }
    }

    $CombinedHistoryText = $FormattedEntries -join "`n`n------------------------------------------------------------`n`n"
    Stop-FunctionMeasurement -FunctionName 'Format-ConstructedObjectReturnHistory'
    return $CombinedHistoryText
} # END function Format-ConstructedObjectReturnHistory

function Show-ConstructedObjectMethodReturn {
    param(
        [Parameter(Mandatory)][string]$MethodName,
        $ResultValue
    )
    Start-FunctionMeasurement -FunctionName 'Show-ConstructedObjectMethodReturn'
    if (-not $script:ConstructedObjectReturnDrawer) {
        Stop-FunctionMeasurement -FunctionName 'Show-ConstructedObjectMethodReturn'
        return
    }

    $DisplayText = if ($null -eq $ResultValue) {
        $ConstructedViewerVoidReturnText
    }
    elseif ($ResultValue -is [string]) {
        $ResultValue
    }
    else {
        ConvertTo-SafeJsonRepresentation -InputTargetObject $ResultValue -SerializationDepth $MaximumJsonSerializationDepth
    }

    $CurrentTimestamp = [DateTime]::Now.ToString('yyyy-MM-dd HH:mm:ss.fff')
    $NewHistoryEntry = "[$CurrentTimestamp] Invocation: $($MethodName):`n$($DisplayText)"
    if ($null -eq $script:ConstructedObjectReturnHistoryList) {
        $script:ConstructedObjectReturnHistoryList = [System.Collections.Generic.List[string]]::new()
    }
    $script:ConstructedObjectReturnHistoryList.Add($NewHistoryEntry)

    $AnyEntryExceedsThreshold = $false
    foreach ($Entry in $script:ConstructedObjectReturnHistoryList) {
        if ($Entry.Length -gt $ReturnDrawerSerializationTruncationThreshold) {
            $AnyEntryExceedsThreshold = $true
            break
        }
    }

    if ($AnyEntryExceedsThreshold) {
        $script:ConstructedObjectIsReturnDrawerTruncated = $true
        $script:ConstructedObjectReturnDrawer.Text = Format-ConstructedObjectReturnHistory -Truncate $true
        if ($script:ConstructedObjectToggleTruncationButton) {
            $script:ConstructedObjectToggleTruncationButton.Visibility = 'Visible'
            $script:ConstructedObjectToggleTruncationButton.Content = $ReturnDrawerExpandButtonText
        }
    }
    else {
        $script:ConstructedObjectIsReturnDrawerTruncated = $false
        $script:ConstructedObjectReturnDrawer.Text = Format-ConstructedObjectReturnHistory -Truncate $false
        if ($script:ConstructedObjectToggleTruncationButton) {
            $script:ConstructedObjectToggleTruncationButton.Visibility = 'Collapsed'
        }
    }

    $script:ConstructedObjectReturnDrawer.ScrollToEnd()

    $ParentExpander = Find-ObjectWhere -Object ([ref]$script:ConstructedObjectReturnDrawer) -FindWhere {
        $_ -is [System.Windows.Controls.Expander]
    } -DigProperties 'Parent' -FindMax 1
    if ($ParentExpander -is [array]) { $ParentExpander = $ParentExpander[0] }
    if ($ParentExpander) {
        $ParentExpander.IsExpanded = $true
    }

    Stop-FunctionMeasurement -FunctionName 'Show-ConstructedObjectMethodReturn'
} # END function Show-ConstructedObjectMethodReturn

function Invoke-ConstructedObjectMethod {
    param(
        [Parameter(Mandatory)][System.Reflection.MethodInfo]$MethodInfo,
        [hashtable]$ParameterInputs = @{}
    )
    Start-FunctionMeasurement -FunctionName 'Invoke-ConstructedObjectMethod'
    if (-not $script:ConstructedObject) {
        Stop-FunctionMeasurement -FunctionName 'Invoke-ConstructedObjectMethod'
        return
    }

    $ExecutionStopwatch = [System.Diagnostics.Stopwatch]::StartNew()
    $ArgumentList = [System.Collections.Generic.List[object]]::new()
    $HasValidationError = $false

    foreach ($Key in $ParameterInputs.Keys) {
        $InputEntry = $ParameterInputs[$Key]
        $RawText = $InputEntry.TextBox.Text

        $InputEntry.TextBox.BorderBrush = [System.Windows.Media.BrushConverter]::new().ConvertFromString($ObjectViewerPropertyRowBorderBrush)
        $InputEntry.TextBox.BorderThickness = [System.Windows.Thickness]::new(1.0)
        $InputEntry.TextBox.ToolTip = $null

        try {
            $ConvertedArgument = Convert-ValueToParameterType -InputValue $RawText -TargetType $InputEntry.ParameterType -ThrowOnConversionFailure
            $ArgumentList.Add($ConvertedArgument)
        }
        catch {
            $HasValidationError = $true
            $InputEntry.TextBox.BorderBrush = [System.Windows.Media.BrushConverter]::new().ConvertFromString($ValidationBorderErrorBrush)
            $InputEntry.TextBox.BorderThickness = [System.Windows.Thickness]::new($ValidationBorderErrorThickness)
            $InputEntry.TextBox.ToolTip = "Parameter '$Key' conversion failed: $($_.Exception.Message)"
        }
    }

    if ($HasValidationError) {
        $ExecutionStopwatch.Stop()
        Update-StatusBarStatus -StatusText "Parameter validation failed for $($MethodInfo.Name)" -ErrorCount 1
        Show-ConstructedObjectMethodReturn -MethodName $MethodInfo.Name -ResultValue "Validation Error: One or more parameters contain invalid values or malformed JavaScript Object Notation syntax."
        Stop-FunctionMeasurement -FunctionName 'Invoke-ConstructedObjectMethod'
        return
    }

    try {
        $InvocationResult = $MethodInfo.Invoke($script:ConstructedObject, $ArgumentList.ToArray())
        if ($InvocationResult -is [System.Threading.Tasks.Task]) {
            $InvocationResult.GetAwaiter().GetResult()
            $TaskType = $InvocationResult.GetType()
            if ($TaskType.IsGenericType) {
                $ResultProperty = $TaskType.GetProperty('Result')
                if ($ResultProperty) {
                    $InvocationResult = $ResultProperty.GetValue($InvocationResult, $null)
                }
            }
            else {
                $InvocationResult = $null
            }
        }
        $ExecutionStopwatch.Stop()
        Update-StatusBarDuration -DurationMilliseconds $ExecutionStopwatch.Elapsed.TotalMilliseconds
        Update-StatusBarStatus -StatusText "Executed $($MethodInfo.Name)" -ErrorCount 0

        Show-ConstructedObjectMethodReturn -MethodName $MethodInfo.Name -ResultValue $InvocationResult
    }
    catch {
        $ExecutionStopwatch.Stop()
        Add-ScriptExecutionError -Context 'Invoke-ConstructedObjectMethod' -ErrorRecord $_
        Update-StatusBarStatus -StatusText "Error in $($MethodInfo.Name)" -ErrorCount 1
        Show-ConstructedObjectMethodReturn -MethodName $MethodInfo.Name -ResultValue "Error: $($_.Exception.Message)"
    }

    Stop-FunctionMeasurement -FunctionName 'Invoke-ConstructedObjectMethod'
} # END function Invoke-ConstructedObjectMethod

function Update-ConstructedObjectPropertiesView {
    Start-FunctionMeasurement -FunctionName 'Update-ConstructedObjectPropertiesView'
    if ($script:ConstructedObject) {
        New-ConstructedObjectViewer -TargetObject $script:ConstructedObject
        Update-StatusBarStatus -StatusText 'Properties refreshed' -ErrorCount 0
    }
    Stop-FunctionMeasurement -FunctionName 'Update-ConstructedObjectPropertiesView'
} # END function Update-ConstructedObjectPropertiesView

function New-ConstructedObjectViewer {
    param([Parameter(Mandatory)]$TargetObject)
    Start-FunctionMeasurement -FunctionName 'New-ConstructedObjectViewer'

    if (-not $script:ConstructedObjectViewerContainer) {
        Stop-FunctionMeasurement -FunctionName 'New-ConstructedObjectViewer'
        return
    }

    $ViewerStackPanel = Find-ObjectWhere -Object ([ref]$script:ConstructedObjectViewerContainer) -FindWhere {
        $_.Name -eq $ConstructedObjectViewerStackPanelName
    } -FindMax 1
    if ($ViewerStackPanel -is [array]) { $ViewerStackPanel = $ViewerStackPanel[0] }
    $ResolvedViewerStackPanel = Resolve-TargetElement $ViewerStackPanel
    if (-not $ResolvedViewerStackPanel) {
        Stop-FunctionMeasurement -FunctionName 'New-ConstructedObjectViewer'
        return
    }

    $ResolvedViewerStackPanel.Children.Clear()

    if ($null -eq $script:ConstructedObjectReturnHistoryList) {
        $script:ConstructedObjectReturnHistoryList = [System.Collections.Generic.List[string]]::new()
    }
    else {
        $script:ConstructedObjectReturnHistoryList.Clear()
    }
    $script:ConstructedObjectIsReturnDrawerTruncated = $false

    $TargetObjectType = $TargetObject.GetType()

    # Section 1: Header Bar with ObjectMenu
    $HeaderBarDockPanel = New-BaseDockPanel @{
        Name          = 'Constructed_Object_Viewer_Header_Dock'
        Background    = $StatusBarDefaultBackgroundBrush
        LastChildFill = $true
        Margin        = 2
    }

    $ObjectMenuBar = New-BaseMenu @{
        Name                = 'Constructed_Object_Menu_Bar'
        Background          = 'Transparent'
        Foreground          = $StatusBarTextForegroundBrush
        HorizontalAlignment = 'Right'
    }
    [System.Windows.Controls.DockPanel]::SetDock($ObjectMenuBar, [System.Windows.Controls.Dock]::Right)

    $ObjectMenuItemRoot = New-BaseMenuItem @{
        Header  = $ObjectMenuHeader
        ToolTip = $ConstructedViewerObjectMenuToolTip
    }

    # Refresh
    $RefreshMenuItem = New-BaseMenuItem @{
        Header  = $ObjectMenuHeaderRefresh
        ToolTip = $ConstructedViewerRefreshToolTip
    }
    $RefreshMenuItem.Add_Click({
            Update-ConstructedObjectPropertiesView
        })
    [void]$ObjectMenuItemRoot.Items.Add($RefreshMenuItem)

    # Copy
    $CopyMenuItem = New-BaseMenuItem @{
        Header  = $ObjectMenuHeaderCopy
        ToolTip = $ConstructedViewerCopyToolTip
    }
    $CopyMenuItem.Add_Click({
            if ($script:ConstructedObject) {
                $SerializedJson = ConvertTo-SafeJsonRepresentation -InputTargetObject $script:ConstructedObject -SerializationDepth $MaximumJsonSerializationDepth
                [System.Windows.Clipboard]::SetText($SerializedJson)
            }
        })
    [void]$ObjectMenuItemRoot.Items.Add($CopyMenuItem)

    # Export
    $ExportMenuItem = New-BaseMenuItem @{
        Header  = $ObjectMenuHeaderExport
        ToolTip = $ConstructedViewerExportToolTip
    }
    $ExportMenuItem.Add_Click({
            if ($script:ConstructedObject) {
                $SaveDialog = [Microsoft.Win32.SaveFileDialog]::new()
                $SaveDialog.Filter = 'JavaScript Object Notation files (*.json)|*.json|PowerShell CliXml files (*.xml)|*.xml|All files (*.*)|*.*'
                $SaveDialog.FilterIndex = 1
                $SaveDialog.DefaultExt = 'json'
                $SaveDialog.FileName = "$($TargetObjectType.Name).json"
                if ($SaveDialog.ShowDialog() -eq $true) {
                    if ($SaveDialog.FileName.EndsWith('.xml', [System.StringComparison]::OrdinalIgnoreCase)) {
                        [System.Management.Automation.PSSerializer]::Serialize($script:ConstructedObject, $MaximumJsonSerializationDepth) | Set-Content -LiteralPath $SaveDialog.FileName -Encoding UTF8
                    }
                    else {
                        $SerializedJson = ConvertTo-SafeJsonRepresentation -InputTargetObject $script:ConstructedObject -SerializationDepth $MaximumJsonSerializationDepth
                        Set-Content -LiteralPath $SaveDialog.FileName -Value $SerializedJson -Encoding UTF8
                    }
                    Update-StatusBarStatus -StatusText "Exported $($TargetObjectType.Name) to file" -ErrorCount 0
                }
            }
        })
    [void]$ObjectMenuItemRoot.Items.Add($ExportMenuItem)

    [void]$ObjectMenuBar.Items.Add($ObjectMenuItemRoot)
    [void]$HeaderBarDockPanel.Children.Add($ObjectMenuBar)

    # Header Title
    $ViewerTitleTextBlock = New-BaseTextBlock @{
        Name              = 'Constructed_Object_Viewer_Title'
        Text              = "$($ConstructedViewerHeaderPrefix)$($TargetObjectType.Name)"
        Foreground        = $StatusBarTextForegroundBrush
        FontWeight        = 'Bold'
        FontSize          = 13
        VerticalAlignment = 'Center'
        Margin            = 4
    }
    [void]$HeaderBarDockPanel.Children.Add($ViewerTitleTextBlock)

    [void]$ResolvedViewerStackPanel.Children.Add($HeaderBarDockPanel)

    # Section 2: Collapsible Properties Section
    $PropertiesList = @($TargetObjectType.GetProperties([System.Reflection.BindingFlags]'Public,Instance') | Sort-Object Name)
    $PropertiesExpander = New-BaseExpander @{
        Name       = 'Constructed_Object_Properties_Expander'
        Header     = "$($ConstructedViewerPropertiesHeader) ($($PropertiesList.Count))"
        ToolTip    = $ConstructedViewerPropertiesExpanderToolTip
        IsExpanded = $true
        Foreground = $StatusBarTextForegroundBrush
        FontWeight = 'Bold'
        Margin     = 2
    }

    $PropertiesStackPanel = New-BaseStackPanel @{
        Name        = 'Constructed_Object_Properties_Stack_Panel'
        Orientation = 'Vertical'
        Margin      = 2
    }
    $script:ConstructedObjectPropertiesContainer = $PropertiesStackPanel

    foreach ($PropertyInfo in $PropertiesList) {
        $PropertyRowBorder = New-BaseBorder @{
            BorderBrush     = $ObjectViewerPropertyRowBorderBrush
            BorderThickness = 1
            CornerRadius    = 2
            Margin          = 1
            Padding         = 2
        }

        $PropertyRowDock = New-BaseDockPanel @{
            LastChildFill = $true
        }

        $PropertyAccessDescription = if ($PropertyInfo.CanWrite) { 'Read/Write' } else { 'Read-Only' }
        $PropertyLabelToolTip = "Property: $($PropertyInfo.Name)`nType: $($PropertyInfo.PropertyType.FullName)`nAccess: $PropertyAccessDescription"

        $PropertyLabelStack = New-BaseStackPanel @{
            Orientation       = 'Horizontal'
            VerticalAlignment = 'Center'
            Width             = $ConstructedViewerPropertyLabelWidth
            ToolTip           = $PropertyLabelToolTip
        }
        [System.Windows.Controls.DockPanel]::SetDock($PropertyLabelStack, [System.Windows.Controls.Dock]::Left)

        $PropertyNameBlock = New-BaseTextBlock @{
            Text       = $PropertyInfo.Name
            ToolTip    = $PropertyLabelToolTip
            Foreground = $ControlForegroundLightColor
            FontWeight = 'Bold'
            FontSize   = 11
            Margin     = 2
        }
        [void]$PropertyLabelStack.Children.Add($PropertyNameBlock)

        $PropertyTypeBlock = New-BaseTextBlock @{
            Text       = "[$($PropertyInfo.PropertyType.Name)]"
            ToolTip    = $PropertyLabelToolTip
            Foreground = $ControlForegroundMutedColor
            FontSize   = 10
            Margin     = 2
        }
        [void]$PropertyLabelStack.Children.Add($PropertyTypeBlock)

        [void]$PropertyRowDock.Children.Add($PropertyLabelStack)

        $CurrentPropertyValue = $null
        try {
            if ($PropertyInfo.CanRead -and $PropertyInfo.GetIndexParameters().Count -eq 0) {
                $CurrentPropertyValue = $PropertyInfo.GetValue($TargetObject, $null)
            }
        }
        catch {
            $CurrentPropertyValue = '(Unable to read)'
        }

        $IsCollectionProperty = ($PropertyInfo.PropertyType.IsArray -or ([System.Collections.IEnumerable].IsAssignableFrom($PropertyInfo.PropertyType) -and $PropertyInfo.PropertyType -ne [string]))

        if ($IsCollectionProperty) {
            $CollectionCount = if ($null -eq $CurrentPropertyValue) {
                0
            }
            elseif ($CurrentPropertyValue -is [System.Collections.ICollection]) {
                $CurrentPropertyValue.Count
            }
            elseif ($CurrentPropertyValue -is [System.Collections.IEnumerable]) {
                @($CurrentPropertyValue).Count
            }
            else {
                0
            }

            $CollectionDisplayStack = New-BaseStackPanel @{
                Orientation       = 'Horizontal'
                VerticalAlignment = 'Center'
            }

            $CountBlock = New-BaseTextBlock @{
                Text              = "$($CollectionCountPrefix)$CollectionCount"
                Foreground        = $ControlForegroundLightColor
                FontSize          = 11
                Margin            = 2
                VerticalAlignment = 'Center'
            }
            [void]$CollectionDisplayStack.Children.Add($CountBlock)

            if (-not $PropertyInfo.CanWrite) {
                $PadlockTextBlock = New-BaseTextBlock @{
                    Text              = $ConstructedViewerReadOnlyPadlockBadge
                    Foreground        = $ControlForegroundMutedColor
                    FontSize          = 10
                    Margin            = 4
                    VerticalAlignment = 'Center'
                }
                [void]$CollectionDisplayStack.Children.Add($PadlockTextBlock)
            }

            $TargetCollectionValue = $CurrentPropertyValue
            $TargetPropertyName = $PropertyInfo.Name
            $TargetPropertyInformation = $PropertyInfo

            $InspectCollectionButton = New-BaseButton @{
                Content           = $ConstructedViewerInspectCollectionButtonText
                ToolTip           = $ConstructedViewerInspectCollectionButtonToolTip
                Foreground        = [System.Windows.Media.BrushConverter]::new().ConvertFromString($ObjectViewerMethodButtonForegroundBrush)
                Background        = [System.Windows.Media.BrushConverter]::new().ConvertFromString($ObjectViewerMethodButtonBackgroundBrush)
                FontSize          = 10
                FontWeight        = 'Bold'
                Height            = 20
                Padding           = 4
                Margin            = 4
                VerticalAlignment = 'Center'
                Tag               = @{
                    PropertyName        = $PropertyInfo.Name
                    CollectionValue     = $CurrentPropertyValue
                    PropertyInformation = $PropertyInfo
                }
            }

            $InspectCollectionButton.Add_Click(({
                        param($Sender, $RoutedEventArgs)
                        $ActivePropertyName = if ($Sender.Tag -is [hashtable] -and $Sender.Tag.ContainsKey('PropertyName')) { $Sender.Tag.PropertyName } else { $TargetPropertyName }
                        $ActiveCollectionValue = if ($Sender.Tag -is [hashtable] -and $Sender.Tag.ContainsKey('CollectionValue')) { $Sender.Tag.CollectionValue } else { $TargetCollectionValue }
                        $ActivePropertyInformation = if ($Sender.Tag -is [hashtable] -and $Sender.Tag.ContainsKey('PropertyInformation')) { $Sender.Tag.PropertyInformation } else { $TargetPropertyInformation }
                        Show-CollectionViewerDialog -PropertyName $ActivePropertyName -CollectionValue $ActiveCollectionValue -TargetObject $script:ConstructedObject -PropertyInformation $ActivePropertyInformation
                    }).GetNewClosure())
            [void]$CollectionDisplayStack.Children.Add($InspectCollectionButton)

            [void]$PropertyRowDock.Children.Add($CollectionDisplayStack)
        }
        elseif ($PropertyInfo.CanWrite) {
            $TargetProperty = $PropertyInfo
            $UnderlyingPropertyType = [System.Nullable]::GetUnderlyingType($PropertyInfo.PropertyType)
            $IsEnumerationType = $PropertyInfo.PropertyType.IsEnum -or ($null -ne $UnderlyingPropertyType -and $UnderlyingPropertyType.IsEnum)
            $EnumerationResolvedType = if ($PropertyInfo.PropertyType.IsEnum) { $PropertyInfo.PropertyType } else { $UnderlyingPropertyType }

            if ($IsEnumerationType) {
                $PropertyComboBox = New-BaseComboBox @{
                    ItemsSource       = $EnumerationResolvedType.GetEnumNames()
                    SelectedItem      = if ($null -ne $CurrentPropertyValue) { [string]$CurrentPropertyValue } else { $null }
                    ToolTip           = $ConstructedViewerEnumComboBoxToolTip
                    Foreground        = $ControlForegroundLightColor
                    Background        = $StatusBarDefaultBackgroundBrush
                    BorderBrush       = $ObjectViewerPropertyRowBorderBrush
                    BorderThickness   = 1
                    FontSize          = 11
                    Margin            = 2
                    VerticalAlignment = 'Center'
                    Tag               = @{
                        PropertyInformation = $PropertyInfo
                    }
                }

                $PropertyComboBox.Add_SelectionChanged(({
                            param($Sender, $RoutedEventArgs)
                            if ($script:ConstructedObject -and $null -ne $Sender.SelectedItem) {
                                try {
                                    $ActiveProperty = if ($Sender.Tag -is [hashtable] -and $Sender.Tag.ContainsKey('PropertyInformation')) { $Sender.Tag.PropertyInformation } else { $TargetProperty }
                                    if (-not $ActiveProperty) { return }
                                    $NewConvertedValue = [System.Enum]::Parse($EnumerationResolvedType, [string]$Sender.SelectedItem)
                                    $ActiveProperty.SetValue($script:ConstructedObject, $NewConvertedValue, $null)
                                    Update-StatusBarStatus -StatusText "Updated $($ActiveProperty.Name)" -ErrorCount 0
                                }
                                catch {
                                    Add-ScriptExecutionError -Context 'ConstructedObjectPropertyUpdate' -ErrorRecord $_
                                    Update-StatusBarStatus -StatusText "Error updating $($ActiveProperty.Name)" -ErrorCount 1
                                }
                            }
                        }).GetNewClosure())

                [void]$PropertyRowDock.Children.Add($PropertyComboBox)
            }
            else {
                $PropertyValueBox = New-BaseTextBox @{
                    Text              = if ($null -ne $CurrentPropertyValue) { [string]$CurrentPropertyValue } else { '' }
                    Foreground        = $ControlForegroundLightColor
                    Background        = $StatusBarDefaultBackgroundBrush
                    BorderBrush       = $ObjectViewerPropertyRowBorderBrush
                    BorderThickness   = 1
                    FontSize          = 11
                    Margin            = 2
                    VerticalAlignment = 'Center'
                    Tag               = @{
                        PropertyInformation = $PropertyInfo
                    }
                }

                $PropertyValueBox.Add_LostFocus(({
                            param($Sender, $RoutedEventArgs)
                            if ($script:ConstructedObject) {
                                try {
                                    $ActiveProperty = if ($Sender.Tag -is [hashtable] -and $Sender.Tag.ContainsKey('PropertyInformation')) { $Sender.Tag.PropertyInformation } else { $TargetProperty }
                                    if (-not $ActiveProperty) { return }
                                    $NewConvertedValue = Convert-ValueToParameterType -InputValue $Sender.Text -TargetType $ActiveProperty.PropertyType
                                    $ActiveProperty.SetValue($script:ConstructedObject, $NewConvertedValue, $null)
                                    Update-StatusBarStatus -StatusText "Updated $($ActiveProperty.Name)" -ErrorCount 0
                                }
                                catch {
                                    Add-ScriptExecutionError -Context 'ConstructedObjectPropertyUpdate' -ErrorRecord $_
                                    Update-StatusBarStatus -StatusText "Error updating $($ActiveProperty.Name)" -ErrorCount 1
                                }
                            }
                        }).GetNewClosure())

                [void]$PropertyRowDock.Children.Add($PropertyValueBox)
            }
        }
        else {
            $ReadOnlyDisplayStack = New-BaseStackPanel @{
                Orientation       = 'Horizontal'
                VerticalAlignment = 'Center'
            }

            $PropertyValueBlock = New-BaseTextBlock @{
                Text       = if ($null -ne $CurrentPropertyValue) { [string]$CurrentPropertyValue } else { '' }
                Foreground = $ControlForegroundMutedColor
                FontSize   = 11
                Margin     = 2
            }
            [void]$ReadOnlyDisplayStack.Children.Add($PropertyValueBlock)

            $ReadOnlyTag = New-BaseTextBlock @{
                Text       = $ConstructedViewerReadOnlyIndicator
                Foreground = $ControlForegroundMutedColor
                FontSize   = 9
                Margin     = 4
            }
            [void]$ReadOnlyDisplayStack.Children.Add($ReadOnlyTag)

            [void]$PropertyRowDock.Children.Add($ReadOnlyDisplayStack)
        }

        $PropertyRowBorder.Child = $PropertyRowDock
        [void]$PropertiesStackPanel.Children.Add($PropertyRowBorder)
    }

    $PropertiesExpander.Content = $PropertiesStackPanel
    [void]$ResolvedViewerStackPanel.Children.Add($PropertiesExpander)

    # Section 3: Collapsible Methods Action Drawer
    $MethodsList = @($TargetObjectType.GetMethods([System.Reflection.BindingFlags]'Public,Instance') | Where-Object {
            -not $_.IsSpecialName -and $_.DeclaringType -ne [object]
        } | Sort-Object Name)

    $MethodsExpander = New-BaseExpander @{
        Name       = 'Constructed_Object_Methods_Expander'
        Header     = "$($ConstructedViewerMethodsHeader) ($($MethodsList.Count))"
        ToolTip    = $ConstructedViewerMethodsExpanderToolTip
        IsExpanded = $false
        Foreground = $StatusBarTextForegroundBrush
        FontWeight = 'Bold'
        Margin     = 2
    }

    $MethodsStackPanel = New-BaseStackPanel @{
        Name        = 'Constructed_Object_Methods_Stack_Panel'
        Orientation = 'Vertical'
        Margin      = 2
    }
    $script:ConstructedObjectMethodsContainer = $MethodsStackPanel

    foreach ($MethodInfo in $MethodsList) {
        $MethodParameters = $MethodInfo.GetParameters()
        $ParameterSignatureList = @($MethodParameters | ForEach-Object { "$($_.ParameterType.Name) $($_.Name)" }) -join ', '
        $FullSignatureText = "$($MethodInfo.ReturnType.Name) $($MethodInfo.Name)($ParameterSignatureList)"

        $MethodRowBorder = New-BaseBorder @{
            BorderBrush     = $ObjectViewerMethodRowBorderBrush
            BorderThickness = 1
            CornerRadius    = 2
            Margin          = 1
            Padding         = 3
        }

        $MethodRowStack = New-BaseStackPanel @{
            Orientation = 'Vertical'
        }

        $MethodHeaderDock = New-BaseDockPanel @{
            LastChildFill = $true
        }

        $InvokeButton = New-BaseButton @{
            Content           = $ConstructedViewerInvokeButtonText
            ToolTip           = $ConstructedViewerInvokeButtonToolTip
            Background        = [System.Windows.Media.BrushConverter]::new().ConvertFromString($ObjectViewerMethodButtonBackgroundBrush)
            Foreground        = [System.Windows.Media.BrushConverter]::new().ConvertFromString($ObjectViewerMethodButtonForegroundBrush)
            FontWeight        = 'Bold'
            FontSize          = 10
            Height            = 20
            Padding           = 4
            Margin            = 2
            VerticalAlignment = 'Center'
        }
        [System.Windows.Controls.DockPanel]::SetDock($InvokeButton, [System.Windows.Controls.Dock]::Right)
        [void]$MethodHeaderDock.Children.Add($InvokeButton)

        $MethodSignatureBlock = New-BaseTextBlock @{
            Text              = $FullSignatureText
            Foreground        = $ControlForegroundLightColor
            FontWeight        = 'Bold'
            FontSize          = 11
            VerticalAlignment = 'Center'
            Margin            = 2
        }
        [void]$MethodHeaderDock.Children.Add($MethodSignatureBlock)

        [void]$MethodRowStack.Children.Add($MethodHeaderDock)

        $ParameterInputControls = [ordered]@{}
        if ($MethodParameters.Count -gt 0) {
            $ParametersInputStack = New-BaseStackPanel @{
                Orientation = 'Vertical'
                Margin      = 2
            }
            foreach ($MethodParameter in $MethodParameters) {
                $ParameterInputDock = New-BaseDockPanel @{
                    Margin        = 1
                    LastChildFill = $true
                }

                $ParameterToolTip = "Parameter: $($MethodParameter.Name)`nType: $($MethodParameter.ParameterType.FullName)"
                $ParameterNameLabel = New-BaseTextBlock @{
                    Text              = "$($MethodParameter.Name) ($($MethodParameter.ParameterType.Name)):"
                    ToolTip           = $ParameterToolTip
                    Foreground        = $ControlForegroundMutedColor
                    FontSize          = 10
                    Width             = $ConstructedViewerMethodParameterLabelWidth
                    VerticalAlignment = 'Center'
                }
                [System.Windows.Controls.DockPanel]::SetDock($ParameterNameLabel, [System.Windows.Controls.Dock]::Left)
                [void]$ParameterInputDock.Children.Add($ParameterNameLabel)

                $ParameterInputBox = New-BaseTextBox @{
                    Text            = ''
                    Foreground      = $ControlForegroundLightColor
                    Background      = $StatusBarDefaultBackgroundBrush
                    BorderBrush     = $ObjectViewerPropertyRowBorderBrush
                    BorderThickness = 1
                    FontSize        = 10
                    Margin          = 1
                }
                $ParameterInputControls[$MethodParameter.Name] = [PSCustomObject]@{
                    TextBox       = $ParameterInputBox
                    ParameterType = $MethodParameter.ParameterType
                }
                [void]$ParameterInputDock.Children.Add($ParameterInputBox)

                [void]$ParametersInputStack.Children.Add($ParameterInputDock)
            }
            [void]$MethodRowStack.Children.Add($ParametersInputStack)
        }

        $TargetMethod = $MethodInfo
        $CapturedInputs = $ParameterInputControls
        $InvokeButton.Tag = @{
            MethodInfo      = $MethodInfo
            ParameterInputs = $ParameterInputControls
        }
        $InvokeButton.Add_Click(({
                    param($Sender, $RoutedEventArgs)
                    $ActiveMethod = if ($Sender.Tag -is [hashtable] -and $Sender.Tag.ContainsKey('MethodInfo')) { $Sender.Tag.MethodInfo } else { $TargetMethod }
                    $ActiveInputs = if ($Sender.Tag -is [hashtable] -and $Sender.Tag.ContainsKey('ParameterInputs')) { $Sender.Tag.ParameterInputs } else { $CapturedInputs }
                    Invoke-ConstructedObjectMethod -MethodInfo $ActiveMethod -ParameterInputs $ActiveInputs
                }).GetNewClosure())

        $MethodRowBorder.Child = $MethodRowStack
        [void]$MethodsStackPanel.Children.Add($MethodRowBorder)
    }

    $MethodsExpander.Content = $MethodsStackPanel
    [void]$ResolvedViewerStackPanel.Children.Add($MethodsExpander)

    # Section 4: Return Drawer Container (at bottom of pane)
    $ReturnExpander = New-BaseExpander @{
        Name       = 'Constructed_Object_Return_Drawer_Expander'
        ToolTip    = $ConstructedViewerReturnDrawerExpanderToolTip
        IsExpanded = $false
        Foreground = $StatusBarTextForegroundBrush
        FontWeight = 'Bold'
        Margin     = 2
    }

    $ReturnHeaderDockPanel = New-BaseDockPanel @{
        LastChildFill = $true
    }

    $ClearReturnDrawerButton = New-BaseButton @{
        Content             = $ConstructedViewerClearReturnDrawerButtonText
        ToolTip             = $ConstructedViewerClearReturnDrawerButtonToolTip
        Foreground          = $ControlForegroundLightColor
        Background          = $StatusBarDefaultBackgroundBrush
        BorderBrush         = $ObjectViewerPropertyRowBorderBrush
        BorderThickness     = 1
        FontSize            = 10
        Padding             = 3
        Margin              = 2
        HorizontalAlignment = 'Right'
    }
    [System.Windows.Controls.DockPanel]::SetDock($ClearReturnDrawerButton, [System.Windows.Controls.Dock]::Right)
    $ClearReturnDrawerButton.Add_Click({
            param($Sender, $RoutedEventArgs)
            $RoutedEventArgs.Handled = $true
            if ($script:ConstructedObjectReturnDrawer) {
                $script:ConstructedObjectReturnDrawer.Text = ''
            }
            if ($script:ConstructedObjectReturnHistoryList) {
                $script:ConstructedObjectReturnHistoryList.Clear()
            }
            $script:ConstructedObjectIsReturnDrawerTruncated = $false
            if ($script:ConstructedObjectToggleTruncationButton) {
                $script:ConstructedObjectToggleTruncationButton.Visibility = 'Collapsed'
            }
        })
    [void]$ReturnHeaderDockPanel.Children.Add($ClearReturnDrawerButton)

    $ToggleTruncationButton = New-BaseButton @{
        Name                = 'Constructed_Object_Return_Drawer_Toggle_Truncation_Button'
        Content             = $ReturnDrawerExpandButtonText
        ToolTip             = $ConstructedViewerToggleTruncationButtonToolTip
        Foreground          = $ControlForegroundLightColor
        Background          = $StatusBarDefaultBackgroundBrush
        BorderBrush         = $ObjectViewerPropertyRowBorderBrush
        BorderThickness     = 1
        FontSize            = 10
        Padding             = 3
        Margin              = 2
        HorizontalAlignment = 'Right'
        Visibility          = 'Collapsed'
    }
    [System.Windows.Controls.DockPanel]::SetDock($ToggleTruncationButton, [System.Windows.Controls.Dock]::Right)
    $ToggleTruncationButton.Add_Click({
            param($Sender, $RoutedEventArgs)
            $RoutedEventArgs.Handled = $true
            if ($script:ConstructedObjectReturnDrawer) {
                if ($script:ConstructedObjectIsReturnDrawerTruncated) {
                    $script:ConstructedObjectReturnDrawer.Text = Format-ConstructedObjectReturnHistory -Truncate $false
                    $script:ConstructedObjectIsReturnDrawerTruncated = $false
                    $Sender.Content = $ReturnDrawerCollapseButtonText
                }
                else {
                    $script:ConstructedObjectReturnDrawer.Text = Format-ConstructedObjectReturnHistory -Truncate $true
                    $script:ConstructedObjectIsReturnDrawerTruncated = $true
                    $Sender.Content = $ReturnDrawerExpandButtonText
                }
            }
        })
    $script:ConstructedObjectToggleTruncationButton = $ToggleTruncationButton
    [void]$ReturnHeaderDockPanel.Children.Add($ToggleTruncationButton)

    $ReturnHeaderTitleTextBlock = New-BaseTextBlock @{
        Text              = $ConstructedViewerReturnDrawerHeader
        Foreground        = $StatusBarTextForegroundBrush
        FontWeight        = 'Bold'
        VerticalAlignment = 'Center'
    }
    [void]$ReturnHeaderDockPanel.Children.Add($ReturnHeaderTitleTextBlock)

    $ReturnExpander.Header = $ReturnHeaderDockPanel

    $script:ConstructedObjectReturnDrawer = New-BaseTextBox @{
        Name                        = 'Constructed_Object_Return_Drawer_Text'
        Text                        = ''
        IsReadOnly                  = $true
        TextWrapping                = 'Wrap'
        AcceptsReturn               = $true
        MaxHeight                   = 200
        VerticalScrollBarVisibility = 'Auto'
        Background                  = [System.Windows.Media.BrushConverter]::new().ConvertFromString($ObjectViewerReturnDrawerBackgroundBrush)
        Foreground                  = $ControlForegroundLightColor
        FontSize                    = 11
        Padding                     = 4
    }
    $ReturnExpander.Content = $script:ConstructedObjectReturnDrawer
    [void]$ResolvedViewerStackPanel.Children.Add($ReturnExpander)

    Stop-FunctionMeasurement -FunctionName 'New-ConstructedObjectViewer'
} # END function New-ConstructedObjectViewer

function Set-ConstructedObjectViewerPaneVisibility {
    param([Parameter(Mandatory)][bool]$IsVisible)
    Start-FunctionMeasurement -FunctionName 'Set-ConstructedObjectViewerPaneVisibility'
    if (-not $script:WorkbenchGrid -or -not $script:ConstructedObjectViewerContainer) {
        Stop-FunctionMeasurement -FunctionName 'Set-ConstructedObjectViewerPaneVisibility'
        return
    }

    if ($IsVisible) {
        $script:ConstructedObjectViewerContainer.Visibility = [System.Windows.Visibility]::Visible
        if ($script:ConstructedObjectViewerSplitter) {
            $script:ConstructedObjectViewerSplitter.Visibility = [System.Windows.Visibility]::Visible
        }
        if ($script:WorkbenchGrid.ColumnDefinitions.Count -ge 3) {
            $script:WorkbenchGrid.ColumnDefinitions[1].Width = [System.Windows.GridLength]::new(4, [System.Windows.GridUnitType]::Pixel)
            $script:WorkbenchGrid.ColumnDefinitions[2].Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
        }
        if ($BaseWindow) {
            $TargetExpandedWidth = [math]::Max($BaseWindow.Width * 2, 900)
            $AvailableWorkAreaWidth = [System.Windows.SystemParameters]::WorkArea.Width
            if ($TargetExpandedWidth -gt $AvailableWorkAreaWidth) {
                $TargetExpandedWidth = $AvailableWorkAreaWidth
            }
            if ($BaseWindow.Width -lt $TargetExpandedWidth) {
                $BaseWindow.Width = $TargetExpandedWidth
            }
        }
    }
    else {
        $script:ConstructedObjectViewerContainer.Visibility = [System.Windows.Visibility]::Collapsed
        if ($script:ConstructedObjectViewerSplitter) {
            $script:ConstructedObjectViewerSplitter.Visibility = [System.Windows.Visibility]::Collapsed
        }
        if ($script:WorkbenchGrid.ColumnDefinitions.Count -ge 3) {
            $script:WorkbenchGrid.ColumnDefinitions[1].Width = [System.Windows.GridLength]::new(0, [System.Windows.GridUnitType]::Pixel)
            $script:WorkbenchGrid.ColumnDefinitions[2].Width = [System.Windows.GridLength]::new(0, [System.Windows.GridUnitType]::Pixel)
        }
    }

    Stop-FunctionMeasurement -FunctionName 'Set-ConstructedObjectViewerPaneVisibility'
} # END function Set-ConstructedObjectViewerPaneVisibility

function Toggle-ConstructedObjectViewerPane {
    Start-FunctionMeasurement -FunctionName 'Toggle-ConstructedObjectViewerPane'
    if (-not $script:WorkbenchGrid -or -not $script:ConstructedObjectViewerContainer) {
        Stop-FunctionMeasurement -FunctionName 'Toggle-ConstructedObjectViewerPane'
        return
    }

    $IsCurrentlyVisible = $script:ConstructedObjectViewerContainer.Visibility -eq [System.Windows.Visibility]::Visible
    Set-ConstructedObjectViewerPaneVisibility -IsVisible (-not $IsCurrentlyVisible)

    Stop-FunctionMeasurement -FunctionName 'Toggle-ConstructedObjectViewerPane'
} # END function Toggle-ConstructedObjectViewerPane

function Get-RootFormWrapper {
    param([Parameter(Mandatory)]$Window)
    Start-FunctionMeasurement -FunctionName 'Get-RootFormWrapper'
    $ResolvedWindow = Resolve-TargetElement $Window
    if (-not $ResolvedWindow) {
        Stop-FunctionMeasurement -FunctionName 'Get-RootFormWrapper'
        return $null
    }

    $RootStackPanel = Find-ObjectWhere -Object ([ref]$ResolvedWindow) -FindWhere {
        $_.Name -eq $WindowScrollViewerStackPanelName
    } -FindMax 1
    if ($RootStackPanel -is [array]) { $RootStackPanel = $RootStackPanel[0] }
    $ResolvedStackPanel = Resolve-TargetElement $RootStackPanel

    $RootWrapper = if ($ResolvedStackPanel -and $ResolvedStackPanel.Children.Count -gt 0) {
        Resolve-TargetElement $ResolvedStackPanel.Children[0]
    }
    else {
        $null
    }

    Stop-FunctionMeasurement -FunctionName 'Get-RootFormWrapper'
    return $RootWrapper
} # END function Get-RootFormWrapper

#endregion #0 Functions


#region #9 WindowBase

$BaseWindow = New-BaseWindow -Parameters @{
    Margin     = 3
    Height     = $MainWindowDefaultHeight
    MinHeight  = $MainWindowMinimumHeight
    Width      = $MainWindowDefaultWidth
    MinWidth   = $MainWindowMinimumWidth
    Title      = $Title
    Name       = $WindowName
    FontFamily = $FontFamily
    Background = $MainWindowBackgroundColor
}

$RootDockPanel = New-BaseDockPanel @{
    Name          = 'Application_Root_Dock_Panel'
    LastChildFill = $true
}

# 1. Top: Main Menu Bar
$TopMainMenuBar = New-MainMenuBar
[System.Windows.Controls.DockPanel]::SetDock($TopMainMenuBar, [System.Windows.Controls.Dock]::Top)
[void]$RootDockPanel.Children.Add($TopMainMenuBar)

# 2. Bottom: Application Status Bar
$BottomStatusBar = New-ApplicationStatusBar
[System.Windows.Controls.DockPanel]::SetDock($BottomStatusBar, [System.Windows.Controls.Dock]::Bottom)
[void]$RootDockPanel.Children.Add($BottomStatusBar)

# 3. Fill: Workbench Grid
$WorkbenchGrid = New-BaseGrid @{
    Name = $WorkbenchGridName
}
$script:WorkbenchGrid = $WorkbenchGrid

$FormColumnDefinition = [System.Windows.Controls.ColumnDefinition]::new()
$FormColumnDefinition.Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)

$SplitterColumnDefinition = [System.Windows.Controls.ColumnDefinition]::new()
$SplitterColumnDefinition.Width = [System.Windows.GridLength]::new(0, [System.Windows.GridUnitType]::Pixel)

$ViewerColumnDefinition = [System.Windows.Controls.ColumnDefinition]::new()
$ViewerColumnDefinition.Width = [System.Windows.GridLength]::new(0, [System.Windows.GridUnitType]::Pixel)

$WorkbenchGrid.ColumnDefinitions.Add($FormColumnDefinition)
$WorkbenchGrid.ColumnDefinitions.Add($SplitterColumnDefinition)
$WorkbenchGrid.ColumnDefinitions.Add($ViewerColumnDefinition)

# Column 0: Left Pane - Form ScrollViewer
$FormScrollViewer = New-BaseScrollViewer @{
    Name                          = $WindowScrollViewerName
    VerticalScrollBarVisibility   = 'Auto'
    HorizontalScrollBarVisibility = 'Disabled'
    Content                       = $(
        New-BaseStackPanel @{
            Orientation = 'Vertical'
            Name        = $WindowScrollViewerStackPanelName
        }
    )
}
[System.Windows.Controls.Grid]::SetColumn($FormScrollViewer, 0)
[void]$WorkbenchGrid.Children.Add($FormScrollViewer)

# Column 1: GridSplitter (initially collapsed)
$script:ConstructedObjectViewerSplitter = New-BaseGridSplitter @{
    Name                = $ConstructedObjectViewerSplitterName
    Width               = 4
    HorizontalAlignment = [System.Windows.HorizontalAlignment]::Center
    VerticalAlignment   = [System.Windows.VerticalAlignment]::Stretch
    Background          = [System.Windows.Media.BrushConverter]::new().ConvertFromString($StatusBarSegmentBorderBrush)
    Visibility          = [System.Windows.Visibility]::Collapsed
}
[System.Windows.Controls.Grid]::SetColumn($script:ConstructedObjectViewerSplitter, 1)
[void]$WorkbenchGrid.Children.Add($script:ConstructedObjectViewerSplitter)

# Column 2: Right Pane - Constructed Object Viewer ScrollViewer (initially collapsed)
$script:ConstructedObjectViewerContainer = New-BaseScrollViewer @{
    Name                          = $ConstructedObjectViewerContainerName
    VerticalScrollBarVisibility   = 'Auto'
    HorizontalScrollBarVisibility = 'Auto'
    Visibility                    = [System.Windows.Visibility]::Collapsed
    Content                       = $(
        New-BaseStackPanel @{
            Orientation = 'Vertical'
            Name        = $ConstructedObjectViewerStackPanelName
        }
    )
}
[System.Windows.Controls.Grid]::SetColumn($script:ConstructedObjectViewerContainer, 2)
[void]$WorkbenchGrid.Children.Add($script:ConstructedObjectViewerContainer)

# Attach routed modification event handlers to WorkbenchGrid
$WorkbenchGrid.AddHandler(
    [System.Windows.Controls.TextBox]::TextChangedEvent,
    [System.Windows.Controls.TextChangedEventHandler] {
        param($Sender, $RoutedEventArgs)
        Add-FormItemModificationIndicator -OriginatingElement $RoutedEventArgs.OriginalSource
    }
)
$WorkbenchGrid.AddHandler(
    [System.Windows.Controls.Primitives.ToggleButton]::CheckedEvent,
    [System.Windows.RoutedEventHandler] {
        param($Sender, $RoutedEventArgs)
        Add-FormItemModificationIndicator -OriginatingElement $RoutedEventArgs.OriginalSource
    }
)
$WorkbenchGrid.AddHandler(
    [System.Windows.Controls.Primitives.ToggleButton]::UncheckedEvent,
    [System.Windows.RoutedEventHandler] {
        param($Sender, $RoutedEventArgs)
        Add-FormItemModificationIndicator -OriginatingElement $RoutedEventArgs.OriginalSource
    }
)
$WorkbenchGrid.AddHandler(
    [System.Windows.Controls.Primitives.Selector]::SelectionChangedEvent,
    [System.Windows.Controls.SelectionChangedEventHandler] {
        param($Sender, $RoutedEventArgs)
        Add-FormItemModificationIndicator -OriginatingElement $RoutedEventArgs.OriginalSource
    }
)

[void]$RootDockPanel.Children.Add($WorkbenchGrid)
$BaseWindow.Content = $RootDockPanel

Add-BaseStackPanelChild -StackPanel ([ref]$FormScrollViewer.Content) -Child ([ref](
        New-TypeContent -Type $TypeToShow -Title $Title
    )
)

Update-StatusBarTarget -TargetTypeName $Title

$BaseWindow.Add_KeyDown({
        param($Sender, $EventArgs)

        # Silently ignore key combinations reserved by the operating system
        if ($EventArgs.Key -in @('System', 'LWin', 'RWin')) {
            return
        }
        if ($EventArgs.Key -eq 'Tab' -and [System.Windows.Input.Keyboard]::Modifiers -match 'Alt') {
            return
        }
        if ($EventArgs.Key -eq 'F4' -and [System.Windows.Input.Keyboard]::Modifiers -match 'Alt') {
            return
        }

        # Constructed Object Shortcuts
        if ($script:ConstructedObject) {
            # Control+Shift+R: Refresh Properties
            if ($EventArgs.Key -eq 'R' -and [System.Windows.Input.Keyboard]::Modifiers -match 'Control' -and [System.Windows.Input.Keyboard]::Modifiers -match 'Shift') {
                Update-ConstructedObjectPropertiesView
                $EventArgs.Handled = $true
                return
            }

            # Control+Shift+C: Copy Constructed Object
            if ($EventArgs.Key -eq 'C' -and [System.Windows.Input.Keyboard]::Modifiers -match 'Control' -and [System.Windows.Input.Keyboard]::Modifiers -match 'Shift') {
                $SerializedJson = ConvertTo-SafeJsonRepresentation -InputTargetObject $script:ConstructedObject -SerializationDepth $MaximumJsonSerializationDepth
                [System.Windows.Clipboard]::SetText($SerializedJson)
                Update-StatusBarStatus -StatusText 'Copied object to clipboard' -ErrorCount 0
                $EventArgs.Handled = $true
                return
            }

            # Control+E: Export Constructed Object
            if ($EventArgs.Key -eq 'E' -and [System.Windows.Input.Keyboard]::Modifiers -match 'Control' -and [System.Windows.Input.Keyboard]::Modifiers -notmatch 'Shift') {
                $TargetObjectType = $script:ConstructedObject.GetType()
                $SaveDialog = [Microsoft.Win32.SaveFileDialog]::new()
                $SaveDialog.Filter = 'JavaScript Object Notation files (*.json)|*.json|PowerShell CliXml files (*.xml)|*.xml|All files (*.*)|*.*'
                $SaveDialog.FilterIndex = 1
                $SaveDialog.DefaultExt = 'json'
                $SaveDialog.FileName = "$($TargetObjectType.Name).json"
                if ($SaveDialog.ShowDialog() -eq $true) {
                    if ($SaveDialog.FileName.EndsWith('.xml', [System.StringComparison]::OrdinalIgnoreCase)) {
                        [System.Management.Automation.PSSerializer]::Serialize($script:ConstructedObject, $MaximumJsonSerializationDepth) | Set-Content -LiteralPath $SaveDialog.FileName -Encoding UTF8
                    }
                    else {
                        $SerializedJson = ConvertTo-SafeJsonRepresentation -InputTargetObject $script:ConstructedObject -SerializationDepth $MaximumJsonSerializationDepth
                        Set-Content -LiteralPath $SaveDialog.FileName -Value $SerializedJson -Encoding UTF8
                    }
                    Update-StatusBarStatus -StatusText "Exported $($TargetObjectType.Name) to file" -ErrorCount 0
                }
                $EventArgs.Handled = $true
                return
            }
        }

        if ($EventArgs.Key -eq 'F5') {
            $ConstructButton = Find-ObjectWhere -Object ([ref]$BaseWindow) -FindWhere { $_.Name -like "*$ConstructButtonNameSuffix" -and $_.IsEnabled } -FindMax 1
            if ($ConstructButton -is [array]) { $ConstructButton = $ConstructButton[0] }
            if ($ConstructButton -and $ConstructButton.IsEnabled) {
                $ConstructButton.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.MenuItem]::ClickEvent)))
                $EventArgs.Handled = $true
            }
        }
        if ($EventArgs.Key -eq 'F' -and [System.Windows.Input.Keyboard]::Modifiers -match 'Control') {
            $Focused = [System.Windows.Input.FocusManager]::GetFocusedElement($BaseWindow)
            $TargetButton = $null
            if ($Focused) {
                $ParentBorder = Find-ObjectWhere -Object ([ref]$Focused) -FindWhere { $_.Name -eq $ContentHeaderBorderName } -DigProperties 'Parent' -FindMax 1
                if ($ParentBorder) {
                    $CandidateButton = Find-ObjectWhere -Object ([ref]$ParentBorder) -FindWhere { $_.Name -like "*$SearchButtonNameSuffix" } -DepthMax 1 -DepthWhere { $_.Name -eq $ContentSlotElementName } -FindMax 1
                    if ($CandidateButton -is [array]) { $CandidateButton = $CandidateButton[0] }
                    if ($CandidateButton -and $CandidateButton.IsEnabled) {
                        $TargetButton = $CandidateButton
                    }
                }
            }
            if (-not $TargetButton) {
                $SearchButtons = Find-ObjectWhere -Object ([ref]$BaseWindow) -FindWhere { $_.Name -like "*$SearchButtonNameSuffix" -and $_.IsEnabled }
                if ($SearchButtons -and @($SearchButtons).Count -gt 0) {
                    $TargetButton = @($SearchButtons)[0]
                }
            }
            if ($TargetButton -and $TargetButton.IsEnabled) {
                $TargetButton.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.MenuItem]::ClickEvent)))
                $EventArgs.Handled = $true
            }
        }
        if ($EventArgs.Key -eq 'P' -and [System.Windows.Input.Keyboard]::Modifiers -match 'Control' -and [System.Windows.Input.Keyboard]::Modifiers -match 'Shift') {
            Write-Host "`n============================================================" -ForegroundColor Cyan
            Write-Host "Function Measurement Summary" -ForegroundColor Cyan
            Write-Host "============================================================" -ForegroundColor Cyan
            $SummaryData = Get-FunctionMeasurementSummary
            $SummaryData | Format-Table -AutoSize | Out-String | Write-Host -ForegroundColor Yellow
            Write-Host "============================================================`n" -ForegroundColor Cyan
            if ($SummaryData) {
                $SummaryData | Out-GridView -Title 'Function Measurement Summary'
            }
            $EventArgs.Handled = $true
        }
    })

$BaseWindow.Add_Closing({
        param($Sender, $EventArgs)

        # 1. Check for any active QuickSets in the window
        $ActiveWrappers = Get-ActiveQuickSetWrappers -Window $BaseWindow
        if ($ActiveWrappers -and $ActiveWrappers.Count -gt 0) {
            $ModifiedWrappers = $ActiveWrappers | Where-Object { Test-IsWrapperQuickSetModified -Wrapper $_ }
            if ($ModifiedWrappers) {
                foreach ($Wrapper in @($ModifiedWrappers)) {
                    $ActiveName = $Wrapper.Tag['ActiveQuickSet']
                    $PromptResult = Show-QuickSetSavePromptDialog `
                        -Title 'QuickSet - Save Changes' `
                        -Message "Do you want to save changes to QuickSet '$ActiveName' before closing?"

                    if ($PromptResult -eq 'Save') {
                        $SaveSuccess = Save-QuickSetFile -Wrapper $Wrapper -QuickSetName $ActiveName
                        if (-not $SaveSuccess) {
                            $EventArgs.Cancel = $true
                            return
                        }
                    }
                    elseif ($PromptResult -eq 'Cancel') {
                        $EventArgs.Cancel = $true
                        return
                    }
                }
            }
            # Active QuickSets exist and are either unmodified or saved/discarded: allow closure
            return
        }

        # 2. Check if no active QuickSet, but root wrapper has entered values
        $RootWrapper = Get-RootFormWrapper -Window $BaseWindow

        if ($RootWrapper -and (Test-WrapperHasQuickSetValue -Wrapper $RootWrapper)) {
            $PromptResult = Show-QuickSetSavePromptDialog `
                -Title 'QuickSet - Save Values' `
                -Message 'You have unsaved values. Do you want to save them as a QuickSet before closing?'

            if ($PromptResult -eq 'Save') {
                $Type = Get-WrapperTargetType -Wrapper $RootWrapper
                $TypeDirectory = Get-QuickSetTypeDirectory -Type $Type
                $TypeNameDisplay = if ($Type -is [type]) { $Type.Name } else { $Type.ToString().Split('.')[-1] }
                $Target = Request-ValidatedQuickSetTarget `
                    -Title 'Save QuickSet As' `
                    -Prompt "Enter QuickSet name for $($TypeNameDisplay):" `
                    -DefaultValue '' `
                    -TypeDirectory $TypeDirectory

                if (-not $Target) {
                    $EventArgs.Cancel = $true
                    return
                }

                $SaveSuccess = Save-QuickSetFile -Wrapper $RootWrapper -QuickSetName $Target.Name
                if (-not $SaveSuccess) {
                    $EventArgs.Cancel = $true
                    return
                }
            }
            elseif ($PromptResult -eq 'Cancel') {
                $EventArgs.Cancel = $true
                return
            }
        }
    })

$BaseWindow.ShowDialog() | Out-Null

Show-ScriptExecutionErrors

#endregion #9 WindowBase
