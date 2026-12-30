"
I am the Catppuccin Mocha (Dark) `UITheme` of `ModernMorphic` (package `ModernMorphic-Catppuccin`), paired with `ModernCatppuccinPalette mocha` (`#1E1E2E` Base, `#181825` Mantle, `#11111B` Crust, `#CDD6F4` Text), all 14 dynamic Catppuccin accents (default `#mauve` `#CBA6F7`), `#modernCatppuccinMochaStyleTable` Shout highlighting, `Surface0` rounded pill tabs, `28x16` Catppuccin pill switches, and 12 px shadow-free `SystemWindow` corners.

My dark Catppuccin siblings (`ModernCatppuccinFrappeTheme` and `ModernCatppuccinMacchiatoTheme`) subclass me and override `flavorSymbol`, `modeSymbol`, `themeName`, `beCurrent`, and `shStyleTableName`.
"
Class {
	#name : 'ModernCatppuccinMochaTheme',
	#superclass : 'ModernDarkTheme',
	#category : 'ModernMorphic-Catppuccin',
	#package : 'ModernMorphic-Catppuccin'
}

{ #category : 'accessing' }
ModernCatppuccinMochaTheme class >> beCurrent [

	ModernMorphic isActivatingTheme ifTrue: [ ^ super beCurrent ].
	^ ModernMorphic installCatppuccinMocha
]

{ #category : 'accessing' }
ModernCatppuccinMochaTheme class >> colorConfiguratorClass [

	^ ModernCatppuccinDarkColorConfigurator
]

{ #category : 'accessing' }
ModernCatppuccinMochaTheme class >> flavorSymbol [

	^ #mocha
]

{ #category : 'testing' }
ModernCatppuccinMochaTheme class >> isCatppuccinThemeClass [

	^ true
]

{ #category : 'accessing' }
ModernCatppuccinMochaTheme class >> modeSymbol [

	^ #catppuccinMocha
]

{ #category : 'accessing' }
ModernCatppuccinMochaTheme class >> pairedToggleThemeClass [

	^ ModernCatppuccinLatteTheme
]

{ #category : 'accessing' }
ModernCatppuccinMochaTheme class >> themeName [

	^ 'Modern Catppuccin Mocha (Dark)'
]

{ #category : 'fill-styles-buttons' }
ModernCatppuccinMochaTheme >> buttonMouseOverFillStyleFor: aButton [

	^ ModernCatppuccinChrome buttonMouseOverFillStyleFor: aButton in: self
]

{ #category : 'fill-styles-buttons' }
ModernCatppuccinMochaTheme >> buttonNormalFillStyleFor: aButton [

	^ ModernCatppuccinChrome buttonNormalFillStyleFor: aButton in: self
]

{ #category : 'fill-styles-buttons' }
ModernCatppuccinMochaTheme >> buttonPressedFillStyleFor: aButton [

	^ self buttonSelectedFillStyleFor: aButton
]

{ #category : 'fill-styles-buttons' }
ModernCatppuccinMochaTheme >> buttonSelectedFillStyleFor: aButton [

	^ ModernCatppuccinChrome buttonSelectedFillStyleFor: aButton in: self
]

{ #category : 'accessing' }
ModernCatppuccinMochaTheme >> catppuccinFlavor [

	^ ModernCatppuccinPalette flavorNamed: self class flavorSymbol
]

{ #category : 'border-styles-buttons' }
ModernCatppuccinMochaTheme >> checkboxButtonDisabledBorderStyleFor: aCheckboxButton [

	^ ModernThemeChrome checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernCatppuccinMochaTheme >> checkboxButtonDisabledFillStyleFor: aCheckboxButton [

	^ ModernCatppuccinChrome checkboxSwitchFillStyleSelected: false in: self for: aCheckboxButton
]

{ #category : 'border-styles-buttons' }
ModernCatppuccinMochaTheme >> checkboxButtonNormalBorderStyleFor: aCheckboxButton [

	^ ModernThemeChrome checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernCatppuccinMochaTheme >> checkboxButtonNormalFillStyleFor: aCheckboxButton [

	^ ModernCatppuccinChrome checkboxSwitchFillStyleSelected: false in: self for: aCheckboxButton
]

{ #category : 'border-styles-buttons' }
ModernCatppuccinMochaTheme >> checkboxButtonSelectedBorderStyleFor: aCheckboxButton [

	^ ModernThemeChrome checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'border-styles-buttons' }
ModernCatppuccinMochaTheme >> checkboxButtonSelectedDisabledBorderStyleFor: aCheckboxButton [

	^ ModernThemeChrome checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernCatppuccinMochaTheme >> checkboxButtonSelectedDisabledFillStyleFor: aCheckboxButton [

	^ ModernCatppuccinChrome checkboxSwitchFillStyleSelected: true in: self for: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernCatppuccinMochaTheme >> checkboxButtonSelectedFillStyleFor: aCheckboxButton [

	^ ModernCatppuccinChrome checkboxSwitchFillStyleSelected: true in: self for: aCheckboxButton
]

{ #category : 'forms' }
ModernCatppuccinMochaTheme >> checkboxMarkerForm [

	^ ModernCairoStamps emptySwitchMarkerForm
]

{ #category : 'forms' }
ModernCatppuccinMochaTheme >> checkboxSelectedFormSet [

	^ ModernCairoStamps
		  catppuccinSwitchControlFormSetSelected: true
		  flavor: self catppuccinFlavor
]

{ #category : 'forms' }
ModernCatppuccinMochaTheme >> checkboxUnselectedFormSet [

	^ ModernCairoStamps
		  catppuccinSwitchControlFormSetSelected: false
		  flavor: self catppuccinFlavor
]

{ #category : 'metrics' }
ModernCatppuccinMochaTheme >> controlCornerRadius [

	^ 8
]

{ #category : 'defaults' }
ModernCatppuccinMochaTheme >> defaultSettings [

	^ super defaultSettings
		  menuSelectionTextColor: self catppuccinFlavor text;
		  yourself
]

{ #category : 'focus' }
ModernCatppuccinMochaTheme >> focusRingColorFor: aMorph [

	^ self baseSelectionColor alpha: 0.75
]

{ #category : 'focus' }
ModernCatppuccinMochaTheme >> focusRingWidth [

	^ 2
]

{ #category : 'initialization' }
ModernCatppuccinMochaTheme >> initialize [

	super initialize.
	self rebuildPaletteForCurrentCatppuccinAccent
]

{ #category : 'testing' }
ModernCatppuccinMochaTheme >> isCatppuccinTheme [

	^ true
]

{ #category : 'accessing' }
ModernCatppuccinMochaTheme >> materialIconsColor [

	^ self catppuccinFlavor subtext1
]

{ #category : 'accessing' }
ModernCatppuccinMochaTheme >> pillTabCornerRadius [

	^ 8
]

{ #category : 'accessing' }
ModernCatppuccinMochaTheme >> pillTabFillColor [

	^ self catppuccinFlavor surface0
]

{ #category : 'fill-styles' }
ModernCatppuccinMochaTheme >> progressBarProgressFillColor [

	^ self baseSelectionColor
]

{ #category : 'forms' }
ModernCatppuccinMochaTheme >> radioButtonFormSet [

	^ ModernCairoStamps
		  catppuccinChoiceControlFormSetKind: #radio
		  selected: false
		  flavor: self catppuccinFlavor
]

{ #category : 'forms' }
ModernCatppuccinMochaTheme >> radioButtonSelectedFormSet [

	^ ModernCairoStamps
		  catppuccinChoiceControlFormSetKind: #radio
		  selected: true
		  flavor: self catppuccinFlavor
]

{ #category : 'accessing' }
ModernCatppuccinMochaTheme >> rebuildPaletteForCurrentCatppuccinAccent [

	| configurator |
	configurator := ModernCatppuccinDarkColorConfigurator flavor: self catppuccinFlavor.
	settings menuSelectionTextColor: self catppuccinFlavor text.
	colorPalette := UIThemePalette new
		                colorConfigurator: configurator;
		                themeSettings: settings;
		                yourself.
	formSets := Dictionary new
]

{ #category : 'fill-styles-scrollbars' }
ModernCatppuccinMochaTheme >> scrollbarMouseOverBarThumbFillStyleFor: aScrollbar [

	^ ModernCatppuccinChrome scrollbarMouseOverBarThumbFillStyleIn: self
]

{ #category : 'fill-styles-scrollbars' }
ModernCatppuccinMochaTheme >> scrollbarMouseOverThumbFillStyleFor: aScrollbar [

	^ ModernCatppuccinChrome scrollbarMouseOverThumbFillStyleIn: self
]

{ #category : 'fill-styles-scrollbars' }
ModernCatppuccinMochaTheme >> scrollbarNormalThumbFillStyleFor: aScrollbar [

	^ ModernCatppuccinChrome scrollbarNormalThumbFillStyleIn: self
]

{ #category : 'accessing' }
ModernCatppuccinMochaTheme >> shStyleTableName [

	^ #modernCatppuccinMochaStyleTable
]

{ #category : 'accessing' }
ModernCatppuccinMochaTheme >> stampCacheThemeKey [

	^ self catppuccinFlavor stampCacheThemeKey
]

{ #category : 'fill-styles' }
ModernCatppuccinMochaTheme >> tabLabelSelectedFillStyleFor: aTabLabel [

	^ ModernCatppuccinChrome tabLabelSelectedFillStyleIn: self
]

{ #category : 'border-styles' }
ModernCatppuccinMochaTheme >> tabPanelBorderStyleFor: aTabGroup [

	^ ModernCatppuccinChrome tabPanelBorderStyleFor: aTabGroup in: self
]

{ #category : 'border-styles-taskbar' }
ModernCatppuccinMochaTheme >> taskbarItemMouseOverBorderStyleFor: aButton [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-taskbar' }
ModernCatppuccinMochaTheme >> taskbarItemMouseOverFillStyleFor: aButton [

	^ ModernCatppuccinChrome taskbarItemMouseOverFillStyleIn: self
]

{ #category : 'border-styles-taskbar' }
ModernCatppuccinMochaTheme >> taskbarItemSelectedBorderStyleFor: aButton [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-taskbar' }
ModernCatppuccinMochaTheme >> taskbarItemSelectedFillStyleFor: aButton [

	^ ModernCatppuccinChrome taskbarItemSelectedFillStyleIn: self
]

{ #category : 'testing' }
ModernCatppuccinMochaTheme >> usesPillTabs [

	^ true
]

{ #category : 'fill-styles' }
ModernCatppuccinMochaTheme >> windowActiveTitleFillStyleFor: aWindow [

	^ ModernCatppuccinChrome windowActiveTitleFillStyleIn: self
]

{ #category : 'forms' }
ModernCatppuccinMochaTheme >> windowCloseFormSet [

	^ ModernCairoStamps
		  catppuccinWindowControlFormSetKind: #close
		  state: #normal
		  flavor: self catppuccinFlavor
]

{ #category : 'forms' }
ModernCatppuccinMochaTheme >> windowCloseOverFormSet [

	^ ModernCairoStamps
		  catppuccinWindowControlFormSetKind: #close
		  state: #over
		  flavor: self catppuccinFlavor
]

{ #category : 'forms' }
ModernCatppuccinMochaTheme >> windowClosePassiveFormSet [

	^ ModernCairoStamps
		  catppuccinWindowControlFormSetKind: #close
		  state: #passive
		  flavor: self catppuccinFlavor
]

{ #category : 'metrics' }
ModernCatppuccinMochaTheme >> windowCornerRadiusFor: aMorph [

	aMorph isSystemWindow ifTrue: [ ^ 12 ].
	^ 8
]

{ #category : 'fill-styles' }
ModernCatppuccinMochaTheme >> windowInactiveFillStyleFor: aWindow [

	^ SolidFillStyle color: self catppuccinFlavor crust
]

{ #category : 'fill-styles' }
ModernCatppuccinMochaTheme >> windowInactiveTitleFillStyleFor: aWindow [

	^ ModernCatppuccinChrome windowInactiveTitleFillStyleIn: self
]

{ #category : 'forms' }
ModernCatppuccinMochaTheme >> windowMaximizeFormSet [

	^ ModernCairoStamps
		  catppuccinWindowControlFormSetKind: #maximize
		  state: #normal
		  flavor: self catppuccinFlavor
]

{ #category : 'forms' }
ModernCatppuccinMochaTheme >> windowMaximizeOverFormSet [

	^ ModernCairoStamps
		  catppuccinWindowControlFormSetKind: #maximize
		  state: #over
		  flavor: self catppuccinFlavor
]

{ #category : 'forms' }
ModernCatppuccinMochaTheme >> windowMaximizePassiveFormSet [

	^ ModernCairoStamps
		  catppuccinWindowControlFormSetKind: #maximize
		  state: #passive
		  flavor: self catppuccinFlavor
]

{ #category : 'forms' }
ModernCatppuccinMochaTheme >> windowMenuFormSet [

	^ ModernCairoStamps
		  catppuccinWindowControlFormSetKind: #menu
		  state: #normal
		  flavor: self catppuccinFlavor
]

{ #category : 'forms' }
ModernCatppuccinMochaTheme >> windowMenuPassiveFormSet [

	^ ModernCairoStamps
		  catppuccinWindowControlFormSetKind: #menu
		  state: #passive
		  flavor: self catppuccinFlavor
]

{ #category : 'forms' }
ModernCatppuccinMochaTheme >> windowMinimizeFormSet [

	^ ModernCairoStamps
		  catppuccinWindowControlFormSetKind: #minimize
		  state: #normal
		  flavor: self catppuccinFlavor
]

{ #category : 'forms' }
ModernCatppuccinMochaTheme >> windowMinimizeOverFormSet [

	^ ModernCairoStamps
		  catppuccinWindowControlFormSetKind: #minimize
		  state: #over
		  flavor: self catppuccinFlavor
]

{ #category : 'forms' }
ModernCatppuccinMochaTheme >> windowMinimizePassiveFormSet [

	^ ModernCairoStamps
		  catppuccinWindowControlFormSetKind: #minimize
		  state: #passive
		  flavor: self catppuccinFlavor
]
