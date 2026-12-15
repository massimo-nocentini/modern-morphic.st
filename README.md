# modern-morphic.st

Hybrid Morphic & Spec2 UI modernization for Pharo 12 to 15: crisp Daylight and Dark themes (`ModernLightTheme`, `ModernDarkTheme`), Google Sans UI & code typography (`GoogleSans` from [`fonts.st`](https://github.com/massimo-nocentini/fonts.st)), LRU-cached Athens-Cairo FFI 9-slice shadows and anti-aliased stamps (with automatic pure-`Form` fallback when Cairo FFI is unavailable), and surgical SHA-256 source-guarded HiDPI / FastTable / tab runtime overrides that leave zero core Pharo packages modified.

## Loading

```smalltalk
Metacello new
	baseline: 'ModernMorphic';
	repository: 'github://massimo-nocentini/modern-morphic.st:master/src';
	load.

ModernMorphic installLight.   "Daylight UI (default in Pharo Batteries)"
ModernMorphic installDark.    "1-call switch to Modern Dark"
ModernMorphic toggleTheme.    "Toggle Light <-> Dark with live open-window refresh"
ModernMorphic uninstall.      "Restore original theme, fonts, and stock methods"
```

For a local checkout: `repository: 'tonel:///path/to/modern-morphic.st/src'`.

## Packages & Groups

- **`ModernMorphic-Core`** (group `Core`):
  - `ModernMorphic` facade (`installLight`, `installDark`, `toggleTheme`, `uninstall`, `verify`, Pharo `<systemsettings>` Settings integration, and live open-window refresh across `SystemWindow`, `RubScrolledTextMorph`, `FTTableMorph`, `TabGroupMorph`, `TabSelectorMorph`, `MenubarMorph`, and `TaskbarMorph`).
  - `ModernLightTheme < PharoLightTheme` + `ModernLightColorConfigurator < LightThemeColorConfigurator` (`#FFFFFF` / `#F6F8FA` / `#EEF1F5` / `#E2E7EE` surfaces, `#D0D7DE` 1 px hairline borders, `#1F2328` primary text, `#656D76` muted text, `#0969DA` accent, `#DDF4FF` soft selection, semantic status/diff tokens, and `#modernLightStyleTable` Shout syntax highlighting).
  - `ModernDarkTheme < PharoDarkTheme` + `ModernDarkColorConfigurator < DarkThemeColorConfigurator` (`#1A1B26` / `#16161E` / `#24283B` / `#2F3549` surfaces, `#3B4261` 1 px hairline borders, `#C0CAF5` primary text, `#787C99` muted text, `#7AA2F7` accent, `#364A82` / `#283457` selection, semantic status/diff tokens, and `#modernDarkStyleTable` Shout syntax highlighting).
  - Quiet widget chrome: `ModernTabPanelBorderStyle` (1 px top hairline + 2 px active-tab accent underline, flush content surface with no 4 px slate frame), 8 px pill scrollbars (`ModernRoundedFillStyle`, collapsed borderless arrow buttons, no thumb shadow or 3D inset bevel), anti-aliased 4 px rounded buttons, `ModernFocusIndicatorMorph` (transparent overlay focus ring resilient across `adoptPaneColor:` and live theme switches), and crisp multi-scale (`1×`, `1.5×`, `2×`) vector window controls.
  - `ModernCairoStamps`: bounded LRU cache of Athens-Cairo FFI 9-slice soft window shadows, rounded pill/button stamps, anti-aliased corner coverage masks, and vector window controls, composited directly via BitBlt Rule 34 (`Form blendAlphaScaled`, premultiplied ARGB32) or un-premultiplied once for generic Morphic `FormSet`s, with pure-`Form` SDF fallback when Cairo FFI is unavailable.
  - Google Sans typography via `GoogleSans` (plain `Google Sans` for UI, monospaced `Google Sans Code` for code) from `github://massimo-nocentini/fonts.st`.
- **`ModernMorphic-Overrides`** (group `Overrides`):
  - `ModernMorphicGuards` & `ModernMorphicOverrides`: SHA-256 normalized-source-guarded runtime method patches installed unpreemptively with `SystemAnnouncer` suspended (`MCWorkingCopy modified == false`, zero Epicea noise, re-verified on `SessionManager` `startUp:`, exact `CompiledMethod` restoration on `uninstall`/`unload`):
    1. `#hidpiIcons`: `Canvas>>#formSet:at:sourceRect:rule:`, `ScalingCanvas>>#scaledFormForFormSet:`, `#drawFormSet:at:`, `#translucentFormSet:at:`, `#stencilFormSet:at:color:`, `#formSet:at:sourceRect:rule:`, `#image:at:sourceRect:rule:`, `ImageMorph>>#form:`, and `AlphaImageMorph>>#image:size:` resolving `ModernIconScaleRegistry` weak `Form -> FormSet` mappings (`ThemeIcons current` / `MaterialSymbolsThemeIcons` + `FormMapping`) — including 1-element `FormSet form: aForm` wrappers used by `ImageMorph`, `AlphaImageMorph`, and `MenuItemMorph` — at arbitrary scales (`1.25×`, `1.5×`, `2×`) without `WarpBlt` upscaling.
    2. `#hidpiDamage`: `OSWorldRenderer>>#updateDamage:` snapping physical damage rectangles via `(origin * scale) floor corner: (corner * scale) ceiling`.
    3. `#roundedCorners`: `FormCanvas>>#roundCornersOf:in:during:` and `PluggableCanvas>>#roundCornersOf:in:during:` performing physical-pixel Cairo anti-aliased corner compositing (falling back to `CornerRounder` when Cairo FFI is unavailable).
    4. `#metricsAndTabs`: `FTTableMorph class>>#defaultRowHeight` (comfortable integer row height, e.g. `25 px` instead of `20.333...` Float), Calypso's `TabMorph>>#drawOn:` (clean flat tabs with active accent underline instead of jagged diagonal polygons), and `RubScrollBar>>#normalThumbFillStyle` / `#pressedThumbFillStyle` (preserving rounded pill scrollbar thumbs in Rubric code editors).
- **`ModernMorphic-Tests`** (group `Tests`): SUnit verification suite covering palettes, contrast, Shout tables, Cairo LRU stamps, Rule 34 alpha & no-Cairo fallback, SHA-256 guards, `MCWorkingCopy` hygiene, HiDPI `FormSet` scaling, fractional damage snapping, integer FastTable rows, and live open-window theme switching.

## License

MIT ([LICENSE](LICENSE)).
