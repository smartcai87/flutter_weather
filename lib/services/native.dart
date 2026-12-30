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
