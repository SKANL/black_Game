# 📊 Mapa de Desarrollo - Black Echo Game

## Diagrama de Componentes del Juego Final

```
┌──────────────────────────────────────────────────────────────────┐
│                      BLACK ECHO - JUEGO FINAL                   │
├──────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │ ENTIDAD: SUJETO 7 (Jugador)                            │   │
│  │ ✅ Ciego (invisible inicialmente)                       │   │
│  │ ✅ Se revela con Ping/Shockwave                         │   │
│  │ ✅ Movimiento con inercia                               │   │
│  │ ⚠️ Acumula Radiación Sónica (nuevo)                    │   │
│  │ ✅ Puede capturar Núcleos (nuevo)                       │   │
│  └─────────────────────────────────────────────────────────┘   │
│                                                                  │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │ ENTIDADES: RESONANCIAS (Enemigos)                      │   │
│  │ ❌ NO EXISTE AÚN                                        │   │
│  │                                                         │   │
│  │ Comportamiento Necesario:                              │   │
│  │ ├─ Estado: ERRÁTICO (movimiento aleatorio)             │   │
│  │ ├─ Escucha: Reacciona a Ping (busca jugador)           │   │
│  │ ├─ Ataca: Shockwave hace daño, muere                   │   │
│  │ ├─ Suelta: Núcleo Resonante al morir                   │   │
│  │ └─ Audio: Gemidos, gritos agonía                       │   │
│  └─────────────────────────────────────────────────────────┘   │
│                                                                  │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │ RECOMPENSAS: NÚCLEOS RESONANTES (Items)                │   │
│  │ ❌ NO EXISTE AÚN                                        │   │
│  │                                                         │   │
│  │ Propiedades:                                           │   │
│  │ ├─ Aparecen donde mueren Resonancias                   │   │
│  │ ├─ Restauran 1 carga de Shockwave                      │   │
│  │ ├─ Emiten "Ecos Narrativos" (fragmentos de audio)      │   │
│  │ ├─ Aumentan Radiación Sónica del jugador               │   │
│  │ └─ Pulsación visual (cyan brillante)                   │   │
│  └─────────────────────────────────────────────────────────┘   │
│                                                                  │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │ SISTEMA: RADIACIÓN SÓNICA (Mecánica de Progresión)    │   │
│  │ ❌ NO EXISTE AÚN                                        │   │
│  │                                                         │   │
│  │ Progresión:                                            │   │
│  │ ├─ 0-30: Normal (no hay efectos)                       │   │
│  │ ├─ 30-60: Leve (sonido distorsionado de fondo)         │   │
│  │ ├─ 60-80: Moderado (vibración visual del jugador)      │   │
│  │ ├─ 80-100: Severo (visión se distorsiona)              │   │
│  │ └─ >100: CORRUPCIÓN TOTAL (Game Over)                  │   │
│  └─────────────────────────────────────────────────────────┘   │
│                                                                  │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │ SISTEMA: AUDIO NARRATIVO (Ecos del Pasado)             │   │
│  │ ❌ NO EXISTE AÚN (parcialmente en lore)                 │   │
│  │                                                         │   │
│  │ Triggers:                                              │   │
│  │ ├─ Inicio: Tutorial narrativo                          │   │
│  │ ├─ Cada Núcleo: Echo fragmentado de otra Resonancia    │   │
│  │ ├─ Radiación > 50: Los ecos interfieren                │   │
│  │ └─ Final: Monólogo sobre corrupción/escape             │   │
│  └─────────────────────────────────────────────────────────┘   │
│                                                                  │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │ NIVELES (Progresión de Dificultad)                     │   │
│  │ ⚠️ SOLO NIVEL 1 IMPLEMENTADO                            │   │
│  │                                                         │   │
│  │ Nivel 1: Simple (1 celda, 1 Resonancia)                │   │
│  │ Nivel 2: Intermedio (2 celdas, 2 Resonancias)          │   │
│  │ Nivel 3: Complejo (3 celdas, 3 Resonancias)            │   │
│  │ ...                                                     │   │
│  │ Nivel N: ESCAPE (salida del complejo)                  │   │
│  └─────────────────────────────────────────────────────────┘   │
│                                                                  │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │ FINALES MÚLTIPLES                                       │   │
│  │ ❌ NO EXISTE AÚN                                        │   │
│  │                                                         │   │
│  │ Final 1: ESCAPE (Ganador - radiación < 80)             │   │
│  │ Final 2: CORRUPCIÓN (Perdedor - radiación > 100)       │   │
│  │ Final 3: SACRIFICIO (Neutral - Game Over)              │   │
│  └─────────────────────────────────────────────────────────┘   │
│                                                                  │
└──────────────────────────────────────────────────────────────────┘
```

