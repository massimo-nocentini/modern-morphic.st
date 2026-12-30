"
I am the Red Hat Bluecurve GTK 3/4 `UITheme` of `ModernMorphic` (optional package `ModernMorphic-Bluecurve`), modeled after `https://github.com/neeeeow/Bluecurve`:

- **Dynamic Color Schemes (`ModernBluecurveScheme`)**: supports all 8 upstream Bluecurve schemes (`#default` Royal Steel Blue `#4464AC`, `#berriesAndCream`, `#gnome`, `#grape`, `#lime`, `#slate`, `#strawberry`, `#tangerine`) with exact `gtk.css` tokens, analytical `shade.css` shade/mix derivation, and `#modernBluecurveStyleTable` Shout syntax highlighting;
- **Authentic Window Chrome (`hasDropShadow: false`)**: 7 px anti-aliased rounded `SystemWindow` corners framed by a crisp 1 px `darkerBorderColor` border (zero outer drop shadows or margin halos), striped royal-blue active HeaderBar (`ModernBluecurveHeaderBarFillStyle`) with bold `#FFFFFF` title text and silver-tinted window-button bays, warm-silver inactive HeaderBar, and scheme-derived beveled 3D titlebar buttons (`minimize`, `maximize`, `close`, `menu`);
- **Authentic Bluecurve Controls (`ModernBluecurveBevelFillStyle` & `ModernCairoStamps`)**: `1 px` `darkerBorderColor` framed beveled buttons (`#FFFFFF` top-left highlight, `boxShadowDarkColor` bottom-right shadow, inverted on press), crisp white square checkboxes and circular radio buttons with scheme-derived borders and marks, GTK 3/4 rectangular `[ I | ]` / `[ | o ]` switches, connected raised folder tabs, 13 px beveled scrollbar sliders with centered diagonal `///` grip ridges, glossy scheme-accent progress bars, and classic `#FFFFBF` pale-yellow tooltips;
- **Icons & Typography**: pairs automatically with full-colour **`BluecurveThemeIcons`** (`material-icons.st` `Bluecurve-ThemePack`) and **Luxi Sans** for the UI and **Noto Sans Mono** for code (`ModernBluecurveFonts`, from `fonts.st` `FontsST-Luxi` and `FontsST-Noto`, falling back cleanly to `NotoSansFonts` when `FontsST-Luxi` is not loaded or FreeType is unavailable).

License: GNU General Public License v3.0 or later (`LICENSE-bluecurve`, `NOTICE`).
"
Class {
	#name : 'ModernBluecurveTheme',
	#superclass : 'ModernLightTheme',
	#category : 'ModernMorphic-Bluecurve',
	#package : 'ModernMorphic-Bluecurve'
}

