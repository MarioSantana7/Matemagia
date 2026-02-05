import 'package:flutter/material.dart';
import 'dart:async';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';

// 1. IMPORTAR EL SERVICIO
import 'progress_service.dart';

/// Pantalla del juego de Memoria (Encuentra las parejas).
///
/// Este módulo ejercita la memoria visual a corto plazo.
///
/// ## Características Técnicas:
/// * **Animación 3D:** Efecto de volteo de cartas (Flip) implementado con transformaciones matriciales.
/// * **Gestión de Estado:** Controla la lógica de selección, comparación y bloqueo temporal de inputs.
/// * **Elemento Sorpresa:** Incluye una carta especial central como mecánica de gamificación.
class JuegoMemoriaPagina extends StatefulWidget {
  const JuegoMemoriaPagina({super.key});

  @override
  State<JuegoMemoriaPagina> createState() => _JuegoMemoriaPaginaState();
}

class _JuegoMemoriaPaginaState extends State<JuegoMemoriaPagina> {
  late List<_CardItem> _cards;

  // Referencia a la primera carta seleccionada en un turno
  _CardItem? _primeraSeleccion;

  // Bandera para evitar que el usuario toque más cartas mientras se procesa un par
  bool _bloquearToques = false;

  int _paresEncontrados = 0;
  final int _totalPares = 4;
  bool _juegoTerminado = false;

  final ConfettiController _confettiController =
      ConfettiController(duration: const Duration(seconds: 2));
  late AudioPlayer _audioPlayer;

  // Repositorio de imágenes para las cartas
  final List<String> _rutasImagenes = [
    'assets/icons/memoria/cantar.png',
    'assets/icons/memoria/cumpleanos.png',
    'assets/icons/memoria/feliz.png',
    'assets/icons/memoria/hola.png',
    'assets/icons/memoria/relajado.png',
    'assets/icons/memoria/si.png',
    'assets/icons/memoria/comer.png',
    'assets/icons/memoria/enojado.png',
  ];

  final String _luckyCharmImagePath = 'assets/img/suerte.png';

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _audioPlayer.setVolume(0.1);
    _iniciarJuego();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  /// Sistema de audio con **Adaptación Sensorial (TEA)**.
  ///
  /// Ajusta el volumen dinámicamente según el tipo de efecto.
  /// * `flip`/`click`: 2% (Sonido mecánico sutil).
  /// * `match`/`wrong`: 5% (Feedback de acción).
  /// * `win`: 10% (Celebración).
  Future<void> _playSound(String soundFile) async {
    try {
      if (soundFile == 'flip.mp3') await _audioPlayer.stop();

      double volumen = 0.1;

      if (soundFile == 'flip.mp3' || soundFile == 'click.mp3') {
        volumen = 0.02;
      } else if (soundFile == 'match.mp3' || soundFile == 'wrong.mp3') {
        volumen = 0.05;
      } else if (soundFile == 'win.mp3') {
        volumen = 0.1;
      }

      await _audioPlayer.setVolume(volumen);

      final pathToSound = 'audios/cartas/$soundFile';
      await _audioPlayer.play(AssetSource(pathToSound),
          mode: PlayerMode.lowLatency);
    } catch (_) {}
  }

