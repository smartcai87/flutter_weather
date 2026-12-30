import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_weather/state/settings.dart';
import 'package:flutter_weather/widgets/look.dart';
import 'package:flutter_weather/widgets/sky_state.dart';

import 'support.dart';

double contrast(Color text, Color back) {
  final a = Color.alphaBlend(text, back).computeLuminance() + 0.05;
  final b = back.computeLuminance() + 0.05;
  return a > b ? a / b : b / a;
}

void main() {
  test('text is readable in every presenter’s colours, day and night', () {
    for (final who in Presenter.values) {
      for (final night in [false, true]) {
        final look = Look.of(who, night: night);
        for (final (name, text, back) in [
          ('ink', look.ink, look.room),
          ('soft', look.soft, look.room),
          ('tint', look.tint, look.desk),
          ('white', Ink.strong, look.desk),
          ('dim white', Ink.soft, look.desk),
        ]) {
          expect(
            contrast(text, back),
            greaterThanOrEqualTo(4.5),
            reason: '$name, ${who.name}, night: $night',
          );
        }
      }
    }
  });

  test('the sun is up between sunrise and sunset only', () {
    final f = Weather().at(Weather.noon);
    double height(int hour) =>
        SkyState.sunAt(f, Weather.midnight.add(Duration(hours: hour))).$1;
    expect(height(13), closeTo(1, 0.01));
    expect(height(6), closeTo(0, 0.01));
    expect(height(1), closeTo(-1, 0.01));
    expect(height(23), lessThan(0));
  });
}
