"
I guard `ModernMorphicOverrides`'s runtime method patches against upstream drift in Morphic, Graphics-Canvas, OSWindow-Core, FastTable, and Tabs:

- For each guarded method I hold the SHA-256 of its normalized source (CRLF and LF converted to CR, trimmed), verified across Pharo 12 (`b1599`), Pharo 13, Pharo 14 (`b785`), and Pharo 15 (`b117` and `9cdc38e919`).
- When a patch is already installed, `#methodAt:` inspects the recorded original `CompiledMethod`.
- A group whose guarded methods do not match `acceptedHashes` (or whose target class layout changed) is skipped cleanly without raising an error.
"
Class {
	#name : 'ModernMorphicGuards',
	#superclass : 'Object',
	#classVars : [
		'AcceptedHashesCache',
		'HashCache',
		'SimulatedOverrides'
	],
	#category : 'ModernMorphic-Overrides',
	#package : 'ModernMorphic-Overrides'
}

{ #category : 'hashes' }
ModernMorphicGuards class >> acceptedHashes [
	"methodName -> Set of accepted SHA-256 hex digests of normalized source (returns a shallow copy so test callers mutating the dictionary never corrupt the cache)"

	SimulatedOverrides ifNotNil: [ ^ SimulatedOverrides ].
	^ self cachedAcceptedHashes copy
]

{ #category : 'hashes' }
ModernMorphicGuards class >> cachedAcceptedHashes [

	AcceptedHashesCache ifNil: [
		| dict pairs |
		dict := Dictionary new.
		pairs := self hashPairs.
		1 to: pairs size by: 2 do: [ :i |
			(dict at: (pairs at: i) ifAbsentPut: [ Set new ]) add: (pairs at: i + 1) ].
		AcceptedHashesCache := dict ].
	^ AcceptedHashesCache
]

{ #category : 'checking' }
ModernMorphicGuards class >> check: group [
	"Answer an Array of guard failure descriptions for group (empty when group is safe to install)"

	^ (self layoutMismatchesOf: group) , (self mismatchesOf: group)
]

{ #category : 'hashes' }
ModernMorphicGuards class >> currentHashes [
	"methodName -> current normalized-source SHA-256 in this image (for regenerating #hashPairs)"

	| dict |
	dict := Dictionary new.
	ModernMorphicOverrides groups do: [ :g |
		(self entriesOf: g) do: [ :key |
			dict
				at: (self nameOfKey: key)
				put: ((self methodAt: key) ifNotNil: [ :m | self hashOf: m ]) ] ].
	^ dict
]

{ #category : 'entries' }
ModernMorphicGuards class >> entriesOf: group [

	^ (ModernMorphicOverrides specsOf: group) collect: [ :spec |
		  ModernMorphicOverrides keyOf: spec ]
]

{ #category : 'hashes' }
ModernMorphicGuards class >> hashOf: aMethod [

	HashCache ifNil: [ HashCache := WeakIdentityKeyDictionary new ].
	^ HashCache at: aMethod ifAbsentPut: [
		  (SHA256 hashMessage: (self normalize: aMethod sourceCode) utf8Encoded) hex ]
]

{ #category : 'hashes' }
ModernMorphicGuards class >> hashPairs [
	"Verified on Pharo 12 (b1599), Pharo 13, Pharo 14 (b785), and Pharo 15 (b117 & 9cdc38e919)"

	^ #(
	'Canvas>>formSet:at:sourceRect:rule:' 'aad8d7ea01571209b47ce15d19388b6d2e01018e66221f18216dc4370130cf61'
	'ScalingCanvas>>scaledFormForFormSet:' '05fff28fee67aacf793c467719b5255220b7af774ae90bff3b6d11731b7e3a9e'
	'ScalingCanvas>>drawFormSet:at:' '640cf7126bef4136da85facfd7c733251a0311cc2c26f3ff789c01b7c7fa420a'
	'ScalingCanvas>>translucentFormSet:at:' '3156363b56a51bd7d32850817e8852c793665bb231f50013a84432af96355393'
	'ScalingCanvas>>stencilFormSet:at:color:' '281250867ded8694f4ac2a12314b5c76e138f9b38135170d3c6e37c5e1116cf2'
	'ScalingCanvas>>formSet:at:sourceRect:rule:' 'b85d4b76fe80e5f5692d00f738fb2bf1f0912e7bac3618ce647a7a1d2360661a'
	'ScalingCanvas>>image:at:sourceRect:rule:' '3b12db7692880224ea9861a77f83eed155bdf2174b435daa75d2fed63b88f6b8'
	'AlphaImageMorph>>image:size:' 'ae1e3f6e3b4ddfda7aed5626d3e306e8b480ce7374b4e88d72500da12bc9cb08'
	'ImageMorph>>form:' 'cb6dd4ca55b11ba62dacffac208aa9df85b6c392a24ba3e913555ef318216e01'
	'OSWorldRenderer>>updateDamage:' 'e7658a86ddcc6f10c86ea3ee4d0a44e1e3213b1e54dfbc2a84d3a237db9f7350'
	'FormCanvas>>roundCornersOf:in:during:' '196e899d8e850562612ab4125a1ab4e961b491ddf145bff294ffa6303a64b8f4'
	'PluggableCanvas>>roundCornersOf:in:during:' '196e899d8e850562612ab4125a1ab4e961b491ddf145bff294ffa6303a64b8f4'
	'FTTableMorph class>>defaultRowHeight' '881c9c5da858e1f04e88e407dde2dbce6ceb664f7ca197a585c449a62d537dbf'
	'TabMorph>>drawOn:' '0e020e403d66df4009257210c8505be3c6a9ab1c0c1404e6aac9fd8c1277191a'
	'RubScrollBar>>normalThumbFillStyle' 'd33f12abe983ebf3b941c2dc33a9587dae691e33b7ee323d55972d3d93b6952f'
	'RubScrollBar>>pressedThumbFillStyle' '86e6bdf79749ad3d40e07d6356e030016fea3d8c9526f84793e8269abeda97b8'
	'TaskbarMorph>>ownerChanged' '41557e31d2925a9d8c584da967416901de66b3b687e627520ba02ac7c4e6fb77' )
]

{ #category : 'class initialization' }
ModernMorphicGuards class >> initialize [

	self resetCaches
]

{ #category : 'checking' }
ModernMorphicGuards class >> layoutMismatchesOf: group [
	"Check instance variables directly accessed by patches of group (ScalingCanvas accesses formCanvas and scale)"

	| problems |
	problems := OrderedCollection new.
	group = #hidpiIcons ifTrue: [
		(Smalltalk globals at: #ScalingCanvas ifAbsent: [ nil ])
			ifNil: [ problems add: 'layout: ScalingCanvas is missing' ]
			ifNotNil: [ :cls |
				(#( #formCanvas #scale ) allSatisfy: [ :iv | cls allInstVarNames includes: iv ])
					ifFalse: [
						problems add: 'layout: ScalingCanvas lacks formCanvas/scale instVars' ] ] ].
	^ problems asArray
]

{ #category : 'checking' }
ModernMorphicGuards class >> methodAt: key [
	"Answer the locally defined original CompiledMethod for key ({ className. isMeta. selector }), or nil when missing"

	| cls m |
	cls := Smalltalk globals at: (key at: 1) ifAbsent: [ ^ nil ].
	cls isBehavior ifFalse: [ ^ nil ].
	(key at: 2) ifTrue: [ cls := cls class ].
	m := cls compiledMethodAt: (key at: 3) ifAbsent: [ ^ nil ].
	(ModernMorphicOverrides isPatch: m) ifTrue: [
		^ ModernMorphicOverrides originalAt: key ].
	^ m
]

{ #category : 'checking' }
ModernMorphicGuards class >> mismatchOf: key [

	| m dict accepted |
	m := self methodAt: key.
	m ifNil: [ ^ 'guard: ' , (self nameOfKey: key) , ' is missing' ].
	dict := SimulatedOverrides ifNil: [ self cachedAcceptedHashes ].
	accepted := dict at: (self nameOfKey: key) ifAbsent: [ #(  ) ].
	(accepted includes: (self hashOf: m)) ifFalse: [
		^ 'guard: ' , (self nameOfKey: key) , ' has unverified source hash ' , (self hashOf: m) ].
	^ nil
]

{ #category : 'checking' }
ModernMorphicGuards class >> mismatchesOf: group [

	^ ((self entriesOf: group)
		   collect: [ :key | self mismatchOf: key ]
		   thenSelect: [ :each | each notNil ]) asArray
]

{ #category : 'entries' }
ModernMorphicGuards class >> nameOfKey: key [

	^ (key at: 1) asString
	  , ((key at: 2)
			   ifTrue: [ ' class>>' ]
			   ifFalse: [ '>>' ])
	  , (key at: 3) asString
]

{ #category : 'hashes' }
ModernMorphicGuards class >> normalize: aString [

	^ ((aString copyReplaceAll: String crlf with: String cr)
		   copyReplaceAll: String lf
		   with: String cr) trimBoth
]

{ #category : 'hashes' }
ModernMorphicGuards class >> resetCaches [

	AcceptedHashesCache := nil.
	HashCache := nil
]

{ #category : 'testing - support' }
ModernMorphicGuards class >> withAcceptedHashes: aDictionary during: aBlock [
	"Temporarily override acceptedHashes during aBlock (for SUnit verification of guard mismatch handling)"

	| previous |
	previous := SimulatedOverrides.
	SimulatedOverrides := aDictionary.
	^ [ aBlock value ] ensure: [ SimulatedOverrides := previous ]
]