---

## Estado de Implementación por Fase

```
FASE 1: ENEMIGOS Y RECOMPENSAS
├─ Resonancia básica (IA errática)           ❌ 0%
├─ Núcleo Resonante (colectable)             ❌ 0%
├─ Integración en game loop                  ❌ 0%
└─ Tests unitarios                           ❌ 0%
TOTAL FASE 1: ❌ 0% (PENDIENTE)

FASE 2: AUDIO Y NARRATIVA
├─ Sonidos para Ping/Shockwave               ❌ 0%
├─ Gemidos de Resonancia                     ❌ 0%
├─ Sistema de Ecos Narrativos                ❌ 0%
└─ Cinemática de apertura                    ❌ 0%
TOTAL FASE 2: ❌ 0% (PENDIENTE)

FASE 3: MÚLTIPLES NIVELES
├─ Generador de niveles progresivos          ❌ 0%
├─ Sala de escape                            ❌ 0%
└─ Sistema de transición                     ❌ 0%
TOTAL FASE 3: ❌ 0% (PENDIENTE)

FASE 4: MECÁNICAS AVANZADAS
├─ Sistema de Radiación Sónica               ❌ 0%
├─ Visión Sónica mejorada                    ❌ 0%
└─ Puzzles sónicos interactivos              ❌ 0%
TOTAL FASE 4: ❌ 0% (PENDIENTE)

FASE 5: CINEMÁTICAS Y FINALES
├─ Múltiples finales                         ❌ 0%
├─ Pantalla de Game Over                     ❌ 0%
├─ Menú principal                            ❌ 0%
└─ Créditos con narrativa                    ❌ 0%
TOTAL FASE 5: ❌ 0% (PENDIENTE)

=====================================

SISTEMAS CORE EXISTENTES:
├─ Colisiones (V3 - Optimizado)              ✅ 100%
├─ Movimiento del Jugador                    ✅ 100%
├─ Nivel y Geometría                         ✅ 100%
├─ Habilidades (Ping/Shockwave)              ✅ 100%
├─ HUD (Joystick + Botones + Display)        ✅ 100%
└─ Cámara con Seguimiento                    ✅ 100%

TOTAL SISTEMAS CORE: ✅ 100% (COMPLETO)
TOTAL JUEGO: 60% (NECESITA FASES 1-5)
```

---

## Flujo de Juego Esperado (Post-Desarrollo Completo)

