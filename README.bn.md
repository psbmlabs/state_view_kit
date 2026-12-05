# state_view_kit (বাংলা গাইড)

**একটি widget দিয়ে পুরো screen-এর UI state manage করুন।**

`StateView` একটি data screen-এর সব state নিজেই handle করে:

- Loading skeleton (shimmer) অথবা custom loader
- Empty state
- Error state
- Offline state (নিজে থেকেই detect করে)
- Success state
- Retry button (internet ফিরলে auto-retry-ও হয়)
- সব state-এর মধ্যে animated transition

এটি **Future, Stream, Provider, BLoC, Riverpod** - সব architecture-এর সাথে কাজ করে। প্যাকেজে কোনো state-management dependency নেই।

সাথে আছে **custom loader**, যেটা liquid orb, **Lottie, SVG, image/GIF** অথবা যেকোনো widget হতে পারে, এবং full-screen overlay।

---

## ইনস্টল করার নিয়ম

`pubspec.yaml`-এ যোগ করুন:

```yaml
dependencies:
  state_view_kit: ^3.8.1
```

pub.dev-এ publish করার আগে GitHub থেকে:

```yaml
dependencies:
  state_view_kit:
    git:
      url: https://github.com/psbmlabs/state_view_kit.git
```

Local folder থেকে:

```yaml
dependencies:
  state_view_kit:
    path: ../state_view_kit
```

তারপর `flutter pub get` চালান এবং import করুন:

```dart
import 'package:state_view_kit/state_view_kit.dart';
```

Flutter >= 3.27 লাগবে (`Color.withValues` ব্যবহার করা হয়েছে)।

---

## দ্রুত শুরু

### ১. Future

```dart
StateView<List<Product>>.future(
  future: () => repo.fetchProducts(),          // retry করলে আবার call হবে
  builder: (context, products) => ProductList(products),
)
```

List/Map/String খালি হলে নিজে থেকেই **empty** state দেখাবে। Exception হলে **error** দেখাবে (internet না থাকলে **offline**)।

### ২. Stream

```dart
StateView<List<Message>>.stream(
  stream: chatStream,                           // stable রাখুন, build()-এর ভেতরে বানাবেন না
  builder: (context, messages) => ChatList(messages),
)
```

### ৩. Provider / BLoC / Riverpod (`.status`)

State আপনার নিজের কাছেই থাকে, শুধু বর্তমান অবস্থা জানিয়ে দিন:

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

## Customize করা (`StateViewOptions`)

একটা options object বানিয়ে অনেক screen-এ reuse করতে পারেন:

```dart
const options = StateViewOptions(
  loadingStyle: LoadingStyle.loader,            // অথবা LoadingStyle.shimmer (default)
  emptyTitle: 'কোনো পণ্য পাওয়া যায়নি',
  emptyIcon: Icons.shopping_bag_outlined,
  errorTitle: 'পণ্য লোড করা যায়নি',
  retryLabel: 'আবার চেষ্টা করুন',
);

StateView<List<Product>>.future(
  future: repo.fetchProducts,
  options: options,
  builder: (context, items) => ProductList(items),
);
```

প্রতিটি state পুরোপুরি বদলানো যায়: `loadingBuilder`, `emptyBuilder`, `errorBuilder`, `offlineBuilder`।

### Shimmer skeleton

```dart
StateViewOptions(skeleton: ShimmerGrid(crossAxisCount: 2))   // default হলো ShimmerList

// নিজের skeleton - শুধু ShimmerBox ব্যবহার করুন, shimmer effect StateView নিজেই দেবে
StateViewOptions(
  skeleton: Column(children: [
    ShimmerBox(width: double.infinity, height: 180, radius: 16),
    SizedBox(height: 12),
    ShimmerBox(width: 200),
  ]),
)
```

`Shimmer(child: ...)` আলাদাভাবে যেকোনো জায়গায়ও ব্যবহার করা যায়।

### Global default সেট করা

