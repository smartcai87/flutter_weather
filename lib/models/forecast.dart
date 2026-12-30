import '../utils/conditions.dart';

/// Weather at one instant: a forecast hour, the current reading, or a blend
/// of two neighbouring hours while the user drags through the day.
class Moment {
  const Moment({
    required this.time,
    required this.temp,
    required this.feels,
    required this.code,
    this.precipChance = 0,
    this.precip = 0,
    this.wind = 0,
    this.uv = 0,
    this.visibility,
    this.dewPoint,
  });

  /// UTC instant. Use [Forecast.local] before showing it.
  final DateTime time;
  final double temp;
  final double feels;

  /// WMO weather code.
  final int code;

  /// Percent.
  final double precipChance;

  /// Millimetres in the hour.
  final double precip;

  /// km/h.
  final double wind;
  final double uv;

  /// Metres.
  final double? visibility;
  final double? dewPoint;
}

class Current {
  const Current({
    required this.moment,
    required this.humidity,
    required this.windDirection,
    required this.gusts,
    required this.pressure,
  });

  final Moment moment;
  final double humidity;
  final double windDirection;
  final double gusts;
  final double pressure;
}

class Day {
  const Day({
    required this.start,
    required this.code,
    required this.high,
    required this.low,
    required this.sunrise,
    required this.sunset,
    required this.uvMax,
    required this.precip,
    required this.precipChance,
  });

  final DateTime start;
  final int code;
  final double high;
  final double low;
  final DateTime sunrise;
  final DateTime sunset;
  final double uvMax;
  final double precip;
  final double precipChance;

  /// False in polar day and polar night, when there is no sunrise to show.
  bool get hasSunCycle {
    final length = sunset.difference(sunrise);
    return length > Duration.zero && length < const Duration(hours: 24);
  }
}

/// Precipitation in the 15 minutes from [time] on.
class Quarter {
  const Quarter(this.time, this.precip);

  final DateTime time;
  final double precip;
}

class Forecast {
  Forecast({
    required this.utcOffset,
    required this.fetchedAt,
    this.appleLegal,
    this.appleMark,
    required this.current,
    required this.hours,
    required this.days,
    required this.quarters,
    this.aqi,
  });

  final Duration utcOffset;
  final DateTime fetchedAt;
  final String? appleLegal;
  final String? appleMark;
  final Current current;

  /// Starts at yesterday's midnight, so today can be compared with it.
  final List<Moment> hours;
  final List<Day> days;
  final List<Quarter> quarters;
  final int? aqi;

  /// The place's own wall clock, carried in a UTC [DateTime] so the phone's
  /// time zone can never leak into what is shown.
  DateTime local(DateTime instant) => instant.toUtc().add(utcOffset);

  int dayIndex(DateTime instant) {
    for (var i = days.length - 1; i >= 0; i--) {
      if (!instant.isBefore(days[i].start)) return i;
    }
    return 0;
  }

  /// The last known day at or before [now]; an old cache stays readable.
  Day today(DateTime now) => days[dayIndex(now)];

  List<Day> daysFrom(DateTime now) => days.sublist(dayIndex(now));

  /// The daily code is the day's worst hour, so one wet dawn would put rain
  /// on a dry day. When rain is unlikely, use the usual daylight sky instead.
  int typicalCode(Day day) {
    if (Condition.of(day.code).isWet && day.precipChance >= 30) return day.code;
    final end = day.start.add(const Duration(hours: 24));
    final counts = <int, int>{};
    for (final h in hours) {
      if (h.time.isBefore(day.start) || !h.time.isBefore(end)) continue;
      if (Condition.of(h.code).isWet) continue;
      final light =
          !day.hasSunCycle ||
          (h.time.isAfter(day.sunrise) && h.time.isBefore(day.sunset));
      if (light) counts[h.code] = (counts[h.code] ?? 0) + 1;
    }
    if (counts.isEmpty) return day.code;
    return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }

  /// A whole day as one moment: its noon, under its typical weather.
  Moment noon(Day day) {
    final m = at(day.start.add(const Duration(hours: 12)));
    return Moment(
      time: m.time,
      temp: m.temp,
      feels: m.feels,
      code: typicalCode(day),
      precipChance: day.precipChance,
      precip: m.precip,
      wind: m.wind,
      uv: m.uv,
    );
  }

  /// What the screen is about: the hour being peeked at, a later day, or now.
  Moment shown(DateTime now, {int day = 0, DateTime? peek}) {
    if (peek != null) return at(peek);
    final days = daysFrom(now);
    return day > 0 && day < days.length ? noon(days[day]) : this.now(now);
  }

  /// The live reading while it is fresh, the hourly forecast after that.
  Moment now(DateTime now) =>
      now.difference(current.moment.time).abs() < const Duration(minutes: 50)
      ? current.moment
      : at(now);

