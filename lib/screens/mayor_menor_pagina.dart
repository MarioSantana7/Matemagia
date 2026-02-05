import 'package:flutter/material.dart';
import 'dart:math';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';

// Asegúrate de que esta importación sea correcta en tu proyecto
import 'progress_service.dart';

// --- PÁGINA PRINCIPAL DEL JUEGO ---

/// Pantalla del juego de Comparación Numérica (Mayor/Menor).
///
/// Su objetivo pedagógico es desarrollar el sentido numérico y la comprensión
/// de magnitudes.
///
/// ## Características Técnicas:
/// * **Lógica Alternada:** Cambia dinámicamente el criterio de victoria (Mayor o Menor) en cada ronda.
/// * **Protección de Input:** Implementa bloqueo de interacción (Debounce) durante las animaciones.
/// * **Estética "Sketch":** Utiliza un [CustomPainter] para simular un dibujo en papel en tiempo real.
class MayorMenorPagina extends StatefulWidget {
  const MayorMenorPagina({super.key});

  @override
  State<MayorMenorPagina> createState() => _MayorMenorPaginaState();
}

class _MayorMenorPaginaState extends State<MayorMenorPagina> {
  late int num1, num2;
  final Random _random = Random();

  // Bandera de control para evitar condiciones de carrera (Race Conditions)
  // cuando el usuario pulsa repetidamente.
  bool _bloquearToques = false;

  int? _numeroSeleccionado;
  ResultadoRonda _resultadoRonda = ResultadoRonda.jugando;

  late ConfettiController _confettiController;
  late AudioPlayer _audioPlayer;

