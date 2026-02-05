// lib/pages/suma_page.dart
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';

import '../screens/progress_service.dart';
import 'operaciones_pagina.dart';

/// Pantalla principal del módulo de Sumas.
///
/// Esta clase combina lógica matemática, animaciones de alto rendimiento y
/// características de accesibilidad sensorial.
///
/// ## Características Técnicas Destacadas:
/// * **Accesibilidad Auditiva:** Implementa un sistema de volumen variable para evitar sobrecarga sensorial en niños con TEA.
/// * **Optimización Gráfica:** Uso de [CustomPainter] y [RepaintBoundary] para animaciones de fondo a 60 FPS sin lag.
class SumaPage extends StatefulWidget {
  /// Nivel de dificultad inyectado (Fácil, Normal, Difícil).
  final Difficulty difficulty;

  const SumaPage({super.key, required this.difficulty});

  @override
  State<SumaPage> createState() => _SumaPageState();
}

class _SumaPageState extends State<SumaPage> {
  late ConfettiController _confettiController;
  late int num1, num2, respuestaCorrecta;
  final Random _random = Random();

  int preguntasContestadas = 0;
  final int totalPreguntas = 5;

  late String imagenPngActual;

  final List<String> imagenesPng = [
    'assets/icons/suma/abeja.png',
    'assets/icons/suma/arbol.png',
    'assets/icons/suma/cactus.png',
    'assets/icons/suma/dom.png',
    'assets/icons/suma/pescado.png',
  ];

  final int totalGridItems = 14;
  late List<bool> seleccionesGrid;
  int cantidadSeleccionada = 0;

