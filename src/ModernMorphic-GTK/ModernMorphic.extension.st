Extension { #name : 'ModernMorphic' }

{ #category : '*ModernMorphic-GTK' }
ModernMorphic class >> installAdwaitaLight [
	"Install Modern Adwaita Light (GTK4 / GNOME Libadwaita Light), Noto fonts, Material Symbols icons, and SHA-256 guarded HiDPI overrides"

	<script>
	^ self activateThemeClass: ModernAdwaitaLightTheme
]

{ #category : '*ModernMorphic-GTK' }
ModernMorphic class >> isAdwaitaLight [

	^ UITheme current isKindOf: ModernAdwaitaLightTheme
]
