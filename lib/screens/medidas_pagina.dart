import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:animate_do/animate_do.dart';
import 'package:confetti/confetti.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';

import 'progress_service.dart';

// --- MODELOS ---

/// Modelo de datos que representa un objeto a clasificar.
///
/// Contiene propiedades visuales (nombre, imagen, color) y la propiedad clave
/// `type` que define a qué categoría pertenece (longitud, peso, tiempo).
class SortableItem {
  final String name;
  final String imagePath;
  final String type;
  final Color color;

  SortableItem({
    required this.name,
    required this.imagePath,
    required this.type,
    required this.color,
  });
}

/// Modelo de datos para los contenedores de clasificación.
class SortingBin {
  final String name;
  final String imagePath;
  final String type;
  final Color color;
  final Color highlightColor;

  SortingBin({
    required this.name,
    required this.imagePath,
    required this.type,
    required this.color,
    required this.highlightColor,
  });
}

// --- PÁGINA PRINCIPAL ---

/// Pantalla del juego de Clasificación de Medidas.
///
/// Implementa una mecánica de **Categorización**, donde el usuario debe arrastrar
/// objetos a su contenedor correspondiente basándose en su propiedad física.
///
/// ## Características Técnicas:
/// * **Drag & Drop con Validación:** Uso de `DragTarget` para aceptar o rechazar objetos.
/// * **Feedback Multisensorial:** Combina audio, animaciones (Shake) y respuesta háptica (vibración).
class MedidasPagina extends StatefulWidget {
  const MedidasPagina({super.key});

  @override
  State<MedidasPagina> createState() => _MedidasPaginaState();
}

