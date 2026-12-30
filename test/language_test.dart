import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_weather/services/native.dart';
import 'package:flutter_weather/services/open_meteo.dart';
import 'package:flutter_weather/state/app_model.dart';
import 'package:flutter_weather/state/settings.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  AppModel open({http.Client? web, FakeNative? native}) => AppModel(
    prefs: prefs,
    api: OpenMeteo(client: web ?? fakeWeb()),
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
    final log = <Uri>[];
    final model = open(web: fakeWeb(log: log));
    model.updateSettings(model.settings.copyWith(language: AppLanguage.zh));
    await model.search('东京');
    expect(log.map((u) => u.queryParameters['language']), ['zh', 'zh']);
    model.updateSettings(model.settings.copyWith(language: AppLanguage.en));
    await model.search('Tokyo');
    expect(log.last.queryParameters['language'], 'en');
  });

  http.Response translation() => http.Response.bytes(
    utf8.encode('{"id":2988507,"name":"巴黎","admin1":"法兰西岛","country":"法国"}'),
    200,
  );

  test(
    'changing languages keeps city identity, forecasts and both offline names',
    () async {
      final web = fakeWeb();
      final native = FakeNative();
      final lookups = <Uri>[];
      final model = open(
        native: native,
        web: MockClient((request) async {
          if (request.url.path != '/v1/get') return web.get(request.url);
          lookups.add(request.url);
          return translation();
        }),
      );
      model.add(paris);
      await Future<void>.delayed(Duration.zero);
      final weather = model.forecastOf(paris);
      expect(weather, isNotNull);
      model.updateSettings(model.settings.copyWith(language: AppLanguage.zh));
      await Future<void>.delayed(Duration.zero);
      expect(lookups.single.queryParameters, {
        'id': paris.id,
        'language': 'zh',
      });
      expect(model.selected!.name, '巴黎');
      expect(model.selected!.country, '法国');
      expect(model.selected!.lat, paris.lat);
      expect(native.synced.last!.name, '巴黎');
      expect(model.forecastOf(model.selected!), same(weather));

      final offline = open(web: fakeWeb(fail: (_) => true));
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
    final web = fakeWeb();
    final pending = <Completer<http.Response>>[];
    final model = open(
      web: MockClient((request) {
        if (request.url.path != '/v1/get') return web.get(request.url);
        final reply = Completer<http.Response>();
        pending.add(reply);
        return reply.future;
      }),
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
      final model = open(web: fakeWeb(fail: (uri) => uri.path == '/v1/get'));
      model.add(paris);
      model.updateSettings(model.settings.copyWith(language: AppLanguage.zh));
      await Future<void>.delayed(Duration.zero);
      expect(model.selected!.name, 'Paris');
      expect(model.forecastOf(paris), isNotNull);
      expect(model.hasFailed(paris), isFalse);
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
