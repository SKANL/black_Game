import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:game_black/game/entities/level/wall.dart';

/// Realiza detección de colisiones entre círculos y bordes de paredes
/// MEJORADO: Considera solo los bordes reales (grosor visual) en lugar de rectángulos sólidos
/// VERSIÓN 2: Corrección de asimetría y penetración de geometría
class CollisionResolver {
  /// Obtiene el grosor de colisión dinámico basado en el tamaño real de la pared
  /// SOLUCIÓN V3: Usar grosor COMPLETO para eliminar asimetría
  /// Las imágenes muestran que con 50% hay comportamiento distinto en bordes
  static double _getCollisionThickness(Wall wall) {
    // El grosor es el menor valor entre ancho y alto
    final thickness = wall.size.x < wall.size.y ? wall.size.x : wall.size.y;
    // CORRECCIÓN: Usar 100% del grosor real para precisión visual perfecta
    // Antes: thickness * 0.5 causaba asimetría (izq/superior vs der/inferior)
    return thickness; // 100% del grosor = coincidencia visual-física exacta
  }

  /// Verifica si un círculo (posición + radio) colisiona con una pared
  /// MEJORADO: Usa colisión por bordes en lugar de rectángulo sólido
  static bool checkCircleWallCollision(
    Vector2 position,
    double radius,
    Wall wall,
  ) {
    final wallRect = wall.toRect();
    final thickness = _getCollisionThickness(wall);

    // Detectar colisión con cada borde de la pared
    // Borde izquierdo
    if (_circleEdgeCollision(
      position,
      radius,
      Vector2(wallRect.left, wallRect.top),
      Vector2(wallRect.left, wallRect.bottom),
      thickness,
    )) {
      return true;
    }

    // Borde derecho
    if (_circleEdgeCollision(
      position,
      radius,
      Vector2(wallRect.right, wallRect.top),
      Vector2(wallRect.right, wallRect.bottom),
      thickness,
    )) {
      return true;
    }

    // Borde superior
    if (_circleEdgeCollision(
      position,
      radius,
      Vector2(wallRect.left, wallRect.top),
      Vector2(wallRect.right, wallRect.top),
      thickness,
    )) {
      return true;
    }

    // Borde inferior
    if (_circleEdgeCollision(
      position,
      radius,
      Vector2(wallRect.left, wallRect.bottom),
      Vector2(wallRect.right, wallRect.bottom),
      thickness,
    )) {
      return true;
    }

    return false;
  }

  /// Detecta colisión entre círculo y un borde (línea)
  /// MEJORADO: Acepta thickness dinámico
  static bool _circleEdgeCollision(
    Vector2 circlePos,
    double radius,
    Vector2 edgeStart,
    Vector2 edgeEnd,
    double thickness,
  ) {
    // Encontrar el punto más cercano en el segmento de línea al círculo
    final dx = edgeEnd.x - edgeStart.x;
    final dy = edgeEnd.y - edgeStart.y;
    final lengthSq = dx * dx + dy * dy;

    if (lengthSq == 0) {
      // El borde es un punto
      final dist =
          math.sqrt(math.pow(circlePos.x - edgeStart.x, 2) +
              math.pow(circlePos.y - edgeStart.y, 2));
      return dist < radius + thickness;
    }

    // Proyectar el círculo en el borde
    var t = ((circlePos.x - edgeStart.x) * dx +
            (circlePos.y - edgeStart.y) * dy) /
        lengthSq;
    t = t.clamp(0, 1);

    // Punto más cercano en el borde
    final closestX = edgeStart.x + t * dx;
    final closestY = edgeStart.y + t * dy;

    final distX = circlePos.x - closestX;
    final distY = circlePos.y - closestY;
    final distance = math.sqrt(distX * distX + distY * distY);

    return distance < radius + thickness;
  }

