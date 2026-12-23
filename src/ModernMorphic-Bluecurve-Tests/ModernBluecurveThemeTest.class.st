"
I test `ModernMorphic-Bluecurve`:

- `ModernBluecurveTheme`, `ModernBluecurveColorConfigurator`, and `#modernBluecurveStyleTable` Shout highlighting;
- all 8 dynamic `neeeeow/Bluecurve` color schemes (`#default`, `#berriesAndCream`, `#gnome`, `#grape`, `#lime`, `#slate`, `#strawberry`, `#tangerine`) with exact upstream `gtk.css` hex tokens, `shade.css` derivations, WCAG AAA primary text & selection contrast, scheme-dependent stamps, and `KeyNotFound` on invalid scheme symbols;
- shadow-free 7 px rounded `SystemWindow` borders (`hasDropShadow: false`), seamless periodic diagonal stripes across tile boundaries at 1x, 1.25x, 1.5x, and 2x in `ModernBluecurveHeaderBarFillStyle`, full-pixel opacity, outer button-bay caps, and inactive (`:backdrop`) headerbars;
- `ModernBluecurveBevelFillStyle` (`isTranslucent == true`, untouched corner pixels, flat unpressed/pressed bevels, HiDPI-safe `///` scrollbar grip ridges with non-overlapping dark & light pixels at 1x and 2x, raised folder tabs, glossy progress bars with inset light/dark bevel, dynamic scheme updates on un-refreshed FillStyles, and nil/tiny rectangle safety);
- Cairo FFI and pure-`Form` fallback parity for scheme-parameterized Bluecurve window controls (135-deg gradient & lower-half minimize bar), square checkboxes, circular radios, and menuitem-gradient `[ I | ]` / `[ | o ]` switches, plus `flushCache` resetting `emptySwitchMarkerForm`;
- automatic full-colour `BluecurveThemeIcons` activation, `useMaterialIcons:` toggling, seamless swap with `MaterialSymbolsThemeIcons`, **Luxi Sans / Noto Sans Mono** (`ModernBluecurveFonts`) activation and resilient `activateFontsForTheme:` fallback, direct `ModernBluecurveTheme beCurrent`, and clean restoration on `ModernMorphic uninstall`.

License: GNU General Public License v3.0 or later (`LICENSE-bluecurve`, `NOTICE`).
"
Class {
	#name : 'ModernBluecurveThemeTest',
	#superclass : 'TestCase',
	#instVars : [
		'savedThemeClass',
		'savedWasInstalled',
		'savedPreviousThemeClass',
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
		'savedWantedGroups',
		'savedBluecurveScheme'
	],
	#category : 'ModernMorphic-Bluecurve-Tests',
	#package : 'ModernMorphic-Bluecurve-Tests'
}

