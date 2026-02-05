// lib/pages/division_page.dart
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';

// 1. IMPORTAR EL SERVICIO Y EL ENUM
import '../screens/progress_service.dart';
import 'operaciones_pagina.dart';

// --- MODELO PARA LOS OBJETOS VISUALES ---

/// Representa un objeto "repartible" (ej. una fruta).
class GameObject {
  final int id;
  final String imageAsset;

  GameObject({required this.id, required this.imageAsset});
}

/// DTO para el sistema de arrastre.
///
/// Permite saber si el objeto viene del panel principal (`sourceContainerIndex: null`)
/// o si se está moviendo de un plato a otro.
class DragData {
  final GameObject gameObject;
  final int? sourceContainerIndex;

  DragData({required this.gameObject, this.sourceContainerIndex});
}

/// Pantalla principal del módulo de División.
///
/// Enseña el concepto de división como **"Reparto Equitativo"**.
/// El usuario debe distribuir una cantidad total de objetos (`dividendo`)
/// en varios contenedores (`divisor`) de manera igualitaria.
///
/// ## Características Técnicas:
/// * **Validación de Conjuntos:** Verifica que `n` listas tengan `x` elementos cada una.
/// * **Drag & Drop Complejo:** Permite mover objetos entre el origen y múltiples destinos dinámicos.
/// * **Layout Flexible:** Scroll horizontal para los platos si el divisor es alto.
class DivisionPage extends StatefulWidget {
  final Difficulty difficulty;

  const DivisionPage({super.key, required this.difficulty});

  @override
  State<DivisionPage> createState() => _DivisionPageState();
}

class _DivisionPageState extends State<DivisionPage> {
  late ConfettiController _confettiController;
  final Random _random = Random();
  int preguntasContestadas = 0;
  final int totalPreguntas = 5;

  final List<String> imagenesPng = [
    'assets/icons/division/manzana.png',
    'assets/icons/division/pera.png',
    'assets/icons/division/pina.png',
    'assets/icons/division/platanos.png',
    'assets/icons/division/uvas.png',
  ];

  late String _currentImageAsset;

  // Variables matemáticas del problema
  late int dividendo; // Total de frutas
  late int divisor; // Total de platos

  // Estado Visual:
  // Objetos pendientes de repartir
  List<GameObject> draggableObjects = [];
  // Objetos ya colocados en cada plato (Lista de Listas)
  List<List<GameObject>> containers = [];

  bool _showCorrectoOverlay = false;

