# state_view_kit

**One widget to manage a whole screen's UI state.**

`StateView` handles every state of a data screen for you:

- Loading skeleton (shimmer) or a custom loader
- Empty state
- Error state
- Offline state (auto-detected)
- Success state
- Retry button (and auto-retry when the connection returns)
- Animated transitions between all states

It works with **Future, Stream, Provider, BLoC, Riverpod** (or anything else) - the package has no state-management dependency.

It also ships a **custom loader** that can be a liquid orb, **Lottie, SVG, image/GIF** or any widget, with a full-screen overlay.

---

## Installation

Add to `pubspec.yaml`:

```yaml
dependencies:
  state_view_kit: ^3.8.1
```

From GitHub (before it is on pub.dev):

```yaml
dependencies:
  state_view_kit:
    git:
      url: https://github.com/psbmlabs/state_view_kit.git
```

From a local folder:

```yaml
dependencies:
  state_view_kit:
    path: ../state_view_kit
```

Then run `flutter pub get` and import:

```dart
import 'package:state_view_kit/state_view_kit.dart';
```

Requires Flutter >= 3.27 (uses `Color.withValues`).

---

## Quick start

### 1. Future

```dart
StateView<List<Product>>.future(
  future: () => repo.fetchProducts(),          // called again on retry
  builder: (context, products) => ProductList(products),
)
```

Empty lists/maps/strings automatically show the **empty** state. Exceptions show **error** (or **offline** if there is no connection).

### 2. Stream

```dart
StateView<List<Message>>.stream(
  stream: chatStream,                           // keep it stable, do not create in build()
  builder: (context, messages) => ChatList(messages),
)
```

### 3. Provider / BLoC / Riverpod / anything (`.status`)

You keep your own state, just describe it:

```dart
// Provider
final vm = context.watch<ProductViewModel>();
StateView<List<Product>>.status(
  status: vm.status,                            // ViewStatus.loading/success/empty/error/offline
  data: vm.products,
  error: vm.error,
  onRetry: vm.load,
  builder: (context, items) => ProductList(items),
)
```

```dart
// BLoC
BlocBuilder<ProductBloc, ProductState>(
  builder: (context, state) => StateView<List<Product>>.status(
    status: state.isLoading
        ? ViewStatus.loading
        : state.error != null ? ViewStatus.error : ViewStatus.success,
    data: state.products,
    error: state.error,
    onRetry: () => context.read<ProductBloc>().add(LoadProducts()),
    builder: (context, items) => ProductList(items),
  ),
)
```

```dart
// Riverpod (AsyncValue)
final async = ref.watch(productsProvider);
return StateView<List<Product>>.status(
  status: async.when(
    loading: () => ViewStatus.loading,
    error: (_, __) => ViewStatus.error,
    data: (_) => ViewStatus.success,
  ),
  data: async.valueOrNull,
  error: async.error,
  onRetry: () => ref.invalidate(productsProvider),
  builder: (context, items) => ProductList(items),
);
```

---

## Customizing (`StateViewOptions`)

Create one options object and reuse it on many screens:

```dart
const options = StateViewOptions(
  loadingStyle: LoadingStyle.loader,            // or LoadingStyle.shimmer (default)
  emptyTitle: 'No products found',
  emptyIcon: Icons.shopping_bag_outlined,
  errorTitle: 'Could not load products',
  retryLabel: 'Try again',
);

StateView<List<Product>>.future(
  future: repo.fetchProducts,
  options: options,
  builder: (context, items) => ProductList(items),
);
```

Every state can be fully replaced: `loadingBuilder`, `emptyBuilder`, `errorBuilder`, `offlineBuilder`.

### Shimmer skeletons

```dart
StateViewOptions(skeleton: ShimmerGrid(crossAxisCount: 2))   // ShimmerList is the default

// your own skeleton - use ShimmerBox only, StateView adds the shimmer
StateViewOptions(
  skeleton: Column(children: [
    ShimmerBox(width: double.infinity, height: 180, radius: 16),
    SizedBox(height: 12),
    ShimmerBox(width: 200),
  ]),
)
```