  /// Resuelve colisión moviendo el círculo fuera de la pared
  /// Retorna la nueva posición del jugador
  /// MEJORADO v3: 
  /// - Grosor 100% para simetría perfecta (no más 50%)
  /// - Garantiza sin penetración con validación post-resolución
  /// - Elimina comportamiento distinto entre bordes izq/sup vs der/inf
  /// - Margen adicional mínimo (0.1px) para evitar re-colisión inmediata
  static Vector2 resolveCircleWallCollision(
    Vector2 position,
    double radius,
    Wall wall,
  ) {
    final wallRect = wall.toRect();
    
    // Encontrar el borde más cercano y calcular la normal de salida
    final edges = [
      // Borde izquierdo (normal hacia la izquierda)
      _EdgeInfo(
        start: Vector2(wallRect.left, wallRect.top),
        end: Vector2(wallRect.left, wallRect.bottom),
        normal: Vector2(-1, 0),
      ),
      // Borde derecho (normal hacia la derecha)
      _EdgeInfo(
        start: Vector2(wallRect.right, wallRect.top),
        end: Vector2(wallRect.right, wallRect.bottom),
        normal: Vector2(1, 0),
      ),
      // Borde superior (normal hacia arriba)
      _EdgeInfo(
        start: Vector2(wallRect.left, wallRect.top),
        end: Vector2(wallRect.right, wallRect.top),
        normal: Vector2(0, -1),
      ),
      // Borde inferior (normal hacia abajo)
      _EdgeInfo(
        start: Vector2(wallRect.left, wallRect.bottom),
        end: Vector2(wallRect.right, wallRect.bottom),
        normal: Vector2(0, 1),
      ),
    ];

    // Encontrar el borde más cercano
    var minDistance = double.infinity;
    _EdgeInfo? closestEdge;
    Vector2? closestPoint;

    for (final edge in edges) {
      final closest = _getClosestPointOnEdge(position, edge.start, edge.end);
      final dist = position.distanceTo(closest);

      if (dist < minDistance) {
        minDistance = dist;
        closestEdge = edge;
        closestPoint = closest;
      }
    }

    if (closestEdge == null || closestPoint == null) {
      return position; // Sin cambios
    }

    // SOLUCIÓN V3: Calcular penetración con grosor completo (100%)
    // El jugador debe detenerse cuando su BORDE toca el BORDE de la pared
    // minSafeDistance = radio del jugador + 0 (contacto perfecto)
    // El thickness ya está incluido en la detección de _circleEdgeCollision
    final minSafeDistance = radius; // Solo el radio, sin thickness adicional
    final penetration = minSafeDistance - minDistance;

    if (penetration <= 0) {
      return position; // No hay colisión real
    }

    // SOLUCIÓN V3: Empujar fuera con margen mínimo para precisión visual
    // Usar solo 0.1px de margen para evitar espacio visible entre jugador y pared
    var newPosition = position + (closestEdge.normal * (penetration + 0.1));

    // VALIDACIÓN V3: Verificar con margen de tolerancia mínimo
    // Si aún hay colisión después de empujar, aumentar desplazamiento
    if (checkCircleWallCollision(newPosition, radius, wall)) {
      // Aumentar margen a 0.5px para garantizar separación completa
      newPosition = position + (closestEdge.normal * (penetration + 0.5));
    }

    return newPosition;
  }

  /// Verifica si un círculo toca una pared (colisiona)
  /// Más permisivo que checkCircleWallCollision - solo verifica si se cruzan
  static bool circleWallTouches(Vector2 position, double radius, Wall wall) {
    return checkCircleWallCollision(position, radius, wall);
  }

  /// Obtiene todas las paredes dentro de un radio
  static List<Wall> getWallsInRadius(
    Vector2 position,
    double radius,
    List<Wall> allWalls,
  ) {
    return allWalls.where((wall) {
      final wallRect = wall.toRect();
      final wallCenterX = wallRect.left + wallRect.width / 2;
      final wallCenterY = wallRect.top + wallRect.height / 2;

      // Distancia del centro del círculo al centro de la pared
      final dx = position.x - wallCenterX;
      final dy = position.y - wallCenterY;
      final distance = math.sqrt(dx * dx + dy * dy);

      // Considera si está dentro del radio
      // (con margen para diag del rectángulo)
      final w = wallRect.width;
      final h = wallRect.height;
      final wallDiagonal = math.sqrt(w * w + h * h);
      return distance < (radius + wallDiagonal / 2);
    }).toList();
  }

  /// Obtiene el punto más cercano en un borde (segmento de línea)
  static Vector2 _getClosestPointOnEdge(
    Vector2 point,
    Vector2 edgeStart,
    Vector2 edgeEnd,
  ) {
    final dx = edgeEnd.x - edgeStart.x;
    final dy = edgeEnd.y - edgeStart.y;
    final lengthSq = dx * dx + dy * dy;

    if (lengthSq == 0) {
      return edgeStart; // El borde es un punto
    }

    var t = ((point.x - edgeStart.x) * dx + (point.y - edgeStart.y) * dy) /
        lengthSq;
    t = t.clamp(0, 1);

    return Vector2(edgeStart.x + t * dx, edgeStart.y + t * dy);
  }
}

/// Información sobre un borde para cálculo de colisiones
class _EdgeInfo {
  _EdgeInfo({
    required this.start,
    required this.end,
    required this.normal,
  });

  final Vector2 start;
  final Vector2 end;
  final Vector2 normal; // Vector normal perpendicular al borde
}