{ #category : 'running' }
ModernBluecurveThemeTest >> defaultTimeLimit [

	^ 2 minutes
]

{ #category : 'running' }
ModernBluecurveThemeTest >> setUp [

	super setUp.
	savedBluecurveScheme := ModernBluecurveScheme currentSymbol.
	ModernBluecurveScheme currentSymbol: #default.
	savedThemeClass := UITheme current class.
	savedWasInstalled := ModernMorphic instVarNamed: #installed.
	savedPreviousThemeClass := ModernMorphic instVarNamed: #previousThemeClass.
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
ModernBluecurveThemeTest >> tearDown [

	| abstractMaterialClass |
	ModernBluecurveScheme currentSymbol: savedBluecurveScheme.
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
	ModernMorphic instVarNamed: #previousFonts put: savedPreviousFonts.
	ModernMorphic instVarNamed: #previousFontsInUse put: savedPreviousFontsInUse.
	ModernMorphic instVarNamed: #previousIconPack put: savedPreviousIconPack.
	ModernMorphic instVarNamed: #installedMaterialIcons put: savedInstalledMaterialIcons.
	ModernCairoStamps flushCache.
	ModernIconScaleRegistry reset.
	super tearDown
]

{ #category : 'tests' }
ModernBluecurveThemeTest >> testAllEightColorSchemesUpstreamTokensContrastAndStampsDiffer [

	| expectedSelected win defaultClose strawberryClose defaultSwitch strawberrySwitch defaultCheck strawberryCheck |
	ModernMorphic installBluecurve.
	self assert: ModernBluecurveScheme orderedSchemeSymbols size equals: 8.
	expectedSelected := Dictionary newFrom: {
			                    (#default -> '4464AC').
			                    (#berriesAndCream -> '5355A1').
			                    (#gnome -> '4B6983').
			                    (#grape -> '493973').
			                    (#lime -> '698F64').
			                    (#slate -> '333333').
			                    (#strawberry -> 'B33333').
			                    (#tangerine -> 'DF7501') }.
	self
		assert: (ModernBluecurveScheme schemeNamed: #default) insensitiveFgColor asHexString asUppercase
		equals: '777777'.
	self
		assert: (ModernBluecurveScheme schemeNamed: #lime) unfocusedSelectedBgColor asHexString asUppercase
		equals: 'D4D9D2'.
	self
		assert: (ModernBluecurveScheme schemeNamed: #slate) unfocusedSelectedBgColor asHexString asUppercase
		equals: '000000'.
	self
		assert: (ModernBluecurveScheme schemeNamed: #strawberry) textActiveColor asHexString asUppercase
		equals: '333333'.
	self
		assert: (ModernBluecurveScheme schemeNamed: #tangerine) unfocusedSelectedBgColor asHexString asUppercase
		equals: 'BBAFA6'.

	self should: [ ModernBluecurveScheme currentSymbol: #unknownScheme ] raise: KeyNotFound.
	self should: [ ModernBluecurveScheme schemeNamed: #unknownScheme ] raise: KeyNotFound.
	self should: [ ModernMorphic bluecurveScheme: #unknownScheme ] raise: KeyNotFound.

	win := SystemWindow labelled: 'Bluecurve Scheme Test'.
	[
	win openInWorld.
	win bounds: (20 @ 20 extent: 320 @ 180).
	win activate.
	ModernBluecurveScheme orderedSchemeSymbols do: [ :sym |
		| theme scheme titleMorph |
		ModernMorphic bluecurveScheme: sym.
		theme := UITheme current.
		scheme := ModernBluecurveScheme schemeNamed: sym.
		titleMorph := nil.
		win labelArea allMorphsDo: [ :m |
			(m isKindOf: StringMorph) ifTrue: [ titleMorph := m ] ].
		self assert: titleMorph notNil.
		self assert: titleMorph color equals: Color white.
		self assert: ModernMorphic bluecurveScheme equals: sym.
		self assert: theme bluecurveSchemeSymbol equals: sym.
		self assert: scheme selectedBgColor asHexString asUppercase equals: (expectedSelected at: sym).
		self assert: theme baseSelectionColor equals: scheme selectedBgColor.
		self assert: theme windowColor equals: scheme bgColor.
		self assert: theme desktopColor equals: LightThemeColorConfigurator new desktopColor.
		self assert: (ModernMorphic contrastRatioBetween: theme textColor and: theme backgroundColor) >= 20.0.
		self assert: (ModernMorphic contrastRatioBetween: theme textColor and: theme windowColor) >= 13.0.
		self assert: (ModernMorphic contrastRatioBetween: theme textColor and: theme selectionColor) >= 11.0.
		self assert: (ModernMorphic contrastRatioBetween: theme textColor and: theme secondarySelectionColor) >= 14.0 ].

	ModernMorphic bluecurveScheme: #default.
	defaultClose := UITheme current windowCloseFormSet forms first bits copy.
	defaultSwitch := (UITheme current switchFormSetSelected: true) forms first bits copy.
	defaultCheck := UITheme current checkboxSelectedFormSet forms first bits copy.

	ModernMorphic bluecurveScheme: #strawberry.
	strawberryClose := UITheme current windowCloseFormSet forms first bits copy.
	strawberrySwitch := (UITheme current switchFormSetSelected: true) forms first bits copy.
	strawberryCheck := UITheme current checkboxSelectedFormSet forms first bits copy.

	self deny: defaultClose equals: strawberryClose.
	self deny: defaultSwitch equals: strawberrySwitch.
	self deny: defaultCheck equals: strawberryCheck.

	"Direct ModernBluecurveScheme currentSymbol: setter keeps UITheme palette & precomputed stampCacheThemeKey synchronized"
	ModernBluecurveScheme currentSymbol: #tangerine.
	self assert: UITheme current baseSelectionColor equals: (ModernBluecurveScheme schemeNamed: #tangerine) selectedBgColor.
	self assert: UITheme current stampCacheThemeKey equals: 'ModernBluecurveTheme:tangerine' ]
		ensure: [ win delete ]
]

{ #category : 'tests' }
ModernBluecurveThemeTest >> testBevelFillStyleTranslucencyCornersTabsRidgesProgressAndDynamicScheme [

	| sentinel normalFill pressedFill backing canvas thumb1x thumb2x scale2 darkRgb lightRgb tabSel tabNorm prog dynBtn bitsDefault bitsStrawberry |
	ModernMorphic installBluecurve.
	sentinel := Color fromHexString: 'FF00FF'.
	normalFill := ModernBluecurveBevelFillStyle buttonRole: #normal pressed: false.
	pressedFill := ModernBluecurveBevelFillStyle buttonRole: #pressed pressed: true.
	self assert: normalFill isTranslucent.
	self deny: normalFill isSolidFill.

	"1. Nil fillColor and tiny/empty rectangles never crash or paint negative extents"
	backing := Form extent: 24 @ 16 depth: 32.
	canvas := FormCanvas on: backing.
	canvas fillColor: sentinel.
	ModernBluecurveBevelFillStyle new fillRectangle: (0 @ 0 extent: 0 @ 0) on: canvas.
	ModernBluecurveBevelFillStyle new fillRectangle: (2 @ 2 extent: 1 @ 1) on: canvas.
	((ModernBluecurveBevelFillStyle buttonRole: #normal pressed: false)
		 inset: 1;
		 yourself) fillRectangle: (5 @ 5 extent: 2 @ 2) on: canvas.

	"2. Button 4 outer corners stay untouched (sentinel), top-left highlight is #FFFFFF, interior is flat bgColor (no artificial top gloss), and pressed inverts bevel"
	canvas fillColor: sentinel.
	normalFill fillRectangle: (0 @ 0 extent: 24 @ 16) on: canvas.
	self assert: (backing colorAt: 0 @ 0) equals: sentinel.
	self assert: (backing colorAt: 23 @ 0) equals: sentinel.
	self assert: (backing colorAt: 0 @ 15) equals: sentinel.
	self assert: (backing colorAt: 23 @ 15) equals: sentinel.
	self assert: (backing colorAt: 2 @ 1) equals: Color white.
	self assert: (backing colorAt: 12 @ 4) equals: (backing colorAt: 12 @ 11).

	canvas fillColor: sentinel.
	pressedFill fillRectangle: (0 @ 0 extent: 24 @ 16) on: canvas.
	self assert: (backing colorAt: 22 @ 14) equals: Color white.
	self deny: (backing colorAt: 2 @ 1) equals: Color white.

	"3. Scrollbar /// grip ridges preserve BOTH grabDarkColor and #FFFFFF grabLightColor at 1x AND 2x HiDPI"
	darkRgb := (ModernBluecurveScheme current grabDarkColor pixelValueForDepth: 32) bitAnd: 16rFFFFFF.
	lightRgb := (Color white pixelValueForDepth: 32) bitAnd: 16rFFFFFF.
	thumb1x := Form extent: 14 @ 44 depth: 32.
	thumb1x fillColor: sentinel.
	(ModernBluecurveBevelFillStyle scrollbarThumbRole: #normal pressed: false)
		fillRectangle: (0 @ 0 extent: 14 @ 44)
		on: (FormCanvas on: thumb1x).
	self assert: ((4 to: 10) anySatisfy: [ :x |
			 (10 to: 34) anySatisfy: [ :y | ((thumb1x pixelValueAt: x @ y) bitAnd: 16rFFFFFF) = darkRgb ] ]).
	self assert: ((4 to: 10) anySatisfy: [ :x |
			 (10 to: 34) anySatisfy: [ :y | ((thumb1x pixelValueAt: x @ y) bitAnd: 16rFFFFFF) = lightRgb ] ]).

	thumb2x := Form extent: 28 @ 88 depth: 32.
	thumb2x fillColor: sentinel.
	scale2 := ScalingCanvas formCanvas: (FormCanvas on: thumb2x) scale: 2.
	(ModernBluecurveBevelFillStyle scrollbarThumbRole: #normal pressed: false)
		fillRectangle: (0 @ 0 extent: 14 @ 44)
		on: scale2.
	self assert: ((6 to: 22) anySatisfy: [ :x |
			 (20 to: 68) anySatisfy: [ :y | ((thumb2x pixelValueAt: x @ y) bitAnd: 16rFFFFFF) = darkRgb ] ]).
	self assert: ((6 to: 22) anySatisfy: [ :x |
			 (20 to: 68) anySatisfy: [ :y | ((thumb2x pixelValueAt: x @ y) bitAnd: 16rFFFFFF) = lightRgb ] ]).

	"4. Checked tab has pure bgColor face + white top bevel + open bottom; inactive tab leaves top 2px sentinel untouched"
	tabSel := Form extent: 30 @ 18 depth: 32.
	tabSel fillColor: sentinel.
	(ModernBluecurveBevelFillStyle tabSelected: true)
		fillRectangle: (0 @ 0 extent: 30 @ 18)
		on: (FormCanvas on: tabSel).
	self assert: (tabSel colorAt: 15 @ 1) equals: Color white.
	self
		assert: ((tabSel colorAt: 15 @ 17) asHexString asUppercase)
		equals: ModernBluecurveScheme current bgColor asHexString asUppercase.

	tabNorm := Form extent: 30 @ 18 depth: 32.
	(FormCanvas on: tabNorm) fillColor: sentinel.
	(ModernBluecurveBevelFillStyle tabSelected: false)
		fillRectangle: (0 @ 0 extent: 30 @ 18)
		on: (FormCanvas on: tabNorm).
	self assert: (tabNorm colorAt: 15 @ 0) equals: sentinel.
	self assert: (tabNorm colorAt: 15 @ 1) equals: sentinel.

	"5. Progress bar paints inset light/dark bevel and vertical gradient"
	prog := Form extent: 40 @ 16 depth: 32.
	(ModernBluecurveBevelFillStyle progressBar)
		fillRectangle: (0 @ 0 extent: 40 @ 16)
		on: (FormCanvas on: prog).
	self deny: (prog colorAt: 20 @ 3) equals: (prog colorAt: 20 @ 12).
	self deny: (prog colorAt: 20 @ 1) equals: (prog colorAt: 20 @ 14).

	"6. Dynamic scheme update without recreating FillStyle instance"
	ModernMorphic bluecurveScheme: #default.
	dynBtn := UITheme current progressFillStyle.
	prog fillColor: Color white.
	dynBtn fillRectangle: (0 @ 0 extent: 40 @ 16) on: (FormCanvas on: prog).
	bitsDefault := prog bits copy.
	ModernMorphic bluecurveScheme: #strawberry.
	prog fillColor: Color white.
	dynBtn fillRectangle: (0 @ 0 extent: 40 @ 16) on: (FormCanvas on: prog).
	bitsStrawberry := prog bits copy.
	self deny: bitsDefault equals: bitsStrawberry
]

{ #category : 'tests' }
ModernBluecurveThemeTest >> testBluecurveStampsCairoFallbackParityAndExplicitSchemePassing [

	| strawberry defaultScheme closeStraw closeDef cairoMin fallbackMin topHalfHasFg bottomHalfHasFg btnForm tlLum brLum |
	"1. Explicit scheme passing works even when UITheme current is NOT ModernBluecurveTheme"
	ModernMorphic installLight.
	self deny: ModernMorphic isBluecurve.
	strawberry := ModernBluecurveScheme schemeNamed: #strawberry.
	defaultScheme := ModernBluecurveScheme schemeNamed: #default.
	closeStraw := (ModernCairoStamps
		               bluecurveWindowControlFormSetKind: #close
		               state: #normal
		               scheme: strawberry) forms first.
	closeDef := (ModernCairoStamps
		             bluecurveWindowControlFormSetKind: #close
		             state: #normal
		             scheme: defaultScheme) forms first.
	self deny: closeStraw bits equals: closeDef bits.

	"2. 135-deg gradient on window buttons (top-left interior pixel brighter than bottom-right interior pixel)"
	btnForm := (ModernCairoStamps
		            bluecurveWindowControlFormSetKind: #minimize
		            state: #normal
		            scheme: defaultScheme) forms third. "24x24"
	tlLum := ModernMorphic relativeLuminanceOf: (btnForm colorAt: 6 @ 6).
	brLum := ModernMorphic relativeLuminanceOf: (btnForm colorAt: 17 @ 11).
	self assert: tlLum > brLum.

	"3. Cairo and pure-Form fallback agree on minimize glyph placement (bar in lower half, not upper half)"
	cairoMin := ModernCairoStamps
		            renderBluecurveWindowControlKind: #minimize
		            state: #normal
		            size: 24
		            scheme: defaultScheme.
	fallbackMin := ModernCairoStamps
		               renderBluecurveWindowControlFallbackKind: #minimize
		               state: #normal
		               size: 24
		               scheme: defaultScheme.
	{ cairoMin. fallbackMin } do: [ :f |
		topHalfHasFg := (7 to: 16) anySatisfy: [ :x |
			                (ModernMorphic relativeLuminanceOf: (f colorAt: x @ 7)) < 0.35 ].
		bottomHalfHasFg := (9 to: 14) anySatisfy: [ :x |
			                   (14 to: 19) anySatisfy: [ :y |
				                   (ModernMorphic relativeLuminanceOf: (f colorAt: x @ y)) < 0.35 ] ].
		self deny: topHalfHasFg.
		self assert: bottomHalfHasFg ].

	"4. Fallback renders non-empty stamps across all window controls, choice controls, and switches, and flushCache clears emptySwitchMarkerForm"
	ModernCairoStamps emptyMarkerForm.
	ModernCairoStamps emptySwitchMarkerForm.
	self assert: (ModernCairoStamps instVarNamed: #emptySwitchMarkerForm) notNil.
	ModernCairoStamps flushCache.
	self assert: (ModernCairoStamps instVarNamed: #emptyMarkerForm) isNil.
	self assert: (ModernCairoStamps instVarNamed: #emptySwitchMarkerForm) isNil.

	ModernCairoStamps forceFallbackDuring: [
		#( #close #minimize #maximize #menu ) do: [ :k |
			#( #normal #over #passive ) do: [ :st |
				| fs |
				fs := ModernCairoStamps
					      bluecurveWindowControlFormSetKind: k
					      state: st
					      scheme: strawberry.
				self assert: fs forms size equals: 5.
				self assert: (fs forms first bits anySatisfy: [ :w | (w bitShift: -24) > 0 ]) ] ].
		#( #checkbox #radio ) do: [ :ck |
			#( true false ) do: [ :sel |
				| fs |
				fs := ModernCairoStamps
					      bluecurveChoiceControlFormSetKind: ck
					      selected: sel
					      scheme: strawberry.
				self assert: fs forms size equals: 5.
				self assert: (fs forms first bits anySatisfy: [ :w | (w bitShift: -24) > 0 ]) ] ].
		#( true false ) do: [ :sel |
			| fs |
			fs := ModernCairoStamps
				      bluecurveSwitchControlFormSetSelected: sel
				      scheme: strawberry.
			self assert: fs extent equals: 28 @ 16.
			self assert: (fs forms first bits anySatisfy: [ :w | (w bitShift: -24) > 0 ]) ] ]
]

{ #category : 'tests' }
ModernBluecurveThemeTest >> testHeaderBarStripePeriodicityCapsInactiveAndFullOpacity [

	| sentinel active inactive form canvas scheme |
	ModernMorphic installBluecurve.
	sentinel := Color fromHexString: '00FF00'.
	active := ModernBluecurveHeaderBarFillStyle active.
	inactive := ModernBluecurveHeaderBarFillStyle inactive.
	self deny: active isTranslucent.
	self deny: inactive isTranslucent.

	"1. Tiny & empty rectangles are safe"
	form := Form extent: 10 @ 10 depth: 32.
	(FormCanvas on: form) fillColor: sentinel.
	active fillRectangle: (0 @ 0 extent: 0 @ 0) on: (FormCanvas on: form).
	active fillRectangle: (0 @ 0 extent: 1 @ 1) on: (FormCanvas on: form).
	self deny: (form colorAt: 0 @ 0) equals: sentinel.

	"2. Exact stripe periodicity across tile boundaries at 1x, 1.25x, 1.5x, and 2x"
	#( 1 1.25 1.5 2 ) do: [ :scale |
		| physW physH period f targetCanvas |
		physW := (140 * scale) rounded.
		physH := (24 * scale) rounded.
		period := ((3 * scale) rounded max: 2) * 2.
		f := Form extent: physW @ physH depth: 32.
		(FormCanvas on: f) fillColor: sentinel.
		targetCanvas := scale = 1
			                ifTrue: [ FormCanvas on: f ]
			                ifFalse: [ ScalingCanvas formCanvas: (FormCanvas on: f) scale: scale ].
		active fillRectangle: (0 @ 0 extent: 140 @ 24) on: targetCanvas.
		"Every pixel painted (alpha 255, zero sentinel)"
		0 to: physH - 1 do: [ :py |
			0 to: physW - 1 do: [ :px |
				self deny: (f colorAt: px @ py) equals: sentinel.
				self assert: ((f pixelValueAt: px @ py) bitShift: -24) equals: 255 ] ].
		"Horizontal periodicity across multiple tile boundaries in the striped middle band"
		4 * (scale rounded max: 1) to: physH - (5 * (scale rounded max: 1)) do: [ :py |
			0 to: physW - period - 1 do: [ :px |
				self
					assert: (f pixelValueAt: px @ py)
					equals: (f pixelValueAt: (px + period) @ py) ] ] ].

	"3. Wide active headerbar paints outer button-bay caps and side separator hairlines, and updates dynamically on scheme switch"
	form := Form extent: 320 @ 26 depth: 32.
	canvas := FormCanvas on: form.
	canvas fillColor: sentinel.
	active fillRectangle: (0 @ 0 extent: 320 @ 26) on: canvas.
	0 to: 25 do: [ :y |
		0 to: 319 do: [ :x | self deny: (form colorAt: x @ y) equals: sentinel ] ].
	scheme := ModernBluecurveScheme current.
	self
		assert: (form colorAt: 25 @ 13) asHexString asUppercase
		equals: scheme headerbarActiveOuterSide asHexString asUppercase.
	self
		assert: (form colorAt: (320 - 66) @ 13) asHexString asUppercase
		equals: scheme headerbarActiveOuterSide asHexString asUppercase.

	"4. Inactive backdrop headerbar paints every pixel with headerbarBackdrop1 at y=0 (border-top: 0) and headerbarBackdropBottom at y=max"
	canvas fillColor: sentinel.
	inactive fillRectangle: (0 @ 0 extent: 200 @ 24) on: canvas.
	0 to: 23 do: [ :y |
		0 to: 199 do: [ :x | self deny: (form colorAt: x @ y) equals: sentinel ] ].
	self
		assert: (form pixelValueAt: 50 @ 0)
		equals: (255 bitShift: 24)
			+ (((scheme headerbarBackdrop1 red * 255.0) rounded min: 255) bitShift: 16)
			+ (((scheme headerbarBackdrop1 green * 255.0) rounded min: 255) bitShift: 8)
			+ ((scheme headerbarBackdrop1 blue * 255.0) rounded min: 255).
	self
		assert: (form colorAt: 50 @ 23) asHexString asUppercase
		equals: scheme headerbarBackdropBottom asHexString asUppercase.

	"5. Dynamic window-attached activeForWindow: adapts bay widths to actual visible titlebar buttons and omits empty bays when left buttons are absent"
	[
	| w bayFill bays midX |
	w := SystemWindow labelled: 'Dynamic Bay Test'.
	[
	w openInWorld.
	w bounds: (10 @ 10 extent: 360 @ 160).
	World doOneCycleNow.
	bayFill := ModernBluecurveHeaderBarFillStyle activeForWindow: w.
	bays := bayFill bayWidthsFor: w labelArea bounds scale: 1.
	self assert: bays first > 0.
	self assert: bays second > 0.
	midX := w labelArea bounds center x.
	w labelArea submorphs do: [ :m |
		((m isKindOf: MultistateButtonMorph) and: [ m center x < midX ]) ifTrue: [
			m visible: false ] ].
	bays := bayFill bayWidthsFor: w labelArea bounds scale: 1.
	self assert: bays first equals: 0.
	self assert: bays second > 0 ]
		ensure: [ w delete ] ] value
]

{ #category : 'tests' }
ModernBluecurveThemeTest >> testLuxiFontsFallbackIconsToggleAndDirectBeCurrentStateMachine [

	| bluePackClass symbolsPackClass baselinePack priorStockTheme mockThemeClass win |
	bluePackClass := Smalltalk globals at: #BluecurveThemeIcons ifAbsent: [ nil ].
	symbolsPackClass := Smalltalk globals at: #MaterialSymbolsThemeIcons ifAbsent: [ nil ].

	"1. preferredFontSetNames contains only genuine FontsFamilySet names (#ModernBluecurveFonts first)"
	self
		assert: ModernBluecurveTheme new preferredFontSetNames
		equals: #( #ModernBluecurveFonts #LuxiSansFonts #NotoSansFonts #GoogleSans #GoogleSansFonts ).

	"2. Direct ModernBluecurveTheme beCurrent (Settings Browser path) records non-nil previousThemeClass and activates Luxi + BluecurveThemeIcons"
	ModernMorphic uninstall.
	priorStockTheme := PharoDarkTheme.
	priorStockTheme beCurrent.
	"The baseline is a pack that is not one of ours, also in an image where Bluecurve and its icons, or the Material Symbols, are the default"
	(Smalltalk globals at: #MaterialAbstractThemeIcons ifAbsent: [ nil ]) ifNotNil: [ :packs |
		packs installed ifNotNil: [ :pack | pack class uninstall ] ].
	baselinePack := ThemeIcons current.
	ModernMorphic instVarNamed: #previousIconPack put: nil.
	ModernMorphic instVarNamed: #installedMaterialIcons put: nil.
	ModernMorphic useNotoFonts: true.
	ModernMorphic instVarNamed: #useMaterialIcons put: true.

	ModernBluecurveTheme beCurrent.
	self assert: ModernMorphic isBluecurve.
	self assert: ModernMorphic currentMode equals: #bluecurve.
	self assert: (ModernMorphic instVarNamed: #previousThemeClass) identicalTo: priorStockTheme.

	(Smalltalk globals at: #LuxiSansFonts ifAbsent: [ nil ]) ifNotNil: [ :luxi |
		luxi isFreeTypeAvailable ifTrue: [
			self assert: StandardFonts defaultFont familyName equals: 'Luxi Sans'.
			self assert: StandardFonts codeFont familyName equals: 'Noto Sans Mono'.
			self assert: ModernBluecurveFonts isDefault.
			self assert: FontsFamilySet inUse identicalTo: ModernBluecurveFonts.
			"Greek, arrows and mathematical signs in code"
			#( 16r3BB 16r3C0 16r2192 16r2264 ) do: [ :code |
				self deny: (StandardFonts codeFont realFont face ffiGetCharIndex: code) equals: 0 ] ] ].

	"3. Resilient font fallback: a non-FontsFamilySet global or unavailable first candidate falls through cleanly to NotoSansFonts without DNU"
	(Smalltalk globals at: #NotoSansFonts ifAbsent: [ nil ]) ifNotNil: [ :noto |
		noto isFreeTypeAvailable ifTrue: [
			mockThemeClass := Object newAnonymousSubclass.
			mockThemeClass class compileSilently:
				'preferredFontSetNames ^ #( #Object #NonExistentFontSetXYZ #NotoSansFonts )'.
			ModernMorphic activateFontsForTheme: mockThemeClass.
			self assert: StandardFonts defaultFont familyName equals: 'Noto Sans'.
			ModernMorphic activateFontsForTheme: ModernBluecurveTheme.
			(Smalltalk globals at: #LuxiSansFonts ifAbsent: [ nil ]) ifNotNil: [ :luxi |
				luxi isFreeTypeAvailable ifTrue: [
					self assert: StandardFonts defaultFont familyName equals: 'Luxi Sans' ] ] ] ].

	"4. Toggling useMaterialIcons: while Bluecurve is active uninstalls and reinstalls BluecurveThemeIcons cleanly"
	bluePackClass ifNotNil: [
		self assert: bluePackClass isInstalled.
		self assert: UITheme current materialIconsColor isNil.
		ModernMorphic useMaterialIcons: false.
		self deny: bluePackClass isInstalled.
		self assert: ThemeIcons current identicalTo: baselinePack.
		ModernMorphic useMaterialIcons: true.
		self assert: bluePackClass isInstalled ].

	"5. Shadow-free 7px window chrome, live square checkbox vs 28x16 [ I | ] switch dispatch (including Spec2 SpSwitchPresenter), connected folder tabs, ProgressBarMorph, DropListMorph, TaskbarItemMorph clipping inset, and seamless Light <-> Bluecurve <-> Dark swaps"
	win := SystemWindow labelled: 'Bluecurve State Machine'.
	[
	| plainCheck switchBtn enabledSwitchBits disabledSwitchBits focusBtn focusInd btnForm tg tgForm seamY prog drop |
	plainCheck := CheckboxButtonMorph new
		              beCheckbox;
		              selected: true;
		              yourself.
	self deny: (UITheme current isSwitchControl: plainCheck).
	self assert: plainCheck extent equals: 16 @ 16.
	switchBtn := CheckboxButtonMorph new
		             beCheckbox;
		             selected: true;
		             setProperty: #isSwitch toValue: true;
		             yourself.
	self assert: (UITheme current isSwitchControl: switchBtn).
	switchBtn fillStyle: (UITheme current checkboxButtonSelectedFillStyleFor: switchBtn).
	self assert: switchBtn extent equals: 28 @ 16.
	enabledSwitchBits := (UITheme current switchFormSetSelected: true enabled: true) forms first bits copy.
	disabledSwitchBits := (UITheme current switchFormSetSelected: true enabled: false) forms first bits copy.
	self deny: enabledSwitchBits equals: disabledSwitchBits.

	focusBtn := UITheme current
		            newButtonIn: win
		            for: nil
		            getState: nil
		            action: nil
		            arguments: nil
		            getEnabled: nil
		            getLabel: nil
		            help: nil.
	focusBtn label: 'Focus'; bounds: (0 @ 0 extent: 80 @ 26).
	focusInd := UITheme current newFocusIndicatorMorphFor: focusBtn.
	self deny: focusInd isRounded.
	self assert: focusInd isDotted.
	self assert: focusInd focusInset >= 3.
	focusBtn addMorphFront: focusInd.
	btnForm := Form extent: 80 @ 26 depth: 32.
	btnForm fillColor: Color white.
	focusBtn fullDrawOn: (FormCanvas on: btnForm).
	self
		assert: (btnForm colorAt: 40 @ 0) asHexString asUppercase
		equals: ModernBluecurveScheme current darkerBorderColor asHexString asUppercase.
	(Smalltalk globals at: #SpSwitchPresenter ifAbsent: [ nil ]) ifNotNil: [ :spSwitchClass |
		| spSw spSwMorph spCbMorph |
		spSw := spSwitchClass new
			        state: true;
			        yourself.
		spSwMorph := spSw build.
		self assert: (UITheme current isSwitchControl: spSwMorph buttonMorph).
		self assert: spSwMorph buttonMorph extent equals: 28 @ 16.
		(Smalltalk globals at: #SpCheckBoxPresenter ifAbsent: [ nil ]) ifNotNil: [ :spCbClass |
			spCbMorph := (spCbClass new
				              label: 'Check';
				              state: true;
				              yourself) build.
			self deny: (UITheme current isSwitchControl: spCbMorph buttonMorph).
			self assert: spCbMorph buttonMorph extent equals: 16 @ 16 ] ].
	(Smalltalk globals at: #ClyFormatAsReadSwitchMorph ifAbsent: [
		 Smalltalk globals at: #ClySwitchMorph ifAbsent: [ nil ] ]) ifNotNil: [ :clySwitchClass |
		| clySwitch innerBtn |
		clySwitch := clySwitchClass new.
		innerBtn := nil.
		clySwitch allMorphsDo: [ :m |
			(m isKindOf: CheckboxButtonMorph) ifTrue: [ innerBtn := m ] ].
		innerBtn ifNotNil: [
			self assert: (UITheme current isSwitchControl: innerBtn) ] ].

	prog := ProgressBarMorph new.
	self assert: (prog barFillStyle isKindOf: ModernBluecurveBevelFillStyle).
	self
		assert: prog borderStyle color asHexString asUppercase
		equals: ModernBluecurveScheme current borderColor asHexString asUppercase.

	drop := DropListMorph new.
	self assert: ((UITheme current controlButtonNormalFillStyleFor: drop buttonMorph) isKindOf:
			 ModernBluecurveBevelFillStyle).
	self assert: (UITheme current dropListNormalFillStyleFor: drop) asColor equals: Color white.

	self assert: (UITheme current taskbarItemSelectedBorderStyleFor: nil) width >= 2.
	self assert: ((UITheme current taskbarItemNormalFillStyleFor: nil) isKindOf: ModernBluecurveBevelFillStyle).
	self assert: ((UITheme current taskbarItemSelectedMouseOverFillStyleFor: nil) isKindOf: ModernBluecurveBevelFillStyle).
	self assert: UITheme current classExtensionColor equals: UITheme current textColor.
	[
	| tb tbBtn |
	tb := TaskbarMorph new
		      width: 1200;
		      yourself.
	tb orderedTasks: { win taskbarTask }.
	tbBtn := UITheme current newTaskbarButtonIn: tb for: win.
	self assert: (tbBtn width between: 115 and: 175).
	self assert: tbBtn height >= 30.
	self assert: tbBtn clipSubmorphs ] value.
	(Smalltalk globals at: #SpToolbarButtonMorph ifAbsent: [ nil ]) ifNotNil: [ :tbBtnClass |
		| smallBtn fullBtn |
		smallBtn := tbBtnClass new
			            beIconTop;
			            icon: (Form extent: 13 @ 13 depth: 32);
			            label: 'Do it all' font: StandardFonts defaultFont;
			            extent: 45 @ 34;
			            yourself.
		fullBtn := tbBtnClass new
			           beIconTop;
			           icon: (Form extent: 16 @ 16 depth: 32);
			           label: 'Publish' font: StandardFonts defaultFont;
			           extent: 45 @ 34;
			           yourself.
		smallBtn fullBounds.
		fullBtn fullBounds.
		self assert: smallBtn icon extent equals: 16 @ 16.
		self assert: smallBtn labelMorph top equals: fullBtn labelMorph top.
		self assert: smallBtn labelMorph bottom equals: fullBtn labelMorph bottom ].

	tg := TabGroupMorph new.
	tg addPage: ((PanelMorph new color: UITheme current windowColor; yourself)
			 addMorphBack: prog;
			 yourself) label: 'First'.
	tg addPage: PanelMorph new label: 'Second'.
	tg selectedPageIndex: 1.
	win addMorph: tg frame: (0 @ 0 corner: 1 @ 1).
	win openInWorld.
	win bounds: (0 @ 0 extent: 320 @ 200).
	UITheme current
		configureWindowBorderFor: win;
		configureWindowDropShadowFor: win.
	ModernMorphic refreshOpenWindows.
	World doOneCycleNow.
	self assert: (ModernCornerRounder logicalCornerRadiusFor: win) equals: 7.
	self deny: win hasDropShadow.
	tgForm := Form extent: 320 @ 200 depth: 32.
	win fullDrawOn: (FormCanvas on: tgForm).
	seamY := tg contentMorph bounds top rounded.
	self
		assert: (tgForm colorAt: tg selectedTab bounds center x rounded @ seamY) asHexString asUppercase
		equals: ModernBluecurveScheme current bgColor asHexString asUppercase.
	self
		assert: (tgForm colorAt: 280 @ seamY) asHexString asUppercase
		equals: ModernBluecurveScheme current darkerBorderColor asHexString asUppercase.

	ModernMorphic installLight.
	self assert: ModernMorphic isLight.
	self deny: (prog barFillStyle isKindOf: ModernBluecurveBevelFillStyle).
	symbolsPackClass ifNotNil: [
		self assert: symbolsPackClass isInstalled.
		bluePackClass ifNotNil: [ self deny: bluePackClass isInstalled ] ].

	ModernMorphic currentMode: #bluecurve.
	self assert: ModernMorphic isBluecurve.
	self assert: (prog barFillStyle isKindOf: ModernBluecurveBevelFillStyle).
	bluePackClass ifNotNil: [
		self assert: bluePackClass isInstalled.
		symbolsPackClass ifNotNil: [ self deny: symbolsPackClass isInstalled ] ].

	ModernMorphic toggleTheme.
	self assert: ModernMorphic isDark.
	ModernMorphic toggleTheme.
	self assert: ModernMorphic isBluecurve.
	self assert: ModernMorphic verify isEmpty.

	"6. Uninstall restores priorStockTheme (PharoDarkTheme) and baselinePack"
	ModernMorphic uninstall.
	self assert: UITheme current class identicalTo: priorStockTheme.
	bluePackClass ifNotNil: [ self deny: bluePackClass isInstalled ].
	symbolsPackClass ifNotNil: [ self deny: symbolsPackClass isInstalled ].
	self assert: ThemeIcons current identicalTo: baselinePack ]
		ensure: [ win delete ]
]
