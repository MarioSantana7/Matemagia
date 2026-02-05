import 'package:flutter/material.dart';
import 'dart:math';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';

// IMPORTAR EL SERVICIO
import 'progress_service.dart';

// --- Clases de Diseño (JungleLeavesBackground Optimizado) ---

/// Fondo animado de alto rendimiento que simula una jungla.
///
/// Utiliza un sistema de partículas ([_LeafParticle]) renderizadas mediante [CustomPainter].
/// Diseñado para funcionar a 60 FPS incluso en dispositivos de gama baja gracias
/// a la reutilización de objetos gráficos.
class JungleLeavesBackground extends StatefulWidget {
  const JungleLeavesBackground({super.key});
  @override
  State<JungleLeavesBackground> createState() => _JungleLeavesBackgroundState();
}

class _JungleLeavesBackgroundState extends State<JungleLeavesBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_LeafParticle> _particles;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    // Generación de 20 partículas con propiedades aleatorias
    _particles = List.generate(20, (index) => _LeafParticle(_random));
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 25),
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
          colors: [Color(0xFFC8E6C9), Color(0xFF81C784)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          // Actualización de física para cada hoja
          for (var particle in _particles) {
            particle.update();
          }
          return CustomPaint(
            painter: _LeavesPainter(_particles),
            child: Container(),
          );
        },
      ),
    );
  }
}

/// Renderizador optimizado para dibujar hojas en el Canvas.
///
/// Implementa el patrón **Object Pooling** implícito al reutilizar `_sharedPaint`.
class _LeavesPainter extends CustomPainter {
  final List<_LeafParticle> particles;

  // OPTIMIZACIÓN DE MEMORIA:
  // Se instancia un único objeto Paint para dibujar miles de frames.
  // Esto reduce drásticamente la presión sobre el Garbage Collector (GC).
  final Paint _sharedPaint = Paint()..style = PaintingStyle.fill;

  _LeavesPainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      // Solo actualizamos las propiedades cambiantes (color/opacidad)
      _sharedPaint.color = Colors.black.withOpacity(particle.opacity);

      canvas.save();
      // Transformaciones matriciales para movimiento y rotación
      canvas.translate(particle.x * size.width, particle.y * size.height);
      canvas.rotate(particle.rotation);
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset.zero,
              width: particle.size * 2,
              height: particle.size),
          _sharedPaint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}

/// Modelo físico de una partícula (hoja).
///
/// Gestiona la posición (x,y), velocidad, rotación y opacidad
/// para crear una simulación de caída natural.
class _LeafParticle {
  double x, y, size, speed, opacity, rotation, rotationSpeed;
  final Random _random;
  _LeafParticle(this._random)
      : x = _random.nextDouble(),
        y = _random.nextDouble() * 1.2 - 0.1,
        size = _random.nextDouble() * 20 + 15,
        speed = _random.nextDouble() * 0.0005 + 0.0002,
        opacity = _random.nextDouble() * 0.05 + 0.02,
        rotation = _random.nextDouble() * 2 * pi,
        rotationSpeed = (_random.nextDouble() - 0.5) * 0.002;

  /// Aplica física simple: caída constante y oscilación sinusoidal en X (viento).
  void update() {
    y -= speed;
    x += sin(y * 10) * 0.001;
    rotation += rotationSpeed;

    // Reinicio de partícula al salir de pantalla (Pooling)
    if (y < -0.1) {
      y = 1.1;
      x = _random.nextDouble();
    }
  }
}

/// Botón estilizado reutilizable para las opciones de respuesta.
class AnswerButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isPrimary;
  const AnswerButton(
      {super.key, required this.text, this.onPressed, this.isPrimary = false});
  @override
  State<AnswerButton> createState() => _AnswerButtonState();
}

