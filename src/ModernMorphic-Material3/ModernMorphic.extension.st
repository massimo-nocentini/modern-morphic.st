Extension { #name : 'ModernMorphic' }

{ #category : '*ModernMorphic-Material3' }
ModernMorphic class >> installMaterial3Light [
	"Install Modern Material 3 Light (Google Material 3), Google Sans / Google Sans Code fonts (when available, else Noto), Material Symbols icons, and SHA-256 guarded HiDPI overrides"

	<script>
	^ self activateThemeClass: ModernMaterial3LightTheme
]

{ #category : '*ModernMorphic-Material3' }
ModernMorphic class >> isMaterial3Light [

	^ UITheme current isKindOf: ModernMaterial3LightTheme
]
