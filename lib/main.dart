import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';
import 'pages/home_page.dart';
import 'services/open_meteo.dart';
import 'state/app_model.dart';
import 'widgets/look.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final locale = WidgetsBinding.instance.platformDispatcher.locale;
  final model = AppModel(
    prefs: await SharedPreferences.getInstance(),
    api: OpenMeteo(),
    language: locale.languageCode,
    simplifiedChinese:
        locale.languageCode == 'zh' &&
        locale.scriptCode != 'Hant' &&
        !const {'TW', 'HK', 'MO'}.contains(locale.countryCode),
    countryCode: locale.countryCode,
  );
  runApp(WeatherApp(model: model));
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key, required this.model, this.locale});

  final AppModel model;
  final Locale? locale;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, home) => CupertinoApp(
      title: 'Flutter Weather',
      debugShowCheckedModeBanner: false,
      locale: locale,
      theme: CupertinoThemeData(
        brightness: Brightness.dark,
        primaryColor: Look.of(model.settings.presenter).tint,
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
    child: HomePage(model: model),
  );
}