class _MedidasPaginaState extends State<MedidasPagina>
    with TickerProviderStateMixin {
  late ConfettiController _confettiController;
  late List<SortingBin> _bins;
  late List<SortableItem> _allItems;

  // Estado del juego
  List<SortableItem> _unsortedItems = [];
  Map<String, List<SortableItem>> _sortedItemsMap = {};
  SortableItem? _draggedItem;
  String? _hoveringBinType;
  final Map<String, bool> _shakeStates = {};

  late AudioPlayer _audioPlayer;

  int _score = 0;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 1));
    _audioPlayer = AudioPlayer();
    // Inicializar con volumen bajo por seguridad
    _audioPlayer.setVolume(0.1);
    _initializeGame();
  }

  /// Sistema de audio con **Ajuste Sensorial**.
  ///
  /// Gestiona la reproducción de efectos de sonido con volúmenes controlados
  /// para evitar la sobrecarga sensorial en usuarios sensibles.
  Future<void> _playSound(String soundFile) async {
    // Detener sonido previo para evitar solapamiento ruidoso,
    // excepto si es el jingle de victoria que debe sonar completo.
    if (soundFile != 'win_jingle.mp3') await _audioPlayer.stop();

    double volumen = 0.1; // Valor base

    if (soundFile == 'click.mp3') {
      volumen = 0.02;
    } else if (soundFile == 'correct_place.mp3') {
      volumen = 0.05;
    } else if (soundFile == 'wrong.mp3') {
      volumen = 0.05;
    } else if (soundFile == 'win_jingle.mp3') {
      volumen = 0.1;
    }

    await _audioPlayer.setVolume(volumen);

    final pathToSound = 'audios/medidas/$soundFile';
    await _audioPlayer.play(AssetSource(pathToSound),
        mode: PlayerMode.lowLatency);
  }

  void _initializeGame({bool resetScore = true}) {
    if (resetScore) {
      _score = 0;
    }

    // Configuración de las categorías (Contenedores)
    _bins = [
      SortingBin(
          name: 'Longitud',
          imagePath: 'assets/icons/medidas/longitud.png',
          type: 'longitud',
          color: const Color(0xFFC8E6C9),
          highlightColor: const Color(0xFFA5D6A7)),
      SortingBin(
          name: 'Peso',
          imagePath: 'assets/icons/medidas/balanza.png',
          type: 'peso',
          color: const Color(0xFFFFF9C4),
          highlightColor: const Color(0xFFFFF176)),
      SortingBin(
          name: 'Tiempo',
          imagePath: 'assets/icons/medidas/tiempo-pasa.png',
          type: 'tiempo',
          color: const Color(0xFFBBDEFB),
          highlightColor: const Color(0xFF64B5F6)),
    ];

    // Configuración de los objetos a clasificar
    _allItems = [
      SortableItem(
          name: 'Lápiz',
          imagePath: 'assets/icons/medidas/lapiz.png',
          type: 'longitud',
          color: const Color(0xFF81C784)),
      SortableItem(
          name: 'Manzana',
          imagePath: 'assets/icons/medidas/manzana.png',
          type: 'peso',
          color: const Color(0xFFFFEB3B)),
      SortableItem(
          name: 'Libro',
          imagePath: 'assets/icons/medidas/libro.png',
          type: 'longitud',
          color: const Color(0xFF81C784)),
      SortableItem(
          name: 'Recreo',
          imagePath: 'assets/icons/medidas/recreo.png',
          type: 'tiempo',
          color: const Color(0xFF42A5F5)),
      SortableItem(
          name: 'Naranja',
          imagePath: 'assets/icons/medidas/naranja.png',
          type: 'peso',
          color: const Color(0xFFFFEB3B)),
      SortableItem(
          name: 'Siesta',
          imagePath: 'assets/icons/medidas/siesta.png',
          type: 'tiempo',
          color: const Color(0xFF42A5F5)),
      SortableItem(
          name: 'Regla',
          imagePath: 'assets/icons/medidas/regla.png',
          type: 'longitud',
          color: const Color(0xFF81C784)),
      SortableItem(
          name: 'Cama',
          imagePath: 'assets/icons/medidas/cama.png',
          type: 'longitud',
          color: const Color(0xFF81C784)),
      SortableItem(
          name: 'Pesas',
          imagePath: 'assets/icons/medidas/pesas.png',
          type: 'peso',
          color: const Color(0xFFFFEB3B)),
      SortableItem(
          name: 'Sandía',
          imagePath: 'assets/icons/medidas/sandia.png',
          type: 'peso',
          color: const Color(0xFFFFEB3B)),
      SortableItem(
          name: 'Reloj',
          imagePath: 'assets/icons/medidas/reloj.png',
          type: 'tiempo',
          color: const Color(0xFF42A5F5)),
      SortableItem(
          name: 'Calendario',
          imagePath: 'assets/icons/medidas/calendario.png',
          type: 'tiempo',
          color: const Color(0xFF42A5F5)),
    ];

    _shakeStates.clear();
    for (var bin in _bins) {
      _shakeStates[bin.type] = false;
    }

    _allItems.shuffle();
    _unsortedItems = List.from(_allItems);
    _sortedItemsMap = {for (var bin in _bins) bin.type: []};
    setState(() {});
  }

  /// Maneja la lógica cuando un objeto es soltado correctamente en un contenedor.
  void _onItemAccepted(SortableItem item, String binType) {
    _playSound('correct_place.mp3');
    setState(() {
      // Feedback táctil suave para confirmar la acción
      HapticFeedback.lightImpact();
      _sortedItemsMap[binType]!.add(item);
      _unsortedItems.remove(item);
      _draggedItem = null;
      _score += 10;

      // Verificación de fin de juego
      if (_unsortedItems.isEmpty) {
        _playSound('win_jingle.mp3');
        _confettiController.play();

        _guardarVictoria();

        Timer(const Duration(seconds: 2), _showFinalScreen);
      }
    });
  }

  Future<void> _guardarVictoria() async {
    await ProgressService.addVictory('medidas_count');
  }

  /// Activa una animación de sacudida (Shake) en un contenedor.
  ///
  /// Se utiliza como feedback visual negativo cuando el usuario intenta
  /// colocar un objeto incorrecto.
  void _triggerShake(String binType) {
    setState(() => _shakeStates[binType] = true);
    Timer(const Duration(milliseconds: 500), () {
      setState(() => _shakeStates[binType] = false);
    });
  }

  void _showFinalScreen() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ZoomIn(
        child: ZenDialog(
          title: '¡Armonía Perfecta!',
          score: _score,
          emoji: '🧘‍♀️',
          buttonText: 'Jugar de nuevo',
          buttonColor: const Color(0xFFA5D6A7),
          onPressed: () {
            _playSound('click.mp3');
            Navigator.of(context).pop();
            _initializeGame();
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5DC),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF5F5DC),
          iconTheme: const IconThemeData(color: Colors.black),
          title: Text('Clasifica',
              style: GoogleFonts.quicksand(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                  shadows: [
                    Shadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 2,
                        offset: const Offset(0, 2))
                  ])),
          elevation: 0,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 20.0),
              child: Center(
                child: Text('Puntos: $_score',
                    style: GoogleFonts.quicksand(
                        fontSize: 22,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 2,
                              offset: const Offset(0, 2))
                        ])),
              ),
            ),
          ],
        ),
        body: Container(
          color: const Color(0xFFF5F5DC),
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              // OPTIMIZACIÓN 1: RepaintBoundary para aislar la animación del fondo
              // Evita que el fondo zen se redibuje cuando se arrastran elementos encima.
              const RepaintBoundary(
                child: ZenBackground(),
              ),

              Column(
                children: [
                  // Área de Contenedores (Destino)
                  Expanded(
                    flex: 2,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children:
                          _bins.map((bin) => _buildSortingBin(bin)).toList(),
                    ),
                  ),
                  // Área de Objetos (Origen)
                  Expanded(
                    flex: 3,
                    child: _buildUnsortedItemsArea(),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  colors: const [
                    Color(0xFF81C784),
                    Color(0xFFFFEB3B),
                    Color(0xFF42A5F5)
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortingBin(SortingBin bin) {
    final isHovering = _hoveringBinType == bin.type;

    Widget binContent = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: bin.color,
            borderRadius: BorderRadius.circular(50),
            boxShadow: [
              BoxShadow(
                  color: isHovering
                      ? bin.highlightColor.withOpacity(0.7)
                      : Colors.black.withOpacity(0.1),
                  blurRadius: isHovering ? 20 : 10,
                  spreadRadius: isHovering ? 5 : 2,
                  offset: Offset(0, isHovering ? 0 : 5)),
            ],
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              // OPTIMIZACIÓN 2: cacheWidth
              child: Image.asset(bin.imagePath, cacheWidth: 200),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(bin.name,
            style: GoogleFonts.quicksand(
                color: Colors.grey.shade800,
                fontWeight: FontWeight.bold,
                fontSize: 16,
                shadows: [
                  Shadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: 2,
                      offset: const Offset(0, 1))
                ])),
        const SizedBox(height: 5),
        // Miniaturas de objetos ya clasificados
        SizedBox(
          height: 40,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 4,
            runSpacing: 4,
            children: _sortedItemsMap[bin.type]!
                .map((item) => FadeIn(
                      duration: const Duration(milliseconds: 300),
                      child: ItemIcon(item: item, isSorted: true),
                    ))
                .toList(),
          ),
        ),
      ],
    );

    return Expanded(
      child: DragTarget<SortableItem>(
        builder: (context, candidateData, rejectedData) {
          // Animación de Shake si se intenta soltar algo incorrecto
          return _shakeStates[bin.type] ?? false
              ? ShakeX(from: 10, child: binContent)
              : binContent;
        },
        onWillAccept: (item) {
          final isCorrect = item?.type == bin.type;
          if (isCorrect) {
            setState(() => _hoveringBinType = bin.type);
          } else {
            _playSound('wrong.mp3');
            HapticFeedback.heavyImpact(); // Vibración de error
            _triggerShake(bin.type);
          }
          return isCorrect;
        },
        onAccept: (item) => _onItemAccepted(item, bin.type),
        onLeave: (item) => setState(() => _hoveringBinType = null),
      ),
    );
  }

  Widget _buildUnsortedItemsArea() {
    if (_unsortedItems.isEmpty) {
      return Center(
        child: FadeInUp(
          child: Text("¡Fluye con la corriente!",
              style: GoogleFonts.quicksand(
                  fontSize: 28,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.bold)),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(16),
      alignment: Alignment.center,
      child: SingleChildScrollView(
        child: Wrap(
          spacing: 20,
          runSpacing: 20,
          alignment: WrapAlignment.center,
          children: _unsortedItems.map((item) {
            return Draggable<SortableItem>(
              data: item,
              onDragStarted: () => setState(() => _draggedItem = item),
              onDragEnd: (_) => setState(() => _draggedItem = null),
              feedback: Material(
                color: Colors.transparent,
                child: ItemIcon(item: item, isDragging: true),
              ),
              childWhenDragging:
                  Opacity(opacity: 0.3, child: ItemIcon(item: item)),
              child: Opacity(
                  opacity: _draggedItem == item ? 0.0 : 1.0,
                  child: ItemIcon(item: item)),
            );
          }).toList(),
        ),
      ),
    );
  }
}

// --- WIDGET DE ÍTEMS ---
class ItemIcon extends StatelessWidget {
  final SortableItem item;
  final bool isDragging;
  final bool isSorted;

  const ItemIcon({
    super.key,
    required this.item,
    this.isDragging = false,
    this.isSorted = false,
  });

  @override
  Widget build(BuildContext context) {
    double size = isSorted ? 35 : (isDragging ? 85 : 75);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: size,
          height: size,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: item.color.withOpacity(isDragging ? 0.8 : 0.6),
              boxShadow: [
                BoxShadow(
                    color: item.color.withOpacity(0.5),
                    blurRadius: isDragging ? 15 : 8,
                    spreadRadius: isDragging ? 4 : 2,
                    offset: Offset(0, isDragging ? 5 : 2))
              ]),
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(isSorted ? 8.0 : 15.0),
              child: Image.asset(item.imagePath, cacheWidth: 150),
            ),
          ),
        ),
        if (!isSorted) ...[
          const SizedBox(height: 8),
          Text(
            item.name,
            style: GoogleFonts.quicksand(
              fontSize: 14,
              color: Colors.grey.shade800,
              fontWeight: FontWeight.w600,
              shadows: [
                Shadow(
                  blurRadius: 1.0,
                  color: Colors.black.withOpacity(0.2),
                  offset: const Offset(1.0, 1.0),
                ),
              ],
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ]
      ],
    );
  }
}

