"
I am a `FillStyle` that paints an anti-aliased rounded rectangle (pill scrollbar thumb or rounded button card with optional 1 px hairline border) using `ModernCairoStamps` composited via BitBlt Rule 34 (`Form blendAlphaScaled`).

Because `Canvas>>#fillRectangle:fillStyle:` double-dispatches directly to `#fillRectangle:on:`, widgets using me render crisp physical-pixel anti-aliased rounded corners on both `FormCanvas` and HiDPI `ScalingCanvas` without requiring `CornerRounder` or triggering `ScalingCanvas`'s 1x `WarpBlt` fallback.
"
Class {
	#name : 'ModernRoundedFillStyle',
	#superclass : 'FillStyle',
	#instVars : [
		'fillColor',
		'borderColor',
		'borderWidth',
		'cornerRadius',
		'inset',
		'isPill'
	],
	#category : 'ModernMorphic-Core',
	#package : 'ModernMorphic-Core'
}

{ #category : 'instance creation' }
ModernRoundedFillStyle class >> buttonFill: aFillColor border: aBorderColor width: aBorderWidth radius: aRadius [

	^ self new
		  fillColor: aFillColor;
		  borderColor: aBorderColor;
		  borderWidth: aBorderWidth;
		  cornerRadius: aRadius;
		  inset: 0;
		  isPill: false;
		  yourself
]

{ #category : 'instance creation' }
ModernRoundedFillStyle class >> pillColor: aColor inset: anInset [

	^ self new
		  fillColor: aColor;
		  borderColor: Color transparent;
		  borderWidth: 0;
		  cornerRadius: 999;
		  inset: anInset;
		  isPill: true;
		  yourself
]

{ #category : 'converting' }
ModernRoundedFillStyle >> asColor [

	^ fillColor ifNil: [ Color transparent ]
]

{ #category : 'accessing' }
ModernRoundedFillStyle >> borderColor [

	^ borderColor
]

{ #category : 'accessing' }
ModernRoundedFillStyle >> borderColor: aColor [

	borderColor := aColor
]

{ #category : 'accessing' }
ModernRoundedFillStyle >> borderWidth [

	^ borderWidth ifNil: [ 0 ]
]

{ #category : 'accessing' }
ModernRoundedFillStyle >> borderWidth: aNumber [

	borderWidth := aNumber
]

{ #category : 'accessing' }
ModernRoundedFillStyle >> color [

	^ self asColor
]

{ #category : 'accessing' }
ModernRoundedFillStyle >> cornerRadius [

	^ cornerRadius ifNil: [ 4 ]
]

{ #category : 'accessing' }
ModernRoundedFillStyle >> cornerRadius: aNumber [

	cornerRadius := aNumber
]

{ #category : 'accessing' }
ModernRoundedFillStyle >> fillColor [

	^ fillColor
]

{ #category : 'accessing' }
ModernRoundedFillStyle >> fillColor: aColor [

	fillColor := aColor
]

{ #category : 'drawing' }
ModernRoundedFillStyle >> fillRectangle: aRectangle on: aCanvas [

	| targetRect radius |
	(fillColor isNil or: [
		 fillColor isTransparent and: [ self borderWidth <= 0 ] ]) ifTrue: [
		^ self ].
	targetRect := self inset > 0
		              ifTrue: [ aRectangle insetBy: self inset ]
		              ifFalse: [ aRectangle ].
	(targetRect width <= 0 or: [ targetRect height <= 0 ]) ifTrue: [ ^ self ].
	radius := self isPill
		          ifTrue: [ (targetRect width min: targetRect height) / 2.0 ]
		          ifFalse: [ self cornerRadius ].
	ModernCairoStamps
		drawRoundedBox: targetRect
		radius: radius
		fillColor: (fillColor ifNil: [ Color transparent ])
		borderColor: (borderColor ifNil: [ Color transparent ])
		borderWidth: self borderWidth
		on: aCanvas
]

{ #category : 'accessing' }
ModernRoundedFillStyle >> inset [

	^ inset ifNil: [ 0 ]
]

{ #category : 'accessing' }
ModernRoundedFillStyle >> inset: aNumber [

	inset := aNumber
]

{ #category : 'testing' }
ModernRoundedFillStyle >> isPill [

	^ isPill ifNil: [ false ]
]

{ #category : 'accessing' }
ModernRoundedFillStyle >> isPill: aBoolean [

	isPill := aBoolean
]

{ #category : 'testing' }
ModernRoundedFillStyle >> isSolidFill [

	^ false
]

{ #category : 'testing' }
ModernRoundedFillStyle >> isTranslucent [

	^ true
]
