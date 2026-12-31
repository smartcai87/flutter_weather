import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/forecast.dart';
import '../models/place.dart';
import '../services/native.dart';
import '../services/weather_service.dart';
import 'settings.dart';

/// Everything the app remembers, and the only thing that changes it.
class AppModel extends ChangeNotifier {
  AppModel({
    required this.prefs,
    required this.api,
    this.native = const Native(),
    String language = 'en',
    this.simplifiedChinese = true,
    String? countryCode,
    DateTime Function()? clock,
  }) : _systemLanguage = language == 'zh' ? 'zh' : 'en',
       now = clock ?? DateTime.now,
       _settings = Settings.forCountry(countryCode) {
    _restore();
  }

  static const _freshFor = Duration(minutes: 15);

  final SharedPreferences prefs;
  final WeatherService api;
  final Native native;
  String _systemLanguage;
  final bool simplifiedChinese;
  String get language => _settings.language == AppLanguage.system
      ? _systemLanguage
      : _settings.language.name;
  final DateTime Function() now;

  Settings _settings;
  List<Place> _places = [];
  int _index = 0;
  final Map<String, ForecastReply> _replies = {};
  final Map<String, _Position> _loading = {};
  final Set<String> _failed = {};
  final _nameRequests = <(Place, String)>{};

  // Measure cumulative movement from the fix that produced the forecast.
  _Position? _forecastOrigin;
  int _locationRequest = 0;
  bool _disposed = false;

  Settings get settings => _settings;

  /// The device's location first, if the user gave it, then saved cities.
  List<Place> get places => List.unmodifiable(_places);

  int get index => _index;
  Place? get selected => _places.isEmpty ? null : _places[_index];

  Forecast? forecastOf(Place place) {
    final forecast = _replies[place.id]?.forecast;
    if (forecast == null) return null;
    final time = now();
    return !time.isBefore(forecast.hours.first.time) &&
            time.difference(forecast.hours.last.time) < const Duration(hours: 1)
        ? forecast
        : null;
  }

  bool isLoading(Place place) => _loading.containsKey(place.id);
  bool hasFailed(Place place) => _failed.contains(place.id);

  // Storage

  void _restore() {
    try {
      final settings = prefs.getString('settings');
      if (settings != null) {
        _settings = Settings.fromJson(
          jsonDecode(settings) as Map<String, dynamic>,
        );
      }
      final places = prefs.getString('places');
      if (places != null) {
        _places = [
          for (final p in jsonDecode(places) as List)
            Place.fromJson(p as Map<String, dynamic>),
        ];
        _localizeCities(cacheOnly: true);
      }
      final last = prefs.getInt('index') ?? 0;
      _index = _places.isEmpty ? 0 : last.clamp(0, _places.length - 1);
    } catch (e) {
      debugPrint('Ignoring unreadable saved state: $e');
    }
    for (final place in _places) {
      final cached = prefs.getString('forecast.${place.id}');
      if (cached == null) continue;
      try {
        final json = jsonDecode(cached) as Map<String, dynamic>;
        final reply = ForecastReply.fromJson(json);
        reply.forecast;
        if (place.isHere) {
          // Older caches only have the weather service's grid coordinates.
          final origin = _Position(
            (json['lat'] ?? reply.body['latitude']) as num,
            (json['lon'] ?? reply.body['longitude']) as num,
          );
          if (!origin.covers(place)) {
            prefs.remove('forecast.${place.id}');
            continue;
          }
          _forecastOrigin = origin;
        }
        _replies[place.id] = reply;
        final clean = reply.toJson();
        if (place.isHere) {
          clean['lat'] = _forecastOrigin!.lat;
          clean['lon'] = _forecastOrigin!.lon;
        }
        if (json.keys.any((key) => !clean.containsKey(key))) {
          unawaited(prefs.setString('forecast.${place.id}', jsonEncode(clean)));
        }
      } catch (_) {
        prefs.remove('forecast.${place.id}');
      }
    }
  }

  void _savePlaces() {
    prefs.setString(
      'places',
      jsonEncode([for (final p in _places) p.toJson()]),
    );
    prefs.setInt('index', _index);
    _syncWidget();
  }

