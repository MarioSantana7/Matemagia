import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';

import '../screens/progress_service.dart';
import 'operaciones_pagina.dart';

/// Pantalla del módulo de Multiplicación.
///
/// Utiliza el método de enseñanza de **"Arreglos Rectangulares" (Arrays)**,
/// donde la multiplicación se visualiza como filas y columnas de objetos.
///
/// ## Características Técnicas:
/// * **Generación Procedural:** Las preguntas se crean dinámicamente según la [Difficulty].
/// * **Visualización Dinámica:** El widget [VisualGrid] se adapta al número de factores.
/// * **Gestión de Errores:** Bloques try-catch en el sistema de audio para robustez.
class MultiplicacionPage extends StatefulWidget {
  final Difficulty difficulty;

  const MultiplicacionPage({super.key, required this.difficulty});

  @override
  State<MultiplicacionPage> createState() => _MultiplicacionPageState();
}

class _MultiplicacionPageState extends State<MultiplicacionPage> {
  late ConfettiController _confettiController;
  late int num1, num2, respuestaCorrecta;
  late List<int> opcionesRespuesta;
  final Random _random = Random();
  int preguntasContestadas = 0;
  final int totalPreguntas = 5;

  final List<String> imagenesPng = [
    'assets/icons/multi/choco.png',
    'assets/icons/multi/helado.png',
    'assets/icons/multi/magdalena.png',
    'assets/icons/multi/pastel.png',
    'assets/icons/multi/split.png',
  ];

  late String imagenActual;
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

  /// Sistema de audio robusto con manejo de excepciones.
  ///
  /// A diferencia de otros módulos, aquí envolvemos la reproducción en un
  /// bloque `try-catch` para evitar crashes si el archivo de audio no existe
  /// o está corrupto.
  Future<void> _playSound(String soundFile) async {
    try {
      await _audioPlayer.stop();

      double volumen = 0.1;

      // Ajuste de volumen para niños con TEA
      if (soundFile == 'wrong.mp3') {
        volumen = 0.05;
      } else if (soundFile == 'correct.mp3') {
        volumen = 0.1;
      }

      await _audioPlayer.setVolume(volumen);

      final pathToSound = 'audios/multi/$soundFile';
      await _audioPlayer.play(AssetSource(pathToSound),
          mode: PlayerMode.lowLatency);
    } catch (e) {
      // Log de error silencioso para no interrumpir la experiencia del usuario
      debugPrint("Error reproduciendo audio: $e");
    }
  }

  /// Algoritmo de generación de factores.
  ///
  /// Selecciona dos números (factores) basándose en la dificultad elegida
  /// para construir la operación $FactorA \times FactorB$.
  void _generarPreguntaNueva() {
    setState(() {
      _showCorrectoOverlay = false;
      imagenActual = imagenesPng[_random.nextInt(imagenesPng.length)];

      int minFactor;
      int maxFactor;

      // Configuración de rangos (Tablas de multiplicar)
      switch (widget.difficulty) {
        case Difficulty.facil:
          minFactor = 1; // Tablas del 1 al 3
          maxFactor = 3;
          break;
        case Difficulty.normal:
          minFactor = 3; // Tablas del 3 al 6
          maxFactor = 6;
          break;
        case Difficulty.dificil:
          minFactor = 6; // Tablas del 6 al 9
          maxFactor = 9;
          break;
      }

      num1 = minFactor + _random.nextInt(maxFactor - minFactor + 1);

      if (widget.difficulty == Difficulty.dificil) {
        // En difícil evitamos multiplicar por 1 o 2 para aumentar el reto
        num2 = 4 + _random.nextInt(9 - 4 + 1);
      } else {
        num2 = minFactor + _random.nextInt(maxFactor - minFactor + 1);
      }

      respuestaCorrecta = num1 * num2;

      // Generación de distractores inteligentes (opciones incorrectas)
      opcionesRespuesta = {respuestaCorrecta}.toList();
      while (opcionesRespuesta.length < 2) {
        int rangoError = (widget.difficulty == Difficulty.dificil) ? 15 : 5;
        // Creamos un valor cercano a la respuesta real
        int opcionIncorrecta =
            respuestaCorrecta + _random.nextInt(rangoError * 2) - rangoError;

        if (opcionIncorrecta != respuestaCorrecta &&
            !opcionesRespuesta.contains(opcionIncorrecta) &&
            opcionIncorrecta > 0) {
          opcionesRespuesta.add(opcionIncorrecta);
        }
      }
      opcionesRespuesta.shuffle();
    });
  }

