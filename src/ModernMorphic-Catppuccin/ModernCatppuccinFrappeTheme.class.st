"
I am the Catppuccin Frappe (Dark) `UITheme` of `ModernMorphic` (package `ModernMorphic-Catppuccin`), paired with `ModernCatppuccinPalette frappe` (`#303446` Base, `#292C3C` Mantle, `#232634` Crust, `#C6D0F5` Text), all 14 dynamic Catppuccin accents (default `#mauve` `#CA9EE6`), and `#modernCatppuccinFrappeStyleTable` Shout highlighting.
"
Class {
	#name : 'ModernCatppuccinFrappeTheme',
	#superclass : 'ModernCatppuccinMochaTheme',
	#category : 'ModernMorphic-Catppuccin',
	#package : 'ModernMorphic-Catppuccin'
}

{ #category : 'accessing' }
ModernCatppuccinFrappeTheme class >> beCurrent [

	ModernMorphic isActivatingTheme ifTrue: [ ^ super beCurrent ].
	^ ModernMorphic installCatppuccinFrappe
]

{ #category : 'accessing' }
ModernCatppuccinFrappeTheme class >> flavorSymbol [

	^ #frappe
]

{ #category : 'accessing' }
ModernCatppuccinFrappeTheme class >> modeSymbol [

	^ #catppuccinFrappe
]

{ #category : 'accessing' }
ModernCatppuccinFrappeTheme class >> themeName [

	^ 'Modern Catppuccin Frappe (Dark)'
]

{ #category : 'accessing' }
ModernCatppuccinFrappeTheme >> shStyleTableName [

	^ #modernCatppuccinFrappeStyleTable
]
