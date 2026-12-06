// ═══════════════════════════════════════════════════════════════════════════
//  state_view_kit  -  DEMO APP
//
//  HOW TO READ THIS FILE
//    "<== PACKAGE"   a line that uses state_view_kit. This is what you copy.
//    everything else is plain Flutter, only there to make the demo run.
//
//  SECTIONS  (search for ">>>" to jump between them)
//    1. App setup + NetworkGuard   - what to show when the internet is gone
//    2. Home (tabs)                - demo only
//    3. Tab "Future"               - StateView.future + shimmer + pull to refresh
//    4. Tab "Stream"               - StateView.stream
//    5. Tab "Status"               - StateView.status + custom look of every state
//    6. Tab "Loader"               - LoaderOverlay and AppLoader
//    7. Tab "Gallery"              - all 109 spinners
//    8. Tab "Network"              - try every NetworkGuard design
//    9. Tab "Refresh"              - PullToRefresh with your own loader
// ═══════════════════════════════════════════════════════════════════════════

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:state_view_kit/state_view_kit.dart'; // <== PACKAGE

final navigatorKey = GlobalKey<NavigatorState>();

// >>> 1. APP SETUP + NETWORK GUARD ============================================

void main() {
  // Needed only if you call LoaderOverlay.show() without a BuildContext.
  StateViewConfig.configure(navigatorKey: navigatorKey); // <== PACKAGE
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.deepPurple),

      // NetworkGuard goes here, ONCE. It shows your widget when the internet
      // is gone and removes it when the internet is back.
      //
      // In a real app this is all you need:
      //
      //   builder: (context, child) => NetworkGuard.toast(   // <== PACKAGE
      //     offline: const MyNoInternetToast(),              // your widget
      //     child: child!,
      //   ),
      //
      // This demo lets you change the design from the "Network" tab, so the
      // guard is rebuilt whenever a choice changes.
      builder: (context, child) => ListenableBuilder(
        listenable: Listenable.merge([designNotifier, backNotifier]),
        builder: (context, _) {
          return buildGuard(child!, designNotifier.value, backNotifier.value);
        },
      ),
      home: const Home(),
    );
  }
}

// <<< 1. APP SETUP + NETWORK GUARD ============================================

// >>> 2. HOME (TABS) - DEMO ONLY ==============================================

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 7,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('state_view_kit'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Future'),
              Tab(text: 'Stream'),
              Tab(text: 'Status'),
              Tab(text: 'Loader'),
              Tab(text: 'Gallery'),
              Tab(text: 'Network'),
              Tab(text: 'Refresh'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            FutureDemo(),
            StreamDemo(),
            StatusDemo(),
            LoaderDemo(),
            SpinnerGallery(color: Colors.deepPurple), // <== PACKAGE (tab 7)
            NetworkDemo(),
            RefreshDemo(),
          ],
        ),
      ),
    );
  }
}

// <<< 2. HOME (TABS) - DEMO ONLY ==============================================

// >>> 3. TAB "FUTURE": StateView.future =======================================
//
// One widget handles loading, empty, error, offline and success for a Future.

class FutureDemo extends StatefulWidget {
  const FutureDemo({super.key});

  @override
  State<FutureDemo> createState() => _FutureDemoState();
}

class _FutureDemoState extends State<FutureDemo> {
  String mode = 'ok'; // demo only: pick what the fake server answers

