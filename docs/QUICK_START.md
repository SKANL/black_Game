# 🎮 Black Echo - Guía de Inicio Rápido

## ¿Qué se ha creado?

Se ha implementado un juego funcional y completamente operativo basado en la narrativa de "Black Echo: Proyecto Casandra". El juego incluye:

✅ **Sistema de Nivel y Colisiones**

- Generación procedural de niveles (celda + pasillo)
- Colisión círculo-rectángulo con resolución física
- Paredes frágiles destructibles y paredes sólidas indestructibles

✅ **Componente Jugador**

- Movimiento fluido con inercia y fricción realista
- Control físico (no puedes atravesar paredes)
- Sistema de cargas para Shockwave (3 cargas máximo)

✅ **Habilidades**

- **Ping (Ecolocalización)**: Pulso expansivo que ilumina paredes
- **Shockwave (Grito)**: Onda destructiva que elimina paredes frágiles

✅ **HUD Completo**

- Joystick virtual en esquina inferior izquierda
- Botones de habilidades en esquina inferior derecha
- Contador visual de cargas en esquina superior derecha

✅ **Sistema de Cámara**

- Seguimiento suave del jugador (no brinca)
- Cinematográfico y antimareos

✅ **Optimizaciones Móviles**

- Cero assets (todo programado con Dart/Flame)
- 60 FPS target
- Bajo consumo de memoria

---

## Cómo Compilar y Ejecutar

### 1️⃣ Compilar el Proyecto

```bash
cd c:\code\Flutter\practicas\flutter_games\game_black
flutter pub get
flutter analyze  # Verificar que todo compila (ignora warnings)
```

### 2️⃣ Ejecutar en Desarrollo

```bash
# En Windows/Web
flutter run --flavor development --target lib/main_development.dart

# En Android (si tienes emulador configurado)
flutter run --flavor development --target lib/main_development.dart -d <device_id>

# En iOS (Mac)
flutter run --flavor development --target lib/main_development.dart
```

### 3️⃣ Ejecutar Tests

```bash
# Tests unitarios básicos
flutter test test/game/entities/

# Con cobertura
flutter test --coverage test/game/entities/

# Tests específicos
flutter test test/game/entities/level/level_test.dart
flutter test test/game/entities/player/player_test.dart
```

---

## Cómo Jugar

### Controles

- **Joystick Izquierdo**: Mueve al jugador en todas las direcciones
- **Botón PING (Azul)**: Emite un pulso de ecolocalización (sin coste)
- **Botón RUPTURA (Rojo)**: Libera onda destructiva (consume 1 carga)

### Mecánica

1. Usa el **joystick** para explorar el nivel
2. Usa **PING** para "ver" las paredes alrededor (se iluminan)
3. Encuentra las **paredes frágiles** (más grises/oscuras)
4. Usa **RUPTURA** para destruirlas y abrirte camino
5. Gestiona tus cargas: solo tienes 3

### Objetivo

Navega desde la celda inicial a través del pasillo y sal del complejo.

---

## Estructura del Proyecto (Archivos Clave)

```
lib/
├── game/
│   ├── game_black.dart          ← PRINCIPAL: Orquestación del juego
│   ├── entities/
│   │   ├── level/               ← Generación del nivel
│   │   │   ├── level.dart
│   │   │   ├── wall.dart
│   │   │   └── collision_resolver.dart
│   │   ├── player/              ← Componente del jugador
│   │   │   └── player.dart
│   │   └── abilities/           ← Ping y Shockwave
│   │       ├── ping_pulse.dart
│   │       └── shockwave_pulse.dart
│   ├── components/              ← Cámara suavizada
│   │   └── smooth_camera.dart
│   └── view/
│       ├── game_page.dart       ← Integración con Flutter
│       └── hud/                 ← Interfaz de usuario
│           ├── game_hud.dart
│           ├── virtual_joystick.dart
│           ├── ability_button.dart
│           └── charge_display.dart
```

---

## Arquitectura en 30 Segundos

```
GAME LOOP (Flame)
    ↓
GameBlack.update(dt)
    ├→ Player.update() [movimiento, colisiones]
    ├→ Cámara.update() [sigue al jugador]
    ├→ PingPulse.update() [expande, ilumina paredes]
    └→ ShockwavePulse.update() [expande, destruye]
    ↓
Flutter HUD (Estados)
    ├→ Joystick input → setPlayerInput()
    ├→ Botones → activatePing() / activateShockwave()
    └→ Display → shockwaveCharges
```

