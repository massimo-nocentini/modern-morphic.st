"
I load `modern-morphic.st`, Morphic & Spec2 UI modernization for Pharo 12 to 15:

- `ModernMorphic-Core` (group `Core`): `ModernMorphic` facade, `ModernLightTheme`, `ModernDarkTheme`, `ModernLightColorConfigurator`, `ModernDarkColorConfigurator`, `ModernCairoStamps` (Athens-Cairo FFI 9-slice & vector stamp LRU cache with pure-`Form` fallback), Shout syntax tables, quiet widget chrome (`ModernTabPanelBorderStyle`, 8 px pill scrollbars, rounded buttons, anti-aliased rounded window corners without border halo, crisp multi-scale window controls), `ModernIconScaleRegistry`, `ModernCornerRounder`, theme-following Material Symbols UI icons (`MaterialSymbolsThemeIcons` from `github://massimo-nocentini/material-icons.st:master/src`), and Google Sans typography (`GoogleSans` from `github://massimo-nocentini/fonts.st:master/src`);
- `ModernMorphic-Overrides` (group `Overrides`): SHA-256 source-guarded runtime patches (`#hidpiIcons`, `#hidpiDamage`, `#roundedCorners`, `#metricsAndTabs`, `#taskbarSafety`) installed unpreemptively with `SystemAnnouncer` suspended so core Pharo packages stay `modified = false`;
- `ModernMorphic-Tests` (group `Tests`): SUnit test suite;
- group `default`: `Core`, `Overrides` and `Tests`.

Loading changes nothing until `ModernMorphic installLight` or `ModernMorphic installDark` is evaluated.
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
					loads: #( 'GoogleSans' ) ];
			baseline: 'MaterialIcons'
			with: [
				spec
					repository: 'github://massimo-nocentini/material-icons.st:master/src';
					loads: #( 'SymbolsThemePack' ) ].
		spec
			package: 'ModernMorphic-Core'
			with: [ spec requires: #( 'FontsST' 'MaterialIcons' ) ];
			package: 'ModernMorphic-Overrides'
			with: [
				spec
					requires: #( 'ModernMorphic-Core' );
					postLoadDoIt: #overridesPostLoad ];
			package: 'ModernMorphic-Tests'
			with: [ spec requires: #( 'ModernMorphic-Core' 'ModernMorphic-Overrides' ) ].
		spec
			group: 'Core' with: #( 'ModernMorphic-Core' );
			group: 'Overrides' with: #( 'ModernMorphic-Core' 'ModernMorphic-Overrides' );
			group: 'Tests' with: #( 'ModernMorphic-Tests' );
			group: 'default' with: #( 'Core' 'Overrides' 'Tests' ) ]
]

{ #category : 'doits' }
BaselineOfModernMorphic >> overridesPostLoad [

	(Smalltalk globals at: #ModernMorphicOverrides ifAbsent: [ nil ]) ifNotNil: [ :cls |
		cls refreshAfterLoad ]
]
