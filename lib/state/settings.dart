enum WindUnit { kmh, mph, ms }

enum ClockStyle { system, h12, h24 }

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
  });

  final bool fahrenheit;
  final WindUnit wind;
  final ClockStyle clock;
  final Presenter presenter;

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
  }) => Settings(
    fahrenheit: fahrenheit ?? this.fahrenheit,
    wind: wind ?? this.wind,
    clock: clock ?? this.clock,
    presenter: presenter ?? this.presenter,
  );

  factory Settings.fromJson(Map<String, dynamic> json) => Settings(
    fahrenheit: json['fahrenheit'] as bool? ?? false,
    wind: WindUnit.values.asNameMap()[json['wind']] ?? WindUnit.kmh,
    clock: ClockStyle.values.asNameMap()[json['clock']] ?? ClockStyle.system,
    presenter:
        Presenter.values.asNameMap()[json['presenter']] ?? Presenter.nori,
  );

  Map<String, dynamic> toJson() => {
    'fahrenheit': fahrenheit,
    'wind': wind.name,
    'clock': clock.name,
    'presenter': presenter.name,
  };
}
