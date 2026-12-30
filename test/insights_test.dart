import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_weather/utils/insights.dart';

import 'support.dart';

void main() {
  final noon = Weather.noon;
  const today = 24; // Index of today's midnight in Weather's hours.

  group('rain', () {
    test('dry means silence', () {
      expect(
        rainOutlook(Weather(rain: List.filled(12, 0)).at(noon), noon),
        isNull,
      );
    });

    test('starting soon, in minutes', () {
      final f = Weather(rain: [0, 0, 0, 0.4, 0.6, 0.2]).at(noon);
      final r = rainOutlook(f, noon)!;
      expect((r.kind, r.minutes, r.snow), (RainKind.startsIn, 45, false));
    });

    test('one unlikely drop is not news, a likely one is', () {
      const drop = [0.0, 0.0, 0.1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0];
      final f = Weather(rain: drop).at(noon);
      expect(rainOutlook(f, noon), isNull);
      expect(whatToWear(f, noon).umbrella, isFalse);
      final likely = Weather(
        rain: drop,
        change: (_, m) => edit(m, chance: 40),
      ).at(noon);
      expect(rainOutlook(likely, noon)!.kind, RainKind.startsIn);
      // A stray drop does not hide the real thing behind it.
      final both = [0.0, 0.1, 0.0, 0.0, 0.0, 0.0, 0.5, 0.6, 0.4];
      expect(rainOutlook(Weather(rain: both).at(noon), noon)!.minutes, 90);
    });

    test('while it rains, the news is the end and not the next shower', () {
      final f = Weather(
        rain: [0, 0, 0, 0, 0, 0, 0, 0, 0.5, 0.6, 0.4],
        change: (i, m) => i == today + 12 ? edit(m, code: 61) : m,
      ).at(noon);
      final r = rainOutlook(f, noon)!;
      expect((r.kind, r.minutes), (RainKind.stopsIn, 15));
    });

    test('stopping soon', () {
      final r = rainOutlook(Weather(rain: [1, 1, 0, 0, 0, 0]).at(noon), noon)!;
      expect((r.kind, r.minutes), (RainKind.stopsIn, 30));
    });

    test('drizzle that goes on is easing, not stopping', () {
      final rain = [0.52, 0.52, 0.52, ...List.filled(9, 0.08)];
      final r = rainOutlook(Weather(rain: rain).at(noon), noon)!;
      expect((r.kind, r.minutes), (RainKind.easesIn, 45));
    });

    test('a gap between showers is not the end', () {
      final f = Weather(rain: [1, 0, 0, 1, 1, 1, 1, 1, 1]).at(noon);
      expect(rainOutlook(f, noon), isNull);
    });

    test('heavier rain does not "start" while it drizzles', () {
      final f = Weather(rain: [0.08, 0.08, 0.3, 0.3, 0.3, 0.3]).at(noon);
      expect(rainOutlook(f, noon), isNull);
    });

    test('later today, from the hourly forecast', () {
      final f = Weather(
        rain: List.filled(12, 0),
        change: (i, m) =>
            i == today + 17 ? edit(m, precip: 2, chance: 80, code: 61) : m,
      ).at(noon);
      final r = rainOutlook(f, noon)!;
      expect(r.kind, RainKind.laterAt);
      expect(r.at, noon.add(const Duration(hours: 5)));
    });

    test('unlikely rain is not announced', () {
      final f = Weather(
        change: (i, m) => i == today + 17 ? edit(m, precip: 2, chance: 20) : m,
      ).at(noon);
      expect(rainOutlook(f, noon), isNull);
    });

    test('snow is called snow', () {
      final f = Weather(
        rain: [0, 0, 0, 0, 0.5], // From one o'clock.
        change: (i, m) => edit(m, temp: -2, code: i > today + 12 ? 73 : 3),
      ).at(noon);
      final r = rainOutlook(f, noon)!;
      expect((r.kind, r.snow), (RainKind.startsIn, true));
    });
  });

  test('compares with the same hour yesterday', () {
    final f = Weather(
      change: (i, m) => i >= today ? edit(m, temp: m.temp + 4) : m,
    ).at(noon);
    expect(changeSinceYesterday(f, noon), closeTo(4, 0.001));
  });

  test('dresses for the coldest of the next eight hours', () {
    Outfit outfit(double feels) => whatToWear(
      Weather(change: (i, m) => edit(m, feels: feels)).at(noon),
      noon,
    ).outfit;
    expect(outfit(-15), Outfit.heavyCoat);
    expect(outfit(-3), Outfit.winterCoat);
    expect(outfit(5), Outfit.coat);
    expect(outfit(12), Outfit.jacket);
    expect(outfit(18), Outfit.layers);
    expect(outfit(24), Outfit.tshirt);
    expect(outfit(31), Outfit.breezy);
  });

  test('an umbrella for rain, not for snow', () {
    Wear wear(int code) => whatToWear(
      Weather(change: (i, m) => edit(m, precip: 1, chance: 90, code: code))
          .at(noon),
      noon,
    );
    expect(wear(61).umbrella, isTrue);
    expect(wear(73).umbrella, isFalse);
  });

  group('time outside', () {
    test('is in daylight and still ahead', () {
      final w = bestTimeOutside(Weather().at(noon), noon)!;
      expect(w.tomorrow, isFalse);
      expect(w.start.isAfter(noon), isTrue);
      expect(
        w.end.isAfter(Weather.midnight.add(const Duration(hours: 20))),
        isFalse,
      );
    });

    test('avoids the rain', () {
      final f = Weather(
        change: (i, m) => i != today + 17 && i != today + 18
            ? edit(m, precip: 2, chance: 90, code: 63)
            : m,
      ).at(noon);
      expect(
        bestTimeOutside(f, noon)!.start,
        noon.add(const Duration(hours: 5)),
      );
    });

    test('moves to tomorrow after dark', () {
      final night = Weather.midnight.add(const Duration(hours: 21));
      expect(bestTimeOutside(Weather().at(night), night)!.tomorrow, isTrue);
    });

    test('admits a washout', () {
      final f = Weather(change: (i, m) => edit(m, precip: 3, chance: 95))
          .at(noon);
      expect(bestTimeOutside(f, noon), isNull);
    });
  });
}
