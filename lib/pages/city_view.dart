import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/forecast.dart';
import '../models/place.dart';
import '../state/app_model.dart';
import '../state/settings.dart';
import '../utils/fmt.dart';
import '../utils/script.dart';
import '../widgets/details.dart';
import '../widgets/glass_bar.dart';
import '../widgets/look.dart';
import '../widgets/presenter_art.dart';
import '../widgets/sky_state.dart';
import '../widgets/stage.dart';
import '../widgets/time_strip.dart';

/// One place: the presenter's speech, the presenter, and the desk, which goes
/// on below the screen with the days ahead and the numbers.
class CityView extends StatefulWidget {
  const CityView({
    super.key,
    required this.model,
    required this.place,
    required this.look,
    required this.pages,
    required this.page,
    required this.day,
    required this.onDay,
    required this.peek,
    required this.onPeek,
    required this.onCities,
    required this.onDesk,
  });

  final AppModel model;
  final Place place;
  final Look look;

  /// Where this view is in the pager, so the presenter can stand still while
  /// the pages move past.
  final PageController pages;
  final int page;

  /// Days from today being read out.
  final int day;
  final ValueChanged<int> onDay;

  final ValueNotifier<DateTime?> peek;
  final ValueChanged<DateTime?> onPeek;
  final VoidCallback onCities;

  /// Told whether the desk has scrolled up behind the status bar.
  final ValueChanged<bool> onDesk;

  @override
  State<CityView> createState() => _CityViewState();
}

class _CityViewState extends State<CityView> {
  static const _margin = 20.0;
  static const _deskTop = 44.0 + TimeStrip.height + 12;

  final _scroll = ScrollController(keepScrollOffset: false);
  final _deskKey = GlobalKey();
  final _poke = Poke();

  AppModel get _model => widget.model;