  int preguntasContestadas = 0;
  final int totalPreguntas = 5;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 1));
    _audioPlayer = AudioPlayer();
    _audioPlayer.setVolume(0.1);
    _generarNuevoNivel();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  /// Motor de Audio con **Adaptación Sensorial (TEA)**.
  ///
  /// Ajusta los decibelios percibidos modificando el volumen del [AudioPlayer]
  /// antes de cada reproducción.
  /// * **Tap/Click:** 2% (Casi imperceptible).
  /// * **Error:** 5% (Feedback suave).
  /// * **Acierto:** 10% (Recompensa).
  Future<void> _playSound(String soundFile) async {
    // Detener sonido previo para limpieza auditiva
    if (soundFile == 'tap.mp3' || soundFile == 'wrong.mp3') {
      await _audioPlayer.stop();
    }

    double volumen = 0.1;

    if (soundFile == 'tap.mp3') {
      volumen = 0.02;
    } else if (soundFile == 'wrong.mp3') {
      volumen = 0.05;
    } else if (soundFile == 'correct.mp3') {
      volumen = 0.1;
    }

    await _audioPlayer.setVolume(volumen);

    final pathToSound = 'audios/menor/$soundFile';
    await _audioPlayer.play(AssetSource(pathToSound),
        mode: PlayerMode.lowLatency);
  }

  /// Genera dos números aleatorios distintos para la comparación.
  void _generarNuevoNivel() {
    setState(() {
      num1 = _random.nextInt(10) + 1;
      num2 = _random.nextInt(10) + 1;
      // Garantizamos que no haya empate para que la lógica de > o < siempre sea válida
      while (num1 == num2) {
        num2 = _random.nextInt(10) + 1;
      }
      _bloquearToques = false;
      _numeroSeleccionado = null;
      _resultadoRonda = ResultadoRonda.jugando;
    });
  }

  /// Núcleo lógico del juego.
  ///
  /// Determina si la respuesta es correcta basándose en el turno actual.
  /// * Turno Par (0, 2, 4): Busca el número **MAYOR** (`max`).
  /// * Turno Impar (1, 3): Busca el número **MENOR** (`min`).
  void _verificarRespuesta(int numeroSeleccionado) async {
    if (_bloquearToques) return;

    // Lógica de alternancia
    final bool esPreguntaMayor = preguntasContestadas % 2 == 0;
    final int numeroCorrecto =
        esPreguntaMayor ? max(num1, num2) : min(num1, num2);
    final bool esCorrecto = numeroSeleccionado == numeroCorrecto;

    if (esCorrecto) {
      _playSound('correct.mp3');
      _confettiController.play();
    } else {
      _playSound('wrong.mp3');
    }

    setState(() {
      _bloquearToques = true; // Bloqueo de UI
      _numeroSeleccionado = numeroSeleccionado;
      _resultadoRonda =
          esCorrecto ? ResultadoRonda.ganaste : ResultadoRonda.perdiste;
    });

    // Gestión del flujo temporal
    Future.delayed(const Duration(milliseconds: 2000), () async {
      if (!mounted) return;

      if (_resultadoRonda == ResultadoRonda.ganaste) {
        setState(() {
          preguntasContestadas++;
        });

        if (preguntasContestadas >= totalPreguntas) {
          await ProgressService.addVictory('mayor_menor_count');
        } else {
          _generarNuevoNivel();
        }
      } else {
        // Retry: Permite al usuario intentar de nuevo sin penalización de progreso
        setState(() {
          _bloquearToques = false;
          _numeroSeleccionado = null;
          _resultadoRonda = ResultadoRonda.jugando;
        });
      }
    });
  }

  void _reiniciarJuego() {
    setState(() {
      preguntasContestadas = 0;
      _generarNuevoNivel();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text('Reto de Números',
            style: GoogleFonts.patrickHand(
                fontSize: 40,
                color: const Color(0xFF333333),
                fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF333333), size: 30),
      ),
      body: Stack(
        children: [
          // 1. CAPA DE FONDO: CustomPainter optimizado
          const SketchbookBackground(),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  // Indicador de progreso visual (Iconos)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      totalPreguntas,
                      (index) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: Icon(
                            Icons.edit,
                            color: index < preguntasContestadas
                                ? const Color(0xFF4CAF50)
                                : Colors.grey.withOpacity(0.5),
                            size: 35,
                          )),
                    ),
                  ),

                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      child: preguntasContestadas >= totalPreguntas
                          ? _buildCompletionView()
                          : _buildQuizView(),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              colors: const [
                Color(0xFF69D2E7),
                Color(0xFFA7DBD8),
                Color(0xFFE0E4CC),
                Color(0xFFF38630),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizView() {
    final bool esPreguntaMayor = preguntasContestadas % 2 == 0;
    final String textoPregunta =
        esPreguntaMayor ? '¿QUÉ NÚMERO ES MAYOR?' : '¿QUÉ NÚMERO ES MENOR?';

    return Stack(
      key: ValueKey<int>(preguntasContestadas),
      alignment: Alignment.center,
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(textoPregunta,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.patrickHand(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF333333))),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                DrawnNumberWidget(
                  numero: num1,
                  onTap: () => _verificarRespuesta(num1),
                  resultado: _resultadoRonda,
                  fueSeleccionado: _numeroSeleccionado == num1,
                  esGanador: esPreguntaMayor ? num1 > num2 : num1 < num2,
                  color: const Color(0x8069D2E7),
                ),
                const SizedBox(width: 20),
                DrawnNumberWidget(
                  numero: num2,
                  onTap: () => _verificarRespuesta(num2),
                  resultado: _resultadoRonda,
                  fueSeleccionado: _numeroSeleccionado == num2,
                  esGanador: esPreguntaMayor ? num2 > num1 : num2 < num1,
                  color: const Color(0x80F38630),
                ),
              ],
            ),
            const SizedBox(height: 50),
          ],
        ),
      ],
    );
  }

  Widget _buildCompletionView() {
    return Column(
      key: const ValueKey('completion'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ZoomIn(
            child: const Icon(
          Icons.emoji_events_rounded,
          color: Color(0xFFFFD700),
          size: 120,
        )),
        const SizedBox(height: 20),
        FadeInUp(
            child: Text("¡Obra Maestra!",
                style: GoogleFonts.patrickHand(
                  fontSize: 52,
                  color: const Color(0xFF333333),
                  fontWeight: FontWeight.bold,
                ))),
        const SizedBox(height: 10),
        FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: Text("¡Has completado la tarea!",
                textAlign: TextAlign.center,
                style: GoogleFonts.patrickHand(
                    fontSize: 24, color: Colors.black54))),
        const SizedBox(height: 40),
        FadeInUp(
          delay: const Duration(milliseconds: 400),
          child: ElevatedButton(
            onPressed: _reiniciarJuego,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFA6900),
              foregroundColor: Colors.white,
              minimumSize: const Size(280, 70),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
              elevation: 0,
              side: const BorderSide(color: Color(0xFF333333), width: 3),
            ),
            child: Text('Jugar de Nuevo',
                style: GoogleFonts.patrickHand(
                    fontSize: 28,
                    letterSpacing: 1,
                    fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}

// --- WIDGETS DE DISEÑO Y FONDO ---

enum ResultadoRonda { jugando, ganaste, perdiste }

/// Widget que representa un "Número Dibujado".
///
/// Encapsula la lógica visual de selección, éxito y error.
class DrawnNumberWidget extends StatelessWidget {
  final int numero;
  final VoidCallback onTap;
  final ResultadoRonda resultado;
  final bool fueSeleccionado;
  final bool esGanador;
  final Color color;

  const DrawnNumberWidget({
    super.key,
    required this.numero,
    required this.onTap,
    required this.resultado,
    required this.fueSeleccionado,
    required this.esGanador,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      width: 140,
      height: 140,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF333333), width: 3),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.1),
              offset: const Offset(4, 4),
              blurRadius: 0)
        ],
      ),
      child: Center(
        child: Text(
          numero.toString(),
          style: GoogleFonts.patrickHand(
              fontSize: 60,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF333333)),
        ),
      ),
    );

    // Animaciones de feedback
    if (resultado == ResultadoRonda.ganaste && esGanador) {
      content = Bounce(
          duration: const Duration(milliseconds: 500),
          from: 20,
          child: content);
    } else if (resultado == ResultadoRonda.ganaste && !esGanador) {
      content = FadeOutDown(child: content);
    } else if (resultado == ResultadoRonda.perdiste && fueSeleccionado) {
      content = ShakeX(child: content);
    }

    return GestureDetector(
      onTap: onTap,
      child: content,
    );
  }
}

