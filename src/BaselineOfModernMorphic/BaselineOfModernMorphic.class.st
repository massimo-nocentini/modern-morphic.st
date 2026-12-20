"
I load `modern-morphic.st`, Morphic & Spec2 UI modernization for Pharo 12 to 15:

- `ModernMorphic-Core` (group `Core`): `ModernMorphic` facade, `ModernLightTheme`, `ModernDarkTheme`, `ModernLightColorConfigurator`, `ModernDarkColorConfigurator`, `ModernCairoStamps` (Athens-Cairo FFI 9-slice & vector stamp LRU cache with pure-`Form` fallback), `ModernHeaderBarFillStyle`, `ModernTabPanelBorderStyle`, `ModernCornerRounder`, `ModernIconScaleRegistry`, `ModernFocusIndicatorMorph`, Shout syntax tables, Material Symbols UI icons (`MaterialSymbolsThemeIcons` from `material-icons.st`), and embedded Noto typography (`fonts.st`);
- `ModernMorphic-GTK` (group `GTK`): `ModernAdwaitaLightTheme` (GTK4 / GNOME Libadwaita Light), `ModernAdwaitaLightColorConfigurator`, GNOME Builder Shout style table, `ModernMorphic installAdwaitaLight` — with `ModernMorphic-GTK-Tests` (group `GTKTests`);
- `ModernMorphic-Material3` (group `Material3`): `ModernMaterial3LightTheme` (Google Material 3 Light with tonal surface ladder, 16 px shadow-free windows, full-pill buttons, outlined-OFF / checkmark-ON Material 3 Switches, 3 px inset tab indicators, pairing automatically with Google Sans / Google Sans Code when `FontsST-GoogleSans` is loaded or Noto Sans otherwise), `ModernMaterial3LightColorConfigurator`, Google Material 3 Shout style table, `ModernMorphic installMaterial3Light` — with `ModernMorphic-Material3-Tests` (group `Material3Tests`);
- `ModernMorphic-Overrides` (group `Overrides`): SHA-256 source-guarded runtime patches (`#hidpiIcons`, `#hidpiDamage`, `#roundedCorners`, `#metricsAndTabs`, `#taskbarSafety`) installed unpreemptively with `SystemAnnouncer` suspended so core Pharo packages stay `modified = false`;
- `ModernMorphic-Tests` (group `Tests`): core SUnit test suite;
- group `default`: `Core`, `Overrides`, `GTK`, `Material3`, `Tests`, `GTKTests`, and `Material3Tests`.

Loading changes nothing until `ModernMorphic installLight`, `ModernMorphic installDark`, `ModernMorphic installAdwaitaLight`, or `ModernMorphic installMaterial3Light` is evaluated.
"
Class {
	#name : 'BaselineOfModernMorphic',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfModernMorphic',
	#package : 'BaselineOfModernMorphic'
}

{ #category : 'baselines' }
BaselineOfModernMorphic >> baseline: spec [

	<baseline>
	spec for: #common do: [
		spec
			baseline: 'FontsST'
			with: [
				spec
					repository: 'github://massimo-nocentini/fonts.st:master/src';
					loads: #( 'Noto' ) ];
			baseline: 'MaterialIcons'
			with: [
				spec
					repository: 'github://massimo-nocentini/material-icons.st:master/src';
					loads: #( 'SymbolsThemePack' ) ].
		spec
			package: 'ModernMorphic-Core'
			with: [ spec requires: #( 'FontsST' 'MaterialIcons' ) ];
			package: 'ModernMorphic-GTK'
			with: [ spec requires: #( 'ModernMorphic-Core' ) ];
			package: 'ModernMorphic-Material3'
			with: [ spec requires: #( 'ModernMorphic-Core' ) ];
			package: 'ModernMorphic-Overrides'
			with: [
				spec
					requires: #( 'ModernMorphic-Core' );
					postLoadDoIt: #overridesPostLoad ];
			package: 'ModernMorphic-Tests'
			with: [ spec requires: #( 'ModernMorphic-Core' 'ModernMorphic-Overrides' ) ];
			package: 'ModernMorphic-GTK-Tests'
			with: [ spec requires: #( 'ModernMorphic-GTK' 'ModernMorphic-Overrides' 'ModernMorphic-Tests' ) ];
			package: 'ModernMorphic-Material3-Tests'
			with: [ spec requires: #( 'ModernMorphic-Material3' 'ModernMorphic-Overrides' 'ModernMorphic-Tests' ) ].
		spec
			group: 'Core' with: #( 'ModernMorphic-Core' );
			group: 'Overrides' with: #( 'ModernMorphic-Core' 'ModernMorphic-Overrides' );
			group: 'GTK' with: #( 'Core' 'ModernMorphic-GTK' );
			group: 'Material3' with: #( 'Core' 'ModernMorphic-Material3' );
			group: 'Tests' with: #( 'ModernMorphic-Tests' );
			group: 'GTKTests' with: #( 'ModernMorphic-GTK-Tests' );
			group: 'Material3Tests' with: #( 'ModernMorphic-Material3-Tests' );
			group: 'default' with: #( 'Core' 'Overrides' 'GTK' 'Material3' 'Tests' 'GTKTests' 'Material3Tests' ) ]
]

{ #category : 'doits' }
BaselineOfModernMorphic >> overridesPostLoad [

	(Smalltalk globals at: #ModernMorphicOverrides ifAbsent: [ nil ]) ifNotNil: [ :cls |
		cls refreshAfterLoad ]
]