  bool _showCorrectoOverlay = false;
  late AudioPlayer _audioPlayer;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 1));
    seleccionesGrid = List.generate(totalGridItems, (_) => false);

    // Configuración inicial del motor de audio
    _audioPlayer = AudioPlayer();
    _audioPlayer.setVolume(0.1); // Volumen base de seguridad
    _audioPlayer.setSource(AssetSource('audios/suma/tap.mp3'));

    _generarPreguntaNueva();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  /// Reproduce efectos de sonido con **Lógica Sensorial Adaptativa**.
  ///
  /// Este método no solo reproduce el archivo, sino que ajusta el volumen dinámicamente
  /// dependiendo del tipo de feedback para proteger al usuario de sobresaltos.
  ///
  /// ## Niveles de Presión Sonora definidos:
  /// * **Tap (Interacción):** 20% - Feedback háptico-auditivo sutil.
  /// * **Error (Wrong):** 50% - Audible pero atenuado para no generar ansiedad o frustración.
  /// * **Éxito (Correct):** 10% (sic) - Celebración controlada.
  Future<void> _playSound(String soundFile) async {
    // Detener sonido anterior si es tap para evitar saturación (ruido blanco)
    if (soundFile == 'tap.mp3') await _audioPlayer.stop();

    double volumen = 0.1; // Valor base seguro

    // --- Algoritmo de Ajuste Sensorial (TEA) ---
    if (soundFile == 'tap.mp3') {
      volumen = 0.2;
    } else if (soundFile == 'wrong.mp3') {
      volumen = 0.5;
    } else if (soundFile == 'correct.mp3') {
      volumen = 0.1;
    }

    // Aplicar el volumen calculado al hardware
    await _audioPlayer.setVolume(volumen);

    final pathToSound = 'audios/suma/$soundFile';
    await _audioPlayer.play(AssetSource(pathToSound),
        mode: PlayerMode.lowLatency);
  }

  void _seleccionarImagenPngNueva() {
    imagenPngActual = imagenesPng[_random.nextInt(imagenesPng.length)];
  }

  /// Genera una nueva operación matemática basada en la [Difficulty].
  ///
  /// Utiliza rangos numéricos acotados para garantizar que la curva de
  /// aprendizaje sea progresiva.
  void _generarPreguntaNueva() {
    setState(() {
      _showCorrectoOverlay = false;
      cantidadSeleccionada = 0;
      seleccionesGrid = List.generate(totalGridItems, (_) => false);
      _seleccionarImagenPngNueva();

      int minTotal;
      int maxTotal;

      // Lógica de escalado de dificultad
      switch (widget.difficulty) {
        case Difficulty.facil:
          minTotal = 2;
          maxTotal = 5;
          break;
        case Difficulty.normal:
          minTotal = 6;
          maxTotal = 10;
          break;
        case Difficulty.dificil:
          minTotal = 11;
          maxTotal = 14;
          break;
      }

      // Algoritmo inverso: Definimos el total y restamos para hallar los sumandos
      respuestaCorrecta = _random.nextInt(maxTotal - minTotal + 1) + minTotal;
      num1 = _random.nextInt(respuestaCorrecta - 1) + 1;
      num2 = respuestaCorrecta - num1;
    });
  }

  /// Valida la cantidad de objetos seleccionados contra la respuesta correcta.
  void _verificarRespuesta() {
    final bool esCorrecto = cantidadSeleccionada == respuestaCorrecta;

    if (esCorrecto) {
      _playSound('correct.mp3');
      _confettiController.play();
      setState(() {
        preguntasContestadas++;
        _showCorrectoOverlay = true;
      });
    } else {
      _playSound('wrong.mp3');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Casi... ¡Inténtalo de nuevo!',
              textAlign: TextAlign.center,
              style:
                  GoogleFonts.bubblegumSans(fontSize: 18, color: Colors.white)),
          backgroundColor: Colors.redAccent.withOpacity(0.8),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
          margin: const EdgeInsets.symmetric(horizontal: 50, vertical: 30),
          duration: const Duration(seconds: 1),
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

  void _onGridItemTap(int index) {
    _playSound('tap.mp3');
    setState(() {
      if (seleccionesGrid[index]) {
        seleccionesGrid[index] = false;
        cantidadSeleccionada--;
      } else if (cantidadSeleccionada < totalGridItems) {
        seleccionesGrid[index] = true;
        cantidadSeleccionada++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Aislamiento de repintado para el fondo animado (Performance boost)
          const RepaintBoundary(child: UnderwaterBackground()),
          SafeArea(
            child: Column(
              children: [
                AppBar(
                  title: Text('Suma',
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
                      child: preguntasContestadas < totalPreguntas
                          ? _buildQuizView()
                          : _buildCompletionView(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_showCorrectoOverlay) _buildCorrectoOverlay(),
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

  Widget _buildQuizView() {
    return Column(
      key: ValueKey<int>(respuestaCorrecta),
      children: [
        _buildProgressBar(),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                const SizedBox(height: 10),
                FadeInUp(
                  from: 20,
                  delay: const Duration(milliseconds: 300),
                  child: Text(
                    'Suma la cantidad:',
                    style: GoogleFonts.bubblegumSans(
                      fontSize: 26,
                      color: Colors.white,
                      shadows: [
                        const Shadow(
                            blurRadius: 5.0,
                            color: Colors.black38,
                            offset: Offset(2.0, 2.0))
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  constraints: const BoxConstraints(minHeight: 120),
                  padding:
                      const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(child: _buildPngGroup(num1)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: Text('+',
                            style: GoogleFonts.bubblegumSans(
                                fontSize: 60,
                                color: Colors.white,
                                fontWeight: FontWeight.bold)),
                      ),
                      Flexible(child: _buildPngGroup(num2)),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  alignment: WrapAlignment.center,
                  children: List.generate(
                      totalGridItems, (index) => _buildGridItem(index)),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
        Container(
          height: 90,
          alignment: Alignment.topCenter,
          child: cantidadSeleccionada > 0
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
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ZoomIn(
              child: const Icon(Icons.check_circle,
                  color: Color(0xFF2EE87A), size: 160),
            ),
            const SizedBox(height: 20),
            FadeInUp(
              from: 20,
              child: Text('¡Correcto!',
                  style: GoogleFonts.bubblegumSans(
                      fontSize: 60,
                      color: Colors.white,
                      fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 15),
            FadeInUp(
              from: 20,
              delay: const Duration(milliseconds: 200),
              child: Text('$num1 + $num2 = $respuestaCorrecta',
                  style: GoogleFonts.bubblegumSans(
                    fontSize: 90,
                    color: const Color(0xFFFEE100),
                    fontWeight: FontWeight.bold,
                    shadows: [
                      const Shadow(
                          blurRadius: 8.0,
                          color: Colors.black45,
                          offset: Offset(2.0, 2.0))
                    ],
                  )),
            ),
            const SizedBox(height: 50),
            FadeInUp(
              from: 20,
              delay: const Duration(milliseconds: 600),
              child: SeaStoneButton(
                text: 'Siguiente',
                onPressed: () async {
                  if (preguntasContestadas >= totalPreguntas) {
                    await ProgressService.addVictory('suma_count');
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

  Widget _buildPngGroup(int count) {
    return Wrap(
      spacing: 10.0,
      runSpacing: 8.0,
      alignment: WrapAlignment.center,
      children: List.generate(count, (index) {
        return Image.asset(
          imagenPngActual,
          width: 60,
          height: 60,
          cacheWidth: 150,
        );
      }),
    );
  }

  Widget _buildGridItem(int index) {
    final bool isSelected = seleccionesGrid[index];
    return GestureDetector(
      onTap: () => _onGridItemTap(index),
      child: AnimatedScale(
        scale: isSelected ? 1.15 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: AnimatedOpacity(
          opacity: isSelected ? 1.0 : 0.5,
          duration: const Duration(milliseconds: 200),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected
                  ? Colors.white.withOpacity(0.25)
                  : Colors.black.withOpacity(0.1),
              border:
                  isSelected ? Border.all(color: Colors.white, width: 3) : null,
              boxShadow: [
                if (isSelected)
                  BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 15,
                      spreadRadius: 3)
              ],
            ),
            child: Image.asset(
              imagenPngActual,
              width: 60,
              height: 60,
              cacheWidth: 150,
            ),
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
          child: Text("Has respondido todas las preguntas. ¡Eres genial!",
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
      padding: const EdgeInsets.symmetric(vertical: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(totalPreguntas, (index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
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

// ---- WIDGETS ADICIONALES ----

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
          width: 250,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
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

/// Widget de fondo animado que simula el entorno marino.
///
/// Utiliza un [AnimationController] para mover burbujas generadas procedimentalmente.
/// Diseñado para ser relajante y visualmente estimulante sin distraer del objetivo educativo.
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
    // Generación de 30 burbujas con parámetros aleatorios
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
          // Renderizado optimizado mediante CustomPainter
          return CustomPaint(
            painter: _BubblePainter(_bubbles),
            child: Container(),
          );
        },
      ),
    );
  }
}

/// Pintor personalizado para dibujar burbujas eficientemente en el Canvas.
///
/// Evita la sobrecarga de crear widgets individuales para cada partícula.
class _BubblePainter extends CustomPainter {
  final List<_Bubble> bubbles;
  final Paint _paintObject = Paint()..style = PaintingStyle.fill;

  _BubblePainter(this.bubbles);

  @override
  void paint(Canvas canvas, Size size) {
    for (var bubble in bubbles) {
      _paintObject.color = Colors.white.withOpacity(bubble.opacity);
      canvas.drawCircle(Offset(bubble.x * size.width, bubble.y * size.height),
          bubble.radius, _paintObject);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}

/// Modelo lógico de una burbuja dentro de la animación.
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
      y = 1.1; // Reinicia la posición al salir por arriba
      x = _random.nextDouble();
    }
  }
}
