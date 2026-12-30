"
I configure the dark semantic palettes of `ModernCatppuccinFrappeTheme` (`#frappe`), `ModernCatppuccinMacchiatoTheme` (`#macchiato`), and `ModernCatppuccinMochaTheme` (`#mocha`) from their official `ModernCatppuccinPalette` flavor and the active Catppuccin accent (`ModernCatppuccinPalette currentAccentSymbol`, default `#mauve`):

- Surfaces: `Base` (editor, lists, cards), `Mantle` (window chrome, HeaderBar, menus, taskbar), `Crust` (World desktop backdrop), `Surface0` (buttons, pill tabs, unfocused selection), `Surface1` (borders & hover), `Surface2` (scrollbars);
- Typography: `Text` (primary, >9.5:1 to >13.5:1 WCAG AAA), `Subtext0` (muted ink, >=5.5:1 to >7.5:1 WCAG AA/AAA);
- Dynamic Accent & Selection: 24% accent mixed into `Surface0` (`>=6.5:1` WCAG AA contrast under `Text` across all 14 selectable Catppuccin accents), with `Crust` text on pastel `badgeColor` pills.
"
Class {
	#name : 'ModernCatppuccinDarkColorConfigurator',
	#superclass : 'ModernDarkColorConfigurator',
	#instVars : [
		'flavor'
	],
	#category : 'ModernMorphic-Catppuccin',
	#package : 'ModernMorphic-Catppuccin'
}

{ #category : 'instance creation' }
ModernCatppuccinDarkColorConfigurator class >> flavor: aCatppuccinFlavor [

	^ self new
		  flavor: aCatppuccinFlavor;
		  yourself
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> accentColor [

	^ self flavor currentAccentColor
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> backgroundColor [

	^ self flavor base
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> badgeColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> badgeTextColor [

	^ self flavor crust
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> balloonBackgroundColor [

	^ self flavor surface0
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> baseColor [

	^ self flavor mantle
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> basePassiveBackgroundColor [

	^ self flavor mantle
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> borderColor [

	^ self flavor surface1
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> buttonColor [

	^ self flavor surface0
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> dangerBackgroundColor [

	^ ModernCatppuccinPalette mix: self flavor red with: self flavor base weight: 0.20
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> dangerTextColor [

	^ self flavor red
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> darkBaseColor [

	^ self flavor mantle
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> desktopColor [

	^ self flavor crust
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> diffAdditionalLineBackgroundColor [

	^ self flavor green alpha: 0.18
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> diffAdditionalTextInLineBackgroundColor [

	^ self flavor green alpha: 0.32
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> diffModificatedLineBackgroundColor [

	^ self flavor yellow alpha: 0.18
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> diffRemovalHighlightColor [

	^ self flavor red alpha: 0.35
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> diffRemovedLinesBackgroundColor [

	^ self flavor red alpha: 0.18
]

{ #category : 'accessing' }
ModernCatppuccinDarkColorConfigurator >> flavor [

	^ flavor ifNil: [ flavor := ModernCatppuccinPalette mocha ]
]

{ #category : 'accessing' }
ModernCatppuccinDarkColorConfigurator >> flavor: aCatppuccinFlavor [

	flavor := aCatppuccinFlavor
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> highlightTextColor [

	^ self flavor peach
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> lightBackgroundColor [

	^ self flavor surface0
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> lightBaseColor [

	^ self flavor surface0
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> lightSelectionColor [

	^ self selectionColor
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> menuColor [

	^ self flavor mantle
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> menuSelectionColor [

	^ self selectionColor
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> mouseOverColor [

	^ self flavor surface1
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> mutedTextColor [

	^ self flavor subtext0
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> scrollbarColor [

	^ self flavor surface2
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> scrollbarImageColorFor: aScrollbar [

	^ self flavor overlay1
]

{ #category : 'fill-styles' }
ModernCatppuccinDarkColorConfigurator >> scrollbarNormalFillStyleFor: aScrollbar [

	^ SolidFillStyle color: self flavor mantle
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> secondarySelectionColor [

	^ self flavor surface0
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> selectedItemListTextColor [

	^ self flavor text
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> selectionBarColor [

	^ self accentColor alpha: 0.11
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> selectionColor [

	| weight |
	weight := self flavor flavorSymbol = #frappe
		          ifTrue: [ 0.13 ]
		          ifFalse: [ 0.20 ].
	^ ModernCatppuccinPalette mix: self accentColor with: self flavor base weight: weight
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> selectionTextColor [

	^ self flavor text
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> successBackgroundColor [

	^ ModernCatppuccinPalette mix: self flavor green with: self flavor base weight: 0.20
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> successTextColor [

	^ self flavor green
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> textColor [

	^ self flavor text
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> textColorForNonStandardBackground [

	^ self flavor crust
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> veryLightSelectionColor [

	^ self flavor surface0
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> warningBackgroundColor [

	^ ModernCatppuccinPalette mix: self flavor yellow with: self flavor base weight: 0.20
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> warningTextColor [

	^ self flavor yellow
]

{ #category : 'colors' }
ModernCatppuccinDarkColorConfigurator >> windowColor [

	^ self flavor mantle
]
