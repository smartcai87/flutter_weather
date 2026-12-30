import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/place.dart';
import '../services/open_meteo.dart';
import '../state/app_model.dart';
import '../utils/conditions.dart';
import '../utils/fmt.dart';
import '../widgets/locate_button.dart';
import '../widgets/look.dart';
import '../widgets/sky_state.dart';

/// Saved cities, each on its own clock, and the search that adds more.
class CitiesPage extends StatefulWidget {
  const CitiesPage({
    super.key,
    required this.model,
    required this.controller,
    this.startSearching = false,
  });

  final AppModel model;
  final ScrollController controller;
  final bool startSearching;

  @override
  State<CitiesPage> createState() => _CitiesPageState();
}

class _CitiesPageState extends State<CitiesPage> {
  late final _query = TextEditingController()..addListener(_typed);

  /// The query last searched for, or null if it was interrupted.
  String? _asked = '';
  Timer? _debounce;
  int _request = 0;
  bool _editing = false;
  bool _searching = false;
  bool _failed = false;
  List<Place>? _results;
  String? _language;

  AppModel get _model => widget.model;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = AppLocalizations.of(context).localeName;
    if (_language != null && _language != language) {
      // A reply in the previous language must not replace the new results.
      _request++;
      _results = null;
      _asked = null;
      _typed();
    }
    _language = language;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  /// Listens to the controller, not the field's `onChanged`: finishing a word
  /// in an input method can leave the text as it was, and that is not a change.
  void _typed() {
    // Pinyin and kana on their way to becoming a word are not a query yet.
    final composing = _query.value.composing;
    if (composing.isValid && !composing.isCollapsed) {
      if (_debounce?.isActive ?? false) _asked = null;
      _debounce?.cancel();
      return;
    }
    final query = _query.text.trim();
    if (query == _asked) return; // Only the cursor moved.
    _debounce?.cancel();
    _asked = query;
    final request = ++_request;
    setState(() {
      _failed = false;
      _searching = query.isNotEmpty;
      if (query.isEmpty) _results = null;
    });
    if (query.isEmpty) return;
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      List<Place>? results;
      try {
        results = await _model.search(query);
      } on WeatherException {
        results = null;
      }
      if (!mounted || request != _request) return; // A newer search won.
      setState(() {
        _searching = false;
        _failed = results == null;
        _results = results;
      });
    });
  }

  void _pick(Place place) {
    _model.add(place);
    CupertinoSheetRoute.popSheet(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final desk = Look.of(_model.settings.presenter).desk;
    return ListenableBuilder(
      listenable: _model,
      builder: (context, _) => CupertinoPageScaffold(
        backgroundColor: desk,
        navigationBar: CupertinoNavigationBar(
          automaticallyImplyLeading: false,
          backgroundColor: desk,
          border: null,
          middle: Text(l.cities),
          leading: _model.places.isEmpty
              ? null
              : CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => setState(() => _editing = !_editing),
                  child: Text(_editing ? l.done : l.edit),
                ),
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
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: CupertinoSearchTextField(
                  controller: _query,
                  autofocus: widget.startSearching,
                  placeholder: l.searchCity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 11,
                  ),
                  style: Ink.body.copyWith(height: null),
                ),
              ),
              Expanded(
                child: _query.text.trim().isEmpty ? _saved(l) : _found(l),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _found(AppLocalizations l) {
    final results = _results;
    if (_failed) return _message(l.searchFailed);
    // Old results stay up while the next search runs; an old "nothing" doesn't.
    if (results == null || (results.isEmpty && _searching)) {
      return _searching
          ? const Align(
              alignment: Alignment(0, -0.7),
              child: CupertinoActivityIndicator(),
            )
          : const SizedBox.shrink();
    }
    if (results.isEmpty) return _message(l.noResults(_query.text.trim()));
    return ListView.builder(
      controller: widget.controller,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      itemCount: results.length,
      itemBuilder: (_, i) {
        final place = results[i];
        return CupertinoListTile(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          title: Text(place.name, style: Ink.body),
          subtitle: place.detail.isEmpty
              ? null
              : Text(
                  l.localeName == 'zh'
                      ? place.detail.replaceAll(', ', '，')
                      : place.detail,
                  style: Ink.label,
                ),
          onTap: () => _pick(place),
        );
      },
    );
  }

  Widget _message(String text) => Align(
    alignment: const Alignment(0, -0.6),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Text(text, textAlign: TextAlign.center, style: Ink.body),
    ),
  );

  Widget _saved(AppLocalizations l) {
    final places = _model.places;
    final hasHere = places.any((p) => p.isHere);
    return CustomScrollView(
      controller: widget.controller,
      slivers: [
        if (!hasHere)
          SliverToBoxAdapter(
            child: Align(
              alignment: Alignment.centerLeft,
              child: LocateButton(
                model: _model,
                onFound: () => CupertinoSheetRoute.popSheet(context),
              ),
            ),
          ),
        if (places.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(l.citiesEmpty, style: Ink.label),
            ),
          ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            24 + MediaQuery.paddingOf(context).bottom,
          ),
          sliver: SliverReorderableList(
            itemCount: places.length,
            onReorderItem: (from, to) {
              // The device's location always stays first.
              if (hasHere && from == 0) return;
              _model.move(from, hasHere && to == 0 ? 1 : to);
            },
            itemBuilder: (_, i) => _CityRow(
              key: ValueKey(places[i].id),
              model: _model,
              place: places[i],
              index: i,
              editing: _editing,
              onTap: () {
                _model.select(i);
                CupertinoSheetRoute.popSheet(context);
              },
              onRemove: () => _model.remove(places[i]),
            ),
          ),
        ),
      ],
    );
  }
}

