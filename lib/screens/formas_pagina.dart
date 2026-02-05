import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';

// 1. IMPORTAR EL SERVICIO
import 'progress_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Juego de Formas',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      debugShowCheckedModeBanner: false,
      home: const FormasPagina(),
    );
  }
}

// --- ENUMS Y EXTENSIONES ---

/// Enumeración que define los tipos de formas geométricas disponibles en el juego.
enum FormaTipo {
  circulo,
  cuadrado,
  triangulo,
  estrella,
  corazon,
  pentagono,
  rombo
}

/// Extensión para obtener el nombre legible de cada forma.
extension FormaTipoExtension on FormaTipo {
  String get nombre {
    switch (this) {
      case FormaTipo.circulo:
        return 'Círculo';
      case FormaTipo.cuadrado:
        return 'Cuadrado';
      case FormaTipo.triangulo:
        return 'Triángulo';
      case FormaTipo.estrella:
        return 'Estrella';
      case FormaTipo.corazon:
        return 'Corazón';
      case FormaTipo.pentagono:
        return 'Pentágono';
      case FormaTipo.rombo:
        return 'Rombo';
    }
  }
}

// --- PÁGINA PRINCIPAL ---

/// Pantalla del juego de Formas Geométricas.
///
/// Implementa una mecánica de **Drag & Drop** donde el usuario debe arrastrar
/// la forma correcta hacia el objetivo central.
///
/// ## Características Técnicas:
/// * **Drag & Drop:** Utiliza `Draggable` y `DragTarget` para la interacción.
/// * **Feedback Visual:** Animaciones de pulso y confeti al acertar.
/// * **Accesibilidad:** Sonidos suaves y formas claras.
class FormasPagina extends StatefulWidget {
  const FormasPagina({super.key});
  @override
  State<FormasPagina> createState() => _FormasPaginaState();
}

