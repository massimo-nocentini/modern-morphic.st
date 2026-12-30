"
I hold the shared widget chrome and rendering helpers used across all four Catppuccin themes (`ModernCatppuccinLatteTheme`, `ModernCatppuccinFrappeTheme`, `ModernCatppuccinMacchiatoTheme`, and `ModernCatppuccinMochaTheme`) so both Light (`< ModernLightTheme`) and Dark (`< ModernDarkTheme`) subclasses share identical Catppuccin geometry with zero duplicated logic.
"
Class {
	#name : 'ModernCatppuccinChrome',
	#superclass : 'Object',
	#category : 'ModernMorphic-Catppuccin',
	#package : 'ModernMorphic-Catppuccin'
}

{ #category : 'buttons' }
ModernCatppuccinChrome class >> buttonMouseOverFillStyleFor: aButton in: aTheme [

	^ ModernRoundedFillStyle
		  buttonFill: aTheme mouseOverColor
		  border: Color transparent
		  width: 0
		  radius: 8
]

{ #category : 'buttons' }
ModernCatppuccinChrome class >> buttonNormalFillStyleFor: aButton in: aTheme [

	((aButton valueOfProperty: #noFill ifAbsent: [ false ]) or: [
		 aButton valueOfProperty: #noBorder ifAbsent: [ false ] ]) ifTrue: [
		^ SolidFillStyle color: Color transparent ].
	^ ModernRoundedFillStyle
		  buttonFill: aTheme buttonColor
		  border: Color transparent
		  width: 0
		  radius: 8
]

{ #category : 'buttons' }
ModernCatppuccinChrome class >> buttonSelectedFillStyleFor: aButton in: aTheme [

	^ ModernRoundedFillStyle
		  buttonFill: aTheme lightSelectionColor
		  border: aTheme baseSelectionColor
		  width: 1
		  radius: 8
]

{ #category : 'buttons' }
ModernCatppuccinChrome class >> checkboxSwitchFillStyleSelected: isSelected in: aTheme for: aCheckboxButton [

	| fs |
	fs := ModernCairoStamps
		      catppuccinSwitchControlFormSetSelected: isSelected
		      flavor: aTheme catppuccinFlavor.
	(aCheckboxButton notNil and: [ aCheckboxButton extent ~= fs extent ]) ifTrue: [
		aCheckboxButton extent: fs extent ].
	^ (ImageFillStyle formSet: fs) origin:
		  (aCheckboxButton ifNil: [ 0 @ 0 ] ifNotNil: [ :btn | btn topLeft ])
]

{ #category : 'scrollbars' }
ModernCatppuccinChrome class >> scrollbarMouseOverBarThumbFillStyleIn: aTheme [

	^ ModernRoundedFillStyle
		  pillColor: (aTheme catppuccinFlavor overlay1 alpha: 0.80)
		  inset: 1
]

{ #category : 'scrollbars' }
ModernCatppuccinChrome class >> scrollbarMouseOverThumbFillStyleIn: aTheme [

	^ ModernRoundedFillStyle pillColor: aTheme baseSelectionColor inset: 1
]

{ #category : 'scrollbars' }
ModernCatppuccinChrome class >> scrollbarNormalThumbFillStyleIn: aTheme [

	^ ModernRoundedFillStyle
		  pillColor: (aTheme catppuccinFlavor surface2 alpha: 0.78)
		  inset: 1
]

{ #category : 'tabs' }
ModernCatppuccinChrome class >> tabLabelSelectedFillStyleIn: aTheme [

	^ (ModernRoundedFillStyle
		   buttonFill: aTheme catppuccinFlavor surface0
		   border: Color transparent
		   width: 0
		   radius: 8)
		  inset: 2;
		  yourself
]

{ #category : 'tabs' }
ModernCatppuccinChrome class >> tabPanelBorderStyleFor: aTabGroup in: aTheme [

	^ (ModernThemeChrome tabPanelBorderStyleFor: aTabGroup in: aTheme)
		  drawsAccentUnderline: false;
		  yourself
]

{ #category : 'taskbar' }
ModernCatppuccinChrome class >> taskbarItemMouseOverFillStyleIn: aTheme [

	^ (ModernRoundedFillStyle
		   buttonFill: aTheme catppuccinFlavor surface0
		   border: Color transparent
		   width: 0
		   radius: 8)
		  inset: 2;
		  yourself
]

{ #category : 'taskbar' }
ModernCatppuccinChrome class >> taskbarItemSelectedFillStyleIn: aTheme [

	^ (ModernRoundedFillStyle
		   buttonFill: aTheme selectionColor
		   border: aTheme baseSelectionColor
		   width: 1
		   radius: 8)
		  inset: 2;
		  yourself
]

{ #category : 'windows' }
ModernCatppuccinChrome class >> windowActiveTitleFillStyleIn: aTheme [

	^ ModernHeaderBarFillStyle
		  color: aTheme catppuccinFlavor mantle
		  bottomSeparator: aTheme catppuccinFlavor surface0
]

{ #category : 'windows' }
ModernCatppuccinChrome class >> windowInactiveTitleFillStyleIn: aTheme [

	^ ModernHeaderBarFillStyle
		  color: aTheme catppuccinFlavor crust
		  bottomSeparator: aTheme catppuccinFlavor surface0
]
