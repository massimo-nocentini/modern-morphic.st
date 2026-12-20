"
I test `ModernMorphic-GTK` (`ModernAdwaitaLightTheme`, `ModernAdwaitaLightColorConfigurator`, GNOME Builder Shout style table, `ModernHeaderBarFillStyle`, GTK4 `GtkSwitch` pill toggles, filled-dot radio buttons, circular HeaderBar pills, crisp shadow-free 12 px window borders, and clean live theme switching / uninstall).
"
Class {
	#name : 'ModernGTKThemeTest',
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
	#category : 'ModernMorphic-GTK-Tests',
	#package : 'ModernMorphic-GTK-Tests'
}

{ #category : 'running' }
ModernGTKThemeTest >> defaultTimeLimit [

	^ 2 minutes
]

{ #category : 'running' }
ModernGTKThemeTest >> setUp [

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
ModernGTKThemeTest >> tearDown [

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
ModernGTKThemeTest >> testAdwaitaLightPaletteContrastChromeAndUninstall [

	| theme win btn tabFill tabBorder focus cb |
	ModernMorphic installAdwaitaLight.
	theme := UITheme current.
	self assert: (theme isKindOf: ModernAdwaitaLightTheme).
	self assert: ModernMorphic isAdwaitaLight.
	self deny: ModernMorphic isLight.
	self deny: ModernMorphic isDark.
	self assert: ModernMorphic currentMode equals: #adwaitaLight.
	self assert: (ModernMorphic availableThemeClasses includes: ModernAdwaitaLightTheme).
	self assert: theme isAdwaitaTheme.
	self assert: theme usesPillTabs.
	self assert: theme shStyleTableName equals: #modernAdwaitaLightStyleTable.
	self assert: (SHRBTextStyler respondsTo: #modernAdwaitaLightStyleTable).

	"WCAG AAA primary text contrast and AA muted text contrast"
	self assert: (ModernMorphic contrastRatioBetween: theme textColor and: theme backgroundColor) >= 12.0.
	self assert: (ModernMorphic contrastRatioBetween: theme textColor and: theme windowColor) >= 12.0.
	self assert: (ModernMorphic contrastRatioBetween: theme colorConfigurator mutedTextColor and: theme backgroundColor) >= 4.5.
	self assert: (ModernMorphic contrastRatioBetween: theme textColor and: theme selectionColor) >= 10.0.
	self assert: theme baseSelectionColor equals: (Color fromHexString: '3584E4').

	"GTK4 / Libadwaita 12 px window corners with crisp hairline border (no outer drop-shadow halo), 6 px borderless tinted buttons, pill tabs, 2 px focus ring"
	win := SystemWindow labelled: 'Adwaita Test'.
	[
	win bounds: (40 @ 40 extent: 320 @ 220).
	theme
		configureWindowBorderFor: win;
		configureWindowDropShadowFor: win.
	self assert: (ModernCornerRounder logicalCornerRadiusFor: win) equals: 12.
	self deny: win hasDropShadow.
	self assert: ((theme windowActiveTitleFillStyleFor: win) isKindOf: ModernHeaderBarFillStyle).
	self assert: ((theme windowInactiveTitleFillStyleFor: win) isKindOf: ModernHeaderBarFillStyle).
	self assert: theme checkboxMarkerForm extent equals: 28 @ 16.
	self assert: theme checkboxSelectedFormSet extent equals: 28 @ 16.
	self assert: theme radioButtonMarkerForm extent equals: 16 @ 16.
	"CheckboxMorph preserves full 28x16 GtkSwitch extent without clamping to 16x16 or overlapping label"
	cb := CheckboxMorph new label: 'Switch Test'; yourself.
	self assert: cb buttonMorph extent equals: 28 @ 16.
	cb buttonMorph selected: true.
	self assert: cb buttonMorph extent equals: 28 @ 16.

	btn := PluggableButtonMorph new.
	self assert: ((theme buttonNormalFillStyleFor: btn) isKindOf: ModernRoundedFillStyle).
	self assert: (theme buttonNormalFillStyleFor: btn) cornerRadius equals: 6.
	self assert: (theme buttonNormalFillStyleFor: btn) borderWidth equals: 0.

	tabFill := theme tabLabelSelectedFillStyleFor: nil.
	self assert: (tabFill isKindOf: ModernRoundedFillStyle).
	self assert: tabFill cornerRadius equals: 6.

	tabBorder := theme tabPanelBorderStyleFor: TabGroupMorph new.
	self deny: tabBorder drawsAccentUnderline.

	focus := theme newFocusIndicatorMorphFor: btn.
	self assert: (focus isKindOf: ModernFocusIndicatorMorph).
	self assert: focus isRounded.
	self assert: focus fillStyle borderWidth equals: 2.
	self assert: focus fillStyle cornerRadius equals: 6.

	self assert: ModernMorphic verify isEmpty ]
		ensure: [ win delete ].

	"toggleTheme round-trips GTK Adwaita Light -> Modern Dark -> GTK Adwaita Light"
	ModernMorphic toggleTheme.
	self assert: ModernMorphic isDark.
	ModernMorphic toggleTheme.
	self assert: ModernMorphic isAdwaitaLight.

	"Uninstall restores stock PharoLightTheme cleanly even without a recorded previousThemeClass"
	ModernMorphic instVarNamed: #previousThemeClass put: nil.
	ModernMorphic uninstall.
	self deny: (ModernMorphic isModernThemeClass: UITheme current class).
	self assert: UITheme current class equals: PharoLightTheme
]