  Moment at(DateTime instant) {
    if (!instant.isAfter(hours.first.time)) return hours.first;
    if (!instant.isBefore(hours.last.time)) return hours.last;
    var i = instant.difference(hours.first.time).inHours;
    i = i.clamp(0, hours.length - 2);
    while (i > 0 && hours[i].time.isAfter(instant)) {
      i--;
    }
    while (i < hours.length - 2 && !hours[i + 1].time.isAfter(instant)) {
      i++;
    }
    final a = hours[i];
    final b = hours[i + 1];
    final t =
        instant.difference(a.time).inSeconds /
        b.time.difference(a.time).inSeconds;
    double mix(double x, double y) => x + (y - x) * t;
    final near = t < 0.5 ? a : b;
    return Moment(
      time: instant,
      temp: mix(a.temp, b.temp),
      feels: mix(a.feels, b.feels),
      code: a.code,
      precipChance: a.precipChance,
      precip: a.precip,
      wind: mix(a.wind, b.wind),
      uv: mix(a.uv, b.uv),
      visibility: near.visibility,
      dewPoint: near.dewPoint,
    );
  }

  /// [count] hours from the start of the hour containing [from].
  List<Moment> hoursFrom(DateTime from, [int count = 25]) {
    final start = from.subtract(const Duration(hours: 1));
    final rest = hours.where((h) => h.time.isAfter(start));
    return rest.take(count).toList();
  }

  /// Metric forecast columns, with timestamps in Unix seconds.
  factory Forecast.fromJson(
    Map<String, dynamic> json, {
    required DateTime fetchedAt,
    int? aqi,
  }) {
    final hourly = _Table(json['hourly'] as Map<String, dynamic>);
    final daily = _Table(json['daily'] as Map<String, dynamic>);
    final current = json['current'] as Map<String, dynamic>;
    final quarters = json['minutely_15'] as Map<String, dynamic>?;
    double now(String key) => (current[key] as num?)?.toDouble() ?? 0;

    // Open-Meteo stamps rain with the end of the hour it fell in. Here an hour
    // is what happens from its time on, so these columns are read one row down.
    final apple = json['source'] == 'weatherkit';
    double? ahead(String key, int i) => apple
        ? hourly.get(key, i)
        : (i + 1 < hourly.length ? hourly.get(key, i + 1) : null) ??
              hourly.get(key, i);

    final hours = [
      for (var i = 0; i < hourly.length; i++)
        // Models end at different hours, so the tail can be null.
        if (hourly.get('temperature_2m', i) != null)
          Moment(
            time: hourly.time(i),
            temp: hourly.get('temperature_2m', i)!,
            feels:
                hourly.get('apparent_temperature', i) ??
                hourly.get('temperature_2m', i)!,
            code: ahead('weather_code', i)?.toInt() ?? 0,
            precipChance: ahead('precipitation_probability', i) ?? 0,
            precip: ahead('precipitation', i) ?? 0,
            wind: hourly.get('wind_speed_10m', i) ?? 0,
            uv: hourly.get('uv_index', i) ?? 0,
            visibility: hourly.get('visibility', i),
            dewPoint: hourly.get('dew_point_2m', i),
          ),
    ];
    final days = [
      for (var i = 0; i < daily.length; i++)
        if (daily.get('temperature_2m_max', i) != null &&
            daily.get('temperature_2m_min', i) != null)
          Day(
            start: daily.time(i),
            code: daily.get('weather_code', i)?.toInt() ?? 0,
            high: daily.get('temperature_2m_max', i)!,
            low: daily.get('temperature_2m_min', i)!,
            sunrise: _instant(daily.get('sunrise', i) ?? 0),
            sunset: _instant(daily.get('sunset', i) ?? 0),
            uvMax: daily.get('uv_index_max', i) ?? 0,
            precip: daily.get('precipitation_sum', i) ?? 0,
            precipChance: daily.get('precipitation_probability_max', i) ?? 0,
          ),
    ];
    if (hours.length < 2 || days.isEmpty) {
      throw const FormatException('Forecast has no usable hours or days');
    }

    return Forecast(
      utcOffset: Duration(seconds: (json['utc_offset_seconds'] as num).toInt()),
      fetchedAt: fetchedAt,
      appleLegal: apple ? json['legal'] as String : null,
      appleMark: apple ? json['mark'] as String : null,
      current: Current(
        moment: Moment(
          time: _instant(current['time'] as num),
          temp: now('temperature_2m'),
          feels: now('apparent_temperature'),
          code: now('weather_code').toInt(),
          precip: now('precipitation'),
          wind: now('wind_speed_10m'),
        ),
        humidity: now('relative_humidity_2m'),
        windDirection: now('wind_direction_10m'),
        gusts: now('wind_gusts_10m'),
        pressure: now('pressure_msl'),
      ),
      hours: hours,
      days: days,
      quarters: [
        if (quarters != null)
          for (var i = 0; i < (quarters['time'] as List).length; i++)
            Quarter(
              // Stamped with its end too.
              _instant((quarters['time'] as List)[i] as num)
                  .subtract(const Duration(minutes: 15)),
              ((quarters['precipitation'] as List)[i] as num?)?.toDouble() ?? 0,
            ),
      ],
      aqi: aqi,
    );
  }
}

DateTime _instant(num seconds) =>
    DateTime.fromMillisecondsSinceEpoch(seconds.toInt() * 1000, isUtc: true);

/// Open-Meteo sends columns; this reads them by row.
class _Table {
  _Table(this._columns);

  final Map<String, dynamic> _columns;

  int get length => (_columns['time'] as List).length;

  DateTime time(int i) => _instant((_columns['time'] as List)[i] as num);

  double? get(String key, int i) {
    final column = _columns[key] as List?;
    if (column == null || i >= column.length) return null;
    return (column[i] as num?)?.toDouble();
  }
}
