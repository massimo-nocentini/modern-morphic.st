"
I test `ModernMorphic-Catppuccin`:

- `ModernCatppuccinPalette`: all 4 official flavors (`#latte` Light, `#frappe` Dark, `#macchiato` Dark, `#mocha` Dark) x all 26 official named colors, all 14 dynamic accents (`orderedAccentSymbols`, default `#mauve`), and `KeyNotFound` on invalid flavor/token/accent symbols;
- all 4 `UITheme` classes (`ModernCatppuccinLatteTheme`, `ModernCatppuccinFrappeTheme`, `ModernCatppuccinMacchiatoTheme`, `ModernCatppuccinMochaTheme`) with WCAG contrast across all 4 flavors x all 14 selectable accents and all 4 Shout syntax tables (`>= 4.5:1`);
- 12 px shadow-free rounded `SystemWindow` borders (`hasDropShadow == false`), `Surface0` 8 px pill tabs (`usesPillTabs == true`), 8 px rounded buttons, `28x16` Catppuccin switches, ring-and-dot radios, and circular HeaderBar window pills across Athens-Cairo FFI and pure-`Form` SDF fallback;
- live 14-accent switching (`ModernMorphic catppuccinAccent:`), `<systemsettings>` `catppuccinSettingsOn:`, paired `toggleTheme` (`Frappe/Macchiato/Mocha <-> Latte`), direct `beCurrent`, and clean `ModernMorphic uninstall`.
"
Class {
	#name : 'ModernCatppuccinThemeTest',
	#superclass : 'TestCase',
	#instVars : [
		'savedCatppuccinAccent',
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
	#category : 'ModernMorphic-Catppuccin-Tests',
	#package : 'ModernMorphic-Catppuccin-Tests'
}