class _FormasPaginaState extends State<FormasPagina>
    with TickerProviderStateMixin {
  late ConfettiController _confettiController;
  late FormaTipo formaObjetivo;
  late List<FormaTipo> opcionesArrastrables;
  bool _acierto = false;
  int preguntasContestadas = 0;
  final int totalPreguntas = 10;
  int _score = 0;

  final Map<FormaTipo, Color> coloresFormas = {
    FormaTipo.circulo: const Color(0xFF673AB7),
    FormaTipo.cuadrado: const Color(0xFFE91E63),
    FormaTipo.triangulo: const Color(0xFF00BCD4),
    FormaTipo.estrella: const Color(0xFFFFC107),
    FormaTipo.corazon: const Color(0xFFF44336),
    FormaTipo.pentagono: const Color(0xFF4CAF50),
    FormaTipo.rombo: const Color(0xFF03A9F4),
  };

  final Color colorAppBar = const Color(0xFF424242);
  late AnimationController _pulseController;
  late AnimationController _backgroundAnimationController;

  late AudioPlayer _audioPlayer;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 1));
    _audioPlayer = AudioPlayer();
    _audioPlayer.setVolume(0.1);

    _generarNuevoNivel();

    _pulseController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);

    _backgroundAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _pulseController.dispose();
    _backgroundAnimationController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  /// Sistema de audio con **Regulación Sensorial (TEA)**.
  ///
  /// Ajusta los volúmenes para evitar sobresaltos:
  /// * **Error (Wrong):** 5% volumen.
  /// * **Éxito (Correct):** 10% volumen.
  Future<void> _playSound(String soundFile) async {
    if (soundFile == 'correct.mp3' || soundFile == 'wrong.mp3') {
      await _audioPlayer.stop();
    }

    double volumen = 0.1;

    if (soundFile == 'wrong.mp3') {
      volumen = 0.05;
    } else if (soundFile == 'correct.mp3') {
      volumen = 0.1;
    }

    await _audioPlayer.setVolume(volumen);

    final pathToSound = 'audios/formas/$soundFile';
    await _audioPlayer.play(AssetSource(pathToSound),
        mode: PlayerMode.lowLatency);
  }

  void _generarNuevoNivel() {
    setState(() {
      final random = Random();
      formaObjetivo = FormaTipo.values[random.nextInt(FormaTipo.values.length)];
      opcionesArrastrables = List<FormaTipo>.from(FormaTipo.values)..shuffle();
      _acierto = false;
    });
  }

  void _onAcierto() async {
    _playSound('correct.mp3');
    setState(() {
      _acierto = true;
      _score++;
      preguntasContestadas++;
    });
    _confettiController.play();

    if (preguntasContestadas < totalPreguntas) {
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) _generarNuevoNivel();
      });
    } else {
      await ProgressService.addVictory('formas_count');
    }
  }

  void _reiniciarJuego() {
    setState(() {
      preguntasContestadas = 0;
      _score = 0;
      _generarNuevoNivel();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Formas',
            style: GoogleFonts.montserrat(
                fontWeight: FontWeight.w700,
                color: Colors.white,
                fontSize: 24)),
        backgroundColor: colorAppBar,
        elevation: 4,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 15.0),
            child: Row(
              children: [
                Icon(Icons.star_rounded,
                    color: coloresFormas[FormaTipo.estrella], size: 28),
                const SizedBox(width: 5),
                Text('$_score',
                    style: GoogleFonts.montserrat(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
              ],
            ),
          )
        ],
      ),
      body: Stack(
        children: [
          // OPTIMIZACIÓN 1: Fondo separado en capas
          AnimatedBuilder(
            animation: _backgroundAnimationController,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFFF0F2F5).withOpacity(
                          1 - (_backgroundAnimationController.value * 0.1)),
                      const Color(0xFFE0E5EC),
                      const Color(0xFFCFD8DC).withOpacity(
                          0.9 + (_backgroundAnimationController.value * 0.1)),
                    ],
                  ),
                ),
              );
            },
          ),

          // Capa 2: Geometría estática (RepaintBoundary)
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _GeometricBackgroundPainter(),
              ),
            ),
          ),

          // Capa 3: Juego
          Center(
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
              numberOfParticles: 30,
              gravity: 0.2,
              colors: coloresFormas.values.toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameView() {
    return Column(
      key: ValueKey(formaObjetivo),
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        FadeInDown(
          child: Text(
            'Arrastra el ${formaObjetivo.nombre}',
            style: GoogleFonts.montserrat(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800]),
          ),
        ),
        _buildDragTarget(),
        _buildDraggableOptions(),
      ],
    );
  }

  Widget _buildDragTarget() {
    return DragTarget<FormaTipo>(
      builder: (context, candidateData, rejectedData) {
        return ScaleTransition(
          scale: Tween<double>(begin: 1.0, end: 1.05).animate(CurvedAnimation(
              parent: _pulseController, curve: Curves.easeInOut)),
          child: Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 8))
              ],
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _acierto
                    ? MaterialShape(
                        key: UniqueKey(),
                        tipo: formaObjetivo,
                        color: coloresFormas[formaObjetivo]!,
                        size: 160)
                    : Opacity(
                        opacity: 0.6,
                        child: Icon(
                            _getIconForShape(formaObjetivo, outlined: true),
                            size: 160,
                            color: Colors.grey[400]),
                      ),
              ),
            ),
          ),
        );
      },
      onWillAccept: (data) => data == formaObjetivo,
      onAccept: (data) => _onAcierto(),
    );
  }

  Widget _buildDraggableOptions() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      constraints: const BoxConstraints(maxWidth: 500),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 15,
        runSpacing: 15,
        children: opcionesArrastrables.map((forma) {
          return Draggable<FormaTipo>(
            data: forma,
            onDragEnd: (details) {
              if (!details.wasAccepted) {
                _playSound('wrong.mp3');
              }
            },
            feedback: Material(
                color: Colors.transparent,
                child: MaterialShape(
                    tipo: forma,
                    color: coloresFormas[forma]!,
                    size: 90,
                    showName: true)),
            childWhenDragging: const SizedBox(width: 100, height: 130),
            child: BounceInUp(
              duration: const Duration(milliseconds: 500),
              child: MaterialShape(
                  tipo: forma,
                  color: coloresFormas[forma]!,
                  size: 80,
                  showName: true),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCompletionView() {
    return Column(
      key: const ValueKey('completion'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ZoomIn(
            child: const Icon(Icons.check_circle_rounded,
                color: Color(0xFF2DCE89), size: 120)),
        const SizedBox(height: 20),
        FadeInUp(
          delay: const Duration(milliseconds: 200),
          child: Text("¡Completado!",
              style: GoogleFonts.montserrat(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800])),
        ),
        const SizedBox(height: 10),
        FadeInUp(
          delay: const Duration(milliseconds: 400),
          child: Text("¡Has identificado todas las formas correctamente!",
              textAlign: TextAlign.center,
              style: GoogleFonts.montserrat(
                  fontSize: 18, color: Colors.grey[600])),
        ),
        const SizedBox(height: 40),
        FadeInUp(
          delay: const Duration(milliseconds: 600),
          child: ElevatedButton(
            onPressed: _reiniciarJuego,
            style: ElevatedButton.styleFrom(
              backgroundColor: coloresFormas[FormaTipo.circulo],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              elevation: 8,
            ),
            child: Text("Jugar de Nuevo",
                style: GoogleFonts.montserrat(
                    fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}

// --- WIDGETS AUXILIARES ---

/// Widget que representa una forma geométrica.
class MaterialShape extends StatelessWidget {
  final FormaTipo tipo;
  final Color color;
  final double size;
  final bool showName;

  const MaterialShape({
    super.key,
    required this.tipo,
    required this.color,
    this.size = 100.0,
    this.showName = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: tipo == FormaTipo.circulo
                ? BoxShape.circle
                : BoxShape.rectangle,
            borderRadius: tipo != FormaTipo.circulo
                ? _getBorderRadiusForShape(tipo, size)
                : null,
            boxShadow: [
              BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5))
            ],
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withOpacity(0.9),
                // Optimización simple para oscurecer el color
                HSLColor.fromColor(color)
                    .withLightness((HSLColor.fromColor(color).lightness - 0.1)
                        .clamp(0.0, 1.0))
                    .toColor(),
              ],
            ),
          ),
          child: Center(
            child: Icon(_getIconForShape(tipo),
                size: size * 0.6, color: Colors.white.withOpacity(0.9)),
          ),
        ),
        if (showName)
          Padding(
            padding: const EdgeInsets.only(top: 10.0),
            child: Text(
              tipo.nombre,
              style: GoogleFonts.montserrat(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700]),
            ),
          ),
      ],
    );
  }

  BorderRadius? _getBorderRadiusForShape(FormaTipo tipo, double size) {
    switch (tipo) {
      case FormaTipo.circulo:
        return null;
      default:
        return BorderRadius.circular(size * 0.15);
    }
  }
}

IconData _getIconForShape(FormaTipo tipo, {bool outlined = false}) {
  if (outlined) {
    switch (tipo) {
      case FormaTipo.circulo:
        return Icons.circle_outlined;
      case FormaTipo.cuadrado:
        return Icons.square_outlined;
      case FormaTipo.triangulo:
        return Icons.change_history_outlined;
      case FormaTipo.estrella:
        return Icons.star_outline_rounded;
      case FormaTipo.corazon:
        return Icons.favorite_border_rounded;
      case FormaTipo.pentagono:
        return Icons.pentagon_outlined;
      case FormaTipo.rombo:
        return Icons.diamond_outlined;
    }
  } else {
    switch (tipo) {
      case FormaTipo.circulo:
        return Icons.circle;
      case FormaTipo.cuadrado:
        return Icons.square;
      case FormaTipo.triangulo:
        return Icons.change_history;
      case FormaTipo.estrella:
        return Icons.star;
      case FormaTipo.corazon:
        return Icons.favorite;
      case FormaTipo.pentagono:
        return Icons.pentagon;
      case FormaTipo.rombo:
        return Icons.diamond;
    }
  }
}

// OPTIMIZACIÓN 2: Paint Objects Reutilizables
class _GeometricBackgroundPainter extends CustomPainter {
  // Creamos los objetos Paint una sola vez
  final Paint _linePaint = Paint()
    ..color = Colors.grey.withOpacity(0.1)
    ..strokeWidth = 1;

  final Paint _dotPaint = Paint()..color = Colors.grey.withOpacity(0.1);

  @override
  void paint(Canvas canvas, Size size) {
    const double spacing = 40.0;

    // Líneas diagonales
    for (double i = 0; i < size.width + size.height; i += spacing) {
      canvas.drawLine(Offset(i, 0), Offset(0, i), _linePaint);
    }
    for (double i = -size.height; i < size.width; i += spacing) {
      canvas.drawLine(
          Offset(i, size.height), Offset(size.width, i), _linePaint);
    }

    // Puntos aleatorios (fijos con semilla)
    final Random random = Random(0); // Semilla fija para que no bailen
    for (int i = 0; i < 50; i++) {
      final double x = random.nextDouble() * size.width;
      final double y = random.nextDouble() * size.height;
      canvas.drawCircle(Offset(x, y), 1.5, _dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