You can also use `Shimmer(child: ...)` on its own anywhere.

### Global defaults

```dart
void main() {
  StateViewConfig.configure(
    navigatorKey: navigatorKey,                 // for LoaderOverlay without context
    defaultLoadingStyle: LoadingStyle.shimmer,
    defaultLoader: LoaderSource.lottie(asset: 'assets/loading.json'),
    primaryColor: Colors.deepOrange,
    emptyTitle: 'Nothing here yet',
    retryLabel: 'Retry',
  );
  runApp(const MyApp());
}
```

---

## Custom loader (image / SVG / Lottie / liquid)

`LoaderSource` describes the loader. Use it everywhere (`StateViewOptions.loader`, `AppLoader`, `LoaderOverlay`, `LoaderScope`).

```dart
LoaderSource.liquid(letter: 'PB', spinnerColor: Colors.orange)  // built-in liquid orb (letter: max 2 characters)
LoaderSource.lottie(asset: 'assets/loading.json')               // or url: '...'
LoaderSource.svg(asset: 'assets/logo.svg', spin: true)          // or url: '...', tint: Colors.red
LoaderSource.image(asset: 'assets/loading.gif')                 // png / jpg / gif / webp
LoaderSource.widget(const CircularProgressIndicator())          // anything
```

Declare your assets in `pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/loading.json
    - assets/logo.svg
    - assets/loading.gif
```

### Orbs: water and watch

```dart
LoaderSource.liquid(letter: 'PB')   // water rising in a glass orb
LoaderSource.watch(letter: 'P')     // clockwise watch fill
```

The center `letter` takes **any text, maximum 2 characters** (extra characters are ignored). Colors: `spinnerColor`, `secondaryColor`, `letterColor`, `innerColor`, or a whole `OrbTheme` (`OrbTheme.neon()`, `.brand()`, `.ocean()`, `.emerald()`, `.sunset()`). Set a global default with `OrbTheme.setActiveTheme(...)`.

### 109 built-in spinners

```dart
LoaderSource.spinner(SpinnerType.ringComet, color: Colors.orange)
SpinnerLoader(type: SpinnerType.dotsOrbit, size: 64)
```

Every spinner is drawn natively in Flutter, so any color works and no asset is needed.

**Dots (25)**: `dotsBounce`, `dotsWave`, `dotsOrbit`, `dotsRingPulse`, `dotsTriangle`, `dotsSwap`, `dotsGrid`, `dotsSpiral`, `dotsSizedRing`, `dotsFade`, `dotsScale`, `dotsDiagonal`, `dotsStretch`, `dotsSlide`, `dotsArc`, `dotsTail`, `dotsCluster`, `dotPulse`, `dotsBlink`, `dotsGridFade`, `dotsPendulum`, `circlesRingFade`, `circlesTriad`, `gooeyPair`, `gooeyOrbit`  
**Rings (25)**: `ringArc`, `ringDual`, `ringTriple`, `ringSweep`, `ringRipple`, `ringBreath`, `ringDash`, `ringComet`, `ringHalo`, `arcThin`, `arcThick`, `ringTrack`, `ringOpen`, `ringHalf`, `ringFade`, `ringDot`, `arcsTwin`, `spiralArcs`, `ringsConcentric`, `target`, `ringGlow`, `ringOutline`, `barcodeRing`, `ringDashArc`, `ringWobble`  
**Bars (15)**: `barsEqualizer`, `barsFade`, `barsWave`, `barsMiddle`, `barsProgress`, `barsStagger`, `barsGrow`, `barsThin`, `barsRects`, `barsAudio`, `barsJump`, `barsSlide`, `spokesThick`, `lineGrow`, `dashesBlink`  
**Shapes (18)**: `squareFlip`, `blocksShuffle`, `blocksWave`, `squareMorph`, `hexagonTrace`, `triangleTrace`, `infinityTrace`, `blocks2x2`, `blocksPair`, `blocksTriple`, `blocksStairs`, `blocksGridPulse`, `squareSpin`, `diamondSpin`, `pinwheel`, `squareTrace`, `squareBounce`, `plusSpin`  
**Gears (13)**: `gearDouble`, `gearFineRing`, `gearFineHub`, `gearFineSpokes`, `gearFineTarget`, `gearFineMesh`, `gearBoldHole`, `gearBoldDot`, `gearBoldRing`, `gearBoldSolid`, `gearStar`, `gearOutline`, `gearOutlineHub`  
**Special (10)**: `heartBeat`, `heartsRow`, `wifiFade`, `wifiSolid`, `ecgPulse`, `ecgSoft`, `clockTick`, `clockSimple`, `atomOrbit`, `radar`  
**Fun (3)**: `ballBounce`, `pacman`, `petals`  

