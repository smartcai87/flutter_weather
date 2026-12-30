enum WindUnit { kmh, mph, ms }

enum ClockStyle { system, h12, h24 }

enum AppLanguage { system, en, zh }

/// Who reads the weather out. The names double as the `who` in the texts.
enum Presenter {
  nori,
  paige,
  puff,

  /// Words only.
  none;

  /// Tapping goes round the people; [none] is only chosen in the settings.
  Presenter get next => switch (this) {
    nori => paige,
    paige => puff,
    puff || none => nori,
  };
}

class Settings {
  const Settings({
    this.fahrenheit = false,
    this.wind = WindUnit.kmh,
    this.clock = ClockStyle.system,
    this.presenter = Presenter.nori,
    this.language = AppLanguage.system,
  });

  final bool fahrenheit;
  final WindUnit wind;
  final ClockStyle clock;
  final Presenter presenter;
  final AppLanguage language;

  /// What people in [countryCode] expect before they touch a setting.
  factory Settings.forCountry(String? countryCode) {
    const fahrenheit = {'US', 'BS', 'BZ', 'FM', 'KY', 'LR', 'MH', 'PW'};
    const mph = {...fahrenheit, 'GB'};
    return Settings(
      fahrenheit: fahrenheit.contains(countryCode),
      wind: mph.contains(countryCode) ? WindUnit.mph : WindUnit.kmh,
    );
  }

  Settings copyWith({
    bool? fahrenheit,
    WindUnit? wind,
    ClockStyle? clock,
    Presenter? presenter,
    AppLanguage? language,
  }) => Settings(
    fahrenheit: fahrenheit ?? this.fahrenheit,
    wind: wind ?? this.wind,
    clock: clock ?? this.clock,
    presenter: presenter ?? this.presenter,
    language: language ?? this.language,
  );

  factory Settings.fromJson(Map<String, dynamic> json) => Settings(
    fahrenheit: json['fahrenheit'] as bool? ?? false,
    wind: WindUnit.values.asNameMap()[json['wind']] ?? WindUnit.kmh,
    clock: ClockStyle.values.asNameMap()[json['clock']] ?? ClockStyle.system,
    presenter:
        Presenter.values.asNameMap()[json['presenter']] ?? Presenter.nori,
    language:
        AppLanguage.values.asNameMap()[json['language']] ?? AppLanguage.system,
  );

  Map<String, dynamic> toJson() => {
    'fahrenheit': fahrenheit,
    'wind': wind.name,
    'clock': clock.name,
    'presenter': presenter.name,
    'language': language.name,
  };
}
