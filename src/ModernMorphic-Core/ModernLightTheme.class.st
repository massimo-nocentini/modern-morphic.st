"
I am the neutral Gray `UITheme` of `ModernMorphic` (the default UI theme installed by `ModernMorphic install` / `ModernMorphic installLight`):

- Semantic neutral Gray palette (`ModernLightColorConfigurator`, Pharo default `#F0F0F0` World background, `Color gray` `#808080` accents and controls), full monochrome `Color gray` Material Symbols Rounded icons (`MaterialSymbolsThemeIcons`), and harmonized `#modernLightStyleTable` Shout syntax highlighting;
- Quiet 8 px pill scrollbars without arrow boxes, thumb shadows, or 3D inset bevels;
- `ModernTabPanelBorderStyle` (1 px top hairline + 2 px `Color gray` active-tab underline, flush `#FFFFFF` content surface with zero 4 px slate frame);
- Anti-aliased rounded buttons, physical-pixel anti-aliased rounded window corners (8 px radius, 1 px `#D0D0D0` hairline border with zero outer drop-shadow halo), and multi-scale `Color gray` vector window and choice controls (`1x`, `1.5x`, `2x`).
"
Class {
	#name : 'ModernLightTheme',
	#superclass : 'PharoLightTheme',
	#category : 'ModernMorphic-Core',
	#package : 'ModernMorphic-Core'
}