See them all live (tap a tile to copy its code):

```dart
Scaffold(body: SpinnerGallery(color: Colors.deepPurple))
```

### Pull to refresh (with your own loader)

Use any loader of this package as the refresh indicator, or design your own widget. You handle the actual refresh yourself in `onRefresh` (Provider, BLoC, Riverpod, anything).

```dart
// 1. Standalone: any vertical scroll view
PullToRefresh(
  onRefresh: () => productProvider.reload(),          // you handle it
  loader: LoaderSource.spinner(SpinnerType.ringComet, color: Colors.orange),
  child: ListView.builder(...),
)

// the orbs fill with water while you pull
PullToRefresh(
  onRefresh: reload,
  loader: LoaderSource.liquid(letter: 'P'),           // or watch, Lottie, SVG, image, any widget
  child: ListView(...),
)

// 2. Your own indicator widget
PullToRefresh(
  onRefresh: reload,
  pushContent: true,                                  // push the list down (header style)
  indicatorBuilder: (context, info) => MyIndicator(info),
  child: ListView(...),
)

// 3. Inside StateView: one line to turn it on
StateView<List<Product>>.future(
  future: repo.fetchProducts,
  options: StateViewOptions(
    pullToRefresh: PullRefreshConfig(loader: LoaderSource.liquid(letter: 'P')),
  ),
  builder: (context, items) => ListView(...),         // must be a scroll view
)
```

What your own indicator gets (`PullRefreshInfo`):

| Field | Meaning |
|---|---|
| `phase` | `idle`, `pulling`, `armed` (release now to refresh), `refreshing`, `done` |
| `progress` | 0 to 1 while pulling (1 = armed), stays 1 while refreshing |
| `shown`, `extent` | visible pixels of the indicator area / its full height |
| `isRefreshing`, `isArmed`, `isDone` | shortcuts |

Options (`PullToRefresh` or `PullRefreshConfig`): `triggerDistance` (default 90 px), `extent` (64), `pushContent`, `haptics`, `indicatorBackground`, `completeDelay`, `onPhaseChanged`, `onError`, `enabled`.
Start a refresh from your own code (a button, a push message):

```dart
final refresh = PullRefreshController();
PullToRefresh(controller: refresh, onRefresh: reload, child: ListView(...));
refresh.refresh();          // shows the indicator and runs onRefresh
```

**In `StateView`:**
- `.future` reloads silently: the list stays visible while loading. If the reload fails the old data stays and `PullRefreshConfig(onError: ...)` is called (show a snackbar there).
- `.stream` listens again. `.status` (Provider, BLoC, Riverpod) needs your own `onRefresh: () => ...`.
- Give `onRefresh:` to replace the default behaviour with your own.
- The empty, error and offline views can be pulled down too.

