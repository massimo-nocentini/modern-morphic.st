Extension { #name : 'ModernMorphic' }

{ #category : '*ModernMorphic-Catppuccin' }
ModernMorphic class >> availableCatppuccinAccents [

	^ ModernCatppuccinPalette availableAccentDomainValues
]

{ #category : '*ModernMorphic-Catppuccin' }
ModernMorphic class >> catppuccinAccent [

	^ ModernCatppuccinPalette currentAccentSymbol
]

{ #category : '*ModernMorphic-Catppuccin' }
ModernMorphic class >> catppuccinAccent: anAccentSymbol [

	ModernCatppuccinPalette currentAccentSymbol: anAccentSymbol.
	self isCatppuccin ifTrue: [
		(UITheme current respondsTo: #rebuildPaletteForCurrentCatppuccinAccent) ifTrue: [
			UITheme current rebuildPaletteForCurrentCatppuccinAccent ].
		ModernCairoStamps flushCache.
		self refreshOpenWindows ]
]

{ #category : '*ModernMorphic-Catppuccin' }
ModernMorphic class >> catppuccinSettingsOn: aBuilder [

	<systemsettings>
	| picker |
	picker := aBuilder pickOne: #catppuccinAccent.
	self setParent: #modernMorphic onSetting: picker.
	picker
		target: self;
		label: 'Catppuccin accent color';
		domainValues: self availableCatppuccinAccents;
		description: 'Switch between the 14 official Catppuccin pastel accent colors (Mauve, Blue, Lavender, Sapphire, Sky, Teal, Green, Yellow, Peach, Maroon, Red, Pink, Flamingo, Rosewater) with live open-window refresh'
]

{ #category : '*ModernMorphic-Catppuccin' }
ModernMorphic class >> installCatppuccinFrappe [
	"Install Modern Catppuccin Frappe (Dark), Noto fonts, Subtext1 Material Symbols icons, and SHA-256 guarded HiDPI overrides"

	<script>
	^ self activateThemeClass: ModernCatppuccinFrappeTheme
]

{ #category : '*ModernMorphic-Catppuccin' }
ModernMorphic class >> installCatppuccinLatte [
	"Install Modern Catppuccin Latte (Light), Noto fonts, Subtext1 Material Symbols icons, and SHA-256 guarded HiDPI overrides"

	<script>
	^ self activateThemeClass: ModernCatppuccinLatteTheme
]

{ #category : '*ModernMorphic-Catppuccin' }
ModernMorphic class >> installCatppuccinMacchiato [
	"Install Modern Catppuccin Macchiato (Dark), Noto fonts, Subtext1 Material Symbols icons, and SHA-256 guarded HiDPI overrides"

	<script>
	^ self activateThemeClass: ModernCatppuccinMacchiatoTheme
]

{ #category : '*ModernMorphic-Catppuccin' }
ModernMorphic class >> installCatppuccinMocha [
	"Install Modern Catppuccin Mocha (Dark), Noto fonts, Subtext1 Material Symbols icons, and SHA-256 guarded HiDPI overrides"

	<script>
	^ self activateThemeClass: ModernCatppuccinMochaTheme
]

{ #category : '*ModernMorphic-Catppuccin' }
ModernMorphic class >> isCatppuccin [

	^ (UITheme current respondsTo: #isCatppuccinTheme) and: [
		  UITheme current isCatppuccinTheme ]
]

{ #category : '*ModernMorphic-Catppuccin' }
ModernMorphic class >> isCatppuccinFrappe [

	^ UITheme current class == ModernCatppuccinFrappeTheme
]

{ #category : '*ModernMorphic-Catppuccin' }
ModernMorphic class >> isCatppuccinLatte [

	^ UITheme current class == ModernCatppuccinLatteTheme
]

{ #category : '*ModernMorphic-Catppuccin' }
ModernMorphic class >> isCatppuccinMacchiato [

	^ UITheme current class == ModernCatppuccinMacchiatoTheme
]

{ #category : '*ModernMorphic-Catppuccin' }
ModernMorphic class >> isCatppuccinMocha [

	^ UITheme current class == ModernCatppuccinMochaTheme
]
