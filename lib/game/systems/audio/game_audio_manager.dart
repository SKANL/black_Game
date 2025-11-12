import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';

/// Sistema de gestión de audio del juego Black Echo
/// Maneja SFX, narrativa y audio ambiental con optimizaciones para móvil
class GameAudioManager {
  GameAudioManager() {
    _initialize();
  }

  // Control de inicialización
  bool _initialized = false;
  bool get isInitialized => _initialized;

  // Players de audio activos (para control de loops)
  final Map<String, AudioPlayer> _activeLoops = {};

  // Tracking de ecos narrativos ya reproducidos
  final Set<int> _playedEchos = {};
  int _echoCounter = 0;

  // Estado de audio ambiental actual
  String? _currentAmbient;
  double _ambientVolume = 0.3;

  // Volúmenes por categoría
  double _sfxVolume = 0.7;
  double _narrativeVolume = 0.4;

  /// Inicializa el sistema de audio
  Future<void> _initialize() async {
    if (_initialized) return;

    try {
      // Pre-cargar audios críticos (SFX de habilidades)
      await _preloadCriticalAudio();
      _initialized = true;
      debugPrint('✅ GameAudioManager initialized');
    } catch (e) {
      debugPrint('⚠️ GameAudioManager init warning: $e');
      // Continuar sin audio si falla
      _initialized = true;
    }
  }

  /// Pre-carga audios críticos para reducir latencia
  Future<void> _preloadCriticalAudio() async {
    final criticalFiles = [
      'sfx/ping.mp3',
      'sfx/shockwave.mp3',
      'sfx/player_hurt.mp3',
    ];

    await Future.wait(
      criticalFiles.map((file) => FlameAudio.audioCache.load(file)),
      eagerError: false, // Continuar aunque algunos fallen
    );
  }

  // ═══════════════════════════════════════════════════════════════════════
  // SFX - Efectos de Sonido
  // ═══════════════════════════════════════════════════════════════════════

  /// Reproduce sonido de Ping (ecolocalización)
  Future<void> playPing() async {
    await _playSfx('sfx/ping.mp3', volume: _sfxVolume);
  }

  /// Reproduce sonido de Shockwave (Grito de Ruptura)
  Future<void> playShockwave() async {
    await _playSfx('sfx/shockwave.mp3', volume: _sfxVolume * 1.2);
  }

  /// Reproduce gemido ambiental de Resonancia (loop)
  Future<void> playResonanceAmbient({required String resonanceId}) async {
    // Solo un loop por Resonancia
    if (_activeLoops.containsKey('resonance_$resonanceId')) return;

    final player = await FlameAudio.loopLongAudio(
      'sfx/resonance_ambient.mp3',
      volume: _sfxVolume * 0.5,
    );

    _activeLoops['resonance_$resonanceId'] = player;
  }

  /// Detiene gemido ambiental de una Resonancia
  Future<void> stopResonanceAmbient({required String resonanceId}) async {
    final player = _activeLoops.remove('resonance_$resonanceId');
    await player?.stop();
    await player?.dispose();
  }

  /// Resonancia alerted (detecta jugador)
  Future<void> playResonanceAlerted() async {
    await _playSfx('sfx/resonance_alerted.mp3', volume: _sfxVolume * 0.8);
  }

  /// Resonancia muerte
  Future<void> playResonanceDeath() async {
    await _playSfx('sfx/resonance_death.mp3', volume: _sfxVolume);
  }

  /// Aparición de Núcleo Resonante
  Future<void> playCoreSpawn() async {
    await _playSfx('sfx/core_spawn.mp3', volume: _sfxVolume * 0.6);
  }

  /// Absorción de Núcleo
  Future<void> playCoreAbsorb() async {
    await _playSfx('sfx/core_absorb.mp3', volume: _sfxVolume * 0.9);
  }

  /// Jugador recibe daño
  Future<void> playPlayerHurt() async {
    await _playSfx('sfx/player_hurt.mp3', volume: _sfxVolume);
  }

  /// Jugador muere
  Future<void> playPlayerDeath() async {
    await _playSfx('sfx/player_death.mp3', volume: _sfxVolume * 1.1);
  }

  // ═══════════════════════════════════════════════════════════════════════
  // NARRATIVA - Ecos del Pasado
  // ═══════════════════════════════════════════════════════════════════════

  /// Reproduce el siguiente eco narrativo en secuencia
  Future<void> playNextNarrativeEcho() async {
    _echoCounter++;

    // Seleccionar eco basado en contador
    String echoFile;
    if (_echoCounter <= 3) {
      echoFile = 'narrative/echo_0$_echoCounter.mp3';
    } else if (_echoCounter <= 7) {
      echoFile = 'narrative/echo_0${_echoCounter}.mp3';
    } else if (_echoCounter <= 12) {
      echoFile = 'narrative/echo_${_echoCounter}.mp3';
    } else {
      // Ecos de corrupción (rotan entre 3)
      final corruptionIndex = ((_echoCounter - 13) % 3) + 1;
      echoFile = 'narrative/echo_corruption_0$corruptionIndex.mp3';
    }

    // No repetir el mismo eco
    if (_playedEchos.contains(_echoCounter)) return;
    _playedEchos.add(_echoCounter);

    await _playSfx(echoFile, volume: _narrativeVolume);
    debugPrint('🔊 Narrative Echo #$_echoCounter played');
  }

