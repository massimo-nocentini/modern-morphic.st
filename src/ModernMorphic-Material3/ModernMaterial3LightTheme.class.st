"
I am the Google Material 3 Light `UITheme` of `ModernMorphic` (package `ModernMorphic-Material3`):

- Authentic Material 3 HCT tonal surface ladder (`ModernMaterial3LightColorConfigurator`: `#FFFFFF` view/card, `#F3F6FC` Surface Container Low window & Top App Bar, `#EAEFF8` inactive backdrop, `#E7ECF4` desktop canvas, `#0B57D0` Google Blue primary, `#D3E3FD` Primary/Secondary Container pills, `#1F1F1F` / `#444746` typography) and Google Material 3 `#modernMaterial3LightStyleTable` Shout syntax highlighting;
- 16 px anti-aliased rounded `SystemWindow` corners framed by a crisp 1 px `#C4C7C5` Outline Variant border with zero outer drop shadows or margin halos (`hasDropShadow: false` — pure M3 tonal surface elevation);
- Full-pill (14 px radius) Filled Tonal buttons (`#E3EAF6` -> `#D3E3FD` hover -> `#C2D8FB` pressed), Material 3 Top App Bar with 1 px hairline separator (`ModernHeaderBarFillStyle`), circular tonal icon-button window controls (`style: #material3`), signature Material 3 Switch (outlined `#747775` OFF track with smaller thumb; `#0B57D0` ON track with large white thumb + inner checkmark), M3 ring-and-dot radio buttons, 3 px inset primary tab indicator bars, and Google Sans / Google Sans Code typography when `FontsST-GoogleSans` is loaded.
"
Class {
	#name : 'ModernMaterial3LightTheme',
	#superclass : 'ModernLightTheme',
	#category : 'ModernMorphic-Material3',
	#package : 'ModernMorphic-Material3'
}

