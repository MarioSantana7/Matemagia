// lib/pages/resta_page.dart
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';

// 1. IMPORTAR EL SERVICIO Y EL ENUM DE DIFICULTAD
import '../screens/progress_service.dart';
import 'operaciones_pagina.dart';

/// Modelo de datos inmutable para los objetos interactivos del juego.
class GameObject {
  final int id;
  final String imageAsset;
  GameObject({required this.id, required this.imageAsset});
}

/// DTO (Data Transfer Object) para el sistema de arrastre.
///
/// Encapsula qué objeto se está moviendo y desde qué lista proviene
/// para permitir movimientos bidireccionales (Quitar <-> Devolver).
class DragData {
  final GameObject gameObject;
  final bool isFromInitialList; // true si viene del panel de arriba

  DragData({required this.gameObject, required this.isFromInitialList});
}

/// Pantalla principal del módulo de Restas.
///
/// Implementa una **mecánica de sustracción concreta**: El niño no solo calcula,
/// sino que físicamente "quita" elementos de un grupo arrastrándolos a una zona de descarte.
///
/// ## Características Técnicas:
/// * **Manipulación de Estado Complejo:** Gestión de dos listas dinámicas (`initialObjects` vs `removedObjects`).
/// * **Drag & Drop Bidireccional:** Permite corregir errores devolviendo objetos a la lista original.
/// * **Feedback Sensorial:** Audio adaptativo y efectos de partículas.
class RestaPage extends StatefulWidget {
  /// Nivel de dificultad que determina el rango numérico (Minuendo/Sustraendo).
  final Difficulty difficulty;

  const RestaPage({super.key, required this.difficulty});

  @override
  State<RestaPage> createState() => _RestaPageState();
}

class _RestaPageState extends State<RestaPage> {
  late ConfettiController _confettiController;
  final Random _random = Random();
  int preguntasContestadas = 0;
  final int totalPreguntas = 5;

  // --- VARIABLES DE ESTADO DEL JUEGO ---
  late int minuendo;
  late int sustraendo;
  late String imagenPngActual;

  // Listas que representan el estado visual de la resta
  List<GameObject> initialObjects = []; // Objetos en el grupo principal
  List<GameObject> removedObjects = []; // Objetos que han sido "restados"

  bool _showSuccessOverlay = false;

  final List<String> imagenesPng = [
    'assets/icons/resta/autoescolar.png',
    'assets/icons/resta/colegio.png',
    'assets/icons/resta/despertador.png',
    'assets/icons/resta/libro.png',
    'assets/icons/resta/trofeo.png',
  ];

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

  /// Sistema de audio con **Regulación Sensorial (TEA)**.
  ///
  /// Ajusta el volumen dinámicamente según el tipo de interacción para
  /// proporcionar feedback sin generar estrés auditivo.
  ///
  /// * `drop`: 2% (Feedback táctil/auditivo).
  /// * `wrong`: 5% (Feedback negativo suave).
  /// * `correct`: 10% (Celebración).
  Future<void> _playSound(String soundFile) async {
    // Si es un sonido rápido de drop, detenemos el anterior para evitar saturación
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

    final pathToSound = 'audios/resta/$soundFile';
    await _audioPlayer.play(AssetSource(pathToSound),
        mode: PlayerMode.lowLatency);
  }

  /// Genera una nueva operación matemática basada en la [Difficulty].
  ///
  /// Utiliza rangos estrictos para asegurar que la dificultad sea progresiva
  /// y adecuada al nivel cognitivo seleccionado.
  void _generarPreguntaNueva() {
    setState(() {
      _showSuccessOverlay = false;
      removedObjects.clear();

      imagenPngActual = imagenesPng[_random.nextInt(imagenesPng.length)];

      int minTotal;
      int maxTotal;

      // Lógica de rangos numéricos
      switch (widget.difficulty) {
        case Difficulty.facil:
          minTotal = 2;
          maxTotal = 5;
          break;
        case Difficulty.normal:
          minTotal = 6; // Mínimo 6 para forzar conteo
          maxTotal = 10;
          break;
        case Difficulty.dificil:
          minTotal = 11; // Operaciones de dos dígitos
          maxTotal = 15;
          break;
      }

      // Generación del Minuendo (Total)
      minuendo = _random.nextInt(maxTotal - minTotal + 1) + minTotal;

      // Generación del Sustraendo (Cantidad a quitar)
      // Aseguramos que siempre quede al menos 1 objeto para evitar restas totales confusas al inicio.
      int maxSustraendo = minuendo - 1;
      if (maxSustraendo < 1) maxSustraendo = 1;

      sustraendo = _random.nextInt(maxSustraendo) + 1;

      // Poblado inicial de la lista visual
      initialObjects = List.generate(
        minuendo,
        (index) => GameObject(id: index, imageAsset: imagenPngActual),
      );
    });
  }

