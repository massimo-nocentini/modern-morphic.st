Extension { #name : 'ModernMorphic' }

{ #category : '*ModernMorphic-Nord' }
ModernMorphic class >> installNordDark [
	"Install Modern Nord Dark (Polar Night, Frost #88C0D0 & Aurora), Noto fonts, Snow Storm Material Symbols icons, and SHA-256 guarded HiDPI overrides"

	<script>
	^ self activateThemeClass: ModernNordDarkTheme
]

{ #category : '*ModernMorphic-Nord' }
ModernMorphic class >> installNordLight [
	"Install Modern Nord Light (Snow Storm, Frost #5E81AC & Aurora), Noto fonts, Polar Night Material Symbols icons, and SHA-256 guarded HiDPI overrides"

	<script>
	^ self activateThemeClass: ModernNordLightTheme
]

{ #category : '*ModernMorphic-Nord' }
ModernMorphic class >> isNord [

	^ self isNordDark or: [ self isNordLight ]
]

{ #category : '*ModernMorphic-Nord' }
ModernMorphic class >> isNordDark [

	^ UITheme current isKindOf: ModernNordDarkTheme
]

{ #category : '*ModernMorphic-Nord' }
ModernMorphic class >> isNordLight [

	^ UITheme current isKindOf: ModernNordLightTheme
]
