"
I am the Arctic Nord Polar Night (Dark) `UITheme` of `ModernMorphic` (package `ModernMorphic-Nord`):

- Authentic 16-color Nord palette (`ModernNordPalette` + `ModernNordDarkColorConfigurator`: Polar Night `nord0` `#2E3440`..`nord3` `#4C566A`, Snow Storm `nord4` `#D8DEE9`..`nord6` `#ECEFF4`, Frost `nord7`..`nord10` `#88C0D0` primary accent, and Aurora `nord11`..`nord15`) with `#modernNordDarkStyleTable` Shout syntax highlighting;
- 10 px anti-aliased rounded `SystemWindow` corners framed by a crisp 1 px `nord3` `#4C566A` border with zero outer drop shadow (`hasDropShadow: false`), `nord1` `#3B4252` HeaderBar with 1 px `nord3` bottom hairline separator, and Frost-accented `28x16` pill toggle switches, ring-and-dot radios, 6 px rounded buttons, 2 px Frost active-tab bars, and `nord4` `#D8DEE9` `MaterialSymbolsThemeIcons`.
"
Class {
	#name : 'ModernNordDarkTheme',
	#superclass : 'ModernDarkTheme',
	#category : 'ModernMorphic-Nord',
	#package : 'ModernMorphic-Nord'
}

