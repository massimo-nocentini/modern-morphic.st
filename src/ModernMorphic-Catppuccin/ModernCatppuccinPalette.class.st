"
I model the 4 official flavors (`#latte` Light, `#frappe` Dark, `#macchiato` Dark, `#mocha` Dark) and all 26 official named colors of Catppuccin (`https://catppuccin.com/palette/`):

- **14 Accents** (`orderedAccentSymbols`, dynamically selectable via `currentAccentSymbol:`, default `#mauve`): `rosewater`, `flamingo`, `pink`, `mauve`, `red`, `maroon`, `peach`, `yellow`, `green`, `teal`, `sky`, `sapphire`, `blue`, `lavender`;
- **12 Structural & Typography Tokens**: `text`, `subtext1`, `subtext0`, `overlay2`, `overlay1`, `overlay0`, `surface2`, `surface1`, `surface0`, `base`, `mantle`, `crust`.

License: MIT (`LICENSE`).
"
Class {
	#name : 'ModernCatppuccinPalette',
	#superclass : 'Object',
	#instVars : [
		'flavorSymbol',
		'displayName',
		'isDark',
		'tokens'
	],
	#classInstVars : [
		'flavors',
		'currentAccentSymbol'
	],
	#category : 'ModernMorphic-Catppuccin',
	#package : 'ModernMorphic-Catppuccin'
}

