"
I configure the crisp Daylight semantic palette of `ModernLightTheme`:

- Surfaces: `#FFFFFF` (content/editor/list), `#F6F8FA` (window chrome/toolbar/menus), `#EEF1F5` (controls/inactive headers), `#E2E7EE` (hover/active subtle), `#EAEEF2` (desktop backdrop);
- Hairline border: `#D0D7DE`;
- Text hierarchy: `#1F2328` (primary, >14.8:1 AAA contrast), `#656D76` (muted/disabled/line numbers, >=4.7:1 AA contrast);
- Accent & selection: `#0969DA` (focused accent, active tab underline, caret, links, menu highlight with `#FFFFFF` text), `#DDF4FF` (soft row & text selection fill under `#1F2328` text, 13.6:1 AAA contrast), `#E8EEF5` (unfocused selection);
- Semantic tokens: GitHub-Light harmonized diff, success (`#1A7F37` / `#DAFBE1`), warning (`#9A6700` / `#FFF8C5`), and danger (`#CF222E` / `#FFEBE9`).
"
Class {
	#name : 'ModernLightColorConfigurator',
	#superclass : 'LightThemeColorConfigurator',
	#category : 'ModernMorphic-Core',
	#package : 'ModernMorphic-Core'
}

{ #category : 'colors' }
ModernLightColorConfigurator >> accentColor [

	^ Color fromHexString: '0969DA'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> backgroundColor [

	^ Color fromHexString: 'FFFFFF'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> badgeColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> badgeTextColor [

	^ Color white
]

{ #category : 'colors' }
ModernLightColorConfigurator >> balloonBackgroundColor [

	^ Color fromHexString: 'FFFFFF'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> balloonTextColor [

	^ self textColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> baseBorderColor [

	^ self borderColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> baseColor [

	^ Color fromHexString: 'F6F8FA'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> basePassiveBackgroundColor [

	^ Color fromHexString: 'EEF1F5'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> baseSelectionColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> borderColor [

	^ Color fromHexString: 'D0D7DE'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> buttonColor [

	^ Color fromHexString: 'F6F8FA'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> calypsoFrozenItemColor [

	^ self mutedTextColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> caretColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> classExtensionColor [
	"Render extended classes and extension methods in normal text color (paired with italic emphasis via ModernExtensionTableDecorator instead of purple)"

	^ self textColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> dangerBackgroundColor [

	^ Color fromHexString: 'FFEBE9'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> dangerTextColor [

	^ Color fromHexString: 'CF222E'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> darkBaseColor [

	^ Color fromHexString: 'E2E7EE'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> desktopColor [

	^ Color fromHexString: 'EAEEF2'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> diffAdditionalLineBackgroundColor [

	^ Color fromHexString: 'DAFBE1'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> diffAdditionalTextInLineBackgroundColor [

	^ Color fromHexString: 'ACEEBB'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> diffEdgeColor [

	^ self borderColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> diffModificatedLineBackgroundColor [

	^ Color fromHexString: 'FFF8C5'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> diffRemovalHighlightColor [

	^ Color fromHexString: 'FF8182'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> diffRemovedLinesBackgroundColor [

	^ Color fromHexString: 'FFEBE9'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> disabledColor [

	^ self mutedTextColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> disabledLabelColor [

	^ self mutedTextColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> disabledTextColor [

	^ self mutedTextColor
]

{ #category : 'fill-styles' }
ModernLightColorConfigurator >> dropListNormalFillStyleFor: aDropList [

	^ SolidFillStyle color: self backgroundColor
]

{ #category : 'fill-styles' }
ModernLightColorConfigurator >> dropListNormalListFillStyleFor: aDropList [

	^ SolidFillStyle color: self backgroundColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> enabledColor [

	^ self textColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> errorPopperBackgroundColor [

	^ self dangerBackgroundColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> ghostTextColor [

	^ self mutedTextColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> highlightTextColor [

	^ Color fromHexString: '9A6700'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> lessConspicuousColorFrom: aColor [

	^ self mutedTextColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> lightBackgroundColor [

	^ Color fromHexString: 'F6F8FA'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> lightBaseColor [

	^ Color fromHexString: 'EEF1F5'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> lightSelectionColor [

	^ Color fromHexString: 'DDF4FF'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> lineNumberColor [

	^ self mutedTextColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> listBackgroundColor [

	^ self backgroundColor
]

{ #category : 'fill-styles' }
ModernLightColorConfigurator >> listNormalFillStyleFor: aList [

	^ SolidFillStyle color: self backgroundColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> listTextColor [

	^ self textColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> menuBorderColor [

	^ self borderColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> menuColor [

	^ Color fromHexString: 'FFFFFF'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> menuItemDisabledTextColorFor: aMenuItem [

	^ self mutedTextColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> menuSelectionColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> menuTitleColor [

	^ self baseColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> mouseOverColor [

	^ Color fromHexString: 'E2E7EE'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> mutedTextColor [

	^ Color fromHexString: '656D76'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> paginatorSelectionColor [

	^ self lightSelectionColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> popoverButtonColor [

	^ self lightBaseColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> scrollbarColor [

	^ Color fromHexString: 'AFB8C1'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> scrollbarImageColorFor: aScrollbar [

	^ Color fromHexString: '8C959F'
]

{ #category : 'fill-styles' }
ModernLightColorConfigurator >> scrollbarNormalFillStyleFor: aScrollbar [

	^ SolidFillStyle color: (Color fromHexString: 'F6F8FA')
]

{ #category : 'colors' }
ModernLightColorConfigurator >> secondarySelectionColor [

	^ Color fromHexString: 'E8EEF5'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> selectedItemListTextColor [

	^ self textColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> selectedTabBorderColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> selectionBarColor [
	"Translucent current-line highlight (RubCurrentLineBarDecorator draws on top of RubCursor, so an opaque color would hide the blinking caret)"

	^ (Color fromHexString: '0969DA') alpha: 0.08
]

{ #category : 'colors' }
ModernLightColorConfigurator >> selectionColor [

	^ Color fromHexString: 'DDF4FF'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> selectionTextColor [

	^ self textColor
]

{ #category : 'fill-styles' }
ModernLightColorConfigurator >> sliderNormalFillStyleFor: aSlider [

	^ SolidFillStyle color: self lightBaseColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> spotlightWindowColor [

	^ self backgroundColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> subgroupColorFrom: paneColor [
	"Keep notebook and subgroup content panes flush with the surface color — eliminates the 4 px slate frame"

	^ self backgroundColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> successBackgroundColor [

	^ Color fromHexString: 'DAFBE1'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> successTextColor [

	^ Color fromHexString: '1A7F37'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> taskbarItemLabelColorForCollapsed: aButton [

	^ self mutedTextColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> taskbarItemLabelColorForExpanded: aButton [

	^ self textColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> textColor [

	^ Color fromHexString: '1F2328'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> textColorForNonStandardBackground [

	^ self textColor
]

{ #category : 'fill-styles' }
ModernLightColorConfigurator >> textEditorNormalFillStyleFor: aTextEditor [

	^ SolidFillStyle color: self backgroundColor
]

{ #category : 'fill-styles' }
ModernLightColorConfigurator >> textFieldNormalFillStyleFor: aTextField [

	^ SolidFillStyle color: self backgroundColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> unfocusedSelectionColor [

	^ self secondarySelectionColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> urlColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> veryLightSelectionColor [

	^ Color fromHexString: 'EFF8FF'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> warningBackgroundColor [

	^ Color fromHexString: 'FFF8C5'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> warningTextColor [

	^ Color fromHexString: '9A6700'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> windowActiveLabelFillStyleFor: aWindow [

	^ self textColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> windowColor [

	^ Color fromHexString: 'F6F8FA'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> windowShadowColor [

	^ Color black alpha: 0.16
]
