"
I configure the Google Material 3 Light (Google Blue `#0B57D0` seed in HCT tonal ladder) semantic palette of `ModernMaterial3LightTheme`:

- Tonal Surface Ladder (replaces outer drop shadows with clean tonal depth): `#FFFFFF` (`Surface Container Lowest` / view & card), `#F3F6FC` (`Surface Container Low` / window & Top App Bar), `#EAEFF8` (`Surface Container` / inactive backdrop), `#E7ECF4` (`Surface Container High` / desktop canvas), `#E3EAF6` (tonal pill button fill);
- Outline & Hairlines: `#C4C7C5` (`Outline Variant` outer window border), `#D3DBE8` (Top App Bar hairline & internal dividers), `#747775` (`Outline` for M3 switch OFF track and unselected radio rings);
- Typography: `#1F1F1F` (`On-Surface`, >16:1 WCAG AAA), `#444746` (`On-Surface Variant`, >9.2:1 WCAG AAA);
- Primary & Secondary Container Accents: `#0B57D0` (Google Material 3 Primary Blue 40), `#D3E3FD` (Primary / Secondary Container selection & hover pill, >12.5:1 AAA under `#1F1F1F` text), `#E8F0FE` (very light tint);
- Semantic tokens: M3 Green (`#146C2E` / `#E6F4EA`), M3 Amber (`#B06000` / `#FEF7E0`), M3 Error Red (`#B3261E` / `#F9DEDC`), M3 Tertiary Purple (`#6750A4`).
"
Class {
	#name : 'ModernMaterial3LightColorConfigurator',
	#superclass : 'ModernLightColorConfigurator',
	#category : 'ModernMorphic-Material3',
	#package : 'ModernMorphic-Material3'
}

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> accentColor [

	^ Color fromHexString: '0B57D0'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> badgeColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> caretColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> menuSelectionColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> urlColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> baseColor [
	"Material 3 Surface Container Low"

	^ Color fromHexString: 'F3F6FC'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> basePassiveBackgroundColor [
	"Material 3 Surface Container (inactive backdrop)"

	^ Color fromHexString: 'EAEFF8'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> borderColor [
	"Material 3 soft Outline Variant divider"

	^ Color fromHexString: 'D3DBE8'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> buttonColor [
	"Material 3 Filled Tonal button fill"

	^ Color fromHexString: 'E3EAF6'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> classExtensionColor [

	^ self textColor
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> dangerBackgroundColor [

	^ Color fromHexString: 'F9DEDC'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> dangerTextColor [

	^ Color fromHexString: 'B3261E'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> darkBaseColor [

	^ Color fromHexString: 'C2D8FB'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> desktopColor [
	"Material 3 Surface Container High desktop backdrop"

	^ Color fromHexString: 'E7ECF4'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> diffAdditionalLineBackgroundColor [

	^ Color fromHexString: 'E6F4EA'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> diffAdditionalTextInLineBackgroundColor [

	^ Color fromHexString: 'CEEAD6'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> diffModificatedLineBackgroundColor [

	^ Color fromHexString: 'FEF7E0'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> diffRemovalHighlightColor [

	^ Color fromHexString: 'DC362E'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> diffRemovedLinesBackgroundColor [

	^ Color fromHexString: 'F9DEDC'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> highlightTextColor [

	^ Color fromHexString: 'B06000'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> lightBackgroundColor [

	^ Color fromHexString: 'F8FAFD'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> lightBaseColor [

	^ Color fromHexString: 'EDF2FA'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> lightSelectionColor [
	"Material 3 Secondary / Primary Container blue pill"

	^ Color fromHexString: 'D3E3FD'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> mouseOverColor [

	^ Color fromHexString: 'D3E3FD'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> mutedTextColor [
	"Material 3 On-Surface Variant"

	^ Color fromHexString: '444746'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> scrollbarColor [

	^ Color fromHexString: '747775'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> scrollbarImageColorFor: aScrollbar [

	^ Color fromHexString: '747775'
]

{ #category : 'fill-styles' }
ModernMaterial3LightColorConfigurator >> scrollbarNormalFillStyleFor: aScrollbar [

	^ SolidFillStyle color: (Color fromHexString: 'F8FAFD')
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> secondarySelectionColor [

	^ Color fromHexString: 'E3EAF6'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> selectionBarColor [

	^ (Color fromHexString: '0B57D0') alpha: 0.07
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> selectionColor [

	^ Color fromHexString: 'D3E3FD'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> successBackgroundColor [

	^ Color fromHexString: 'E6F4EA'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> successTextColor [

	^ Color fromHexString: '146C2E'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> textColor [
	"Material 3 On-Surface"

	^ Color fromHexString: '1F1F1F'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> veryLightSelectionColor [

	^ Color fromHexString: 'E8F0FE'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> warningBackgroundColor [

	^ Color fromHexString: 'FEF7E0'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> warningTextColor [

	^ Color fromHexString: 'B06000'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> windowColor [
	"Material 3 Surface Container Low"

	^ Color fromHexString: 'F3F6FC'
]

{ #category : 'colors' }
ModernMaterial3LightColorConfigurator >> windowShadowColor [

	^ Color black alpha: 0.16
]
