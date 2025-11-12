// Make test files more explicit rather than collapsing calls
// ignore_for_file: unused_import, unused_element

// NOTA: Este test está deshabilitado porque CounterComponent ya no se usa
// en el juego Black Echo. Se conserva como referencia de la plantilla original.

import 'package:audioplayers/audioplayers.dart';
import 'package:flame/cache.dart';
import 'package:flame/extensions.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_black/game/game.dart';
import 'package:game_black/l10n/l10n.dart';
import 'package:mocktail/mocktail.dart';

class _MockAppLocalizations extends Mock implements AppLocalizations {}

class _MockAudioPlayer extends Mock implements AudioPlayer {}

class _GameBlack extends GameBlack {
  _GameBlack({
    required super.l10n,
    required super.effectPlayer,
    required super.textStyle,
    required super.images,
  });

  @override
  Future<void> onLoad() async {}
}

void main() {
  // Tests deshabilitados - CounterComponent no se usa en Black Echo
  group('CounterComponent (deshabilitado)', () {
    test('placeholder - counter component no usado', () {
      expect(true, isTrue);
    });
  });

  /* Tests originales comentados
  group(CounterComponent, () {
    late AppLocalizations l10n;

    setUp(() {
      l10n = _MockAppLocalizations();

      when(() => l10n.counterText(any())).thenAnswer(
        (invocation) => 'counterText: ${invocation.positionalArguments[0]}',
      );
    });

    GameBlack createFlameGame() {
      return _GameBlack(
        l10n: l10n,
        effectPlayer: _MockAudioPlayer(),
        textStyle: const TextStyle(),
        images: Images(),
      );
    }

    unawaited(
      testWithGame('has all components', createFlameGame, (game) async {
        final component = CounterComponent(position: Vector2.all(1));
        await game.ensureAdd(component);

        expect(component.text, isNotNull);
      }),
    );

    unawaited(
      testWithGame('changes text count correctly', createFlameGame, (
        game,
      ) async {
        final component = CounterComponent(position: Vector2.all(1));
        await game.ensureAdd(component);

        expect(component.text.text, equals(''));
        game.counter = 1;
        game.update(0.1);
        expect(component.text.text, equals('counterText: 1'));

        game.counter = 2;
        game.update(0.1);
        expect(component.text.text, equals('counterText: 2'));
      }),
    );
  });
  */
}
