import 'package:flutter/material.dart';
import 'dart:math';
import 'package:google_fonts/google_fonts.dart';
import 'package:confetti/confetti.dart';
import 'package:animate_do/animate_do.dart';
import 'package:audioplayers/audioplayers.dart';

// ASEGÚRATE DE QUE ESTA RUTA SEA CORRECTA EN TU PROYECTO
import 'progress_service.dart';

/// Minijuego de Secuenciación Numérica "Tesoro Marino".
///
/// El objetivo pedagógico es que el niño ordene números (1, 2, 3...) arrastrando
/// objetos marinos hacia sus objetivos correspondientes.
///
/// ## Aspectos Técnicos Clave:
/// * **Mecánica Drag & Drop:** Implementación robusta de [Draggable] y [DragTarget].
/// * **Progresión de Dificultad:** El nivel aumenta dinámicamente la cantidad de números a ordenar.
/// * **Feedback Sensorial:** Respuesta auditiva y visual inmediata para reforzar el aprendizaje positivo.
class RompecabezasDeslizantePagina extends StatefulWidget {
  const RompecabezasDeslizantePagina({super.key});

  @override
  State<RompecabezasDeslizantePagina> createState() =>
      _RompecabezasDeslizantePaginaState();
}

class _RompecabezasDeslizantePaginaState
    extends State<RompecabezasDeslizantePagina> with TickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AudioPlayer _audioPlayer;

  // Repositorio de assets gráficos para los elementos interactivos.
  final List<String> _toys = [
    'assets/icons/num/bot.png',
    'assets/icons/num/camara.png',
    'assets/icons/num/corazon.png',
    'assets/icons/num/escritorio.png',
    'assets/icons/num/fruta.png',
    'assets/icons/num/futbol.png',
    'assets/icons/num/marcador.png',
    'assets/icons/num/regalo.png',
    'assets/icons/num/regaloso.png',
    'assets/icons/num/tren.png',
  ];

  // Estado del juego
  List<int> _shuffledNumbers = [];
  List<int?> _placedToys = [];
  int _currentLevel = 3; // Cantidad inicial de elementos
  int _nextNumberExpected = 1; // El número que el niño debe encontrar
  bool _isGameWon = false;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 4));

    // Inicialización del motor de audio con volumen seguro.
    _audioPlayer = AudioPlayer();
    _audioPlayer.setVolume(0.1);

    _setupLevel();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _audioPlayer.dispose(); // Liberación de recursos de hardware
    super.dispose();
  }

  /// Gestión de Audio con **Adaptación Sensorial (TEA)**.
  ///
  /// Controla el volumen de los efectos de sonido para evitar la sobreestimulación.
  /// Los sonidos de interacción ("burbuja") se reproducen a un 2% de volumen,
  /// funcionando casi como un feedback háptico auditivo.
  Future<void> _playSound(String soundFile) async {
    // Detener audio anterior para limpieza sonora
    await _audioPlayer.stop();

    double volumen = 0.1;

    // Lógica de atenuación según el tipo de estímulo
    if (soundFile == 'bubble_pop.mp3') {
      volumen = 0.02; // Muy bajo
    } else if (soundFile == 'level_complete.mp3') {
      volumen = 0.1; // Moderado
    }

    await _audioPlayer.setVolume(volumen);

    final pathToSound = 'audios/numeros/$soundFile';
    await _audioPlayer.play(AssetSource(pathToSound),
        mode: PlayerMode.lowLatency);
  }

  /// Configura el tablero para el nivel actual.
  ///
  /// Genera una lista de números secuenciales [1..N] y los mezcla aleatoriamente
  /// para crear el desafío cognitivo.
  void _setupLevel() {
    setState(() {
      _nextNumberExpected = 1;
      final numbersForLevel =
          List.generate(_currentLevel, (index) => index + 1);
      _shuffledNumbers = [...numbersForLevel]..shuffle();
      _placedToys = List.generate(_currentLevel, (_) => null);
    });
  }

  /// Manejador del evento "Soltar Objeto".
  ///
  /// Valida si el número soltado es el esperado en la secuencia.
  /// Si es correcto, actualiza el estado y verifica condición de victoria.
  void _onToyPlaced(int toyNumber) {
    if (_isGameWon) return;
    if (toyNumber == _nextNumberExpected) {
      _playSound('bubble_pop.mp3');

      setState(() {
        _shuffledNumbers.remove(toyNumber);
        _placedToys[_nextNumberExpected - 1] = toyNumber;
        _nextNumberExpected++;

        // Verificación de fin de nivel
        if (_placedToys.every((toy) => toy != null)) {
          _levelComplete();
        }
      });
    }
  }

  void _levelComplete() async {
    _playSound('level_complete.mp3');
    _confettiController.play();

    // Lógica de persistencia y progresión
    if (_currentLevel >= _toys.length) {
      // Juego completado totalmente
      await ProgressService.addVictory('numeros_count');

      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) setState(() => _isGameWon = true);
      });
    } else {
      // Avanzar al siguiente nivel (aumenta dificultad)
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _currentLevel++;
            _setupLevel();
          });
        }
      });
    }
  }

  void _resetGame() {
    _playSound('bubble_pop.mp3');
    setState(() {
      _isGameWon = false;
      _currentLevel = 3;
      _setupLevel();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('TESORO MARINO',
            style: GoogleFonts.bubblegumSans(
                fontSize: 42,
                color: const Color(0xFFFFF2D0),
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(
                      color: const Color(0xFF005A7C).withOpacity(0.8),
                      offset: const Offset(2, 2),
                      blurRadius: 4)
                ])),
        backgroundColor: const Color(0xFF0077B6).withOpacity(0.8),
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFFFFF2D0), size: 30),
      ),
      body: Stack(
        alignment: Alignment.center,
        children: [
          // OPTIMIZACIÓN DE RENDIMIENTO:
          // Aísla la animación del océano (calculada matemáticamente) del resto
          // de la UI. Evita redibujar el fondo cuando se arrastran elementos.
          const RepaintBoundary(
            child: OceanBackground(),
          ),

          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: _isGameWon ? _buildWinScreen() : _buildGameContent(),
                ),
              ],
            ),
          ),

          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: -pi / 2,
              gravity: 0.05,
              colors: const [
                Color(0xFF80D8FF),
                Color(0xFF00E5FF),
                Color(0xFFFFE082),
                Color(0xFFB9F6CA),
                Color(0xFFFF8A80),
              ],
              // Configuración de partículas personalizadas para eficiencia
              createParticlePath: (size) {
                final path = Path();
                path.addOval(Rect.fromCircle(center: Offset.zero, radius: 5));
                return path;
              },
              emissionFrequency: 0.03,
              numberOfParticles: 30,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameContent() {
    return Column(
      children: [
        const SizedBox(height: 20),
        _buildBubbleTargets(),
        const SizedBox(height: 20),
        Expanded(
          child: _buildSeaFloor(),
        ),
      ],
    );
  }

  Widget _buildWinScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ZoomIn(
            duration: const Duration(seconds: 1),
            child: Icon(
              Icons.card_giftcard,
              color: const Color(0xFFFFD700),
              size: 120,
              shadows: [
                Shadow(
                    color: Colors.brown.withOpacity(0.8),
                    blurRadius: 25,
                    offset: const Offset(0, 5))
              ],
            ),
          ),
          const SizedBox(height: 30),
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: Text(
              '¡Tesoro Encontrado!',
              textAlign: TextAlign.center,
              style: GoogleFonts.bubblegumSans(
                fontSize: 55,
                color: const Color(0xFFFFF2D0),
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 5,
                      offset: const Offset(2, 2))
                ],
              ),
            ),
          ),
          const SizedBox(height: 60),
          Pulse(
            infinite: true,
            duration: const Duration(milliseconds: 1500),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.scuba_diving,
                  size: 28, color: Color(0xFF005A7C)),
              label: Text('NUEVA BÚSQUEDA',
                  style: GoogleFonts.bubblegumSans(
                      fontSize: 24,
                      color: const Color(0xFF005A7C),
                      fontWeight: FontWeight.bold)),
              onPressed: _resetGame,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFE082),
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                    side: const BorderSide(color: Color(0xFF005A7C), width: 3)),
                elevation: 10,
                shadowColor: Colors.brown.withOpacity(0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Construye los objetivos (burbujas vacías) donde se deben colocar los números.
  ///
  /// Utiliza un diseño visual distintivo (bordes brillantes) para indicar
  /// cuál es el siguiente número esperado, guiando implícitamente al usuario.
  Widget _buildBubbleTargets() {
    return Wrap(
      spacing: 15,
      runSpacing: 15,
      alignment: WrapAlignment.center,
      children: List.generate(_currentLevel, (index) {
        final targetNumber = index + 1;
        final isNextTarget = targetNumber == _nextNumberExpected;
        final placedToyNumber = _placedToys[index];

        Widget targetContent = Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.lightBlue.withOpacity(0.15),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withOpacity(isNextTarget ? 0.9 : 0.4),
              width: isNextTarget ? 4 : 2,
            ),
            boxShadow: [
              if (isNextTarget && !_isGameWon)
                BoxShadow(
                  color: Colors.cyanAccent.withOpacity(0.5),
                  blurRadius: 20,
                  spreadRadius: 2,
                )
            ],
          ),
          child: Center(
            child: placedToyNumber != null
                ? JelloIn(
                    key: ValueKey(placedToyNumber),
                    child: _buildToyItem(placedToyNumber, isDraggable: false))
                : Text(
                    '$targetNumber',
                    style: GoogleFonts.bubblegumSans(
                      fontSize: 50,
                      fontWeight: FontWeight.bold,
                      color: Colors.white.withOpacity(isNextTarget ? 1.0 : 0.6),
                    ),
                  ),
          ),
        );

        return DragTarget<int>(
          builder: (context, candidateData, rejectedData) => targetContent,
          onWillAccept: (data) => data == _nextNumberExpected,
          onAccept: (data) => _onToyPlaced(data),
        );
      }),
    );
  }

  Widget _buildSeaFloor() {
    return Container(
      padding: const EdgeInsets.fromLTRB(25, 20, 25, 10),
      child: SingleChildScrollView(
        child: Wrap(
          spacing: 18,
          runSpacing: 18,
          alignment: WrapAlignment.center,
          children: _shuffledNumbers
              .map((number) => _buildToyItem(number, isDraggable: true))
              .toList(),
        ),
      ),
    );
  }

  /// Construye el ítem jugable (Burbuja con número e imagen).
  ///
  /// Implementa [Draggable] para la interacción.
  /// **Optimización:** Utiliza `cacheWidth` en la imagen para reducir el consumo de RAM.
  Widget _buildToyItem(int number, {required bool isDraggable}) {
    final index = (number - 1) % _toys.length;
    final toyImagePath = _toys[index];
    final itemColor = _getOceanColor(number);

    final itemContent = Container(
      width: 95,
      height: 95,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: itemColor, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            offset: const Offset(0, 5),
            blurRadius: 10,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            // Decodificación eficiente de imagen
            child:
                Image.asset(toyImagePath, fit: BoxFit.contain, cacheWidth: 150),
          ),
          Positioned(
            top: 5,
            left: 5,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                  color: itemColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2)),
              child: Text(
                number.toString(),
                style: GoogleFonts.bubblegumSans(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (!isDraggable) return itemContent;

    return Draggable<int>(
      data: number,
      feedback: Bounce(
        child: Material(
          color: Colors.transparent,
          child: Transform.scale(scale: 1.1, child: itemContent),
        ),
      ),
      childWhenDragging: Container(
        width: 95,
        height: 95,
        decoration: BoxDecoration(
          color: Colors.blueGrey.withOpacity(0.2),
          borderRadius: BorderRadius.circular(25),
        ),
      ),
      child: FadeIn(
        duration: const Duration(milliseconds: 800),
        child: itemContent,
      ),
    );
  }

  Color _getOceanColor(int number) {
    const colors = [
      Color(0xFF00bcd4),
      Color(0xFFff7043),
      Color(0xFF76ff03),
      Color(0xFFffeb3b),
      Color(0xFF40c4ff),
      Color(0xFF00e676),
      Color(0xFFffab40),
      Color(0xFFab47bc),
      Color(0xFF29b6f6),
      Color(0xFFf06292),
    ];
    return colors[number % colors.length];
  }
}

