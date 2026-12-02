import 'package:flutter/material.dart';

import '../loader/app_loader.dart';
import '../state_view_config.dart';
import 'state_message_config.dart';

/// The layout used for the empty, error, offline and success states:
/// picture, title, text and button - each one optional.
class StateMessageView extends StatelessWidget {
  // Simple parameters (kept for compatibility).
  final IconData? icon;
  final String? title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? color;

  /// Full control. Fields here win over the simple parameters above.
  final StateMessageConfig? config;

  const StateMessageView({
    super.key,
    this.icon,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.color,
    this.config,
  });

  const StateMessageView.config(
    StateMessageConfig this.config, {
    super.key,
    this.onAction,
  })  : icon = null,
        title = null,
        message = null,
        actionLabel = null,
        color = null;

  @override
  Widget build(BuildContext context) {
    final cfg = (config ?? const StateMessageConfig()).merge(
      StateMessageConfig(
        visual: icon == null ? null : StateVisual.icon(icon!),
        title: title,
        message: message,
        actionLabel: actionLabel,
        color: color,
      ),
    );
    final accent = cfg.color ?? StateViewConfig.primaryColor;
    final theme = Theme.of(context);
    final gap = cfg.spacing ?? 20.0;

    final children = <Widget>[];

    final v = cfg.visual;
    final showVisual = (cfg.showVisual ?? true) && v != null;
    if (showVisual) children.add(_visual(v, accent));

    final t = cfg.title;
    final showTitle = (cfg.showTitle ?? true) && t != null && t.isNotEmpty;
    if (showTitle) {
      if (children.isNotEmpty) children.add(SizedBox(height: gap));
      children.add(Text(
        t,
        textAlign: TextAlign.center,
        style: cfg.titleStyle ??
            theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ));
    }

    final m = cfg.message;
    final showMessage = (cfg.showMessage ?? true) && m != null && m.isNotEmpty;
    if (showMessage) {
      if (children.isNotEmpty) {
        children.add(SizedBox(height: showTitle ? 8 : gap));
      }
      children.add(Text(
        m,
        textAlign: TextAlign.center,
        style: cfg.messageStyle ??
            theme.textTheme.bodyMedium?.copyWith(
              color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.65),
            ),
      ));
    }

    if (cfg.showAction ?? true) {
      Widget? action = cfg.action;
      final handler = cfg.onAction ?? onAction;
      if (action == null && cfg.actionLabel != null && handler != null) {
        final label = Text(cfg.actionLabel!);
        final style = FilledButton.styleFrom(backgroundColor: accent);
        action = cfg.actionIcon == null
            ? FilledButton(style: style, onPressed: handler, child: label)
            : FilledButton.icon(
                style: style,
                onPressed: handler,
                icon: Icon(cfg.actionIcon, size: 18),
                label: label,
              );
      }
      if (action != null) {
        if (children.isNotEmpty) children.add(SizedBox(height: gap));
        children.add(action);
      }
    }

    if (children.isEmpty) return const SizedBox.shrink();

    return Center(
      child: SingleChildScrollView(
        padding: cfg.padding ??
            const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }

  Widget _visual(StateVisual v, Color accent) {
    if (v.icon != null) {
      final col = v.color ?? accent;
      final size = v.size ?? 42.0;
      final glyph = Icon(v.icon, size: size, color: col);
      if (!v.circle) return glyph;
      final d = size * 2.1;
      return Container(
        width: d,
        height: d,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: col.withValues(alpha: 0.10),
        ),
        child: glyph,
      );
    }
    if (v.source != null) return AppLoader(source: v.source, size: v.size ?? 96);
    return v.child ?? const SizedBox.shrink();
  }
}
