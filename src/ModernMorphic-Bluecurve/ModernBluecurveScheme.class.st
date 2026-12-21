"
I model the 8 dynamic GTK 3/4 color schemes of `neeeeow/Bluecurve` (`themes/Bluecurve*/gtk-4.0/gtk.css` and `shade.css`):

- `#default` (`'Bluecurve (Default)'` — Red Hat 8/9 Steel Royal Blue `#4464AC` on `#E6E6E6`),
- `#berriesAndCream` (`'Bluecurve - Berries & Cream'` — `#5355A1` on `#EDEDE4`),
- `#gnome` (`'Bluecurve - GNOME 2'` — `#4B6983` on `#DCDAD5`),
- `#grape` (`'Bluecurve - Grape'` — `#493973` on `#D2D7E5`),
- `#lime` (`'Bluecurve - Lime'` — `#698F64` on `#D4D9D2`),
- `#slate` (`'Bluecurve - Slate'` — `#333333` on `#D5D5D5`),
- `#strawberry` (`'Bluecurve - Strawberry'` — `#B33333` on `#E6E1E1`),
- `#tangerine` (`'Bluecurve - Tangerine'` — `#DF7501` on `#DCD5D0`).

I preserve the exact upstream `gtk.css` color tokens for all 8 schemes and implement GTK 3/4 CSS `shade(color, factor)` and `mix(color1, color2, factor)` (`gtkMix:with:factor:`) verbatim from `shade.css` so headerbar gradients, titlebar buttons, bevel highlights/shadows, borders, troughs, menu/switch gradients, progress bars, and check/radio marks derive analytically for every scheme.

License: GNU General Public License v3.0 or later (`LICENSE-bluecurve`, `NOTICE`), derived from https://github.com/neeeeow/Bluecurve (commit `a6e6c9832913b789417741f7015511f4044ffae6`).
"
Class {
	#name : 'ModernBluecurveScheme',
	#superclass : 'Object',
	#instVars : [
		'symbol',
		'displayName',
		'stampCacheThemeKey',
		'bgColor',
		'prelightColor',
		'activeBgColor',
		'baseColor',
		'selectedBgColor',
		'unfocusedSelectedBgColor',
		'insensitiveBgColor',
		'insensitiveFgColor',
		'textActiveColor',
		'desktopColor'
	],
	#classInstVars : [
		'currentSymbol',
		'schemes'
	],
	#category : 'ModernMorphic-Bluecurve',
	#package : 'ModernMorphic-Bluecurve'
}

