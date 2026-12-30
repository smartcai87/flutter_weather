import 'package:cupertino_ui/cupertino_ui.dart';

import '../l10n/app_localizations.dart';
import '../state/app_model.dart';
import '../state/settings.dart';
import '../utils/script.dart';
import '../widgets/locate_button.dart';
import '../widgets/look.dart';
import '../widgets/stage.dart';
import 'settings_page.dart';

/// First launch: the presenter introduces themselves, and asks for a place.
/// Location is offered, never demanded.
class WelcomeView extends StatefulWidget {
  const WelcomeView({
    super.key,
    required this.model,
    required this.look,
    required this.onSettings,
    required this.onSearch,
  });

  final AppModel model;
  final Look look;
  final VoidCallback onSettings;
  final VoidCallback onSearch;

  @override
  State<WelcomeView> createState() => _WelcomeViewState();
}

class _WelcomeViewState extends State<WelcomeView> {
  final _poke = Poke();

  @override
  void dispose() {
    _poke.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _poke,
    builder: (context, poke, _) => _build(context, poke),
  );

  Widget _build(BuildContext context, int? poke) {
    final WelcomeView(:model, :look, :onSearch) = widget;
    final l = AppLocalizations.of(context);
    final who = model.settings.presenter;
    final hello = l.sayHello(who.name);
    final line = poke == null ? hello : who.poked(l, poke);
    void choose(Presenter who) {
      _poke.forget();
      model.updateSettings(model.settings.copyWith(presenter: who));
    }

    final speech = TextStyle(
      color: look.ink,
      fontSize: 30,
      height: 1.35,
      letterSpacing: -0.2,
      fontWeight: FontWeight.w600,
    );

    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The greeting keeps its place, so nothing moves while they answer.
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Visibility.maintain(
                    visible: poke == null,
                    child: Text(hello, style: speech),
                  ),
                  if (poke != null) Text(line, style: speech),
                ],
              ),
            ),
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: widget.onSettings,
              child: Icon(
                CupertinoIcons.gear,
                color: look.ink,
                semanticLabel: l.settings,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          l.welcomeBody,
          style: Ink.body.copyWith(fontSize: 15, color: look.soft),
        ),
      ],
    );
    final stage = ExcludeSemantics(
      child: Stage(
        presenter: who,
        look: look,
        line: line,
        poke: poke,
        onPoke: () => _poke.poke(who),
      ),
    );
    final desk = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PresenterPicker(selected: who, onSelect: choose, withNone: false),
        const SizedBox(height: 22),
        LocateButton(
          model: model,
          fill: look.night > 0 ? look.room : look.soft,
        ),
        CupertinoButton(
          onPressed: onSearch,
          child: Text(l.searchCity, style: Ink.title),
        ),
      ],
    );

    final safe = MediaQuery.paddingOf(context);
    final wide = MediaQuery.sizeOf(context).width >= 700;
    final left = 24 + safe.left;
    final right = 24 + safe.right;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: IntrinsicHeight(
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            left,
                            safe.top + 24,
                            24,
                            0,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              words,
                              Expanded(
                                child: SizedBox(
                                  width: double.infinity,
                                  child: stage,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: ColoredBox(
                          color: look.desk,
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              24,
                              safe.top + 24,
                              right,
                              safe.bottom + 16,
                            ),
                            child: Center(child: desk),
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          left,
                          safe.top + 28,
                          right,
                          16,
                        ),
                        child: words,
                      ),
                      Expanded(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 150),
                          child: stage,
                        ),
                      ),
                      ColoredBox(
                        color: look.desk,
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            left,
                            18,
                            right,
                            safe.bottom + 10,
                          ),
                          child: desk,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
