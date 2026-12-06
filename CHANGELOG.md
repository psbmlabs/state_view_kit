## 3.8.2

* Ready for pub.dev: shorter description, `topics`, `issue_tracker`, `example/` app, `.pubignore`.
* Dependencies: `connectivity_plus` now allows versions 6 and 7, `flutter_lints` 6.
* Installation instructions live in `INSTALL.md` only (the README links to it).
* Docs: platform setup (Android `INTERNET` permission, macOS entitlement).

## 3.8.1

* Fix: `PullRefreshController` called the protected `notifyListeners()` from outside the class.

## 3.8.0

* **Pull to refresh** with YOUR loader: `PullToRefresh(onRefresh:, loader: LoaderSource..., child: ListView(...))`.
  Use any loader of the package (orbs fill while you pull, the 109 spinners, Lottie, SVG, image, widget) or design
  your own indicator with `indicatorBuilder` (`PullRefreshInfo`: phase, progress, shown, isRefreshing ...).
  Options: `triggerDistance`, `extent`, `pushContent`, `haptics`, `indicatorBackground`, `PullRefreshController`
  for starting a refresh from code.
* `StateView`: `StateViewOptions(pullToRefresh: PullRefreshConfig(...))` + optional `onRefresh`.
  `.future` reloads silently (the list stays visible; if the reload fails the data stays and `onError` is called),
  `.stream` re-subscribes, `.status` calls your `onRefresh`. The empty / error / offline views can be pulled too.

## 3.7.1

* `NetworkMonitor.instance.simulate(NetworkStatus.offline)` to preview your design without touching Wi-Fi.

## 3.7.0

* **Faster offline detection.** Wi-Fi / data switched off is reported after only 300 ms (`interfaceLostDelay`);
  "connected but no internet" after 1.2 s (`confirmOfflineAfter`). The default internet check is now a TCP
  connect to public IPs (no DNS, no data) which fails almost instantly. New presets:
  `NetworkMonitorOptions.instant()` (no waiting) and `.batterySaver()`. Optional `heartbeat` to catch a silently
  dead connection, and `NetworkMonitor.instance.reportFailure()` for your HTTP error handler.
* **8 premium built-in styles** for `NetworkGuard`: `card`, `glass`, `fullPage`, `banner`, `pill`, `toast`,
  `snackbar`, `bottomSheet` (pulsing icon, frosted glass, progress line ...).
* **Back online is fully optional and customizable**: show nothing (default), the built-in message
  (`showBackOnline: true`), or a different design (`backOnline`, `backOnlineBuilder`, `backOnlineStyle`,
  `backOnlinePlacement`, `backOnlineBlocking`, `backOnlineConfig`, `backOnlineDuration`).
* Entrance animation per placement (slide from top / bottom, scale in the center).

## 3.6.0

* The simplest way to use `NetworkGuard`: design ONE widget and hand it over:
  `NetworkGuard.popup / .fullScreen / .banner / .toast / .bottomSheet(offline: MyWidget(), child: child!)`
  or `NetworkGuard(offline: MyWidget(), ...)`.
* `NetworkGuardInfo.of(context)` inside your widget gives `retry`, `isRetrying`, `dismiss`, `offlineSince`.
* `backOnline:` widget for the moment the connection returns (shown automatically when given).

## 3.5.0

* `NetworkGuard`: show ANYTHING when the internet is gone - built-in looks (`card`, `banner`, `toast`,
  `bottomSheet`) with your texts / icon / colors, or your own widget via `offlineBuilder`
  (overlay, popup, sheet, toast, full page). Blocking or not, placement, blur, dismiss, "back online" message.
* `NetworkMonitor`: one shared, battery-friendly monitor. Event driven (no polling while online), paused in the
  background, checks again on resume, reference counted (no leaks), real internet check with a grace delay
  against flicker. Options: `NetworkMonitor.configure(NetworkMonitorOptions(...))`, `NetworkProbes.dns/http`.
* `NetworkStatusBuilder` for "no internet" UI anywhere inside a screen.
* `StateView` now uses the shared monitor (one subscription for the whole app) and re-checks after an error.
  Fixed: auto-retry on reconnect did not fire.

## 3.4.0

* Shimmer colors: `baseColor`, `highlightColor`, `period`, `direction` on `Shimmer`, on `StateViewOptions`
  (`shimmerBaseColor`, `shimmerHighlightColor`, `shimmerPeriod`, `shimmerDirection`) and app-wide through
  `StateViewConfig.configure(shimmerBaseColor: ..., shimmerHighlightColor: ...)`.
* Any design becomes a shimmer loader: `Shimmer(child: ...)`, `anyWidget.withShimmer()`,
  `Shimmer(enabled: isLoading, child: yourRealUI)` and `StateViewOptions(skeleton:/skeletonBuilder:)`.
* `ShimmerDirection` (ltr, rtl, ttb, btt).
* New skeleton blocks: `ShimmerLine`, `ShimmerCircle`, `ShimmerCardList`, `ShimmerProfile`,
  `ShimmerArticle`, `ShimmerChat`.

## 3.3.1

* The empty / error / offline / success view is now **compact** by default (smaller icon, tighter spacing,
  smaller button, max width 320). `StateMessageConfig(compact: false)` brings back the roomy look.
* New `StateMessageConfig` fields: `compact`, `maxWidth`, `buttonStyle`.

## 3.3.0

* Customize every state: `StateViewOptions(empty:, error:, offline:, success:)` take a `StateMessageConfig`
  with a picture (`StateVisual`: icon, Lottie, SVG, image, any loader or widget), title, text and button -
  each part can be shown, hidden or restyled (`showVisual`, `showTitle`, `showMessage`, `showAction`,
  `StateMessageConfig.iconOnly`, `StateMessageConfig.textOnly`).
* Success state: `successDisplay` = `content` (default), `message` (only the success message) or
  `messageThenContent` (message first, then your content after `successMessageDuration`).
* Loading: `loaderSize`, `loadingMessage` (text under the loader, null = no text), `loadingMessageStyle`.
* App-wide defaults: `StateViewConfig.configure(emptyStyle:, errorStyle:, offlineStyle:, successStyle:,
  successTitle:, successMessage:)`.
* `StateMessageView` takes a `config`; `StateViewOptions.emptyIcon` is now nullable.

## 3.2.0

* Speed control for the built-in loaders: `speed` (multiplier) and `duration` (exact loop time) on
  `LoaderSource.spinner`, `SpinnerLoader`, and `speed` on `LoaderSource.liquid/watch` and `OrbLoader`.
  Set one default for the whole app with `StateViewConfig.configure(loaderSpeed: 1.5)`.
* `SpinnerType.radar`: choose how many dots are visible with `dotCount` (1 to 24, default 3).
* `SpinnerGallery(speed: ...)`.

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