{ #category : 'accessing' }
ModernMaterial3LightTheme class >> beCurrent [

	ModernMorphic isActivatingTheme ifTrue: [ ^ super beCurrent ].
	^ ModernMorphic installMaterial3Light
]

{ #category : 'accessing' }
ModernMaterial3LightTheme class >> colorConfiguratorClass [

	^ ModernMaterial3LightColorConfigurator
]

{ #category : 'accessing' }
ModernMaterial3LightTheme class >> modeSymbol [

	^ #material3Light
]

{ #category : 'accessing' }
ModernMaterial3LightTheme class >> themeName [

	^ 'Modern Material 3 Light (Google)'
]

{ #category : 'accessing' }
ModernMaterial3LightTheme >> activeTabIndicatorHeight [
	"Material 3 3 px Primary tab indicator bar"

	^ 3
]

{ #category : 'accessing' }
ModernMaterial3LightTheme >> activeTabIndicatorInset [
	"Material 3 inset primary tab indicator bar"

	^ 8
]

{ #category : 'fill-styles-buttons' }
ModernMaterial3LightTheme >> buttonMouseOverFillStyleFor: aButton [

	^ ModernRoundedFillStyle
		  buttonFill: self mouseOverColor
		  border: Color transparent
		  width: 0
		  radius: 14
]

{ #category : 'fill-styles-buttons' }
ModernMaterial3LightTheme >> buttonNormalFillStyleFor: aButton [
	"Material 3 Filled Tonal full-pill button"

	((aButton valueOfProperty: #noFill ifAbsent: [ false ]) or: [
		 aButton valueOfProperty: #noBorder ifAbsent: [ false ] ]) ifTrue: [
		^ SolidFillStyle color: Color transparent ].
	^ ModernRoundedFillStyle
		  buttonFill: self buttonColor
		  border: Color transparent
		  width: 0
		  radius: 14
]

{ #category : 'fill-styles-buttons' }
ModernMaterial3LightTheme >> buttonPressedFillStyleFor: aButton [

	^ ModernRoundedFillStyle
		  buttonFill: (Color fromHexString: 'C2D8FB')
		  border: Color transparent
		  width: 0
		  radius: 14
]

{ #category : 'fill-styles-buttons' }
ModernMaterial3LightTheme >> buttonSelectedFillStyleFor: aButton [

	^ ModernRoundedFillStyle
		  buttonFill: self lightSelectionColor
		  border: self baseSelectionColor
		  width: 1
		  radius: 14
]

{ #category : 'border-styles-buttons' }
ModernMaterial3LightTheme >> checkboxButtonDisabledBorderStyleFor: aCheckboxButton [

	^ self checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'border-styles-buttons' }
ModernMaterial3LightTheme >> checkboxButtonNormalBorderStyleFor: aCheckboxButton [

	^ self checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'border-styles-buttons' }
ModernMaterial3LightTheme >> checkboxButtonSelectedBorderStyleFor: aCheckboxButton [

	^ self checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'border-styles-buttons' }
ModernMaterial3LightTheme >> checkboxButtonSelectedDisabledBorderStyleFor: aCheckboxButton [

	^ self checkboxSwitchBorderStyleFor: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernMaterial3LightTheme >> checkboxButtonDisabledFillStyleFor: aCheckboxButton [

	^ self checkboxSwitchFillStyleSelected: false for: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernMaterial3LightTheme >> checkboxButtonNormalFillStyleFor: aCheckboxButton [

	^ self checkboxSwitchFillStyleSelected: false for: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernMaterial3LightTheme >> checkboxButtonSelectedDisabledFillStyleFor: aCheckboxButton [

	^ self checkboxSwitchFillStyleSelected: true for: aCheckboxButton
]

{ #category : 'fill-styles-buttons' }
ModernMaterial3LightTheme >> checkboxButtonSelectedFillStyleFor: aCheckboxButton [

	^ self checkboxSwitchFillStyleSelected: true for: aCheckboxButton
]

{ #category : 'forms' }
ModernMaterial3LightTheme >> checkboxMarkerForm [
	"28x16 transparent marker so CheckboxButtonMorph auto-sizes to Material 3 Switch proportions"

	^ ModernCairoStamps emptySwitchMarkerForm
]

{ #category : 'forms' }
ModernMaterial3LightTheme >> checkboxSelectedFormSet [
	"Material 3 Switch ON (#0B57D0 track + large white thumb with inner checkmark)"

	^ ModernCairoStamps
		  switchControlFormSetSelected: true
		  isDark: false
		  style: #material3
]

{ #category : 'private' }
ModernMaterial3LightTheme >> checkboxSwitchBorderStyleFor: aCheckboxButton [

	| current |
	current := aCheckboxButton borderStyle.
	(current notNil and: [ current width = 0 ]) ifTrue: [ ^ current ].
	^ ModernThemeChrome noBorder
]

{ #category : 'private' }
ModernMaterial3LightTheme >> checkboxSwitchFillStyleSelected: isSelected for: aCheckboxButton [

	| fs |
	fs := ModernCairoStamps
		      switchControlFormSetSelected: isSelected
		      isDark: false
		      style: #material3.
	(aCheckboxButton notNil and: [ aCheckboxButton extent ~= fs extent ]) ifTrue: [
		aCheckboxButton extent: fs extent ].
	^ (ImageFillStyle formSet: fs) origin: aCheckboxButton topLeft
]

{ #category : 'forms' }
ModernMaterial3LightTheme >> checkboxUnselectedFormSet [
	"Material 3 Switch OFF (#E1E3E1 track + 1.5 px #747775 outline + smaller #747775 thumb)"

	^ ModernCairoStamps
		  switchControlFormSetSelected: false
		  isDark: false
		  style: #material3
]

{ #category : 'defaults' }
ModernMaterial3LightTheme >> configureWindowBorderFor: aWindow [

	aWindow isEmbedded ifTrue: [
		aWindow borderStyle: ModernThemeChrome noBorder.
		^ self ].
	aWindow roundedCorners: #( 1 2 3 4 ).
	aWindow borderStyle: (SimpleBorderStyle new
			 color: (Color fromHexString: 'C4C7C5');
			 width: ((1 * self displayScaleFactor) rounded max: 1);
			 yourself)
]

{ #category : 'defaults' }
ModernMaterial3LightTheme >> configureWindowDropShadowFor: aWindow [
	"Material 3 tonal surface elevation with zero outer drop shadow or margin halo"

	aWindow hasDropShadow: false
]

{ #category : 'fill-styles-buttons' }
ModernMaterial3LightTheme >> controlButtonMouseOverFillStyleFor: aButton [

	^ ModernRoundedFillStyle
		  buttonFill: self mouseOverColor
		  border: Color transparent
		  width: 0
		  radius: 12
]

{ #category : 'fill-styles-buttons' }
ModernMaterial3LightTheme >> controlButtonPressedFillStyleFor: aButton [

	^ ModernRoundedFillStyle
		  buttonFill: (Color fromHexString: 'C2D8FB')
		  border: Color transparent
		  width: 0
		  radius: 12
]

{ #category : 'metrics' }
ModernMaterial3LightTheme >> controlCornerRadius [

	^ 12
]

{ #category : 'focus' }
ModernMaterial3LightTheme >> focusRingColorFor: aMorph [

	^ (Color fromHexString: '0B57D0') alpha: 0.70
]

{ #category : 'focus' }
ModernMaterial3LightTheme >> focusRingWidth [

	^ 2
]

{ #category : 'testing' }
ModernMaterial3LightTheme >> isMaterial3Theme [

	^ true
]

{ #category : 'accessing' }
ModernMaterial3LightTheme >> materialIconsColor [
	"Material 3 On-Surface Variant ink"

	^ Color fromHexString: '444746'
]

{ #category : 'accessing' }
ModernMaterial3LightTheme >> preferredFontSetNames [
	"Pair Material 3 with Google Sans / Google Sans Code when FontsST-GoogleSans is loaded, falling back to Noto Sans"

	^ #( #GoogleSans #GoogleSansFonts #NotoSansFonts )
]

{ #category : 'forms' }
ModernMaterial3LightTheme >> radioButtonFormSet [

	^ ModernCairoStamps
		  choiceControlFormSetKind: #radio
		  selected: false
		  isDark: false
		  style: #material3
]

{ #category : 'forms' }
ModernMaterial3LightTheme >> radioButtonSelectedFormSet [

	^ ModernCairoStamps
		  choiceControlFormSetKind: #radio
		  selected: true
		  isDark: false
		  style: #material3
]

{ #category : 'fill-styles-scrollbars' }
ModernMaterial3LightTheme >> scrollbarMouseOverBarThumbFillStyleFor: aScrollbar [

	^ ModernRoundedFillStyle
		  pillColor: ((Color fromHexString: '444746') alpha: 0.68)
		  inset: 1
]

{ #category : 'fill-styles-scrollbars' }
ModernMaterial3LightTheme >> scrollbarMouseOverThumbFillStyleFor: aScrollbar [

	^ ModernRoundedFillStyle
		  pillColor: ((Color fromHexString: '0B57D0') alpha: 0.80)
		  inset: 1
]

{ #category : 'fill-styles-scrollbars' }
ModernMaterial3LightTheme >> scrollbarNormalThumbFillStyleFor: aScrollbar [

	^ ModernRoundedFillStyle
		  pillColor: ((Color fromHexString: '747775') alpha: 0.45)
		  inset: 1
]

{ #category : 'defaults' }
ModernMaterial3LightTheme >> scrollbarThickness [

	^ (7 * self displayScaleFactor) rounded max: 6
]

{ #category : 'accessing' }
ModernMaterial3LightTheme >> shStyleTableName [

	^ #modernMaterial3LightStyleTable
]

{ #category : 'fill-styles' }
ModernMaterial3LightTheme >> tabLabelSelectedFillStyleFor: aTabLabel [
	"Subtle Material 3 tonal active tab wash above the 3 px #0B57D0 primary indicator"

	^ (ModernRoundedFillStyle
		   buttonFill: (Color fromHexString: 'E8F0FE')
		   border: Color transparent
		   width: 0
		   radius: 8)
		  inset: 2;
		  yourself
]

{ #category : 'border-styles' }
ModernMaterial3LightTheme >> tabPanelBorderStyleFor: aTabGroup [

	^ (ModernThemeChrome tabPanelBorderStyleFor: aTabGroup in: self)
		  drawsAccentUnderline: true;
		  accentHeight: self activeTabIndicatorHeight;
		  accentInset: self activeTabIndicatorInset;
		  yourself
]

{ #category : 'border-styles-taskbar' }
ModernMaterial3LightTheme >> taskbarItemMouseOverBorderStyleFor: aButton [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-taskbar' }
ModernMaterial3LightTheme >> taskbarItemMouseOverFillStyleFor: aButton [
	"Material 3 navigation-bar hover pill"

	^ (ModernRoundedFillStyle
		   buttonFill: (Color fromHexString: 'E3EAF6')
		   border: Color transparent
		   width: 0
		   radius: 12)
		  inset: 2;
		  yourself
]

{ #category : 'border-styles-taskbar' }
ModernMaterial3LightTheme >> taskbarItemSelectedBorderStyleFor: aButton [

	^ ModernThemeChrome noBorder
]

{ #category : 'fill-styles-taskbar' }
ModernMaterial3LightTheme >> taskbarItemSelectedFillStyleFor: aButton [
	"Material 3 Secondary Container active navigation pill"

	^ (ModernRoundedFillStyle
		   buttonFill: (Color fromHexString: 'D3E3FD')
		   border: Color transparent
		   width: 0
		   radius: 12)
		  inset: 2;
		  yourself
]

{ #category : 'border-styles' }
ModernMaterial3LightTheme >> textFieldNormalBorderStyleFor: aTextField [
	"Material 3 OutlinedTextField 1 px Outline Variant border"

	^ SimpleBorderStyle new
		  width: ((1 * self displayScaleFactor) rounded max: 1);
		  baseColor: (Color fromHexString: '747775');
		  yourself
]

{ #category : 'fill-styles' }
ModernMaterial3LightTheme >> windowActiveTitleFillStyleFor: aWindow [
	"Material 3 Top App Bar surface (Surface Container Low + 1 px Outline Variant hairline)"

	^ ModernHeaderBarFillStyle
		  color: (Color fromHexString: 'F3F6FC')
		  bottomSeparator: (Color fromHexString: 'D3DBE8')
]

{ #category : 'forms' }
ModernMaterial3LightTheme >> windowCloseFormSet [

	^ ModernCairoStamps
		  windowControlFormSetKind: #close
		  state: #normal
		  isDark: false
		  style: #material3
]

{ #category : 'forms' }
ModernMaterial3LightTheme >> windowCloseOverFormSet [

	^ ModernCairoStamps
		  windowControlFormSetKind: #close
		  state: #over
		  isDark: false
		  style: #material3
]

{ #category : 'forms' }
ModernMaterial3LightTheme >> windowClosePassiveFormSet [

	^ ModernCairoStamps
		  windowControlFormSetKind: #close
		  state: #passive
		  isDark: false
		  style: #material3
]

{ #category : 'metrics' }
ModernMaterial3LightTheme >> windowCornerRadiusFor: aMorph [
	"Material 3 Extra-Large 16 px window radius, Medium 8 px sub-card radius"

	aMorph isSystemWindow ifTrue: [ ^ 16 ].
	^ 8
]

{ #category : 'fill-styles' }
ModernMaterial3LightTheme >> windowInactiveFillStyleFor: aWindow [

	^ SolidFillStyle color: (Color fromHexString: 'EAEFF8')
]

{ #category : 'fill-styles' }
ModernMaterial3LightTheme >> windowInactiveTitleFillStyleFor: aWindow [

	^ ModernHeaderBarFillStyle
		  color: (Color fromHexString: 'EAEFF8')
		  bottomSeparator: (Color fromHexString: 'DCE2EC')
]

{ #category : 'label-styles' }
ModernMaterial3LightTheme >> windowLabelForText: aTextOrString [
	"Material 3 bold Top App Bar window title"

	| lbl |
	lbl := super windowLabelForText: aTextOrString.
	[ lbl font: (StandardFonts windowTitleFont emphasized: 1) ]
		on: Error
		do: [ :e |  ].
	^ lbl
]

{ #category : 'forms' }
ModernMaterial3LightTheme >> windowMaximizeFormSet [

	^ ModernCairoStamps
		  windowControlFormSetKind: #maximize
		  state: #normal
		  isDark: false
		  style: #material3
]

{ #category : 'forms' }
ModernMaterial3LightTheme >> windowMaximizeOverFormSet [

	^ ModernCairoStamps
		  windowControlFormSetKind: #maximize
		  state: #over
		  isDark: false
		  style: #material3
]

{ #category : 'forms' }
ModernMaterial3LightTheme >> windowMaximizePassiveFormSet [

	^ ModernCairoStamps
		  windowControlFormSetKind: #maximize
		  state: #passive
		  isDark: false
		  style: #material3
]

{ #category : 'forms' }
ModernMaterial3LightTheme >> windowMenuFormSet [

	^ ModernCairoStamps
		  windowControlFormSetKind: #menu
		  state: #normal
		  isDark: false
		  style: #material3
]

{ #category : 'forms' }
ModernMaterial3LightTheme >> windowMenuPassiveFormSet [

	^ ModernCairoStamps
		  windowControlFormSetKind: #menu
		  state: #passive
		  isDark: false
		  style: #material3
]

{ #category : 'forms' }
ModernMaterial3LightTheme >> windowMinimizeFormSet [

	^ ModernCairoStamps
		  windowControlFormSetKind: #minimize
		  state: #normal
		  isDark: false
		  style: #material3
]

{ #category : 'forms' }
ModernMaterial3LightTheme >> windowMinimizeOverFormSet [

	^ ModernCairoStamps
		  windowControlFormSetKind: #minimize
		  state: #over
		  isDark: false
		  style: #material3
]

{ #category : 'forms' }
ModernMaterial3LightTheme >> windowMinimizePassiveFormSet [

	^ ModernCairoStamps
		  windowControlFormSetKind: #minimize
		  state: #passive
		  isDark: false
		  style: #material3
]
