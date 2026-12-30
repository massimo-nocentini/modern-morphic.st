"
I am the Catppuccin Macchiato (Dark) `UITheme` of `ModernMorphic` (package `ModernMorphic-Catppuccin`), paired with `ModernCatppuccinPalette macchiato` (`#24273A` Base, `#1E2030` Mantle, `#181926` Crust, `#CAD3F5` Text), all 14 dynamic Catppuccin accents (default `#mauve` `#C6A0F6`), and `#modernCatppuccinMacchiatoStyleTable` Shout highlighting.
"
Class {
	#name : 'ModernCatppuccinMacchiatoTheme',
	#superclass : 'ModernCatppuccinMochaTheme',
	#category : 'ModernMorphic-Catppuccin',
	#package : 'ModernMorphic-Catppuccin'
}

{ #category : 'accessing' }
ModernCatppuccinMacchiatoTheme class >> beCurrent [

	ModernMorphic isActivatingTheme ifTrue: [ ^ super beCurrent ].
	^ ModernMorphic installCatppuccinMacchiato
]

{ #category : 'accessing' }
ModernCatppuccinMacchiatoTheme class >> flavorSymbol [

	^ #macchiato
]

{ #category : 'accessing' }
ModernCatppuccinMacchiatoTheme class >> modeSymbol [

	^ #catppuccinMacchiato
]

{ #category : 'accessing' }
ModernCatppuccinMacchiatoTheme class >> themeName [

	^ 'Modern Catppuccin Macchiato (Dark)'
]

{ #category : 'accessing' }
ModernCatppuccinMacchiatoTheme >> shStyleTableName [

	^ #modernCatppuccinMacchiatoStyleTable
]
