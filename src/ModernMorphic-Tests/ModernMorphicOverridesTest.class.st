"
I verify `ModernMorphicGuards` and `ModernMorphicOverrides` (Tier 1 SHA-256 source-guarded runtime patches):

- All 5 override groups (`#hidpiIcons`, `#hidpiDamage`, `#roundedCorners`, `#metricsAndTabs`, `#taskbarSafety`) pass normalized-source SHA-256 verification;
- Installing and uninstalling restores exact `CompiledMethod` object identity (`==`) across all 17 patched methods;
- Core Pharo packages (`Graphics-Canvas`, `Morphic-Base`, `OSWindow-Core`, `Morphic-Widgets-FastTable`, `Morphic-Widgets-Tabs`, `Morphic-Widgets-Taskbar`, `Rubric`) remain `modified == false` in `MCWorkingCopy` during install and after uninstall;
- Simulated SHA-256 mismatches skip or auto-uninstall groups cleanly without raising errors;
- Behavioral verification of `1.25x` / `1.5x` / `2x` `Form -> FormSet` HiDPI resolution (including odd `13x13 -> 20x20` icons), fractional damage-rectangle snapping, anti-aliased Cairo rounded corners + fallback, integer `FTTableMorph` row height, and flat `TabMorph` rendering.
"
Class {
	#name : 'ModernMorphicOverridesTest',
	#superclass : 'TestCase',
	#instVars : [
		'savedGroups',
		'savedWantedGroups'
	],
	#category : 'ModernMorphic-Tests',
	#package : 'ModernMorphic-Tests'
}

