import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flame/game.dart' hide Route;
import 'package:flame_audio/bgm.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game_black/game/cubit/audio/audio_cubit.dart';
import 'package:game_black/game/game_black.dart';
import 'package:game_black/game/view/hud/game_hud.dart';
import 'package:game_black/gen/assets.gen.dart';
import 'package:game_black/l10n/l10n.dart';
import 'package:game_black/loading/cubit/cubit.dart';

class GamePage extends StatelessWidget {
  const GamePage({super.key});

  static Route<void> route() {
    return MaterialPageRoute<void>(builder: (_) => const GamePage());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final audioCache = context.read<PreloadCubit>().audio;
        return AudioCubit(
          audioPlayer: AudioPlayer()..audioCache = audioCache,
          backgroundMusic: Bgm(audioCache: audioCache),
        );
      },
      child: const Scaffold(body: SafeArea(child: GameView())),
    );
  }
}

class GameView extends StatefulWidget {
  const GameView({super.key, this.game});

  final FlameGame? game;

  @override
  State<GameView> createState() => _GameViewState();
}

class _GameViewState extends State<GameView> with WidgetsBindingObserver {
  late GameBlack _game;
  late final Bgm bgm;
  int _shockwaveCharges = 3;
  int _maxShockwaveCharges = 3;
  double _currentHealth = 100.0;
  double _maxHealth = 100.0;
  double _currentRadiation = 0.0;
  double _maxRadiation = 100.0;
  int _currentLevel = 1; // Nuevo: tracking de nivel actual
  bool _gameInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    // Usar post frame callback para garantizar que el contexto esté listo
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeGame();
    });
  }

  void _initializeGame() {
    if (_gameInitialized) return;
    _gameInitialized = true;

    try {
      bgm = context.read<AudioCubit>().bgm;
      unawaited(bgm.play(Assets.audio.background));
      
      // Crear el juego
      final textStyle = Theme.of(context)
          .textTheme
          .bodySmall!
          .copyWith(color: Colors.white, fontSize: 4);

      _game = GameBlack(
        l10n: context.l10n,
        effectPlayer: context.read<AudioCubit>().effectPlayer,
        textStyle: textStyle,
        images: context.read<PreloadCubit>().images,
      );

      // Configurar callback para actualizar cargas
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

      // Configurar callback para actualizar salud
      _game.onHealthUpdated = (current, max) {
        if (mounted && _currentHealth != current) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _currentHealth = current;
                _maxHealth = max;
              });
            }
          });
        }
      };

      // Configurar callback para actualizar radiación
      _game.onRadiationUpdated = (current, max) {
        if (mounted && _currentRadiation != current) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _currentRadiation = current;
                _maxRadiation = max;
              });
            }
          });
        }
      };

      // Configurar callback para game over
      _game.onGameOver = () {
        if (mounted) {
          _showGameOverDialog();
        }
      };

      // Configurar callback para cambio de nivel
      _game.onLevelChanged = (levelNumber) {
        if (mounted && _currentLevel != levelNumber) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _currentLevel = levelNumber;
              });
            }
          });
        }
      };

      // Trigger rebuild para mostrar el juego
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() {});
          }
        });
      }
    } on Exception catch (e) {
      debugPrint('Error initializing game: $e');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_gameInitialized) {
      unawaited(bgm.pause());
    }
    super.dispose();
  }

  void _onJoystickChanged(Offset direction) {
    if (_gameInitialized) {
      _game.setPlayerInput(direction);
    }
  }

  void _onJoystickReleased() {
    if (_gameInitialized) {
      _game.stopPlayer();
    }
  }

  void _onPingPressed() {
    if (_gameInitialized) {
      _game.activatePing();
    }
  }

  void _onShockwavePressed() {
    if (_gameInitialized) {
      _game.activateShockwave();
    }
  }

  void _showGameOverDialog() {
    // SOLUCIÓN: Diferir la navegación después del frame actual
    // para evitar el error "Navigator is locked"
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: const Color.fromARGB(230, 20, 0, 0),
          title: const Text(
            '☢️ CORRUPCIÓN TOTAL',
            style: TextStyle(
              color: Colors.red,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'La radiación sónica ha superado los límites seguros.\n\n'
            'Tu mente se ha fragmentado. Ya no eres el Sujeto 7.\n'
            'Ahora eres una Resonancia más.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 14,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop(); // Volver al menú
              },
              child: const Text(
                'ACEPTAR',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_gameInitialized) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(
            Color.fromARGB(200, 100, 200, 255),
          ),
        ),
      );
    }

    return Stack(
      children: [
        // Juego Flame
        Positioned.fill(
          child: GameWidget(game: _game),
        ),

        // HUD y controles
        GameHUD(
          onJoystickChanged: _onJoystickChanged,
          onJoystickReleased: _onJoystickReleased,
          onPingPressed: _onPingPressed,
          onShockwavePressed: _onShockwavePressed,
          shockwaveCharges: _shockwaveCharges,
          maxShockwaveCharges: _maxShockwaveCharges,
          currentHealth: _currentHealth,
          maxHealth: _maxHealth,
          currentRadiation: _currentRadiation,
          maxRadiation: _maxRadiation,
          currentLevel: _currentLevel,
        ),

        // Botón de volumen (esquina superior derecha)
        Positioned(
          top: 20,
          right: 150,
          child: BlocBuilder<AudioCubit, AudioState>(
            builder: (context, state) {
              return Container(
                decoration: BoxDecoration(
                  color: const Color.fromARGB(150, 20, 20, 40),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: IconButton(
                  icon: Icon(
                    state.volume == 0
                        ? Icons.volume_off
                        : Icons.volume_up,
                    color: const Color.fromARGB(200, 100, 200, 255),
                  ),
                  onPressed: () => context.read<AudioCubit>().toggleVolume(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
