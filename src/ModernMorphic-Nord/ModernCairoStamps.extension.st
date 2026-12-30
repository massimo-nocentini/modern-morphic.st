Extension { #name : 'ModernCairoStamps' }

{ #category : '*ModernMorphic-Nord' }
ModernCairoStamps class >> nordChoiceControlFormSetKind: kind selected: isSelected isDark: isDark [
	"Answer a cached multi-scale FormSet (16..40 px) for Nord Frost checkboxes and radio buttons"

	| key accent bg border checkFg |
	key := {
		       #nordChoiceControlFormSet.
		       100.
		       { kind. isSelected }.
		       isDark.
		       self currentThemeKey }.
	accent := isDark
		          ifTrue: [ ModernNordPalette nord8 ]
		          ifFalse: [ ModernNordPalette nord10 ].
	bg := isDark
		      ifTrue: [ ModernNordPalette nord0 ]
		      ifFalse: [ ModernNordPalette nord6 ].
	border := isDark
		          ifTrue: [ Color fromHexString: '616E88' ]
		          ifFalse: [ Color fromHexString: '7B88A1' ].
	checkFg := isDark
		           ifTrue: [ ModernNordPalette nord0 ]
		           ifFalse: [ ModernNordPalette nord6 ].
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
				           boxRadiusRatio: 0.20
				           borderWidthRatio: 0.09
				           filledRadio: false ].
		  FormSet extent: 16 @ 16 depth: 32 forms: forms ]
]

{ #category : '*ModernMorphic-Nord' }
ModernCairoStamps class >> nordSwitchControlFormSetSelected: isSelected isDark: isDark [
	"Answer a cached multi-scale FormSet (28x16 @ 1x .. 70x40 @ 2.5x) for Nord Frost 28x16 pill toggle switches"

	| key trackBg trackBorder knob pal |
	key := {
		       #nordSwitchControlFormSet.
		       100.
		       isSelected.
		       isDark.
		       self currentThemeKey }.
	trackBg := isSelected
		           ifTrue: [
			           isDark
				           ifTrue: [ ModernNordPalette nord8 ]
				           ifFalse: [ ModernNordPalette nord10 ] ]
		           ifFalse: [
			           isDark
				           ifTrue: [ ModernNordPalette nord2 ]
				           ifFalse: [ ModernNordPalette nord4 ] ].
	trackBorder := isSelected
		               ifTrue: [ Color transparent ]
		               ifFalse: [
			               isDark
				               ifTrue: [ Color fromHexString: '616E88' ]
				               ifFalse: [ Color fromHexString: '9AA5B8' ] ].
	knob := isDark
		        ifTrue: [
			        isSelected
				        ifTrue: [ ModernNordPalette nord0 ]
				        ifFalse: [ ModernNordPalette nord5 ] ]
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

{ #category : '*ModernMorphic-Nord' }
ModernCairoStamps class >> nordWindowControlFormSetKind: kind state: state isDark: isDark [
	"Answer a cached multi-scale FormSet (16..40 px) for Nord Polar Night / Snow Storm HeaderBar window controls"

	| key bg fg |
	key := {
		       #nordWindowControlFormSet.
		       100.
		       { kind. state }.
		       isDark.
		       self currentThemeKey }.
	bg := state = #over
		      ifTrue: [
			      kind = #close
				      ifTrue: [ ModernNordPalette nord11 ]
				      ifFalse: [
					      isDark
						      ifTrue: [ ModernNordPalette nord3 ]
						      ifFalse: [ Color fromHexString: 'CFD7E6' ] ] ]
		      ifFalse: [ Color transparent ].
	fg := (state = #over and: [ kind = #close ])
		      ifTrue: [ ModernNordPalette nord6 ]
		      ifFalse: [
			      state = #over
				      ifTrue: [
					      isDark
						      ifTrue: [ ModernNordPalette nord6 ]
						      ifFalse: [ ModernNordPalette nord0 ] ]
				      ifFalse: [
					      state = #passive
						      ifTrue: [
							      (isDark
								       ifTrue: [ Color fromHexString: '939FB8' ]
								       ifFalse: [ ModernNordPalette nord3 ]) alpha: 0.50 ]
						      ifFalse: [
							      isDark
								      ifTrue: [ ModernNordPalette nord4 ]
								      ifFalse: [ ModernNordPalette nord3 ] ] ] ].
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
