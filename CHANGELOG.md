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
