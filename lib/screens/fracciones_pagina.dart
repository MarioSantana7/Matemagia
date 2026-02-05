import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math';
import 'package:animate_do/animate_do.dart';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';

import 'operaciones_pagina.dart'; // Enum Difficulty
import 'progress_service.dart';

void main() {
  runApp(const MyApp());
}

/// Punto de entrada para probar el módulo de fracciones de forma aislada.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fracciones del Bosque',
      theme: ThemeData(
        brightness: Brightness.dark,
        textTheme: GoogleFonts.comfortaaTextTheme(ThemeData.dark().textTheme),
      ),
      home: const FraccionesPagina(difficulty: Difficulty.facil),
      debugShowCheckedModeBanner: false,
    );
  }
}

/// Modelo de valor inmutable para representar una fracción matemática.
///
/// Se utiliza `@immutable` y se sobrescriben los operadores `==` y `hashCode`
/// para permitir comparaciones por valor (ej: 1/2 == 1/2) en lugar de por referencia.
@immutable
class Fraction {
  /// El número superior de la fracción (partes seleccionadas).
  final int numerator;

  /// El número inferior de la fracción (total de partes).
  final int denominator;

  const Fraction(this.numerator, this.denominator);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Fraction &&
          runtimeType == other.runtimeType &&
          numerator == other.numerator &&
          denominator == other.denominator;

  @override
  int get hashCode => numerator.hashCode ^ denominator.hashCode;
}

/// Pantalla principal del módulo de Fracciones ("Fracciones del Bosque").
///
/// Utiliza el método pedagógico de **"Parte-Todo"** mediante un gráfico circular interactivo
/// que simula un tronco de árbol cortado en secciones.
///
/// ## Características Técnicas:
/// * **Geometría Interactiva:** Detecta toques en coordenadas polares (ángulo/radio) para seleccionar secciones irregulares.
/// * **Renderizado Personalizado:** Todo el gráfico se dibuja con [CustomPaint] para máximo control visual.
/// * **Optimización:** Uso de objetos de pintura estáticos para reducir el impacto en la memoria RAM.
class FraccionesPagina extends StatefulWidget {
  final Difficulty difficulty;
  const FraccionesPagina({super.key, required this.difficulty});

  @override
  State<FraccionesPagina> createState() => _FraccionesPaginaState();
}

