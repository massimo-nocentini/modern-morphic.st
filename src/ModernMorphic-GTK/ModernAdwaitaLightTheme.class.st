"
I am the GTK4 / GNOME Libadwaita Light `UITheme` of `ModernMorphic` (`feat/gtk-adwaita`):

- Warm GNOME Libadwaita Light palette (`ModernAdwaitaLightColorConfigurator`: `#F7F7F6` window, `#FFFFFF` view/card, `#E2E2E0` desktop backdrop, `#E8E8E6` inactive backdrop, `#E5E5E3` borderless tinted buttons, `#3584E4` Adwaita blue accent, `#242424` / `#5E5C64` typography) and GNOME Builder harmonized `#modernAdwaitaLightStyleTable` Shout syntax highlighting;
- Signature 12 px anti-aliased rounded `SystemWindow` corners with crisp 1 px `#C2C2BF` hairline border (zero outer drop-shadow halo on the margins), `#F1F1F0` / `#E8E8E6` HeaderBar with 1 px bottom hairline separator (`ModernHeaderBarFillStyle`), and circular `#E1E1DF` HeaderBar window control pills;
- Borderless 6 px rounded tinted buttons, 6 px rounded pill active tabs (`AdwTabBar`), GTK4 `28x16` `GtkSwitch` pill toggle switches and filled-dot `#3584E4` radio buttons (both Cairo FFI and pure-Form SDF fallback), 2 px translucent `#3584E4` focus rings, and 7 px quiet overlay pill scrollbars.
"
Class {
	#name : 'ModernAdwaitaLightTheme',
	#superclass : 'ModernLightTheme',
	#category : 'ModernMorphic-GTK',
	#package : 'ModernMorphic-GTK'
}

