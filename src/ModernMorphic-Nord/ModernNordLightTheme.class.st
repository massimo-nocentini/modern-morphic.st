"
I am the Arctic Nord Snow Storm (Light) `UITheme` of `ModernMorphic` (package `ModernMorphic-Nord`):

- Authentic Nord Snow Storm & Frost palette (`ModernNordPalette` + `ModernNordLightColorConfigurator`: Snow Storm `nord6` `#ECEFF4`..`nord4` `#D8DEE9` surfaces, Polar Night `nord0` `#2E3440` & `nord3` `#4C566A` typography, Frost `nord10` `#5E81AC` primary accent) with WCAG AA `#modernNordLightStyleTable` Shout syntax highlighting;
- 10 px anti-aliased rounded `SystemWindow` corners framed by a crisp 1 px `#C2CBD9` border with zero outer drop shadow (`hasDropShadow: false`), `nord5` `#E5E9F0` HeaderBar with 1 px bottom hairline separator, Frost `nord10` `28x16` pill toggle switches, ring-and-dot radios, 6 px rounded buttons, 2 px Frost active-tab bars, and `nord3` `#4C566A` `MaterialSymbolsThemeIcons`.
"
Class {
	#name : 'ModernNordLightTheme',
	#superclass : 'ModernLightTheme',
	#category : 'ModernMorphic-Nord',
	#package : 'ModernMorphic-Nord'
}