class _FraccionesPaginaState extends State<FraccionesPagina>
    with TickerProviderStateMixin {
  late Fraction _targetFraction;
  int _score = 0;
  int _questionCount = 0;
  final int _maxQuestions = 5;

  // Almacena los índices de las rebanadas seleccionadas por el usuario.
  Set<int> _selectedSlices = {};
  bool _showResult = false;

  late ConfettiController _confettiController;
  late AudioPlayer _audioPlayer;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 1));
    _audioPlayer = AudioPlayer();
    _audioPlayer.setVolume(0.1);
    _generateNewQuestion();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  /// Sistema de audio con **Regulación Sensorial (TEA)**.
  ///
  /// Ajusta los volúmenes para evitar sobresaltos:
  /// * **Interacción (Select/Click):** 2% volumen. Feedback háptico auditivo.
  /// * **Error (Wrong):** 5% volumen. Señalización suave.
  /// * **Éxito (Correct):** 10% volumen. Refuerzo positivo moderado.
  Future<void> _playSound(String soundFile) async {
    try {
      if (soundFile == 'select.mp3' || soundFile == 'wrong.mp3') {
        await _audioPlayer.stop();
      }

      double volumen = 0.1;

      if (soundFile == 'select.mp3' || soundFile == 'click.mp3') {
        volumen = 0.02;
      } else if (soundFile == 'wrong.mp3') {
        volumen = 0.05;
      } else if (soundFile == 'correct.mp3') {
        volumen = 0.1;
      }

      await _audioPlayer.setVolume(volumen);

      final pathToSound = 'audios/fracciones/$soundFile';
      await _audioPlayer.play(AssetSource(pathToSound),
          mode: PlayerMode.lowLatency);
    } catch (e) {
      debugPrint("Error audio: $e");
    }
  }

  /// Genera una nueva fracción objetivo según la dificultad seleccionada.
  ///
  /// * **Fácil:** Denominadores visualmente simples (2, 3, 4).
  /// * **Normal:** Denominadores medios (5, 6, 8).
  /// * **Difícil:** Denominadores complejos y primos (7, 9, 10, 12).
  void _generateNewQuestion() {
    List<int> posiblesDenominadores = [];
    switch (widget.difficulty) {
      case Difficulty.facil:
        posiblesDenominadores = [2, 3, 4];
        break;
      case Difficulty.normal:
        posiblesDenominadores = [5, 6, 8];
        break;
      case Difficulty.dificil:
        posiblesDenominadores = [7, 9, 10, 12];
        break;
    }

    int denominator =
        posiblesDenominadores[_random.nextInt(posiblesDenominadores.length)];

    // El numerador nunca puede ser igual al denominador (evitamos el entero completo para no confundir)
    // ni menor que 1.
    int numerator = _random.nextInt(denominator) + 1;
    if (numerator == denominator) numerator--;
    if (numerator < 1) numerator = 1;

    setState(() {
      _targetFraction = Fraction(numerator, denominator);
      _selectedSlices = {};
      _showResult = false;
    });
  }

  /// Gestiona la selección/deselección de una rebanada del gráfico.
  void _onSliceTapped(int sliceIndex) {
    if (_showResult) return;
    _playSound('select.mp3');
    setState(() {
      // Usamos un Set para permitir selección/deselección (Toggle)
      Set<int> newSet = Set.from(_selectedSlices);
      if (newSet.contains(sliceIndex))
        newSet.remove(sliceIndex);
      else
        newSet.add(sliceIndex);
      _selectedSlices = newSet;
    });
  }

  void _checkAnswer() {
    setState(() {
      _showResult = true;
      if (_selectedSlices.length == _targetFraction.numerator) {
        _playSound('correct.mp3');
        _score += 10;
        _confettiController.play();
      } else {
        _playSound('wrong.mp3');
      }
    });

    // Avance automático con delays para UX fluida
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted)
        setState(() {
          if (_questionCount < _maxQuestions) _questionCount++;
        });
    });

    Future.delayed(const Duration(seconds: 2), () async {
      if (!mounted) return;
      if (_questionCount < _maxQuestions) {
        _generateNewQuestion();
      } else {
        await ProgressService.addVictory('fracciones_count');
        if (mounted) _showGameOverDialog();
      }
    });
  }

  void _resetGame() {
    Navigator.of(context).pop();
    setState(() {
      _score = 0;
      _questionCount = 0;
      _generateNewQuestion();
    });
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF3A2E27),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.0),
              side: const BorderSide(color: Color(0xFFC8A375), width: 4)),
          title: Center(
              child: Text('¡Cosecha Mágica!',
                  style: GoogleFonts.caveat(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF9AE576)))),
          content: Text('Puntuación: $_score',
              textAlign: TextAlign.center,
              style: GoogleFonts.comfortaa(fontSize: 18, color: Colors.white)),
          actionsAlignment: MainAxisAlignment.center,
          actions: <Widget>[
            TextButton(
              onPressed: () {
                _playSound('click.mp3');
                _resetGame();
              },
              child: Text('REINTENTAR',
                  style: GoogleFonts.comfortaa(
                      fontSize: 18,
                      color: const Color(0xFF9AE576),
                      fontWeight: FontWeight.bold)),
            ),
            TextButton(
              child: Text('SALIR',
                  style: GoogleFonts.comfortaa(
                      fontSize: 18, color: Colors.white70)),
              onPressed: () {
                _playSound('click.mp3');
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isAnswerCorrect = _selectedSlices.length == _targetFraction.numerator;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text('Fracciones del Bosque',
            style: GoogleFonts.caveat(
                fontSize: 38,
                color: Colors.white,
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(
                      blurRadius: 10.0,
                      color: Colors.black.withOpacity(0.7),
                      offset: const Offset(2, 2))
                ])),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // OPTIMIZACIÓN: Fondo aislado con RepaintBoundary para evitar repintado total
          const EnchantedForestBackground(),

          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 60),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(30)),
                  child: Text(
                      'Puntaje: $_score | Pregunta: ${_questionCount >= _maxQuestions ? _maxQuestions : _questionCount}/$_maxQuestions',
                      style: GoogleFonts.comfortaa(
                          fontSize: 16, color: Colors.white)),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                  child: LeafProgressIndicator(
                      currentStep: _questionCount, totalSteps: _maxQuestions),
                ),
                Expanded(
                  child: FadeInUp(
                    key: ValueKey(_targetFraction),
                    // OPTIMIZACIÓN: Aislamiento del repintado del gráfico interactivo
                    child: RepaintBoundary(
                      child: InteractiveLogVisualizer(
                        fraction: _targetFraction,
                        selectedSlices: _selectedSlices,
                        onSliceTapped: _onSliceTapped,
                        showResult: _showResult,
                        isCorrect: isAnswerCorrect,
                      ),
                    ),
                  ),
                ),
                if (!_showResult)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 30.0),
                    child: BounceInUp(
                      child: GestureDetector(
                        onTap: _selectedSlices.isNotEmpty ? _checkAnswer : null,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 40, vertical: 15),
                          decoration: BoxDecoration(
                            color: _selectedSlices.isNotEmpty
                                ? const Color(0xFF9AE576)
                                : Colors.grey.shade700,
                            borderRadius: BorderRadius.circular(50),
                            boxShadow: _selectedSlices.isNotEmpty
                                ? [
                                    const BoxShadow(
                                        color: Color(0xFF9AE576),
                                        blurRadius: 20,
                                        spreadRadius: 2)
                                  ]
                                : [],
                          ),
                          child: Text('Verificar',
                              style: GoogleFonts.comfortaa(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: _selectedSlices.isNotEmpty
                                      ? const Color(0xFF3A2E27)
                                      : Colors.white54)),
                        ),
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 85),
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
              gravity: 0.3,
              emissionFrequency: 0.05,
              colors: const [
                Color(0xFF9AE576),
                Color(0xFFC8A375),
                Color(0xFF78D6C2),
                Colors.white
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- COMPONENTES VISUALES ---

class LeafProgressIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  const LeafProgressIndicator(
      {super.key, required this.currentStep, required this.totalSteps});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalSteps, (index) {
        final bool isActive = index < currentStep;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6.0),
          child: Icon(Icons.eco_rounded,
              size: 35,
              color: isActive
                  ? const Color(0xFF9AE576)
                  : const Color(0xFF3A2E27).withOpacity(0.9)),
        );
      }),
    );
  }
}

