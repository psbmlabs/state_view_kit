import 'package:flutter/material.dart';

import '../loader/app_loader.dart';
import '../state_view_config.dart';
import 'state_message_config.dart';

/// The layout used for the empty, error, offline and success states:
/// picture, title, text and button - each one optional.
///
/// The default look is compact. Use `StateMessageConfig(compact: false)` for
/// the roomy look, or set `spacing`, `padding`, `maxWidth`, `buttonStyle` and
/// the icon `size` yourself.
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

  /// Lay out only the content (no centering, no scrolling) so you can put it
  /// inside your own card, sheet or dialog.
  final bool inline;

  const StateMessageView({
    super.key,
    this.icon,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.color,
    this.config,
    this.inline = false,
  });

  const StateMessageView.config(
    StateMessageConfig this.config, {
    super.key,
    this.onAction,
    this.inline = false,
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
    final compact = cfg.compact ?? true;
    final accent = cfg.color ?? StateViewConfig.primaryColor;
    final theme = Theme.of(context);
    final gap = cfg.spacing ?? (compact ? 12.0 : 20.0);
    final textGap = compact ? 4.0 : 8.0;

    final children = <Widget>[];

    final v = cfg.visual;
    final showVisual = (cfg.showVisual ?? true) && v != null;
    if (showVisual) children.add(_visual(v, accent, compact));

    final t = cfg.title;
    final showTitle = (cfg.showTitle ?? true) && t != null && t.isNotEmpty;
    if (showTitle) {
      if (children.isNotEmpty) children.add(SizedBox(height: gap));
      children.add(Text(
        t,
        textAlign: TextAlign.center,
        style: cfg.titleStyle ??
            (compact
                ? theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700, fontSize: 15)
                : theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
      ));
    }

    final m = cfg.message;
    final showMessage = (cfg.showMessage ?? true) && m != null && m.isNotEmpty;
    if (showMessage) {
      if (children.isNotEmpty) {
        children.add(SizedBox(height: showTitle ? textGap : gap));
      }
      final base = compact ? theme.textTheme.bodySmall : theme.textTheme.bodyMedium;
      children.add(Text(
        m,
        textAlign: TextAlign.center,
        style: cfg.messageStyle ??
            base?.copyWith(color: base.color?.withValues(alpha: 0.65)),
      ));
    }

    if (cfg.showAction ?? true) {
      Widget? action = cfg.action;
      final handler = cfg.onAction ?? onAction;
      if (action == null && cfg.actionLabel != null && handler != null) {
        final label = Text(cfg.actionLabel!);
        final built = compact
            ? FilledButton.styleFrom(
                backgroundColor: accent,
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                minimumSize: const Size(0, 36),
                textStyle:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              )
            : FilledButton.styleFrom(backgroundColor: accent);
        final style = cfg.buttonStyle == null ? built : built.merge(cfg.buttonStyle);
        action = cfg.actionIcon == null
            ? FilledButton(style: style, onPressed: handler, child: label)
            : FilledButton.icon(
                style: style,
                onPressed: handler,
                icon: Icon(cfg.actionIcon, size: compact ? 16 : 18),
                label: label,
              );
      }
      if (action != null) {
        if (children.isNotEmpty) children.add(SizedBox(height: gap));
        children.add(action);
      }
    }

    if (children.isEmpty) return const SizedBox.shrink();

    if (inline) {
      return Padding(
        padding: cfg.padding ?? EdgeInsets.zero,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: cfg.maxWidth ?? 320),
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      );
    }

    return Center(
      child: SingleChildScrollView(
        padding: cfg.padding ??
            (compact
                ? const EdgeInsets.symmetric(horizontal: 24, vertical: 12)
                : const EdgeInsets.symmetric(horizontal: 32, vertical: 24)),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: cfg.maxWidth ?? 320),
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    );
  }

  Widget _visual(StateVisual v, Color accent, bool compact) {
    if (v.icon != null) {
      final col = v.color ?? accent;
      final size = v.size ?? (compact ? 28.0 : 42.0);
      final glyph = Icon(v.icon, size: size, color: col);
      if (!v.circle) return glyph;
      final d = size * (compact ? 2.0 : 2.1);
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
    if (v.source != null) {
      return AppLoader(source: v.source, size: v.size ?? (compact ? 72 : 96));
    }
    return v.child ?? const SizedBox.shrink();
  }
}
