import 'package:flutter/material.dart';

import 'liquid/liquid_loading_theme.dart';

enum LoaderType { liquid, lottie, svg, image, widget }

/// Describes *what* the custom loader looks like.
///
/// ```dart
/// LoaderSource.liquid(letter: 'P', spinnerColor: Colors.orange)
/// LoaderSource.lottie(asset: 'assets/loading.json')
/// LoaderSource.svg(asset: 'assets/logo.svg', spin: true)
/// LoaderSource.image(asset: 'assets/loading.gif')
/// LoaderSource.widget(const CircularProgressIndicator())
/// ```
class LoaderSource {
  final LoaderType type;
  final String? asset;
  final String? url;
  final Widget? child;
  final bool spin;
  final bool repeat;
  final BoxFit fit;
  final Color? tint;

  // Liquid options
  final CustomLoadingTheme? theme;
  final Color? spinnerColor;
  final Color? letterColor;
  final Color? innerColor;
  final Color? secondaryColor;
  final String? letter;

  const LoaderSource._({
    required this.type,
    this.asset,
    this.url,
    this.child,
    this.spin = false,
    this.repeat = true,
    this.fit = BoxFit.contain,
    this.tint,
    this.theme,
    this.spinnerColor,
    this.letterColor,
    this.innerColor,
    this.secondaryColor,
    this.letter,
  });

  /// The built-in liquid orb with a centered letter.
  factory LoaderSource.liquid({
    CustomLoadingTheme? theme,
    Color? spinnerColor,
    Color? letterColor,
    Color? innerColor,
    Color? secondaryColor,
    String? letter,
  }) =>
      LoaderSource._(
        type: LoaderType.liquid,
        theme: theme,
        spinnerColor: spinnerColor,
        letterColor: letterColor,
        innerColor: innerColor,
        secondaryColor: secondaryColor,
        letter: letter,
      );

  /// Lottie animation from an asset or a URL.
  factory LoaderSource.lottie({
    String? asset,
    String? url,
    bool repeat = true,
    BoxFit fit = BoxFit.contain,
  }) {
    assert(asset != null || url != null, 'Provide asset or url');
    return LoaderSource._(
        type: LoaderType.lottie, asset: asset, url: url, repeat: repeat, fit: fit);
  }

  /// SVG from an asset or a URL. Set [spin] to rotate it, [tint] to recolor it.
  factory LoaderSource.svg({
    String? asset,
    String? url,
    bool spin = false,
    Color? tint,
    BoxFit fit = BoxFit.contain,
  }) {
    assert(asset != null || url != null, 'Provide asset or url');
    return LoaderSource._(
        type: LoaderType.svg,
        asset: asset,
        url: url,
        spin: spin,
        tint: tint,
        fit: fit);
  }

  /// PNG / JPG / GIF / animated WebP from an asset or a URL.
  factory LoaderSource.image({
    String? asset,
    String? url,
    bool spin = false,
    BoxFit fit = BoxFit.contain,
  }) {
    assert(asset != null || url != null, 'Provide asset or url');
    return LoaderSource._(
        type: LoaderType.image, asset: asset, url: url, spin: spin, fit: fit);
  }

  /// Any widget you like.
  factory LoaderSource.widget(Widget child, {bool spin = false}) =>
      LoaderSource._(type: LoaderType.widget, child: child, spin: spin);
}