class EnchantedForestBackground extends StatefulWidget {
  const EnchantedForestBackground({super.key});
  @override
  State<EnchantedForestBackground> createState() =>
      _EnchantedForestBackgroundState();
}

class _EnchantedForestBackgroundState extends State<EnchantedForestBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_Firefly> _fireflies = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 20))
          ..repeat(reverse: true);
    for (int i = 0; i < 35; i++) {
      _fireflies.add(_Firefly(_random));
    }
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
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
            Color(0xFF0F2027),
            Color(0xFF203A43),
            Color(0xFF2C5364)
          ])),
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => CustomPaint(
              painter: ForestPainter(_controller.value, _fireflies),
              child: Container()),
        ),
      ),
    );
  }
}

class ForestPainter extends CustomPainter {
  final double animationValue;
  final List<_Firefly> fireflies;

  // OPTIMIZACIÓN: Paint estático para reutilización en animación
  static final Paint _fireflyPaint = Paint();

  ForestPainter(this.animationValue, this.fireflies);

  @override
  void paint(Canvas canvas, Size size) {
    final double width = size.width;
    final double height = size.height;
    final double moveRange = height * 0.2;
    final double baseHeight = height * 1.2;

    for (var firefly in fireflies) {
      final x = (firefly.baseX * width +
              (sin(animationValue * 2 * pi + firefly.phase) * 20)) %
          width;
      final y =
          (firefly.baseY * baseHeight - (animationValue * moveRange)) % height;
      final opacity =
          (sin(animationValue * 2 * pi * firefly.blinkRate + firefly.phase) *
                  0.5 +
              0.5);

      _fireflyPaint.color = const Color(0xFFD4FF70).withOpacity(opacity);
      _fireflyPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawCircle(Offset(x, y), firefly.radius + 1, _fireflyPaint);
      _fireflyPaint.maskFilter = null;
      canvas.drawCircle(Offset(x, y), firefly.radius, _fireflyPaint);
    }
  }

