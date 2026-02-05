import 'package:flutter/material.dart';
import 'dart:async';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';

// 1. IMPORTAR EL SERVICIO
import 'progress_service.dart';

/// Widget visual que renderiza un fondo marino animado.
///
/// Diseñado para ser estéticamente agradable pero eficiente en recursos.
/// Utiliza un [AnimationController] cíclico para dar vida a las burbujas.
class UnderwaterBackground extends StatefulWidget {
  const UnderwaterBackground({super.key});

  @override
  State<UnderwaterBackground> createState() => _UnderwaterBackgroundState();
}

class _UnderwaterBackgroundState extends State<UnderwaterBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_Bubble> _bubbles;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _bubbles = List.generate(30, (index) => _Bubble(_random));
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF80DEEA), Color(0xFF00ACC1), Color(0xFF006064)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          for (var bubble in _bubbles) {
            bubble.update();
          }
          return CustomPaint(
            painter: _BubblePainter(_bubbles),
            child: Container(),
          );
        },
      ),
    );
  }
}

/// Renderizador eficiente de partículas (burbujas).
///
/// **Optimización:** Reutiliza una única instancia de [Paint] (`_sharedPaint`)
/// para dibujar todas las burbujas, evitando la creación de objetos innecesarios
/// en cada frame de renderizado (60 veces por segundo).
class _BubblePainter extends CustomPainter {
  final List<_Bubble> bubbles;

  // Objeto Paint reutilizable para reducir el trabajo del Garbage Collector (GC).
  final Paint _sharedPaint = Paint()..style = PaintingStyle.fill;

  _BubblePainter(this.bubbles);