{ #category : 'accessing' }
ModernLightTheme class >> beCurrent [

	ModernMorphic isActivatingTheme ifTrue: [ ^ super beCurrent ].
	^ ModernMorphic installLight
]

{ #category : 'accessing' }
ModernLightTheme class >> colorConfiguratorClass [

	^ ModernLightColorConfigurator
]

{ #category : 'testing' }
ModernLightTheme class >> isAbstract [

	^ false
]

{ #category : 'accessing' }
ModernLightTheme class >> modeSymbol [

	^ #light
]

{ #category : 'accessing' }
ModernLightTheme class >> themeName [

	^ 'Modern Light'
]

{ #category : 'accessing' }
ModernLightTheme >> activeTabIndicatorHeight [

	^ 2
]

{ #category : 'accessing' }
ModernLightTheme >> activeTabIndicatorInset [

	^ 0
]

{ #category : 'accessing' }
ModernLightTheme >> materialIconsColor [

	^ Color gray
]

{ #category : 'accessing' }
ModernLightTheme >> materialIconsMonochrome [

	^ true
]

{ #category : 'accessing' }
ModernLightTheme >> modeSymbol [

	^ self class modeSymbol
]

{ #category : 'accessing' }
ModernLightTheme >> pillTabCornerRadius [

	^ 6
]

{ #category : 'accessing' }
ModernLightTheme >> pillTabFillColor [

	^ Color fromHexString: 'E6E6E6'
]

{ #category : 'accessing' }
ModernLightTheme >> preferredFontSetNames [

	^ #( #NotoSansFonts #GoogleSans #GoogleSansFonts )
]

{ #category : 'accessing' }
ModernLightTheme >> preferredIconPackClassNames [

	^ #( #MaterialSymbolsThemeIcons )
]

{ #category : 'testing' }
ModernLightTheme >> usesPillTabs [

	^ false
]

{ #category : 'border-styles-buttons' }
ModernLightTheme >> buttonDisabledBorderStyleFor: aButton [

	^ ModernThemeChrome noBorder
]

{ #category : 'border-styles-buttons' }
ModernLightTheme >> buttonMouseOverBorderStyleFor: aButton [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-buttons' }
ModernLightTheme >> buttonMouseOverFillStyleFor: aButton [

	^ ModernThemeChrome buttonMouseOverFillStyleFor: aButton in: self
]

{ #category : 'border-styles-buttons' }
ModernLightTheme >> buttonNormalBorderStyleFor: aButton [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-buttons' }
ModernLightTheme >> buttonNormalFillStyleFor: aButton [

	^ ModernThemeChrome buttonNormalFillStyleFor: aButton in: self
]

{ #category : 'border-styles-buttons' }
ModernLightTheme >> buttonPressedBorderStyleFor: aButton [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-buttons' }
ModernLightTheme >> buttonPressedFillStyleFor: aButton [

	^ ModernThemeChrome buttonSelectedFillStyleFor: aButton in: self
]

{ #category : 'border-styles-buttons' }
ModernLightTheme >> buttonSelectedBorderStyleFor: aButton [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-buttons' }
ModernLightTheme >> buttonSelectedFillStyleFor: aButton [

	^ ModernThemeChrome buttonSelectedFillStyleFor: aButton in: self
]

{ #category : 'accessing' }
ModernLightTheme >> calypsoFrozenItemColor [

	^ self colorConfigurator calypsoFrozenItemColor
]

{ #category : 'forms' }
ModernLightTheme >> checkboxMarkerForm [

	^ ModernCairoStamps emptyMarkerForm
]

{ #category : 'forms' }
ModernLightTheme >> checkboxSelectedFormSet [

	^ ModernCairoStamps choiceControlFormSetKind: #checkbox selected: true isDark: false
]

{ #category : 'forms' }
ModernLightTheme >> checkboxUnselectedFormSet [

	^ ModernCairoStamps choiceControlFormSetKind: #checkbox selected: false isDark: false
]

{ #category : 'accessing' }
ModernLightTheme >> colorConfigurator [

	^ colorPalette instVarNamed: #colorConfigurator
]

{ #category : 'accessing' }
ModernLightTheme >> colorPalette [

	^ colorPalette
]

{ #category : 'defaults' }
ModernLightTheme >> configureWindowBorderFor: aWindow [

	ModernThemeChrome configureWindowBorderFor: aWindow in: self
]

{ #category : 'defaults' }
ModernLightTheme >> configureWindowDropShadowFor: aWindow [

	ModernThemeChrome configureWindowDropShadowFor: aWindow in: self
]

{ #category : 'fill-styles-buttons' }
ModernLightTheme >> controlButtonMouseOverFillStyleFor: aButton [

	^ ModernThemeChrome controlButtonMouseOverFillStyleFor: aButton in: self
]

{ #category : 'fill-styles-buttons' }
ModernLightTheme >> controlButtonNormalFillStyleFor: aButton [

	^ ModernThemeChrome controlButtonNormalFillStyleFor: aButton in: self
]

{ #category : 'fill-styles-buttons' }
ModernLightTheme >> controlButtonPressedFillStyleFor: aButton [

	^ ModernThemeChrome controlButtonPressedFillStyleFor: aButton in: self
]

{ #category : 'label-styles' }
ModernLightTheme >> dropListButtonLabelFor: aDropList [

	^ ModernThemeChrome dropListButtonLabelFor: aDropList in: self
]

{ #category : 'defaults' }
ModernLightTheme >> defaultSettings [

	^ super defaultSettings
		  preferGradientFill: false;
		  preferRoundCorner: true;
		  flatMenu: true;
		  menuSelectionTextColor: Color white;
		  yourself
]

{ #category : 'DropShadow' }
ModernLightTheme >> drawWindowDiffuseDropShadowFor: aSystemWindow on: aCanvas [

	ModernThemeChrome drawWindowDiffuseDropShadowFor: aSystemWindow on: aCanvas in: self
]

{ #category : 'DropShadow' }
ModernLightTheme >> drawWindowInactiveDropShadowFor: aSystemWindow on: aCanvas [

	ModernThemeChrome drawWindowInactiveDropShadowFor: aSystemWindow on: aCanvas in: self
]

{ #category : 'border-styles' }
ModernLightTheme >> dropListNormalBorderStyleFor: aDropList [

	^ ModernThemeChrome hairlineBorderFor: self
]

{ #category : 'border-styles' }
ModernLightTheme >> dropListNormalListBorderStyleFor: aDropList [

	^ ModernThemeChrome hairlineBorderFor: self
]

{ #category : 'initialization' }
ModernLightTheme >> initialize [

	super initialize.
	useScrollbarThumbShadow := false.
	settings
		preferGradientFill: false;
		preferRoundCorner: true;
		flatMenu: true
]

{ #category : 'testing' }
ModernLightTheme >> isDarkTheme [

	^ false
]

{ #category : 'border-styles' }
ModernLightTheme >> listNormalBorderStyleFor: aList [

	^ ModernThemeChrome hairlineBorderFor: self
]

{ #category : 'DropShadow' }
ModernLightTheme >> modernShadowMarginFor: aWindow [

	^ ModernThemeChrome modernShadowMarginFor: aWindow in: self
]

{ #category : 'morph creation' }
ModernLightTheme >> buttonLabelFor: aButton [

	ModernThemeChrome normalizeToolbarIconFor: aButton.
	^ super buttonLabelFor: aButton
]

{ #category : 'defaults' }
ModernLightTheme >> buttonLabelInsetFor: aButton [

	aButton class name = #TaskbarItemMorph ifTrue: [
		^ ModernThemeChrome taskbarItemLabelInsetIn: self ].
	^ super buttonLabelInsetFor: aButton
]

{ #category : 'morph creation' }
ModernLightTheme >> newFocusIndicatorMorphFor: aMorph [

	^ ModernThemeChrome newFocusIndicatorMorphFor: aMorph in: self
]

{ #category : 'morph creation' }
ModernLightTheme >> newScrollBarDownButtonFor: aScrollbar [

	^ ModernThemeChrome newScrollBarDownButtonFor: aScrollbar in: self
]

{ #category : 'morph creation' }
ModernLightTheme >> newScrollBarUpButtonFor: aScrollbar [

	^ ModernThemeChrome newScrollBarUpButtonFor: aScrollbar in: self
]

{ #category : 'morph creation' }
ModernLightTheme >> newTaskbarButtonIn: aTaskbar for: aWindow [

	^ ModernThemeChrome
		  configureTaskbarButton: (super newTaskbarButtonIn: aTaskbar for: aWindow)
		  in: aTaskbar
		  for: self
]

{ #category : 'fill-styles' }
ModernLightTheme >> progressBarProgressFillColor [

	^ self baseSelectionColor
]

{ #category : 'forms' }
ModernLightTheme >> radioButtonFormSet [

	^ ModernCairoStamps choiceControlFormSetKind: #radio selected: false isDark: false
]

{ #category : 'forms' }
ModernLightTheme >> radioButtonMarkerForm [

	^ ModernCairoStamps emptyMarkerForm
]

{ #category : 'forms' }
ModernLightTheme >> radioButtonSelectedFormSet [

	^ ModernCairoStamps choiceControlFormSetKind: #radio selected: true isDark: false
]

{ #category : 'defaults' }
ModernLightTheme >> scrollBarDownButtonBoundsFor: aScrollbar [

	^ aScrollbar innerBounds bottomRight extent: 0 @ 0
]

{ #category : 'defaults' }
ModernLightTheme >> scrollBarUpButtonBoundsFor: aScrollbar [

	^ aScrollbar innerBounds topLeft extent: 0 @ 0
]

{ #category : 'border-styles-scrollbars' }
ModernLightTheme >> scrollbarMouseOverBarThumbBorderStyleFor: aScrollbar [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-scrollbars' }
ModernLightTheme >> scrollbarMouseOverBarThumbFillStyleFor: aScrollbar [

	^ ModernThemeChrome scrollbarMouseOverBarThumbFillStyleIn: self
]

{ #category : 'border-styles-scrollbars' }
ModernLightTheme >> scrollbarMouseOverBorderStyleFor: aScrollbar [

	^ ModernThemeChrome noBorder
]

{ #category : 'border-styles-scrollbars' }
ModernLightTheme >> scrollbarMouseOverThumbBorderStyleFor: aScrollbar [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-scrollbars' }
ModernLightTheme >> scrollbarMouseOverThumbFillStyleFor: aScrollbar [

	^ ModernThemeChrome scrollbarMouseOverThumbFillStyleIn: self
]

{ #category : 'border-styles-scrollbars' }
ModernLightTheme >> scrollbarNormalBorderStyleFor: aScrollbar [

	^ ModernThemeChrome noBorder
]

{ #category : 'border-styles-scrollbars' }
ModernLightTheme >> scrollbarNormalThumbBorderStyleFor: aScrollbar [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-scrollbars' }
ModernLightTheme >> scrollbarNormalThumbFillStyleFor: aScrollbar [

	^ ModernThemeChrome scrollbarNormalThumbFillStyleIn: self
]

{ #category : 'border-styles-scrollbars' }
ModernLightTheme >> scrollbarPressedThumbBorderStyleFor: aScrollbar [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-scrollbars' }
ModernLightTheme >> scrollbarPressedThumbFillStyleFor: aScrollbar [

	^ ModernThemeChrome scrollbarPressedThumbFillStyleIn: self
]

{ #category : 'defaults' }
ModernLightTheme >> scrollbarThickness [

	^ ModernThemeChrome scrollbarThicknessIn: self
]

{ #category : 'accessing' }
ModernLightTheme >> shStyleTableName [

	^ #modernLightStyleTable
]

{ #category : 'border-styles' }
ModernLightTheme >> tabLabelNormalBorderStyleFor: aTabLabel [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles' }
ModernLightTheme >> tabLabelNormalFillStyleFor: aTabLabel [

	^ SolidFillStyle color: Color transparent
]

{ #category : 'border-styles' }
ModernLightTheme >> tabLabelSelectedBorderStyleFor: aTabLabel [

	^ ModernThemeChrome tabLabelSelectedBorderStyleIn: self
]

{ #category : 'fill-styles' }
ModernLightTheme >> tabLabelSelectedFillStyleFor: aTabLabel [

	^ SolidFillStyle color: self backgroundColor
]

{ #category : 'border-styles' }
ModernLightTheme >> tabPanelBorderStyleFor: aTabGroup [

	^ ModernThemeChrome tabPanelBorderStyleFor: aTabGroup in: self
]

{ #category : 'fill-styles-taskbar' }
ModernLightTheme >> taskbarFillStyleFor: aTaskbar [

	^ SolidFillStyle color: (self windowColor alpha: 0.96)
]

{ #category : 'border-styles-taskbar' }
ModernLightTheme >> taskbarItemMouseOverBorderStyleFor: aButton [

	^ ModernThemeChrome taskbarItemMouseOverBorderStyleIn: self
]

{ #category : 'fill-styles-taskbar' }
ModernLightTheme >> taskbarItemMouseOverFillStyleFor: aButton [

	^ ModernThemeChrome taskbarItemMouseOverFillStyleIn: self
]

{ #category : 'border-styles-taskbar' }
ModernLightTheme >> taskbarItemNormalBorderStyleFor: aButton [

	^ ModernThemeChrome taskbarItemNormalBorderStyleIn: self
]

{ #category : 'border-styles-taskbar' }
ModernLightTheme >> taskbarItemSelectedBorderStyleFor: aButton [

	^ ModernThemeChrome taskbarItemSelectedBorderStyleIn: self
]

{ #category : 'fill-styles-taskbar' }
ModernLightTheme >> taskbarItemSelectedFillStyleFor: aButton [

	^ ModernThemeChrome taskbarItemSelectedFillStyleIn: self
]

{ #category : 'border-styles' }
ModernLightTheme >> textEditorNormalBorderStyleFor: aTextEditor [

	^ ModernThemeChrome hairlineBorderFor: self
]

{ #category : 'border-styles' }
ModernLightTheme >> textFieldNormalBorderStyleFor: aTextField [

	^ ModernThemeChrome hairlineBorderFor: self
]

{ #category : 'forms' }
ModernLightTheme >> windowCloseFormSet [

	^ ModernCairoStamps windowControlFormSetKind: #close state: #normal isDark: false
]

{ #category : 'forms' }
ModernLightTheme >> windowCloseOverFormSet [

	^ ModernCairoStamps windowControlFormSetKind: #close state: #over isDark: false
]

{ #category : 'forms' }
ModernLightTheme >> windowClosePassiveFormSet [

	^ ModernCairoStamps windowControlFormSetKind: #close state: #passive isDark: false
]

{ #category : 'DropShadow' }
ModernLightTheme >> windowDiffuseDropShadowOffsetRectangleFor: aSystemWindow [

	^ ModernThemeChrome windowDiffuseDropShadowOffsetRectangleIn: self
]

{ #category : 'DropShadow' }
ModernLightTheme >> windowInactiveDropShadowOffsetRectangleFor: aSystemWindow [

	^ ModernThemeChrome windowInactiveDropShadowOffsetRectangleIn: self
]

{ #category : 'fill-styles' }
ModernLightTheme >> windowInactiveFillStyleFor: aWindow [

	^ SolidFillStyle color: self windowColor
]

{ #category : 'label-styles' }
ModernLightTheme >> windowLabelForText: aTextOrString [

	^ (super windowLabelForText: aTextOrString)
		  color: self textColor;
		  yourself
]

{ #category : 'forms' }
ModernLightTheme >> windowMaximizeFormSet [

	^ ModernCairoStamps windowControlFormSetKind: #maximize state: #normal isDark: false
]

{ #category : 'forms' }
ModernLightTheme >> windowMaximizeOverFormSet [

	^ ModernCairoStamps windowControlFormSetKind: #maximize state: #over isDark: false
]

{ #category : 'forms' }
ModernLightTheme >> windowMaximizePassiveFormSet [

	^ ModernCairoStamps windowControlFormSetKind: #maximize state: #passive isDark: false
]

{ #category : 'forms' }
ModernLightTheme >> windowMenuFormSet [

	^ ModernCairoStamps windowControlFormSetKind: #menu state: #normal isDark: false
]

{ #category : 'forms' }
ModernLightTheme >> windowMenuPassiveFormSet [

	^ ModernCairoStamps windowControlFormSetKind: #menu state: #passive isDark: false
]

{ #category : 'forms' }
ModernLightTheme >> windowMinimizeFormSet [

	^ ModernCairoStamps windowControlFormSetKind: #minimize state: #normal isDark: false
]

{ #category : 'forms' }
ModernLightTheme >> windowMinimizeOverFormSet [

	^ ModernCairoStamps windowControlFormSetKind: #minimize state: #over isDark: false
]

{ #category : 'forms' }
ModernLightTheme >> windowMinimizePassiveFormSet [

	^ ModernCairoStamps windowControlFormSetKind: #minimize state: #passive isDark: false
]

{ #category : 'defaults' }
ModernLightTheme >> windowPreferredCornerStyleFor: aWindow [

	^ ModernThemeChrome windowPreferredCornerStyleFor: aWindow in: self
]
