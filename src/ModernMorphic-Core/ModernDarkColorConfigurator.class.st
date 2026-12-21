"
I configure the Tokyo Night / GitHub Dark inspired semantic palette of `ModernDarkTheme`:

- Surfaces: `#1A1B26` (content/editor/list), `#16161E` (window chrome/toolbar/menus), `#24283B` (controls/buttons/subtle elevation), `#2F3549` (hover/active subtle), `#13141C` (desktop backdrop);
- Hairline border: `#3B4261`;
- Text hierarchy: `#C0CAF5` (primary, >10.4:1 AAA contrast), `#787C99` (muted/disabled/line numbers, ~4.2:1 on editor / ~4.4:1 on chrome);
- Accent & selection: `#7AA2F7` (accent, active tab underline, caret, links), `#364A82` (focused row & text selection, ~5.3:1 AA contrast with `#C0CAF5` and >6.9:1 with `#E6EDF3`), `#283457` (secondary/unfocused selection, >7.3:1 contrast);
- Semantic tokens: harmonized dark diff, success (`#9ECE6A`), warning (`#E0AF68`), and danger (`#F7768E`).
"
Class {
	#name : 'ModernDarkColorConfigurator',
	#superclass : 'DarkThemeColorConfigurator',
	#category : 'ModernMorphic-Core',
	#package : 'ModernMorphic-Core'
}

