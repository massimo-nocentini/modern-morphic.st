"
I replace `Pharo3TabPanelBorderStyle` on `TabGroupMorph` (`SpNotebookMorph`) content panels:

- Draws a single 1 px hairline top separator (`color`) with zero outer left/right/bottom box frame;
- Draws a crisp 2 px accent underline (`accentColor`) under the active `TabLabelMorph`.
"
Class {
	#name : 'ModernTabPanelBorderStyle',
	#superclass : 'TabPanelBorderStyle',
	#instVars : [
		'accentColor',
		'drawsAccentUnderline',
		'leavesSelectedTabOpen',
		'accentHeight',
		'accentInset'
	],
	#category : 'ModernMorphic-Core',
	#package : 'ModernMorphic-Core'
}

{ #category : 'accessing' }
ModernTabPanelBorderStyle >> accentColor [

	^ accentColor ifNil: [ UITheme current baseSelectionColor ]
]

{ #category : 'accessing' }
ModernTabPanelBorderStyle >> accentColor: aColor [

	accentColor := aColor
]

{ #category : 'accessing' }
ModernTabPanelBorderStyle >> accentHeight [

	^ accentHeight ifNil: [ 2 ]
]

{ #category : 'accessing' }
ModernTabPanelBorderStyle >> accentHeight: aNumber [

	accentHeight := aNumber
]

{ #category : 'accessing' }
ModernTabPanelBorderStyle >> accentInset [

	^ accentInset ifNil: [ 0 ]
]

{ #category : 'accessing' }
ModernTabPanelBorderStyle >> accentInset: aNumber [

	accentInset := aNumber
]

{ #category : 'accessing' }
ModernTabPanelBorderStyle >> drawsAccentUnderline [

	^ drawsAccentUnderline ifNil: [ true ]
]

{ #category : 'accessing' }
ModernTabPanelBorderStyle >> drawsAccentUnderline: aBoolean [

	drawsAccentUnderline := aBoolean
]

{ #category : 'accessing' }
ModernTabPanelBorderStyle >> leavesSelectedTabOpen [

	^ leavesSelectedTabOpen ifNil: [ false ]
]

{ #category : 'accessing' }
ModernTabPanelBorderStyle >> leavesSelectedTabOpen: aBoolean [

	leavesSelectedTabOpen := aBoolean
]

{ #category : 'drawing' }
ModernTabPanelBorderStyle >> frameRectangle: aRectangle on: aCanvas [
	"Draw the 1 px top separator (leaving an open span under selectedTab when leavesSelectedTabOpen is true for connected folder tabs) and optional active-tab accent strictly inside aRectangle so repaints never leak outside contentMorph bounds"

	| hairline barHeight barInset topLine lineColor tab left right |
	(aRectangle width <= 0 or: [ aRectangle height <= 0 ]) ifTrue: [ ^ self ].
	hairline := ((self width isPoint
		              ifTrue: [ self width y ]
		              ifFalse: [ self width ]) rounded max: 1) min: aRectangle height.
	lineColor := self color ifNil: [ UITheme current borderColor ].
	tab := self selectedTab.
	(self leavesSelectedTabOpen and: [ tab notNil ])
		ifTrue: [
			| openLeft openRight |
			openLeft := ((tab bounds left + hairline) max: aRectangle left) min: aRectangle right.
			openRight := ((tab bounds right - hairline) min: aRectangle right) max: openLeft.
			openLeft > aRectangle left ifTrue: [
				aCanvas
					fillRectangle: (aRectangle topLeft extent: (openLeft - aRectangle left) @ hairline)
					color: lineColor ].
			aRectangle right > openRight ifTrue: [
				aCanvas
					fillRectangle: (openRight @ aRectangle top extent: (aRectangle right - openRight) @ hairline)
					color: lineColor ].
			openRight > openLeft ifTrue: [
				aCanvas
					fillRectangle: (openLeft @ aRectangle top extent: (openRight - openLeft) @ hairline)
					color: UITheme current windowColor ] ]
		ifFalse: [
			topLine := aRectangle topLeft extent: aRectangle width @ hairline.
			aCanvas fillRectangle: topLine color: lineColor ].
	self drawsAccentUnderline ifFalse: [ ^ self ].
	tab ifNil: [ ^ self ].
	barHeight := ((self accentHeight * UITheme current displayScaleFactor) rounded max: 2)
		             min: aRectangle height.
	barInset := (self accentInset * UITheme current displayScaleFactor) rounded max: 0.
	left := (tab bounds left + barInset) max: aRectangle left.
	right := (tab bounds right - barInset) min: aRectangle right.
	right <= left ifTrue: [
		left := tab bounds left max: aRectangle left.
		right := tab bounds right min: aRectangle right ].
	right > left ifFalse: [ ^ self ].
	aCanvas
		fillRectangle: (left @ aRectangle top corner: right @ (aRectangle top + barHeight))
		color: self accentColor
]
