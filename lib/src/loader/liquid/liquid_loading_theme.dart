import 'package:flutter/material.dart';

/// Configurable visual styling and themes for the Custom Liquid Loading Indicator.
class CustomLoadingTheme {
  /// Primary liquid gradient color.
  final Color primaryColor;

  /// Secondary liquid gradient color.
  final Color secondaryColor;

  /// Accent highlight color for wave crests, sparkles & glow.
  final Color accentColor;

  /// Inner background color of the circular orb.
  final Color backgroundColor;

  /// Outer perimeter track ring color.
  final Color trackColor;

  /// Text rendered at the center. Maximum 2 characters (extra are ignored).
  final String letter;

  /// Color of the letter before being covered by liquid.
  final Color unfilledLetterColor;

  /// Color / tint of the letter once covered by liquid.
  final Color filledLetterColor;

  /// Diameter of the circular indicator in logical pixels.
  final double size;

  /// Whether to render animated sparkle stars at the wave crest tip.
  final bool showSparkles;

  /// Whether to render rising micro-bubbles in the liquid.
  final bool showBubbles;

  /// Whether to render top 3D glass highlight.
  final bool showGlassShine;

  const CustomLoadingTheme({
    this.primaryColor = const Color(0xFFAE016A), // PaiMart Magenta
    this.secondaryColor = const Color(0xFFF4DE93), // PaiMart Gold
    this.accentColor = const Color(0xFFD4457A), // Muted rose — professional
    this.backgroundColor = const Color(0xFF0D0A14),
    this.trackColor = const Color(0x20FFFFFF),
    this.letter = "P",
    this.unfilledLetterColor = const Color(0x35FFFFFF),
    this.filledLetterColor = Colors.white,
    this.size = 68.0,
    this.showSparkles = true,
    this.showBubbles = true,
    this.showGlassShine = true,
  });

  /// Convenient constructor matching CustomRefreshIndicator parameters:
  /// [spinnerColor], [letterColor], [innerColor].
  factory CustomLoadingTheme.fromColors({
    Color? spinnerColor,
    Color? letterColor,
    Color? innerColor,
    Color? primaryColor,
    Color? secondaryColor,
    Color? accentColor,
    String? letter,
    double? size,
  }) {
    final effectivePrimary = spinnerColor ?? primaryColor ?? const Color(0xFFAE016A);
    final effectiveLetter = letterColor ?? Colors.white;
    final effectiveInner = innerColor ?? const Color(0xFF0D0A14);
    final effectiveSecondary = secondaryColor ??
        HSLColor.fromColor(effectivePrimary).withLightness(
          (HSLColor.fromColor(effectivePrimary).lightness + 0.22).clamp(0.0, 0.95),
        ).toColor();

    return CustomLoadingTheme(
      primaryColor: effectivePrimary,
      secondaryColor: effectiveSecondary,
      accentColor: accentColor ?? effectivePrimary,
      backgroundColor: effectiveInner,
      trackColor: effectivePrimary.withValues(alpha: 0.22),
      letter: letter ?? "P",
      unfilledLetterColor: const Color(0x35FFFFFF),
      filledLetterColor: effectiveLetter,
      size: size ?? 68.0,
    );
  }

  /// Electric Purple & Neon Cyan preset (inspired by Custom_refresh_indicator).
  factory CustomLoadingTheme.neon({double? size, String? letter}) => CustomLoadingTheme(
    primaryColor: const Color(0xFF7C4DFF),
    secondaryColor: const Color(0xFF00E5FF),
    accentColor: const Color(0xFFB388FF),
    backgroundColor: const Color(0xFF0D0A14),
    trackColor: const Color(0x357C4DFF),
    letter: letter ?? "P",
    unfilledLetterColor: const Color(0x35E4EAF2),
    filledLetterColor: Colors.white,
    size: size ?? 68.0,
  );

  /// Brand Magenta & Gold preset (PaiMart official color scheme).
  factory CustomLoadingTheme.brand({double? size, String? letter}) => CustomLoadingTheme(
    primaryColor: const Color(0xFFAE016A),
    secondaryColor: const Color(0xFFF4DE93),
    accentColor: const Color(0xFFFF80AB),
    backgroundColor: const Color(0xFF140711),  
    letter: letter ?? "P",
    unfilledLetterColor: const Color(0x40FFFFFF),
    filledLetterColor: Colors.white,
    size: size ?? 68.0,
  );

  /// Ocean Deep Blue & Aqua preset.
  factory CustomLoadingTheme.ocean({double? size, String? letter}) => CustomLoadingTheme(
    primaryColor: const Color(0xFF0077B6),
    secondaryColor: const Color(0xFF00B4D8),
    accentColor: const Color(0xFF90E0EF),
    backgroundColor: const Color(0xFF03101E),
    trackColor: const Color(0x350077B6),
    letter: letter ?? "P",
    unfilledLetterColor: const Color(0x35FFFFFF),
    filledLetterColor: Colors.white,
    size: size ?? 68.0,
  );

  // ── Active Entity Theme (static, like RouteConfig.updateBaseUrlByStoreId) ──

