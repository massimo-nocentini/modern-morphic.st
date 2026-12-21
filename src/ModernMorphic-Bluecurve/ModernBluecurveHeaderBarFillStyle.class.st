"
I am the `FillStyle` for `SystemWindow` titlebars (`labelArea`) in `ModernBluecurveTheme`, recreating the Red Hat Bluecurve CSD / Metacity titlebar (`neeeeow/Bluecurve` `gtk-style.css` lines 230-406):

- **Active windows**: vertical 5-stop satin gradient (`headerbar_active_1 -> 2 -> 3 -> 2 -> 1`), seamless periodic diagonal Bluecurve pinstripes (`tileW` is always an exact integer multiple of `stripePeriod`) inset `2*bw` from top and bottom borders, scheme-derived silver-tinted beveled left/right window-button bays (`headerbar_active_outer_1 -> 2` at 80%) sized dynamically from `targetWindow labelArea` button bounds and separated by `1 px` `headerbar_active_outer_side` hairlines, `1 px` `headerbar_active_top` highlight, and `1 px` `headerbar_active_bottom` separator;
- **Inactive (`:backdrop`) windows**: vertical warm-silver gradient (`headerbar_backdrop_1 -> 2 (15%..86%) -> 3`) with `border-top: 0` and `1 px` `headerbar_backdrop_bottom` separator;
- **Dynamic scheme resolution**: theme-created instances (`active` / `activeForWindow:` / `inactive`) keep `scheme = nil` and resolve `ModernBluecurveScheme current` at paint time so scheme switches repaint immediately everywhere, while explicit `activeForScheme:` / `inactiveForScheme:` supports multi-scheme preview cards.

License: GNU General Public License v3.0 or later (`LICENSE-bluecurve`, `NOTICE`).
"
Class {
	#name : 'ModernBluecurveHeaderBarFillStyle',
	#superclass : 'FillStyle',
	#instVars : [
		'scheme',
		'isActive',
		'targetWindow'
	],
	#category : 'ModernMorphic-Bluecurve',
	#package : 'ModernMorphic-Bluecurve'
}