  void _forgetForecast(String id) {
    if (id == Place.hereId) _forecastOrigin = null;
    _loading.remove(id);
    _replies.remove(id);
    _failed.remove(id);
    prefs.remove('forecast.$id');
  }

  /// Widgets follow the first place: home, for most people.
  void _syncWidget() =>
      unawaited(native.syncWidget(_places.firstOrNull, _settings));

  // Actions

  void select(int index) {
    if (index == _index || index < 0 || index >= _places.length) return;
    _index = index;
    prefs.setInt('index', index);
    notifyListeners();
    unawaited(refresh(_places[index]));
  }

  void updateSettings(Settings settings) {
    final previous = language;
    _settings = settings;
    prefs.setString('settings', jsonEncode(settings.toJson()));
    if (language != previous) _languageChanged();
    _syncWidget();
    notifyListeners();
  }

  void setSystemLanguage(String code) {
    final previous = language;
    _systemLanguage = code == 'zh' ? 'zh' : 'en';
    if (language == previous) return;
    _languageChanged();
    _syncWidget();
    notifyListeners();
  }

  void _languageChanged() {
    _localizeCities();
    // On first launch resume() will already ask for the current location.
    if (_locationRequest == 0) return;
    final here = _places.where((p) => p.isHere).firstOrNull;
    if (here != null) unawaited(_locate(fallback: here));
  }

  // The forecast stays keyed by city ID. Cache labels separately so changing
  // back works immediately, even without a connection.
  void _rememberName(Place place, String code) {
    if (place.isHere) return;
    prefs.setStringList('name.${place.id}.$code', [
      place.name,
      place.region,
      place.country,
    ]);
  }

  void _localizeCities({bool cacheOnly = false}) {
    for (final (index, place) in _places.indexed) {
      if (place.isHere) continue;
      final labels = prefs.getStringList('name.${place.id}.$language');
      if (labels != null && labels.length == 3) {
        _places[index] = place.renamed(labels[0], labels[1], labels[2]);
      } else if (!cacheOnly) {
        unawaited(_lookupName(place, language));
      }
    }
  }

  Future<void> _lookupName(Place place, String code) async {
    final request = (place, code);
    if (!_nameRequests.add(request)) return;
    try {
      final translated = await api.localize(place, code);
      final result = (await _normalizeNames([translated], code)).single;
      if (_disposed || language != code) return;
      final at = _places.indexOf(place);
      if (at < 0) return; // Removed or replaced while the lookup was pending.
      _places[at] = result;
      _rememberName(result, code);
      _savePlaces();
      notifyListeners();
    } on WeatherException {
      // Keep the last known name. The next resume will retry the lookup.
    } finally {
      _nameRequests.remove(request);
    }
  }

  /// Adds [place] unless it is already there, and shows it.
  void add(Place place) {
    var at = _places.indexWhere((p) => p.id == place.id);
    if (at < 0) {
      at = _places.length;
      _places = [..._places, place];
    } else if (!place.isHere) {
      _places[at] = _places[at].renamed(
        place.name,
        place.region,
        place.country,
      );
    }
    _rememberName(_places[at], language);
    if (place.id.startsWith('apple:')) {
      // MapKit uses the device language, which may differ from the app's.
      unawaited(_lookupName(_places[at], language));
    }
    _index = at;
    _savePlaces();
    notifyListeners();
    unawaited(refresh(place));
  }

  void remove(Place place) {
    final at = _places.indexWhere((p) => p.id == place.id);
    if (at < 0) return;
    _places = [..._places]..removeAt(at);
    if (_index > at || _index >= _places.length) _index--;
    if (_index < 0) _index = 0;
    if (place.isHere) _locationRequest++;
    for (final code in ['en', 'zh']) {
      prefs.remove('name.${place.id}.$code');
    }
    _forgetForecast(place.id);
    _savePlaces();
    notifyListeners();
  }

  /// [to] is where the row ends up once it has left [from].
  void move(int from, int to) {
    final current = selected;
    final places = [..._places];
    places.insert(to, places.removeAt(from));
    _places = places;
    _index = places.indexWhere((p) => p.id == current?.id);
    _savePlaces();
    notifyListeners();
  }