  late AudioPlayer _audioPlayer;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 1));
    _audioPlayer = AudioPlayer();
    _audioPlayer.setVolume(0.1);
    _generarPreguntaNueva();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  /// Sistema de audio con **Regulación Sensorial**.
  ///
  /// * `drop`: 2% (Feedback táctil).
  /// * `wrong`: 5% (Feedback suave).
  /// * `correct`: 10% (Celebración).
  Future<void> _playSound(String soundFile) async {
    if (soundFile == 'drop.mp3') await _audioPlayer.stop();

    double volumen = 0.1;

    if (soundFile == 'drop.mp3') {
      volumen = 0.02;
    } else if (soundFile == 'wrong.mp3') {
      volumen = 0.05;
    } else if (soundFile == 'correct.mp3') {
      volumen = 0.1;
    }

    await _audioPlayer.setVolume(volumen);

    final pathToSound = 'audios/divi/$soundFile';
    await _audioPlayer.play(AssetSource(pathToSound),
        mode: PlayerMode.lowLatency);
  }

  /// Genera un problema de división garantizando que sea exacto (sin resto).
  ///
  /// Utiliza la multiplicación inversa ($Divisor \times Cociente = Dividendo$)
  /// para asegurar números enteros.
  void _generarPreguntaNueva() {
    setState(() {
      _showCorrectoOverlay = false;

      _currentImageAsset = imagenesPng[_random.nextInt(imagenesPng.length)];

      int cociente = 1;

      switch (widget.difficulty) {
        case Difficulty.facil:
          // Concepto Básico: Mitades (Divisor 2)
          divisor = 2;
          cociente = _random.nextInt(3) + 2; // 2 a 4 por plato
          break;
        case Difficulty.normal:
          // Concepto Medio: Tercios (Divisor 3)
          divisor = 3;
          cociente = _random.nextInt(3) + 2;
          break;
        case Difficulty.dificil:
          // Concepto Avanzado: Cuartos o Quintos
          divisor = _random.nextBool() ? 4 : 5;
          cociente = _random.nextInt(2) + 2;
          break;
      }

      dividendo = divisor * cociente;

      // Generación de objetos visuales únicos
      draggableObjects = List.generate(
        dividendo,
        (index) => GameObject(id: index, imageAsset: _currentImageAsset),
      );

      // Inicialización de contenedores vacíos
      containers = List.generate(divisor, (_) => []);
    });
  }

  /// Gestiona el movimiento de objetos entre contenedores.
  ///
  /// Soporta tres tipos de movimiento:
  /// 1. Panel -> Plato
  /// 2. Plato -> Panel (Devolver)
  /// 3. Plato A -> Plato B (Reasignar - aunque la UI actual prioriza devolver al panel)
  void _handleObjectDrop({
    required DragData data,
    int? targetContainerIndex,
  }) {
    _playSound('drop.mp3');
    setState(() {
      // 1. Quitar el objeto de su origen
      if (data.sourceContainerIndex == null) {
        draggableObjects.removeWhere((obj) => obj.id == data.gameObject.id);
      } else {
        containers[data.sourceContainerIndex!]
            .removeWhere((obj) => obj.id == data.gameObject.id);
      }

      // 2. Añadir el objeto a su nuevo destino
      if (targetContainerIndex == null) {
        draggableObjects.add(data.gameObject);
      } else {
        containers[targetContainerIndex].add(data.gameObject);
      }
    });
  }

  /// Valida la condición de victoria: Reparto Equitativo.
  ///
  /// Verifica que cada uno de los contenedores tenga exactamente
  /// la cantidad calculada como cociente ($Dividendo / Divisor$).
  void _verificarRespuesta() {
    final int cociente = dividendo ~/ divisor;

    // Validación lógica: ¿Todos los platos tienen 'cociente' frutas?
    final bool esCorrecto = containers.every((c) => c.length == cociente);

    if (esCorrecto) {
      _playSound('correct.mp3');
      _confettiController.play();
      preguntasContestadas++;
      setState(() {
        _showCorrectoOverlay = true;
      });
    } else {
      _playSound('wrong.mp3');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '¡Casi! Revisa que todos los platos tengan la misma cantidad.',
            textAlign: TextAlign.center,
            style: GoogleFonts.bubblegumSans(fontSize: 22, color: Colors.white),
          ),
          backgroundColor: Colors.redAccent.withOpacity(0.8),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
          margin: const EdgeInsets.symmetric(horizontal: 50, vertical: 30),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _reiniciarJuego() {
    setState(() {
      preguntasContestadas = 0;
      _generarPreguntaNueva();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const RepaintBoundary(
            child: UnderwaterBackground(),
          ),
          SafeArea(
            child: Column(
              children: [
                AppBar(
                  title: Text('División',
                      style: GoogleFonts.bubblegumSans(
                          fontSize: 32, color: Colors.white)),
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  iconTheme: const IconThemeData(color: Colors.white, size: 30),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      child: preguntasContestadas < totalPreguntas
                          ? _buildQuizView()
                          : _buildCompletionView(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              numberOfParticles: 20,
              gravity: 0.1,
              colors: const [
                Colors.yellowAccent,
                Colors.lightBlueAccent,
                Colors.pinkAccent
              ],
            ),
          ),
          if (_showCorrectoOverlay) _buildCorrectoOverlay(),
        ],
      ),
    );
  }

  Widget _buildQuizView() {
    double containerSize = divisor > 3 ? 110.0 : 160.0;
    double iconSizeInContainer = divisor > 3 ? 30.0 : 50.0;

    return Column(
      key: ValueKey<int>(preguntasContestadas),
      children: [
        _buildProgressBar(),

        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                const SizedBox(height: 10),
                FadeIn(
                  child: Text('Reparte $dividendo frutas en $divisor platos',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.bubblegumSans(
                          fontSize: 32, color: Colors.white)),
                ),
                const SizedBox(height: 20),

                // Área de origen (Objetos para arrastrar)
                DragTarget<DragData>(
                  onWillAccept: (data) => true,
                  onAccept: (data) {
                    _handleObjectDrop(data: data, targetContainerIndex: null);
                  },
                  builder: (context, candidateData, rejectedData) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      constraints: const BoxConstraints(minHeight: 130.0),
                      width: double.infinity,
                      padding: const EdgeInsets.all(15.0),
                      decoration: BoxDecoration(
                        color: candidateData.isNotEmpty
                            ? Colors.white.withOpacity(0.25)
                            : Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: candidateData.isNotEmpty
                              ? Colors.yellowAccent
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: Wrap(
                        spacing: 15,
                        runSpacing: 15,
                        alignment: WrapAlignment.center,
                        children: draggableObjects.map((obj) {
                          return Draggable<DragData>(
                            data: DragData(
                                gameObject: obj, sourceContainerIndex: null),
                            feedback: Image.asset(obj.imageAsset, width: 80),
                            childWhenDragging: Opacity(
                                opacity: 0.3,
                                child: Image.asset(obj.imageAsset, width: 65)),
                            // CacheWidth para optimización de memoria
                            child: Image.asset(obj.imageAsset,
                                width: 65, cacheWidth: 150),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20.0),
                  child: Icon(Icons.arrow_downward_rounded,
                      size: 50, color: Colors.white.withOpacity(0.8)),
                ),

                // Platos de destino (Con Scroll Horizontal)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(divisor, (index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0),
                        child: DragTarget<DragData>(
                          onWillAccept: (data) => true,
                          onAccept: (data) {
                            _handleObjectDrop(
                                data: data, targetContainerIndex: index);
                          },
                          builder: (context, candidateData, rejectedData) {
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: containerSize,
                              height: containerSize,
                              decoration: BoxDecoration(
                                  color: candidateData.isNotEmpty
                                      ? Colors.white.withOpacity(0.3)
                                      : Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(100),
                                  border: Border.all(
                                    color: candidateData.isNotEmpty
                                        ? Colors.yellowAccent
                                        : Colors.white.withOpacity(0.5),
                                    width: 3.0,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 10,
                                      offset: const Offset(0, 5),
                                    )
                                  ]),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Fondo visual del plato
                                  Icon(Icons.circle,
                                      color: Colors.white.withOpacity(0.1),
                                      size: containerSize - 10),
                                  Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Wrap(
                                      alignment: WrapAlignment.center,
                                      children: containers[index].map((obj) {
                                        return Draggable<DragData>(
                                          data: DragData(
                                              gameObject: obj,
                                              sourceContainerIndex: index),
                                          feedback: Image.asset(obj.imageAsset,
                                              width: 60),
                                          childWhenDragging: Opacity(
                                              opacity: 0.3,
                                              child: Image.asset(obj.imageAsset,
                                                  width: 40)),
                                          child: Padding(
                                            padding: const EdgeInsets.all(2.0),
                                            child: Image.asset(obj.imageAsset,
                                                width: iconSizeInContainer,
                                                cacheWidth: 100),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),

        // Botón Fijo Abajo
        Container(
          height: 90,
          alignment: Alignment.topCenter,
          child: draggableObjects.isEmpty
              ? FadeInUp(
                  child: SeaStoneButton(
                    text: '¡Listo!',
                    onPressed: _verificarRespuesta,
                    isPrimary: true,
                  ),
                )
              : const SizedBox(),
        ),
      ],
    );
  }

  Widget _buildCorrectoOverlay() {
    final int cociente = dividendo ~/ divisor;
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ZoomIn(
              child: const Icon(
                Icons.check_circle,
                color: Color(0xFF2EE87A),
                size: 160,
              ),
            ),
            const SizedBox(height: 20),
            FadeInUp(
              from: 20,
              child: Text(
                '¡Correcto!',
                style: GoogleFonts.bubblegumSans(
                  fontSize: 60,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 15),
            FadeInUp(
              from: 20,
              delay: const Duration(milliseconds: 200),
              child: Text(
                '$dividendo ÷ $divisor = $cociente',
                style: GoogleFonts.bubblegumSans(
                  fontSize: 80,
                  color: const Color(0xFFFEE100),
                  fontWeight: FontWeight.bold,
                  shadows: [
                    const Shadow(
                      blurRadius: 8.0,
                      color: Colors.black45,
                      offset: Offset(2.0, 2.0),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),
            FadeInUp(
              from: 20,
              delay: const Duration(milliseconds: 400),
              child: Text(
                '¡Hay $cociente en cada plato!',
                textAlign: TextAlign.center,
                style: GoogleFonts.bubblegumSans(
                  fontSize: 40,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 50),
            FadeInUp(
              from: 20,
              delay: const Duration(milliseconds: 600),
              child: SeaStoneButton(
                text: 'Siguiente',
                onPressed: () async {
                  if (preguntasContestadas >= totalPreguntas) {
                    await ProgressService.addVictory('divi_count');

                    setState(() {
                      _showCorrectoOverlay = false;
                    });
                  } else {
                    _generarPreguntaNueva();
                  }
                },
                isPrimary: true,
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildCompletionView() {
    return Column(
      key: const ValueKey('completion'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ZoomIn(
            child: const Icon(Icons.star_rounded,
                color: Colors.yellowAccent, size: 160)),
        const SizedBox(height: 20),
        FadeInUp(
          delay: const Duration(milliseconds: 200),
          child: Text("¡LO LOGRASTE!",
              style:
                  GoogleFonts.bubblegumSans(fontSize: 50, color: Colors.white)),
        ),
        const SizedBox(height: 10),
        FadeInUp(
          delay: const Duration(milliseconds: 400),
          child: Text("¡Eres un genio repartiendo!",
              textAlign: TextAlign.center,
              style: GoogleFonts.bubblegumSans(
                  fontSize: 28, color: Colors.white.withOpacity(0.8))),
        ),
        const SizedBox(height: 40),
        FadeInUp(
          delay: const Duration(milliseconds: 600),
          child: SeaStoneButton(
            text: 'Otra Vez',
            onPressed: _reiniciarJuego,
            isPrimary: true,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(totalPreguntas, (index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Icon(
              Icons.waves_rounded,
              color: index < preguntasContestadas
                  ? Colors.yellowAccent
                  : Colors.white.withOpacity(0.4),
              size: 40,
            ),
          );
        }),
      ),
    );
  }
}

// ---- WIDGET DE BOTÓN (Ajustado para TV) ----
class SeaStoneButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isPrimary;

  const SeaStoneButton(
      {super.key,
      required this.text,
      required this.onPressed,
      this.isPrimary = false});

  @override
  State<SeaStoneButton> createState() => _SeaStoneButtonState();
}

class _SeaStoneButtonState extends State<SeaStoneButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.9 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          width: 250, // Más ancho para usabilidad
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
          decoration: BoxDecoration(
            color: widget.isPrimary
                ? Colors.white.withOpacity(0.9)
                : Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: Colors.white.withOpacity(0.5), width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Center(
            child: Text(
              widget.text,
              textAlign: TextAlign.center,
              style: GoogleFonts.bubblegumSans(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color:
                    widget.isPrimary ? const Color(0xFF005C97) : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// --- FONDO ANIMADO OPTIMIZADO ---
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
      duration: const Duration(seconds: 10),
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
          colors: [Color(0xFF005C97), Color(0xFF363795)],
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

class _BubblePainter extends CustomPainter {
  final List<_Bubble> bubbles;
  // Reutilización de Paint para evitar sobrecarga del GC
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

class _Bubble {
  double x, y, radius, speed, opacity;
  final Random _random;

  _Bubble(this._random)
      : x = _random.nextDouble(),
        y = _random.nextDouble(),
        radius = _random.nextDouble() * 5 + 2,
        speed = _random.nextDouble() * 0.001 + 0.0005,
        opacity = _random.nextDouble() * 0.15 + 0.05;

  void update() {
    y -= speed;
    if (y < -0.1) {
      y = 1.1;
      x = _random.nextDouble();
    }
  }
}
