import 'dart:math' as math;

import 'package:flutter/animation.dart';

import '../models/forecast.dart';
import '../utils/conditions.dart';

/// Where the sun is and what is in front of it. Every field is a number, so
/// any two skies can be blended: that is what makes dragging through a day
/// feel like time passing instead of slides.
class SkyState {
  const SkyState({
    this.sunHeight = 0.6,
    this.sunPath = 0.5,
    this.clouds = 0.2,
    this.rain = 0,
    this.snow = 0,
  });

  /// 1 is noon, 0 the horizon, -1 the middle of the night.
  final double sunHeight;

  /// 0 at sunrise, 1 at sunset (or the same for the moon, dusk to dawn).
  final double sunPath;
  final double clouds;
  final double rain;
  final double snow;

  bool get isMoving => rain > 0.02 || snow > 0.02;

  factory SkyState.of(Forecast f, Moment m) {
    final (height, path) = sunAt(f, m.time);
    final c = Condition.of(m.code);
    return SkyState(
      sunHeight: height,
      sunPath: path,
      clouds: switch (c) {
        Condition.clear => m.code == 0 ? 0 : 0.15,
        Condition.partlyCloudy => 0.45,
        Condition.cloudy || Condition.fog => 0.85,
        _ => 1,
      },
      rain: switch (c) {
        Condition.drizzle => 0.3,
        Condition.rain || Condition.freezingRain => 0.6,
        Condition.heavyRain || Condition.thunder => 1,
        _ => 0,
      },
      snow: switch (c) {
        Condition.snow => 0.5,
        Condition.heavySnow => 1,
        _ => 0,
      },
    );
  }

  /// Height and path of the sun, from the day's sunrise and sunset.
  static (double, double) sunAt(Forecast f, DateTime t) {
    final i = f.dayIndex(t);
    final day = f.days[i];
    if (!day.hasSunCycle) {
      // Polar day or night: the UV index knows which.
      return (day.uvMax > 0.3 ? 0.35 : -0.6, 0.5);
    }
    double part(DateTime a, DateTime b) =>
        (t.difference(a).inSeconds / math.max(1, b.difference(a).inSeconds))
            .clamp(0.0, 1.0);

    if (!t.isBefore(day.sunrise) && !t.isAfter(day.sunset)) {
      final p = part(day.sunrise, day.sunset);
      return (math.sin(p * math.pi), p);
    }
    const wholeDay = Duration(hours: 24);
    final before = t.isBefore(day.sunrise);
    final dusk = before ? day.sunset.subtract(wholeDay) : day.sunset;
    final dawn = before ? day.sunrise : day.sunrise.add(wholeDay);
    final p = part(dusk, dawn);
    return (-math.sin(p * math.pi), p);
  }

  static SkyState lerp(SkyState a, SkyState b, double t) {
    double mix(double x, double y) => x + (y - x) * t;
    return SkyState(
      sunHeight: mix(a.sunHeight, b.sunHeight),
      sunPath: mix(a.sunPath, b.sunPath),
      clouds: mix(a.clouds, b.clouds),
      rain: mix(a.rain, b.rain),
      snow: mix(a.snow, b.snow),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SkyState &&
      other.sunHeight == sunHeight &&
      other.sunPath == sunPath &&
      other.clouds == clouds &&
      other.rain == rain &&
      other.snow == snow;

  @override
  int get hashCode => Object.hash(sunHeight, sunPath, clouds, rain, snow);
}

class SkyTween extends Tween<SkyState> {
  SkyTween({super.begin, super.end});

  @override
  SkyState lerp(double t) => SkyState.lerp(begin!, end!, t);
}