{ #category : 'colors' }
ModernDarkColorConfigurator >> accentColor [

	^ Color fromHexString: '7AA2F7'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> backgroundColor [

	^ Color fromHexString: '1A1B26'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> badgeColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> badgeTextColor [

	^ Color fromHexString: '16161E'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> balloonBackgroundColor [

	^ Color fromHexString: '24283B'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> balloonTextColor [

	^ self textColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> baseBorderColor [

	^ self borderColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> baseColor [

	^ Color fromHexString: '16161E'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> basePassiveBackgroundColor [

	^ Color fromHexString: '24283B'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> baseSelectionColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> borderColor [

	^ Color fromHexString: '3B4261'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> buttonColor [

	^ Color fromHexString: '24283B'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> calypsoFrozenItemColor [

	^ self mutedTextColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> caretColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> classExtensionColor [
	"Render extended classes and extension methods in normal text color (paired with italic emphasis via ModernExtensionTableDecorator instead of purple)"

	^ self textColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> dangerBackgroundColor [

	^ Color fromHexString: '3A2029'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> dangerTextColor [

	^ Color fromHexString: 'F7768E'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> darkBaseColor [

	^ Color fromHexString: '16161E'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> desktopColor [

	^ Color fromHexString: '13141C'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> diffAdditionalLineBackgroundColor [

	^ (Color fromHexString: '9ECE6A') alpha: 0.18
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> diffAdditionalTextInLineBackgroundColor [

	^ (Color fromHexString: '9ECE6A') alpha: 0.32
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> diffEdgeColor [

	^ self borderColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> diffModificatedLineBackgroundColor [

	^ (Color fromHexString: 'E0AF68') alpha: 0.18
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> diffRemovalHighlightColor [

	^ (Color fromHexString: 'F7768E') alpha: 0.35
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> diffRemovedLinesBackgroundColor [

	^ (Color fromHexString: 'F7768E') alpha: 0.18
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> disabledColor [

	^ self mutedTextColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> disabledLabelColor [

	^ self mutedTextColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> disabledTextColor [

	^ self mutedTextColor
]

{ #category : 'fill-styles' }
ModernDarkColorConfigurator >> dropListNormalFillStyleFor: aDropList [

	^ SolidFillStyle color: self backgroundColor
]

{ #category : 'fill-styles' }
ModernDarkColorConfigurator >> dropListNormalListFillStyleFor: aDropList [

	^ SolidFillStyle color: self backgroundColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> enabledColor [

	^ self textColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> errorPopperBackgroundColor [

	^ self dangerBackgroundColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> ghostTextColor [

	^ self mutedTextColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> highlightTextColor [

	^ Color fromHexString: 'FF9E64'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> lessConspicuousColorFrom: aColor [

	^ self mutedTextColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> lightBackgroundColor [

	^ Color fromHexString: '24283B'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> lightBaseColor [

	^ Color fromHexString: '24283B'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> lightSelectionColor [

	^ Color fromHexString: '364A82'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> lineNumberColor [

	^ self mutedTextColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> listBackgroundColor [

	^ self backgroundColor
]

{ #category : 'fill-styles' }
ModernDarkColorConfigurator >> listNormalFillStyleFor: aList [

	^ SolidFillStyle color: self backgroundColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> listTextColor [

	^ self textColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> menuBorderColor [

	^ self borderColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> menuColor [

	^ Color fromHexString: '1F2335'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> menuItemDisabledTextColorFor: aMenuItem [

	^ self mutedTextColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> menuSelectionColor [

	^ Color fromHexString: '364A82'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> menuTitleColor [

	^ self baseColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> mouseOverColor [

	^ Color fromHexString: '2F3549'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> mutedTextColor [

	^ Color fromHexString: '787C99'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> paginatorSelectionColor [

	^ self secondarySelectionColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> popoverButtonColor [

	^ self buttonColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> scrollbarColor [

	^ Color fromHexString: '414868'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> scrollbarImageColorFor: aScrollbar [

	^ Color fromHexString: '565F89'
]

{ #category : 'fill-styles' }
ModernDarkColorConfigurator >> scrollbarNormalFillStyleFor: aScrollbar [

	^ SolidFillStyle color: (Color fromHexString: '16161E')
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> secondarySelectionColor [

	^ Color fromHexString: '283457'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> selectedItemListTextColor [

	^ Color fromHexString: 'E6EDF3'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> selectedTabBorderColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> selectionBarColor [
	"Translucent current-line highlight (RubCurrentLineBarDecorator draws on top of RubCursor, so an opaque color would hide the blinking caret)"

	^ (Color fromHexString: '7AA2F7') alpha: 0.12
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> selectionColor [

	^ Color fromHexString: '364A82'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> selectionTextColor [

	^ Color fromHexString: 'E6EDF3'
]

{ #category : 'fill-styles' }
ModernDarkColorConfigurator >> sliderNormalFillStyleFor: aSlider [

	^ SolidFillStyle color: self backgroundColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> spotlightWindowColor [

	^ self backgroundColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> subgroupColorFrom: paneColor [
	"Keep notebook and subgroup content panes flush with the surface color — eliminates the 4 px slate frame"

	^ self backgroundColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> successBackgroundColor [

	^ Color fromHexString: '1F3329'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> successTextColor [

	^ Color fromHexString: '9ECE6A'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> taskbarItemLabelColorForCollapsed: aButton [

	^ self mutedTextColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> taskbarItemLabelColorForExpanded: aButton [

	^ self textColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> textColor [

	^ Color fromHexString: 'C0CAF5'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> textColorForNonStandardBackground [

	^ Color fromHexString: '16161E'
]

{ #category : 'fill-styles' }
ModernDarkColorConfigurator >> textEditorNormalFillStyleFor: aTextEditor [

	^ SolidFillStyle color: self backgroundColor
]

{ #category : 'fill-styles' }
ModernDarkColorConfigurator >> textFieldNormalFillStyleFor: aTextField [

	^ SolidFillStyle color: self backgroundColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> unfocusedSelectionColor [

	^ self secondarySelectionColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> urlColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> veryLightSelectionColor [

	^ Color fromHexString: '283457'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> warningBackgroundColor [

	^ Color fromHexString: '332B1E'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> warningTextColor [

	^ Color fromHexString: 'E0AF68'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> windowActiveLabelFillStyleFor: aWindow [

	^ self textColor
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> windowColor [

	^ Color fromHexString: '16161E'
]

{ #category : 'colors' }
ModernDarkColorConfigurator >> windowShadowColor [

	^ Color black alpha: 0.42
]
