// Redraws the widgets' pictures from the code in lib/widgets/presenter_art.dart:
//
//   flutter test tool/export_presenters.dart
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_weather/state/settings.dart';
import 'package:flutter_weather/widgets/presenter_art.dart';

const _catalog = 'ios/WeatherWidget/Assets.xcassets';
const _info = {'author': 'xcode', 'version': 1};

void main() {
  testWidgets('export', (tester) async {
    await tester.runAsync(() async {
      void json(String path, Object value) => File(path)
        ..createSync(recursive: true)
        ..writeAsStringSync(
          '${const JsonEncoder.withIndent('  ').convert(value)}\n',
        );

      json('$_catalog/Contents.json', {'info': _info});
      for (final who in Presenter.values) {
        if (who == Presenter.none) continue;
        for (final mood in Mood.values) {
          final name = '${who.name}-${mood.name}';
          final folder = '$_catalog/$name.imageset';
          json('$folder/Contents.json', {
            'images': [
              {'filename': '$name.png', 'idiom': 'universal', 'scale': '3x'},
            ],
            'info': _info,
          });
          File('$folder/$name.png')
              .writeAsBytesSync(await _png(who, mood, scale: 1.8));
        }
      }
    });
  });
}

Future<List<int>> _png(
  Presenter who,
  Mood mood, {
  required double scale,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..scale(scale)
    ..translate(0, -PresenterArt.top);
  PresenterArt.paint(canvas, who, mood: mood);
  final image = await recorder.endRecording().toImage(
    (PresenterArt.width * scale).round(),
    (PresenterArt.height * scale).round(),
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  return bytes!.buffer.asUint8List();
}
