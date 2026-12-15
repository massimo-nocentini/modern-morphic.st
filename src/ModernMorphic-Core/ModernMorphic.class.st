"
I am the facade of `modern-morphic.st`:

```smalltalk
ModernMorphic installLight.   ""Activate ModernLightTheme, Google Noto fonts & SHA-256 guarded HiDPI overrides""
ModernMorphic installDark.    ""Activate ModernDarkTheme, Google Noto fonts & SHA-256 guarded HiDPI overrides""
ModernMorphic toggleTheme.    ""Switch Light <-> Dark and refresh all open windows live""
ModernMorphic uninstall.      ""Restore prior theme, prior StandardFonts, and exact stock methods""
ModernMorphic verify.         ""Answer Array of consistency problem strings (empty when healthy)""
```

I also expose Pharo `<systemsettings>` under Appearance and listen to `UIThemeChanged` so switching themes through Pharo's Settings Browser refreshes Shout caches, `ModernCairoStamps`, and all open `SystemWindow`, `RubScrolledTextMorph`, `FTTableMorph`, `TabGroupMorph`, `TabSelectorMorph`, `MenubarMorph`, and `TaskbarMorph` instances live.
"
Class {
	#name : 'ModernMorphic',
	#superclass : 'Object',
	#classInstVars : [
		'installed',
		'previousThemeClass',
		'previousFonts',
		'previousFontsInUse',
		'useNotoFonts',
		'useCairoStamps',
		'refreshing',
		'activatingTheme'
	],
	#category : 'ModernMorphic-Core',
	#package : 'ModernMorphic-Core'
}

