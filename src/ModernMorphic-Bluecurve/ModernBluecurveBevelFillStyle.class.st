"
I render Red Hat Bluecurve 3D beveled controls (`neeeeow/Bluecurve` `gtk-style.css`) at physical pixel resolution on both `FormCanvas` and HiDPI `ScalingCanvas`:

- `#button`: `1 px` `darkerBorderColor` outer frame with softened 1-px outer corners (`isTranslucent ^ true`), flat Bluecurve surface fill (`bgColor` normal, `prelightColor` hover, `activeBgColor` pressed/checked), `1 px` inner `#FFFFFF` top/left highlight and `boxShadowDarkColor` bottom/right shadow (inverted to inset bevel when `isPressed = true`);
- `#scrollbarThumb`: beveled Bluecurve scrollbar slider with 3 centered diagonal `///` etched grip ridges (`grabDarkColor` + `1 px` `#FFFFFF` specular offset) stepped in `bw`-aligned grid units so highlights never overlap at HiDPI;
- `#tabSelected` and `#tabNormal`: connected classic Bluecurve raised folder tabs (checked tab in `bgColor` with `#FFFFFF` top/left bevel highlight, `boxShadowDarkColor` right shadow, and open bottom flush with the tab panel; inactive tab recessed `2*bw` in `activeBgColor` with bottom border);
- `#progressBar`: vertical linear gradient (`progressbarTopColor -> progressbarBottomColor`) framed by `1 px` `progressbarBorderColor` and `1 px` inset `progressbarLightColor` / `progressbarDarkColor` bevel;
- **Dynamic scheme resolution**: theme-created instances keep `scheme = nil` and resolve `ModernBluecurveScheme current` via `role` at paint time so scheme switches repaint live everywhere, while explicit `scheme:` supports multi-scheme preview cards.

License: GNU General Public License v3.0 or later (`LICENSE-bluecurve`, `NOTICE`).
"
Class {
	#name : 'ModernBluecurveBevelFillStyle',
	#superclass : 'FillStyle',
	#instVars : [
		'kind',
		'role',
		'scheme',
		'fillColor',
		'borderColor',
		'highlightColor',
		'shadowColor',
		'accentColor',
		'isPressed',
		'inset'
	],
	#category : 'ModernMorphic-Bluecurve',
	#package : 'ModernMorphic-Bluecurve'
}

