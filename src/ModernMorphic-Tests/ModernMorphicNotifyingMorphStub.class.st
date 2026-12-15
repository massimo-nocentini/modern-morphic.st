"
I am a tiny test morph stub used by `ModernMorphicOverridesTest` to signal a resumable `Notification` (or genuine `Error`) from `#drawOn:` (during `updateBounds` -> `snapToEdgeIfAppropriate` -> `displayWorld`, before `updateTasks` runs) or from `#taskbarTask`.
"
Class {
	#name : 'ModernMorphicNotifyingMorphStub',
	#superclass : 'Morph',
	#instVars : [
		'drawAction',
		'taskAction'
	],
	#category : 'ModernMorphic-Tests',
	#package : 'ModernMorphic-Tests'
}

{ #category : 'accessing' }
ModernMorphicNotifyingMorphStub >> drawAction: aBlock [

	drawAction := aBlock
]

{ #category : 'drawing' }
ModernMorphicNotifyingMorphStub >> drawOn: aCanvas [

	drawAction ifNotNil: [ drawAction value ].
	super drawOn: aCanvas
]

{ #category : 'accessing' }
ModernMorphicNotifyingMorphStub >> taskAction: aBlock [

	taskAction := aBlock
]

{ #category : 'taskbar-required' }
ModernMorphicNotifyingMorphStub >> taskbarTask [

	taskAction ifNotNil: [ taskAction value ].
	^ nil
]
