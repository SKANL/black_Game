import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:game_black/game/entities/level/level.dart';
import 'package:game_black/game/entities/level/wall.dart';
import 'package:game_black/game/game_black.dart';

/// Configuración de un nivel individual
class LevelConfig {
  const LevelConfig({
    required this.levelNumber,
    required this.enemyCount,
    required this.requiredCoresToExit,
    required this.difficultyMultiplier,
    this.hasExitPortal = false,
  });

  final int levelNumber;
  final int enemyCount;
  final int requiredCoresToExit;
  final double difficultyMultiplier;
  final bool hasExitPortal;
}

/// Tipo de celda en el nivel
enum CellType {
  open, // Área abierta
  corridor, // Pasillo
  chamber, // Cámara con obstáculos
}

/// Generador procedural de niveles para Black Echo
/// 
/// Crea niveles progresivamente más difíciles con:
/// - Más enemigos por nivel
/// - Layouts más complejos
/// - Más obstáculos
class LevelGenerator {
  LevelGenerator({required this.game});

  final GameBlack game;
  
  // Configuraciones pre-definidas por nivel
  static const levelConfigs = [
    // Nivel 1: Tutorial
    LevelConfig(
      levelNumber: 1,
      enemyCount: 2,
      requiredCoresToExit: 2,
      difficultyMultiplier: 1.0,
      hasExitPortal: true,
    ),
    // Nivel 2: Introducción al combate
    LevelConfig(
      levelNumber: 2,
      enemyCount: 3,
      requiredCoresToExit: 3,
      difficultyMultiplier: 1.2,
      hasExitPortal: true,
    ),
    // Nivel 3: Escalada
    LevelConfig(
      levelNumber: 3,
      enemyCount: 4,
      requiredCoresToExit: 3,
      difficultyMultiplier: 1.4,
      hasExitPortal: true,
    ),
    // Nivel 4: Desafío
    LevelConfig(
      levelNumber: 4,
      enemyCount: 5,
      requiredCoresToExit: 4,
      difficultyMultiplier: 1.6,
      hasExitPortal: true,
    ),
    // Nivel 5: Final (ESCAPE)
    LevelConfig(
      levelNumber: 5,
      enemyCount: 6,
      requiredCoresToExit: 5,
      difficultyMultiplier: 2.0,
      hasExitPortal: true, // Portal de escape final
    ),
  ];

  /// Genera un nivel según su número
  Level generateLevel(int levelNumber) {
    // Asegurar que levelNumber esté en rango
    final configIndex = (levelNumber - 1).clamp(0, levelConfigs.length - 1);
    final config = levelConfigs[configIndex];

    return Level(
      enemyCount: config.enemyCount,
      levelNumber: config.levelNumber,
      hasExitPortal: config.hasExitPortal,
    );
  }

  /// Genera un layout procedural según número de nivel
  List<Wall> generateWalls({
    required int levelNumber,
    required Vector2 screenSize,
  }) {
    final walls = <Wall>[];
    final random = math.Random(levelNumber); // Seed para reproducibilidad

    switch (levelNumber) {
      case 1:
        _generateLevel1Walls(walls, screenSize);
      case 2:
        _generateLevel2Walls(walls, screenSize, random);
      case 3:
        _generateLevel3Walls(walls, screenSize, random);
      case 4:
        _generateLevel4Walls(walls, screenSize, random);
      case 5:
        _generateLevel5Walls(walls, screenSize, random);
      default:
        // Niveles más allá del 5: generación completamente procedural
        _generateProceduralWalls(walls, screenSize, levelNumber, random);
    }

    return walls;
  }

  // ════════════════════════════════════════════════════════════════════════
  // NIVEL 1: Tutorial Simple
  // ════════════════════════════════════════════════════════════════════════
  void _generateLevel1Walls(List<Wall> walls, Vector2 screenSize) {
    final cellWidth = screenSize.x * 0.6;
    final cellHeight = screenSize.y * 0.7;
    final cellX = (screenSize.x - cellWidth) / 2;
    final cellY = (screenSize.y - cellHeight) / 2;

    // Paredes exteriores
    _addBorderWalls(walls, cellX, cellY, cellWidth, cellHeight);

    // Obstáculo simple en el centro
    walls.add(
      Wall(
        position: Vector2(
          cellX + cellWidth * 0.5 - 20,
          cellY + cellHeight * 0.5 - 20,
        ),
        size: Vector2(40, 40),
        isFragile: true,
      ),
    );

    // Pasillo de salida (sin pared derecha para nivel 1)
    _addExitCorridor(
      walls,
      cellX + cellWidth,
      cellY,
      screenSize,
      cellHeight,
      isFinalExit: true, // Nivel 1 también necesita acceso al portal
    );
  }

