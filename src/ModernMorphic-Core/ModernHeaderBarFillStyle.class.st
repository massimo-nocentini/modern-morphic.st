"
I am a `FillStyle` for `SystemWindow` titlebars (`labelArea`) in GTK4 / Libadwaita themes:

- Paints the warm HeaderBar surface (`fillColor`);
- Draws a crisp physical-pixel 1 px horizontal bottom hairline (`bottomSeparatorColor`) separating the HeaderBar cleanly from the content panes below.
"
Class {
	#name : 'ModernHeaderBarFillStyle',
	#superclass : 'FillStyle',
	#instVars : [
		'fillColor',
		'bottomSeparatorColor',
		'separatorWidth'
	],
	#category : 'ModernMorphic-Core',
	#package : 'ModernMorphic-Core'
}

{ #category : 'instance creation' }
ModernHeaderBarFillStyle class >> color: aFillColor bottomSeparator: aSeparatorColor [

	^ self new
		  fillColor: aFillColor;
		  bottomSeparatorColor: aSeparatorColor;
		  separatorWidth: 1;
		  yourself
]

{ #category : 'converting' }
ModernHeaderBarFillStyle >> asColor [

	^ fillColor ifNil: [ Color transparent ]
]

{ #category : 'accessing' }
ModernHeaderBarFillStyle >> bottomSeparatorColor [

	^ bottomSeparatorColor
]

{ #category : 'accessing' }
ModernHeaderBarFillStyle >> bottomSeparatorColor: aColor [

	bottomSeparatorColor := aColor
]

{ #category : 'accessing' }
ModernHeaderBarFillStyle >> color [

	^ self asColor
]

{ #category : 'accessing' }
ModernHeaderBarFillStyle >> fillColor [

	^ fillColor
]

{ #category : 'accessing' }
ModernHeaderBarFillStyle >> fillColor: aColor [

	fillColor := aColor
]

{ #category : 'drawing' }
ModernHeaderBarFillStyle >> fillRectangle: aRectangle on: aCanvas [

	| sepH |
	(aRectangle width <= 0 or: [ aRectangle height <= 0 ]) ifTrue: [ ^ self ].
	(fillColor notNil and: [ fillColor isTransparent not ]) ifTrue: [
		aCanvas fillRectangle: aRectangle color: fillColor ].
	(bottomSeparatorColor notNil and: [ bottomSeparatorColor isTransparent not ]) ifTrue: [
		sepH := ((self separatorWidth * UITheme current displayScaleFactor) rounded max: 1)
			        min: aRectangle height.
		aCanvas
			fillRectangle: (aRectangle left @ (aRectangle bottom - sepH) corner: aRectangle corner)
			color: bottomSeparatorColor ]
]

{ #category : 'testing' }
ModernHeaderBarFillStyle >> isSolidFill [

	^ false
]

{ #category : 'testing' }
ModernHeaderBarFillStyle >> isTranslucent [

	^ false
]

{ #category : 'accessing' }
ModernHeaderBarFillStyle >> separatorWidth [

	^ separatorWidth ifNil: [ 1 ]
]

{ #category : 'accessing' }
ModernHeaderBarFillStyle >> separatorWidth: aNumber [

	separatorWidth := aNumber
]