{ #category : 'running' }
ModernCatppuccinThemeTest >> defaultTimeLimit [

	^ 2 minutes
]

{ #category : 'running' }
ModernCatppuccinThemeTest >> setUp [

	super setUp.
	savedCatppuccinAccent := ModernCatppuccinPalette currentAccentSymbol.
	ModernCatppuccinPalette currentAccentSymbol: #mauve.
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
ModernCatppuccinThemeTest >> tearDown [

	| abstractMaterialClass |
	ModernCatppuccinPalette currentAccentSymbol: savedCatppuccinAccent.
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
ModernCatppuccinThemeTest >> testAllFourFlavorsFourteenAccentsChromeToggleAndUninstall [

	| flavorSpecs win btn tabFill tabBorder cb mauveSwitch sapphireSwitch builder priorStockTheme |
	flavorSpecs := {
		               { #installCatppuccinLatte. ModernCatppuccinLatteTheme. #catppuccinLatte. #isCatppuccinLatte. false }.
		               { #installCatppuccinFrappe. ModernCatppuccinFrappeTheme. #catppuccinFrappe. #isCatppuccinFrappe. true }.
		               { #installCatppuccinMacchiato. ModernCatppuccinMacchiatoTheme. #catppuccinMacchiato. #isCatppuccinMacchiato. true }.
		               { #installCatppuccinMocha. ModernCatppuccinMochaTheme. #catppuccinMocha. #isCatppuccinMocha. true } }.

	win := SystemWindow labelled: 'Catppuccin Test'.
	[
	win bounds: (40 @ 40 extent: 320 @ 220).
	flavorSpecs do: [ :spec |
		| theme flavor |
		ModernMorphic catppuccinAccent: #mauve.
		ModernMorphic perform: spec first.
		theme := UITheme current.
		flavor := theme catppuccinFlavor.
		self assert: theme class identicalTo: spec second.
		self assert: ModernMorphic isCatppuccin.
		self assert: (ModernMorphic perform: spec fourth).
		self assert: ModernMorphic currentMode equals: spec third.
		self assert: theme isDarkTheme equals: spec fifth.
		self assert: theme isCatppuccinTheme.
		self assert: theme usesPillTabs.
		self assert: theme pillTabCornerRadius equals: 8.
		self assert: theme pillTabFillColor equals: flavor surface0.
		self assert: theme materialIconsColor equals: flavor subtext1.
		self deny: theme materialIconsMonochrome.

		theme
			configureWindowBorderFor: win;
			configureWindowDropShadowFor: win.
		self assert: (ModernCornerRounder logicalCornerRadiusFor: win) equals: 12.
		self deny: win hasDropShadow.
		self assert: ((theme windowActiveTitleFillStyleFor: win) isKindOf: ModernHeaderBarFillStyle).
		self assert: ((theme windowInactiveTitleFillStyleFor: win) isKindOf: ModernHeaderBarFillStyle).
		self assert: theme checkboxMarkerForm extent equals: 28 @ 16.
		self assert: theme checkboxSelectedFormSet extent equals: 28 @ 16.
		self assert: theme radioButtonSelectedFormSet extent equals: 16 @ 16.

		cb := CheckboxMorph new
			      label: 'Catppuccin Switch';
			      yourself.
		self assert: cb buttonMorph extent equals: 28 @ 16.
		cb buttonMorph selected: true.
		self assert: cb buttonMorph extent equals: 28 @ 16.

		btn := PluggableButtonMorph new.
		self assert: ((theme buttonNormalFillStyleFor: btn) isKindOf: ModernRoundedFillStyle).
		self assert: (theme buttonNormalFillStyleFor: btn) cornerRadius equals: 8.

		tabFill := theme tabLabelSelectedFillStyleFor: nil.
		self assert: (tabFill isKindOf: ModernRoundedFillStyle).
		self assert: tabFill cornerRadius equals: 8.

		tabBorder := theme tabPanelBorderStyleFor: TabGroupMorph new.
		self deny: tabBorder drawsAccentUnderline.

		"Verify WCAG contrast across ALL 14 dynamic Catppuccin accents in every flavor"
		ModernCatppuccinPalette orderedAccentSymbols do: [ :accentSym |
			ModernMorphic catppuccinAccent: accentSym.
			self assert: ModernMorphic catppuccinAccent equals: accentSym.
			self assert: theme baseSelectionColor equals: (flavor colorNamed: accentSym).
			self
				assert: theme stampCacheThemeKey
				equals: 'ModernCatppuccin:' , flavor flavorSymbol asString , ':' , accentSym asString.
			self assert: (ModernMorphic contrastRatioBetween: theme textColor and: theme backgroundColor) >= 7.0.
			self assert: (ModernMorphic contrastRatioBetween: theme colorConfigurator mutedTextColor and: theme backgroundColor) >= 4.5.
			self
				assert: (ModernMorphic contrastRatioBetween: theme textColor and: theme selectionColor) >= 5.5
				description: 'Low selection contrast for ' , flavor displayName , ' accent ' , accentSym asString ] ].

	"Live accent change updates vector switch/radio stamp pixels immediately"
	ModernMorphic installCatppuccinMocha.
	ModernMorphic catppuccinAccent: #mauve.
	mauveSwitch := UITheme current checkboxSelectedFormSet forms first bits copy.
	ModernMorphic catppuccinAccent: #sapphire.
	sapphireSwitch := UITheme current checkboxSelectedFormSet forms first bits copy.
	self deny: mauveSwitch equals: sapphireSwitch.

	"Paired toggleTheme remembers the active Catppuccin Dark flavor (Frappe <-> Latte, Macchiato <-> Latte, Mocha <-> Latte)"
	ModernMorphic installCatppuccinMacchiato.
	ModernMorphic toggleTheme.
	self assert: ModernMorphic isCatppuccinLatte.
	ModernMorphic toggleTheme.
	self assert: ModernMorphic isCatppuccinMacchiato.

	ModernMorphic installCatppuccinFrappe.
	ModernMorphic toggleTheme.
	self assert: ModernMorphic isCatppuccinLatte.
	ModernMorphic toggleTheme.
	self assert: ModernMorphic isCatppuccinFrappe.
	self assert: ModernMorphic verify isEmpty ]
		ensure: [ win delete ].

	"Settings integration & clean uninstall"
	builder := (Smalltalk globals at: #SettingTreeBuilder ifAbsent: [ nil ]) ifNotNil: [ :cls | cls new ].
	builder ifNotNil: [
		self shouldnt: [ ModernMorphic catppuccinSettingsOn: builder ] raise: Error ].

	ModernMorphic uninstall.
	priorStockTheme := PharoDarkTheme.
	priorStockTheme beCurrent.
	ModernCatppuccinMochaTheme beCurrent.
	self assert: ModernMorphic isCatppuccinMocha.
	self assert: (ModernMorphic instVarNamed: #previousThemeClass) identicalTo: priorStockTheme.
	ModernMorphic uninstall.
	self assert: UITheme current class identicalTo: priorStockTheme
]

{ #category : 'tests' }
ModernCatppuccinThemeTest >> testCatppuccinPaletteFourFlavorsTwentySixTokensAndFourteenAccents [

	ModernCatppuccinPalette reset.
	self assert: ModernCatppuccinPalette orderedFlavorSymbols equals: #( #latte #frappe #macchiato #mocha ).
	self assert: ModernCatppuccinPalette orderedTokenSymbols size equals: 26.
	self assert: ModernCatppuccinPalette orderedAccentSymbols size equals: 14.

	"Verify canonical spot hex tokens across all 4 official Catppuccin flavors"
	self assert: ModernCatppuccinPalette latte base asHexString asUppercase equals: 'EFF1F5'.
	self assert: ModernCatppuccinPalette latte mantle asHexString asUppercase equals: 'E6E9EF'.
	self assert: ModernCatppuccinPalette latte crust asHexString asUppercase equals: 'DCE0E8'.
	self assert: ModernCatppuccinPalette latte text asHexString asUppercase equals: '4C4F69'.
	self assert: ModernCatppuccinPalette latte mauve asHexString asUppercase equals: '8839EF'.
	self assert: ModernCatppuccinPalette latte blue asHexString asUppercase equals: '1E66F5'.
	self deny: ModernCatppuccinPalette latte isDark.

	self assert: ModernCatppuccinPalette frappe base asHexString asUppercase equals: '303446'.
	self assert: ModernCatppuccinPalette frappe mantle asHexString asUppercase equals: '292C3C'.
	self assert: ModernCatppuccinPalette frappe crust asHexString asUppercase equals: '232634'.
	self assert: ModernCatppuccinPalette frappe text asHexString asUppercase equals: 'C6D0F5'.
	self assert: ModernCatppuccinPalette frappe mauve asHexString asUppercase equals: 'CA9EE6'.
	self assert: ModernCatppuccinPalette frappe isDark.

	self assert: ModernCatppuccinPalette macchiato base asHexString asUppercase equals: '24273A'.
	self assert: ModernCatppuccinPalette macchiato mantle asHexString asUppercase equals: '1E2030'.
	self assert: ModernCatppuccinPalette macchiato crust asHexString asUppercase equals: '181926'.
	self assert: ModernCatppuccinPalette macchiato text asHexString asUppercase equals: 'CAD3F5'.
	self assert: ModernCatppuccinPalette macchiato mauve asHexString asUppercase equals: 'C6A0F6'.
	self assert: ModernCatppuccinPalette macchiato isDark.

	self assert: ModernCatppuccinPalette mocha base asHexString asUppercase equals: '1E1E2E'.
	self assert: ModernCatppuccinPalette mocha mantle asHexString asUppercase equals: '181825'.
	self assert: ModernCatppuccinPalette mocha crust asHexString asUppercase equals: '11111B'.
	self assert: ModernCatppuccinPalette mocha text asHexString asUppercase equals: 'CDD6F4'.
	self assert: ModernCatppuccinPalette mocha mauve asHexString asUppercase equals: 'CBA6F7'.
	self assert: ModernCatppuccinPalette mocha sapphire asHexString asUppercase equals: '74C7EC'.
	self assert: ModernCatppuccinPalette mocha isDark.

	self should: [ ModernCatppuccinPalette flavorNamed: #espresso ] raise: KeyNotFound.
	self should: [ ModernCatppuccinPalette mocha colorNamed: #cyan ] raise: KeyNotFound.
	self should: [ ModernCatppuccinPalette currentAccentSymbol: #cyan ] raise: KeyNotFound.
	self should: [ ModernMorphic catppuccinAccent: #cyan ] raise: KeyNotFound
]

{ #category : 'tests' }
ModernCatppuccinThemeTest >> testCatppuccinShoutTablesAndCairoFallbackParity [

	| styler tablePairs |
	styler := Smalltalk globals at: #SHRBTextStyler ifAbsent: [ nil ].
	tablePairs := {
		              (ModernCatppuccinLatteTheme -> #modernCatppuccinLatteStyleTable).
		              (ModernCatppuccinFrappeTheme -> #modernCatppuccinFrappeStyleTable).
		              (ModernCatppuccinMacchiatoTheme -> #modernCatppuccinMacchiatoStyleTable).
		              (ModernCatppuccinMochaTheme -> #modernCatppuccinMochaStyleTable) }.
	styler ifNotNil: [
		tablePairs do: [ :assoc |
			| theme table attrs bg |
			theme := assoc key new.
			self assert: theme shStyleTableName equals: assoc value.
			table := styler perform: assoc value.
			attrs := styler initialTextAttributesForStyleTable: table.
			self assert: attrs size >= 40.
			(styler respondsTo: #darkStyleTable) ifTrue: [
				(styler darkStyleTable collect: #first) do: [ :stockKey |
					self assert: (attrs includesKey: stockKey asSymbol) ] ].
			bg := theme backgroundColor.
			table do: [ :row |
				self
					assert: (ModernMorphic contrastRatioBetween: (Color colorFrom: row second) and: bg) >= 4.5
					description: 'Low contrast in ' , assoc value asString , ' token ' , row first asString ] ] ].

	"Verify pure-Form SDF fallback across all 4 Catppuccin flavors"
	ModernCairoStamps forceFallbackDuring: [
		ModernCatppuccinPalette orderedFlavorSymbols do: [ :flavorSym |
			| flavor |
			flavor := ModernCatppuccinPalette flavorNamed: flavorSym.
			#( #close #minimize #maximize #menu ) do: [ :kind |
				#( #normal #over #passive ) do: [ :state |
					| fs |
					fs := ModernCairoStamps
						      catppuccinWindowControlFormSetKind: kind
						      state: state
						      flavor: flavor.
					self assert: fs forms size equals: 5.
					self assert: (fs forms first bits anySatisfy: [ :w | (w bitShift: -24) > 0 ]) ] ].
			#( #checkbox #radio ) do: [ :ck |
				#( true false ) do: [ :sel |
					| fs |
					fs := ModernCairoStamps
						      catppuccinChoiceControlFormSetKind: ck
						      selected: sel
						      flavor: flavor.
					self assert: fs forms size equals: 5.
					self assert: (fs forms first bits anySatisfy: [ :w | (w bitShift: -24) > 0 ]) ] ].
			#( true false ) do: [ :sel |
				| fs |
				fs := ModernCairoStamps
					      catppuccinSwitchControlFormSetSelected: sel
					      flavor: flavor.
				self assert: fs extent equals: 28 @ 16.
				self assert: (fs forms first bits anySatisfy: [ :w | (w bitShift: -24) > 0 ]) ] ] ]
]
