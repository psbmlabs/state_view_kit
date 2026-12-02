import 'package:flutter/material.dart';

import '../loader/loader_source.dart';

/// The picture of a state: an icon, a Lottie / SVG / image, any loader, or any
/// widget.
///
/// ```dart
/// const StateVisual.icon(Icons.inbox_outlined, color: Colors.teal)
/// StateVisual.lottie(asset: 'assets/empty.json', size: 140)
/// StateVisual.loader(LoaderSource.spinner(SpinnerType.radar))
/// ```
class StateVisual {
  final IconData? icon;
  final Color? color;
  final double? size;

  /// For [StateVisual.icon]: draw a soft round background behind the icon.
  final bool circle;

  final LoaderSource? source;
  final Widget? child;

  const StateVisual._({
    this.icon,
    this.color,
    this.size,
    this.circle = true,
    this.source,
    this.child,
  });

  /// A Material icon.
  const StateVisual.icon(
    IconData icon, {
    Color? color,
    double? size,
    bool circle = true,
  }) : this._(icon: icon, color: color, size: size, circle: circle);

  /// Anything a [LoaderSource] can draw: Lottie, SVG, image/GIF, the 109
  /// spinners, the orbs, or a widget.
  StateVisual.loader(LoaderSource source, {double? size})
      : this._(source: source, size: size);

  /// Any widget.
  const StateVisual.widget(Widget child) : this._(child: child);

  factory StateVisual.lottie({String? asset, String? url, double? size}) =>
      StateVisual.loader(LoaderSource.lottie(asset: asset, url: url),
          size: size);

  factory StateVisual.svg(
          {String? asset, String? url, Color? tint, double? size}) =>
      StateVisual.loader(LoaderSource.svg(asset: asset, url: url, tint: tint),
          size: size);

  factory StateVisual.image({String? asset, String? url, double? size}) =>
      StateVisual.loader(LoaderSource.image(asset: asset, url: url),
          size: size);
}

/// Everything about one state's message: picture, title, text, button.
/// Every field is optional; what you leave out falls back to the global
/// style (`StateViewConfig`) and then to the built-in default.
///
/// ```dart
/// StateMessageConfig(
///   visual: StateVisual.icon(Icons.cloud_off),
///   title: 'No connection',
///   showMessage: false,          // hide the small text
///   actionLabel: 'Try again',
/// )
/// ```
class StateMessageConfig {
  /// The icon / animation / widget shown on top.
  final StateVisual? visual;

  final String? title;
  final String? message;

  /// Button text. Without a label (and without [action]) no button is drawn.
  final String? actionLabel;
  final IconData? actionIcon;

  /// What the button does. For empty / error / offline the default is "retry".
  final VoidCallback? onAction;

  /// Your own widget instead of the default button.
  final Widget? action;

  /// Accent color (icon, icon background, button).
  final Color? color;

  /// Turn parts on or off. Null = on (the button also needs a label).
  final bool? showVisual;
  final bool? showTitle;
  final bool? showMessage;
  final bool? showAction;

  final TextStyle? titleStyle;
  final TextStyle? messageStyle;

  /// Space between the parts (default 12 compact / 20 roomy).
  final double? spacing;

  final EdgeInsetsGeometry? padding;

  /// Tight, small layout (default). Set `false` for the roomy look.
  final bool? compact;

  /// Maximum width of the message block (default 320).
  final double? maxWidth;

  /// Style of the default button (merged over the built-in one).
  final ButtonStyle? buttonStyle;

  const StateMessageConfig({
    this.visual,
    this.title,
    this.message,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.action,
    this.color,
    this.showVisual,
    this.showTitle,
    this.showMessage,
    this.showAction,
    this.titleStyle,
    this.messageStyle,
    this.spacing,
    this.padding,
    this.compact,
    this.maxWidth,
    this.buttonStyle,
  });

  /// Only the picture, no text, no button.
  factory StateMessageConfig.iconOnly({
    IconData? icon,
    StateVisual? visual,
    Color? color,
  }) =>
      StateMessageConfig(
        visual: visual ?? (icon == null ? null : StateVisual.icon(icon)),
        color: color,
        showTitle: false,
        showMessage: false,
        showAction: false,
      );

  /// Only text, no picture.
  factory StateMessageConfig.textOnly({
    String? title,
    String? message,
    Color? color,
    bool showAction = true,
    String? actionLabel,
  }) =>
      StateMessageConfig(
        title: title,
        message: message,
        color: color,
        actionLabel: actionLabel,
        showVisual: false,
        showAction: showAction,
      );

  /// Fields set on this config win; the rest come from [fallback].
  StateMessageConfig merge(StateMessageConfig? fallback) {
    if (fallback == null) return this;
    return StateMessageConfig(
      visual: visual ?? fallback.visual,
      title: title ?? fallback.title,
      message: message ?? fallback.message,
      actionLabel: actionLabel ?? fallback.actionLabel,
      actionIcon: actionIcon ?? fallback.actionIcon,
      onAction: onAction ?? fallback.onAction,
      action: action ?? fallback.action,
      color: color ?? fallback.color,
      showVisual: showVisual ?? fallback.showVisual,
      showTitle: showTitle ?? fallback.showTitle,
      showMessage: showMessage ?? fallback.showMessage,
      showAction: showAction ?? fallback.showAction,
      titleStyle: titleStyle ?? fallback.titleStyle,
      messageStyle: messageStyle ?? fallback.messageStyle,
      spacing: spacing ?? fallback.spacing,
      padding: padding ?? fallback.padding,
      compact: compact ?? fallback.compact,
      maxWidth: maxWidth ?? fallback.maxWidth,
      buttonStyle: buttonStyle ?? fallback.buttonStyle,
    );
  }
}