/// Fondo animado estilo "Libreta de Bocetos".
///
/// Utiliza partículas dibujadas a mano (Doodles) que flotan en la pantalla.
class SketchbookBackground extends StatefulWidget {
  const SketchbookBackground({super.key});

  @override
  State<SketchbookBackground> createState() => _SketchbookBackgroundState();
}

class _SketchbookBackgroundState extends State<SketchbookBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  List<_Doodle> _doodles = [];
  final Random _random = Random();
  final int _doodleCount = 15;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_doodles.isEmpty) {
      final size = MediaQuery.of(context).size;
      _doodles = List.generate(
        _doodleCount,
        (index) => _Doodle(screenSize: size, random: _random),
      );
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
      color: const Color(0xFFF8F4E8), // Color papel crema
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            if (_doodles.isNotEmpty) {
              final screenSize = MediaQuery.of(context).size;
              for (var d in _doodles) {
                d.update(screenSize, 1.0);
              }
            }
            return CustomPaint(
              painter: _DoodlePainter(_doodles),
              child: Container(),
            );
          },
        ),
      ),
    );
  }
}

/// Renderizador gráfico de alto rendimiento.
///
/// Dibuja primitivas geométricas (Círculo, Cuadrado, Triángulo, Cruz) directamente
/// en el Canvas, evitando la carga de assets pesados.
class _DoodlePainter extends CustomPainter {
  final List<_Doodle> doodles;
  final Paint _paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0;

  _DoodlePainter(this.doodles);

  @override
  void paint(Canvas canvas, Size size) {
    for (var d in doodles) {
      _paint.color = d.color;

      canvas.save();
      canvas.translate(d.position.dx, d.position.dy);
      canvas.rotate(d.angle);

      // Dibujo procedural de formas simples
      switch (d.type) {
        case 0: // Círculo
          canvas.drawCircle(Offset.zero, d.size / 2, _paint);
          break;
        case 1: // Cuadrado
          canvas.drawRect(
            Rect.fromCenter(center: Offset.zero, width: d.size, height: d.size),
            _paint,
          );
          break;
        case 2: // Triángulo
          final path = Path();
          path.moveTo(0, -d.size / 2);
          path.lineTo(d.size / 2, d.size / 2);
          path.lineTo(-d.size / 2, d.size / 2);
          path.close();
          canvas.drawPath(path, _paint);
          break;
        case 3: // Cruz
          canvas.drawLine(
              Offset(-d.size / 2, 0), Offset(d.size / 2, 0), _paint);
          canvas.drawLine(
              Offset(0, -d.size / 2), Offset(0, d.size / 2), _paint);
          break;
        default: // Punto relleno
          _paint.style = PaintingStyle.fill;
          canvas.drawCircle(Offset.zero, d.size / 4, _paint);
          _paint.style = PaintingStyle.stroke;
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _Doodle {
  late Offset position;
  late double size;
  late double angle;
  late Color color;
  late Offset velocity;
  late int type;

  _Doodle({required Size screenSize, required Random random}) {
    position = Offset(random.nextDouble() * screenSize.width,
        random.nextDouble() * screenSize.height);
    size = 15.0 + random.nextDouble() * 20.0;
    angle = random.nextDouble() * 2 * pi;
    color = Colors.black.withOpacity(0.05 + random.nextDouble() * 0.1);

    velocity = Offset(
        (random.nextDouble() - 0.5) * 0.5, (random.nextDouble() - 0.5) * 0.5);

    type = random.nextInt(5);
  }

  void update(Size screenSize, double dt) {
    position = position + velocity * dt;
    // Rebote suave en bordes (Bouncing physics)
    if (position.dx < -50)
      position = Offset(screenSize.width + 50, position.dy);
    if (position.dx > screenSize.width + 50)
      position = Offset(-50, position.dy);
    if (position.dy < -50)
      position = Offset(position.dx, screenSize.height + 50);
    if (position.dy > screenSize.height + 50)
      position = Offset(position.dx, -50);

    angle += 0.01 * dt;
  }
}
