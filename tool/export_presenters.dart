// Redraws the widget pictures, resting poses and picker portraits:
//
//   flutter test tool/export_presenters.dart
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_weather/state/settings.dart';
import 'package:flutter_weather/widgets/presenter_art.dart';
import 'package:flutter_weather/widgets/presenter_rive.dart';
import 'package:rive/rive.dart' as rive;

const _catalog = 'ios/WeatherWidget/Assets.xcassets';
const _info = {'author': 'xcode', 'version': 1};

void main() {
  testWidgets('export', (tester) async {
    await tester.runAsync(() async {
      if (await rive.RiveNative.init() case rive.RiveNativeInitFailed(
        :final message,
      )) {
        fail(message);
      }
      Directory('assets').createSync(recursive: true);

      void json(String path, Object value) => File(path)
        ..createSync(recursive: true)
        ..writeAsStringSync(
          '${const JsonEncoder.withIndent('  ').convert(value)}\n',
        );

      json('$_catalog/Contents.json', {'info': _info});
      for (final who in Presenter.values) {
        final rig = who.rig;
        if (rig == null) continue;
        final file = (await rive.File.decode(
          File(rig.asset).readAsBytesSync(),
          riveFactory: rive.Factory.flutter,
        ))!;
        addTearDown(file.dispose);
        final head = switch (rig) {
          PresenterRig.nori => const Rect.fromLTWH(71, 48, 264, 264),
          PresenterRig.paige => const Rect.fromLTWH(114, 10, 296, 296),
          PresenterRig.puff => const Rect.fromLTWH(106, 25, 328, 328),
        };
        File(rig.still).writeAsBytesSync(
          await _pose(
            file,
            rig,
            Mood.calm,
            const Rect.fromLTWH(0, 0, 540, 540),
            1080,
          ),
        );
        File(rig.portrait)
            .writeAsBytesSync(await _pose(file, rig, Mood.calm, head, 248));

        for (final mood in Mood.values) {
          final name = '${who.name}-${mood.name}';
          final folder = '$_catalog/$name.imageset';
          json('$folder/Contents.json', {
            'images': [
              {'filename': '$name.png', 'idiom': 'universal', 'scale': '3x'},
            ],
            'info': _info,
          });
          final bytes = await _pose(
            file,
            rig,
            mood,
            Rect.fromLTWH(rig == PresenterRig.nori ? 35 : 30, -42, 480, 560),
            432,
          );
          File('$folder/$name.png').writeAsBytesSync(bytes);
        }
      }
    });
  });
}

/// Draw directly from the animated artboard to keep the alpha channel and
/// render at the target resolution. WidgetKit keeps the original 6:7 frame.
Future<List<int>> _pose(
  rive.File file,
  PresenterRig rig,
  Mood mood,
  Rect crop,
  int width,
) async {
  final actor = PresenterController(file, rig)..setWeather(mood);
  final frames = switch (mood) {
    Mood.calm => 1,
    Mood.happy => rig == PresenterRig.nori ? 11 : 30,
    Mood.sleepy => 88,
    Mood.rain => 36,
    Mood.alarmed => 63,
    Mood.snow => 52,
    Mood.hot => 24,
  };
  if (rig == PresenterRig.nori && mood == Mood.happy) actor.poke();
  for (var i = 0; i < frames; i++) {
    actor.stateMachine.advanceAndApply(1 / 60);
  }
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..scale(width / crop.width)
    ..translate(-crop.left, -crop.top);
  final renderer = rive.Renderer.make(canvas);
  try {
    actor.artboard.draw(renderer);
  } finally {
    renderer.dispose();
    actor.dispose();
  }
  return _encode(recorder, width, (width * crop.height / crop.width).round());
}

Future<List<int>> _encode(ui.PictureRecorder recorder, int w, int h) async {
  final picture = recorder.endRecording();
  final image = await picture.toImage(w, h);
  picture.dispose();
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes!.buffer.asUint8List();
}
