"
I am the Catppuccin Latte (Light) `UITheme` of `ModernMorphic` (package `ModernMorphic-Catppuccin`), paired with `ModernCatppuccinPalette latte` (`#EFF1F5` Base, `#E6E9EF` Mantle, `#DCE0E8` Crust, `#4C4F69` Text), all 14 dynamic Catppuccin accents (default `#mauve` `#8839EF`), `#modernCatppuccinLatteStyleTable` Shout highlighting, `Surface0` rounded pill tabs, `28x16` Catppuccin pill switches, and 12 px shadow-free `SystemWindow` corners.
"
Class {
	#name : 'ModernCatppuccinLatteTheme',
	#superclass : 'ModernLightTheme',
	#category : 'ModernMorphic-Catppuccin',
	#package : 'ModernMorphic-Catppuccin'
}

{ #category : 'accessing' }
ModernCatppuccinLatteTheme class >> beCurrent [

	ModernMorphic isActivatingTheme ifTrue: [ ^ super beCurrent ].
	^ ModernMorphic installCatppuccinLatte
]

{ #category : 'accessing' }
ModernCatppuccinLatteTheme class >> colorConfiguratorClass [

	^ ModernCatppuccinLightColorConfigurator
]

{ #category : 'accessing' }
ModernCatppuccinLatteTheme class >> flavorSymbol [

	^ #latte
]

{ #category : 'accessing' }
ModernCatppuccinLatteTheme class >> modeSymbol [

	^ #catppuccinLatte
]

{ #category : 'accessing' }
ModernCatppuccinLatteTheme class >> pairedToggleThemeClass [

	| lastDark |
	lastDark := ModernMorphic instVarNamed: #lastDarkThemeClass.
	(lastDark notNil and: [
		 (lastDark respondsTo: #isCatppuccinThemeClass) and: [
			 lastDark isCatppuccinThemeClass ] ]) ifTrue: [ ^ lastDark ].
	^ ModernCatppuccinMochaTheme
]

{ #category : 'accessing' }
ModernCatppuccinLatteTheme class >> themeName [

	^ 'Modern Catppuccin Latte (Light)'
]

{ #category : 'testing' }
ModernCatppuccinLatteTheme class >> isCatppuccinThemeClass [

	^ true
]

{ #category : 'fill-styles-buttons' }
ModernCatppuccinLatteTheme >> buttonMouseOverFillStyleFor: aButton [

	^ ModernCatppuccinChrome buttonMouseOverFillStyleFor: aButton in: self
]

{ #category : 'fill-styles-buttons' }
ModernCatppuccinLatteTheme >> buttonNormalFillStyleFor: aButton [

	^ ModernCatppuccinChrome buttonNormalFillStyleFor: aButton in: self
]

{ #category : 'fill-styles-buttons' }
ModernCatppuccinLatteTheme >> buttonPressedFillStyleFor: aButton [

	^ self buttonSelectedFillStyleFor: aButton
]

{ #category : 'fill-styles-buttons' }
ModernCatppuccinLatteTheme >> buttonSelectedFillStyleFor: aButton [

	^ ModernCatppuccinChrome buttonSelectedFillStyleFor: aButton in: self
]

{ #category : 'accessing' }
ModernCatppuccinLatteTheme >> catppuccinFlavor [

	^ ModernCatppuccinPalette latte
]

{ #category : 'border-styles-buttons' }
ModernCatppuccinLatteTheme >> checkboxButtonDisabledBorderStyleFor: aCheckboxButton [

	^ ModernThemeChrome checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernCatppuccinLatteTheme >> checkboxButtonDisabledFillStyleFor: aCheckboxButton [

	^ ModernCatppuccinChrome checkboxSwitchFillStyleSelected: false in: self for: aCheckboxButton
]

{ #category : 'border-styles-buttons' }
ModernCatppuccinLatteTheme >> checkboxButtonNormalBorderStyleFor: aCheckboxButton [

	^ ModernThemeChrome checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernCatppuccinLatteTheme >> checkboxButtonNormalFillStyleFor: aCheckboxButton [

	^ ModernCatppuccinChrome checkboxSwitchFillStyleSelected: false in: self for: aCheckboxButton
]

{ #category : 'border-styles-buttons' }
ModernCatppuccinLatteTheme >> checkboxButtonSelectedBorderStyleFor: aCheckboxButton [

	^ ModernThemeChrome checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'border-styles-buttons' }
ModernCatppuccinLatteTheme >> checkboxButtonSelectedDisabledBorderStyleFor: aCheckboxButton [

	^ ModernThemeChrome checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernCatppuccinLatteTheme >> checkboxButtonSelectedDisabledFillStyleFor: aCheckboxButton [

	^ ModernCatppuccinChrome checkboxSwitchFillStyleSelected: true in: self for: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernCatppuccinLatteTheme >> checkboxButtonSelectedFillStyleFor: aCheckboxButton [

	^ ModernCatppuccinChrome checkboxSwitchFillStyleSelected: true in: self for: aCheckboxButton
]

{ #category : 'forms' }
ModernCatppuccinLatteTheme >> checkboxMarkerForm [

	^ ModernCairoStamps emptySwitchMarkerForm
]

{ #category : 'forms' }
ModernCatppuccinLatteTheme >> checkboxSelectedFormSet [

	^ ModernCairoStamps
		  catppuccinSwitchControlFormSetSelected: true
		  flavor: self catppuccinFlavor
]

{ #category : 'forms' }
ModernCatppuccinLatteTheme >> checkboxUnselectedFormSet [

	^ ModernCairoStamps
		  catppuccinSwitchControlFormSetSelected: false
		  flavor: self catppuccinFlavor
]

{ #category : 'metrics' }
ModernCatppuccinLatteTheme >> controlCornerRadius [

	^ 8
]

{ #category : 'defaults' }
ModernCatppuccinLatteTheme >> defaultSettings [

	^ super defaultSettings
		  menuSelectionTextColor: ModernCatppuccinPalette latte text;
		  yourself
]

{ #category : 'focus' }
ModernCatppuccinLatteTheme >> focusRingColorFor: aMorph [

	^ self baseSelectionColor alpha: 0.72
]

{ #category : 'focus' }
ModernCatppuccinLatteTheme >> focusRingWidth [

	^ 2
]

{ #category : 'testing' }
ModernCatppuccinLatteTheme >> isCatppuccinTheme [

	^ true
]

{ #category : 'accessing' }
ModernCatppuccinLatteTheme >> materialIconsColor [

	^ self catppuccinFlavor subtext1
]

{ #category : 'accessing' }
ModernCatppuccinLatteTheme >> materialIconsMonochrome [

	^ false
]

{ #category : 'accessing' }
ModernCatppuccinLatteTheme >> pillTabCornerRadius [

	^ 8
]

{ #category : 'accessing' }
ModernCatppuccinLatteTheme >> pillTabFillColor [

	^ self catppuccinFlavor surface0
]

{ #category : 'forms' }
ModernCatppuccinLatteTheme >> radioButtonFormSet [

	^ ModernCairoStamps
		  catppuccinChoiceControlFormSetKind: #radio
		  selected: false
		  flavor: self catppuccinFlavor
]

{ #category : 'forms' }
ModernCatppuccinLatteTheme >> radioButtonSelectedFormSet [

	^ ModernCairoStamps
		  catppuccinChoiceControlFormSetKind: #radio
		  selected: true
		  flavor: self catppuccinFlavor
]

{ #category : 'accessing' }
ModernCatppuccinLatteTheme >> rebuildPaletteForCurrentCatppuccinAccent [

	| configurator |
	configurator := ModernCatppuccinLightColorConfigurator new
		                flavor: self catppuccinFlavor;
		                yourself.
	colorPalette := UIThemePalette new
		                colorConfigurator: configurator;
		                themeSettings: settings;
		                yourself.
	formSets := Dictionary new
]

{ #category : 'fill-styles-scrollbars' }
ModernCatppuccinLatteTheme >> scrollbarMouseOverBarThumbFillStyleFor: aScrollbar [

	^ ModernCatppuccinChrome scrollbarMouseOverBarThumbFillStyleIn: self
]

{ #category : 'fill-styles-scrollbars' }
ModernCatppuccinLatteTheme >> scrollbarMouseOverThumbFillStyleFor: aScrollbar [

	^ ModernCatppuccinChrome scrollbarMouseOverThumbFillStyleIn: self
]

{ #category : 'fill-styles-scrollbars' }
ModernCatppuccinLatteTheme >> scrollbarNormalThumbFillStyleFor: aScrollbar [

	^ ModernCatppuccinChrome scrollbarNormalThumbFillStyleIn: self
]

{ #category : 'accessing' }
ModernCatppuccinLatteTheme >> shStyleTableName [

	^ #modernCatppuccinLatteStyleTable
]

{ #category : 'accessing' }
ModernCatppuccinLatteTheme >> stampCacheThemeKey [

	^ self catppuccinFlavor stampCacheThemeKey
]

{ #category : 'fill-styles' }
ModernCatppuccinLatteTheme >> tabLabelSelectedFillStyleFor: aTabLabel [

	^ ModernCatppuccinChrome tabLabelSelectedFillStyleIn: self
]

{ #category : 'border-styles' }
ModernCatppuccinLatteTheme >> tabPanelBorderStyleFor: aTabGroup [

	^ ModernCatppuccinChrome tabPanelBorderStyleFor: aTabGroup in: self
]

{ #category : 'border-styles-taskbar' }
ModernCatppuccinLatteTheme >> taskbarItemMouseOverBorderStyleFor: aButton [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-taskbar' }
ModernCatppuccinLatteTheme >> taskbarItemMouseOverFillStyleFor: aButton [

	^ ModernCatppuccinChrome taskbarItemMouseOverFillStyleIn: self
]

{ #category : 'border-styles-taskbar' }
ModernCatppuccinLatteTheme >> taskbarItemSelectedBorderStyleFor: aButton [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-taskbar' }
ModernCatppuccinLatteTheme >> taskbarItemSelectedFillStyleFor: aButton [

	^ ModernCatppuccinChrome taskbarItemSelectedFillStyleIn: self
]

{ #category : 'testing' }
ModernCatppuccinLatteTheme >> usesPillTabs [

	^ true
]

{ #category : 'fill-styles' }
ModernCatppuccinLatteTheme >> windowActiveTitleFillStyleFor: aWindow [

	^ ModernCatppuccinChrome windowActiveTitleFillStyleIn: self
]

{ #category : 'forms' }
ModernCatppuccinLatteTheme >> windowCloseFormSet [

	^ ModernCairoStamps
		  catppuccinWindowControlFormSetKind: #close
		  state: #normal
		  flavor: self catppuccinFlavor
]

{ #category : 'forms' }
ModernCatppuccinLatteTheme >> windowCloseOverFormSet [

	^ ModernCairoStamps
		  catppuccinWindowControlFormSetKind: #close
		  state: #over
		  flavor: self catppuccinFlavor
]

{ #category : 'forms' }
ModernCatppuccinLatteTheme >> windowClosePassiveFormSet [

	^ ModernCairoStamps
		  catppuccinWindowControlFormSetKind: #close
		  state: #passive
		  flavor: self catppuccinFlavor
]

{ #category : 'metrics' }
ModernCatppuccinLatteTheme >> windowCornerRadiusFor: aMorph [

	aMorph isSystemWindow ifTrue: [ ^ 12 ].
	^ 8
]

{ #category : 'fill-styles' }
ModernCatppuccinLatteTheme >> windowInactiveFillStyleFor: aWindow [

	^ SolidFillStyle color: self catppuccinFlavor crust
]

{ #category : 'fill-styles' }
ModernCatppuccinLatteTheme >> windowInactiveTitleFillStyleFor: aWindow [

	^ ModernCatppuccinChrome windowInactiveTitleFillStyleIn: self
]

{ #category : 'forms' }
ModernCatppuccinLatteTheme >> windowMaximizeFormSet [

	^ ModernCairoStamps
		  catppuccinWindowControlFormSetKind: #maximize
		  state: #normal
		  flavor: self catppuccinFlavor
]

{ #category : 'forms' }
ModernCatppuccinLatteTheme >> windowMaximizeOverFormSet [

	^ ModernCairoStamps
		  catppuccinWindowControlFormSetKind: #maximize
		  state: #over
		  flavor: self catppuccinFlavor
]

{ #category : 'forms' }
ModernCatppuccinLatteTheme >> windowMaximizePassiveFormSet [

	^ ModernCairoStamps
		  catppuccinWindowControlFormSetKind: #maximize
		  state: #passive
		  flavor: self catppuccinFlavor
]

{ #category : 'forms' }
ModernCatppuccinLatteTheme >> windowMenuFormSet [

	^ ModernCairoStamps
		  catppuccinWindowControlFormSetKind: #menu
		  state: #normal
		  flavor: self catppuccinFlavor
]

{ #category : 'forms' }
ModernCatppuccinLatteTheme >> windowMenuPassiveFormSet [

	^ ModernCairoStamps
		  catppuccinWindowControlFormSetKind: #menu
		  state: #passive
		  flavor: self catppuccinFlavor
]

{ #category : 'forms' }
ModernCatppuccinLatteTheme >> windowMinimizeFormSet [

	^ ModernCairoStamps
		  catppuccinWindowControlFormSetKind: #minimize
		  state: #normal
		  flavor: self catppuccinFlavor
]

{ #category : 'forms' }
ModernCatppuccinLatteTheme >> windowMinimizeOverFormSet [

	^ ModernCairoStamps
		  catppuccinWindowControlFormSetKind: #minimize
		  state: #over
		  flavor: self catppuccinFlavor
]

{ #category : 'forms' }
ModernCatppuccinLatteTheme >> windowMinimizePassiveFormSet [

	^ ModernCairoStamps
		  catppuccinWindowControlFormSetKind: #minimize
		  state: #passive
		  flavor: self catppuccinFlavor
]
