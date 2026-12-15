Extension { #name : 'SystemWindow' }

{ #category : '*ModernMorphic-Core' }
SystemWindow >> shadowMargins [
	"Expand fullBounds by the ModernMorphic 9-slice diffuse drop shadow margins when active so moving or closing a window leaves zero shadow trails; fall back to Morph>>#shadowMargins under stock themes"

	(self hasDropShadow and: [ self theme respondsTo: #modernShadowMarginFor: ])
		ifTrue: [ ^ self theme modernShadowMarginFor: self ].
	^ super shadowMargins
]
