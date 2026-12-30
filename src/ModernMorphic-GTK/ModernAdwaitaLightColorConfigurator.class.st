"
I configure the GTK4 / GNOME Libadwaita Light semantic palette of `ModernAdwaitaLightTheme`:

- Surfaces (warm GNOME neutrals): `#FFFFFF` (`--view-bg-color` / card), `#FAFAFA` (`--window-bg-color` / `--headerbar-bg-color`), `#F3F3F3` (backdrop/inactive header), `#E8E8E8` (tinted `.button` fill), `#DCDCDC` (hover), `#D0D0D0` (pressed), `#E8E8E7` (desktop canvas);
- Border hairline: `#D8D8D8` (`rgba(0,0,0,0.15)` over `#FAFAFA`);
- Typography: `#242424` primary (>14.4:1 WCAG AAA), `#5E5C64` muted (`GNOME Dark 2`, >6.2:1 WCAG AA);
- Accent & selection: `#3584E4` (signature GNOME Adwaita Blue), `#D7E7FA` (soft row & text selection fill under `#242424` text, >12.1:1 AAA), `#EAEAEA` (unfocused selection);
- Semantic tokens: GNOME HIG Green (`#26A269` / `#E1F5EC`), Yellow (`#9A6B00` / `#FDF4D7`), Red (`#C01C28` / `#FCE4E6`), Purple (`#813D9C`).
"
Class {
	#name : 'ModernAdwaitaLightColorConfigurator',
	#superclass : 'ModernLightColorConfigurator',
	#category : 'ModernMorphic-GTK',
	#package : 'ModernMorphic-GTK'
}

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> accentColor [

	^ Color fromHexString: '3584E4'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> badgeColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> caretColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> menuSelectionColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> urlColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> baseColor [

	^ Color fromHexString: 'F7F7F6'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> basePassiveBackgroundColor [

	^ Color fromHexString: 'ECECEA'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> borderColor [

	^ Color fromHexString: 'CECECB'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> buttonColor [
	"Libadwaita light tinted button fill (~rgba(0,0,0,0.08) over #FAFAFA)"

	^ Color fromHexString: 'E8E8E8'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> classExtensionColor [

	^ self textColor
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> dangerBackgroundColor [

	^ Color fromHexString: 'FCE4E6'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> dangerTextColor [

	^ Color fromHexString: 'C01C28'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> darkBaseColor [

	^ Color fromHexString: 'D0D0D0'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> desktopColor [

	^ Color fromHexString: 'E2E2E0'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> diffAdditionalLineBackgroundColor [

	^ Color fromHexString: 'E1F5EC'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> diffAdditionalTextInLineBackgroundColor [

	^ Color fromHexString: 'B5E5CF'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> diffModificatedLineBackgroundColor [

	^ Color fromHexString: 'FDF4D7'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> diffRemovalHighlightColor [

	^ Color fromHexString: 'F66151'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> diffRemovedLinesBackgroundColor [

	^ Color fromHexString: 'FCE4E6'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> highlightTextColor [

	^ Color fromHexString: '9A6B00'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> lightBackgroundColor [

	^ Color fromHexString: 'FAFAFA'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> lightBaseColor [

	^ Color fromHexString: 'EBEBEB'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> lightSelectionColor [

	^ Color fromHexString: 'D7E7FA'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> mouseOverColor [

	^ Color fromHexString: 'DCDCDC'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> mutedTextColor [

	^ Color fromHexString: '5E5C64'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> scrollbarColor [

	^ Color fromHexString: '9A9996'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> scrollbarImageColorFor: aScrollbar [

	^ Color fromHexString: '77767B'
]

{ #category : 'fill-styles' }
ModernAdwaitaLightColorConfigurator >> scrollbarNormalFillStyleFor: aScrollbar [

	^ SolidFillStyle color: (Color fromHexString: 'FAFAFA')
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> secondarySelectionColor [

	^ Color fromHexString: 'EAEAEA'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> selectionBarColor [

	^ (Color fromHexString: '3584E4') alpha: 0.07
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> selectionColor [

	^ Color fromHexString: 'D7E7FA'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> successBackgroundColor [

	^ Color fromHexString: 'E1F5EC'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> successTextColor [

	^ Color fromHexString: '26A269'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> textColor [

	^ Color fromHexString: '242424'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> veryLightSelectionColor [

	^ Color fromHexString: 'EDF4FD'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> warningBackgroundColor [

	^ Color fromHexString: 'FDF4D7'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> warningTextColor [

	^ Color fromHexString: '9A6B00'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> windowColor [

	^ Color fromHexString: 'F7F7F6'
]

{ #category : 'colors' }
ModernAdwaitaLightColorConfigurator >> windowShadowColor [

	^ Color black alpha: 0.24
]
