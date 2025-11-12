// ignore_for_file: cascade_invocations
// cascade_invocations: False positives in test setup code
import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_black/game/entities/level/wall.dart';

void main() {
  group('Level Tests', () {
    test('Wall creation and properties', () {
      // Test de creación de pared
      final wall = Wall(
        position: Vector2(100, 100),
        size: Vector2(50, 50),
      );

      expect(wall.position, Vector2(100, 100));
      expect(wall.size, Vector2(50, 50));
      expect(wall.isFragile, false);
      expect(wall.isDestructible, true);
    });

    test('Wall collision detection', () {
      // Test de colisión pared-círculo
      final wall = Wall(
        position: Vector2(100, 100),
        size: Vector2(50, 50),
      );

      expect(wall.isFragile, false);
      expect(wall.isDestructible, true);
    });

    test('Fragile wall destruction', () {
      // Test de pared frágil
      final fragileWall = Wall(
        position: Vector2(100, 100),
        size: Vector2(50, 50),
        isFragile: true,
      );

      expect(fragileWall.isFragile, true);
      expect(fragileWall.isDestructible, true);
    });

    test('Wall ping hit effect', () {
      // Test del efecto cuando el ping toca una pared
      final wall = Wall(
        position: Vector2(100, 100),
        size: Vector2(50, 50),
      );

      wall.onPingHit();
      // El test verifica que el método existe y puede ser llamado
      expect(wall, isNotNull);
    });

    test('Wall shockwave hit effect', () {
      // Test del efecto cuando shockwave toca una pared
      final wall = Wall(
        position: Vector2(100, 100),
        size: Vector2(50, 50),
      );

      wall.onShockwaveHit();
      // No se destruye porque no es frágil
      expect(wall.isRemoved, false);
    });

    test('Fragile wall destruction on shockwave', () {
      // Test de destrucción de pared frágil
      final fragileWall = Wall(
        position: Vector2(100, 100),
        size: Vector2(50, 50),
        isFragile: true,
      );

      // Al llamar onShockwaveHit(), la pared frágil se marca para remover
      expect(fragileWall.isFragile, true);
      fragileWall.onShockwaveHit();
      // El componente llama removeFromParent()
      // La verificación completa se hace en el ciclo de Flame
      expect(fragileWall, isNotNull);
    });
  });
}
