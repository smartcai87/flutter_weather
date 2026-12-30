import 'package:cupertino_ui/cupertino_ui.dart';

import '../l10n/app_localizations.dart';
import '../state/app_model.dart';
import '../state/settings.dart';
import '../utils/script.dart';
import '../widgets/look.dart';
import '../widgets/stage.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.model,
    required this.controller,
  });

  final AppModel model;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) => _page(context),
  );

  Widget _page(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = model.settings;
    final desk = Look.of(s.presenter).desk;
    return CupertinoPageScaffold(
      backgroundColor: desk,
      navigationBar: CupertinoNavigationBar(
        automaticallyImplyLeading: false,
        backgroundColor: desk,
        border: null,
        middle: Text(l.settings),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => CupertinoSheetRoute.popSheet(context),
          child: Icon(
            CupertinoIcons.xmark_circle_fill,
            color: Ink.soft,
            size: 28,
            semanticLabel: l.done,
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: ListView(
          controller: controller,
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            24 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            Text(l.presenter, style: Ink.label),
            const SizedBox(height: 10),
            PresenterPicker(
              selected: s.presenter,
              onSelect: (who) =>
                  model.updateSettings(s.copyWith(presenter: who)),
            ),
            const SizedBox(height: 26),
            _Choice<bool>(
              label: l.temperature,
              value: s.fahrenheit,
              options: const {false: '°C', true: '°F'},
              onChanged: (v) => model.updateSettings(s.copyWith(fahrenheit: v)),
            ),
            _Choice<WindUnit>(
              label: l.wind,
              value: s.wind,
              options: const {
                WindUnit.kmh: 'km/h',
                WindUnit.mph: 'mph',
                WindUnit.ms: 'm/s',
              },
              onChanged: (v) => model.updateSettings(s.copyWith(wind: v)),
            ),
            _Choice<ClockStyle>(
              label: l.clock,
              value: s.clock,
              options: {
                ClockStyle.system: l.clockSystem,
                ClockStyle.h12: l.clock12,
                ClockStyle.h24: l.clock24,
              },
              onChanged: (v) => model.updateSettings(s.copyWith(clock: v)),
            ),
            const SizedBox(height: 12),
            Text(l.about, style: Ink.label),
            const SizedBox(height: 8),
            Text(l.privacy, style: Ink.body),
            const SizedBox(height: 8),
            _link(l.weatherData, 'https://open-meteo.com/'),
            _link(l.placeData, 'https://www.geonames.org/'),
            _link(l.airData, 'https://atmosphere.copernicus.eu/'),
            _link(
              l.dataLicence,
              'https://creativecommons.org/licenses/by/4.0/',
            ),
          ],
        ),
      ),
    );
  }

  Widget _link(String text, String url) => Align(
    alignment: Alignment.centerLeft,
    child: CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: const Size(44, 44),
      onPressed: () => model.native.openUrl(url),
      child: Text(text),
    ),
  );
}

/// Three faces, and the choice to do without one.
class PresenterPicker extends StatelessWidget {
  const PresenterPicker({
    super.key,
    required this.selected,
    required this.onSelect,
    this.withNone = true,
    this.color = Ink.strong,
  });

  final Presenter selected;
  final ValueChanged<Presenter> onSelect;
  final bool withNone;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final who in Presenter.values)
          if (withNone || who != Presenter.none)
            Expanded(
              child: Semantics(
                selected: who == selected,
                inMutuallyExclusiveGroup: true,
                child: CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => onSelect(who),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: who == selected
                                ? color
                                : const Color(0x00000000),
                            width: 2.5,
                          ),
                        ),
                        child: who == Presenter.none
                            ? Container(
                                width: 62,
                                height: 62,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Ink.line,
                                ),
                                child: Icon(
                                  CupertinoIcons.text_alignleft,
                                  color: color,
                                  size: 24,
                                ),
                              )
                            : PresenterFace(who, size: 62),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        who.label(l),
                        textAlign: TextAlign.center,
                        style: Ink.label.copyWith(
                          color: color,
                          fontWeight: who == selected
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

class _Choice<T extends Object> extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: Ink.label),
        const SizedBox(height: 8),
        CupertinoSlidingSegmentedControl<T>(
          groupValue: value,
          thumbColor: const Color(0x4DFFFFFF),
          children: {
            for (final MapEntry(:key, value: text) in options.entries)
              key: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Text(text, style: Ink.body.copyWith(fontSize: 15)),
              ),
          },
          onValueChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ],
    ),
  );
}
