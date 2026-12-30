// Native integration checks. Use the same host setup as export_presenters.dart.
// Run with flutter test tool/presenter_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_weather/widgets/presenter_art.dart';
import 'package:flutter_weather/widgets/presenter_rive.dart';
import 'package:rive/rive.dart' as rive;

void main() {
  for (final rig in PresenterRig.values) {
    testWidgets('${rig.artboard} speaks, wakes, dozes off and shows rain', (
      tester,
    ) async {
      await tester.runAsync(() async {
        if (await rive.RiveNative.init() case rive.RiveNativeInitFailed(
          :final message,
        )) {
          fail(message);
        }
        final file = (await rive.File.asset(
          rig.asset,
          riveFactory: rive.Factory.flutter,
        ))!;
        addTearDown(file.dispose);
        final actor = PresenterController(file, rig);
        addTearDown(actor.dispose);
        final (lipsName, bodyName, rainName) = switch (rig) {
          PresenterRig.nori => ('Syllable', 'Hop', 'Rain 0'),
          PresenterRig.paige ||
          PresenterRig.puff => ('Speak', 'Bounce', 'Drop0'),
        };
        final lips = actor.artboard.component(lipsName)!;
        final body = actor.artboard.component(bodyName)!;
        final drop = actor.artboard.component(rainName)!;
        final wing = rig == PresenterRig.puff
            ? actor.artboard.component('Flap1')!
            : null;
        final tail = rig == PresenterRig.puff
            ? actor.artboard.component('Flick')!
            : null;
        if (wing != null) addTearDown(wing.dispose);
        if (tail != null) addTearDown(tail.dispose);
        addTearDown(lips.dispose);
        addTearDown(body.dispose);
        addTearDown(drop.dispose);

        void step(int count) {
          for (var i = 0; i < count; i++) {
            actor.stateMachine.advanceAndApply(1 / 60);
          }
        }

        actor.setWeather(Mood.calm);
        step(2);
        final resting = body.y;
        expect(lips.scaleY, lessThan(.15));
        actor.talk();
        step(8);
        expect(lips.scaleY, greaterThan(.4));
        actor.poke();
        step(19);
        expect(body.y, lessThan(resting - 5));
        if (wing != null && tail != null) {
          expect(wing.rotation, lessThan(-.1));
          expect(tail.rotation, greaterThan(.05));
        }
        step(150);
        expect(body.y, closeTo(resting, .01));
        expect(lips.scaleY, lessThan(.15));
        if (wing != null && tail != null) {
          expect(wing.rotation, closeTo(0, .01));
          expect(tail.rotation, closeTo(0, .01));
        }

        final eyes = actor.artboard.component('Awake')!;
        final surprise = actor.artboard.component('Startle')!;
        final nod = actor.artboard.component('Nod')!;
        addTearDown(eyes.dispose);
        addTearDown(surprise.dispose);
        addTearDown(nod.dispose);
        void tick(int count) {
          for (var i = 0; i < count; i++) {
            actor.advance(1 / 60);
          }
        }

        actor.setWeather(Mood.sleepy);
        tick(90);
        expect(eyes.scaleY, lessThan(.1));
        expect(nod.y, greaterThan(4));
        actor.poke();
        tick(12);
        expect(eyes.scaleY, closeTo(1, .01));
        expect(surprise.scaleY, greaterThan(1.1));
        expect(lips.scaleY, greaterThan(.1));
        tick(360);
        expect(eyes.scaleY, closeTo(1, .01));
        actor.talk();
        tick(410);
        expect(eyes.scaleY, closeTo(1, .01));
        tick(28);
        expect(eyes.scaleY, inExclusiveRange(.1, .95));
        actor.poke();
        tick(16);
        expect(eyes.scaleY, closeTo(1, .01));
        tick(480);
        expect(eyes.scaleY, lessThan(.1));
        actor.talk();
        tick(20);
        actor.setWeather(Mood.calm);
        tick(450);
        expect(eyes.scaleY, closeTo(1, .01));

        actor.setWeather(Mood.rain);
        step(20);
        final before = drop.y;
        step(6);
        expect((drop.y - before).abs(), greaterThan(2));
        actor.setWeather(Mood.calm);
        step(30);
        final after = drop.y;
        step(6);
        expect(drop.y, closeTo(after, .01));
      });
    });
  }
}