  void _verificarRespuesta(int respuestaSeleccionada) {
    final bool esCorrecto = respuestaSeleccionada == respuestaCorrecta;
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
          content: Text(
            '¡Oh, no! Intenta de nuevo.',
            textAlign: TextAlign.center,
            style: GoogleFonts.bubblegumSans(fontSize: 18, color: Colors.white),
          ),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const RepaintBoundary(child: UnderwaterBackground()),
          SafeArea(
            child: Column(
              children: [
                AppBar(
                  title: Text('Multiplicación',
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
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              numberOfParticles: 20,
              gravity: 0.2,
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

  Widget _buildCorrectoOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ZoomIn(
                child: const Icon(Icons.check_circle,
                    color: Color(0xFF2EE87A), size: 140)),
            const SizedBox(height: 20),
            FadeInUp(
                from: 20,
                child: Text('¡Correcto!',
                    style: GoogleFonts.bubblegumSans(
                        fontSize: 52,
                        color: Colors.white,
                        fontWeight: FontWeight.bold))),
            const SizedBox(height: 15),
            FadeInUp(
                from: 20,
                delay: const Duration(milliseconds: 200),
                child: Text('$num1 × $num2 = $respuestaCorrecta',
                    style: GoogleFonts.bubblegumSans(
                        fontSize: 80,
                        color: const Color(0xFFFEE100),
                        fontWeight: FontWeight.bold))),
            const SizedBox(height: 50),
            FadeInUp(
                from: 20,
                delay: const Duration(milliseconds: 600),
                child: SeaStoneButton(
                    text: 'Siguiente',
                    onPressed: () async {
                      if (preguntasContestadas >= totalPreguntas) {
                        await ProgressService.addVictory('multi_count');
                        setState(() {
                          _showCorrectoOverlay = false;
                        });
                      } else {
                        _generarPreguntaNueva();
                      }
                    },
                    isPrimary: true)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuizView() {
    // Uso de SingleChildScrollView y ConstrainedBox para garantizar que el contenido
    // sea accesible en pantallas pequeñas sin overflow.
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height -
              kToolbarHeight -
              MediaQuery.of(context).padding.top,
        ),
        child: Column(
          key: ValueKey<int>(preguntasContestadas),
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildProgressBar(),
            const SizedBox(height: 5),
            // Componente Visual clave: La Grilla de multiplicación
            FadeInDown(
                child: VisualGrid(
                    rows: num1, columns: num2, imagePath: imagenActual)),
            const SizedBox(height: 10),
            FadeInDown(
                delay: const Duration(milliseconds: 200),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 25),
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.5), width: 3)),
                  child: Text('$num1 × $num2 = ?',
                      style: GoogleFonts.bubblegumSans(
                          fontSize: 45,
                          color: Colors.white,
                          fontWeight: FontWeight.bold)),
                )),
            FadeInUp(
                delay: const Duration(milliseconds: 400),
                child: _buildAnswerButtons()),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerButtons() {
    if (opcionesRespuesta.length != 2) return const SizedBox.shrink();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SeaStoneButton(
            text: opcionesRespuesta[0].toString(),
            onPressed: () => _verificarRespuesta(opcionesRespuesta[0])),
        const SizedBox(width: 20),
        SeaStoneButton(
            text: opcionesRespuesta[1].toString(),
            onPressed: () => _verificarRespuesta(opcionesRespuesta[1])),
      ],
    );
  }

  Widget _buildCompletionView() {
    return Column(
      key: const ValueKey('completion'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ZoomIn(
            child: const Icon(Icons.star_rounded,
                color: Colors.yellowAccent, size: 140)),
        const SizedBox(height: 20),
        FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: Text("¡LO LOGRASTE!",
                style: GoogleFonts.bubblegumSans(
                    fontSize: 40, color: Colors.white))),
        const SizedBox(height: 40),
        FadeInUp(
            delay: const Duration(milliseconds: 600),
            child: SeaStoneButton(
                text: 'Otra Vez', onPressed: _reiniciarJuego, isPrimary: true)),
      ],
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(totalPreguntas, (index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Icon(Icons.waves_rounded,
                color: index < preguntasContestadas
                    ? Colors.yellowAccent
                    : Colors.white.withOpacity(0.4),
                size: 30),
          );
        }),
      ),
    );
  }
}

// --- VISUAL GRID OPTIMIZADO PARA TV/PANTALLAS GRANDES ---

/// Widget que renderiza la operación matemática de forma gráfica.
///
/// Dibuja una matriz de iconos ($N \times M$) para representar la multiplicación.
///
/// ## Lógica Adaptativa:
/// Calcula automáticamente el tamaño de los iconos (`iconSize`) basándose en
/// la cantidad total de elementos a mostrar. Si la grilla es muy densa (ej. 9x9),
/// los iconos se reducen para caber en pantalla.
class VisualGrid extends StatelessWidget {
  final int rows;
  final int columns;
  final String imagePath;
  const VisualGrid(
      {super.key,
      required this.rows,
      required this.columns,
      required this.imagePath});

  @override
  Widget build(BuildContext context) {
    double iconSize;
    double padding;

    // Lógica de escalado inverso: A más items, menor tamaño.
    if (columns > 6 || rows > 6) {
      iconSize = 50.0; // Nivel Difícil (Grilla densa)
      padding = 4.0;
    } else if (columns > 4 || rows > 4) {
      iconSize = 70.0; // Nivel Normal
      padding = 6.0;
    } else {
      iconSize = 100.0; // Nivel Fácil (Pocos items, muy grandes)
      padding = 10.0;
    }

    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.15),
          borderRadius: BorderRadius.circular(15)),
      // FittedBox asegura que la grilla entera se reduzca si excede el ancho de pantalla
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(rows, (rowIndex) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(columns, (colIndex) {
                return Padding(
                  padding: EdgeInsets.all(padding),
                  child: Image.asset(imagePath,
                      width: iconSize, height: iconSize, cacheWidth: 150),
                );
              }),
            );
          }),
        ),
      ),
    );
  }
}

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
          width: 150,
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: widget.isPrimary
                ? Colors.white.withOpacity(0.9)
                : Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5))
            ],
          ),
          child: Center(
            child: Text(widget.text,
                style: GoogleFonts.bubblegumSans(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: widget.isPrimary
                        ? const Color(0xFF005C97)
                        : Colors.white)),
          ),
        ),
      ),
    );
  }
}

// --- FONDO EFICIENTE ---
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
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 10))
          ..repeat();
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
              end: Alignment.bottomCenter)),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          for (var bubble in _bubbles) bubble.update();
          return CustomPaint(
              painter: _BubblePainter(_bubbles), child: Container());
        },
      ),
    );
  }
}

class _BubblePainter extends CustomPainter {
  final List<_Bubble> bubbles;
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
