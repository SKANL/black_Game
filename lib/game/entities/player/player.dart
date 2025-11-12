import 'package:flame/components.dart';
import 'package:flutter/painting.dart';
import 'package:game_black/game/entities/level/collision_resolver.dart';
import 'package:game_black/game/entities/level/wall.dart';

/// Representa al jugador (Sujeto 7) - figura luminosa circular
class Player extends PositionComponent with HasGameReference {
  Player({required Vector2 position})
    : super(
        position: position,
        size: Vector2.all(playerRadius * 2),
        anchor: Anchor.center,
      );

  /// Radio visual del jugador - MEJORADO: reducido para coincidir con visual
  /// Antes: 12.0 (demasiado grande, causaba falsas colisiones)
  /// Ahora: 4.5 (coincide con punto blanco visual)
  static const playerRadius = 4.5;

  /// Velocidad máxima de movimiento
  static const maxSpeed = 200.0;

  /// Fricción para simular inercia
  static const friction = 0.92;

  // Velocidad actual
  late Vector2 velocity = Vector2.zero();

  // Input del jugador (normalizado -1 a 1)
  Vector2 inputDirection = Vector2.zero();

  // Lista de paredes del nivel para colisión
  late List<Wall> levelWalls = [];

  // Estado de carga para shockwave
  int shockwaveCharges = 3;
  int maxShockwaveCharges = 3;

  // Sistema de salud del jugador
  double health = 100.0;
  double maxHealth = 100.0;
  
  // Invulnerabilidad temporal después de recibir daño
  bool _isInvulnerable = false;
  double _invulnerabilityTimer = 0;
  static const invulnerabilityDuration = 1.0; // 1 segundo de invulnerabilidad

  // CEGUERA DEL JUGADOR: Revelación temporal del jugador cuando usa habilidades
  bool _isRevealed = true; // cambiar a false para iniciar invisible
  double _revealTimer = 0;

  @override
  void update(double dt) {
    super.update(dt);

    // Actualizar temporizador de revelación
    if (_revealTimer > 0) {
      _revealTimer -= dt;
      if (_revealTimer <= 0) {
        _isRevealed = true;
        /* cambiar a false para que
        el jugador sea invisible cuando use sus habilidaes.*/
      }
    }

    // Actualizar temporizador de invulnerabilidad
    if (_invulnerabilityTimer > 0) {
      _invulnerabilityTimer -= dt;
      if (_invulnerabilityTimer <= 0) {
        _isInvulnerable = false;
      }
    }

    // Aplicar input al velocity
    if (inputDirection.length > 0) {
      final inputForce = inputDirection.normalized() * maxSpeed;
      velocity.lerp(inputForce, 0.15); // Suavizar cambios de dirección
      // Actualizar velocity con interpolación manual
      velocity = Vector2(
        velocity.x + (inputForce.x - velocity.x) * 0.15,
        velocity.y + (inputForce.y - velocity.y) * 0.15,
      );
    } else {
      // Frenar si no hay input
      velocity *= friction;
    }

    // Calcular nueva posición
    final newPosition = position + velocity * dt;

    // Resolver colisiones con paredes
    final updatedPosition = _resolveCollisions(newPosition);
    position = updatedPosition;

    // Limpiar input después de procesar
    // Nota: El input se proporciona externamente cada frame
  }

  /// Resuelve colisiones contra todas las paredes del nivel
  Vector2 _resolveCollisions(Vector2 newPosition) {
    var currentPosition = newPosition;

    // Verificar colisiones contra cada pared
    for (final wall in levelWalls) {
      if (CollisionResolver.checkCircleWallCollision(
        currentPosition,
        playerRadius,
        wall,
      )) {
        currentPosition = CollisionResolver.resolveCircleWallCollision(
          currentPosition,
          playerRadius,
          wall,
        );
      }
    }

    return currentPosition;
  }

  /// Establece la dirección de entrada del jugador (-1 a 1 en ambos ejes)
  void setInputDirection(Vector2 newDirection) {
    inputDirection = newDirection.normalized();
  }

  /// Detiene todo movimiento inmediatamente
  void stop() {
    velocity = Vector2.zero();
    inputDirection = Vector2.zero();
  }

  /// Activa la habilidad Ping (ecolocalización)
  /// Retorna true si se ejecutó exitosamente
  bool activatePing() {
    // El ping no consume cargas, pero puede haber cooldown
    // CEGUERA: Revelar jugador temporalmente
    _isRevealed = true;
    _revealTimer = 0.6; // Duración del Ping
    return true;
  }

  /// Activa la habilidad Shockwave (Grito)
  /// Retorna true si había cargas disponibles
  bool activateShockwave() {
    if (shockwaveCharges > 0) {
      shockwaveCharges--;
      // CEGUERA: Revelar jugador temporalmente
      _isRevealed = true;
      _revealTimer = 0.5; // Duración del Shockwave
      return true;
    }
    return false;
  }

  /// Restaura una carga de shockwave
  void restoreCharge() {
    if (shockwaveCharges < maxShockwaveCharges) {
      shockwaveCharges++;
    }
  }

  /// Restaura todas las cargas
  void fullRecharge() {
    shockwaveCharges = maxShockwaveCharges;
  }

  /// Recibe daño de un enemigo
  /// Retorna true si el daño fue aplicado, false si está invulnerable
  bool takeDamage(double damage) {
    if (_isInvulnerable || health <= 0) return false;

    health -= damage;
    if (health < 0) health = 0;

    // Activar invulnerabilidad temporal
    _isInvulnerable = true;
    _invulnerabilityTimer = invulnerabilityDuration;

    // Revelar jugador al recibir daño
    _isRevealed = true;
    _revealTimer = 0.5;

    return true;
  }

  /// Cura al jugador
  void heal(double amount) {
    health += amount;
    if (health > maxHealth) health = maxHealth;
  }

  /// Verifica si el jugador está vivo
  bool get isAlive => health > 0;

  /// Verifica si está invulnerable
  bool get isInvulnerable => _isInvulnerable;

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // CEGUERA DEL JUGADOR: Solo renderizar si está revelado
    if (!_isRevealed) {
      return; // Invisible cuando no usa habilidades
    }

    // Parpadeo durante invulnerabilidad
    if (_isInvulnerable) {
      // Parpadear cada 0.1 segundos
      final blinkCycle = (_invulnerabilityTimer * 10).floor() % 2;
      if (blinkCycle == 0) return; // No renderizar en ciclos pares
    }

    // Dibujar círculo luminoso blanco (cuerpo del jugador)
    final bodyPaint = Paint()
      ..color = const Color.fromARGB(255, 255, 255, 255)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset.zero, playerRadius, bodyPaint);

    // Dibujar aura/glow externa (efecto de energía) - también blanca
    final auraPaint = Paint()
      ..color = const Color.fromARGB(80, 255, 255, 255)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(Offset.zero, playerRadius + 3, auraPaint);

    // Dibujar línea de dirección (indicador visual de movimiento) - también blanca
    if (velocity.length > 10) {
      final directionPaint = Paint()
        ..color = const Color.fromARGB(120, 255, 255, 255)
        ..strokeWidth = 1;

      final direction = velocity.normalized();
      final directionEnd = direction * playerRadius;
      canvas.drawLine(Offset.zero, directionEnd.toOffset(), directionPaint);
    }
  }
}
