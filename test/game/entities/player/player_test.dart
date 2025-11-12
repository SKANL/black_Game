// ignore_for_file: cascade_invocations
// cascade_invocations: False positives in test setup code
import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_black/game/entities/player/player.dart';

void main() {
  group('Player Tests', () {
    test('Player creation and properties', () {
      final player = Player(position: Vector2(100, 100));

      expect(player.position, Vector2(100, 100));
      expect(Player.playerRadius, 12.0);
      expect(player.shockwaveCharges, 3);
      expect(player.maxShockwaveCharges, 3);
    });

    test('Player movement input', () {
      final player = Player(position: Vector2(100, 100));
      
      // Simular input de movimiento
      player.setInputDirection(Vector2(1, 0));
      expect(player.inputDirection.length, greaterThan(0));

      // Detener movimiento
      player.stop();
      expect(player.inputDirection.length, 0);
    });

    test('Shockwave charges system', () {
      final player = Player(position: Vector2(100, 100));

      expect(player.shockwaveCharges, 3);

      // Consumir carga
      final canActivate = player.activateShockwave();
      expect(canActivate, true);
      expect(player.shockwaveCharges, 2);

      // Restaurar carga
      player.restoreCharge();
      expect(player.shockwaveCharges, 3);

      // Full recharge
      player.shockwaveCharges = 0;
      player.fullRecharge();
      expect(player.shockwaveCharges, 3);
    });

    test('Ping activation', () {
      final player = Player(position: Vector2(100, 100));

      // El ping siempre se puede activar (sin cargas limitadas)
      final canActivate = player.activatePing();
      expect(canActivate, true);
    });
  });
}
