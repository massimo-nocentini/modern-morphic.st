Extension { #name : 'ModernCairoStamps' }

{ #category : '*ModernMorphic-Catppuccin' }
ModernCairoStamps class >> catppuccinChoiceControlFormSetKind: kind selected: isSelected flavor: aFlavor [
	"Answer a cached multi-scale FormSet (16..40 px) for Catppuccin checkboxes and radio buttons across all 4 flavors and 14 dynamic accents"

	| f key accent bg border checkFg |
	f := aFlavor ifNil: [ ModernCatppuccinPalette mocha ].
	key := {
		       #catppuccinChoiceControlFormSet.
		       100.
		       { kind. isSelected }.
		       f stampCacheThemeKey.
		       self currentThemeKey }.
	accent := f currentAccentColor.
	bg := f base.
	border := f overlay1.
	checkFg := f isDark
		           ifTrue: [ f crust ]
		           ifFalse: [ Color white ].
	^ self atKey: key ifAbsentPut: [
		  | forms |
		  forms := #( 16 20 24 32 40 ) collect: [ :px |
			           self
				           renderChoiceControlKind: kind
				           selected: isSelected
				           size: px
				           accent: accent
				           background: bg
				           border: border
				           checkForeground: checkFg
				           boxRadiusRatio: 0.22
				           borderWidthRatio: 0.09
				           filledRadio: false ].
		  FormSet extent: 16 @ 16 depth: 32 forms: forms ]
]

{ #category : '*ModernMorphic-Catppuccin' }
ModernCairoStamps class >> catppuccinSwitchControlFormSetSelected: isSelected flavor: aFlavor [
	"Answer a cached multi-scale FormSet (28x16 @ 1x .. 70x40 @ 2.5x) for Catppuccin 28x16 pill toggle switches across all 4 flavors and 14 dynamic accents"

	| f key trackBg trackBorder knob pal |
	f := aFlavor ifNil: [ ModernCatppuccinPalette mocha ].
	key := {
		       #catppuccinSwitchControlFormSet.
		       100.
		       isSelected.
		       f stampCacheThemeKey.
		       self currentThemeKey }.
	trackBg := isSelected
		           ifTrue: [ f currentAccentColor ]
		           ifFalse: [
			           f isDark
				           ifTrue: [ f surface1 ]
				           ifFalse: [ f surface0 ] ].
	trackBorder := isSelected
		               ifTrue: [ Color transparent ]
		               ifFalse: [ f overlay0 ].
	knob := f isDark
		        ifTrue: [
			        isSelected
				        ifTrue: [ f crust ]
				        ifFalse: [ f text ] ]
		        ifFalse: [ Color white ].
	pal := { trackBg. trackBorder. knob. Color transparent. 0.18. 0.07. 0.76 }.
	^ self atKey: key ifAbsentPut: [
		  | forms |
		  forms := #( 1 1.25 1.5 2 2.5 ) collect: [ :s |
			           self
				           renderSwitchControlSelected: isSelected
				           width: (28 * s) rounded
				           height: (16 * s) rounded
				           palette: pal
				           drawCheckmark: false ].
		  FormSet extent: 28 @ 16 depth: 32 forms: forms ]
]

{ #category : '*ModernMorphic-Catppuccin' }
ModernCairoStamps class >> catppuccinWindowControlFormSetKind: kind state: state flavor: aFlavor [
	"Answer a cached multi-scale FormSet (16..40 px) for Catppuccin HeaderBar window controls across all 4 flavors"

	| f key bg fg |
	f := aFlavor ifNil: [ ModernCatppuccinPalette mocha ].
	key := {
		       #catppuccinWindowControlFormSet.
		       100.
		       { kind. state }.
		       f stampCacheThemeKey.
		       self currentThemeKey }.
	bg := state = #over
		      ifTrue: [
			      kind = #close
				      ifTrue: [ f red ]
				      ifFalse: [ f surface1 ] ]
		      ifFalse: [ Color transparent ].
	fg := (state = #over and: [ kind = #close ])
		      ifTrue: [
			      f isDark
				      ifTrue: [ f crust ]
				      ifFalse: [ Color white ] ]
		      ifFalse: [
			      state = #over
				      ifTrue: [ f text ]
				      ifFalse: [
					      state = #passive
						      ifTrue: [ f overlay1 alpha: 0.55 ]
						      ifFalse: [ f subtext1 ] ] ].
	^ self atKey: key ifAbsentPut: [
		  | forms |
		  forms := #( 16 20 24 32 40 ) collect: [ :px |
			           self
				           renderWindowControlKind: kind
				           size: px
				           background: bg
				           foreground: fg
				           discRadiusRatio: 0.43 ].
		  FormSet extent: 16 @ 16 depth: 32 forms: forms ]
]