Notes: the scroll view should be the direct child (a `ListView`, `GridView`, `CustomScrollView` ...). Short lists can be pulled as well. By default the scroll views below use the same clamping physics on Android and iOS so the gesture feels identical; set `keepPlatformPhysics: true` to keep iOS bounce.

### No internet: `NetworkGuard`

Show anything you like when the internet is gone. Put it once in `MaterialApp.builder`:

```dart
MaterialApp(
  builder: (context, child) => NetworkGuard(child: child!),
)
```

**The simplest way: design ONE widget and hand it to the package.**

```dart
MaterialApp(
  builder: (context, child) => NetworkGuard.toast(   // popup, fullScreen, banner, toast, bottomSheet
    offline: const MyNoInternetWidget(),             // YOUR widget
    child: child!,
  ),
)

class MyNoInternetWidget extends StatelessWidget {
  const MyNoInternetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final info = NetworkGuardInfo.of(context);       // retry, isRetrying, dismiss
    return Card(
      child: ListTile(
        leading: const Icon(Icons.wifi_off),
        title: const Text('No internet'),
        trailing: TextButton(
          onPressed: info.isRetrying ? null : info.retry,
          child: Text(info.isRetrying ? '...' : 'Retry'),
        ),
      ),
    );
  }
}
```

Whatever you design is shown while the internet is gone and removed when it returns. Where it appears: `NetworkGuard.popup` (centered, blocks the app), `.fullScreen` (a whole page), `.banner` (top), `.toast` (bottom), `.bottomSheet`.
Optional `backOnline: MyBackOnlineWidget()` is shown for a moment when the connection returns.

**Pick a built-in look** and change its texts / icon:

```dart
NetworkGuard(
  style: NetworkGuardStyle.toast,        // card, glass, fullPage, banner, pill, toast, snackbar, bottomSheet
  showBackOnline: true,                  // a short "Back online" message
  config: const StateMessageConfig(
    title: 'No connection',
    showMessage: false,
    actionLabel: 'Retry',
  ),
  child: child!,
)
```

**Or design everything yourself** (overlay, popup, bottom sheet, toast, a full page ... any widget):

```dart
NetworkGuard(
  placement: NetworkGuardPlacement.bottom,   // fullScreen, center, top, bottom
  blocking: false,                           // true = a barrier covers the app
  offlineBuilder: (context, info) => MyOfflineSheet(
    isRetrying: info.isRetrying,
    onRetry: info.retry,                     // checks the connection right now
    onClose: info.dismiss,                   // hide until the connection changes
  ),
  child: child!,
)
```

Other options: `barrierColor`, `barrierBlur`, `dismissible`, `safeArea`, `transitionDuration`, `backOnlineBuilder`, `onStatusChanged`.

**8 premium built-in styles** (`style:`):

| Style | Look | App behind it |
|---|---|---|
| `card` (default) | centered card with a pulsing icon | blocked |
| `glass` | frosted-glass card over a blurred screen | blocked |
| `fullPage` | a whole page with a big pulsing icon | blocked |
| `banner` | colored bar at the top | usable |
| `pill` | small "Offline" pill with a pulsing dot at the top | usable |
| `toast` | floating card at the bottom | usable |
| `snackbar` | bar on the bottom edge with a progress line while retrying | usable |
| `bottomSheet` | bottom sheet with a handle | blocked |

**"Back online": show nothing, a message, or a different design.**

```dart
// 1. nothing at all (default)
NetworkGuard(child: child!)

// 2. the built-in "Back online" message
NetworkGuard(showBackOnline: true, child: child!)

// 3. a different design: a blocking card while offline, a green toast when back
NetworkGuard(
  style: NetworkGuardStyle.glass,
  backOnlineStyle: NetworkGuardStyle.pill,
  backOnlineConfig: const StateMessageConfig(title: 'Connected again'),
  backOnlineDuration: const Duration(seconds: 3),
  child: child!,
)

// 4. your own widgets for both
NetworkGuard.popup(
  offline: const MyNoInternetCard(),
  backOnline: const MyWelcomeBackToast(),      // optional
  child: child!,
)

// force "nothing" even if you gave a widget
NetworkGuard(backOnline: const MyToast(), showBackOnline: false, child: child!)
```

