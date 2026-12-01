## 3.1.0

* 69 more spinners - now **109** in total (`SpinnerType`), inspired by the common loader shapes you see in
  popular loader collections but drawn natively in Flutter (no assets, any color, animated).
  New groups: more dots (gooey, pendulum, sized ring ...), arcs and rings (target, wobble, concentric ...),
  bars (grow, audio, thin, spokes ...), blocks and shapes (stairs, pinwheel, diamond, plus ...),
  **13 gears** and extra special ones (ecgSoft, heartsRow, wifiSolid, clockSimple).
* `SpinnerGallery` now builds tiles lazily (only visible tiles animate) and groups: Dots, Rings, Bars, Shapes, Gears, Special, Fun.

## 3.0.0

**New**
* 40 premium animated spinners: `LoaderSource.spinner(SpinnerType.xxx)` or `SpinnerLoader(type: ...)`
  (dots, rings, bars, shapes, special, fun).
* `LoaderSource.watch(...)` - the clockwise "watch" fill orb, polished.
* `SpinnerGallery` - a preview page of every loader (tap to copy the code).
* New premium water orb (linear rise, layered waves, bubbles, glass look); center text up to 2 characters.

**Breaking (renamed)**
* `CustomLoadingTheme` -> `OrbTheme`
* `CustomLoadingIndicator` -> `OrbLoader` (new `style: OrbStyle.water | OrbStyle.clock`)
* `LiquidCircularPainter` -> `WaterOrbPainter` (+ new `ClockOrbPainter`)
* Folder `loader/liquid` -> `loader/orb`
* `OrbTheme`: removed `accentColor`, `showSparkles`, `fromColors`, `updateThemeByStoreId`;
  `activeEntityTheme`/`setActiveTheme` -> `activeTheme`/`setActiveTheme`.
* `LoaderSource.liquid(...)` keeps its name.

## 2.1.0

* Smoother progress, readable inline message color, `AppLoader` default size 80.

## 2.0.0

* Initial public release.