  /// Inicializa o reinicia el tablero de juego.
  ///
  /// Implementa el algoritmo de generación de pares:
  /// 1. Selecciona N imágenes aleatorias del repositorio.
  /// 2. Duplica la selección para formar pares.
  /// 3. Baraja la lista completa (`shuffle`).
  /// 4. Inserta la carta especial en el centro geométrico del GridView.
  void _iniciarJuego() {
    _confettiController.stop();
    setState(() {
      _juegoTerminado = false;
      _paresEncontrados = 0;
      _primeraSeleccion = null;
      _bloquearToques = false;

      // Selección aleatoria de imágenes
      List<String> imagenesParaPares = List.from(_rutasImagenes)..shuffle();
      imagenesParaPares = imagenesParaPares.sublist(0, _totalPares);

      // Duplicación para crear pares
      List<String> listaDoble = [...imagenesParaPares, ...imagenesParaPares];
      listaDoble.shuffle();

      // Mapeo a objetos lógicos
      List<_CardItem> tempCards = List.generate(
        listaDoble.length,
        (index) => _CardItem(
          imagePath: listaDoble[index],
          id: index,
        ),
      );

      // Inserción de carta decorativa central (Posición 4 en grid 3x3)
      if (tempCards.length >= 4) {
        tempCards.insert(
          4,
          _CardItem(
            imagePath: _luckyCharmImagePath,
            id: -1,
            isSpecial: true,
          ),
        );
      }

      _cards = tempCards;
    });
  }

  /// Manejador de la lógica principal del juego.
  ///
  /// Evalúa el estado de las cartas al ser tocadas:
  /// * Si es la primera carta: La voltea y espera.
  /// * Si es la segunda carta: Compara con la primera.
  ///   * Si coinciden: Marca ambas como encontradas y desbloquea el juego.
  ///   * Si no coinciden: Muestra error, espera un tiempo (delay) y las voltea de nuevo.
  void _onCardTap(_CardItem card) {
    if (card.isSpecial ||
        _bloquearToques ||
        card.estaEncontrada ||
        card.estaVolteada ||
        _juegoTerminado) return;

    _playSound('flip.mp3');

    setState(() {
      card.estaVolteada = true;
    });

    if (_primeraSeleccion == null) {
      _primeraSeleccion = card;
    } else {
      _bloquearToques = true; // Bloqueo de interacción
      if (_primeraSeleccion!.imagePath == card.imagePath) {
        // ✅ Son pareja
        _playSound('match.mp3');
        setState(() {
          _primeraSeleccion!.estaEncontrada = true;
          card.estaEncontrada = true;
          _paresEncontrados++;
        });
        _primeraSeleccion = null;
        _bloquearToques = false;

        if (_paresEncontrados == _totalPares) {
          _ganarJuego();
        }
      } else {
        // ❌ No son pareja
        _playSound('wrong.mp3');
        setState(() {
          _primeraSeleccion!.esIncorrecta = true;
          card.esIncorrecta = true;
        });

        // Delay para que el usuario vea el error antes de ocultar las cartas
        Future.delayed(const Duration(milliseconds: 800), () {
          if (!mounted) return;

          setState(() {
            _primeraSeleccion!.estaVolteada = false;
            card.estaVolteada = false;
            _primeraSeleccion!.esIncorrecta = false;
            card.esIncorrecta = false;
            _primeraSeleccion = null;
            _bloquearToques = false;
          });
        });
      }
    }
  }

