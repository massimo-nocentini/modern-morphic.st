"
I am a bounded LRU stamp and 9-slice cache backed by standard `AthensCairoSurface` over uFFI, with an automatic pure-`Form` anti-aliased signed-distance fallback whenever Cairo FFI is unavailable or disabled.

## Alpha Discipline

Cairo `CAIRO_FORMAT_ARGB32` and Pharo 32-bit `Form` share native-endian ARGB32 32-bit words, differing only in alpha premultiplication:

- Stamps blitted directly onto `FormCanvas` / physical `ScalingCanvas` (`drawWindowShadowFor:...`, `drawRoundedBox:...`) stay premultiplied and are composited via **BitBlt Rule 34 (`Form blendAlphaScaled`, `rule: 34`)**, avoiding dark anti-aliased halos and bypassing `ScalingCanvas`'s 1x `WarpBlt` fallback.
- Stamps handed to generic Morphic (`ImageFillStyle`, `FormSet` window control icons, which Morphic composites with straight-alpha Rule 24) are un-premultiplied once when cached (`unpremultiplyForm:`).

## Cache Lifecycle

- Bounded LRU (`maxEntries`, default 128) keyed by `{ kind. scaleKey. geometryKey. colorKey. themeName }`.
- Every `AthensCairoSurface` is copied into a plain 32-bit `Form` immediately (`copySurfaceToForm:`), holding zero external C surface handles across GC or session boundaries.
- Registered with `SessionManager` (`startUp:`) to flush cached stamps and re-probe Cairo availability at each image start.
"
Class {
	#name : 'ModernCairoStamps',
	#superclass : 'Object',
	#classInstVars : [
		'entries',
		'clock',
		'maxEntries',
		'cairoSession',
		'cairoAvailable',
		'forceFallback',
		'lastThemeKey',
		'lastScaleKey',
		'emptyMarkerForm',
		'emptySwitchMarkerForm'
	],
	#category : 'ModernMorphic-Core',
	#package : 'ModernMorphic-Core'
}