{ #category : 'accessing' }
ModernCatppuccinPalette class >> accentLabelFor: aSymbol [

	^ aSymbol asString capitalized
]

{ #category : 'accessing' }
ModernCatppuccinPalette class >> availableAccentDomainValues [

	^ self orderedAccentSymbols collect: [ :sym |
		  (self accentLabelFor: sym) -> sym ]
]

{ #category : 'private' }
ModernCatppuccinPalette class >> buildFlavors [
	"Exact official Catppuccin v1.x hex tokens across all 4 flavors x 26 named colors (https://catppuccin.com/palette/)"

	| dict names specs |
	names := self orderedTokenSymbols.
	specs := {
		         {
			         #latte.
			         'Catppuccin Latte'.
			         false.
			         #( 'DC8A78' 'DD7878' 'EA76CB' '8839EF' 'D20F39' 'E64553' 'FE640B' 'DF8E1D' '40A02B' '179299' '04A5E5' '209FB5' '1E66F5' '7287FD' '4C4F69' '5C5F77' '6C6F85' '7C7F93' '8C8FA1' '9CA0B0' 'ACB0BE' 'BCC0CC' 'CCD0DA' 'EFF1F5' 'E6E9EF' 'DCE0E8' ) }.
		         {
			         #frappe.
			         'Catppuccin Frappe'.
			         true.
			         #( 'F2D5CF' 'EEBEBE' 'F4B8E4' 'CA9EE6' 'E78284' 'EA999C' 'EF9F76' 'E5C890' 'A6D189' '81C8BE' '99D1DB' '85C1DC' '8CAAEE' 'BABBF1' 'C6D0F5' 'B5BFE2' 'A5ADCE' '949CBB' '838BA7' '737994' '626880' '51576D' '414559' '303446' '292C3C' '232634' ) }.
		         {
			         #macchiato.
			         'Catppuccin Macchiato'.
			         true.
			         #( 'F4DBD6' 'F0C6C6' 'F5BDE6' 'C6A0F6' 'ED8796' 'EE99A0' 'F5A97F' 'EED49F' 'A6DA95' '8BD5CA' '91D7E3' '7DC4E4' '8AADF4' 'B7BDF8' 'CAD3F5' 'B8C0E0' 'A5ADCB' '939AB7' '8087A2' '6E738D' '5B6078' '494D64' '363A4F' '24273A' '1E2030' '181926' ) }.
		         {
			         #mocha.
			         'Catppuccin Mocha'.
			         true.
			         #( 'F5E0DC' 'F2CDCD' 'F5C2E7' 'CBA6F7' 'F38BA8' 'EBA0AC' 'FAB387' 'F9E2AF' 'A6E3A1' '94E2D5' '89DCEB' '74C7EC' '89B4FA' 'B4BEFE' 'CDD6F4' 'BAC2DE' 'A6ADC8' '9399B2' '7F849C' '6C7086' '585B70' '45475A' '313244' '1E1E2E' '181825' '11111B' ) } }.
	dict := IdentityDictionary new.
	specs do: [ :spec |
		dict
			at: spec first
			put: (self new
					 initFlavor: spec first
					 displayName: spec second
					 isDark: spec third
					 tokenNames: names
					 hexValues: spec fourth;
					 yourself) ].
	^ dict
]

{ #category : 'accessing' }
ModernCatppuccinPalette class >> currentAccentSymbol [

	^ currentAccentSymbol ifNil: [ currentAccentSymbol := #mauve ]
]

{ #category : 'accessing' }
ModernCatppuccinPalette class >> currentAccentSymbol: aSymbol [

	(self orderedAccentSymbols includes: aSymbol) ifFalse: [
		KeyNotFound signalFor: aSymbol ].
	currentAccentSymbol := aSymbol.
	(UITheme current respondsTo: #rebuildPaletteForCurrentCatppuccinAccent) ifTrue: [
		UITheme current rebuildPaletteForCurrentCatppuccinAccent.
		ModernCairoStamps flushCache ].
	^ currentAccentSymbol
]

{ #category : 'accessing' }
ModernCatppuccinPalette class >> flavorNamed: aSymbol [

	^ self flavors
		  at: aSymbol
		  ifAbsent: [ KeyNotFound signalFor: aSymbol ]
]

{ #category : 'accessing' }
ModernCatppuccinPalette class >> flavors [

	^ flavors ifNil: [ flavors := self buildFlavors ]
]

{ #category : 'accessing - flavors' }
ModernCatppuccinPalette class >> frappe [

	^ self flavorNamed: #frappe
]

{ #category : 'class initialization' }
ModernCatppuccinPalette class >> initialize [

	self reset
]

{ #category : 'accessing - flavors' }
ModernCatppuccinPalette class >> latte [

	^ self flavorNamed: #latte
]

{ #category : 'accessing - flavors' }
ModernCatppuccinPalette class >> macchiato [

	^ self flavorNamed: #macchiato
]

{ #category : 'color math' }
ModernCatppuccinPalette class >> mix: colorA with: colorB weight: weightA [
	"Linear RGB interpolation where weightA in [0..1] is the weight of colorA"

	| w inv |
	w := (weightA asFloat max: 0.0) min: 1.0.
	inv := 1.0 - w.
	^ Color
		  r: colorA red * w + (colorB red * inv)
		  g: colorA green * w + (colorB green * inv)
		  b: colorA blue * w + (colorB blue * inv)
		  alpha: colorA alpha * w + (colorB alpha * inv)
]

{ #category : 'accessing - flavors' }
ModernCatppuccinPalette class >> mocha [

	^ self flavorNamed: #mocha
]

{ #category : 'accessing' }
ModernCatppuccinPalette class >> orderedAccentSymbols [

	^ #( #mauve #blue #lavender #sapphire #sky #teal #green #yellow #peach #maroon #red #pink #flamingo #rosewater )
]

{ #category : 'accessing' }
ModernCatppuccinPalette class >> orderedFlavorSymbols [

	^ #( #latte #frappe #macchiato #mocha )
]

{ #category : 'accessing' }
ModernCatppuccinPalette class >> orderedTokenSymbols [

	^ #( #rosewater #flamingo #pink #mauve #red #maroon #peach #yellow #green #teal #sky #sapphire #blue #lavender #text #subtext1 #subtext0 #overlay2 #overlay1 #overlay0 #surface2 #surface1 #surface0 #base #mantle #crust )
]

{ #category : 'class initialization' }
ModernCatppuccinPalette class >> reset [

	flavors := nil
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> base [

	^ self colorNamed: #base
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> blue [

	^ self colorNamed: #blue
]

{ #category : 'accessing' }
ModernCatppuccinPalette >> colorNamed: aSymbol [

	^ tokens
		  at: aSymbol
		  ifAbsent: [ KeyNotFound signalFor: aSymbol ]
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> crust [

	^ self colorNamed: #crust
]

{ #category : 'accessing' }
ModernCatppuccinPalette >> currentAccentColor [

	^ self colorNamed: self class currentAccentSymbol
]

{ #category : 'accessing' }
ModernCatppuccinPalette >> displayName [

	^ displayName
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> flamingo [

	^ self colorNamed: #flamingo
]

{ #category : 'accessing' }
ModernCatppuccinPalette >> flavorSymbol [

	^ flavorSymbol
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> green [

	^ self colorNamed: #green
]

{ #category : 'initialization' }
ModernCatppuccinPalette >> initFlavor: aSymbol displayName: aName isDark: darkBool tokenNames: names hexValues: hexes [

	flavorSymbol := aSymbol.
	displayName := aName.
	isDark := darkBool.
	tokens := IdentityDictionary new: names size.
	1 to: names size do: [ :i |
		tokens
			at: (names at: i)
			put: (Color fromHexString: (hexes at: i)) ]
]

{ #category : 'testing' }
ModernCatppuccinPalette >> isDark [

	^ isDark
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> lavender [

	^ self colorNamed: #lavender
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> mantle [

	^ self colorNamed: #mantle
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> maroon [

	^ self colorNamed: #maroon
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> mauve [

	^ self colorNamed: #mauve
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> overlay0 [

	^ self colorNamed: #overlay0
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> overlay1 [

	^ self colorNamed: #overlay1
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> overlay2 [

	^ self colorNamed: #overlay2
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> peach [

	^ self colorNamed: #peach
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> pink [

	^ self colorNamed: #pink
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> red [

	^ self colorNamed: #red
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> rosewater [

	^ self colorNamed: #rosewater
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> sapphire [

	^ self colorNamed: #sapphire
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> sky [

	^ self colorNamed: #sky
]

{ #category : 'accessing' }
ModernCatppuccinPalette >> stampCacheThemeKey [

	^ 'ModernCatppuccin:' , flavorSymbol asString , ':'
	  , self class currentAccentSymbol asString
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> subtext0 [

	^ self colorNamed: #subtext0
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> subtext1 [

	^ self colorNamed: #subtext1
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> surface0 [

	^ self colorNamed: #surface0
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> surface1 [

	^ self colorNamed: #surface1
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> surface2 [

	^ self colorNamed: #surface2
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> teal [

	^ self colorNamed: #teal
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> text [

	^ self colorNamed: #text
]

{ #category : 'accessing - tokens' }
ModernCatppuccinPalette >> yellow [

	^ self colorNamed: #yellow
]