{ #category : 'private' }
ModernMorphic class >> activateNotoFontsIfWanted [

	| noto sets |
	self useNotoFonts ifFalse: [ ^ self ].
	noto := Smalltalk globals at: #NotoFonts ifAbsent: [ ^ self ].
	noto isFreeTypeAvailable ifFalse: [ ^ self ].
	sets := Smalltalk globals at: #FontsFamilySet ifAbsent: [ nil ].
	(previousFonts isNil or: [ (installed == true) not and: [ noto isDefault not ] ])
		ifTrue: [
			previousFonts := self captureStandardFonts.
			previousFontsInUse := sets ifNotNil: [ :s | s inUse ] ].
	noto isDefault ifFalse: [ noto useAsDefault ]
]

{ #category : 'installing' }
ModernMorphic class >> activateThemeClass: aThemeClass [

	(installed == true) ifFalse: [
		(self isModernThemeClass: UITheme current class) ifFalse: [
			previousThemeClass := UITheme current class ] ].
	self subscribeToThemeChanges.
	self activateNotoFontsIfWanted.
	self installOverridesIfPresent.
	installed := true.
	ModernCairoStamps flushCache.
	ModernIconScaleRegistry reset.
	"Temporarily suppress onThemeChanged: and theme class>>beCurrent recursion during beCurrent so we refresh open windows once, not twice"
	refreshing := true.
	activatingTheme := true.
	[ aThemeClass beCurrent ] ensure: [
		activatingTheme := false.
		refreshing := false ].
	self refreshOpenWindowsThemeAlreadyAnnounced: true.
	^ UITheme current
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
ModernMorphic class >> currentMode [

	self isDark ifTrue: [ ^ #dark ].
	self isLight ifTrue: [ ^ #light ].
	^ #stock
]

{ #category : 'accessing' }
ModernMorphic class >> currentMode: aSymbol [

	aSymbol = #dark ifTrue: [ ^ self installDark ].
	aSymbol = #light ifTrue: [ ^ self installLight ].
	aSymbol = #stock ifTrue: [ ^ self uninstall ]
]

{ #category : 'drawing - tabs' }
ModernMorphic class >> drawModernTabMorph: aTabMorph on: aCanvas [
	"Flat axis-aligned replacement for Calypso's non-Spec2 TabMorph>>#drawOn: (zero diagonal polygon lines, zero ScalingCanvas 1x WarpBlt fallback)"

	| rect theme isSelected fill border accent accentHeight sep |
	rect := aTabMorph bounds.
	(rect width <= 0 or: [ rect height <= 0 ]) ifTrue: [ ^ self ].
	theme := aTabMorph theme.
	isSelected := [ aTabMorph selected ]
		              on: Error
		              do: [ :e | false ].
	border := theme borderColor.
	sep := (1 * theme displayScaleFactor) rounded max: 1.
	isSelected
		ifTrue: [
			fill := theme backgroundColor.
			aCanvas fillRectangle: rect color: fill.
			accent := theme baseSelectionColor.
			accentHeight := (2 * theme displayScaleFactor) rounded max: 2.
			aCanvas
				fillRectangle: (rect left @ (rect bottom - accentHeight) corner: rect right @ rect bottom)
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
	"Install Modern Dark theme, Google Noto fonts (when available), and SHA-256 guarded HiDPI overrides"

	<script>
	^ self activateThemeClass: ModernDarkTheme
]

{ #category : 'installing' }
ModernMorphic class >> installLight [
	"Install Modern Light theme, Google Noto fonts (when available), and SHA-256 guarded HiDPI overrides"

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

	^ UITheme current isKindOf: ModernDarkTheme
]

{ #category : 'testing' }
ModernMorphic class >> isInstalled [

	^ (installed == true) or: [ self isModernThemeClass: UITheme current class ]
]

{ #category : 'testing' }
ModernMorphic class >> isLight [

	^ UITheme current isKindOf: ModernLightTheme
]

{ #category : 'testing' }
ModernMorphic class >> isModernThemeClass: aClass [

	^ (aClass includesBehavior: ModernLightTheme) or: [
		  aClass includesBehavior: ModernDarkTheme ]
]

{ #category : 'private' }
ModernMorphic class >> onThemeChanged: anAnnouncement [
	"Keep overrides, Google Noto fonts, and open windows synchronized even when the user switches themes via Pharo's stock Settings / Theme Picker"

	refreshing == true ifTrue: [ ^ self ].
	ModernCairoStamps flushCache.
	ModernIconScaleRegistry reset.
	(self isModernThemeClass: UITheme current class)
		ifTrue: [
			installed == true ifFalse: [
				self activateNotoFontsIfWanted.
				self installOverridesIfPresent.
				installed := true ].
			self refreshOpenWindowsThemeAlreadyAnnounced: true ]
		ifFalse: [
			installed == true ifTrue: [
				self overridesClass ifNotNil: [ :overrides | overrides uninstall ].
				self restorePreviousFonts.
				previousThemeClass := nil.
				installed := false.
				self refreshOpenWindowsThemeAlreadyAnnounced: true ] ]
]

{ #category : 'accessing' }
ModernMorphic class >> overridesClass [

	^ Smalltalk globals at: #ModernMorphicOverrides ifAbsent: [ nil ]
]

{ #category : 'refreshing' }
ModernMorphic class >> refreshLiveMorph: morph forTheme: theme classes: classMap [
	"Refresh theme-baked colors on a single live morph during a single-pass walk of World and open SystemWindows"

	| clsName rubAreaClass rubFieldClass rubScrolledClass ftTableClass tabGroupClass |
	clsName := morph class name.
	rubAreaClass := classMap at: 1.
	rubFieldClass := classMap at: 2.
	rubScrolledClass := classMap at: 3.
	ftTableClass := classMap at: 4.
	tabGroupClass := classMap at: 5.
	(rubAreaClass notNil and: [ (morph isKindOf: rubAreaClass) and: [ morph class ~~ rubAreaClass ] ])
		ifTrue: [
			morph textColor: theme textColor.
			(morph respondsTo: #decoratorNamed:) ifTrue: [
				(morph decoratorNamed: #shoutStyler) ifNotNil: [ :styler |
					styler refreshStyling ] ].
			^ morph changed ].
	clsName = #RubPrimarySelectionMorph ifTrue: [
		morph color: theme selectionColor.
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
				ta textColor: theme textColor ].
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
		morph onImage: (morph isRadioButton
				 ifTrue: [ theme radioButtonMarkerForm ]
				 ifFalse: [ theme checkboxMarkerForm ]).
		morph fillStyle: morph fillStyleToUse.
		morph borderStyle: morph borderStyleToUse.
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
				fs forms size = 1 ifTrue: [
					(ModernIconScaleRegistry fullFormSetForForm: fs forms first) ifNotNil: [ :full |
						morph formSet: full ] ] ] ].
		^ morph changed ].
	clsName = #TabMorph ifTrue: [
		morph allMorphsDo: [ :m |
			(m isKindOf: StringMorph) ifTrue: [ m color: theme textColor ] ].
		^ morph changed ]
]

{ #category : 'refreshing' }
ModernMorphic class >> refreshOpenWindows [

	^ self refreshOpenWindowsThemeAlreadyAnnounced: false
]

{ #category : 'refreshing' }
ModernMorphic class >> refreshOpenWindowsThemeAlreadyAnnounced: worldAlreadyNotified [
	"Invalidate Shout caches, stamp caches, and cached widget colors across the World and all SystemWindows in a single Morphic tree pass"

	| theme world roots seen classMap |
	refreshing == true ifTrue: [ ^ self ].
	refreshing := true.
	[
	theme := UITheme current.
	ModernCairoStamps flushCache.
	ModernIconScaleRegistry reset.
	self refreshShoutForTheme: theme.
	self refreshTreeSitterStylersIfPresent.
	classMap := {
		            (Smalltalk globals at: #RubAbstractTextArea ifAbsent: [ nil ]).
		            (Smalltalk globals at: #RubTextFieldMorph ifAbsent: [ nil ]).
		            (Smalltalk globals at: #RubScrolledTextMorph ifAbsent: [ nil ]).
		            (Smalltalk globals at: #FTTableMorph ifAbsent: [ nil ]).
		            (Smalltalk globals at: #TabGroupMorph ifAbsent: [ nil ]) }.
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
	roots do: [ :root |
		(root == world and: [ worldAlreadyNotified not ]) ifTrue: [
			root submorphs do: [ :sub |
				((sub isKindOf: SystemWindow) or: [
					 #( #TaskbarMorph #MenubarMorph ) includes: sub class name ]) ifTrue: [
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
	world ifNotNil: [
		[
		world color: theme desktopColor.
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
ModernMorphic class >> refreshTreeSitterStylersIfPresent [

	(Smalltalk globals at: #TSHighlightStyler ifAbsent: [ nil ]) ifNotNil: [ :tsStylerClass |
		| newPalette |
		newPalette := [ tsStylerClass defaultPalette ]
			              on: Error
			              do: [ :e | nil ].
		newPalette ifNotNil: [
			tsStylerClass allInstancesDo: [ :styler |
				[ styler instVarNamed: #palette put: newPalette ]
					on: Error
					do: [ :e |  ] ] ] ].
	(Smalltalk globals at: #TSPlaygroundPresenter ifAbsent: [ nil ]) ifNotNil: [ :pgClass |
		pgClass allInstancesDo: [ :pg |
			[ pg reparseAll ]
				on: Error
				do: [ :e |  ] ] ].
	(Smalltalk globals at: #TSCodePreviewPresenter ifAbsent: [ nil ]) ifNotNil: [ :cpClass |
		cpClass allInstancesDo: [ :cp |
			[ (cp respondsTo: #refreshHighlighting) ifTrue: [ cp refreshHighlighting ] ]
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
	| group notoSetting cairoSetting |
	group := aBuilder group: #modernMorphic.
	self setParent: #appearance onSetting: group.
	group
		label: 'Modern Morphic';
		description: 'Modern Daylight / Dark themes, Google Noto fonts, Athens-Cairo FFI 9-slice stamps, and SHA-256 guarded HiDPI overrides';
		with: [
			(aBuilder pickOne: #currentMode)
				target: self;
				label: 'Theme mode';
				domainValues: {
						('Modern Light' -> #light).
						('Modern Dark' -> #dark).
						('Stock Pharo' -> #stock) };
				description: 'Switch between Modern Light, Modern Dark, and stock Pharo theme with live open-window refresh'.
			notoSetting := aBuilder setting: #useNotoFonts.
			notoSetting target: self.
			self setDefault: true onSetting: notoSetting.
			notoSetting
				label: 'Use Google Noto fonts (Noto Sans & Noto Sans Mono)';
				description: 'Activate embedded Google Noto UI and monospaced code fonts from fonts.st when installing Modern Morphic'.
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
	"Toggle between Modern Light and Modern Dark with live open-window refresh"

	<script>
	^ self isLight
		  ifTrue: [ self installDark ]
		  ifFalse: [ self installLight ]
]

{ #category : 'installing' }
ModernMorphic class >> uninstall [
	"Uninstall Tier 1 overrides, restore prior StandardFonts and prior UITheme, flush caches, and refresh open windows"

	<script>
	| fallbackTheme |
	self overridesClass ifNotNil: [ :overrides | overrides uninstall ].
	self restorePreviousFonts.
	ModernCairoStamps flushCache.
	ModernIconScaleRegistry reset.
	fallbackTheme := (previousThemeClass notNil and: [
		                  (self isModernThemeClass: previousThemeClass) not ])
		                 ifTrue: [ previousThemeClass ]
		                 ifFalse: [
			                 (self isModernThemeClass: UITheme current class)
				                 ifTrue: [ UITheme current class superclass ]
				                 ifFalse: [ PharoLightTheme ] ].
	previousThemeClass := nil.
	installed := false.
	(self isModernThemeClass: UITheme current class) ifTrue: [
		refreshing := true.
		activatingTheme := true.
		[ fallbackTheme beCurrent ] ensure: [
			activatingTheme := false.
			refreshing := false ] ].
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
