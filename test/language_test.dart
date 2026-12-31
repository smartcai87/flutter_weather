import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_weather/models/place.dart';
import 'package:flutter_weather/services/native.dart';
import 'package:flutter_weather/services/weather_service.dart';
import 'package:flutter_weather/state/app_model.dart';
import 'package:flutter_weather/state/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  AppModel open({FakeApple? web, FakeNative? native}) => AppModel(
    prefs: prefs,
    clock: parisNow,
    api: WeatherService(native: web ?? FakeApple()),
    native: native ?? FakeNative(),
  );

  test('old and unknown language choices follow the system', () {
    for (final value in [null, 'fr', 5]) {
      final settings = Settings.fromJson({
        'language': ?value,
        'presenter': 'puff',
      });
      expect(settings.language, AppLanguage.system);
      expect(settings.presenter, Presenter.puff);
    }
    final model = open();
    model.setSystemLanguage('fr');
    expect(model.language, 'en');
    model.updateSettings(model.settings.copyWith(language: AppLanguage.zh));
    final restored = open();
    expect(restored.language, 'zh');
    restored.setSystemLanguage('en');
    expect(restored.language, 'zh');
    restored.updateSettings(
      restored.settings.copyWith(language: AppLanguage.system),
    );
    expect(restored.language, 'en');
  });

  test('search uses the current language for both Chinese scripts', () async {
    final web = FakeApple();
    final model = open(web: web);
    model.updateSettings(model.settings.copyWith(language: AppLanguage.zh));
    await model.search('东京');
    expect(web.languages, ['zh', 'zh']);
    model.updateSettings(model.settings.copyWith(language: AppLanguage.en));
    await model.search('Tokyo');
    expect(web.languages.last, 'en');
  });

  Place translation() => paris.renamed('巴黎', '法兰西岛', '法国');

  test(
    'changing languages keeps city identity, forecasts and both offline names',
    () async {
      final native = FakeNative();
      final lookups = <(Place, String)>[];
      final model = open(
        native: native,
        web: FakeApple(
          translate: (place, language) async {
            lookups.add((place, language));
            return translation();
          },
        ),
      );
      model.add(paris);
      await Future<void>.delayed(Duration.zero);
      final weather = model.forecastOf(paris);
      expect(weather, isNotNull);
      model.updateSettings(model.settings.copyWith(language: AppLanguage.zh));
      await Future<void>.delayed(Duration.zero);
      expect(lookups.single, (paris, 'zh'));
      expect(model.selected!.name, '巴黎');
      expect(model.selected!.country, '法国');
      expect(model.selected!.lat, paris.lat);
      expect(native.synced.last!.name, '巴黎');
      expect(model.forecastOf(model.selected!), same(weather));

      final offline = open(web: FakeApple(offline: () => true));
      expect(offline.selected!.name, '巴黎');
      offline.updateSettings(
        offline.settings.copyWith(language: AppLanguage.en),
      );
      expect(offline.selected!.name, 'Paris');
      expect(open().selected!.name, 'Paris');
      offline.updateSettings(
        offline.settings.copyWith(language: AppLanguage.zh),
      );
      expect(offline.selected!.name, '巴黎');
      expect(offline.forecastOf(paris), isNotNull);
    },
  );

  test('a delayed translation cannot override a later selection or restore a deleted city', () async {
    final pending = <Completer<Place>>[];
    final model = open(
      web: FakeApple(
        translate: (_, _) {
          final reply = Completer<Place>();
          pending.add(reply);
          return reply.future;
        },
      ),
    );
    model.add(paris);
    model.updateSettings(model.settings.copyWith(language: AppLanguage.zh));
    await Future<void>.delayed(Duration.zero);
    model.updateSettings(model.settings.copyWith(language: AppLanguage.en));
    pending.single.complete(translation());
    await Future<void>.delayed(Duration.zero);
    expect(model.selected!.name, 'Paris');
    model.updateSettings(model.settings.copyWith(language: AppLanguage.zh));
    await Future<void>.delayed(Duration.zero);
    model.remove(paris);
    pending.last.complete(translation());
    await Future<void>.delayed(Duration.zero);
    expect(model.places, isEmpty);
    expect(open().places, isEmpty);
  });

  test(
    'a failed city translation leaves the last name and weather available',
    () async {
      final model = open(
        web: FakeApple(translate: (_, _) async => throw StateError('offline')),
      );
      model.add(paris);
      model.updateSettings(model.settings.copyWith(language: AppLanguage.zh));
      await Future<void>.delayed(Duration.zero);
      expect(model.selected!.name, 'Paris');
      expect(model.forecastOf(paris), isNotNull);
      expect(model.hasFailed(paris), isFalse);
    },
  );

  test(
    'regional search gaps use bilingual cities without another service',
    () async {
      const channel = MethodChannel('flutter_weather/native');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method != 'searchCities' ||
            call.arguments['query'] == 'London') {
          throw PlatformException(code: 'offline');
        }
        if (call.arguments['query'] == '上海') {
          return [
            {'lat': 31.23, 'lon': 121.47, 'name': '上海市'},
          ];
        }
        return [];
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      const api = WeatherService();
      expect((await api.search('上海', 'zh')).single.name, '上海市');
      final city = (await api.search('东京', 'zh')).first;
      expect(city.name, '东京');
      expect(city.lat, closeTo(35.65, .1));
      final english = await api.localize(city, 'en');
      expect(
        (english.id, english.lat, english.name),
        (city.id, city.lat, 'Tokyo'),
      );
      expect((await api.search('London', 'zh')).first.name, '伦敦');
      expect((await api.search('PARIS', 'en')).first.country, 'France');
      expect(await api.search('zzzzzzz', 'en'), isEmpty);
    },
  );

  test('the widget receives language even without a saved city', () async {
    const channel = MethodChannel('flutter_weather/native');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final sent = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'syncWidget') {
        sent.add(call.arguments['language'] as String);
      }
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    for (final choice in AppLanguage.values) {
      await const Native().syncWidget(null, Settings(language: choice));
    }
    expect(sent, ['system', 'en', 'zh']);
  });

  test(
    'both catalogues cover the same screens, widget prompts and permissions',
    () {
      Map<String, dynamic> read(String path) =>
          jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
      Set<String> keys(String code) =>
          read('lib/l10n/app_$code.arb').keys
              .where((key) => !key.startsWith('@'))
              .toSet();
      expect(keys('zh'), keys('en'));
      for (final path in [
        'ios/Runner/InfoPlist.xcstrings',
        'ios/WeatherWidget/Localizable.xcstrings',
      ]) {
        final catalog = read(path)['strings'] as Map;
        for (final entry in catalog.entries) {
          for (final code in ['en', 'zh-Hans']) {
            final text =
                entry.value['localizations'][code]['stringUnit']['value'];
            expect(text, isNotEmpty, reason: '${entry.key} in $code');
          }
        }
      }
    },
  );
}
