# 🚀 Próximo Desarrollo - Black Echo Game

## 📊 Estado Actual del Proyecto

### ✅ Implementado (Core Loop Funcional)

1. **Sistema de Colisiones V3**
   - Detección círculo-rectángulo precisa
   - Simetría perfecta (sin asimetría izq/der)
   - Sin penetración de geometría
   - ✅ **Estado:** Optimizado y validado

2. **Nivel Procedural**
   - Celda rectangular + pasillo
   - Paredes frágiles (destructibles) y sólidas
   - Generación dinámico
   - ✅ **Estado:** Funcional

3. **Jugador (Sujeto 7)**
   - Movimiento con inercia/fricción
   - Ceguera total (invisibilidad hasta activar habilidades)
   - Sistema de cargas (máx 3)
   - ✅ **Estado:** Implementado

4. **Habilidades**
   - **Ping**: Ecolocalización (revela paredes, radio 150px)
   - **Shockwave**: Grito destructivo (destruye frágiles, radio 250px)
   - ✅ **Estado:** Funcional

5. **HUD**
   - Joystick virtual (input direccional)
   - Botones de habilidades
   - Contador de cargas
   - ✅ **Estado:** Completo

6. **Cámara**
   - Seguimiento suave del jugador
   - ✅ **Estado:** Implementado

---

## 📖 Análisis del Lore vs Estado Actual

### Elementos del Lore Implementados ✅

```
Sujeto 7 (El Jugador):
  ✅ Ciego (invisibilidad inicial)
  ✅ Puede emitir Ping (ecolocalización)
  ✅ Puede emitir Shockwave (Grito de Ruptura)
  ✅ Tiene cargas limitadas de Shockwave
  ⚠️ Las cargas se regeneran (PERO: en lore deben venir de Núcleos Resonantes)

Entorno:
  ✅ Complejo oscuro (fondo negro, sin luz)
  ✅ Estructuras destructibles (paredes frágiles)
  ✅ Laberinto de paredes
  ❌ FALTA: Las Resonancias (enemigos)
  ❌ FALTA: Núcleos Resonantes (recursos)
  ❌ FALTA: Escape del complejo (objetivo final)
```

---

## 🎯 Prioridades de Desarrollo (Recomendadas)

### **FASE 1: ENEMIGOS (Crítico para Core Loop)**

**¿Por qué primero?** El lore central es "cazador vs cazados". Sin enemigos, el juego es solo navegación.

#### 1.1 Resonancia Básica (Enemigo Simple)

**Archivo:** `lib/game/entities/resonance/resonance.dart`

```dart
class Resonance extends PositionComponent with HasGameReference {
  // Propiedades físicas
  - Vector2 position
  - double radius = 5.0px (similar a Sujeto 7)
  - Vector2 velocity
  
  // Comportamiento
  - Estado: ERRÁTICO, CAZANDO, MUERTO
  - Movimiento: Errático (cambio de dirección aleatorio cada 1-2s)
  - Sensibilidad Sónica: Reacciona a Ping/Shockwave detectando a jugador
  - Audio (sonido de "gemido" distorsionado)
  
  // Salud/Energía
  - health: 100
  - Recibe daño al ser alcanzado por Shockwave
  
  // Interacción con jugador
  - Si toca al jugador: Ambos reciben daño?
  - Si es destruida: Deja caer Núcleo Resonante
}
```

**Comportamiento IA:**
```
Estado ERRÁTICO (default):
  - Se mueve lentamente en dirección aleatoria
  - Cada 1-2s cambia de dirección
  - Sin agresión activa

Escucha Ping:
  - Cambios de estado: CAZANDO (busca origen)
  - Se mueve hacia posición del jugador
  - Acelera si está en rango cercano (50px)

Recibe Shockwave:
  - Toma daño
  - Si health ≤ 0: Muere
  - Emite "grito de agonía" (audio)

Estado CAZANDO:
  - Se persigue al jugador
  - Más agresiva, más rápida
  - Si pierde contacto por 3s: Vuelve a ERRÁTICO
```

