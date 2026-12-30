import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:rive/rive.dart' as rive;
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';
import 'pages/home_page.dart';
import 'services/native.dart';
import 'services/open_meteo.dart';
import 'state/app_model.dart';
import 'widgets/look.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (await rive.RiveNative.init() case rive.RiveNativeInitFailed(
    :final message,
  )) {
    debugPrint('Using the still presenter: $message');
  }
  final model = AppModel(
    prefs: await SharedPreferences.getInstance(),
    api: OpenMeteo(
      weatherKit: defaultTargetPlatform == TargetPlatform.iOS
          ? const Native()
          : null,
    ),
    countryCode: WidgetsBinding.instance.platformDispatcher.locale.countryCode,
  );
  runApp(WeatherApp(model: model));
}

class WeatherApp extends StatefulWidget {
  const WeatherApp({super.key, required this.model, this.locale});

  final AppModel model;

  /// Overrides the device language list in previews and tests.
  final Locale? locale;

  @override
  State<WeatherApp> createState() => _WeatherAppState();
}

class _WeatherAppState extends State<WeatherApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _readLanguages();
  }

  @override
  void didUpdateWidget(WeatherApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.model != oldWidget.model || widget.locale != oldWidget.locale) {
      _readLanguages();
    }
  }

  @override
  void didChangeLocales(List<Locale>? locales) => _readLanguages();

  void _readLanguages() {
    final preferred = widget.locale == null
        ? WidgetsBinding.instance.platformDispatcher.locales
        : [widget.locale!];
    final resolved = basicLocaleListResolution(
      preferred,
      AppLocalizations.supportedLocales,
    );
    widget.model.setSystemLanguage(resolved.languageCode);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.model,
    builder: (context, home) => CupertinoApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      locale: Locale(widget.model.language),
      theme: CupertinoThemeData(
        brightness: Brightness.dark,
        primaryColor: Look.of(widget.model.settings.presenter).tint,
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
    child: HomePage(model: widget.model),
  );
}
