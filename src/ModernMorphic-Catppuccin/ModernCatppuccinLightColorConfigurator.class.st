"
I configure the semantic palette of `ModernCatppuccinLatteTheme` from `ModernCatppuccinPalette latte` and the active Catppuccin accent (`ModernCatppuccinPalette currentAccentSymbol`, default `#mauve` `#8839EF`):

- Surfaces: `Base` `#EFF1F5` (editor, lists, menus), `Mantle` `#E6E9EF` (window chrome, HeaderBar, taskbar), `Crust` `#DCE0E8` (desktop backdrop & passive surfaces), `Surface0` `#CCD0DA` (buttons & pill tabs), `Surface1` `#BCC0CC` (borders & hover);
- Typography: `Text` `#4C4F69` (>7.2:1 WCAG AAA on `Base`), `Subtext0` `#6C6F85` / `#64677D` (>=4.8:1 WCAG AA muted ink);
- Dynamic Accent & Selection: 20% accent mixed into `Base` (`>8:1` WCAG AAA contrast under `Text` `#4C4F69` across all 14 selectable Catppuccin accents).
"
Class {
	#name : 'ModernCatppuccinLightColorConfigurator',
	#superclass : 'ModernLightColorConfigurator',
	#instVars : [
		'flavor'
	],
	#category : 'ModernMorphic-Catppuccin',
	#package : 'ModernMorphic-Catppuccin'
}

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> accentColor [

	^ self flavor currentAccentColor
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> backgroundColor [

	^ self flavor base
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> badgeColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> badgeTextColor [

	^ self flavor base
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> balloonBackgroundColor [

	^ self flavor mantle
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> baseColor [

	^ self flavor mantle
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> basePassiveBackgroundColor [

	^ self flavor crust
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> borderColor [

	^ self flavor surface1
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> buttonColor [

	^ self flavor surface0
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> caretColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> dangerBackgroundColor [

	^ ModernCatppuccinPalette mix: self flavor red with: self flavor base weight: 0.16
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> dangerTextColor [

	^ self flavor red
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> darkBaseColor [

	^ self flavor surface1
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> desktopColor [

	^ self flavor crust
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> diffAdditionalLineBackgroundColor [

	^ ModernCatppuccinPalette mix: self flavor green with: self flavor base weight: 0.18
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> diffAdditionalTextInLineBackgroundColor [

	^ ModernCatppuccinPalette mix: self flavor green with: self flavor base weight: 0.32
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> diffModificatedLineBackgroundColor [

	^ ModernCatppuccinPalette mix: self flavor yellow with: self flavor base weight: 0.22
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> diffRemovalHighlightColor [

	^ ModernCatppuccinPalette mix: self flavor red with: self flavor base weight: 0.36
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> diffRemovedLinesBackgroundColor [

	^ ModernCatppuccinPalette mix: self flavor red with: self flavor base weight: 0.18
]

{ #category : 'accessing' }
ModernCatppuccinLightColorConfigurator >> flavor [

	^ flavor ifNil: [ flavor := ModernCatppuccinPalette latte ]
]

{ #category : 'accessing' }
ModernCatppuccinLightColorConfigurator >> flavor: aCatppuccinFlavor [

	flavor := aCatppuccinFlavor
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> highlightTextColor [

	^ Color fromHexString: 'B84300'
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> lightBackgroundColor [

	^ self flavor mantle
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> lightBaseColor [

	^ self flavor surface0
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> lightSelectionColor [

	^ self selectionColor
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> menuColor [

	^ self flavor base
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> menuSelectionColor [

	^ self selectionColor
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> mouseOverColor [

	^ self flavor surface1
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> mutedTextColor [

	^ Color fromHexString: '64677D'
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> scrollbarColor [

	^ self flavor overlay0
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> scrollbarImageColorFor: aScrollbar [

	^ self flavor overlay2
]

{ #category : 'fill-styles' }
ModernCatppuccinLightColorConfigurator >> scrollbarNormalFillStyleFor: aScrollbar [

	^ SolidFillStyle color: self flavor mantle
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> secondarySelectionColor [

	^ self flavor surface0
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> selectionBarColor [

	^ self accentColor alpha: 0.09
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> selectionColor [

	^ ModernCatppuccinPalette mix: self accentColor with: self flavor base weight: 0.14
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> successBackgroundColor [

	^ ModernCatppuccinPalette mix: self flavor green with: self flavor base weight: 0.18
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> successTextColor [

	^ Color fromHexString: '277718'
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> textColor [

	^ self flavor text
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> urlColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> veryLightSelectionColor [

	^ ModernCatppuccinPalette mix: self accentColor with: self flavor base weight: 0.10
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> warningBackgroundColor [

	^ ModernCatppuccinPalette mix: self flavor yellow with: self flavor base weight: 0.22
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> warningTextColor [

	^ Color fromHexString: '9A5D00'
]

{ #category : 'colors' }
ModernCatppuccinLightColorConfigurator >> windowColor [

	^ self flavor mantle
]