**Renderizado:**
```dart
// Similar al jugador pero:
- Color: ROJO oscuro (#800000) - invisible al principio
- Se revela al detectar Ping/Shockwave (WHITE momentáneamente)
- Tamaño: 5px radio (ligeramente más pequeño que jugador 4.5px)
- Aura roja distorsionada (más agresiva que la del jugador)
```

---

#### 1.2 Núcleo Resonante (Recompensa/Recurso)

**Archivo:** `lib/game/entities/items/resonant_core.dart`

```dart
class ResonantCore extends PositionComponent with HasGameReference {
  // Propiedades
  - Vector2 position (donde murió la Resonancia)
  - double radius = 3.0px
  - energyAmount: 1 (restaura 1 carga de Shockwave)
  
  // Comportamiento
  - Pulsación visual (escala 0.9 → 1.1 constantemente)
  - Color: CIAN brillante (#00FFFF) - atrae al jugador
  - Emite "zumbido" de frecuencia (audio)
  - Se destruye al ser tocado por jugador
  
  // Efecto al absorber
  - Restaura 1 carga de Shockwave
  - Reproduce "sonido de absorción" (scifi beep)
  - Emite "eco narrativo": Breve susurro del laboratorio (lore)
}
```

**Eco Narrativo (Audio):**
```
Cuando absorbes el Núcleo, escuchas:
  - Fragmento aleatorio de 1-2 segundos
  - Opciones:
    * Alarma de laboratorio distorsionada
    * Voz de científico hablando (ininteligible)
    * Grito de otra Resonancia
    * Sonido de máquinas fallando
  - Volumen bajo, etéreo, distorsionado
```

---

### **FASE 2: SISTEMA DE ONDAS SÓNICAS (Audio Inmersivo)**

**¿Por qué segundo?** Complementa los enemigos y aumenta inmersión narrativa.

#### 2.1 Ping Audible

El Ping ya es visual, pero necesita:
- Sonido: "Chirp" sónico (tono ascendente, tipo sonar)
- Duración: 0.2s mientras se emite, luego silencio
- Efecto: El sonido es lo que "alerta" a las Resonancias

#### 2.2 Shockwave Audible

- Sonido: "Boom" grave y distorsionado (tipo trueno)
- Duración: 0.5s
- Efecto de impacto (reverberación)

#### 2.3 Gemidos de Resonancia

- Sonido de fondo cuando hay Resonancias cerca
- Volumen/tono aumenta con proximidad
- Ayuda al jugador a "sentir" dónde están

#### 2.4 Ecos Narrativos (Sistema Completo)

Ver **FASE 5: NARRATIVA** más adelante.

---

### **FASE 3: MEJORAS A NIVEL**

#### 3.1 Múltiples Niveles

**Generación Progresiva:**
```
Nivel 1: Simple (1 celda + pasillo)
Nivel 2: Intermedio (2 celdas conectadas)
Nivel 3: Complejo (3+ celdas, más enemigos)
...
Nivel N: Escape (acceso a salida del complejo)
```

#### 3.2 Progresión de Dificultad

```
Nivel 1: 1 Resonancia lenta
Nivel 2: 2 Resonancias moderadas
Nivel 3: 3 Resonancias rápidas
...

Modificadores:
- Laberinto más complejo
- Menos paredes frágiles (menos recursos)
- Espacios más estrechos
```

#### 3.3 Sala de Escape

```
Objetivo final del juego:
- Llegar a una "Puerta de Salida" (componente especial)
- Está bloqueada por paredes
- Solo se abre si destruyes cierta cantidad de paredes
- Representa escapar del complejo
```

---

### **FASE 4: MECÁNICAS AVANZADAS**

#### 4.1 Radiación Sónica (Daño sobre Tiempo)