  /// Finds the device and puts it first in the list.
  Future<void> locate() => _locate();

  /// Only an automatic lookup may fall back to the last known place.
  Future<void> _locate({Place? fallback}) async {
    final request = ++_locationRequest;
    final Place here;
    try {
      here = await native.locate(language);
    } on LocationException {
      if (_disposed || request != _locationRequest) return;
      if (fallback == null) rethrow;
      return refresh(fallback);
    }
    if (_disposed || request != _locationRequest) return;
    final known = _places.isNotEmpty && _places.first.isHere;
    if (_forecastOrigin?.covers(here) == false) {
      // The id stays "here" even when the city changes.
      _forgetForecast(here.id);
    } else if (_loading[here.id]?.covers(here) == false) {
      _loading.remove(here.id);
    }
    _places = [here, ..._places.where((p) => !p.isHere)];
    if (!known) _index = 0;
    _savePlaces();
    notifyListeners();
    await refresh(here);
  }

  /// Called when the app opens or comes back to the front.
  Future<void> resume() async {
    _localizeCities();
    _syncWidget();
    final here = _places.where((p) => p.isHere).firstOrNull;
    await Future.wait([
      if (here != null) _locate(fallback: here),
      for (final p in _places)
        if (!p.isHere) refresh(p),
    ]);
  }

  Future<void> refresh(Place target, {bool force = false}) async {
    // A caller can still hold the previous coordinates for "here".
    final place = _places.where((p) => p.id == target.id).firstOrNull;
    if (_disposed || place == null) return;
    final cached = _replies[place.id];
    final fresh =
        cached != null &&
        forecastOf(place) != null &&
        now().difference(cached.fetchedAt) < _freshFor;
    if ((fresh && !force) || isLoading(place)) return;
    // A removed or relocated place can have another request under the same id.
    final request = _Position.of(place);
    _loading[place.id] = request;
    bool active() => !_disposed && identical(_loading[place.id], request);
    notifyListeners();
    try {
      final reply = await api.forecast(place);
      if (!active()) return;
      _replies[place.id] = reply;
      _failed.remove(place.id);
      final json = reply.toJson();
      if (place.isHere) {
        _forecastOrigin = request;
        json['lat'] = request.lat;
        json['lon'] = request.lon;
      }
      unawaited(prefs.setString('forecast.${place.id}', jsonEncode(json)));
    } on WeatherException {
      if (active()) _failed.add(place.id);
    } finally {
      if (active()) {
        _loading.remove(place.id);
        notifyListeners();
      }
    }
  }

  /// Chinese names are looked up in both scripts, see [Native.convertHan].
  Future<List<Place>> search(String query) async {
    final code = language;
    final places = _han.hasMatch(query)
        ? await _searchHan(query, code)
        : await api.search(query, code);
    return _normalizeNames(places, code);
  }

  Future<List<Place>> _normalizeNames(List<Place> places, String code) async {
    if (code != 'zh' || places.isEmpty) return places;
    if (!simplifiedChinese && settings.language == AppLanguage.system) {
      return places;
    }
    final names = await native.convertHan([
      for (final p in places) ...[p.name, p.region, p.country],
    ], simplified: true);
    return [
      for (final (i, p) in places.indexed)
        p.renamed(names[i * 3], names[i * 3 + 1], names[i * 3 + 2]),
    ];
  }

  Future<List<Place>> _searchHan(String query, String code) async {
    final other = await native.convertHan([query], simplified: false);
    WeatherException? error;
    final replies = await Future.wait([
      for (final q in {query, ...other})
        api.search(q, code).catchError((Object e) {
          error = e is WeatherException ? e : null;
          return const <Place>[];
        }),
    ]);
    final found = {for (final p in replies.expand((r) => r)) p.id: p};
    if (found.isEmpty && error != null) throw error!;

    return found.values.toList();
  }

  static final _han = RegExp(r'\p{Script=Han}', unicode: true);

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class _Position {
  const _Position(this.lat, this.lon);
  _Position.of(Place place) : this(place.lat, place.lon);

  final num lat;
  final num lon;

  bool covers(Place place) =>
      (lat - place.lat).abs() <= 0.02 && (lon - place.lon).abs() <= 0.02;
}