  /// Landscape has nothing at the top to keep clear of, but text still needs
  /// some air there.
  EdgeInsets get _safe {
    final p = MediaQuery.paddingOf(context);
    return p.copyWith(top: math.max(p.top, 14));
  }

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_watchDesk);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _poke.dispose();
    super.dispose();
  }

  void _watchDesk() {
    final box = _deskKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached) return;
    widget.onDesk(
      box.localToGlobal(Offset.zero).dy <
          MediaQuery.paddingOf(context).top + GlassBar.size.height / 2,
    );
  }

  void _read(int day) {
    _poke.forget();
    widget.onDay(day == widget.day ? 0 : day);
    // Back up to whoever is reading it.
    final still = MediaQuery.disableAnimationsOf(context);
    if (still) {
      _scroll.jumpTo(0);
    } else {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _nextPresenter() {
    _poke.forget(); // Nobody poked the one who is coming.
    final s = _model.settings;
    _model.updateSettings(s.copyWith(presenter: s.presenter.next));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => CustomScrollView(
      controller: _scroll,
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      slivers: [
        SliverPadding(padding: EdgeInsets.only(top: _safe.top)),
        CupertinoSliverRefreshControl(
          onRefresh: () => _model.refresh(widget.place, force: true),
        ),
        ..._content(box.biggest),
      ],
    ),
  );

  List<Widget> _content(Size view) {
    final l = AppLocalizations.of(context);
    final safe = _safe;
    final fmt = Fmt.of(context, _model.settings);
    final who = _model.settings.presenter;
    final forecast = _model.forecastOf(widget.place);
    final now = _model.now();

    // The desk ends just short of the screen, so its next line shows.
    final room = view.height - safe.top - _deskTop - safe.bottom - 30;

    if (forecast == null) {
      final failed =
          _model.hasFailed(widget.place) && !_model.isLoading(widget.place);
      final line = failed ? l.sayFailed(who.name) : l.sayWait(who.name);
      return [
        SliverToBoxAdapter(
          child: ValueListenableBuilder(
            valueListenable: _poke,
            builder: (_, poke, _) => _Room(
              view: view,
              // The same as with a forecast, so nobody jumps when it arrives.
              height: room,
              header: _header(null),
              speech: _speech(
                poke == null ? line : who.poked(l, poke),
                view,
                view.height * 0.3,
                resting: line,
              ),
              below: failed
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.loadFailedBody,
                          style: Ink.label.copyWith(color: widget.look.soft),
                        ),
                        const SizedBox(height: 14),
                        CupertinoButton(
                          color: widget.look.desk,
                          onPressed: () =>
                              _model.refresh(widget.place, force: true),
                          child: Text(l.retry, style: Ink.title),
                        ),
                      ],
                    )
                  : null,
              stage: _stage(
                poke == null ? line : who.poked(l, poke),
                Mood.calm,
                null,
                poke,
              ),
            ),
          ),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: ColoredBox(color: widget.look.desk),
        ),
      ];
    }

    final script = Script(
      l: l,
      fmt: fmt,
      presenter: who,
      forecast: forecast,
      now: now,
    );
    final days = forecast.daysFrom(now);
    final day = widget.day < days.length ? widget.day : 0;
    final hours = day == 0
        ? forecast.hoursFrom(now)
        : forecast.hoursFrom(days[day].start.add(const Duration(minutes: 1)));
    final resting = day == 0 ? script.today() : script.on(days[day]);
    final from = day == 0 ? now : days[day].start;

    return [
      SliverToBoxAdapter(
        child: ListenableBuilder(
          listenable: Listenable.merge([widget.peek, _poke]),
          builder: (_, _) {
            final peek = widget.peek.value;
            // Whoever drags the strip wants the weather.
            final poke = peek == null ? _poke.value : null;
            final line = peek != null
                ? script.at(peek)
                : poke != null
                ? who.poked(l, poke)
                : resting;
            final moment = forecast.shown(now, day: day, peek: peek);
            final sky = SkyState.of(forecast, moment);
            return _Room(
              view: view,
              height: room,
              header: _header(
                _when(l, fmt, forecast, now, peek ?? (day == 0 ? null : from)),
              ),
              speech: _speech(line, view, room * 0.36, resting: resting),
              below: AnimatedOpacity(
                opacity: peek == null && day == 0 ? 1 : 0,
                duration: const Duration(milliseconds: 160),
                child: Text(
                  script.facts(),
                  style: Ink.body.copyWith(
                    fontSize: 15,
                    color: widget.look.soft,
                  ),
                ),
              ),
              stage: _stage(
                line,
                Mood.of(
                  moment,
                  sunHeight: sky.sunHeight,
                  hour: forecast.local(moment.time).hour,
                ),
                sky,
                poke,
              ),
            );
          },
        ),
      ),
      SliverToBoxAdapter(
        child: DecoratedBox(
          key: _deskKey,
          decoration: BoxDecoration(
            color: widget.look.desk,
            // Scrolling past the end shows more desk, not the room.
            boxShadow: [
              BoxShadow(color: widget.look.desk, offset: const Offset(0, 600)),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              _margin + safe.left,
              0,
              _margin + safe.right,
              24 + safe.bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 44, child: _plate(l, who, day)),
                if (hours.length < 2)
                  const SizedBox(height: TimeStrip.height)
                else
                  ValueListenableBuilder(
                    valueListenable: widget.peek,
                    builder: (_, peek, _) => TimeStrip(
                      forecast: forecast,
                      hours: hours,
                      now: from,
                      fmt: fmt,
                      tint: widget.look.tint,
                      peek: peek,
                      onPeek: widget.onPeek,
                    ),
                  ),
                const SizedBox(height: 12),
                _more(l, fmt, forecast, now, days, day, view),
              ],
            ),
          ),
        ),
      ),
    ];
  }

  /// The name plate, which is also how to call the next presenter, and what
  /// the strip can do.
  Widget _plate(AppLocalizations l, Presenter who, int day) {
    final hint = Ink.label.copyWith(color: widget.look.tint);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (who == Presenter.none)
            Text(l.next24Hours, style: Ink.title.copyWith(fontSize: 15))
          else
            Flexible(
              flex: 3,
              child: CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: _nextPresenter,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        l.presenterIs(who.label(l)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Ink.title.copyWith(fontSize: 15),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      CupertinoIcons.arrow_2_circlepath,
                      size: 15,
                      color: widget.look.tint,
                      semanticLabel: l.presenterNext,
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(width: 12),
          Flexible(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              widthFactor: 1,
              child: day == 0
                  ? ExcludeSemantics(
                      child: Text(
                        l.dragHint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: hint,
                      ),
                    )
                  : CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => widget.onDay(0),
                      child: Text(
                        l.backToToday,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: hint.copyWith(
                          color: Ink.strong,
                          decoration: TextDecoration.underline,
                          decorationColor: Ink.strong,
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _more(
    AppLocalizations l,
    Fmt fmt,
    Forecast forecast,
    DateTime now,
    List<Day> days,
    int day,
    Size view,
  ) {
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.nextDays, style: Ink.label.copyWith(color: widget.look.tint)),
        const SizedBox(height: 4),
        DayList(
          forecast: forecast,
          days: days,
          fmt: fmt,
          tint: widget.look.tint,
          selected: day,
          onSelect: _read,
        ),
      ],
    );
    final details = Details(forecast: forecast, now: now, fmt: fmt);
    final footer = _footer(l, fmt, forecast);
    if (view.width < 700) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [list, const SizedBox(height: 28), details, footer],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: list),
        const SizedBox(width: 40),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [details, footer],
          ),
        ),
      ],
    );
  }

  /// Keep the attribution attached to the displayed forecast, even offline.
  Widget _footer(AppLocalizations l, Fmt fmt, Forecast forecast) {
    final at = fmt.clock(forecast.fetchedAt.toLocal());
    final stale = _model.hasFailed(widget.place);
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        children: [
          Text(stale ? l.offlineSince(at) : l.updatedAt(at), style: Ink.label),
          if (forecast.appleLegal case final url?)
            CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              onPressed: () => _model.native.openUrl(url),
              child: Image.network(
                forecast.appleMark!,
                height: 18,
                semanticLabel: 'Apple Weather',
                errorBuilder: (_, _, _) =>
                    const Text(' Weather', style: Ink.label),
              ),
            ),
          if (forecast.appleLegal == null || forecast.aqi != null)
            CupertinoButton(
              minimumSize: const Size(44, 44),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              onPressed: () => _model.native.openUrl('https://open-meteo.com/'),
              child: Text(
                forecast.appleLegal == null
                    ? l.weatherData
                    : 'AQI · Open-Meteo.com',
                style: Ink.label.copyWith(
                  decoration: TextDecoration.underline,
                  decorationColor: Ink.soft,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _header(String? when) {
    final l = AppLocalizations.of(context);
    final place = widget.place;
    final look = widget.look;
    return CupertinoButton(
      padding: EdgeInsets.zero,
      alignment: Alignment.centerLeft,
      onPressed: widget.onCities,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (place.isHere) ...[
                Icon(
                  CupertinoIcons.location_fill,
                  color: look.ink,
                  size: 15,
                  semanticLabel: l.myLocation,
                ),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  place.name.isEmpty ? l.myLocation : place.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Ink.title.copyWith(fontSize: 19, color: look.ink),
                ),
              ),
            ],
          ),
          if (when != null)
            Text(
              when,
              style: Ink.label.copyWith(
                color: look.soft,
                fontFeatures: Ink.figures,
              ),
            ),
        ],
      ),
    );
  }

  /// The place's own clock, and how far it is from the reader's.
  String _when(
    AppLocalizations l,
    Fmt fmt,
    Forecast forecast,
    DateTime now,
    DateTime? other,
  ) {
    final local = forecast.local(other ?? now);
    final clock = '${fmt.weekdayLong(local)} ${fmt.clock(local)}';
    if (other != null) {
      return other == widget.peek.value ? clock : fmt.weekdayLong(local);
    }
    final apart = forecast.utcOffset - now.timeZoneOffset;
    if (apart == Duration.zero) return clock;
    final hours = apart.inMinutes.abs() / 60;
    final text = hours == hours.roundToDouble() ? '${hours.round()}' : '$hours';
    return '$clock · ${apart.isNegative ? l.hoursBehind(text) : l.hoursAhead(text)}';
  }

  /// As large as fits in [height]. While dragging, the size and the space stay
  /// those of the [resting] line, so nothing jumps.
  Widget _speech(String line, Size view, double height, {String? resting}) {
    final safe = MediaQuery.paddingOf(context);
    final wide = _Room.isWide(view);
    final width =
        (view.width - safe.horizontal - _margin * 2) *
            (wide ? _Room.textShare : 1) -
        1;
    final scaler = MediaQuery.textScalerOf(context);
    final base = TextStyle(
      fontWeight: FontWeight.w600,
      height: 1.38,
      letterSpacing: -0.2,
      fontFamily: DefaultTextStyle.of(context).style.fontFamily,
    );
    var size = 30.0;
    var tall = 0.0;
    for (; size >= 20; size -= 2) {
      final painter = TextPainter(
        text: TextSpan(
          text: resting ?? line,
          style: base.copyWith(fontSize: size),
        ),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        locale: Localizations.localeOf(context),
      )..layout(maxWidth: width);
      tall = painter.height;
      painter.dispose();
      if (tall <= height || size == 20) break;
    }
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: tall.ceilToDouble()),
      child: Text(
        line,
        style: base.copyWith(fontSize: size, color: widget.look.ink),
      ),
    );
  }

  Widget _stage(String line, Mood mood, SkyState? sky, int? poke) {
    final who = _model.settings.presenter;
    return ExcludeSemantics(
      // Poking them is for fun: the forecast is in the words and the numbers.
      child: AnimatedBuilder(
        animation: widget.pages,
        builder: (context, child) {
          // Not `pages.page`: while the phone is being turned it still
          // clamps to the old width, and the presenter would vanish.
          final position = widget.pages.hasClients
              ? widget.pages.position
              : null;
          final width = position != null && position.hasViewportDimension
              ? position.viewportDimension
              : MediaQuery.sizeOf(context).width;
          final at = position != null && position.hasPixels
              ? position.pixels / width
              : widget.page.toDouble();
          final away = at - widget.page;
          // One presenter for every city: the page slides, they don't.
          final visible = away.abs() < 0.5;
          return TickerMode(
            enabled: visible,
            child: Opacity(
              opacity: visible ? 1 : 0,
              child: Transform.translate(
                offset: Offset(away * width, 0),
                child: child,
              ),
            ),
          );
        },
        child: Stage(
          presenter: who,
          look: widget.look,
          line: line,
          mood: mood,
          sky: sky,
          poke: poke,
          onPoke: who == Presenter.none ? null : () => _poke.poke(who),
        ),
      ),
    );
  }
}

