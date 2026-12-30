"
I am the facade of `modern-morphic.st`:

```smalltalk
ModernMorphic installLight.   ""Activate ModernLightTheme, MaterialSymbolsThemeIcons, Noto fonts & SHA-256 guarded HiDPI overrides""
ModernMorphic installDark.    ""Activate ModernDarkTheme, MaterialSymbolsThemeIcons, Noto fonts & SHA-256 guarded HiDPI overrides""
ModernMorphic toggleTheme.    ""Switch Light <-> Dark and refresh all open windows and icons live""
ModernMorphic uninstall.      ""Restore prior theme, prior icons, prior StandardFonts, and exact stock methods""
ModernMorphic verify.         ""Answer Array of consistency problem strings (empty when healthy)""
```

I also expose Pharo `<systemsettings>` under Appearance and listen to `UIThemeChanged` so switching themes through Pharo's Settings Browser refreshes `MaterialSymbolsThemeIcons`, Shout caches, Tree-sitter stylers, `ModernCairoStamps`, and all open `SystemWindow`, `RubScrolledTextMorph`, `FTTableMorph`, `TabGroupMorph`, `TabSelectorMorph`, `MenubarMorph`, and `TaskbarMorph` instances live.
"
Class {
	#name : 'ModernMorphic',
	#superclass : 'Object',
	#classInstVars : [
		'installed',
		'previousThemeClass',
		'previousFonts',
		'previousFontsInUse',
		'previousIconPack',
		'installedMaterialIcons',
		'useNotoFonts',
		'useMaterialIcons',
		'useCairoStamps',
		'iconFormKeyMap',
		'refreshing',
		'activatingTheme',
		'lastLightThemeClass',
		'lastDarkThemeClass'
	],
	#category : 'ModernMorphic-Core',
	#package : 'ModernMorphic-Core'
}