Also `backOnlinePlacement`, `backOnlineBlocking`.

**How fast does it notice? (and how to make it faster)**

- Wi-Fi / mobile data switched off or airplane mode: about **300 ms** after Android / iOS report it.
- Wi-Fi connected but no internet: about **1.2 s** (one failed check, then a second look).
- The check is a tiny TCP connect to public IPs. No DNS, no data, and it fails almost instantly when there is no route.

```dart
// no waiting at all (a very short Wi-Fi <-> mobile switch may flash the offline UI)
NetworkMonitor.configure(const NetworkMonitorOptions.instant());

// the cheapest: network interface only
NetworkMonitor.configure(const NetworkMonitorOptions.batterySaver());

// also catch a silently dead connection (router lost its uplink) every 15 s while the app is open
NetworkMonitor.configure(const NetworkMonitorOptions(heartbeat: Duration(seconds: 15)));
```

When no system event exists (the router silently loses its uplink), nothing can notice it instantly without checking regularly. Two ways: the `heartbeat` above, or call `NetworkMonitor.instance.reportFailure()` in your HTTP error handler (Dio interceptor, http catch) so a failed request triggers an immediate check. `StateView` already does this after an error.

**Preview your design without touching Wi-Fi:** `NetworkMonitor.instance.simulate(NetworkStatus.offline)` (and `NetworkStatus.online`). The Retry button then brings the real status back.

**Anywhere inside a screen:**

```dart
NetworkStatusBuilder(
  builder: (context, status) =>
      status == NetworkStatus.offline ? const MyOfflineStrip() : const SizedBox.shrink(),
)

NetworkMonitor.instance.isOffline;                 // read it
NetworkMonitor.instance.onStatusChange.listen(...); // or listen to changes
await NetworkMonitor.instance.recheck();            // check right now
```

**Why it is light on battery and memory**

- Online: no timers and no polling. It only reacts to system events.
- No network: it waits for the system event, no polling.
- "Wi-Fi without internet": a few foreground retries with growing delays (3 s, 6 s, 12 s, 30 s).
- App in the background: everything is paused; it checks right away when the app returns.
- Reference counted: it runs only while a `NetworkGuard`, `StateView` or `NetworkStatusBuilder` is using it, and everything is cancelled on dispose.
- A short drop (for example a Wi-Fi to mobile switch) does not flash the offline UI: "offline" is shown only after `interfaceLostDelay` (300 ms) / `confirmOfflineAfter` (1.2 s).

**Tune it once, before `runApp`:**

```dart
NetworkMonitor.configure(const NetworkMonitorOptions(
  confirmOfflineAfter: Duration(seconds: 3),
  verifyInternet: true,                         // false = network interface only (cheapest)
  // probe: NetworkProbes.http(),               // a real HTTP check instead of the default TCP check
  // probe: () async => myApiIsReachable(),     // or your own check
));
```

### Shimmer: your colors and your own design

**Colors, speed, direction:**

```dart
// for one screen
StateViewOptions(
  shimmerBaseColor: Colors.deepPurple.shade100,
  shimmerHighlightColor: Colors.deepPurple.shade50,
  shimmerPeriod: const Duration(milliseconds: 1000),
  shimmerDirection: ShimmerDirection.rtl,      // ltr, rtl, ttb, btt
)

// for the whole app (main)
StateViewConfig.configure(
  shimmerBaseColor: const Color(0xFFE0E0E0),
  shimmerHighlightColor: const Color(0xFFF8F8F8),
);

// or on the widget itself
Shimmer(baseColor: Colors.grey.shade300, highlightColor: Colors.white, child: ...)
```

**Any design you like becomes a shimmer loader.** The light sweeps over the shapes of whatever widget you give it (boxes, text, circles, cards, your real layout with dummy data):

