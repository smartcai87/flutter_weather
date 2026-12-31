import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart'
    show
        LicenseEntryWithLineBreaks,
        LicenseRegistry,
        TargetPlatform,
        defaultTargetPlatform;
import 'package:flutter/services.dart';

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
  static const _site = 'https://smartcai87.github.io/flutter_weather';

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
            _Choice<AppLanguage>(
              label: l.language,
              value: s.language,
              options: {
                AppLanguage.system: l.languageSystem,
                AppLanguage.en: l.languageEnglish,
                AppLanguage.zh: l.languageChinese,
              },
              onChanged: (v) => model.updateSettings(s.copyWith(language: v)),
            ),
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
            Text(l.projectSummary, style: Ink.body),
            const SizedBox(height: 8),
            Text(l.privacy, style: Ink.body),
            _link(
              l.privacyPolicy,
              l.localeName.startsWith('zh')
                  ? '$_site/privacy.html'
                  : '$_site/privacy-en.html',
            ),
            _link(
              l.sourceCode,
              'https://github.com/smartcai87/flutter_weather',
            ),
            _action(l.codeLicence, () => _showCodeLicence(context, desk)),
            _action(l.packageLicences, () => _showPackages(context, desk)),
            const SizedBox(height: 18),
            Text(l.artworkHeading, style: Ink.label),
            const SizedBox(height: 8),
            Text(l.artworkScope, style: Ink.body),
            for (final who in Presenter.values)
              if (who != Presenter.none)
                _action(
                  _creditsTitle(l, who),
                  () => _showCredits(context, desk, who),
                ),
            if (defaultTargetPlatform == TargetPlatform.iOS)
              _link(
                ' Weather',
                'https://weatherkit.apple.com/legal-attribution.html',
              ),
          ],
        ),
      ),
    );
  }

  static const _documentStyle = TextStyle(
    color: Ink.strong,
    fontSize: 15,
    height: 1.4,
  );

  void _showCodeLicence(BuildContext context, Color desk) {
    _showDocuments(
      context,
      desk,
      title: (l) => l.codeLicence,
      load: rootBundle.loadString('LICENSE'),
      content: (l, scroll, licence) => ListView(
        controller: scroll,
        padding: const EdgeInsets.all(20),
        children: [
          Text(l.licenceScope, style: Ink.body),
          const SizedBox(height: 18),
          const Hairline(),
          const SizedBox(height: 18),
          Text(licence.trim(), style: _documentStyle),
        ],
      ),
    );
  }

  // Flutter includes the app's own LICENSE in the registry too. It has a
  // separate entry above, so show only dependency notices here.
  Future<Map<String, List<String>>> _packageNotices() async {
    final packages = <String, List<String>>{};
    await for (final entry in LicenseRegistry.licenses) {
      final text = entry is LicenseEntryWithLineBreaks
          ? entry.text
          : entry.paragraphs.map((p) => p.text).join('\n\n');
      for (final name in entry.packages) {
        if (name != 'flutter_weather') {
          (packages[name] ??= []).add(text.trim());
        }
      }
    }
    return packages;
  }

  void _showPackages(BuildContext context, Color desk) {
    _showDocuments(
      context,
      desk,
      title: (l) => l.packageLicences,
      load: _packageNotices(),
      content: (l, scroll, packages) {
        final names = packages.keys.toList()..sort();
        return ListView.builder(
          controller: scroll,
          padding: const EdgeInsets.all(20),
          itemCount: names.length,
          itemBuilder: (context, index) {
            final name = names[index];
            return _action(
              name,
              () => _showDocuments(
                context,
                desk,
                title: (_) => name,
                load: Future.value(packages[name]!),
                content: (_, controller, texts) => ListView.separated(
                  controller: controller,
                  padding: const EdgeInsets.all(20),
                  itemCount: texts.length,
                  separatorBuilder: (_, _) => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 18),
                    child: Hairline(),
                  ),
                  itemBuilder: (_, i) => Text(texts[i], style: _documentStyle),
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _creditsTitle(AppLocalizations l, Presenter who) => switch (who) {
    Presenter.nori => l.artworkCredits,
    Presenter.paige => l.paigeCredits,
    Presenter.puff => l.puffCredits,
    Presenter.none => throw ArgumentError.value(who),
  };

  void _showCredits(BuildContext context, Color desk, Presenter who) {
    final path = switch (who) {
      Presenter.nori => 'tool/dafeiyu_preview',
      Presenter.paige => 'tool/paige_rive',
      Presenter.puff => 'tool/puff_rive',
      Presenter.none => throw ArgumentError.value(who),
    };
    // The sheet may stay open during a system language change. The original
    // licence files are always available, in their original languages.
    final paths = [
      '$path/NOTICE.txt',
      '$path/NOTICE.en.txt',
      if (who == Presenter.nori) ...[
        '$path/licenses/YunYueSama/LICENSE',
        '$path/licenses/YunYueSama/ASSET_LICENSE.md',
        '$path/licenses/CC-BY-NC-SA-4.0.txt',
      ],
    ];
    _showDocuments(
      context,
      desk,
      title: (l) => _creditsTitle(l, who),
      load: Future.wait(paths.map(rootBundle.loadString)),
      content: (l, scroll, documents) => ListView(
        controller: scroll,
        padding: const EdgeInsets.all(20),
        children: [
          Center(child: PresenterFace(who, size: 76)),
          const SizedBox(height: 18),
          Text(
            documents[l.localeName == 'zh' ? 0 : 1].trim(),
            style: _documentStyle,
          ),
          if (who == Presenter.nori) ...[
            const SizedBox(height: 24),
            Text(l.originalLicences, style: Ink.title),
            for (final document in documents.skip(2)) ...[
              const SizedBox(height: 18),
              const Hairline(),
              const SizedBox(height: 18),
              Text(document.trim(), style: _documentStyle),
            ],
          ],
        ],
      ),
    );
  }

  void _showDocuments<T extends Object>(
    BuildContext context,
    Color desk, {
    required String Function(AppLocalizations) title,
    required Future<T> load,
    required Widget Function(AppLocalizations, ScrollController, T) content,
  }) {
    showCupertinoSheet<void>(
      context: context,
      scrollableBuilder: (context, scroll) {
        final l = AppLocalizations.of(context);
        return CupertinoPageScaffold(
          backgroundColor: desk,
          navigationBar: CupertinoNavigationBar(
            automaticallyImplyLeading: false,
            backgroundColor: desk,
            middle: Text(
              title(l),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => CupertinoSheetRoute.popSheet(context),
              child: Text(l.done),
            ),
          ),
          child: SafeArea(
            child: FutureBuilder<T>(
              future: load,
              builder: (_, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(l.licenceLoadFailed, style: Ink.body),
                  );
                }
                if (snapshot.data case final data?) {
                  return content(l, scroll, data);
                }
                return const Center(child: CupertinoActivityIndicator());
              },
            ),
          ),
        );
      },
    );
  }

  Widget _link(String text, String url) =>
      _action(text, () => model.native.openUrl(url));

  Widget _action(String text, VoidCallback onPressed) => Align(
    alignment: Alignment.centerLeft,
    child: CupertinoButton(
      padding: EdgeInsets.zero,
      minimumSize: const Size(44, 44),
      onPressed: onPressed,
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