  // ════════════════════════════════════════════════════════════════════════
  // NIVEL 2: Laberinto Simple
  // ════════════════════════════════════════════════════════════════════════
  void _generateLevel2Walls(
    List<Wall> walls,
    Vector2 screenSize,
    math.Random random,
  ) {
    final cellWidth = screenSize.x * 0.7;
    final cellHeight = screenSize.y * 0.8;
    final cellX = (screenSize.x - cellWidth) / 2;
    final cellY = (screenSize.y - cellHeight) / 2;

    _addBorderWalls(walls, cellX, cellY, cellWidth, cellHeight);

    // División vertical en el medio
    walls.add(
      Wall(
        position: Vector2(
          cellX + cellWidth * 0.5 - 5,
          cellY + cellHeight * 0.2,
        ),
        size: Vector2(10, cellHeight * 0.6),
        isFragile: true,
      ),
    );

    // Obstáculos laterales
    walls
      ..add(
        Wall(
          position: Vector2(cellX + cellWidth * 0.25 - 20, cellY + cellHeight * 0.4),
          size: Vector2(40, 60),
          isFragile: true,
        ),
      )
      ..add(
        Wall(
          position: Vector2(cellX + cellWidth * 0.75 - 20, cellY + cellHeight * 0.6),
          size: Vector2(40, 60),
          isFragile: true,
        ),
      );

    _addExitCorridor(
      walls,
      cellX + cellWidth,
      cellY,
      screenSize,
      cellHeight,
      isFinalExit: true,
    );
  }

  // ════════════════════════════════════════════════════════════════════════
  // NIVEL 3: Cámaras Conectadas
  // ════════════════════════════════════════════════════════════════════════
  void _generateLevel3Walls(
    List<Wall> walls,
    Vector2 screenSize,
    math.Random random,
  ) {
    // Cámara principal (grande)
    final mainCellWidth = screenSize.x * 0.5;
    final mainCellHeight = screenSize.y * 0.6;
    final mainCellX = (screenSize.x - mainCellWidth) / 2;
    final mainCellY = (screenSize.y - mainCellHeight) / 2;

    _addBorderWalls(walls, mainCellX, mainCellY, mainCellWidth, mainCellHeight);

    // Cámara secundaria (arriba)
    final secondCellWidth = screenSize.x * 0.3;
    final secondCellHeight = screenSize.y * 0.25;
    final secondCellX = (screenSize.x - secondCellWidth) / 2;
    final secondCellY = mainCellY - secondCellHeight - 20;

    _addBorderWalls(
      walls,
      secondCellX,
      secondCellY,
      secondCellWidth,
      secondCellHeight,
    );

    // Pasillo conectando cámaras (vertical)
    final corridorWidth = 80.0;
    final corridorX = (screenSize.x - corridorWidth) / 2;
    walls
      ..add(
        Wall(
          position: Vector2(corridorX, secondCellY + secondCellHeight),
          size: Vector2(10, 20),
        ),
      )
      ..add(
        Wall(
          position: Vector2(corridorX + corridorWidth - 10, secondCellY + secondCellHeight),
          size: Vector2(10, 20),
        ),
      );

    // Obstáculos en cámara principal
    for (var i = 0; i < 4; i++) {
      walls.add(
        Wall(
          position: Vector2(
            mainCellX + 50 + random.nextDouble() * (mainCellWidth - 100),
            mainCellY + 50 + random.nextDouble() * (mainCellHeight - 100),
          ),
          size: Vector2(30 + random.nextDouble() * 30, 30 + random.nextDouble() * 30),
          isFragile: true,
        ),
      );
    }

    _addExitCorridor(
      walls,
      mainCellX + mainCellWidth,
      mainCellY,
      screenSize,
      mainCellHeight,
      isFinalExit: true,
    );
  }

