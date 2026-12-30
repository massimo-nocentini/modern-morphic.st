"
I load `modern-morphic.st`, Morphic & Spec2 UI modernization for Pharo 12 to 15:

- `ModernMorphic-Core` (group `Core`, MIT): `ModernMorphic` facade, `ModernLightTheme`, `ModernDarkTheme`, `ModernLightColorConfigurator`, `ModernDarkColorConfigurator`, `ModernCairoStamps` (Athens-Cairo FFI 9-slice & vector stamp LRU cache with pure-`Form` fallback), `ModernHeaderBarFillStyle`, `ModernTabPanelBorderStyle`, `ModernCornerRounder`, `ModernIconScaleRegistry`, `ModernFocusIndicatorMorph`, Shout syntax tables, Material Symbols UI icon integration (`material-icons.st` `SymbolsThemePack`), and embedded Noto typography (`fonts.st` `Noto`);
- `ModernMorphic-GTK` (group `GTK`, MIT): `ModernAdwaitaLightTheme` (GTK4 / GNOME Libadwaita Light), `ModernAdwaitaLightColorConfigurator`, GNOME Builder Shout style table, `ModernMorphic installAdwaitaLight` — with `ModernMorphic-GTK-Tests` (group `GTKTests`);
- `ModernMorphic-Material3` (group `Material3`, MIT): `ModernMaterial3LightTheme` (Google Material 3 Light), `ModernMaterial3LightColorConfigurator`, Google Material 3 Shout style table, `ModernMorphic installMaterial3Light` — with `ModernMorphic-Material3-Tests` (group `Material3Tests`);
- `ModernMorphic-Nord` (group `Nord`, MIT): `ModernNordPalette` (`nord0`..`nord15`), `ModernNordDarkTheme` (Polar Night), `ModernNordLightTheme` (Snow Storm), Frost-accented vector controls & Shout style tables, `ModernMorphic installNordDark` / `installNordLight` — with `ModernMorphic-Nord-Tests` (group `NordTests`);
- `ModernMorphic-Catppuccin` (group `Catppuccin`, MIT): `ModernCatppuccinPalette` (all 4 official flavors `#latte`, `#frappe`, `#macchiato`, `#mocha` x all 26 named tokens and 14 live accents), `ModernCatppuccinLatteTheme`, `ModernCatppuccinFrappeTheme`, `ModernCatppuccinMacchiatoTheme`, `ModernCatppuccinMochaTheme`, Shout style tables, `ModernMorphic installCatppuccinLatte` / `installCatppuccinFrappe` / `installCatppuccinMacchiato` / `installCatppuccinMocha` / `catppuccinAccent:` — with `ModernMorphic-Catppuccin-Tests` (group `CatppuccinTests`);
- `ModernMorphic-Overrides` (group `Overrides`, MIT): SHA-256 source-guarded runtime patches (`#hidpiIcons`, `#hidpiDamage`, `#roundedCorners`, `#metricsAndTabs`, `#taskbarSafety`) installed unpreemptively with `SystemAnnouncer` suspended so core Pharo packages stay `modified = false`;
- `ModernMorphic-Tests` (group `Tests`, MIT): core SUnit test suite;
- group `default` (100% MIT): `Core`, `Overrides`, `GTK`, `Material3`, `Nord`, `Catppuccin`, `Tests`, `GTKTests`, `Material3Tests`, `NordTests`, and `CatppuccinTests`;
- `ModernMorphic-Bluecurve` (optional group `Bluecurve`, GPL-3.0-or-later, `LICENSE-bluecurve`): `ModernBluecurveTheme` (Red Hat Bluecurve GTK 3/4 port of `neeeeow/Bluecurve`, with all 8 dynamic color schemes in `ModernBluecurveScheme`, striped HeaderBars in `ModernBluecurveHeaderBarFillStyle`, 3D beveled buttons / `///` scrollbar sliders / folder tabs / glossy progress bars in `ModernBluecurveBevelFillStyle`, scheme-derived beveled titlebar buttons / square checkboxes / circular radios / rectangular `[ I | ]` switches, full-colour `BluecurveThemeIcons` from `material-icons.st`, and automatic Luxi Sans / Noto Sans Mono typography (`ModernBluecurveFonts`) from `fonts.st` `Luxi` and `Noto`), `ModernBluecurveColorConfigurator`, `#modernBluecurveStyleTable`, `ModernMorphic installBluecurve` — with `ModernMorphic-Bluecurve-Tests` (group `BluecurveTests`);
- group `All`: `default`, `Bluecurve`, and `BluecurveTests`.

