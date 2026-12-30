"
I verify `ModernCairoStamps`: bounded LRU eviction and access-order promotion, BitBlt Rule 34 premultiplied alpha compositing without dark halos, one-time un-premultiplication for Rule 24 Morphic `FormSet`s, pure-`Form` SDF fallback parity when Cairo FFI is unavailable, 9-slice soft window shadows, `2x` `ScalingCanvas` physical resolution, and `SessionManager` `startUp:` cache invalidation.
"
Class {
	#name : 'ModernCairoStampsTest',
	#superclass : 'TestCase',
	#instVars : [
		'savedMaxEntries'
	],
	#category : 'ModernMorphic-Tests',
	#package : 'ModernMorphic-Tests'
}

{ #category : 'running' }
ModernCairoStampsTest >> setUp [

	super setUp.
	savedMaxEntries := ModernCairoStamps maxEntries.
	ModernCairoStamps flushCache
]

{ #category : 'running' }
ModernCairoStampsTest >> tearDown [

	ModernCairoStamps maxEntries: savedMaxEntries.
	ModernCairoStamps flushCache.
	super tearDown
]

{ #category : 'tests' }
ModernCairoStampsTest >> testAutomaticInvalidationOnDirectThemeOrScaleChange [

	ModernCairoStamps flushCache.
	ModernCairoStamps atKey: #probeAuto ifAbsentPut: [ 111 ].
	self assert: (ModernCairoStamps lruKeys includes: #probeAuto).
	"Simulate a direct display scale or theme key change without calling ModernMorphic>>refreshOpenWindows"
	ModernCairoStamps instVarNamed: #lastScaleKey put: 999.
	ModernCairoStamps atKey: #afterScale ifAbsentPut: [ 222 ].
	self deny: (ModernCairoStamps lruKeys includes: #probeAuto).
	self assert: (ModernCairoStamps lruKeys includes: #afterScale).
	ModernCairoStamps instVarNamed: #lastThemeKey put: #SimulatedOtherTheme.
	ModernCairoStamps atKey: #afterTheme ifAbsentPut: [ 333 ].
	self deny: (ModernCairoStamps lruKeys includes: #afterScale).
	self assert: (ModernCairoStamps lruKeys includes: #afterTheme)
]

{ #category : 'tests' }
ModernCairoStampsTest >> testBoundedLRUEvictionAndAccessOrder [

	ModernCairoStamps maxEntries: 5.
	1 to: 5 do: [ :i |
		ModernCairoStamps atKey: i ifAbsentPut: [ 'v' , i printString ] ].
	self assert: ModernCairoStamps cacheSize equals: 5.
	self assert: ModernCairoStamps lruKeys equals: #( 1 2 3 4 5 ).
	"Touch key 1 and key 2 so they move to most-recently-used"
	self assert: (ModernCairoStamps atKey: 1 ifAbsentPut: [ 'wrong' ]) equals: 'v1'.
	self assert: (ModernCairoStamps atKey: 2 ifAbsentPut: [ 'wrong' ]) equals: 'v2'.
	self assert: ModernCairoStamps lruKeys equals: #( 3 4 5 1 2 ).
	"Insert 6 and 7 -> keys 3 and 4 must be evicted"
	ModernCairoStamps atKey: 6 ifAbsentPut: [ 'v6' ].
	ModernCairoStamps atKey: 7 ifAbsentPut: [ 'v7' ].
	self assert: ModernCairoStamps cacheSize equals: 5.
	self assert: ModernCairoStamps lruKeys equals: #( 5 1 2 6 7 )
]

{ #category : 'tests' }
ModernCairoStampsTest >> testNineSliceWindowDropShadowDoesNotBleedIntoInterior [

	| form canvas win |
	form := Form extent: 180 @ 140 depth: 32.
	form fillColor: Color white.
	canvas := FormCanvas on: form.
	win := Morph new
		       bounds: (30 @ 30 extent: 120 @ 80);
		       yourself.
	ModernCairoStamps
		drawWindowShadowFor: win
		spread: 10
		offsetY: 3
		radius: 6
		maxAlpha: 0.30
		on: canvas.
	"Center of the window interior stays pure white (never double-darkened)"
	self assert: (form colorAt: 90 @ 70) equals: Color white.
	"Just below the window bottom edge has smooth gray shadow fading outward"
	self assert: (form colorAt: 90 @ 112) luminance < 0.96.
	self assert: (form colorAt: 90 @ 117) luminance > (form colorAt: 90 @ 111) luminance.
	"Far outside the spread stays pure white"
	self assert: (form colorAt: 5 @ 5) equals: Color white
]

{ #category : 'tests' }
ModernCairoStampsTest >> testNoCairoPureFormFallbackParity [

	ModernCairoStamps forceFallbackDuring: [
		| form canvas win fs masks |
		self deny: ModernCairoStamps isCairoAvailable.
		form := Form extent: 160 @ 120 depth: 32.
		form fillColor: Color white.
		canvas := FormCanvas on: form.
		win := Morph new bounds: (30 @ 25 extent: 100 @ 60); yourself.
		ModernCairoStamps
			drawWindowShadowFor: win
			spread: 8
			offsetY: 2
			radius: 6
			maxAlpha: 0.25
			on: canvas.
		ModernCairoStamps
			drawRoundedBox: (40 @ 35 extent: 80 @ 28)
			radius: 6
			fillColor: (Color fromHexString: '0969DA')
			borderColor: (Color fromHexString: '0550AE')
			borderWidth: 1
			on: canvas.
		"Center of button has blue fill; shadow below window darkened white background"
		self assert: (form colorAt: 80 @ 49) blue > 0.7.
		self assert: (form colorAt: 80 @ 87) luminance < 0.98.
		"Window control FormSets render cleanly at 16, 20, 24, 32, 40 px without Cairo"
		#( #close #minimize #maximize #menu ) do: [ :kind |
			fs := ModernCairoStamps windowControlFormSetKind: kind state: #over isDark: false.
			self
				assert: (fs forms collect: [ :f | f extent ]) asArray
				equals: { (16 @ 16). (20 @ 20). (24 @ 24). (32 @ 32). (40 @ 40) }.
			fs forms do: [ :f |
				self assert: (f bits anySatisfy: [ :w | (w bitShift: -24) > 0 ]) ] ].
		#( #checkbox #radio ) do: [ :choiceKind |
			#( true false ) do: [ :sel |
				fs := ModernCairoStamps choiceControlFormSetKind: choiceKind selected: sel isDark: false.
				self assert: fs forms size equals: 5.
				fs forms do: [ :f |
					self assert: (f bits anySatisfy: [ :w | (w bitShift: -24) > 0 ]) ] ] ].
		masks := ModernCairoStamps cornerCoverageRadius: 8 cornerIndex: 1 borderWidth: 1.
		self assert: masks first size equals: 64.
		self assert: masks second size equals: 64.
		self assert: (masks first at: 1) < 64.
		self assert: (masks first at: 64) equals: 255 ]
]

{ #category : 'tests' }
ModernCairoStampsTest >> testRule34PremultipliedAlphaNoDarkHalo [
	"Drawing a white anti-aliased rounded stamp onto a white canvas via Rule 34 must produce pure white everywhere (Rule 24 on premultiplied pixels would double-multiply alpha and leave a gray ring!)"

	| form canvas minChannel |
	form := Form extent: 80 @ 60 depth: 32.
	form fillColor: Color white.
	canvas := FormCanvas on: form.
	ModernCairoStamps
		drawRoundedBox: (10 @ 10 extent: 60 @ 40)
		radius: 10
		fillColor: Color white
		borderColor: Color transparent
		borderWidth: 0
		on: canvas.
	minChannel := 255.
	form bits do: [ :word |
		minChannel := minChannel min: ((word bitShift: -16) bitAnd: 16rFF).
		minChannel := minChannel min: ((word bitShift: -8) bitAnd: 16rFF).
		minChannel := minChannel min: (word bitAnd: 16rFF) ].
	self
		assert: minChannel >= 254
		description: 'Dark alpha halo detected on white-over-white anti-aliased edge: minChannel=' , minChannel printString
]

{ #category : 'tests' }
ModernCairoStampsTest >> testScalingCanvasPhysical2xRoundedBoxAndShadow [

	| backing physCanvas scaling |
	backing := Form extent: 200 @ 120 depth: 32.
	backing fillColor: Color white.
	physCanvas := FormCanvas on: backing.
	scaling := ScalingCanvas formCanvas: physCanvas scale: 2.
	ModernCairoStamps
		drawRoundedBox: (10 @ 10 extent: 80 @ 40)
		radius: 6
		fillColor: (Color fromHexString: '0969DA')
		borderColor: Color transparent
		borderWidth: 0
		on: scaling.
	"Physical center (100@60) is solid accent blue; physical outside corner (20@20) stays white"
	self assert: (backing colorAt: 100 @ 60) blue > 0.8.
	self assert: (backing colorAt: 20 @ 20) equals: Color white
]

{ #category : 'tests' }
ModernCairoStampsTest >> testStartUpFlushesStampCache [

	ModernCairoStamps atKey: #probe ifAbsentPut: [ 123 ].
	self assert: ModernCairoStamps cacheSize equals: 1.
	ModernCairoStamps startUp: false.
	self assert: ModernCairoStamps cacheSize equals: 1.
	ModernCairoStamps startUp: true.
	self assert: ModernCairoStamps cacheSize equals: 0.
	ModernCairoStamps atKey: #probe2 ifAbsentPut: [ 789 ].
	self assert: ModernCairoStamps cacheSize equals: 1.
	ModernCairoStamps shutDown: true.
	self assert: ModernCairoStamps cacheSize equals: 0
]

{ #category : 'tests' }
ModernCairoStampsTest >> testThreeSlicePillDoesNotChurnCacheOnScrollbarResize [
	"Resizing an 8 px scrollbar pill thumb across 10 different heights must reuse one single 3-slice vertical stamp instead of allocating 10 exact-height stamps"

	| form canvas pillColor |
	ModernCairoStamps flushCache.
	form := Form extent: 32 @ 240 depth: 32.
	form fillColor: Color white.
	canvas := FormCanvas on: form.
	pillColor := (Color fromHexString: '565F89') alpha: 0.72.
	#( 36 48 60 75 92 110 128 145 170 200 ) do: [ :thumbHeight |
		ModernCairoStamps
			drawRoundedBox: (4 @ 4 extent: 6 @ thumbHeight)
			radius: 3
			fillColor: pillColor
			borderColor: Color transparent
			borderWidth: 0
			on: canvas ].
	self assert: ModernCairoStamps cacheSize equals: 1.
	self assert: (form colorAt: 7 @ 100) luminance < 0.85
]

{ #category : 'tests' }
ModernCairoStampsTest >> testThemeChangeInvalidatesCache [

	| saved |
	saved := UITheme current class.
	[
	ModernCairoStamps atKey: #probe ifAbsentPut: [ 456 ].
	self assert: (ModernCairoStamps lruKeys includes: #probe).
	ModernMorphic refreshOpenWindows.
	self deny: (ModernCairoStamps lruKeys includes: #probe) ]
		ensure: [
			UITheme current class == saved ifFalse: [ saved beCurrent ] ]
]

{ #category : 'tests' }
ModernCairoStampsTest >> testUnpremultiplyFormForRule24Callers [

	| premul straight word form canvas minChannel fs |
	premul := Form extent: 3 @ 1 depth: 32.
	premul bits at: 1 put: 0.
	"50% alpha white in premultiplied ARGB32: A=128, R=128, G=128, B=128"
	premul bits at: 2 put: ((128 bitShift: 24) bitOr: ((128 bitShift: 16) bitOr: ((128 bitShift: 8) bitOr: 128))).
	premul bits at: 3 put: 16rFFFFFFFF.
	straight := ModernCairoStamps unpremultiplyForm: premul.
	self assert: (straight bits at: 1) equals: 0.
	word := straight bits at: 2.
	self assert: ((word bitShift: -24) bitAnd: 16rFF) equals: 128.
	self assert: (((word bitShift: -16) bitAnd: 16rFF) between: 254 and: 255).
	self assert: (straight bits at: 3) equals: 16rFFFFFFFF.
	"Compositing un-premultiplied 50% white over white via Rule 24 (translucentImage:) stays white without darkening"
	form := Form extent: 10 @ 10 depth: 32.
	form fillColor: Color white.
	canvas := FormCanvas on: form.
	canvas translucentImage: straight at: 2 @ 2.
	minChannel := 255.
	form bits do: [ :w | minChannel := minChannel min: (w bitAnd: 16rFF) ].
	self assert: minChannel >= 254.
	fs := ModernCairoStamps windowControlFormSetKind: #close state: #over isDark: false.
	self assert: fs extent equals: 16 @ 16.
	self assert: fs forms size equals: 5
]

{ #category : 'tests' }
ModernCairoStampsTest >> testAdwaitaWindowControlsAndFilledDotRadioInCairoAndFallback [

	| winFs radioFs checkFs midPixel discPixel |
	#( false true ) do: [ :forceFb |
		ModernCairoStamps forceFallbackDuring: [
			forceFb ifFalse: [ ModernCairoStamps instVarNamed: #forceFallback put: false ].
			ModernCairoStamps flushCache.
			winFs := ModernCairoStamps
				         windowControlFormSetKind: #close
				         state: #normal
				         isDark: false
				         style: #adwaita.
			self assert: winFs extent equals: 16 @ 16.
			self assert: winFs forms size equals: 5.
			"Normal Adwaita circular pill disc is opaque light gray around the glyph (non-transparent at 32x32 edge inside circle)"
			discPixel := (winFs forms at: 4) pixelValueAt: 16 @ 5.
			self assert: ((discPixel bitShift: -24) bitAnd: 16rFF) > 200.

			radioFs := ModernCairoStamps
				           choiceControlFormSetKind: #radio
				           selected: true
				           isDark: false
				           style: #adwaita.
			self assert: radioFs forms size equals: 5.
			"GTK4 / Libadwaita selected radio has a white center dot inside a #3584E4 filled disc"
			midPixel := (radioFs forms at: 4) pixelValueAt: 16 @ 16.
			self assert: ((midPixel bitShift: -16) bitAnd: 16rFF) > 230.
			self assert: ((midPixel bitShift: -8) bitAnd: 16rFF) > 230.
			self assert: (midPixel bitAnd: 16rFF) > 230.

			checkFs := ModernCairoStamps
				           choiceControlFormSetKind: #checkbox
				           selected: true
				           isDark: false
				           style: #adwaita.
			self assert: checkFs forms size equals: 5 ] ]
]

{ #category : 'tests' }
ModernCairoStampsTest >> testAdwaitaGtkSwitchOnOffKnobPlacementInCairoAndFallback [

	| onFs offFs onForm offForm leftPx rightPx |
	#( false true ) do: [ :forceFb |
		ModernCairoStamps forceFallbackDuring: [
			forceFb ifFalse: [ ModernCairoStamps instVarNamed: #forceFallback put: false ].
			ModernCairoStamps flushCache.
			onFs := ModernCairoStamps switchControlFormSetSelected: true isDark: false.
			offFs := ModernCairoStamps switchControlFormSetSelected: false isDark: false.
			self assert: onFs extent equals: 28 @ 16.
			self assert: offFs extent equals: 28 @ 16.
			self assert: onFs forms size equals: 5.
			"At 2x (56x32): ON has white knob on right (x=40, y=16) and Adwaita blue track on left (x=14, y=16)"
			onForm := onFs forms at: 4.
			rightPx := onForm pixelValueAt: 40 @ 16.
			leftPx := onForm pixelValueAt: 14 @ 16.
			self assert: ((rightPx bitShift: -16) bitAnd: 16rFF) > 235.
			self assert: ((rightPx bitShift: -8) bitAnd: 16rFF) > 235.
			self assert: (rightPx bitAnd: 16rFF) > 235.
			self assert: (leftPx bitAnd: 16rFF) > ((leftPx bitShift: -16) bitAnd: 16rFF).
			"OFF has white knob on left (x=16, y=16) and neutral gray track on right (x=42, y=16)"
			offForm := offFs forms at: 4.
			leftPx := offForm pixelValueAt: 16 @ 16.
			rightPx := offForm pixelValueAt: 42 @ 16.
			self assert: ((leftPx bitShift: -16) bitAnd: 16rFF) > 235.
			self assert: ((rightPx bitShift: -16) bitAnd: 16rFF) < 225 ] ]
]

{ #category : 'tests' }
ModernCairoStampsTest >> testMaterial3SwitchRadioAndWindowControlsInCairoAndFallback [

	| winFs radioFs onFs offFs onForm offForm leftPx rightPx midPx |
	#( false true ) do: [ :forceFb |
		ModernCairoStamps forceFallbackDuring: [
			forceFb ifFalse: [ ModernCairoStamps instVarNamed: #forceFallback put: false ].
			ModernCairoStamps flushCache.
			winFs := ModernCairoStamps
				         windowControlFormSetKind: #close
				         state: #normal
				         isDark: false
				         style: #material3.
			self assert: winFs extent equals: 16 @ 16.
			self assert: winFs forms size equals: 5.
			"Material 3 circular tonal disc is opaque cool-tinted around the glyph"
			midPx := (winFs forms at: 4) pixelValueAt: 16 @ 5.
			self assert: ((midPx bitShift: -24) bitAnd: 16rFF) > 200.

			"Material 3 selected radio uses classic ring + primary blue center dot"
			radioFs := ModernCairoStamps
				           choiceControlFormSetKind: #radio
				           selected: true
				           isDark: false
				           style: #material3.
			self assert: radioFs forms size equals: 5.
			midPx := (radioFs forms at: 4) pixelValueAt: 16 @ 16.
			self assert: (midPx bitAnd: 16rFF) > ((midPx bitShift: -16) bitAnd: 16rFF).

			"Material 3 Switch ON (#0B57D0 track + right white thumb) and OFF (outlined #E1E3E1 track + darker #747775 left thumb)"
			onFs := ModernCairoStamps switchControlFormSetSelected: true isDark: false style: #material3.
			offFs := ModernCairoStamps switchControlFormSetSelected: false isDark: false style: #material3.
			self assert: onFs extent equals: 28 @ 16.
			self assert: offFs extent equals: 28 @ 16.
			onForm := onFs forms at: 4.
			leftPx := onForm pixelValueAt: 14 @ 16.
			self assert: (leftPx bitAnd: 16rFF) > ((leftPx bitShift: -16) bitAnd: 16rFF).
			offForm := offFs forms at: 4.
			leftPx := offForm pixelValueAt: 16 @ 16.
			rightPx := offForm pixelValueAt: 42 @ 16.
			self assert: ((leftPx bitShift: -16) bitAnd: 16rFF) < 160.
			self assert: ((rightPx bitShift: -16) bitAnd: 16rFF) > 200 ] ]
]

{ #category : 'tests' }
ModernCairoStampsTest >> testDefaultLightChoiceAndWindowControlsAreNeutralGrayInCairoAndFallback [

	| assertNeutralGray winFs checkOn checkOff radioOn radioOff |
	assertNeutralGray := [ :form |
		                     | nonTransparent |
		                     form unhibernate.
		                     nonTransparent := form bits select: [ :w | (w bitShift: -24) > 0 ].
		                     self assert: nonTransparent isNotEmpty.
		                     nonTransparent do: [ :w |
			                     | r g b |
			                     r := (w bitShift: -16) bitAnd: 16rFF.
			                     g := (w bitShift: -8) bitAnd: 16rFF.
			                     b := w bitAnd: 16rFF.
			                     self assert: (r - g) abs <= 1.
			                     self assert: (g - b) abs <= 1 ] ].
	#( false true ) do: [ :forceFb |
		ModernCairoStamps forceFallbackDuring: [
			forceFb ifFalse: [ ModernCairoStamps instVarNamed: #forceFallback put: false ].
			ModernCairoStamps flushCache.
			winFs := ModernCairoStamps windowControlFormSetKind: #close state: #normal isDark: false.
			checkOn := ModernCairoStamps choiceControlFormSetKind: #checkbox selected: true isDark: false.
			checkOff := ModernCairoStamps choiceControlFormSetKind: #checkbox selected: false isDark: false.
			radioOn := ModernCairoStamps choiceControlFormSetKind: #radio selected: true isDark: false.
			radioOff := ModernCairoStamps choiceControlFormSetKind: #radio selected: false isDark: false.
			{ winFs. checkOn. checkOff. radioOn. radioOff } do: [ :fs |
				fs forms do: [ :f | assertNeutralGray value: f ] ] ] ]
]
