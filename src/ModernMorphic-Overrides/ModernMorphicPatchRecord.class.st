"
I record one SHA-256 source-guarded method patch installed by `ModernMorphicOverrides`, holding the exact `original` `CompiledMethod` and its `originalProtocol` so `#uninstall` restores `original` by identity.
"
Class {
	#name : 'ModernMorphicPatchRecord',
	#superclass : 'Object',
	#instVars : [
		'targetClassName',
		'isMeta',
		'selector',
		'group',
		'original',
		'originalProtocol',
		'method',
		'source',
		'targetInstSize',
		'targetInstVarNames'
	],
	#category : 'ModernMorphic-Overrides',
	#package : 'ModernMorphic-Overrides'
}

{ #category : 'accessing' }
ModernMorphicPatchRecord >> group [

	^ group
]

{ #category : 'accessing' }
ModernMorphicPatchRecord >> group: aSymbol [

	group := aSymbol
]

{ #category : 'accessing' }
ModernMorphicPatchRecord >> isMeta [

	^ isMeta
]

{ #category : 'accessing' }
ModernMorphicPatchRecord >> isMeta: aBoolean [

	isMeta := aBoolean
]

{ #category : 'accessing' }
ModernMorphicPatchRecord >> key [

	^ { targetClassName. isMeta. selector }
]

{ #category : 'accessing' }
ModernMorphicPatchRecord >> method [

	^ method
]

{ #category : 'accessing' }
ModernMorphicPatchRecord >> method: aCompiledMethod [

	method := aCompiledMethod
]

{ #category : 'accessing' }
ModernMorphicPatchRecord >> methodName [

	^ ModernMorphicGuards nameOfKey: self key
]

{ #category : 'accessing' }
ModernMorphicPatchRecord >> original [

	^ original
]

{ #category : 'accessing' }
ModernMorphicPatchRecord >> original: aCompiledMethod [

	original := aCompiledMethod
]

{ #category : 'accessing' }
ModernMorphicPatchRecord >> originalProtocol [

	^ originalProtocol
]

{ #category : 'accessing' }
ModernMorphicPatchRecord >> originalProtocol: aSymbolOrString [

	originalProtocol := aSymbolOrString
]

{ #category : 'accessing' }
ModernMorphicPatchRecord >> selector [

	^ selector
]

{ #category : 'accessing' }
ModernMorphicPatchRecord >> selector: aSymbol [

	selector := aSymbol
]

{ #category : 'accessing' }
ModernMorphicPatchRecord >> source [

	^ source
]

{ #category : 'accessing' }
ModernMorphicPatchRecord >> source: aString [

	source := aString
]

{ #category : 'accessing' }
ModernMorphicPatchRecord >> matchesLayoutOf: aBehavior [

	targetInstSize ifNil: [ ^ true ].
	^ aBehavior instSize = targetInstSize and: [
		  aBehavior allInstVarNames = targetInstVarNames ]
]

{ #category : 'accessing' }
ModernMorphicPatchRecord >> recordLayoutOf: aBehavior [

	targetInstSize := aBehavior instSize.
	targetInstVarNames := aBehavior allInstVarNames copy
]

{ #category : 'accessing' }
ModernMorphicPatchRecord >> targetClass [

	| cls |
	cls := Smalltalk globals at: targetClassName ifAbsent: [ ^ nil ].
	cls isBehavior ifFalse: [ ^ nil ].
	^ isMeta
		  ifTrue: [ cls class ]
		  ifFalse: [ cls ]
]

{ #category : 'accessing' }
ModernMorphicPatchRecord >> targetClassName [

	^ targetClassName
]

{ #category : 'accessing' }
ModernMorphicPatchRecord >> targetClassName: aSymbol [

	targetClassName := aSymbol
]
