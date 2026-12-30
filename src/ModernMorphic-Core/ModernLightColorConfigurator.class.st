"
I configure the neutral Gray semantic palette of `ModernLightTheme`, harmonized with monochrome `Color gray` (`#808080`) `MaterialSymbolsThemeIcons`:

- Surfaces: `#FFFFFF` (content/editor/list), `#F5F5F5` (window chrome/toolbar/menus), `#EBEBEB` (controls/buttons/inactive headers), `#E0E0E0` (hover), `#D6D6D6` (active subtle), `#F0F0F0` (Pharo's default World desktop backdrop);
- Hairline border: `#D0D0D0`;
- Text hierarchy: `#1F1F1F` (primary, >16.4:1 AAA contrast), `#666666` (muted/disabled/line numbers, >=5.7:1 AA contrast);
- Default Gray accent & selection: `Color gray` (`#808080` — focused accent, active tab underline, selected button/taskbar border, pressed scrollbar pill, matching `MaterialSymbolsThemeIcons`), `#E0E0E0` (focused row & text selection fill under `#1F1F1F` text, >12.4:1 AAA contrast), `#EBEBEB` (unfocused selection, >13.8:1 AAA contrast), `#666666` (menu & badge highlight with `#FFFFFF` text, >=5.7:1 AA contrast);
- Semantic tokens: harmonized diff, success (`#1A7F37` / `#DAFBE1`), warning (`#9A6700` / `#FFF8C5`), and danger (`#CF222E` / `#FFEBE9`).
"
Class {
	#name : 'ModernLightColorConfigurator',
	#superclass : 'LightThemeColorConfigurator',
	#category : 'ModernMorphic-Core',
	#package : 'ModernMorphic-Core'
}

{ #category : 'colors' }
ModernLightColorConfigurator >> accentColor [

	^ Color gray
]

{ #category : 'colors' }
ModernLightColorConfigurator >> backgroundColor [

	^ Color fromHexString: 'FFFFFF'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> badgeColor [

	^ Color fromHexString: '666666'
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

	^ Color fromHexString: 'F5F5F5'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> basePassiveBackgroundColor [

	^ Color fromHexString: 'EBEBEB'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> baseSelectionColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> borderColor [

	^ Color fromHexString: 'D0D0D0'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> buttonColor [

	^ Color fromHexString: 'EBEBEB'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> calypsoFrozenItemColor [

	^ self mutedTextColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> caretColor [

	^ Color fromHexString: '4D4D4D'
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

	^ Color fromHexString: 'D6D6D6'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> desktopColor [
	"Preserve Pharo's default light World background (#F0F0F0)"

	^ LightThemeColorConfigurator new desktopColor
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

	^ self backgroundColor
]

{ #category : 'fill-styles' }
ModernLightColorConfigurator >> dropListNormalListFillStyleFor: aDropList [

	^ self backgroundColor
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

	^ Color fromHexString: 'F5F5F5'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> lightBaseColor [

	^ Color fromHexString: 'EBEBEB'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> lightSelectionColor [

	^ Color fromHexString: 'E0E0E0'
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

	^ self backgroundColor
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

	^ Color fromHexString: '666666'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> menuTitleColor [

	^ self baseColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> mouseOverColor [

	^ Color fromHexString: 'E0E0E0'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> mutedTextColor [

	^ Color fromHexString: '666666'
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

	^ Color fromHexString: 'B0B0B0'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> scrollbarImageColorFor: aScrollbar [

	^ Color gray
]

{ #category : 'fill-styles' }
ModernLightColorConfigurator >> scrollbarNormalFillStyleFor: aScrollbar [

	^ SolidFillStyle color: (Color fromHexString: 'F5F5F5')
]

{ #category : 'colors' }
ModernLightColorConfigurator >> secondarySelectionColor [

	^ Color fromHexString: 'EBEBEB'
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

	^ Color gray alpha: 0.12
]

{ #category : 'colors' }
ModernLightColorConfigurator >> selectionColor [

	^ Color fromHexString: 'E0E0E0'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> selectionTextColor [

	^ self textColor
]

{ #category : 'fill-styles' }
ModernLightColorConfigurator >> sliderNormalFillStyleFor: aSlider [

	^ self lightBaseColor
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

	^ Color fromHexString: '1F1F1F'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> textColorForNonStandardBackground [

	^ self textColor
]

{ #category : 'fill-styles' }
ModernLightColorConfigurator >> textEditorNormalFillStyleFor: aTextEditor [

	^ self backgroundColor
]

{ #category : 'fill-styles' }
ModernLightColorConfigurator >> textFieldNormalFillStyleFor: aTextField [

	^ self backgroundColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> unfocusedSelectionColor [

	^ self secondarySelectionColor
]

{ #category : 'colors' }
ModernLightColorConfigurator >> urlColor [

	^ Color fromHexString: '595959'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> veryLightSelectionColor [

	^ Color fromHexString: 'F2F2F2'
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

	^ Color fromHexString: 'F5F5F5'
]

{ #category : 'colors' }
ModernLightColorConfigurator >> windowShadowColor [

	^ Color black alpha: 0.16
]