  // Your data call. Here it is a fake one that waits 2 seconds.
  Future<List<String>> _fetch() async {
    await Future.delayed(const Duration(seconds: 2));
    if (mode == 'error') throw Exception('Server error');
    if (mode == 'empty') return [];
    return List.generate(10, (i) => 'Product ${i + 1}');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Demo only: switch between success / empty / error.
        Padding(
          padding: const EdgeInsets.all(12),
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'ok', label: Text('Success')),
              ButtonSegment(value: 'empty', label: Text('Empty')),
              ButtonSegment(value: 'error', label: Text('Error')),
            ],
            selected: {mode},
            onSelectionChanged: (s) => setState(() => mode = s.first),
          ),
        ),

        Expanded(
          child: StateView<List<String>>.future( // <== PACKAGE
            future: _fetch, // called again on retry and on pull to refresh
            reloadKey: mode, // change this value to reload by itself

            options: StateViewOptions(
              // Pull the list down: it reloads silently with this loader.
              pullToRefresh: PullRefreshConfig(loader: LoaderSource.liquid(letter: 'P', spinnerColor: Colors.deepPurple,),),

              // Colors of the shimmer while loading.
              shimmerBaseColor: Colors.deepPurple.shade100,
              shimmerHighlightColor: Colors.deepPurple.shade50,

              // ANY widget you design becomes the shimmer skeleton.
              skeletonBuilder: (context) => ListView(
                physics: const NeverScrollableScrollPhysics(),
                children: List.generate(8, (_) => const ListTile(
                    leading: CircleAvatar(),
                    title: Text('Product name here'),
                    subtitle: Text('some details'),
                  ),
                ),
              ),
            ),

            // What to show when there is data. Must be a scroll view
            // (ListView, GridView ...) so pull to refresh can work.
            builder: (context, items) {
              return ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, i) => ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.shopping_bag)),
                  title: Text(items[i]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// <<< 3. TAB "FUTURE": StateView.future =======================================

// >>> 4. TAB "STREAM": StateView.stream =======================================
//
// Same widget for a Stream. Every new value rebuilds the content.

class StreamDemo extends StatefulWidget {
  const StreamDemo({super.key});

  @override
  State<StreamDemo> createState() => _StreamDemoState();
}

class _StreamDemoState extends State<StreamDemo> {
  // Your stream. Keep it stable (do not create it inside build()).
  late final Stream<List<int>> _stream = Stream.periodic(
    const Duration(seconds: 2),
    (i) => List.generate(i + 1, (n) => n),
  ).asBroadcastStream();

  @override
  Widget build(BuildContext context) {
    return StateView<List<int>>.stream( // <== PACKAGE
      stream: _stream,
      options: const StateViewOptions(skeleton: ShimmerGrid()), // <== PACKAGE
      builder: (context, items) {
        return ListView(
          children: [
            for (final n in items) ListTile(title: Text('Message $n')),
          ],
        );
      },
    );
  }
}

// <<< 4. TAB "STREAM": StateView.stream =======================================

// >>> 5. TAB "STATUS": StateView.status =======================================
//
// You keep your own state (Provider, BLoC, Riverpod ...) and just tell the
// package which state it is in. Here every state has its own custom look.

class StatusDemo extends StatefulWidget {
  const StatusDemo({super.key});

  @override
  State<StatusDemo> createState() => _StatusDemoState();
}

class _StatusDemoState extends State<StatusDemo> {
  ViewStatus status = ViewStatus.loading; // <== PACKAGE (your own state)

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Demo only: pick a state by hand.
        Wrap(
          spacing: 8,
          children: [
            for (final s in ViewStatus.values)
              ChoiceChip(
                label: Text(s.name),
                selected: status == s,
                onSelected: (_) => setState(() => status = s),
              ),
          ],
        ),

        Expanded(
          child: StateView<String>.status( // <== PACKAGE
            status: status,
            data: 'Hello, success!',
            error: 'demo error',
            onRetry: () => setState(() => status = ViewStatus.success),

            options: StateViewOptions(
              // LOADING: which loader and the text under it.
              loadingStyle: LoadingStyle.loader,
              loader: LoaderSource.spinner(SpinnerType.ringComet, color: Colors.deepPurple,),
              loadingMessage: 'Loading...',

              // EMPTY: icon + title + text.
              empty: const StateMessageConfig(
                visual: StateVisual.icon(Icons.shopping_bag_outlined),
                title: 'No items yet',
                message: 'Add something to see it here',
              ),

              // ERROR: hide the small text, own button label.
              error: const StateMessageConfig(
                visual: StateVisual.icon(Icons.cloud_off_rounded),
                title: 'Oops!',
                showMessage: false,
                actionLabel: 'Try again',
              ),

              // OFFLINE: only an icon, nothing else.
              offline: StateMessageConfig.iconOnly(icon: Icons.wifi_off_rounded, color: Colors.orange,),

              // SUCCESS: show a message first, then your content.
              success: const StateMessageConfig(title: 'All done', message: 'Saved successfully',),
              successDisplay: SuccessDisplay.messageThenContent,
            ),

            builder: (context, text) {
              return Center(
                child: Text(text, style: const TextStyle(fontSize: 22)),
              );
            },
          ),
        ),
      ],
    );
  }
}

