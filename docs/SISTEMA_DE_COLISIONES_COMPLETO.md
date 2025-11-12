# 🎮 Sistema Completo de Colisiones - Black Echo

## Tabla de Contenidos
1. [Visión General](#visión-general)
2. [3 Sistemas de Colisión](#3-sistemas-de-colisión)
3. [Flujo Detallado de Cada Sistema](#flujo-detallado-de-cada-sistema)
4. [Fórmulas Matemáticas](#fórmulas-matemáticas)
5. [Diagrama de Arquitectura](#diagrama-de-arquitectura)
6. [Ejemplos Prácticos](#ejemplos-prácticos)

---

## Visión General

El juego Black Echo implementa **3 sistemas de colisión independientes pero coordinados**:

```
┌─────────────────────────────────────────────────────────────────┐
│                    SISTEMA DE COLISIONES                       │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  1. JUGADOR ↔ ESCENARIO (Colisión Física)                      │
│     └─ Prevenir movimiento a través de paredes                 │
│                                                                 │
│  2. PULSOS (PING/SHOCKWAVE) ↔ ESCENARIO (Detección Radial)    │
│     └─ Revelar e iluminar elementos                            │
│                                                                 │
│  3. PULSOS (SHOCKWAVE) ↔ PAREDES FRÁGILES (Destrucción)       │
│     └─ Eliminar obstáculos destructibles                       │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

---

## 3 Sistemas de Colisión

### **Sistema 1: Jugador ↔ Escenario (Colisión de Obstáculos)**

**Tipo**: Física de cuerpo rígido  
**Forma del Jugador**: Círculo (radio 4.5px)  
**Forma del Escenario**: Rectángulos (paredes de 10px)  
**Resultado**: El jugador NO puede atravesar paredes

**Ubicación del Código**:
- Detección: `collision_resolver.dart` - `checkCircleWallCollision()`
- Resolución: `collision_resolver.dart` - `resolveCircleWallCollision()`
- Aplicación: `player.dart` - `update()` → `_resolveCollisions()`

**Frecuencia**: Cada frame (60 veces por segundo)

---

### **Sistema 2: Pulsos (Ping/Shockwave) ↔ Escenario (Revelación)**

**Tipo**: Detección de rango circular  
**Forma del Pulso**: Círculo expandible  
**Rango Ping**: 0 → 150px en 0.6 segundos  
**Rango Shockwave**: 0 → 250px en 0.5 segundos  
**Resultado**: Se revelan visualmente los elementos dentro del radio

**Ubicación del Código**:
- Detección Ping: `game_black.dart` - `_updateWallInteractions()`
- Detección Shockwave: `game_black.dart` - `_revealWithShockwave()`
- Visualización: `wall.dart` - `onPingHit()`, `onShockwaveHit()`

**Frecuencia**: Cada frame durante la duración del pulso

---

### **Sistema 3: Shockwave ↔ Paredes Frágiles (Destrucción)**

**Tipo**: Colisión área con condición de fragilidad  
**Rango**: 0 → 250px en 0.5 segundos  
**Condición**: `wall.isFragile == true`  
**Resultado**: Las paredes frágiles se eliminan del juego

**Ubicación del Código**:
- Detección y Destrucción: `game_black.dart` - `_processShockwaveEffects()`
- Ejecución: `level.dart` - `removeFromParent()`

**Frecuencia**: Una vez al completar el shockwave

---

## Flujo Detallado de Cada Sistema

### **SISTEMA 1: Jugador ↔ Escenario**

#### Paso 1: Cinemática Básica (Cada Frame)

```dart
// En: Player.update(double dt)

// 1a. Aplicar entrada del usuario al velocity
if (inputDirection.length > 0) {
  final inputForce = inputDirection.normalized() * maxSpeed;  // (200 px/s máximo)
  velocity = Vector2(
    velocity.x + (inputForce.x - velocity.x) * 0.15,  // Interpolación suave
    velocity.y + (inputForce.y - velocity.y) * 0.15,
  );
} else {
  velocity *= friction;  // Desaceleración: 0.92 por frame
}

// 1b. Calcular nueva posición deseada
final newPosition = position + velocity * dt;  // dt ≈ 0.0167s a 60 FPS
```

**Matemática**:
```
newPosition = position + velocity × dt
             = (100, 200) + (50, 0) × 0.0167
             = (100.835, 200)
```

#### Paso 2: Detección de Colisión

```dart
// En: CollisionResolver.checkCircleWallCollision()

// Para cada una de las 4 paredes:
for (final wall in levelWalls) {
  // Obtener los bordes del rectángulo de la pared
  final wallRect = wall.toRect();
  
  // Calcular grosor dinámico de la pared
  final thickness = _getCollisionThickness(wall);  // 50% del tamaño real
  
  // Verificar colisión contra 4 bordes
  if (_circleEdgeCollision(newPosition, playerRadius, 
      Vector2(wallRect.left, ...), Vector2(wallRect.left, ...), thickness)) {
    return true;  // ¡COLISIÓN DETECTADA!
  }
  // ... (repetir para otros 3 bordes)
}
```

**Método: Círculo-Borde**

Para cada borde (segmento de línea), calcular:
```
// Proyectar círculo en el borde
t = dot((circulo - start), (end - start)) / lengthSq(end - start)
t = clamp(t, 0, 1)  // Limitar al segmento

// Punto más cercano
closest = start + t × (end - start)

// Distancia
distance = |circulo - closest|

// Colisión si:
distance < radioJugador + grosorPared
```

**Ejemplo Visual**:
```
Pared horizontal:
═════════════════════
  ↓ t = 0.4 (proyección en borde)
  │
  ├─ distance = 3.2px
  │
  ●─ Jugador (radio = 4.5px)

3.2 < 4.5 + 5.0 = 9.5 ?
→ SÍ, COLISIÓN
```

#### Paso 3: Resolución de Colisión

```dart
// En: CollisionResolver.resolveCircleWallCollision()

// Encontrar borde más cercano entre 4 opciones
var minDistance = infinity;
_EdgeInfo closestEdge;

for (final edge in [left, right, top, bottom]) {
  final closest = _getClosestPointOnEdge(position, edge.start, edge.end);
  final dist = position.distanceTo(closest);
  if (dist < minDistance) {
    minDistance = dist;
    closestEdge = edge;
  }
}

// Calcular penetración (cuánto se sobrelapa)
final thickness = _getCollisionThickness(wall);
final minSafeDistance = radius + thickness;
final penetration = minSafeDistance - minDistance;

if (penetration > 0) {
  // Empujar jugador fuera usando normal del borde
  var newPos = position + (closestEdge.normal × (penetration + 1.0));
  
  // VALIDACIÓN: Asegurar que NO sigue colisionando
  if (checkCircleWallCollision(newPos, radius, wall)) {
    final extraMargin = penetration × 0.5;
    newPos = position + (closestEdge.normal × (penetration + extraMargin + 2.0));
  }
  
  return newPos;
}
```

**Ejemplo Visual**:
```
SITUACIÓN: Jugador penetrando pared

ANTES:           DESPUÉS:
     │           │
   ●─┼─ pared    │─●─ pared
   3│           5│
penetr           (separado)

Cálculo:
penetration = (4.5 + 5.0) - 3 = 6.5px
newPos = position + (-1, 0) × (6.5 + 1.0)
       = position + (-7.5, 0)
```

#### Paso 4: Aplicación de Nueva Posición

```dart
// En: Player.update() línea final

position = updatedPosition;  // Aplicar cambios
```

---

### **SISTEMA 2: Pulsos ↔ Escenario (Revelación)**

#### Paso 1: Generación del Pulso

```dart
// En: GameBlack.activatePing()

final ping = PingPulse(
  centerPosition: player.position,  // Empieza en jugador
  maxRadius: 150,                   // Crece hasta 150px
  duration: 0.6,                    // En 0.6 segundos
);

world.add(ping);
activePings.add(ping);
```

#### Paso 2: Expansión del Pulso (Cada Frame)

```dart
// En: PingPulse.update(dt)

_elapsed += dt;

// Radio crece linealmente
double get currentRadius => (_elapsed / duration) × maxRadius;
                          = (_elapsed / 0.6) × 150

// Opacidad disminuye (fade out)
double get currentAlpha => progress > 0.8 
  ? (1 - progress) / 0.2  // Desvanecerse rápido al final
  : 1;
```

**Progresión Temporal**:
```
Tiempo (s) | Radio (px) | Alpha | Estado
-----------|------------|-------|--------
0.0        |     0      |  1.0  | Inicio
0.15       |    37.5    |  1.0  | Expandiendo
0.30       |    75      |  1.0  | Mitad camino
0.45       |   112.5    |  1.0  | Casi completo
0.60       |   150      |  0    | Fin
```

#### Paso 3: Detección de Alcance (Cada Frame)

```dart
// En: GameBlack._updateWallInteractions()

for (final wall in level.getActiveWalls()) {
  // Calcular distancia del centro del ping al centro de la pared
  final wallCenter = Vector2(
    wallRect.left + wallRect.width / 2,
    wallRect.top + wallRect.height / 2,
  );
  
  final distance = (ping.centerPosition - wallCenter).length;
  
  // Detectar si el FRENTE DE ONDA está tocando la pared
  // (entre radio anterior y radio actual)
  if (distance <= ping.currentRadius && 
      distance > ping.currentRadius - 10) {  // Rango de 10px
    
    if (!ping.hitWalls.contains(wall.hashCode)) {
      ping.hitWalls.add(wall.hashCode);
      wall.onPingHit();  // ¡Disparar evento!
    }
  }
}
```

**Concepto "Frente de Onda"**:
```
                 ping.currentRadius
                        ↓
════════════════════════●════════════════════════
                    (jugador)

            Radio-10  Radio
              ↓        ↓
         ────────────────  ← Frente de onda (zona de detección)
         
Si pared está aquí → DETECTADA
Si está más cerca → No detectada (aún no alcanzada)
Si está más lejos → No detectada (ya pasada)
```

#### Paso 4: Revelación Visual

```dart
// En: Wall.onPingHit()

_illuminationTimer = _illuminationDuration;  // 0.3s de destello
_setTemporarilyRevealed(0.6);                // 0.6s visible

// En Wall.getColor() (cuando está iluminada)
if (_illuminationTimer > 0) {
  final brightness = 0.5 + (_illuminationAlpha × 0.5);
  return baseColor.withValues(alpha: brightness);  // Más brillante
}

// En Wall.render()
final paint = Paint()..color = getColor();
canvas.drawRect(size.toRect(), paint);  // Dibujar pared visible
```

---

### **SISTEMA 3: Shockwave ↔ Paredes Frágiles (Destrucción)**

#### Paso 1: Generación del Shockwave

```dart
// En: GameBlack.activateShockwave()

final shockwave = ShockwavePulse(
  centerPosition: player.position,
  maxRadius: 250,    // Mayor alcance que Ping
  duration: 0.5,     // Más rápido que Ping
);

world.add(shockwave);
activeShockwaves.add(shockwave);

player.activateShockwave();  // Consume 1 carga
```

#### Paso 2: Expansión (Igual a Ping)

```dart
// En: ShockwavePulse.update(dt)

_elapsed += dt;
double get currentRadius => (_elapsed / 0.5) × 250;
```

#### Paso 3: Procesamiento de Efectos (Al Completar)

```dart
// En: GameBlack.update() 
// Cuando isComplete == true:

activeShockwaves.removeWhere((pulse) {
  if (pulse.isComplete) {
    _processShockwaveEffects(pulse);  // ¡Destruir paredes!
    pulse.removeFromParent();
    return true;
  }
  return false;
});

// En: GameBlack._processShockwaveEffects()

final affectedWalls = level.getActiveWalls().where((wall) {
  // Calcular distancia al centro de la pared
  final wallCenter = Vector2(
    wallRect.left + wallRect.width / 2,
    wallRect.top + wallRect.height / 2,
  );
  
  final distance = (shockwave.centerPosition - wallCenter).length;
  
  // Afectadas si están dentro del radio máximo
  return distance < shockwave.maxRadius;  // 250px
}).toList();

// Destruir las frágiles
for (final wall in affectedWalls) {
  if (wall.isFragile && wall.isDestructible) {
    wall.removeFromParent();  // ¡ELIMINADA!
  }
}
```

**Lógica de Destrucción**:
```
┌─────────────────────────────────────┐
│      Shockwave (radio=250px)        │
│            ◯ ◯ ◯                    │
│         ◯           ◯               │
│       ◯               ◯             │
│      ◯    [Jugador]    ◯            │
│       ◯               ◯             │
│         ◯  ┌──┐     ◯               │
│            │██│ Frágil → DESTRUIDA  │
│            └──┘                     │
│         ◯  ┌──┐  ◯                  │
│            │  │ Sólida → NO destruida
│            └──┘                     │
│         ◯           ◯               │
│            ◯ ◯ ◯                    │
└─────────────────────────────────────┘
```

---

## Fórmulas Matemáticas

### Fórmula 1: Distancia Punto-Segmento

```
Dado:
- point: Vector2 (posición del jugador)
- start, end: Vector2 (extremos del borde)

Calcular:
dx = end.x - start.x
dy = end.y - start.y
lengthSq = dx² + dy²

t = ((point.x - start.x) × dx + (point.y - start.y) × dy) / lengthSq
t = clamp(t, 0, 1)  // Limitar al segmento

closest.x = start.x + t × dx
closest.y = start.y + t × dy

distance = √((point.x - closest.x)² + (point.y - closest.y)²)
```

### Fórmula 2: Detección Círculo-Borde

```
Si: distance < radioJugador + grosorPared
Entonces: HAY COLISIÓN
```

### Fórmula 3: Penetración

```
minSafeDistance = radioJugador + grosorPared
penetration = minSafeDistance - distanciaActual

Si: penetration > 0
Entonces: El jugador necesita ser empujado
Monto = penetration + margenSeguridad (1.0px)
```

### Fórmula 4: Expansión Lineal del Pulso

```
currentRadius(t) = (t / duration) × maxRadius

Para Ping:   currentRadius(0.3) = (0.3 / 0.6) × 150 = 75px
Para Shockwave: currentRadius(0.25) = (0.25 / 0.5) × 250 = 125px
```

### Fórmula 5: Distancia Centro-Centro (Pulso)

```
distance = √((pulso.x - pared_centro.x)² + (pulso.y - pared_centro.y)²)

Si: distance ≤ currentRadius
Entonces: Pared está dentro del pulso
```

---

## Diagrama de Arquitectura

```
┌─────────────────────────────────────────────────────────────────────────┐
│                          GAME LOOP (Flame)                             │
│                      Ejecuta a 60 FPS (16.67ms)                        │
└──────────────────────────┬──────────────────────────────────────────────┘
                           │
                           ▼
        ┌──────────────────────────────────────────┐
        │      GameBlack.update(double dt)         │
        └──────────────┬───────────────────────────┘
                       │
         ┌─────────────┼─────────────┐
         │             │             │
         ▼             ▼             ▼
    
┌─────────────────┐ ┌──────────────────┐ ┌──────────────────┐
│  Player.update  │ │ PingPulse.update │ │ Shockwave.update │
│   (Movimiento)  │ │   (Expansión)    │ │    (Expansión)   │
└────────┬────────┘ └──────────────────┘ └──────────────────┘
         │
         ▼
┌─────────────────────────────────────────┐
│ Player._resolveCollisions()             │
│ ┌───────────────────────────────────┐   │
│ │ para cada pared:                  │   │
│ │  1. checkCircleWallCollision()    │   │
│ │  2. resolveCircleWallCollision()  │   │
│ │  3. position = updatedPosition    │   │
│ └───────────────────────────────────┘   │
└─────────────────────────────────────────┘
                   
         ┌─────────────────────────────────────────┐
         │ GameBlack._updateWallInteractions()     │
         │ ┌───────────────────────────────────┐   │
         │ │ PING: Revelar paredes en radio    │   │
         │ │ - Detectar frente de onda         │   │
         │ │ - Llamar wall.onPingHit()         │   │
         │ └───────────────────────────────────┘   │
         └─────────────────────────────────────────┘
         
         ┌─────────────────────────────────────────┐
         │ GameBlack._revealWithShockwave()        │
         │ ┌───────────────────────────────────┐   │
         │ │ SHOCKWAVE: Revelar enemigos       │   │
         │ │ - Detectar radio máximo           │   │
         │ │ - Llamar enemy.revealTemporarily()│   │
         │ └───────────────────────────────────┘   │
         └─────────────────────────────────────────┘
         
         ┌─────────────────────────────────────────┐
         │ GameBlack._processShockwaveEffects()    │
         │ ┌───────────────────────────────────┐   │
         │ │ SHOCKWAVE: Destruir paredes       │   │
         │ │ - Detectar radio máximo           │   │
         │ │ - Si isFragile: removeFromParent()│   │
         │ └───────────────────────────────────┘   │
         └─────────────────────────────────────────┘
```

---

## Ejemplos Prácticos

### Ejemplo 1: Jugador Choca con Pared Izquierda

**Escenario**: Jugador moviéndose hacia la izquierda, pared vertical a su izquierda

```
FRAME 1:
position = (100, 200)
inputDirection = (-1, 0)  // Izquierda
velocity = (-50, 0)
newPosition = (100, 200) + (-50, 0) × 0.0167 = (99.165, 200)

Pared: x = [50, 60], y = [100, 300]

COLISIÓN CHECK:
- Borde izquierdo: x=50
- Distance = |99.165 - 50| = 49.165px
- 49.165 > 4.5 + 5.0 = NO COLISIÓN

FRAME 2-10: (Continúa acercándose)

FRAME 11:
newPosition = (50.5, 200)
Distance = |50.5 - 50| = 0.5px
0.5 < 9.5 = ¡COLISIÓN!

RESOLUCIÓN:
- closestPoint = (50, 200)  [en el borde izquierdo]
- normal = (-1, 0)  [empujar hacia la izquierda]
- penetration = 9.5 - 0.5 = 9.0px
- newPos = (50.5, 200) + (-1, 0) × (9.0 + 1.0)
         = (50.5, 200) + (-10.0, 0)
         = (40.5, 200)  ✓ Afuera de la pared

FRAME 12:
position = (40.5, 200)  [Separado de la pared]
```

---

### Ejemplo 2: Ping Revela Paredes

**Escenario**: Jugador en (500, 500) emite ping, pared en (600, 500)

```
TIEMPO: 0.0s
- PingPulse crea en position (500, 500)
- currentRadius = 0
- activePings.add(ping)

TIEMPO: 0.2s
- currentRadius = (0.2 / 0.6) × 150 = 50px
- Wall center = (625, 525)
- distance = √((500-625)² + (500-525)²) 
          = √(15625 + 625) = √16250 ≈ 127.5px
- 127.5 ≤ 50? NO → Wall NO alcanzada todavía

TIEMPO: 0.35s
- currentRadius = (0.35 / 0.6) × 150 = 87.5px
- distance = 127.5px (no cambia)
- 127.5 ≤ 87.5? NO → Aún no

TIEMPO: 0.45s
- currentRadius = (0.45 / 0.6) × 150 = 112.5px
- 127.5 ≤ 112.5? NO → Casi...

TIEMPO: 0.48s
- currentRadius = (0.48 / 0.6) × 150 = 120px
- distance > 120 - 10? = 127.5 > 110? SÍ
- ¡DETECTADA! wall.onPingHit()

EFECTO:
- wall._isRevealed = true
- wall._revealTimer = 0.6s
- wall.getColor() ahora retorna blanco (visible)
- Renderiza como línea blanca en pantalla

TIEMPO: 0.6s
- Ping completa
- removFromParent()
- activePings.removeWhere(...) → eliminado
```

---

### Ejemplo 3: Shockwave Destruye Pared Frágil

**Escenario**: Jugador en (500, 500) emite shockwave, pared frágil en (600, 500)

```
TIEMPO: 0.0s
- ShockwavePulse crea en position (500, 500)
- maxRadius = 250px
- duration = 0.5s

TIEMPO: 0.25s
- currentRadius = (0.25 / 0.5) × 250 = 125px
- Wall center = (625, 525)
- distance = 127.5px
- 127.5 < 250? SÍ → Dentro del rango

TIEMPO: 0.5s
- currentRadius = 250px
- isComplete = true ← Entra al if en GameBlack.update()

PROCESAMIENTO:
affectedWalls = level.getActiveWalls().where((wall) {
  distance = 127.5px
  return 127.5 < 250  // ✓ AFECTADA
}).toList()

for (final wall in affectedWalls) {
  if (wall.isFragile && wall.isDestructible) {
    wall.removeFromParent()  // ¡ELIMINADA!
  }
}

RESULTADO:
- Wall se elimina de level.walls
- En siguiente frame, player.levelWalls = level.getActiveWalls()
  ya no incluye esta pared
- El jugador puede pasar a través ahora
```

---

## Resumen Comparativo

| Aspecto | Sistema 1 | Sistema 2 | Sistema 3 |
|---------|-----------|-----------|-----------|
| **Tipo** | Física | Detección | Destrucción |
| **Frecuencia** | Cada frame | Cada frame | Una sola vez |
| **Forma Colisión** | Círculo-Borde | Centro-Centro | Centro-Centro |
| **Rango** | Contacto directo | 150px (Ping) / 250px (Shockwave) | 250px |
| **Función** | Bloquear movimiento | Revelar visualmente | Eliminar obstáculos |
| **Matemáticas** | Geometría 2D | Distancia Euclideana | Distancia Euclideana |
| **Margen Error** | ±0.1px | Ninguno | Ninguno |

---

## Conclusión

El sistema de colisiones de Black Echo es **jerárquico y especializado**:

1. **Primero**: Físicas (Jugador-Escenario) previenen atravesar paredes
2. **Segundo**: Detección (Pulsos-Escenario) revela el mundo
3. **Tercero**: Destrucción (Shockwave-Frágiles) modifica el nivel

Cada sistema usa las matemáticas más eficientes para su caso de uso, creando una experiencia de juego fluida y predecible. ✨

