import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_loader.dart';
import '../loader_source.dart';
import 'spinner_loader.dart';
import 'spinner_type.dart';

/// A scrollable preview of every loader. Tap a tile to copy its code.
///
/// ```dart
/// Scaffold(body: SpinnerGallery(color: Colors.deepPurple))
/// ```
class SpinnerGallery extends StatelessWidget {
  final Color? color;
  final ValueChanged<SpinnerType>? onSelected;
  final bool showOrbs;
  final int crossAxisCount;

  const SpinnerGallery({
    super.key,
    this.color,
    this.onSelected,
    this.showOrbs = true,
    this.crossAxisCount = 3,
  });

  static const _families = ['Dots', 'Rings', 'Bars', 'Shapes', 'Special', 'Fun'];

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];

    if (showOrbs) {
      children.add(_header(context, 'Orbs (2)'));
      children.add(_grid([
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
      ]));
    }

    for (final f in _families) {
      final types = SpinnerType.values.where((t) => t.family == f).toList();
      children.add(_header(context, '$f (${types.length})'));
      children.add(_grid([
        for (final t in types)
          _Tile(
            label: t.name,
            code: 'LoaderSource.spinner(SpinnerType.${t.name})',
            onTap: onSelected == null ? null : () => onSelected!(t),
            child: SpinnerLoader(type: t, size: 54, color: color),
          ),
      ]));
    }

    return ListView(padding: const EdgeInsets.all(12), children: children);
  }

  Widget _header(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
        child: Text(
          text,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
      );

  Widget _grid(List<Widget> tiles) => GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        children: tiles,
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
