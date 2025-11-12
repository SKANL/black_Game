# Black Echo - Game Development Guide

## Overview

Black Echo es un juego desarrollado con Flutter y Flame que implementa la narrativa del "Proyecto Casandra". El jugador controla al Sujeto 7, un agente ciego con capacidades sónicas especiales, navegando a través de un complejo oscuro.

## Características Implementadas

### Sistema de Nivel y Geometría

- **Colisión Círculo-Rectángulo**: Sistema robusto de colisiones entre el jugador circular y paredes rectangulares
- **Paredes Frágiles vs Sólidas**: Las paredes frágiles se pueden destruir con la habilidad Shockwave
- **Generación Procedural de Niveles**: Estructura de celda + pasillo en el primer nivel

### Componente Jugador (Sujeto 7)

- **Movimiento Fluido**: Sistema de movimiento con inercia y fricción realista
- **Control de Entrada**: Input normalizado desde el joystick virtual (-1 a 1 en ambos ejes)
- **Sistema de Cargas**: El Shockwave consume cargas que se regeneran

### Habilidades

#### Ping (Ecolocalización)

- Pulso expansivo que se emite desde la posición del jugador
- Visual: Círculo concéntrico que crece con líneas radiales
- Hace que las paredes se iluminen al ser alcanzadas
- No consume cargas

#### Shockwave (Grito de Ruptura)

- Onda expansiva más rápida y poderosa que el Ping
- Visual: Círculo rojo brillante con explosión central
- Destruye todas las paredes frágiles en su radio de acción
- Consume 1 carga (máximo 3)
- Las cargas se restauran al absorber Núcleos Resonantes (implementación futura)

### Sistema HUD

#### Joystick Virtual

- Ubicado en la esquina inferior izquierda
- Radio base de 50px con knob de 20px
- Control visual de la dirección del movimiento
- Se activa al tocar/hacer clic

#### Botones de Habilidades

- **Ping**: Botón cyan en la esquina inferior derecha
- **Shockwave**: Botón rojo en la esquina inferior derecha
- El botón Shockwave se desactiva cuando no hay cargas disponibles
- Animación de presión con scaling

#### Contador de Cargas

- Ubicado en la esquina superior derecha
- Muestra cargas actuales/máximas de forma visual
- Puntos azules: cargas disponibles
- Puntos grises: cargas no disponibles

### Sistema de Cámara

- **Seguimiento Suave**: La cámara sigue al jugador con interpolación
- **Factor de Suavizado Configurable**: 0.12 por defecto (ajustable)
- Proporciona una sensación cinematográfica sin mareos

## Estructura de Archivos

```
lib/game/
├── game_black.dart              # Clase principal del juego (FlameGame)
├── components/
│   └── smooth_camera.dart       # Cámara con seguimiento suave
├── entities/
│   ├── level/
│   │   ├── level.dart          # Generador del nivel
│   │   ├── wall.dart           # Componente de pared
│   │   └── collision_resolver.dart # Sistema de colisiones
│   ├── player/
│   │   └── player.dart         # Componente del jugador
│   ├── abilities/
│   │   ├── ping_pulse.dart     # Pulso de Ping
│   │   └── shockwave_pulse.dart # Pulso de Shockwave
│   └── unicorn/
│       └── unicorn.dart         # Componente heredado (no usado actualmente)
└── view/
    ├── game_page.dart           # Página principal del juego
    └── hud/
        ├── game_hud.dart        # HUD principal
        ├── virtual_joystick.dart # Control de joystick
        ├── ability_button.dart   # Botones de habilidades
        └── charge_display.dart   # Contador de cargas

test/
├── game/
│   ├── entities/
│   │   ├── level/
│   │   │   └── level_test.dart
│   │   └── player/
│   │       └── player_test.dart
│   └── components/
└── helpers/
    └── (utilidades de test)
```

## Cómo Ejecutar

### Desarrollo

```bash
# Flavor development
flutter run --flavor development --target lib/main_development.dart

# Flavor staging
flutter run --flavor staging --target lib/main_staging.dart

# Flavor production
flutter run --flavor production --target lib/main_production.dart
```

### Testing

```bash
# Ejecutar todos los tests
flutter test

# Ejecutar tests con cobertura
flutter test --coverage

# Ver reporte de cobertura
flutter test --coverage && genhtml coverage/lcov.info -o coverage/
open coverage/index.html
```

