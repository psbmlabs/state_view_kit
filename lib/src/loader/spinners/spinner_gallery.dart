import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_loader.dart';
import '../loader_source.dart';
import 'spinner_loader.dart';
import 'spinner_type.dart';

/// A scrollable preview of every loader. Tap a tile to copy its code.
/// Tiles are built lazily, so only the visible ones animate.
///
/// ```dart
/// Scaffold(body: SpinnerGallery(color: Colors.deepPurple))
/// ```
class SpinnerGallery extends StatelessWidget {
  final Color? color;
  final ValueChanged<SpinnerType>? onSelected;
  final bool showOrbs;
  final int crossAxisCount;

  /// Speed multiplier for all previews (see [SpinnerLoader.speed]).
  final double? speed;

  const SpinnerGallery({
    super.key,
    this.color,
    this.onSelected,
    this.showOrbs = true,
    this.crossAxisCount = 3,
    this.speed,
  });

  static const _families = [
    'Dots',
    'Rings',
    'Bars',
    'Shapes',
    'Gears',
    'Special',
    'Fun',
  ];

  SliverGridDelegate get _delegate => SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      );

  @override
  Widget build(BuildContext context) {
    final total = SpinnerType.values.length + (showOrbs ? 2 : 0);
    final slivers = <Widget>[
      _header(context, '$total loaders - tap a tile to copy its code'),
    ];

    if (showOrbs) {
      slivers.add(_header(context, 'Orbs (2)'));
      slivers.add(SliverGrid(
        gridDelegate: _delegate,
        delegate: SliverChildListDelegate([
          _Tile(
            label: 'LoaderSource.liquid',
            code: "LoaderSource.liquid(letter: 'PB')",
            child: AppLoader(
                source: LoaderSource.liquid(letter: 'PB', spinnerColor: color),
                size: 58),
          ),
          _Tile(
            label: 'LoaderSource.watch',
            code: "LoaderSource.watch(letter: 'PB')",
            child: AppLoader(
                source: LoaderSource.watch(letter: 'PB', spinnerColor: color),
                size: 58),
          ),
        ]),
      ));
    }

    for (final f in _families) {
      final types = SpinnerType.values.where((t) => t.family == f).toList();
      if (types.isEmpty) continue;
      slivers.add(_header(context, '$f (${types.length})'));
      slivers.add(SliverGrid(
        gridDelegate: _delegate,
        delegate: SliverChildBuilderDelegate(
          (context, i) {
            final t = types[i];
            return _Tile(
              label: t.name,
              code: 'LoaderSource.spinner(SpinnerType.${t.name})',
              onTap: onSelected == null ? null : () => onSelected!(t),
              child: SpinnerLoader(type: t, size: 54, color: color, speed: speed),
            );
          },
          childCount: types.length,
        ),
      ));
    }

    return CustomScrollView(
      slivers: [
        for (final w in slivers)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            sliver: w is SliverGrid || w is SliverToBoxAdapter
                ? w
                : SliverToBoxAdapter(child: w),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  Widget _header(BuildContext context, String text) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
          child: Text(
            text,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
      );
}

class _Tile extends StatelessWidget {
  final String label;
  final String code;
  final Widget child;
  final VoidCallback? onTap;

  const _Tile({
    required this.label,
    required this.code,
    required this.child,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Clipboard.setData(ClipboardData(text: code));
          ScaffoldMessenger.maybeOf(context)
            ?..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(
              content: Text('Copied: $code'),
              duration: const Duration(seconds: 2),
            ));
          onTap?.call();
        },
        child: Column(
          children: [
            Expanded(child: Center(child: child)),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