  @override
  void paint(Canvas canvas, Size size) {
    for (var bubble in bubbles) {
      _sharedPaint.color = Colors.white.withOpacity(bubble.opacity);
      canvas.drawCircle(Offset(bubble.x * size.width, bubble.y * size.height),
          bubble.radius, _sharedPaint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}

/// Modelo de datos para una partícula individual de burbuja.
class _Bubble {
  double x, y, radius, speed, opacity;
  final Random _random;

  _Bubble(this._random)
      : x = _random.nextDouble(),
        y = _random.nextDouble() + 1.0,
        radius = _random.nextDouble() * 10 + 5,
        speed = _random.nextDouble() * 0.002 + 0.001,
        opacity = _random.nextDouble() * 0.3 + 0.1;

  void update() {
    y -= speed;
    if (y < -0.1) {
      y = 1.1;
      x = _random.nextDouble();
    }
  }
}

// --- MODELO DE DATOS ---

/// Representa un paso individual dentro de una secuencia lógica.
class SequenceStep {
  final String id;
  final String imageAsset;
  const SequenceStep({required this.id, required this.imageAsset});
}

/// Define una historia completa compuesta por pasos ordenados.
class Sequence {
  final String title;
  final List<SequenceStep> steps;
  const Sequence({required this.title, required this.steps});
}

// --- DATOS DEL JUEGO ---

/// Repositorio estático de las secuencias lógicas disponibles en el juego.
final List<Sequence> gameSequences = [
  Sequence(
    title: "El ciclo de la gallina",
    steps: const [
      SequenceStep(id: '1a', imageAsset: 'assets/icons/secuencia/huevos.png'),
      SequenceStep(id: '1b', imageAsset: 'assets/icons/secuencia/pollito.png'),
      SequenceStep(id: '1c', imageAsset: 'assets/icons/secuencia/pollo.png'),
    ],
  ),
  Sequence(
    title: "Crece una planta",
    steps: const [
      SequenceStep(id: '2a', imageAsset: 'assets/icons/secuencia/semilla.png'),
      SequenceStep(id: '2b', imageAsset: 'assets/icons/secuencia/brote.png'),
      SequenceStep(id: '2c', imageAsset: 'assets/icons/secuencia/arbol.png'),
    ],
  ),
  Sequence(
    title: "Arcoíris",
    steps: const [
      SequenceStep(id: '3a', imageAsset: 'assets/icons/secuencia/nubes.png'),
      SequenceStep(id: '3b', imageAsset: 'assets/icons/secuencia/lluvia.png'),
      SequenceStep(id: '3c', imageAsset: 'assets/icons/secuencia/arcoiris.png'),
    ],
  ),
  Sequence(
    title: "Vamos a escribir",
    steps: const [
      SequenceStep(id: '4a', imageAsset: 'assets/icons/secuencia/lapiz.png'),
      SequenceStep(id: '4b', imageAsset: 'assets/icons/secuencia/papel.png'),
      SequenceStep(id: '4c', imageAsset: 'assets/icons/secuencia/libro.png'),
    ],
  ),
  Sequence(
    title: "El día y la noche",
    steps: const [
      SequenceStep(id: '5a', imageAsset: 'assets/icons/secuencia/dia.png'),
      SequenceStep(id: '5b', imageAsset: 'assets/icons/secuencia/tarde.png'),
      SequenceStep(id: '5c', imageAsset: 'assets/icons/secuencia/noche.png'),
    ],
  ),
];

// --- PÁGINA DEL JUEGO ---

/// Controlador principal del minijuego de Secuencias Lógicas (Historias).
///
/// Este juego implementa la mecánica de **Drag & Drop** (Arrastrar y Soltar)
/// para que el niño ordene eventos cronológicamente.
///
/// ## Características Técnicas:
/// * **Gestión de Estado:** Maneja la rotación aleatoria de niveles.
/// * **Accesibilidad Auditiva:** Control de volumen de precisión para TEA.
/// * **Optimización Gráfica:** Uso intensivo de `RepaintBoundary` y `cacheWidth`.
class SecuenciasPuzzlePagina extends StatefulWidget {
  const SecuenciasPuzzlePagina({super.key});
  @override
  State<SecuenciasPuzzlePagina> createState() => _SecuenciasPuzzlePaginaState();
}

class _SecuenciasPuzzlePaginaState extends State<SecuenciasPuzzlePagina> {
  late ConfettiController _confettiController;
  late Sequence _currentSequence;
  late List<SequenceStep> _options;
  final List<SequenceStep?> _targetSlots = [null, null, null];
  int _preguntasContestadas = 0;
  final int _totalPreguntas = 5;
  late List<Sequence> _playthroughSequences;
  int _currentPlaythroughIndex = 0;

  late AudioPlayer _audioPlayer;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 1));
    _audioPlayer = AudioPlayer();
    _audioPlayer.setVolume(0.1);
    _playthroughSequences = List.from(gameSequences)..shuffle();
    _loadNextSequence();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  /// Sistema de audio con **Regulación Sensorial**.
  ///
  /// Ajusta el volumen a niveles de "susurro" (2% - 10%) dependiendo de la acción.
  /// Esto es crítico para usuarios con hipersensibilidad auditiva (TEA).
  ///
  /// * `place_item`: 2% (Feedback casi imperceptible).
  /// * `wrong`: 5% (Feedback negativo suave).
  /// * `sequence_complete`: 10% (Recompensa controlada).
  Future<void> _playSound(String soundFile) async {
    await _audioPlayer.stop();

    double volumen = 0.1;

    if (soundFile == 'place_item.mp3') {
      volumen = 0.02;
    } else if (soundFile == 'wrong.mp3') {
      volumen = 0.05;
    } else if (soundFile == 'sequence_complete.mp3') {
      volumen = 0.1;
    }

    await _audioPlayer.setVolume(volumen);

    final pathToSound = 'audios/historia/$soundFile';
    await _audioPlayer.play(AssetSource(pathToSound),
        mode: PlayerMode.lowLatency);
  }

  void _loadNextSequence() {
    if (_currentPlaythroughIndex >= _playthroughSequences.length) {
      _currentPlaythroughIndex = 0;
      _playthroughSequences.shuffle();
    }
    setState(() {
      _targetSlots.fillRange(0, _targetSlots.length, null);
      _currentSequence = _playthroughSequences[_currentPlaythroughIndex];
      _currentPlaythroughIndex++;
      _options = List.from(_currentSequence.steps)..shuffle();
    });
  }

  void _onAccept(int slotIndex, SequenceStep droppedItem) {
    _playSound('place_item.mp3');
    setState(() {
      _targetSlots[slotIndex] = droppedItem;
      _options.remove(droppedItem);
    });
    if (_options.isEmpty) _onSequenceComplete();
  }

  void _onSequenceComplete() async {
    _playSound('sequence_complete.mp3');
    _confettiController.play();

    setState(() => _preguntasContestadas++);

    if (_preguntasContestadas >= _totalPreguntas) {
      await ProgressService.addVictory('historias_count');
    } else {
      Future.delayed(const Duration(seconds: 2), _loadNextSequence);
    }
  }

  void _reiniciarJuego() {
    setState(() {
      _preguntasContestadas = 0;
      _currentPlaythroughIndex = 0;
      _playthroughSequences.shuffle();
    });
    _loadNextSequence();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // OPTIMIZACIÓN DE RENDIMIENTO:
          // RepaintBoundary aísla la animación de fondo del resto de la interfaz.
          // Cuando el usuario arrastra una tarjeta (Drag & Drop), solo se redibuja la capa superior,
          // evitando recalcular los píxeles del fondo marino.
          const RepaintBoundary(
            child: UnderwaterBackground(),
          ),

          SafeArea(
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Positioned(
                  top: 15,
                  left: 15,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back,
                        color: Colors.white, size: 35),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  transitionBuilder: (child, animation) =>
                      FadeTransition(opacity: animation, child: child),
                  child: _preguntasContestadas >= _totalPreguntas
                      ? _buildCompletionView()
                      : _buildGameView(),
                ),
                ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  numberOfParticles: 30,
                  gravity: 0.1,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameView() {
    return Column(
      key: const ValueKey('gameView'),
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildProgressBar(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            _currentSequence.title,
            textAlign: TextAlign.center,
            style: GoogleFonts.bubblegumSans(
              fontSize: 48,
              color: Colors.white,
              shadows: [
                const Shadow(
                    blurRadius: 5.0,
                    color: Colors.black38,
                    offset: Offset(2, 2))
              ],
            ),
          ),
        ),
        _buildTargetSlots(),
        _buildDraggableOptions(),
      ],
    );
  }