{ #category : 'instance creation' }
ModernBluecurveBevelFillStyle class >> buttonFill: aFillColor scheme: aScheme pressed: aBoolean [

	^ self new
		  kind: #button;
		  scheme: aScheme;
		  fillColor: aFillColor;
		  isPressed: aBoolean;
		  inset: 0;
		  yourself
]

{ #category : 'instance creation' }
ModernBluecurveBevelFillStyle class >> buttonRole: aRoleSymbol pressed: aBoolean [

	^ self new
		  kind: #button;
		  role: aRoleSymbol;
		  isPressed: aBoolean;
		  inset: 0;
		  yourself
]

{ #category : 'instance creation' }
ModernBluecurveBevelFillStyle class >> progressBar [

	^ self new
		  kind: #progressBar;
		  role: #progressBar;
		  isPressed: false;
		  inset: 0;
		  yourself
]

{ #category : 'instance creation' }
ModernBluecurveBevelFillStyle class >> progressBarForScheme: aScheme [

	^ self progressBar
		  scheme: aScheme;
		  yourself
]

{ #category : 'instance creation' }
ModernBluecurveBevelFillStyle class >> scrollbarThumbFill: aFillColor scheme: aScheme pressed: aBoolean [

	^ self new
		  kind: #scrollbarThumb;
		  scheme: aScheme;
		  fillColor: aFillColor;
		  isPressed: aBoolean;
		  inset: 0;
		  yourself
]

{ #category : 'instance creation' }
ModernBluecurveBevelFillStyle class >> scrollbarThumbRole: aRoleSymbol pressed: aBoolean [

	^ self new
		  kind: #scrollbarThumb;
		  role: aRoleSymbol;
		  isPressed: aBoolean;
		  inset: 0;
		  yourself
]

{ #category : 'instance creation' }
ModernBluecurveBevelFillStyle class >> tabForScheme: aScheme selected: isSelected [

	^ (self tabSelected: isSelected)
		  scheme: aScheme;
		  yourself
]

{ #category : 'instance creation' }
ModernBluecurveBevelFillStyle class >> tabSelected: isSelected [

	^ self new
		  kind: (isSelected ifTrue: [ #tabSelected ] ifFalse: [ #tabNormal ]);
		  role: (isSelected ifTrue: [ #tabSelected ] ifFalse: [ #tabNormal ]);
		  isPressed: false;
		  inset: 0;
		  yourself
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> accentColor [

	^ accentColor
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> accentColor: aColor [

	accentColor := aColor
]

{ #category : 'converting' }
ModernBluecurveBevelFillStyle >> asColor [

	^ self effectiveFillColor
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> borderColor [

	^ borderColor
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> borderColor: aColor [

	borderColor := aColor
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> color [

	^ self asColor
]

{ #category : 'private - drawing' }
ModernBluecurveBevelFillStyle >> drawBevelBox: physRect borderWidth: bw scheme: s on: physCanvas [

	| fill border hi lo inner topLeftCol bottomRightCol |
	fill := self effectiveFillColorForScheme: s.
	(physRect width <= (bw * 2) or: [ physRect height <= (bw * 2) ]) ifTrue: [
		^ physCanvas fillRectangle: physRect color: fill ].
	border := borderColor ifNil: [ s darkerBorderColor ].
	hi := highlightColor ifNil: [ s boxShadowLightColor ].
	lo := shadowColor ifNil: [ s boxShadowDarkColor ].
	"1-px softened outer corners matching Bluecurve GTK button frame (leaving 4 bw x bw corners transparent)"
	physCanvas
		fillRectangle: ((physRect left + bw) @ physRect top corner: (physRect right - bw) @ physRect bottom)
		color: border;
		fillRectangle: (physRect left @ (physRect top + bw) corner: physRect right @ (physRect bottom - bw))
		color: border.
	inner := physRect insetBy: bw.
	physCanvas fillRectangle: inner color: fill.
	topLeftCol := self isPressed
		              ifTrue: [ lo ]
		              ifFalse: [ hi ].
	bottomRightCol := self isPressed
		                  ifTrue: [ hi ]
		                  ifFalse: [ lo ].
	physCanvas
		fillRectangle: (inner left @ inner top extent: inner width @ bw)
		color: topLeftCol;
		fillRectangle: (inner left @ inner top extent: bw @ inner height)
		color: topLeftCol.
	inner width > bw ifTrue: [
		physCanvas
			fillRectangle: ((inner left + bw) @ (inner bottom - bw) extent: (inner width - bw) @ bw)
			color: bottomRightCol ].
	inner height > bw ifTrue: [
		physCanvas
			fillRectangle: ((inner right - bw) @ (inner top + bw) extent: bw @ (inner height - bw))
			color: bottomRightCol ]
]

{ #category : 'private - drawing' }
ModernBluecurveBevelFillStyle >> drawProgressBar: physRect borderWidth: bw scheme: s on: physCanvas [

	| fill border topCol botCol lightCol darkCol inner h |
	fill := self effectiveFillColorForScheme: s.
	(physRect width <= (bw * 2) or: [ physRect height <= (bw * 2) ]) ifTrue: [
		^ physCanvas fillRectangle: physRect color: fill ].
	border := borderColor ifNil: [ s progressbarBorderColor ].
	topCol := shadowColor ifNil: [ s progressbarTopColor ].
	botCol := highlightColor ifNil: [ s progressbarBottomColor ].
	lightCol := s progressbarLightColor.
	darkCol := s progressbarDarkColor.
	physCanvas fillRectangle: physRect color: border.
	inner := physRect insetBy: bw.
	h := inner height.
	0 to: h - 1 do: [ :dy |
		| t rowCol |
		t := h <= 1
			     ifTrue: [ 0.5 ]
			     ifFalse: [ dy asFloat / (h - 1) asFloat ].
		rowCol := ModernBluecurveScheme gtkMix: topCol with: botCol factor: t.
		physCanvas
			fillRectangle: (inner left @ (inner top + dy) extent: inner width @ 1)
			color: rowCol ].
	"gtk-style.css: box-shadow: inset -1px -1px @progressbar_dark_color, inset 1px 1px @progressbar_light_color"
	(inner width > (bw * 2) and: [ inner height > (bw * 2) ]) ifTrue: [
		physCanvas
			fillRectangle: (inner left @ inner top extent: inner width @ bw)
			color: lightCol;
			fillRectangle: (inner left @ inner top extent: bw @ inner height)
			color: lightCol;
			fillRectangle: ((inner left + bw) @ (inner bottom - bw) extent: (inner width - bw) @ bw)
			color: darkCol;
			fillRectangle: ((inner right - bw) @ (inner top + bw) extent: bw @ (inner height - bw))
			color: darkCol ]
]

{ #category : 'private - drawing' }
ModernBluecurveBevelFillStyle >> drawScrollbarGripRidgesIn: physRect borderWidth: bw scheme: s on: physCanvas [
	"Draw the 3 Bluecurve diagonal /// etched grip ridges centered on vertical or horizontal scrollbar sliders, stepping in bw-sized logical grid cells so dark and light pixels never overwrite each other at HiDPI"

	| isVertical span cross ridgeStep cx cy dark light halfUnits |
	isVertical := physRect height >= physRect width.
	span := isVertical
		        ifTrue: [ physRect height ]
		        ifFalse: [ physRect width ].
	cross := isVertical
		         ifTrue: [ physRect width ]
		         ifFalse: [ physRect height ].
	(span < (bw * 22) or: [ cross < (bw * 7) ]) ifTrue: [ ^ self ].
	ridgeStep := bw * 5.
	halfUnits := (((cross - (bw * 5)) // (bw * 2)) min: 2) max: 1.
	cx := physRect left + (physRect width // 2) - (bw // 2).
	cy := physRect top + (physRect height // 2) - (bw // 2).
	dark := accentColor ifNil: [ s grabDarkColor ].
	light := highlightColor ifNil: [ s grabLightColor ].
	#( -1 0 1 ) do: [ :idx |
		| offset |
		offset := idx * ridgeStep.
		0 - halfUnits to: halfUnits do: [ :u |
			| stepPx px py |
			stepPx := u * bw.
			isVertical
				ifTrue: [
					px := cx + stepPx.
					py := cy + offset - stepPx.
					physCanvas
						fillRectangle: (px @ py extent: bw @ bw) color: dark;
						fillRectangle: (px @ (py + bw) extent: bw @ bw) color: light ]
				ifFalse: [
					px := cx + offset - stepPx.
					py := cy + stepPx.
					physCanvas
						fillRectangle: (px @ py extent: bw @ bw) color: dark;
						fillRectangle: ((px + bw) @ py extent: bw @ bw) color: light ] ] ]
]

{ #category : 'private - drawing' }
ModernBluecurveBevelFillStyle >> drawTab: physRect selected: isSelected borderWidth: bw scheme: s on: physCanvas [

	| fill border hi lo topInset tabRect inner |
	fill := self effectiveFillColorForScheme: s.
	border := borderColor ifNil: [ s darkerBorderColor ].
	hi := highlightColor ifNil: [ s boxShadowLightColor ].
	lo := shadowColor ifNil: [ s boxShadowDarkColor ].
	topInset := isSelected
		            ifTrue: [ 0 ]
		            ifFalse: [ bw * 2 min: (physRect height // 4) ].
	tabRect := physRect left @ (physRect top + topInset) corner: physRect right @ physRect bottom.
	(tabRect width <= (bw * 2) or: [ tabRect height <= (bw * 2) ]) ifTrue: [
		^ physCanvas fillRectangle: tabRect color: fill ].
	physCanvas fillRectangle: tabRect color: fill.
	"Top, left, and right dark Bluecurve tab borders (1px softened top corners)"
	physCanvas
		fillRectangle: ((tabRect left + bw) @ tabRect top corner: (tabRect right - bw) @ (tabRect top + bw))
		color: border;
		fillRectangle: (tabRect left @ (tabRect top + bw) extent: bw @ (tabRect height - bw))
		color: border;
		fillRectangle: ((tabRect right - bw) @ (tabRect top + bw) extent: bw @ (tabRect height - bw))
		color: border.
	isSelected
		ifTrue: [
			"gtk-style.css lines 1996-2022: checked tab is pure @theme_bg_color with #ffffff top/left bevel highlight, @box_shadow_dark_color right shadow, and open bottom"
			inner := (tabRect left + bw) @ (tabRect top + bw) corner: (tabRect right - bw) @ tabRect bottom.
			(inner width > 0 and: [ inner height > 0 ]) ifTrue: [
				physCanvas
					fillRectangle: (inner left @ inner top extent: inner width @ (bw min: inner height))
					color: hi;
					fillRectangle: (inner left @ inner top extent: (bw min: inner width) @ inner height)
					color: hi.
				inner width > bw ifTrue: [
					physCanvas
						fillRectangle: ((inner right - bw) @ (inner top + bw) extent: bw @ ((inner height - bw) max: 0))
						color: lo ] ] ]
		ifFalse: [
			"gtk-style.css lines 1913-1973: inactive tab is @darker_color with top inner highlight, right inner shadow, and bottom border"
			inner := tabRect insetBy: bw.
			(inner width > 0 and: [ inner height > 0 ]) ifTrue: [
				physCanvas
					fillRectangle: (inner left @ inner top extent: inner width @ (bw min: inner height))
					color: hi.
				inner width > bw ifTrue: [
					physCanvas
						fillRectangle: ((inner right - bw) @ (inner top + bw) extent: bw @ ((inner height - bw) max: 0))
						color: lo ] ].
			physCanvas
				fillRectangle: (tabRect left @ (tabRect bottom - bw) extent: tabRect width @ bw)
				color: border ]
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> effectiveFillColor [

	^ self effectiveFillColorForScheme: self effectiveScheme
]

{ #category : 'private' }
ModernBluecurveBevelFillStyle >> effectiveFillColorForScheme: s [

	fillColor ifNotNil: [ ^ fillColor ].
	role = #disabled ifTrue: [ ^ s insensitiveBgColor ].
	role = #hover ifTrue: [ ^ s prelightColor ].
	(role = #pressed or: [ role = #tabNormal or: [ self isPressed ] ]) ifTrue: [
		^ s activeBgColor ].
	(role = #progressBar or: [ kind = #progressBar ]) ifTrue: [
		^ s selectedBgColor ].
	^ s bgColor
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> effectiveScheme [

	^ scheme ifNil: [ ModernBluecurveScheme current ]
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> fillColor [

	^ fillColor
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> fillColor: aColor [

	fillColor := aColor
]

{ #category : 'drawing' }
ModernBluecurveBevelFillStyle >> fillRectangle: aRectangle on: aCanvas [

	| targetRect pair physCanvas scale physRect bw s |
	(aRectangle width <= 0 or: [ aRectangle height <= 0 ]) ifTrue: [ ^ self ].
	targetRect := self inset > 0
		              ifTrue: [ aRectangle insetBy: self inset ]
		              ifFalse: [ aRectangle ].
	(targetRect width <= 0 or: [ targetRect height <= 0 ]) ifTrue: [ ^ self ].
	pair := ModernCairoStamps physicalCanvasAndScaleFor: aCanvas.
	physCanvas := pair first.
	scale := pair second.
	physRect := scale = 1
		            ifTrue: [ targetRect rounded ]
		            ifFalse: [
			            (targetRect origin * scale) rounded corner:
				            (targetRect corner * scale) rounded ].
	(physRect width <= 0 or: [ physRect height <= 0 ]) ifTrue: [ ^ self ].
	bw := (1 * scale) rounded max: 1.
	s := self effectiveScheme.
	kind = #tabSelected ifTrue: [
		^ self drawTab: physRect selected: true borderWidth: bw scheme: s on: physCanvas ].
	kind = #tabNormal ifTrue: [
		^ self drawTab: physRect selected: false borderWidth: bw scheme: s on: physCanvas ].
	kind = #progressBar ifTrue: [
		^ self drawProgressBar: physRect borderWidth: bw scheme: s on: physCanvas ].
	self drawBevelBox: physRect borderWidth: bw scheme: s on: physCanvas.
	kind = #scrollbarThumb ifTrue: [
		self drawScrollbarGripRidgesIn: physRect borderWidth: bw scheme: s on: physCanvas ]
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> highlightColor [

	^ highlightColor
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> highlightColor: aColor [

	highlightColor := aColor
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> inset [

	^ inset ifNil: [ 0 ]
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> inset: aNumber [

	inset := aNumber
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> isPressed [

	^ isPressed ifNil: [ false ]
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> isPressed: aBoolean [

	isPressed := aBoolean
]

{ #category : 'testing' }
ModernBluecurveBevelFillStyle >> isSolidFill [

	^ false
]

{ #category : 'testing' }
ModernBluecurveBevelFillStyle >> isTranslucent [
	"Bevel buttons leave 4 bw x bw corner pixels transparent, inactive tabs leave a 2*bw top inset transparent, and taskbar items support inset > 0; answering true ensures Morph>>areasRemainingToFill: repaints underlying pixels cleanly without trails"

	^ true
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> kind [

	^ kind ifNil: [ #button ]
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> kind: aSymbol [

	kind := aSymbol
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> role [

	^ role
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> role: aSymbol [

	role := aSymbol
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> scheme [

	^ scheme
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> scheme: aScheme [

	scheme := aScheme
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> shadowColor [

	^ shadowColor
]

{ #category : 'accessing' }
ModernBluecurveBevelFillStyle >> shadowColor: aColor [

	shadowColor := aColor
]