```dart
void main() {
  StateViewConfig.configure(
    navigatorKey: navigatorKey,                 // context ছাড়া LoaderOverlay চালাতে
    defaultLoadingStyle: LoadingStyle.shimmer,
    defaultLoader: LoaderSource.lottie(asset: 'assets/loading.json'),
    primaryColor: Colors.deepOrange,
    emptyTitle: 'এখানে কিছু নেই',
    retryLabel: 'আবার চেষ্টা করুন',
  );
  runApp(const MyApp());
}
```

---

## Custom loader (image / SVG / Lottie / liquid)

`LoaderSource` দিয়ে loader-এর ধরন ঠিক করা হয়। এটি সব জায়গায় কাজ করে (`StateViewOptions.loader`, `AppLoader`, `LoaderOverlay`, `LoaderScope`)।

```dart
LoaderSource.liquid(letter: 'PB', spinnerColor: Colors.orange)  // built-in liquid orb (letter সর্বোচ্চ ২ অক্ষর)
LoaderSource.lottie(asset: 'assets/loading.json')               // অথবা url: '...'
LoaderSource.svg(asset: 'assets/logo.svg', spin: true)          // অথবা url: '...', tint: Colors.red
LoaderSource.image(asset: 'assets/loading.gif')                 // png / jpg / gif / webp
LoaderSource.widget(const CircularProgressIndicator())          // যেকোনো widget
```

`pubspec.yaml`-এ asset declare করতে ভুলবেন না:

```yaml
flutter:
  assets:
    - assets/loading.json
    - assets/logo.svg
    - assets/loading.gif
```

### Orb: water ও watch

```dart
LoaderSource.liquid(letter: 'PB')   // glass orb-এর ভেতরে পানি ওঠা
LoaderSource.watch(letter: 'P')     // ঘড়ির কাঁটার দিকে fill
```

মাঝের `letter`-এ **যেকোনো লেখা দেওয়া যায়, সর্বোচ্চ ২ অক্ষর** (বেশি দিলে বাকিগুলো বাদ যায়)। রঙ দিতে পারবেন `spinnerColor`, `secondaryColor`, `letterColor`, `innerColor` দিয়ে, অথবা পুরো `OrbTheme` দিয়ে (`OrbTheme.neon()`, `.brand()`, `.ocean()`, `.emerald()`, `.sunset()`)। সব জায়গার default ঠিক করতে `OrbTheme.setActiveTheme(...)`।

### 109টি built-in spinner

```dart
LoaderSource.spinner(SpinnerType.ringComet, color: Colors.orange)
SpinnerLoader(type: SpinnerType.dotsOrbit, size: 64)
```

প্রতিটি spinner সরাসরি Flutter-এ আঁকা, তাই যেকোনো রঙ দেওয়া যায় এবং কোনো asset লাগে না।

**Dots (25)**: `dotsBounce`, `dotsWave`, `dotsOrbit`, `dotsRingPulse`, `dotsTriangle`, `dotsSwap`, `dotsGrid`, `dotsSpiral`, `dotsSizedRing`, `dotsFade`, `dotsScale`, `dotsDiagonal`, `dotsStretch`, `dotsSlide`, `dotsArc`, `dotsTail`, `dotsCluster`, `dotPulse`, `dotsBlink`, `dotsGridFade`, `dotsPendulum`, `circlesRingFade`, `circlesTriad`, `gooeyPair`, `gooeyOrbit`  
**Rings (25)**: `ringArc`, `ringDual`, `ringTriple`, `ringSweep`, `ringRipple`, `ringBreath`, `ringDash`, `ringComet`, `ringHalo`, `arcThin`, `arcThick`, `ringTrack`, `ringOpen`, `ringHalf`, `ringFade`, `ringDot`, `arcsTwin`, `spiralArcs`, `ringsConcentric`, `target`, `ringGlow`, `ringOutline`, `barcodeRing`, `ringDashArc`, `ringWobble`  
**Bars (15)**: `barsEqualizer`, `barsFade`, `barsWave`, `barsMiddle`, `barsProgress`, `barsStagger`, `barsGrow`, `barsThin`, `barsRects`, `barsAudio`, `barsJump`, `barsSlide`, `spokesThick`, `lineGrow`, `dashesBlink`  
**Shapes (18)**: `squareFlip`, `blocksShuffle`, `blocksWave`, `squareMorph`, `hexagonTrace`, `triangleTrace`, `infinityTrace`, `blocks2x2`, `blocksPair`, `blocksTriple`, `blocksStairs`, `blocksGridPulse`, `squareSpin`, `diamondSpin`, `pinwheel`, `squareTrace`, `squareBounce`, `plusSpin`  
**Gears (13)**: `gearDouble`, `gearFineRing`, `gearFineHub`, `gearFineSpokes`, `gearFineTarget`, `gearFineMesh`, `gearBoldHole`, `gearBoldDot`, `gearBoldRing`, `gearBoldSolid`, `gearStar`, `gearOutline`, `gearOutlineHub`  
**Special (10)**: `heartBeat`, `heartsRow`, `wifiFade`, `wifiSolid`, `ecgPulse`, `ecgSoft`, `clockTick`, `clockSimple`, `atomOrbit`, `radar`  
**Fun (3)**: `ballBounce`, `pacman`, `petals`  

