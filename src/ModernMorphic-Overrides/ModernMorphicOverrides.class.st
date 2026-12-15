"
I install, verify, and uninstall the SHA-256 source-guarded Tier 1 runtime patches of `modern-morphic.st`, organized into five groups:

1. `#hidpiIcons`: `Canvas>>#formSet:at:sourceRect:rule:`, `ScalingCanvas>>#scaledFormForFormSet:`, `#drawFormSet:at:`, `#translucentFormSet:at:`, `#stencilFormSet:at:color:`, `#formSet:at:sourceRect:rule:`, `#image:at:sourceRect:rule:`, `ImageMorph>>#form:`, and `AlphaImageMorph>>#image:size:` (crisp `FormSet` selection via `ModernIconScaleRegistry` across `1.25x`, `1.5x`, `2x`, including 1-element `FormSet` wrappers in `ImageMorph`, `AlphaImageMorph`, and `MenuItemMorph`);
2. `#hidpiDamage`: `OSWorldRenderer>>#updateDamage:` (snap scaled damage rectangles via `(origin * scale) floor corner: (corner * scale) ceiling`);
3. `#roundedCorners`: `FormCanvas>>#roundCornersOf:in:during:` and `PluggableCanvas>>#roundCornersOf:in:during:` (physical-pixel Cairo anti-aliased corner masking via `ModernCornerRounder`, falling back to `CornerRounder` without Cairo);
4. `#metricsAndTabs`: `FTTableMorph class>>#defaultRowHeight` (comfortable integer row height), Calypso's `TabMorph>>#drawOn:` (flat underline tab without diagonal polygon lines), and `RubScrollBar>>#normalThumbFillStyle` / `#pressedThumbFillStyle` (preserve rounded pill `FillStyle` instead of flattening to a solid `Color`);
5. `#taskbarSafety`: `TaskbarMorph>>#ownerChanged` (catch `Error` instead of `Exception` and guard `self world ifNotNil: [ self updateTasks ]` so resumable `Notification` / `Deprecation` signals during synchronous `displayWorld` layout — or detached non-world owners — never delete the taskbar or crash `TaskbarMorph>>#worldMorphs`).

All installations and restorations run unpreemptively inside `SystemAnnouncer uniqueInstance suspendAllWhile:` with `logged: false`, keeping every core Pharo `MCWorkingCopy` at `modified = false` and logging nothing in Epicea.
"
Class {
	#name : 'ModernMorphicOverrides',
	#superclass : 'Object',
	#classInstVars : [
		'records',
		'cache',
		'wantedGroups',
		'lastReport'
	],
	#category : 'ModernMorphic-Overrides',
	#package : 'ModernMorphic-Overrides'
}