// --- WIDGET DE DIÁLOGO "ZEN" ---
class ZenDialog extends StatelessWidget {
  final String title;
  final String? emoji;
  final int? score;
  final String buttonText;
  final Color buttonColor;
  final VoidCallback onPressed;

  const ZenDialog({
    super.key,
    required this.title,
    this.emoji,
    this.score,
    required this.buttonText,
    required this.buttonColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
            color: const Color(0xFFF5F5DC).withOpacity(0.95),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: Colors.grey.shade300, width: 2),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  spreadRadius: 5),
            ]),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title,
                textAlign: TextAlign.center,
                style: GoogleFonts.quicksand(
                    fontSize: 28,
                    color: Colors.grey.shade800,
                    fontWeight: FontWeight.bold)),
            if (emoji != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Text(emoji!,
                    style: const TextStyle(fontSize: 60),
                    textAlign: TextAlign.center),
              ),
            if (score != null)
              Text('Puntos: $score',
                  style: GoogleFonts.quicksand(
                      fontSize: 22, color: Colors.grey.shade700)),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: onPressed,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 22),
                decoration: BoxDecoration(
                  color: buttonColor,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                        color: buttonColor.withOpacity(0.5),
                        blurRadius: 10,
                        spreadRadius: 2),
                  ],
                ),
                child: Text(buttonText,
                    style: GoogleFonts.quicksand(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }
}