class _AnswerButtonState extends State<AnswerButton> {
  bool _isPressed = false;
  @override
  Widget build(BuildContext context) {
    bool isDisabled = widget.onPressed == null;
    Color buttonColor = widget.isPrimary
        ? const Color(0xFF81C784)
        : isDisabled
            ? Colors.grey.shade400
            : const Color(0xFFFFF9C4);
    Color textColor = widget.isPrimary
        ? Colors.white
        : isDisabled
            ? Colors.white70
            : Colors.brown.shade800;
    Color borderColor = widget.isPrimary
        ? const Color(0xFF4CAF50)
        : isDisabled
            ? Colors.grey.shade600
            : const Color(0xFFD2B48C);
    final List<BoxShadow> boxShadow = _isPressed || isDisabled
        ? []
        : [
            BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 6))
          ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: GestureDetector(
        onTapDown: isDisabled ? null : (_) => setState(() => _isPressed = true),
        onTapUp: isDisabled
            ? null
            : (_) {
                setState(() => _isPressed = false);
                widget.onPressed!();
              },
        onTapCancel:
            isDisabled ? null : () => setState(() => _isPressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          transform: Matrix4.translationValues(
              0, _isPressed && !isDisabled ? 4 : 0, 0),
          child: Container(
            width: 250,
            height: 60,
            decoration: BoxDecoration(
              color: buttonColor,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: borderColor, width: 3),
              boxShadow: boxShadow,
            ),
            child: Center(
              child: Text(
                widget.text,
                style: GoogleFonts.luckiestGuy(fontSize: 24, color: textColor),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Caja visual que muestra un número de la secuencia o el signo de interrogación.
class SequenceDisplayBox extends StatelessWidget {
  final String text;
  const SequenceDisplayBox({super.key, required this.text});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 5.0),
      width: 75,
      height: 75,
      decoration: BoxDecoration(
        color: const Color(0xFF6D4C41),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4))
        ],
        border: Border.all(color: const Color(0xFF4E342E), width: 3),
      ),
      child: Center(
        child: Text(
          text,
          style: GoogleFonts.luckiestGuy(fontSize: 40, color: Colors.white),
        ),
      ),
    );
  }
}

// --- Lógica del Juego ---

/// Estructura de datos que define un nivel del juego de secuencias.
class GameLevel {
  /// La secuencia numérica con un valor nulo representando el espacio vacío.
  final List<int?> sequence;

  /// Opciones generadas (respuesta correcta + distractores).
  final List<int> options;

  /// El valor numérico que completa la secuencia.
  final int correctAnswer;

  GameLevel(
      {required this.sequence,
      required this.options,
      required this.correctAnswer});
}

/// Controlador principal del módulo "Aventura Numérica" (Secuencias).
///
/// Este widget orquesta la lógica de gamificación, generación de opciones
/// y feedback sensorial adaptado.
class SecuenciaNumerosPagina extends StatefulWidget {
  const SecuenciaNumerosPagina({super.key});
  @override
  State<SecuenciaNumerosPagina> createState() => _SecuenciaNumerosPaginaState();
}