  /// Gestiona la lógica de transferencia de objetos entre listas.
  ///
  /// Este método es el núcleo de la interacción. Mueve un [GameObject] de
  /// `initialObjects` a `removedObjects` (o viceversa), actualizando el estado visual.
  void _handleObjectDrop({
    required DragData data,
    required bool isTargetingInitialList,
  }) {
    _playSound('drop.mp3');
    setState(() {
      // 1. Quitar de la lista de origen
      if (data.isFromInitialList) {
        initialObjects.removeWhere((obj) => obj.id == data.gameObject.id);
      } else {
        removedObjects.removeWhere((obj) => obj.id == data.gameObject.id);
      }

      // 2. Añadir a la lista de destino
      if (isTargetingInitialList) {
        initialObjects.add(data.gameObject);
      } else {
        removedObjects.add(data.gameObject);
      }
    });
  }

  /// Valida si la cantidad de objetos en la zona de descarte (`removedObjects`)
  /// coincide con el `sustraendo` solicitado.
  void _verificarRespuesta() {
    final bool esCorrecto = removedObjects.length == sustraendo;

    if (esCorrecto) {
      _playSound('correct.mp3');
      _confettiController.play();
      setState(() {
        _showSuccessOverlay = true;
      });
    } else {
      _playSound('wrong.mp3');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('¡Casi! Intenta quitar la cantidad correcta.',
              textAlign: TextAlign.center,
              style:
                  GoogleFonts.bubblegumSans(fontSize: 18, color: Colors.white)),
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

  void _siguientePregunta() {
    setState(() {
      preguntasContestadas++;
      if (preguntasContestadas < totalPreguntas) {
        _generarPreguntaNueva();
      }
    });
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
          // OPTIMIZACIÓN DE RENDIMIENTO:
          // Aísla la animación del fondo marino para evitar repintados innecesarios
          // cuando se arrastran los objetos en primer plano.
          const RepaintBoundary(
            child: UnderwaterBackground(),
          ),

          SafeArea(
            child: Column(
              children: [
                AppBar(
                  title: Text('Resta',
                      style: GoogleFonts.bubblegumSans(
                          fontSize: 32, color: Colors.white)),
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  iconTheme: const IconThemeData(color: Colors.white, size: 30),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      child: preguntasContestadas >= totalPreguntas
                          ? _buildCompletionView()
                          : _buildQuizView(),
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (_showSuccessOverlay && preguntasContestadas < totalPreguntas)
            _buildSuccessOverlay(),

          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              numberOfParticles: 20,
              gravity: 0.1,
            ),
          ),
        ],
      ),
    );
  }

  // --- VISTA DEL JUEGO CON SCROLL ---
  Widget _buildQuizView() {
    return Column(
      key: ValueKey<int>(preguntasContestadas),
      children: [
        // 1. Barra de progreso fija
        _buildProgressBar(),

        // 2. Contenido Scrollable para adaptarse a pantallas pequeñas
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                const SizedBox(height: 15),
                FadeInDown(
                  child: Text(
                    'Tienes $minuendo objetos.\n¡Quita $sustraendo!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.bubblegumSans(
                        fontSize: 30, color: Colors.white, height: 1.2),
                  ),
                ),
                const SizedBox(height: 15),

                // ZONA DE ORIGEN (Minuendo)
                DragTarget<DragData>(
                  onWillAccept: (data) => true,
                  onAccept: (data) => _handleObjectDrop(
                      data: data, isTargetingInitialList: true),
                  builder: (context, candidateData, rejectedData) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.all(12),
                      constraints: const BoxConstraints(minHeight: 120),
                      decoration: BoxDecoration(
                        color: candidateData.isNotEmpty
                            ? Colors.white.withOpacity(0.2)
                            : Colors.black.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: candidateData.isNotEmpty
                              ? Colors.yellowAccent
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 15,
                        runSpacing: 15,
                        children: initialObjects.map((obj) {
                          return Draggable<DragData>(
                            data: DragData(
                                gameObject: obj, isFromInitialList: true),
                            feedback: Image.asset(obj.imageAsset, height: 80),
                            childWhenDragging: Opacity(
                                opacity: 0.2,
                                child: Image.asset(obj.imageAsset, height: 65)),
                            // Uso de cacheWidth para optimización de memoria
                            child: Image.asset(obj.imageAsset,
                                height: 65, cacheWidth: 150),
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

                // ZONA DE DESTINO (Sustracción)
                DragTarget<DragData>(
                  onWillAccept: (data) => true,
                  onAccept: (data) => _handleObjectDrop(
                      data: data, isTargetingInitialList: false),
                  builder: (context, candidateData, rejectedData) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: double.infinity,
                      constraints: const BoxConstraints(minHeight: 120),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: candidateData.isNotEmpty
                              ? Colors.yellowAccent
                              : Colors.white54,
                          width: 3,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (removedObjects.isEmpty)
                            Text(
                              'Arrastra aquí para quitar',
                              style: GoogleFonts.bubblegumSans(
                                  fontSize: 24, color: Colors.white54),
                            ),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 10,
                            runSpacing: 10,
                            children: removedObjects.map((obj) {
                              return Draggable<DragData>(
                                data: DragData(
                                    gameObject: obj, isFromInitialList: false),
                                feedback:
                                    Image.asset(obj.imageAsset, height: 60),
                                childWhenDragging: Opacity(
                                    opacity: 0.2,
                                    child: Image.asset(obj.imageAsset,
                                        height: 50)),
                                child: Padding(
                                  padding: const EdgeInsets.all(3.0),
                                  child: Image.asset(obj.imageAsset,
                                      height: 50, cacheWidth: 120),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),

        // 3. Botón de Acción Fijo
        Container(
          height: 90,
          alignment: Alignment.topCenter,
          child: removedObjects.isNotEmpty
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

  Widget _buildSuccessOverlay() {
    final int resultado = minuendo - sustraendo;
    return FadeIn(
      duration: const Duration(milliseconds: 500),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.black.withOpacity(0.8),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ZoomIn(
                  child: const Icon(Icons.check_circle_outline_rounded,
                      color: Colors.greenAccent, size: 160)),
              const SizedBox(height: 20),
              Text(
                '¡Correcto!',
                style: GoogleFonts.bubblegumSans(
                    fontSize: 60, color: Colors.white),
              ),
              const SizedBox(height: 10),
              Text(
                '$minuendo - $sustraendo = $resultado',
                style: GoogleFonts.bubblegumSans(
                    fontSize: 80,
                    color: Colors.yellowAccent,
                    fontWeight: FontWeight.bold),
              ),
              Text(
                '¡Quedan $resultado!',
                style: GoogleFonts.bubblegumSans(
                    fontSize: 35, color: Colors.white),
              ),
              const SizedBox(height: 40),
              SeaStoneButton(
                text: 'Siguiente',
                onPressed: () async {
                  if (preguntasContestadas + 1 >= totalPreguntas) {
                    await ProgressService.addVictory('resta_count');
                  }
                  _siguientePregunta();
                },
                isPrimary: true,
              )
            ],
          ),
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
          child: Text("¡Juego Completado!",
              style:
                  GoogleFonts.bubblegumSans(fontSize: 50, color: Colors.white)),
        ),
        const SizedBox(height: 10),
        FadeInUp(
          delay: const Duration(milliseconds: 400),
          child: Text("¡Eres un experto en la resta!",
              textAlign: TextAlign.center,
              style: GoogleFonts.bubblegumSans(
                  fontSize: 28, color: Colors.white.withOpacity(0.8))),
        ),
        const SizedBox(height: 40),
        FadeInUp(
          delay: const Duration(milliseconds: 600),
          child: SeaStoneButton(
            text: 'Otra vez',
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

// ---- WIDGET DE BOTÓN PERSONALIZADO ----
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
          // Constraints flexibles para adaptación a diferentes pantallas
          constraints: const BoxConstraints(minWidth: 200, minHeight: 70),
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 25),
          decoration: BoxDecoration(
            color: widget.isPrimary
                ? Colors.white.withOpacity(0.9)
                : Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: Colors.white.withOpacity(0.5), width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          // FittedBox evita que el texto se corte si el dispositivo tiene fuentes grandes
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              widget.text,
              textAlign: TextAlign.center,
              style: GoogleFonts.bubblegumSans(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color:
                    widget.isPrimary ? const Color(0xFF005C97) : Colors.white,
                height: 1.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// --- FONDO OPTIMIZADO ---

/// Fondo submarino animado.
///
/// Utiliza partículas ([_Bubble]) dibujadas con [CustomPaint] para simular
/// un entorno relajante. Optimizado para bajo consumo de batería.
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
  // Reutilización de Paint para evitar sobrecarga del Garbage Collector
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
