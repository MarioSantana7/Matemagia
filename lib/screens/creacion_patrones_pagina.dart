import 'package:flutter/material.dart';
import 'dart:math';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';

// IMPORTAR EL SERVICIO
import 'progress_service.dart';

// --- ENUMS Y DATOS ---

/// Identificadores de los elementos que forman los patrones.
enum PatternItem { itemA, itemB, itemC, itemD }

/// Pantalla del juego de Completar Patrones ("Mi Cuaderno de Patrones").
///
/// Este módulo entrena la lógica secuencial y el reconocimiento de patrones.
///
/// ## Características Técnicas:
/// * **Lógica Algorítmica:** Genera secuencias lógicas simples (ABA, AAB) proceduralmente.
/// * **Estética "Sketch":** Simula una interfaz dibujada a mano mediante rotaciones aleatorias y fondos vectoriales.
/// * **Validación de Arrastre:** Utiliza [Draggable] para completar la secuencia.
class CreacionPatronesPagina extends StatefulWidget {
  const CreacionPatronesPagina({super.key});
  @override
  State<CreacionPatronesPagina> createState() => _CreacionPatronesPaginaState();
}

class _CreacionPatronesPaginaState extends State<CreacionPatronesPagina>
    with TickerProviderStateMixin {
  late List<PatternItem> _secuencia;
  late PatternItem _respuestaCorrecta;
  late List<PatternItem> _opciones;
  int _preguntasContestadas = 0;
  final int _totalPreguntas = 5;
  bool _bloquearToques = false;

  late ConfettiController _confettiController;
  late AudioPlayer _audioPlayer;
  int _shakeKey = 0;

  // Configuración visual de los items (Icono + Color)
  final Map<PatternItem, Map<String, dynamic>> _itemData = {
    PatternItem.itemA: {'icon': Icons.star, 'color': const Color(0xFFFFC700)},
    PatternItem.itemB: {
      'icon': Icons.favorite,
      'color': const Color(0xFFF44336)
    },
    PatternItem.itemC: {
      'icon': Icons.square_rounded,
      'color': const Color(0xFF42A5F5)
    },
    PatternItem.itemD: {'icon': Icons.circle, 'color': const Color(0xFF66BB6A)},
  };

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

  /// Sistema de audio con **Regulación Sensorial (TEA)**.
  ///
  /// * **Error:** 5% volumen.
  /// * **Acierto:** 10% volumen.
  Future<void> _playSound(String soundFile) async {
    if (soundFile == 'wrong.mp3') await _audioPlayer.stop();

    double volumen = 0.1;

    if (soundFile == 'wrong.mp3') {
      volumen = 0.05;
    } else if (soundFile == 'correct.mp3') {
      volumen = 0.1;
    }

    await _audioPlayer.setVolume(volumen);

    final pathToSound = 'audios/patrones/$soundFile';
    await _audioPlayer.play(AssetSource(pathToSound),
        mode: PlayerMode.lowLatency);
  }

  /// Algoritmo de generación de patrones.
  ///
  /// Crea una secuencia lógica simple (ej: A-B-A) y determina cuál es el
  /// elemento que falta para completarla. También genera opciones incorrectas
  /// para que el usuario elija.
  void _generarNuevoNivel() {
    setState(() {
      _bloquearToques = false;
      final items = PatternItem.values.toList()..shuffle();

      // Lógica de secuencia: A B A -> ? (Respuesta: B)
      // Se toman los dos primeros items mezclados para crear el patrón base.
      _secuencia = [items[0], items[1], items[0]];
      _respuestaCorrecta = items[1];

      // Generación de opciones (Respuesta correcta + Distractores)
      _opciones = [_respuestaCorrecta];
      while (_opciones.length < 2) {
        PatternItem opcionIncorrecta =
            PatternItem.values[Random().nextInt(PatternItem.values.length)];
        if (!_opciones.contains(opcionIncorrecta)) {
          _opciones.add(opcionIncorrecta);
        }
      }
      _opciones.shuffle();
    });
  }

  void _onAcierto(PatternItem item) async {
    if (_bloquearToques) return;

    _playSound('correct.mp3');

    setState(() {
      _bloquearToques = true;
      _preguntasContestadas++;
    });
    _confettiController.play();

    if (_preguntasContestadas >= _totalPreguntas) {
      await ProgressService.addVictory('patrones_count');
    } else {
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) _generarNuevoNivel();
      });
    }
  }

  void _onFallo() {
    _playSound('wrong.mp3');
    setState(() {
      _shakeKey++; // Incrementa clave para re-disparar animación de Shake
    });
  }

  void _reiniciarJuego() {
    setState(() {
      _preguntasContestadas = 0;
      _generarNuevoNivel();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFD),
      appBar: AppBar(
        title: Text('Mi Cuaderno de Patrones',
            style:
                GoogleFonts.patrickHand(fontSize: 28, color: Colors.grey[800])),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.grey[800]),
      ),
      body: SafeArea(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // OPTIMIZACIÓN: Fondo de cuadrícula aislado con RepaintBoundary
            const Positioned.fill(
                child: RepaintBoundary(child: ScribbleBackground())),

            AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: _preguntasContestadas >= _totalPreguntas
                  ? _buildCompletionView()
                  : _buildGameView(),
            ),

            Align(
              alignment: Alignment.center,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                createParticlePath: (size) {
                  final path = Path();
                  // Dibujo de estrella para el confeti personalizado
                  path.moveTo(size.width * 0.5, 0);
                  path.lineTo(size.width * 0.6, size.height * 0.4);
                  path.lineTo(size.width, size.height * 0.4);
                  path.lineTo(size.width * 0.7, size.height * 0.6);
                  path.lineTo(size.width * 0.8, size.height);
                  path.lineTo(size.width * 0.5, size.height * 0.7);
                  path.lineTo(size.width * 0.2, size.height);
                  path.lineTo(size.width * 0.3, size.height * 0.6);
                  path.lineTo(0, size.height * 0.4);
                  path.lineTo(size.width * 0.4, size.height * 0.4);
                  path.close();
                  return path;
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameView() {
    return Column(
      key: ValueKey<int>(_preguntasContestadas),
      children: [
        _buildProgressBar(),
        const Spacer(),
        FadeInDown(
          child: Text(
            '¿Qué figura sigue?',
            style:
                GoogleFonts.patrickHand(fontSize: 28, color: Colors.grey[800]),
          ),
        ),
        const SizedBox(height: 30),
        _buildSequenceLine(),
        const Spacer(),
        _buildDraggableOptions(),
        const Spacer(),
      ],
    );
  }

  Widget _buildSequenceLine() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ...List.generate(_secuencia.length, (index) {
          final item = _secuencia[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: DoodleShape(item: _itemData[item]!),
          );
        }),
        DragTarget<PatternItem>(
          builder: (context, candidateData, rejectedData) {
            return ShakeX(
              key: ValueKey(_shakeKey),
              duration: const Duration(milliseconds: 500),
              child: Container(
                  width: 80,
                  height: 80,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                      color: Colors.grey[200],
                      border: Border.all(
                        color: Colors.black54,
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(20)),
                  child: candidateData.isNotEmpty
                      ? Bounce(
                          child: DoodleShape(
                              item: _itemData[candidateData.first]!))
                      : Center(
                          child: Icon(
                            Icons.question_mark_rounded,
                            color: Colors.grey[600],
                            size: 50,
                          ),
                        )),
            );
          },
          onWillAccept: (data) => data == _respuestaCorrecta,
          onAccept: (data) {
            _onAcierto(data);
          },
          onLeave: (data) => _onFallo(),
        )
      ],
    );
  }

  Widget _buildDraggableOptions() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: _opciones.map((item) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15.0),
            child: Draggable<PatternItem>(
              data: item,
              onDragEnd: (details) {
                if (!details.wasAccepted) {
                  _playSound('wrong.mp3');
                }
              },
              feedback: Material(
                  color: Colors.transparent,
                  child: DoodleShape(item: _itemData[item]!, size: 80)),
              childWhenDragging: const SizedBox(width: 70, height: 70),
              child: BounceInUp(
                duration: const Duration(milliseconds: 500),
                child: DoodleShape(item: _itemData[item]!),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(_totalPreguntas, (index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Icon(
              index < _preguntasContestadas
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              color: index < _preguntasContestadas
                  ? const Color(0xFF66BB6A)
                  : Colors.grey.withOpacity(0.5),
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
          child: const Icon(Icons.edit_note_rounded,
              color: Color(0xFF42A5F5), size: 120),
        ),
        const SizedBox(height: 20),
        FadeInUp(
          child: Text("¡Listo!",
              style: GoogleFonts.patrickHand(
                  fontSize: 42,
                  color: Colors.grey[800],
                  fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 10),
        FadeInUp(
          delay: const Duration(milliseconds: 200),
          child: Text("Terminaste tu cuaderno de patrones.",
              textAlign: TextAlign.center,
              style: GoogleFonts.patrickHand(
                  fontSize: 22, color: Colors.grey[700])),
        ),
        const SizedBox(height: 40),
        FadeInUp(
          delay: const Duration(milliseconds: 400),
          child: ElevatedButton.icon(
            icon: const Icon(Icons.refresh),
            label: Text("Empezar de Nuevo",
                style: GoogleFonts.patrickHand(
                    fontSize: 20, fontWeight: FontWeight.bold)),
            onPressed: _reiniciarJuego,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.grey[800],
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: BorderSide(color: Colors.grey[400]!, width: 2)),
              elevation: 5,
            ),
          ),
        ),
      ],
    );
  }
}