/// The part above the desk: words over the presenter, or beside them when the
/// screen is wide.
class _Room extends StatelessWidget {
  const _Room({
    required this.view,
    required this.height,
    required this.header,
    required this.speech,
    required this.below,
    required this.stage,
  });

  static const textShare = 0.56;

  /// Landscape, or an unfolded screen.
  static bool isWide(Size view) => view.width >= 700;

  final Size view;

  /// Grows past this only when the words need it.
  final double height;
  final Widget header;
  final Widget speech;
  final Widget? below;
  final Widget stage;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    final words = [
      Padding(
        // Clear of the buttons in the corner.
        padding: EdgeInsets.only(right: isWide(view) ? 0 : GlassBar.size.width),
        child: header,
      ),
      const SizedBox(height: 12),
      speech,
      if (below case final below?) ...[const SizedBox(height: 10), below],
      const SizedBox(height: 12),
    ];
    // Something this small would only look like clutter.
    const smallest = 150.0;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: math.max(0, height)),
      child: IntrinsicHeight(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            _CityViewState._margin + safe.left,
            2,
            _CityViewState._margin + safe.right,
            0,
          ),
          child: isWide(view)
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: (textShare * 100).round(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: words,
                      ),
                    ),
                    Expanded(
                      flex: 100 - (textShare * 100).round(),
                      child: Padding(
                        // An umbrella would reach the buttons in the corner.
                        padding: const EdgeInsets.only(right: 24),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: smallest,
                          ),
                          child: stage,
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...words,
                    Expanded(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: smallest),
                        child: stage,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