সবগুলো একসাথে দেখতে (কোনো tile চাপলে তার code copy হবে):

```dart
Scaffold(body: SpinnerGallery(color: Colors.deepPurple))
```

### Pull to refresh (নিজের loader দিয়ে)

এই package-এর যেকোনো loader refresh indicator হিসেবে ব্যবহার করা যায়, বা নিজের widget design করা যায়। আসল refresh-এর কাজ তুমি নিজেই `onRefresh`-এ সামলাও (Provider, BLoC, Riverpod, যা খুশি)।

```dart
// ১. আলাদাভাবে: যেকোনো vertical scroll view-তে
PullToRefresh(
  onRefresh: () => productProvider.reload(),          // তুমি নিজে সামলাও
  loader: LoaderSource.spinner(SpinnerType.ringComet, color: Colors.orange),
  child: ListView.builder(...),
)

// টানার সময় orb-এ পানি ভরে
PullToRefresh(
  onRefresh: reload,
  loader: LoaderSource.liquid(letter: 'P'),           // বা watch, Lottie, SVG, image, যেকোনো widget
  child: ListView(...),
)

// ২. নিজের indicator widget
PullToRefresh(
  onRefresh: reload,
  pushContent: true,                                  // list-কে নিচে ঠেলে দেয় (header style)
  indicatorBuilder: (context, info) => MyIndicator(info),
  child: ListView(...),
)

// ৩. StateView-এর ভেতরে: এক লাইনে চালু
StateView<List<Product>>.future(
  future: repo.fetchProducts,
  options: StateViewOptions(
    pullToRefresh: PullRefreshConfig(loader: LoaderSource.liquid(letter: 'P')),
  ),
  builder: (context, items) => ListView(...),         // অবশ্যই scroll view হতে হবে
)
```

তোমার নিজের indicator যা পায় (`PullRefreshInfo`):

| Field | মানে |
|---|---|
| `phase` | `idle`, `pulling`, `armed` (এখন ছাড়লে refresh হবে), `refreshing`, `done` |
| `progress` | টানার সময় ০ থেকে ১ (১ = armed), refresh চলার সময় ১ থাকে |
| `shown`, `extent` | indicator-এর এখন কতটুকু দেখা যাচ্ছে / পুরো উচ্চতা |
| `isRefreshing`, `isArmed`, `isDone` | shortcut |

Option (`PullToRefresh` বা `PullRefreshConfig`): `triggerDistance` (default ৯০ px), `extent` (৬৪), `pushContent`, `haptics`, `indicatorBackground`, `completeDelay`, `onPhaseChanged`, `onError`, `enabled`।
নিজের code থেকে refresh শুরু করতে (বোতাম, push message):

```dart
final refresh = PullRefreshController();
PullToRefresh(controller: refresh, onRefresh: reload, child: ListView(...));
refresh.refresh();          // indicator দেখায় এবং onRefresh চালায়
```

**`StateView`-এ:**
- `.future` চুপচাপ reload করে: loading-এর সময় list দেখা যেতে থাকে। reload ব্যর্থ হলে পুরনো data থেকে যায় এবং `PullRefreshConfig(onError: ...)` ডাকে (সেখানে snackbar দেখাও)।
- `.stream` আবার শুনতে শুরু করে। `.status` (Provider, BLoC, Riverpod) হলে নিজের `onRefresh: () => ...` দিতে হয়।
- `onRefresh:` দিলে default আচরণের বদলে তোমারটা চলে।
- empty, error ও offline view-ও টেনে refresh করা যায়।