{ #category : 'accessing' }
ModernBluecurveScheme class >> availableSchemeDomainValues [

	^ self orderedSchemeSymbols collect: [ :sym |
		  (self schemeNamed: sym) displayName -> sym ]
]

{ #category : 'accessing' }
ModernBluecurveScheme class >> buildSchemes [
	"Exact upstream themes/Bluecurve*/gtk-4.0/gtk.css tokens + matching Red Hat desktop backdrop color"

	| dict |
	dict := Dictionary new.
	#(
		#( #default 'Bluecurve (Default)' 'E6E6E6' 'F5F5F5' 'CCCCCC' 'FFFFFF' '4464AC' '5E7AB7' 'EEEEEE' '777777' 'FFFFFF' '39598C' )
		#( #berriesAndCream 'Bluecurve - Berries & Cream' 'EDEDE4' 'F5F5F1' 'D6D6C3' 'FFFFFF' '5355A1' 'A0BDEE' 'E0E0DA' '747354' 'FFFFFF' '444684' )
		#( #gnome 'Bluecurve - GNOME 2' 'DCDAD5' 'EEEBE7' 'BAB5AB' 'FFFFFF' '4B6983' '9DB8D2' 'DCDAD5' '777777' 'FFFFFF' '3E576D' )
		#( #grape 'Bluecurve - Grape' 'D2D7E5' 'E2E7F5' 'B2B7C5' 'FFFFFF' '493973' '6B5B95' 'C2C7D5' '818A7D' 'FFFFFF' '3D3061' )
		#( #lime 'Bluecurve - Lime' 'D4D9D2' 'E6E9E5' 'ACB6A9' 'FFFFFF' '698F64' 'D4D9D2' 'C6CBC4' '818A7D' 'FFFFFF' '4C6B48' )
		#( #slate 'Bluecurve - Slate' 'D5D5D5' 'EEEEEE' 'BBBBBB' 'FFFFFF' '333333' '000000' 'CCCCCC' '999999' 'FFFFFF' '484E56' )
		#( #strawberry 'Bluecurve - Strawberry' 'E6E1E1' 'FFFFFF' 'B3B3B3' 'FFFFFF' 'B33333' 'B3B3B3' 'CCB3B3' '996666' '333333' '872828' )
		#( #tangerine 'Bluecurve - Tangerine' 'DCD5D0' 'EEEBE8' 'BBAFA6' 'FFFFFF' 'DF7501' 'BBAFA6' 'CABFB8' '908176' 'FFFFFF' '964D00' )
	) do: [ :spec |
		dict
			at: spec first
			put: (self new
					 initFromSpec: spec;
					 yourself) ].
	^ dict
]

{ #category : 'accessing' }
ModernBluecurveScheme class >> current [

	^ self schemeNamed: self currentSymbol
]

{ #category : 'accessing' }
ModernBluecurveScheme class >> currentSymbol [

	^ currentSymbol ifNil: [ currentSymbol := #default ]
]

{ #category : 'accessing' }
ModernBluecurveScheme class >> currentSymbol: aSymbol [

	(self schemes includesKey: aSymbol) ifFalse: [
		KeyNotFound signalFor: aSymbol ].
	currentSymbol := aSymbol.
	((UITheme current isKindOf: ModernBluecurveTheme) and: [
		 UITheme current respondsTo: #rebuildPaletteForCurrentScheme ]) ifTrue: [
		UITheme current rebuildPaletteForCurrentScheme.
		ModernCairoStamps flushCache ].
	^ self current
]

{ #category : 'class initialization' }
ModernBluecurveScheme class >> initialize [

	self reset
]

{ #category : 'color math' }
ModernBluecurveScheme class >> gtkMix: color1 with: color2 factor: factor [
	"Exact GTK 3/4 CSS mix(color1, color2, factor): factor = 0 answers color1, factor = 1 answers color2; supports extrapolation (e.g. factor = 1.25 in shade.css) with RGBA channels clamped to [0..1]"

	| f inv r g b a |
	f := factor asFloat.
	inv := 1.0 - f.
	r := (color1 red * inv + (color2 red * f) min: 1.0) max: 0.0.
	g := (color1 green * inv + (color2 green * f) min: 1.0) max: 0.0.
	b := (color1 blue * inv + (color2 blue * f) min: 1.0) max: 0.0.
	a := (color1 alpha * inv + (color2 alpha * f) min: 1.0) max: 0.0.
	^ Color r: r g: g b: b alpha: a
]

{ #category : 'color math' }
ModernBluecurveScheme class >> mix: colorA with: colorB weight: weightA [
	"Linear interpolation where weightA in [0..1] is the weight of colorA"

	| w inv |
	w := (weightA asFloat max: 0.0) min: 1.0.
	inv := 1.0 - w.
	^ Color
		  r: colorA red * w + (colorB red * inv)
		  g: colorA green * w + (colorB green * inv)
		  b: colorA blue * w + (colorB blue * inv)
		  alpha: colorA alpha * w + (colorB alpha * inv)
]

{ #category : 'accessing' }
ModernBluecurveScheme class >> orderedSchemeSymbols [

	^ #( #default #berriesAndCream #gnome #grape #lime #slate #strawberry #tangerine )
]

{ #category : 'class initialization' }
ModernBluecurveScheme class >> reset [

	schemes := nil
]

{ #category : 'accessing' }
ModernBluecurveScheme class >> schemeNamed: aSymbol [

	^ self schemes
		  at: aSymbol
		  ifAbsent: [ KeyNotFound signalFor: aSymbol ]
]

{ #category : 'accessing' }
ModernBluecurveScheme class >> schemes [

	^ schemes ifNil: [ schemes := self buildSchemes ]
]

{ #category : 'color math' }
ModernBluecurveScheme class >> shade: aColor factor: factor [
	"GTK 3/4 CSS shade(color, k): scales lightness and saturation in HLS space by factor, clamped to [0..1]"

	| r g b maxC minC l s h delta q p hueToRgb |
	r := aColor red.
	g := aColor green.
	b := aColor blue.
	maxC := (r max: g) max: b.
	minC := (r min: g) min: b.
	l := (maxC + minC) / 2.0.
	delta := maxC - minC.
	delta <= 1.0e-6
		ifTrue: [
			h := 0.0.
			s := 0.0 ]
		ifFalse: [
			s := l <= 0.5
				     ifTrue: [ delta / (maxC + minC) ]
				     ifFalse: [ delta / (2.0 - maxC - minC) ].
			h := maxC = r
				     ifTrue: [ (g - b) / delta + (g < b ifTrue: [ 6.0 ] ifFalse: [ 0.0 ]) ]
				     ifFalse: [
					     maxC = g
						     ifTrue: [ (b - r) / delta + 2.0 ]
						     ifFalse: [ (r - g) / delta + 4.0 ] ].
			h := h / 6.0 ].
	l := (l * factor asFloat min: 1.0) max: 0.0.
	s := (s * factor asFloat min: 1.0) max: 0.0.
	s <= 1.0e-6 ifTrue: [ ^ Color r: l g: l b: l alpha: aColor alpha ].
	q := l < 0.5
		     ifTrue: [ l * (1.0 + s) ]
		     ifFalse: [ l + s - (l * s) ].
	p := 2.0 * l - q.
	hueToRgb := [ :tRaw |
		            | t |
		            t := tRaw < 0.0
			                 ifTrue: [ tRaw + 1.0 ]
			                 ifFalse: [ tRaw > 1.0 ifTrue: [ tRaw - 1.0 ] ifFalse: [ tRaw ] ].
		            t < (1.0 / 6.0)
			            ifTrue: [ p + ((q - p) * 6.0 * t) ]
			            ifFalse: [
				            t < 0.5
					            ifTrue: [ q ]
					            ifFalse: [
						            t < (2.0 / 3.0)
							            ifTrue: [ p + ((q - p) * ((2.0 / 3.0) - t) * 6.0) ]
							            ifFalse: [ p ] ] ] ].
	^ Color
		  r: (hueToRgb value: h + (1.0 / 3.0))
		  g: (hueToRgb value: h)
		  b: (hueToRgb value: h - (1.0 / 3.0))
		  alpha: aColor alpha
]

{ #category : 'accessing' }
ModernBluecurveScheme >> activeBgColor [

	^ activeBgColor
]

{ #category : 'accessing' }
ModernBluecurveScheme >> baseColor [

	^ baseColor
]

{ #category : 'accessing' }
ModernBluecurveScheme >> bgColor [

	^ bgColor
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> borderColor [
	"shade(@theme_bg_color, 0.665)"

	^ self class shade: bgColor factor: 0.665
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> boxShadowDarkColor [
	"shade(@theme_bg_color, 0.896)"

	^ self class shade: bgColor factor: 0.896
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> boxShadowLightColor [
	"#ffffff"

	^ Color white
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> buttonIconColor [
	"shade(@theme_bg_color, 0.205)"

	^ self class shade: bgColor factor: 0.205
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> darkerBorderColor [
	"shade(@theme_bg_color, 0.4)"

	^ self class shade: bgColor factor: 0.40
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> darkNormalColor [
	"darker(@theme_bg_color) = shade(@theme_bg_color, 0.7)"

	^ self class shade: bgColor factor: 0.70
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> darkSelectedColor [
	"darker(@theme_selected_bg_color) = shade(@theme_selected_bg_color, 0.7)"

	^ self class shade: selectedBgColor factor: 0.70
]

{ #category : 'accessing' }
ModernBluecurveScheme >> desktopColor [

	^ desktopColor
]

{ #category : 'accessing' }
ModernBluecurveScheme >> displayName [

	^ displayName
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> errorColor [
	"@define-color error_color #cc0000"

	^ Color fromHexString: 'CC0000'
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> grabDarkColor [
	"shade(@theme_bg_color, 0.665)"

	^ self borderColor
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> grabLightColor [
	"#ffffff"

	^ Color white
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarActive1 [
	"mix(@theme_light_normal_color, @theme_selected_bg_color, 0.8)"

	^ self class gtkMix: self lightNormalColor with: selectedBgColor factor: 0.8
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarActive2 [
	"mix(@theme_light_normal_color, @theme_selected_bg_color, 0.95)"

	^ self class gtkMix: self lightNormalColor with: selectedBgColor factor: 0.95
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarActive3 [
	"mix(@theme_light_normal_color, @theme_selected_bg_color, 1)"

	^ self class gtkMix: self lightNormalColor with: selectedBgColor factor: 1.0
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarActiveBottom [
	"shade(@theme_selected_bg_color, 0.1)"

	^ self class shade: selectedBgColor factor: 0.10
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarActiveButton1 [
	"mix(@theme_light_normal_color, @theme_light_selected_color, 0.2)"

	^ self class gtkMix: self lightNormalColor with: self lightSelectedColor factor: 0.2
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarActiveButton2 [
	"mix(@theme_light_normal_color, @theme_light_selected_color, 0.1)"

	^ self class gtkMix: self lightNormalColor with: self lightSelectedColor factor: 0.1
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarActiveButtonBorder [
	"mix(@theme_dark_normal_color, @theme_selected_bg_color, 0.3)"

	^ self class gtkMix: self darkNormalColor with: selectedBgColor factor: 0.3
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarActiveButtonHoverBorder [
	"mix(@theme_dark_normal_color, @theme_selected_bg_color, 0.7)"

	^ self class gtkMix: self darkNormalColor with: selectedBgColor factor: 0.7
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarActiveButtonHoverIconColor [
	"alpha(mix(@theme_light_normal_color, @theme_dark_selected_color, 1.25), 0.75) composited over hover button face"

	| raw face |
	raw := self class gtkMix: self lightNormalColor with: self darkSelectedColor factor: 1.25.
	face := self class gtkMix: self headerbarActiveButton1 with: self lightNormalColor factor: 0.5.
	^ self class gtkMix: face with: raw factor: 0.75
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarActiveButtonIconColor [
	"alpha(@theme_dark_selected_color, 0.75) composited over active button face"

	| face |
	face := self class gtkMix: self headerbarActiveButton1 with: self headerbarActiveButton2 factor: 0.5.
	^ self class gtkMix: face with: self darkSelectedColor factor: 0.75
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarActiveButtonShadowDark [
	"mix(@theme_bg_color, @theme_selected_bg_color, 0.15)"

	^ self class gtkMix: bgColor with: selectedBgColor factor: 0.15
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarActiveButtonShadowLight [
	"mix(@theme_light_normal_color, @theme_light_selected_color, 0.05)"

	^ self class gtkMix: self lightNormalColor with: self lightSelectedColor factor: 0.05
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarActiveOuter1 [
	"mix(@theme_selected_bg_color, @theme_bg_color, 0.75)"

	^ self class gtkMix: selectedBgColor with: bgColor factor: 0.75
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarActiveOuter2 [
	"mix(@theme_light_selected_color, @theme_light_normal_color, 0.75)"

	^ self class gtkMix: self lightSelectedColor with: self lightNormalColor factor: 0.75
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarActiveOuterBottom [
	"mix(@theme_dark_normal_color, @theme_selected_bg_color, 0.5)"

	^ self class gtkMix: self darkNormalColor with: selectedBgColor factor: 0.5
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarActiveOuterSide [
	"mix(@theme_selected_bg_color, #000000, 0.4)"

	^ self class gtkMix: selectedBgColor with: Color black factor: 0.4
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarActiveTextShadow [
	"mix(@theme_selected_bg_color, #000000, 0.4)"

	^ self class gtkMix: selectedBgColor with: Color black factor: 0.4
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarActiveTop [
	"mix(@theme_light_normal_color, @theme_light_selected_color, 0.75)"

	^ self class gtkMix: self lightNormalColor with: self lightSelectedColor factor: 0.75
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarBackdrop1 [
	"mix(@theme_light_normal_color, @theme_bg_color, 0.95)"

	^ self class gtkMix: self lightNormalColor with: bgColor factor: 0.95
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarBackdrop2 [
	"mix(@theme_bg_color, @theme_dark_normal_color, 0.2)"

	^ self class gtkMix: bgColor with: self darkNormalColor factor: 0.2
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarBackdrop3 [
	"mix(@theme_bg_color, @theme_dark_normal_color, 0.3)"

	^ self class gtkMix: bgColor with: self darkNormalColor factor: 0.3
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarBackdropBottom [
	"mix(@theme_dark_normal_color, @theme_bg_color, 0.5)"

	^ self class gtkMix: self darkNormalColor with: bgColor factor: 0.5
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarBackdropButton1 [
	"mix(@theme_light_normal_color, @theme_bg_color, 0.7)"

	^ self class gtkMix: self lightNormalColor with: bgColor factor: 0.7
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarBackdropButton2 [
	"mix(@theme_light_normal_color, @theme_bg_color, 0.9)"

	^ self class gtkMix: self lightNormalColor with: bgColor factor: 0.9
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarBackdropButtonBorder [
	"mix(@theme_dark_normal_color, @theme_bg_color, 0.4)"

	^ self class gtkMix: self darkNormalColor with: bgColor factor: 0.4
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarBackdropButtonIconColor [
	"alpha(@insensitive_fg_color, 0.75) composited over backdrop button face"

	| face |
	face := self class gtkMix: self headerbarBackdropButton1 with: self headerbarBackdropButton2 factor: 0.5.
	^ self class gtkMix: face with: insensitiveFgColor factor: 0.75
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> headerbarBackdropTop [
	"shade(@insensitive_bg_color, 1.2)"

	^ self class shade: insensitiveBgColor factor: 1.2
]

{ #category : 'initialization' }
ModernBluecurveScheme >> initFromSpec: spec [

	symbol := spec at: 1.
	displayName := spec at: 2.
	stampCacheThemeKey := 'ModernBluecurveTheme:' , symbol asString.
	bgColor := Color fromHexString: (spec at: 3).
	prelightColor := Color fromHexString: (spec at: 4).
	activeBgColor := Color fromHexString: (spec at: 5).
	baseColor := Color fromHexString: (spec at: 6).
	selectedBgColor := Color fromHexString: (spec at: 7).
	unfocusedSelectedBgColor := Color fromHexString: (spec at: 8).
	insensitiveBgColor := Color fromHexString: (spec at: 9).
	insensitiveFgColor := Color fromHexString: (spec at: 10).
	textActiveColor := Color fromHexString: (spec at: 11).
	desktopColor := Color fromHexString: (spec at: 12)
]

{ #category : 'accessing' }
ModernBluecurveScheme >> insensitiveBgColor [

	^ insensitiveBgColor
]

{ #category : 'accessing' }
ModernBluecurveScheme >> insensitiveFgColor [

	^ insensitiveFgColor
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> lightNormalColor [
	"lighter(@theme_bg_color) = shade(@theme_bg_color, 1.3)"

	^ self class shade: bgColor factor: 1.30
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> lightSelectedColor [
	"lighter(@theme_selected_bg_color) = shade(@theme_selected_bg_color, 1.3)"

	^ self class shade: selectedBgColor factor: 1.30
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> mediumBorderColor [
	"shade(@theme_bg_color, 0.7)"

	^ self class shade: bgColor factor: 0.70
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> menuitemBorderColor [
	"shade(@theme_selected_bg_color, 0.72)"

	^ self class shade: selectedBgColor factor: 0.72
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> menuitemBottomColor [
	"shade(@theme_selected_bg_color, 1.2)"

	^ self class shade: selectedBgColor factor: 1.20
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> menuitemDarkColor [
	"shade(@theme_selected_bg_color, 1.05)"

	^ self class shade: selectedBgColor factor: 1.05
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> menuitemLightColor [
	"shade(@theme_selected_bg_color, 1.62)"

	^ self class shade: selectedBgColor factor: 1.62
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> menuitemTopColor [
	"shade(@theme_selected_bg_color, 0.9)"

	^ self class shade: selectedBgColor factor: 0.90
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> outlineColor [
	"shade(@theme_bg_color, 0.205)"

	^ self class shade: bgColor factor: 0.205
]

{ #category : 'accessing' }
ModernBluecurveScheme >> prelightColor [

	^ prelightColor
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> progressbarBorderColor [
	"shade(@theme_selected_bg_color, 1.05)"

	^ self class shade: selectedBgColor factor: 1.05
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> progressbarBottomColor [
	"shade(@theme_selected_bg_color, 1.66)"

	^ self class shade: selectedBgColor factor: 1.66
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> progressbarDarkColor [
	"shade(@theme_selected_bg_color, 0.72)"

	^ self class shade: selectedBgColor factor: 0.72
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> progressbarLightColor [
	"shade(@theme_selected_bg_color, 1.62)"

	^ self class shade: selectedBgColor factor: 1.62
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> progressbarTopColor [
	"shade(@theme_selected_bg_color, 0.92)"

	^ self class shade: selectedBgColor factor: 0.92
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> secondarySelectionColor [
	"Soft unfocused row/editor selection tint (>14:1 WCAG AAA contrast under #000000)"

	^ self class mix: selectedBgColor with: Color white weight: 0.11
]

{ #category : 'accessing' }
ModernBluecurveScheme >> selectedBgColor [

	^ selectedBgColor
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> selectionColor [
	"High-contrast pastel tint of selectedBgColor over white (>11.5:1 WCAG AAA contrast under #000000 in Rubik and FastTable)"

	^ self class mix: selectedBgColor with: Color white weight: 0.20
]

{ #category : 'accessing' }
ModernBluecurveScheme >> stampCacheThemeKey [

	^ stampCacheThemeKey ifNil: [
		  stampCacheThemeKey := 'ModernBluecurveTheme:' , symbol asString ]
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> successColor [
	"@define-color success_color #73d216"

	^ Color fromHexString: '73D216'
]

{ #category : 'accessing' }
ModernBluecurveScheme >> symbol [

	^ symbol
]

{ #category : 'accessing' }
ModernBluecurveScheme >> textActiveColor [

	^ textActiveColor
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> tooltipBgColor [
	"@define-color theme_tooltip_bg_color #ffffbf"

	^ Color fromHexString: 'FFFFBF'
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> troughBgColor [
	"shade(@theme_bg_color, 0.85)"

	^ self class shade: bgColor factor: 0.85
]

{ #category : 'accessing' }
ModernBluecurveScheme >> unfocusedSelectedBgColor [

	^ unfocusedSelectedBgColor
]

{ #category : 'derived shades' }
ModernBluecurveScheme >> warningColor [
	"@define-color warning_color #f57900"

	^ Color fromHexString: 'F57900'
]
