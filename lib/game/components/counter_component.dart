import 'package:flame/components.dart';
import 'package:game_black/game/game_black.dart';

// DEPRECATED: Este componente no se usa en la nueva arquitectura
// Se mantiene por compatibilidad con tests antiguos

class CounterComponent extends PositionComponent
    with HasGameReference<GameBlack> {
  CounterComponent({required super.position}) : super(anchor: Anchor.center);

  late final TextComponent text;

  @override
  Future<void> onLoad() async {
    await add(
      text = TextComponent(
        anchor: Anchor.bottomLeft,
        textRenderer: TextPaint(style: game.textStyle.copyWith(fontSize: 20)),
      ),
    );
  }

  @override
  void update(double dt) {
    // text.text = game.l10n.counterText(game.counter);
  }
}