{ #category : 'accessing' }
ModernNordLightTheme class >> beCurrent [

	ModernMorphic isActivatingTheme ifTrue: [ ^ super beCurrent ].
	^ ModernMorphic installNordLight
]

{ #category : 'accessing' }
ModernNordLightTheme class >> colorConfiguratorClass [

	^ ModernNordLightColorConfigurator
]

{ #category : 'accessing' }
ModernNordLightTheme class >> modeSymbol [

	^ #nordLight
]

{ #category : 'accessing' }
ModernNordLightTheme class >> pairedToggleThemeClass [

	^ ModernNordDarkTheme
]

{ #category : 'accessing' }
ModernNordLightTheme class >> themeName [

	^ 'Modern Nord Light (Snow Storm)'
]

{ #category : 'fill-styles-buttons' }
ModernNordLightTheme >> buttonMouseOverFillStyleFor: aButton [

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
ModernNordLightTheme >> buttonNormalFillStyleFor: aButton [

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
ModernNordLightTheme >> buttonPressedFillStyleFor: aButton [

	^ self buttonSelectedFillStyleFor: aButton
]

{ #category : 'fill-styles-buttons' }
ModernNordLightTheme >> buttonSelectedFillStyleFor: aButton [

	^ ModernRoundedFillStyle
		  buttonFill: self lightSelectionColor
		  border: self baseSelectionColor
		  width: 1
		  radius: 6
]

{ #category : 'border-styles-buttons' }
ModernNordLightTheme >> checkboxButtonDisabledBorderStyleFor: aCheckboxButton [

	^ ModernThemeChrome checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernNordLightTheme >> checkboxButtonDisabledFillStyleFor: aCheckboxButton [

	^ self checkboxSwitchFillStyleSelected: false for: aCheckboxButton
]

{ #category : 'border-styles-buttons' }
ModernNordLightTheme >> checkboxButtonNormalBorderStyleFor: aCheckboxButton [

	^ ModernThemeChrome checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernNordLightTheme >> checkboxButtonNormalFillStyleFor: aCheckboxButton [

	^ self checkboxSwitchFillStyleSelected: false for: aCheckboxButton
]

{ #category : 'border-styles-buttons' }
ModernNordLightTheme >> checkboxButtonSelectedBorderStyleFor: aCheckboxButton [

	^ ModernThemeChrome checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'border-styles-buttons' }
ModernNordLightTheme >> checkboxButtonSelectedDisabledBorderStyleFor: aCheckboxButton [

	^ ModernThemeChrome checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernNordLightTheme >> checkboxButtonSelectedDisabledFillStyleFor: aCheckboxButton [

	^ self checkboxSwitchFillStyleSelected: true for: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernNordLightTheme >> checkboxButtonSelectedFillStyleFor: aCheckboxButton [

	^ self checkboxSwitchFillStyleSelected: true for: aCheckboxButton
]

{ #category : 'forms' }
ModernNordLightTheme >> checkboxMarkerForm [

	^ ModernCairoStamps emptySwitchMarkerForm
]

{ #category : 'forms' }
ModernNordLightTheme >> checkboxSelectedFormSet [

	^ ModernCairoStamps nordSwitchControlFormSetSelected: true isDark: false
]

{ #category : 'private' }
ModernNordLightTheme >> checkboxSwitchFillStyleSelected: isSelected for: aCheckboxButton [

	| fs |
	fs := ModernCairoStamps nordSwitchControlFormSetSelected: isSelected isDark: false.
	(aCheckboxButton notNil and: [ aCheckboxButton extent ~= fs extent ]) ifTrue: [
		aCheckboxButton extent: fs extent ].
	^ (ImageFillStyle formSet: fs) origin:
		  (aCheckboxButton ifNil: [ 0 @ 0 ] ifNotNil: [ :btn | btn topLeft ])
]

{ #category : 'forms' }
ModernNordLightTheme >> checkboxUnselectedFormSet [

	^ ModernCairoStamps nordSwitchControlFormSetSelected: false isDark: false
]

{ #category : 'metrics' }
ModernNordLightTheme >> controlCornerRadius [

	^ 6
]

{ #category : 'focus' }
ModernNordLightTheme >> focusRingColorFor: aMorph [

	^ ModernNordPalette nord10 alpha: 0.70
]

{ #category : 'focus' }
ModernNordLightTheme >> focusRingWidth [

	^ 2
]

{ #category : 'testing' }
ModernNordLightTheme >> isNordTheme [

	^ true
]

{ #category : 'accessing' }
ModernNordLightTheme >> materialIconsColor [

	^ ModernNordPalette nord3
]

{ #category : 'accessing' }
ModernNordLightTheme >> materialIconsMonochrome [

	^ false
]

{ #category : 'forms' }
ModernNordLightTheme >> radioButtonFormSet [

	^ ModernCairoStamps
		  nordChoiceControlFormSetKind: #radio
		  selected: false
		  isDark: false
]

{ #category : 'forms' }
ModernNordLightTheme >> radioButtonSelectedFormSet [

	^ ModernCairoStamps
		  nordChoiceControlFormSetKind: #radio
		  selected: true
		  isDark: false
]

{ #category : 'fill-styles-scrollbars' }
ModernNordLightTheme >> scrollbarMouseOverBarThumbFillStyleFor: aScrollbar [

	^ ModernRoundedFillStyle pillColor: (ModernNordPalette nord3 alpha: 0.75) inset: 1
]

{ #category : 'fill-styles-scrollbars' }
ModernNordLightTheme >> scrollbarMouseOverThumbFillStyleFor: aScrollbar [

	^ ModernRoundedFillStyle pillColor: ModernNordPalette nord10 inset: 1
]

{ #category : 'fill-styles-scrollbars' }
ModernNordLightTheme >> scrollbarNormalThumbFillStyleFor: aScrollbar [

	^ ModernRoundedFillStyle pillColor: (ModernNordPalette nord9 alpha: 0.65) inset: 1
]

{ #category : 'accessing' }
ModernNordLightTheme >> shStyleTableName [

	^ #modernNordLightStyleTable
]

{ #category : 'fill-styles' }
ModernNordLightTheme >> windowActiveTitleFillStyleFor: aWindow [

	^ ModernHeaderBarFillStyle
		  color: ModernNordPalette nord5
		  bottomSeparator: (Color fromHexString: 'C2CBD9')
]

{ #category : 'forms' }
ModernNordLightTheme >> windowCloseFormSet [

	^ ModernCairoStamps nordWindowControlFormSetKind: #close state: #normal isDark: false
]

{ #category : 'forms' }
ModernNordLightTheme >> windowCloseOverFormSet [

	^ ModernCairoStamps nordWindowControlFormSetKind: #close state: #over isDark: false
]

{ #category : 'forms' }
ModernNordLightTheme >> windowClosePassiveFormSet [

	^ ModernCairoStamps nordWindowControlFormSetKind: #close state: #passive isDark: false
]

{ #category : 'metrics' }
ModernNordLightTheme >> windowCornerRadiusFor: aMorph [

	aMorph isSystemWindow ifTrue: [ ^ 10 ].
	^ 6
]

{ #category : 'fill-styles' }
ModernNordLightTheme >> windowInactiveFillStyleFor: aWindow [

	^ SolidFillStyle color: ModernNordPalette nord4
]

{ #category : 'fill-styles' }
ModernNordLightTheme >> windowInactiveTitleFillStyleFor: aWindow [

	^ ModernHeaderBarFillStyle
		  color: ModernNordPalette nord4
		  bottomSeparator: (Color fromHexString: 'C2CBD9')
]

{ #category : 'forms' }
ModernNordLightTheme >> windowMaximizeFormSet [

	^ ModernCairoStamps nordWindowControlFormSetKind: #maximize state: #normal isDark: false
]

{ #category : 'forms' }
ModernNordLightTheme >> windowMaximizeOverFormSet [

	^ ModernCairoStamps nordWindowControlFormSetKind: #maximize state: #over isDark: false
]

{ #category : 'forms' }
ModernNordLightTheme >> windowMaximizePassiveFormSet [

	^ ModernCairoStamps nordWindowControlFormSetKind: #maximize state: #passive isDark: false
]

{ #category : 'forms' }
ModernNordLightTheme >> windowMenuFormSet [

	^ ModernCairoStamps nordWindowControlFormSetKind: #menu state: #normal isDark: false
]

{ #category : 'forms' }
ModernNordLightTheme >> windowMenuPassiveFormSet [

	^ ModernCairoStamps nordWindowControlFormSetKind: #menu state: #passive isDark: false
]

{ #category : 'forms' }
ModernNordLightTheme >> windowMinimizeFormSet [

	^ ModernCairoStamps nordWindowControlFormSetKind: #minimize state: #normal isDark: false
]

{ #category : 'forms' }
ModernNordLightTheme >> windowMinimizeOverFormSet [

	^ ModernCairoStamps nordWindowControlFormSetKind: #minimize state: #over isDark: false
]

{ #category : 'forms' }
ModernNordLightTheme >> windowMinimizePassiveFormSet [

	^ ModernCairoStamps nordWindowControlFormSetKind: #minimize state: #passive isDark: false
]
