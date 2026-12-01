import 'package:flutter/material.dart';

/// Colors and options for the orb loaders ([OrbStyle.water] and
/// [OrbStyle.clock]).
class OrbTheme {
  /// Main liquid / fill color.
  final Color primaryColor;

  /// Second liquid / fill color (gradient end).
  final Color secondaryColor;

  /// Inner background of the orb.
  final Color backgroundColor;

  /// Thin ring around the orb.
  final Color trackColor;

  /// Text in the center. **Maximum 2 characters** (extra are ignored).
  final String letter;

  /// Letter color above the water / before the fill reaches it.
  final Color unfilledLetterColor;

  /// Letter color where the water / fill covers it.
  final Color filledLetterColor;

  /// Diameter in logical pixels.
  final double size;

  /// Tiny rising bubbles (water orb) / travelling shimmer (clock orb).
  final bool showBubbles;

  /// Glass highlight on the upper-left.
  final bool showGlassShine;

  const OrbTheme({
    this.primaryColor = const Color(0xFFAE016A),
    this.secondaryColor = const Color(0xFFF4DE93),
    this.backgroundColor = const Color(0xFF0D0A14),
    this.trackColor = const Color(0x20FFFFFF),
    this.letter = 'P',
    this.unfilledLetterColor = const Color(0x35FFFFFF),
    this.filledLetterColor = Colors.white,
    this.size = 68.0,
    this.showBubbles = true,
    this.showGlassShine = true,
  });

  /// Electric purple and neon cyan.
  factory OrbTheme.neon({double? size, String? letter}) => OrbTheme(
        primaryColor: const Color(0xFF7C4DFF),
        secondaryColor: const Color(0xFF00E5FF),
        backgroundColor: const Color(0xFF0D0A14),
        trackColor: const Color(0x357C4DFF),
        letter: letter ?? 'P',
        size: size ?? 68.0,
      );

  /// Magenta and gold.
  factory OrbTheme.brand({double? size, String? letter}) => OrbTheme(
        primaryColor: const Color(0xFFAE016A),
        secondaryColor: const Color(0xFFF4DE93),
        backgroundColor: const Color(0xFF140711),
        letter: letter ?? 'P',
        unfilledLetterColor: const Color(0x40FFFFFF),
        size: size ?? 68.0,
      );

  /// Deep blue and aqua.
  factory OrbTheme.ocean({double? size, String? letter}) => OrbTheme(
        primaryColor: const Color(0xFF0077B6),
        secondaryColor: const Color(0xFF00B4D8),
        backgroundColor: const Color(0xFF03101E),
        trackColor: const Color(0x350077B6),
        letter: letter ?? 'P',
        size: size ?? 68.0,
      );

  /// Emerald green.
  factory OrbTheme.emerald({double? size, String? letter}) => OrbTheme(
        primaryColor: const Color(0xFF00A86B),
        secondaryColor: const Color(0xFF9BF6C8),
        backgroundColor: const Color(0xFF06150F),
        trackColor: const Color(0x3000A86B),
        letter: letter ?? 'P',
        size: size ?? 68.0,
      );

  /// Orange and amber.
  factory OrbTheme.sunset({double? size, String? letter}) => OrbTheme(
        primaryColor: const Color(0xFFE16C37),
        secondaryColor: const Color(0xFFFFC27A),
        backgroundColor: const Color(0xFF1A0D07),
        trackColor: const Color(0x30E16C37),
        letter: letter ?? 'P',
        size: size ?? 68.0,
      );

  // ── Active (default) theme ────────────────────────────────────────────────

  static OrbTheme _active = const OrbTheme();

  /// Theme used when no theme/colors are passed.
  static OrbTheme get activeTheme => _active;

  /// Set your app's default orb theme once.
  static void setActiveTheme(OrbTheme theme) => _active = theme;

  /// Combines a base theme with direct color overrides.
  static OrbTheme resolve({
    OrbTheme? baseTheme,
    Color? spinnerColor,
    Color? letterColor,
    Color? innerColor,
    Color? primaryColor,
    Color? secondaryColor,
    String? letter,
    double? size,
  }) {
    final base = baseTheme ?? _active;
    final primary = spinnerColor ?? primaryColor ?? base.primaryColor;
    final secondary = secondaryColor ??
        ((spinnerColor != null || primaryColor != null)
            ? HSLColor.fromColor(primary)
                .withLightness(
                    (HSLColor.fromColor(primary).lightness + 0.22)
                        .clamp(0.0, 0.95))
                .toColor()
            : base.secondaryColor);

    return base.copyWith(
      primaryColor: primary,
      secondaryColor: secondary,
      backgroundColor: innerColor ?? base.backgroundColor,
      filledLetterColor: letterColor ?? base.filledLetterColor,
      letter: (letter ?? base.letter).characters.take(2).toString(),
      size: size ?? base.size,
      trackColor: primary.withValues(alpha: 0.22),
    );
  }

  OrbTheme copyWith({
    Color? primaryColor,
    Color? secondaryColor,
    Color? backgroundColor,
    Color? trackColor,
    String? letter,
    Color? unfilledLetterColor,
    Color? filledLetterColor,
    double? size,
    bool? showBubbles,
    bool? showGlassShine,
  }) {
    return OrbTheme(
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      trackColor: trackColor ?? this.trackColor,
      letter: letter ?? this.letter,
      unfilledLetterColor: unfilledLetterColor ?? this.unfilledLetterColor,
      filledLetterColor: filledLetterColor ?? this.filledLetterColor,
      size: size ?? this.size,
      showBubbles: showBubbles ?? this.showBubbles,
      showGlassShine: showGlassShine ?? this.showGlassShine,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is OrbTheme &&
      other.primaryColor == primaryColor &&
      other.secondaryColor == secondaryColor &&
      other.backgroundColor == backgroundColor &&
      other.trackColor == trackColor &&
      other.letter == letter &&
      other.unfilledLetterColor == unfilledLetterColor &&
      other.filledLetterColor == filledLetterColor &&
      other.size == size &&
      other.showBubbles == showBubbles &&
      other.showGlassShine == showGlassShine;

  @override
  int get hashCode => Object.hash(
        primaryColor,
        secondaryColor,
        backgroundColor,
        trackColor,
        letter,
        unfilledLetterColor,
        filledLetterColor,
        size,
        showBubbles,
        showGlassShine,
      );
}