  // ════════════════════════════════════════════════════════════════════════
  // NIVEL 4: Complejo Denso
  // ════════════════════════════════════════════════════════════════════════
  void _generateLevel4Walls(
    List<Wall> walls,
    Vector2 screenSize,
    math.Random random,
  ) {
    final cellWidth = screenSize.x * 0.8;
    final cellHeight = screenSize.y * 0.85;
    final cellX = (screenSize.x - cellWidth) / 2;
    final cellY = (screenSize.y - cellHeight) / 2;

    _addBorderWalls(walls, cellX, cellY, cellWidth, cellHeight);

    // Grid de obstáculos
    const gridSize = 3;
    final cellSpacingX = cellWidth / (gridSize + 1);
    final cellSpacingY = cellHeight / (gridSize + 1);

    for (var row = 1; row <= gridSize; row++) {
      for (var col = 1; col <= gridSize; col++) {
        // No colocar obstáculo en el centro (spawn del jugador)
        if (row == 2 && col == 2) continue;

        final obstacleX = cellX + cellSpacingX * col - 25;
        final obstacleY = cellY + cellSpacingY * row - 25;

        walls.add(
          Wall(
            position: Vector2(obstacleX, obstacleY),
            size: Vector2(50, 50),
            isFragile: true,
          ),
        );
      }
    }

    _addExitCorridor(
      walls,
      cellX + cellWidth,
      cellY,
      screenSize,
      cellHeight,
      isFinalExit: true,
    );
  }

  // ════════════════════════════════════════════════════════════════════════
  // NIVEL 5: ESCAPE FINAL
  // ════════════════════════════════════════════════════════════════════════
  void _generateLevel5Walls(
    List<Wall> walls,
    Vector2 screenSize,
    math.Random random,
  ) {
    final cellWidth = screenSize.x * 0.9;
    final cellHeight = screenSize.y * 0.9;
    final cellX = (screenSize.x - cellWidth) / 2;
    final cellY = (screenSize.y - cellHeight) / 2;

    _addBorderWalls(walls, cellX, cellY, cellWidth, cellHeight);

    // Laberinto complejo
    const divisions = 4;
    final divisionSpacingX = cellWidth / divisions;
    final divisionSpacingY = cellHeight / divisions;

    // Paredes verticales
    for (var i = 1; i < divisions; i++) {
      final wallX = cellX + divisionSpacingX * i - 5;
      
      // Agregar paredes con gaps
      for (var j = 0; j < divisions; j++) {
        if (random.nextBool()) {
          // 50% chance de agregar pared
          walls.add(
            Wall(
              position: Vector2(wallX, cellY + divisionSpacingY * j),
              size: Vector2(10, divisionSpacingY * 0.7),
              isFragile: true,
            ),
          );
        }
      }
    }

    // Paredes horizontales
    for (var i = 1; i < divisions; i++) {
      final wallY = cellY + divisionSpacingY * i - 5;
      
      for (var j = 0; j < divisions; j++) {
        if (random.nextBool()) {
          walls.add(
            Wall(
              position: Vector2(cellX + divisionSpacingX * j, wallY),
              size: Vector2(divisionSpacingX * 0.7, 10),
              isFragile: true,
            ),
          );
        }
      }
    }

    _addExitCorridor(
      walls,
      cellX + cellWidth,
      cellY,
      screenSize,
      cellHeight,
      isFinalExit: true,
    );
  }

  // ════════════════════════════════════════════════════════════════════════
  // GENERACIÓN PROCEDURAL (Niveles > 5)
  // ════════════════════════════════════════════════════════════════════════
  void _generateProceduralWalls(
    List<Wall> walls,
    Vector2 screenSize,
    int levelNumber,
    math.Random random,
  ) {
    // Para niveles más allá del 5, usar generación completamente procedural
    final complexity = (levelNumber - 5).clamp(0, 10);
    
    final cellWidth = screenSize.x * (0.8 + complexity * 0.01);
    final cellHeight = screenSize.y * (0.8 + complexity * 0.01);
    final cellX = (screenSize.x - cellWidth) / 2;
    final cellY = (screenSize.y - cellHeight) / 2;

    _addBorderWalls(walls, cellX, cellY, cellWidth, cellHeight);

    // Número de obstáculos basado en complejidad
    final obstacleCount = 6 + complexity * 2;

    for (var i = 0; i < obstacleCount; i++) {
      final obstacleX = cellX + 50 + random.nextDouble() * (cellWidth - 100);
      final obstacleY = cellY + 50 + random.nextDouble() * (cellHeight - 100);
      final obstacleWidth = 30 + random.nextDouble() * 40;
      final obstacleHeight = 30 + random.nextDouble() * 40;

      walls.add(
        Wall(
          position: Vector2(obstacleX, obstacleY),
          size: Vector2(obstacleWidth, obstacleHeight),
          isFragile: true,
        ),
      );
    }

    _addExitCorridor(walls, cellX + cellWidth, cellY, screenSize, cellHeight);
  }

