// ignore_for_file: discarded_futures, cascade_invocations
//
// discarded_futures: Intentional fire-and-forget calls to world.add()
// cascade_invocations: Grouped wall additions for better readability

import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:game_black/game/entities/level/wall.dart';
import 'package:game_black/game/entities/resonance/resonance.dart';

/// Genera y gestiona el nivel del juego
class Level extends PositionComponent with HasGameReference {
  Level({
    this.enemyCount = 2,
    this.levelNumber = 1,
    this.hasExitPortal = false,
  }) : super(position: Vector2.zero(), size: Vector2.zero());

  /// Número de enemigos a generar en este nivel
  final int enemyCount;
  
  /// Número del nivel actual (1-N)
  final int levelNumber;
  
  /// Si este nivel tiene portal de salida
  final bool hasExitPortal;

  List<Wall> walls = [];
  List<Resonance> enemies = [];

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _generateLevel();
  }

  /// Genera el diseño del nivel
  /// Estructura: Una celda rectangular conectada a un pasillo
  void _generateLevel() {
    walls = [];

    // Obtener dimensiones de la pantalla del juego
    final screenWidth = game.size.x;
    final screenHeight = game.size.y;

    // === CELDA PRINCIPAL (inicio) ===
    // Ancho de celda: 60% de la pantalla
    // Alto de celda: 70% de la pantalla
    final cellWidth = screenWidth * 0.6;
    final cellHeight = screenHeight * 0.7;

    // Posición de la celda (centrada en pantalla)
    final cellX = (screenWidth - cellWidth) / 2;
    final cellY = (screenHeight - cellHeight) / 2;

    // Paredes sólidas que forman la celda
    // MEJORADO: Reducir grosor a 2px para coincidir con visual
    // Pared superior
    walls
      ..add(
        Wall(
          position: Vector2(cellX, cellY),
          size: Vector2(cellWidth, 10),
        ),
      )
      // Pared inferior
      ..add(
        Wall(
          position: Vector2(cellX, cellY + cellHeight - 10),
          size: Vector2(cellWidth, 10),
        ),
      )
      // Pared izquierda
      ..add(
        Wall(
          position: Vector2(cellX, cellY),
          size: Vector2(10, cellHeight),
        ),
      )
      // PARED DERECHA: Dividida en 2 partes (superior e inferior) para dejar hueco hacia el corredor
      ..add(
        Wall(
          position: Vector2(cellX + cellWidth - 10, cellY),
          size: Vector2(10, cellHeight * 0.35),
        ),
      )
      ..add(
        Wall(
          position: Vector2(cellX + cellWidth - 10, cellY + cellHeight * 0.65),
          size: Vector2(10, cellHeight * 0.35),
        ),
      );

    // === ELEMENTOS INTERIORES FRÁGILES ===
    // Pared frágil intermedia (horizontal) - MEJORADO: grosor 2px
    walls
      ..add(
        Wall(
          position: Vector2(
            cellX + cellWidth * 0.25,
            cellY + cellHeight * 0.35,
          ),
          size: Vector2(cellWidth * 0.5, 10),
          isFragile: true,
        ),
      )
      // Obstáculos frágiles (columnas)
      ..add(
        Wall(
          position: Vector2(
            cellX + cellWidth * 0.3,
            cellY + cellHeight * 0.6,
          ),
          size: Vector2(40, 40),
          isFragile: true,
        ),
      )
      ..add(
        Wall(
          position: Vector2(
            cellX + cellWidth * 0.7,
            cellY + cellHeight * 0.6,
          ),
          size: Vector2(40, 40),
          isFragile: true,
        ),
      );

    // === PASILLO DE SALIDA ===
    final corridorWidth = screenWidth * 0.3;
    final corridorHeight = screenHeight * 0.4;
    final corridorX = cellX + cellWidth;
    final corridorY = (screenHeight - corridorHeight) / 2;

    // Paredes del pasillo - MEJORADO: grosor 2px
    // Pared superior del pasillo
    walls
      ..add(
        Wall(
          position: Vector2(corridorX, corridorY),
          size: Vector2(corridorWidth, 10),
        ),
      )
      // Pared inferior del pasillo
      ..add(
        Wall(
          position: Vector2(corridorX, corridorY + corridorHeight - 10),
          size: Vector2(corridorWidth, 10),
        ),
      )
      // Pared derecha del pasillo (NO hay pared izquierda = entrada abierta)
      ..add(
        Wall(
          position: Vector2(corridorX + corridorWidth - 10, corridorY),
          size: Vector2(10, corridorHeight),
        ),
      );

    // Obstáculos frágiles en el pasillo
    walls
      ..add(
        Wall(
          position: Vector2(
            corridorX + corridorWidth * 0.3,
            corridorY + corridorHeight * 0.3,
          ),
          size: Vector2(35, 35),
          isFragile: true,
        ),
      )
      ..add(
        Wall(
          position: Vector2(
            corridorX + corridorWidth * 0.3,
            corridorY + corridorHeight * 0.65,
          ),
          size: Vector2(35, 35),
          isFragile: true,
        ),
      )
      // Pared frágil parcial en pasillo (requiere shockwave) - MEJORADO: grosor 2px
      ..add(
        Wall(
          position: Vector2(
            corridorX + corridorWidth * 0.6,
            corridorY + corridorHeight * 0.4,
          ),
          size: Vector2(60, 10),
          isFragile: true,
        ),
      );

    // Agregar las paredes como hijos del componente
    addAll(walls);

    // Generar enemigos (Resonances)
    _generateEnemies();
  }

  /// Genera enemigos en posiciones aleatorias válidas
  void _generateEnemies() {
    final random = math.Random();
    final screenWidth = game.size.x;
    final screenHeight = game.size.y;

    // Área de spawn (celda principal)
    final cellWidth = screenWidth * 0.6;
    final cellHeight = screenHeight * 0.7;
    final cellX = (screenWidth - cellWidth) / 2;
    final cellY = (screenHeight - cellHeight) / 2;

    // Márgenes para evitar spawn en paredes
    const margin = 50.0;

    for (var i = 0; i < enemyCount; i++) {
      // Posición aleatoria dentro de la celda con márgenes
      final spawnX = cellX + margin + random.nextDouble() * (cellWidth - margin * 2);
      final spawnY = cellY + margin + random.nextDouble() * (cellHeight - margin * 2);

      final enemy = Resonance(
        position: Vector2(spawnX, spawnY),
        levelWalls: walls,
      );

      enemies.add(enemy);
      add(enemy);
    }
  }

  /// Obtiene todas las paredes activas en el nivel
  List<Wall> getActiveWalls() {
    return walls.where((wall) => !wall.isRemoved).toList();
  }

  /// Obtiene todos los enemigos activos
  List<Resonance> getActiveEnemies() {
    return enemies.where((enemy) => !enemy.isRemoved && !enemy.isDead).toList();
  }

  /// Reinicia el nivel
  void reset() {
    walls.clear();
    enemies.clear();
    removeFromParent();
  }
}