জেনে রাখো: scroll view-টা সরাসরি child হতে হবে (`ListView`, `GridView`, `CustomScrollView` ...)। ছোট list-ও টানা যায়। Default-এ নিচের scroll view-গুলো Android ও iOS-এ একই clamping physics পায়, যাতে অনুভূতি এক থাকে। iOS-এর bounce রাখতে `keepPlatformPhysics: true` দাও।

### ইন্টারনেট না থাকলে: `NetworkGuard`

ইন্টারনেট চলে গেলে যা খুশি দেখাও। `MaterialApp.builder`-এ একবার বসাও:

```dart
MaterialApp(
  builder: (context, child) => NetworkGuard(child: child!),
)
```

**সবচেয়ে সহজ উপায়: শুধু একটা widget design করো, package-এর হাতে দিয়ে দাও।**

```dart
MaterialApp(
  builder: (context, child) => NetworkGuard.toast(   // popup, fullScreen, banner, toast, bottomSheet
    offline: const MyNoInternetWidget(),             // তোমার নিজের widget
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
        title: const Text('ইন্টারনেট নেই'),
        trailing: TextButton(
          onPressed: info.isRetrying ? null : info.retry,
          child: Text(info.isRetrying ? '...' : 'আবার চেষ্টা'),
        ),
      ),
    );
  }
}
```

তুমি যা design করবে, ইন্টারনেট না থাকা পর্যন্ত সেটাই দেখাবে, ফিরে এলে সরে যাবে। কোথায় দেখাবে: `NetworkGuard.popup` (মাঝখানে, app আটকে দেয়), `.fullScreen` (পুরো page), `.banner` (উপরে), `.toast` (নিচে), `.bottomSheet`।
ঐচ্ছিক `backOnline: MyBackOnlineWidget()` দিলে সংযোগ ফিরলে একটু সময়ের জন্য সেটা দেখায়।

**তৈরি চেহারা বেছে নাও** এবং তার লেখা / icon বদলাও:

```dart
NetworkGuard(
  style: NetworkGuardStyle.toast,        // card, glass, fullPage, banner, pill, toast, snackbar, bottomSheet
  showBackOnline: true,                  // সংযোগ ফিরলে ছোট "Back online" বার্তা
  config: const StateMessageConfig(
    title: 'সংযোগ নেই',
    showMessage: false,
    actionLabel: 'আবার চেষ্টা',
  ),
  child: child!,
)
```

**অথবা সবকিছু নিজে design করো** (overlay, popup, bottom sheet, toast, পুরো page ... যেকোনো widget):

```dart
NetworkGuard(
  placement: NetworkGuardPlacement.bottom,   // fullScreen, center, top, bottom
  blocking: false,                           // true হলে app-এর উপর পর্দা পড়ে
  offlineBuilder: (context, info) => MyOfflineSheet(
    isRetrying: info.isRetrying,
    onRetry: info.retry,                     // এখনই সংযোগ যাচাই করে
    onClose: info.dismiss,                   // সংযোগ বদলানো পর্যন্ত লুকাও
  ),
  child: child!,
)
```

আরও option: `barrierColor`, `barrierBlur`, `dismissible`, `safeArea`, `transitionDuration`, `backOnlineBuilder`, `onStatusChanged`।

**৮টা premium তৈরি style** (`style:`):

| Style | চেহারা | পেছনের app |
|---|---|---|
| `card` (default) | মাঝখানে card, স্পন্দিত icon | আটকে যায় |
| `glass` | ঝাপসা পর্দার উপর কাচের মতো card | আটকে যায় |
| `fullPage` | পুরো page, বড় স্পন্দিত icon | আটকে যায় |
| `banner` | উপরে রঙিন বার | চালু থাকে |
| `pill` | উপরে ছোট "Offline" pill, স্পন্দিত বিন্দু | চালু থাকে |
| `toast` | নিচে ভাসমান card | চালু থাকে |
| `snackbar` | নিচের কিনারায় বার, retry-র সময় progress রেখা | চালু থাকে |
| `bottomSheet` | নিচ থেকে sheet | আটকে যায় |

