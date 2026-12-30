"
I configure the semantic palette of `ModernBluecurveTheme` dynamically from the active `ModernBluecurveScheme` (`#default`, `#berriesAndCream`, `#gnome`, `#grape`, `#lime`, `#slate`, `#strawberry`, `#tangerine` from `neeeeow/Bluecurve`):

- Classic Red Hat Bluecurve surfaces: `#FFFFFF` (`@theme_base_color`) views, editors, and tables inside `@theme_bg_color` window chrome (`#E6E6E6` in Default), `@prelight_color` hover controls, `@bg_active_color` recessed tabs/active fills, Pharo's default light World background (`#F0F0F0`, untouched across all schemes), and `#FFFFBF` pale-yellow tooltips;
- Typography & Accessibility: `#000000` (`@theme_text_color`, 21:1 WCAG AAA on `#FFFFFF` and >13:1 AAA on every scheme's `bgColor`), upstream `@insensitive_fg_color` muted ink, `@theme_selected_bg_color` primary scheme accent, normal `textColor` for `classExtensionColor` (italicized via `ModernExtensionTableDecorator`), and high-contrast pastel `selectionColor` (>11.5:1 WCAG AAA under `#000000` across all 8 schemes).

License: GNU General Public License v3.0 or later (`LICENSE-bluecurve`, `NOTICE`).
"
Class {
	#name : 'ModernBluecurveColorConfigurator',
	#superclass : 'ModernLightColorConfigurator',
	#instVars : [
		'scheme'
	],
	#category : 'ModernMorphic-Bluecurve',
	#package : 'ModernMorphic-Bluecurve'
}

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> accentColor [

	^ self scheme selectedBgColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> badgeColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> caretColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> menuSelectionColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> urlColor [

	^ self accentColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> balloonBackgroundColor [

	^ self scheme tooltipBgColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> baseColor [

	^ self scheme bgColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> basePassiveBackgroundColor [

	^ self scheme insensitiveBgColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> borderColor [

	^ self scheme borderColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> buttonColor [

	^ self scheme bgColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> classExtensionColor [

	^ self textColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> dangerBackgroundColor [

	^ ModernBluecurveScheme mix: self scheme errorColor with: Color white weight: 0.14
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> dangerTextColor [

	^ self scheme errorColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> darkBaseColor [

	^ self scheme activeBgColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> desktopColor [
	"Leave Pharo's default light World background (#F0F0F0) untouched across all Bluecurve schemes"

	^ LightThemeColorConfigurator new desktopColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> highlightTextColor [

	^ ModernBluecurveScheme shade: self scheme warningColor factor: 0.74
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> lightBackgroundColor [

	^ self scheme prelightColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> lightBaseColor [

	^ self scheme prelightColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> lightSelectionColor [

	^ self scheme selectionColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> mouseOverColor [

	^ self scheme prelightColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> mutedTextColor [

	^ self scheme insensitiveFgColor
]

{ #category : 'accessing' }
ModernBluecurveColorConfigurator >> scheme [

	^ scheme ifNil: [ ModernBluecurveScheme current ]
]

{ #category : 'accessing' }
ModernBluecurveColorConfigurator >> scheme: aScheme [

	scheme := aScheme
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> scrollbarColor [

	^ self scheme bgColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> scrollbarImageColorFor: aScrollbar [

	^ self scheme darkerBorderColor
]

{ #category : 'fill-styles' }
ModernBluecurveColorConfigurator >> scrollbarNormalFillStyleFor: aScrollbar [

	^ SolidFillStyle color: self scheme troughBgColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> secondarySelectionColor [

	^ self scheme secondarySelectionColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> selectionBarColor [

	^ self scheme selectedBgColor alpha: 0.08
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> selectionColor [

	^ self scheme selectionColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> successBackgroundColor [

	^ ModernBluecurveScheme mix: self scheme successColor with: Color white weight: 0.16
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> successTextColor [

	^ ModernBluecurveScheme shade: self scheme successColor factor: 0.62
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> textColor [

	^ Color black
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> veryLightSelectionColor [

	^ self scheme secondarySelectionColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> warningBackgroundColor [

	^ ModernBluecurveScheme mix: self scheme warningColor with: Color white weight: 0.15
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> warningTextColor [

	^ ModernBluecurveScheme shade: self scheme warningColor factor: 0.74
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> windowColor [

	^ self scheme bgColor
]

{ #category : 'colors' }
ModernBluecurveColorConfigurator >> windowShadowColor [

	^ Color black alpha: 0.18
]
