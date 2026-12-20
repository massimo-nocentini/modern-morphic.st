"
I test `ModernMorphic-Material3` (`ModernMaterial3LightTheme`, `ModernMaterial3LightColorConfigurator`, Google Material 3 Shout style table, `ModernHeaderBarFillStyle`, full-pill 14 px buttons, Material 3 Switch with outlined OFF track and checkmark ON thumb, M3 ring-and-dot radio buttons, 3 px inset primary tab indicator, shadow-free 16 px window borders, Google Sans pairing when available, and live theme switching / uninstall).
"
Class {
	#name : 'ModernMaterial3ThemeTest',
	#superclass : 'TestCase',
	#instVars : [
		'savedThemeClass',
		'savedWasInstalled',
		'savedPreviousThemeClass',
		'savedPreviousFonts',
		'savedPreviousFontsInUse',
		'savedFontsInUse',
		'savedUseNoto',
		'savedUseMaterialIcons',
		'savedUseCairo',
		'savedFonts',
		'savedOverrideGroups',
		'savedWantedGroups'
	],
	#category : 'ModernMorphic-Material3-Tests',
	#package : 'ModernMorphic-Material3-Tests'
}

{ #category : 'running' }
ModernMaterial3ThemeTest >> defaultTimeLimit [

	^ 2 minutes
]

{ #category : 'running' }
ModernMaterial3ThemeTest >> setUp [

	super setUp.
	savedThemeClass := UITheme current class.
	savedWasInstalled := ModernMorphic instVarNamed: #installed.
	savedPreviousThemeClass := ModernMorphic instVarNamed: #previousThemeClass.
	savedPreviousFonts := ModernMorphic instVarNamed: #previousFonts.
	savedPreviousFontsInUse := ModernMorphic instVarNamed: #previousFontsInUse.
	savedFontsInUse := (Smalltalk globals at: #FontsFamilySet ifAbsent: [ nil ])
		                   ifNotNil: [ :sets | sets inUse ].
	savedUseNoto := ModernMorphic useNotoFonts.
	savedUseMaterialIcons := ModernMorphic useMaterialIcons.
	savedUseCairo := ModernMorphic useCairoStamps.
	ModernMorphic instVarNamed: #useMaterialIcons put: false.
	savedFonts := ModernMorphic captureStandardFonts.
	savedOverrideGroups := ModernMorphic overridesClass
		                       ifNil: [ #(  ) ]
		                       ifNotNil: [ :ov | ov installedGroups ].
	savedWantedGroups := ModernMorphic overridesClass
		                     ifNil: [ #(  ) ]
		                     ifNotNil: [ :ov | ov wantedGroups ]
]

{ #category : 'running' }
ModernMaterial3ThemeTest >> tearDown [

	ModernMorphic instVarNamed: #useNotoFonts put: savedUseNoto.
	ModernMorphic instVarNamed: #useMaterialIcons put: false.
	ModernMorphic instVarNamed: #useCairoStamps put: savedUseCairo.
	savedWasInstalled == true
		ifTrue: [
			(ModernMorphic isModernThemeClass: savedThemeClass)
				ifTrue: [ ModernMorphic activateThemeClass: savedThemeClass ]
				ifFalse: [ ModernMorphic installLight ] ]
		ifFalse: [
			ModernMorphic uninstall.
			UITheme current class == savedThemeClass ifFalse: [
				savedThemeClass beCurrent ] ].
	ModernMorphic instVarNamed: #useMaterialIcons put: savedUseMaterialIcons.
	ModernMorphic overridesClass ifNotNil: [ :ov |
		savedOverrideGroups isEmpty
			ifTrue: [ ov uninstall ]
			ifFalse: [
				ov uninstall.
				ov install: savedOverrideGroups ].
		ov wantedGroups: savedWantedGroups ].
	(Smalltalk globals at: #FontsFamilySet ifAbsent: [ nil ]) ifNotNil: [ :sets |
		sets isFreeTypeAvailable ifTrue: [
			savedFontsInUse
				ifNil: [ sets restorePharoDefaults ]
				ifNotNil: [ :set | set useAsDefault ] ] ].
	savedFonts do: [ :assoc |
		StandardFonts perform: assoc key with: assoc value ].
	ModernMorphic instVarNamed: #installed put: savedWasInstalled.
	ModernMorphic instVarNamed: #previousThemeClass put: savedPreviousThemeClass.
	ModernMorphic instVarNamed: #previousFonts put: savedPreviousFonts.
	ModernMorphic instVarNamed: #previousFontsInUse put: savedPreviousFontsInUse.
	ModernCairoStamps flushCache.
	ModernIconScaleRegistry reset.
	super tearDown
]

{ #category : 'tests' }
ModernMaterial3ThemeTest >> testMaterial3LightPaletteContrastChromeAndUninstall [

	| theme win btn tabFill tabBorder focus cb |
	ModernMorphic installMaterial3Light.
	theme := UITheme current.
	self assert: (theme isKindOf: ModernMaterial3LightTheme).
	self assert: ModernMorphic isMaterial3Light.
	self deny: ModernMorphic isLight.
	self deny: ModernMorphic isDark.
	self assert: ModernMorphic currentMode equals: #material3Light.
	self assert: (ModernMorphic availableThemeClasses includes: ModernMaterial3LightTheme).
	self assert: theme isMaterial3Theme.
	self deny: theme usesPillTabs.
	self assert: theme activeTabIndicatorHeight equals: 3.
	self assert: theme activeTabIndicatorInset equals: 8.
	self assert: theme shStyleTableName equals: #modernMaterial3LightStyleTable.
	self assert: (SHRBTextStyler respondsTo: #modernMaterial3LightStyleTable).

	"WCAG AAA primary text contrast, AAA muted text contrast, and AAA container selection contrast"
	self assert: (ModernMorphic contrastRatioBetween: theme textColor and: theme backgroundColor) >= 15.0.
	self assert: (ModernMorphic contrastRatioBetween: theme textColor and: theme windowColor) >= 13.0.
	self assert: (ModernMorphic contrastRatioBetween: theme colorConfigurator mutedTextColor and: theme backgroundColor) >= 7.0.
	self assert: (ModernMorphic contrastRatioBetween: theme textColor and: theme selectionColor) >= 11.0.
	self assert: theme baseSelectionColor equals: (Color fromHexString: '0B57D0').

	"If GoogleSans is loaded and FreeType is available, Material 3 pairs with Google Sans"
	(Smalltalk globals at: #GoogleSans ifAbsent: [ nil ]) ifNotNil: [ :gs |
		gs isFreeTypeAvailable ifTrue: [
			self assert: StandardFonts defaultFont familyName equals: 'Google Sans'.
			self assert: StandardFonts codeFont familyName equals: 'Google Sans Code' ] ].

	"Material 3 16 px window corners with crisp Outline Variant border and zero outer drop shadow/halo"
	win := SystemWindow labelled: 'Material 3 Test'.
	[
	win bounds: (40 @ 40 extent: 320 @ 220).
	theme
		configureWindowBorderFor: win;
		configureWindowDropShadowFor: win.
	self assert: (ModernCornerRounder logicalCornerRadiusFor: win) equals: 16.
	self deny: win hasDropShadow.
	self assert: ((theme windowActiveTitleFillStyleFor: win) isKindOf: ModernHeaderBarFillStyle).
	self assert: ((theme windowInactiveTitleFillStyleFor: win) isKindOf: ModernHeaderBarFillStyle).
	self assert: theme checkboxMarkerForm extent equals: 28 @ 16.
	self assert: theme checkboxSelectedFormSet extent equals: 28 @ 16.
	self assert: theme radioButtonMarkerForm extent equals: 16 @ 16.
	"CheckboxMorph preserves full 28x16 Material 3 Switch extent"
	cb := CheckboxMorph new label: 'Material Switch'; yourself.
	self assert: cb buttonMorph extent equals: 28 @ 16.
	cb buttonMorph selected: true.
	self assert: cb buttonMorph extent equals: 28 @ 16.

	"Material 3 full-pill (14 px) borderless Filled Tonal buttons"
	btn := PluggableButtonMorph new.
	self assert: ((theme buttonNormalFillStyleFor: btn) isKindOf: ModernRoundedFillStyle).
	self assert: (theme buttonNormalFillStyleFor: btn) cornerRadius equals: 14.
	self assert: (theme buttonNormalFillStyleFor: btn) borderWidth equals: 0.

	tabFill := theme tabLabelSelectedFillStyleFor: nil.
	self assert: (tabFill isKindOf: ModernRoundedFillStyle).
	self assert: tabFill cornerRadius equals: 8.

	tabBorder := theme tabPanelBorderStyleFor: TabGroupMorph new.
	self assert: tabBorder drawsAccentUnderline.
	self assert: tabBorder accentHeight equals: 3.
	self assert: tabBorder accentInset equals: 8.

	focus := theme newFocusIndicatorMorphFor: btn.
	self assert: (focus isKindOf: ModernFocusIndicatorMorph).
	self assert: focus isRounded.
	self assert: focus fillStyle borderWidth equals: 2.
	self assert: focus fillStyle cornerRadius equals: 12.

	self assert: ModernMorphic verify isEmpty ]
		ensure: [ win delete ].

	"Live mode switching across Material 3 -> Light -> Material 3 -> toggleTheme Dark -> Material 3 -> Uninstall"
	ModernMorphic currentMode: #light.
	self assert: ModernMorphic isLight.
	ModernMorphic currentMode: #material3Light.
	self assert: ModernMorphic isMaterial3Light.
	ModernMorphic toggleTheme.
	self assert: ModernMorphic isDark.
	ModernMorphic toggleTheme.
	self assert: ModernMorphic isMaterial3Light.

	ModernMorphic instVarNamed: #previousThemeClass put: nil.
	ModernMorphic uninstall.
	self deny: (ModernMorphic isModernThemeClass: UITheme current class).
	self assert: UITheme current class equals: PharoLightTheme
]
