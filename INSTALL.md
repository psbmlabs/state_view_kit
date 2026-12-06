# Installing state_view_kit

> **Maintainer note.** This is the ONLY file that talks about installation
> (the README just links here). Right now the package is installed from
> GitHub. After you publish to pub.dev, edit this file only:
> move "Option A" to the top as the recommended way, delete the note in it,
> and keep "Option B" as the alternative.

Requires **Flutter 3.27 or newer** (Dart 3.4+).

---

## Option A - from pub.dev  _(use this after the package is published)_

```bash
flutter pub add state_view_kit
```

or write it yourself in `pubspec.yaml`:

```yaml
dependencies:
  state_view_kit: ^3.8.2
```

> Not on pub.dev yet? Use Option B.

## Option B - from GitHub  _(works today)_

Pin a release tag so your app does not change by surprise:

```yaml
dependencies:
  state_view_kit:
    git:
      url: https://github.com/psbmlabs/state_view_kit.git
      ref: v3.8.2
```

To always follow the latest code use `ref: main`.

## Option C - from a local folder

Good while you are developing the package itself:

```yaml
dependencies:
  state_view_kit:
    path: ../state_view_kit
```

---

## After adding it

```bash
flutter pub get
```

```dart
import 'package:state_view_kit/state_view_kit.dart';
```

## Platform setup (one time)

The no-internet check opens a tiny network connection, and the connectivity
plugin reads the network state. Most apps already allow this, but release
builds need these permissions:

**Android** - `android/app/src/main/AndroidManifest.xml`, inside `<manifest>`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

(`ACCESS_NETWORK_STATE` is added by the plugin automatically. Debug builds
already include `INTERNET`, release builds do not, so add it.)

**macOS** - `macos/Runner/DebugProfile.entitlements` and `Release.entitlements`:

```xml
<key>com.apple.security.network.client</key>
<true/>
```

**iOS, web, Windows, Linux** - nothing to add. (On the web only the browser's
online / offline state is used.)

## Try it in 30 seconds

```dart
import 'package:flutter/material.dart';
import 'package:state_view_kit/state_view_kit.dart';

void main() => runApp(
      MaterialApp(
        // shows your widget when the internet is gone
        builder: (context, child) => NetworkGuard(child: child!),
        home: Scaffold(
          body: StateView<List<String>>.future(
            future: () async {
              await Future.delayed(const Duration(seconds: 2));
              return ['One', 'Two', 'Three'];
            },
            builder: (context, items) => ListView(
              children: [for (final i in items) ListTile(title: Text(i))],
            ),
          ),
        ),
      ),
    );
```

You should see a shimmer for 2 seconds, then the list. Turn Wi-Fi off to see
the no-internet card.

## Troubleshooting

| Problem | Fix |
|---|---|
| `Because ... requires SDK version >=3.4.0` | Upgrade Flutter (`flutter upgrade`). |
| "No internet" shows although the phone is online (release build) | Add the Android `INTERNET` permission above. |
| `Color.withValues` is not defined | Flutter is older than 3.27. Upgrade Flutter. |
| A GitHub install is not updating | Change the `ref:` tag, then run `flutter pub upgrade state_view_kit`. |
