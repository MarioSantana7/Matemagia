import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:confetti/confetti.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:audioplayers/audioplayers.dart';

// IMPORTAR EL SERVICIO
import 'progress_service.dart';

/// Pantalla del juego de Conteo ("Los Animales Amigos").
///
/// Introduce el concepto de cardinalidad numérica mediante la acción de
/// mover objetos a un contenedor (casita).
///
/// ## Características Técnicas:
/// * **Gestión de Ciclo de Vida:** Implementa [WidgetsBindingObserver] para pausar el audio al minimizar la app.
/// * **Lógica de Estado:** Controla qué animales están disponibles (`_perritosDisponibles`) y cuáles ya fueron contados.
/// * **Renderizado Personalizado:** Uso de [CustomClipper] para crear formas orgánicas (colinas) en la UI.
class ContarAnimalesPagina extends StatefulWidget {
  const ContarAnimalesPagina({super.key});

  @override
  State<ContarAnimalesPagina> createState() => _ContarAnimalesPaginaState();
}

class _ContarAnimalesPaginaState extends State<ContarAnimalesPagina>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late ConfettiController _confettiController;
  late AnimationController _casitaBounceController;
  late AudioPlayer _audioPlayer;

  int preguntasContestadas = 0;
  final int totalPreguntas = 5;

  int _numeroObjetivo = 0;
  int _contadorActual = 0;
  bool _rondaCompletada = false;

  final Random _random = Random();
  final int _numeroMaximo = 10;

  // Lista booleana para rastrear qué perritos han sido arrastrados
  late List<bool> _perritosDisponibles;

  @override
  void initState() {
    super.initState();
    // Registro del observador del sistema operativo
    WidgetsBinding.instance.addObserver(this);

    _confettiController =
        ConfettiController(duration: const Duration(seconds: 1));
    _casitaBounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _audioPlayer = AudioPlayer();
    _audioPlayer.setVolume(0.1);
    _iniciarNuevaRonda();
  }

  /// Método del ciclo de vida del sistema.
  ///
  /// Detecta si la aplicación pasa a segundo plano (pausa/inactiva)
  /// para detener la reproducción de audio inmediatamente.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.inactive) {
      _audioPlayer.stop();
    }
  }

  /// Sistema de audio con **Regulación Sensorial**.
  ///
  /// * **Click:** 2% volumen.
  /// * **Pop (Contar):** 5% volumen.
  /// * **Success:** 10% volumen.
  Future<void> _playSound(String soundFile) async {
    final pathToSound = 'audios/contar/$soundFile';
    try {
      if (soundFile != 'success.mp3') await _audioPlayer.stop();

      double volumen = 0.1;

      if (soundFile == 'click.mp3') {
        volumen = 0.02;
      } else if (soundFile == 'pop.mp3') {
        volumen = 0.05;
      } else if (soundFile == 'success.mp3') {
        volumen = 0.1;
      }

      await _audioPlayer.setVolume(volumen);

      await _audioPlayer.play(AssetSource(pathToSound),
          mode: PlayerMode.lowLatency);
    } catch (e) {
      debugPrint("Error reproduciendo audio: $e");
    }
  }

  void _iniciarNuevaRonda() {
    if (!mounted) return;
    setState(() {
      _rondaCompletada = false;
      _contadorActual = 0;
      _perritosDisponibles = List.generate(_numeroMaximo, (_) => true);

      // Generación de nuevo objetivo asegurando que no se repita el anterior
      int nuevoNumero;
      do {
        nuevoNumero = _random.nextInt(_numeroMaximo) + 1;
      } while (nuevoNumero == _numeroObjetivo);
      _numeroObjetivo = nuevoNumero;
    });
  }

  void _reiniciarJuego() {
    setState(() {
      preguntasContestadas = 0;
    });
    _iniciarNuevaRonda();
  }

  /// Lógica ejecutada al soltar un animal en la casita.
  ///
  /// Verifica si aún faltan animales por contar. Si es así:
  /// 1. Anima la casita (Bounce).
  /// 2. Oculta el animal de la lista origen.
  /// 3. Incrementa el contador.
  /// 4. Genera feedback háptico.
  void _onAnimalAceptado(int perritoIndex) {
    if (_contadorActual < _numeroObjetivo) {
      _casitaBounceController
          .forward()
          .then((_) => _casitaBounceController.reverse());

      setState(() {
        _perritosDisponibles[perritoIndex] = false;
        _contadorActual++;
        HapticFeedback.mediumImpact();

        if (_contadorActual == _numeroObjetivo) {
          _completarRonda();
        }
      });
    }
  }

  void _completarRonda() async {
    _playSound('success.mp3');

    setState(() {
      _rondaCompletada = true;
      preguntasContestadas++;
    });

    _confettiController.play();

    if (preguntasContestadas >= totalPreguntas) {
      await ProgressService.addVictory('contar_count');
    }
  }

  @override
  void dispose() {
    // Limpieza crítica de recursos
    WidgetsBinding.instance.removeObserver(this);
    _audioPlayer.stop();
    _audioPlayer.dispose();
    _confettiController.dispose();
    _casitaBounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
          onPressed: () {
            _audioPlayer.stop();
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Stack(
        alignment: Alignment.center,
        children: [
          const RepaintBoundary(child: _FondoAnimado()),
          SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: preguntasContestadas >= totalPreguntas
                  ? _buildCompletionView()
                  : _buildGameView(),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                Colors.orange,
                Colors.brown,
                Colors.lightBlue,
                Colors.green
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameView() {
    return Stack(
      key: ValueKey('gameView_$preguntasContestadas'),
      alignment: Alignment.center,
      children: [
        Align(
          alignment: Alignment.topCenter,
          child: Column(
            children: [
              _buildProgressBar(),
              _buildInstruccion(),
            ],
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: _buildAreaAnimales(),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 180.0),
            child: _buildAreaCasita(),
          ),
        ),
      ],
    );
  }

  Widget _buildInstruccion() {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.40),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Pon esta cantidad de perritos:',
            style: GoogleFonts.fredoka(fontSize: 18, color: Colors.black54),
          ),
          ZoomIn(
            duration: const Duration(milliseconds: 400),
            key: ValueKey(_numeroObjetivo),
            child: Text(
              '$_numeroObjetivo',
              style: GoogleFonts.fredoka(
                fontSize: 60,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF5D4037),
              ),
            ),
          ),
          if (!_rondaCompletada && _contadorActual > 0)
            FadeIn(
              child: Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  '$_contadorActual de $_numeroObjetivo',
                  style: GoogleFonts.fredoka(
                      fontSize: 20,
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Objetivo de arrastre (La Casita).
  ///
  /// Utiliza `ScaleTransition` para animar la casita cada vez que recibe un perro,
  /// proporcionando feedback visual inmediato.
  Widget _buildAreaCasita() {
    return DragTarget<int>(
      builder: (context, candidateData, rejectedData) {
        final bool isHovering = candidateData.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 200,
          width: 300,
          decoration: BoxDecoration(
            color: isHovering
                ? Colors.green.shade100.withOpacity(0.5)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              ScaleTransition(
                scale: Tween<double>(begin: 1.0, end: 1.1)
                    .animate(_casitaBounceController),
                child: Image.asset('assets/img/casa-de-perro.png',
                    height: 150, width: 150, fit: BoxFit.contain),
              ),
              if (_rondaCompletada)
                FadeIn(
                  child: const Icon(Icons.check_circle,
                      color: Colors.green, size: 80),
                ),
            ],
          ),
        );
      },
      onWillAccept: (index) {
        if (index == null) return false;
        // Solo aceptamos si aún no llegamos al objetivo y si el perro está disponible
        return _contadorActual < _numeroObjetivo && _perritosDisponibles[index];
      },
      onAccept: (index) => _onAnimalAceptado(index),
    );
  }

  Widget _buildAreaAnimales() {
    return ClipPath(
      clipper: _HillClipper(),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 80, 20, 20),
        width: double.infinity,
        height: 250,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF66BB6A), Color(0xFF4CAF50)],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Positioned(bottom: 20, left: 30, child: _FlorWidget()),
            const Positioned(bottom: 40, right: 50, child: _FlorWidget()),
            const Positioned(bottom: 10, right: 120, child: _FlorWidget()),
            Stack(
              alignment: Alignment.center,
              children: [
                AnimatedOpacity(
                  opacity: _rondaCompletada ? 0.0 : 1.0,
                  duration: const Duration(milliseconds: 300),
                  child: IgnorePointer(
                    ignoring: _rondaCompletada,
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 15,
                      runSpacing: 15,
                      children: List.generate(
                        _numeroMaximo,
                        (index) => BounceInUp(
                          animate: !_rondaCompletada,
                          delay: Duration(milliseconds: 100 * index),
                          child: Draggable<int>(
                            data: index,
                            feedback: const _PerritoWidget(
                                size: 80, isDragging: true),
                            childWhenDragging:
                                const SizedBox(width: 60, height: 60),
                            child: _perritosDisponibles[index]
                                ? const _PerritoWidget(size: 60)
                                : const SizedBox(width: 60, height: 60),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                AnimatedOpacity(
                  opacity: _rondaCompletada ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  child: IgnorePointer(
                    ignoring: !_rondaCompletada,
                    child: BounceInUp(
                      animate: _rondaCompletada,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.arrow_forward, size: 28),
                        label: Text('Siguiente',
                            style: GoogleFonts.fredoka(
                                fontSize: 22, fontWeight: FontWeight.bold)),
                        onPressed: () {
                          _playSound('click.mp3');
                          _iniciarNuevaRonda();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2196F3),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 40, vertical: 18),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ... (El resto de _buildProgressBar y _buildCompletionView se mantienen igual)

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(totalPreguntas, (index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Icon(
              Icons.pets,
              color: index < preguntasContestadas
                  ? Colors.amber.shade700
                  : Colors.white.withOpacity(0.5),
              size: 30,
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCompletionView() {
    return Column(
      key: const ValueKey('completion'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ZoomIn(
            child: const Icon(Icons.celebration_rounded,
                color: Colors.amber, size: 140)),
        const SizedBox(height: 20),
        FadeInUp(
          delay: const Duration(milliseconds: 200),
          child: Text("¡Muy Bien!",
              style: GoogleFonts.fredoka(
                  fontSize: 40,
                  color: Colors.white,
                  fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 10),
        FadeInUp(
          delay: const Duration(milliseconds: 400),
          child: Text("Has completado todos los niveles.",
              textAlign: TextAlign.center,
              style: GoogleFonts.fredoka(
                  fontSize: 22, color: Colors.white.withOpacity(0.9))),
        ),
        const SizedBox(height: 40),
        FadeInUp(
          delay: const Duration(milliseconds: 600),
          child: ElevatedButton.icon(
            icon: const Icon(Icons.refresh, size: 28),
            label: Text('Jugar de Nuevo',
                style: GoogleFonts.fredoka(
                    fontSize: 22, fontWeight: FontWeight.bold)),
            onPressed: () {
              _playSound('click.mp3');
              _reiniciarJuego();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2196F3),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
            ),
          ),
        ),
      ],
    );
  }
}

class _PerritoWidget extends StatelessWidget {
  final double size;
  final bool isDragging;

  const _PerritoWidget({
    this.size = 60.0,
    this.isDragging = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget image = Swing(
      infinite: true,
      duration: const Duration(seconds: 3),
      child: Image.asset(
        'assets/img/perro.png',
        fit: BoxFit.contain,
        // Optimización de memoria
        cacheWidth: 150,
      ),
    );

    return Container(
      width: size,
      height: size,
      decoration: isDragging
          ? BoxDecoration(boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 15,
                spreadRadius: 5,
              )
            ])
          : null,
      child: image,
    );
  }
}

// --- FONDO ANIMADO ---
class _FondoAnimado extends StatefulWidget {
  const _FondoAnimado();

  @override
  State<_FondoAnimado> createState() => __FondoAnimadoState();
}

class __FondoAnimadoState extends State<_FondoAnimado>
    with TickerProviderStateMixin {
  late AnimationController _sunController;
  late Animation<double> _sunAnimation;
  late AnimationController _cloudsController;

  late List<_NubeModel> _nubes;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _sunController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _sunAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _sunController, curve: Curves.easeInOut),
    );

    _cloudsController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 40),
    )..repeat();

    _nubes = List.generate(10, (index) => _crearNube());
  }

  _NubeModel _crearNube() {
    return _NubeModel(
      posicion: Offset(_random.nextDouble(), _random.nextDouble() * 0.4 + 0.1),
      escala: _random.nextDouble() * 0.5 + 0.3,
      opacidad: _random.nextDouble() * 0.3 + 0.2,
      velocidad: _random.nextDouble() * 0.1 + 0.05,
    );
  }

  @override
  void dispose() {
    _sunController.dispose();
    _cloudsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF87CEEB), Color(0xFFB0E0E6)],
        ),
      ),
      child: Stack(
        children: [
          AnimatedBuilder(
            animation: _cloudsController,
            builder: (context, child) {
              return CustomPaint(
                painter: _NubesPainter(
                  nubes: _nubes,
                  animValue: _cloudsController.value,
                ),
                size: Size.infinite,
              );
            },
          ),
          Positioned(
            top: 60,
            left: 30,
            child: ScaleTransition(
              scale: _sunAnimation,
              child:
                  Image.asset('assets/img/sol.png', width: 80, cacheWidth: 200),
            ),
          ),
        ],
      ),
    );
  }
}

