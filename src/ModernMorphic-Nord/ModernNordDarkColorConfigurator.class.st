"
I configure the Polar Night / Frost / Aurora semantic palette of `ModernNordDarkTheme`:

- Polar Night surfaces: `nord0` `#2E3440` (editor, lists, cards), `nord1` `#3B4252` (window chrome, HeaderBar, menus, taskbar), `nord2` `#434C5E` (buttons, focused row & text selection), `nord3` `#4C566A` (hairline borders, hover), `#242933` (deep Polar Night desktop backdrop);
- Snow Storm typography: `nord6` `#ECEFF4` (primary text, >11:1 WCAG AAA), `#939FB8` (brightened `nord3` muted ink, >=4.8:1 WCAG AA on `nord0` and >=4.1:1 on `nord1`);
- Frost & Aurora accents: `nord8` `#88C0D0` (primary Frost ice-cyan accent, active tab underline, pill switches, radio dots, focus rings), `nord10` `#5E81AC` (menu highlight), `nord14` `#A3BE8C` (success/added diff), `nord13` `#EBCB8B` (warning/modified diff), `nord11` `#BF616A` (danger/removed diff), `nord12` `#D08770` (highlight).
"
Class {
	#name : 'ModernNordDarkColorConfigurator',
	#superclass : 'ModernDarkColorConfigurator',
	#category : 'ModernMorphic-Nord',
	#package : 'ModernMorphic-Nord'
}

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> accentColor [

	^ ModernNordPalette nord8
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> backgroundColor [

	^ ModernNordPalette nord0
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> badgeTextColor [

	^ ModernNordPalette nord0
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> balloonBackgroundColor [

	^ ModernNordPalette nord1
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> baseColor [

	^ ModernNordPalette nord1
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> basePassiveBackgroundColor [

	^ ModernNordPalette nord1
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> borderColor [

	^ ModernNordPalette nord3
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> buttonColor [

	^ ModernNordPalette nord2
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> dangerBackgroundColor [

	^ Color fromHexString: '46323B'
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> dangerTextColor [

	^ ModernNordPalette nord11
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> darkBaseColor [

	^ ModernNordPalette nord0
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> desktopColor [

	^ Color fromHexString: '242933'
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> diffAdditionalLineBackgroundColor [

	^ ModernNordPalette nord14 alpha: 0.18
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> diffAdditionalTextInLineBackgroundColor [

	^ ModernNordPalette nord14 alpha: 0.32
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> diffModificatedLineBackgroundColor [

	^ ModernNordPalette nord13 alpha: 0.18
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> diffRemovalHighlightColor [

	^ ModernNordPalette nord11 alpha: 0.35
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> diffRemovedLinesBackgroundColor [

	^ ModernNordPalette nord11 alpha: 0.20
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> highlightTextColor [

	^ ModernNordPalette nord12
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> lightBackgroundColor [

	^ ModernNordPalette nord2
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> lightBaseColor [

	^ ModernNordPalette nord2
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> lightSelectionColor [

	^ ModernNordPalette nord3
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> menuColor [

	^ ModernNordPalette nord1
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> menuSelectionColor [

	^ Color fromHexString: '3B5378'
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> mouseOverColor [

	^ ModernNordPalette nord3
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> mutedTextColor [

	^ Color fromHexString: '939FB8'
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> scrollbarColor [

	^ ModernNordPalette nord3
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> scrollbarImageColorFor: aScrollbar [

	^ ModernNordPalette nord9
]

{ #category : 'fill-styles' }
ModernNordDarkColorConfigurator >> scrollbarNormalFillStyleFor: aScrollbar [

	^ SolidFillStyle color: ModernNordPalette nord0
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> secondarySelectionColor [

	^ ModernNordPalette nord1
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> selectedItemListTextColor [

	^ ModernNordPalette nord6
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> selectionBarColor [

	^ ModernNordPalette nord8 alpha: 0.10
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> selectionColor [

	^ ModernNordPalette nord2
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> selectionTextColor [

	^ ModernNordPalette nord6
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> successBackgroundColor [

	^ Color fromHexString: '32403C'
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> successTextColor [

	^ ModernNordPalette nord14
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> textColor [

	^ ModernNordPalette nord6
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> textColorForNonStandardBackground [

	^ ModernNordPalette nord0
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> veryLightSelectionColor [

	^ ModernNordPalette nord1
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> warningBackgroundColor [

	^ Color fromHexString: '444038'
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> warningTextColor [

	^ ModernNordPalette nord13
]

{ #category : 'colors' }
ModernNordDarkColorConfigurator >> windowColor [

	^ ModernNordPalette nord1
]