**"Back online": কিছুই না, একটা বার্তা, বা আলাদা design।**

```dart
// ১. কিছুই দেখাবে না (default)
NetworkGuard(child: child!)

// ২. built-in "Back online" বার্তা
NetworkGuard(showBackOnline: true, child: child!)

// ৩. আলাদা design: offline-এ পর্দা ঢাকা card, ফিরে এলে ছোট pill
NetworkGuard(
  style: NetworkGuardStyle.glass,
  backOnlineStyle: NetworkGuardStyle.pill,
  backOnlineConfig: const StateMessageConfig(title: 'আবার সংযুক্ত'),
  backOnlineDuration: const Duration(seconds: 3),
  child: child!,
)

// ৪. দুটোই নিজের widget
NetworkGuard.popup(
  offline: const MyNoInternetCard(),
  backOnline: const MyWelcomeBackToast(),      // ঐচ্ছিক
  child: child!,
)

// widget দিলেও কিছু দেখাতে না চাইলে
NetworkGuard(backOnline: const MyToast(), showBackOnline: false, child: child!)
```

আরও আছে `backOnlinePlacement`, `backOnlineBlocking`।

**কত দ্রুত ধরে? (আর আরও দ্রুত করার উপায়)**

- Wi-Fi / mobile data বন্ধ বা airplane mode: Android / iOS জানানোর প্রায় **৩০০ মিলিসেকেন্ড** পরে।
- Wi-Fi আছে কিন্তু ইন্টারনেট নেই: প্রায় **১.২ সেকেন্ড** (একবার ব্যর্থ, তারপর আরেকবার দেখে)।
- যাচাই হলো public IP-তে ছোট একটা TCP সংযোগ। DNS বা data খরচ নেই, আর route না থাকলে প্রায় সঙ্গে সঙ্গে ব্যর্থ হয়।

```dart
// একদম অপেক্ষা ছাড়া (Wi-Fi <-> mobile বদলের খুব ছোট মুহূর্তে offline UI ঝলকাতে পারে)
NetworkMonitor.configure(const NetworkMonitorOptions.instant());

// সবচেয়ে সস্তা: শুধু network interface দেখে
NetworkMonitor.configure(const NetworkMonitorOptions.batterySaver());

// app খোলা থাকলে প্রতি ১৫ সেকেন্ডে যাচাই, যাতে নীরবে মরা সংযোগও ধরা পড়ে
NetworkMonitor.configure(const NetworkMonitorOptions(heartbeat: Duration(seconds: 15)));
```

যখন কোনো system event আসে না (router-এর upstream নীরবে চলে গেলে), নিয়মিত যাচাই ছাড়া সেটা সঙ্গে সঙ্গে ধরা অসম্ভব। দুটো উপায়: উপরের `heartbeat`, অথবা তোমার HTTP error handler-এ (Dio interceptor, http catch) `NetworkMonitor.instance.reportFailure()` ডাকো, তাহলে একটা request ব্যর্থ হলেই সঙ্গে সঙ্গে যাচাই হবে। `StateView` error-এর পরে এটা নিজেই করে।

**Wi-Fi না ছুঁয়ে নিজের design দেখতে:** `NetworkMonitor.instance.simulate(NetworkStatus.offline)` (আর `NetworkStatus.online`)। এরপর Retry চাপলে আসল অবস্থা ফিরে আসে।

**screen-এর ভেতরে যেকোনো জায়গায়:**

```dart
NetworkStatusBuilder(
  builder: (context, status) =>
      status == NetworkStatus.offline ? const MyOfflineStrip() : const SizedBox.shrink(),
)

NetworkMonitor.instance.isOffline;                 // এখনকার অবস্থা
NetworkMonitor.instance.onStatusChange.listen(...); // বদল শোনা
await NetworkMonitor.instance.recheck();            // এখনই যাচাই
```

**কেন battery ও memory-তে হালকা**