class _NubeModel {
  final Offset posicion;
  final double escala;
  final double opacidad;
  final double velocidad;

  _NubeModel({
    required this.posicion,
    required this.escala,
    required this.opacidad,
    required this.velocidad,
  });
}

class _NubesPainter extends CustomPainter {
  final List<_NubeModel> nubes;
  final double animValue;
  // Paint estático para optimizar
  final Paint _cloudPaint = Paint()..style = PaintingStyle.fill;

  _NubesPainter({required this.nubes, required this.animValue});

  @override
  void paint(Canvas canvas, Size size) {
    for (var nube in nubes) {
      _cloudPaint.color = Colors.white.withOpacity(nube.opacidad);

      double currentX = (nube.posicion.dx * size.width +
                  (animValue * size.width * nube.velocidad)) %
              (size.width + 200) -
          100;
      double currentY = nube.posicion.dy * size.height;

      final baseRadius = 40.0 * nube.escala;
      canvas.drawCircle(Offset(currentX, currentY), baseRadius, _cloudPaint);
      canvas.drawCircle(Offset(currentX + baseRadius, currentY),
          baseRadius * 0.8, _cloudPaint);
      canvas.drawCircle(Offset(currentX - baseRadius, currentY),
          baseRadius * 0.7, _cloudPaint);
      canvas.drawCircle(Offset(currentX, currentY - baseRadius * 0.5),
          baseRadius * 0.9, _cloudPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _FlorWidget extends StatelessWidget {
  const _FlorWidget();

  @override
  Widget build(BuildContext context) {
    return const Text(
      '🌸',
      style: TextStyle(fontSize: 24, shadows: [
        Shadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2))
      ]),
    );
  }
}

/// Recortador personalizado para crear la forma de colina.
///
/// Utiliza curvas de Bezier cuadráticas para dibujar un terreno orgánico
/// en lugar de una línea recta aburrida.
class _HillClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height * 0.2);
    // Curva de la colina
    path.quadraticBezierTo(size.width / 2, 0, size.width, size.height * 0.2);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
