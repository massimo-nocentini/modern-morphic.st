"
I hold the shared widget chrome and rendering hooks used by both `ModernLightTheme` and `ModernDarkTheme` so that each theme subclasses `PharoLightTheme` / `PharoDarkTheme` cleanly with zero duplicated rendering logic.
"
Class {
	#name : 'ModernThemeChrome',
	#superclass : 'Object',
	#category : 'ModernMorphic-Core',
	#package : 'ModernMorphic-Core'
}

{ #category : 'buttons' }
ModernThemeChrome class >> buttonMouseOverFillStyleFor: aButton in: aTheme [

	| noBorder |
	noBorder := aButton valueOfProperty: #noBorder ifAbsent: [ false ].
	^ ModernRoundedFillStyle
		  buttonFill: aTheme mouseOverColor
		  border: (noBorder
				   ifTrue: [ Color transparent ]
				   ifFalse: [ aTheme borderColor ])
		  width: (noBorder ifTrue: [ 0 ] ifFalse: [ 1 ])
		  radius: 4
]

{ #category : 'buttons' }
ModernThemeChrome class >> buttonNormalFillStyleFor: aButton in: aTheme [

	((aButton valueOfProperty: #noFill ifAbsent: [ false ]) or: [
		 aButton valueOfProperty: #noBorder ifAbsent: [ false ] ]) ifTrue: [
		^ SolidFillStyle color: Color transparent ].
	^ ModernRoundedFillStyle
		  buttonFill: aTheme buttonColor
		  border: aTheme borderColor
		  width: 1
		  radius: 4
]

{ #category : 'buttons' }
ModernThemeChrome class >> buttonSelectedFillStyleFor: aButton in: aTheme [

	^ ModernRoundedFillStyle
		  buttonFill: aTheme lightSelectionColor
		  border: aTheme baseSelectionColor
		  width: 1
		  radius: 4
]

{ #category : 'buttons' }
ModernThemeChrome class >> checkboxSwitchBorderStyleFor: aCheckboxButton [
	"Preserve zero-width border identity so CheckboxButtonMorph>>#borderStyle: does not clamp 28x16 pill switch extent down to min(28,16)=16x16"

	| current |
	current := aCheckboxButton borderStyle.
	(current notNil and: [ current width = 0 ]) ifTrue: [ ^ current ].
	^ self noBorder
]

{ #category : 'buttons' }
ModernThemeChrome class >> checkboxSwitchFillStyleSelected: isSelected style: aStyleSymbol isDark: isDark for: aCheckboxButton [
	"Ensure CheckboxButtonMorph keeps full 28x16 pill switch bounds (overriding CheckboxButtonMorph>>#formSet:'s square min-dimension clamp) so labels sit cleanly to the right with zero overlap"

	| fs |
	fs := ModernCairoStamps
		      switchControlFormSetSelected: isSelected
		      isDark: isDark
		      style: aStyleSymbol.
	(aCheckboxButton notNil and: [ aCheckboxButton extent ~= fs extent ]) ifTrue: [
		aCheckboxButton extent: fs extent ].
	^ (ImageFillStyle formSet: fs) origin: aCheckboxButton topLeft
]

{ #category : 'windows' }
ModernThemeChrome class >> configureWindowBorderFor: aWindow in: aTheme [

	aWindow isEmbedded ifTrue: [
		aWindow borderStyle: self noBorder.
		^ self ].
	aWindow roundedCorners: #( 1 2 3 4 ).
	aWindow borderStyle: (SimpleBorderStyle new
			 color: aTheme borderColor;
			 width: ((1 * aTheme displayScaleFactor) rounded max: 1);
			 yourself)
]

{ #category : 'windows' }
ModernThemeChrome class >> configureWindowDropShadowFor: aWindow in: aTheme [

	aWindow hasDropShadow: false
]

{ #category : 'buttons' }
ModernThemeChrome class >> controlButtonMouseOverFillStyleFor: aButton in: aTheme [

	^ ModernRoundedFillStyle
		  buttonFill: aTheme mouseOverColor
		  border: Color transparent
		  width: 0
		  radius: 3
]

{ #category : 'buttons' }
ModernThemeChrome class >> controlButtonNormalFillStyleFor: aButton in: aTheme [

	^ SolidFillStyle color: Color transparent
]

{ #category : 'buttons' }
ModernThemeChrome class >> controlButtonPressedFillStyleFor: aButton in: aTheme [

	^ ModernRoundedFillStyle
		  buttonFill: aTheme lightSelectionColor
		  border: Color transparent
		  width: 0
		  radius: 3
]

{ #category : 'droplists' }
ModernThemeChrome class >> dropListButtonLabelFor: aDropList in: aTheme [

	| arrowColor arrowSize |
	arrowColor := aTheme isDarkTheme
		              ifTrue: [ Color fromHexString: '9AA5CE' ]
		              ifFalse: [
			              ((aTheme respondsTo: #materialIconsColor)
				               ifTrue: [ aTheme materialIconsColor ]
				               ifFalse: [ nil ]) ifNil: [ Color gray ] ].
	arrowSize := (aDropList buttonWidth - (5 * aTheme displayScaleFactor)) rounded max: 8.
	^ AlphaImageMorph new
		  formSet: (ScrollBarMorph
				   arrowOfDirection: #bottom
				   size: arrowSize
				   color: arrowColor);
		  enabled: aDropList enabled
]

{ #category : 'windows' }
ModernThemeChrome class >> drawWindowDiffuseDropShadowFor: aSystemWindow on: aCanvas in: aTheme [

	ModernCairoStamps
		drawWindowShadowFor: aSystemWindow
		spread: 9
		offsetY: 3
		radius: 6
		maxAlpha: (aTheme isDarkTheme
				 ifTrue: [ 0.42 ]
				 ifFalse: [ 0.16 ])
		on: aCanvas
]

{ #category : 'windows' }
ModernThemeChrome class >> drawWindowInactiveDropShadowFor: aSystemWindow on: aCanvas in: aTheme [

	ModernCairoStamps
		drawWindowShadowFor: aSystemWindow
		spread: 6
		offsetY: 2
		radius: 6
		maxAlpha: (aTheme isDarkTheme
				 ifTrue: [ 0.24 ]
				 ifFalse: [ 0.09 ])
		on: aCanvas
]

{ #category : 'borders' }
ModernThemeChrome class >> hairlineBorderFor: aTheme [

	^ SimpleBorderStyle new
		  width: ((1 * aTheme displayScaleFactor) rounded max: 1);
		  baseColor: aTheme borderColor;
		  yourself
]

{ #category : 'windows' }
ModernThemeChrome class >> modernShadowMarginFor: aWindow in: aTheme [
	"Enclosing integer physical margin (>= 14 * s active shadow pad on left/top/right, plus downward offsetY headroom at bottom)"

	| s |
	s := aTheme displayScaleFactor.
	^ Margin
		  left: (15 * s) ceiling
		  top: (15 * s) ceiling
		  right: (15 * s) ceiling
		  bottom: (17 * s) ceiling
]

{ #category : 'focus' }
ModernThemeChrome class >> newFocusIndicatorMorphFor: aMorph in: aTheme [

	| rounded |
	rounded := (aMorph isKindOf: PluggableButtonMorph) or: [
		           (aMorph class name = #TabLabelMorph) or: [
			           aMorph wantsRoundedCorners ] ].
	^ ModernFocusIndicatorMorph new
		  rounded: rounded;
		  refreshForTarget: aMorph inTheme: aTheme;
		  bounds: aMorph focusBounds;
		  yourself
]

{ #category : 'scrollbars' }
ModernThemeChrome class >> newScrollBarDownButtonFor: aScrollbar in: aTheme [

	^ ModernScrollBarHiddenButtonMorph newBounds:
		  (aTheme scrollBarDownButtonBoundsFor: aScrollbar)
]

{ #category : 'scrollbars' }
ModernThemeChrome class >> newScrollBarUpButtonFor: aScrollbar in: aTheme [

	^ ModernScrollBarHiddenButtonMorph newBounds:
		  (aTheme scrollBarUpButtonBoundsFor: aScrollbar)
]

{ #category : 'borders' }
ModernThemeChrome class >> noBorder [

	^ SimpleBorderStyle new
		  width: 0;
		  baseColor: Color transparent;
		  yourself
]

{ #category : 'scrollbars' }
ModernThemeChrome class >> scrollbarMouseOverBarThumbFillStyleIn: aTheme [

	| color |
	color := aTheme isDarkTheme
		         ifTrue: [ (Color fromHexString: '787C99') alpha: 0.85 ]
		         ifFalse: [ Color gray alpha: 0.78 ].
	^ ModernRoundedFillStyle pillColor: color inset: 1
]

{ #category : 'scrollbars' }
ModernThemeChrome class >> scrollbarMouseOverThumbFillStyleIn: aTheme [

	| color |
	color := aTheme isDarkTheme
		         ifTrue: [ Color fromHexString: '7AA2F7' ]
		         ifFalse: [ Color fromHexString: '666666' ].
	^ ModernRoundedFillStyle pillColor: color inset: 1
]

{ #category : 'scrollbars' }
ModernThemeChrome class >> scrollbarNormalThumbFillStyleIn: aTheme [

	| color |
	color := aTheme isDarkTheme
		         ifTrue: [ (Color fromHexString: '565F89') alpha: 0.72 ]
		         ifFalse: [ Color gray alpha: 0.55 ].
	^ ModernRoundedFillStyle pillColor: color inset: 1
]

{ #category : 'scrollbars' }
ModernThemeChrome class >> scrollbarPressedThumbFillStyleIn: aTheme [

	^ ModernRoundedFillStyle pillColor: aTheme baseSelectionColor inset: 1
]

{ #category : 'scrollbars' }
ModernThemeChrome class >> scrollbarThicknessIn: aTheme [

	^ (8 * aTheme displayScaleFactor) rounded max: 6
]

{ #category : 'tabs' }
ModernThemeChrome class >> tabLabelSelectedBorderStyleIn: aTheme [
	"ModernTabPanelBorderStyle draws the single 2 px active-tab accent inside contentMorph so the label itself stays borderless without doubling to 4 px"

	^ self noBorder
]

{ #category : 'tabs' }
ModernThemeChrome class >> tabPanelBorderStyleFor: aTabGroup in: aTheme [

	^ ModernTabPanelBorderStyle new
		  width: ((1 * aTheme displayScaleFactor) rounded max: 1);
		  baseColor: aTheme borderColor;
		  color: aTheme borderColor;
		  accentColor: aTheme baseSelectionColor;
		  tabSelector: aTabGroup tabSelectorMorph;
		  yourself
]

{ #category : 'taskbar' }
ModernThemeChrome class >> configureTaskbarButton: aButton in: aTaskbar for: aTheme [
	"Give each TaskbarItemMorph balanced desktop proportions (up to 165 x 32 px scaled, adapting smoothly down to 115 px width as window count grows) with left-aligned, vertically centered, cleanly clipped icon + label content"

	| scale barWidth taskCount cellGap avail minW maxW targetW targetH |
	aButton ifNil: [ ^ nil ].
	scale := aTheme displayScaleFactor.
	barWidth := aTaskbar innerBounds width.
	(barWidth < 300 and: [ aTaskbar owner notNil ]) ifTrue: [
		barWidth := (aTaskbar owner width - 4) max: 0 ].
	taskCount := (aTaskbar orderedTasks size max: 1) min:
		             aTaskbar class maximumButtons.
	cellGap := aTaskbar cellInset isPoint
		           ifTrue: [ aTaskbar cellInset x ]
		           ifFalse: [ aTaskbar cellInset ].
	avail := (barWidth - (taskCount * cellGap) - 4) max: 0.
	minW := (115 * scale) rounded.
	maxW := (165 * scale) rounded.
	targetW := avail > 0
		           ifTrue: [ ((avail // taskCount) min: maxW) max: minW ]
		           ifFalse: [ maxW ].
	targetH := aButton height max: ((32 * scale) rounded max: 30).
	aButton
		layoutInset: (aTheme buttonLabelInsetFor: aButton);
		extent: targetW @ targetH;
		clipSubmorphs: true.
	aButton submorphsDo: [ :container |
		container
			layoutInset: (((5 * scale) rounded max: 4) @ ((2 * scale) rounded max: 2));
			hResizing: #spaceFill;
			vResizing: #spaceFill;
			listCentering: #topLeft;
			wrapCentering: #center;
			cellPositioning: #leftCenter;
			clipSubmorphs: true.
		container submorphsDo: [ :row |
			(row isKindOf: PanelMorph) ifTrue: [
				row
					hResizing: #spaceFill;
					vResizing: #spaceFill;
					cellInset: ((6 * scale) rounded max: 5);
					listCentering: #topLeft;
					wrapCentering: #center;
					cellPositioning: #leftCenter;
					clipSubmorphs: true ] ] ].
	^ aButton
]

{ #category : 'taskbar' }
ModernThemeChrome class >> taskbarItemLabelInsetIn: aTheme [

	| scale |
	scale := aTheme displayScaleFactor.
	^ ((6 * scale) rounded max: 5) @ ((3 * scale) rounded max: 2)
]

{ #category : 'buttons' }
ModernThemeChrome class >> normalizeToolbarIconFor: aButton [
	"Center-pad sub-16x16 icons (such as #smallDoIt / #glamorousGo 13x13) on top-icon SpToolbarButtonMorphs onto a 16x16 logical canvas so every toolbar button's icon center and label baseline align cleanly"

	| icon padded |
	aButton class name = #SpToolbarButtonMorph ifFalse: [ ^ self ].
	aButton iconPosition == #top ifFalse: [ ^ self ].
	icon := aButton icon.
	icon ifNil: [ ^ self ].
	padded := self padIcon: icon toMinExtent: 16 @ 16.
	padded == icon ifFalse: [ aButton icon: padded ]
]

{ #category : 'buttons' }
ModernThemeChrome class >> padForm: aForm toExtent: targetExtent [

	| padded offset |
	(aForm width >= targetExtent x and: [ aForm height >= targetExtent y ])
		ifTrue: [ ^ aForm ].
	padded := Form
		          extent: (aForm width max: targetExtent x)
				          @ (aForm height max: targetExtent y)
		          depth: 32.
	offset := (padded width - aForm width) // 2
	          @ ((padded height - aForm height) // 2).
	padded
		copyBits: aForm boundingBox
		from: aForm
		at: offset
		clippingBox: padded boundingBox
		rule: Form over
		fillColor: nil.
	^ padded
]

{ #category : 'buttons' }
ModernThemeChrome class >> padIcon: anIcon toMinExtent: minExtent [

	| targetExtent |
	(anIcon isKindOf: FormSet) ifTrue: [
		| paddedForms |
		(anIcon extent x >= minExtent x and: [ anIcon extent y >= minExtent y ])
			ifTrue: [ ^ anIcon ].
		targetExtent := (anIcon extent x max: minExtent x)
		                @ (anIcon extent y max: minExtent y).
		paddedForms := anIcon forms collect: [ :f |
			               | scale |
			               scale := (f width asFloat / (anIcon extent x max: 1)) max: 1.0.
			               self padForm: f toExtent: (targetExtent * scale) rounded ].
		^ FormSet extent: targetExtent depth: 32 forms: paddedForms ].
	anIcon isForm ifTrue: [
		| padded1x existingFs paddedForms paddedFs |
		(anIcon width >= minExtent x and: [ anIcon height >= minExtent y ])
			ifTrue: [ ^ anIcon ].
		targetExtent := (anIcon width max: minExtent x)
		                @ (anIcon height max: minExtent y).
		padded1x := self padForm: anIcon toExtent: targetExtent.
		existingFs := ModernIconScaleRegistry formSetForForm: anIcon.
		(existingFs notNil and: [ existingFs forms size > 1 ]) ifTrue: [
			paddedForms := existingFs forms collect: [ :f |
				               | scale |
				               scale := (f width asFloat / (anIcon width max: 1)) max: 1.0.
				               self padForm: f toExtent: (targetExtent * scale) rounded ].
			paddedFs := FormSet extent: targetExtent depth: 32 forms: paddedForms.
			ModernIconScaleRegistry registerForm: padded1x formSet: paddedFs ].
		^ padded1x ].
	^ anIcon
]

{ #category : 'taskbar' }
ModernThemeChrome class >> taskbarItemMouseOverBorderStyleIn: aTheme [

	^ BottomBorderStyle new
		  color: (aTheme baseSelectionColor alpha: 0.65);
		  width: ((2 * aTheme displayScaleFactor) rounded max: 2);
		  yourself
]

{ #category : 'taskbar' }
ModernThemeChrome class >> taskbarItemMouseOverFillStyleIn: aTheme [

	^ SolidFillStyle color: aTheme mouseOverColor
]

{ #category : 'taskbar' }
ModernThemeChrome class >> taskbarItemNormalBorderStyleIn: aTheme [

	^ ModernThemeChrome noBorder
]

{ #category : 'taskbar' }
ModernThemeChrome class >> taskbarItemSelectedBorderStyleIn: aTheme [

	^ BottomBorderStyle new
		  color: aTheme baseSelectionColor;
		  width: ((2 * aTheme displayScaleFactor) rounded max: 2);
		  yourself
]

{ #category : 'taskbar' }
ModernThemeChrome class >> taskbarItemSelectedFillStyleIn: aTheme [

	^ SolidFillStyle color: aTheme backgroundColor
]

{ #category : 'windows' }
ModernThemeChrome class >> windowDiffuseDropShadowOffsetRectangleIn: aTheme [

	| s |
	s := aTheme displayScaleFactor.
	^ ((15 * s) ceiling @ (15 * s) ceiling) corner: ((15 * s) ceiling @ (17 * s) ceiling)
]

{ #category : 'windows' }
ModernThemeChrome class >> windowInactiveDropShadowOffsetRectangleIn: aTheme [

	| s |
	s := aTheme displayScaleFactor.
	^ ((10 * s) ceiling @ (8 * s) ceiling) corner: ((10 * s) ceiling @ (12 * s) ceiling)
]

{ #category : 'windows' }
ModernThemeChrome class >> windowPreferredCornerStyleFor: aWindow in: aTheme [

	(aWindow isEmbedded or: [
		 (aWindow respondsTo: #isMaximized) and: [ aWindow isMaximized == true ] ])
		ifTrue: [ ^ #square ].
	^ (aTheme settings preferRoundCorner or: [ aWindow cornerStyle == #rounded ])
		  ifTrue: [ #rounded ]
		  ifFalse: [ #square ]
]