{ #category : 'state' }
ModernMorphicOverrides class >> cache [

	^ cache ifNil: [ cache := Dictionary new ]
]

{ #category : 'tables' }
ModernMorphicOverrides class >> groups [

	^ #( #hidpiIcons #hidpiDamage #roundedCorners #metricsAndTabs #taskbarSafety )
]

{ #category : 'testing' }
ModernMorphicOverrides class >> hasStalePatches [

	^ self installedGroups anySatisfy: [ :g |
		  | recs |
		  recs := self records at: g ifAbsent: [ #(  ) ].
		  (self staleRecordsOf: g) isNotEmpty or: [ recs size ~= (self specsOf: g) size ] ]
]

{ #category : 'settings' }
ModernMorphicOverrides class >> hidpiDamageEnabled [

	^ self installedGroups includes: #hidpiDamage
]

{ #category : 'settings' }
ModernMorphicOverrides class >> hidpiDamageEnabled: aBoolean [

	self setGroup: #hidpiDamage enabled: aBoolean
]

{ #category : 'settings' }
ModernMorphicOverrides class >> hidpiIconsEnabled [

	^ self installedGroups includes: #hidpiIcons
]

{ #category : 'settings' }
ModernMorphicOverrides class >> hidpiIconsEnabled: aBoolean [

	self setGroup: #hidpiIcons enabled: aBoolean
]

{ #category : 'class initialization' }
ModernMorphicOverrides class >> initialize [

	[ SessionManager default unregisterClassNamed: self name ]
		on: Error
		do: [ :e |  ].
	SessionManager default registerUserClassNamed: self name
]

{ #category : 'installing' }
ModernMorphicOverrides class >> install [
	"Install all 5 guarded override groups whose SHA-256 source checks pass"

	^ self install: self groups
]

{ #category : 'installing' }
ModernMorphicOverrides class >> install: groupCollection [
	"Pre-verify SHA-256 guards and pre-compile patches outside quietly:, then swap methods unpreemptively inside SystemAnnouncer suspendAllWhile: so zero core packages are marked modified"

	| requested plans |
	lastReport := OrderedCollection new.
	requested := self groups select: [ :g | groupCollection includes: g ].
	plans := requested collect: [ :g | g -> (self prepareGroupPlan: g) ].
	[
	self quietly: [
		plans do: [ :assoc |
			self applyGroupPlan: assoc value forGroup: assoc key ] ] ]
		on: Error
		do: [ :e | lastReport add: 'install error: ' , e description ].
	self wantedGroups: (self groups select: [ :g |
			 (self wantedGroups includes: g) or: [ requested includes: g ] ]).
	lastReport addAll: self verify.
	^ requested select: [ :g | self installedGroups includes: g ]
]

{ #category : 'private - installing' }
ModernMorphicOverrides class >> applyGroupPlan: plan forGroup: group [

	| status problems compiledSpecs log |
	status := plan at: 1.
	status = #guardFailed ifTrue: [
		problems := plan at: 2.
		(self installedGroups includes: group) ifTrue: [
			self uninstallGroup: group.
			^ lastReport add: group printString , ' uninstalled: ' , ('; ' join: problems) ].
		^ lastReport add: group printString , ' skipped: ' , ('; ' join: problems) ].
	status = #compileFailed ifTrue: [
		^ lastReport add: group printString , ' failed (' , (plan at: 2) , '); skipped' ].
	(self staleRecordsOf: group) do: [ :r |
		self uninstallRecord: r cache: false.
		self forgetRecord: r.
		lastReport add: 'stale patch replaced: ' , r methodName ].
	compiledSpecs := plan at: 2.
	log := OrderedCollection new.
	[
	compiledSpecs do: [ :entry |
		self
			installPreparedSpec: entry first
			patchMethod: entry second
			group: group
			log: log ] ]
		on: Error
		do: [ :e |
			log reverseDo: [ :undo |
				[ undo value ]
					on: Error
					do: [ :e2 |  ] ].
			lastReport add: group printString , ' failed (' , e description , '); undone' ]
]

{ #category : 'private - installing' }
ModernMorphicOverrides class >> prepareGroupPlan: group [
	"Run SHA-256 guard checks (warming HashCache) and compile replacement methods BEFORE entering the unpreemptive SystemAnnouncer-suspended critical section"

	| problems compiledSpecs |
	problems := [ ModernMorphicGuards check: group ]
		            on: Error
		            do: [ :e | { 'guard exception: ' , e description } ].
	problems isNotEmpty ifTrue: [ ^ { #guardFailed. problems } ].
	compiledSpecs := OrderedCollection new.
	[
	(self specsOf: group) do: [ :spec |
		| cls sel current source key cached patch |
		cls := self targetClassOf: spec.
		sel := spec at: 3.
		current := cls compiledMethodAt: sel.
		source := spec at: 4.
		key := self keyOf: spec.
		cached := self cache at: key ifAbsent: [ nil ].
		(cached notNil and: [
			 cached original == current and: [
				 cached source = source and: [ cached matchesLayoutOf: cls ] ] ])
			ifFalse: [ cached := nil ].
		patch := cached
			         ifNotNil: [ cached method ]
			         ifNil: [
				         cls compiler
					         source: source;
					         compile ].
		(self isPatch: patch) ifFalse: [
			self error: sel asString , ' lacks <modernMorphicPatch:> pragma' ].
		compiledSpecs add: { spec. patch } ] ]
		on: Error
		do: [ :e | ^ { #compileFailed. e description } ].
	^ { #ready. compiledSpecs }
]

{ #category : 'private - installing' }
ModernMorphicOverrides class >> installPreparedSpec: spec patchMethod: patch group: group log: log [

	| cls sel current protocol source key record |
	cls := self targetClassOf: spec.
	sel := spec at: 3.
	current := cls compiledMethodAt: sel.
	(self isPatch: current) ifTrue: [ ^ self ].
	protocol := cls protocolNameOfSelector: sel.
	source := spec at: 4.
	key := self keyOf: spec.
	log add: [ self put: current in: cls at: sel protocol: protocol ].
	self put: patch in: cls at: sel protocol: protocol.
	record := ModernMorphicPatchRecord new
		          targetClassName: (spec at: 1);
		          isMeta: (spec at: 2);
		          selector: sel;
		          group: group;
		          original: current;
		          originalProtocol: protocol;
		          method: patch;
		          source: source;
		          recordLayoutOf: cls;
		          yourself.
	self recordInstalled: record inGroup: group log: log.
	self cache removeKey: key ifAbsent: [  ]
]

{ #category : 'state' }
ModernMorphicOverrides class >> installedGroups [

	^ self groups select: [ :g |
		  (self records at: g ifAbsent: [ #(  ) ]) isNotEmpty ]
]

{ #category : 'testing' }
ModernMorphicOverrides class >> isCurrent: aRecord [

	| spec |
	spec := (self specsOf: aRecord group)
		        detect: [ :each | (self keyOf: each) = aRecord key ]
		        ifNone: [ ^ false ].
	^ (spec at: 4) = aRecord source
]

{ #category : 'testing' }
ModernMorphicOverrides class >> isInstalled [

	^ self installedGroups isNotEmpty
]

{ #category : 'testing' }
ModernMorphicOverrides class >> isPatch: aMethod [

	^ aMethod notNil and: [ aMethod hasPragmaNamed: #modernMorphicPatch: ]
]

{ #category : 'tables' }
ModernMorphicOverrides class >> keyOf: spec [

	^ { (spec at: 1). (spec at: 2). (spec at: 3) }
]

{ #category : 'state' }
ModernMorphicOverrides class >> lastReport [

	^ (lastReport ifNil: [ #(  ) ]) asArray
]

{ #category : 'settings' }
ModernMorphicOverrides class >> metricsAndTabsEnabled [

	^ self installedGroups includes: #metricsAndTabs
]

{ #category : 'settings' }
ModernMorphicOverrides class >> metricsAndTabsEnabled: aBoolean [

	self setGroup: #metricsAndTabs enabled: aBoolean
]

{ #category : 'state' }
ModernMorphicOverrides class >> originalAt: key [

	self records do: [ :recs |
		recs do: [ :r | r key = key ifTrue: [ ^ r original ] ] ].
	^ nil
]

{ #category : 'private - installing' }
ModernMorphicOverrides class >> forgetRecord: aRecord [

	(self records at: aRecord group ifAbsent: [ nil ]) ifNotNil: [ :recs |
		recs remove: aRecord ifAbsent: [  ].
		recs isEmpty ifTrue: [ self records removeKey: aRecord group ifAbsent: [  ] ] ]
]

{ #category : 'private - installing' }
ModernMorphicOverrides class >> put: aMethod in: cls at: sel protocol: protocol [
	"Install an already-compiled method silently without logging or marking MCWorkingCopy dirty"

	(cls respondsTo: #methodInstaller)
		ifTrue: [
			cls methodInstaller
				logged: false;
				install: aMethod into: cls compiler: nil ]
		ifFalse: [ cls addSelector: sel withMethod: aMethod ].
	(protocol notNil and: [ (cls protocolNameOfSelector: sel) ~= protocol ])
		ifTrue: [ cls classify: sel under: protocol ]
]

{ #category : 'private - installing' }
ModernMorphicOverrides class >> quietly: aBlock [
	"Run aBlock unpreemptively with SystemAnnouncer suspended so Monticello, Iceberg, and Epicea record zero modifications"

	^ [ SystemAnnouncer uniqueInstance suspendAllWhile: aBlock ]
		  valueUnpreemptively
]

{ #category : 'private - installing' }
ModernMorphicOverrides class >> recordInstalled: aRecord inGroup: group log: log [

	| recs old |
	recs := self records at: group ifAbsentPut: [ OrderedCollection new ].
	old := recs detect: [ :r | r key = aRecord key ] ifNone: [ nil ].
	old
		ifNil: [ recs add: aRecord ]
		ifNotNil: [ recs at: (recs indexOf: old) put: aRecord ].
	log add: [
		old
			ifNil: [ recs remove: aRecord ifAbsent: [  ] ]
			ifNotNil: [ recs at: (recs indexOf: aRecord) put: old ].
		recs isEmpty ifTrue: [ self records removeKey: group ifAbsent: [  ] ] ]
]

{ #category : 'state' }
ModernMorphicOverrides class >> records [

	^ records ifNil: [ records := Dictionary new ]
]

{ #category : 'installing' }
ModernMorphicOverrides class >> refreshAfterLoad [

	ModernMorphicGuards resetCaches.
	(self isInstalled and: [ self hasStalePatches ]) ifFalse: [ ^ self ].
	self install: self installedGroups
]

{ #category : 'settings' }
ModernMorphicOverrides class >> roundedCornersEnabled [

	^ self installedGroups includes: #roundedCorners
]

{ #category : 'settings' }
ModernMorphicOverrides class >> roundedCornersEnabled: aBoolean [

	self setGroup: #roundedCorners enabled: aBoolean
]

{ #category : 'settings' }
ModernMorphicOverrides class >> setGroup: aGroup enabled: aBoolean [

	aBoolean
		ifTrue: [ self install: { aGroup } ]
		ifFalse: [ self uninstall: { aGroup } ].
	ModernMorphic refreshOpenWindows
]

{ #category : 'settings' }
ModernMorphicOverrides class >> settingsOn: aBuilder [

	(aBuilder setting: #hidpiIconsEnabled)
		target: self;
		label: 'HiDPI FormSet icon scaling (1.25x / 1.5x / 2x)';
		description: 'Resolve 1x Forms and FormSets to crisp multi-scale icon bitmaps on ScalingCanvas'.
	(aBuilder setting: #hidpiDamageEnabled)
		target: self;
		label: 'Fractional-DPI physical damage snapping';
		description: 'Snap OSWorldRenderer scaled damage rects to floor/ceiling physical pixel boundaries'.
	(aBuilder setting: #roundedCornersEnabled)
		target: self;
		label: 'Anti-aliased Cairo physical rounded corners';
		description: 'Replace 1-bit CornerRounder masks with physical-pixel Cairo anti-aliased corner compositing'.
	(aBuilder setting: #metricsAndTabsEnabled)
		target: self;
		label: 'Integer FastTable row height & flat Calypso tabs';
		description: 'Use comfortable integer defaultRowHeight (25 px) and flat underline TabMorph rendering'.
	(aBuilder setting: #taskbarSafetyEnabled)
		target: self;
		label: 'Taskbar layout notification & world safety';
		description: 'Catch Error (not Notification/Deprecation) and guard world presence in TaskbarMorph>>#ownerChanged'
]

{ #category : 'tables' }
ModernMorphicOverrides class >> sourceAlphaImageMorphImageSize [

	^ 'image: aForm size: aPoint
	<modernMorphicPatch: #hidpiIcons>
	| fs |
	fs := (Smalltalk globals at: #ModernIconScaleRegistry ifAbsent: [ nil ])
		ifNotNil: [ :reg | reg fullFormSetForForm: aForm ]
		ifNil: [ nil ].
	^ self formSet: (fs ifNil: [ FormSet form: aForm ]) size: aPoint'
]

{ #category : 'tables' }
ModernMorphicOverrides class >> sourceCanvasFormSet [

	^ 'formSet: aFormSet at: aPoint sourceRect: sourceRect rule: rule
	<modernMorphicPatch: #hidpiIcons>
	| canvasScale reg form sx sy scaledRect |
	((self respondsTo: #canvas) and: [ (self respondsTo: #scale) not ]) ifTrue: [
		(self canvas respondsTo: #scale) ifTrue: [
			^ self canvas formSet: aFormSet at: aPoint sourceRect: sourceRect rule: rule ] ].
	canvasScale := (self respondsTo: #scale)
		ifTrue: [ self scale ]
		ifFalse: [ 1 ].
	reg := Smalltalk globals at: #ModernIconScaleRegistry ifAbsent: [ nil ].
	(canvasScale = 1 or: [ reg isNil ]) ifTrue: [
		^ self image: aFormSet asForm at: aPoint sourceRect: sourceRect rule: rule ].
	form := reg formFromFormSet: aFormSet atScale: canvasScale.
	sx := aFormSet width = 0 ifTrue: [ 1 ] ifFalse: [ form width / aFormSet width ].
	sy := aFormSet height = 0 ifTrue: [ 1 ] ifFalse: [ form height / aFormSet height ].
	scaledRect := (sourceRect origin x * sx) rounded @ (sourceRect origin y * sy) rounded
		corner: (sourceRect corner x * sx) rounded @ (sourceRect corner y * sy) rounded.
	^ self image: form at: aPoint sourceRect: scaledRect rule: rule'
]

{ #category : 'tables' }
ModernMorphicOverrides class >> sourceFTTableDefaultRowHeight [

	^ 'defaultRowHeight
	<modernMorphicPatch: #metricsAndTabs>
	(Smalltalk globals at: #ModernMorphic ifAbsent: [ nil ])
		ifNotNil: [ :mm | ^ mm comfortableTableRowHeight ].
	^ (StandardFonts defaultFont height * 1.38) ceiling max: 25'
]

{ #category : 'tables' }
ModernMorphicOverrides class >> sourceImageMorphForm [

	^ 'form: aForm
	<modernMorphicPatch: #hidpiIcons>
	| fs |
	fs := (Smalltalk globals at: #ModernIconScaleRegistry ifAbsent: [ nil ])
		ifNotNil: [ :reg | reg fullFormSetForForm: aForm ]
		ifNil: [ nil ].
	self formSet: (fs ifNil: [ FormSet form: aForm ])'
]

{ #category : 'tables' }
ModernMorphicOverrides class >> sourceRoundCorners [

	^ 'roundCornersOf: aMorph in: bounds during: aBlock
	<modernMorphicPatch: #roundedCorners>
	(Smalltalk globals at: #ModernCornerRounder ifAbsent: [ nil ])
		ifNotNil: [ :rounder |
			^ rounder
				roundCornersOf: aMorph
				on: self
				in: bounds
				during: aBlock ].
	aMorph wantsRoundedCorners ifFalse: [ ^ aBlock value ].
	(self seesNothingOutside: (CornerRounder rectWithinCornersOf: bounds))
		ifTrue: [ ^ aBlock value ].
	^ CornerRounder
		roundCornersOf: aMorph
		on: self
		in: bounds
		displayBlock: aBlock
		borderWidth: aMorph borderWidthForRounding
		corners: aMorph roundedCorners'
]

{ #category : 'tables' }
ModernMorphicOverrides class >> sourceRubScrollBarNormalThumbFillStyle [

	^ 'normalThumbFillStyle
	<modernMorphicPatch: #metricsAndTabs>
	| fs |
	fs := self theme scrollbarNormalThumbFillStyleFor: self.
	fs isSolidFill ifFalse: [ ^ fs ].
	^ fs asColor darker'
]

{ #category : 'tables' }
ModernMorphicOverrides class >> sourceRubScrollBarPressedThumbFillStyle [

	^ 'pressedThumbFillStyle
	<modernMorphicPatch: #metricsAndTabs>
	| fs |
	fs := self theme scrollbarPressedThumbFillStyleFor: self.
	fs isSolidFill ifFalse: [ ^ fs ].
	^ fs asColor darker'
]

{ #category : 'tables' }
ModernMorphicOverrides class >> sourceScalingCanvasDrawFormSet [

	^ 'drawFormSet: formSet at: point
	<modernMorphicPatch: #hidpiIcons>
	formCanvas
		drawImage: (self scaledFormForFormSet: formSet)
		at: (point * scale) rounded'
]

{ #category : 'tables' }
ModernMorphicOverrides class >> sourceScalingCanvasFormSet [

	^ 'formSet: aFormSet at: aPoint sourceRect: sourceRect rule: rule
	<modernMorphicPatch: #hidpiIcons>
	| scaledForm sx sy scaledRect |
	scaledForm := self scaledFormForFormSet: aFormSet.
	sx := aFormSet width = 0 ifTrue: [ scale ] ifFalse: [ scaledForm width / aFormSet width ].
	sy := aFormSet height = 0 ifTrue: [ scale ] ifFalse: [ scaledForm height / aFormSet height ].
	scaledRect := (sourceRect origin x * sx) rounded @ (sourceRect origin y * sy) rounded
		corner: (sourceRect corner x * sx) rounded @ (sourceRect corner y * sy) rounded.
	formCanvas
		image: scaledForm
		at: (aPoint * scale) rounded
		sourceRect: scaledRect
		rule: rule'
]

{ #category : 'tables' }
ModernMorphicOverrides class >> sourceScalingCanvasImage [

	^ 'image: aForm at: aPoint sourceRect: sourceRect rule: rule
	<modernMorphicPatch: #hidpiIcons>
	| reg sub cropped destOrigin scaled |
	scale = 1 ifTrue: [
		^ formCanvas
			image: aForm
			at: aPoint rounded
			sourceRect: sourceRect
			rule: rule ].
	reg := Smalltalk globals at: #ModernIconScaleRegistry ifAbsent: [ nil ].
	reg ifNotNil: [
		(reg scaledFormOrNilForRegistered: aForm atScale: scale) ifNotNil: [ :scaledIcon |
			| sx sy scaledRect |
			sx := aForm width = 0 ifTrue: [ scale ] ifFalse: [ scaledIcon width / aForm width ].
			sy := aForm height = 0 ifTrue: [ scale ] ifFalse: [ scaledIcon height / aForm height ].
			scaledRect := (sourceRect origin x * sx) rounded @ (sourceRect origin y * sy) rounded
				corner: (sourceRect corner x * sx) rounded @ (sourceRect corner y * sy) rounded.
			^ formCanvas
				image: scaledIcon
				at: (aPoint * scale) rounded
				sourceRect: scaledRect
				rule: rule ] ].
	sub := sourceRect intersect: aForm boundingBox.
	(sub width <= 0 or: [ sub height <= 0 ]) ifTrue: [ ^ self ].
	cropped := sub = aForm boundingBox
		ifTrue: [ aForm ]
		ifFalse: [ aForm copy: sub ].
	destOrigin := ((aPoint + (sub origin - sourceRect origin)) * scale) rounded.
	scaled := cropped scaledToExactSize: ((sub extent * scale) rounded max: 1 @ 1).
	formCanvas
		image: scaled
		at: destOrigin
		sourceRect: scaled boundingBox
		rule: rule'
]

{ #category : 'tables' }
ModernMorphicOverrides class >> sourceScalingCanvasScaledFormForFormSet [

	^ 'scaledFormForFormSet: formSet
	<modernMorphicPatch: #hidpiIcons>
	(Smalltalk globals at: #ModernIconScaleRegistry ifAbsent: [ nil ])
		ifNotNil: [ :reg | ^ reg formFromFormSet: formSet atScale: scale ].
	^ formSet asFormAtScale: scale'
]

{ #category : 'tables' }
ModernMorphicOverrides class >> sourceScalingCanvasStencilFormSet [

	^ 'stencilFormSet: stencilFormSet at: aPoint color: aColor
	<modernMorphicPatch: #hidpiIcons>
	formCanvas
		stencil: (self scaledFormForFormSet: stencilFormSet)
		at: (aPoint * scale) rounded
		color: aColor'
]

{ #category : 'tables' }
ModernMorphicOverrides class >> sourceScalingCanvasTranslucentFormSet [

	^ 'translucentFormSet: formSet at: point
	<modernMorphicPatch: #hidpiIcons>
	formCanvas
		translucentImage: (self scaledFormForFormSet: formSet)
		at: (point * scale) rounded'
]

{ #category : 'tables' }
ModernMorphicOverrides class >> sourceTabMorphDrawOn [

	^ 'drawOn: aCanvas
	<modernMorphicPatch: #metricsAndTabs>
	(Smalltalk globals at: #ModernMorphic ifAbsent: [ nil ])
		ifNotNil: [ :mm | ^ mm drawModernTabMorph: self on: aCanvas ].
	super drawOn: aCanvas'
]

{ #category : 'tables' }
ModernMorphicOverrides class >> sourceTaskbarMorphOwnerChanged [

	^ 'ownerChanged
	<modernMorphicPatch: #taskbarSafety>
	self owner ifNil: [ ^ self ].
	[
	self updateBounds.
	self world ifNotNil: [ self updateTasks ] ]
		on: Error
		do: [ :ex |
			self delete.
			ex pass ].
	super ownerChanged'
]

{ #category : 'tables' }
ModernMorphicOverrides class >> sourceUpdateDamage [

	^ 'updateDamage: allDamage
	<modernMorphicPatch: #hidpiDamage>
	| scale scaledDamage |
	scale := self canvasScaleFactor.
	scaledDamage := (Smalltalk globals at: #ModernMorphic ifAbsent: [ nil ])
		ifNotNil: [ :mm | mm snapDamageRectangles: allDamage scale: scale ]
		ifNil: [
			scale = 1
				ifTrue: [ allDamage ]
				ifFalse: [
					allDamage collect: [ :r |
						(r origin * scale) floor corner: (r corner * scale) ceiling ] ] ].
	"quickly copy altered rects of canvas to Display:"
	self osWindowRenderer updateAreas: scaledDamage immediate: false'
]

{ #category : 'tables' }
ModernMorphicOverrides class >> specsOf: group [
	"Each spec: { className. isMeta. selector. replacementSource }"

	group = #hidpiIcons ifTrue: [
		^ {
			  { #Canvas. false. #formSet:at:sourceRect:rule:. self sourceCanvasFormSet }.
			  { #ScalingCanvas. false. #scaledFormForFormSet:. self sourceScalingCanvasScaledFormForFormSet }.
			  { #ScalingCanvas. false. #drawFormSet:at:. self sourceScalingCanvasDrawFormSet }.
			  { #ScalingCanvas. false. #translucentFormSet:at:. self sourceScalingCanvasTranslucentFormSet }.
			  { #ScalingCanvas. false. #stencilFormSet:at:color:. self sourceScalingCanvasStencilFormSet }.
			  { #ScalingCanvas. false. #formSet:at:sourceRect:rule:. self sourceScalingCanvasFormSet }.
			  { #ScalingCanvas. false. #image:at:sourceRect:rule:. self sourceScalingCanvasImage }.
			  { #ImageMorph. false. #form:. self sourceImageMorphForm }.
			  { #AlphaImageMorph. false. #image:size:. self sourceAlphaImageMorphImageSize } } ].
	group = #hidpiDamage ifTrue: [
		^ { { #OSWorldRenderer. false. #updateDamage:. self sourceUpdateDamage } } ].
	group = #roundedCorners ifTrue: [
		^ {
			  { #FormCanvas. false. #roundCornersOf:in:during:. self sourceRoundCorners }.
			  { #PluggableCanvas. false. #roundCornersOf:in:during:. self sourceRoundCorners } } ].
	group = #metricsAndTabs ifTrue: [
		^ {
			  { #FTTableMorph. true. #defaultRowHeight. self sourceFTTableDefaultRowHeight }.
			  { #TabMorph. false. #drawOn:. self sourceTabMorphDrawOn }.
			  { #RubScrollBar. false. #normalThumbFillStyle. self sourceRubScrollBarNormalThumbFillStyle }.
			  { #RubScrollBar. false. #pressedThumbFillStyle. self sourceRubScrollBarPressedThumbFillStyle } } ].
	group = #taskbarSafety ifTrue: [
		^ { { #TaskbarMorph. false. #ownerChanged. self sourceTaskbarMorphOwnerChanged } } ].
	^ #(  )
]

{ #category : 'private - checks' }
ModernMorphicOverrides class >> staleRecordsOf: group [

	^ (self records at: group ifAbsent: [ #(  ) ]) reject: [ :r | self isCurrent: r ]
]

{ #category : 'system startup' }
ModernMorphicOverrides class >> startUp: resuming [

	resuming ifFalse: [ ^ self ].
	(self wantedGroups isEmpty and: [ self installedGroups isEmpty ]) ifTrue: [
		^ self ].
	self wantedGroups isNotEmpty ifTrue: [ self install: self wantedGroups ].
	self verify
]

{ #category : 'private - installing' }
ModernMorphicOverrides class >> targetClassOf: spec [

	| cls |
	cls := Smalltalk globals at: (spec at: 1) ifAbsent: [ ^ nil ].
	cls isBehavior ifFalse: [ ^ nil ].
	^ (spec at: 2)
		  ifTrue: [ cls class ]
		  ifFalse: [ cls ]
]

{ #category : 'settings' }
ModernMorphicOverrides class >> taskbarSafetyEnabled [

	^ self installedGroups includes: #taskbarSafety
]

{ #category : 'settings' }
ModernMorphicOverrides class >> taskbarSafetyEnabled: aBoolean [

	self setGroup: #taskbarSafety enabled: aBoolean
]

{ #category : 'tables' }
ModernMorphicOverrides class >> touchedPackageNames [
	"Answer the sorted Array of Pharo package names owning the 17 guarded target methods"

	| names |
	names := Set new.
	self groups do: [ :g |
		(self specsOf: g) do: [ :spec |
			| key orig |
			key := self keyOf: spec.
			orig := ModernMorphicGuards methodAt: key.
			orig ifNotNil: [
				[ orig package ifNotNil: [ :pkg | names add: pkg name ] ]
					on: Error
					do: [ :e |  ] ] ] ].
	^ names asSortedCollection asArray
]

{ #category : 'installing' }
ModernMorphicOverrides class >> uninstall [
	"Uninstall every group and clear wantedGroups"

	self uninstall: self groups.
	wantedGroups := #(  )
]

{ #category : 'installing' }
ModernMorphicOverrides class >> uninstall: groupCollection [
	"Uninstall the specified groups, restoring exact original CompiledMethods, and stop wanting them"

	lastReport := OrderedCollection new.
	[
	self quietly: [
		(self groups reverse select: [ :g | groupCollection includes: g ]) do: [ :g |
			self uninstallGroup: g ] ] ]
		on: Error
		do: [ :e | lastReport add: 'uninstall error: ' , e description ].
	self wantedGroups: (self wantedGroups reject: [ :g | groupCollection includes: g ]).
	^ self installedGroups
]

{ #category : 'private - installing' }
ModernMorphicOverrides class >> uninstallGroup: group [

	(self records at: group ifAbsent: [ #(  ) ]) reverseDo: [ :r |
		self uninstallRecord: r cache: true ].
	self records removeKey: group ifAbsent: [  ]
]

{ #category : 'private - installing' }
ModernMorphicOverrides class >> uninstallRecord: aRecord cache: keepInCache [

	| cls current toRestore |
	cls := aRecord targetClass.
	cls ifNil: [ ^ lastReport add: aRecord methodName , ': class missing' ].
	current := cls compiledMethodAt: aRecord selector ifAbsent: [ nil ].
	(self isPatch: current)
		ifTrue: [
			(aRecord matchesLayoutOf: cls)
				ifTrue: [
					toRestore := aRecord original.
					self
						put: toRestore
						in: cls
						at: aRecord selector
						protocol: aRecord originalProtocol.
					(cls compiledMethodAt: aRecord selector) == toRestore ifFalse: [
						lastReport add: aRecord methodName , ': original could not be restored' ] ]
				ifFalse: [
					toRestore := cls compiler
						             source: aRecord original sourceCode;
						             compile.
					self
						put: toRestore
						in: cls
						at: aRecord selector
						protocol: aRecord originalProtocol.
					keepInCache ifTrue: [ ^ self ] ] ]
		ifFalse: [
			lastReport add: aRecord methodName , ': modified externally since install, kept' ].
	(keepInCache and: [ aRecord matchesLayoutOf: cls ]) ifTrue: [
		self cache at: aRecord key put: aRecord ]
]

{ #category : 'class initialization' }
ModernMorphicOverrides class >> unload [

	self uninstall.
	[ SessionManager default unregisterClassNamed: self name ]
		on: Error
		do: [ :e |  ]
]

{ #category : 'verifying' }
ModernMorphicOverrides class >> verify [
	"Verify every installed group against SHA-256 guards and method drift; uninstall any group whose guards stopped matching; answer an Array of problem strings"

	| problems |
	problems := OrderedCollection new.
	self installedGroups copy do: [ :g |
		| guardFailures |
		guardFailures := ModernMorphicGuards check: g.
		guardFailures isNotEmpty
			ifTrue: [
				[ self quietly: [ self uninstallGroup: g ] ]
					on: Error
					do: [ :e | problems add: 'uninstall error: ' , e description ].
				guardFailures do: [ :msg |
					problems add: msg , ' (group ' , g printString , ' uninstalled)' ] ]
			ifFalse: [
				(self staleRecordsOf: g) do: [ :r |
					problems add: 'stale patch: ' , r methodName , ' (group ' , g printString , ')' ].
				(self records at: g ifAbsent: [ #(  ) ]) do: [ :r |
					| cls current |
					cls := r targetClass.
					cls
						ifNil: [ problems add: r methodName , ': class missing' ]
						ifNotNil: [
							current := cls compiledMethodAt: r selector ifAbsent: [ nil ].
							(self isPatch: current) ifFalse: [
								problems add: r methodName , ': not patched any more' ] ] ] ] ].
	^ problems asArray
]

{ #category : 'state' }
ModernMorphicOverrides class >> wantedGroups [

	^ wantedGroups ifNil: [ #(  ) ]
]

{ #category : 'state' }
ModernMorphicOverrides class >> wantedGroups: groupCollection [

	wantedGroups := self groups select: [ :g | groupCollection includes: g ]
]