  void _ganarJuego() async {
    _playSound('win.mp3');
    _confettiController.play();

    setState(() {
      _juegoTerminado = true;
    });

    await ProgressService.addVictory('memoria_count');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text('Memoria Mágica',
            style: GoogleFonts.cinzel(
                fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF2C5364),
                  Color(0xFF203A43),
                  Color(0xFF0F2027)
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 550),
                child:
                    _juegoTerminado ? _buildCompletionView() : _buildGameView(),
              ),
            ),
          ),
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              Colors.green,
              Colors.blue,
              Colors.pink,
              Colors.orange,
              Colors.purple
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGameView() {
    return Column(
      key: const ValueKey('game'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
          child: Text('Parejas: $_paresEncontrados/$_totalPares',
              style: GoogleFonts.cinzel(fontSize: 22, color: Colors.white70)),
        ),
        Flexible(
          child: GridView.builder(
            shrinkWrap: true,
            padding: const EdgeInsets.all(20),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 15,
              crossAxisSpacing: 15,
              childAspectRatio: 0.85,
            ),
            itemCount: _cards.length,
            itemBuilder: (context, index) {
              final card = _cards[index];
              if (card.isSpecial) {
                return FadeInUp(
                  delay: Duration(milliseconds: 50 * index),
                  child: _buildSpecialCard(card),
                );
              } else {
                return FadeInUp(
                  delay: Duration(milliseconds: 50 * index),
                  child: FlipCard(
                    key: ValueKey(card.id),
                    item: card,
                    onTap: () => _onCardTap(card),
                  ),
                );
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSpecialCard(_CardItem card) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2C3E50),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white30, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15.0),
        child: Image.asset(
          card.imagePath,
          fit: BoxFit.contain,
          width: double.infinity,
          height: double.infinity,
          cacheWidth: 150,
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
            child:
                const Icon(Icons.celebration, color: Colors.amber, size: 100)),
        const SizedBox(height: 20),
        FadeInUp(
            child: Text("¡Excelente Memoria!",
                textAlign: TextAlign.center,
                style: GoogleFonts.cinzelDecorative(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white))),
        const SizedBox(height: 40),
        FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.refresh),
              label: Text('Jugar de Nuevo',
                  style: GoogleFonts.cinzel(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              onPressed: () {
                _playSound('click.mp3');
                _iniciarJuego();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              ),
            )),
      ],
    );
  }
}

// --- CLASES DE SOPORTE ---

/// Modelo lógico de una carta en el tablero.
class _CardItem {
  final int id;
  final String imagePath;
  bool estaVolteada = false;
  bool estaEncontrada = false;
  bool esIncorrecta = false;
  final bool isSpecial;

  _CardItem(
      {required this.imagePath, required this.id, this.isSpecial = false});
}

/// Widget que implementa la animación 3D de volteo (Flip).
///
/// Utiliza `Transform` con una matriz de identidad modificada para simular
/// perspectiva y rotación en el eje Y.
class FlipCard extends StatefulWidget {
  final _CardItem item;
  final VoidCallback onTap;
  const FlipCard({super.key, required this.item, required this.onTap});

  @override
  State<FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<FlipCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    if (widget.item.estaVolteada) _controller.value = 1;
  }

  @override
  void didUpdateWidget(covariant FlipCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.item.estaVolteada) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget card = AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final angle = _controller.value * pi;
        final isFront = _controller.value < 0.5;

        // Transformación 3D para el efecto de giro
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001) // Perspectiva
            ..rotateY(angle),
          child: isFront
              ? _buildCardFace(isFront: true)
              : Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..rotateY(pi), // Corregir espejo al reverso
                  child: _buildCardFace(isFront: false),
                ),
        );
      },
    );

    if (widget.item.esIncorrecta) {
      card = ShakeX(duration: const Duration(milliseconds: 500), child: card);
    }

    return GestureDetector(onTap: widget.onTap, child: card);
  }

  Widget _buildCardFace({required bool isFront}) {
    Color cardColor;
    Border? border;

    if (isFront) {
      cardColor = const Color(0xFF2C3E50);
      border = Border.all(color: Colors.white30, width: 2);
    } else {
      cardColor = widget.item.estaEncontrada
          ? const Color(0xFF27AE60).withOpacity(0.7)
          : const Color(0xFFECF0F1);
      if (widget.item.estaEncontrada) {
        border = Border.all(color: Colors.white, width: 3);
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
        border: border,
        boxShadow: [
          if (widget.item.estaEncontrada)
            BoxShadow(
                color: Colors.greenAccent.withOpacity(0.5),
                blurRadius: 15,
                spreadRadius: 2),
          BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4))
        ],
      ),
      child: Center(
        child: isFront
            ? const Icon(Icons.auto_awesome, color: Colors.white, size: 40)
            : ClipRRect(
                borderRadius: BorderRadius.circular(15.0),
                child: Image.asset(
                  widget.item.imagePath,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  cacheWidth: 150,
                ),
              ),
      ),
    );
  }
}
