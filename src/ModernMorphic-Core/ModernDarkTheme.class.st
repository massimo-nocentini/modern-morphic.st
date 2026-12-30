"
I am the Tokyo Night / GitHub Dark inspired `UITheme` of `ModernMorphic`, switchable in one call (`ModernMorphic installDark` or `ModernDarkTheme beCurrent`) or via Pharo Settings:

- Semantic Dark palette (`ModernDarkColorConfigurator`) and harmonized `#modernDarkStyleTable` Shout syntax highlighting;
- Quiet 8 px pill scrollbars without arrow boxes, thumb shadows, or 3D inset bevels;
- `ModernTabPanelBorderStyle` (1 px top hairline + 2 px `#7AA2F7` active-tab underline, flush `#1A1B26` content surface with zero 4 px slate frame);
- Anti-aliased rounded buttons, physical-pixel anti-aliased rounded window corners (8 px radius, 1 px `#3B4261` hairline border with zero outer drop-shadow halo), and multi-scale vector window controls (`1x`, `1.5x`, `2x`).
"
Class {
	#name : 'ModernDarkTheme',
	#superclass : 'PharoDarkTheme',
	#category : 'ModernMorphic-Core',
	#package : 'ModernMorphic-Core'
}

{ #category : 'accessing' }
ModernDarkTheme class >> beCurrent [

	ModernMorphic isActivatingTheme ifTrue: [ ^ super beCurrent ].
	^ ModernMorphic installDark
]

{ #category : 'accessing' }
ModernDarkTheme class >> colorConfiguratorClass [

	^ ModernDarkColorConfigurator
]

{ #category : 'testing' }
ModernDarkTheme class >> isAbstract [

	^ false
]

{ #category : 'accessing' }
ModernDarkTheme class >> modeSymbol [

	^ #dark
]

{ #category : 'accessing' }
ModernDarkTheme class >> themeName [

	^ 'Modern Dark'
]

{ #category : 'accessing' }
ModernDarkTheme >> activeTabIndicatorHeight [

	^ 2
]

{ #category : 'accessing' }
ModernDarkTheme >> activeTabIndicatorInset [

	^ 0
]

{ #category : 'accessing' }
ModernDarkTheme >> materialIconsColor [
	"nil instructs MaterialSymbolsThemeIcons to follow UITheme textColor (#C0CAF5)"

	^ nil
]

{ #category : 'accessing' }
ModernDarkTheme >> materialIconsMonochrome [

	^ false
]

{ #category : 'accessing' }
ModernDarkTheme >> modeSymbol [

	^ self class modeSymbol
]

{ #category : 'accessing' }
ModernDarkTheme >> pillTabCornerRadius [

	^ 6
]

{ #category : 'accessing' }
ModernDarkTheme >> pillTabFillColor [

	^ Color fromHexString: '2F3549'
]

{ #category : 'accessing' }
ModernDarkTheme >> preferredFontSetNames [

	^ #( #NotoSansFonts #GoogleSans #GoogleSansFonts )
]

{ #category : 'accessing' }
ModernDarkTheme >> preferredIconPackClassNames [

	^ #( #MaterialSymbolsThemeIcons )
]

{ #category : 'testing' }
ModernDarkTheme >> usesPillTabs [

	^ false
]

{ #category : 'border-styles-buttons' }
ModernDarkTheme >> buttonDisabledBorderStyleFor: aButton [

	^ ModernThemeChrome noBorder
]

{ #category : 'border-styles-buttons' }
ModernDarkTheme >> buttonMouseOverBorderStyleFor: aButton [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-buttons' }
ModernDarkTheme >> buttonMouseOverFillStyleFor: aButton [

	^ ModernThemeChrome buttonMouseOverFillStyleFor: aButton in: self
]

{ #category : 'border-styles-buttons' }
ModernDarkTheme >> buttonNormalBorderStyleFor: aButton [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-buttons' }
ModernDarkTheme >> buttonNormalFillStyleFor: aButton [

	^ ModernThemeChrome buttonNormalFillStyleFor: aButton in: self
]

{ #category : 'border-styles-buttons' }
ModernDarkTheme >> buttonPressedBorderStyleFor: aButton [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-buttons' }
ModernDarkTheme >> buttonPressedFillStyleFor: aButton [

	^ ModernThemeChrome buttonSelectedFillStyleFor: aButton in: self
]

{ #category : 'border-styles-buttons' }
ModernDarkTheme >> buttonSelectedBorderStyleFor: aButton [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-buttons' }
ModernDarkTheme >> buttonSelectedFillStyleFor: aButton [

	^ ModernThemeChrome buttonSelectedFillStyleFor: aButton in: self
]

{ #category : 'accessing' }
ModernDarkTheme >> calypsoFrozenItemColor [

	^ self colorConfigurator calypsoFrozenItemColor
]

{ #category : 'forms' }
ModernDarkTheme >> checkboxMarkerForm [

	^ ModernCairoStamps emptyMarkerForm
]

{ #category : 'forms' }
ModernDarkTheme >> checkboxSelectedFormSet [

	^ ModernCairoStamps choiceControlFormSetKind: #checkbox selected: true isDark: true
]

{ #category : 'forms' }
ModernDarkTheme >> checkboxUnselectedFormSet [

	^ ModernCairoStamps choiceControlFormSetKind: #checkbox selected: false isDark: true
]

{ #category : 'accessing' }
ModernDarkTheme >> colorConfigurator [

	^ colorPalette instVarNamed: #colorConfigurator
]

{ #category : 'accessing' }
ModernDarkTheme >> colorPalette [

	^ colorPalette
]

{ #category : 'defaults' }
ModernDarkTheme >> configureWindowBorderFor: aWindow [

	ModernThemeChrome configureWindowBorderFor: aWindow in: self
]

{ #category : 'defaults' }
ModernDarkTheme >> configureWindowDropShadowFor: aWindow [

	ModernThemeChrome configureWindowDropShadowFor: aWindow in: self
]

{ #category : 'fill-styles-buttons' }
ModernDarkTheme >> controlButtonMouseOverFillStyleFor: aButton [

	^ ModernThemeChrome controlButtonMouseOverFillStyleFor: aButton in: self
]

{ #category : 'fill-styles-buttons' }
ModernDarkTheme >> controlButtonNormalFillStyleFor: aButton [

	^ ModernThemeChrome controlButtonNormalFillStyleFor: aButton in: self
]

{ #category : 'fill-styles-buttons' }
ModernDarkTheme >> controlButtonPressedFillStyleFor: aButton [

	^ ModernThemeChrome controlButtonPressedFillStyleFor: aButton in: self
]

{ #category : 'label-styles' }
ModernDarkTheme >> dropListButtonLabelFor: aDropList [

	^ ModernThemeChrome dropListButtonLabelFor: aDropList in: self
]

{ #category : 'defaults' }
ModernDarkTheme >> defaultSettings [

	^ super defaultSettings
		  preferGradientFill: false;
		  preferRoundCorner: true;
		  flatMenu: true;
		  menuSelectionTextColor: (Color fromHexString: 'E6EDF3');
		  yourself
]

{ #category : 'DropShadow' }
ModernDarkTheme >> drawWindowDiffuseDropShadowFor: aSystemWindow on: aCanvas [

	ModernThemeChrome drawWindowDiffuseDropShadowFor: aSystemWindow on: aCanvas in: self
]

{ #category : 'DropShadow' }
ModernDarkTheme >> drawWindowInactiveDropShadowFor: aSystemWindow on: aCanvas [

	ModernThemeChrome drawWindowInactiveDropShadowFor: aSystemWindow on: aCanvas in: self
]

{ #category : 'border-styles' }
ModernDarkTheme >> dropListNormalBorderStyleFor: aDropList [

	^ ModernThemeChrome hairlineBorderFor: self
]

{ #category : 'border-styles' }
ModernDarkTheme >> dropListNormalListBorderStyleFor: aDropList [

	^ ModernThemeChrome hairlineBorderFor: self
]

{ #category : 'initialization' }
ModernDarkTheme >> initialize [

	super initialize.
	useScrollbarThumbShadow := false.
	settings
		preferGradientFill: false;
		preferRoundCorner: true;
		flatMenu: true
]

{ #category : 'testing' }
ModernDarkTheme >> isDarkTheme [

	^ true
]

{ #category : 'border-styles' }
ModernDarkTheme >> listNormalBorderStyleFor: aList [

	^ ModernThemeChrome hairlineBorderFor: self
]

{ #category : 'DropShadow' }
ModernDarkTheme >> modernShadowMarginFor: aWindow [

	^ ModernThemeChrome modernShadowMarginFor: aWindow in: self
]

{ #category : 'morph creation' }
ModernDarkTheme >> buttonLabelFor: aButton [

	ModernThemeChrome normalizeToolbarIconFor: aButton.
	^ super buttonLabelFor: aButton
]

{ #category : 'defaults' }
ModernDarkTheme >> buttonLabelInsetFor: aButton [

	aButton class name = #TaskbarItemMorph ifTrue: [
		^ ModernThemeChrome taskbarItemLabelInsetIn: self ].
	^ super buttonLabelInsetFor: aButton
]

{ #category : 'morph creation' }
ModernDarkTheme >> newFocusIndicatorMorphFor: aMorph [

	^ ModernThemeChrome newFocusIndicatorMorphFor: aMorph in: self
]

{ #category : 'morph creation' }
ModernDarkTheme >> newScrollBarDownButtonFor: aScrollbar [

	^ ModernThemeChrome newScrollBarDownButtonFor: aScrollbar in: self
]

{ #category : 'morph creation' }
ModernDarkTheme >> newScrollBarUpButtonFor: aScrollbar [

	^ ModernThemeChrome newScrollBarUpButtonFor: aScrollbar in: self
]

{ #category : 'morph creation' }
ModernDarkTheme >> newTaskbarButtonIn: aTaskbar for: aWindow [

	^ ModernThemeChrome
		  configureTaskbarButton: (super newTaskbarButtonIn: aTaskbar for: aWindow)
		  in: aTaskbar
		  for: self
]

{ #category : 'forms' }
ModernDarkTheme >> radioButtonFormSet [

	^ ModernCairoStamps choiceControlFormSetKind: #radio selected: false isDark: true
]

{ #category : 'forms' }
ModernDarkTheme >> radioButtonMarkerForm [

	^ ModernCairoStamps emptyMarkerForm
]

{ #category : 'forms' }
ModernDarkTheme >> radioButtonSelectedFormSet [

	^ ModernCairoStamps choiceControlFormSetKind: #radio selected: true isDark: true
]

{ #category : 'defaults' }
ModernDarkTheme >> scrollBarDownButtonBoundsFor: aScrollbar [

	^ aScrollbar innerBounds bottomRight extent: 0 @ 0
]

{ #category : 'defaults' }
ModernDarkTheme >> scrollBarUpButtonBoundsFor: aScrollbar [

	^ aScrollbar innerBounds topLeft extent: 0 @ 0
]

{ #category : 'border-styles-scrollbars' }
ModernDarkTheme >> scrollbarMouseOverBarThumbBorderStyleFor: aScrollbar [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-scrollbars' }
ModernDarkTheme >> scrollbarMouseOverBarThumbFillStyleFor: aScrollbar [

	^ ModernThemeChrome scrollbarMouseOverBarThumbFillStyleIn: self
]

{ #category : 'border-styles-scrollbars' }
ModernDarkTheme >> scrollbarMouseOverBorderStyleFor: aScrollbar [

	^ ModernThemeChrome noBorder
]

{ #category : 'border-styles-scrollbars' }
ModernDarkTheme >> scrollbarMouseOverThumbBorderStyleFor: aScrollbar [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-scrollbars' }
ModernDarkTheme >> scrollbarMouseOverThumbFillStyleFor: aScrollbar [

	^ ModernThemeChrome scrollbarMouseOverThumbFillStyleIn: self
]

{ #category : 'border-styles-scrollbars' }
ModernDarkTheme >> scrollbarNormalBorderStyleFor: aScrollbar [

	^ ModernThemeChrome noBorder
]

{ #category : 'border-styles-scrollbars' }
ModernDarkTheme >> scrollbarNormalThumbBorderStyleFor: aScrollbar [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-scrollbars' }
ModernDarkTheme >> scrollbarNormalThumbFillStyleFor: aScrollbar [

	^ ModernThemeChrome scrollbarNormalThumbFillStyleIn: self
]

{ #category : 'border-styles-scrollbars' }
ModernDarkTheme >> scrollbarPressedThumbBorderStyleFor: aScrollbar [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-scrollbars' }
ModernDarkTheme >> scrollbarPressedThumbFillStyleFor: aScrollbar [

	^ ModernThemeChrome scrollbarPressedThumbFillStyleIn: self
]

{ #category : 'defaults' }
ModernDarkTheme >> scrollbarThickness [

	^ ModernThemeChrome scrollbarThicknessIn: self
]

{ #category : 'accessing' }
ModernDarkTheme >> shStyleTableName [

	^ #modernDarkStyleTable
]

{ #category : 'border-styles' }
ModernDarkTheme >> tabLabelNormalBorderStyleFor: aTabLabel [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles' }
ModernDarkTheme >> tabLabelNormalFillStyleFor: aTabLabel [

	^ SolidFillStyle color: Color transparent
]

{ #category : 'border-styles' }
ModernDarkTheme >> tabLabelSelectedBorderStyleFor: aTabLabel [

	^ ModernThemeChrome tabLabelSelectedBorderStyleIn: self
]

{ #category : 'fill-styles' }
ModernDarkTheme >> tabLabelSelectedFillStyleFor: aTabLabel [

	^ SolidFillStyle color: self backgroundColor
]

{ #category : 'border-styles' }
ModernDarkTheme >> tabPanelBorderStyleFor: aTabGroup [

	^ ModernThemeChrome tabPanelBorderStyleFor: aTabGroup in: self
]

{ #category : 'fill-styles-taskbar' }
ModernDarkTheme >> taskbarFillStyleFor: aTaskbar [

	^ SolidFillStyle color: (self windowColor alpha: 0.96)
]

{ #category : 'border-styles-taskbar' }
ModernDarkTheme >> taskbarItemMouseOverBorderStyleFor: aButton [

	^ ModernThemeChrome taskbarItemMouseOverBorderStyleIn: self
]

{ #category : 'fill-styles-taskbar' }
ModernDarkTheme >> taskbarItemMouseOverFillStyleFor: aButton [

	^ ModernThemeChrome taskbarItemMouseOverFillStyleIn: self
]

{ #category : 'border-styles-taskbar' }
ModernDarkTheme >> taskbarItemNormalBorderStyleFor: aButton [

	^ ModernThemeChrome taskbarItemNormalBorderStyleIn: self
]

{ #category : 'border-styles-taskbar' }
ModernDarkTheme >> taskbarItemSelectedBorderStyleFor: aButton [

	^ ModernThemeChrome taskbarItemSelectedBorderStyleIn: self
]

{ #category : 'fill-styles-taskbar' }
ModernDarkTheme >> taskbarItemSelectedFillStyleFor: aButton [

	^ ModernThemeChrome taskbarItemSelectedFillStyleIn: self
]

{ #category : 'border-styles' }
ModernDarkTheme >> textEditorNormalBorderStyleFor: aTextEditor [

	^ ModernThemeChrome hairlineBorderFor: self
]

{ #category : 'border-styles' }
ModernDarkTheme >> textFieldNormalBorderStyleFor: aTextField [

	^ ModernThemeChrome hairlineBorderFor: self
]

{ #category : 'forms' }
ModernDarkTheme >> windowCloseFormSet [

	^ ModernCairoStamps windowControlFormSetKind: #close state: #normal isDark: true
]

{ #category : 'forms' }
ModernDarkTheme >> windowCloseOverFormSet [

	^ ModernCairoStamps windowControlFormSetKind: #close state: #over isDark: true
]

{ #category : 'forms' }
ModernDarkTheme >> windowClosePassiveFormSet [

	^ ModernCairoStamps windowControlFormSetKind: #close state: #passive isDark: true
]

{ #category : 'DropShadow' }
ModernDarkTheme >> windowDiffuseDropShadowOffsetRectangleFor: aSystemWindow [

	^ ModernThemeChrome windowDiffuseDropShadowOffsetRectangleIn: self
]

{ #category : 'DropShadow' }
ModernDarkTheme >> windowInactiveDropShadowOffsetRectangleFor: aSystemWindow [

	^ ModernThemeChrome windowInactiveDropShadowOffsetRectangleIn: self
]

{ #category : 'fill-styles' }
ModernDarkTheme >> windowInactiveFillStyleFor: aWindow [

	^ SolidFillStyle color: self windowColor
]

{ #category : 'label-styles' }
ModernDarkTheme >> windowLabelForText: aTextOrString [

	^ (super windowLabelForText: aTextOrString)
		  color: self textColor;
		  yourself
]

{ #category : 'forms' }
ModernDarkTheme >> windowMaximizeFormSet [

	^ ModernCairoStamps windowControlFormSetKind: #maximize state: #normal isDark: true
]

{ #category : 'forms' }
ModernDarkTheme >> windowMaximizeOverFormSet [

	^ ModernCairoStamps windowControlFormSetKind: #maximize state: #over isDark: true
]

{ #category : 'forms' }
ModernDarkTheme >> windowMaximizePassiveFormSet [

	^ ModernCairoStamps windowControlFormSetKind: #maximize state: #passive isDark: true
]

{ #category : 'forms' }
ModernDarkTheme >> windowMenuFormSet [

	^ ModernCairoStamps windowControlFormSetKind: #menu state: #normal isDark: true
]

{ #category : 'forms' }
ModernDarkTheme >> windowMenuPassiveFormSet [

	^ ModernCairoStamps windowControlFormSetKind: #menu state: #passive isDark: true
]

{ #category : 'forms' }
ModernDarkTheme >> windowMinimizeFormSet [

	^ ModernCairoStamps windowControlFormSetKind: #minimize state: #normal isDark: true
]

{ #category : 'forms' }
ModernDarkTheme >> windowMinimizeOverFormSet [

	^ ModernCairoStamps windowControlFormSetKind: #minimize state: #over isDark: true
]

{ #category : 'forms' }
ModernDarkTheme >> windowMinimizePassiveFormSet [

	^ ModernCairoStamps windowControlFormSetKind: #minimize state: #passive isDark: true
]

{ #category : 'defaults' }
ModernDarkTheme >> windowPreferredCornerStyleFor: aWindow [

	^ ModernThemeChrome windowPreferredCornerStyleFor: aWindow in: self
]
