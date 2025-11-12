# 🔊 Audio Files Needed for Black Echo

## Overview
Este archivo documenta todos los archivos de audio que deben ser agregados a las carpetas.
El código ya está implementado para usar estos archivos. Solo necesitas agregar los archivos .mp3/.ogg con los nombres exactos listados aquí.

---

## 📁 SFX (Efectos de Sonido)

**Carpeta:** `assets/audio/sfx/`

### Habilidades del Jugador
- `ping.mp3` - Sonido del Ping (ecolocalización)
  - **Descripción**: Chirp sónico ascendente, tipo sonar
  - **Duración**: ~0.2-0.3s
  - **Referencia**: Sonar de submarino, pero más agudo y futurista

- `shockwave.mp3` - Sonido del Shockwave (Grito de Ruptura)
  - **Descripción**: Boom grave distorsionado, tipo trueno sónico
  - **Duración**: ~0.5-0.8s
  - **Referencia**: Explosión sónica + reverberación metálica

### Resonancias (Enemigos)
- `resonance_ambient.mp3` - Gemido ambiental de Resonancia
  - **Descripción**: Gemido bajo y distorsionado, agonizante
  - **Duración**: ~2-3s (loop)
  - **Referencia**: Gemido humano procesado con reverb y pitch shift

- `resonance_alerted.mp3` - Sonido cuando Resonancia detecta al jugador
  - **Descripción**: Grito agudo y distorsionado, alerta
  - **Duración**: ~0.5-1s
  - **Referencia**: Grito humano + distorsión digital

- `resonance_death.mp3` - Grito de muerte de Resonancia
  - **Descripción**: Grito de agonía que se desvanece
  - **Duración**: ~1-2s
  - **Referencia**: Grito que se distorsiona y se apaga

### Items
- `core_spawn.mp3` - Aparición de Núcleo Resonante
  - **Descripción**: Zumbido etéreo, cristalino
  - **Duración**: ~0.3-0.5s
  - **Referencia**: Tono de cristal vibrando

- `core_absorb.mp3` - Absorción de Núcleo
  - **Descripción**: "Slurp" sónico, absorbiendo energía
  - **Duración**: ~0.5-0.8s
  - **Referencia**: Aspiradora + resonancia metálica

### UI/Feedback
- `player_hurt.mp3` - Jugador recibe daño
  - **Descripción**: Impacto + gemido breve
  - **Duración**: ~0.3s
  - **Referencia**: Golpe sordo + exhalación

- `player_death.mp3` - Muerte del jugador
  - **Descripción**: Colapso sónico, fade out
  - **Duración**: ~2s
  - **Referencia**: Heartbeat disminuyendo + estática

---

## 📁 NARRATIVE (Ecos Narrativos)

**Carpeta:** `assets/audio/narrative/`

Estos son fragmentos de audio del lore, voces distorsionadas de científicos, alarmas, memorias.

### Ecos Iniciales (Primeros 3 núcleos)
- `echo_01.mp3` - "Sujeto 7... responde... prueba cognitiva..."
- `echo_02.mp3` - "Contención en Sector B comprometida..."
- `echo_03.mp3` - "La imbuición ha comenzado... preparen sedante..."

### Ecos Medios (Núcleos 4-7)
- `echo_04.mp3` - "Resonancias erráticas en Nivel 3..."
- `echo_05.mp3` - "El Proyecto Casandra debe continuar..."
- `echo_06.mp3` - "Sujeto 12... no sobrevivió al proceso..."
- `echo_07.mp3` - "Evacuación... todos al punto de extracción..."

### Ecos Avanzados (Núcleos 8-12)
- `echo_08.mp3` - Memoria de otro sujeto: "No puedo... el ruido..."
- `echo_09.mp3` - Alarma distorsionada + gritos de fondo
- `echo_10.mp3` - "Sujeto 7 muestra potencial excepcional..."
- `echo_11.mp3` - Memoria fragmentada: "Mamá... dónde estás..."
- `echo_12.mp3` - Susurro incomprensible (máxima distorsión)

### Ecos Finales (Corrupción)
- `echo_corruption_01.mp3` - Tu propia voz: "Quién... soy yo..."
- `echo_corruption_02.mp3` - Risas distorsionadas mezcladas
- `echo_corruption_03.mp3` - Estática pura con susurros

**Características:**
- **Formato**: MP3 o OGG
- **Duración**: 1-3 segundos cada uno
- **Procesamiento**: Reverb pesado, pitch shift, distorsión
- **Volumen**: Bajo (30-50% del volumen máximo)

---

## 📁 AMBIENT (Audio Ambiental)

**Carpeta:** `assets/audio/ambient/`

### Ambientes por Nivel de Radiación
- `ambient_normal.mp3` - Radiación 0-30
  - **Descripción**: Silencio casi total con leve zumbido eléctrico
  - **Duración**: ~30s (loop)
  - **Referencia**: Habitación vacía con ventilación distante

- `ambient_light.mp3` - Radiación 30-60
  - **Descripción**: Zumbido más presente, leves interferencias
  - **Duración**: ~30s (loop)
  - **Referencia**: Estática de radio + tono bajo

- `ambient_moderate.mp3` - Radiación 60-80
  - **Descripción**: Distorsión audible, pulsos irregulares
  - **Duración**: ~30s (loop)
  - **Referencia**: Interferencia electrónica + heartbeat distorsionado

- `ambient_severe.mp3` - Radiación 80-100
  - **Descripción**: Caos sónico, múltiples frecuencias chocando
  - **Duración**: ~30s (loop)
  - **Referencia**: Múltiples alarmas + feedback de audio

- `ambient_corruption.mp3` - Radiación > 100
  - **Descripción**: Colapso auditivo total, estática caótica
  - **Duración**: ~20s (loop)
  - **Referencia**: Estática de TV + voces incomprensibles

---

## 🎵 Recomendaciones Técnicas

### Formato de Archivos
- **Preferido**: OGG (mejor compresión para móvil)
- **Alternativo**: MP3 (mayor compatibilidad)
- **Bitrate**: 128kbps (balance calidad/tamaño)
- **Sample Rate**: 44.1kHz

### Volumen Normalizado
- SFX: -6dB a -3dB (loud and clear)
- Narrativa: -12dB a -9dB (susurros)
- Ambient: -18dB a -12dB (background)

### Consideraciones para Móvil
- Archivos individuales < 500KB
- Total de audio < 20MB
- Usar loops cortos para ambient
- Priorizar compresión sin perder claridad

---

## 🔧 Herramientas Sugeridas

### Generación/Edición
- **Audacity**: Editor gratuito (efectos de distorsión, reverb)
- **LMMS**: Generación de sonidos procedurales
- **Freesound.org**: Biblioteca de sonidos CC0

### Procesamiento
- **Reverb**: Para ambiente de complejo cerrado
- **Pitch Shift**: -5 a -12 semitonos para voces (sonar más inquietante)
- **Distortion**: Para ruido sónico/corrupción
- **EQ**: Cortar frecuencias altas (> 10kHz) para sonido "sucio"

---

## ✅ Checklist

Cuando agregues los archivos, verifica:
- [ ] Todos los nombres coinciden EXACTAMENTE (case-sensitive en algunos OS)
- [ ] Formato es MP3 u OGG
- [ ] Archivos están en las carpetas correctas
- [ ] Ningún archivo supera 500KB
- [ ] Total de audio < 20MB

Una vez agregados, el juego los cargará automáticamente sin cambios de código.
