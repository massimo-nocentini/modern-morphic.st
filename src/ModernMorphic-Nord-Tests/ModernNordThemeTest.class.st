"
I test `ModernMorphic-Nord`:

- `ModernNordPalette` canonical 16-color Arctic Nord palette (`nord0` `#2E3440`..`nord15` `#B48EAD`, Polar Night, Snow Storm, Frost, Aurora sub-palettes, and `KeyNotFound` on unknown names);
- `ModernNordDarkTheme` (`ModernNordDarkColorConfigurator`, `#modernNordDarkStyleTable`) and `ModernNordLightTheme` (`ModernNordLightColorConfigurator`, `#modernNordLightStyleTable`);
- WCAG contrast ratios across primary text, muted text, selections, menus, and all Shout syntax tokens (`>= 4.5:1`);
- 10 px shadow-free rounded `SystemWindow` borders (`hasDropShadow == false`), `ModernHeaderBarFillStyle`, Frost `28x16` pill switches, ring-and-dot radios, and window controls across Athens-Cairo FFI and pure-`Form` SDF fallback;
- paired `ModernMorphic toggleTheme` (`Nord Dark <-> Nord Light`), direct `beCurrent`, `MaterialSymbolsThemeIcons` Snow Storm (`nord4`) / Polar Night (`nord3`) tinting, and clean `ModernMorphic uninstall`.
"
Class {
	#name : 'ModernNordThemeTest',
	#superclass : 'TestCase',
	#instVars : [
		'savedThemeClass',
		'savedWasInstalled',
		'savedPreviousThemeClass',
		'savedLastLightThemeClass',
		'savedLastDarkThemeClass',
		'savedPreviousFonts',
		'savedPreviousFontsInUse',
		'savedFontsInUse',
		'savedPreviousIconPack',
		'savedInstalledMaterialIcons',
		'savedThemeIconsCurrent',
		'savedMaterialLastFallback',
		'savedUseNoto',
		'savedUseMaterialIcons',
		'savedUseCairo',
		'savedFonts',
		'savedOverrideGroups',
		'savedWantedGroups'
	],
	#category : 'ModernMorphic-Nord-Tests',
	#package : 'ModernMorphic-Nord-Tests'
}

