"
I maintain a weak `1x Form -> FormSet` lookup registry so that every Morphic and Spec2 widget passing a `1x` `Form` (`Object>>#iconNamed:`, `SpImageTableColumn`, `PluggableButtonMorph`, Calypso tree rows) automatically resolves to its crisp multi-scale `FormSet` level (`1.25x`, `1.5x` / 24 px, `2x` / 32 px) on `ScalingCanvas`.

I sync lazily with:
1. `ThemeIcons current` (`MaterialSymbolsThemeIcons` or Pharo's `svgPack`), mapping each `1x` `Form` in `iconsPerScale` to its `FormSet`;
2. `ScalingCanvas`'s stock `FormMapping` (`1x Form -> 2x Form`).

Custom callers and tests can also register `Form -> FormSet` entries via `#registerForm:formSet:`.
"
Class {
	#name : 'ModernIconScaleRegistry',
	#superclass : 'Object',
	#classInstVars : [
		'registry',
		'customRegistry',
		'scaledCache',
		'syncedIconPack',
		'syncedIconsPerScale',
		'syncedScale1Size',
		'syncedFormMappingSize',
		'syncedIsDark'
	],
	#category : 'ModernMorphic-Core',
	#package : 'ModernMorphic-Core'
}

{ #category : 'private' }
ModernIconScaleRegistry class >> customRegistry [

	^ customRegistry ifNil: [ customRegistry := WeakIdentityKeyDictionary new ]
]

{ #category : 'syncing' }
ModernIconScaleRegistry class >> ensureSynced [

	| currentPack currentPerScale scale1Forms scale1Size formMapping mappingSize isDark |
	currentPack := (Smalltalk globals at: #ThemeIcons ifAbsent: [ nil ])
		               ifNotNil: [ :cls |
			               (cls classPool includesKey: #Current)
				               ifTrue: [ cls classVarNamed: #Current ]
				               ifFalse: [ nil ] ].
	currentPerScale := currentPack ifNotNil: [
		                   [ currentPack iconsPerScale ]
			                   on: Error
			                   do: [ :e | nil ] ].
	scale1Forms := currentPerScale ifNotNil: [
		               currentPerScale
			               at: 1.0
			               ifAbsent: [ currentPerScale at: 1 ifAbsent: [ nil ] ] ].
	scale1Size := scale1Forms ifNil: [ 0 ] ifNotNil: [ :d | d size ].
	formMapping := (Smalltalk globals at: #ScalingCanvas ifAbsent: [ nil ])
		               ifNotNil: [ :cls |
			               (cls classPool includesKey: #FormMapping)
				               ifTrue: [ cls classVarNamed: #FormMapping ]
				               ifFalse: [ nil ] ].
	mappingSize := formMapping ifNil: [ 0 ] ifNotNil: [ :m | m size ].
	isDark := [ UITheme current isDarkTheme ]
		          on: Error
		          do: [ :e | false ].
	(registry notNil and: [
		 syncedIconPack == currentPack and: [
			 syncedIconsPerScale == currentPerScale and: [
				 syncedScale1Size = scale1Size and: [
					 syncedFormMappingSize = mappingSize and: [ syncedIsDark == isDark ] ] ] ] ])
		ifTrue: [ ^ self ].
	self
		rebuildForPack: currentPack
		iconsPerScale: currentPerScale
		formMapping: formMapping
		isDark: isDark
]

{ #category : 'resolving' }
ModernIconScaleRegistry class >> formFromFormSet: aFormSet atScale: scale [
	"Select the crispest Form from aFormSet for scale (e.g. 1, 1.25, 1.5, 2, 2.5):
	 1. exact rounded extent match (fixes odd 13x13 * 1.5 -> 20x20 icons);
	 2. smallest hi-res level >= targetExtent downsampled cleanly;
	 3. largest available level upscaled (never upscaling 1x when 2x exists)."

	| targetExtent forms best candidates cacheKey scaled |
	aFormSet ifNil: [ ^ nil ].
	forms := aFormSet forms.
	"Unwrap 1-element FormSet wrappers created by ImageMorph>>#form:, AlphaImageMorph>>#image:, and MenuItemMorph>>#icon: so registered MaterialSymbols / ThemeIcons FormSets resolve to native 24x24 / 32x32 bitmaps without WarpBlt upscaling"
	forms size = 1 ifTrue: [
		(self formSetForForm: forms first) ifNotNil: [ :registered |
			(registered ~~ aFormSet and: [
				 registered forms isNotEmpty and: [ registered forms first ~~ forms first ] ])
				ifTrue: [
					scale = 1 ifTrue: [ ^ forms first ].
					^ self formFromFormSet: registered atScale: scale ] ] ].
	scale = 1 ifTrue: [ ^ aFormSet asForm ].
	targetExtent := (aFormSet extent * scale) rounded.
	forms isEmpty ifTrue: [ ^ aFormSet asForm ].
	forms
		detect: [ :f | f extent = targetExtent ]
		ifFound: [ :exact | ^ exact asFormOfDepth: aFormSet depth ].
	candidates := forms select: [ :f |
		              f width >= targetExtent x and: [ f height >= targetExtent y ] ].
	best := candidates isNotEmpty
		        ifTrue: [
			        candidates detectMin: [ :f | f width * f height ] ]
		        ifFalse: [
			        forms detectMax: [ :f | f width * f height ] ].
	cacheKey := { best identityHash. targetExtent. aFormSet depth }.
	(self scaledCache at: cacheKey ifAbsent: [ nil ]) ifNotNil: [ :entry |
		entry first == best ifTrue: [ ^ entry second ] ].
	scaled := (best asFormOfDepth: aFormSet depth) scaledToExactSize: targetExtent.
	self scaledCache size >= 256 ifTrue: [ self scaledCache removeAll ].
	self scaledCache at: cacheKey put: { best. scaled }.
	^ scaled
]

{ #category : 'resolving' }
ModernIconScaleRegistry class >> formSetForForm: aForm [

	aForm ifNil: [ ^ nil ].
	(self customRegistry at: aForm ifAbsent: [ nil ]) ifNotNil: [ :fs | ^ fs ].
	self ensureSynced.
	^ self registry at: aForm ifAbsent: [ nil ]
]

{ #category : 'resolving' }
ModernIconScaleRegistry class >> fullFormSetForForm: aForm [
	"Answer a multi-scale FormSet containing aForm (1x) plus all registered hi-res levels (1.5x, 2x), or nil when aForm is unregistered"

	| registered allForms |
	aForm ifNil: [ ^ nil ].
	registered := self formSetForForm: aForm.
	registered ifNil: [ ^ nil ].
	allForms := OrderedCollection with: aForm.
	registered forms do: [ :f |
		(allForms anySatisfy: [ :existing | existing == f ]) ifFalse: [
			allForms add: f ] ].
	^ FormSet
		  extent: aForm extent
		  depth: (aForm depth max: registered depth)
		  forms: allForms asArray
]

{ #category : 'private' }
ModernIconScaleRegistry class >> rebuildForPack: aThemeIcons iconsPerScale: perScale formMapping: formMapping isDark: isDark [

	| map scale1Forms |
	map := WeakIdentityKeyDictionary new.
	formMapping ifNotNil: [
		formMapping keysAndValuesDo: [ :form1x :form2x |
			(form1x isForm and: [ form2x isForm ]) ifTrue: [
				map
					at: form1x
					put: (FormSet
							 extent: form1x extent
							 depth: (form1x depth max: form2x depth)
							 forms: { form2x }) ] ] ].
	(perScale notNil and: [ perScale isNotEmpty ]) ifTrue: [
		scale1Forms := perScale
			               at: 1.0
			               ifAbsent: [ perScale at: 1 ifAbsent: [ nil ] ].
		scale1Forms ifNotNil: [
			scale1Forms keysAndValuesDo: [ :iconKey :form1x |
				form1x isForm ifTrue: [
					| forms |
					forms := OrderedCollection new.
					perScale keys sorted do: [ :s |
						((perScale at: s) at: iconKey ifAbsent: [ nil ]) ifNotNil: [ :f |
							(f isForm and: [ f ~~ form1x ]) ifTrue: [ forms add: f ] ] ].
					forms isNotEmpty ifTrue: [
						map
							at: form1x
							put: (FormSet
									 extent: form1x extent
									 depth: 32
									 forms: forms asArray) ] ] ] ] ].
	(Smalltalk globals at: #TabMorph ifAbsent: [ nil ]) ifNotNil: [ :tabMorphClass |
		(tabMorphClass respondsTo: #closeIcon) ifTrue: [
			| close1x |
			close1x := [ tabMorphClass closeIcon ]
				           on: Error
				           do: [ :e | nil ].
			(close1x notNil and: [
				 close1x isForm and: [ (map includesKey: close1x) not ] ]) ifTrue: [
				map
					at: close1x
					put: (ModernCairoStamps
							 tabCloseFormSetBaseSize: close1x width
							 isDark: isDark) ] ] ].
	registry := map.
	syncedIconPack := aThemeIcons.
	syncedIconsPerScale := perScale.
	syncedScale1Size := scale1Forms ifNil: [ 0 ] ifNotNil: [ :d | d size ].
	syncedFormMappingSize := formMapping ifNil: [ 0 ] ifNotNil: [ :m | m size ].
	syncedIsDark := isDark
]

{ #category : 'registering' }
ModernIconScaleRegistry class >> registerForm: aForm formSet: aFormSet [
	"Exclude aForm itself from the stored FormSet value when hi-res levels exist so WeakIdentityKeyDictionary can collect dead 1x Form keys"

	| otherForms stored |
	(aForm isNil or: [ aFormSet isNil ]) ifTrue: [ ^ self ].
	otherForms := aFormSet forms reject: [ :f | f == aForm ].
	stored := otherForms isNotEmpty
		          ifTrue: [
			          FormSet
				          extent: aFormSet extent
				          depth: aFormSet depth
				          forms: otherForms ]
		          ifFalse: [ aFormSet ].
	self customRegistry at: aForm put: stored
]

{ #category : 'private' }
ModernIconScaleRegistry class >> registry [

	^ registry ifNil: [ registry := WeakIdentityKeyDictionary new ]
]

{ #category : 'syncing' }
ModernIconScaleRegistry class >> reset [

	registry := nil.
	scaledCache := nil.
	syncedIconPack := nil.
	syncedIconsPerScale := nil.
	syncedScale1Size := nil.
	syncedFormMappingSize := nil.
	syncedIsDark := nil
]

{ #category : 'syncing' }
ModernIconScaleRegistry class >> resetAll [

	self reset.
	customRegistry := nil
]

{ #category : 'private' }
ModernIconScaleRegistry class >> scaledCache [

	^ scaledCache ifNil: [ scaledCache := Dictionary new ]
]

{ #category : 'resolving' }
ModernIconScaleRegistry class >> scaledFormOrNilForRegistered: aForm atScale: scale [
	"Answer a crisp FormSet-backed Form if and only if aForm is registered in customRegistry, ThemeIcons, or FormMapping; answer nil for arbitrary unregistered Forms so ScalingCanvas keeps its native fast path"

	scale = 1 ifTrue: [ ^ aForm ].
	^ (self formSetForForm: aForm) ifNotNil: [ :formSet |
		  self formFromFormSet: formSet atScale: scale ]
]

{ #category : 'resolving' }
ModernIconScaleRegistry class >> scaledFormFor: aForm atScale: scale [

	^ self
		  scaledFormFor: aForm
		  atScale: scale
		  targetExtent: (aForm extent * scale) rounded
]

{ #category : 'resolving' }
ModernIconScaleRegistry class >> scaledFormFor: aForm atScale: scale targetExtent: targetExtent [

	scale = 1 ifTrue: [ ^ aForm ].
	(self formSetForForm: aForm) ifNotNil: [ :formSet |
		^ self formFromFormSet: formSet atScale: scale ].
	^ aForm scaledToSize: targetExtent
]

{ #category : 'registering' }
ModernIconScaleRegistry class >> unregisterForm: aForm [

	self customRegistry removeKey: aForm ifAbsent: [  ]
]