Loading changes nothing until one of the `ModernMorphic install*` theme selectors is evaluated.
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
			project: 'FontsST-Luxi'
			copyFrom: 'FontsST'
			with: [ spec loads: #( 'Luxi' ) ];
			baseline: 'MaterialIcons'
			with: [
				spec
					repository: 'github://massimo-nocentini/material-icons.st:master/src';
					loads: #( 'SymbolsThemePack' ) ];
			project: 'MaterialIcons-Bluecurve'
			copyFrom: 'MaterialIcons'
			with: [ spec loads: #( 'BluecurveThemePack' ) ].
		spec
			package: 'ModernMorphic-Core'
			with: [ spec requires: #( 'FontsST' 'MaterialIcons' ) ];
			package: 'ModernMorphic-GTK'
			with: [ spec requires: #( 'ModernMorphic-Core' ) ];
			package: 'ModernMorphic-Material3'
			with: [ spec requires: #( 'ModernMorphic-Core' ) ];
			package: 'ModernMorphic-Nord'
			with: [ spec requires: #( 'ModernMorphic-Core' ) ];
			package: 'ModernMorphic-Catppuccin'
			with: [ spec requires: #( 'ModernMorphic-Core' ) ];
			package: 'ModernMorphic-Bluecurve'
			with: [
				spec requires:
					#( 'ModernMorphic-Core' 'FontsST-Luxi' 'MaterialIcons-Bluecurve' ) ];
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
			with: [ spec requires: #( 'ModernMorphic-Material3' 'ModernMorphic-Overrides' 'ModernMorphic-Tests' ) ];
			package: 'ModernMorphic-Nord-Tests'
			with: [ spec requires: #( 'ModernMorphic-Nord' 'ModernMorphic-Overrides' 'ModernMorphic-Tests' ) ];
			package: 'ModernMorphic-Catppuccin-Tests'
			with: [ spec requires: #( 'ModernMorphic-Catppuccin' 'ModernMorphic-Overrides' 'ModernMorphic-Tests' ) ];
			package: 'ModernMorphic-Bluecurve-Tests'
			with: [ spec requires: #( 'ModernMorphic-Bluecurve' 'ModernMorphic-Overrides' 'ModernMorphic-Tests' ) ].
		spec
			group: 'Core' with: #( 'ModernMorphic-Core' );
			group: 'Overrides' with: #( 'ModernMorphic-Core' 'ModernMorphic-Overrides' );
			group: 'GTK' with: #( 'Core' 'ModernMorphic-GTK' );
			group: 'Material3' with: #( 'Core' 'ModernMorphic-Material3' );
			group: 'Nord' with: #( 'Core' 'ModernMorphic-Nord' );
			group: 'Catppuccin' with: #( 'Core' 'ModernMorphic-Catppuccin' );
			group: 'Bluecurve' with: #( 'Core' 'ModernMorphic-Bluecurve' );
			group: 'Tests' with: #( 'ModernMorphic-Tests' );
			group: 'GTKTests' with: #( 'ModernMorphic-GTK-Tests' );
			group: 'Material3Tests' with: #( 'ModernMorphic-Material3-Tests' );
			group: 'NordTests' with: #( 'ModernMorphic-Nord-Tests' );
			group: 'CatppuccinTests' with: #( 'ModernMorphic-Catppuccin-Tests' );
			group: 'BluecurveTests' with: #( 'ModernMorphic-Bluecurve-Tests' );
			group: 'default' with: #( 'Core' 'Overrides' 'GTK' 'Material3' 'Nord' 'Catppuccin' 'Tests' 'GTKTests' 'Material3Tests' 'NordTests' 'CatppuccinTests' );
			group: 'All' with: #( 'default' 'Bluecurve' 'BluecurveTests' ) ]
]

{ #category : 'doits' }
BaselineOfModernMorphic >> overridesPostLoad [

	(Smalltalk globals at: #ModernMorphicOverrides ifAbsent: [ nil ]) ifNotNil: [ :cls |
		cls refreshAfterLoad ]
]