  /// The currently active entity theme. Used automatically by [CustomLoadingOverlay]
  /// and [CustomLoadingIndicator] when no explicit theme/colors are provided.
  static CustomLoadingTheme _activeEntityTheme = const CustomLoadingTheme();

  /// Returns the currently active entity theme.
  static CustomLoadingTheme get activeEntityTheme => _activeEntityTheme;

  /// Switches the loading theme to match the active store/entity.
  ///
  /// Call this wherever you switch entities (same place you call
  /// `RouteConfig.updateBaseUrlByStoreId`).
  ///
  /// ```dart
  /// RouteConfig.updateBaseUrlByStoreId(storeId);
  /// CustomLoadingTheme.updateThemeByStoreId(storeId);
  /// ```
  ///
  /// Store IDs:
  /// - 1 = PaiBazar (Green)
  /// - 2 = PaiB2B (Black/Gold)
  /// - 3 = PaiFood (Orange)
  /// - null/default = PaiMart (Magenta)
  static void updateThemeByStoreId(int? storeId) {
    switch (storeId) {
      case 1: // PaiBazar
        _activeEntityTheme = const CustomLoadingTheme(
          primaryColor: Color(0xFF006B2C),
          secondaryColor: Color(0xFF00A472),
          accentColor: Color(0xFF4CAF50),
          backgroundColor: Color(0xFF071A0E),
          trackColor: Color(0x20006B2C),
        );
        break;
      case 2: // PaiB2B
        _activeEntityTheme = const CustomLoadingTheme(
          primaryColor: Color(0xFF1A1A1A),
          secondaryColor: Color(0xFFFFFF00),
          accentColor: Color(0xFF757575),
          backgroundColor: Color(0xFF0A0A0A),
          trackColor: Color(0x20FFFFFF),
        );
        break;
      case 3: // PaiFood
        _activeEntityTheme = const CustomLoadingTheme(
          primaryColor: Color(0xFFE16C37),
          secondaryColor: Color(0xFFFFB74D),
          accentColor: Color(0xFFFF8A65),
          backgroundColor: Color(0xFF1A0D07),
          trackColor: Color(0x20E16C37),
        );
        break;
      default: // PaiMart (default)
        _activeEntityTheme = const CustomLoadingTheme();
    }
  }

  /// Sets a fully custom entity theme (for apps outside Custom, e.g. PaiMerchant).
  ///
  /// ```dart
  /// CustomLoadingTheme.setActiveTheme(CustomLoadingTheme(
  ///   primaryColor: MyAppColor.primaryColor,
  ///   secondaryColor: MyAppColor.accentColor,
  /// ));
  /// ```
  static void setActiveTheme(CustomLoadingTheme theme) {
    _activeEntityTheme = theme;
  }

  /// Resolves an effective theme given an optional base [baseTheme] and
  /// overriding entity parameters ([spinnerColor], [letterColor], [innerColor], etc.).
  static CustomLoadingTheme resolve({
    CustomLoadingTheme? baseTheme,
    Color? spinnerColor,
    Color? letterColor,
    Color? innerColor,
    Color? primaryColor,
    Color? secondaryColor,
    String? letter,
    double? size,
  }) {
    final base = baseTheme ?? _activeEntityTheme;
    final effectivePrimary = spinnerColor ?? primaryColor ?? base.primaryColor;
    final effectiveLetter = letterColor ?? base.filledLetterColor;
    final effectiveInner = innerColor ?? base.backgroundColor;
    final effectiveSecondary = secondaryColor ??
        ((spinnerColor != null || primaryColor != null)
            ? HSLColor.fromColor(effectivePrimary).withLightness(
                (HSLColor.fromColor(effectivePrimary).lightness + 0.22).clamp(0.0, 0.95),
              ).toColor()
            : base.secondaryColor);

    return base.copyWith(
      primaryColor: effectivePrimary,
      secondaryColor: effectiveSecondary,
      backgroundColor: effectiveInner,
      filledLetterColor: effectiveLetter,
      letter: (letter ?? base.letter).characters.take(2).toString(),
      size: size ?? base.size,
      trackColor: effectivePrimary.withValues(alpha: 0.22),
    );
  }

  /// Creates a copy with optionally modified properties.
  CustomLoadingTheme copyWith({
    Color? primaryColor,
    Color? secondaryColor,
    Color? accentColor,
    Color? backgroundColor,
    Color? trackColor,
    String? letter,
    Color? unfilledLetterColor,
    Color? filledLetterColor,
    double? size,
    bool? showSparkles,
    bool? showBubbles,
    bool? showGlassShine,
  }) {
    return CustomLoadingTheme(
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      accentColor: accentColor ?? this.accentColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      trackColor: trackColor ?? this.trackColor,
      letter: letter ?? this.letter,
      unfilledLetterColor: unfilledLetterColor ?? this.unfilledLetterColor,
      filledLetterColor: filledLetterColor ?? this.filledLetterColor,
      size: size ?? this.size,
      showSparkles: showSparkles ?? this.showSparkles,
      showBubbles: showBubbles ?? this.showBubbles,
      showGlassShine: showGlassShine ?? this.showGlassShine,
    );
  }
}