```dart
// 1. as the loading skeleton of a StateView
StateViewOptions(
  skeletonBuilder: (context) => ListView(
    children: List.generate(6, (_) => const ListTile(
      leading: CircleAvatar(),
      title: Text('Product name here'),
      subtitle: Text('some details'),
    )),
  ),
)

// 2. anywhere in your app
MyCard(dummyData).withShimmer()
Shimmer(child: MyCard(dummyData))

// 3. your REAL screen becomes the skeleton while loading
Shimmer(enabled: isLoading, child: ProductPage(product ?? Product.dummy()))
```

Tip: only the shapes matter. Text becomes text-shaped bars, images become plain blocks. For free-form shapes use the building blocks: `ShimmerBox`, `ShimmerLine`, `ShimmerCircle`.
Ready-made skeletons: `ShimmerList`, `ShimmerGrid`, `ShimmerCardList`, `ShimmerProfile`, `ShimmerArticle`, `ShimmerChat`.

### Customize every state

Each state (loading, empty, error, offline, success) can have its own picture, loader, text and button. Every part is optional: show it, hide it, or restyle it.

```dart
final options = StateViewOptions(
  // LOADING: which loader, how big, and the text under it (null = no text)
  loadingStyle: LoadingStyle.loader,
  loader: LoaderSource.spinner(SpinnerType.ringComet, color: Colors.deepPurple),
  loaderSize: 90,
  loadingMessage: 'Loading products...',

  // EMPTY: icon + title + text
  empty: StateMessageConfig(
    visual: const StateVisual.icon(Icons.shopping_bag_outlined),
    title: 'No products yet',
    message: 'Try another search',
  ),

  // ERROR: a Lottie animation, a title, no small text, custom button label
  error: StateMessageConfig(
    visual: StateVisual.lottie(asset: 'assets/error.json', size: 140),
    title: 'Oops!',
    showMessage: false,
    actionLabel: 'Try again',
  ),

  // OFFLINE: only an icon, nothing else
  offline: StateMessageConfig.iconOnly(icon: Icons.cloud_off_rounded, color: Colors.orange),

  // SUCCESS: show only a message (no content), with icon + text
  success: const StateMessageConfig(title: 'Order placed', message: 'Thank you!'),
  successDisplay: SuccessDisplay.message,
);

StateView<Order>.future(future: repo.load, options: options, builder: (_, order) => OrderView(order));
```

**What you can set in `StateMessageConfig`:**

| Field | Meaning |
|---|---|
| `visual` | `StateVisual.icon(...)`, `.lottie(...)`, `.svg(...)`, `.image(...)`, `.loader(LoaderSource...)`, `.widget(...)` |
| `title`, `message` | texts |
| `actionLabel`, `actionIcon`, `onAction`, `action` | the button (or your own widget) |
| `showVisual`, `showTitle`, `showMessage`, `showAction` | turn a part on or off |
| `color`, `titleStyle`, `messageStyle`, `spacing`, `padding` | look |
| `compact` | `true` (default) = tight layout, `false` = roomy |
| `maxWidth`, `buttonStyle` | width of the block, style of the default button |

Shortcuts: `StateMessageConfig.iconOnly(icon: ...)` (picture only) and `StateMessageConfig.textOnly(title: ..., message: ...)` (text only).

**Success** (`successDisplay`):

- `SuccessDisplay.content` (default): your `builder` content.
- `SuccessDisplay.message`: only the success message, no content (good for "saved" / "order placed" screens).
- `SuccessDisplay.messageThenContent`: the message first, then your content after `successMessageDuration` (default 1.5 s).

**App-wide defaults** (so you do not repeat yourself on every screen):

```dart
StateViewConfig.configure(
  emptyStyle: StateMessageConfig(visual: StateVisual.lottie(asset: 'assets/empty.json')),
  errorStyle: const StateMessageConfig(title: 'Something broke'),
  successTitle: 'Done',
);
```