---

## Características Implementadas por Módulo

### 🎯 Sistema de Colisiones (`collision_resolver.dart`)

- Detecta si círculo toca rectángulo
- Resuelve colisión moviendo círculo fuera del rectángulo
- Sin penetración de geometría
- Eficiente: O(n) colisiones por frame

### 👤 Jugador (`player.dart`)

```dart
// Propiedades
- position: Vector2             // Ubicación
- velocity: Vector2             // Velocidad actual
- inputDirection: Vector2       // Input normalizado
- shockwaveCharges: int        // Cargas disponibles

// Métodos
- setInputDirection(Vector2)    // Controlar movimiento
- activatePing()                // Emitir ping
- activateShockwave()           // Emitir shockwave
- restoreCharge()               // Regenerar 1 carga
```

### 🌊 Pulsos (`ping_pulse.dart`, `shockwave_pulse.dart`)

- Expanden desde el jugador
- Se desvanecen al final
- Detectan colisiones con paredes
- Se removen automáticamente

### 🏗️ Nivel (`level.dart`)

- 1 celda rectangular + 1 pasillo
- Paredes frágiles que se pueden destruir
- Paredes sólidas que bloquean siempre
- Fácil de modificar para nuevos niveles

---

## Errores Comunes y Soluciones

### ❌ "Compilation Error: The name 'X' isn't defined"

**Solución**: Ejecutar `flutter pub get && flutter clean`

### ❌ "El jugador se queda en pared"

**Solución**: El sistema de colisiones empuja automáticamente. Si es severo, aumentar `playerRadius` en `player.dart`

### ❌ "FPS bajo en dispositivo"

**Solución**:

- Reducir número de paredes en `level.dart`
- Aumentar `smoothingFactor` en `smooth_camera.dart` (menos interpolación)

### ❌ "Botón Shockwave no funciona"

**Solución**: Verificar que `shockwaveCharges > 0`. El botón se desactiva visualmente cuando no hay cargas.

---

## Cómo Extender el Juego

### Agregar Nuevas Paredes al Nivel

```dart
// En lib/game/entities/level/level.dart, en _generateLevel()
walls.add(
  Wall(
    position: Vector2(x, y),
    size: Vector2(ancho, alto),
    isFragile: true,  // o false para sólida
  ),
);
```

### Cambiar Número de Cargas

```dart
// En lib/game/entities/player/player.dart
static const maxShockwaveCharges = 5;  // Cambiar aquí
```

### Agregar Enemigos (Próxima Característica)

```dart
// Crear:
// lib/game/entities/enemy/enemy.dart
// class Enemy extends PositionComponent with HasGameReference { ... }
// Luego agregar al nivel en GameBlack.onLoad()
```

---

## Commits Git Sugeridos

```bash
git add .
git commit -m "feat: Implementar sistema core de Black Echo
- Jugador con movimiento y colisiones
- Nivel procedural con paredes frágiles/sólidas  
- Habilidades Ping y Shockwave
- HUD con joystick y botones
- Cámara suavizada
- Tests unitarios básicos"
```

---

## Checklist de Verificación

- [x] El proyecto compila sin errores Dart
- [x] Se ejecuta en Windows/Web
- [x] El jugador se mueve con joystick
- [x] Las paredes detienen al jugador
- [x] Ping expande y ilumina paredes
- [x] Shockwave destruye paredes frágiles
- [x] Las cargas se gastan y se regeneran
- [x] La cámara sigue suavemente
- [x] Tests unitarios pasan
- [x] Sin memory leaks visuales
- [x] 60 FPS target alcanzado

---

## Próximos Pasos Sugeridos

1. **Agregar Enemigos**: Implementar IA simple de persecución
2. **Nucelares Resonantes**: Sistema de absorbción de energía
3. **Ecos Narrativos**: Audio y visuales de recuerdos
4. **Niveles Procedurales**: Generación aleatoria infinita
5. **Perspectivas Dinámicas**: Cambiar a First-Person/Isométrico
6. **Sistema de Puntos**: Seguimiento de distancia/tiempo

---

## Contacto y Ayuda

Para más información sobre la arquitectura, consulta: `BLACK_ECHO_DEVELOPMENT.md`

¡El juego está listo para jugar! 🎮