```dart
class SonicRadiation {
  // Cada vez que absorbes un Núcleo, ganas "radiación"
  - radiationLevel: 0-100
  - Aumenta: +5 por cada Núcleo absorbido
  - Decrece: -1 por segundo cuando NO atacas
  
  Efectos:
  - Visualization: Pulsación roja alrededor del jugador (distorsión)
  - Si radiationLevel > 50: Sonido distorsionado de fondo
  - Si radiationLevel > 80: El jugador comienza a vibrar (visual)
  - Si radiationLevel > 100: GAME OVER (te vuelves Resonancia)
  
  Narrativa: La absorción de Núcleos te está corrompiendo
}
```

#### 4.2 Visión Sónica Mejorada

```dart
// Actualmente: Las paredes se iluminan con Ping/Shockwave
// Mejora: Mostrar "mapa mental" del jugador
- Cuando activas Ping, se dibuja un "mapa de ecos"
- Muestra contornos de paredes en rango
- Dura 1 segundo después del Ping
- Ayuda al jugador a navegar
```

#### 4.3 Ondas Sónicas Más Interactivas

```dart
// Ping actual: Solo revela paredes
// Mejora: Puede abrir puertas especiales, activar mecanismos

class SonicPuzzle {
  // Elemento: Panel que solo responde a Ping/Shockwave
  - Si recibes Ping: Se ilumina, emite "beep" de confirmación
  - Si recibes Shockwave: Se desactiva
  - Pueden abrir/cerrar puertas de paredes
}
```

---

### **FASE 5: NARRATIVA E INMERSIÓN**

#### 5.1 Sistema de Ecos Narrativos (Voz/Audio)

```dart
class NarrativeEcho {
  // Reproduce fragmentos de audio narrativo basado en progreso
  
  Triggers:
  - Inicio del juego: Tutorial / Situación inicial
  - Primer Núcleo absorbido: Primer eco (voz de científico)
  - Cada 3 Núcleos: Eco más perturbador (agonía de otra Resonancia)
  - Radiación > 50: Los ecos interfieren con tus pensamientos
  - Final: Monólogo de despedida / Corrupción total
  
  Ejemplos:
  
  Echo 1 (Científico):
    "Sujeto 7... registros muestran que está consciente... 
     el complejo... colapsando..."
  
  Echo 2 (Otra Resonancia):
    (Grito distorsionado de agonía)
    "¿Por qué... no muero...?"
  
  Echo 3 (Tu propia voz):
    "¿De quién es ese recuerdo...? 
     ¿Es mío...?"
  
  Echo 4 (Radiación alta):
    (Múltiples voces superpuestas, incomprehensibles)
}
```

#### 5.2 Cinemática de Apertura

```
Escena: Despertando en la celda de contención
  - Oscuridad total (NEGRO)
  - Audio: Alarma distante, máquinas fallando
  - Voz: "Sujeto 7... ¿está despierto...?"
  - Silencio
  - Transición: El juego comienza (aparece HUD)
```

#### 5.3 Múltiples Finales

```
Final 1: ESCAPE (Buen Final)
  - Llegas a la salida sin que radiationLevel > 80
  - Cinemática: Salida del complejo, luz solar
  - Audio: Silencio finalmente
  - Narrativa: "He escapado... pero ¿cuánto queda de mí?"

Final 2: CORRUPCIÓN (Malo)
  - radiationLevel > 100
  - Cinemática: Tu visión falla, te conviertes en Resonancia
  - Audio: Tu grito se distorsiona
  - Narrativa: "No... no soy... ellos..."
  - Game Over, retorna a menú

Final 3: SACRIFICIO (Neutral)
  - Permite que todas las Resonancias te caceń
  - Cinemática: Luchas contra múltiples enemigos
  - Audio: Batalla épica
  - Game Over, retorna a menú
```

---

## 🎮 Flujo de Juego Recomendado

### **Core Loop Final**

```
1. Inicio: Apareces ciego en celda oscura
2. Navega: Usa Ping para "ver" paredes
3. Pelea: Resonancias reaccionan a tus Pings
4. Ofensiva: Usa Shockwave para destruir enemigos
5. Recompensa: Absorbes Núcleo Resonante (+1 carga)
6. Corrupción: Radiación sónica aumenta
7. Progresión: Avanzas a siguiente nivel/sala
8. Repeat: Hasta llegar a salida o corromperte
```