## Arquitectura y Patrones

### Separación de Responsabilidades

- **GameBlack**: Orquestación principal, integración de sistemas
- **Player**: Lógica de movimiento y manejo del estado del jugador
- **Level**: Generación y gestión del nivel
- **HUD**: Interfaz de usuario completamente separada de la lógica del juego

### Flujo de Control

1. El jugador interactúa con el HUD (joystick/botones)
2. Los callbacks invocan métodos en GameBlack
3. GameBlack actualiza el estado del Player y las habilidades
4. Flame renderiza los componentes y la cámara sigue al jugador

### Optimizaciones de Rendimiento

- **Colisiones Espaciales**: Solo verifican paredes "activas" (no removidas)
- **Pulsos Almacenados**: Mantiene lista de pulsos activos para actualización eficiente
- **Renders Personalizados**: Canvas drawing en lugar de sprites para reducir memoria
- **Sin Assets**: Todo se dibuja proceduralmente para máxima compatibilidad móvil

## Conceptos Clave de Gameplay

### Sistema de Colisiones

```dart
// El sistema detecta y resuelve colisiones en el update
CollisionResolver.checkCircleWallCollision(playerPos, playerRadius, wall)
CollisionResolver.resolveCircleWallCollision(playerPos, playerRadius, wall)
```

### Propagación de Onda

Los pulsos (Ping y Shockwave) se expanden desde el jugador:

- **Ping**: Radio 150px en 0.6s (suave, revelador)
- **Shockwave**: Radio 250px en 0.5s (rápido, destructivo)

### Destrucción de Paredes

Solo las paredes marcadas como `isFragile = true` se destruyen con Shockwave:

```dart
// Proceso:
1. ShockwavePulse se expande
2. En update(), se detectan paredes en el radio
3. Las paredes frágiles se removenFromParent()
4. El siguiente frame, las colisiones se recalculan sin ellas
```

## Características Futuras

### Próximas Implementaciones

- [ ] Enemigos (Resonancias) con IA de seguimiento
- [ ] Sistema de absorbción de Núcleos Resonantes
- [ ] Cambio dinámico de perspectiva de cámara
- [ ] First-person view como Doom
- [ ] Perspectiva Flappy Bird
- [ ] Falso 3D (isométrico o seudo-3D)
- [ ] Ecos Narrativos (audio y visuales)
- [ ] Sistema de energía y recarga
- [ ] Niveles procedurales progresivos
- [ ] Historial de puntuaciones

## Optimizaciones Implementadas

### Móviles

- **Bajo uso de memoria**: No se usan assets externos
- **Rendering eficiente**: Canvas drawing optimizado
- **60 FPS target**: Sin animaciones costosas
- **Input responsivo**: Joystick con feedback inmediato

### Escalabilidad

- **Arquitectura modular**: Cada sistema es independiente
- **Fácil de extender**: Sistema de componentes bien separado
- **Tests integrados**: Framework de pruebas desde el inicio

## Debugging y Troubleshooting

### El juego no compila

```bash
# Limpiar caché
flutter clean
flutter pub get

# Ejecutar análisis
flutter analyze
```

### Performance baja

- Reducir el número de paredes en el nivel
- Aumentar el factor de suavizado de cámara
- Reducir el radio de los pulsos

### Colisiones erráticas

- Verificar que `level.walls` se actualiza después de destrucción
- Asegurarse de que el radio del jugador es coherente con la geometría

## Notas de Desarrollo

### Código Sin Assets

Todo está renderizado con Canvas y Dart puro:

```dart
// Ejemplo: Dibujar un círculo
canvas.drawCircle(Offset.zero, playerRadius, paint);
```

### System de Inyección de Dependencias

Se usa `HasGameReference` para acceder al juego desde componentes:

```dart
class Player extends PositionComponent with HasGameReference {
  // Acceso a: game.size, game.activatePing(), etc.
}
```

### Convenciones de Código

- Nombres en CamelCase para clases y variables
- snake_case para parámetros de configuración
- Comentarios explicativos en sistemas complejos
- Tests para toda la lógica de negocio crítica

## Recursos y Referencias

- [Flame Documentation](https://flame-engine.org/)
- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Language](https://dart.dev/guides)
- [Very Good Ventures - Very Good Game Template](https://github.com/VeryGoodOpenSource/very_good_game_template)
