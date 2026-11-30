import 'dart:ui';

import 'package:flutter/material.dart';

import '../state_view_config.dart';
import 'app_loader.dart';
import 'liquid/liquid_loading_theme.dart';
import 'loader_source.dart';

/// Full-screen loader with backdrop blur. Works without a `BuildContext`
/// if you set `StateViewConfig.navigatorKey`.
///
/// ```dart
/// LoaderOverlay.set(true);                       // show
/// LoaderOverlay.set(false);                      // hide
/// LoaderOverlay.show(source: LoaderSource.lottie(asset: 'assets/a.json'));
/// LoaderOverlay.hide();
/// ```
class LoaderOverlay {
  LoaderOverlay._();

  static OverlayEntry? _entry;
  static bool _isShowing = false;
  static bool _isLiquid = true;
  static ValueNotifier<String?>? _message;
  static ValueNotifier<bool>? _completing;

  static bool get isShowing => _isShowing;

  static void set(
    bool isLoading, {
    BuildContext? context,
    String? message,
    LoaderSource? source,
    bool barrierDismissible = false,
  }) {
    if (isLoading) {
      show(
          context: context,
          message: message,
          source: source,
          barrierDismissible: barrierDismissible);
    } else {
      hide();
    }
  }

  static void show({
    BuildContext? context,
    String? message,
    LoaderSource? source,
    bool barrierDismissible = false,
  }) {
    if (_isShowing) {
      if (message != null) _message?.value = message;
      return;
    }
    if (_entry != null) _removeEntry();

    OverlayState? overlay;
    if (context != null) overlay = Overlay.maybeOf(context);
    overlay ??= StateViewConfig.navigatorKey?.currentState?.overlay;
    if (overlay == null) {
      debugPrint('LoaderOverlay: no Overlay found. Pass a context or set '
          'StateViewConfig.navigatorKey.');
      return;
    }

    final src = source ?? StateViewConfig.defaultLoader;
    _isLiquid = src.type == LoaderType.liquid;
    _message = ValueNotifier<String?>(message);
    _completing = ValueNotifier<bool>(false);
    _isShowing = true;

    _entry = OverlayEntry(
      builder: (_) => _OverlayContent(
        source: src,
        message: _message!,
        completing: _completing!,
        barrierDismissible: barrierDismissible,
        onDismiss: hide,
      ),
    );
    overlay.insert(_entry!);
  }

  static void hide() {
    if (!_isShowing) return;
    _isShowing = false;
    _completing?.value = true;

    if (!_isLiquid) {
      _removeEntry();
      return;
    }
    // Let the liquid orb finish filling to 100 %.
    Future.delayed(const Duration(milliseconds: 800), () {
      if (!_isShowing) _removeEntry();
    });
  }

  static void _removeEntry() {
    try {
      _entry?.remove();
    } catch (e) {
      debugPrint('LoaderOverlay hide error: $e');
    } finally {
      _entry = null;
      _message?.dispose();
      _message = null;
      _completing?.dispose();
      _completing = null;
    }
  }
}

class _OverlayContent extends StatefulWidget {
  final LoaderSource source;
  final ValueNotifier<String?> message;
  final ValueNotifier<bool> completing;
  final bool barrierDismissible;
  final VoidCallback onDismiss;

  const _OverlayContent({
    required this.source,
    required this.message,
    required this.completing,
    required this.barrierDismissible,
    required this.onDismiss,
  });

  @override
  State<_OverlayContent> createState() => _OverlayContentState();
}

class _OverlayContentState extends State<_OverlayContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  )..forward();

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.source;
    final isLiquid = s.type == LoaderType.liquid;

    Color card;
    Color border;
    Color text;
    if (isLiquid) {
      final t = CustomLoadingTheme.resolve(
        baseTheme: s.theme,
        spinnerColor: s.spinnerColor,
        letterColor: s.letterColor,
        innerColor: s.innerColor,
        secondaryColor: s.secondaryColor,
        letter: s.letter,
      );
      card = t.backgroundColor.withValues(alpha: 0.92);
      border = t.primaryColor.withValues(alpha: 0.15);
      text = t.filledLetterColor.withValues(alpha: 0.92);
    } else {
      final cs = Theme.of(context).colorScheme;
      card = cs.surface;
      border = cs.outline.withValues(alpha: 0.15);
      text = cs.onSurface;
    }

    return FadeTransition(
      opacity: CurvedAnimation(parent: _fade, curve: Curves.easeOut),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.barrierDismissible ? widget.onDismiss : null,
        child: Material(
          color: Colors.transparent,
          child: Stack(
            children: [
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 3.5, sigmaY: 3.5),
                  child: Container(color: Colors.black.withValues(alpha: 0.38)),
                ),
              ),
              Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
                  margin: const EdgeInsets.symmetric(horizontal: 36),
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.35),
                        blurRadius: 24,
                      ),
                    ],
                  ),
                  child: ValueListenableBuilder<bool>(
                    valueListenable: widget.completing,
                    builder: (_, completing, __) =>
                        ValueListenableBuilder<String?>(
                      valueListenable: widget.message,
                      builder: (_, msg, __) => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppLoader(source: s, isCompleting: completing),
                          if (msg != null && msg.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Text(
                              msg,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: text,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Puts a blurred loader on top of [child] while [isLoading] is true.
///
/// ```dart
/// LoaderScope(isLoading: vm.busy, child: MyPage())
/// ```
class LoaderScope extends StatefulWidget {
  final bool isLoading;
  final Widget child;
  final String? message;
  final LoaderSource? source;

  const LoaderScope({
    super.key,
    required this.isLoading,
    required this.child,
    this.message,
    this.source,
  });

  @override
  State<LoaderScope> createState() => _LoaderScopeState();
}

class _LoaderScopeState extends State<LoaderScope> {
  bool _show = false;
  bool _completing = false;

  bool get _liquid =>
      (widget.source ?? StateViewConfig.defaultLoader).type ==
      LoaderType.liquid;

  @override
  void initState() {
    super.initState();
    _show = widget.isLoading;
  }

  @override
  void didUpdateWidget(covariant LoaderScope old) {
    super.didUpdateWidget(old);
    if (widget.isLoading && !old.isLoading) {
      setState(() {
        _show = true;
        _completing = false;
      });
    } else if (!widget.isLoading && old.isLoading) {
      if (!_liquid) {
        setState(() => _show = false);
        return;
      }
      setState(() => _completing = true);
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted && !widget.isLoading) {
          setState(() {
            _show = false;
            _completing = false;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_show)
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
                      child:
                          Container(color: Colors.black.withValues(alpha: 0.25)),
                    ),
                  ),
                  Center(
                    child: AppLoader(
                      source: widget.source,
                      message: widget.message,
                      isCompleting: _completing,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
