Extension { #name : 'ModernMorphic' }

{ #category : '*ModernMorphic-Bluecurve' }
ModernMorphic class >> availableBluecurveSchemes [

	^ ModernBluecurveScheme availableSchemeDomainValues
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernMorphic class >> bluecurveScheme [

	^ ModernBluecurveScheme currentSymbol
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernMorphic class >> bluecurveScheme: aSchemeSymbol [

	ModernBluecurveScheme currentSymbol: aSchemeSymbol.
	self isBluecurve ifTrue: [
		(UITheme current respondsTo: #rebuildPaletteForCurrentScheme) ifTrue: [
			UITheme current rebuildPaletteForCurrentScheme ].
		ModernCairoStamps flushCache.
		self refreshOpenWindows ]
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernMorphic class >> bluecurveSettingsOn: aBuilder [

	<systemsettings>
	| picker |
	picker := aBuilder pickOne: #bluecurveScheme.
	self setParent: #modernMorphic onSetting: picker.
	picker
		target: self;
		label: 'Bluecurve color scheme';
		domainValues: self availableBluecurveSchemes;
		description: 'Switch between the 8 Red Hat Bluecurve GTK color schemes (Default, Berries & Cream, GNOME 2, Grape, Lime, Slate, Strawberry, Tangerine) with live open-window refresh'
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernMorphic class >> installBluecurve [
	"Install Modern Bluecurve (Red Hat Bluecurve GTK 3/4), full-colour BluecurveThemeIcons, Luxi Sans / Luxi Mono fonts (when loaded, else Noto), and SHA-256 guarded HiDPI overrides"

	<script>
	^ self activateThemeClass: ModernBluecurveTheme
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernMorphic class >> installBluecurveScheme: aSchemeSymbol [
	"Set the Bluecurve color scheme (#default, #berriesAndCream, #gnome, #grape, #lime, #slate, #strawberry, #tangerine) and activate ModernBluecurveTheme"

	ModernBluecurveScheme currentSymbol: aSchemeSymbol.
	self isBluecurve ifTrue: [
		UITheme current rebuildPaletteForCurrentScheme.
		ModernCairoStamps flushCache.
		self refreshOpenWindows.
		^ UITheme current ].
	^ self activateThemeClass: ModernBluecurveTheme
]

{ #category : '*ModernMorphic-Bluecurve' }
ModernMorphic class >> isBluecurve [

	^ UITheme current isKindOf: ModernBluecurveTheme
]
