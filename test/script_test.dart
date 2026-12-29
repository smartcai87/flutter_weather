import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_weather/l10n/app_localizations.dart';
import 'package:flutter_weather/models/forecast.dart';
import 'package:flutter_weather/state/settings.dart';
import 'package:flutter_weather/utils/fmt.dart';
import 'package:flutter_weather/utils/script.dart';
import 'package:flutter_weather/widgets/presenter_art.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'support.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  Script script(
    Presenter who,
    Forecast f, {
    String language = 'en',
    DateTime? now,
  }) => Script(
    l: lookupAppLocalizations(Locale(language)),
    fmt: Fmt(const Settings(), language, systemUses24Hours: true),
    presenter: who,
    forecast: f,
    now: now ?? Weather.noon,
  );

  final situations = <String, Forecast>{
    'clear': Weather().at(Weather.noon),
    for (final (name, code) in [
      ('cloudy', 3),
      ('fog', 45),
      ('drizzle', 51),
      ('rain', 63),
      ('snow', 73),
      ('thunder', 95),
    ])
      name: Weather(change: (_, m) => edit(m, code: code)).at(Weather.noon),
    'rain soon': Weather(rain: [0, 0, 0.6, 0.6, 0.6, 0, 0, 0, 0, 0])
        .at(Weather.noon),
    'rain stopping': Weather(rain: [0.6, 0.6, 0, 0, 0, 0, 0, 0])
        .at(Weather.noon),
    'rain easing': Weather(rain: [0.6, 0.6, 0.05, 0.05, 0.05, 0.05, 0.05])
        .at(Weather.noon),
    'rain later': Weather(
      change: (i, m) =>
          i == 24 + 18 ? edit(m, precip: 1, chance: 80, code: 61) : m,
    ).at(Weather.noon),
  };

  for (final language in ['en', 'zh']) {
    test('everyone has their own words for everything ($language)', () {
      for (final MapEntry(key: name, value: f) in situations.entries) {
        final lines = {
          for (final who in Presenter.values)
            script(who, f, language: language).today(),
        };
        expect(lines, hasLength(Presenter.values.length), reason: name);
        for (final line in lines) {
          expect(
            line,
            isNot(matches(RegExp(r'[{}]|null|  |。。|\.\.'))),
            reason: name,
          );
        }
      }
    });
  }

  test('whoever is speaking, the numbers are the same', () {
    Set<String> digits(String s) => {
      for (final m in RegExp(r'\d+').allMatches(s)) m[0]!,
    };
    for (final language in ['en', 'zh']) {
      for (final MapEntry(key: name, value: f) in situations.entries) {
        final plain = digits(
          script(Presenter.none, f, language: language).today(),
        );
        for (final who in [Presenter.nori, Presenter.paige, Presenter.puff]) {
          final said = digits(script(who, f, language: language).today());
          // "The next 12 hours" is a phrase, not a reading.
          expect(
            said.difference({'12'}),
            plain.difference({'12'}),
            reason: '$name, ${who.name}',
          );
        }
      }
    }
  });

  test('says when, and what to bring', () {
    expect(
      script(Presenter.nori, situations['rain soon']!).today(),
      startsWith('Rain in about 30 min…'),
    );
    expect(
      script(Presenter.puff, situations['rain soon']!, language: 'zh').today(),
      allOf(contains('30 分钟'), contains('拿好伞')),
    );
    expect(
      script(Presenter.paige, situations['rain later']!).today(),
      contains('around 18:00'),
    );
  });

  test('looking ahead reads well in both languages', () {
    final f = Weather().at(Weather.noon);
    final at = Weather.noon.add(const Duration(hours: 2, minutes: 14));
    expect(script(Presenter.puff, f, language: 'zh').at(at), '14:14 会是晴，23°！');
    expect(script(Presenter.paige, f).at(at), 'At 14:14, expect clear, 23°.');
  });

  test('a thunderstorm comes without fashion advice', () {
    for (final who in Presenter.values) {
      final s = script(who, situations['thunder']!);
      expect(s.today(), s.l.sayThunder(who.name));
    }
  });

  test('a clear night is not a sunny day', () {
    final night = Weather.midnight.add(const Duration(hours: 23));
    final line = script(
      Presenter.nori,
      Weather().at(night),
      now: night,
    ).today();
    expect(line, contains('night'));
    expect(line, isNot(contains('sunny')));
  });

  test('moods follow the weather', () {
    final m = Weather().at(Weather.noon).now(Weather.noon);
    Mood mood(Moment m, {double sun = 0.8, int hour = 12}) =>
        Mood.of(m, sunHeight: sun, hour: hour);
    expect(mood(m), Mood.happy);
    expect(mood(m, sun: -0.8, hour: 23), Mood.sleepy);
    expect(mood(m, sun: -0.8, hour: 18), Mood.happy); // Dark, but not late.
    expect(mood(m, sun: 0.1, hour: 5), Mood.happy); // Early, but light.
    expect(mood(edit(m, code: 3)), Mood.calm);
    expect(mood(edit(m, code: 63)), Mood.rain);
    expect(mood(edit(m, code: 73), sun: -0.8, hour: 23), Mood.snow);
    expect(mood(edit(m, code: 95)), Mood.alarmed);
    expect(mood(edit(m, feels: 34)), Mood.hot);
  });

  test('the widget has a picture and a line for everyone', () {
    final strings =
        (jsonDecode(
              File('ios/WeatherWidget/Localizable.xcstrings')
                  .readAsStringSync(),
            ) as Map<String, dynamic>)['strings']
            as Map<String, dynamic>;
    final topics =
        RegExp(r'return "(\w+)"')
            .allMatches(
              File('ios/WeatherWidget/Forecast.swift')
                  .readAsStringSync()
                  .split('var topic: String')[1]
                  .split('enum Sky')[0],
            )
            .map((m) => m[1]!)
            .toSet()
          ..addAll(['snowSoon', 'rainSoon', 'clear', 'clearNight']);
    expect(topics.length, greaterThanOrEqualTo(9));
    for (final who in Presenter.values) {
      for (final topic in topics) {
        final all =
            (strings['say.${who.name}.$topic']
                    as Map<String, dynamic>)['localizations']
                as Map<String, dynamic>;
        expect(all.keys, containsAll(['en', 'zh-Hans']));
        for (final said in all.values) {
          final text = ((said as Map)['stringUnit'] as Map)['value'] as String;
          expect(text.contains('%@'), topic.endsWith('Soon'), reason: text);
        }
      }
      if (who == Presenter.none) continue;
      for (final mood in Mood.values) {
        final name = '${who.name}-${mood.name}';
        expect(
          File('ios/WeatherWidget/Assets.xcassets/$name.imageset/$name.png')
              .existsSync(),
          isTrue,
          reason: name,
        );
      }
    }
  });

  test('everyone has three different answers to a poke', () {
    for (final language in ['en', 'zh']) {
      final l = lookupAppLocalizations(Locale(language));
      final all = {
        for (final who in Presenter.values)
          if (who != Presenter.none)
            for (var i = 0; i < 3; i++) who.poked(l, i),
      };
      expect(all, hasLength(9), reason: language);
      expect(all, isNot(contains('')));
      expect(Presenter.puff.poked(l, 3), Presenter.puff.poked(l, 0));
    }
  });
}
