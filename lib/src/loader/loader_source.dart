import 'package:flutter/material.dart';

import 'orb/orb_theme.dart';
import 'spinners/spinner_type.dart';

enum LoaderType { liquid, watch, spinner, lottie, svg, image, widget }

/// Describes *what* the custom loader looks like.
///
/// ```dart
/// LoaderSource.liquid(letter: 'PB')                       // water orb
/// LoaderSource.watch(letter: 'P')                         // clockwise fill
/// LoaderSource.spinner(SpinnerType.ringComet)             // 109 spinners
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

  // Orb options (liquid / watch)
  final OrbTheme? theme;
  final Color? spinnerColor;
  final Color? letterColor;
  final Color? innerColor;
  final Color? secondaryColor;
  final String? letter;

  // Spinner options
  final SpinnerType? spinnerType;
  final int? dotCount;

  /// Speed multiplier (1.0 = normal, 2.0 = twice as fast). Orbs and spinners.
  final double? speed;

  /// Exact time of one loop (spinners only). Overrides [speed].
  final Duration? duration;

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
    this.spinnerType,
    this.dotCount,
    this.speed,
    this.duration,
  });

  /// True for the two orb styles (water and watch).
  bool get isOrb => type == LoaderType.liquid || type == LoaderType.watch;

  /// Water rising inside a glass orb. [letter] is at most 2 characters.
  factory LoaderSource.liquid({
    OrbTheme? theme,
    Color? spinnerColor,
    Color? letterColor,
    Color? innerColor,
    Color? secondaryColor,
    String? letter,
    double? speed,
  }) =>
      LoaderSource._(
        type: LoaderType.liquid,
        speed: speed,
        theme: theme,
        spinnerColor: spinnerColor,
        letterColor: letterColor,
        innerColor: innerColor,
        secondaryColor: secondaryColor,
        letter: letter,
      );

  /// Clockwise "watch" fill with a progress arc. [letter] is at most 2 chars.
  factory LoaderSource.watch({
    OrbTheme? theme,
    Color? spinnerColor,
    Color? letterColor,
    Color? innerColor,
    Color? secondaryColor,
    String? letter,
    double? speed,
  }) =>
      LoaderSource._(
        type: LoaderType.watch,
        speed: speed,
        theme: theme,
        spinnerColor: spinnerColor,
        letterColor: letterColor,
        innerColor: innerColor,
        secondaryColor: secondaryColor,
        letter: letter,
      );

  /// One of the 109 built-in animated spinners.
  ///
  /// [speed] 1.0 = normal, 2.0 = twice as fast, 0.5 = half. [duration] sets
  /// the exact time of one loop. [dotCount] is for [SpinnerType.radar]
  /// (number of visible dots, 1 to 24).
  factory LoaderSource.spinner(
    SpinnerType type, {
    Color? color,
    Color? secondaryColor,
    double? speed,
    Duration? duration,
    int? dotCount,
  }) =>
      LoaderSource._(
        type: LoaderType.spinner,
        spinnerType: type,
        spinnerColor: color,
        secondaryColor: secondaryColor,
        speed: speed,
        duration: duration,
        dotCount: dotCount,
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

  /// SVG from an asset or a URL (static; set [spin] to rotate it).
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