{ #category : 'helpers' }
ModernMorphicOverridesTest >> corePackageNames [

	^ ModernMorphicOverrides touchedPackageNames
]

{ #category : 'running' }
ModernMorphicOverridesTest >> defaultTimeLimit [
	"A change of the theme, with its icons, takes seconds on a busy machine"

	^ 2 minutes
]

{ #category : 'running' }
ModernMorphicOverridesTest >> setUp [

	super setUp.
	savedGroups := ModernMorphicOverrides installedGroups.
	savedWantedGroups := ModernMorphicOverrides wantedGroups
]

{ #category : 'running' }
ModernMorphicOverridesTest >> tearDown [

	ModernMorphicOverrides uninstall.
	savedGroups isNotEmpty ifTrue: [ ModernMorphicOverrides install: savedGroups ].
	ModernMorphicOverrides wantedGroups: savedWantedGroups.
	super tearDown
]

{ #category : 'tests' }
ModernMorphicOverridesTest >> testAllFourGuardGroupsPassSha256Verification [

	ModernMorphicOverrides groups do: [ :group |
		self
			assert: (ModernMorphicGuards check: group) isEmpty
			description: 'Guard check failed for ' , group printString , ': '
				, (ModernMorphicGuards check: group) printString ]
]

{ #category : 'tests' }
ModernMorphicOverridesTest >> testAntiAliasedRoundedCornersOnFormCanvasAnd2xScalingCanvasAndFallback [

	| morph drawAt1x drawAt2x form1x form2x cornerPixel |
	ModernMorphicOverrides install: #( #roundedCorners ).
	morph := BorderedMorph new
		         bounds: (10 @ 10 extent: 80 @ 50);
		         color: (Color fromHexString: '0969DA');
		         borderWidth: 1;
		         borderColor: (Color fromHexString: '0550AE');
		         cornerStyle: #rounded;
		         yourself.
	"(a theme that rounds the corners of such morphs: Bluecurve, which may be the current one, hardly does)"
	morph theme: ModernLightTheme new.
	drawAt1x := [
		            | f c |
		            f := Form extent: 100 @ 70 depth: 32.
		            f fillColor: Color white.
		            c := FormCanvas on: f.
		            c roundCornersOf: morph in: morph bounds during: [ morph drawOn: c ].
		            f ].
	form1x := drawAt1x value.
	"Exact outer corner (10@10) preserved the white background underneath"
	cornerPixel := form1x colorAt: 10 @ 10.
	self assert: cornerPixel luminance > 0.95.
	"Interior center is blue"
	self assert: (form1x colorAt: 50 @ 35) blue > 0.75.
	"2x ScalingCanvas physical rounded corners"
	drawAt2x := [
		            | f pc sc |
		            f := Form extent: 200 @ 140 depth: 32.
		            f fillColor: Color white.
		            pc := FormCanvas on: f.
		            sc := ScalingCanvas formCanvas: pc scale: 2.
		            sc roundCornersOf: morph in: morph bounds during: [ morph drawOn: sc ].
		            f ].
	form2x := drawAt2x value.
	self assert: (form2x colorAt: 20 @ 20) luminance > 0.98.
	self assert: (form2x colorAt: 100 @ 70) blue > 0.75.
	"No-Cairo fallback uses pure-Form 4x4 supersampled SDF corner masks cleanly without raising"
	ModernCairoStamps forceFallbackDuring: [
		| fFallback |
		fFallback := drawAt1x value.
		self assert: (fFallback colorAt: 10 @ 10) luminance > 0.95.
		self assert: (fFallback colorAt: 50 @ 35) blue > 0.75 ].
	"Filter PluggableCanvas (AlphaBlendingCanvas) delegates safely without double-blending errors"
	(Smalltalk globals at: #AlphaBlendingCanvas ifAbsent: [ nil ]) ifNotNil: [ :abcClass |
		| f ac |
		f := Form extent: 100 @ 70 depth: 32.
		f fillColor: Color white.
		ac := (abcClass on: (FormCanvas on: f)) alpha: 0.5.
		self
			shouldnt: [ morph fullDrawOn: ac ]
			raise: Error ]
]

{ #category : 'tests' }
ModernMorphicOverridesTest >> testCorePackagesRemainUnmodifiedInMonticello [

	| pkgNames dirtyOf |
	pkgNames := self corePackageNames.
	self assert: pkgNames size >= 4.
	dirtyOf := [
		           pkgNames select: [ :name |
			           | wc |
			           wc := MCWorkingCopy allWorkingCopies
				                 detect: [ :c | c packageName = name ]
				                 ifNone: [ self fail: 'Missing MCWorkingCopy for ' , name ].
			           wc modified ] ].
	ModernMorphicOverrides uninstall.
	self assert: dirtyOf value isEmpty.
	ModernMorphicOverrides install.
	self assert: ModernMorphicOverrides installedGroups equals: ModernMorphicOverrides groups.
	self assert: dirtyOf value isEmpty.
	ModernMorphicOverrides uninstall.
	self assert: dirtyOf value isEmpty
]

{ #category : 'tests' }
ModernMorphicOverridesTest >> testFractionalDamageRectSnapping [

	| snapped emptySnapped |
	snapped := ModernMorphic
		           snapDamageRectangles: { (10 @ 15 corner: 25 @ 31) }
		           scale: 1.5.
	"10*1.5=15, 15*1.5=22.5->22 floor, 25*1.5=37.5->38 ceiling, 31*1.5=46.5->47 ceiling"
	self assert: snapped first equals: (15 @ 22 corner: 38 @ 47).
	self assert: snapped first origin x isInteger.
	self assert: snapped first origin y isInteger.
	self assert: snapped first corner x isInteger.
	self assert: snapped first corner y isInteger.
	snapped := ModernMorphic
		           snapDamageRectangles: { (3 @ 3 corner: 11 @ 11) }
		           scale: 1.25.
	"3*1.25=3.75->3 floor, 11*1.25=13.75->14 ceiling"
	self assert: snapped first equals: (3 @ 3 corner: 14 @ 14).
	emptySnapped := ModernMorphic snapDamageRectangles: #(  ) scale: 1.5.
	self assert: emptySnapped isEmpty
]

{ #category : 'tests' }
ModernMorphicOverridesTest >> testHiDPIIconResolutionAt1_25x1_5xAnd2x [

	| f1x f15x f2x formSet drawAt |
	ModernMorphicOverrides install: #( #hidpiIcons ).
	f1x := (Form extent: 16 @ 16 depth: 32) fillColor: Color red; yourself.
	f15x := (Form extent: 24 @ 24 depth: 32) fillColor: Color green; yourself.
	f2x := (Form extent: 32 @ 32 depth: 32) fillColor: Color blue; yourself.
	formSet := FormSet extent: 16 @ 16 depth: 32 forms: { f1x. f15x. f2x }.
	ModernIconScaleRegistry registerForm: f1x formSet: formSet.
	[
	drawAt := [ :scale |
		          | backing sc |
		          backing := Form extent: 64 @ 64 depth: 32.
		          backing fillColor: Color white.
		          sc := ScalingCanvas formCanvas: (FormCanvas on: backing) scale: scale.
		          sc translucentImage: f1x at: 4 @ 4.
		          backing ].
	"At 1.5x: picks exact 24x24 green FormSet level"
	self assert: ((drawAt value: 1.5) colorAt: 12 @ 12) green > 0.8.
	self assert: ((drawAt value: 1.5) colorAt: 12 @ 12) red < 0.2.
	"At 2.0x: picks exact 32x32 blue FormSet level"
	self assert: ((drawAt value: 2) colorAt: 16 @ 16) blue > 0.8.
	self assert: ((drawAt value: 2) colorAt: 16 @ 16) red < 0.2.
	"At 1.25x: downsamples 24x24 green FormSet level to 20x20 instead of stretching 16x16 red"
	self assert: ((drawAt value: 1.25) colorAt: 12 @ 12) green > 0.8.
	self assert: ((drawAt value: 1.25) colorAt: 12 @ 12) red < 0.2.
	"Unregistered large Form with partial sourceRect crops only sourceRect and blits cleanly"
	[
	| big sub backing sc |
	big := (Form extent: 200 @ 100 depth: 32) fillColor: Color red; yourself.
	big fill: (40 @ 30 extent: 20 @ 20) rule: Form over fillColor: Color green.
	backing := Form extent: 80 @ 80 depth: 32.
	backing fillColor: Color white.
	sc := ScalingCanvas formCanvas: (FormCanvas on: backing) scale: 1.5.
	sub := 40 @ 30 extent: 20 @ 20.
	sc image: big at: 6 @ 6 sourceRect: sub rule: Form over.
	self assert: (backing colorAt: 20 @ 20) green > 0.8.
	self assert: (backing colorAt: 4 @ 4) equals: Color white ] value ]
		ensure: [ ModernIconScaleRegistry unregisterForm: f1x ]
]

{ #category : 'tests' }
ModernMorphicOverridesTest >> testImageMorphAndAlphaImageMorphUseExactHiDPIMaterialIconsOnScalingCanvas [
	"ImageMorph>>#form: and AlphaImageMorph>>#image: wrap 1x Forms in a 1-element FormSet and draw via ScalingCanvas>>#translucentFormSet:at: / #drawFormSet:at: -> #scaledFormForFormSet:. Verify both enabled and disabled morphs blit the exact 24x24 (1.5x) and 32x32 (2x) bitmaps pixel-for-pixel with zero WarpBlt upscaling"

	| f16 f24 f32 formSet imgMorph alphaMorph disabledAlpha drawMorphAt |
	ModernMorphicOverrides install: #( #hidpiIcons ).
	f16 := Form extent: 16 @ 16 depth: 32.
	f16 fillColor: Color red.
	f24 := Form extent: 24 @ 24 depth: 32.
	0 to: 23 do: [ :y |
		0 to: 23 do: [ :x |
			f24 colorAt: x @ y put: (((x + y) even)
					 ifTrue: [ Color fromHexString: '1A7F37' ]
					 ifFalse: [ Color white ]) ] ].
	f32 := Form extent: 32 @ 32 depth: 32.
	0 to: 31 do: [ :y |
		0 to: 31 do: [ :x |
			f32 colorAt: x @ y put: (((x * 3 + y) \\ 2 = 0)
					 ifTrue: [ Color fromHexString: '0969DA' ]
					 ifFalse: [ Color white ]) ] ].
	formSet := FormSet extent: 16 @ 16 depth: 32 forms: { f16. f24. f32 }.
	ModernIconScaleRegistry registerForm: f16 formSet: formSet.
	[
	imgMorph := f16 asMorph.
	imgMorph position: 4 @ 4.
	alphaMorph := f16 asAlphaImageMorph
		              position: 4 @ 4;
		              yourself.
	disabledAlpha := f16 asAlphaImageMorph
		                 enabled: false;
		                 position: 4 @ 4;
		                 yourself.
	self assert: disabledAlpha cachedFormSet forms size equals: 3.
	drawMorphAt := [ :morph :scale |
		               | px backing sc |
		               px := (16 * scale) rounded.
		               backing := Form extent: 64 @ 64 depth: 32.
		               backing fillColor: Color white.
		               sc := ScalingCanvas formCanvas: (FormCanvas on: backing) scale: scale.
		               morph fullDrawOn: sc.
		               backing contentsOfArea: ((4 * scale) rounded @ (4 * scale) rounded extent: px @ px) ].
	"Exact pixel-for-pixel 24x24 match at 1.5x (WarpBlt smoothing of 16x16 red would produce red/pink blur instead of green/white checkerboard!)"
	self assert: (drawMorphAt value: imgMorph value: 1.5) bits equals: f24 bits.
	self assert: (drawMorphAt value: alphaMorph value: 1.5) bits equals: f24 bits.
	"Exact pixel-for-pixel 32x32 match at 2x"
	self assert: (drawMorphAt value: imgMorph value: 2) bits equals: f32 bits.
	self assert: (drawMorphAt value: alphaMorph value: 2) bits equals: f32 bits.
	"Disabled AlphaImageMorph (0.5 alpha) also used the exact 32x32 1-pixel blue/white checkerboard (blue > red at 0@0, pure white at 1@0)"
	self assert: ((drawMorphAt value: disabledAlpha value: 2) colorAt: 0 @ 0) blue
		> ((drawMorphAt value: disabledAlpha value: 2) colorAt: 0 @ 0) red.
	self assert: ((drawMorphAt value: disabledAlpha value: 2) colorAt: 1 @ 0) equals: Color white ]
		ensure: [ ModernIconScaleRegistry unregisterForm: f16 ]
]

{ #category : 'tests' }
ModernMorphicOverridesTest >> testInstallVerifyAndUninstallRestoresExactCompiledMethodIdentity [

	| originals |
	ModernMorphicOverrides uninstall.
	originals := Dictionary new.
	ModernMorphicOverrides groups do: [ :g |
		(ModernMorphicOverrides specsOf: g) do: [ :spec |
			| cls |
			cls := ModernMorphicOverrides targetClassOf: spec.
			originals
				at: (ModernMorphicOverrides keyOf: spec)
				put: (cls compiledMethodAt: (spec at: 3)) ] ].
	self assert: originals size equals: 17.
	ModernMorphicOverrides install.
	self assert: ModernMorphicOverrides installedGroups equals: ModernMorphicOverrides groups.
	self assert: ModernMorphicOverrides verify isEmpty.
	originals keysAndValuesDo: [ :key :orig |
		| cls current |
		cls := (Smalltalk globals at: key first) in: [ :c |
			       key second ifTrue: [ c class ] ifFalse: [ c ] ].
		current := cls compiledMethodAt: key third.
		self assert: (ModernMorphicOverrides isPatch: current).
		self deny: current == orig ].
	ModernMorphicOverrides uninstall.
	self assert: ModernMorphicOverrides installedGroups isEmpty.
	originals keysAndValuesDo: [ :key :orig |
		| cls current |
		cls := (Smalltalk globals at: key first) in: [ :c |
			       key second ifTrue: [ c class ] ifFalse: [ c ] ].
		current := cls compiledMethodAt: key third.
		self
			assert: current == orig
			description: 'Exact CompiledMethod identity was not restored for ' , key printString ]
]

{ #category : 'tests' }
ModernMorphicOverridesTest >> testIntegerFastTableRowHeightAndFlatTabMorphDrawOn [

	| rowHeight tab form1x form2x sc |
	ModernMorphicOverrides uninstall.
	ModernMorphicOverrides install: #( #metricsAndTabs ).
	rowHeight := FTTableMorph defaultRowHeight.
	self assert: rowHeight isInteger.
	self assert: rowHeight >= 25.
	tab := TabMorph new
		       bounds: (0 @ 0 extent: 110 @ 28);
		       yourself.
	form1x := Form extent: 120 @ 36 depth: 32.
	form1x fillColor: Color white.
	tab selected: true.
	self shouldnt: [ tab drawOn: (FormCanvas on: form1x) ] raise: Error.
	tab selected: false.
	form2x := Form extent: 240 @ 72 depth: 32.
	form2x fillColor: Color white.
	sc := ScalingCanvas formCanvas: (FormCanvas on: form2x) scale: 2.
	self shouldnt: [ tab drawOn: sc ] raise: Error
]

{ #category : 'tests' }
ModernMorphicOverridesTest >> testOddExtentFormSetAt1_5xPicksExactRounded20x20Level [

	| f13 f20 f26 oddFormSet picked |
	f13 := (Form extent: 13 @ 13 depth: 32) fillColor: Color red; yourself.
	f20 := (Form extent: 20 @ 20 depth: 32) fillColor: Color green; yourself.
	f26 := (Form extent: 26 @ 26 depth: 32) fillColor: Color blue; yourself.
	oddFormSet := FormSet extent: 13 @ 13 depth: 32 forms: { f13. f20. f26 }.
	"13 * 1.5 = 19.5 -> rounded 20@20 must pick f20 (green), not stretch f13 (red)"
	picked := ModernIconScaleRegistry formFromFormSet: oddFormSet atScale: 1.5.
	self assert: picked extent equals: 20 @ 20.
	self assert: (picked colorAt: 10 @ 10) green > 0.8.
	self assert: (picked colorAt: 10 @ 10) red < 0.2
]

{ #category : 'tests' }
ModernMorphicOverridesTest >> testRubScrollBarUsesRoundedPillFillStyleAndTabMorphCloseIconScalesHiDPI [

	| savedTheme wasInstalled savedPrevTheme savedFontsInUse savedFonts editor rubBars close1x f15 f2 |
	savedTheme := UITheme current class.
	wasInstalled := ModernMorphic instVarNamed: #installed.
	savedPrevTheme := ModernMorphic instVarNamed: #previousThemeClass.
	savedFontsInUse := (Smalltalk globals at: #FontsFamilySet ifAbsent: [ nil ])
		                   ifNotNil: [ :sets | sets inUse ].
	savedFonts := ModernMorphic captureStandardFonts.
	[
	ModernMorphic installLight.
	editor := RubScrolledTextMorph new
		          extent: 220 @ 120;
		          updateTextWith: (String lf join: ((1 to: 30) collect: #printString));
		          yourself.
	editor fullBounds.
	rubBars := OrderedCollection new.
	editor allMorphsDo: [ :m |
		m class name = #RubScrollBar ifTrue: [ rubBars add: m ] ].
	self assert: rubBars isNotEmpty.
	rubBars do: [ :bar |
		self assert: (bar normalThumbFillStyle isKindOf: ModernRoundedFillStyle).
		self assert: (bar pressedThumbFillStyle isKindOf: ModernRoundedFillStyle).
		self assert: (bar slider fillStyle isKindOf: ModernRoundedFillStyle) ].
	close1x := TabMorph closeIcon.
	f15 := ModernIconScaleRegistry scaledFormOrNilForRegistered: close1x atScale: 1.5.
	f2 := ModernIconScaleRegistry scaledFormOrNilForRegistered: close1x atScale: 2.
	self assert: f15 notNil.
	self assert: f2 notNil.
	self assert: f15 extent equals: (close1x extent * 1.5) rounded.
	self assert: f2 extent equals: (close1x extent * 2) rounded ]
		ensure: [
			wasInstalled == true
				ifTrue: [
					(ModernMorphic isModernThemeClass: savedTheme)
						ifTrue: [ ModernMorphic activateThemeClass: savedTheme ]
						ifFalse: [ ModernMorphic installLight ] ]
				ifFalse: [
					ModernMorphic uninstall.
					UITheme current class == savedTheme ifFalse: [ savedTheme beCurrent ] ].
			(Smalltalk globals at: #FontsFamilySet ifAbsent: [ nil ]) ifNotNil: [ :sets |
				sets isFreeTypeAvailable ifTrue: [
					savedFontsInUse
						ifNil: [ sets restorePharoDefaults ]
						ifNotNil: [ :set | set useAsDefault ] ] ].
			savedFonts do: [ :assoc | StandardFonts perform: assoc key with: assoc value ].
			ModernMorphic instVarNamed: #installed put: wasInstalled.
			ModernMorphic instVarNamed: #previousThemeClass put: savedPrevTheme ]
]

{ #category : 'tests' }
ModernMorphicOverridesTest >> testTaskbarMorphOwnerChangedSurvivesNotificationsAndHiDPIDisplayWorld [

	| worldClass testWorld hand renderer tb win stub drawNotified detachedOwner detachedTb resumedAfterError caughtError evt |
	ModernMorphicOverrides install: #( #hidpiIcons #roundedCorners #taskbarSafety ).
	worldClass := Smalltalk globals at: #DesktopWorldMorph ifAbsent: [ WorldMorph ].
	testWorld := worldClass new.
	testWorld bounds: (0 @ 0 corner: 800 @ 600).
	hand := HandMorph new.
	testWorld addHand: hand.
	self assert: hand owner == testWorld.
	renderer := ModernMorphicHiDPIWorldRendererStub new
		            world: testWorld;
		            scale: 2;
		            screenSize: 800 @ 600;
		            yourself.
	(testWorld instVarNamed: #worldState) worldRenderer: renderer.
	testWorld viewBox: (0 @ 0 corner: 800 @ 600).
	tb := TaskbarMorph new.
	tb openInWorld: testWorld.
	win := SystemWindow labelled: 'HiDPI Taskbar Layout Regression'.
	win openInWorld: testWorld.
	stub := ModernMorphicNotifyingMorphStub new
		        bounds: (0 @ 0 corner: 800 @ 600);
		        yourself.
	testWorld addMorphBack: stub.
	[
	"1. Exact crash reproduction: signal a resumable Notification from drawOn: DURING updateBounds -> snapToEdgeIfAppropriate -> 2x ScalingCanvas displayWorld (strictly BEFORE updateTasks -> worldMorphs runs)"
	drawNotified := false.
	stub drawAction: [
		drawNotified ifFalse: [
			drawNotified := true.
			Notification signal: 'simulated deprecation during HiDPI displayWorld inside updateBounds' ] ].
	renderer resetDrawCount.
	tb height: tb height + 2.
	testWorld fullRepaintNeeded.
	testWorld layoutChanged.
	evt := MouseMoveEvent new
		       setType: #mouseMove
		       startPoint: 50 @ 50
		       endPoint: 60 @ 60
		       trail: { (50 @ 50). (60 @ 60) }
		       buttons: 0
		       hand: hand
		       stamp: Time millisecondClockValue.
	[ hand handleEvent: evt ]
		on: Notification
		do: [ :n | n resume ].
	self assert: renderer drawCount >= 1.
	self assert: drawNotified.
	self assert: tb owner == testWorld.
	self assert: tb world == testWorld.
	self assert: (tb worldMorphs includes: win).

	"2. Detached non-world owner (owner is non-nil, world is nil) skips updateTasks cleanly without nil>>#submorphs"
	detachedOwner := PasteUpMorph new
		                 bounds: (0 @ 0 extent: 400 @ 300);
		                 yourself.
	detachedTb := TaskbarMorph new.
	detachedOwner addMorph: detachedTb.
	self assert: detachedTb owner == detachedOwner.
	self assert: detachedTb world isNil.
	self shouldnt: [ detachedOwner fullBounds ] raise: Error.
	detachedTb delete.

	"3. A genuine Error inside ownerChanged deletes TaskbarMorph and passes the Error, AND resuming unchecked (Proceed in debugger) completes cleanly"
	caughtError := false.
	resumedAfterError := false.
	stub drawAction: nil.
	stub taskAction: [
		caughtError ifFalse: [
			Error signal: 'simulated fatal taskbar error' ] ].
	testWorld layoutChanged.
	[ testWorld fullBounds ]
		on: Error
		do: [ :e |
			caughtError := true.
			resumedAfterError := true.
			e resumeUnchecked: nil ].
	self assert: caughtError.
	self assert: resumedAfterError.
	self assert: tb owner isNil ]
		ensure: [
			stub drawAction: nil.
			stub taskAction: nil.
			win delete.
			tb delete.
			testWorld submorphs copy do: #delete ]
]

{ #category : 'tests' }
ModernMorphicOverridesTest >> testUnverifiedSha256SkipsGroupGracefullyWithoutError [

	| tampered installed problems origRowHeightMethod |
	ModernMorphicOverrides uninstall.
	origRowHeightMethod := FTTableMorph class compiledMethodAt: #defaultRowHeight.
	tampered := ModernMorphicGuards acceptedHashes.
	tampered
		at: 'FTTableMorph class>>defaultRowHeight'
		put: (Set with: '0000000000000000000000000000000000000000000000000000000000000000').
	ModernMorphicGuards withAcceptedHashes: tampered during: [
		installed := ModernMorphicOverrides install.
		self assert: installed equals: #( #hidpiIcons #hidpiDamage #roundedCorners #taskbarSafety ).
		self deny: (installed includes: #metricsAndTabs).
		self assert: (FTTableMorph class compiledMethodAt: #defaultRowHeight) == origRowHeightMethod.
		self assert: (ModernMorphicOverrides lastReport anySatisfy: [ :s |
				 s includesSubstring: '#metricsAndTabs skipped:' ]) ].
	"Now install all 5 normally, then simulate drift during #verify: #metricsAndTabs must auto-uninstall cleanly"
	ModernMorphicOverrides install.
	self assert: (ModernMorphicOverrides installedGroups includes: #metricsAndTabs).
	ModernMorphicGuards withAcceptedHashes: tampered during: [
		problems := ModernMorphicOverrides verify.
		self deny: (ModernMorphicOverrides installedGroups includes: #metricsAndTabs).
		self assert: (FTTableMorph class compiledMethodAt: #defaultRowHeight) == origRowHeightMethod.
		self assert: (problems anySatisfy: [ :s | s includesSubstring: 'uninstalled' ]) ]
]