// <<< 5. TAB "STATUS": StateView.status =======================================

// >>> 6. TAB "LOADER": LoaderOverlay + AppLoader ==============================
//
// LoaderSource describes WHAT the loader looks like. The same LoaderSource
// works everywhere: LoaderOverlay, AppLoader, StateView, PullToRefresh.

class LoaderDemo extends StatelessWidget {
  const LoaderDemo({super.key});

  // Shows a full-screen loader for 3 seconds, then hides it.
  Future<void> _run(LoaderSource source) async {
    LoaderOverlay.show(source: source, message: 'Please wait...'); // <== PACKAGE
    await Future.delayed(const Duration(seconds: 3));
    LoaderOverlay.hide(); // <== PACKAGE
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FilledButton(
          onPressed: () => _run(LoaderSource.liquid(letter: 'PB')),
          child: const Text('Water orb (2 letters)'),
        ),
        FilledButton(
          onPressed: () => _run(LoaderSource.liquid(letter: 'P', spinnerColor: Colors.orange),),
          child: const Text('Water orb (orange)'),
        ),
        FilledButton(
          onPressed: () => _run(LoaderSource.watch(letter: 'P')),
          child: const Text('Watch fill orb'),
        ),
        FilledButton(
          onPressed: () => _run(LoaderSource.spinner(SpinnerType.ringComet, color: Colors.teal),),
          child: const Text('Spinner: ringComet'),
        ),
        FilledButton(
          onPressed: () => _run(LoaderSource.spinner(SpinnerType.atomOrbit, color: Colors.pink),),
          child: const Text('Spinner: atomOrbit'),
        ),
        FilledButton(
          onPressed: () => _run(
            // dotCount = how many dots the radar shows
            LoaderSource.spinner(SpinnerType.radar, color: Colors.green, dotCount: 8,),
          ),
          child: const Text('Radar (8 dots)'),
        ),
        FilledButton(
          onPressed: () => _run(
            // speed: 1 = normal, 2 = twice as fast
            LoaderSource.spinner(SpinnerType.ringComet, color: Colors.indigo, speed: 2.0,),
          ),
          child: const Text('ringComet (2x speed)'),
        ),
        FilledButton(
          onPressed: () => _run(LoaderSource.svg(url: 'https://upload.wikimedia.org/wikipedia/commons/1/17/Google-flutter-logo.svg', spin: true,),),
          child: const Text('SVG (from the internet, spinning)'),
        ),
        FilledButton(
          onPressed: () => _run(LoaderSource.widget(const CircularProgressIndicator()),),
          child: const Text('Any widget'),
        ),

        const SizedBox(height: 24),
        const Text('The same loader placed inside a screen:'),
        SizedBox(
          height: 120,
          child: AppLoader( // <== PACKAGE
            source: LoaderSource.spinner(SpinnerType.dotsOrbit),
            message: 'Inline loading...',
          ),
        ),
      ],
    );
  }
}

// <<< 6. TAB "LOADER": LoaderOverlay + AppLoader ==============================

// >>> 7. TAB "GALLERY" ========================================================
//
// Tab 7 is simply:   SpinnerGallery(color: Colors.deepPurple)
// (see the TabBarView in section 2). Tap a tile to copy its code.

// <<< 7. TAB "GALLERY" ========================================================

// >>> 8. TAB "NETWORK": NetworkGuard ==========================================
//
// IDEA: you design ONE widget and hand it to NetworkGuard. The package shows
// it whenever the internet is gone. Inside your widget,
// NetworkGuardInfo.of(context) gives you retry / isRetrying / dismiss.

// ---- 8a. Choices for the demo (demo only) ----------------------------------

enum DemoDesign {
  // built-in looks of the package
  card('card'),
  glass('glass'),
  fullPage('fullPage'),
  banner('banner'),
  pill('pill'),
  toast('toast'),
  snackbar('snackbar'),
  bottomSheet('bottomSheet'),
  // widgets designed in THIS file
  customPopup('MY popup'),
  customToast('MY toast'),
  customBanner('MY banner'),
  customFullScreen('MY full page');

