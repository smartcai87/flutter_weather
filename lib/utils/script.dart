import '../l10n/app_localizations.dart';
import '../models/forecast.dart';
import '../state/settings.dart';
import '../widgets/sky_state.dart';
import 'conditions.dart';
import 'fmt.dart';
import 'insights.dart';

/// What the presenter says. The facts come from `insights.dart` and are the
/// same whoever is speaking; only the wording is theirs.
class Script {
  Script({
    required this.l,
    required this.fmt,
    required this.presenter,
    required this.forecast,
    required this.now,
  });

  final AppLocalizations l;
  final Fmt fmt;
  final Presenter presenter;
  final Forecast forecast;
  final DateTime now;

  String get _who => presenter.name;
  bool get _zh => l.localeName.startsWith('zh');

  String _join(List<String> sentences) => sentences.join(_zh ? '' : ' ');

  /// Chinese wants a gap after a clock time: "14:00 会是晴天".
  static String _spaced(String line) => line.replaceAllMapped(
    RegExp(r'(\d)(?=[\u4e00-\u9fff])'),
    (m) => '${m[1]} ',
  );

  /// A condition in the middle of a sentence.
  String _within(Condition c) => _zh ? c.label(l) : c.label(l).toLowerCase();

  /// The news first, then what to do about it.
  String today() {
    final condition = Condition.of(forecast.now(now).code);
    // Nobody should be sent out into this with a tip about clothes.
    if (condition == Condition.thunder) return l.sayThunder(_who);
    return _spaced(_join([_news(condition), _wear()]));
  }

  String _news(Condition c) {
    final rain = rainOutlook(forecast, now);
    if (rain != null) {
      final m = rain.minutes;
      String at() => fmt.hour(forecast.local(rain.at!));
      return switch (rain.kind) {
        RainKind.startsIn =>
          rain.snow ? l.saySnowIn(_who, m) : l.sayRainIn(_who, m),
        RainKind.stopsIn =>
          rain.snow ? l.saySnowStops(_who, m) : l.sayRainStops(_who, m),
        RainKind.easesIn =>
          rain.snow ? l.saySnowEases(_who, m) : l.sayRainEases(_who, m),
        RainKind.laterAt =>
          rain.snow ? l.saySnowAt(_who, at()) : l.sayRainAt(_who, at()),
      };
    }
    if (c.isSnow) return l.saySnowing(_who, c.label(l));
    if (c.isWet) return l.sayRaining(_who, c.label(l));
    if (c == Condition.fog) return l.sayFog(_who);
    if (c != Condition.clear) return l.sayClouds(_who, c.label(l));
    return SkyState.sunAt(forecast, now).$1 < 0
        ? l.sayClearNight(_who)
        : l.sayClear(_who);
  }

  String _wear() {
    final wear = whatToWear(forecast, now);
    final outfit = switch (wear.outfit) {
      Outfit.heavyCoat => l.wearHeavyCoat,
      Outfit.winterCoat => l.wearWinterCoat,
      Outfit.coat => l.wearCoat,
      Outfit.jacket => l.wearJacket,
      Outfit.layers => l.wearLayers,
      Outfit.tshirt => l.wearTshirt,
      Outfit.breezy => l.wearBreezy,
    };
    if (wear.umbrella) return l.sayWearUmbrella(_who, outfit);
    if (wear.sunscreen) return l.sayWearSunscreen(_who, outfit);
    return l.sayWear(_who, outfit);
  }

  /// While the strip is held at [time].
  String at(DateTime time) {
    final m = forecast.at(time);
    return _spaced(
      l.sayPeek(
        _who,
        fmt.hour(forecast.local(time)),
        _within(Condition.of(m.code)),
        fmt.temp(m.temp),
      ),
    );
  }

  /// A day picked from the list.
  String on(Day day) => l.sayDay(
    _who,
    fmt.weekdayLong(forecast.local(day.start.add(const Duration(hours: 12)))),
    _within(Condition.of(forecast.typicalCode(day))),
    fmt.temp(day.low),
    fmt.temp(day.high),
  );

  /// The numbers, in one plain line under the speech.
  String facts() {
    final day = forecast.today(now);
    final change = changeSinceYesterday(forecast, now);
    return _join([
      l.factsNow(
        fmt.temp(forecast.now(now).temp),
        fmt.temp(day.low),
        fmt.temp(day.high),
      ),
      if (change != null)
        if (change.abs() < 1.5)
          l.sameAsYesterday
        else if (change > 0)
          l.warmerThanYesterday('${fmt.degreesApart(change)}°')
        else
          l.colderThanYesterday('${fmt.degreesApart(-change)}°'),
    ]);
  }
}

extension PresenterName on Presenter {
  /// What they say to a poke. There are three answers, taken in turn.
  String poked(AppLocalizations l, int times) =>
      l.sayPoked(name, '${times % 3}');

  String label(AppLocalizations l) => switch (this) {
    Presenter.nori => l.presenterNori,
    Presenter.paige => l.presenterPaige,
    Presenter.puff => l.presenterPuff,
    Presenter.none => l.presenterNone,
  };
}