- Online থাকলে কোনো timer বা polling নেই, শুধু system event-এর জন্য অপেক্ষা।
- Network একদম না থাকলে system event-এর অপেক্ষা, polling নেই।
- "Wi-Fi আছে কিন্তু ইন্টারনেট নেই": foreground-এ কয়েকবার বাড়তে থাকা ফাঁকে চেষ্টা (৩, ৬, ১২, ৩০ সেকেন্ড)।
- App background-এ গেলে সবকিছু থেমে যায়, ফিরে এলেই সঙ্গে সঙ্গে যাচাই করে।
- Reference count করা: `NetworkGuard`, `StateView` বা `NetworkStatusBuilder` ব্যবহার করলেই চলে, dispose হলে সব বন্ধ।
- ছোট সময়ের সংযোগ কাটায় (যেমন Wi-Fi থেকে mobile-এ যাওয়ার সময়) offline UI ঝলকায় না: `interfaceLostDelay` (৩০০ ms) / `confirmOfflineAfter` (১.২ সেকেন্ড) পরেও খারাপ থাকলেই "offline" দেখায়।

**`runApp`-এর আগে একবার ঠিক করো:**

```dart
NetworkMonitor.configure(const NetworkMonitorOptions(
  confirmOfflineAfter: Duration(seconds: 3),
  verifyInternet: true,                         // false হলে শুধু network interface দেখে (সবচেয়ে সস্তা)
  // probe: NetworkProbes.http(),               // default TCP যাচাইয়ের বদলে আসল HTTP যাচাই
  // probe: () async => myApiIsReachable(),     // বা তোমার নিজের যাচাই
));
```

### Shimmer: নিজের রঙ ও নিজের design

**রঙ, গতি, দিক:**

```dart
// একটা screen-এর জন্য
StateViewOptions(
  shimmerBaseColor: Colors.deepPurple.shade100,
  shimmerHighlightColor: Colors.deepPurple.shade50,
  shimmerPeriod: const Duration(milliseconds: 1000),
  shimmerDirection: ShimmerDirection.rtl,      // ltr, rtl, ttb, btt
)

// পুরো app-এর জন্য (main-এ)
StateViewConfig.configure(
  shimmerBaseColor: const Color(0xFFE0E0E0),
  shimmerHighlightColor: const Color(0xFFF8F8F8),
);

// অথবা সরাসরি widget-এ
Shimmer(baseColor: Colors.grey.shade300, highlightColor: Colors.white, child: ...)
```

**তোমার যেকোনো design shimmer loader হয়ে যায়।** তুমি যে widget দাও, তার আকারের উপর দিয়ে আলো ঘোরে (box, লেখা, বৃত্ত, card, বা dummy data সহ তোমার আসল layout):

```dart
// ১. StateView-এর loading skeleton হিসেবে
StateViewOptions(
  skeletonBuilder: (context) => ListView(
    children: List.generate(6, (_) => const ListTile(
      leading: CircleAvatar(),
      title: Text('পণ্যের নাম'),
      subtitle: Text('কিছু বিবরণ'),
    )),
  ),
)

// ২. app-এর যেকোনো জায়গায়
MyCard(dummyData).withShimmer()
Shimmer(child: MyCard(dummyData))

// ৩. loading-এর সময় তোমার আসল screen-ই skeleton হয়ে যাবে
Shimmer(enabled: isLoading, child: ProductPage(product ?? Product.dummy()))
```

টিপ: শুধু আকারটাই গুরুত্বপূর্ণ। লেখা হয়ে যায় লেখার আকারের দাগ, ছবি হয়ে যায় সাধারণ ব্লক। নিজের মতো আকার বানাতে `ShimmerBox`, `ShimmerLine`, `ShimmerCircle` ব্যবহার করো।
তৈরি skeleton: `ShimmerList`, `ShimmerGrid`, `ShimmerCardList`, `ShimmerProfile`, `ShimmerArticle`, `ShimmerChat`।

### প্রতিটি state নিজের মতো করে সাজানো

প্রতিটি state-এর (loading, empty, error, offline, success) নিজস্ব ছবি, loader, লেখা ও বোতাম ঠিক করা যায়। প্রতিটি অংশ ঐচ্ছিক: দেখাও, লুকাও, বা নিজের মতো সাজাও।