Priority: the screen's `StateViewOptions` wins, then `StateViewConfig` styles, then the built-in defaults.
To replace a whole state with your own widget use `emptyBuilder`, `errorBuilder`, `offlineBuilder` or `loadingBuilder`.

### Speed and options

Every loader lets you choose how fast it animates:

```dart
LoaderSource.spinner(SpinnerType.ringComet, speed: 2.0)                       // twice as fast
LoaderSource.spinner(SpinnerType.dotsOrbit, speed: 0.5)                       // half speed
LoaderSource.spinner(SpinnerType.ringArc, duration: Duration(milliseconds: 800)) // exact time of one loop
LoaderSource.liquid(letter: 'PB', speed: 1.5)                                 // faster waves
SpinnerLoader(type: SpinnerType.barsFade, speed: 1.5)
```

`speed` is a multiplier (1.0 = normal, range 0.1 to 10). `duration` is the exact time of one loop and overrides `speed`.
Set one default for the whole app:

```dart
StateViewConfig.configure(loaderSpeed: 1.5);
```

For the orbs, `speed` changes the waves/shimmer; the fill progress timing is not changed.

**Radar: choose how many dots are visible** (1 to 24, default 3):

```dart
LoaderSource.spinner(SpinnerType.radar, dotCount: 6)
SpinnerLoader(type: SpinnerType.radar, dotCount: 10, speed: 0.8)
```

### Make a preview GIF of all loaders

Great for your README or GitHub page. It renders the real widgets frame by frame, so the GIF always matches the code.

```bash
# Windows (PowerShell)
powershell -ExecutionPolicy Bypass -File tool/make_gif.ps1

# macOS / Linux
bash tool/make_gif.sh
```

Needs Flutter and [ffmpeg](https://ffmpeg.org). The result is `doc/loaders.gif`; then add `![loaders](doc/loaders.gif)` to your README.
Options: `-Fps`, `-Seconds`, `-Cols`, `-Tile`, `-Scale` (PowerShell) or `bash tool/make_gif.sh FPS SECONDS COLS`.

### Inline loader

```dart
AppLoader(
  source: LoaderSource.lottie(asset: 'assets/loading.json'),
  size: 90,
  message: 'Loading...',
)
```

### Full-screen overlay

Set the navigator key once (only needed when you call without a context):

```dart
final navigatorKey = GlobalKey<NavigatorState>();

MaterialApp(navigatorKey: navigatorKey, ...);
StateViewConfig.configure(navigatorKey: navigatorKey);
```

Then:

```dart
LoaderOverlay.set(true);                         // show
await api.submit();
LoaderOverlay.set(false);                        // hide

LoaderOverlay.show(
  message: 'Saving...',
  source: LoaderSource.svg(asset: 'assets/logo.svg', spin: true),
);
LoaderOverlay.hide();
```

### Wrap a page

```dart
LoaderScope(
  isLoading: vm.isSaving,
  message: 'Saving...',
  child: const CheckoutPage(),
)
```

---

## When to use what

| You have                          | Use                                |
|-----------------------------------|------------------------------------|
| A `Future` fetch                  | `StateView.future`                 |
| A `Stream`                        | `StateView.stream`                 |
| Provider / BLoC / Riverpod / GetX | `StateView.status`                 |
| Button/submit blocking the screen | `LoaderOverlay` or `LoaderScope`   |
| Only a placeholder skeleton       | `Shimmer`, `ShimmerList/Grid/Box`  |
| Only a custom spinner             | `AppLoader`                        |

## Notes

- Offline detection uses `connectivity_plus`. It tells you whether a network interface is available, not that the server is reachable.
- `StateView.stream` re-subscribes on retry, so use a broadcast stream (or a stream that can be listened to again).
- The shimmer skeleton must be made of opaque shapes (`ShimmerBox` does this).

## License

MIT
