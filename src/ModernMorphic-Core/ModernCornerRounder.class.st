"
I round the corners of Morphs on `FormCanvas` and `ScalingCanvas` at physical pixel resolution using cached anti-aliased corner coverage masks from `ModernCairoStamps`.

- On `ScalingCanvas` (`1.25x`, `1.5x`, `2x`), I save and composite the physical `formCanvas` corner pixels directly at physical radius `(logicalRadius * scale) rounded`, avoiding `CornerRounder`'s 6-pixel 1-bit masks and `ScalingCanvas`'s 1x downscale/upscale blur.
- On 32-bit `FormCanvas` / `ScalingCanvas`, I work identically whether `ModernCairoStamps` uses Athens-Cairo FFI or its pure-`Form` 4x4 supersampled SDF fallback; on filter `PluggableCanvas` subclasses (`AlphaBlendingCanvas`, `ShadowDrawingCanvas`) or non-32-bit targets, I delegate cleanly to stock `CornerRounder`.
"
Class {
	#name : 'ModernCornerRounder',
	#superclass : 'Object',
	#category : 'ModernMorphic-Core',
	#package : 'ModernMorphic-Core'
}

{ #category : 'private' }
ModernCornerRounder class >> blendCornerUnder: underForm over: overForm outerAlphas: outerAlphas borderAlphas: borderAlphas borderColor: borderColor size: m [

	<llvmAot>
	<llvmAotType: #outerAlphas as: #ByteArray>
	<llvmAotType: #m as: #SmallInteger>
	<llvmAotUnroll: 4>
	| out underBits overBits outBits br bg bb ba hasBorder |
	out := Form extent: m @ m depth: 32.
	underBits := underForm bits.
	overBits := overForm bits.
	outBits := out bits.
	br := bg := bb := ba := 0.
	hasBorder := borderAlphas notNil and: [
		             borderColor notNil and: [ borderColor isTransparent not ] ].
	hasBorder ifTrue: [
		br := (borderColor red * 255) rounded.
		bg := (borderColor green * 255) rounded.
		bb := (borderColor blue * 255) rounded.
		ba := (borderColor alpha * 255) rounded ].
	1 to: m * m do: [ :idx |
		| outerA |
		outerA := outerAlphas at: idx.
		outerA = 0
			ifTrue: [ outBits at: idx put: (underBits at: idx) ]
			ifFalse: [
				| bRaw bWeight overWord overWeight underWeight fgR fgG fgB fgA underWord uR uB uG uA outA outR outG outB |
				bRaw := hasBorder
					        ifTrue: [ (borderAlphas at: idx) min: outerA ]
					        ifFalse: [ 0 ].
				bWeight := (bRaw * ba + 127) // 255.
				overWord := overBits at: idx.
				(outerA = 255 and: [ bWeight = 0 ])
					ifTrue: [ outBits at: idx put: overWord ]
					ifFalse: [
						"Exact 3-way partition of unity (bWeight + overWeight + underWeight == 255); when borderColor is opaque (ba = 255), overWeight = 0 on the outer arc so zero interior fill color leaks outside the rounded border"
						overWeight := outerA - bWeight.
						underWeight := 255 - outerA.
						fgA := (overWord bitShift: -24) bitAnd: 16rFF.
						fgR := (overWord bitShift: -16) bitAnd: 16rFF.
						fgG := (overWord bitShift: -8) bitAnd: 16rFF.
						fgB := overWord bitAnd: 16rFF.
						underWord := underBits at: idx.
						uA := (underWord bitShift: -24) bitAnd: 16rFF.
						uR := (underWord bitShift: -16) bitAnd: 16rFF.
						uG := (underWord bitShift: -8) bitAnd: 16rFF.
						uB := underWord bitAnd: 16rFF.
						outR := (br * bWeight + (fgR * overWeight) + (uR * underWeight) + 127) // 255.
						outG := (bg * bWeight + (fgG * overWeight) + (uG * underWeight) + 127) // 255.
						outB := (bb * bWeight + (fgB * overWeight) + (uB * underWeight) + 127) // 255.
						outA := (255 * bWeight + (fgA * overWeight) + (uA * underWeight) + 127) // 255.
						outBits
							at: idx
							put: ((outA bitShift: 24) bitOr:
									 ((outR bitShift: 16) bitOr: ((outG bitShift: 8) bitOr: outB))) ] ] ].
	^ out
]

{ #category : 'private' }
ModernCornerRounder class >> cornerRectFor: physBounds index: cornerIndex size: m [
	"1 = topLeft, 2 = bottomLeft, 3 = bottomRight, 4 = topRight (matching Morphic CornerRounder)"

	cornerIndex = 1 ifTrue: [ ^ physBounds topLeft extent: m @ m ].
	cornerIndex = 2 ifTrue: [ ^ (physBounds left @ (physBounds bottom - m)) extent: m @ m ].
	cornerIndex = 3 ifTrue: [ ^ ((physBounds right - m) @ (physBounds bottom - m)) extent: m @ m ].
	^ ((physBounds right - m) @ physBounds top) extent: m @ m
]

{ #category : 'accessing' }
ModernCornerRounder class >> logicalCornerRadiusFor: aMorph [

	| theme |
	theme := aMorph theme.
	(theme respondsTo: #windowCornerRadiusFor:) ifTrue: [
		^ theme windowCornerRadiusFor: aMorph ].
	aMorph isSystemWindow ifTrue: [ ^ 8 ].
	^ 6
]

{ #category : 'rounding' }
ModernCornerRounder class >> roundCornersOf: aMorph on: aCanvas in: bounds during: aBlock [

	| logicalRadius pair physCanvas scale physBounds maxRadius m cornerList saved rects logicalBorder physBorder fourColors |
	aMorph wantsRoundedCorners ifFalse: [ ^ aBlock value ].
	logicalRadius := self logicalCornerRadiusFor: aMorph.
	pair := ModernCairoStamps physicalCanvasOrNilFor: aCanvas.
	(pair isNil or: [ pair first depth ~= 32 ]) ifTrue: [
		(aCanvas seesNothingOutside: (CornerRounder rectWithinCornersOf: bounds))
			ifTrue: [ ^ aBlock value ].
		^ CornerRounder
			  roundCornersOf: aMorph
			  on: aCanvas
			  in: bounds
			  displayBlock: aBlock
			  borderWidth: aMorph borderWidthForRounding
			  corners: aMorph roundedCorners ].
	(aCanvas seesNothingOutside: (bounds insetBy: 0 @ logicalRadius))
		ifTrue: [ ^ aBlock value ].
	physCanvas := pair first.
	scale := pair second.
	physBounds := scale = 1
		              ifTrue: [ bounds rounded ]
		              ifFalse: [
			              (bounds origin * scale) rounded corner:
				              (bounds corner * scale) rounded ].
	maxRadius := (physBounds width min: physBounds height) // 2.
	m := ((logicalRadius * scale) rounded min: maxRadius) max: 0.
	m < 2 ifTrue: [ ^ aBlock value ].
	cornerList := aMorph roundedCorners.
	saved := Array new: 4.
	rects := Array new: 4.
	cornerList do: [ :i |
		(i between: 1 and: 4) ifTrue: [
			| rect |
			rect := self cornerRectFor: physBounds index: i size: m.
			(physCanvas isVisible: rect) ifTrue: [
				rects at: i put: rect.
				saved at: i put: (physCanvas contentsOfArea: rect) ] ] ].
	aBlock value.
	logicalBorder := aMorph borderWidthForRounding.
	physBorder := logicalBorder <= 0
		              ifTrue: [ 0 ]
		              ifFalse: [ (logicalBorder * scale) rounded max: 1 ].
	physBorder > 0 ifTrue: [ fourColors := aMorph borderStyle colorsAtCorners ].
	1 to: 4 do: [ :i |
		(saved at: i) ifNotNil: [ :underForm |
			| rect overForm masks blended |
			rect := rects at: i.
			overForm := physCanvas contentsOfArea: rect.
			masks := ModernCairoStamps
				         cornerCoverageRadius: m
				         cornerIndex: i
				         borderWidth: physBorder.
			blended := self
				           blendCornerUnder: underForm
				           over: overForm
				           outerAlphas: masks first
				           borderAlphas: masks second
				           borderColor: (fourColors ifNotNil: [ fourColors at: i ])
				           size: m.
			physCanvas drawImage: blended at: rect origin ] ]
]