  @override
  bool shouldRepaint(covariant ForestPainter oldDelegate) => true;
}

class _Firefly {
  final double baseX, baseY, radius, phase, blinkRate;
  _Firefly(Random r)
      : baseX = r.nextDouble(),
        baseY = r.nextDouble(),
        radius = r.nextDouble() * 1.5 + 0.5,
        phase = r.nextDouble() * 10,
        blinkRate = r.nextDouble();
}

/// Widget que detecta toques en un espacio circular e interactúa con el [InteractiveLogPainter].
///
/// Transforma el sistema de coordenadas cartesiano (píxeles x,y) en un sistema
/// de coordenadas polares (ángulo, radio) para determinar qué sección del
/// gráfico fue tocada.
class InteractiveLogVisualizer extends StatelessWidget {
  final Fraction fraction;
  final Set<int> selectedSlices;
  final Function(int) onSliceTapped;
  final bool showResult;
  final bool isCorrect;

  const InteractiveLogVisualizer(
      {super.key,
      required this.fraction,
      required this.selectedSlices,
      required this.onSliceTapped,
      this.showResult = false,
      this.isCorrect = false});

  @override
  Widget build(BuildContext context) {
    Widget visualizer = GestureDetector(
      onTapDown: (details) {
        final RenderBox box = context.findRenderObject() as RenderBox;
        final center = Offset(box.size.width / 2, box.size.height / 2);

        // 1. Calcular vector desde el centro
        final dx = details.localPosition.dx - center.dx;
        final dy = details.localPosition.dy - center.dy;

        // 2. Calcular radio (distancia) para asegurar que el toque fue dentro del círculo
        final distance = sqrt(dx * dx + dy * dy);
        if (distance <= box.size.width / 2) {
          // 3. Calcular ángulo (arcotangente)
          double angle = atan2(dy, dx);

          // Normalizar ángulo (de -PI..PI a 0..2PI)
          if (angle < -pi / 2) angle += 2 * pi;
          angle -= -pi / 2;

          // 4. Mapear ángulo a índice de fracción
          final sliceIndex = (angle / (2 * pi / fraction.denominator)).floor();
          if (sliceIndex >= 0 && sliceIndex < fraction.denominator)
            onSliceTapped(sliceIndex);
        }
      },
      child: AspectRatio(
        aspectRatio: 1,
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: CustomPaint(
            isComplex: true,
            painter: InteractiveLogPainter(
                fraction: fraction,
                selectedSlices: selectedSlices,
                showResult: showResult,
                isCorrect: isCorrect),
          ),
        ),
      ),
    );
    if (showResult && !isCorrect) return ShakeX(from: 10, child: visualizer);
    return visualizer;
  }
}

/// Renderizador gráfico de alta eficiencia para el tronco/fracción.
///
/// **Optimización Crítica:** Define los objetos [Paint] como `static final`.
/// Esto significa que no se crean nuevos objetos de pintura cada vez que la
/// pantalla se refresca (60 veces por segundo), ahorrando memoria y CPU.
class InteractiveLogPainter extends CustomPainter {
  final Fraction fraction;
  final Set<int> selectedSlices;
  final bool showResult;
  final bool isCorrect;

