import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';

import '../state_view_config.dart';
import 'loader_source.dart';
import 'orb/orb_loader.dart';
import 'spinners/spinner_loader.dart';

/// The custom loader widget. Draws whatever [LoaderSource] describes.
///
/// ```dart
/// AppLoader(source: LoaderSource.spinner(SpinnerType.dotsOrbit))
/// ```
class AppLoader extends StatelessWidget {
  /// Falls back to [StateViewConfig.defaultLoader].
  final LoaderSource? source;
  final double size;
  final String? message;
  final TextStyle? messageStyle;

  /// Used by the orb loaders to animate to 100 %.
  final bool isCompleting;

  const AppLoader({
    super.key,
    this.source,
    this.size = 80,
    this.message,
    this.messageStyle,
    this.isCompleting = false,
  });

  @override
  Widget build(BuildContext context) {
    final s = source ?? StateViewConfig.defaultLoader;

    if (s.isOrb) {
      return OrbLoader(
        style: s.type == LoaderType.watch ? OrbStyle.clock : OrbStyle.water,
        isLoading: true,
        isCompleting: isCompleting,
        size: size,
        theme: s.theme,
        spinnerColor: s.spinnerColor,
        letterColor: s.letterColor,
        innerColor: s.innerColor,
        secondaryColor: s.secondaryColor,
        letter: s.letter,
        speed: s.speed,
        message: message,
        messageStyle: messageStyle,
      );
    }

    Widget visual;
    switch (s.type) {
      case LoaderType.spinner:
        visual = SpinnerLoader(
          type: s.spinnerType!,
          size: size,
          color: s.spinnerColor,
          secondaryColor: s.secondaryColor,
          speed: s.speed,
          duration: s.duration,
          dotCount: s.dotCount,
        );
        break;
      case LoaderType.lottie:
        visual = s.asset != null
            ? Lottie.asset(s.asset!,
                width: size, height: size, repeat: s.repeat, fit: s.fit)
            : Lottie.network(s.url!,
                width: size, height: size, repeat: s.repeat, fit: s.fit);
        break;
      case LoaderType.svg:
        final filter = s.tint == null
            ? null
            : ColorFilter.mode(s.tint!, BlendMode.srcIn);
        visual = s.asset != null
            ? SvgPicture.asset(s.asset!,
                width: size, height: size, fit: s.fit, colorFilter: filter)
            : SvgPicture.network(s.url!,
                width: size, height: size, fit: s.fit, colorFilter: filter);
        break;
      case LoaderType.image:
        visual = s.asset != null
            ? Image.asset(s.asset!, width: size, height: size, fit: s.fit)
            : Image.network(s.url!, width: size, height: size, fit: s.fit);
        break;
      case LoaderType.widget:
        visual = SizedBox(width: size, height: size, child: s.child);
        break;
      case LoaderType.liquid:
      case LoaderType.watch:
        visual = const SizedBox.shrink();
        break;
    }

    if (s.spin) visual = _Spin(child: visual);

    if (message == null || message!.isEmpty) return Center(child: visual);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          visual,
          const SizedBox(height: 12),
          Text(
            message!,
            textAlign: TextAlign.center,
            style: messageStyle ??
                Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _Spin extends StatefulWidget {
  final Widget child;
  const _Spin({required this.child});

  @override
  State<_Spin> createState() => _SpinState();
}

class _SpinState extends State<_Spin> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RotationTransition(turns: _c, child: widget.child);
}