// ---------------------------------------------------------
// CLASES PARA EL FONDO OPTIMIZADO
// ---------------------------------------------------------

/// Fondo animado procedimental "Océano".
///
/// Utiliza `CustomPainter` para dibujar burbujas ascendentes.
/// Al no usar widgets para las burbujas, se logra un rendimiento superior.
class OceanBackground extends StatefulWidget {
  const OceanBackground({super.key});

  @override
  State<OceanBackground> createState() => _OceanBackgroundState();
}

class _OceanBackgroundState extends State<OceanBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _bubbleController;
  late List<_Bubble> _bubbles;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _bubbles = List.generate(30, (index) => _Bubble(_random));
    _bubbleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();
  }

  @override
  void dispose() {
    _bubbleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0077B6), Color(0xFF00B4D8), Color(0xFF90E0EF)],
          stops: [0.0, 0.6, 1.0],
        ),
      ),
      child: AnimatedBuilder(
        animation: _bubbleController,
        builder: (context, child) {
          return CustomPaint(
            painter: _OceanPainter(_bubbles,
                animationValue: _bubbleController.value),
            child: Container(),
          );
        },
      ),
    );
  }
}

class _OceanPainter extends CustomPainter {
  final List<_Bubble> bubbles;
  final double animationValue;

  // Reutilización de Paint para minimizar el Garbage Collection
  final Paint _sharedPaint = Paint()
    ..color = Colors.white.withOpacity(0.3)
    ..style = PaintingStyle.fill;

  _OceanPainter(this.bubbles, {required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    for (var bubble in bubbles) {
      // Interpolación lineal de la posición Y
      double t =
          (animationValue * bubble.speedFactor + bubble.verticalOffset) % 1.0;

      double startY = size.height + 50;
      double endY = -bubble.radius;
      double currentY = startY + (endY - startY) * t;

      canvas.drawCircle(Offset(bubble.initialX * size.width, currentY),
          bubble.radius, _sharedPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _OceanPainter oldDelegate) => true;
}

class _Bubble {
  final double initialX;
  final double radius;
  final double speedFactor;
  final double verticalOffset;

  _Bubble(Random random)
      : initialX = random.nextDouble(),
        radius = random.nextDouble() * 8 + 2,
        speedFactor = 1.0 + random.nextDouble() * 0.5,
        verticalOffset = random.nextDouble();
}
