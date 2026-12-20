"
I am a transparent overlay focus ring morph for `ModernLightTheme` and `ModernDarkTheme`.

Unlike a raw `BorderedMorph` (whose `color` defaults to `Color blue` and whose `adoptPaneColor:` replaces `fillStyle` with an opaque pane `Color` during `SystemWindow>>#themeChanged`, painting over focused toolbar buttons), I keep `color` strictly `Color transparent`, ignore `adoptPaneColor:`, and refresh my accent ring color live on theme switches.
"
Class {
	#name : 'ModernFocusIndicatorMorph',
	#superclass : 'BorderedMorph',
	#instVars : [
		'rounded'
	],
	#category : 'ModernMorphic-Core',
	#package : 'ModernMorphic-Core'
}

{ #category : 'Updating' }
ModernFocusIndicatorMorph >> adoptPaneColor: paneColor [
	"Focus ring is a transparent overlay above its owner widget; never adopt an opaque pane fill"

	^ self
]

{ #category : 'initialization' }
ModernFocusIndicatorMorph >> defaultColor [

	^ Color transparent
]

{ #category : 'initialization' }
ModernFocusIndicatorMorph >> initialize [

	rounded := false.
	super initialize.
	color := Color transparent
]

{ #category : 'testing' }
ModernFocusIndicatorMorph >> isRounded [

	^ rounded == true
]

{ #category : 'updating' }
ModernFocusIndicatorMorph >> refreshForTarget: aMorph inTheme: aTheme [

	| target accent ringWidth ringRadius |
	target := aMorph ifNil: [ owner ifNil: [ self ] ].
	accent := (aTheme respondsTo: #focusRingColorFor:)
		          ifTrue: [ aTheme focusRingColorFor: target ]
		          ifFalse: [ aTheme baseSelectionColorFor: target ].
	ringWidth := (aTheme respondsTo: #focusRingWidth)
		             ifTrue: [ aTheme focusRingWidth ]
		             ifFalse: [ 1 ].
	ringRadius := (aTheme respondsTo: #controlCornerRadius)
		              ifTrue: [ aTheme controlCornerRadius ]
		              ifFalse: [ 4 ].
	color := Color transparent.
	self isRounded
		ifTrue: [
			self
				fillStyle: (ModernRoundedFillStyle
						 buttonFill: Color transparent
						 border: accent
						 width: ringWidth
						 radius: ringRadius);
				borderStyle: ModernThemeChrome noBorder ]
		ifFalse: [
			self
				fillStyle: (SolidFillStyle color: Color transparent);
				borderStyle: (SimpleBorderStyle new
						 width: ((ringWidth * aTheme displayScaleFactor) rounded max: 1);
						 baseColor: accent;
						 color: accent;
						 yourself) ]
]

{ #category : 'events-processing' }
ModernFocusIndicatorMorph >> rejectsEvent: anEvent [

	^ true
]

{ #category : 'accessing' }
ModernFocusIndicatorMorph >> rounded: aBoolean [

	rounded := aBoolean
]

{ #category : 'updating' }
ModernFocusIndicatorMorph >> themeChanged [

	self refreshForTarget: owner inTheme: self theme.
	super themeChanged
]
