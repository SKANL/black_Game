import 'package:audioplayers/audioplayers.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame_behaviors/flame_behaviors.dart';
import 'package:game_black/game/entities/unicorn/unicorn.dart';
import 'package:game_black/game/game_black.dart';
import 'package:game_black/gen/assets.gen.dart';

// DEPRECATED: Este behavior no se usa en la nueva arquitectura
class TappingBehavior extends Behavior<Unicorn>
    with TapCallbacks, HasGameReference<GameBlack> {
  @override
  bool containsLocalPoint(Vector2 point) {
    return parent.containsLocalPoint(point);
  }

  @override
  Future<void> onTapDown(TapDownEvent event) async {
    if (parent.isAnimationPlaying()) {
      return;
    }
    // Deprecated: game.counter++;
    parent.playAnimation();

    await game.effectPlayer.play(AssetSource(Assets.audio.effect));
  }
}