```dart
final options = StateViewOptions(
  // LOADING: কোন loader, কত বড়, আর তার নিচের লেখা (null হলে লেখা থাকবে না)
  loadingStyle: LoadingStyle.loader,
  loader: LoaderSource.spinner(SpinnerType.ringComet, color: Colors.deepPurple),
  loaderSize: 90,
  loadingMessage: 'লোড হচ্ছে...',

  // EMPTY: icon + title + লেখা
  empty: StateMessageConfig(
    visual: const StateVisual.icon(Icons.shopping_bag_outlined),
    title: 'এখনো কোনো পণ্য নেই',
    message: 'অন্যভাবে খুঁজে দেখুন',
  ),

  // ERROR: Lottie animation, title, ছোট লেখা নেই, বোতামের নিজস্ব নাম
  error: StateMessageConfig(
    visual: StateVisual.lottie(asset: 'assets/error.json', size: 140),
    title: 'ইস!',
    showMessage: false,
    actionLabel: 'আবার চেষ্টা করুন',
  ),

  // OFFLINE: শুধু icon, আর কিছু না
  offline: StateMessageConfig.iconOnly(icon: Icons.cloud_off_rounded, color: Colors.orange),

  // SUCCESS: শুধু message দেখাও (content না), icon + লেখা সহ
  success: const StateMessageConfig(title: 'অর্ডার সম্পন্ন', message: 'ধন্যবাদ!'),
  successDisplay: SuccessDisplay.message,
);

StateView<Order>.future(future: repo.load, options: options, builder: (_, order) => OrderView(order));
```

**`StateMessageConfig`-এ যা যা ঠিক করা যায়:**

| Field | মানে |
|---|---|
| `visual` | `StateVisual.icon(...)`, `.lottie(...)`, `.svg(...)`, `.image(...)`, `.loader(LoaderSource...)`, `.widget(...)` |
| `title`, `message` | লেখা |
| `actionLabel`, `actionIcon`, `onAction`, `action` | বোতাম (বা তোমার নিজের widget) |
| `showVisual`, `showTitle`, `showMessage`, `showAction` | কোনো অংশ চালু বা বন্ধ |
| `color`, `titleStyle`, `messageStyle`, `spacing`, `padding` | চেহারা |
| `compact` | `true` (default) = ঘন layout, `false` = ফাঁকা layout |
| `maxWidth`, `buttonStyle` | block-এর প্রস্থ, default বোতামের style |

Shortcut: `StateMessageConfig.iconOnly(icon: ...)` (শুধু ছবি) এবং `StateMessageConfig.textOnly(title: ..., message: ...)` (শুধু লেখা)।

**Success** (`successDisplay`):

- `SuccessDisplay.content` (default): তোমার `builder`-এর content।
- `SuccessDisplay.message`: শুধু success message, content না ("সেভ হয়েছে" / "অর্ডার হয়েছে" ধরনের screen-এর জন্য)।
- `SuccessDisplay.messageThenContent`: আগে message, তারপর `successMessageDuration` (default ১.৫ সেকেন্ড) পরে তোমার content।

**পুরো app-এর default** (প্রতি screen-এ বারবার না লিখতে):

```dart
StateViewConfig.configure(
  emptyStyle: StateMessageConfig(visual: StateVisual.lottie(asset: 'assets/empty.json')),
  errorStyle: const StateMessageConfig(title: 'কিছু একটা ভুল হয়েছে'),
  successTitle: 'সম্পন্ন',
);
```

অগ্রাধিকার: screen-এর `StateViewOptions` সবার আগে, তারপর `StateViewConfig`-এর style, তারপর built-in default।
কোনো state পুরোপুরি নিজের widget দিয়ে বদলাতে `emptyBuilder`, `errorBuilder`, `offlineBuilder` বা `loadingBuilder` ব্যবহার করো।

### Speed ও অন্যান্য option

প্রতিটি loader কত দ্রুত চলবে তা নিজে ঠিক করা যায়:

