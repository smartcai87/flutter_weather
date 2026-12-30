import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/forecast.dart';
import '../models/place.dart';
import '../services/native.dart';
import '../services/open_meteo.dart';
import 'settings.dart';

/// Everything the app remembers, and the only thing that changes it.
class AppModel extends ChangeNotifier {
  AppModel({
    required this.prefs,
    required this.api,
    this.native = const Native(),
    this.language = 'en',
    this.simplifiedChinese = false,
    String? countryCode,
    DateTime Function()? clock,
  }) : now = clock ?? DateTime.now,
       _settings = Settings.forCountry(countryCode) {
    _restore();
  }

  static const _freshFor = Duration(minutes: 15);

  final SharedPreferences prefs;
  final OpenMeteo api;
  final Native native;
  final String language;
  final bool simplifiedChinese;
  final DateTime Function() now;

  Settings _settings;
  List<Place> _places = [];
  int _index = 0;
  final Map<String, ForecastReply> _replies = {};
  final Set<String> _loading = {};
  final Set<String> _failed = {};
  bool _disposed = false;

  Settings get settings => _settings;

  /// The device's location first, if the user gave it, then saved cities.
  List<Place> get places => List.unmodifiable(_places);

  int get index => _index;
  Place? get selected => _places.isEmpty ? null : _places[_index];

  Forecast? forecastOf(Place place) => _replies[place.id]?.forecast;
  bool isLoading(Place place) => _loading.contains(place.id);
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
        final reply = ForecastReply.fromJson(
          jsonDecode(cached) as Map<String, dynamic>,
        );
        reply.forecast;
        _replies[place.id] = reply;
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
    _settings = settings;
    prefs.setString('settings', jsonEncode(settings.toJson()));
    _syncWidget();
    notifyListeners();
  }

  /// Adds [place] unless it is already there, and shows it.
  void add(Place place) {
    var at = _places.indexWhere((p) => p.id == place.id);
    if (at < 0) {
      at = _places.length;
      _places = [..._places, place];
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
    _replies.remove(place.id);
    _failed.remove(place.id);
    prefs.remove('forecast.${place.id}');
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
  Future<void> locate() async {
    final here = await native.locate(language);
    if (_disposed) return;
    final known = _places.isNotEmpty && _places.first.isHere;
    final moved =
        !known ||
        (_places.first.lat - here.lat).abs() > 0.02 ||
        (_places.first.lon - here.lon).abs() > 0.02;
    _places = [here, ..._places.where((p) => !p.isHere)];
    if (!known) _index = 0;
    _savePlaces();
    notifyListeners();
    await refresh(here, force: moved);
  }

  /// Called when the app opens or comes back to the front.
  Future<void> resume() async {
    _syncWidget();
    final here = _places.where((p) => p.isHere).firstOrNull;
    await Future.wait([
      if (here != null) locate().catchError((Object _) => refresh(here)),
      for (final p in _places)
        if (!p.isHere) refresh(p),
    ]);
  }

  Future<void> refresh(Place place, {bool force = false}) async {
    final cached = _replies[place.id];
    final fresh =
        cached != null && now().difference(cached.fetchedAt) < _freshFor;
    if ((fresh && !force) || !_loading.add(place.id)) return;
    notifyListeners();
    try {
      final reply = await api.forecast(place);
      if (_disposed || !_places.any((p) => p.id == place.id)) return;
      _replies[place.id] = reply;
      _failed.remove(place.id);
      unawaited(
        prefs.setString('forecast.${place.id}', jsonEncode(reply.toJson())),
      );
    } on WeatherException {
      _failed.add(place.id);
    } finally {
      _loading.remove(place.id);
      if (!_disposed) notifyListeners();
    }
  }

  /// Chinese names are looked up in both scripts, see [Native.convertHan].
  Future<List<Place>> search(String query) async {
    final places = _han.hasMatch(query)
        ? await _searchHan(query)
        : await api.search(query, language);
    // The names come in whichever script their contributor used.
    if (!simplifiedChinese || places.isEmpty) return places;
    final names = await native.convertHan([
      for (final p in places) ...[p.name, p.region, p.country],
    ], simplified: true);
    return [
      for (final (i, p) in places.indexed)
        p.renamed(names[i * 3], names[i * 3 + 1], names[i * 3 + 2]),
    ];
  }

  Future<List<Place>> _searchHan(String query) async {
    final other = await native.convertHan([query], simplified: false);
    WeatherException? error;
    final replies = await Future.wait([
      for (final q in {query, ...other})
        api.search(q, language).catchError((Object e) {
          error = e is WeatherException ? e : null;
          return const <Place>[];
        }),
    ]);
    final found = {for (final p in replies.expand((r) => r)) p.id: p};
    if (found.isEmpty && error != null) throw error!;

    // Two rankings can't be interleaved, but size settles it: 东京 the
    // village in Jiangsu should not come before Tokyo.
    final places = found.values.toList();
    mergeSort(places, compare: (a, b) => b.population.compareTo(a.population));
    return places;
  }

  static final _han = RegExp(r'\p{Script=Han}', unicode: true);

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
