import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../state/app_model.dart';
import '../widgets/backdrop.dart';
import '../widgets/glass_bar.dart';
import '../widgets/look.dart';
import '../widgets/sky_state.dart';
import 'cities_page.dart';
import 'city_view.dart';
import 'settings_page.dart';
import 'welcome_view.dart';

/// One room, with a page per place in front of it.
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.model});

  final AppModel model;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  late final PageController _pages = PageController(
    initialPage: widget.model.index,
  );

  /// The hour being looked at while the strip is held, otherwise null.
  final _peek = ValueNotifier<DateTime?>(null);

  /// Days from today being read out.
  final _day = ValueNotifier<int>(0);

  /// Whether the dark desk has scrolled up behind the status bar.
  final _desk = ValueNotifier<bool>(false);

  AppModel get _model => widget.model;

  void _setPeek(DateTime? time) {
    if (mounted) _peek.value = time;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _model.addListener(_followSelection);
    // Not before the frame: it tells the whole app, which is still building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _model.resume();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _model.removeListener(_followSelection);
    _pages.dispose();
    _peek.dispose();
    _day.dispose();
    _desk.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _model.resume();
  }

  /// Turns the page when a city was picked somewhere else.
  void _followSelection() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pages.hasClients) return;
      if (_pages.page?.round() != _model.index &&
          !_pages.position.isScrollingNotifier.value) {
        _pages.jumpToPage(_model.index);
      }
    });
  }

  SkyState _sky(DateTime? peek) {
    final place = _model.selected;
    final forecast = place == null ? null : _model.forecastOf(place);
    if (forecast == null) return const SkyState();
    return SkyState.of(
      forecast,
      forecast.shown(_model.now(), day: _day.value, peek: peek),
    );
  }

  void _showCities({bool search = false}) => showCupertinoSheet<void>(
    context: context,
    scrollableBuilder: (_, controller) => CitiesPage(
      model: _model,
      controller: controller,
      startSearching: search,
    ),
  );

  void _showSettings() => showCupertinoSheet<void>(
    context: context,
    scrollableBuilder: (_, controller) =>
        SettingsPage(model: _model, controller: controller),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_model, _peek, _day]),
    builder: (context, _) {
      final sky = _sky(_peek.value);
      return TweenAnimationBuilder<Look>(
        tween: LookTween(
          end: Look.of(_model.settings.presenter, night: sky.sunHeight < 0),
        ),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 350),
        builder: (context, look, _) => ValueListenableBuilder(
          valueListenable: _desk,
          builder: (context, desk, _) =>
              _scene(look, sky, dark: desk || look.night > 0.5),
        ),
      );
    },
  );

  /// [dark] is about the top edge: what the status bar and buttons sit on.
  Widget _scene(Look look, SkyState sky, {required bool dark}) {
    final places = _model.places;
    return Stack(
      fit: StackFit.expand,
      children: [
        AnnotatedRegion<SystemUiOverlayStyle>(
          value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
          child: Backdrop(look: look, sky: sky),
        ),
        if (places.isEmpty)
          WelcomeView(
            model: _model,
            look: look,
            onSettings: _showSettings,
            onSearch: () => _showCities(search: true),
          )
        else ...[
          PageView.builder(
            controller: _pages,
            itemCount: places.length,
            onPageChanged: (i) {
              _peek.value = null;
              _day.value = 0;
              _desk.value = false;
              _model.select(i);
            },
            itemBuilder: (_, i) => CityView(
              key: ValueKey(places[i].id),
              model: _model,
              place: places[i],
              look: look,
              pages: _pages,
              page: i,
              day: i == _model.index ? _day.value : 0,
              onDay: (day) => _day.value = day,
              peek: _peek,
              onPeek: _setPeek,
              onCities: _showCities,
              onDesk: (behind) => _desk.value = behind,
            ),
          ),
          Align(
            alignment: Alignment.topRight,
            child: SafeArea(
              minimum: const EdgeInsets.only(top: 14, right: 16),
              child: GlassBar(
                dark: dark,
                onCities: _showCities,
                onSettings: _showSettings,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
