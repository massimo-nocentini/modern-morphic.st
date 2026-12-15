"
I verify `ModernMorphic`, `ModernLightTheme`, `ModernDarkTheme`, `ModernLightColorConfigurator`, `ModernDarkColorConfigurator`, Shout syntax style tables, WCAG contrast ratios, quiet 8 px pill scrollbars, `ModernTabPanelBorderStyle`, Google Sans font activation/restoration, Pharo `<systemsettings>`, rich-text & Tree-sitter color preservation, and live open-window theme refresh.

I save and restore the active `UITheme`, `StandardFonts`, and `ModernMorphic` state around every test so running me in `smoke.st` leaves the image untouched.
"
Class {
	#name : 'ModernMorphicThemeTest',
	#superclass : 'TestCase',
	#instVars : [
		'savedThemeClass',
		'savedWasInstalled',
		'savedPreviousThemeClass',
		'savedPreviousFonts',
		'savedPreviousFontsInUse',
		'savedFontsInUse',
		'savedUseGoogleSans',
		'savedUseCairo',
		'savedFonts',
		'savedOverrideGroups',
		'savedWantedGroups'
	],
	#category : 'ModernMorphic-Tests',
	#package : 'ModernMorphic-Tests'
}

{ #category : 'helpers' }
ModernMorphicThemeTest >> distinctTextColorsIn: aRubTextArea [

	^ (aRubTextArea text runs values flatCollect: [ :attrs |
		   attrs select: [ :attr | attr isKindOf: TextColor ] thenCollect: [ :attr | attr color ] ])
		  asSet
]

{ #category : 'running' }
ModernMorphicThemeTest >> setUp [

	super setUp.
	savedThemeClass := UITheme current class.
	savedWasInstalled := ModernMorphic classPool
		                     at: #installed
		                     ifAbsent: [ ModernMorphic instVarNamed: #installed ].
	savedPreviousThemeClass := ModernMorphic instVarNamed: #previousThemeClass.
	savedPreviousFonts := ModernMorphic instVarNamed: #previousFonts.
	savedPreviousFontsInUse := ModernMorphic instVarNamed: #previousFontsInUse.
	savedFontsInUse := (Smalltalk globals at: #FontsFamilySet ifAbsent: [ nil ])
		                   ifNotNil: [ :sets | sets inUse ].
	savedUseGoogleSans := ModernMorphic useGoogleSansFonts.
	savedUseCairo := ModernMorphic useCairoStamps.
	savedFonts := ModernMorphic captureStandardFonts.
	savedOverrideGroups := ModernMorphic overridesClass
		                       ifNil: [ #(  ) ]
		                       ifNotNil: [ :ov | ov installedGroups ].
	savedWantedGroups := ModernMorphic overridesClass
		                     ifNil: [ #(  ) ]
		                     ifNotNil: [ :ov | ov wantedGroups ]
]

{ #category : 'running' }
ModernMorphicThemeTest >> tearDown [

	ModernMorphic instVarNamed: #useGoogleSansFonts put: savedUseGoogleSans.
	ModernMorphic instVarNamed: #useCairoStamps put: savedUseCairo.
	savedWasInstalled == true
		ifTrue: [
			(savedThemeClass includesBehavior: ModernDarkTheme)
				ifTrue: [ ModernMorphic installDark ]
				ifFalse: [ ModernMorphic installLight ] ]
		ifFalse: [
			ModernMorphic uninstall.
			UITheme current class == savedThemeClass ifFalse: [
				savedThemeClass beCurrent ] ].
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
	super tearDown
]

{ #category : 'tests' }
ModernMorphicThemeTest >> testControlButtonAndSearchFieldGhostTextLiveSwitch [

	| light dark button window field ghost |
	light := ModernLightTheme new.
	dark := ModernDarkTheme new.
	button := Morph new.
	self assert: (light controlButtonNormalFillStyleFor: button) isTransparent.
	self assert: (dark controlButtonNormalFillStyleFor: button) isTransparent.
	self assert: (light controlButtonNormalBorderStyleFor: button) width equals: 0.
	self assert: (dark controlButtonNormalBorderStyleFor: button) width equals: 0.
	self assert: ((light controlButtonMouseOverFillStyleFor: button) isKindOf: ModernRoundedFillStyle).
	(Smalltalk globals includesKey: #RubTextFieldMorph) ifFalse: [ ^ self ].
	ModernMorphic installLight.
	window := SystemWindow labelled: 'Search Field Ghost Refresh'.
	field := (Smalltalk globals at: #RubTextFieldMorph) new.
	(field respondsTo: #ghostText:) ifTrue: [ field ghostText: 'Filter results...' ].
	window addMorph: field frame: (0 @ 0 corner: 1 @ 1).
	[
	self assert: field textArea color isTransparent.
	ModernMorphic installDark.
	self assert: field color asHexString asUppercase equals: '1A1B26'.
	self assert: field textArea color isTransparent.
	self assert: field textArea textColor asHexString asUppercase equals: 'C0CAF5'.
	ghost := nil.
	field allMorphsDo: [ :m |
		m class name = #RubGhostTextDisplayer ifTrue: [ ghost := m ] ].
	(ghost notNil and: [ ghost respondsTo: #textColor ]) ifTrue: [
		self assert: ghost textColor equals: UITheme current ghostTextColor ].
	ModernMorphic installLight.
	self assert: field color asHexString asUppercase equals: 'FFFFFF'.
	self assert: field textArea color isTransparent ]
		ensure: [ window delete ]
]

{ #category : 'tests' }
ModernMorphicThemeTest >> testDarkThemeHierarchyAndPaletteTokens [

	| theme cfg |
	theme := ModernDarkTheme new.
	cfg := theme colorConfigurator.
	self assert: (ModernDarkTheme inheritsFrom: PharoDarkTheme).
	self assert: (cfg isKindOf: DarkThemeColorConfigurator).
	self assert: (cfg isKindOf: ModernDarkColorConfigurator).
	self assert: theme isDarkTheme.
	self assert: theme backgroundColor asHexString asUppercase equals: '1A1B26'.
	self assert: theme windowColor asHexString asUppercase equals: '16161E'.
	self assert: theme buttonColor asHexString asUppercase equals: '24283B'.
	self assert: cfg mouseOverColor asHexString asUppercase equals: '2F3549'.
	self assert: theme borderColor asHexString asUppercase equals: '3B4261'.
	self assert: theme textColor asHexString asUppercase equals: 'C0CAF5'.
	self assert: cfg mutedTextColor asHexString asUppercase equals: '787C99'.
	self assert: theme baseSelectionColor asHexString asUppercase equals: '7AA2F7'.
	self assert: theme selectionColor asHexString asUppercase equals: '364A82'.
	self assert: theme secondarySelectionColor asHexString asUppercase equals: '283457'.
	self assert: cfg successTextColor asHexString asUppercase equals: '9ECE6A'.
	self assert: cfg warningTextColor asHexString asUppercase equals: 'E0AF68'.
	self assert: cfg dangerTextColor asHexString asUppercase equals: 'F7768E'
]

{ #category : 'tests' }
ModernMorphicThemeTest >> testDirectThemeBeCurrentInstallsAndRestoresPreviousTheme [

	| stockTheme |
	ModernMorphic uninstall.
	stockTheme := Smalltalk globals at: #DarkBlueTheme ifAbsent: [ PharoLightTheme ].
	stockTheme beCurrent.
	self assert: UITheme current class == stockTheme.
	ModernDarkTheme beCurrent.
	self assert: ModernMorphic isInstalled.
	self assert: ModernMorphic isDark.
	self assert: (ModernMorphic instVarNamed: #previousThemeClass) == stockTheme.
	ModernMorphic overridesClass ifNotNil: [ :ov |
		self assert: ov installedGroups equals: ov groups ].
	ModernMorphic uninstall.
	self assert: UITheme current class == stockTheme
]

{ #category : 'tests' }
ModernMorphicThemeTest >> testGoogleSansFontsActivatedAndRestoredOnUninstall [

	| googleSans |
	googleSans := Smalltalk globals
		              at: #GoogleSans
		              ifAbsent: [ Smalltalk globals at: #GoogleSansFonts ifAbsent: [ nil ] ].
	(googleSans isNil or: [ googleSans isFreeTypeAvailable not ]) ifTrue: [
		^ self skip: 'GoogleSans or FreeType unavailable' ].
	ModernMorphic uninstall.
	FontsFamilySet restorePharoDefaults.
	self assert: StandardFonts defaultFont familyName equals: 'Source Sans Pro'.
	ModernMorphic useGoogleSansFonts: true.
	self assert: ModernMorphic useNotoFonts.
	ModernMorphic installLight.
	self assert: googleSans isDefault.
	self assert: StandardFonts defaultFont familyName equals: 'Google Sans'.
	self assert: StandardFonts codeFont familyName equals: 'Google Sans Code'.
	ModernMorphic uninstall.
	self assert: StandardFonts defaultFont familyName equals: 'Source Sans Pro'.
	self assert: StandardFonts codeFont familyName equals: 'Source Code Pro'
]

{ #category : 'tests' }
ModernMorphicThemeTest >> testLightAndDarkContrastRatios [

	| light lightCfg dark darkCfg |
	light := ModernLightTheme new.
	lightCfg := light colorConfigurator.
	dark := ModernDarkTheme new.
	darkCfg := dark colorConfigurator.
	"Primary text >= 10:1 AAA contrast on editor and window surfaces"
	self assert: (ModernMorphic contrastRatioBetween: light textColor and: light backgroundColor) >= 14.0.
	self assert: (ModernMorphic contrastRatioBetween: light textColor and: light windowColor) >= 13.0.
	self assert: (ModernMorphic contrastRatioBetween: dark textColor and: dark backgroundColor) >= 10.0.
	self assert: (ModernMorphic contrastRatioBetween: dark textColor and: dark windowColor) >= 10.5.
	"Muted text >= 4.1:1 on editor surface, >= 4.4:1 on chrome"
	self assert: (ModernMorphic contrastRatioBetween: lightCfg mutedTextColor and: light backgroundColor) >= 4.8.
	self assert: (ModernMorphic contrastRatioBetween: darkCfg mutedTextColor and: dark backgroundColor) >= 4.1.
	self assert: (ModernMorphic contrastRatioBetween: darkCfg mutedTextColor and: dark windowColor) >= 4.4.
	"Selected list/editor text remains high-contrast (>= 5.2:1 WCAG AA) on selectionColor and secondarySelectionColor"
	self assert: (ModernMorphic contrastRatioBetween: light textColor and: light selectionColor) >= 11.0.
	self assert: (ModernMorphic contrastRatioBetween: light textColor and: light secondarySelectionColor) >= 11.0.
	self assert: (ModernMorphic contrastRatioBetween: Color white and: lightCfg menuSelectionColor) >= 4.5.
	self assert: (ModernMorphic contrastRatioBetween: dark textColor and: dark selectionColor) >= 5.2.
	self assert: (ModernMorphic contrastRatioBetween: dark selectionTextColor and: dark selectionColor) >= 6.8.
	self assert: (ModernMorphic contrastRatioBetween: dark textColor and: dark secondarySelectionColor) >= 7.0
]

{ #category : 'tests' }
ModernMorphicThemeTest >> testLightThemeHierarchyAndPaletteTokens [

	| theme cfg |
	theme := ModernLightTheme new.
	cfg := theme colorConfigurator.
	self assert: (ModernLightTheme inheritsFrom: PharoLightTheme).
	self assert: (cfg isKindOf: LightThemeColorConfigurator).
	self assert: (cfg isKindOf: ModernLightColorConfigurator).
	self deny: theme isDarkTheme.
	self assert: theme backgroundColor asHexString asUppercase equals: 'FFFFFF'.
	self assert: theme windowColor asHexString asUppercase equals: 'F6F8FA'.
	self assert: theme lightBaseColor asHexString asUppercase equals: 'EEF1F5'.
	self assert: theme darkBaseColor asHexString asUppercase equals: 'E2E7EE'.
	self assert: theme borderColor asHexString asUppercase equals: 'D0D7DE'.
	self assert: theme textColor asHexString asUppercase equals: '1F2328'.
	self assert: cfg mutedTextColor asHexString asUppercase equals: '656D76'.
	self assert: theme baseSelectionColor asHexString asUppercase equals: '0969DA'.
	self assert: theme selectionColor asHexString asUppercase equals: 'DDF4FF'.
	self assert: cfg successTextColor asHexString asUppercase equals: '1A7F37'.
	self assert: cfg warningTextColor asHexString asUppercase equals: '9A6700'.
	self assert: cfg dangerTextColor asHexString asUppercase equals: 'CF222E'
]

{ #category : 'tests' }
ModernMorphicThemeTest >> testLiveOpenWindowThemeSwitchRefreshesWidgets [

	| window editor table tabGroup tab1 tab2 |
	ModernMorphic installLight.
	window := SystemWindow labelled: 'Live Theme Refresh Test'.
	window extent: 500 @ 360.
	editor := RubScrolledTextMorph new.
	editor beForSmalltalkCode.
	editor updateTextWith: 'answer ^ 42 + 1'.
	table := FTTableMorph new
		         extent: 220 @ 140;
		         yourself.
	tabGroup := TabGroupMorph new.
	tab1 := PanelMorph new.
	tab2 := PanelMorph new.
	tabGroup addPage: tab1 label: 'Source'.
	tabGroup addPage: tab2 label: 'AST'.
	tabGroup selectedPageIndex: 1.
	window
		addMorph: editor frame: (0 @ 0 corner: 0.5 @ 0.5);
		addMorph: table frame: (0.5 @ 0 corner: 1 @ 0.5);
		addMorph: tabGroup frame: (0 @ 0.5 corner: 1 @ 1).
	[
	self assert: editor textArea textColor asHexString asUppercase equals: '1F2328'.
	self assert: editor color asHexString asUppercase equals: 'FFFFFF'.
	"Switch live to Modern Dark while window and submorphs already exist"
	ModernMorphic installDark.
	self assert: ModernMorphic isDark.
	self assert: editor textArea textColor asHexString asUppercase equals: 'C0CAF5'.
	self assert: editor color asHexString asUppercase equals: '1A1B26'.
	self assert: table selectionColor asHexString asUppercase equals: '364A82'.
	self assert: tabGroup contentMorph color asHexString asUppercase equals: '1A1B26'.
	self assert: (tabGroup contentMorph borderStyle isKindOf: ModernTabPanelBorderStyle).
	"Toggle back to Modern Light"
	ModernMorphic toggleTheme.
	self assert: ModernMorphic isLight.
	self assert: editor textArea textColor asHexString asUppercase equals: '1F2328'.
	self assert: editor color asHexString asUppercase equals: 'FFFFFF'.
	self assert: table selectionColor asHexString asUppercase equals: 'DDF4FF'.
	self assert: tabGroup contentMorph color asHexString asUppercase equals: 'FFFFFF' ]
		ensure: [ window delete ]
]

{ #category : 'tests' }
ModernMorphicThemeTest >> testLiveThemeSwitchPreservesRichTextAndTreeSitterColors [

	| window richEditor richText kwColor strColor numColor tsPrim tsPgClass pg pgArea colors |
	ModernMorphic installLight.
	kwColor := Color fromHexString: '6F42C1'.
	strColor := Color fromHexString: '22863A'.
	numColor := Color fromHexString: 'D73A49'.
	richText := 'plain keyword ''string'' 42000 trailing' asText.
	richText addAttribute: (TextColor color: UITheme current textColor) from: 1 to: 5.
	richText addAttribute: (TextColor color: kwColor) from: 7 to: 13.
	richText addAttribute: (TextColor color: strColor) from: 15 to: 22.
	richText addAttribute: (TextColor color: numColor) from: 24 to: 28.
	richEditor := RubScrolledTextMorph new.
	richEditor textArea textColor: UITheme current textColor.
	richEditor setTextWith: richText.
	window := SystemWindow labelled: 'Rich Text & Tree-sitter Color Preservation'.
	window extent: 480 @ 240.
	window addMorph: richEditor frame: (0 @ 0 corner: 1 @ 1).
	tsPrim := Smalltalk globals at: #TSPrimitives ifAbsent: [ nil ].
	tsPgClass := Smalltalk globals at: #TSPlaygroundPresenter ifAbsent: [ nil ].
	pg := nil.
	pgArea := nil.
	(tsPrim notNil and: [ tsPrim isAvailable and: [ tsPgClass notNil ] ]) ifTrue: [
		pg := tsPgClass open.
		pg sourceCode: 'Point >> + aPoint [ "add" ^ (x + 1) @ ''ok'' ]'.
		pgArea := (pg instVarNamed: #sourceEditor) adapter widget textArea ].
	[
	self assert: ((richEditor textArea respondsTo: #decoratorNamed:)
			 ifTrue: [ (richEditor textArea decoratorNamed: #shoutStyler) isNil ]
			 ifFalse: [ true ]).
	colors := self distinctTextColorsIn: richEditor textArea.
	self assert: colors size >= 4.
	self assert: (colors includes: kwColor).
	self assert: (colors includes: strColor).
	self assert: (colors includes: numColor).
	pgArea ifNotNil: [
		self assert: (self distinctTextColorsIn: pgArea) size >= 3 ].

	ModernMorphic installDark.
	self assert: richEditor textArea textColor asHexString asUppercase equals: 'C0CAF5'.
	colors := self distinctTextColorsIn: richEditor textArea.
	self assert: colors size >= 4.
	self assert: (colors includes: kwColor).
	self assert: (colors includes: strColor).
	self assert: (colors includes: numColor).
	self assert: (colors includes: UITheme current textColor).
	pgArea ifNotNil: [
		| darkColors |
		darkColors := (self distinctTextColorsIn: pgArea) collect: [ :c | c asHexString asUppercase ].
		self assert: darkColors size >= 3.
		self assert: (darkColors includes: '9ECE6A') ].

	ModernMorphic installLight.
	self assert: richEditor textArea textColor asHexString asUppercase equals: '1F2328'.
	colors := self distinctTextColorsIn: richEditor textArea.
	self assert: colors size >= 4.
	self assert: (colors includes: kwColor).
	self assert: (colors includes: strColor).
	self assert: (colors includes: numColor).
	self assert: (colors includes: UITheme current textColor).
	pgArea ifNotNil: [
		| lightColors |
		lightColors := (self distinctTextColorsIn: pgArea) collect: [ :c | c asHexString asUppercase ].
		self assert: lightColors size >= 3.
		self assert: (lightColors includes: '22863A') ] ]
		ensure: [
			window delete.
			pg ifNotNil: [
				[ pg window close ]
					on: Error
					do: [ :e |  ] ] ]
]

{ #category : 'tests' }
ModernMorphicThemeTest >> testModernRoundedFillStyleRespondsToColorAndFocusRingAndCheckboxes [

	| fill light dark win button focus cb margin btnForm |
	fill := ModernRoundedFillStyle pillColor: Color red inset: 1.
	self assert: fill color equals: Color red.
	self assert: fill asColor equals: Color red.
	light := ModernLightTheme new.
	dark := ModernDarkTheme new.
	ModernMorphic installLight.
	win := SystemWindow labelled: 'Focus Indicator & Shadow Margin'.
	button := PluggableButtonMorph new
		          label: 'Load Sample';
		          bounds: (10 @ 30 extent: 110 @ 28);
		          yourself.
	win addMorph: button frame: (0 @ 0 corner: 1 @ 1).
	[
	focus := UITheme current newFocusIndicatorMorphFor: button.
	self assert: (focus isKindOf: ModernFocusIndicatorMorph).
	self assert: focus color isTransparent.
	self assert: (focus fillStyle isKindOf: ModernRoundedFillStyle).
	self assert: focus fillStyle fillColor isTransparent.
	self assert: focus borderStyle width equals: 0.
	button keyboardFocusChange: true.
	(button submorphs detect: [ :m | m isKindOf: ModernFocusIndicatorMorph ] ifNone: [ nil ])
		ifNotNil: [ :fi |
			self assert: fi color isTransparent.
			self assert: fi fillStyle fillColor isTransparent ].
	ModernMorphic installDark.
	win adoptPaneColor: UITheme current windowColor.
	focus adoptPaneColor: UITheme current windowColor.
	self assert: focus color isTransparent.
	self assert: (focus fillStyle isKindOf: ModernRoundedFillStyle).
	self assert: focus fillStyle fillColor isTransparent.
	(button submorphs detect: [ :m | m isKindOf: ModernFocusIndicatorMorph ] ifNone: [ nil ])
		ifNotNil: [ :fi |
			self assert: fi color isTransparent.
			self assert: (fi fillStyle isKindOf: ModernRoundedFillStyle).
			self assert: fi fillStyle fillColor isTransparent.
			self assert: fi fillStyle borderColor equals: UITheme current baseSelectionColor ].
	btnForm := Form extent: button extent depth: 32.
	btnForm fillColor: UITheme current windowColor.
	(FormCanvas on: btnForm) translateBy: button topLeft negated during: [ :c |
		button fullDrawOn: c ].
	"Interior button label pixels remain visible (not painted over by an opaque focusIndicator box)"
	self assert: ((4 to: btnForm height - 5) anySatisfy: [ :y |
			 (8 to: btnForm width - 9) anySatisfy: [ :x |
				 (btnForm colorAt: x @ y) luminance > 0.45 ] ]) ]
		ensure: [ win delete ].
	margin := light modernShadowMarginFor: (SystemWindow labelled: 'Shadow Margin').
	self assert: margin top >= 15.
	self assert: margin left >= 15.
	self assert: light checkboxSelectedFormSet forms size equals: 5.
	self assert: light checkboxUnselectedFormSet forms size equals: 5.
	self assert: dark checkboxSelectedFormSet forms size equals: 5.
	self assert: dark radioButtonSelectedFormSet forms size equals: 5.
	light checkboxMarkerForm unhibernate.
	self assert: (light checkboxMarkerForm bits allSatisfy: [ :w | w = 0 ]).
	cb := CheckboxButtonMorph new
		      selected: true;
		      bounds: (0 @ 0 extent: 16 @ 16);
		      yourself.
	ModernMorphic installLight.
	cb themeChanged.
	cb onImage unhibernate.
	self assert: (cb onImage bits allSatisfy: [ :w | w = 0 ])
]

{ #category : 'tests' }
ModernMorphicThemeTest >> testQuietScrollbarsAndCollapsedArrowButtons [

	| scrollbar form canvas hidden |
	ModernMorphic installLight.
	scrollbar := ScrollBarMorph new
		             bounds: (0 @ 0 extent: (UITheme current scrollbarThickness @ 120));
		             yourself.
	self deny: UITheme current useScrollbarThumbShadow.
	self
		assert: UITheme current scrollbarThickness
		equals: ((8 * UITheme current displayScaleFactor) rounded max: 6).
	self assert: (UITheme current scrollBarUpButtonBoundsFor: scrollbar) extent equals: 0 @ 0.
	self assert: (UITheme current scrollBarDownButtonBoundsFor: scrollbar) extent equals: 0 @ 0.
	self assert: scrollbar totalSliderArea equals: scrollbar innerBounds.
	self assert: ((UITheme current scrollbarNormalThumbFillStyleFor: scrollbar) isKindOf: ModernRoundedFillStyle).
	self assert: (UITheme current scrollbarNormalThumbBorderStyleFor: scrollbar) width equals: 0.
	"Verify collapsed hidden button drops child arrow ImageMorphs, rejects events, and paints zero pixels"
	hidden := ModernScrollBarHiddenButtonMorph newBounds: (2 @ 2 extent: 0 @ 0).
	hidden addMorph: (Morph new extent: 14 @ 14; yourself).
	self assert: hidden submorphs isEmpty.
	self assert: hidden fullBounds extent equals: 0 @ 0.
	self assert: (hidden rejectsEvent: nil).
	self deny: (hidden containsPoint: 2 @ 2).
	form := Form extent: 20 @ 20 depth: 32.
	form fillColor: Color white.
	canvas := FormCanvas on: form.
	(ModernScrollBarHiddenButtonMorph newBounds: (2 @ 2 extent: 10 @ 10))
		borderWidth: 1;
		borderColor: Color red;
		color: Color blue;
		fullDrawOn: canvas.
	self assert: (form bits allSatisfy: [ :w | (w bitAnd: 16rFFFFFF) = 16rFFFFFF ])
]

{ #category : 'tests' }
ModernMorphicThemeTest >> testRoundedButtonsAndHairlineWidgetBorders [

	| theme regularButton toolbarButton |
	theme := ModernLightTheme new.
	regularButton := Morph new.
	toolbarButton := Morph new
		                 setProperty: #noBorder toValue: true;
		                 yourself.
	self assert: ((theme buttonNormalFillStyleFor: regularButton) isKindOf: ModernRoundedFillStyle).
	self assert: (theme buttonNormalBorderStyleFor: regularButton) width equals: 0.
	self assert: (theme buttonNormalFillStyleFor: toolbarButton) isTransparent.
	self assert: ((theme buttonMouseOverFillStyleFor: toolbarButton) isKindOf: ModernRoundedFillStyle).
	self assert: (theme textEditorNormalBorderStyleFor: regularButton) baseColor equals: theme borderColor.
	self assert: (theme listNormalBorderStyleFor: regularButton) baseColor equals: theme borderColor.
	self assert: (theme dropListNormalListBorderStyleFor: regularButton) baseColor equals: theme borderColor
]

{ #category : 'tests' }
ModernMorphicThemeTest >> testSettingsIntegration [

	| builder |
	builder := (Smalltalk globals at: #SettingTreeBuilder ifAbsent: [ ^ self ]) new.
	self shouldnt: [ ModernMorphic settingsOn: builder ] raise: Error
]

{ #category : 'tests' }
ModernMorphicThemeTest >> testShoutStyleTablesForLightAndDark [

	| styler lightTable darkTable lightAttrs darkAttrs lightBg darkBg |
	styler := Smalltalk globals at: #SHRBTextStyler ifAbsent: [ ^ self ].
	self assert: ModernLightTheme new shStyleTableName equals: #modernLightStyleTable.
	self assert: ModernDarkTheme new shStyleTableName equals: #modernDarkStyleTable.
	lightTable := styler modernLightStyleTable.
	darkTable := styler modernDarkStyleTable.
	lightAttrs := styler initialTextAttributesForStyleTable: lightTable.
	darkAttrs := styler initialTextAttributesForStyleTable: darkTable.
	self assert: lightAttrs size >= 40.
	self assert: darkAttrs size >= 40.
	self assert: (lightAttrs includesKey: #comment).
	self assert: (darkAttrs includesKey: #comment).
	(styler respondsTo: #darkStyleTable) ifTrue: [
		(styler darkStyleTable collect: #first) do: [ :stockKey |
			self assert: (lightAttrs includesKey: stockKey asSymbol).
			self assert: (darkAttrs includesKey: stockKey asSymbol) ] ].
	lightBg := ModernLightTheme new backgroundColor.
	darkBg := ModernDarkTheme new backgroundColor.
	lightTable do: [ :row |
		| c |
		c := Color colorFrom: row second.
		self
			assert: (ModernMorphic contrastRatioBetween: c and: lightBg) >= 4.5
			description: 'Low contrast in Modern Light Shout token ' , row first asString ].
	darkTable do: [ :row |
		| c |
		c := Color colorFrom: row second.
		self
			assert: (ModernMorphic contrastRatioBetween: c and: darkBg) >= 4.5
			description: 'Low contrast in Modern Dark Shout token ' , row first asString ]
]

{ #category : 'tests' }
ModernMorphicThemeTest >> testTabPanelBorderStyleEliminatesFourPixelSlateFrame [

	| theme tabGroup form canvas borderStyle |
	ModernMorphic installDark.
	theme := UITheme current.
	self assert: (theme subgroupColorFrom: theme windowColor) equals: theme backgroundColor.
	tabGroup := TabGroupMorph new.
	tabGroup addPage: PanelMorph new label: 'One'.
	tabGroup addPage: PanelMorph new label: 'Two'.
	tabGroup selectedPageIndex: 1.
	tabGroup bounds: (0 @ 0 extent: 200 @ 120).
	tabGroup fullBounds.
	borderStyle := theme tabPanelBorderStyleFor: tabGroup.
	self assert: (borderStyle isKindOf: ModernTabPanelBorderStyle).
	form := Form extent: 200 @ 100 depth: 32.
	form fillColor: theme backgroundColor.
	canvas := FormCanvas on: form.
	borderStyle frameRectangle: (10 @ 20 extent: 180 @ 60) on: canvas.
	"Bottom, side edges, and row strictly ABOVE the panel rect (y=19) have ZERO outer box/out-of-bounds pixels"
	self assert: (form colorAt: 10 @ 50) equals: theme backgroundColor.
	self assert: (form colorAt: 189 @ 50) equals: theme backgroundColor.
	self assert: (form colorAt: 100 @ 79) equals: theme backgroundColor.
	self assert: (form colorAt: 30 @ 19) equals: theme backgroundColor.
	"Top separator line and active-tab 2 px accent inside aRectangle top were painted"
	self deny: (form colorAt: 170 @ 20) equals: theme backgroundColor.
	self
		assert: (form pixelValueAt: 25 @ 21)
		equals: (theme baseSelectionColor pixelValueForDepth: 32)
]

{ #category : 'tests' }
ModernMorphicThemeTest >> testToggleThemeAndVerify [

	ModernMorphic installLight.
	self assert: ModernMorphic isLight.
	self deny: ModernMorphic isDark.
	self assert: ModernMorphic verify isEmpty.
	ModernMorphic toggleTheme.
	self assert: ModernMorphic isDark.
	self deny: ModernMorphic isLight.
	self assert: ModernMorphic verify isEmpty.
	ModernMorphic toggleTheme.
	self assert: ModernMorphic isLight.
	self assert: ModernMorphic verify isEmpty
]