{ #category : 'accessing' }
ModernAdwaitaLightTheme class >> beCurrent [

	ModernMorphic isActivatingTheme ifTrue: [ ^ super beCurrent ].
	^ ModernMorphic installAdwaitaLight
]

{ #category : 'accessing' }
ModernAdwaitaLightTheme class >> colorConfiguratorClass [

	^ ModernAdwaitaLightColorConfigurator
]

{ #category : 'accessing' }
ModernAdwaitaLightTheme class >> modeSymbol [

	^ #adwaitaLight
]

{ #category : 'accessing' }
ModernAdwaitaLightTheme class >> themeName [

	^ 'Modern Adwaita Light (GTK4)'
]

{ #category : 'fill-styles-buttons' }
ModernAdwaitaLightTheme >> buttonMouseOverFillStyleFor: aButton [

	^ ModernRoundedFillStyle
		  buttonFill: self mouseOverColor
		  border: Color transparent
		  width: 0
		  radius: 6
]

{ #category : 'fill-styles-buttons' }
ModernAdwaitaLightTheme >> buttonNormalFillStyleFor: aButton [

	((aButton valueOfProperty: #noFill ifAbsent: [ false ]) or: [
		 aButton valueOfProperty: #noBorder ifAbsent: [ false ] ]) ifTrue: [
		^ SolidFillStyle color: Color transparent ].
	^ ModernRoundedFillStyle
		  buttonFill: self buttonColor
		  border: Color transparent
		  width: 0
		  radius: 6
]

{ #category : 'fill-styles-buttons' }
ModernAdwaitaLightTheme >> buttonPressedFillStyleFor: aButton [

	^ ModernRoundedFillStyle
		  buttonFill: (Color fromHexString: 'D0D0D0')
		  border: Color transparent
		  width: 0
		  radius: 6
]

{ #category : 'fill-styles-buttons' }
ModernAdwaitaLightTheme >> buttonSelectedFillStyleFor: aButton [

	^ ModernRoundedFillStyle
		  buttonFill: self lightSelectionColor
		  border: self baseSelectionColor
		  width: 1
		  radius: 6
]

{ #category : 'border-styles-buttons' }
ModernAdwaitaLightTheme >> checkboxButtonDisabledBorderStyleFor: aCheckboxButton [

	^ self checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'border-styles-buttons' }
ModernAdwaitaLightTheme >> checkboxButtonNormalBorderStyleFor: aCheckboxButton [

	^ self checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'border-styles-buttons' }
ModernAdwaitaLightTheme >> checkboxButtonSelectedBorderStyleFor: aCheckboxButton [

	^ self checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'border-styles-buttons' }
ModernAdwaitaLightTheme >> checkboxButtonSelectedDisabledBorderStyleFor: aCheckboxButton [

	^ self checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernAdwaitaLightTheme >> checkboxButtonDisabledFillStyleFor: aCheckboxButton [

	^ self checkboxSwitchFillStyleSelected: false for: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernAdwaitaLightTheme >> checkboxButtonNormalFillStyleFor: aCheckboxButton [

	^ self checkboxSwitchFillStyleSelected: false for: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernAdwaitaLightTheme >> checkboxButtonSelectedDisabledFillStyleFor: aCheckboxButton [

	^ self checkboxSwitchFillStyleSelected: true for: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernAdwaitaLightTheme >> checkboxButtonSelectedFillStyleFor: aCheckboxButton [

	^ self checkboxSwitchFillStyleSelected: true for: aCheckboxButton
]

{ #category : 'private' }
ModernAdwaitaLightTheme >> checkboxSwitchFillStyleSelected: isSelected for: aCheckboxButton [
	"Ensure CheckboxButtonMorph keeps full 28x16 GtkSwitch pill bounds (overriding CheckboxButtonMorph>>#formSet:'s square min-dimension clamp) so labels sit cleanly to the right with zero overlap"

	| fs |
	fs := ModernCairoStamps switchControlFormSetSelected: isSelected isDark: false.
	(aCheckboxButton notNil and: [ aCheckboxButton extent ~= fs extent ]) ifTrue: [
		aCheckboxButton extent: fs extent ].
	^ (ImageFillStyle formSet: fs) origin: aCheckboxButton topLeft
]

{ #category : 'private' }
ModernAdwaitaLightTheme >> checkboxSwitchBorderStyleFor: aCheckboxButton [
	"Preserve zero-width border identity so CheckboxButtonMorph>>#borderStyle: does not clamp 28x16 GtkSwitch extent down to min(28,16)=16x16"

	| current |
	current := aCheckboxButton borderStyle.
	(current notNil and: [ current width = 0 ]) ifTrue: [ ^ current ].
	^ ModernThemeChrome noBorder
]

{ #category : 'forms' }
ModernAdwaitaLightTheme >> checkboxMarkerForm [
	"28x16 transparent marker so CheckboxButtonMorph auto-sizes to GTK4 GtkSwitch pill proportions"

	^ ModernCairoStamps emptySwitchMarkerForm
]

{ #category : 'forms' }
ModernAdwaitaLightTheme >> checkboxSelectedFormSet [
	"GTK4 / Libadwaita pill toggle switch (ON: #3584E4 capsule + white knob on right)"

	^ ModernCairoStamps switchControlFormSetSelected: true isDark: false
]

{ #category : 'forms' }
ModernAdwaitaLightTheme >> checkboxUnselectedFormSet [
	"GTK4 / Libadwaita pill toggle switch (OFF: #CECECC capsule + white knob on left)"

	^ ModernCairoStamps switchControlFormSetSelected: false isDark: false
]

{ #category : 'defaults' }
ModernAdwaitaLightTheme >> configureWindowBorderFor: aWindow [

	aWindow isEmbedded ifTrue: [
		aWindow borderStyle: ModernThemeChrome noBorder.
		^ self ].
	aWindow roundedCorners: #( 1 2 3 4 ).
	aWindow borderStyle: (SimpleBorderStyle new
			 color: (Color fromHexString: 'C2C2BF');
			 width: ((1 * self displayScaleFactor) rounded max: 1);
			 yourself)
]

{ #category : 'defaults' }
ModernAdwaitaLightTheme >> configureWindowDropShadowFor: aWindow [

	aWindow hasDropShadow: false
]

{ #category : 'fill-styles-buttons' }
ModernAdwaitaLightTheme >> controlButtonMouseOverFillStyleFor: aButton [

	^ ModernRoundedFillStyle
		  buttonFill: self buttonColor
		  border: Color transparent
		  width: 0
		  radius: 6
]

{ #category : 'fill-styles-buttons' }
ModernAdwaitaLightTheme >> controlButtonPressedFillStyleFor: aButton [

	^ ModernRoundedFillStyle
		  buttonFill: self mouseOverColor
		  border: Color transparent
		  width: 0
		  radius: 6
]

{ #category : 'metrics' }
ModernAdwaitaLightTheme >> controlCornerRadius [

	^ 6
]

{ #category : 'focus' }
ModernAdwaitaLightTheme >> focusRingColorFor: aMorph [

	^ (Color fromHexString: '3584E4') alpha: 0.65
]

{ #category : 'focus' }
ModernAdwaitaLightTheme >> focusRingWidth [

	^ 2
]

{ #category : 'testing' }
ModernAdwaitaLightTheme >> isAdwaitaTheme [

	^ true
]

{ #category : 'accessing' }
ModernAdwaitaLightTheme >> materialIconsColor [
	"Warm GNOME symbolic ink"

	^ Color fromHexString: '4A4A4F'
]

{ #category : 'accessing' }
ModernAdwaitaLightTheme >> pillTabCornerRadius [

	^ 6
]

{ #category : 'accessing' }
ModernAdwaitaLightTheme >> pillTabFillColor [

	^ Color fromHexString: 'E6E6E6'
]

{ #category : 'testing' }
ModernAdwaitaLightTheme >> usesPillTabs [

	^ true
]

{ #category : 'forms' }
ModernAdwaitaLightTheme >> radioButtonFormSet [

	^ ModernCairoStamps
		  choiceControlFormSetKind: #radio
		  selected: false
		  isDark: false
		  style: #adwaita
]

{ #category : 'forms' }
ModernAdwaitaLightTheme >> radioButtonSelectedFormSet [

	^ ModernCairoStamps
		  choiceControlFormSetKind: #radio
		  selected: true
		  isDark: false
		  style: #adwaita
]

{ #category : 'fill-styles-scrollbars' }
ModernAdwaitaLightTheme >> scrollbarMouseOverBarThumbFillStyleFor: aScrollbar [

	^ ModernRoundedFillStyle
		  pillColor: ((Color fromHexString: '5E5C64') alpha: 0.68)
		  inset: 1
]

{ #category : 'fill-styles-scrollbars' }
ModernAdwaitaLightTheme >> scrollbarMouseOverThumbFillStyleFor: aScrollbar [

	^ ModernRoundedFillStyle
		  pillColor: ((Color fromHexString: '3D3846') alpha: 0.80)
		  inset: 1
]

{ #category : 'fill-styles-scrollbars' }
ModernAdwaitaLightTheme >> scrollbarNormalThumbFillStyleFor: aScrollbar [

	^ ModernRoundedFillStyle
		  pillColor: ((Color fromHexString: '9A9996') alpha: 0.50)
		  inset: 1
]

{ #category : 'defaults' }
ModernAdwaitaLightTheme >> scrollbarThickness [

	^ (7 * self displayScaleFactor) rounded max: 6
]

{ #category : 'accessing' }
ModernAdwaitaLightTheme >> shStyleTableName [

	^ #modernAdwaitaLightStyleTable
]

{ #category : 'fill-styles' }
ModernAdwaitaLightTheme >> tabLabelSelectedFillStyleFor: aTabLabel [
	"Libadwaita AdwTabBar rounded pill active tab"

	^ (ModernRoundedFillStyle
		   buttonFill: (Color fromHexString: 'E6E6E6')
		   border: Color transparent
		   width: 0
		   radius: 6)
		  inset: 2;
		  yourself
]

{ #category : 'border-styles' }
ModernAdwaitaLightTheme >> tabPanelBorderStyleFor: aTabGroup [

	^ (ModernThemeChrome tabPanelBorderStyleFor: aTabGroup in: self)
		  drawsAccentUnderline: false;
		  yourself
]

{ #category : 'border-styles-taskbar' }
ModernAdwaitaLightTheme >> taskbarItemMouseOverBorderStyleFor: aButton [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-taskbar' }
ModernAdwaitaLightTheme >> taskbarItemMouseOverFillStyleFor: aButton [

	^ (ModernRoundedFillStyle
		   buttonFill: (Color fromHexString: 'EAEAEA')
		   border: Color transparent
		   width: 0
		   radius: 6)
		  inset: 2;
		  yourself
]

{ #category : 'border-styles-taskbar' }
ModernAdwaitaLightTheme >> taskbarItemSelectedBorderStyleFor: aButton [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-taskbar' }
ModernAdwaitaLightTheme >> taskbarItemSelectedFillStyleFor: aButton [

	^ (ModernRoundedFillStyle
		   buttonFill: (Color fromHexString: 'DFDFDF')
		   border: Color transparent
		   width: 0
		   radius: 6)
		  inset: 2;
		  yourself
]

{ #category : 'forms' }
ModernAdwaitaLightTheme >> windowCloseFormSet [

	^ ModernCairoStamps
		  windowControlFormSetKind: #close
		  state: #normal
		  isDark: false
		  style: #adwaita
]

{ #category : 'forms' }
ModernAdwaitaLightTheme >> windowCloseOverFormSet [

	^ ModernCairoStamps
		  windowControlFormSetKind: #close
		  state: #over
		  isDark: false
		  style: #adwaita
]

{ #category : 'forms' }
ModernAdwaitaLightTheme >> windowClosePassiveFormSet [

	^ ModernCairoStamps
		  windowControlFormSetKind: #close
		  state: #passive
		  isDark: false
		  style: #adwaita
]

{ #category : 'metrics' }
ModernAdwaitaLightTheme >> windowCornerRadiusFor: aMorph [

	aMorph isSystemWindow ifTrue: [ ^ 12 ].
	^ 6
]

{ #category : 'fill-styles' }
ModernAdwaitaLightTheme >> windowActiveTitleFillStyleFor: aWindow [
	"Strong GTK4 / Libadwaita AdwHeaderBar surface with crisp 1 px bottom hairline separator"

	^ ModernHeaderBarFillStyle
		  color: (Color fromHexString: 'F1F1F0')
		  bottomSeparator: (Color fromHexString: 'CECECB')
]

{ #category : 'border-styles' }
ModernAdwaitaLightTheme >> textFieldNormalBorderStyleFor: aTextField [

	^ SimpleBorderStyle new
		  width: ((1 * self displayScaleFactor) rounded max: 1);
		  baseColor: (Color fromHexString: 'CCCCCC');
		  yourself
]

{ #category : 'fill-styles' }
ModernAdwaitaLightTheme >> windowInactiveFillStyleFor: aWindow [
	"Libadwaita :backdrop inactive window tone"

	^ SolidFillStyle color: (Color fromHexString: 'ECECEA')
]

{ #category : 'fill-styles' }
ModernAdwaitaLightTheme >> windowInactiveTitleFillStyleFor: aWindow [
	"Libadwaita :backdrop HeaderBar surface with subtle bottom hairline separator"

	^ ModernHeaderBarFillStyle
		  color: (Color fromHexString: 'E8E8E6')
		  bottomSeparator: (Color fromHexString: 'D6D6D3')
]

{ #category : 'label-styles' }
ModernAdwaitaLightTheme >> windowLabelForText: aTextOrString [
	"Libadwaita bold HeaderBar window title"

	| lbl |
	lbl := super windowLabelForText: aTextOrString.
	[ lbl font: (StandardFonts windowTitleFont emphasized: 1) ]
		on: Error
		do: [ :e |  ].
	^ lbl
]

{ #category : 'forms' }
ModernAdwaitaLightTheme >> windowMaximizeFormSet [

	^ ModernCairoStamps
		  windowControlFormSetKind: #maximize
		  state: #normal
		  isDark: false
		  style: #adwaita
]

{ #category : 'forms' }
ModernAdwaitaLightTheme >> windowMaximizeOverFormSet [

	^ ModernCairoStamps
		  windowControlFormSetKind: #maximize
		  state: #over
		  isDark: false
		  style: #adwaita
]

{ #category : 'forms' }
ModernAdwaitaLightTheme >> windowMaximizePassiveFormSet [

	^ ModernCairoStamps
		  windowControlFormSetKind: #maximize
		  state: #passive
		  isDark: false
		  style: #adwaita
]

{ #category : 'forms' }
ModernAdwaitaLightTheme >> windowMenuFormSet [

	^ ModernCairoStamps
		  windowControlFormSetKind: #menu
		  state: #normal
		  isDark: false
		  style: #adwaita
]

{ #category : 'forms' }
ModernAdwaitaLightTheme >> windowMenuPassiveFormSet [

	^ ModernCairoStamps
		  windowControlFormSetKind: #menu
		  state: #passive
		  isDark: false
		  style: #adwaita
]

{ #category : 'forms' }
ModernAdwaitaLightTheme >> windowMinimizeFormSet [

	^ ModernCairoStamps
		  windowControlFormSetKind: #minimize
		  state: #normal
		  isDark: false
		  style: #adwaita
]

{ #category : 'forms' }
ModernAdwaitaLightTheme >> windowMinimizeOverFormSet [

	^ ModernCairoStamps
		  windowControlFormSetKind: #minimize
		  state: #over
		  isDark: false
		  style: #adwaita
]

{ #category : 'forms' }
ModernAdwaitaLightTheme >> windowMinimizePassiveFormSet [

	^ ModernCairoStamps
		  windowControlFormSetKind: #minimize
		  state: #passive
		  isDark: false
		  style: #adwaita
]