{ #category : 'private' }
ModernMorphic class >> activateGoogleSansFontsIfWanted [

	^ self activateNotoFontsIfWanted
]

{ #category : 'private' }
ModernMorphic class >> activeManagedIconPack [

	| themeIconsClass abstractClass current |
	themeIconsClass := Smalltalk globals at: #ThemeIcons ifAbsent: [ ^ nil ].
	abstractClass := Smalltalk globals at: #MaterialAbstractThemeIcons ifAbsent: [ ^ nil ].
	current := (themeIconsClass classPool includesKey: #Current)
		           ifTrue: [ themeIconsClass classVarNamed: #Current ]
		           ifFalse: [ nil ].
	^ (current isKindOf: abstractClass)
		  ifTrue: [ current ]
		  ifFalse: [ nil ]
]

{ #category : 'private' }
ModernMorphic class >> preferredIconPackClassForTheme: aTheme [

	| names |
	names := (aTheme respondsTo: #preferredIconPackClassNames)
		         ifTrue: [ aTheme preferredIconPackClassNames ]
		         ifFalse: [ #( #MaterialSymbolsThemeIcons ) ].
	names do: [ :sym |
		(Smalltalk globals at: sym ifAbsent: [ nil ]) ifNotNil: [ :cls | ^ cls ] ].
	^ Smalltalk globals at: #MaterialSymbolsThemeIcons ifAbsent: [ nil ]
]

{ #category : 'private' }
ModernMorphic class >> activateMaterialIconsIfWanted [

	| packClass themeIconsClass activePack installedPack targetColor targetMonochrome |
	self useMaterialIcons ifFalse: [ ^ self ].
	packClass := self preferredIconPackClassForTheme: UITheme current.
	packClass ifNil: [ ^ self ].
	themeIconsClass := Smalltalk globals at: #ThemeIcons ifAbsent: [ nil ].
	targetColor := self materialIconsColorForTheme: UITheme current.
	targetMonochrome := self materialIconsMonochromeForTheme: UITheme current.
	activePack := self activeManagedIconPack.
	installedPack := packClass installed.
	installedPack
		ifNil: [
			previousIconPack ifNil: [
				previousIconPack := (activePack notNil and: [ installed == true ])
					                    ifTrue: [ activePack fallback ]
					                    ifFalse: [
						                    (themeIconsClass notNil and: [
							                     themeIconsClass classPool includesKey: #Current ])
							                    ifTrue: [ themeIconsClass classVarNamed: #Current ]
							                    ifFalse: [ nil ] ] ].
			(activePack notNil and: [ activePack class ~~ packClass ]) ifTrue: [
				activePack class unsubscribeFromThemeChanges ].
			installedMaterialIcons := true.
			self recordCurrentIconFormKeys.
			packClass installColor: targetColor monochrome: targetMonochrome.
			self recordCurrentIconFormKeys ]
		ifNotNil: [ :pack |
			(installed == true) ifFalse: [
				installedMaterialIcons ifNil: [ installedMaterialIcons := false ] ].
			installedMaterialIcons == true
				ifTrue: [
					| needsRebuild |
					needsRebuild := pack color ~= targetColor or: [
						                pack monochrome ~= targetMonochrome or: [
							                targetColor isNil and: [
								                pack followsTheme and: [
									                pack effectiveColor ~= UITheme current textColor ] ] ] ].
					needsRebuild
						ifTrue: [
							self recordCurrentIconFormKeys.
							packClass installColor: targetColor monochrome: targetMonochrome.
							self recordCurrentIconFormKeys ]
						ifFalse: [ packClass subscribeToThemeChanges ] ]
				ifFalse: [
					pack followsTheme ifTrue: [
						self recordCurrentIconFormKeys.
						pack effectiveColor = UITheme current textColor ifFalse: [
							pack provider flushCache.
							pack build.
							pack beCurrent ].
						self recordCurrentIconFormKeys ] ] ]
]

{ #category : 'private' }
ModernMorphic class >> activateFontsForTheme: aThemeClass [

	| fontNames fontSet sets |
	self useNotoFonts ifFalse: [ ^ self ].
	fontNames := (aThemeClass respondsTo: #preferredFontSetNames)
		             ifTrue: [ aThemeClass preferredFontSetNames ]
		             ifFalse: [
			             | proto |
			             proto := aThemeClass basicNew.
			             (proto respondsTo: #preferredFontSetNames)
				             ifTrue: [ proto preferredFontSetNames ]
				             ifFalse: [ #( #NotoSansFonts #GoogleSans #GoogleSansFonts ) ] ].
	fontSet := nil.
	fontNames do: [ :sym |
		fontSet ifNil: [
			(Smalltalk globals at: sym ifAbsent: [ nil ]) ifNotNil: [ :candidate |
				((candidate respondsTo: #isFreeTypeAvailable) and: [
					 candidate isFreeTypeAvailable ]) ifTrue: [ fontSet := candidate ] ] ] ].
	fontSet ifNil: [ ^ self ].
	sets := Smalltalk globals at: #FontsFamilySet ifAbsent: [ nil ].
	(previousFonts isNil or: [ (installed == true) not and: [ fontSet isDefault not ] ])
		ifTrue: [
			previousFonts := self captureStandardFonts.
			previousFontsInUse := sets ifNotNil: [ :s | s inUse ] ].
	fontSet isDefault ifFalse: [ fontSet useAsDefault ]
]

{ #category : 'private' }
ModernMorphic class >> activateNotoFontsIfWanted [

	^ self activateFontsForTheme: UITheme current class
]

{ #category : 'installing' }
ModernMorphic class >> activateThemeClass: aThemeClass [

	| wasInstalled packClass |
	wasInstalled := installed == true.
	wasInstalled ifFalse: [
		(self isModernThemeClass: UITheme current class) ifFalse: [
			previousThemeClass := UITheme current class ] ].
	self recordCurrentIconFormKeys.
	self subscribeToThemeChanges.
	self activateFontsForTheme: aThemeClass.
	self installOverridesIfPresent.
	ModernCairoStamps flushCache.
	ModernIconScaleRegistry reset.
	"Temporarily suppress onThemeChanged:, theme class>>beCurrent recursion, and duplicate MaterialSymbols rebuilds during beCurrent so icons rebuild once in the target theme color"
	packClass := installedMaterialIcons == true
		             ifTrue: [
			             self activeManagedIconPack
				             ifNotNil: [ :p | p class ]
				             ifNil: [ Smalltalk globals at: #MaterialSymbolsThemeIcons ifAbsent: [ nil ] ] ]
		             ifFalse: [ nil ].
	packClass ifNotNil: [ packClass unsubscribeFromThemeChanges ].
	refreshing := true.
	activatingTheme := true.
	[
	[ aThemeClass beCurrent ] ifCurtailed: [
		packClass ifNotNil: [ packClass subscribeToThemeChanges ] ] ] ensure: [
		activatingTheme := false.
		refreshing := false ].
	self activateMaterialIconsIfWanted.
	(aThemeClass includesBehavior: ModernLightTheme) ifTrue: [
		lastLightThemeClass := aThemeClass ].
	(aThemeClass includesBehavior: ModernDarkTheme) ifTrue: [
		lastDarkThemeClass := aThemeClass ].
	installed := true.
	ModernIconScaleRegistry reset.
	self refreshOpenWindowsThemeAlreadyAnnounced: true.
	^ UITheme current
]

{ #category : 'refreshing' }
ModernMorphic class >> applyStyledText: aText toSpecCodePresenter: aCodePresenter [
	"RubAbstractTextArea>>#updateTextWith: and SpCodePresenter>>#text: skip updating when aText = existingText (Text>>#= compares strings only, ignoring runs/TextColor). When the underlying string matches, push the re-styled Text directly via setTextWith: while preserving scroll position and cursor/selection."

	aCodePresenter ifNil: [ ^ self ].
	aCodePresenter adapter ifNotNil: [ :ad |
		ad widget ifNotNil: [ :rub |
			(rub respondsTo: #textArea) ifTrue: [
				rub textArea ifNotNil: [ :ta |
					| vScroll sel |
					ta text asString = aText asString ifFalse: [ ^ self ].
					vScroll := [ rub scrollPane vScrollbarValue ]
						           on: Error
						           do: [ :e | nil ].
					sel := [ aCodePresenter selectionInterval ]
						       on: Error
						       do: [ :e | nil ].
					ta setTextWith: aText.
					(sel notNil and: [
						 sel first notNil and: [
							 sel first >= 1 and: [
								 sel first <= (aText size + 1) and: [ sel last <= aText size ] ] ] ])
						ifTrue: [
							[ aCodePresenter selectionInterval: sel ]
								on: Error
								do: [ :e |  ] ].
					vScroll ifNotNil: [
						[ rub scrollPane vScrollbarValue: vScroll ]
							on: Error
							do: [ :e |  ] ] ] ] ] ]
]

{ #category : 'private' }
ModernMorphic class >> captureStandardFonts [

	(Smalltalk globals at: #FontsFamilySet ifAbsent: [ nil ]) ifNotNil: [ :sets |
		^ sets standardPointSizes collect: [ :each |
			  each key -> (StandardFonts perform: each key allButLast asSymbol) ] ].
	^ #( #defaultFont: #codeFont: #listFont: #menuFont: #buttonFont: #windowTitleFont: #balloonFont: #haloFont: )
		  collect: [ :sel |
			  sel -> (StandardFonts perform: sel allButLast asSymbol) ]
]

{ #category : 'metrics' }
ModernMorphic class >> comfortableTableRowHeight [
	"Integer FastTable row height with comfortable vertical breathing room (25 px at 10 pt instead of 20.333... Float)"

	^ (StandardFonts defaultFont height * 1.38) ceiling max: 25
]

{ #category : 'contrast' }
ModernMorphic class >> contrastRatioBetween: colorA and: colorB [
	"WCAG 2.1 relative luminance contrast ratio (>= 1.0)"

	| l1 l2 hi lo |
	l1 := self relativeLuminanceOf: colorA.
	l2 := self relativeLuminanceOf: colorB.
	hi := l1 max: l2.
	lo := l1 min: l2.
	^ (hi + 0.05) / (lo + 0.05)
]

{ #category : 'accessing' }
ModernMorphic class >> availableThemeClasses [
	"All concrete ModernMorphic theme classes currently loaded in the image (Core + optional theme packages like ModernMorphic-GTK and ModernMorphic-Material3)"

	| extras |
	extras := ((ModernLightTheme allSubclasses , ModernDarkTheme allSubclasses)
		           reject: [ :each | each isAbstract ])
		          asSortedCollection: [ :a :b | a themeName <= b themeName ].
	^ { ModernLightTheme. ModernDarkTheme } , extras asArray
]

{ #category : 'accessing' }
ModernMorphic class >> availableThemeModes [

	^ (self availableThemeClasses collect: [ :each |
		   each themeName -> each modeSymbol ]) , { ('Stock Pharo' -> #stock) }
]

{ #category : 'accessing' }
ModernMorphic class >> currentMode [

	| cls |
	cls := UITheme current class.
	(self isModernThemeClass: cls) ifTrue: [ ^ cls modeSymbol ].
	^ #stock
]

{ #category : 'accessing' }
ModernMorphic class >> currentMode: aSymbol [

	| match |
	aSymbol = #stock ifTrue: [ ^ self uninstall ].
	match := self availableThemeClasses
		         detect: [ :each | each modeSymbol = aSymbol ]
		         ifNone: [ nil ].
	match ifNotNil: [ ^ self activateThemeClass: match ]
]

{ #category : 'drawing - tabs' }
ModernMorphic class >> drawModernTabMorph: aTabMorph on: aCanvas [
	"Flat axis-aligned replacement for Calypso's non-Spec2 TabMorph>>#drawOn: (zero diagonal polygon lines, zero ScalingCanvas 1x WarpBlt fallback); delegates pill tabs vs accent indicator geometry polymorphically to the active UITheme"

	| rect theme isSelected usesPill fill border accent accentHeight accentInset sep |
	rect := aTabMorph bounds.
	(rect width <= 0 or: [ rect height <= 0 ]) ifTrue: [ ^ self ].
	theme := aTabMorph theme.
	isSelected := [ aTabMorph selected ]
		              on: Error
		              do: [ :e | false ].
	usesPill := (theme respondsTo: #usesPillTabs) and: [ theme usesPillTabs ].
	((theme respondsTo: #usesBeveledFolderTabs) and: [ theme usesBeveledFolderTabs ]) ifTrue: [
		| tabFill |
		tabFill := isSelected
			           ifTrue: [ theme tabLabelSelectedFillStyleFor: aTabMorph ]
			           ifFalse: [ theme tabLabelNormalFillStyleFor: aTabMorph ].
		tabFill fillRectangle: rect on: aCanvas.
		^ self ].
	border := theme borderColor.
	sep := (1 * theme displayScaleFactor) rounded max: 1.
	usesPill ifTrue: [
		aCanvas fillRectangle: rect color: theme windowColor.
		aCanvas
			fillRectangle: (rect left @ (rect bottom - sep) corner: rect right @ rect bottom)
			color: border.
		isSelected ifTrue: [
			| pillRect pillFill pillRadius |
			pillRect := rect insetBy: ((3 * theme displayScaleFactor) rounded max: 2) @ ((3 * theme displayScaleFactor) rounded max: 2).
			pillFill := (theme respondsTo: #pillTabFillColor)
				            ifTrue: [ theme pillTabFillColor ]
				            ifFalse: [ Color fromHexString: 'E6E6E6' ].
			pillRadius := (theme respondsTo: #pillTabCornerRadius)
				              ifTrue: [ theme pillTabCornerRadius ]
				              ifFalse: [ 6 ].
			(pillRect width > 4 and: [ pillRect height > 4 ]) ifTrue: [
				ModernCairoStamps
					drawRoundedBox: pillRect
					radius: pillRadius
					fillColor: pillFill
					borderColor: Color transparent
					borderWidth: 0
					on: aCanvas ] ].
		^ self ].
	isSelected
		ifTrue: [
			| barLeft barRight |
			fill := theme backgroundColor.
			aCanvas fillRectangle: rect color: fill.
			accent := theme baseSelectionColor.
			accentHeight := (((theme respondsTo: #activeTabIndicatorHeight)
				                  ifTrue: [ theme activeTabIndicatorHeight ]
				                  ifFalse: [ 2 ]) * theme displayScaleFactor) rounded max: 2.
			accentInset := (((theme respondsTo: #activeTabIndicatorInset)
				                 ifTrue: [ theme activeTabIndicatorInset ]
				                 ifFalse: [ 0 ]) * theme displayScaleFactor) rounded max: 0.
			barLeft := rect left + accentInset.
			barRight := rect right - accentInset.
			barRight <= barLeft ifTrue: [
				barLeft := rect left.
				barRight := rect right ].
			aCanvas
				fillRectangle: (barLeft @ (rect bottom - accentHeight) corner: barRight @ rect bottom)
				color: accent ]
		ifFalse: [
			fill := theme windowColor.
			aCanvas fillRectangle: rect color: fill.
			aCanvas
				fillRectangle: (rect left @ (rect bottom - sep) corner: rect right @ rect bottom)
				color: border ].
	"Subtle 1 px vertical divider between adjacent tabs"
	aCanvas
		fillRectangle: ((rect right - sep) @ (rect top + (3 * theme displayScaleFactor) rounded)
				 corner: rect right @ (rect bottom - (3 * theme displayScaleFactor) rounded))
		color: (border alpha: 0.65)
]

{ #category : 'private' }
ModernMorphic class >> iconFormKeyMap [

	^ iconFormKeyMap ifNil: [ iconFormKeyMap := WeakIdentityKeyDictionary new ]
]

{ #category : 'class initialization' }
ModernMorphic class >> initialize [

	self subscribeToThemeChanges
]

{ #category : 'installing' }
ModernMorphic class >> install [
	"Install Modern Light (the Batteries default)"

	<script>
	^ self installLight
]

{ #category : 'installing' }
ModernMorphic class >> installDark [
	"Install Modern Dark theme, Noto fonts (when available), and SHA-256 guarded HiDPI overrides"

	<script>
	^ self activateThemeClass: ModernDarkTheme
]

{ #category : 'installing' }
ModernMorphic class >> installLight [
	"Install Modern Light theme, Noto fonts (when available), and SHA-256 guarded HiDPI overrides"

	<script>
	^ self activateThemeClass: ModernLightTheme
]

{ #category : 'private' }
ModernMorphic class >> installOverridesIfPresent [

	(Smalltalk globals at: #ModernMorphicOverrides ifAbsent: [ nil ])
		ifNotNil: [ :overrides | overrides install ]
]

{ #category : 'testing' }
ModernMorphic class >> isActivatingTheme [

	^ activatingTheme == true
]

{ #category : 'testing' }
ModernMorphic class >> isDark [

	^ UITheme current class == ModernDarkTheme
]

{ #category : 'testing' }
ModernMorphic class >> isInstalled [

	^ (installed == true) or: [ self isModernThemeClass: UITheme current class ]
]

{ #category : 'testing' }
ModernMorphic class >> isLight [

	^ UITheme current class == ModernLightTheme
]

{ #category : 'testing' }
ModernMorphic class >> isModernThemeClass: aClass [

	^ (aClass includesBehavior: ModernLightTheme) or: [
		  aClass includesBehavior: ModernDarkTheme ]
]

{ #category : 'private' }
ModernMorphic class >> materialIconsColorForTheme: aTheme [
	"Delegate icon ink color polymorphically to the active theme (nil means follow UITheme textColor)"

	(aTheme respondsTo: #materialIconsColor) ifTrue: [ ^ aTheme materialIconsColor ].
	aTheme isDarkTheme ifTrue: [ ^ nil ].
	^ Color gray
]

{ #category : 'private' }
ModernMorphic class >> materialIconsMonochromeForTheme: aTheme [
	"Delegate whether status icon keys are also rendered in the theme's icon color"

	(aTheme respondsTo: #materialIconsMonochrome) ifTrue: [
		^ aTheme materialIconsMonochrome ].
	^ false
]

{ #category : 'private' }
ModernMorphic class >> onThemeChanged: anAnnouncement [
	"Keep overrides, MaterialSymbolsThemeIcons, preferred fonts, and open windows synchronized even when the user switches themes via Pharo's stock Settings / Theme Picker"

	refreshing == true ifTrue: [ ^ self ].
	ModernCairoStamps flushCache.
	ModernIconScaleRegistry reset.
	(self isModernThemeClass: UITheme current class)
		ifTrue: [
			self activateFontsForTheme: UITheme current class.
			installed == true ifFalse: [ self installOverridesIfPresent ].
			self activateMaterialIconsIfWanted.
			installed := true.
			ModernIconScaleRegistry reset.
			self refreshOpenWindowsThemeAlreadyAnnounced: true ]
		ifFalse: [
			installed == true ifTrue: [
				self overridesClass ifNotNil: [ :overrides | overrides uninstall ].
				self restorePreviousFonts.
				self restorePreviousIcons.
				previousThemeClass := nil.
				installed := false.
				ModernIconScaleRegistry reset.
				self refreshOpenWindowsThemeAlreadyAnnounced: true ] ]
]

{ #category : 'accessing' }
ModernMorphic class >> overridesClass [

	^ Smalltalk globals at: #ModernMorphicOverrides ifAbsent: [ nil ]
]

{ #category : 'private' }
ModernMorphic class >> recordCurrentIconFormKeys [

	| themeIconsClass currentPack map |
	themeIconsClass := Smalltalk globals at: #ThemeIcons ifAbsent: [ ^ self ].
	currentPack := (themeIconsClass classPool includesKey: #Current)
		               ifTrue: [ themeIconsClass classVarNamed: #Current ]
		               ifFalse: [ nil ].
	currentPack ifNil: [ ^ self ].
	map := self iconFormKeyMap.
	[
	currentPack iconsPerScale valuesDo: [ :scaleDict |
		scaleDict keysAndValuesDo: [ :key :form |
			form isForm ifTrue: [ map at: form put: key ] ] ] ]
		on: Error
		do: [ :e |  ]
]

{ #category : 'private' }
ModernMorphic class >> refreshLiveIconFormSet: aFormSet fromMap: iconMap currentIcons: currentPack [
	"If any Form in aFormSet belongs to a known ThemeIcons key in iconMap, answer currentPack's multi-scale FormSet for that key (when different); otherwise answer nil"

	| forms matchedForm key newFormSet |
	(aFormSet isNil or: [ iconMap isNil or: [ currentPack isNil ] ]) ifTrue: [ ^ nil ].
	forms := [ aFormSet forms ]
		         on: Error
		         do: [ :e | ^ nil ].
	forms isEmpty ifTrue: [ ^ nil ].
	matchedForm := forms
		               detect: [ :f | iconMap includesKey: f ]
		               ifNone: [ ^ nil ].
	key := iconMap at: matchedForm ifAbsent: [ ^ nil ].
	newFormSet := [ currentPack iconFormSetNamed: key ifNone: [ nil ] ]
		              on: Error
		              do: [ :e | nil ].
	newFormSet ifNil: [ ^ nil ].
	(forms size = newFormSet forms size and: [ forms first == newFormSet forms first ])
		ifTrue: [ ^ nil ].
	^ newFormSet
]

{ #category : 'refreshing' }
ModernMorphic class >> refreshLiveMorph: morph forTheme: theme classes: classMap [
	"Refresh theme-baked colors, window corner/shadow chrome, and ThemeIcons bitmaps on a single live morph during a single-pass walk of World and open SystemWindows"

	| clsName rubAreaClass rubFieldClass rubScrolledClass ftTableClass tabGroupClass imageMorphClass menuItemClass currentPack iconMap |
	clsName := morph class name.
	rubAreaClass := classMap at: 1.
	rubFieldClass := classMap at: 2.
	rubScrolledClass := classMap at: 3.
	ftTableClass := classMap at: 4.
	tabGroupClass := classMap at: 5.
	imageMorphClass := classMap at: 6.
	menuItemClass := classMap at: 7.
	currentPack := classMap at: 8.
	iconMap := classMap at: 9.
	morph isSystemWindow ifTrue: [
		theme
			configureWindowBorderFor: morph;
			configureWindowDropShadowFor: morph.
		(morph respondsTo: #labelArea) ifTrue: [
			morph labelArea ifNotNil: [ :la |
				| labelColor |
				la fillStyle: (morph isActive
						 ifTrue: [ theme windowActiveTitleFillStyleFor: morph ]
						 ifFalse: [ theme windowInactiveTitleFillStyleFor: morph ]).
				labelColor := (morph isActive
						               ifTrue: [ theme windowActiveLabelFillStyleFor: morph ]
						               ifFalse: [ theme windowInactiveLabelFillStyleFor: morph ]) asColor.
				la allMorphsDo: [ :sub |
					(sub isKindOf: StringMorph) ifTrue: [ sub color: labelColor ] ] ] ].
		morph changed ].
	(rubAreaClass notNil and: [ (morph isKindOf: rubAreaClass) and: [ morph class ~~ rubAreaClass ] ])
		ifTrue: [
			self refreshTextAreaColor: morph forTheme: theme.
			^ morph changed ].
	clsName = #RubPrimarySelectionMorph ifTrue: [
		morph color: theme selectionColor.
		^ morph changed ].
	clsName = #RubCursor ifTrue: [
		(morph respondsTo: #invisibleCursorColor) ifTrue: [
			morph color ~= morph invisibleCursorColor ifTrue: [
				morph color: theme textColor ] ].
		^ morph changed ].
	clsName = #RubGhostTextDisplayer ifTrue: [
		(morph respondsTo: #textColor:) ifTrue: [
			morph textColor: theme ghostTextColor ].
		^ morph changed ].
	(rubFieldClass notNil and: [ morph isKindOf: rubFieldClass ])
		ifTrue: [
			morph color: theme backgroundColor.
			morph borderStyle: (theme textFieldNormalBorderStyleFor: morph).
			morph textArea ifNotNil: [ :ta |
				ta color: Color transparent.
				self refreshTextAreaColor: ta forTheme: theme ].
			^ morph changed ].
	(rubScrolledClass notNil and: [ morph isKindOf: rubScrolledClass ])
		ifTrue: [
			morph color: morph defaultColor.
			morph borderStyle: (theme textEditorNormalBorderStyleFor: morph).
			^ morph changed ].
	(ftTableClass notNil and: [ morph isKindOf: ftTableClass ])
		ifTrue: [
			morph color: morph defaultColor.
			morph selectionColor: theme selectionColor.
			morph secondarySelectionColor: theme secondarySelectionColor.
			morph rowHeight isFloat ifTrue: [
				morph rowHeight: morph class defaultRowHeight ].
			[ morph resizeAllSubviews ]
				on: Error
				do: [ :e |  ].
			^ morph refresh ].
	(tabGroupClass notNil and: [ morph isKindOf: tabGroupClass ])
		ifTrue: [
			morph contentMorph ifNotNil: [ :cm |
				cm color: (theme subgroupColorFrom: theme windowColor).
				cm borderStyle: (theme tabPanelBorderStyleFor: morph) ].
			^ morph changed ].
	clsName = #TabSelectorMorph ifTrue: [ ^ morph changed ].
	clsName = #CheckboxButtonMorph ifTrue: [
		morph borderStyle: morph borderStyleToUse.
		morph onImage: (morph isRadioButton
				 ifTrue: [ theme radioButtonMarkerForm ]
				 ifFalse: [ theme checkboxMarkerForm ]).
		morph fillStyle: morph fillStyleToUse.
		^ morph changed ].
	clsName = #TabLabelMorph ifTrue: [
		{ morph normalLabel. morph selectedLabel } do: [ :lbl |
			lbl ifNotNil: [
				lbl allMorphsDo: [ :m |
					(m isKindOf: StringMorph) ifTrue: [ m color: theme textColor ] ] ] ].
		morph fillStyle: morph fillStyleToUse.
		morph borderStyle: morph borderStyleToUse.
		^ morph changed ].
	clsName = #AlphaImageMorph ifTrue: [
		(morph respondsTo: #formSet) ifTrue: [
			morph formSet ifNotNil: [ :fs |
				(self
					 refreshLiveIconFormSet: fs
					 fromMap: iconMap
					 currentIcons: currentPack)
					ifNotNil: [ :updated | morph formSet: updated size: fs extent ]
					ifNil: [
						fs forms size = 1 ifTrue: [
							(ModernIconScaleRegistry fullFormSetForForm: fs forms first) ifNotNil: [ :full |
								morph formSet: full size: fs extent ] ] ] ] ].
		^ morph changed ].
	(imageMorphClass notNil and: [ morph isKindOf: imageMorphClass ]) ifTrue: [
		(morph respondsTo: #formSet) ifTrue: [
			morph formSet ifNotNil: [ :fs |
				(self
					 refreshLiveIconFormSet: fs
					 fromMap: iconMap
					 currentIcons: currentPack) ifNotNil: [ :updated |
					morph formSet: updated.
					^ morph changed ] ] ] ].
	(menuItemClass notNil and: [ morph isKindOf: menuItemClass ]) ifTrue: [
		(morph respondsTo: #iconFormSet) ifTrue: [
			morph iconFormSet ifNotNil: [ :fs |
				(self
					 refreshLiveIconFormSet: fs
					 fromMap: iconMap
					 currentIcons: currentPack) ifNotNil: [ :updated |
					morph iconFormSet: updated.
					morph changed ] ] ] ].
	clsName = #ModernFocusIndicatorMorph ifTrue: [
		morph refreshForTarget: morph owner inTheme: theme.
		^ morph changed ].
	clsName = #TabMorph ifTrue: [
		morph allMorphsDo: [ :m |
			(m isKindOf: StringMorph) ifTrue: [ m color: theme textColor ] ].
		^ morph changed ].
	clsName = #ProgressBarMorph ifTrue: [
		morph fillStyle: ((theme respondsTo: #progressBarFillStyleFor:)
				 ifTrue: [ theme progressBarFillStyleFor: morph ]
				 ifFalse: [ theme progressBarFillColor ]).
		morph borderStyle: ((theme respondsTo: #progressBarBorderStyleFor:)
				 ifTrue: [ theme progressBarBorderStyleFor: morph ]
				 ifFalse: [ theme progressBarBorderStyle ]).
		(morph respondsTo: #barFillStyle:) ifTrue: [
			morph barFillStyle: ((theme respondsTo: #progressBarProgressFillStyleFor:)
					 ifTrue: [ theme progressBarProgressFillStyleFor: morph ]
					 ifFalse: [ theme progressBarProgressFillColor ]) ].
		^ morph changed ]
]

{ #category : 'refreshing' }
ModernMorphic class >> refreshOpenWindows [

	^ self refreshOpenWindowsThemeAlreadyAnnounced: false
]

{ #category : 'refreshing' }
ModernMorphic class >> refreshOpenWindowsThemeAlreadyAnnounced: worldAlreadyNotified [
	"Invalidate Shout caches, stamp caches, and cached widget colors across the World and all SystemWindows in a single Morphic tree pass, then refresh Tree-sitter stylers"

	| theme world roots seen classMap taskbarClass menubarClass themeIconsClass currentPack |
	refreshing == true ifTrue: [ ^ self ].
	refreshing := true.
	[
	theme := UITheme current.
	self recordCurrentIconFormKeys.
	ModernCairoStamps flushCache.
	ModernIconScaleRegistry reset.
	self refreshShoutForTheme: theme.
	themeIconsClass := Smalltalk globals at: #ThemeIcons ifAbsent: [ nil ].
	currentPack := (themeIconsClass notNil and: [ themeIconsClass classPool includesKey: #Current ])
		               ifTrue: [ themeIconsClass classVarNamed: #Current ]
		               ifFalse: [ nil ].
	classMap := {
		            (Smalltalk globals at: #RubAbstractTextArea ifAbsent: [ nil ]).
		            (Smalltalk globals at: #RubTextFieldMorph ifAbsent: [ nil ]).
		            (Smalltalk globals at: #RubScrolledTextMorph ifAbsent: [ nil ]).
		            (Smalltalk globals at: #FTTableMorph ifAbsent: [ nil ]).
		            (Smalltalk globals at: #TabGroupMorph ifAbsent: [ nil ]).
		            (Smalltalk globals at: #ImageMorph ifAbsent: [ nil ]).
		            (Smalltalk globals at: #MenuItemMorph ifAbsent: [ nil ]).
		            currentPack.
		            self iconFormKeyMap }.
	(classMap at: 1) ifNotNil: [ :areaClass |
		(areaClass respondsTo: #backgroundColor:) ifTrue: [
			areaClass backgroundColor: theme backgroundColor ] ].
	world := [ theme currentWorld ]
		         on: Error
		         do: [ :e | nil ].
	roots := OrderedCollection new.
	seen := IdentitySet new.
	world ifNotNil: [
		roots add: world.
		seen add: world ].
	SystemWindow allSubInstancesDo: [ :win |
		(win owner isNil and: [ (seen includes: win) not ]) ifTrue: [
			roots add: win.
			seen add: win ] ].
	taskbarClass := Smalltalk globals at: #TaskbarMorph ifAbsent: [ nil ].
	menubarClass := Smalltalk globals at: #MenubarMorph ifAbsent: [ nil ].
	roots do: [ :root |
		(root == world and: [ worldAlreadyNotified not ]) ifTrue: [
			root submorphs do: [ :sub |
				((sub isKindOf: SystemWindow) or: [
					 (menubarClass notNil and: [ sub isKindOf: menubarClass ]) or: [
						 taskbarClass notNil and: [ sub isKindOf: taskbarClass ] ] ]) ifTrue: [
					[ sub themeChanged ]
						on: Error
						do: [ :e |  ] ] ] ].
		root == world ifFalse: [
			[ root themeChanged ]
				on: Error
				do: [ :e |  ] ].
		root allMorphsDo: [ :m |
			[ self refreshLiveMorph: m forTheme: theme classes: classMap ]
				on: Error
				do: [ :e |  ] ] ].
	self refreshTreeSitterStylersIfPresent.
	(Smalltalk globals at: #MaterialProtocolSymbols ifAbsent: [ nil ]) ifNotNil: [ :protocolSymbols |
		[
		protocolSymbols flushCache.
		protocolSymbols refreshBrowsers ]
			on: Error
			do: [ :e |  ] ].
	world ifNotNil: [
		taskbarClass ifNotNil: [
			world submorphs do: [ :sub |
				(sub isKindOf: taskbarClass) ifTrue: [
					[
					sub fullBounds.
					sub width: world width.
					(sub valueOfProperty: #edgeToAdhereTo) ifNotNil: [ :edge |
						sub adhereToEdge: edge ] ]
						on: Error
						do: [ :e |  ] ] ] ].
		[
		world color: theme desktopColor.
		world fullRepaintNeeded.
		world changed ]
			on: Error
			do: [ :e |  ] ] ]
		ensure: [ refreshing := false ]
]

{ #category : 'refreshing' }
ModernMorphic class >> refreshShoutForTheme: theme [

	| styler tableSel |
	styler := Smalltalk globals at: #SHRBTextStyler ifAbsent: [ ^ self ].
	tableSel := theme shStyleTableName.
	(styler respondsTo: tableSel) ifFalse: [ ^ self ].
	(styler respondsTo: #reset) ifTrue: [ styler reset ].
	(Smalltalk globals at: #SHPreferences ifAbsent: [ nil ])
		ifNotNil: [ :prefs |
			(prefs respondsTo: #activeStyleTable:)
				ifTrue: [
					[ prefs themeChanged ]
						on: Error
						do: [ :e |
							(styler respondsTo: #styleTableSelector:) ifTrue: [
								styler styleTableSelector: tableSel ] ] ]
				ifFalse: [
					(prefs respondsTo: #styleTable:)
						ifTrue: [ prefs styleTable: (styler perform: tableSel) ]
						ifFalse: [
							(styler respondsTo: #styleTable:) ifTrue: [
								styler styleTable: (styler perform: tableSel) ] ] ] ]
		ifNil: [
			(styler respondsTo: #styleTableSelector:) ifTrue: [
				styler styleTableSelector: tableSel ] ].
	(styler respondsTo: #resetTextAttributesCaches) ifTrue: [
		styler resetTextAttributesCaches ]
]

{ #category : 'refreshing' }
ModernMorphic class >> refreshTextAreaColor: morph forTheme: theme [
	"Update default textColor on a RubAbstractTextArea without wiping out custom syntax, diff, or rich-text TextColor runs when no Shout styler is attached"

	| shoutStyler oldColor newColor txt runs hasCustomColors replacementAttr newValues |
	shoutStyler := (morph respondsTo: #decoratorNamed:)
		               ifTrue: [ morph decoratorNamed: #shoutStyler ]
		               ifFalse: [ nil ].
	newColor := theme textColor.
	shoutStyler ifNotNil: [
		morph textColor: newColor.
		shoutStyler refreshStyling.
		^ self ].
	oldColor := morph textColor.
	txt := morph text.
	runs := txt ifNotNil: [ txt runs ].
	hasCustomColors := runs notNil and: [
		                   runs values anySatisfy: [ :attrs |
			                   attrs anySatisfy: [ :attr |
				                   (attr isKindOf: TextColor) and: [ attr color ~= oldColor ] ] ] ].
	hasCustomColors ifFalse: [
		morph textColor: newColor.
		^ self ].
	morph instVarNamed: #textColor put: newColor.
	replacementAttr := TextColor color: newColor.
	newValues := runs values collect: [ :attrs |
		             (attrs anySatisfy: [ :attr |
			              (attr isKindOf: TextColor) and: [ attr color = oldColor ] ])
			             ifTrue: [
				             attrs collect: [ :attr |
					             ((attr isKindOf: TextColor) and: [ attr color = oldColor ])
						             ifTrue: [ replacementAttr ]
						             ifFalse: [ attr ] ] ]
			             ifFalse: [ attrs ] ].
	txt setString: txt string setRuns: (RunArray runs: runs runs copy values: newValues).
	(txt runs respondsTo: #coalesce) ifTrue: [ txt runs coalesce ]
]

{ #category : 'refreshing' }
ModernMorphic class >> refreshTreeSitterStylersIfPresent [

	(Smalltalk globals at: #TSHighlightStyler ifAbsent: [ nil ]) ifNotNil: [ :tsStylerClass |
		| newPalette |
		newPalette := [ tsStylerClass defaultPalette ]
			              on: Error
			              do: [ :e | nil ].
		newPalette ifNotNil: [
			tsStylerClass allInstancesDo: [ :styler |
				[
				(styler respondsTo: #palette:)
					ifTrue: [ styler palette: newPalette ]
					ifFalse: [ styler instVarNamed: #palette put: newPalette ] ]
					on: Error
					do: [ :e |  ] ] ] ].
	(Smalltalk globals at: #TSPlaygroundPresenter ifAbsent: [ nil ]) ifNotNil: [ :pgClass |
		pgClass allInstancesDo: [ :pg |
			[
			| check editor styled |
			pg reparseAll.
			check := [ pg instVarNamed: #tsHighlightCheck ]
				         on: Error
				         do: [ :e | nil ].
			editor := [ pg instVarNamed: #sourceEditor ]
				          on: Error
				          do: [ :e | nil ].
			(editor notNil and: [
				 (check isNil or: [ check state == true ]) and: [
					 pg styler notNil and: [ pg styler isOpen ] ] ]) ifTrue: [
				styled := pg styler styleTextFor: pg normalizedSourceCode.
				self applyStyledText: styled toSpecCodePresenter: editor ] ]
				on: Error
				do: [ :e |  ] ] ].
	(Smalltalk globals at: #TSRewriteDiffPresenter ifAbsent: [ nil ]) ifNotNil: [ :diffClass |
		diffClass allInstancesDo: [ :diff |
			[
			diff currentPreview ifNotNil: [ :preview |
				| diffEd styledDiff |
				diff showPreview: preview.
				diffEd := [ diff instVarNamed: #diffEditor ]
					          on: Error
					          do: [ :e | nil ].
				(diffEd notNil and: [ diff respondsTo: #styledDiffText: ]) ifTrue: [
					styledDiff := diff styledDiffText: preview unifiedDiff.
					self applyStyledText: styledDiff toSpecCodePresenter: diffEd ] ] ]
				on: Error
				do: [ :e |  ] ] ].
	(Smalltalk globals at: #TSCodePreviewPresenter ifAbsent: [ nil ]) ifNotNil: [ :cpClass |
		cpClass allInstancesDo: [ :cp |
			[
			(cp respondsTo: #refreshHighlighting)
				ifTrue: [ cp refreshHighlighting ]
				ifFalse: [
					| target stylerClass codeEd |
					target := [ cp currentTarget ]
						          on: Error
						          do: [ :e | nil ].
					stylerClass := Smalltalk globals at: #TSHighlightStyler ifAbsent: [ nil ].
					codeEd := [ cp instVarNamed: #codePresenter ]
						          on: Error
						          do: [ :e | nil ].
					(target notNil and: [
						 target isMethodTarget not and: [
							 stylerClass notNil and: [ codeEd notNil ] ] ]) ifTrue: [
						self
							applyStyledText: (stylerClass style: cp currentSource language: target language)
							toSpecCodePresenter: codeEd ] ] ]
				on: Error
				do: [ :e |  ] ] ]
]

{ #category : 'contrast' }
ModernMorphic class >> relativeLuminanceOf: aColor [

	| chan r g b |
	chan := [ :c |
		        c <= 0.03928
			        ifTrue: [ c / 12.92 ]
			        ifFalse: [ ((c + 0.055) / 1.055) raisedTo: 2.4 ] ].
	r := chan value: aColor red.
	g := chan value: aColor green.
	b := chan value: aColor blue.
	^ 0.2126 * r + (0.7152 * g) + (0.0722 * b)
]

{ #category : 'private' }
ModernMorphic class >> restorePreviousFonts [

	previousFonts ifNil: [ ^ self ].
	(Smalltalk globals at: #FontsFamilySet ifAbsent: [ nil ]) ifNotNil: [ :sets |
		[
		previousFontsInUse
			ifNil: [ sets restorePharoDefaults ]
			ifNotNil: [ :set | set useAsDefault ] ]
			on: Error
			do: [ :e |  ] ].
	previousFonts do: [ :assoc |
		[ StandardFonts perform: assoc key with: assoc value ]
			on: Error
			do: [ :e |  ] ].
	previousFonts := nil.
	previousFontsInUse := nil
]

{ #category : 'private' }
ModernMorphic class >> restorePreviousIcons [

	| activePack themeIconsClass savedPack |
	activePack := self activeManagedIconPack.
	installedMaterialIcons == true ifFalse: [
		installedMaterialIcons := nil.
		previousIconPack := nil.
		activePack ifNotNil: [ :pack |
			(pack followsTheme and: [ pack effectiveColor ~= UITheme current textColor ])
				ifTrue: [
					self recordCurrentIconFormKeys.
					pack provider flushCache.
					pack build.
					pack beCurrent.
					self recordCurrentIconFormKeys ] ].
		^ self ].
	self recordCurrentIconFormKeys.
	savedPack := previousIconPack.
	installedMaterialIcons := nil.
	previousIconPack := nil.
	activePack ifNotNil: [ :pack |
		[ pack class isInstalled ifTrue: [ pack class uninstall ] ]
			on: Error
			do: [ :e |  ] ].
	themeIconsClass := Smalltalk globals at: #ThemeIcons ifAbsent: [ nil ].
	(savedPack notNil and: [
		 themeIconsClass notNil and: [
			 (themeIconsClass classPool includesKey: #Current) and: [
				 (themeIconsClass classVarNamed: #Current) ~~ savedPack ] ] ]) ifTrue: [
		[ savedPack beCurrent ]
			on: Error
			do: [ :e |  ] ].
	self recordCurrentIconFormKeys
]

{ #category : 'settings' }
ModernMorphic class >> setDefault: aValue onSetting: aSetting [

	(aSetting respondsTo: #defaultValue:)
		ifTrue: [ aSetting defaultValue: aValue ]
		ifFalse: [ aSetting default: aValue ]
]

{ #category : 'settings' }
ModernMorphic class >> setParent: aSymbol onSetting: aSetting [

	(aSetting respondsTo: #parentName:)
		ifTrue: [ aSetting parentName: aSymbol ]
		ifFalse: [ aSetting parent: aSymbol ]
]

{ #category : 'settings' }
ModernMorphic class >> settingsOn: aBuilder [

	<systemsettings>
	| group fontSetting iconsSetting cairoSetting |
	group := aBuilder group: #modernMorphic.
	self setParent: #appearance onSetting: group.
	group
		label: 'Modern Morphic';
		description: 'Modern Daylight / Dark themes, Material Symbols Rounded icons, Noto fonts, Athens-Cairo FFI 9-slice stamps, and SHA-256 guarded HiDPI overrides';
		with: [
			(aBuilder pickOne: #currentMode)
				target: self;
				label: 'Theme mode';
				domainValues: self availableThemeModes;
				description: 'Switch between loaded Modern Morphic themes (Modern Light, Modern Dark, GTK4 Adwaita Light, Google Material 3 Light) and stock Pharo with live open-window refresh'.
			iconsSetting := aBuilder setting: #useMaterialIcons.
			iconsSetting target: self.
			self setDefault: true onSetting: iconsSetting.
			iconsSetting
				label: 'Use Material Symbols Rounded icons (MaterialSymbolsThemeIcons)';
				description: 'Activate MaterialSymbolsThemeIcons from material-icons.st (monochrome Color gray in Modern Light, #C0CAF5 in Modern Dark)'.
			fontSetting := aBuilder setting: #useNotoFonts.
			fontSetting target: self.
			self setDefault: true onSetting: fontSetting.
			fontSetting
				label: 'Use Noto fonts (Noto Sans & Noto Sans Mono)';
				description: 'Activate embedded Noto Sans UI and Noto Sans Mono code fonts from fonts.st when installing Modern Morphic'.
			cairoSetting := aBuilder setting: #useCairoStamps.
			cairoSetting target: self.
			self setDefault: true onSetting: cairoSetting.
			cairoSetting
				label: 'Athens-Cairo FFI 9-slice shadows & anti-aliased stamps';
				description: 'Use LRU-cached Athens-Cairo FFI vector stamps and physical corner anti-aliasing (disable to force pure-Form fallback)'.
			self overridesClass ifNotNil: [ :ov | ov settingsOn: aBuilder ] ]
]

{ #category : 'hidpi' }
ModernMorphic class >> snapDamageRectangles: rectangles scale: scale [
	"Snap logical damage rectangles to enclosing physical pixel boundaries so fractional DPI scales leave zero 1 px trails"

	scale = 1 ifTrue: [ ^ rectangles ].
	^ rectangles collect: [ :rectangle |
		  (rectangle origin * scale) floor corner: (rectangle corner * scale) ceiling ]
]

{ #category : 'private' }
ModernMorphic class >> subscribeToThemeChanges [

	| announcer |
	announcer := [ UITheme codeSupportAnnouncer ]
		             on: Error
		             do: [ :e | SystemAnnouncer uniqueInstance ].
	announcer unsubscribe: self.
	announcer when: UIThemeChanged send: #onThemeChanged: to: self
]

{ #category : 'installing' }
ModernMorphic class >> toggleTheme [
	"Toggle between the active Light modern theme and its paired Dark modern theme (e.g. Nord Light <-> Nord Dark, Catppuccin Latte <-> Catppuccin Mocha/Macchiato/Frappe, or active Light theme <-> ModernDarkTheme) with live open-window refresh"

	<script>
	(self isModernThemeClass: UITheme current class) ifTrue: [
		| currentClass paired target |
		currentClass := UITheme current class.
		paired := (currentClass respondsTo: #pairedToggleThemeClass)
			          ifTrue: [ currentClass pairedToggleThemeClass ]
			          ifFalse: [ nil ].
		UITheme current isDarkTheme
			ifTrue: [
				lastDarkThemeClass := currentClass.
				target := paired ifNil: [
					          (lastLightThemeClass notNil and: [
						           lastLightThemeClass includesBehavior: ModernLightTheme ])
						          ifTrue: [ lastLightThemeClass ]
						          ifFalse: [ ModernLightTheme ] ].
				^ self activateThemeClass: target ]
			ifFalse: [
				lastLightThemeClass := currentClass.
				target := paired ifNil: [ ModernDarkTheme ].
				^ self activateThemeClass: target ] ].
	^ self installLight
]

{ #category : 'installing' }
ModernMorphic class >> uninstall [
	"Uninstall Tier 1 overrides, restore prior StandardFonts, prior ThemeIcons, and prior UITheme, flush caches, and refresh open windows"

	<script>
	| fallbackTheme packClass |
	self recordCurrentIconFormKeys.
	self overridesClass ifNotNil: [ :overrides | overrides uninstall ].
	self restorePreviousFonts.
	ModernCairoStamps flushCache.
	ModernIconScaleRegistry reset.
	fallbackTheme := (previousThemeClass notNil and: [
		                  (self isModernThemeClass: previousThemeClass) not ])
		                 ifTrue: [ previousThemeClass ]
		                 ifFalse: [
			                 (self isModernThemeClass: UITheme current class)
				                 ifTrue: [
					                 UITheme current isDarkTheme
						                 ifTrue: [ PharoDarkTheme ]
						                 ifFalse: [ PharoLightTheme ] ]
				                 ifFalse: [ PharoLightTheme ] ].
	previousThemeClass := nil.
	installed := false.
	packClass := installedMaterialIcons == true
		             ifTrue: [
			             self activeManagedIconPack
				             ifNotNil: [ :p | p class ]
				             ifNil: [ Smalltalk globals at: #MaterialSymbolsThemeIcons ifAbsent: [ nil ] ] ]
		             ifFalse: [ nil ].
	packClass ifNotNil: [ packClass unsubscribeFromThemeChanges ].
	(self isModernThemeClass: UITheme current class) ifTrue: [
		refreshing := true.
		activatingTheme := true.
		[ fallbackTheme beCurrent ] ensure: [
			activatingTheme := false.
			refreshing := false ] ].
	self restorePreviousIcons.
	ModernIconScaleRegistry reset.
	self refreshOpenWindowsThemeAlreadyAnnounced: true
]

{ #category : 'class initialization' }
ModernMorphic class >> unload [

	[ self overridesClass ifNotNil: [ :ov | ov uninstall ] ]
		on: Error
		do: [ :e |  ].
	[ self uninstall ]
		on: Error
		do: [ :e |  ].
	[ UITheme codeSupportAnnouncer unsubscribe: self ]
		on: Error
		do: [ :e |  ].
	[ SystemAnnouncer uniqueInstance unsubscribe: self ]
		on: Error
		do: [ :e |  ]
]

{ #category : 'settings' }
ModernMorphic class >> useCairoStamps [

	^ useCairoStamps ifNil: [ useCairoStamps := true ]
]

{ #category : 'settings' }
ModernMorphic class >> useCairoStamps: aBoolean [

	useCairoStamps := aBoolean.
	ModernCairoStamps flushCache.
	self isInstalled ifTrue: [ self refreshOpenWindows ]
]

{ #category : 'settings' }
ModernMorphic class >> useGoogleSansFonts [

	^ self useNotoFonts
]

{ #category : 'settings' }
ModernMorphic class >> useGoogleSansFonts: aBoolean [

	^ self useNotoFonts: aBoolean
]

{ #category : 'settings' }
ModernMorphic class >> useMaterialIcons [

	^ useMaterialIcons ifNil: [ useMaterialIcons := true ]
]

{ #category : 'settings' }
ModernMorphic class >> useMaterialIcons: aBoolean [

	useMaterialIcons := aBoolean.
	self isInstalled ifFalse: [ ^ self ].
	aBoolean
		ifTrue: [ self activateMaterialIconsIfWanted ]
		ifFalse: [ self restorePreviousIcons ].
	ModernIconScaleRegistry reset.
	self refreshOpenWindows
]

{ #category : 'settings' }
ModernMorphic class >> useNotoFonts [

	^ useNotoFonts ifNil: [ useNotoFonts := true ]
]

{ #category : 'settings' }
ModernMorphic class >> useNotoFonts: aBoolean [

	useNotoFonts := aBoolean.
	self isInstalled ifFalse: [ ^ self ].
	aBoolean
		ifTrue: [ self activateNotoFontsIfWanted ]
		ifFalse: [ self restorePreviousFonts ].
	self refreshOpenWindows
]

{ #category : 'verifying' }
ModernMorphic class >> verify [
	"Answer an Array of consistency problem strings (empty when healthy)"

	| problems |
	problems := OrderedCollection new.
	self overridesClass ifNotNil: [ :overrides |
		problems addAll: overrides verify ].
	((installed == true) and: [
		 (self isModernThemeClass: UITheme current class) not ]) ifTrue: [
		problems add: 'ModernMorphic marked installed, but active UITheme is '
			, UITheme current class name ].
	^ problems asArray
]