  // --- SINGLETONS DE PINTURA (Optimización de Memoria) ---
  static final Paint _shadowPaint = Paint()
    ..color = Colors.black.withOpacity(0.5)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
  static final Paint _barkPaint = Paint()
    ..color = const Color(0xFF5D4037)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 15;
  static final Paint _ringPaint = Paint()
    ..color = const Color(0xFFBCAAA4).withOpacity(0.5)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;
  static final Paint _emptyFillPaint = Paint()
    ..color = const Color(0xFF8D6E63).withOpacity(0.2);
  static final Paint _selectedFillPaint = Paint()
    ..color = const Color(0xFF9AE576).withOpacity(0.7);
  static final Paint _linePaint = Paint()
    ..color = const Color(0xFF5D4037)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0;

  InteractiveLogPainter(
      {required this.fraction,
      required this.selectedSlices,
      required this.showResult,
      required this.isCorrect});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    // Ángulo que ocupa cada rebanada (2PI / denominador)
    final sliceAngle = 2 * pi / fraction.denominator;

    canvas.drawCircle(center.translate(5, 5), radius, _shadowPaint);
    canvas.drawCircle(center, radius, _barkPaint);

    final woodPaint = Paint()
      ..shader =
          const RadialGradient(colors: [Color(0xFFEFEBE9), Color(0xFFC8A375)])
              .createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, woodPaint);

    for (int i = 1; i < 5; i++)
      canvas.drawCircle(center, radius * (i * 0.2), _ringPaint);

    for (int i = 0; i < fraction.denominator; i++) {
      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..arcTo(Rect.fromCircle(center: center, radius: radius - 8),
            -pi / 2 + i * sliceAngle, sliceAngle, false)
        ..close();
      canvas.drawPath(path,
          selectedSlices.contains(i) ? _selectedFillPaint : _emptyFillPaint);
    }

    if (!showResult) _drawText(canvas, center, size);

    if (showResult) {
      Color feedbackColor =
          isCorrect ? const Color(0xFF9AE576) : const Color(0xFFE57373);
      final glowPaint = Paint()
        ..color = feedbackColor.withOpacity(0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 25);
      canvas.drawCircle(center, radius, glowPaint);
    }

    for (int i = 0; i < fraction.denominator; i++) {
      final lineAngle = i * sliceAngle - pi / 2;
      canvas.drawLine(
          center,
          Offset(center.dx + radius * cos(lineAngle),
              center.dy + radius * sin(lineAngle)),
          _linePaint);
    }
  }

  void _drawText(Canvas canvas, Offset center, Size size) {
    final textStyle = GoogleFonts.comfortaa(
        color: const Color(0xFF5D4037),
        fontSize: size.width * 0.2,
        fontWeight: FontWeight.bold);

    final numeratorPainter = TextPainter(
        text: TextSpan(text: '${fraction.numerator}', style: textStyle),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr)
      ..layout();
    numeratorPainter.paint(
        canvas,
        center.translate(
            -numeratorPainter.width / 2, -numeratorPainter.height * 1.1));

    canvas.drawLine(
        center.translate(-size.width * 0.15, 0),
        center.translate(size.width * 0.15, 0),
        Paint()
          ..color = const Color(0xFF5D4037)
          ..strokeWidth = 3.0);

    final denominatorPainter = TextPainter(
        text: TextSpan(text: '${fraction.denominator}', style: textStyle),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr)
      ..layout();
    denominatorPainter.paint(
        canvas,
        center.translate(
            -denominatorPainter.width / 2, denominatorPainter.height * 0.1));
  }

  @override
  bool shouldRepaint(covariant InteractiveLogPainter oldDelegate) {
    return oldDelegate.fraction != fraction ||
        oldDelegate.selectedSlices != selectedSlices ||
        oldDelegate.showResult != showResult;
  }
}