  /// Reproduce eco de corrupción (usado en radiación crítica)
  Future<void> playCorruptionEcho() async {
    final index = (DateTime.now().millisecondsSinceEpoch % 3) + 1;
    await _playSfx(
      'narrative/echo_corruption_0$index.mp3',
      volume: _narrativeVolume * 1.2,
    );
  }

  /// Resetea el contador de ecos (para nuevo juego)
  void resetNarrativeProgress() {
    _echoCounter = 0;
    _playedEchos.clear();
  }

  // ═══════════════════════════════════════════════════════════════════════
  // AMBIENT - Audio de Fondo
  // ═══════════════════════════════════════════════════════════════════════

  /// Actualiza audio ambiental basado en nivel de radiación
  Future<void> updateAmbientForRadiation(int radiationLevel) async {
    String ambientFile;

    if (radiationLevel >= 100) {
      ambientFile = 'ambient/ambient_corruption.mp3';
    } else if (radiationLevel >= 80) {
      ambientFile = 'ambient/ambient_severe.mp3';
    } else if (radiationLevel >= 60) {
      ambientFile = 'ambient/ambient_moderate.mp3';
    } else if (radiationLevel >= 30) {
      ambientFile = 'ambient/ambient_light.mp3';
    } else {
      ambientFile = 'ambient/ambient_normal.mp3';
    }

    // Solo cambiar si es diferente
    if (_currentAmbient == ambientFile) return;

    // Detener ambient actual
    await _stopAmbient();

    // Iniciar nuevo ambient
    try {
      final player = await FlameAudio.loopLongAudio(
        ambientFile,
        volume: _ambientVolume,
      );
      _activeLoops['ambient'] = player;
      _currentAmbient = ambientFile;
      debugPrint('🔊 Ambient changed: $ambientFile');
    } catch (e) {
      debugPrint('⚠️ Could not play ambient: $e');
    }
  }

  /// Detiene audio ambiental actual
  Future<void> _stopAmbient() async {
    final player = _activeLoops.remove('ambient');
    if (player != null) {
      await player.stop();
      await player.dispose();
    }
    _currentAmbient = null;
  }

  // ═══════════════════════════════════════════════════════════════════════
  // CONTROL DE VOLUMEN
  // ═══════════════════════════════════════════════════════════════════════

  /// Ajusta volumen de SFX (0.0 - 1.0)
  void setSfxVolume(double volume) {
    _sfxVolume = volume.clamp(0.0, 1.0);
  }

  /// Ajusta volumen de narrativa (0.0 - 1.0)
  void setNarrativeVolume(double volume) {
    _narrativeVolume = volume.clamp(0.0, 1.0);
  }

  /// Ajusta volumen de ambient (0.0 - 1.0)
  Future<void> setAmbientVolume(double volume) async {
    _ambientVolume = volume.clamp(0.0, 1.0);
    final player = _activeLoops['ambient'];
    await player?.setVolume(_ambientVolume);
  }

  /// Silencia todo el audio (pánico/pausa)
  Future<void> muteAll() async {
    await Future.wait([
      setAmbientVolume(0),
      ..._activeLoops.values.map((p) => p.setVolume(0)),
    ]);
  }

  /// Restaura volúmenes
  Future<void> unmuteAll() async {
    await setAmbientVolume(_ambientVolume);
    // Los SFX se ajustarán en la siguiente reproducción
  }

  // ═══════════════════════════════════════════════════════════════════════
  // UTILIDADES INTERNAS
  // ═══════════════════════════════════════════════════════════════════════

  /// Reproduce un SFX simple (fire-and-forget)
  Future<void> _playSfx(String path, {double volume = 1.0}) async {
    if (!_initialized) return;

    try {
      await FlameAudio.play(path, volume: volume);
    } catch (e) {
      debugPrint('⚠️ Could not play SFX "$path": $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════════════
  // CLEANUP
  // ═══════════════════════════════════════════════════════════════════════

  /// Detiene todos los loops y limpia recursos
  Future<void> dispose() async {
    // Detener todos los loops activos
    await Future.wait([
      ..._activeLoops.values.map((player) async {
        await player.stop();
        await player.dispose();
      }),
    ]);

    _activeLoops.clear();
    _playedEchos.clear();
    _currentAmbient = null;
    _initialized = false;

    debugPrint('🔇 GameAudioManager disposed');
  }

  /// Pausa todos los loops (para pausar juego)
  Future<void> pauseAll() async {
    await Future.wait(
      _activeLoops.values.map((player) => player.pause()),
    );
  }

  /// Reanuda todos los loops
  Future<void> resumeAll() async {
    await Future.wait(
      _activeLoops.values.map((player) => player.resume()),
    );
  }
}