class _CityRow extends StatelessWidget {
  const _CityRow({
    super.key,
    required this.model,
    required this.place,
    required this.index,
    required this.editing,
    required this.onTap,
    required this.onRemove,
  });

  final AppModel model;
  final Place place;
  final int index;
  final bool editing;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = Fmt.of(context, model.settings);
    final forecast = model.forecastOf(place);
    final now = model.now();
    final moment = forecast?.now(now);
    final name = place.name.isEmpty ? l.myLocation : place.name;
    final sky = forecast == null
        ? const SkyState()
        : SkyState.of(forecast, moment!);
    final where = [
      if (forecast != null) fmt.clock(forecast.local(now)),
      if (place.isHere && place.name.isNotEmpty)
        l.myLocation
      else if (place.country.isNotEmpty)
        place.country,
    ].join(' · ');

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Look.of(model.settings.presenter).desk,
        border: const Border(bottom: BorderSide(color: Ink.line, width: 0.5)),
      ),
      child: Row(
        children: [
          if (editing)
            CupertinoButton(
              padding: const EdgeInsets.only(right: 10),
              onPressed: onRemove,
              child: Icon(
                CupertinoIcons.minus_circle_fill,
                color: CupertinoColors.systemRed.resolveFrom(context),
                semanticLabel: '${l.remove} $name',
              ),
            ),
          Expanded(
            child: CupertinoButton(
              padding: const EdgeInsets.symmetric(vertical: 14),
              onPressed: editing ? null : onTap,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Ink.title,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          where,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Ink.label.copyWith(fontFeatures: Ink.figures),
                        ),
                      ],
                    ),
                  ),
                  if (moment != null) ...[
                    SizedBox(
                      width: 32,
                      child: Icon(
                        Condition.of(moment.code)
                            .icon(night: sky.sunHeight < 0),
                        color: Look.of(model.settings.presenter).tint,
                        size: 19,
                        semanticLabel: Condition.of(moment.code).label(l),
                      ),
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 52),
                      child: Text(
                        fmt.temp(moment.temp),
                        textAlign: TextAlign.right,
                        style: Ink.title.copyWith(
                          fontSize: 22,
                          fontFeatures: Ink.figures,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (editing && !place.isHere)
            ReorderableDragStartListener(
              index: index,
              child: const Padding(
                padding: EdgeInsets.fromLTRB(12, 12, 2, 12),
                child: Icon(CupertinoIcons.line_horizontal_3, color: Ink.soft),
              ),
            ),
        ],
      ),
    );
  }
}
