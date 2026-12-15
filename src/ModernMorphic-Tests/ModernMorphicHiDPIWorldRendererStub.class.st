"
I am a headless `NullWorldRenderer` test double that renders `displayWorld` onto a HiDPI `ScalingCanvas` (`2x` by default) and counts `drawDuring:` invocations, reproducing real GUI Retina / fractional-DPI `TaskbarMorph>>#ownerChanged` -> `#snapToEdgeIfAppropriate` -> `WorldMorph>>#displayWorld` draw cycles inside headless SUnit runs.
"
Class {
	#name : 'ModernMorphicHiDPIWorldRendererStub',
	#superclass : 'NullWorldRenderer',
	#instVars : [
		'scale',
		'screenSize',
		'drawCount'
	],
	#category : 'ModernMorphic-Tests',
	#package : 'ModernMorphic-Tests'
}

{ #category : 'accessing' }
ModernMorphicHiDPIWorldRendererStub >> actualScreenSize [

	^ screenSize ifNil: [ 800 @ 600 ]
]

{ #category : 'accessing' }
ModernMorphicHiDPIWorldRendererStub >> drawCount [

	^ drawCount ifNil: [ 0 ]
]

{ #category : 'operations' }
ModernMorphicHiDPIWorldRendererStub >> drawDuring: aBlock [

	| fc sc |
	drawCount := self drawCount + 1.
	fc := (Form extent: (self actualScreenSize * self scale) rounded depth: 32) getCanvas.
	sc := ScalingCanvas formCanvas: fc scale: self scale.
	aBlock value: sc
]

{ #category : 'accessing' }
ModernMorphicHiDPIWorldRendererStub >> resetDrawCount [

	drawCount := 0
]

{ #category : 'accessing' }
ModernMorphicHiDPIWorldRendererStub >> scale [

	^ scale ifNil: [ 2 ]
]

{ #category : 'accessing' }
ModernMorphicHiDPIWorldRendererStub >> scale: aNumber [

	scale := aNumber
]

{ #category : 'accessing' }
ModernMorphicHiDPIWorldRendererStub >> screenSize: aPoint [

	screenSize := aPoint
]