  const DemoDesign(this.label);
  final String label;
}

enum DemoBack {
  nothing('show nothing'),
  builtIn('built-in message'),
  custom('MY widget');

  const DemoBack(this.label);
  final String label;
}

final designNotifier = ValueNotifier<DemoDesign>(DemoDesign.customPopup);
final backNotifier = ValueNotifier<DemoBack>(DemoBack.custom);

// ---- 8b. Building the guard (the part that uses the package) ---------------

Widget buildGuard(Widget child, DemoDesign design, DemoBack back) {
  // What to do when the internet comes back:
  //   showBackOnline: false  -> show nothing
  //   showBackOnline: true   -> built-in "Back online" message
  //   backOnline: MyWidget() -> your own widget (shown by itself)
  final bool? showBack = switch (back) {
    DemoBack.nothing => false,
    DemoBack.builtIn => true,
    DemoBack.custom => null,
  };
  final Widget? backWidget = back == DemoBack.custom ? const MyBackOnlineToast() : null;

  switch (design) {
    // --- YOUR OWN WIDGETS: one line each ------------------------------------
    case DemoDesign.customPopup:
      return NetworkGuard.popup( // <== PACKAGE
        offline: const MyNoInternetPopup(),
        backOnline: backWidget,
        showBackOnline: showBack,
        dismissible: true, // tap outside to hide (demo convenience)
        child: child,
      );

    case DemoDesign.customToast:
      return NetworkGuard.toast( // <== PACKAGE
        offline: const MyNoInternetToast(),
        backOnline: backWidget,
        showBackOnline: showBack,
        child: child,
      );

    case DemoDesign.customBanner:
      return NetworkGuard.banner( // <== PACKAGE
        offline: const MyNoInternetBanner(),
        backOnline: backWidget,
        showBackOnline: showBack,
        child: child,
      );

    case DemoDesign.customFullScreen:
      return NetworkGuard.fullScreen( // <== PACKAGE
        offline: const MyNoInternetPage(),
        backOnline: backWidget,
        showBackOnline: showBack,
        child: child,
      );

    // --- BUILT-IN LOOKS: just pick a style ----------------------------------
    default:
      return NetworkGuard( // <== PACKAGE
        style: switch (design) {
          DemoDesign.glass => NetworkGuardStyle.glass,
          DemoDesign.fullPage => NetworkGuardStyle.fullPage,
          DemoDesign.banner => NetworkGuardStyle.banner,
          DemoDesign.pill => NetworkGuardStyle.pill,
          DemoDesign.toast => NetworkGuardStyle.toast,
          DemoDesign.snackbar => NetworkGuardStyle.snackbar,
          DemoDesign.bottomSheet => NetworkGuardStyle.bottomSheet,
          _ => NetworkGuardStyle.card,
        },
        backOnline: backWidget,
        showBackOnline: showBack,
        dismissible: true,
        child: child,
      );
  }
}

// ---- 8c. Widgets designed by YOU (plain Flutter widgets) -------------------
//
// These are normal widgets. The only package line inside them is
//   NetworkGuardInfo.of(context)
// which gives you the Retry button logic (info.retry, info.isRetrying).

// >>> MY popup ================================================================
class MyNoInternetPopup extends StatelessWidget {
  const MyNoInternetPopup({super.key});

  @override
  Widget build(BuildContext context) {
    final info = NetworkGuardInfo.of(context); // <== PACKAGE
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF6C5CE7), Color(0xFF8E7CFF)], begin: Alignment.topLeft, end: Alignment.bottomRight,),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('📡', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 10),
          const Text('You are offline', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800,),),
          const SizedBox(height: 6),
          const Text('This card is my own widget, shown by NetworkGuard.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70),),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF6C5CE7),),
            onPressed: info.isRetrying ? null : info.retry, // <== PACKAGE
            child: Text(info.isRetrying ? 'Checking...' : 'Try again'),
          ),
        ],
      ),
    );
  }
}
// <<< MY popup ================================================================

