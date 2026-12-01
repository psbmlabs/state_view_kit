// Renders every loader of state_view_kit frame by frame into PNG files.
// Then tool/make_gif.ps1 (Windows) or tool/make_gif.sh turns them into a GIF.
//
// Run from the package root:
//   flutter test tool/export_gif_test.dart
//
// Options (all optional):
//   flutter test tool/export_gif_test.dart \
//     --dart-define=FPS=20 --dart-define=SECONDS=4 \
//     --dart-define=COLS=12 --dart-define=TILE=100 --dart-define=SCALE=1 \
//     --dart-define=OUT=build/gif_frames
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:state_view_kit/state_view_kit.dart';

const int _fps = int.fromEnvironment('FPS', defaultValue: 20);
const int _seconds = int.fromEnvironment('SECONDS', defaultValue: 4);
const int _cols = int.fromEnvironment('COLS', defaultValue: 12);
const int _tile = int.fromEnvironment('TILE', defaultValue: 100);
const int _scale = int.fromEnvironment('SCALE', defaultValue: 1);
const String _out = String.fromEnvironment('OUT', defaultValue: 'build/gif_frames');

const Map<String, Color> _familyColor = {
  'Dots': Color(0xFF6C5CE7),
  'Rings': Color(0xFF0984E3),
  'Bars': Color(0xFF00A8A8),
  'Shapes': Color(0xFFE17055),
  'Gears': Color(0xFFD63384),
  'Special': Color(0xFFD63031),
  'Fun': Color(0xFF2E9E5B),
};

Future<void> _loadFont() async {
  // flutter_test draws text with a block font unless a real font is loaded.
  try {
    final root = Platform.environment['FLUTTER_ROOT'];
    if (root == null) return;
    final file = File('$root/bin/cache/artifacts/material_fonts/Roboto-Medium.ttf');
    if (!file.existsSync()) return;
    final loader = FontLoader('Roboto')
      ..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
    await loader.load();
  } catch (_) {}
}

Widget _cell(String label, Color color, Widget child) {
  return Container(
    margin: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0xFFE6E8EE)),
    ),
    child: Column(
      children: [
        Expanded(child: Center(child: child)),
        Padding(
          padding: const EdgeInsets.only(bottom: 6, left: 2, right: 2),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Roboto',
              fontSize: _tile * 0.085,
              color: Color(0xFF444B5A),
            ),
          ),
        ),
      ],
    ),
  );
}

void main() {
  testWidgets(
    'export loader frames',
    (tester) async {
      await _loadFont();

      final cells = <Widget>[
        _cell('liquid', _familyColor['Dots']!,
            AppLoader(source: LoaderSource.liquid(letter: 'PB', spinnerColor: _familyColor['Dots']), size: _tile * 0.52)),
        _cell('watch', _familyColor['Rings']!,
            AppLoader(source: LoaderSource.watch(letter: 'PB', spinnerColor: _familyColor['Rings']), size: _tile * 0.52)),
        for (final t in SpinnerType.values)
          _cell(
            t.name,
            _familyColor[t.family]!,
            SpinnerLoader(type: t, size: _tile * 0.52, color: _familyColor[t.family]),
          ),
      ];

      final rows = (cells.length / _cols).ceil();
      const header = 56.0;
      final width = (_cols * _tile).toDouble();
      final height = rows * _tile + header;

      tester.view.physicalSize = Size(width * _scale, height * _scale);
      tester.view.devicePixelRatio = _scale.toDouble();
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(useMaterial3: true, fontFamily: 'Roboto'),
          home: Scaffold(
            backgroundColor: const Color(0xFFF6F7FB),
            body: RepaintBoundary(
              key: key,
              child: Container(
                color: const Color(0xFFF6F7FB),
                child: Column(
                  children: [
                    SizedBox(
                      height: header,
                      child: Center(
                        child: Text(
                          'state_view_kit  -  ${cells.length} loaders',
                          style: const TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF2D3142),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GridView.count(
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        crossAxisCount: _cols,
                        children: cells,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      final dir = Directory(_out)..createSync(recursive: true);
      for (final f in dir.listSync().whereType<File>()) {
        if (f.path.endsWith('.png')) f.deleteSync();
      }

      const frames = _fps * _seconds;
      final step = Duration(microseconds: (1000000 / _fps).round());
      for (int i = 0; i < frames; i++) {
        await tester.pump(step);
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject() as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: _scale.toDouble());
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          File('${dir.path}/frame_${i.toString().padLeft(4, '0')}.png')
              .writeAsBytesSync(data!.buffer.asUint8List());
        });
      }
      // ignore: avoid_print
      print('Wrote $frames frames to ${dir.path}');
    },
    timeout: const Timeout(Duration(minutes: 15)),
  );
}