{ #category : 'caching' }
ModernCairoStamps class >> atKey: aKey ifAbsentPut: aBlock [

	| dict tick value |
	self ensureEnvironmentCurrent.
	dict := self entries.
	tick := (clock ifNil: [ 0 ]) + 1.
	clock := tick.
	dict at: aKey ifPresent: [ :existing |
		existing at: 2 put: tick.
		^ existing first ].
	value := aBlock value.
	dict at: aKey put: { value. tick }.
	self evictToLimit.
	^ value
]

{ #category : 'blitting' }
ModernCairoStamps class >> blit3SliceHorizontal: stampForm slice: slice to: destRect on: physCanvas [
	"Blit a horizontal pill stamp (exact height, 3-sliced along X) using BitBlt Rule 34"

	| sw sh dw dh s dx0 dx1 dx2 |
	(destRect width <= 0 or: [ destRect height <= 0 ]) ifTrue: [ ^ self ].
	sw := stampForm width.
	sh := stampForm height.
	dw := destRect width.
	dh := destRect height min: sh.
	s := slice min: dw // 2.
	s <= 0 ifTrue: [ ^ self ].
	dx0 := destRect left.
	dx1 := destRect left + s.
	dx2 := destRect right - s.
	self
		blitPremultiplied: stampForm
		from: (0 @ 0 extent: s @ dh)
		at: dx0 @ destRect top
		on: physCanvas.
	self
		blitPremultiplied: stampForm
		from: ((sw - s) @ 0 extent: s @ dh)
		at: dx2 @ destRect top
		on: physCanvas.
	dx2 > dx1 ifTrue: [
		self
			blitTiledPremultiplied: stampForm
			from: (slice @ 0 corner: (sw - slice) @ dh)
			to: (dx1 @ destRect top corner: dx2 @ (destRect top + dh))
			on: physCanvas ]
]

{ #category : 'blitting' }
ModernCairoStamps class >> blit3SliceVertical: stampForm slice: slice to: destRect on: physCanvas [
	"Blit a vertical pill stamp (exact width, 3-sliced along Y) using BitBlt Rule 34"

	| sw sh dw dh s dy0 dy1 dy2 |
	(destRect width <= 0 or: [ destRect height <= 0 ]) ifTrue: [ ^ self ].
	sw := stampForm width.
	sh := stampForm height.
	dw := destRect width min: sw.
	dh := destRect height.
	s := slice min: dh // 2.
	s <= 0 ifTrue: [ ^ self ].
	dy0 := destRect top.
	dy1 := destRect top + s.
	dy2 := destRect bottom - s.
	self
		blitPremultiplied: stampForm
		from: (0 @ 0 extent: dw @ s)
		at: destRect left @ dy0
		on: physCanvas.
	self
		blitPremultiplied: stampForm
		from: (0 @ (sh - s) extent: dw @ s)
		at: destRect left @ dy2
		on: physCanvas.
	dy2 > dy1 ifTrue: [
		self
			blitTiledPremultiplied: stampForm
			from: (0 @ slice corner: dw @ (sh - slice))
			to: (destRect left @ dy1 corner: (destRect left + dw) @ dy2)
			on: physCanvas ]
]

{ #category : 'blitting' }
ModernCairoStamps class >> blit9Slice: stampForm slice: slice to: destRect on: physCanvas [
	"Blit a premultiplied 9-slice stamp onto physCanvas using BitBlt Rule 34 (Form blendAlphaScaled). Stretches or tiles middle edges cleanly"

	| sw sh dw dh s sx0 sx1 sx2 sy0 sy1 sy2 dx0 dx1 dx2 dy0 dy1 dy2 |
	(destRect width <= 0 or: [ destRect height <= 0 ]) ifTrue: [ ^ self ].
	sw := stampForm width.
	sh := stampForm height.
	dw := destRect width.
	dh := destRect height.
	s := (slice min: dw // 2) min: dh // 2.
	s <= 0 ifTrue: [
		^ self
			  blitStretchedPremultiplied: stampForm
			  from: (0 @ 0 corner: sw @ sh)
			  to: destRect
			  on: physCanvas ].
	sx0 := 0.
	sx1 := slice.
	sx2 := sw - slice.
	sy0 := 0.
	sy1 := slice.
	sy2 := sh - slice.
	dx0 := destRect left.
	dx1 := destRect left + s.
	dx2 := destRect right - s.
	dy0 := destRect top.
	dy1 := destRect top + s.
	dy2 := destRect bottom - s.
	"4 corners (1:1 physical pixels when s = slice)"
	self
		blitPremultiplied: stampForm
		from: (sx0 @ sy0 extent: s @ s)
		at: dx0 @ dy0
		on: physCanvas.
	self
		blitPremultiplied: stampForm
		from: ((sw - s) @ sy0 extent: s @ s)
		at: dx2 @ dy0
		on: physCanvas.
	self
		blitPremultiplied: stampForm
		from: (sx0 @ (sh - s) extent: s @ s)
		at: dx0 @ dy2
		on: physCanvas.
	self
		blitPremultiplied: stampForm
		from: ((sw - s) @ (sh - s) extent: s @ s)
		at: dx2 @ dy2
		on: physCanvas.
	"Top and bottom edges"
	dx2 > dx1 ifTrue: [
		self
			blitHorizontalStrip: stampForm
			from: (sx1 @ sy0 corner: sx2 @ (sy0 + s))
			to: (dx1 @ dy0 corner: dx2 @ dy1)
			on: physCanvas.
		self
			blitHorizontalStrip: stampForm
			from: (sx1 @ (sh - s) corner: sx2 @ sh)
			to: (dx1 @ dy2 corner: dx2 @ destRect bottom)
			on: physCanvas ].
	"Left and right edges"
	dy2 > dy1 ifTrue: [
		self
			blitVerticalStrip: stampForm
			from: (sx0 @ sy1 corner: (sx0 + s) @ sy2)
			to: (dx0 @ dy1 corner: dx1 @ dy2)
			on: physCanvas.
		self
			blitVerticalStrip: stampForm
			from: ((sw - s) @ sy1 corner: sw @ sy2)
			to: (dx2 @ dy1 corner: destRect right @ dy2)
			on: physCanvas ].
	"Center"
	(dx2 > dx1 and: [ dy2 > dy1 ]) ifTrue: [
		self
			blitCenterSample: stampForm
			at: sx1 @ sy1
			to: (dx1 @ dy1 corner: dx2 @ dy2)
			on: physCanvas ]
]

{ #category : 'blitting' }
ModernCairoStamps class >> blitCenterSample: stampForm at: samplePoint to: destRect on: physCanvas [
	"Fast single-call fill for the uniform center of a 9-slice stamp (both opaque and translucent)"

	| word alpha r g b half |
	word := stampForm pixelValueAt: samplePoint.
	alpha := (word bitShift: -24) bitAnd: 16rFF.
	alpha = 0 ifTrue: [ ^ self ].
	alpha = 255 ifTrue: [
		r := (word bitShift: -16) bitAnd: 16rFF.
		g := (word bitShift: -8) bitAnd: 16rFF.
		b := word bitAnd: 16rFF.
		^ physCanvas
			  fillRectangle: destRect
			  color: (Color r: r g: g b: b range: 255) ].
	half := alpha bitShift: -1.
	r := ((((word bitShift: -16) bitAnd: 16rFF) * 255 + half) // alpha) min: 255.
	g := ((((word bitShift: -8) bitAnd: 16rFF) * 255 + half) // alpha) min: 255.
	b := (((word bitAnd: 16rFF) * 255 + half) // alpha) min: 255.
	physCanvas
		fillRectangle: destRect
		color: ((Color r: r g: g b: b range: 255) alpha: alpha / 255.0)
]

{ #category : 'blitting' }
ModernCairoStamps class >> blitHorizontalStrip: stampForm from: srcRect to: destRect on: physCanvas [

	self
		blitTiledPremultiplied: stampForm
		from: srcRect
		to: destRect
		on: physCanvas
]

{ #category : 'blitting' }
ModernCairoStamps class >> blitPremultiplied: aForm from: srcRect at: destOrigin on: physCanvas [

	(srcRect width <= 0 or: [ srcRect height <= 0 ]) ifTrue: [ ^ self ].
	physCanvas
		image: aForm
		at: destOrigin
		sourceRect: srcRect
		rule: 34
]

{ #category : 'blitting' }
ModernCairoStamps class >> blitStretchedPremultiplied: stampForm from: srcRect to: destRect on: physCanvas [

	| sub scaled |
	sub := stampForm copy: srcRect.
	scaled := sub scaledToExactSize: destRect extent.
	self
		blitPremultiplied: scaled
		from: scaled boundingBox
		at: destRect origin
		on: physCanvas
]

{ #category : 'blitting' }
ModernCairoStamps class >> blitTiledPremultiplied: stampForm from: srcRect to: destRect on: physCanvas [

	| clip tileW tileH y |
	clip := (physCanvas respondsTo: #clipRect)
		        ifTrue: [ physCanvas clipRect ]
		        ifFalse: [ destRect ].
	(destRect intersects: clip) ifFalse: [ ^ self ].
	tileW := srcRect width max: 1.
	tileH := srcRect height max: 1.
	y := destRect top.
	[ y < destRect bottom ] whileTrue: [
		| h x |
		h := tileH min: destRect bottom - y.
		(y + h > clip top and: [ y < clip bottom ]) ifTrue: [
			x := destRect left.
			[ x < destRect right ] whileTrue: [
				| w |
				w := tileW min: destRect right - x.
				(x + w > clip left and: [ x < clip right ]) ifTrue: [
					self
						blitPremultiplied: stampForm
						from: (srcRect origin extent: w @ h)
						at: x @ y
						on: physCanvas ].
				x := x + w ] ].
		y := y + h ]
]

{ #category : 'blitting' }
ModernCairoStamps class >> blitVerticalStrip: stampForm from: srcRect to: destRect on: physCanvas [

	self
		blitTiledPremultiplied: stampForm
		from: srcRect
		to: destRect
		on: physCanvas
]

{ #category : 'caching' }
ModernCairoStamps class >> cacheSize [

	^ self entries size
]

{ #category : 'private - cairo' }
ModernCairoStamps class >> cairoRoundedPathOn: surface rect: aRect radius: radius [

	| x y w h r |
	x := aRect left asFloat.
	y := aRect top asFloat.
	w := aRect width asFloat.
	h := aRect height asFloat.
	r := ((radius asFloat min: w / 2.0) min: h / 2.0) max: 0.0.
	^ surface createPath: [ :builder |
		  builder absolute.
		  r <= 0.01
			  ifTrue: [
				  builder
					  moveToX: x Y: y;
					  lineToX: x + w Y: y;
					  lineToX: x + w Y: y + h;
					  lineToX: x Y: y + h;
					  close ]
			  ifFalse: [
				  builder
					  moveToX: x + r Y: y;
					  lineToX: x + w - r Y: y;
					  arcCenterX: x + w - r
					  centerY: y + r
					  radius: r
					  startAngle: Float halfPi negated
					  endAngle: 0.0;
					  lineToX: x + w Y: y + h - r;
					  arcCenterX: x + w - r
					  centerY: y + h - r
					  radius: r
					  startAngle: 0.0
					  endAngle: Float halfPi;
					  lineToX: x + r Y: y + h;
					  arcCenterX: x + r
					  centerY: y + h - r
					  radius: r
					  startAngle: Float halfPi
					  endAngle: Float pi;
					  lineToX: x Y: y + r;
					  arcCenterX: x + r
					  centerY: y + r
					  radius: r
					  startAngle: Float pi
					  endAngle: Float pi * 1.5;
					  close ] ]
]

{ #category : 'private - keys' }
ModernCairoStamps class >> colorKeyOf: aColor [

	aColor ifNil: [ ^ 0 ].
	^ aColor pixelValueForDepth: 32
]

{ #category : 'private - cairo' }
ModernCairoStamps class >> copySurfaceToForm: anAthensCairoSurface [
	"Copy the premultiplied ARGB32 pixels out of anAthensCairoSurface into a plain Pharo Form so zero external C handles live in the cache"

	| surfaceForm copy |
	surfaceForm := anAthensCairoSurface asForm.
	copy := Form extent: surfaceForm extent depth: 32.
	copy bits
		replaceFrom: 1
		to: copy bits size
		with: surfaceForm bits
		startingAt: 1.
	^ copy
]

{ #category : 'stamps - corners' }
ModernCairoStamps class >> cornerCoverageRadius: physRadius cornerIndex: cornerIndex borderWidth: physBorderWidth [
	"Answer { outerAlphaByteArray. borderAlphaByteArray } for an m x m physical corner quadrant (cornerIndex: 1=topLeft, 2=bottomLeft, 3=bottomRight, 4=topRight)"

	| m key |
	m := physRadius max: 2.
	key := {
		       #cornerCoverage.
		       1.
		       { m. cornerIndex. physBorderWidth }.
		       0.
		       self currentThemeKey }.
	^ self atKey: key ifAbsentPut: [
		  self
			  renderCornerCoverageSize: m
			  cornerIndex: cornerIndex
			  borderWidth: physBorderWidth ]
]

{ #category : 'private - keys' }
ModernCairoStamps class >> currentDisplayScaleKey [

	^ ([ (UITheme current displayScaleFactor * 100) rounded ]
		   on: Error
		   do: [ :e | 100 ])
]

{ #category : 'private - keys' }
ModernCairoStamps class >> currentThemeKey [

	| theme |
	theme := UITheme current.
	(theme respondsTo: #stampCacheThemeKey) ifTrue: [ ^ theme stampCacheThemeKey ].
	^ theme class name
]

{ #category : 'drawing' }
ModernCairoStamps class >> drawRoundedBox: logicalRect radius: logicalRadius fillColor: fillColor borderColor: borderColor borderWidth: logicalBorderWidth on: aCanvas [
	"Draw an anti-aliased rounded box at physical canvas resolution using a cached 9-slice stamp + BitBlt Rule 34"

	| pair physCanvas scale physRect physRadius physBorder slice core stampSize key stamp |
	pair := self physicalCanvasAndScaleFor: aCanvas.
	physCanvas := pair first.
	scale := pair second.
	physRect := scale = 1
		            ifTrue: [ logicalRect rounded ]
		            ifFalse: [
			            (logicalRect origin * scale) rounded corner:
				            (logicalRect corner * scale) rounded ].
	(physRect width <= 0 or: [ physRect height <= 0 ]) ifTrue: [ ^ self ].
	physRadius := ((logicalRadius * scale) rounded min:
		               (physRect width min: physRect height) // 2) max: 0.
	physBorder := logicalBorderWidth <= 0
		              ifTrue: [ 0 ]
		              ifFalse: [ (logicalBorderWidth * scale) rounded max: 1 ].
	slice := (physRadius + physBorder + 2) max: 4.
	core := 32.
	stampSize := slice * 2 + core.
	"Vertical pills (e.g. 8 px vertical scrollbar thumbs): 3-slice along Y so resizing thumb height never churns the cache"
	(physRect width < (slice * 2) and: [ physRect height >= (slice * 2) ])
		ifTrue: [
			key := {
				       #rounded3SliceV.
				       (scale * 100) rounded.
				       { physRect width. physRadius. physBorder }.
				       { (self colorKeyOf: fillColor). (self colorKeyOf: borderColor) }.
				       self currentThemeKey }.
			stamp := self atKey: key ifAbsentPut: [
				         self
					         renderRoundedStampExtent: physRect width @ stampSize
					         radius: physRadius
					         fillColor: fillColor
					         borderColor: borderColor
					         borderWidth: physBorder ].
			^ self
				  blit3SliceVertical: stamp
				  slice: slice
				  to: physRect
				  on: physCanvas ].
	"Horizontal pills (e.g. 8 px horizontal scrollbar thumbs): 3-slice along X"
	(physRect height < (slice * 2) and: [ physRect width >= (slice * 2) ])
		ifTrue: [
			key := {
				       #rounded3SliceH.
				       (scale * 100) rounded.
				       { physRect height. physRadius. physBorder }.
				       { (self colorKeyOf: fillColor). (self colorKeyOf: borderColor) }.
				       self currentThemeKey }.
			stamp := self atKey: key ifAbsentPut: [
				         self
					         renderRoundedStampExtent: stampSize @ physRect height
					         radius: physRadius
					         fillColor: fillColor
					         borderColor: borderColor
					         borderWidth: physBorder ].
			^ self
				  blit3SliceHorizontal: stamp
				  slice: slice
				  to: physRect
				  on: physCanvas ].
	"Tiny capsules narrower than 2*slice on BOTH axes"
	(physRect width < (slice * 2) and: [ physRect height < (slice * 2) ])
		ifTrue: [
			key := {
				       #roundedExact.
				       (scale * 100) rounded.
				       { physRect width. physRect height. physRadius. physBorder }.
				       { (self colorKeyOf: fillColor). (self colorKeyOf: borderColor) }.
				       self currentThemeKey }.
			stamp := self atKey: key ifAbsentPut: [
				         self
					         renderRoundedStampExtent: physRect extent
					         radius: physRadius
					         fillColor: fillColor
					         borderColor: borderColor
					         borderWidth: physBorder ].
			^ self
				  blitPremultiplied: stamp
				  from: stamp boundingBox
				  at: physRect origin
				  on: physCanvas ].
	key := {
		       #rounded9Slice.
		       (scale * 100) rounded.
		       { stampSize. physRadius. physBorder }.
		       { (self colorKeyOf: fillColor). (self colorKeyOf: borderColor) }.
		       self currentThemeKey }.
	stamp := self atKey: key ifAbsentPut: [
		         self
			         renderRoundedStampExtent: stampSize @ stampSize
			         radius: physRadius
			         fillColor: fillColor
			         borderColor: borderColor
			         borderWidth: physBorder ].
	self
		blit9Slice: stamp
		slice: slice
		to: physRect
		on: physCanvas
]

{ #category : 'drawing' }
ModernCairoStamps class >> drawWindowShadowFor: aSystemWindow spread: logicalSpread offsetY: logicalOffsetY radius: logicalRadius maxAlpha: maxAlpha on: aCanvas [
	"Draw a smooth diffuse 9-slice window drop shadow outside aSystemWindow bounds using BitBlt Rule 34"

	| pair physCanvas scale winBounds physWin spread dy radius pad core stampSize slice key stamp outerRect |
	maxAlpha <= 0.005 ifTrue: [ ^ self ].
	pair := self physicalCanvasAndScaleFor: aCanvas.
	physCanvas := pair first.
	scale := pair second.
	winBounds := aSystemWindow bounds.
	physWin := scale = 1
		           ifTrue: [ winBounds rounded ]
		           ifFalse: [
			           (winBounds origin * scale) rounded corner:
				           (winBounds corner * scale) rounded ].
	(physWin width <= 4 or: [ physWin height <= 4 ]) ifTrue: [ ^ self ].
	spread := (logicalSpread * scale) rounded max: 4.
	dy := (logicalOffsetY * scale) rounded.
	radius := (logicalRadius * scale) rounded max: 4.
	pad := spread + dy abs + 2.
	slice := pad + radius + 2.
	core := 32.
	stampSize := slice * 2 + core.
	key := {
		       #windowShadow9Slice.
		       (scale * 100) rounded.
		       { stampSize. pad. dy. spread. radius }.
		       (maxAlpha * 1000) rounded.
		       self currentThemeKey }.
	stamp := self atKey: key ifAbsentPut: [
		         self
			         renderShadowStampSize: stampSize
			         pad: pad
			         offsetY: dy
			         spread: spread
			         radius: radius
			         maxAlpha: maxAlpha ].
	outerRect := physWin expandBy: pad.
	"Blit ONLY the 8 outer ring slices around physWin + small corner overlap for rounded corners so we never touch the interior of the window"
	self
		blitShadowRing: stamp
		slice: slice
		pad: pad
		radius: radius
		outerRect: outerRect
		on: physCanvas
]

{ #category : 'blitting' }
ModernCairoStamps class >> blitShadowRing: stampForm slice: slice pad: pad radius: radius outerRect: outerRect on: physCanvas [
	"Blit the 8 outer slices of a 9-slice window shadow stamp around the window (skipping the empty interior center)"

	| sw sh dw dh s sx1 sx2 sy1 sy2 dx0 dx1 dx2 dy0 dy1 dy2 edgeDepth |
	sw := stampForm width.
	sh := stampForm height.
	dw := outerRect width.
	dh := outerRect height.
	s := (slice min: dw // 2) min: dh // 2.
	s <= 0 ifTrue: [ ^ self ].
	edgeDepth := (pad + 2) min: s.
	sx1 := slice.
	sx2 := sw - slice.
	sy1 := slice.
	sy2 := sh - slice.
	dx0 := outerRect left.
	dx1 := outerRect left + s.
	dx2 := outerRect right - s.
	dy0 := outerRect top.
	dy1 := outerRect top + s.
	dy2 := outerRect bottom - s.
	"4 corners (include rounded corner inset)"
	self blitPremultiplied: stampForm from: (0 @ 0 extent: s @ s) at: dx0 @ dy0 on: physCanvas.
	self blitPremultiplied: stampForm from: ((sw - s) @ 0 extent: s @ s) at: dx2 @ dy0 on: physCanvas.
	self blitPremultiplied: stampForm from: (0 @ (sh - s) extent: s @ s) at: dx0 @ dy2 on: physCanvas.
	self blitPremultiplied: stampForm from: ((sw - s) @ (sh - s) extent: s @ s) at: dx2 @ dy2 on: physCanvas.
	"4 straight outer bands (depth = pad + 2, strictly outside window straight edges)"
	dx2 > dx1 ifTrue: [
		self
			blitHorizontalStrip: stampForm
			from: (sx1 @ 0 corner: sx2 @ edgeDepth)
			to: (dx1 @ dy0 corner: dx2 @ (dy0 + edgeDepth))
			on: physCanvas.
		self
			blitHorizontalStrip: stampForm
			from: (sx1 @ (sh - edgeDepth) corner: sx2 @ sh)
			to: (dx1 @ (outerRect bottom - edgeDepth) corner: dx2 @ outerRect bottom)
			on: physCanvas ].
	dy2 > dy1 ifTrue: [
		self
			blitVerticalStrip: stampForm
			from: (0 @ sy1 corner: edgeDepth @ sy2)
			to: (dx0 @ dy1 corner: (dx0 + edgeDepth) @ dy2)
			on: physCanvas.
		self
			blitVerticalStrip: stampForm
			from: ((sw - edgeDepth) @ sy1 corner: sw @ sy2)
			to: ((outerRect right - edgeDepth) @ dy1 corner: outerRect right @ dy2)
			on: physCanvas ]
]

{ #category : 'caching' }
ModernCairoStamps class >> emptyMarkerForm [
	"Answer a shared transparent 16x16 Form so CheckboxButtonMorph does not double-draw a legacy marker bitmap over ModernCairoStamps vector choice controls"

	^ emptyMarkerForm ifNil: [ emptyMarkerForm := Form extent: 16 @ 16 depth: 32 ]
]

{ #category : 'caching' }
ModernCairoStamps class >> emptySwitchMarkerForm [
	"Answer a shared transparent 28x16 Form so CheckboxButtonMorph auto-sizes to GTK4 GtkSwitch pill geometry"

	^ emptySwitchMarkerForm ifNil: [ emptySwitchMarkerForm := Form extent: 28 @ 16 depth: 32 ]
]

{ #category : 'caching' }
ModernCairoStamps class >> ensureEnvironmentCurrent [

	| themeKey scaleKey |
	themeKey := self currentThemeKey.
	scaleKey := self currentDisplayScaleKey.
	(lastThemeKey notNil and: [
		 lastThemeKey ~= themeKey or: [ lastScaleKey ~= scaleKey ] ]) ifTrue: [
		entries := Dictionary new.
		clock := 0 ].
	lastThemeKey := themeKey.
	lastScaleKey := scaleKey
]

{ #category : 'caching' }
ModernCairoStamps class >> entries [

	^ entries ifNil: [ entries := Dictionary new ]
]

{ #category : 'caching' }
ModernCairoStamps class >> evictToLimit [

	| limit dict |
	limit := self maxEntries.
	dict := self entries.
	[ dict size > limit ] whileTrue: [
		| oldestKey oldestTick |
		oldestKey := nil.
		oldestTick := SmallInteger maxVal.
		dict keysAndValuesDo: [ :k :entry |
			entry second < oldestTick ifTrue: [
				oldestTick := entry second.
				oldestKey := k ] ].
		oldestKey ifNil: [ ^ self ].
		dict removeKey: oldestKey ifAbsent: [  ] ]
]

{ #category : 'caching' }
ModernCairoStamps class >> flushCache [

	entries := Dictionary new.
	clock := 0.
	emptyMarkerForm := nil.
	emptySwitchMarkerForm := nil.
	lastThemeKey := self currentThemeKey.
	lastScaleKey := self currentDisplayScaleKey
]

{ #category : 'testing - support' }
ModernCairoStamps class >> forceFallback [

	^ forceFallback ifNil: [ false ]
]

{ #category : 'testing - support' }
ModernCairoStamps class >> forceFallbackDuring: aBlock [
	"Force the pure-Form SDF fallback (simulating a VM without libcairo) during aBlock, flushing cached entries around the run"

	| previous |
	previous := self forceFallback.
	forceFallback := true.
	self flushCache.
	^ [ aBlock value ] ensure: [
		  forceFallback := previous.
		  self flushCache ]
]

{ #category : 'class initialization' }
ModernCairoStamps class >> initialize [

	self flushCache.
	[ SessionManager default unregisterClassNamed: self name ]
		on: Error
		do: [ :e |  ].
	SessionManager default registerUserClassNamed: self name
]

{ #category : 'testing' }
ModernCairoStamps class >> isCairoAvailable [
	"Answer whether standard Athens-Cairo FFI can create a surface in this session"

	self forceFallback ifTrue: [ ^ false ].
	ModernMorphic useCairoStamps ifFalse: [ ^ false ].
	cairoSession == Smalltalk session ifTrue: [ ^ cairoAvailable == true ].
	cairoAvailable := [
	                  (Smalltalk globals at: #AthensCairoSurface ifAbsent: [ nil ])
		                  ifNil: [ false ]
		                  ifNotNil: [ :cls |
			                  | probe |
			                  probe := cls extent: 2 @ 2.
			                  probe asForm width = 2 ] ]
		                  on: Error
		                  do: [ :e | false ].
	cairoSession := Smalltalk session.
	^ cairoAvailable
]

{ #category : 'caching' }
ModernCairoStamps class >> lruKeys [
	"Answer the current keys in oldest-to-newest LRU order (for SUnit verification)"

	^ (self entries associations asArray sorted: [ :a :b |
		   a value second <= b value second ]) collect: [ :assoc | assoc key ]
]

{ #category : 'caching' }
ModernCairoStamps class >> maxEntries [

	^ maxEntries ifNil: [ maxEntries := 128 ]
]

{ #category : 'caching' }
ModernCairoStamps class >> maxEntries: anInteger [

	maxEntries := anInteger max: 4.
	self evictToLimit
]

{ #category : 'private' }
ModernCairoStamps class >> physicalCanvasAndScaleFor: aCanvas [

	^ (self physicalCanvasOrNilFor: aCanvas) ifNil: [ { aCanvas. 1 } ]
]

{ #category : 'private' }
ModernCairoStamps class >> physicalCanvasOrNilFor: aCanvas [
	"Unwrap FormCanvas or a ScalingCanvas directly backed by a FormCanvas; answer nil for filter PluggableCanvas subclasses (AlphaBlendingCanvas, ShadowDrawingCanvas, etc.)"

	(aCanvas isKindOf: FormCanvas) ifTrue: [ ^ { aCanvas. 1 } ].
	((aCanvas respondsTo: #formCanvas) and: [
		 (aCanvas respondsTo: #scale) and: [
			 aCanvas formCanvas isKindOf: FormCanvas ] ]) ifTrue: [
		^ { aCanvas formCanvas. aCanvas scale } ].
	^ nil
]

{ #category : 'alpha' }
ModernCairoStamps class >> premultipliedWordAlpha: a red: r green: g blue: b [
	"Build a premultiplied ARGB32 32-bit word from straight 0..255 components"

	<llvmAot>
	<llvmAotType: #a as: #SmallInteger>
	<llvmAotType: #r as: #SmallInteger>
	<llvmAotType: #g as: #SmallInteger>
	<llvmAotType: #b as: #SmallInteger>
	| pr pg pb |
	a <= 0 ifTrue: [ ^ 0 ].
	a >= 255 ifTrue: [
		^ (255 bitShift: 24) bitOr:
			  (((r min: 255) bitShift: 16) bitOr:
				   (((g min: 255) bitShift: 8) bitOr: (b min: 255))) ].
	pr := (r * a + 127) // 255.
	pg := (g * a + 127) // 255.
	pb := (b * a + 127) // 255.
	^ (a bitShift: 24) bitOr:
		  ((pr bitShift: 16) bitOr: ((pg bitShift: 8) bitOr: pb))
]

{ #category : 'private - rendering' }
ModernCairoStamps class >> renderCornerCoverageCairoSize: m cornerIndex: cornerIndex borderWidth: bw [
	"Render m x m outer rounded corner coverage and optional inner border arc coverage via AthensCairoSurface"

	| boxSize outerSurface outerForm outerAlphas borderAlphas innerSurface innerForm offset |
	boxSize := m * 2 + 4.
	offset := cornerIndex = 1
		          ifTrue: [ 0 @ 0 ]
		          ifFalse: [
			          cornerIndex = 2
				          ifTrue: [ 0 @ (boxSize - m) ]
				          ifFalse: [
					          cornerIndex = 3
						          ifTrue: [ (boxSize - m) @ (boxSize - m) ]
						          ifFalse: [ (boxSize - m) @ 0 ] ] ].
	outerSurface := AthensCairoSurface extent: boxSize @ boxSize.
	outerSurface drawDuring: [ :canvas |
		canvas surface clear.
		canvas setPaint: Color white.
		canvas drawShape:
			(self cairoRoundedPathOn: outerSurface rect: (0 @ 0 extent: boxSize @ boxSize) radius: m) ].
	outerForm := self copySurfaceToForm: outerSurface.
	outerAlphas := ByteArray new: m * m.
	1 to: m do: [ :yy |
		1 to: m do: [ :xx |
			| word |
			word := outerForm pixelValueAt: (offset x + xx - 1) @ (offset y + yy - 1).
			outerAlphas at: (yy - 1) * m + xx put: ((word bitShift: -24) bitAnd: 16rFF) ] ].
	bw <= 0 ifTrue: [ ^ { outerAlphas. nil } ].
	innerSurface := AthensCairoSurface extent: boxSize @ boxSize.
	innerSurface drawDuring: [ :canvas |
		canvas surface clear.
		canvas setPaint: Color white.
		canvas drawShape: (self
				 cairoRoundedPathOn: innerSurface
				 rect: (bw @ bw extent: (boxSize - (bw * 2)) @ (boxSize - (bw * 2)))
				 radius: ((m - bw) max: 0)) ].
	innerForm := self copySurfaceToForm: innerSurface.
	borderAlphas := ByteArray new: m * m.
	1 to: m do: [ :yy |
		1 to: m do: [ :xx |
			| idx outerA innerWord innerA |
			idx := (yy - 1) * m + xx.
			outerA := outerAlphas at: idx.
			innerWord := innerForm pixelValueAt: (offset x + xx - 1) @ (offset y + yy - 1).
			innerA := (innerWord bitShift: -24) bitAnd: 16rFF.
			borderAlphas at: idx put: ((outerA - innerA) max: 0) ] ].
	^ { outerAlphas. borderAlphas }
]

{ #category : 'private - rendering' }
ModernCairoStamps class >> renderCornerCoverageFallbackSize: m cornerIndex: cornerIndex borderWidth: bw [
	"Pure-Smalltalk 4x4 supersampled SDF corner coverage fallback when Cairo FFI is unavailable"

	<llvmAot>
	<llvmAotType: #m as: #SmallInteger>
	<llvmAotType: #cornerIndex as: #SmallInteger>
	<llvmAotType: #bw as: #SmallInteger>
	<llvmAotUnroll: 4>
	| cx cy outerAlphas borderAlphas rOuter rInner |
	cx := (cornerIndex = 1 or: [ cornerIndex = 2 ])
		      ifTrue: [ m asFloat ]
		      ifFalse: [ 0.0 ].
	cy := (cornerIndex = 1 or: [ cornerIndex = 4 ])
		      ifTrue: [ m asFloat ]
		      ifFalse: [ 0.0 ].
	rOuter := m asFloat.
	rInner := (m - bw) max: 0.0.
	outerAlphas := ByteArray new: m * m.
	borderAlphas := bw > 0
		                ifTrue: [ ByteArray new: m * m ]
		                ifFalse: [ nil ].
	1 to: m do: [ :yy |
		1 to: m do: [ :xx |
			| hitsOuter hitsInner idx |
			hitsOuter := 0.
			hitsInner := 0.
			0 to: 3 do: [ :sy |
				0 to: 3 do: [ :sx |
					| px py dx dy distSq |
					px := xx - 1 + ((sx + 0.5) / 4.0).
					py := yy - 1 + ((sy + 0.5) / 4.0).
					dx := (cornerIndex = 1 or: [ cornerIndex = 2 ])
						      ifTrue: [ (cx - px) max: 0.0 ]
						      ifFalse: [ (px - cx) max: 0.0 ].
					dy := (cornerIndex = 1 or: [ cornerIndex = 4 ])
						      ifTrue: [ (cy - py) max: 0.0 ]
						      ifFalse: [ (py - cy) max: 0.0 ].
					distSq := dx * dx + (dy * dy).
					distSq <= (rOuter * rOuter) ifTrue: [ hitsOuter := hitsOuter + 1 ].
					(bw > 0 and: [
						 rInner > 0.0 and: [
							 distSq <= (rInner * rInner) and: [
								 ((cornerIndex = 1 or: [ cornerIndex = 2 ])
									  ifTrue: [ px >= bw ]
									  ifFalse: [ px <= (m - bw) ]) and: [
									 (cornerIndex = 1 or: [ cornerIndex = 4 ])
										 ifTrue: [ py >= bw ]
										 ifFalse: [ py <= (m - bw) ] ] ] ] ]) ifTrue: [
						hitsInner := hitsInner + 1 ] ] ].
			idx := (yy - 1) * m + xx.
			outerAlphas at: idx put: (hitsOuter * 255 + 8) // 16.
			borderAlphas ifNotNil: [
				borderAlphas at: idx put: (((hitsOuter - hitsInner) max: 0) * 255 + 8) // 16 ] ] ].
	^ { outerAlphas. borderAlphas }
]

{ #category : 'private - rendering' }
ModernCairoStamps class >> renderCornerCoverageSize: m cornerIndex: cornerIndex borderWidth: bw [

	self isCairoAvailable ifTrue: [
		[ ^ self renderCornerCoverageCairoSize: m cornerIndex: cornerIndex borderWidth: bw ]
			on: Error
			do: [ :e | "fall through to pure-Form SDF" ] ].
	^ self renderCornerCoverageFallbackSize: m cornerIndex: cornerIndex borderWidth: bw
]

{ #category : 'private - rendering' }
ModernCairoStamps class >> renderRoundedStampCairoExtent: extent radius: radius fillColor: fillColor borderColor: borderColor borderWidth: bw [

	| surface hasBorder fillInset stroke |
	surface := AthensCairoSurface extent: extent.
	hasBorder := bw > 0 and: [ borderColor isTransparent not ].
	fillInset := hasBorder
		             ifTrue: [ bw asFloat ]
		             ifFalse: [ 0.0 ].
	surface drawDuring: [ :canvas |
		canvas surface clear.
		(fillColor isTransparent not and: [
			 extent x > (fillInset * 2.0) and: [ extent y > (fillInset * 2.0) ] ])
			ifTrue: [
				canvas setPaint: fillColor.
				canvas drawShape: (self
						 cairoRoundedPathOn: surface
						 rect: (fillInset @ fillInset extent:
								  (extent x - (fillInset * 2.0)) @ (extent y - (fillInset * 2.0)))
						 radius: ((radius - fillInset) max: 0.0)) ].
		hasBorder ifTrue: [
			| halfBw |
			halfBw := bw / 2.0.
			stroke := canvas setStrokePaint: borderColor.
			stroke width: bw asFloat.
			canvas drawShape: (self
					 cairoRoundedPathOn: surface
					 rect: (halfBw @ halfBw extent: (extent x - bw) @ (extent y - bw))
					 radius: ((radius - halfBw) max: 0.0)) ] ].
	^ self copySurfaceToForm: surface
]

{ #category : 'private - rendering' }
ModernCairoStamps class >> renderRoundedStampExtent: extent radius: radius fillColor: fillColor borderColor: borderColor borderWidth: bw [

	self isCairoAvailable ifTrue: [
		[
		^ self
			  renderRoundedStampCairoExtent: extent
			  radius: radius
			  fillColor: fillColor
			  borderColor: borderColor
			  borderWidth: bw ]
			on: Error
			do: [ :e | "fall through to pure-Form SDF" ] ].
	^ self
		  renderRoundedStampFallbackExtent: extent
		  radius: radius
		  fillColor: fillColor
		  borderColor: borderColor
		  borderWidth: bw
]

{ #category : 'private - rendering' }
ModernCairoStamps class >> renderRoundedStampFallbackExtent: extent radius: radius fillColor: fillColor borderColor: borderColor borderWidth: bw [
	"Pure-Form anti-aliased signed-distance rounded rectangle fallback (premultiplied ARGB32 for Rule 34)"

	| w h form bits fr fg fb fa br bg bb ba halfW halfH r |
	w := extent x.
	h := extent y.
	form := Form extent: extent depth: 32.
	bits := form bits.
	fr := (fillColor red * 255) rounded.
	fg := (fillColor green * 255) rounded.
	fb := (fillColor blue * 255) rounded.
	fa := fillColor alpha.
	br := (borderColor red * 255) rounded.
	bg := (borderColor green * 255) rounded.
	bb := (borderColor blue * 255) rounded.
	ba := borderColor alpha.
	halfW := w / 2.0.
	halfH := h / 2.0.
	r := ((radius asFloat min: halfW) min: halfH) max: 0.0.
	0 to: h - 1 do: [ :y |
		| py qy |
		py := y + 0.5 - halfH.
		qy := py abs - (halfH - r).
		0 to: w - 1 do: [ :x |
			| px qx dist outerCov |
			px := x + 0.5 - halfW.
			qx := px abs - (halfW - r).
			dist := ((qx max: 0.0) squared + (qy max: 0.0) squared) sqrt
			        + ((qx max: qy) min: 0.0) - r.
			outerCov := ((0.5 - dist) min: 1.0) max: 0.0.
			outerCov > 0.0 ifTrue: [
				| cr cg cb ca |
				(bw > 0 and: [ ba > 0.0 ])
					ifTrue: [
						| innerCov borderMix |
						innerCov := ((0.5 - (dist + bw)) min: 1.0) max: 0.0.
						borderMix := 1.0 - innerCov.
						ca := fa * innerCov + (ba * borderMix).
						ca > 0.001
							ifTrue: [
								cr := ((fr * fa * innerCov + (br * ba * borderMix)) / ca) rounded.
								cg := ((fg * fa * innerCov + (bg * ba * borderMix)) / ca) rounded.
								cb := ((fb * fa * innerCov + (bb * ba * borderMix)) / ca) rounded ]
							ifFalse: [ cr := cg := cb := 0 ] ]
					ifFalse: [
						cr := fr.
						cg := fg.
						cb := fb.
						ca := fa ].
				bits
					at: y * w + x + 1
					put: (self
							 premultipliedWordAlpha: (ca * outerCov * 255.0) rounded
							 red: cr
							 green: cg
							 blue: cb) ] ] ].
	^ form
]

{ #category : 'private - rendering' }
ModernCairoStamps class >> renderShadowStampCairoSize: stampSize pad: pad offsetY: dy spread: spread radius: radius maxAlpha: maxAlpha [
	"Render a 9-slice soft Gaussian-like drop shadow via layered concentric AthensCairoSurface rounded rects, clearing the inner window body so corners never double-darken"

	| surface winRect steps prevAlpha |
	surface := AthensCairoSurface extent: stampSize @ stampSize.
	winRect := pad @ pad extent: (stampSize - (pad * 2)) @ (stampSize - (pad * 2)).
	steps := spread max: 6.
	prevAlpha := 0.0.
	surface drawDuring: [ :canvas |
		canvas surface clear.
		steps to: 1 by: -1 do: [ :i |
			| t targetAlpha layerAlpha outset layerRect layerRadius |
			t := (i - 1) asFloat / steps asFloat.
			targetAlpha := maxAlpha * ((t * t * -2.6) exp).
			"Incremental over-alpha so concentric layers integrate smoothly to maxAlpha at the window edge"
			layerAlpha := ((targetAlpha - prevAlpha) / (1.0 - prevAlpha max: 0.05))
				              min: 1.0
				              max: 0.0.
			layerAlpha > 0.002 ifTrue: [
				outset := (t * spread) asFloat.
				layerRect := (winRect left - outset) @ (winRect top + dy - outset)
					             extent: (winRect width + (outset * 2.0))
						             @ (winRect height + (outset * 2.0)).
				layerRadius := radius + outset.
				canvas setPaint: (Color black alpha: layerAlpha).
				canvas drawShape:
					(self cairoRoundedPathOn: surface rect: layerRect radius: layerRadius).
				prevAlpha := prevAlpha + (layerAlpha * (1.0 - prevAlpha)) ] ].
		"Clear the inner window rounded rect so shadow never bleeds under rounded/translucent corners"
		canvas paintMode restoreAfter: [
			canvas paintMode clear.
			canvas setPaint: Color black.
			canvas drawShape:
				(self cairoRoundedPathOn: surface rect: winRect radius: radius) ] ].
	^ self copySurfaceToForm: surface
]

{ #category : 'private - rendering' }
ModernCairoStamps class >> renderShadowStampFallbackSize: stampSize pad: pad offsetY: dy spread: spread radius: radius maxAlpha: maxAlpha [
	"Pure-Form smooth Gaussian SDF 9-slice drop shadow fallback (premultiplied ARGB32 for Rule 34)"

	| form bits cx cy halfW halfH r spreadF |
	form := Form extent: stampSize @ stampSize depth: 32.
	bits := form bits.
	cx := stampSize / 2.0.
	cy := stampSize / 2.0.
	halfW := (stampSize - (pad * 2)) / 2.0.
	halfH := halfW.
	r := (radius asFloat min: halfW) max: 0.0.
	spreadF := spread asFloat max: 1.0.
	0 to: stampSize - 1 do: [ :y |
		| pyWin qyWin pySh qySh |
		pyWin := y + 0.5 - cy.
		qyWin := pyWin abs - (halfH - r).
		pySh := y + 0.5 - (cy + dy).
		qySh := pySh abs - (halfH - r).
		0 to: stampSize - 1 do: [ :x |
			| px qx winDist |
			px := x + 0.5 - cx.
			qx := px abs - (halfW - r).
			winDist := ((qx max: 0.0) squared + (qyWin max: 0.0) squared) sqrt
			           + ((qx max: qyWin) min: 0.0) - r.
			"Only paint pixels outside the window rounded frame"
			winDist > -0.5 ifTrue: [
				| shDist t alpha edgeFade aByte |
				shDist := (((qx max: 0.0) squared + (qySh max: 0.0) squared) sqrt
				           + ((qx max: qySh) min: 0.0) - r) max: 0.0.
				shDist < spreadF ifTrue: [
					t := shDist / spreadF.
					edgeFade := ((winDist + 0.5) min: 1.0) max: 0.0.
					alpha := maxAlpha * ((t * t * -2.6) exp) * edgeFade.
					aByte := (alpha * 255.0) rounded min: 255.
					aByte > 0 ifTrue: [
						bits at: y * stampSize + x + 1 put: (aByte bitShift: 24) ] ] ] ] ].
	^ form
]

{ #category : 'private - rendering' }
ModernCairoStamps class >> renderShadowStampSize: stampSize pad: pad offsetY: dy spread: spread radius: radius maxAlpha: maxAlpha [

	self isCairoAvailable ifTrue: [
		[
		^ self
			  renderShadowStampCairoSize: stampSize
			  pad: pad
			  offsetY: dy
			  spread: spread
			  radius: radius
			  maxAlpha: maxAlpha ]
			on: Error
			do: [ :e | "fall through to pure-Form SDF" ] ].
	^ self
		  renderShadowStampFallbackSize: stampSize
		  pad: pad
		  offsetY: dy
		  spread: spread
		  radius: radius
		  maxAlpha: maxAlpha
]

{ #category : 'private - window controls' }
ModernCairoStamps class >> renderWindowControlCairoKind: kind state: state size: px isDark: isDark [

	^ self
		  renderWindowControlCairoKind: kind
		  state: state
		  size: px
		  isDark: isDark
		  style: #default
]

{ #category : 'private - window controls' }
ModernCairoStamps class >> renderWindowControlCairoKind: kind state: state size: px isDark: isDark style: style [

	| bg fg rRatio |
	rRatio := (style = #adwaita or: [ style = #material3 ])
		          ifTrue: [ 0.44 ]
		          ifFalse: [ 0.42 ].
	bg := self
		      windowControlBackgroundKind: kind
		      state: state
		      isDark: isDark
		      style: style.
	fg := self
		      windowControlForegroundKind: kind
		      state: state
		      isDark: isDark
		      style: style.
	^ self
		  renderWindowControlCairoKind: kind
		  size: px
		  background: bg
		  foreground: fg
		  discRadiusRatio: rRatio
]

{ #category : 'private - window controls' }
ModernCairoStamps class >> renderWindowControlCairoKind: kind size: px background: bg foreground: fg discRadiusRatio: rRatio [

	| surface c r sw glyphPath |
	surface := AthensCairoSurface extent: px @ px.
	c := px / 2.0.
	r := px * rRatio.
	sw := (px * 0.088) max: 1.35.
	surface drawDuring: [ :canvas |
		| stroke |
		canvas surface clear.
		bg isTransparent ifFalse: [
			canvas setPaint: bg.
			canvas drawShape: (surface createPath: [ :b |
					 b
						 absolute;
						 moveToX: c + r Y: c;
						 arcCenterX: c
						 centerY: c
						 radius: r
						 startAngle: 0.0
						 endAngle: Float twoPi;
						 close ]) ].
		stroke := canvas setStrokePaint: fg.
		stroke
			width: sw;
			capRound;
			joinRound.
		kind = #close ifTrue: [
			| d |
			d := px * 0.19.
			glyphPath := surface createPath: [ :b |
				             b
					             absolute;
					             moveToX: c - d Y: c - d;
					             lineToX: c + d Y: c + d;
					             moveToX: c + d Y: c - d;
					             lineToX: c - d Y: c + d ].
			canvas drawShape: glyphPath ].
		kind = #minimize ifTrue: [
			| d |
			d := px * 0.21.
			glyphPath := surface createPath: [ :b |
				             b
					             absolute;
					             moveToX: c - d Y: c;
					             lineToX: c + d Y: c ].
			canvas drawShape: glyphPath ].
		kind = #maximize ifTrue: [
			| d |
			d := px * 0.18.
			glyphPath := surface createPath: [ :b |
				             b
					             absolute;
					             moveToX: c - d Y: c - d;
					             lineToX: c + d Y: c - d;
					             lineToX: c + d Y: c + d;
					             lineToX: c - d Y: c + d;
					             close ].
			canvas drawShape: glyphPath ].
		kind = #menu ifTrue: [
			| d dy |
			d := px * 0.20.
			dy := px * 0.14.
			glyphPath := surface createPath: [ :b |
				             b
					             absolute;
					             moveToX: c - d Y: c - dy;
					             lineToX: c + d Y: c - dy;
					             moveToX: c - d Y: c;
					             lineToX: c + d Y: c;
					             moveToX: c - d Y: c + dy;
					             lineToX: c + d Y: c + dy ].
			canvas drawShape: glyphPath ] ].
	^ self unpremultiplyForm: (self copySurfaceToForm: surface)
]

{ #category : 'private - window controls' }
ModernCairoStamps class >> renderWindowControlFallbackKind: kind state: state size: px isDark: isDark [

	^ self
		  renderWindowControlFallbackKind: kind
		  state: state
		  size: px
		  isDark: isDark
		  style: #default
]

{ #category : 'private - window controls' }
ModernCairoStamps class >> renderWindowControlFallbackKind: kind state: state size: px isDark: isDark style: style [
	"Pure-Form supersampled vector window control fallback (straight ARGB32 for Rule 24 ImageFillStyle)"

	| bg fg rRatio |
	bg := self
		      windowControlBackgroundKind: kind
		      state: state
		      isDark: isDark
		      style: style.
	fg := self
		      windowControlForegroundKind: kind
		      state: state
		      isDark: isDark
		      style: style.
	rRatio := (style = #adwaita or: [ style = #material3 ])
		          ifTrue: [ 0.44 ]
		          ifFalse: [ 0.42 ].
	^ self
		  renderWindowControlFallbackKind: kind
		  size: px
		  background: bg
		  foreground: fg
		  discRadiusRatio: rRatio
]

{ #category : 'private - window controls' }
ModernCairoStamps class >> renderWindowControlFallbackKind: kind size: px background: bg foreground: fg discRadiusRatio: rRatio [
	"Pure-Form supersampled vector window control fallback for explicit background/foreground colors"

	| form c r sw halfStroke |
	form := Form extent: px @ px depth: 32.
	c := px / 2.0.
	r := px * rRatio.
	sw := (px * 0.088) max: 1.35.
	halfStroke := sw / 2.0.
	0 to: px - 1 do: [ :y |
		0 to: px - 1 do: [ :x |
			| pxCenter pyCenter bgDist bgCov glyphDist glyphCov a outR outG outB |
			pxCenter := x + 0.5.
			pyCenter := y + 0.5.
			bgCov := bg isTransparent
				         ifTrue: [ 0.0 ]
				         ifFalse: [
					         bgDist := ((pxCenter - c) squared + (pyCenter - c) squared) sqrt - r.
					         (((0.5 - bgDist) min: 1.0) max: 0.0) * bg alpha ].
			glyphDist := self
				             windowControlGlyphDistanceKind: kind
				             x: pxCenter - c
				             y: pyCenter - c
				             size: px.
			glyphCov := (((halfStroke + 0.5 - glyphDist) min: 1.0) max: 0.0) * fg alpha.
			a := glyphCov + (bgCov * (1.0 - glyphCov)).
			a > 0.002 ifTrue: [
				outR := ((fg red * glyphCov + (bg red * bgCov * (1.0 - glyphCov))) / a * 255.0) rounded min: 255.
				outG := ((fg green * glyphCov + (bg green * bgCov * (1.0 - glyphCov))) / a * 255.0) rounded min: 255.
				outB := ((fg blue * glyphCov + (bg blue * bgCov * (1.0 - glyphCov))) / a * 255.0) rounded min: 255.
				form
					pixelValueAt: x @ y
					put: (((a * 255.0) rounded min: 255) bitShift: 24)
						+ (outR bitShift: 16) + (outG bitShift: 8) + outB ] ] ].
	^ form
]

{ #category : 'private - window controls' }
ModernCairoStamps class >> renderWindowControlKind: kind size: px background: bg foreground: fg discRadiusRatio: rRatio [

	self isCairoAvailable ifTrue: [
		[
		^ self
			  renderWindowControlCairoKind: kind
			  size: px
			  background: bg
			  foreground: fg
			  discRadiusRatio: rRatio ]
			on: Error
			do: [ :e | "fall through to pure-Form fallback" ] ].
	^ self
		  renderWindowControlFallbackKind: kind
		  size: px
		  background: bg
		  foreground: fg
		  discRadiusRatio: rRatio
]

{ #category : 'private - window controls' }
ModernCairoStamps class >> renderWindowControlKind: kind state: state size: px isDark: isDark [

	^ self
		  renderWindowControlKind: kind
		  state: state
		  size: px
		  isDark: isDark
		  style: #default
]

{ #category : 'private - window controls' }
ModernCairoStamps class >> renderWindowControlKind: kind state: state size: px isDark: isDark style: style [

	self isCairoAvailable ifTrue: [
		[
		^ self
			  renderWindowControlCairoKind: kind
			  state: state
			  size: px
			  isDark: isDark
			  style: style ]
			on: Error
			do: [ :e | "fall through to pure-Form fallback" ] ].
	^ self
		  renderWindowControlFallbackKind: kind
		  state: state
		  size: px
		  isDark: isDark
		  style: style
]

{ #category : 'private - window controls' }
ModernCairoStamps class >> segmentDistanceX: px y: py x1: x1 y1: y1 x2: x2 y2: y2 [

	<llvmAot>
	<llvmAotType: #px as: #SmallFloat64>
	<llvmAotType: #py as: #SmallFloat64>
	<llvmAotType: #x1 as: #SmallFloat64>
	<llvmAotType: #y1 as: #SmallFloat64>
	<llvmAotType: #x2 as: #SmallFloat64>
	<llvmAotType: #y2 as: #SmallFloat64>
	| vx vy wx wy lenSq t projX projY |
	vx := x2 - x1.
	vy := y2 - y1.
	wx := px - x1.
	wy := py - y1.
	lenSq := vx * vx + (vy * vy).
	t := lenSq <= 0.00001
		     ifTrue: [ 0.0 ]
		     ifFalse: [ ((wx * vx + (wy * vy)) / lenSq min: 1.0) max: 0.0 ].
	projX := x1 + (t * vx).
	projY := y1 + (t * vy).
	^ ((px - projX) squared + (py - projY) squared) sqrt
]

{ #category : 'system startup' }
ModernCairoStamps class >> shutDown: quitting [

	self flushCache
]

{ #category : 'system startup' }
ModernCairoStamps class >> startUp: resuming [

	resuming ifFalse: [
		"After an in-place snapshot (resuming = false), Form class>>#shutDown: hibernated all Forms, including any Form cached in AthensCairoSurface's id slot on OSWindow-Web"
		(Smalltalk globals at: #AthensCairoSurface ifAbsent: [ nil ]) ifNotNil: [ :cls |
			cls allSubInstancesDo: [ :surf |
				[
				(surf instVarNamed: #id) ifNotNil: [ :f |
					f isForm ifTrue: [ f unhibernate ] ] ]
					on: Error
					do: [ :e |  ] ] ].
		^ self ].
	cairoSession := nil.
	cairoAvailable := nil.
	self flushCache
]

{ #category : 'class initialization' }
ModernCairoStamps class >> unload [

	self flushCache.
	[ SessionManager default unregisterClassNamed: self name ]
		on: Error
		do: [ :e |  ]
]

{ #category : 'alpha' }
ModernCairoStamps class >> unpremultiplyForm: aPremultipliedForm [
	"Convert a premultiplied ARGB32 Form in place (on a fresh copy) to straight-alpha ARGB32 for generic Morphic Rule 24 callers"

	<llvmAot>
	<llvmAotUnroll: 4>
	| out srcBits dstBits half |
	out := Form extent: aPremultipliedForm extent depth: 32.
	srcBits := aPremultipliedForm bits.
	dstBits := out bits.
	1 to: srcBits size do: [ :i |
		| word a |
		word := srcBits at: i.
		a := (word bitShift: -24) bitAnd: 16rFF.
		a = 0
			ifTrue: [ dstBits at: i put: 0 ]
			ifFalse: [
				a = 255
					ifTrue: [ dstBits at: i put: word ]
					ifFalse: [
						| r g b |
						half := a bitShift: -1.
						r := ((((word bitShift: -16) bitAnd: 16rFF) * 255 + half) // a) min: 255.
						g := ((((word bitShift: -8) bitAnd: 16rFF) * 255 + half) // a) min: 255.
						b := (((word bitAnd: 16rFF) * 255 + half) // a) min: 255.
						dstBits
							at: i
							put: ((a bitShift: 24) bitOr:
									 ((r bitShift: 16) bitOr: ((g bitShift: 8) bitOr: b))) ] ] ].
	^ out
]

{ #category : 'private - window controls' }
ModernCairoStamps class >> windowControlBackgroundKind: kind state: state isDark: isDark [

	^ self
		  windowControlBackgroundKind: kind
		  state: state
		  isDark: isDark
		  style: #default
]

{ #category : 'private - window controls' }
ModernCairoStamps class >> windowControlBackgroundKind: kind state: state isDark: isDark style: style [

	style = #adwaita ifTrue: [
		state = #over ifTrue: [ ^ Color fromHexString: 'D0D0CD' ].
		state = #passive ifTrue: [ ^ Color fromHexString: 'DFDFDD' ].
		^ Color fromHexString: 'E1E1DF' ].
	style = #material3 ifTrue: [
		state = #over ifTrue: [
			^ kind = #close
				  ifTrue: [ Color fromHexString: 'F9DEDC' ]
				  ifFalse: [ Color fromHexString: 'D3E3FD' ] ].
		state = #passive ifTrue: [ ^ Color fromHexString: 'E3E8F2' ].
		^ Color fromHexString: 'E3EAF6' ].
	state = #over ifFalse: [ ^ Color transparent ].
	kind = #close ifTrue: [
		^ isDark
			  ifTrue: [ Color fromHexString: 'CF222E' ]
			  ifFalse: [ Color gray ] ].
	^ isDark
		  ifTrue: [ Color fromHexString: '2F3549' ]
		  ifFalse: [ Color fromHexString: 'E0E0E0' ]
]

{ #category : 'private - window controls' }
ModernCairoStamps class >> windowControlForegroundKind: kind state: state isDark: isDark [

	^ self
		  windowControlForegroundKind: kind
		  state: state
		  isDark: isDark
		  style: #default
]

{ #category : 'private - window controls' }
ModernCairoStamps class >> windowControlForegroundKind: kind state: state isDark: isDark style: style [

	style = #adwaita ifTrue: [
		state = #over ifTrue: [ ^ Color fromHexString: '242424' ].
		state = #passive ifTrue: [ ^ (Color fromHexString: '77767B') alpha: 0.55 ].
		^ Color fromHexString: '2E2E2E' ].
	style = #material3 ifTrue: [
		(state = #over and: [ kind = #close ]) ifTrue: [ ^ Color fromHexString: 'B3261E' ].
		state = #over ifTrue: [ ^ Color fromHexString: '041E49' ].
		state = #passive ifTrue: [ ^ (Color fromHexString: '444746') alpha: 0.50 ].
		^ Color fromHexString: '444746' ].
	(state = #over and: [ kind = #close ]) ifTrue: [ ^ Color white ].
	state = #over ifTrue: [
		^ isDark
			  ifTrue: [ Color fromHexString: 'E6EDF3' ]
			  ifFalse: [ Color fromHexString: '1F1F1F' ] ].
	state = #passive ifTrue: [
		^ (isDark
			   ifTrue: [ Color fromHexString: '787C99' ]
			   ifFalse: [ Color gray ]) alpha: 0.5 ].
	^ isDark
		  ifTrue: [ Color fromHexString: '9AA5CE' ]
		  ifFalse: [ Color gray ]
]

{ #category : 'stamps - window controls' }
ModernCairoStamps class >> choiceControlFormSetKind: kind selected: isSelected isDark: isDark [

	^ self
		  choiceControlFormSetKind: kind
		  selected: isSelected
		  isDark: isDark
		  style: #default
]

{ #category : 'stamps - window controls' }
ModernCairoStamps class >> choiceControlFormSetKind: kind selected: isSelected isDark: isDark style: style [
	"Answer a cached multi-scale FormSet (16..40 px) for CheckboxButtonMorph checkboxes and radio buttons, un-premultiplied once for Morphic ImageFillStyle"

	| key |
	key := {
		       #choiceControlFormSet.
		       100.
		       { kind. isSelected. style }.
		       isDark.
		       self currentThemeKey }.
	^ self atKey: key ifAbsentPut: [
		  | forms |
		  forms := #( 16 20 24 32 40 ) collect: [ :px |
			           self
				           renderChoiceControlKind: kind
				           selected: isSelected
				           size: px
				           isDark: isDark
				           style: style ].
		  FormSet extent: 16 @ 16 depth: 32 forms: forms ]
]

{ #category : 'private - choice controls' }
ModernCairoStamps class >> renderChoiceControlCairoKind: kind selected: isSelected size: px isDark: isDark [

	^ self
		  renderChoiceControlCairoKind: kind
		  selected: isSelected
		  size: px
		  isDark: isDark
		  style: #default
]

{ #category : 'private - choice controls' }
ModernCairoStamps class >> renderChoiceControlCairoKind: kind selected: isSelected size: px isDark: isDark style: style [

	| accent bg border checkFg isAdwaita isM3 |
	isAdwaita := style = #adwaita.
	isM3 := style = #material3.
	accent := isAdwaita
		          ifTrue: [ Color fromHexString: '3584E4' ]
		          ifFalse: [
			          isM3
				          ifTrue: [ Color fromHexString: '0B57D0' ]
				          ifFalse: [
					          isDark
						          ifTrue: [ Color fromHexString: '7AA2F7' ]
						          ifFalse: [ Color gray ] ] ].
	bg := isDark
		      ifTrue: [ Color fromHexString: '1A1B26' ]
		      ifFalse: [ Color white ].
	border := isAdwaita
		          ifTrue: [ Color fromHexString: '9A9996' ]
		          ifFalse: [
			          isM3
				          ifTrue: [ Color fromHexString: '747775' ]
				          ifFalse: [
					          isDark
						          ifTrue: [ Color fromHexString: '565F89' ]
						          ifFalse: [ Color gray ] ] ].
	checkFg := isDark
		           ifTrue: [ Color fromHexString: '16161E' ]
		           ifFalse: [ Color white ].
	^ self
		  renderChoiceControlCairoKind: kind
		  selected: isSelected
		  size: px
		  accent: accent
		  background: bg
		  border: border
		  checkForeground: checkFg
		  boxRadiusRatio: (isAdwaita ifTrue: [ 0.23 ] ifFalse: [ 0.1875 ])
		  borderWidthRatio: (isAdwaita ifTrue: [ 0.095 ] ifFalse: [ 0.085 ])
		  filledRadio: isAdwaita
]

{ #category : 'private - choice controls' }
ModernCairoStamps class >> renderChoiceControlCairoKind: kind selected: isSelected size: px accent: accent background: bg border: border checkForeground: checkFg boxRadiusRatio: boxRadiusRatio borderWidthRatio: bwRatio filledRadio: filledRadio [

	| surface c |
	surface := AthensCairoSurface extent: px @ px.
	c := px / 2.0.
	surface drawDuring: [ :canvas |
		| stroke bw |
		canvas surface clear.
		bw := (px * bwRatio) max: 1.2.
		kind = #checkbox
			ifTrue: [
				| inset box r |
				inset := (px * 0.125) asFloat.
				box := inset @ inset extent: (px - (inset * 2.0)) @ (px - (inset * 2.0)).
				r := px * boxRadiusRatio.
				isSelected
					ifTrue: [
						canvas setPaint: accent.
						canvas drawShape: (self cairoRoundedPathOn: surface rect: box radius: r).
						stroke := canvas setStrokePaint: checkFg.
						stroke
							width: ((px * 0.115) max: 1.5);
							capRound;
							joinRound.
						canvas drawShape: (surface createPath: [ :b |
								 b
									 absolute;
									 moveToX: px * 0.30 Y: px * 0.52;
									 lineToX: px * 0.44 Y: px * 0.66;
									 lineToX: px * 0.71 Y: px * 0.36 ]) ]
					ifFalse: [
						| halfBw strokeBox |
						canvas setPaint: bg.
						canvas drawShape: (self cairoRoundedPathOn: surface rect: box radius: r).
						halfBw := bw / 2.0.
						strokeBox := (box left + halfBw) @ (box top + halfBw)
							             extent: (box width - bw) @ (box height - bw).
						stroke := canvas setStrokePaint: border.
						stroke width: bw.
						canvas drawShape:
							(self cairoRoundedPathOn: surface rect: strokeBox radius: ((r - halfBw) max: 0.0)) ] ]
			ifFalse: [
				| rOuter ringBw rRing rDot |
				rOuter := px * 0.375.
				(filledRadio and: [ isSelected ])
					ifTrue: [
						canvas setPaint: accent.
						canvas drawShape: (surface createPath: [ :b |
								 b
									 absolute;
									 moveToX: c + rOuter Y: c;
									 arcCenterX: c centerY: c radius: rOuter startAngle: 0.0 endAngle: Float twoPi;
									 close ]).
						rDot := px * 0.16.
						canvas setPaint: checkFg.
						canvas drawShape: (surface createPath: [ :b |
								 b
									 absolute;
									 moveToX: c + rDot Y: c;
									 arcCenterX: c centerY: c radius: rDot startAngle: 0.0 endAngle: Float twoPi;
									 close ]) ]
					ifFalse: [
						ringBw := isSelected
							          ifTrue: [ (px * 0.10) max: 1.4 ]
							          ifFalse: [ bw ].
						canvas setPaint: bg.
						canvas drawShape: (surface createPath: [ :b |
								 b
									 absolute;
									 moveToX: c + rOuter Y: c;
									 arcCenterX: c centerY: c radius: rOuter startAngle: 0.0 endAngle: Float twoPi;
									 close ]).
						rRing := rOuter - (ringBw / 2.0).
						stroke := canvas setStrokePaint:
							          (isSelected
								           ifTrue: [ accent ]
								           ifFalse: [ border ]).
						stroke width: ringBw.
						canvas drawShape: (surface createPath: [ :b |
								 b
									 absolute;
									 moveToX: c + rRing Y: c;
									 arcCenterX: c centerY: c radius: rRing startAngle: 0.0 endAngle: Float twoPi;
									 close ]).
						isSelected ifTrue: [
							rDot := px * 0.175.
							canvas setPaint: accent.
							canvas drawShape: (surface createPath: [ :b |
									 b
										 absolute;
										 moveToX: c + rDot Y: c;
										 arcCenterX: c centerY: c radius: rDot startAngle: 0.0 endAngle: Float twoPi;
										 close ]) ] ] ] ].
	^ self unpremultiplyForm: (self copySurfaceToForm: surface)
]

{ #category : 'private - choice controls' }
ModernCairoStamps class >> renderChoiceControlFallbackKind: kind selected: isSelected size: px isDark: isDark [

	^ self
		  renderChoiceControlFallbackKind: kind
		  selected: isSelected
		  size: px
		  isDark: isDark
		  style: #default
]

{ #category : 'private - choice controls' }
ModernCairoStamps class >> renderChoiceControlFallbackKind: kind selected: isSelected size: px isDark: isDark style: style [
	"Pure-Form SDF fallback for checkboxes and radio buttons (straight ARGB32 for Rule 24 ImageFillStyle)"

	| accent bg border checkFg isAdwaita isM3 |
	isAdwaita := style = #adwaita.
	isM3 := style = #material3.
	accent := isAdwaita
		          ifTrue: [ Color fromHexString: '3584E4' ]
		          ifFalse: [
			          isM3
				          ifTrue: [ Color fromHexString: '0B57D0' ]
				          ifFalse: [
					          isDark
						          ifTrue: [ Color fromHexString: '7AA2F7' ]
						          ifFalse: [ Color gray ] ] ].
	bg := isDark
		      ifTrue: [ Color fromHexString: '1A1B26' ]
		      ifFalse: [ Color white ].
	border := isAdwaita
		          ifTrue: [ Color fromHexString: '9A9996' ]
		          ifFalse: [
			          isM3
				          ifTrue: [ Color fromHexString: '747775' ]
				          ifFalse: [
					          isDark
						          ifTrue: [ Color fromHexString: '565F89' ]
						          ifFalse: [ Color gray ] ] ].
	checkFg := isDark
		           ifTrue: [ Color fromHexString: '16161E' ]
		           ifFalse: [ Color white ].
	^ self
		  renderChoiceControlFallbackKind: kind
		  selected: isSelected
		  size: px
		  accent: accent
		  background: bg
		  border: border
		  checkForeground: checkFg
		  boxRadiusRatio: (isAdwaita ifTrue: [ 0.23 ] ifFalse: [ 0.1875 ])
		  borderWidthRatio: (isAdwaita ifTrue: [ 0.095 ] ifFalse: [ 0.085 ])
		  filledRadio: isAdwaita
]

{ #category : 'private - choice controls' }
ModernCairoStamps class >> renderChoiceControlFallbackKind: kind selected: isSelected size: px accent: accent background: bg border: border checkForeground: checkFg boxRadiusRatio: boxRadiusRatio borderWidthRatio: bwRatio filledRadio: filledRadio [
	"Pure-Form SDF fallback for checkboxes and radio buttons with explicit palette tokens"

	| form c bw |
	form := Form extent: px @ px depth: 32.
	c := px / 2.0.
	bw := (px * bwRatio) max: 1.2.
	0 to: px - 1 do: [ :y |
		0 to: px - 1 do: [ :x |
			| pxC pyC outA outR outG outB |
			pxC := x + 0.5.
			pyC := y + 0.5.
			outA := 0.0.
			kind = #checkbox
				ifTrue: [
					| half r qx qy dist outerCov |
					half := px * 0.375.
					r := px * boxRadiusRatio.
					qx := (pxC - c) abs - (half - r).
					qy := (pyC - c) abs - (half - r).
					dist := ((qx max: 0.0) squared + (qy max: 0.0) squared) sqrt
					        + ((qx max: qy) min: 0.0) - r.
					outerCov := ((0.5 - dist) min: 1.0) max: 0.0.
					outerCov > 0.0 ifTrue: [
						isSelected
							ifTrue: [
								| d1 d2 checkDist halfSw checkCov |
								d1 := self
									      segmentDistanceX: pxC
									      y: pyC
									      x1: px * 0.30
									      y1: px * 0.52
									      x2: px * 0.44
									      y2: px * 0.66.
								d2 := self
									      segmentDistanceX: pxC
									      y: pyC
									      x1: px * 0.44
									      y1: px * 0.66
									      x2: px * 0.71
									      y2: px * 0.36.
								checkDist := d1 min: d2.
								halfSw := ((px * 0.115) max: 1.5) / 2.0.
								checkCov := ((halfSw + 0.5 - checkDist) min: 1.0) max: 0.0.
								outA := outerCov.
								outR := checkFg red * checkCov + (accent red * (1.0 - checkCov)).
								outG := checkFg green * checkCov + (accent green * (1.0 - checkCov)).
								outB := checkFg blue * checkCov + (accent blue * (1.0 - checkCov)) ]
							ifFalse: [
								| innerCov bMix |
								innerCov := ((0.5 - (dist + bw)) min: 1.0) max: 0.0.
								bMix := 1.0 - innerCov.
								outA := outerCov.
								outR := border red * bMix + (bg red * innerCov).
								outG := border green * bMix + (bg green * innerCov).
								outB := border blue * bMix + (bg blue * innerCov) ] ] ]
				ifFalse: [
					| rOuter dist outerCov ringBw ringMix ringCol dotCov |
					rOuter := px * 0.375.
					dist := ((pxC - c) squared + (pyC - c) squared) sqrt - rOuter.
					outerCov := ((0.5 - dist) min: 1.0) max: 0.0.
					outerCov > 0.0 ifTrue: [
						(filledRadio and: [ isSelected ])
							ifTrue: [
								dotCov := ((0.5 - (((pxC - c) squared + (pyC - c) squared) sqrt - (px * 0.16))) min: 1.0) max: 0.0.
								outA := outerCov.
								outR := checkFg red * dotCov + (accent red * (1.0 - dotCov)).
								outG := checkFg green * dotCov + (accent green * (1.0 - dotCov)).
								outB := checkFg blue * dotCov + (accent blue * (1.0 - dotCov)) ]
							ifFalse: [
								ringBw := isSelected ifTrue: [ (px * 0.10) max: 1.4 ] ifFalse: [ bw ].
								ringMix := 1.0 - (((0.5 - (dist + ringBw)) min: 1.0) max: 0.0).
								ringCol := isSelected ifTrue: [ accent ] ifFalse: [ border ].
								outA := outerCov.
								outR := ringCol red * ringMix + (bg red * (1.0 - ringMix)).
								outG := ringCol green * ringMix + (bg green * (1.0 - ringMix)).
								outB := ringCol blue * ringMix + (bg blue * (1.0 - ringMix)).
								isSelected ifTrue: [
									dotCov := ((0.5 - (((pxC - c) squared + (pyC - c) squared) sqrt - (px * 0.175))) min: 1.0) max: 0.0.
									outR := accent red * dotCov + (outR * (1.0 - dotCov)).
									outG := accent green * dotCov + (outG * (1.0 - dotCov)).
									outB := accent blue * dotCov + (outB * (1.0 - dotCov)) ] ] ] ].
			outA > 0.002 ifTrue: [
				form
					pixelValueAt: x @ y
					put: (((outA * 255.0) rounded min: 255) bitShift: 24)
						+ (((outR * 255.0) rounded min: 255) bitShift: 16)
						+ (((outG * 255.0) rounded min: 255) bitShift: 8)
						+ ((outB * 255.0) rounded min: 255) ] ] ].
	^ form
]

{ #category : 'private - choice controls' }
ModernCairoStamps class >> renderChoiceControlKind: kind selected: isSelected size: px accent: accent background: bg border: border checkForeground: checkFg boxRadiusRatio: boxRadiusRatio borderWidthRatio: bwRatio filledRadio: filledRadio [

	self isCairoAvailable ifTrue: [
		[
		^ self
			  renderChoiceControlCairoKind: kind
			  selected: isSelected
			  size: px
			  accent: accent
			  background: bg
			  border: border
			  checkForeground: checkFg
			  boxRadiusRatio: boxRadiusRatio
			  borderWidthRatio: bwRatio
			  filledRadio: filledRadio ]
			on: Error
			do: [ :e | "fall through to pure-Form fallback" ] ].
	^ self
		  renderChoiceControlFallbackKind: kind
		  selected: isSelected
		  size: px
		  accent: accent
		  background: bg
		  border: border
		  checkForeground: checkFg
		  boxRadiusRatio: boxRadiusRatio
		  borderWidthRatio: bwRatio
		  filledRadio: filledRadio
]

{ #category : 'private - choice controls' }
ModernCairoStamps class >> renderChoiceControlKind: kind selected: isSelected size: px isDark: isDark [

	^ self
		  renderChoiceControlKind: kind
		  selected: isSelected
		  size: px
		  isDark: isDark
		  style: #default
]

{ #category : 'private - choice controls' }
ModernCairoStamps class >> renderChoiceControlKind: kind selected: isSelected size: px isDark: isDark style: style [

	self isCairoAvailable ifTrue: [
		[
		^ self
			  renderChoiceControlCairoKind: kind
			  selected: isSelected
			  size: px
			  isDark: isDark
			  style: style ]
			on: Error
			do: [ :e | "fall through to pure-Form fallback" ] ].
	^ self
		  renderChoiceControlFallbackKind: kind
		  selected: isSelected
		  size: px
		  isDark: isDark
		  style: style
]

{ #category : 'stamps - window controls' }
ModernCairoStamps class >> switchControlFormSetSelected: isSelected isDark: isDark [

	^ self switchControlFormSetSelected: isSelected isDark: isDark style: #adwaita
]

{ #category : 'stamps - window controls' }
ModernCairoStamps class >> switchControlFormSetSelected: isSelected isDark: isDark style: style [
	"Answer a cached multi-scale FormSet (28x16 @ 1x .. 70x40 @ 2.5x) for GTK4 (#adwaita) or Material 3 (#material3) pill toggle switches, un-premultiplied once for Morphic ImageFillStyle"

	| key |
	key := {
		       #switchControlFormSet.
		       100.
		       { isSelected. style }.
		       isDark.
		       self currentThemeKey }.
	^ self atKey: key ifAbsentPut: [
		  | forms |
		  forms := #( 1 1.25 1.5 2 2.5 ) collect: [ :s |
			           self
				           renderSwitchControlSelected: isSelected
				           width: (28 * s) rounded
				           height: (16 * s) rounded
				           isDark: isDark
				           style: style ].
		  FormSet extent: 28 @ 16 depth: 32 forms: forms ]
]

{ #category : 'private - choice controls' }
ModernCairoStamps class >> renderSwitchControlCairoSelected: isSelected width: w height: h isDark: isDark [

	^ self
		  renderSwitchControlCairoSelected: isSelected
		  width: w
		  height: h
		  isDark: isDark
		  style: #adwaita
]

{ #category : 'private - choice controls' }
ModernCairoStamps class >> switchPaletteSelected: isSelected isDark: isDark style: style [
	"Answer { trackBg. trackBorder. knobFill. checkColor. shadowAlpha. borderWidthRatio. knobRadiusRatio }"

	style = #material3 ifTrue: [
		^ {
			  (isSelected
				   ifTrue: [ Color fromHexString: '0B57D0' ]
				   ifFalse: [
					   isDark
						   ifTrue: [ Color fromHexString: '36343B' ]
						   ifFalse: [ Color fromHexString: 'E1E3E1' ] ]).
			  (isSelected
				   ifTrue: [ Color transparent ]
				   ifFalse: [ Color fromHexString: '747775' ]).
			  (isSelected
				   ifTrue: [ Color white ]
				   ifFalse: [ Color fromHexString: '747775' ]).
			  (Color fromHexString: '0B57D0').
			  (isSelected ifTrue: [ 0.16 ] ifFalse: [ 0.0 ]).
			  0.095.
			  (isSelected ifTrue: [ 0.78 ] ifFalse: [ 0.54 ]) } ].
	^ {
		  (isSelected
			   ifTrue: [ Color fromHexString: '3584E4' ]
			   ifFalse: [
				   isDark
					   ifTrue: [ Color fromHexString: '4A4A52' ]
					   ifFalse: [ Color fromHexString: 'CECECC' ] ]).
		  (isSelected
			   ifTrue: [ Color transparent ]
			   ifFalse: [ Color fromHexString: 'B8B8B5' ]).
		  Color white.
		  Color transparent.
		  0.22.
		  0.05.
		  0.78 }
]

{ #category : 'private - choice controls' }
ModernCairoStamps class >> roundedBoxDistanceX: dx y: dy halfWidth: halfW halfHeight: halfH radius: r [

	| qx qy |
	qx := dx abs - (halfW - r).
	qy := dy abs - (halfH - r).
	^ ((qx max: 0.0) squared + (qy max: 0.0) squared) sqrt
	  + ((qx max: qy) min: 0.0) - r
]

{ #category : 'private - choice controls' }
ModernCairoStamps class >> switchCheckmarkDistanceX: dx y: dy knobRadius: r [

	^ (self
		   segmentDistanceX: dx
		   y: dy
		   x1: r * -0.45
		   y1: r * 0.04
		   x2: r * -0.12
		   y2: r * 0.36) min: (self
			   segmentDistanceX: dx
			   y: dy
			   x1: r * -0.12
			   y1: r * 0.36
			   x2: r * 0.48
			   y2: r * -0.32)
]

{ #category : 'private - choice controls' }
ModernCairoStamps class >> renderSwitchControlCairoSelected: isSelected width: w height: h isDark: isDark style: style [

	| pal |
	pal := self switchPaletteSelected: isSelected isDark: isDark style: style.
	^ self
		  renderSwitchControlCairoSelected: isSelected
		  width: w
		  height: h
		  palette: pal
		  drawCheckmark: (style = #material3 and: [ isSelected ])
]

{ #category : 'private - choice controls' }
ModernCairoStamps class >> renderSwitchControlCairoSelected: isSelected width: w height: h palette: pal drawCheckmark: drawCheck [

	| surface pad trackRect trackR knobR cy kx bw |
	surface := AthensCairoSurface extent: w @ h.
	bw := (h * (pal at: 6)) max: (drawCheck ifTrue: [ 1.4 ] ifFalse: [ 0.85 ]).
	pad := (h * 0.0625) max: 1.0.
	trackRect := pad @ pad extent: (w - (pad * 2.0)) @ (h - (pad * 2.0)).
	trackR := trackRect height / 2.0.
	knobR := trackR * (pal at: 7).
	cy := h / 2.0.
	kx := isSelected
		      ifTrue: [ trackRect right - trackR ]
		      ifFalse: [ trackRect left + trackR ].
	surface drawDuring: [ :canvas |
		| stroke |
		canvas surface clear.
		canvas setPaint: (pal at: 1).
		canvas drawShape: (self cairoRoundedPathOn: surface rect: trackRect radius: trackR).
		(pal at: 2) isTransparent ifFalse: [
			stroke := canvas setStrokePaint: (pal at: 2).
			stroke width: bw.
			canvas drawShape: (self
					 cairoRoundedPathOn: surface
					 rect: (trackRect insetBy: bw / 2.0)
					 radius: ((trackR - (bw / 2.0)) max: 0.0)) ].
		(pal at: 5) > 0.0 ifTrue: [
			canvas setPaint: (Color black alpha: (pal at: 5)).
			canvas drawShape: (surface createPath: [ :b |
					 b
						 absolute;
						 moveToX: kx + knobR Y: cy + ((h * 0.04) max: 0.6);
						 arcCenterX: kx
						 centerY: cy + ((h * 0.04) max: 0.6)
						 radius: knobR
						 startAngle: 0.0
						 endAngle: Float twoPi;
						 close ]) ].
		canvas setPaint: (pal at: 3).
		canvas drawShape: (surface createPath: [ :b |
				 b
					 absolute;
					 moveToX: kx + knobR Y: cy;
					 arcCenterX: kx
					 centerY: cy
					 radius: knobR
					 startAngle: 0.0
					 endAngle: Float twoPi;
					 close ]).
		drawCheck ifTrue: [
			stroke := canvas setStrokePaint: (pal at: 4).
			stroke
				width: ((h * 0.095) max: 1.3);
				capRound;
				joinRound.
			canvas drawShape: (surface createPath: [ :b |
					 b
						 absolute;
						 moveToX: kx - (knobR * 0.45) Y: cy + (knobR * 0.04);
						 lineToX: kx - (knobR * 0.12) Y: cy + (knobR * 0.36);
						 lineToX: kx + (knobR * 0.48) Y: cy - (knobR * 0.32) ]) ] ].
	^ self unpremultiplyForm: (self copySurfaceToForm: surface)
]

{ #category : 'private - choice controls' }
ModernCairoStamps class >> renderSwitchControlFallbackSelected: isSelected width: w height: h isDark: isDark [

	^ self
		  renderSwitchControlFallbackSelected: isSelected
		  width: w
		  height: h
		  isDark: isDark
		  style: #adwaita
]

{ #category : 'private - choice controls' }
ModernCairoStamps class >> renderSwitchControlFallbackSelected: isSelected width: w height: h isDark: isDark style: style [
	"Pure-Form SDF fallback for GTK4 (#adwaita) and Material 3 (#material3) toggle switches (straight ARGB32)"

	| pal |
	pal := self switchPaletteSelected: isSelected isDark: isDark style: style.
	^ self
		  renderSwitchControlFallbackSelected: isSelected
		  width: w
		  height: h
		  palette: pal
		  drawCheckmark: (style = #material3 and: [ isSelected ])
]

{ #category : 'private - choice controls' }
ModernCairoStamps class >> renderSwitchControlFallbackSelected: isSelected width: w height: h palette: pal drawCheckmark: drawCheck [
	"Pure-Form SDF fallback for pill toggle switches with explicit palette tuple"

	| form pad halfW halfH cx cy trackR knobR kx shY bw chkHalf |
	form := Form extent: w @ h depth: 32.
	pad := (h * 0.0625) max: 1.0.
	cx := w / 2.0.
	cy := h / 2.0.
	halfW := (w - (pad * 2.0)) / 2.0.
	halfH := (h - (pad * 2.0)) / 2.0.
	trackR := halfH.
	knobR := trackR * (pal at: 7).
	kx := isSelected
		      ifTrue: [ cx + halfW - trackR ]
		      ifFalse: [ cx - halfW + trackR ].
	shY := cy + ((h * 0.04) max: 0.6).
	bw := (h * (pal at: 6)) max: (drawCheck ifTrue: [ 1.4 ] ifFalse: [ 0.85 ]).
	chkHalf := ((h * 0.095) max: 1.3) / 2.0.
	0 to: h - 1 do: [ :y |
		0 to: w - 1 do: [ :x |
			| dist cov rgb |
			dist := self
				        roundedBoxDistanceX: x + 0.5 - cx
				        y: y + 0.5 - cy
				        halfWidth: halfW
				        halfHeight: halfH
				        radius: trackR.
			cov := ((0.5 - dist) min: 1.0) max: 0.0.
			cov > 0.002 ifTrue: [
				rgb := self
					       switchFallbackColorAtX: x + 0.5
					       y: y + 0.5
					       dist: dist
					       palette: pal
					       bw: bw
					       kx: kx
					       cy: cy
					       shY: shY
					       knobR: knobR
					       drawCheck: drawCheck
					       chkHalf: chkHalf.
				form
					pixelValueAt: x @ y
					put: (((cov * 255.0) rounded min: 255) bitShift: 24)
						+ (((rgb first * 255.0) rounded min: 255) bitShift: 16)
						+ (((rgb second * 255.0) rounded min: 255) bitShift: 8)
						+ ((rgb third * 255.0) rounded min: 255) ] ] ].
	^ form
]

{ #category : 'private - choice controls' }
ModernCairoStamps class >> renderSwitchControlSelected: isSelected width: w height: h palette: pal drawCheckmark: drawCheck [

	self isCairoAvailable ifTrue: [
		[
		^ self
			  renderSwitchControlCairoSelected: isSelected
			  width: w
			  height: h
			  palette: pal
			  drawCheckmark: drawCheck ]
			on: Error
			do: [ :e | "fall through to pure-Form fallback" ] ].
	^ self
		  renderSwitchControlFallbackSelected: isSelected
		  width: w
		  height: h
		  palette: pal
		  drawCheckmark: drawCheck
]

{ #category : 'private - choice controls' }
ModernCairoStamps class >> switchFallbackColorAtX: pxC y: pyC dist: dist palette: pal bw: bw kx: kx cy: cy shY: shY knobR: knobR drawCheck: drawCheck chkHalf: chkHalf [

	| trackBg trackBorder knobFill checkColor shAlpha outR outG outB knobCov |
	trackBg := pal at: 1.
	trackBorder := pal at: 2.
	knobFill := pal at: 3.
	checkColor := pal at: 4.
	shAlpha := pal at: 5.
	outR := trackBg red.
	outG := trackBg green.
	outB := trackBg blue.
	trackBorder isTransparent ifFalse: [
		| bMix |
		bMix := 1.0 - (((0.5 - (dist + bw)) min: 1.0) max: 0.0).
		outR := trackBorder red * bMix + (outR * (1.0 - bMix)).
		outG := trackBorder green * bMix + (outG * (1.0 - bMix)).
		outB := trackBorder blue * bMix + (outB * (1.0 - bMix)) ].
	shAlpha > 0.0 ifTrue: [
		| shCov |
		shCov := (((0.5 - ((((pxC - kx) squared + (pyC - shY) squared) sqrt) - knobR)) min: 1.0) max: 0.0) * shAlpha.
		shCov > 0.0 ifTrue: [
			outR := outR * (1.0 - shCov).
			outG := outG * (1.0 - shCov).
			outB := outB * (1.0 - shCov) ] ].
	knobCov := ((0.5 - ((((pxC - kx) squared + (pyC - cy) squared) sqrt) - knobR)) min: 1.0) max: 0.0.
	knobCov > 0.0 ifTrue: [
		outR := knobFill red * knobCov + (outR * (1.0 - knobCov)).
		outG := knobFill green * knobCov + (outG * (1.0 - knobCov)).
		outB := knobFill blue * knobCov + (outB * (1.0 - knobCov)) ].
	(drawCheck and: [ knobCov > 0.0 ]) ifTrue: [
		| chkCov |
		chkCov := (((chkHalf + 0.5 - (self switchCheckmarkDistanceX: pxC - kx y: pyC - cy knobRadius: knobR))
			            min: 1.0) max: 0.0) * knobCov.
		chkCov > 0.0 ifTrue: [
			outR := checkColor red * chkCov + (outR * (1.0 - chkCov)).
			outG := checkColor green * chkCov + (outG * (1.0 - chkCov)).
			outB := checkColor blue * chkCov + (outB * (1.0 - chkCov)) ] ].
	^ { outR. outG. outB }
]

{ #category : 'private - choice controls' }
ModernCairoStamps class >> renderSwitchControlSelected: isSelected width: w height: h isDark: isDark [

	^ self
		  renderSwitchControlSelected: isSelected
		  width: w
		  height: h
		  isDark: isDark
		  style: #adwaita
]

{ #category : 'private - choice controls' }
ModernCairoStamps class >> renderSwitchControlSelected: isSelected width: w height: h isDark: isDark style: style [

	self isCairoAvailable ifTrue: [
		[
		^ self
			  renderSwitchControlCairoSelected: isSelected
			  width: w
			  height: h
			  isDark: isDark
			  style: style ]
			on: Error
			do: [ :e | "fall through to pure-Form fallback" ] ].
	^ self
		  renderSwitchControlFallbackSelected: isSelected
		  width: w
		  height: h
		  isDark: isDark
		  style: style
]

{ #category : 'stamps - window controls' }
ModernCairoStamps class >> tabCloseFormSetBaseSize: baseSize isDark: isDark [
	"Answer a cached multi-scale FormSet (1x..2.5x of baseSize) for Calypso TabMorph close buttons"

	| base key |
	base := baseSize max: 8.
	key := {
		       #tabCloseFormSet.
		       100.
		       base.
		       isDark.
		       self currentThemeKey }.
	^ self atKey: key ifAbsentPut: [
		  | forms |
		  forms := #( 1 1.25 1.5 2 2.5 ) collect: [ :s |
			           self
				           renderWindowControlKind: #close
				           state: #normal
				           size: (base * s) rounded
				           isDark: isDark ].
		  FormSet extent: base @ base depth: 32 forms: forms ]
]

{ #category : 'stamps - window controls' }
ModernCairoStamps class >> tabCloseFormSetIsDark: isDark [

	^ self tabCloseFormSetBaseSize: 12 isDark: isDark
]

{ #category : 'stamps - window controls' }
ModernCairoStamps class >> windowControlFormSetKind: kind state: state isDark: isDark [

	^ self
		  windowControlFormSetKind: kind
		  state: state
		  isDark: isDark
		  style: #default
]

{ #category : 'stamps - window controls' }
ModernCairoStamps class >> windowControlFormSetKind: kind state: state isDark: isDark style: style [
	"Answer a cached multi-scale FormSet (16x16 @ 1x, 24x24 @ 1.5x, 32x32 @ 2x) for SystemWindow titlebar controls, un-premultiplied once for Morphic ImageFillStyle"

	| key |
	key := {
		       #windowControlFormSet.
		       100.
		       { kind. state. style }.
		       isDark.
		       self currentThemeKey }.
	^ self atKey: key ifAbsentPut: [
		  | forms |
		  forms := #( 16 20 24 32 40 ) collect: [ :px |
			           self
				           renderWindowControlKind: kind
				           state: state
				           size: px
				           isDark: isDark
				           style: style ].
		  FormSet extent: 16 @ 16 depth: 32 forms: forms ]
]

{ #category : 'private - window controls' }
ModernCairoStamps class >> windowControlGlyphDistanceKind: kind x: dx y: dy size: px [

	| d step |
	kind = #close ifTrue: [
		d := px * 0.19.
		^ (self segmentDistanceX: dx y: dy x1: d negated y1: d negated x2: d y2: d) min:
			  (self segmentDistanceX: dx y: dy x1: d y1: d negated x2: d negated y2: d) ].
	kind = #minimize ifTrue: [
		d := px * 0.21.
		^ self segmentDistanceX: dx y: dy x1: d negated y1: 0.0 x2: d y2: 0.0 ].
	kind = #maximize ifTrue: [
		d := px * 0.18.
		^ ((self segmentDistanceX: dx y: dy x1: d negated y1: d negated x2: d y2: d negated) min:
			   (self segmentDistanceX: dx y: dy x1: d y1: d negated x2: d y2: d)) min:
			  ((self segmentDistanceX: dx y: dy x1: d y1: d x2: d negated y2: d) min:
				   (self segmentDistanceX: dx y: dy x1: d negated y1: d x2: d negated y2: d negated)) ].
	d := px * 0.20.
	step := px * 0.14.
	^ ((self segmentDistanceX: dx y: dy x1: d negated y1: step negated x2: d y2: step negated) min:
		   (self segmentDistanceX: dx y: dy x1: d negated y1: 0.0 x2: d y2: 0.0)) min:
		  (self segmentDistanceX: dx y: dy x1: d negated y1: step x2: d y2: step)
]