{ #category : 'accessing' }
ModernNordDarkTheme class >> beCurrent [

	ModernMorphic isActivatingTheme ifTrue: [ ^ super beCurrent ].
	^ ModernMorphic installNordDark
]

{ #category : 'accessing' }
ModernNordDarkTheme class >> colorConfiguratorClass [

	^ ModernNordDarkColorConfigurator
]

{ #category : 'accessing' }
ModernNordDarkTheme class >> modeSymbol [

	^ #nordDark
]

{ #category : 'accessing' }
ModernNordDarkTheme class >> pairedToggleThemeClass [

	^ ModernNordLightTheme
]

{ #category : 'accessing' }
ModernNordDarkTheme class >> themeName [

	^ 'Modern Nord Dark (Polar Night)'
]

{ #category : 'fill-styles-buttons' }
ModernNordDarkTheme >> buttonMouseOverFillStyleFor: aButton [

	| noBorder |
	noBorder := aButton valueOfProperty: #noBorder ifAbsent: [ false ].
	^ ModernRoundedFillStyle
		  buttonFill: self mouseOverColor
		  border: (noBorder
				   ifTrue: [ Color transparent ]
				   ifFalse: [ self borderColor ])
		  width: (noBorder ifTrue: [ 0 ] ifFalse: [ 1 ])
		  radius: 6
]

{ #category : 'fill-styles-buttons' }
ModernNordDarkTheme >> buttonNormalFillStyleFor: aButton [

	((aButton valueOfProperty: #noFill ifAbsent: [ false ]) or: [
		 aButton valueOfProperty: #noBorder ifAbsent: [ false ] ]) ifTrue: [
		^ SolidFillStyle color: Color transparent ].
	^ ModernRoundedFillStyle
		  buttonFill: self buttonColor
		  border: self borderColor
		  width: 1
		  radius: 6
]

{ #category : 'fill-styles-buttons' }
ModernNordDarkTheme >> buttonPressedFillStyleFor: aButton [

	^ self buttonSelectedFillStyleFor: aButton
]

{ #category : 'fill-styles-buttons' }
ModernNordDarkTheme >> buttonSelectedFillStyleFor: aButton [

	^ ModernRoundedFillStyle
		  buttonFill: ModernNordPalette nord3
		  border: self baseSelectionColor
		  width: 1
		  radius: 6
]

{ #category : 'border-styles-buttons' }
ModernNordDarkTheme >> checkboxButtonDisabledBorderStyleFor: aCheckboxButton [

	^ ModernThemeChrome checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernNordDarkTheme >> checkboxButtonDisabledFillStyleFor: aCheckboxButton [

	^ self checkboxSwitchFillStyleSelected: false for: aCheckboxButton
]

{ #category : 'border-styles-buttons' }
ModernNordDarkTheme >> checkboxButtonNormalBorderStyleFor: aCheckboxButton [

	^ ModernThemeChrome checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernNordDarkTheme >> checkboxButtonNormalFillStyleFor: aCheckboxButton [

	^ self checkboxSwitchFillStyleSelected: false for: aCheckboxButton
]

{ #category : 'border-styles-buttons' }
ModernNordDarkTheme >> checkboxButtonSelectedBorderStyleFor: aCheckboxButton [

	^ ModernThemeChrome checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'border-styles-buttons' }
ModernNordDarkTheme >> checkboxButtonSelectedDisabledBorderStyleFor: aCheckboxButton [

	^ ModernThemeChrome checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernNordDarkTheme >> checkboxButtonSelectedDisabledFillStyleFor: aCheckboxButton [

	^ self checkboxSwitchFillStyleSelected: true for: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernNordDarkTheme >> checkboxButtonSelectedFillStyleFor: aCheckboxButton [

	^ self checkboxSwitchFillStyleSelected: true for: aCheckboxButton
]

{ #category : 'forms' }
ModernNordDarkTheme >> checkboxMarkerForm [

	^ ModernCairoStamps emptySwitchMarkerForm
]

{ #category : 'forms' }
ModernNordDarkTheme >> checkboxSelectedFormSet [

	^ ModernCairoStamps nordSwitchControlFormSetSelected: true isDark: true
]

{ #category : 'private' }
ModernNordDarkTheme >> checkboxSwitchFillStyleSelected: isSelected for: aCheckboxButton [

	| fs |
	fs := ModernCairoStamps nordSwitchControlFormSetSelected: isSelected isDark: true.
	(aCheckboxButton notNil and: [ aCheckboxButton extent ~= fs extent ]) ifTrue: [
		aCheckboxButton extent: fs extent ].
	^ (ImageFillStyle formSet: fs) origin:
		  (aCheckboxButton ifNil: [ 0 @ 0 ] ifNotNil: [ :btn | btn topLeft ])
]

{ #category : 'forms' }
ModernNordDarkTheme >> checkboxUnselectedFormSet [

	^ ModernCairoStamps nordSwitchControlFormSetSelected: false isDark: true
]

{ #category : 'metrics' }
ModernNordDarkTheme >> controlCornerRadius [

	^ 6
]

{ #category : 'defaults' }
ModernNordDarkTheme >> defaultSettings [

	^ super defaultSettings
		  menuSelectionTextColor: ModernNordPalette nord6;
		  yourself
]

{ #category : 'focus' }
ModernNordDarkTheme >> focusRingColorFor: aMorph [

	^ ModernNordPalette nord8 alpha: 0.72
]

{ #category : 'focus' }
ModernNordDarkTheme >> focusRingWidth [

	^ 2
]

{ #category : 'testing' }
ModernNordDarkTheme >> isNordTheme [

	^ true
]

{ #category : 'accessing' }
ModernNordDarkTheme >> materialIconsColor [

	^ ModernNordPalette nord4
]

{ #category : 'fill-styles' }
ModernNordDarkTheme >> progressBarProgressFillColor [

	^ self baseSelectionColor
]

{ #category : 'forms' }
ModernNordDarkTheme >> radioButtonFormSet [

	^ ModernCairoStamps
		  nordChoiceControlFormSetKind: #radio
		  selected: false
		  isDark: true
]

{ #category : 'forms' }
ModernNordDarkTheme >> radioButtonSelectedFormSet [

	^ ModernCairoStamps
		  nordChoiceControlFormSetKind: #radio
		  selected: true
		  isDark: true
]

{ #category : 'fill-styles-scrollbars' }
ModernNordDarkTheme >> scrollbarMouseOverBarThumbFillStyleFor: aScrollbar [

	^ ModernRoundedFillStyle pillColor: (ModernNordPalette nord9 alpha: 0.80) inset: 1
]

{ #category : 'fill-styles-scrollbars' }
ModernNordDarkTheme >> scrollbarMouseOverThumbFillStyleFor: aScrollbar [

	^ ModernRoundedFillStyle pillColor: ModernNordPalette nord8 inset: 1
]

{ #category : 'fill-styles-scrollbars' }
ModernNordDarkTheme >> scrollbarNormalThumbFillStyleFor: aScrollbar [

	^ ModernRoundedFillStyle pillColor: (ModernNordPalette nord3 alpha: 0.80) inset: 1
]

{ #category : 'accessing' }
ModernNordDarkTheme >> shStyleTableName [

	^ #modernNordDarkStyleTable
]

{ #category : 'fill-styles' }
ModernNordDarkTheme >> windowActiveTitleFillStyleFor: aWindow [

	^ ModernHeaderBarFillStyle
		  color: ModernNordPalette nord1
		  bottomSeparator: ModernNordPalette nord3
]

{ #category : 'forms' }
ModernNordDarkTheme >> windowCloseFormSet [

	^ ModernCairoStamps nordWindowControlFormSetKind: #close state: #normal isDark: true
]

{ #category : 'forms' }
ModernNordDarkTheme >> windowCloseOverFormSet [

	^ ModernCairoStamps nordWindowControlFormSetKind: #close state: #over isDark: true
]

{ #category : 'forms' }
ModernNordDarkTheme >> windowClosePassiveFormSet [

	^ ModernCairoStamps nordWindowControlFormSetKind: #close state: #passive isDark: true
]

{ #category : 'metrics' }
ModernNordDarkTheme >> windowCornerRadiusFor: aMorph [

	aMorph isSystemWindow ifTrue: [ ^ 10 ].
	^ 6
]

{ #category : 'fill-styles' }
ModernNordDarkTheme >> windowInactiveFillStyleFor: aWindow [

	^ SolidFillStyle color: ModernNordPalette nord0
]

{ #category : 'fill-styles' }
ModernNordDarkTheme >> windowInactiveTitleFillStyleFor: aWindow [

	^ ModernHeaderBarFillStyle
		  color: ModernNordPalette nord0
		  bottomSeparator: ModernNordPalette nord2
]

{ #category : 'forms' }
ModernNordDarkTheme >> windowMaximizeFormSet [

	^ ModernCairoStamps nordWindowControlFormSetKind: #maximize state: #normal isDark: true
]

{ #category : 'forms' }
ModernNordDarkTheme >> windowMaximizeOverFormSet [

	^ ModernCairoStamps nordWindowControlFormSetKind: #maximize state: #over isDark: true
]

{ #category : 'forms' }
ModernNordDarkTheme >> windowMaximizePassiveFormSet [

	^ ModernCairoStamps nordWindowControlFormSetKind: #maximize state: #passive isDark: true
]

{ #category : 'forms' }
ModernNordDarkTheme >> windowMenuFormSet [

	^ ModernCairoStamps nordWindowControlFormSetKind: #menu state: #normal isDark: true
]

{ #category : 'forms' }
ModernNordDarkTheme >> windowMenuPassiveFormSet [

	^ ModernCairoStamps nordWindowControlFormSetKind: #menu state: #passive isDark: true
]

{ #category : 'forms' }
ModernNordDarkTheme >> windowMinimizeFormSet [

	^ ModernCairoStamps nordWindowControlFormSetKind: #minimize state: #normal isDark: true
]

{ #category : 'forms' }
ModernNordDarkTheme >> windowMinimizeOverFormSet [

	^ ModernCairoStamps nordWindowControlFormSetKind: #minimize state: #over isDark: true
]

{ #category : 'forms' }
ModernNordDarkTheme >> windowMinimizePassiveFormSet [

	^ ModernCairoStamps nordWindowControlFormSetKind: #minimize state: #passive isDark: true
]