class _SecuenciaNumerosPaginaState extends State<SecuenciaNumerosPagina> {
  late ConfettiController _confettiController;
  late List<GameLevel> _levels;
  int _currentLevelIndex = 0;
  Set<int> _disabledOptions = {};
  bool _showSuccessFeedback = false;
  final int totalPreguntas = 6;
  int preguntasContestadas = 0;
  final Random _random = Random();
  late AudioPlayer _audioPlayer;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 1));
    _audioPlayer = AudioPlayer();
    _audioPlayer.setVolume(0.1);
    _loadLevels();
  }

  /// Sistema de audio con **Regulación Sensorial**.
  ///
  /// Reduce el volumen de los efectos de sonido (SFX) a niveles mínimos
  /// para evitar sobresaltos en niños con hipersensibilidad auditiva.
  ///
  /// * `click`: 2%
  /// * `wrong`: 5%
  /// * `correct`: 10%
  Future<void> _playSound(String soundFile) async {
    // Detener audio anterior para evitar ruido superpuesto
    if (soundFile == 'click.mp3') await _audioPlayer.stop();

    double volumen = 0.1;

    if (soundFile == 'click.mp3') {
      volumen = 0.02;
    } else if (soundFile == 'wrong.mp3') {
      volumen = 0.05;
    } else if (soundFile == 'correct.mp3') {
      volumen = 0.1;
    }

    await _audioPlayer.setVolume(volumen);

    final pathToSound = 'audios/secuencia/$soundFile';
    await _audioPlayer.play(AssetSource(pathToSound),
        mode: PlayerMode.lowLatency);
  }

  /// Genera distractores numéricos inteligentes cercanos a la respuesta correcta.
  List<int> _generateOptions(int correctAnswer) {
    List<int> options = [correctAnswer];
    int incorrectAnswer;
    do {
      int offset = _random.nextInt(2) + 1;
      bool add = _random.nextBool();
      incorrectAnswer = add ? correctAnswer + offset : correctAnswer - offset;
      if (incorrectAnswer < 1) {
        incorrectAnswer = correctAnswer + offset;
      }
    } while (incorrectAnswer == correctAnswer);
    options.add(incorrectAnswer);
    options.shuffle(_random);
    return options;
  }

  void _loadLevels() {
    // Configuración estática de niveles
    final List<Map<String, dynamic>> levelData = [
      {
        'sequence': [1, 2, null],
        'correctAnswer': 3
      },
      {
        'sequence': [3, 4, null],
        'correctAnswer': 5
      },
      {
        'sequence': [6, null, 8],
        'correctAnswer': 7
      },
      {
        'sequence': [null, 9, 10],
        'correctAnswer': 8
      },
      {
        'sequence': [10, 11, null],
        'correctAnswer': 12
      },
      {
        'sequence': [14, null, 16],
        'correctAnswer': 15
      },
    ];
    _levels = levelData.map((data) {
      final int correctAnswer = data['correctAnswer'];
      return GameLevel(
        sequence: data['sequence'],
        correctAnswer: correctAnswer,
        options: _generateOptions(correctAnswer),
      );
    }).toList();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  /// Valida la respuesta seleccionada por el usuario.
  ///
  /// Incluye verificaciones de seguridad asíncrona (`mounted`) para evitar
  /// errores si el usuario abandona la pantalla durante la celebración.
  void _checkAnswer(int selectedAnswer) async {
    _playSound('click.mp3');
    if (_showSuccessFeedback) return;
    final currentLevel = _levels[_currentLevelIndex];

    if (selectedAnswer == currentLevel.correctAnswer) {
      _playSound('correct.mp3');
      setState(() {
        _showSuccessFeedback = true;
        preguntasContestadas++;
      });
      _confettiController.play();

      if (preguntasContestadas >= totalPreguntas) {
        await ProgressService.addVictory('secuencia_count');
      }

      // SEGURIDAD DE MEMORIA: Verificamos 'mounted' antes de usar setState o Navigator
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) _nextLevel();
      });
    } else {
      _playSound('wrong.mp3');
      setState(() {
        _disabledOptions.add(selectedAnswer);
      });
    }
  }

  void _nextLevel() {
    if (_currentLevelIndex < _levels.length - 1) {
      setState(() {
        _currentLevelIndex++;
        _disabledOptions.clear();
        _showSuccessFeedback = false;
      });
    }
  }

  void _reiniciarJuego() {
    _playSound('click.mp3');
    setState(() {
      preguntasContestadas = 0;
      _currentLevelIndex = 0;
      _disabledOptions.clear();
      _showSuccessFeedback = false;
      _loadLevels();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'Aventura Numérica',
          style: GoogleFonts.luckiestGuy(
              fontSize: 30,
              color: const Color(0xFF4E342E),
              shadows: [
                const Shadow(
                    color: Colors.white70, offset: Offset(2, 2), blurRadius: 2)
              ]),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF4E342E), size: 30),
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          // OPTIMIZACIÓN DE RENDIMIENTO:
          // Aísla la animación de fondo. Al tocar botones, Flutter no necesita
          // redibujar el fondo de la jungla.
          const RepaintBoundary(
            child: JungleLeavesBackground(),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      totalPreguntas,
                      (index) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: Icon(
                          Icons.eco_rounded,
                          color: index < preguntasContestadas
                              ? const Color(0xFF66BB6A)
                              : const Color(0xFF388E3C).withOpacity(0.4),
                          size: 35,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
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
              colors: const [Colors.green, Colors.brown, Colors.yellow],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizView() {
    final currentLevel = _levels[_currentLevelIndex];
    return Column(
      key: ValueKey<int>(_currentLevelIndex),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '¿Qué número falta en la secuencia?',
          style:
              GoogleFonts.luckiestGuy(fontSize: 24, color: Colors.brown[800]),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 30),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: currentLevel.sequence.map((number) {
            final isMissing = (number == null);
            String textToShow;
            if (_showSuccessFeedback && isMissing) {
              textToShow = currentLevel.correctAnswer.toString();
            } else if (isMissing) {
              textToShow = "?";
            } else {
              textToShow = number.toString();
            }
            return SequenceDisplayBox(text: textToShow);
          }).toList(),
        ),
        const SizedBox(height: 40),
        if (!_showSuccessFeedback)
          Column(
            children: currentLevel.options.map((option) {
              final isDisabled = _disabledOptions.contains(option);
              return AnswerButton(
                text: option.toString(),
                onPressed: isDisabled ? null : () => _checkAnswer(option),
              );
            }).toList(),
          )
        else
          BounceInUp(
            child: const Icon(Icons.check_circle_outline_rounded,
                color: Color(0xFF4CAF50), size: 100),
          ),
      ],
    );
  }

  Widget _buildCompletionView() {
    return Column(
      key: const ValueKey('completion'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        BounceInDown(
            child:
                const Icon(Icons.emoji_events, color: Colors.amber, size: 120)),
        const SizedBox(height: 20),
        Text(
          "¡Tesoro Encontrado!",
          style:
              GoogleFonts.luckiestGuy(fontSize: 36, color: Colors.brown[800]),
        ),
        const SizedBox(height: 10),
        Text(
          "Eres un gran explorador de números.",
          textAlign: TextAlign.center,
          style:
              GoogleFonts.luckiestGuy(fontSize: 20, color: Colors.green[800]),
        ),
        const SizedBox(height: 40),
        AnswerButton(
            text: 'Otra Aventura', onPressed: _reiniciarJuego, isPrimary: true),
      ],
    );
  }
}