{ #category : 'instance creation' }
ModernBluecurveHeaderBarFillStyle class >> active [

	^ self new
		  isActive: true;
		  yourself
]

{ #category : 'instance creation' }
ModernBluecurveHeaderBarFillStyle class >> activeForScheme: aScheme [

	^ self new
		  scheme: aScheme;
		  isActive: true;
		  yourself
]

{ #category : 'instance creation' }
ModernBluecurveHeaderBarFillStyle class >> activeForWindow: aWindow [

	^ self new
		  isActive: true;
		  targetWindow: aWindow;
		  yourself
]

{ #category : 'instance creation' }
ModernBluecurveHeaderBarFillStyle class >> inactive [

	^ self new
		  isActive: false;
		  yourself
]

{ #category : 'instance creation' }
ModernBluecurveHeaderBarFillStyle class >> inactiveForScheme: aScheme [

	^ self new
		  scheme: aScheme;
		  isActive: false;
		  yourself
]

{ #category : 'private - tiles' }
ModernBluecurveHeaderBarFillStyle >> activeStripedTileHeight: h borderWidth: bw scheme: s scale: scale [

	| key stripePeriod tileW form bits c1 c2 c3 topCol botCol |
	stripePeriod := ((3 * scale) rounded max: 2) * 2.
	tileW := stripePeriod * ((16 + stripePeriod - 1) // stripePeriod).
	key := {
		       #bluecurveHeaderActiveTile.
		       (scale * 100) rounded.
		       { h. bw. tileW }.
		       s symbol.
		       ModernCairoStamps currentThemeKey }.
	^ ModernCairoStamps atKey: key ifAbsentPut: [
		  form := Form extent: tileW @ h depth: 32.
		  bits := form bits.
		  c1 := s headerbarActive1.
		  c2 := s headerbarActive2.
		  c3 := s headerbarActive3.
		  topCol := s headerbarActiveTop.
		  botCol := s headerbarActiveBottom.
		  0 to: h - 1 do: [ :y |
			  | t baseCol isTop isBot inStripeBand |
			  isTop := y < bw.
			  isBot := y >= (h - bw) and: [ isTop not ].
			  inStripeBand := y >= (bw * 2) and: [ y < (h - (bw * 2)) ].
			  baseCol := isTop
				             ifTrue: [ topCol ]
				             ifFalse: [
					             isBot
						             ifTrue: [ botCol ]
						             ifFalse: [
							             t := h <= 1
								                  ifTrue: [ 0.5 ]
								                  ifFalse: [ y asFloat / (h - 1) asFloat ].
							             t <= 0.25
								             ifTrue: [ ModernBluecurveScheme gtkMix: c1 with: c2 factor: t / 0.25 ]
								             ifFalse: [
									             t <= 0.50
										             ifTrue: [ ModernBluecurveScheme gtkMix: c2 with: c3 factor: (t - 0.25) / 0.25 ]
										             ifFalse: [
											             t <= 0.75
												             ifTrue: [ ModernBluecurveScheme gtkMix: c3 with: c2 factor: (t - 0.50) / 0.25 ]
												             ifFalse: [ ModernBluecurveScheme gtkMix: c2 with: c1 factor: (t - 0.75) / 0.25 ] ] ] ] ].
			  0 to: tileW - 1 do: [ :x |
				  | col r g b |
				  col := (inStripeBand and: [ (x + y) \\ stripePeriod < (stripePeriod // 2) ])
					         ifTrue: [ ModernBluecurveScheme mix: Color white with: baseCol weight: 0.085 ]
					         ifFalse: [ baseCol ].
				  r := (col red * 255.0) rounded min: 255.
				  g := (col green * 255.0) rounded min: 255.
				  b := (col blue * 255.0) rounded min: 255.
				  bits
					  at: y * tileW + x + 1
					  put: (255 bitShift: 24) + (r bitShift: 16) + (g bitShift: 8) + b ] ].
		  form ]
]

{ #category : 'private' }
ModernBluecurveHeaderBarFillStyle >> bayWidthsFor: aRectangle scale: scale [
	"Answer { leftCapW. rightCapW } in physical pixels, derived from targetWindow's actual visible titlebar buttons (supporting Linux/Windows, #macOS 3-button-left, dialog single-button, buttonless, HiDPI, and large title fonts), falling back to 26 / 66 logical px when no laid-out window is attached"

	| dsf la buttons midX innerPad leftBtns rightBtns leftW rightW |
	dsf := scale > 1
		       ifTrue: [ 1.0 ]
		       ifFalse: [ UITheme current displayScaleFactor asFloat ].
	(targetWindow isNil or: [ (targetWindow respondsTo: #labelArea) not ]) ifTrue: [
		^ {
			  (26 * dsf * scale) rounded.
			  (66 * dsf * scale) rounded } ].
	la := targetWindow labelArea.
	(la isNil or: [ la width <= 0 ]) ifTrue: [
		^ {
			  (26 * dsf * scale) rounded.
			  (66 * dsf * scale) rounded } ].
	buttons := la submorphs select: [ :m |
		           m visible and: [
			           m width > 0 and: [
				           (m isKindOf: MultistateButtonMorph) or: [
					           (m isKindOf: PluggableButtonMorph) or: [
						           m isKindOf: SimpleButtonMorph ] ] ] ] ].
	(buttons notEmpty and: [
		 (buttons anySatisfy: [ :b | aRectangle intersects: b bounds ]) not ]) ifTrue: [
		^ {
			  (26 * dsf * scale) rounded.
			  (66 * dsf * scale) rounded } ].
	midX := aRectangle center x.
	innerPad := 3.0 * dsf.
	leftBtns := buttons select: [ :b | b center x < midX ].
	rightBtns := buttons select: [ :b | b center x >= midX ].
	leftW := leftBtns isEmpty
		         ifTrue: [ 0 ]
		         ifFalse: [
			         ((((leftBtns collect: [ :b | b right ]) max - aRectangle left + innerPad)
			          * scale) rounded) max: 0 ].
	rightW := rightBtns isEmpty
		          ifTrue: [ 0 ]
		          ifFalse: [
			          (((aRectangle right - (rightBtns collect: [ :b | b left ]) min + innerPad)
			           * scale) rounded) max: 0 ].
	^ { leftW. rightW }
]

{ #category : 'converting' }
ModernBluecurveHeaderBarFillStyle >> asColor [

	| s |
	s := self effectiveScheme.
	^ self isActive
		  ifTrue: [ s selectedBgColor ]
		  ifFalse: [ s bgColor ]
]

{ #category : 'accessing' }
ModernBluecurveHeaderBarFillStyle >> color [

	^ self asColor
]

{ #category : 'accessing' }
ModernBluecurveHeaderBarFillStyle >> effectiveScheme [

	^ scheme ifNil: [ ModernBluecurveScheme current ]
]

{ #category : 'drawing' }
ModernBluecurveHeaderBarFillStyle >> fillRectangle: aRectangle on: aCanvas [

	| pair physCanvas scale physRect w h s bw tile centerLeft centerRight bays leftCapW rightCapW |
	(aRectangle width <= 0 or: [ aRectangle height <= 0 ]) ifTrue: [ ^ self ].
	pair := ModernCairoStamps physicalCanvasAndScaleFor: aCanvas.
	physCanvas := pair first.
	scale := pair second.
	physRect := scale = 1
		            ifTrue: [ aRectangle rounded ]
		            ifFalse: [
			            (aRectangle origin * scale) rounded corner:
				            (aRectangle corner * scale) rounded ].
	w := physRect width.
	h := physRect height.
	(w <= 0 or: [ h <= 0 ]) ifTrue: [ ^ self ].
	s := self effectiveScheme.
	bw := (1 * scale) rounded max: 1.
	self isActive ifFalse: [
		tile := self inactiveStripHeight: h borderWidth: bw scheme: s scale: scale.
		ModernCairoStamps
			blitTiledPremultiplied: tile
			from: tile boundingBox
			to: physRect
			on: physCanvas.
		^ self ].
	bays := self bayWidthsFor: aRectangle scale: scale.
	leftCapW := bays first.
	rightCapW := bays second.
	(w > (leftCapW + rightCapW + (80 * scale) rounded) and: [
		 leftCapW > 0 or: [ rightCapW > 0 ] ])
		ifTrue: [
			| capTile |
			centerLeft := physRect left + leftCapW.
			centerRight := physRect right - rightCapW.
			capTile := self outerCapStripHeight: h borderWidth: bw scheme: s scale: scale.
			leftCapW > 0 ifTrue: [
				ModernCairoStamps
					blitTiledPremultiplied: capTile
					from: capTile boundingBox
					to: (physRect left @ physRect top corner: centerLeft @ physRect bottom)
					on: physCanvas.
				physCanvas
					fillRectangle: ((centerLeft - bw) @ physRect top extent: bw @ h)
					color: s headerbarActiveOuterSide ].
			rightCapW > 0 ifTrue: [
				ModernCairoStamps
					blitTiledPremultiplied: capTile
					from: capTile boundingBox
					to: (centerRight @ physRect top corner: physRect right @ physRect bottom)
					on: physCanvas.
				physCanvas
					fillRectangle: (centerRight @ physRect top extent: bw @ h)
					color: s headerbarActiveOuterSide ] ]
		ifFalse: [
			centerLeft := physRect left.
			centerRight := physRect right ].
	tile := self activeStripedTileHeight: h borderWidth: bw scheme: s scale: scale.
	ModernCairoStamps
		blitTiledPremultiplied: tile
		from: tile boundingBox
		to: (centerLeft @ physRect top corner: centerRight @ physRect bottom)
		on: physCanvas
]

{ #category : 'private - tiles' }
ModernBluecurveHeaderBarFillStyle >> inactiveStripHeight: h borderWidth: bw scheme: s scale: scale [

	| key tileW form bits c1 c2 c3 botCol |
	tileW := 16.
	key := {
		       #bluecurveHeaderInactiveTile.
		       (scale * 100) rounded.
		       { h. bw }.
		       s symbol.
		       ModernCairoStamps currentThemeKey }.
	^ ModernCairoStamps atKey: key ifAbsentPut: [
		  form := Form extent: tileW @ h depth: 32.
		  bits := form bits.
		  c1 := s headerbarBackdrop1.
		  c2 := s headerbarBackdrop2.
		  c3 := s headerbarBackdrop3.
		  botCol := s headerbarBackdropBottom.
		  0 to: h - 1 do: [ :y |
			  | t col word |
			  col := y >= (h - bw)
				         ifTrue: [ botCol ]
				         ifFalse: [
					         t := h <= 1
						              ifTrue: [ 0.5 ]
						              ifFalse: [ y asFloat / (h - 1) asFloat ].
					         t <= 0.15
						         ifTrue: [ ModernBluecurveScheme gtkMix: c1 with: c2 factor: t / 0.15 ]
						         ifFalse: [
							         t <= 0.86
								         ifTrue: [ c2 ]
								         ifFalse: [ ModernBluecurveScheme gtkMix: c2 with: c3 factor: (t - 0.86) / 0.14 ] ] ].
			  word := (255 bitShift: 24)
				          + (((col red * 255.0) rounded min: 255) bitShift: 16)
				          + (((col green * 255.0) rounded min: 255) bitShift: 8)
				          + ((col blue * 255.0) rounded min: 255).
			  0 to: tileW - 1 do: [ :x | bits at: y * tileW + x + 1 put: word ] ].
		  form ]
]

{ #category : 'accessing' }
ModernBluecurveHeaderBarFillStyle >> isActive [

	^ isActive ifNil: [ true ]
]

{ #category : 'accessing' }
ModernBluecurveHeaderBarFillStyle >> isActive: aBoolean [

	isActive := aBoolean
]

{ #category : 'testing' }
ModernBluecurveHeaderBarFillStyle >> isSolidFill [

	^ false
]

{ #category : 'testing' }
ModernBluecurveHeaderBarFillStyle >> isTranslucent [

	^ false
]

{ #category : 'private - tiles' }
ModernBluecurveHeaderBarFillStyle >> outerCapStripHeight: h borderWidth: bw scheme: s scale: scale [

	| key tileW form bits c1 c2 topCol botCol |
	tileW := 16.
	key := {
		       #bluecurveHeaderOuterCapTile.
		       (scale * 100) rounded.
		       { h. bw }.
		       s symbol.
		       ModernCairoStamps currentThemeKey }.
	^ ModernCairoStamps atKey: key ifAbsentPut: [
		  form := Form extent: tileW @ h depth: 32.
		  bits := form bits.
		  c1 := s headerbarActiveOuter1.
		  c2 := s headerbarActiveOuter2.
		  topCol := s headerbarActiveTop.
		  botCol := s headerbarActiveOuterBottom.
		  0 to: h - 1 do: [ :y |
			  | t col word |
			  col := y < bw
				         ifTrue: [ topCol ]
				         ifFalse: [
					         y >= (h - bw)
						         ifTrue: [ botCol ]
						         ifFalse: [
							         t := h <= 1
								              ifTrue: [ 0.5 ]
								              ifFalse: [ y asFloat / (h - 1) asFloat ].
							         t <= 0.80
								         ifTrue: [ c1 ]
								         ifFalse: [ ModernBluecurveScheme gtkMix: c1 with: c2 factor: (t - 0.80) / 0.20 ] ] ].
			  word := (255 bitShift: 24)
				          + (((col red * 255.0) rounded min: 255) bitShift: 16)
				          + (((col green * 255.0) rounded min: 255) bitShift: 8)
				          + ((col blue * 255.0) rounded min: 255).
			  0 to: tileW - 1 do: [ :x | bits at: y * tileW + x + 1 put: word ] ].
		  form ]
]

{ #category : 'accessing' }
ModernBluecurveHeaderBarFillStyle >> scheme [

	^ scheme
]

{ #category : 'accessing' }
ModernBluecurveHeaderBarFillStyle >> scheme: aScheme [

	scheme := aScheme
]

{ #category : 'accessing' }
ModernBluecurveHeaderBarFillStyle >> targetWindow [

	^ targetWindow
]

{ #category : 'accessing' }
ModernBluecurveHeaderBarFillStyle >> targetWindow: aWindow [

	targetWindow := aWindow
]