// --- WIDGET DE FONDO ZEN OPTIMIZADO ---

/// Fondo animado procedimental con ondas suaves.
///
/// Utiliza un `CustomPainter` para dibujar líneas sinusoidales que se mueven
/// lentamente, creando un efecto relajante ("Zen").
class ZenBackground extends StatefulWidget {
  const ZenBackground({super.key});

  @override
  State<ZenBackground> createState() => _ZenBackgroundState();
}

class _ZenBackgroundState extends State<ZenBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          // Pasamos el valor de la animación al Painter
          painter: ZenBackgroundPainter(_controller.value),
          child: Container(),
        );
      },
    );
  }
}

/// Pintor personalizado para el fondo.
///
/// **Optimización:** Reutiliza los objetos `Paint` (`_bgPaint`, `_linePaint`)
/// en lugar de crearlos en cada frame del método `paint`.
class ZenBackgroundPainter extends CustomPainter {
  final double animationValue;

  // OPTIMIZACIÓN 3: Objetos Paint Reutilizables
  // Se instancian una sola vez para mejorar el rendimiento del Garbage Collector.
  final Paint _bgPaint = Paint()..color = const Color(0xFFF5F5DC);
  final Paint _linePaint = Paint()
    ..color = Colors.grey.shade300
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0;

  ZenBackgroundPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    // Fondo base
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), _bgPaint);

    // Dibujo de ondas sinusoidales
    for (int i = 0; i < size.height ~/ 40; i++) {
      final y = (i * 40.0) + (sin(animationValue * 2 * pi + i * 0.5) * 5);
      final path = Path();
      path.moveTo(0, y);
      for (double x = 0; x <= size.width; x += 10) {
        path.lineTo(x, y + sin(x / 50 + animationValue * pi) * 3);
      }
      canvas.drawPath(path, _linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