```dart
LoaderSource.spinner(SpinnerType.ringComet, speed: 2.0)                       // দ্বিগুণ দ্রুত
LoaderSource.spinner(SpinnerType.dotsOrbit, speed: 0.5)                       // অর্ধেক গতি
LoaderSource.spinner(SpinnerType.ringArc, duration: Duration(milliseconds: 800)) // এক চক্র ঠিক এত সময়ে
LoaderSource.liquid(letter: 'PB', speed: 1.5)                                 // wave দ্রুত
SpinnerLoader(type: SpinnerType.barsFade, speed: 1.5)
```

`speed` হলো গুণক (1.0 = স্বাভাবিক, সীমা 0.1 থেকে 10)। `duration` হলো এক চক্রের ঠিক সময়, এটি দিলে `speed` কাজ করে না।
পুরো app-এর জন্য একটা default ঠিক করতে:

```dart
StateViewConfig.configure(loaderSpeed: 1.5);
```

Orb-এর ক্ষেত্রে `speed` শুধু wave/shimmer-এর গতি বদলায়, fill progress-এর সময় বদলায় না।

**Radar: কয়টা dot দেখা যাবে তা ঠিক করা** (১ থেকে ২৪, default ৩):

```dart
LoaderSource.spinner(SpinnerType.radar, dotCount: 6)
SpinnerLoader(type: SpinnerType.radar, dotCount: 10, speed: 0.8)
```

### সব loader-এর preview GIF বানানো

README বা GitHub পেজের জন্য দারুণ। এটা আসল widget-গুলোই frame by frame render করে, তাই GIF সবসময় code-এর সাথে মিলে যায়।

```bash
# Windows (PowerShell)
powershell -ExecutionPolicy Bypass -File tool/make_gif.ps1

# macOS / Linux
bash tool/make_gif.sh
```

Flutter আর [ffmpeg](https://ffmpeg.org) লাগবে। ফলাফল `doc/loaders.gif`; এরপর README-তে `![loaders](doc/loaders.gif)` যোগ করো।
Option: `-Fps`, `-Seconds`, `-Cols`, `-Tile`, `-Scale` (PowerShell) অথবা `bash tool/make_gif.sh FPS SECONDS COLS`।

### Inline loader

```dart
AppLoader(
  source: LoaderSource.lottie(asset: 'assets/loading.json'),
  size: 90,
  message: 'লোড হচ্ছে...',
)
```

### Full-screen overlay

একবার navigator key সেট করুন (context ছাড়া call করলে দরকার):

```dart
final navigatorKey = GlobalKey<NavigatorState>();

MaterialApp(navigatorKey: navigatorKey, ...);
StateViewConfig.configure(navigatorKey: navigatorKey);
```

তারপর:

```dart
LoaderOverlay.set(true);                         // দেখান
await api.submit();
LoaderOverlay.set(false);                        // লুকান

LoaderOverlay.show(
  message: 'সেভ হচ্ছে...',
  source: LoaderSource.svg(asset: 'assets/logo.svg', spin: true),
);
LoaderOverlay.hide();
```

### পুরো page wrap করা

```dart
LoaderScope(
  isLoading: vm.isSaving,
  message: 'সেভ হচ্ছে...',
  child: const CheckoutPage(),
)
```

---

## কোনটা কখন ব্যবহার করবেন

| আপনার যা আছে                        | যা ব্যবহার করবেন                    |
|-------------------------------------|-------------------------------------|
| `Future` fetch                      | `StateView.future`                  |
| `Stream`                            | `StateView.stream`                  |
| Provider / BLoC / Riverpod / GetX   | `StateView.status`                  |
| Submit করার সময় screen block করা   | `LoaderOverlay` বা `LoaderScope`    |
| শুধু placeholder skeleton           | `Shimmer`, `ShimmerList/Grid/Box`   |
| শুধু custom spinner                 | `AppLoader`                         |

## জেনে রাখুন

- Offline detection-এ `connectivity_plus` ব্যবহার হয়েছে। এটি শুধু বলে network interface আছে কি না, server যে reachable তা নয়।
- `StateView.stream` retry করলে আবার subscribe করে, তাই broadcast stream (বা যে stream আবার listen করা যায়) ব্যবহার করুন।
- Shimmer skeleton অবশ্যই opaque shape দিয়ে বানাতে হবে (`ShimmerBox` তা-ই করে)।

## License

MIT
