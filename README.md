# modern-morphic.st

Hybrid Morphic & Spec2 UI modernization for Pharo 12 to 15: a modular core with neutral Gray (`ModernLightTheme`) and Dark (`ModernDarkTheme`) themes plus dedicated theme packages for **GTK4 / GNOME Libadwaita Light** (`ModernMorphic-GTK`), **Google Material 3 Light** (`ModernMorphic-Material3`), and **Red Hat Bluecurve GTK 3/4** (`ModernMorphic-Bluecurve`, inspired by [`neeeeow/Bluecurve`](https://github.com/neeeeow/Bluecurve)), theme-following Material Symbols Rounded (`MaterialSymbolsThemeIcons`) and full-colour Red Hat Bluecurve (`BluecurveThemeIcons`) UI icons from [`material-icons.st`](https://github.com/massimo-nocentini/material-icons.st), embedded Noto / Google Sans / Luxi typography (`fonts.st`), LRU-cached Athens-Cairo FFI vector stamps (with automatic pure-`Form` SDF fallback when Cairo FFI is unavailable), physical-pixel anti-aliased rounded window corners without outer shadow halos, and surgical SHA-256 source-guarded HiDPI / FastTable / tab / taskbar runtime overrides that leave zero core Pharo packages modified.

## Loading

```smalltalk
Metacello new
	baseline: 'ModernMorphic';
	repository: 'github://massimo-nocentini/modern-morphic.st:master/src';
	load.

"Optional: load the GPL-3.0 Red Hat Bluecurve theme (also loads Luxi fonts & BluecurveThemeIcons)"
Metacello new
	baseline: 'ModernMorphic';
	repository: 'github://massimo-nocentini/modern-morphic.st:master/src';
	load: #( 'Bluecurve' 'Overrides' ).

ModernMorphic installAdwaitaLight.    "GTK4 / GNOME Libadwaita Light (default in Pharo Batteries)"
ModernMorphic installMaterial3Light.  "Google Material 3 Light (tonal surfaces, pill buttons, M3 switches)"
ModernMorphic installBluecurve.       "Red Hat Bluecurve GTK 3/4 (8 color schemes, full-colour Bluecurve icons, Luxi Sans, Noto Sans Mono for code)"
ModernMorphic installBluecurveScheme: #strawberry. "Bluecurve dynamic scheme (#default, #berriesAndCream, #gnome, #grape, #lime, #slate, #strawberry, #tangerine)"
ModernMorphic installLight.           "Modern Light (Default Gray UI + monochrome Color gray Material Symbols)"
ModernMorphic installDark.            "Modern Dark (Tokyo Night)"
ModernMorphic toggleTheme.            "Toggle active Light theme <-> Modern Dark with live refresh"
ModernMorphic uninstall.              "Restore original theme, fonts, icons, and stock methods"
```

Individual groups can also be loaded standalone (`load: 'Core'`, `load: #( 'GTK' 'Overrides' )`, `load: #( 'Material3' 'Overrides' )`, `load: #( 'Bluecurve' 'Overrides' )`, or `load: 'All'` to load every theme and test suite). For a local checkout: `repository: 'tonel:///path/to/modern-morphic.st/src'`.

## Packages & Groups

- **`ModernMorphic-Core`** (group `Core`):
  - Theme-agnostic `ModernMorphic` facade (`availableThemeClasses`, `availableThemeModes`, `currentMode`, `installLight`, `installDark`, `toggleTheme`, `uninstall`, `verify`, Pharo `<systemsettings>` integration, and live open-window refresh across `SystemWindow`, `RubScrolledTextMorph`, `FTTableMorph`, `TabGroupMorph`, `TabSelectorMorph`, `MenubarMorph`, and `TaskbarMorph`).
  - `ModernLightTheme < PharoLightTheme` + `ModernLightColorConfigurator` (neutral Gray `#FFFFFF` / `#F5F5F5` / `#EBEBEB` surfaces, Pharo default `#F0F0F0` World background, `#D0D0D0` hairline borders, `Color gray` `#808080` accents/controls, full monochrome `Color gray` `MaterialSymbolsThemeIcons`, `#modernLightStyleTable`) and `ModernDarkTheme < PharoDarkTheme` + `ModernDarkColorConfigurator` (Tokyo Night `#1A1B26` / `#16161E` / `#24283B`, `#7AA2F7` accent, `#modernDarkStyleTable`).
  - Shared vector chrome & rendering: `ModernCairoStamps` (bounded LRU cache of Athens-Cairo FFI rounded boxes, corner masks, window controls, choice controls, and pill switches for `#default`, `#adwaita`, and `#material3`, with pure-`Form` SDF fallbacks), `ModernCornerRounder`, `ModernHeaderBarFillStyle`, `ModernTabPanelBorderStyle`, `ModernRoundedFillStyle`, `ModernFocusIndicatorMorph`, `ModernIconScaleRegistry`, and `ModernThemeChrome`.
  - Theme-following Material Symbols Rounded UI icons (`MaterialSymbolsThemeIcons` from `material-icons.st`) and embedded Noto typography (`Noto` / `NotoSansFonts` from `fonts.st`).
- **`ModernMorphic-GTK`** & **`ModernMorphic-GTK-Tests`** (groups `GTK`, `GTKTests`):
  - `ModernAdwaitaLightTheme < ModernLightTheme` + `ModernAdwaitaLightColorConfigurator` + GNOME Builder `#modernAdwaitaLightStyleTable` + `ModernMorphic installAdwaitaLight` / `isAdwaitaLight`.
  - Warm GNOME Libadwaita Light surfaces (`#FFFFFF` view, `#F7F7F6` window, `#F1F1F0` active / `#E8E8E6` inactive HeaderBar with `1 px` bottom separator, `#E2E2E0` desktop backdrop), crisp `1 px` `#C2C2BF` border with `12 px` Cairo corners and zero outer drop shadows, circular `#E1E1DF` HeaderBar window pills, `28×16` `GtkSwitch` pill toggles, filled-dot `#3584E4` radio buttons, borderless `6 px` tinted buttons, and `AdwTabBar` pill active tabs.
- **`ModernMorphic-Material3`** & **`ModernMorphic-Material3-Tests`** (groups `Material3`, `Material3Tests`):
  - `ModernMaterial3LightTheme < ModernLightTheme` + `ModernMaterial3LightColorConfigurator` + Google Material 3 `#modernMaterial3LightStyleTable` + `ModernMorphic installMaterial3Light` / `isMaterial3Light`.
  - Google Material 3 HCT tonal surface ladder (`#FFFFFF` view, `#F3F6FC` Surface Container Low window & Top App Bar, `#EAEFF8` inactive backdrop, `#E7ECF4` desktop canvas, `#0B57D0` Google Blue Primary, `#D3E3FD` Primary/Secondary Container pills), `16 px` Cairo corners + `1 px` `#C4C7C5` Outline Variant border with zero outer drop shadows, full-pill (`14 px`) Filled Tonal buttons, `28×16` Material 3 Switches (`#0B57D0` + checkmark ON thumb / `#747775` outlined OFF track), ring-and-dot radios, `3 px` inset Primary tab indicator bars, and automatic Google Sans / Google Sans Code pairing when `FontsST-GoogleSans` is loaded (falling back cleanly to Noto Sans).
- **`ModernMorphic-Bluecurve`** & **`ModernMorphic-Bluecurve-Tests`** (optional groups `Bluecurve`, `BluecurveTests`; not in `Core` or `default`, included in `All`; GPL-3.0-or-later, `LICENSE-bluecurve`):
  - `ModernBluecurveTheme < ModernLightTheme` + `ModernBluecurveScheme` + `ModernBluecurveColorConfigurator` + `ModernBluecurveHeaderBarFillStyle` + `ModernBluecurveBevelFillStyle` + `#modernBluecurveStyleTable` + `ModernMorphic installBluecurve` / `installBluecurveScheme:` / `bluecurveScheme:` / `isBluecurve`.
  - Faithful port of [`neeeeow/Bluecurve`](https://github.com/neeeeow/Bluecurve) with all **8 dynamic color schemes** (`#default` `#4464AC` Steel Royal Blue on `#E6E6E6` over `#39598C` desktop, `#berriesAndCream`, `#gnome`, `#grape`, `#lime`, `#slate`, `#strawberry`, `#tangerine`) and exact `shade.css` derivations, `7 px` Cairo corners + `1 px` `darkerBorderColor` outer frame with zero outer drop shadows, striped active HeaderBars with bold `#FFFFFF` title text and silver-tinted window-button bays, warm-silver inactive HeaderBars, scheme-derived 3D beveled titlebar controls, beveled buttons, classic white square checkboxes & circular radios with scheme-derived borders & marks, GTK 3/4 `[ I | ]` / `[ | o ]` switches, connected raised folder tabs, `13 px` beveled scrollbar sliders with centered diagonal `///` grip ridges, glossy progress bars, `#FFFFBF` tooltips, automatic full-colour `BluecurveThemeIcons` (`material-icons.st` `BluecurveThemePack`) pairing, and automatic **Luxi Sans / Noto Sans Mono** (`fonts.st` `Luxi`) pairing.
- **`ModernMorphic-Overrides`** (group `Overrides`):
  - `ModernMorphicGuards` & `ModernMorphicOverrides`: SHA-256 normalized-source-guarded runtime method patches installed unpreemptively with `SystemAnnouncer` suspended (`MCWorkingCopy modified == false`, zero Epicea noise, re-verified on `SessionManager` `startUp:`, exact `CompiledMethod` restoration on `uninstall`/`unload`): `#hidpiIcons`, `#hidpiDamage`, `#roundedCorners`, `#metricsAndTabs`, and `#taskbarSafety`.
- **`ModernMorphic-Tests`** (group `Tests`): core SUnit verification suite covering palettes, contrast, Shout tables, Cairo LRU stamps & SDF parity, SHA-256 guards, `MCWorkingCopy` hygiene, HiDPI `FormSet` scaling, fractional damage snapping, integer FastTable rows, and live open-window theme switching.

## License

- Core and default packages (`BaselineOfModernMorphic`, `ModernMorphic-Core`, `ModernMorphic-Overrides`, `ModernMorphic-GTK`, `ModernMorphic-Material3`, `ModernMorphic-Tests`, `ModernMorphic-GTK-Tests`, `ModernMorphic-Material3-Tests`): **MIT** ([LICENSE](LICENSE)).
- Optional Red Hat Bluecurve packages (`ModernMorphic-Bluecurve`, `ModernMorphic-Bluecurve-Tests`, groups `Bluecurve` and `BluecurveTests` — derived from [`neeeeow/Bluecurve`](https://github.com/neeeeow/Bluecurve)): **GNU General Public License v3.0 or later** ([LICENSE-bluecurve](LICENSE-bluecurve), [NOTICE](NOTICE)).