// >>> MY toast ================================================================
class MyNoInternetToast extends StatelessWidget {
  const MyNoInternetToast({super.key});

  @override
  Widget build(BuildContext context) {
    final info = NetworkGuardInfo.of(context); // <== PACKAGE
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(14),),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off, color: Colors.white, size: 20),
          const SizedBox(width: 10),
          const Text('No internet', style: TextStyle(color: Colors.white)),
          const SizedBox(width: 8),
          TextButton(
            onPressed: info.isRetrying ? null : info.retry, // <== PACKAGE
            child: Text(info.isRetrying ? '...' : 'Retry'),
          ),
        ],
      ),
    );
  }
}
// <<< MY toast ================================================================

// >>> MY banner ===============================================================
class MyNoInternetBanner extends StatelessWidget {
  const MyNoInternetBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final info = NetworkGuardInfo.of(context); // <== PACKAGE
    return Container(
      width: double.infinity,
      color: Colors.orange.shade800,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.cloud_off, color: Colors.white),
          const SizedBox(width: 10),
          const Expanded(child: Text('Offline mode - showing saved data', style: TextStyle(color: Colors.white),),),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            onPressed: info.isRetrying ? null : info.retry, // <== PACKAGE
            child: Text(info.isRetrying ? '...' : 'Retry'),
          ),
        ],
      ),
    );
  }
}
// <<< MY banner ===============================================================

// >>> MY full page ============================================================
class MyNoInternetPage extends StatelessWidget {
  const MyNoInternetPage({super.key});

  @override
  Widget build(BuildContext context) {
    final info = NetworkGuardInfo.of(context); // <== PACKAGE
    return Container(
      color: const Color(0xFF111827),
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.signal_wifi_connected_no_internet_4, color: Colors.white, size: 84,),
                const SizedBox(height: 20),
                const Text('No connection', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800,),),
                const SizedBox(height: 8),
                const Text('My own full page design.', style: TextStyle(color: Colors.white70),),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: info.isRetrying ? null : info.retry, // <== PACKAGE
                  child: Text(info.isRetrying ? 'Checking...' : 'Try again'),
                ),
                TextButton(
                  onPressed: info.dismiss, // <== PACKAGE (hide until it changes)
                  child: const Text('Close (demo)'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
// <<< MY full page ============================================================

// >>> MY "back online" widget =================================================
class MyBackOnlineToast extends StatelessWidget {
  const MyBackOnlineToast({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(color: Colors.green.shade600, borderRadius: BorderRadius.circular(24),),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.wifi, color: Colors.white, size: 20),
          SizedBox(width: 8),
          Text('Welcome back! You are online.', style: TextStyle(color: Colors.white),),
        ],
      ),
    );
  }
}
// <<< MY "back online" widget =================================================

// ---- 8d. The "Network" tab itself (demo only, except the PACKAGE lines) ----

