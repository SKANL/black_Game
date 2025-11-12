// ignore_for_file: discarded_futures
// discarded_futures: Intentional fire-and-forget calls to world.add()
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:game_black/game/components/smooth_camera.dart';
import 'package:game_black/game/entities/abilities/ping_pulse.dart';
import 'package:game_black/game/entities/abilities/shockwave_pulse.dart';
import 'package:game_black/game/entities/items/resonant_core.dart';
import 'package:game_black/game/entities/level/exit_portal.dart';
import 'package:game_black/game/entities/level/level.dart';
import 'package:game_black/game/entities/player/player.dart';
import 'package:game_black/game/entities/resonance/resonance.dart';
import 'package:game_black/game/entities/unicorn/unicorn.dart';
import 'package:game_black/game/systems/audio/game_audio_manager.dart';
import 'package:game_black/game/systems/level_generator.dart';
import 'package:game_black/game/systems/radiation_system.dart';
import 'package:game_black/l10n/l10n.dart';

class GameBlack extends FlameGame {
  GameBlack({
    required this.l10n,
    required this.effectPlayer,
    required this.textStyle,
    required Images images,
  }) {
    this.images = images;
  }

  final AppLocalizations l10n;
  final AudioPlayer effectPlayer;
  final TextStyle textStyle;

  // Componentes principales
  late Player player;
  late Level level;
  late RadiationSystem radiationSystem;
  late GameAudioManager audioManager;
  late LevelGenerator levelGenerator;
  SmoothCamera? smoothCamera;
  
  // Portal de salida (si existe en nivel actual)
  ExitPortal? exitPortal;
  
  // Progresión de niveles
  int currentLevelNumber = 1;
  int coresCollectedThisLevel = 0;
  
  @override
  late World world;

  // Pulsos activos
  final List<PingPulse> activePings = [];
  final List<ShockwavePulse> activeShockwaves = [];

  // Núcleos resonantes activos
  final List<ResonantCore> activeCores = [];

  // Callback para actualizar HUD
  void Function(int, int)? onChargesUpdated;
  void Function(double, double)? onHealthUpdated;
  void Function(double, double)? onRadiationUpdated;
  void Function()? onGameOver;
  void Function(int)? onLevelChanged; // Nuevo callback para cambio de nivel

  @override
  Color backgroundColor() => const Color.fromARGB(255, 0, 0, 0);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Crear mundo
    world = World();
    add(world);

    // Crear sistema de audio
    audioManager = GameAudioManager();
    
    // Crear generador de niveles
    levelGenerator = LevelGenerator(game: this);

    // Crear sistema de radiación
    radiationSystem = RadiationSystem();
    add(radiationSystem);

    // Crear cámara suavizada que sigue al jugador
    smoothCamera = SmoothCamera(world: world);
    add(smoothCamera!);

    // Crear nivel inicial (esto creará el jugador también)
    _loadLevel(currentLevelNumber);

    // Configurar callbacks del sistema de radiación
    radiationSystem.onRadiationChanged = (current, max) {
      onRadiationUpdated?.call(current, max);
      // Actualizar audio ambiental según radiación
      audioManager.updateAmbientForRadiation(current.toInt());
    };