// --- WIDGETS DE ESTILO ---

/// Widget que representa una figura con estilo "garabato" (Hand-drawn).
///
/// Utiliza una rotación aleatoria leve para simular imperfecciones humanas
/// y dar una estética de cuaderno de dibujo.
class DoodleShape extends StatelessWidget {
  final Map<String, dynamic> item;
  final double size;
  const DoodleShape({super.key, required this.item, this.size = 70.0});

  @override
  Widget build(BuildContext context) {
    // Rotación aleatoria para efecto natural
    return Transform.rotate(
      angle: -0.1 + Random().nextDouble() * 0.2,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: item['color'].withOpacity(0.8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.black54, width: 3),
        ),
        child: Center(
          child: Icon(item['icon'], color: Colors.white, size: size * 0.6),
        ),
      ),
    );
  }
}

/// Fondo de cuaderno con cuadrícula optimizado.
///
/// Utiliza un [CustomPainter] para dibujar las líneas de la cuadrícula en lugar
/// de cargar una imagen pesada de fondo.
class ScribbleBackground extends StatelessWidget {
  const ScribbleBackground({super.key});
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GridPainter(),
      child: Container(),
    );
  }
}

/// Pintor de cuadrícula.
///
/// **Optimización:** Reutiliza una única instancia de `Paint` para dibujar
/// todas las líneas verticales y horizontales.
class _GridPainter extends CustomPainter {
  final Paint _paint = Paint()
    ..color = Colors.grey.withOpacity(0.2)
    ..strokeWidth = 1.0;

  @override
  void paint(Canvas canvas, Size size) {
    const double spacing = 25.0;

    // Líneas Verticales
    for (double i = 0; i < size.width; i += spacing) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), _paint);
    }
    // Líneas Horizontales
    for (double i = 0; i < size.height; i += spacing) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), _paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