{ #category : 'accessing' }
ModernBluecurveTheme class >> beCurrent [

	ModernMorphic isActivatingTheme ifTrue: [ ^ super beCurrent ].
	^ ModernMorphic installBluecurve
]

{ #category : 'accessing' }
ModernBluecurveTheme class >> colorConfiguratorClass [

	^ ModernBluecurveColorConfigurator
]

{ #category : 'accessing' }
ModernBluecurveTheme class >> modeSymbol [

	^ #bluecurve
]

{ #category : 'accessing' }
ModernBluecurveTheme class >> themeName [

	^ 'Modern Bluecurve (Red Hat GTK)'
]

{ #category : 'colors' }
ModernBluecurveTheme >> balloonBackgroundColor [

	^ self scheme tooltipBgColor
]

{ #category : 'accessing' }
ModernBluecurveTheme >> bluecurveCheckColor [

	^ self scheme selectedBgColor
]

{ #category : 'accessing' }
ModernBluecurveTheme >> bluecurveSchemeSymbol [

	^ self scheme symbol
]

{ #category : 'fill-styles-buttons' }
ModernBluecurveTheme >> buttonDisabledFillStyleFor: aButton [

	((aButton valueOfProperty: #noFill ifAbsent: [ false ]) or: [
		 aButton valueOfProperty: #noBorder ifAbsent: [ false ] ]) ifTrue: [
		^ SolidFillStyle color: Color transparent ].
	^ ModernBluecurveBevelFillStyle buttonRole: #disabled pressed: false
]

{ #category : 'fill-styles-buttons' }
ModernBluecurveTheme >> buttonMouseOverFillStyleFor: aButton [

	((aButton valueOfProperty: #noBorder ifAbsent: [ false ]) and: [
		 aButton valueOfProperty: #noFill ifAbsent: [ false ] ]) ifTrue: [
		^ ModernRoundedFillStyle
			  buttonFill: self scheme prelightColor
			  border: self scheme borderColor
			  width: 1
			  radius: 2 ].
	^ ModernBluecurveBevelFillStyle buttonRole: #hover pressed: false
]

{ #category : 'fill-styles-buttons' }
ModernBluecurveTheme >> buttonNormalFillStyleFor: aButton [

	((aButton valueOfProperty: #noFill ifAbsent: [ false ]) or: [
		 aButton valueOfProperty: #noBorder ifAbsent: [ false ] ]) ifTrue: [
		^ SolidFillStyle color: Color transparent ].
	^ ModernBluecurveBevelFillStyle buttonRole: #normal pressed: false
]

{ #category : 'fill-styles-buttons' }
ModernBluecurveTheme >> buttonPressedFillStyleFor: aButton [

	^ ModernBluecurveBevelFillStyle buttonRole: #pressed pressed: true
]

{ #category : 'fill-styles-buttons' }
ModernBluecurveTheme >> buttonSelectedDisabledFillStyleFor: aButton [

	^ ModernBluecurveBevelFillStyle buttonRole: #disabled pressed: true
]

{ #category : 'fill-styles-buttons' }
ModernBluecurveTheme >> buttonSelectedFillStyleFor: aButton [

	^ ModernBluecurveBevelFillStyle buttonRole: #pressed pressed: true
]

{ #category : 'fill-styles-buttons' }
ModernBluecurveTheme >> buttonSelectedMouseOverFillStyleFor: aButton [

	^ ModernBluecurveBevelFillStyle buttonRole: #pressed pressed: true
]

{ #category : 'fill-styles-buttons' }
ModernBluecurveTheme >> buttonSelectedPressedFillStyleFor: aButton [

	^ ModernBluecurveBevelFillStyle buttonRole: #pressed pressed: true
]

{ #category : 'border-styles-buttons' }
ModernBluecurveTheme >> checkboxButtonDisabledBorderStyleFor: aCheckboxButton [

	^ ModernThemeChrome checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernBluecurveTheme >> checkboxButtonDisabledFillStyleFor: aCheckboxButton [

	(self isSwitchControl: aCheckboxButton) ifTrue: [
		^ self checkboxSwitchFillStyleSelected: false enabled: false for: aCheckboxButton ].
	^ super checkboxButtonDisabledFillStyleFor: aCheckboxButton
]

{ #category : 'border-styles-buttons' }
ModernBluecurveTheme >> checkboxButtonNormalBorderStyleFor: aCheckboxButton [

	^ ModernThemeChrome checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernBluecurveTheme >> checkboxButtonNormalFillStyleFor: aCheckboxButton [

	(self isSwitchControl: aCheckboxButton) ifTrue: [
		^ self checkboxSwitchFillStyleSelected: false for: aCheckboxButton ].
	^ super checkboxButtonNormalFillStyleFor: aCheckboxButton
]

{ #category : 'border-styles-buttons' }
ModernBluecurveTheme >> checkboxButtonSelectedBorderStyleFor: aCheckboxButton [

	^ ModernThemeChrome checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'border-styles-buttons' }
ModernBluecurveTheme >> checkboxButtonSelectedDisabledBorderStyleFor: aCheckboxButton [

	^ ModernThemeChrome checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernBluecurveTheme >> checkboxButtonSelectedDisabledFillStyleFor: aCheckboxButton [

	(self isSwitchControl: aCheckboxButton) ifTrue: [
		^ self checkboxSwitchFillStyleSelected: true enabled: false for: aCheckboxButton ].
	^ super checkboxButtonSelectedDisabledFillStyleFor: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernBluecurveTheme >> checkboxButtonSelectedFillStyleFor: aCheckboxButton [

	(self isSwitchControl: aCheckboxButton) ifTrue: [
		^ self checkboxSwitchFillStyleSelected: true enabled: true for: aCheckboxButton ].
	^ super checkboxButtonSelectedFillStyleFor: aCheckboxButton
]

{ #category : 'private' }
ModernBluecurveTheme >> checkboxSwitchFillStyleSelected: isSelected enabled: isEnabled for: aCheckboxButton [

	| fs |
	fs := self switchFormSetSelected: isSelected enabled: isEnabled.
	(aCheckboxButton notNil and: [ aCheckboxButton extent ~= fs extent ]) ifTrue: [
		aCheckboxButton extent: fs extent ].
	^ (ImageFillStyle formSet: fs) origin:
		  (aCheckboxButton ifNil: [ 0 @ 0 ] ifNotNil: [ :btn | btn topLeft ])
]

{ #category : 'private' }
ModernBluecurveTheme >> checkboxSwitchFillStyleSelected: isSelected for: aCheckboxButton [

	^ self
		  checkboxSwitchFillStyleSelected: isSelected
		  enabled: true
		  for: aCheckboxButton
]

{ #category : 'forms' }
ModernBluecurveTheme >> checkboxSelectedFormSet [
	"Classic Red Hat Bluecurve 16x16 white square checkbox with scheme-derived border and checkmark"

	^ ModernCairoStamps
		  bluecurveChoiceControlFormSetKind: #checkbox
		  selected: true
		  scheme: self scheme
]

{ #category : 'forms' }
ModernBluecurveTheme >> checkboxUnselectedFormSet [

	^ ModernCairoStamps
		  bluecurveChoiceControlFormSetKind: #checkbox
		  selected: false
		  scheme: self scheme
]

{ #category : 'testing' }
ModernBluecurveTheme >> isSwitchControl: aCheckboxButton [
	"Answer true when aCheckboxButton represents a toggle switch (e.g., Spec2 SpSwitchPresenter via SpMorphicSwitchAdapter, Calypso *SwitchMorph in browser toolbars, or an explicit #isSwitch property) rather than a classic 16x16 square checkbox"

	| cur |
	aCheckboxButton ifNil: [ ^ false ].
	((aCheckboxButton respondsTo: #isRadioButton) and: [ aCheckboxButton isRadioButton ])
		ifTrue: [ ^ false ].
	(aCheckboxButton valueOfProperty: #isSwitch ifAbsent: [ false ]) ifTrue: [ ^ true ].
	cur := aCheckboxButton owner.
	1 to: 2 do: [ :depth |
		| clsName mdl mdlClsName |
		cur ifNil: [ ^ false ].
		clsName := cur class name asString.
		((clsName endsWith: 'SwitchMorph') or: [
			 cur valueOfProperty: #isSwitch ifAbsent: [ false ] ]) ifTrue: [
			aCheckboxButton setProperty: #isSwitch toValue: true.
			^ true ].
		(cur respondsTo: #model) ifTrue: [
			mdl := cur model.
			mdl ifNotNil: [
				mdlClsName := mdl class name asString.
				((mdlClsName endsWith: 'SwitchMorph') or: [
					 (mdlClsName endsWith: 'SwitchAdapter') or: [
						 (mdl respondsTo: #valueOfProperty:ifAbsent:) and: [
							 mdl valueOfProperty: #isSwitch ifAbsent: [ false ] ] ] ])
					ifTrue: [
						aCheckboxButton setProperty: #isSwitch toValue: true.
						^ true ] ] ].
		cur := cur owner ].
	^ false
]

{ #category : 'defaults' }
ModernBluecurveTheme >> configureWindowBorderFor: aWindow [

	aWindow isEmbedded ifTrue: [
		aWindow borderStyle: ModernThemeChrome noBorder.
		^ self ].
	aWindow roundedCorners: #( 1 2 3 4 ).
	aWindow borderStyle: (SimpleBorderStyle new
			 color: self scheme darkerBorderColor;
			 width: ((1 * self displayScaleFactor) rounded max: 1);
			 yourself)
]

{ #category : 'defaults' }
ModernBluecurveTheme >> configureWindowDropShadowFor: aWindow [
	"Zero outer drop shadow or halo on window margins"

	aWindow hasDropShadow: false
]

{ #category : 'fill-styles-buttons' }
ModernBluecurveTheme >> controlButtonDisabledFillStyleFor: aButton [

	((aButton valueOfProperty: #noFill ifAbsent: [ false ]) or: [
		 aButton valueOfProperty: #noBorder ifAbsent: [ false ] ]) ifTrue: [
		^ SolidFillStyle color: Color transparent ].
	^ ModernBluecurveBevelFillStyle buttonRole: #disabled pressed: false
]

{ #category : 'fill-styles-buttons' }
ModernBluecurveTheme >> controlButtonMouseOverFillStyleFor: aButton [

	^ ModernBluecurveBevelFillStyle buttonRole: #hover pressed: false
]

{ #category : 'fill-styles-buttons' }
ModernBluecurveTheme >> controlButtonNormalFillStyleFor: aButton [

	((aButton valueOfProperty: #noFill ifAbsent: [ false ]) or: [
		 aButton valueOfProperty: #noBorder ifAbsent: [ false ] ]) ifTrue: [
		^ SolidFillStyle color: Color transparent ].
	^ ModernBluecurveBevelFillStyle buttonRole: #normal pressed: false
]

{ #category : 'fill-styles-buttons' }
ModernBluecurveTheme >> controlButtonPressedFillStyleFor: aButton [

	^ ModernBluecurveBevelFillStyle buttonRole: #pressed pressed: true
]

{ #category : 'fill-styles' }
ModernBluecurveTheme >> dropListDisabledFillStyleFor: aDropList [

	^ self scheme insensitiveBgColor
]

{ #category : 'fill-styles' }
ModernBluecurveTheme >> dropListNormalFillStyleFor: aDropList [

	^ self scheme baseColor
]

{ #category : 'metrics' }
ModernBluecurveTheme >> controlCornerRadius [

	^ 2
]

{ #category : 'focus' }
ModernBluecurveTheme >> focusRingColorFor: aMorph [
	"gtk-style.css lines 37-38: focused buttons/tabs draw a 1 px dotted @outline_color inner focus rectangle; text fields and editors highlight their square frame with @theme_selected_bg_color"

	((aMorph isKindOf: PluggableButtonMorph) or: [
		 aMorph class name = #TabLabelMorph ]) ifTrue: [
		^ self scheme outlineColor ].
	^ self scheme selectedBgColor alpha: 0.78
]

{ #category : 'focus' }
ModernBluecurveTheme >> focusRingWidth [

	^ 1
]

{ #category : 'morph creation' }
ModernBluecurveTheme >> newFocusIndicatorMorphFor: aMorph [
	"Match Red Hat Bluecurve gtk-style.css (* { outline: dotted 1px @outline_color; outline-offset: -4px; }): buttons and tab labels draw an inset dotted 1 px inner outline that never overwrites the button's 1 px darkerBorderColor outer frame or 3D bevel, while text editors and fields use a crisp unrounded 1 px accent border"

	| isButtonLike insetPx |
	isButtonLike := (aMorph isKindOf: PluggableButtonMorph) or: [
		                aMorph class name = #TabLabelMorph ].
	insetPx := isButtonLike
		           ifTrue: [ (3 * self displayScaleFactor) rounded max: 3 ]
		           ifFalse: [ 0 ].
	^ ModernFocusIndicatorMorph new
		  rounded: false;
		  dotted: isButtonLike;
		  focusInset: insetPx;
		  refreshForTarget: aMorph inTheme: self;
		  bounds: aMorph focusBounds;
		  yourself
]

{ #category : 'testing' }
ModernBluecurveTheme >> isBluecurveTheme [

	^ true
]

{ #category : 'accessing' }
ModernBluecurveTheme >> materialIconsColor [
	"nil preserves full-colour RGBA artwork when BluecurveThemeIcons is the resolved pack; dark charcoal #333333 when falling back to monochrome MaterialSymbolsThemeIcons"

	| packClass |
	packClass := ModernMorphic preferredIconPackClassForTheme: self.
	(packClass notNil and: [ packClass name = #BluecurveThemeIcons ]) ifTrue: [ ^ nil ].
	^ Color fromHexString: '333333'
]

{ #category : 'accessing' }
ModernBluecurveTheme >> materialIconsMonochrome [

	^ false
]

{ #category : 'morph creation' }
ModernBluecurveTheme >> newRowIn: aThemedMorph for: controls [
	"Clip TaskbarItemMorph's inner icon+label row to the beveled button interior so long window titles never overflow onto the Bluecurve button bevel or outer border"

	| row |
	row := super newRowIn: aThemedMorph for: controls.
	aThemedMorph class name = #TaskbarMorph ifTrue: [
		row
			hResizing: #spaceFill;
			clipSubmorphs: true ].
	^ row
]

{ #category : 'accessing' }
ModernBluecurveTheme >> preferredFontSetNames [
	"Pair Bluecurve with Luxi Sans (FontsST-Luxi, the original Red Hat 8/9 Bluecurve font family) for the UI and Noto Sans Mono for code (ModernBluecurveFonts: Luxi Mono has no Greek letters, arrows or mathematical signs) when FreeType is available, falling back cleanly to NotoSansFonts or GoogleSans"

	^ #( #ModernBluecurveFonts #LuxiSansFonts #NotoSansFonts #GoogleSans #GoogleSansFonts )
]

{ #category : 'accessing' }
ModernBluecurveTheme >> preferredIconPackClassNames [

	^ #( #BluecurveThemeIcons #MaterialSymbolsThemeIcons )
]

{ #category : 'border-styles' }
ModernBluecurveTheme >> progressBarBorderStyle [

	^ SimpleBorderStyle
		  width: ((1 * self displayScaleFactor) rounded max: 1)
		  color: self scheme borderColor
]

{ #category : 'border-styles' }
ModernBluecurveTheme >> progressBarBorderStyleFor: aProgressBar [
	"Pharo 12 ProgressBarMorph>>#initialize asks the theme for *For: progress-bar selectors, while Pharo 13-15 ask for the unary selectors"

	^ self progressBarBorderStyle
]

{ #category : 'fill-styles' }
ModernBluecurveTheme >> progressBarFillColor [

	^ SolidFillStyle color: self scheme troughBgColor
]

{ #category : 'fill-styles' }
ModernBluecurveTheme >> progressBarFillStyleFor: aProgressBar [

	^ SolidFillStyle color: self scheme troughBgColor
]

{ #category : 'fill-styles' }
ModernBluecurveTheme >> progressBarProgressFillColor [

	^ ModernBluecurveBevelFillStyle progressBar
]

{ #category : 'fill-styles' }
ModernBluecurveTheme >> progressBarProgressFillStyleFor: aProgressBar [

	^ ModernBluecurveBevelFillStyle progressBar
]

{ #category : 'fill-styles' }
ModernBluecurveTheme >> progressFillStyle [

	^ ModernBluecurveBevelFillStyle progressBar
]

{ #category : 'forms' }
ModernBluecurveTheme >> radioButtonFormSet [

	^ ModernCairoStamps
		  bluecurveChoiceControlFormSetKind: #radio
		  selected: false
		  scheme: self scheme
]

{ #category : 'forms' }
ModernBluecurveTheme >> radioButtonSelectedFormSet [

	^ ModernCairoStamps
		  bluecurveChoiceControlFormSetKind: #radio
		  selected: true
		  scheme: self scheme
]

{ #category : 'accessing' }
ModernBluecurveTheme >> rebuildPaletteForCurrentScheme [

	| configurator |
	configurator := ModernBluecurveColorConfigurator new
		                scheme: ModernBluecurveScheme current;
		                yourself.
	colorPalette := UIThemePalette new
		                colorConfigurator: configurator;
		                themeSettings: settings;
		                yourself.
	formSets := Dictionary new
]

{ #category : 'accessing' }
ModernBluecurveTheme >> scheme [

	^ ModernBluecurveScheme current
]

{ #category : 'fill-styles-scrollbars' }
ModernBluecurveTheme >> scrollbarMouseOverBarThumbFillStyleFor: aScrollbar [

	^ ModernBluecurveBevelFillStyle scrollbarThumbRole: #hover pressed: false
]

{ #category : 'fill-styles-scrollbars' }
ModernBluecurveTheme >> scrollbarMouseOverThumbFillStyleFor: aScrollbar [

	^ ModernBluecurveBevelFillStyle scrollbarThumbRole: #hover pressed: false
]

{ #category : 'fill-styles-scrollbars' }
ModernBluecurveTheme >> scrollbarNormalThumbFillStyleFor: aScrollbar [

	^ ModernBluecurveBevelFillStyle scrollbarThumbRole: #normal pressed: false
]

{ #category : 'fill-styles-scrollbars' }
ModernBluecurveTheme >> scrollbarPressedThumbFillStyleFor: aScrollbar [

	^ ModernBluecurveBevelFillStyle scrollbarThumbRole: #pressed pressed: true
]

{ #category : 'defaults' }
ModernBluecurveTheme >> scrollbarThickness [
	"Classic 13 px Bluecurve beveled scrollbar slider with diagonal /// grip ridges"

	^ (13 * self displayScaleFactor) rounded max: 11
]

{ #category : 'accessing' }
ModernBluecurveTheme >> shStyleTableName [

	^ #modernBluecurveStyleTable
]

{ #category : 'accessing' }
ModernBluecurveTheme >> stampCacheThemeKey [

	^ self scheme stampCacheThemeKey
]

{ #category : 'colors' }
ModernBluecurveTheme >> subgroupColorFrom: aPaneColor [
	"Notebook / TabGroupMorph stack surface uses @theme_bg_color so the checked folder tab connects seamlessly into its content panel"

	^ self scheme bgColor
]

{ #category : 'forms' }
ModernBluecurveTheme >> switchFormSetSelected: isSelected [

	^ self switchFormSetSelected: isSelected enabled: true
]

{ #category : 'forms' }
ModernBluecurveTheme >> switchFormSetSelected: isSelected enabled: isEnabled [
	"GTK 3/4 Bluecurve rectangular [ I |   ] / [   | o ] beveled switch FormSet"

	^ ModernCairoStamps
		  bluecurveSwitchControlFormSetSelected: isSelected
		  enabled: isEnabled
		  scheme: self scheme
]

{ #category : 'fill-styles' }
ModernBluecurveTheme >> tabLabelNormalFillStyleFor: aTabLabel [

	^ ModernBluecurveBevelFillStyle tabSelected: false
]

{ #category : 'fill-styles' }
ModernBluecurveTheme >> tabLabelSelectedFillStyleFor: aTabLabel [

	^ ModernBluecurveBevelFillStyle tabSelected: true
]

{ #category : 'border-styles' }
ModernBluecurveTheme >> tabPanelBorderStyleFor: aTabGroup [

	^ (ModernThemeChrome tabPanelBorderStyleFor: aTabGroup in: self)
		  baseColor: self scheme darkerBorderColor;
		  color: self scheme darkerBorderColor;
		  drawsAccentUnderline: false;
		  leavesSelectedTabOpen: true;
		  yourself
]

{ #category : 'fill-styles-taskbar' }
ModernBluecurveTheme >> taskbarFillStyleFor: aTaskbar [

	^ SolidFillStyle color: self scheme bgColor
]

{ #category : 'private' }
ModernBluecurveTheme >> taskbarItemBorderStyle [
	"Transparent 2 px inset border so TaskbarItemMorph keeps compact 20 px height inside the 24 px taskbar while innerBounds + clipped row inset keep title text strictly inside the Bluecurve button bevel"

	| w |
	w := (2 * self displayScaleFactor) rounded max: 2.
	^ SimpleBorderStyle new
		  width: w;
		  baseColor: Color transparent;
		  color: Color transparent;
		  yourself
]

{ #category : 'border-styles-taskbar' }
ModernBluecurveTheme >> taskbarItemDisabledBorderStyleFor: aButton [

	^ self taskbarItemBorderStyle
]

{ #category : 'fill-styles-taskbar' }
ModernBluecurveTheme >> taskbarItemDisabledFillStyleFor: aButton [

	^ (ModernBluecurveBevelFillStyle buttonRole: #disabled pressed: false)
		  inset: 1;
		  yourself
]

{ #category : 'border-styles-taskbar' }
ModernBluecurveTheme >> taskbarItemMouseOverBorderStyleFor: aButton [

	^ self taskbarItemBorderStyle
]

{ #category : 'fill-styles-taskbar' }
ModernBluecurveTheme >> taskbarItemMouseOverFillStyleFor: aButton [

	^ (ModernBluecurveBevelFillStyle buttonRole: #hover pressed: false)
		  inset: 1;
		  yourself
]

{ #category : 'border-styles-taskbar' }
ModernBluecurveTheme >> taskbarItemNormalBorderStyleFor: aButton [

	^ self taskbarItemBorderStyle
]

{ #category : 'fill-styles-taskbar' }
ModernBluecurveTheme >> taskbarItemNormalFillStyleFor: aButton [

	^ (ModernBluecurveBevelFillStyle buttonRole: #normal pressed: false)
		  inset: 1;
		  yourself
]

{ #category : 'border-styles-taskbar' }
ModernBluecurveTheme >> taskbarItemPressedBorderStyleFor: aButton [

	^ self taskbarItemBorderStyle
]

{ #category : 'fill-styles-taskbar' }
ModernBluecurveTheme >> taskbarItemPressedFillStyleFor: aButton [

	^ (ModernBluecurveBevelFillStyle buttonRole: #pressed pressed: true)
		  inset: 1;
		  yourself
]

{ #category : 'border-styles-taskbar' }
ModernBluecurveTheme >> taskbarItemSelectedBorderStyleFor: aButton [

	^ self taskbarItemBorderStyle
]

{ #category : 'border-styles-taskbar' }
ModernBluecurveTheme >> taskbarItemSelectedDisabledBorderStyleFor: aButton [

	^ self taskbarItemBorderStyle
]

{ #category : 'fill-styles-taskbar' }
ModernBluecurveTheme >> taskbarItemSelectedDisabledFillStyleFor: aButton [

	^ (ModernBluecurveBevelFillStyle buttonRole: #disabled pressed: true)
		  inset: 1;
		  yourself
]

{ #category : 'fill-styles-taskbar' }
ModernBluecurveTheme >> taskbarItemSelectedFillStyleFor: aButton [

	^ (ModernBluecurveBevelFillStyle buttonRole: #pressed pressed: true)
		  inset: 1;
		  yourself
]

{ #category : 'border-styles-taskbar' }
ModernBluecurveTheme >> taskbarItemSelectedMouseOverBorderStyleFor: aButton [

	^ self taskbarItemBorderStyle
]

{ #category : 'fill-styles-taskbar' }
ModernBluecurveTheme >> taskbarItemSelectedMouseOverFillStyleFor: aButton [

	^ (ModernBluecurveBevelFillStyle buttonRole: #pressed pressed: true)
		  inset: 1;
		  yourself
]

{ #category : 'border-styles-taskbar' }
ModernBluecurveTheme >> taskbarItemSelectedPressedBorderStyleFor: aButton [

	^ self taskbarItemBorderStyle
]

{ #category : 'fill-styles-taskbar' }
ModernBluecurveTheme >> taskbarItemSelectedPressedFillStyleFor: aButton [

	^ (ModernBluecurveBevelFillStyle buttonRole: #pressed pressed: true)
		  inset: 1;
		  yourself
]

{ #category : 'border-styles' }
ModernBluecurveTheme >> textEditorNormalBorderStyleFor: aTextEditor [

	^ SimpleBorderStyle new
		  width: ((1 * self displayScaleFactor) rounded max: 1);
		  baseColor: self scheme borderColor;
		  yourself
]

{ #category : 'border-styles' }
ModernBluecurveTheme >> textFieldNormalBorderStyleFor: aTextField [

	^ SimpleBorderStyle new
		  width: ((1 * self displayScaleFactor) rounded max: 1);
		  baseColor: self scheme borderColor;
		  yourself
]

{ #category : 'testing' }
ModernBluecurveTheme >> usesBeveledFolderTabs [

	^ true
]

{ #category : 'fill-styles' }
ModernBluecurveTheme >> windowActiveLabelFillStyleFor: aWindow [
	"Crisp white bold title text over the striped Bluecurve HeaderBar"

	^ Color white
]

{ #category : 'fill-styles' }
ModernBluecurveTheme >> windowActiveTitleFillStyleFor: aWindow [

	^ ModernBluecurveHeaderBarFillStyle activeForWindow: aWindow
]

{ #category : 'forms' }
ModernBluecurveTheme >> windowCloseFormSet [

	^ ModernCairoStamps
		  bluecurveWindowControlFormSetKind: #close
		  state: #normal
		  scheme: self scheme
]

{ #category : 'forms' }
ModernBluecurveTheme >> windowCloseOverFormSet [

	^ ModernCairoStamps
		  bluecurveWindowControlFormSetKind: #close
		  state: #over
		  scheme: self scheme
]

{ #category : 'forms' }
ModernBluecurveTheme >> windowClosePassiveFormSet [

	^ ModernCairoStamps
		  bluecurveWindowControlFormSetKind: #close
		  state: #passive
		  scheme: self scheme
]

{ #category : 'metrics' }
ModernBluecurveTheme >> windowCornerRadiusFor: aMorph [
	"neeeeow/Bluecurve CSD 7 px window corner radius"

	aMorph isSystemWindow ifTrue: [ ^ 7 ].
	^ 2
]

{ #category : 'fill-styles' }
ModernBluecurveTheme >> windowInactiveFillStyleFor: aWindow [

	^ SolidFillStyle color: self scheme bgColor
]

{ #category : 'fill-styles' }
ModernBluecurveTheme >> windowInactiveLabelFillStyleFor: aWindow [

	^ self scheme insensitiveFgColor
]

{ #category : 'fill-styles' }
ModernBluecurveTheme >> windowInactiveTitleFillStyleFor: aWindow [

	^ ModernBluecurveHeaderBarFillStyle inactive
]

{ #category : 'label-styles' }
ModernBluecurveTheme >> windowLabelForText: aTextOrString [

	| lbl |
	lbl := super windowLabelForText: aTextOrString.
	StandardFonts windowTitleFont ifNotNil: [ :titleFont |
		lbl font: (titleFont emphasized: 1) ].
	lbl color: Color white.
	^ lbl
]

{ #category : 'forms' }
ModernBluecurveTheme >> windowMaximizeFormSet [

	^ ModernCairoStamps
		  bluecurveWindowControlFormSetKind: #maximize
		  state: #normal
		  scheme: self scheme
]

{ #category : 'forms' }
ModernBluecurveTheme >> windowMaximizeOverFormSet [

	^ ModernCairoStamps
		  bluecurveWindowControlFormSetKind: #maximize
		  state: #over
		  scheme: self scheme
]

{ #category : 'forms' }
ModernBluecurveTheme >> windowMaximizePassiveFormSet [

	^ ModernCairoStamps
		  bluecurveWindowControlFormSetKind: #maximize
		  state: #passive
		  scheme: self scheme
]

{ #category : 'forms' }
ModernBluecurveTheme >> windowMenuFormSet [

	^ ModernCairoStamps
		  bluecurveWindowControlFormSetKind: #menu
		  state: #normal
		  scheme: self scheme
]

{ #category : 'forms' }
ModernBluecurveTheme >> windowMenuPassiveFormSet [

	^ ModernCairoStamps
		  bluecurveWindowControlFormSetKind: #menu
		  state: #passive
		  scheme: self scheme
]

{ #category : 'forms' }
ModernBluecurveTheme >> windowMinimizeFormSet [

	^ ModernCairoStamps
		  bluecurveWindowControlFormSetKind: #minimize
		  state: #normal
		  scheme: self scheme
]

{ #category : 'forms' }
ModernBluecurveTheme >> windowMinimizeOverFormSet [

	^ ModernCairoStamps
		  bluecurveWindowControlFormSetKind: #minimize
		  state: #over
		  scheme: self scheme
]

{ #category : 'forms' }
ModernBluecurveTheme >> windowMinimizePassiveFormSet [

	^ ModernCairoStamps
		  bluecurveWindowControlFormSetKind: #minimize
		  state: #passive
		  scheme: self scheme
]