### **Orden de Implementación (Recomendado)**

**SEMANA 1: FASE 1 (Enemigos)**
- [ ] Resonancia básica con IA errática
- [ ] Núcleo Resonante colectable
- [ ] Integración en nivel actual
- [ ] Tests para ambos componentes

**SEMANA 2: FASE 4.1 (Radiación)**
- [ ] Sistema de radiación sónica
- [ ] Visualization del estado
- [ ] Game Over por radiación
- [ ] Tests

**SEMANA 3: FASE 3 (Múltiples Niveles)**
- [ ] Generador de múltiples niveles
- [ ] Progresión de dificultad
- [ ] Sistema de transición entre niveles
- [ ] Sala de escape

**SEMANA 4: FASE 2 (Audio)**
- [ ] Sistema de audio para Ping/Shockwave
- [ ] Gemidos de Resonancia
- [ ] Ecos narrativos básicos
- [ ] Tests de audio

**SEMANA 5: FASE 5 (Cinemáticas + Finales)**
- [ ] Cinemática de apertura
- [ ] Múltiples finales
- [ ] Pantalla de Game Over
- [ ] Menú principal

---

## 🛠️ Archivos a Crear

```
lib/game/entities/
├── resonance/
│   ├── resonance.dart (150 líneas aprox)
│   ├── resonance_ai.dart (100 líneas aprox)
│   └── resonance_barrel.dart
├── items/
│   ├── resonant_core.dart (80 líneas aprox)
│   └── items_barrel.dart
└── effects/
    ├── sonic_radiation.dart (60 líneas aprox)
    └── effects_barrel.dart

lib/game/view/
├── cinematics/
│   ├── opening_cinematic.dart (100 líneas aprox)
│   └── cinematic_barrel.dart
└── hud/
    └── radiation_display.dart (80 líneas aprox)

test/game/entities/
├── resonance/
│   └── resonance_test.dart
├── items/
│   └── resonant_core_test.dart
└── effects/
    └── sonic_radiation_test.dart
```

---

## 💡 Recomendación Final

**Empezar por FASE 1 (Enemigos)** porque:

1. ✅ **Cierra el Loop Narrativo**: Sin enemigos, el lore no tiene sentido
2. ✅ **Añade Gameplay**: El juego actual es solo exploración, necesita combate
3. ✅ **Bajo Riesgo**: No afecta sistemas existentes
4. ✅ **Alto Impacto**: Transforma el juego inmediatamente
5. ✅ **Prepara Futuro**: Todos los sistemas posteriores dependen de esto

**Tiempo Estimado:**
- Resonancia básica: **4-6 horas**
- Núcleo Resonante: **2-3 horas**
- Integración y Tests: **2-3 horas**
- **Total Fase 1: ~8-12 horas**

**Después de esto**, el juego tiene un loop jugable completo y puedes iterar sobre mecánicas y narrativa.

---

## 📝 Checklist de Estado Actual

```
CORE SYSTEMS:
  ✅ Colisiones (V3 - Óptimo)
  ✅ Movimiento del Jugador
  ✅ Nivel y Geometría
  ✅ Habilidades (Ping/Shockwave)
  ✅ HUD
  ✅ Cámara

FALTA PARA LOOP COMPLETO:
  ❌ Enemigos (Resonancias)
  ❌ Recompensas (Núcleos)
  ❌ Sistema de radiación
  ❌ Múltiples niveles
  ❌ Audio inmersivo
  ❌ Narrativa (Ecos)
  ❌ Cinemáticas
```

**Juego actual:** 60% completo (sistema)
**Juego con Fase 1:** 75% completo (jugable)
**Juego con todas las fases:** 100% completo (experiencia completa)

---

**Próximo Paso:** ¿Quieres que comience a implementar la **FASE 1 (Resonancias + Núcleos)**?