```
START
  │
  ├─ Cinemática: Despierta en celda oscura
  │   Audio: Alarma, máquinas fallando
  │
  ├─ GAMEPLAY LOOP
  │   │
  │   ├─ Navega con Joystick
  │   │   └─ Usa Ping para "ver"
  │   │
  │   ├─ Detecta Resonancia cerca
  │   │   └─ Escucha gemido (audio)
  │   │
  │   ├─ Resonancia reacciona a Ping
  │   │   ├─ Cambia estado: ERRÁTICO → CAZANDO
  │   │   └─ Te persigue
  │   │
  │   ├─ Atacas con Shockwave
  │   │   ├─ Resonancia toma daño
  │   │   └─ Si health ≤ 0: Muere
  │   │
  │   ├─ Absorbes Núcleo Resonante
  │   │   ├─ +1 carga de Shockwave
  │   │   ├─ +5 radiación sónica
  │   │   └─ Escuchas "Echo Narrativo" (fragmento audio)
  │   │
  │   ├─ Radiación aumenta
  │   │   ├─ Si > 50: Ecos interfieren
  │   │   ├─ Si > 80: Visión distorsionada
  │   │   └─ Si > 100: GAME OVER (corrupción)
  │   │
  │   └─ REPEAT hasta escape o corrupción
  │
  ├─ FIN DEL NIVEL
  │   └─ Transición a siguiente nivel (más difícil)
  │
  └─ FINAL
      │
      ├─ SI radiación < 80 y alcanzaste salida:
      │   ├─ GOOD END: Escapa del complejo
      │   └─ Audio: Silencio finalmente
      │
      ├─ SI radiación > 100:
      │   ├─ BAD END: Te conviertes en Resonancia
      │   └─ Audio: Tu grito se distorsiona
      │
      └─ SI nunca alcanzaste salida:
          ├─ NEUTRAL END: Game Over
          └─ RETURN TO MENU
```

---

## Prioridad Recomendada

```
┌─ CRÍTICO (Sin esto, no es un juego)
│  └─ FASE 1: Enemigos + Recompensas
│     Tiempo: 8-12 horas
│     Impacto: Transforma exploración en combate
│
├─ IMPORTANTE (Cierra el loop narrativo)
│  ├─ FASE 2: Audio + Narrativa
│  │  Tiempo: 12-16 horas
│  │  Impacto: Inmersión total
│  │
│  ├─ FASE 4: Radiación Sónica
│  │  Tiempo: 6-8 horas
│  │  Impacto: Mecánica de progresión y tensión
│  │
│  └─ FASE 5: Cinemáticas + Finales
│     Tiempo: 10-14 horas
│     Impacto: Experiencia completa
│
└─ COMPLEMENTARIO (Expansión posterior)
   ├─ FASE 3: Múltiples Niveles
   │  Tiempo: 16-20 horas
   │  Impacto: Rejugabilidad
   │
   └─ Extensiones futuras: Nuevos tipos de enemigos, puzzles, etc.
```

---

## Estimado Total de Desarrollo

```
Fase 1: Enemigos                    8-12 horas
Fase 2: Audio + Narrativa          12-16 horas
Fase 3: Múltiples Niveles          16-20 horas
Fase 4: Radiación                   6-8 horas
Fase 5: Cinemáticas                10-14 horas
─────────────────────────────────
TOTAL:                           52-70 horas

Si trabajas 4 horas/día: ~2-3.5 semanas
Si trabajas 8 horas/día: ~1-2 semanas
Si trabajas en sprints: Fase 1 primer sprint, luego otros
```

---

## ¿Qué Hacer Ahora?

**Opción A: Comenzar Fase 1 Inmediatamente**
```
Pro: El juego se vuelve jugable rápidamente
Con: Toma tiempo pero marca progreso visible
Recomendado: ✅ SÍ
```

**Opción B: Implementar una versión básica de Fase 1**
```
Pro: Rápido (2-3 horas) y demuestra concepto
Con: Menos pulido
Recomendado: Si tienes poco tiempo disponible
```

**Opción C: Continuar con otro sistema (Fase 2, 4, etc.)**
```
Pro: Diversidad de trabajo
Con: El juego sigue sin ser jugable (sin enemigos)
Recomendado: ❌ NO
```

---

## 🎮 Decisión Final

**El siguiente paso debe ser FASE 1 porque:**

1. ✅ Sin enemigos, el lore no tiene sentido (eres cazador vs cazados)
2. ✅ El gameplay actual es solo exploración, necesita combate
3. ✅ Cierra el "Core Loop": Navega → Pelea → Crece → Repite
4. ✅ Prepara todas las fases futuras
5. ✅ Bajo riesgo, alto impacto

**¿Empezamos con Resonancias?** 🎮