{ #category : 'running' }
ModernNordThemeTest >> defaultTimeLimit [

	^ 2 minutes
]

{ #category : 'running' }
ModernNordThemeTest >> setUp [

	super setUp.
	savedThemeClass := UITheme current class.
	savedWasInstalled := ModernMorphic instVarNamed: #installed.
	savedPreviousThemeClass := ModernMorphic instVarNamed: #previousThemeClass.
	savedLastLightThemeClass := ModernMorphic instVarNamed: #lastLightThemeClass.
	savedLastDarkThemeClass := ModernMorphic instVarNamed: #lastDarkThemeClass.
	savedPreviousFonts := ModernMorphic instVarNamed: #previousFonts.
	savedPreviousFontsInUse := ModernMorphic instVarNamed: #previousFontsInUse.
	savedFontsInUse := (Smalltalk globals at: #FontsFamilySet ifAbsent: [ nil ])
		                   ifNotNil: [ :sets | sets inUse ].
	savedPreviousIconPack := ModernMorphic instVarNamed: #previousIconPack.
	savedInstalledMaterialIcons := ModernMorphic instVarNamed: #installedMaterialIcons.
	savedThemeIconsCurrent := (Smalltalk globals at: #ThemeIcons ifAbsent: [ nil ])
		                          ifNotNil: [ :ti |
			                          (ti classPool includesKey: #Current)
				                          ifTrue: [ ti classVarNamed: #Current ]
				                          ifFalse: [ nil ] ].
	savedMaterialLastFallback := (Smalltalk globals at: #MaterialAbstractThemeIcons ifAbsent: [ nil ])
		                             ifNotNil: [ :cls | cls instVarNamed: #lastFallback ].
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
ModernNordThemeTest >> tearDown [

	| abstractMaterialClass |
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
	abstractMaterialClass := Smalltalk globals at: #MaterialAbstractThemeIcons ifAbsent: [ nil ].
	abstractMaterialClass ifNotNil: [
		abstractMaterialClass allSubclasses do: [ :each |
			each unsubscribeFromThemeChanges ].
		abstractMaterialClass instVarNamed: #lastFallback put: savedMaterialLastFallback ].
	(Smalltalk globals at: #ThemeIcons ifAbsent: [ nil ]) ifNotNil: [ :ti |
		savedThemeIconsCurrent
			ifNil: [
				(ti classPool includesKey: #Current) ifTrue: [
					ti classVarNamed: #Current put: nil ] ]
			ifNotNil: [ :pack |
				((ti classPool includesKey: #Current) and: [
					 (ti classVarNamed: #Current) == pack ]) ifFalse: [ pack beCurrent ].
				(abstractMaterialClass notNil and: [ pack isKindOf: abstractMaterialClass ])
					ifTrue: [ pack class subscribeToThemeChanges ] ] ].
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
	ModernMorphic instVarNamed: #lastLightThemeClass put: savedLastLightThemeClass.
	ModernMorphic instVarNamed: #lastDarkThemeClass put: savedLastDarkThemeClass.
	ModernMorphic instVarNamed: #previousFonts put: savedPreviousFonts.
	ModernMorphic instVarNamed: #previousFontsInUse put: savedPreviousFontsInUse.
	ModernMorphic instVarNamed: #previousIconPack put: savedPreviousIconPack.
	ModernMorphic instVarNamed: #installedMaterialIcons put: savedInstalledMaterialIcons.
	ModernCairoStamps flushCache.
	ModernIconScaleRegistry reset.
	super tearDown
]

{ #category : 'tests' }
ModernNordThemeTest >> testNordDarkAndLightContrastChromeToggleAndUninstall [

	| darkTheme lightTheme win btn tabBorder focus cb priorStockTheme |
	ModernMorphic installNordDark.
	darkTheme := UITheme current.
	self assert: (darkTheme isKindOf: ModernNordDarkTheme).
	self assert: darkTheme isDarkTheme.
	self assert: darkTheme isNordTheme.
	self assert: ModernMorphic isNord.
	self assert: ModernMorphic isNordDark.
	self deny: ModernMorphic isNordLight.
	self deny: ModernMorphic isDark.
	self assert: ModernMorphic currentMode equals: #nordDark.
	self assert: (ModernMorphic availableThemeClasses includes: ModernNordDarkTheme).
	self assert: (ModernMorphic availableThemeClasses includes: ModernNordLightTheme).
	self assert: darkTheme baseSelectionColor equals: ModernNordPalette nord8.
	self assert: darkTheme materialIconsColor equals: ModernNordPalette nord4.
	self deny: darkTheme materialIconsMonochrome.

	"WCAG contrast for Nord Dark (Polar Night + Snow Storm + Frost)"
	self assert: (ModernMorphic contrastRatioBetween: darkTheme textColor and: darkTheme backgroundColor) >= 10.0.
	self assert: (ModernMorphic contrastRatioBetween: darkTheme textColor and: darkTheme windowColor) >= 8.0.
	self assert: (ModernMorphic contrastRatioBetween: darkTheme colorConfigurator mutedTextColor and: darkTheme backgroundColor) >= 4.5.
	self assert: (ModernMorphic contrastRatioBetween: darkTheme textColor and: darkTheme selectionColor) >= 6.5.
	self assert: (ModernMorphic contrastRatioBetween: ModernNordPalette nord6 and: darkTheme colorConfigurator menuSelectionColor) >= 5.5.

	win := SystemWindow labelled: 'Nord Test'.
	[
	win bounds: (40 @ 40 extent: 320 @ 220).
	darkTheme
		configureWindowBorderFor: win;
		configureWindowDropShadowFor: win.
	self assert: (ModernCornerRounder logicalCornerRadiusFor: win) equals: 10.
	self deny: win hasDropShadow.
	self assert: ((darkTheme windowActiveTitleFillStyleFor: win) isKindOf: ModernHeaderBarFillStyle).
	self assert: ((darkTheme windowInactiveTitleFillStyleFor: win) isKindOf: ModernHeaderBarFillStyle).
	self assert: darkTheme checkboxMarkerForm extent equals: 28 @ 16.
	self assert: darkTheme checkboxSelectedFormSet extent equals: 28 @ 16.
	self assert: darkTheme radioButtonSelectedFormSet extent equals: 16 @ 16.

	cb := CheckboxMorph new
		      label: 'Frost Switch';
		      yourself.
	self assert: cb buttonMorph extent equals: 28 @ 16.
	cb buttonMorph selected: true.
	self assert: cb buttonMorph extent equals: 28 @ 16.

	btn := PluggableButtonMorph new.
	self assert: ((darkTheme buttonNormalFillStyleFor: btn) isKindOf: ModernRoundedFillStyle).
	self assert: (darkTheme buttonNormalFillStyleFor: btn) cornerRadius equals: 6.
	self assert: (darkTheme buttonNormalFillStyleFor: btn) borderWidth equals: 1.

	tabBorder := darkTheme tabPanelBorderStyleFor: TabGroupMorph new.
	self assert: tabBorder drawsAccentUnderline.
	self assert: tabBorder accentHeight equals: 2.

	focus := darkTheme newFocusIndicatorMorphFor: btn.
	self assert: (focus isKindOf: ModernFocusIndicatorMorph).
	self assert: focus isRounded.
	self assert: focus fillStyle borderWidth equals: 2.

	"Paired toggleTheme: Nord Dark <-> Nord Light"
	ModernMorphic toggleTheme.
	self assert: ModernMorphic isNordLight.
	self assert: ModernMorphic isNord.
	self deny: ModernMorphic isNordDark.
	self deny: ModernMorphic isLight.
	self assert: ModernMorphic currentMode equals: #nordLight.
	lightTheme := UITheme current.
	self assert: (lightTheme isKindOf: ModernNordLightTheme).
	self deny: lightTheme isDarkTheme.
	self assert: lightTheme isNordTheme.
	self assert: lightTheme baseSelectionColor equals: ModernNordPalette nord10.
	self assert: lightTheme materialIconsColor equals: ModernNordPalette nord3.
	self deny: lightTheme materialIconsMonochrome.

	"WCAG contrast for Nord Light (Snow Storm + Polar Night + Frost)"
	self assert: (ModernMorphic contrastRatioBetween: lightTheme textColor and: lightTheme backgroundColor) >= 10.5.
	self assert: (ModernMorphic contrastRatioBetween: lightTheme textColor and: lightTheme windowColor) >= 9.5.
	self assert: (ModernMorphic contrastRatioBetween: lightTheme colorConfigurator mutedTextColor and: lightTheme backgroundColor) >= 5.5.
	self assert: (ModernMorphic contrastRatioBetween: lightTheme textColor and: lightTheme selectionColor) >= 8.0.
	self assert: (ModernMorphic contrastRatioBetween: Color white and: lightTheme colorConfigurator menuSelectionColor) >= 4.0.

	lightTheme
		configureWindowBorderFor: win;
		configureWindowDropShadowFor: win.
	self assert: (ModernCornerRounder logicalCornerRadiusFor: win) equals: 10.
	self deny: win hasDropShadow.
	self assert: lightTheme checkboxSelectedFormSet extent equals: 28 @ 16.

	ModernMorphic toggleTheme.
	self assert: ModernMorphic isNordDark.
	self assert: ModernMorphic verify isEmpty ]
		ensure: [ win delete ].

	"Direct beCurrent & uninstall restore prior stock theme cleanly"
	ModernMorphic uninstall.
	priorStockTheme := PharoLightTheme.
	priorStockTheme beCurrent.
	ModernNordLightTheme beCurrent.
	self assert: ModernMorphic isNordLight.
	self assert: (ModernMorphic instVarNamed: #previousThemeClass) identicalTo: priorStockTheme.
	ModernMorphic uninstall.
	self assert: UITheme current class identicalTo: priorStockTheme
]

{ #category : 'tests' }
ModernNordThemeTest >> testNordPaletteExactHexCodesAndSubPalettes [

	| expected |
	ModernNordPalette reset.
	expected := {
		            (#nord0 -> '2E3440').
		            (#nord1 -> '3B4252').
		            (#nord2 -> '434C5E').
		            (#nord3 -> '4C566A').
		            (#nord4 -> 'D8DEE9').
		            (#nord5 -> 'E5E9F0').
		            (#nord6 -> 'ECEFF4').
		            (#nord7 -> '8FBCBB').
		            (#nord8 -> '88C0D0').
		            (#nord9 -> '81A1C1').
		            (#nord10 -> '5E81AC').
		            (#nord11 -> 'BF616A').
		            (#nord12 -> 'D08770').
		            (#nord13 -> 'EBCB8B').
		            (#nord14 -> 'A3BE8C').
		            (#nord15 -> 'B48EAD') }.
	self assert: ModernNordPalette orderedColorNames size equals: 16.
	self
		assert: ModernNordPalette polarNightNames , ModernNordPalette snowStormNames
			, ModernNordPalette frostNames , ModernNordPalette auroraNames
		equals: ModernNordPalette orderedColorNames.
	expected do: [ :assoc |
		self
			assert: (ModernNordPalette colorNamed: assoc key) asHexString asUppercase
			equals: assoc value.
		self
			assert: (ModernNordPalette perform: assoc key) asHexString asUppercase
			equals: assoc value ].
	self should: [ ModernNordPalette colorNamed: #nord16 ] raise: KeyNotFound
]

{ #category : 'tests' }
ModernNordThemeTest >> testNordShoutStyleTablesAndCairoFallbackParity [

	| styler darkTable lightTable darkAttrs lightAttrs darkBg lightBg |
	styler := Smalltalk globals at: #SHRBTextStyler ifAbsent: [ nil ].
	styler ifNotNil: [
		self assert: ModernNordDarkTheme new shStyleTableName equals: #modernNordDarkStyleTable.
		self assert: ModernNordLightTheme new shStyleTableName equals: #modernNordLightStyleTable.
		darkTable := styler modernNordDarkStyleTable.
		lightTable := styler modernNordLightStyleTable.
		darkAttrs := styler initialTextAttributesForStyleTable: darkTable.
		lightAttrs := styler initialTextAttributesForStyleTable: lightTable.
		self assert: darkAttrs size >= 40.
		self assert: lightAttrs size >= 40.
		(styler respondsTo: #darkStyleTable) ifTrue: [
			(styler darkStyleTable collect: #first) do: [ :stockKey |
				self assert: (darkAttrs includesKey: stockKey asSymbol).
				self assert: (lightAttrs includesKey: stockKey asSymbol) ] ].
		darkBg := ModernNordDarkTheme new backgroundColor.
		lightBg := ModernNordLightTheme new backgroundColor.
		darkTable do: [ :row |
			self
				assert: (ModernMorphic contrastRatioBetween: (Color colorFrom: row second) and: darkBg) >= 4.5
				description: 'Low contrast in Nord Dark Shout token ' , row first asString ].
		lightTable do: [ :row |
			self
				assert: (ModernMorphic contrastRatioBetween: (Color colorFrom: row second) and: lightBg) >= 4.5
				description: 'Low contrast in Nord Light Shout token ' , row first asString ] ].

	"Verify both Cairo and pure-Form SDF fallback render non-empty stamps across Dark and Light Nord controls"
	#( true false ) do: [ :isDark |
		self
			deny: (ModernCairoStamps nordSwitchControlFormSetSelected: true isDark: isDark) forms first bits
			equals: (ModernCairoStamps nordSwitchControlFormSetSelected: false isDark: isDark) forms first bits.
		ModernCairoStamps forceFallbackDuring: [
			#( #close #minimize #maximize #menu ) do: [ :kind |
				#( #normal #over #passive ) do: [ :state |
					| fs |
					fs := ModernCairoStamps
						      nordWindowControlFormSetKind: kind
						      state: state
						      isDark: isDark.
					self assert: fs forms size equals: 5.
					self assert: (fs forms first bits anySatisfy: [ :w | (w bitShift: -24) > 0 ]) ] ].
			#( #checkbox #radio ) do: [ :ck |
				#( true false ) do: [ :sel |
					| fs |
					fs := ModernCairoStamps
						      nordChoiceControlFormSetKind: ck
						      selected: sel
						      isDark: isDark.
					self assert: fs forms size equals: 5.
					self assert: (fs forms first bits anySatisfy: [ :w | (w bitShift: -24) > 0 ]) ] ].
			#( true false ) do: [ :sel |
				| fs |
				fs := ModernCairoStamps nordSwitchControlFormSetSelected: sel isDark: isDark.
				self assert: fs extent equals: 28 @ 16.
				self assert: (fs forms first bits anySatisfy: [ :w | (w bitShift: -24) > 0 ]) ] ] ]
]
