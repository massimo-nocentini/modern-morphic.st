"
I configure the Snow Storm / Frost / Aurora semantic palette of `ModernNordLightTheme`:

- Snow Storm surfaces: `nord6` `#ECEFF4` (editor, lists, cards), `nord5` `#E5E9F0` (window chrome, HeaderBar, menus, taskbar), `nord4` `#D8DEE9` (buttons, passive surfaces, World desktop backdrop), `#CFD7E6` (hover), `#C2CBD9` (crisp 1 px hairline borders);
- Polar Night typography: `nord0` `#2E3440` (primary text, >11:1 WCAG AAA), `nord3` `#4C566A` (muted ink & Material Symbols icons, >6.6:1 WCAG AA);
- Frost & Aurora accents: `nord10` `#5E81AC` (primary Frost arctic blue accent, active tab underline, pill switches, radio dots, focus rings, menu highlight with `#ECEFF4` text), `#D0DCEB` (soft Frost selection fill, >9.2:1 AAA contrast under `nord0`), `#DCE3EE` (unfocused selection).
"
Class {
	#name : 'ModernNordLightColorConfigurator',
	#superclass : 'ModernLightColorConfigurator',
	#category : 'ModernMorphic-Nord',
	#package : 'ModernMorphic-Nord'
}

{ #category : 'colors' }
ModernNordLightColorConfigurator >> accentColor [

	^ ModernNordPalette nord10
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> backgroundColor [

	^ ModernNordPalette nord6
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> badgeColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> balloonBackgroundColor [

	^ ModernNordPalette nord6
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> baseColor [

	^ ModernNordPalette nord5
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> basePassiveBackgroundColor [

	^ ModernNordPalette nord4
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> borderColor [

	^ Color fromHexString: 'C2CBD9'
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> buttonColor [

	^ ModernNordPalette nord4
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> caretColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> dangerBackgroundColor [

	^ Color fromHexString: 'F4DCE0'
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> dangerTextColor [

	^ Color fromHexString: 'A83844'
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> darkBaseColor [

	^ Color fromHexString: 'C9D2E1'
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> desktopColor [

	^ ModernNordPalette nord4
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> diffAdditionalLineBackgroundColor [

	^ Color fromHexString: 'DCE8D4'
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> diffAdditionalTextInLineBackgroundColor [

	^ Color fromHexString: 'C3D8B6'
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> diffModificatedLineBackgroundColor [

	^ Color fromHexString: 'F4EAD0'
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> diffRemovalHighlightColor [

	^ ModernNordPalette nord11
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> diffRemovedLinesBackgroundColor [

	^ Color fromHexString: 'F4DCE0'
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> highlightTextColor [

	^ Color fromHexString: '9C5036'
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> lightBackgroundColor [

	^ ModernNordPalette nord5
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> lightBaseColor [

	^ ModernNordPalette nord4
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> lightSelectionColor [

	^ Color fromHexString: 'D0DCEB'
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> menuColor [

	^ ModernNordPalette nord6
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> menuSelectionColor [

	^ Color fromHexString: '4C6D96'
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> mouseOverColor [

	^ Color fromHexString: 'CFD7E6'
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> mutedTextColor [

	^ ModernNordPalette nord3
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> scrollbarColor [

	^ ModernNordPalette nord9
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> scrollbarImageColorFor: aScrollbar [

	^ ModernNordPalette nord10
]

{ #category : 'fill-styles' }
ModernNordLightColorConfigurator >> scrollbarNormalFillStyleFor: aScrollbar [

	^ SolidFillStyle color: ModernNordPalette nord5
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> secondarySelectionColor [

	^ Color fromHexString: 'DCE3EE'
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> selectionBarColor [

	^ ModernNordPalette nord10 alpha: 0.10
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> selectionColor [

	^ Color fromHexString: 'D0DCEB'
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> successBackgroundColor [

	^ Color fromHexString: 'DCE8D4'
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> successTextColor [

	^ Color fromHexString: '477232'
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> textColor [

	^ ModernNordPalette nord0
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> urlColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> veryLightSelectionColor [

	^ Color fromHexString: 'E4EAF2'
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> warningBackgroundColor [

	^ Color fromHexString: 'F4EAD0'
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> warningTextColor [

	^ Color fromHexString: '8D5E00'
]

{ #category : 'colors' }
ModernNordLightColorConfigurator >> windowColor [

	^ ModernNordPalette nord5
]
