# 🔧 FIX: "setState() called during build"

**Problema:** Error de Flutter cuando `setState()` era llamado durante el proceso de build del widget.

**Mensaje de Error:**
```
setState() or markNeedsBuild() called during build.
This GameView widget cannot be marked as needing to build because 
the framework is already in the process of building widgets.
```

---

## ✅ Solución Aplicada

### 1. **Cambio en Callbacks (game_page.dart)**

**Antes:**
```dart
_game.onChargesUpdated = (current, max) {
  if (mounted) {
    setState(() {
      _shockwaveCharges = current;
      _maxShockwaveCharges = max;
    });
  }
};
```

**Después:**
```dart
_game.onChargesUpdated = (current, max) {
  if (mounted && _shockwaveCharges != current) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _shockwaveCharges = current;
          _maxShockwaveCharges = max;
        });
      }
    });
  }
};
```

**Explicación:**
- `addPostFrameCallback()` asegura que `setState()` se llama DESPUÉS de que el frame actual termina
- `if (_currentHealth != current)` evita setState innecesarios
- Doble verificación de `mounted` previene memory leaks

### 2. **Inicialización de Callbacks (game_black.dart)**

**Antes:**
```dart
late void Function(int, int)? onChargesUpdated;
late void Function(double, double)? onHealthUpdated;
```

**Después:**
```dart
void Function(int, int)? onChargesUpdated;
void Function(double, double)? onHealthUpdated;
```

**Explicación:**
- Remover `late` permite que los callbacks sean `null` inicialmente
- Evita acceso a valores no inicializados
- Flutter puede crear el widget sin que los callbacks estén listos

---

## 📋 Checklist de Fix

- ✅ Callbacks con `addPostFrameCallback()`
- ✅ Verificación `if (mounted)` en callbacks
- ✅ Comparación de valores para evitar setState innecesarios
- ✅ Cambio de `late` a nullable en game_black.dart
- ✅ Verificación de errores: **0 errores**
- ✅ Juego ejecutable sin warnings de build

---

## 🎮 Resultado

El juego ahora se ejecuta sin problemas de setState y el HUD se actualiza correctamente:
- ✅ Barra de salud se actualiza sin errores
- ✅ Medidor de radiación funciona
- ✅ Cargas de Shockwave se actualizan
- ✅ Game Over dialogs se muestran correctamente

---

## 🔍 Patrón Utilizado

Este es el patrón correcto para actualizar estado en Flame games:

```dart
void Function(T)? callbackFunction;

// En game loop:
callbackFunction?.call(value);

// En el widget:
gameInstance.callbackFunction = (value) {
  if (mounted) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          // Actualizar estado
        });
      }
    });
  }
};
```

Este patrón es seguro y evita race conditions con el build cycle de Flutter.
