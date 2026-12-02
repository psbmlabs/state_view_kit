import 'package:flutter/material.dart';

import 'loader/loader_source.dart';
import 'shimmer/shimmer.dart';
import 'view_status.dart';
import 'views/state_message_config.dart';

/// Global defaults for the whole package. Call [StateViewConfig.configure]
/// once (for example in `main()`).
class StateViewConfig {
  StateViewConfig._();

  /// Needed only for [LoaderOverlay] calls without a `BuildContext`.
  /// Pass the same key to `MaterialApp(navigatorKey: ...)`.
  static GlobalKey<NavigatorState>? navigatorKey;

  static LoaderSource defaultLoader = LoaderSource.liquid();
  static LoadingStyle defaultLoadingStyle = LoadingStyle.shimmer;
  static Color primaryColor = const Color(0xFF6C5CE7);

  /// Speed of every built-in loader. 1.0 = normal, 2.0 = twice as fast,
  /// 0.5 = half speed. A loader's own `speed` / `duration` overrides this.
  static double loaderSpeed = 1.0;

  /// App-wide shimmer look. Null = light/dark theme-aware defaults.
  static Color? shimmerBaseColor;
  static Color? shimmerHighlightColor;
  static Duration? shimmerPeriod;
  static ShimmerDirection? shimmerDirection;

  static String emptyTitle = 'Nothing here yet';
  static String emptyMessage = 'There is no data to show right now.';
  static String errorTitle = 'Something went wrong';
  static String errorMessage = 'Please try again.';
  static String offlineTitle = 'You are offline';
  static String offlineMessage = 'Check your internet connection and try again.';
  static String retryLabel = 'Retry';
  static String successTitle = 'Done';
  static String? successMessage;

  /// App-wide look of each message state (picture, texts, button ...).
  /// A `StateViewOptions` on a single screen still wins over these.
  static StateMessageConfig? emptyStyle;
  static StateMessageConfig? errorStyle;
  static StateMessageConfig? offlineStyle;
  static StateMessageConfig? successStyle;

  static void configure({
    GlobalKey<NavigatorState>? navigatorKey,
    LoaderSource? defaultLoader,
    LoadingStyle? defaultLoadingStyle,
    Color? primaryColor,
    double? loaderSpeed,
    Color? shimmerBaseColor,
    Color? shimmerHighlightColor,
    Duration? shimmerPeriod,
    ShimmerDirection? shimmerDirection,
    String? emptyTitle,
    String? emptyMessage,
    String? errorTitle,
    String? errorMessage,
    String? offlineTitle,
    String? offlineMessage,
    String? retryLabel,
    String? successTitle,
    String? successMessage,
    StateMessageConfig? emptyStyle,
    StateMessageConfig? errorStyle,
    StateMessageConfig? offlineStyle,
    StateMessageConfig? successStyle,
  }) {
    if (navigatorKey != null) StateViewConfig.navigatorKey = navigatorKey;
    if (defaultLoader != null) StateViewConfig.defaultLoader = defaultLoader;
    if (defaultLoadingStyle != null) {
      StateViewConfig.defaultLoadingStyle = defaultLoadingStyle;
    }
    if (primaryColor != null) StateViewConfig.primaryColor = primaryColor;
    if (loaderSpeed != null) StateViewConfig.loaderSpeed = loaderSpeed;
    if (shimmerBaseColor != null) StateViewConfig.shimmerBaseColor = shimmerBaseColor;
    if (shimmerHighlightColor != null) {
      StateViewConfig.shimmerHighlightColor = shimmerHighlightColor;
    }
    if (shimmerPeriod != null) StateViewConfig.shimmerPeriod = shimmerPeriod;
    if (shimmerDirection != null) {
      StateViewConfig.shimmerDirection = shimmerDirection;
    }
    if (emptyTitle != null) StateViewConfig.emptyTitle = emptyTitle;
    if (emptyMessage != null) StateViewConfig.emptyMessage = emptyMessage;
    if (errorTitle != null) StateViewConfig.errorTitle = errorTitle;
    if (errorMessage != null) StateViewConfig.errorMessage = errorMessage;
    if (offlineTitle != null) StateViewConfig.offlineTitle = offlineTitle;
    if (offlineMessage != null) StateViewConfig.offlineMessage = offlineMessage;
    if (retryLabel != null) StateViewConfig.retryLabel = retryLabel;
    if (successTitle != null) StateViewConfig.successTitle = successTitle;
    if (successMessage != null) StateViewConfig.successMessage = successMessage;
    if (emptyStyle != null) StateViewConfig.emptyStyle = emptyStyle;
    if (errorStyle != null) StateViewConfig.errorStyle = errorStyle;
    if (offlineStyle != null) StateViewConfig.offlineStyle = offlineStyle;
    if (successStyle != null) StateViewConfig.successStyle = successStyle;
  }
}