  // ... (El resto de los métodos _build se mantienen igual, la documentación clave está arriba)

  Widget _buildCompletionView() {
    return SizedBox(
      width: double.infinity,
      child: Column(
        key: const ValueKey('completionView'),
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ZoomIn(
            duration: const Duration(milliseconds: 500),
            child: Icon(Icons.card_giftcard_rounded,
                color: Colors.yellow.shade600, size: 150),
          ),
          const SizedBox(height: 20),
          FadeInUp(
            child: Text(
              "¡Tesoro Encontrado!",
              style:
                  GoogleFonts.bubblegumSans(fontSize: 52, color: Colors.white),
            ),
          ),
          const SizedBox(height: 30),
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.refresh_rounded, size: 28),
              label: Text("Otra Aventura",
                  style: GoogleFonts.bubblegumSans(fontSize: 24)),
              onPressed: _reiniciarJuego,
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                backgroundColor: const Color(0xFF80CBC4),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          _totalPreguntas,
          (index) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Icon(
              Icons.filter_vintage,
              color: index < _preguntasContestadas
                  ? const Color(0xFFF5DD90)
                  : Colors.white.withOpacity(0.3),
              size: 40,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTargetSlots() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(3, (index) {
          return DragTarget<SequenceStep>(
            builder: (context, candidateData, rejectedData) {
              return Container(
                width: 100,
                height: 100,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: _targetSlots[index] == null
                      ? Colors.white.withOpacity(0.1)
                      : Colors.white.withOpacity(0.3),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: Colors.white.withOpacity(0.5), width: 3),
                ),
                child: _targetSlots[index] != null
                    ? _buildImage(_targetSlots[index]!.imageAsset)
                    : Center(
                        child: Text(
                          '${index + 1}',
                          style: GoogleFonts.bubblegumSans(
                            fontSize: 50,
                            color: Colors.white.withOpacity(0.4),
                          ),
                        ),
                      ),
              );
            },
            onWillAccept: (data) =>
                data?.id == _currentSequence.steps[index].id,
            onAccept: (data) => _onAccept(index, data),
          );
        }),
      ),
    );
  }

  Widget _buildDraggableOptions() {
    if (_options.isEmpty) {
      return FadeInUp(
        child: Text("¡Genial!",
            style:
                GoogleFonts.bubblegumSans(fontSize: 50, color: Colors.white)),
      );
    }
    return SizedBox(
      height: 120,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: _options.map((item) {
          final int correctIndex = _currentSequence.steps.indexOf(item);
          final String displayNumber = '${correctIndex + 1}';

          return Draggable<SequenceStep>(
            data: item,
            onDragEnd: (details) {
              if (!details.wasAccepted) {
                _playSound('wrong.mp3');
              }
            },
            feedback:
                _buildNumberedImage(item.imageAsset, displayNumber, size: 110),
            childWhenDragging: Opacity(
                opacity: 0.4,
                child: _buildNumberedImage(item.imageAsset, displayNumber)),
            child: _buildNumberedImage(item.imageAsset, displayNumber),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildNumberedImage(String assetPath, String number,
      {double size = 100}) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFB2EBF2),
              boxShadow: [
                BoxShadow(
                    color: Colors.black26, blurRadius: 5, offset: Offset(0, 3))
              ],
            ),
          ),
          _buildImage(assetPath, size: size * 0.85),
          Positioned(
            top: 0,
            left: 0,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFFF48FB1),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Center(
                child: Text(
                  number,
                  style: GoogleFonts.bubblegumSans(
                      color: Colors.white, fontSize: 18),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Renderiza la imagen de la secuencia con optimización de memoria.
  ///
  /// Utiliza [cacheWidth] para asegurar que la imagen decodificada no ocupe
  /// más RAM de la necesaria (útil si los assets originales son de alta resolución).
  Widget _buildImage(String assetPath, {double size = 100}) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(12),
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,
        // Decodificación a tamaño reducido para prevenir picos de memoria.
        cacheWidth: 150,
      ),
    );
  }
}
