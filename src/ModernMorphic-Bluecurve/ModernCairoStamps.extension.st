Extension { #name : 'ModernCairoStamps' }

{ #category : '*ModernMorphic-Bluecurve' }
ModernCairoStamps class >> bluecurveChoiceControlFormSetKind: kind selected: isSelected scheme: aScheme [
	"Answer a cached multi-scale FormSet (16..40 px) for Red Hat Bluecurve square checkboxes and circular radio buttons derived explicitly from aScheme"

	| s key |
	s := aScheme ifNil: [ ModernBluecurveScheme current ].
	key := {
		       #bluecurveChoiceControlFormSet.
		       100.
		       { kind. isSelected }.
		       s symbol.
		       self currentThemeKey }.
	^ self atKey: key ifAbsentPut: [
		  | forms |
		  forms := #( 16 20 24 32 40 ) collect: [ :px |
			           self
				           renderBluecurveChoiceControlKind: kind
				           selected: isSelected
				           size: px
				           scheme: s ].
		  FormSet extent: 16 @ 16 depth: 32 forms: forms ]
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernCairoStamps class >> bluecurveSwitchControlFormSetSelected: isSelected enabled: isEnabled scheme: aScheme [
	"Answer a cached multi-scale FormSet (28x16 @ 1x .. 70x40 @ 2.5x) for Red Hat Bluecurve GTK 3/4 rectangular [ I |   ] / [   | o ] switches (including insensitive switch:disabled variant) derived explicitly from aScheme"

	| s key |
	s := aScheme ifNil: [ ModernBluecurveScheme current ].
	key := {
		       #bluecurveSwitchControlFormSet.
		       100.
		       { isSelected. isEnabled }.
		       s symbol.
		       self currentThemeKey }.
	^ self atKey: key ifAbsentPut: [
		  | forms |
		  forms := #( 1 1.25 1.5 2 2.5 ) collect: [ :scale |
			           self
				           renderBluecurveSwitchSelected: isSelected
				           enabled: isEnabled
				           width: (28 * scale) rounded
				           height: (16 * scale) rounded
				           scheme: s ].
		  FormSet extent: 28 @ 16 depth: 32 forms: forms ]
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernCairoStamps class >> bluecurveSwitchControlFormSetSelected: isSelected scheme: aScheme [

	^ self
		  bluecurveSwitchControlFormSetSelected: isSelected
		  enabled: true
		  scheme: aScheme
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernCairoStamps class >> bluecurveWindowControlFormSetKind: kind state: state scheme: aScheme [
	"Answer a cached multi-scale FormSet (16..40 px) for Red Hat Bluecurve 3D beveled titlebar buttons derived explicitly from aScheme"

	| s key |
	s := aScheme ifNil: [ ModernBluecurveScheme current ].
	key := {
		       #bluecurveWindowControlFormSet.
		       100.
		       { kind. state }.
		       s symbol.
		       self currentThemeKey }.
	^ self atKey: key ifAbsentPut: [
		  | forms |
		  forms := #( 16 20 24 32 40 ) collect: [ :px |
			           self
				           renderBluecurveWindowControlKind: kind
				           state: state
				           size: px
				           scheme: s ].
		  FormSet extent: 16 @ 16 depth: 32 forms: forms ]
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernCairoStamps class >> bluecurveWindowControlPaletteState: state scheme: s [
	"Answer { fillTop. fillBottom. border. hi. lo. fg } from shade.css lines 166-192 & gtk-style.css lines 486-692"

	state = #passive ifTrue: [
		^ {
			  s headerbarBackdropButton1.
			  s headerbarBackdropButton2.
			  s headerbarBackdropButtonBorder.
			  Color transparent.
			  Color transparent.
			  s headerbarBackdropButtonIconColor } ].
	state = #over ifTrue: [
		^ {
			  (ModernBluecurveScheme gtkMix: s headerbarActiveButton1 with: s lightNormalColor factor: 0.5).
			  (ModernBluecurveScheme gtkMix: s headerbarActiveButton2 with: s lightNormalColor factor: 0.5).
			  s headerbarActiveButtonHoverBorder.
			  (ModernBluecurveScheme gtkMix: s headerbarActiveButtonShadowLight with: s lightNormalColor factor: 0.5).
			  (ModernBluecurveScheme gtkMix: s headerbarActiveButtonShadowDark with: s lightNormalColor factor: 0.5).
			  s headerbarActiveButtonHoverIconColor } ].
	^ {
		  s headerbarActiveButton1.
		  s headerbarActiveButton2.
		  s headerbarActiveButtonBorder.
		  s headerbarActiveButtonShadowLight.
		  s headerbarActiveButtonShadowDark.
		  s headerbarActiveButtonIconColor }
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernCairoStamps class >> drawBluecurveBevelSlider: sliderFrame borderWidth: bw enabled: isEnabled scheme: s on: canvas [

	| inner hi lo border fill |
	border := isEnabled
		          ifTrue: [ s darkerBorderColor ]
		          ifFalse: [ s mediumBorderColor ].
	fill := isEnabled
		        ifTrue: [ s bgColor ]
		        ifFalse: [ s insensitiveBgColor ].
	canvas fillRectangle: sliderFrame color: border.
	inner := sliderFrame insetBy: bw.
	canvas fillRectangle: inner color: fill.
	isEnabled ifFalse: [ ^ self ].
	hi := s boxShadowLightColor.
	lo := s boxShadowDarkColor.
	canvas
		fillRectangle: (inner topLeft extent: inner width @ bw) color: hi;
		fillRectangle: (inner topLeft extent: bw @ inner height) color: hi;
		fillRectangle: ((inner left + bw) @ (inner bottom - bw) extent: (inner width - bw) @ bw) color: lo;
		fillRectangle: ((inner right - bw) @ (inner top + bw) extent: bw @ (inner height - bw)) color: lo
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernCairoStamps class >> drawBluecurveBevelSlider: sliderFrame borderWidth: bw scheme: s on: canvas [

	^ self
		  drawBluecurveBevelSlider: sliderFrame
		  borderWidth: bw
		  enabled: true
		  scheme: s
		  on: canvas
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernCairoStamps class >> drawBluecurveSwitchCheckedTrough: activeRect borderWidth: bw height: h enabled: isEnabled scheme: s on: canvas [

	| topCol botCol lightCol darkCol ah barW barH bx by |
	isEnabled
		ifTrue: [
			topCol := s menuitemTopColor.
			botCol := s menuitemBottomColor.
			lightCol := s menuitemLightColor.
			darkCol := s menuitemDarkColor.
			ah := activeRect height.
			0 to: ah - 1 do: [ :dy |
				| t rowCol |
				t := ah <= 1
					     ifTrue: [ 0.5 ]
					     ifFalse: [ dy asFloat / (ah - 1) asFloat ].
				rowCol := ModernBluecurveScheme gtkMix: topCol with: botCol factor: t.
				canvas
					fillRectangle: (activeRect left @ (activeRect top + dy) extent: activeRect width @ 1)
					color: rowCol ].
			(activeRect width > (bw * 2) and: [ activeRect height > (bw * 2) ]) ifTrue: [
				canvas
					fillRectangle: (activeRect topLeft extent: activeRect width @ bw) color: lightCol;
					fillRectangle: (activeRect topLeft extent: bw @ activeRect height) color: lightCol;
					fillRectangle: ((activeRect left + bw) @ (activeRect bottom - bw) extent: (activeRect width - bw) @ bw) color: darkCol;
					fillRectangle: ((activeRect right - bw) @ (activeRect top + bw) extent: bw @ (activeRect height - bw)) color: darkCol ] ]
		ifFalse: [
			canvas fillRectangle: activeRect color: s insensitiveBgColor ].
	barW := bw max: (h * 0.09) rounded.
	barH := (activeRect height * 0.56) rounded max: 4.
	bx := (activeRect left + ((activeRect width - barW) // 2)) max: activeRect left + 1.
	by := (activeRect top + ((activeRect height - barH) // 2)) max: activeRect top + 1.
	canvas
		fillRectangle: (bx @ by extent: barW @ barH)
		color: (isEnabled ifTrue: [ Color white ] ifFalse: [ s insensitiveFgColor ])
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernCairoStamps class >> drawBluecurveSwitchCheckedTrough: activeRect borderWidth: bw height: h scheme: s on: canvas [

	^ self
		  drawBluecurveSwitchCheckedTrough: activeRect
		  borderWidth: bw
		  height: h
		  enabled: true
		  scheme: s
		  on: canvas
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernCairoStamps class >> drawBluecurveSwitchUncheckedTrough: troughRect centerY: cy height: h enabled: isEnabled scheme: s on: canvas form: form [

	| trough cx rOuter rInner fg |
	trough := isEnabled
		          ifTrue: [ s activeBgColor ]
		          ifFalse: [ s insensitiveBgColor ].
	canvas fillRectangle: troughRect color: trough.
	cx := troughRect left + (troughRect width / 2.0).
	rOuter := (troughRect height * 0.27) max: 2.2.
	rInner := (rOuter - ((h * 0.095) max: 1.25)) max: 0.8.
	fg := isEnabled
		      ifTrue: [ s buttonIconColor ]
		      ifFalse: [ s insensitiveFgColor ].
	troughRect top to: troughRect bottom - 1 do: [ :y |
		troughRect left to: troughRect right - 1 do: [ :x |
			| d cov |
			d := ((x + 0.5 - cx) squared + (y + 0.5 - cy) squared) sqrt.
			cov := (((0.5 - (d - rOuter)) min: 1.0) max: 0.0)
			       * (((0.5 - (rInner - d)) min: 1.0) max: 0.0).
			cov > 0.02 ifTrue: [
				| r g b |
				r := ((fg red * cov + (trough red * (1.0 - cov))) * 255.0) rounded min: 255.
				g := ((fg green * cov + (trough green * (1.0 - cov))) * 255.0) rounded min: 255.
				b := ((fg blue * cov + (trough blue * (1.0 - cov))) * 255.0) rounded min: 255.
				form pixelValueAt: x @ y put: (255 bitShift: 24) + (r bitShift: 16) + (g bitShift: 8) + b ] ] ]
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernCairoStamps class >> drawBluecurveSwitchUncheckedTrough: troughRect centerY: cy height: h scheme: s on: canvas form: form [

	^ self
		  drawBluecurveSwitchUncheckedTrough: troughRect
		  centerY: cy
		  height: h
		  enabled: true
		  scheme: s
		  on: canvas
		  form: form
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernCairoStamps class >> drawBluecurveWindowControlFallbackGlyphKind: kind on: form canvas: fCanvas inner: inner borderWidth: bw size: px color: fg [

	| c halfSw |
	c := px / 2.0.
	kind = #minimize ifTrue: [
		| barW barH bx by |
		barW := (px * 0.42) rounded max: 6.
		barH := (px * 0.16) rounded max: 2.
		bx := (c - (barW / 2.0)) rounded.
		by := (inner bottom - bw - barH - (px * 0.08)) rounded.
		fCanvas fillRectangle: (bx @ by extent: barW @ barH) color: fg.
		^ self ].
	kind = #maximize ifTrue: [
		| wBox bx by topBar |
		wBox := (px * 0.42) rounded max: 6.
		bx := (c - (wBox / 2.0)) rounded.
		by := (c - (wBox / 2.0)) rounded.
		topBar := (px * 0.13) rounded max: 2.
		fCanvas
			fillRectangle: (bx @ by extent: wBox @ topBar) color: fg;
			fillRectangle: (bx @ by extent: bw @ wBox) color: fg;
			fillRectangle: ((bx + wBox - bw) @ by extent: bw @ wBox) color: fg;
			fillRectangle: (bx @ (by + wBox - bw) extent: wBox @ bw) color: fg.
		^ self ].
	halfSw := ((px * 0.105) max: 1.5) / 2.0.
	inner top to: inner bottom - 1 do: [ :y |
		inner left to: inner right - 1 do: [ :x |
			| pxC pyC dist cov |
			pxC := x + 0.5 - c.
			pyC := y + 0.5 - c.
			dist := kind = #menu
				        ifTrue: [
					        | d |
					        d := px * 0.16.
					        (self segmentDistanceX: pxC y: pyC x1: d negated y1: d * -0.45 x2: 0.0 y2: d * 0.65) min:
						        (self segmentDistanceX: pxC y: pyC x1: 0.0 y1: d * 0.65 x2: d y2: d * -0.45) ]
				        ifFalse: [
					        kind = #close
						        ifTrue: [
							        | d |
							        d := px * 0.175.
							        (self segmentDistanceX: pxC y: pyC x1: d negated y1: d negated x2: d y2: d) min:
								        (self segmentDistanceX: pxC y: pyC x1: d y1: d negated x2: d negated y2: d) ]
						        ifFalse: [
							        self windowControlGlyphDistanceKind: kind x: pxC y: pyC size: px ] ].
			cov := ((halfSw + 0.5 - dist) min: 1.0) max: 0.0.
			cov > 0.01 ifTrue: [
				| bgCol r g b |
				bgCol := form colorAt: x @ y.
				r := ((fg red * cov + (bgCol red * (1.0 - cov))) * 255.0) rounded min: 255.
				g := ((fg green * cov + (bgCol green * (1.0 - cov))) * 255.0) rounded min: 255.
				b := ((fg blue * cov + (bgCol blue * (1.0 - cov))) * 255.0) rounded min: 255.
				form
					pixelValueAt: x @ y
					put: (255 bitShift: 24) + (r bitShift: 16) + (g bitShift: 8) + b ] ] ]
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernCairoStamps class >> renderBluecurveChoiceControlCairoKind: kind selected: isSelected size: px scheme: s [

	| surface accent border c |
	surface := AthensCairoSurface extent: px @ px.
	accent := s selectedBgColor.
	border := s darkerBorderColor.
	c := px / 2.0.
	surface drawDuring: [ :canvas |
		| stroke bw |
		canvas surface clear.
		bw := (px * 0.085) max: 1.2.
		kind = #checkbox
			ifTrue: [
				| inset box r halfBw strokeBox |
				inset := (px * 0.125) asFloat.
				box := inset @ inset extent: (px - (inset * 2.0)) @ (px - (inset * 2.0)).
				r := 0.6.
				canvas setPaint: Color white.
				canvas drawShape: (self cairoRoundedPathOn: surface rect: box radius: r).
				halfBw := bw / 2.0.
				strokeBox := (box left + halfBw) @ (box top + halfBw)
					             extent: (box width - bw) @ (box height - bw).
				stroke := canvas setStrokePaint: border.
				stroke width: bw.
				canvas drawShape:
					(self cairoRoundedPathOn: surface rect: strokeBox radius: ((r - halfBw) max: 0.0)).
				isSelected ifTrue: [
					stroke := canvas setStrokePaint: accent.
					stroke
						width: ((px * 0.13) max: 1.65);
						capRound;
						joinRound.
					canvas drawShape: (surface createPath: [ :b |
							 b
								 absolute;
								 moveToX: px * 0.28 Y: px * 0.52;
								 lineToX: px * 0.44 Y: px * 0.68;
								 lineToX: px * 0.73 Y: px * 0.33 ]) ] ]
			ifFalse: [
				| rOuter rRing rDot |
				rOuter := px * 0.375.
				canvas setPaint: Color white.
				canvas drawShape: (surface createPath: [ :b |
						 b
							 absolute;
							 moveToX: c + rOuter Y: c;
							 arcCenterX: c centerY: c radius: rOuter startAngle: 0.0 endAngle: Float twoPi;
							 close ]).
				rRing := rOuter - (bw / 2.0).
				stroke := canvas setStrokePaint: border.
				stroke width: bw.
				canvas drawShape: (surface createPath: [ :b |
						 b
							 absolute;
							 moveToX: c + rRing Y: c;
							 arcCenterX: c centerY: c radius: rRing startAngle: 0.0 endAngle: Float twoPi;
							 close ]).
				isSelected ifTrue: [
					rDot := px * 0.185.
					canvas setPaint: accent.
					canvas drawShape: (surface createPath: [ :b |
							 b
								 absolute;
								 moveToX: c + rDot Y: c;
								 arcCenterX: c centerY: c radius: rDot startAngle: 0.0 endAngle: Float twoPi;
								 close ]) ] ] ].
	^ self unpremultiplyForm: (self copySurfaceToForm: surface)
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernCairoStamps class >> renderBluecurveChoiceControlFallbackKind: kind selected: isSelected size: px scheme: s [
	"Pure-Form SDF fallback for Red Hat Bluecurve checkboxes and radio buttons"

	| form accent border c bw halfSw |
	form := Form extent: px @ px depth: 32.
	accent := s selectedBgColor.
	border := s darkerBorderColor.
	c := px / 2.0.
	bw := (px * 0.085) max: 1.2.
	halfSw := ((px * 0.13) max: 1.65) / 2.0.
	0 to: px - 1 do: [ :y |
		0 to: px - 1 do: [ :x |
			| pxC pyC outA outR outG outB |
			pxC := x + 0.5.
			pyC := y + 0.5.
			outA := 0.0.
			kind = #checkbox
				ifTrue: [
					| half dist outerCov innerCov bMix |
					half := px * 0.375.
					dist := self roundedBoxDistanceX: pxC - c y: pyC - c halfWidth: half halfHeight: half radius: 0.5.
					outerCov := ((0.5 - dist) min: 1.0) max: 0.0.
					outerCov > 0.0 ifTrue: [
						innerCov := ((0.5 - (dist + bw)) min: 1.0) max: 0.0.
						bMix := 1.0 - innerCov.
						outA := outerCov.
						outR := border red * bMix + innerCov.
						outG := border green * bMix + innerCov.
						outB := border blue * bMix + innerCov.
						(isSelected and: [ innerCov > 0.0 ]) ifTrue: [
							| checkDist checkCov |
							checkDist := (self segmentDistanceX: pxC y: pyC x1: px * 0.28 y1: px * 0.52 x2: px * 0.44 y2: px * 0.68)
								             min: (self segmentDistanceX: pxC y: pyC x1: px * 0.44 y1: px * 0.68 x2: px * 0.73 y2: px * 0.33).
							checkCov := (((halfSw + 0.5 - checkDist) min: 1.0) max: 0.0) * innerCov.
							outR := accent red * checkCov + (outR * (1.0 - checkCov)).
							outG := accent green * checkCov + (outG * (1.0 - checkCov)).
							outB := accent blue * checkCov + (outB * (1.0 - checkCov)) ] ] ]
				ifFalse: [
					| rOuter dist outerCov ringMix dotCov |
					rOuter := px * 0.375.
					dist := ((pxC - c) squared + (pyC - c) squared) sqrt - rOuter.
					outerCov := ((0.5 - dist) min: 1.0) max: 0.0.
					outerCov > 0.0 ifTrue: [
						ringMix := 1.0 - (((0.5 - (dist + bw)) min: 1.0) max: 0.0).
						outA := outerCov.
						outR := border red * ringMix + (1.0 - ringMix).
						outG := border green * ringMix + (1.0 - ringMix).
						outB := border blue * ringMix + (1.0 - ringMix).
						isSelected ifTrue: [
							dotCov := ((0.5 - (((pxC - c) squared + (pyC - c) squared) sqrt - (px * 0.185))) min: 1.0) max: 0.0.
							outR := accent red * dotCov + (outR * (1.0 - dotCov)).
							outG := accent green * dotCov + (outG * (1.0 - dotCov)).
							outB := accent blue * dotCov + (outB * (1.0 - dotCov)) ] ] ].
			outA > 0.002 ifTrue: [
				form
					pixelValueAt: x @ y
					put: (((outA * 255.0) rounded min: 255) bitShift: 24)
						+ (((outR * 255.0) rounded min: 255) bitShift: 16)
						+ (((outG * 255.0) rounded min: 255) bitShift: 8)
						+ ((outB * 255.0) rounded min: 255) ] ] ].
	^ form
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernCairoStamps class >> renderBluecurveChoiceControlKind: kind selected: isSelected size: px scheme: s [

	self isCairoAvailable ifTrue: [
		[
		^ self
			  renderBluecurveChoiceControlCairoKind: kind
			  selected: isSelected
			  size: px
			  scheme: s ]
			on: Error
			do: [ :e | "fall through to pure-Form SDF" ] ].
	^ self
		  renderBluecurveChoiceControlFallbackKind: kind
		  selected: isSelected
		  size: px
		  scheme: s
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernCairoStamps class >> renderBluecurveSwitchSelected: isSelected enabled: isEnabled width: w height: h scheme: s [
	"Red Hat Bluecurve GTK 3/4 rectangular [ I |   ] / [   | o ] beveled switch & switch:disabled insensitive variant (gtk-style.css lines 3600-3654 & shade.css lines 52-57)"

	| form canvas outerBorder bw pad outer mid sliderFrame cy |
	form := Form extent: w @ h depth: 32.
	canvas := FormCanvas on: form.
	outerBorder := isEnabled
		               ifFalse: [ s mediumBorderColor ]
		               ifTrue: [
			               isSelected
				               ifTrue: [ s menuitemBorderColor ]
				               ifFalse: [ s borderColor ] ].
	bw := (h / 16.0) rounded max: 1.
	pad := bw.
	outer := pad @ pad extent: (w - (pad * 2)) @ (h - (pad * 2)).
	mid := outer left + (outer width // 2).
	cy := outer top + (outer height / 2.0).
	canvas fillRectangle: outer color: outerBorder.
	isSelected
		ifTrue: [
			sliderFrame := mid @ outer top corner: outer right @ outer bottom.
			self
				drawBluecurveSwitchCheckedTrough:
					((outer left + bw) @ (outer top + bw) corner: mid @ (outer bottom - bw))
				borderWidth: bw
				height: h
				enabled: isEnabled
				scheme: s
				on: canvas ]
		ifFalse: [
			sliderFrame := outer left @ outer top corner: mid @ outer bottom.
			self
				drawBluecurveSwitchUncheckedTrough:
					(mid @ (outer top + bw) corner: (outer right - bw) @ (outer bottom - bw))
				centerY: cy
				height: h
				enabled: isEnabled
				scheme: s
				on: canvas
				form: form ].
	self
		drawBluecurveBevelSlider: sliderFrame
		borderWidth: bw
		enabled: isEnabled
		scheme: s
		on: canvas.
	^ form
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernCairoStamps class >> renderBluecurveSwitchSelected: isSelected width: w height: h scheme: s [

	^ self
		  renderBluecurveSwitchSelected: isSelected
		  enabled: true
		  width: w
		  height: h
		  scheme: s
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernCairoStamps class >> renderBluecurveWindowControlCairoKind: kind state: state size: px scheme: s [
	"Red Hat Bluecurve beveled 3D rectangular titlebar button with scheme-derived 135-deg gradient and matching glyphs (gtk-style.css lines 486-692)"

	| surface pal fillTop fillBottom border hi lo fg pad box bw c |
	surface := AthensCairoSurface extent: px @ px.
	pal := self bluecurveWindowControlPaletteState: state scheme: s.
	fillTop := pal at: 1.
	fillBottom := pal at: 2.
	border := pal at: 3.
	hi := pal at: 4.
	lo := pal at: 5.
	fg := pal at: 6.
	pad := (px * 0.08) rounded max: 1.
	bw := (px / 16.0) rounded max: 1.
	box := pad @ (pad + (bw // 2)) extent: (px - (pad * 2)) @ (px - (pad * 2) - (bw // 2)).
	c := px / 2.0.
	surface drawDuring: [ :canvas |
		| stroke inner gradPaint sw |
		canvas surface clear.
		canvas setPaint: border.
		canvas drawShape: (self cairoRoundedPathOn: surface rect: box radius: bw * 1.6).
		inner := box insetBy: bw.
		gradPaint := [
		             surface
			             createLinearGradient: {
					             (0.0 -> fillTop).
					             (1.0 -> fillBottom) }
			             start: (state = #passive
					              ifTrue: [ inner topCenter ]
					              ifFalse: [ inner topLeft ])
			             end: (state = #passive
					            ifTrue: [ inner bottomCenter ]
					            ifFalse: [ inner bottomRight ]) ]
			             on: Error
			             do: [ :e | ModernBluecurveScheme gtkMix: fillTop with: fillBottom factor: 0.5 ].
		canvas setPaint: gradPaint.
		canvas drawShape: (self cairoRoundedPathOn: surface rect: inner radius: bw * 0.8).
		hi isTransparent ifFalse: [
			canvas setPaint: hi.
			canvas drawShape: (surface createPath: [ :b |
					 b
						 absolute;
						 moveToX: inner left Y: inner top;
						 lineToX: inner right Y: inner top;
						 lineToX: inner right Y: inner top + bw;
						 lineToX: inner left + bw Y: inner top + bw;
						 lineToX: inner left + bw Y: inner bottom;
						 lineToX: inner left Y: inner bottom;
						 close ]) ].
		lo isTransparent ifFalse: [
			canvas setPaint: lo.
			canvas drawShape: (surface createPath: [ :b |
					 b
						 absolute;
						 moveToX: inner right Y: inner top + bw;
						 lineToX: inner right Y: inner bottom;
						 lineToX: inner left + bw Y: inner bottom;
						 lineToX: inner left + bw Y: inner bottom - bw;
						 lineToX: inner right - bw Y: inner bottom - bw;
						 lineToX: inner right - bw Y: inner top + bw;
						 close ]) ].
		sw := (px * 0.105) max: 1.5.
		kind = #close ifTrue: [
			| d |
			d := px * 0.175.
			stroke := canvas setStrokePaint: fg.
			stroke
				width: sw;
				capRound.
			canvas drawShape: (surface createPath: [ :b |
					 b
						 absolute;
						 moveToX: c - d Y: c - d;
						 lineToX: c + d Y: c + d;
						 moveToX: c + d Y: c - d;
						 lineToX: c - d Y: c + d ]) ].
		kind = #minimize ifTrue: [
			| barW barH bx by |
			barW := (px * 0.42) rounded max: 6.
			barH := (px * 0.16) rounded max: 2.
			bx := (c - (barW / 2.0)) rounded.
			by := (inner bottom - bw - barH - (px * 0.08)) rounded.
			canvas setPaint: fg.
			canvas drawShape: (self cairoRoundedPathOn: surface rect: (bx @ by extent: barW @ barH) radius: 0.0) ].
		kind = #maximize ifTrue: [
			| wBox bx by topBar |
			wBox := (px * 0.42) rounded max: 6.
			bx := (c - (wBox / 2.0)) rounded.
			by := (c - (wBox / 2.0)) rounded.
			topBar := (px * 0.13) rounded max: 2.
			canvas setPaint: fg.
			canvas drawShape: (self cairoRoundedPathOn: surface rect: (bx @ by extent: wBox @ topBar) radius: 0.0).
			stroke := canvas setStrokePaint: fg.
			stroke width: (bw asFloat max: 1.1).
			canvas drawShape: (self
					 cairoRoundedPathOn: surface
					 rect: ((bx + (bw / 2.0)) @ (by + (bw / 2.0)) extent: (wBox - bw) @ (wBox - bw))
					 radius: 0.0) ].
		kind = #menu ifTrue: [
			| d |
			d := px * 0.16.
			stroke := canvas setStrokePaint: fg.
			stroke
				width: sw;
				capRound;
				joinRound.
			canvas drawShape: (surface createPath: [ :b |
					 b
						 absolute;
						 moveToX: c - d Y: c - (d * 0.45);
						 lineToX: c Y: c + (d * 0.65);
						 lineToX: c + d Y: c - (d * 0.45) ]) ] ].
	^ self unpremultiplyForm: (self copySurfaceToForm: surface)
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernCairoStamps class >> renderBluecurveWindowControlFallbackKind: kind state: state size: px scheme: s [
	"Pure-Form fallback for Red Hat Bluecurve beveled rectangular titlebar controls with 135-deg gradient and matching minimize glyph"

	| form fCanvas pal fillTop fillBottom hi lo pad bw box inner diagDenom |
	form := Form extent: px @ px depth: 32.
	fCanvas := FormCanvas on: form.
	pal := self bluecurveWindowControlPaletteState: state scheme: s.
	fillTop := pal at: 1.
	fillBottom := pal at: 2.
	hi := pal at: 4.
	lo := pal at: 5.
	pad := (px * 0.08) rounded max: 1.
	bw := (px / 16.0) rounded max: 1.
	box := pad @ (pad + (bw // 2)) extent: (px - (pad * 2)) @ (px - (pad * 2) - (bw // 2)).
	inner := box insetBy: bw.
	fCanvas fillRectangle: box color: (pal at: 3).
	diagDenom := state = #passive
		             ifTrue: [ (inner height - 1) max: 1 ]
		             ifFalse: [ ((inner width - 1) + (inner height - 1)) max: 1 ].
	inner top to: inner bottom - 1 do: [ :y |
		inner left to: inner right - 1 do: [ :x |
			| t col r g b |
			t := (state = #passive
				      ifTrue: [ y - inner top ]
				      ifFalse: [ (x - inner left) + (y - inner top) ]) asFloat / diagDenom asFloat.
			col := ModernBluecurveScheme gtkMix: fillTop with: fillBottom factor: t.
			r := (col red * 255.0) rounded min: 255.
			g := (col green * 255.0) rounded min: 255.
			b := (col blue * 255.0) rounded min: 255.
			form pixelValueAt: x @ y put: (255 bitShift: 24) + (r bitShift: 16) + (g bitShift: 8) + b ] ].
	hi isTransparent ifFalse: [
		fCanvas
			fillRectangle: (inner topLeft extent: inner width @ bw) color: hi;
			fillRectangle: (inner topLeft extent: bw @ inner height) color: hi ].
	lo isTransparent ifFalse: [
		fCanvas
			fillRectangle: ((inner left + bw) @ (inner bottom - bw) extent: (inner width - bw) @ bw) color: lo;
			fillRectangle: ((inner right - bw) @ (inner top + bw) extent: bw @ (inner height - bw)) color: lo ].
	form
		pixelValueAt: box left @ box top put: 0;
		pixelValueAt: (box right - 1) @ box top put: 0;
		pixelValueAt: box left @ (box bottom - 1) put: 0;
		pixelValueAt: (box right - 1) @ (box bottom - 1) put: 0.
	self
		drawBluecurveWindowControlFallbackGlyphKind: kind
		on: form
		canvas: fCanvas
		inner: inner
		borderWidth: bw
		size: px
		color: (pal at: 6).
	^ form
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernCairoStamps class >> renderBluecurveWindowControlKind: kind state: state size: px scheme: s [

	self isCairoAvailable ifTrue: [
		[
		^ self
			  renderBluecurveWindowControlCairoKind: kind
			  state: state
			  size: px
			  scheme: s ]
			on: Error
			do: [ :e | "fall through to pure-Form fallback" ] ].
	^ self
		  renderBluecurveWindowControlFallbackKind: kind
		  state: state
		  size: px
		  scheme: s
]