class NetworkDemo extends StatelessWidget {
  const NetworkDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Shows the current status anywhere in your screens.
        NetworkStatusBuilder( // <== PACKAGE
          builder: (context, status) {
            return Text('Internet status: ${status.name}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),);
          },
        ),
        const SizedBox(height: 4),
        const Text(
          'Real test: turn Wi-Fi and mobile data off.\n'
          'Or use the buttons below to preview without touching anything.',
        ),
        const SizedBox(height: 12),

        // simulate() is only for demos and tests.
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: () {
                NetworkMonitor.instance.simulate(NetworkStatus.offline); // <== PACKAGE
              },
              icon: const Icon(Icons.wifi_off),
              label: const Text('Simulate offline'),
            ),
            OutlinedButton.icon(
              onPressed: () {
                NetworkMonitor.instance.simulate(NetworkStatus.online); // <== PACKAGE
              },
              icon: const Icon(Icons.wifi),
              label: const Text('Simulate back online'),
            ),
          ],
        ),

        const Divider(height: 32),
        Text('Offline design', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        ValueListenableBuilder<DemoDesign>(
          valueListenable: designNotifier,
          builder: (context, value, _) {
            return Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final d in DemoDesign.values)
                  ChoiceChip(label: Text(d.label), selected: value == d, onSelected: (_) => designNotifier.value = d,),
              ],
            );
          },
        ),

        const SizedBox(height: 16),
        Text('When the internet is back', style: Theme.of(context).textTheme.titleSmall,),
        const SizedBox(height: 8),
        ValueListenableBuilder<DemoBack>(
          valueListenable: backNotifier,
          builder: (context, value, _) {
            return Wrap(
              spacing: 8,
              children: [
                for (final b in DemoBack.values)
                  ChoiceChip(
                    label: Text(b.label),
                    selected: value == b,
                    onSelected: (_) => backNotifier.value = b,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

// <<< 8. TAB "NETWORK": NetworkGuard ==========================================

// >>> 9. TAB "REFRESH": PullToRefresh =========================================
//
// The indicator is one of the package's loaders, or a widget you design.
// The refresh itself is YOUR code (onRefresh).

enum RefreshStyle {
  orb('orb (water)'),
  watch('orb (watch)'),
  spinner('spinner'),
  mine('MY indicator');

  const RefreshStyle(this.label);
  final String label;
}

class RefreshDemo extends StatefulWidget {
  const RefreshDemo({super.key});

  @override
  State<RefreshDemo> createState() => _RefreshDemoState();
}

class _RefreshDemoState extends State<RefreshDemo> {
  RefreshStyle style = RefreshStyle.orb;
  bool push = false;
  int count = 8;

  // YOUR refresh logic: Provider, BLoC, Riverpod, a plain API call ...
  Future<void> _reload() async {
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => count += 3);
  }

  // Which package loader to use as the indicator (null = use MY indicator).
  LoaderSource? get _loader => switch (style) {
        RefreshStyle.orb => LoaderSource.liquid(letter: 'P', spinnerColor: Colors.deepPurple),
        RefreshStyle.watch => LoaderSource.watch(letter: 'P', spinnerColor: Colors.teal),
        RefreshStyle.spinner => LoaderSource.spinner(SpinnerType.ringComet, color: Colors.orange),
        RefreshStyle.mine => null,
      };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Demo only: choose the indicator.
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Wrap(
            spacing: 8,
            children: [
              for (final s in RefreshStyle.values)
                ChoiceChip(
                  label: Text(s.label),
                  selected: style == s,
                  onSelected: (_) => setState(() => style = s),
                ),
            ],
          ),
        ),
        SwitchListTile(
          dense: true,
          title: const Text('Push the list down (header style)'),
          value: push,
          onChanged: (v) => setState(() => push = v),
        ),

        Expanded(
          child: PullToRefresh( // <== PACKAGE
            onRefresh: _reload, // your code runs here
            loader: _loader, // a package loader ...
            // ... or your own indicator widget:
            indicatorBuilder: style == RefreshStyle.mine ? (context, info) => MyPullIndicator(info: info) : null,
            pushContent: push,

            // Must be a scroll view (ListView, GridView ...).
            child: ListView.builder(
              itemCount: count,
              itemBuilder: (_, i) => ListTile(
                leading: CircleAvatar(child: Text('${count - i}')),
                title: Text('Item ${count - i}'),
                subtitle: const Text('Pull down to load 3 more'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// >>> MY pull indicator =======================================================
// The package tells you what is happening (info.phase, info.progress);
// you decide how it looks.
class MyPullIndicator extends StatelessWidget {
  final PullRefreshInfo info; // <== PACKAGE
  const MyPullIndicator({super.key, required this.info});

  @override
  Widget build(BuildContext context) {
    final text = info.isDone ? 'Updated!' : info.isRefreshing ? 'Refreshing...' : info.isArmed ? 'Release to refresh' : 'Pull down';

    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(color: Colors.deepPurple, borderRadius: BorderRadius.circular(20),),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            info.isRefreshing ?
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white,
              ),
            ) : Transform.rotate(
              // arrow turns while you pull (progress goes 0 -> 1)
              angle: info.progress.clamp(0.0, 1.0) * math.pi,
              child: const Icon(Icons.arrow_downward, color: Colors.white, size: 16,),
            ),
            const SizedBox(width: 8),
            Text(text, style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }
}
// <<< MY pull indicator =======================================================

// <<< 9. TAB "REFRESH": PullToRefresh =========================================
