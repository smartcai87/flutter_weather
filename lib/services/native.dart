import 'package:flutter/services.dart';

import '../models/place.dart';
import '../state/settings.dart';

enum LocationFailure { denied, unavailable }

class LocationException implements Exception {
  const LocationException(this.reason);

  final LocationFailure reason;
}

/// The few things only iOS can do. See `ios/Runner/NativeBridge.swift`.
class Native {
  const Native();

  static const _channel = MethodChannel('flutter_weather/native');

  Future<String?> weatherKit(double lat, double lon) =>
      _channel.invokeMethod<String>('weatherKit', {'lat': lat, 'lon': lon});

  Place _city(Map<dynamic, dynamic> row) {
    final lat = (row['lat'] as num).toDouble();
    final lon = (row['lon'] as num).toDouble();
    final name = (row['name'] as String).trim();
    if (name.isEmpty) throw const FormatException('Missing city');
    return Place(
      id: 'apple:${lat.toStringAsFixed(4)},${lon.toStringAsFixed(4)}',
      name: name,
      region: row['region'] as String? ?? '',
      country: row['country'] as String? ?? '',
      lat: lat,
      lon: lon,
    );
  }

  // Apple's regional search may have no results outside the device's region.
  static final _cities = rootBundle
      .loadString('assets/cities.tsv')
      .then(
        (data) =>
            data.trim().split('\n').map((line) => line.split('\t')).toList(),
      );

  Place _indexedCity(List<String> row, String language) => Place(
    id: 'tz:${row[0]}',
    name: row[language == 'zh' ? 2 : 1],
    country: row[language == 'zh' ? 4 : 3],
    lat: double.parse(row[5]),
    lon: double.parse(row[6]),
  );

  Future<List<Place>> searchCities(String query, String language) async {
    final key = query.trim().toLowerCase();
    if (key.isEmpty) return [];
    final matches = <Place>[];
    for (final row in await _cities) {
      if (row[1].toLowerCase().startsWith(key) || row[2].startsWith(key)) {
        final city = _indexedCity(row, language);
        if (row[1].toLowerCase() == key || row[2] == key) {
          matches.insert(0, city);
        } else {
          matches.add(city);
        }
      }
    }
    try {
      final rows = await _channel
          .invokeListMethod<dynamic>('searchCities', {
            'query': query,
            'language': language,
          })
          .timeout(const Duration(seconds: 8));
      final results = [for (final row in rows!) _city(row as Map)];
      if (results.isNotEmpty) return results;
    } catch (_) {
      if (matches.isEmpty) rethrow;
    }
    return matches.take(12).toList();
  }

  Future<Place> cityName(Place place, String language) async {
    if (place.id.startsWith('tz:')) {
      final row = (await _cities).firstWhere(
        (r) => r[0] == place.id.substring(3),
      );
      return _indexedCity(row, language);
    }
    final row = await _channel.invokeMapMethod<String, dynamic>('cityName', {
      'lat': place.lat,
      'lon': place.lon,
      'language': language,
    });
    return _city(row!);
  }

  /// Asks for permission if needed, then finds the device's town.
  Future<Place> locate(String language) async {
    try {
      final reply = await _channel.invokeMapMethod<String, dynamic>('locate', {
        'language': language,
      });
      return Place(
        id: Place.hereId,
        name: reply!['name'] as String? ?? '',
        country: reply['country'] as String? ?? '',
        lat: (reply['lat'] as num).toDouble(),
        lon: (reply['lon'] as num).toDouble(),
      );
    } on PlatformException catch (e) {
      throw LocationException(
        e.code == 'denied'
            ? LocationFailure.denied
            : LocationFailure.unavailable,
      );
    } on MissingPluginException {
      throw const LocationException(LocationFailure.unavailable);
    }
  }

  /// Rewrites Chinese between scripts; other text comes back unchanged.
  Future<List<String>> convertHan(
    List<String> texts, {
    required bool simplified,
  }) async {
    try {
      return await _channel.invokeListMethod<String>('convertHan', {
            'texts': texts,
            'simplified': simplified,
          }) ??
          texts;
    } on PlatformException {
      return texts;
    } on MissingPluginException {
      return texts;
    }
  }

  /// Tells the widgets which place and units to show.
  Future<void> syncWidget(Place? place, Settings settings) async {
    try {
      await _channel.invokeMethod<void>('syncWidget', {
        if (place != null) ...{
          'name': place.name,
          'lat': double.parse(place.lat.toStringAsFixed(2)),
          'lon': double.parse(place.lon.toStringAsFixed(2)),
        },
        'fahrenheit': settings.fahrenheit,
        'clock': settings.clock.name,
        'presenter': settings.presenter.name,
        'language': settings.language.name,
      });
    } on PlatformException {
      // Widgets are optional; the app works without them.
    } on MissingPluginException {
      // Not on iOS.
    }
  }

  Future<void> openUrl(String url) => _open('openUrl', url);

  Future<void> openSettings() => _open('openSettings');

  Future<void> _open(String method, [String? url]) async {
    try {
      await _channel.invokeMethod<void>(method, url);
    } on MissingPluginException {
      // Not on iOS.
    }
  }
}
