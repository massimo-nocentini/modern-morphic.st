"
I am a collapsed `0 @ 0` scrollbar up/down button for `ModernLightTheme` and `ModernDarkTheme`.

`ScrollBarMorph>>#initializeUpButton` and `#initializeDownButton` unconditionally set `borderWidth: 1; borderColor: Color lightGray` and add an `ImageMorph` arrow child to whatever morph the theme returns. By collapsing my bounds to `0 @ 0` at the ends of the scrollbar and drawing nothing in `#fullDrawOn:`, `ScrollBarMorph>>#totalSliderArea` spans the full track length and zero legacy arrow boxes or gray 1 px corners are painted.
"
Class {
	#name : 'ModernScrollBarHiddenButtonMorph',
	#superclass : 'BorderedMorph',
	#category : 'ModernMorphic-Core',
	#package : 'ModernMorphic-Core'
}

{ #category : 'submorphs - add/remove' }
ModernScrollBarHiddenButtonMorph >> addMorph: aMorph [
	"Drop the arrow ImageMorph added by ScrollBarMorph so it cannot expand fullBounds or intercept clicks"

	^ self
]

{ #category : 'submorphs - add/remove' }
ModernScrollBarHiddenButtonMorph >> addMorphBack: aMorph [

	^ self
]

{ #category : 'submorphs - add/remove' }
ModernScrollBarHiddenButtonMorph >> addMorphFront: aMorph [

	^ self
]

{ #category : 'geometry testing' }
ModernScrollBarHiddenButtonMorph >> containsPoint: aPoint [

	^ false
]

{ #category : 'drawing' }
ModernScrollBarHiddenButtonMorph >> drawOn: aCanvas [
	"Intentionally draw nothing"
]

{ #category : 'layout' }
ModernScrollBarHiddenButtonMorph >> fullBounds [

	^ bounds
]

{ #category : 'drawing' }
ModernScrollBarHiddenButtonMorph >> fullDrawOn: aCanvas [
	"Intentionally draw nothing (suppresses child arrow ImageMorph and hardcoded lightGray border)"
]

{ #category : 'private' }
ModernScrollBarHiddenButtonMorph >> privateAddMorph: aMorph atIndex: index [

	^ self
]

{ #category : 'events-processing' }
ModernScrollBarHiddenButtonMorph >> rejectsEvent: anEvent [

	^ true
]