  // ════════════════════════════════════════════════════════════════════════
  // UTILIDADES INTERNAS
  // ════════════════════════════════════════════════════════════════════════

  /// Agrega paredes perimetrales a una celda
  void _addBorderWalls(
    List<Wall> walls,
    double x,
    double y,
    double width,
    double height,
  ) {
    const wallThickness = 10.0;

    walls
      // Pared superior
      ..add(
        Wall(
          position: Vector2(x, y),
          size: Vector2(width, wallThickness),
        ),
      )
      // Pared inferior
      ..add(
        Wall(
          position: Vector2(x, y + height - wallThickness),
          size: Vector2(width, wallThickness),
        ),
      )
      // Pared izquierda
      ..add(
        Wall(
          position: Vector2(x, y),
          size: Vector2(wallThickness, height),
        ),
      )
      // Pared derecha
      ..add(
        Wall(
          position: Vector2(x + width - wallThickness, y),
          size: Vector2(wallThickness, height),
        ),
      );
  }

  /// Agrega pasillo de salida
  /// 
  /// Cuando isFinalExit=true, crea una entrada abierta al corredor
  /// removiendo las paredes que bloquean el paso desde el área principal.
  void _addExitCorridor(
    List<Wall> walls,
    double startX,
    double startY,
    Vector2 screenSize,
    double mainCellHeight, {
    bool isFinalExit = false,
  }) {
    final corridorWidth = screenSize.x * 0.2;
    final corridorHeight = mainCellHeight * 0.5;
    final corridorX = startX;
    final corridorY = startY + (mainCellHeight - corridorHeight) / 2;

    const wallThickness = 10.0;

    // SOLUCIÓN: Si es salida final, remover la pared derecha del área principal
    // que bloquea la entrada al corredor
    if (isFinalExit && walls.isNotEmpty) {
      // Encontrar la pared derecha vertical (la más a la derecha, vertical)
      Wall? rightWall;
      double maxX = -1;
      
      for (final wall in walls) {
        // Identificar paredes verticales (ancho < alto)
        if (wall.size.x < wall.size.y) {
          // Buscar la más a la derecha
          if (wall.position.x > maxX) {
            maxX = wall.position.x;
            rightWall = wall;
          }
        }
      }
      
      // Si encontramos la pared derecha, dividirla en dos segmentos
      // (superior e inferior) dejando un hueco en el medio
      if (rightWall != null) {
        final gapStart = corridorY;
        final gapEnd = corridorY + corridorHeight;
        
        // Crear pared superior (si hay espacio)
        final topHeight = gapStart - rightWall.position.y;
        if (topHeight > wallThickness) {
          walls.add(
            Wall(
              position: Vector2(rightWall.position.x, rightWall.position.y),
              size: Vector2(wallThickness, topHeight),
            ),
          );
        }
        
        // Crear pared inferior (si hay espacio)
        final bottomHeight = 
            (rightWall.position.y + rightWall.size.y) - gapEnd;
        if (bottomHeight > wallThickness) {
          walls.add(
            Wall(
              position: Vector2(rightWall.position.x, gapEnd),
              size: Vector2(wallThickness, bottomHeight),
            ),
          );
        }
        
        // Remover la pared derecha original completa
        walls.remove(rightWall);
      }
    }

    // Agregar paredes del corredor mismo
    walls
      // Pared superior del pasillo
      ..add(
        Wall(
          position: Vector2(corridorX, corridorY),
          size: Vector2(corridorWidth, wallThickness),
        ),
      )
      // Pared inferior del pasillo
      ..add(
        Wall(
          position: Vector2(corridorX, corridorY + corridorHeight - wallThickness),
          size: Vector2(corridorWidth, wallThickness),
        ),
      );

    // Pared derecha del corredor: solo si NO es salida final
    if (!isFinalExit) {
      walls.add(
        Wall(
          position: Vector2(corridorX + corridorWidth - wallThickness, corridorY),
          size: Vector2(wallThickness, corridorHeight),
        ),
      );
    }
  }
}