    radiationSystem.onCorruptionComplete = () {
      onGameOver?.call();
    };
  }
  
  /// Carga un nivel específico
  Future<void> _loadLevel(int levelNumber) async {
    // Limpiar nivel anterior si existe
    if (world.children.whereType<Level>().isNotEmpty) {
      level.removeFromParent();
    }

    // Generar nuevo nivel
    level = levelGenerator.generateLevel(levelNumber);
    world.add(level);

    // Configurar callbacks de audio para enemigos
    _setupEnemyAudioCallbacks();

    // Crear jugador en el centro si no existe
    if (world.children.whereType<Player>().isEmpty) {
      player = Player(position: size / 2);
      world.add(player);
    } else {
      // Resetear posición del jugador
      player.position = size / 2;
      player.health = player.maxHealth;
      player.velocity = Vector2.zero();
    }

    // Asignar paredes del nivel al jugador
    player.levelWalls = level.getActiveWalls();

    // Crear portal de salida si el nivel lo requiere
    if (level.hasExitPortal) {
      final portalPosition = Vector2(
        size.x * 0.85, // 85% a la derecha
        size.y * 0.5,  // Centro vertical
      );

      exitPortal = ExitPortal(
        position: portalPosition,
        requiredCores: level.enemyCount, // Requiere matar todos los enemigos
      );
      world.add(exitPortal!);
    }

    // Inicializar posición de cámara
    smoothCamera?.lookAt(player.position);

    // Resetear contadores de nivel
    coresCollectedThisLevel = 0;

    // Notificar cambio de nivel
    onLevelChanged?.call(levelNumber);
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Actualizar posición objetivo de la cámara
    smoothCamera?.lookAt(player.position);

    // Actualizar colisiones dinámicas (paredes destruidas pueden cambiar)
    player.levelWalls = level.getActiveWalls();

    // Actualizar colisiones jugador-enemigos
    _updatePlayerEnemyCollisions();

    // Actualizar colisiones jugador-núcleos
    _updatePlayerCoreCollisions();

    // Actualizar detección de Ping por enemigos
    _updateEnemyPingDetection();

    // Actualizar pulsos activos y remover los completados
    activePings.removeWhere((pulse) {
      if (pulse.isComplete) {
        pulse.removeFromParent();
        return true;
      }
      return false;
    });

    activeShockwaves.removeWhere((pulse) {
      if (pulse.isComplete) {
        // Procesar efectos de la onda cuando está completa
        _processShockwaveEffects(pulse);
        pulse.removeFromParent();
        return true;
      }
      return false;
    });

    // Limpiar núcleos colectados
    activeCores.removeWhere((core) => core.isRemoved);

    // Actualizar progreso del portal de salida
    _updateExitPortal();

    // Actualizar paredes según pulsos
    _updateWallInteractions();
  }

  /// Activa la habilidad Ping desde el exterior
  void activatePing() {
    if (!player.activatePing()) return;

    // Reproducir audio de Ping
    audioManager.playPing();

    final ping = PingPulse(
      centerPosition: player.position,
    );

    world.add(ping);
    activePings.add(ping);

    // Revelar temporalmente elementos con Ping
    _revealWithPing(ping);
  }

  /// Activa la habilidad Shockwave desde el exterior
  void activateShockwave() {
    if (!player.activateShockwave()) return;

    // Reproducir audio de Shockwave
    audioManager.playShockwave();

    final shockwave = ShockwavePulse(
      centerPosition: player.position,
    );

    world.add(shockwave);
    activeShockwaves.add(shockwave);

    // Revelar temporalmente elementos con Shockwave
    _revealWithShockwave(shockwave);

    // Notificar actualización de cargas
    onChargesUpdated?.call(player.shockwaveCharges, player.maxShockwaveCharges);
  }

  /// Procesa los efectos del shockwave (destrucción de paredes, etc.)
  void _processShockwaveEffects(ShockwavePulse shockwave) {
    // Destruir paredes frágiles
    final affectedWalls =
        level.getActiveWalls().where((wall) {
      final wallRect = wall.toRect();
      final wallCenterX = wallRect.left + wallRect.width / 2;
      final wallCenterY = wallRect.top + wallRect.height / 2;

      final dx = shockwave.centerPosition.x - wallCenterX;
      final dy = shockwave.centerPosition.y - wallCenterY;
      final distance = math.sqrt(dx * dx + dy * dy);

      return distance < shockwave.maxRadius;
    }).toList();

    for (final wall in affectedWalls) {
      if (wall.isFragile && wall.isDestructible) {
        wall.removeFromParent();
      }
    }

    // Dañar enemigos en rango
    final affectedEnemies = level.getActiveEnemies().where((enemy) {
      final dx = shockwave.centerPosition.x - enemy.position.x;
      final dy = shockwave.centerPosition.y - enemy.position.y;
      final distance = math.sqrt(dx * dx + dy * dy);

      return distance < shockwave.maxRadius;
    }).toList();

    for (final enemy in affectedEnemies) {
      enemy.takeDamage(100); // Shockwave mata instantáneamente
      if (enemy.isDead) {
        // Reproducir sonido de muerte
        audioManager.playResonanceDeath();
        
        _spawnResonantCore(enemy.position);
      }
    }
  }

  /// Actualiza interacciones de paredes con pulsos
  void _updateWallInteractions() {
    final walls = level.getActiveWalls();

    // Procesar Pings
    for (final ping in activePings) {
      for (final wall in walls) {
        // Verificar si el pulso alcanza la pared
        final wallRect = wall.toRect();
        final wallCenterX = wallRect.left + wallRect.width / 2;
        final wallCenterY = wallRect.top + wallRect.height / 2;

        final dx = ping.centerPosition.x - wallCenterX;
        final dy = ping.centerPosition.y - wallCenterY;
        final distance = math.sqrt(dx * dx + dy * dy);

        // Si el frente de onda actual alcanza la pared
        if (distance <= ping.currentRadius &&
            distance > ping.currentRadius - 10) {
          final wallId = wall.hashCode;
          if (!ping.hitWalls.contains(wallId)) {
            ping.hitWalls.add(wallId);
            wall.onPingHit();
          }
        }
      }
    }
  }

  /// Establece la dirección de entrada del jugador
  void setPlayerInput(Offset direction) {
    player.setInputDirection(Vector2(direction.dx, direction.dy));
  }

  /// Detiene el movimiento del jugador
  void stopPlayer() {
    player.stop();
  }

  /// Revela elementos afectados por el Ping (paredes principalmente)
  void _revealWithPing(PingPulse ping) {
    final walls = level.getActiveWalls();

    for (final wall in walls) {
      final wallRect = wall.toRect();
      final wallCenterX = wallRect.left + wallRect.width / 2;
      final wallCenterY = wallRect.top + wallRect.height / 2;

      final dx = ping.centerPosition.x - wallCenterX;
      final dy = ping.centerPosition.y - wallCenterY;
      final distance = math.sqrt(dx * dx + dy * dy);

      // Revelar paredes dentro del radio del Ping
      if (distance <= ping.maxRadius) {
        wall.setRevealed(true);
      }
    }

    // Revelar al jugador (siempre visible)
    // El jugador ya es visible, pero podría agregarse efecto visual aquí
  }

  /// Revela elementos afectados por el Shockwave (enemigos principalmente)
  void _revealWithShockwave(ShockwavePulse shockwave) {
    const revealDuration = 0.7;

    // Revelar enemigos (Resonances) dentro del radio del Shockwave
    final resonances = level.getActiveEnemies();
    for (final enemy in resonances) {
      final dx = shockwave.centerPosition.x - enemy.position.x;
      final dy = shockwave.centerPosition.y - enemy.position.y;
      final distance = math.sqrt(dx * dx + dy * dy);

      if (distance <= shockwave.maxRadius) {
        enemy.revealTemporarily(revealDuration);
      }
    }

    // Revelar también Unicorns (si existen)
    final unicorns = world.children.whereType<Unicorn>().toList();
    for (final enemy in unicorns) {
      final dx = shockwave.centerPosition.x - enemy.position.x;
      final dy = shockwave.centerPosition.y - enemy.position.y;
      final distance = math.sqrt(dx * dx + dy * dy);

      if (distance <= shockwave.maxRadius) {
        enemy.revealTemporarily(revealDuration);
      }
    }
  }

  /// Actualiza colisiones entre jugador y enemigos
  void _updatePlayerEnemyCollisions() {
    if (!player.isAlive) return;

    final enemies = level.getActiveEnemies();
    for (final enemy in enemies) {
      final distance = player.position.distanceTo(enemy.position);
      final collisionDistance = Player.playerRadius + Resonance.resonanceRadius;

      if (distance < collisionDistance) {
        // Aplicar daño al jugador
        if (player.takeDamage(10)) {
          // Reproducir sonido de daño
          audioManager.playPlayerHurt();
          
          // Knockback al jugador
          final knockbackDirection = (player.position - enemy.position).normalized();
          player.velocity = knockbackDirection * 150;

          // Notificar HUD
          onHealthUpdated?.call(player.health, player.maxHealth);
        }

        // Aplicar daño al enemigo (retroceso)
        enemy.takeDamage(5);

        // Knockback al enemigo
        final enemyKnockback = (enemy.position - player.position).normalized();
        enemy.velocity = enemyKnockback * 100;
      }
    }
  }

  /// Actualiza colisiones entre jugador y núcleos resonantes
  void _updatePlayerCoreCollisions() {
    if (!player.isAlive) return;

    for (final core in activeCores) {
      if (core.isPlayerInRange(player.position)) {
        // Absorber núcleo
        core.collect();

        // Incrementar contador de núcleos del nivel
        coresCollectedThisLevel++;

        // Reproducir audio de absorción
        audioManager.playCoreAbsorb();
        
        // Reproducir Eco Narrativo
        audioManager.playNextNarrativeEcho();

        // Restaurar carga de Shockwave
        player.restoreCharge();

        // Aumentar radiación
        radiationSystem.increaseRadiation(ResonantCore.radiationIncrease);

        // Actualizar portal de salida
        exitPortal?.updateCollectedCores(coresCollectedThisLevel);

        // Notificar HUD
        onChargesUpdated?.call(player.shockwaveCharges, player.maxShockwaveCharges);
        onRadiationUpdated?.call(
          radiationSystem.currentRadiation,
          RadiationSystem.maxSafeRadiation,
        );
      }
    }
  }

  /// Actualiza detección de Pings por enemigos
  void _updateEnemyPingDetection() {
    final enemies = level.getActiveEnemies();

    for (final ping in activePings) {
      for (final enemy in enemies) {
        final distance = enemy.position.distanceTo(ping.centerPosition);

        // Si el enemigo está dentro del radio del Ping, detectarlo
        if (distance <= ping.maxRadius) {
          enemy.onPingDetected(ping.centerPosition);
        }
      }
    }
  }

  /// Genera un núcleo resonante en una posición
  void _spawnResonantCore(Vector2 position) {
    final core = ResonantCore(position: position);
    activeCores.add(core);
    world.add(core);
    
    // Reproducir audio de aparición de núcleo
    audioManager.playCoreSpawn();
  }
  
  /// Configura callbacks de audio para enemigos
  void _setupEnemyAudioCallbacks() {
    final enemies = level.getActiveEnemies();
    for (final enemy in enemies) {
      enemy.onStateChangedToHunting = () {
        audioManager.playResonanceAlerted();
      };
    }
  }
  
  /// Actualiza el estado del portal de salida y verifica transición de nivel
  void _updateExitPortal() {
    if (exitPortal == null || !exitPortal!.isActive) return;

    // Verificar si el jugador está en rango del portal
    if (exitPortal!.tryActivate(player.position)) {
      // Avanzar al siguiente nivel
      _transitionToNextLevel();
    }
  }

  /// Transición al siguiente nivel
  Future<void> _transitionToNextLevel() async {
    currentLevelNumber++;

    // Si hemos completado todos los niveles pre-definidos, victoria
    if (currentLevelNumber > LevelGenerator.levelConfigs.length) {
      _triggerVictory();
      return;
    }

    // Cargar siguiente nivel
    await _loadLevel(currentLevelNumber);
  }

  /// Trigger de victoria (escapó del complejo)
  void _triggerVictory() {
    // TODO: Implementar pantalla de victoria
    // Por ahora, solo notificar
    debugPrint('🎉 VICTORIA: Has escapado del Proyecto Casandra');
    onGameOver?.call(); // Temporal: usar same callback
  }
  
  @override
  void onRemove() {
    // Limpiar recursos de audio
    audioManager.dispose();
    super.onRemove();
  }
}
