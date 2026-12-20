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
		'drawsAccentUnderline'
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
ModernTabPanelBorderStyle >> drawsAccentUnderline [

	^ drawsAccentUnderline ifNil: [ true ]
]

{ #category : 'accessing' }
ModernTabPanelBorderStyle >> drawsAccentUnderline: aBoolean [

	drawsAccentUnderline := aBoolean
]

{ #category : 'drawing' }
ModernTabPanelBorderStyle >> frameRectangle: aRectangle on: aCanvas [
	"Draw the 1 px top separator and optional 2 px active-tab accent strictly inside aRectangle so repaints never leak outside contentMorph bounds"

	| hairline accentHeight topLine tab left right |
	(aRectangle width <= 0 or: [ aRectangle height <= 0 ]) ifTrue: [ ^ self ].
	hairline := ((self width isPoint
		              ifTrue: [ self width y ]
		              ifFalse: [ self width ]) rounded max: 1) min: aRectangle height.
	topLine := aRectangle topLeft extent: aRectangle width @ hairline.
	aCanvas fillRectangle: topLine color: (self color ifNil: [ UITheme current borderColor ]).
	self drawsAccentUnderline ifFalse: [ ^ self ].
	tab := self selectedTab.
	tab ifNil: [ ^ self ].
	accentHeight := ((2 * UITheme current displayScaleFactor) rounded max: 2) min: aRectangle height.
	left := tab bounds left max: aRectangle left.
	right := tab bounds right min: aRectangle right.
	right > left ifFalse: [ ^ self ].
	aCanvas
		fillRectangle: (left @ aRectangle top corner: right @ (aRectangle top + accentHeight))
		color: self accentColor
]
