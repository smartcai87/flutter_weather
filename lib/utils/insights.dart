import 'dart:math' as math;

import '../models/forecast.dart';
import 'conditions.dart';

/// The small judgements the app makes for you. All pure functions of a
/// [Forecast] and a clock, so every one of them can be tested.

enum RainKind { startsIn, stopsIn, easesIn, laterAt }

class RainOutlook {
  const RainOutlook(this.kind, {this.minutes = 0, this.at, this.snow = false});

  final RainKind kind;
  final int minutes;
  final DateTime? at;
  final bool snow;
}

const _wet = 0.1; // mm in 15 minutes or an hour; less is a damp windscreen.
const _dry = 0.02; // Below this it has really stopped; above, it drizzles on.

/// Null when nothing worth mentioning falls in the next 12 hours.
RainOutlook? rainOutlook(Forecast f, DateTime now) {
  bool snowAt(DateTime t) => Condition.of(f.at(t).code).isSnow;

  final soon = f.quarters
      .where((q) => q.time.add(const Duration(minutes: 15)).isAfter(now))
      .toList();
  if (soon.isNotEmpty) {
    final rainNow = soon.first.precip;
    int minutes(int i) =>
        math.max(5, (soon[i].time.difference(now).inMinutes / 5).round() * 5);

    // The live reading can be a shower ahead of the forecast. Then it is
    // raining, and the news is when it stops.
    if (rainNow < _dry && !Condition.of(f.now(now).code).isWet) {
      // One damp quarter that hardly any model believes in is not news: it
      // has to add up to something within the hour, or be reasonably likely.
      bool real(int i) =>
          soon.skip(i).take(4).fold(0.0, (sum, q) => sum + q.precip) >= 0.3 ||
          f.at(soon[i].time).precipChance >= 30;
      var start = soon.indexWhere((q) => q.precip >= _wet);
      while (start >= 0 && !real(start)) {
        start = soon.indexWhere((q) => q.precip >= _wet, start + 1);
      }
      if (start > 0) {
        return RainOutlook(
          RainKind.startsIn,
          minutes: minutes(start),
          snow: snowAt(soon[start].time),
        );
      }
    } else {
      // A gap between two showers is not the end: it has to last an hour.
      int hourBelow(double limit) {
        for (var i = 1; i + 4 <= soon.length; i++) {
          if (soon.skip(i).take(4).every((q) => q.precip < limit)) return i;
        }
        return -1;
      }

      final stop = hourBelow(_dry);
      if (stop > 0) {
        return RainOutlook(
          RainKind.stopsIn,
          minutes: minutes(stop),
          snow: snowAt(now),
        );
      }
      final ease = rainNow >= _wet
          ? hourBelow(math.min(_wet, rainNow / 2))
          : -1;
      if (ease > 0) {
        return RainOutlook(
          RainKind.easesIn,
          minutes: minutes(ease),
          snow: snowAt(now),
        );
      }
      return null; // It goes on; the condition says so.
    }
  }

  final horizon = now.add(const Duration(hours: 12));
  for (final h in f.hours) {
    if (!h.time.isAfter(now)) continue;
    if (h.time.isAfter(horizon)) break;
    if (h.precip >= _wet && h.precipChance >= 50) {
      return RainOutlook(RainKind.laterAt, at: h.time, snow: snowAt(h.time));
    }
  }
  return null;
}

/// Degrees Celsius warmer (+) or colder (-) than 24 hours before [now].
double? changeSinceYesterday(Forecast f, DateTime now) {
  final then = now.subtract(const Duration(hours: 24));
  if (then.isBefore(f.hours.first.time) || now.isAfter(f.hours.last.time)) {
    return null;
  }
  return f.now(now).temp - f.at(then).temp;
}

enum Outfit { heavyCoat, winterCoat, coat, jacket, layers, tshirt, breezy }

class Wear {
  const Wear(this.outfit, {this.umbrella = false, this.sunscreen = false});

  final Outfit outfit;
  final bool umbrella;
  final bool sunscreen;
}

/// Dresses you for the coldest it will feel in the next eight hours.
Wear whatToWear(Forecast f, DateTime now) {
  final ahead = f.hoursFrom(now, 9);
  final hours = ahead.isEmpty ? [f.now(now)] : ahead;
  final feels = hours.map((h) => h.feels).reduce(math.min);
  final snowy = hours.any((h) => Condition.of(h.code).isSnow);
  return Wear(
    switch (feels) {
      < -10 => Outfit.heavyCoat,
      < 0 => Outfit.winterCoat,
      < 8 => Outfit.coat,
      < 15 => Outfit.jacket,
      < 21 => Outfit.layers,
      < 27 => Outfit.tshirt,
      _ => Outfit.breezy,
    },
    umbrella:
        !snowy &&
        // The next two hours are known by the quarter hour, so they count
        // even if the hourly numbers haven't caught up.
        (hours.any((h) => h.precipChance >= 50 && h.precip >= _wet) ||
            rainOutlook(f, now)?.kind == RainKind.startsIn),
    sunscreen: hours.any((h) => h.uv >= 6),
  );
}

class OutsideWindow {
  const OutsideWindow(this.start, this.end, {required this.tomorrow});

  final DateTime start;
  final DateTime end;
  final bool tomorrow;
}

/// The nicest two daylight hours left today, or tomorrow's once today is
/// nearly dark. Null when none of them is dry.
OutsideWindow? bestTimeOutside(Forecast f, DateTime now) {
  final index = f.dayIndex(now);
  for (var d = index; d < math.min(index + 2, f.days.length); d++) {
    final day = f.days[d];
    final end = day.start.add(const Duration(hours: 24));
    final light = [
      for (final h in f.hours)
        if (h.time.isAfter(now) &&
            !h.time.isBefore(day.start) &&
            h.time.isBefore(end) &&
            (!day.hasSunCycle ||
                (h.time.isAfter(day.sunrise) &&
                    !h.time.add(const Duration(hours: 1)).isAfter(day.sunset))))
          h,
    ];
    if (light.length < 2) continue;

    Moment? best;
    var bestScore = double.negativeInfinity;
    for (var i = 0; i + 1 < light.length; i++) {
      final pair = [light[i], light[i + 1]];
      if (pair.any((h) => h.precipChance >= 60 && h.precip >= _wet)) continue;
      final score = pair.map(_comfort).reduce((a, b) => a + b);
      if (score > bestScore) {
        bestScore = score;
        best = light[i];
      }
    }
    if (best == null) return null;
    return OutsideWindow(
      best.time,
      best.time.add(const Duration(hours: 2)),
      tomorrow: d > index,
    );
  }
  return null;
}

double _comfort(Moment h) =>
    -(h.feels - 20).abs() -
    h.precipChance * 0.15 -
    h.precip * 5 -
    math.max(0, h.wind - 20) * 0.3 -
    math.max(0, h.uv - 6) * 2;
