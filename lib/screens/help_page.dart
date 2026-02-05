import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import 'settings/settings_controller.dart';

// --- CLASE DE DATOS ---

/// Modelo de datos inmutable para representar un tutorial.
class VideoInfo {
  final String title;
  final String videoAsset;
  final String thumbnailAsset;

  const VideoInfo({
    required this.title,
    required this.videoAsset,
    required this.thumbnailAsset,
  });
}

// --- WIDGET PRINCIPAL ---

/// Pantalla de "Ayuda y Tutoriales".
///
/// Ofrece una biblioteca de videos educativos locales.
///
/// ## Características Técnicas:
/// * **Reproductor Avanzado:** Implementación de [Chewie] sobre [VideoPlayer] para controles profesionales.
/// * **Gestos Personalizados:** Soporte para adelantar/retroceder con doble toque (estilo YouTube).
/// * **Gestión de Recursos:** Carga y descarga dinámica de controladores de video para optimizar RAM.
class HelpPage extends StatefulWidget {
  const HelpPage({super.key});

  @override
  State<HelpPage> createState() => _HelpPageState();
}

// --- ESTADO ---
class _HelpPageState extends State<HelpPage> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;

  // Lista estática de videos disponibles.
  static const List<VideoInfo> _videos = [
    VideoInfo(
      title: 'Tutorial 1: Suma',
      videoAsset: 'assets/videos/suma.mp4',
      thumbnailAsset: 'assets/thumbnails/imgsuma.jpg',
    ),
    VideoInfo(
      title: 'Tutorial 2: Resta',
      videoAsset: 'assets/videos/resta.mp4',
      thumbnailAsset: 'assets/thumbnails/imgresta.jpg',
    ),
    VideoInfo(
      title: 'Tutorial 3: Multiplicación',
      videoAsset: 'assets/videos/multi.mp4',
      thumbnailAsset: 'assets/thumbnails/imgmulti.jpg',
    ),
    VideoInfo(
      title: 'Tutorial 4: División',
      videoAsset: 'assets/videos/dividir.mp4',
      thumbnailAsset: 'assets/thumbnails/imgdividir.jpg',
    ),
    VideoInfo(
      title: 'Tutorial 5: Fracción',
      videoAsset: 'assets/videos/fraccion.mp4',
      thumbnailAsset: 'assets/thumbnails/imgfracci.jpg',
    ),
  ];

  int? _currentlyPlayingIndex;

  // Variables de estado para la animación de feedback "Seek" (+10s)
  Timer? _seekTimer;
  bool _showSeekOverlay = false;
  IconData _seekIcon = Icons.forward_10_rounded;
  String _seekText = '+10s';
  Alignment _seekAlign = Alignment.centerRight;

  @override
  void dispose() {
    // Es crítico restaurar la orientación y liberar controladores al salir
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    _seekTimer?.cancel();
    super.dispose();
  }

  /// Inicializa el reproductor para un video específico.
  ///
  /// Implementa un patrón de "Singleton temporal": Solo permite un video activo
  /// a la vez, eliminando (`dispose`) el anterior antes de cargar el nuevo.
  Future<void> _initializePlayer(int index) async {
    // Liberación proactiva de recursos
    final oldController = _videoPlayerController;
    _videoPlayerController = null;
    await oldController?.dispose();
    _chewieController?.dispose();

    setState(() {
      _currentlyPlayingIndex = null;
    });

    final info = _videos[index];
    _videoPlayerController = VideoPlayerController.asset(info.videoAsset);

    await _videoPlayerController!.initialize();

    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController!,
      autoPlay: true,
      looping: false,
      showControlsOnInitialize: true,
      allowFullScreen: true,
      // Gestión automática de orientación para FullScreen
      deviceOrientationsOnEnterFullScreen: [
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ],
      deviceOrientationsAfterFullScreen: [
        DeviceOrientation.portraitUp,
      ],
      // Personalización de la UI del reproductor
      materialProgressColors: ChewieProgressColors(
        playedColor: Colors.red,
        handleColor: Colors.red,
        backgroundColor: Colors.grey,
        bufferedColor: Colors.grey.withOpacity(0.5),
      ),
    );

    if (mounted) {
      setState(() {
        _currentlyPlayingIndex = index;
      });
    }
  }

  /// Muestra la animación superpuesta de adelantar/retroceder.
  void _triggerSeekAnimation(IconData icon, String text, Alignment align) {
    _seekTimer?.cancel();

    setState(() {
      _showSeekOverlay = true;
      _seekIcon = icon;
      _seekText = text;
      _seekAlign = align;
    });

    _seekTimer = Timer(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _showSeekOverlay = false;
        });
      }
    });
  }

  /// Lógica gestual avanzada: Doble toque para buscar (Seek).
  ///
  /// Divide la pantalla en tres zonas invisibles:
  /// * **Izquierda (< 33%):** Retrocede 10s.
  /// * **Derecha (> 66%):** Adelanta 10s.
  /// * **Centro:** Play/Pause.
  void _handleDoubleTapSeek(
      TapDownDetails details, BoxConstraints constraints) {
    if (_videoPlayerController == null ||
        !_videoPlayerController!.value.isInitialized) {
      return;
    }

    final pos = _videoPlayerController!.value.position;
    final dur = _videoPlayerController!.value.duration;
    const jump = Duration(seconds: 10);

    final width = constraints.maxWidth;
    final dx = details.localPosition.dx;

    // Lógica de zonas
    if (dx < width / 3) {
      final newPos = pos - jump;
      _videoPlayerController!
          .seekTo(newPos < Duration.zero ? Duration.zero : newPos);

      _triggerSeekAnimation(
          Icons.replay_10_rounded, '-10s', Alignment.centerLeft);
    } else if (dx > width * 2 / 3) {
      final newPos = pos + jump;
      _videoPlayerController!.seekTo(newPos > dur ? dur : newPos);

      _triggerSeekAnimation(
          Icons.forward_10_rounded, '+10s', Alignment.centerRight);
    } else {
      if (_videoPlayerController!.value.isPlaying) {
        _videoPlayerController!.pause();
      } else {
        _videoPlayerController!.play();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Provider.of<SettingsController>(context);
    final Color primaryColor = s.primaryColor;
    final Color accentColor = s.accentColor;
    final Color foregroundColor =
        primaryColor.computeLuminance() > 0.5 ? Colors.black : Colors.white;

    final double screenWidth = MediaQuery.of(context).size.width;
    const double baseWidth = 390.0;
    final double effectiveWidth = screenWidth > 600 ? 600 : screenWidth;
    final double scaleFactor = effectiveWidth / baseWidth;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tutoriales de Ayuda'),
        elevation: 0,
        foregroundColor: foregroundColor,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [primaryColor, accentColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: Container(
              child: Column(
                children: [
                  // --- AREA DEL REPRODUCTOR ACTIVO ---
                  if (_chewieController != null)
                    RepaintBoundary(
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return GestureDetector(
                              onDoubleTapDown: (d) =>
                                  _handleDoubleTapSeek(d, constraints),
                              child: Stack(
                                children: [
                                  VideoPlayerStable(
                                    controller: _chewieController!,
                                    index: _currentlyPlayingIndex,
                                  ),
                                  // Overlay de animación Seek
                                  if (_showSeekOverlay)
                                    Align(
                                      alignment: _seekAlign,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 48.0),
                                        child: Container(
                                          padding: const EdgeInsets.all(12.0),
                                          decoration: BoxDecoration(
                                            color:
                                                Colors.black.withOpacity(0.5),
                                            borderRadius:
                                                BorderRadius.circular(16.0),
                                          ),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(_seekIcon,
                                                  color: Colors.white,
                                                  size: 40),
                                              const SizedBox(height: 4),
                                              Text(
                                                _seekText,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                  // --- LISTA DE VIDEOS (GRID) ---
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(12.0),
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 250 * scaleFactor,
                      crossAxisSpacing: 12.0,
                      mainAxisSpacing: 12.0,
                      childAspectRatio: 1.5,
                    ),
                    itemCount: _videos.length,
                    itemBuilder: (context, index) {
                      final video = _videos[index];
                      final isPlaying = _currentlyPlayingIndex == index;

                      return VideoListItem(
                        video: video,
                        isPlaying: isPlaying,
                        primaryColor: primaryColor,
                        onTap: () => _initializePlayer(index),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// --- WIDGETS OPTIMIZADOS ---

class VideoPlayerStable extends StatelessWidget {
  final ChewieController controller;
  final int? index;

  const VideoPlayerStable({
    super.key,
    required this.controller,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Chewie(
      key: ValueKey(index), // Clave para forzar rebuild si cambia el video
      controller: controller,
    );
  }
}

class VideoListItem extends StatelessWidget {
  final VideoInfo video;
  final bool isPlaying;
  final Color primaryColor;
  final VoidCallback onTap;

  const VideoListItem({
    super.key,
    required this.video,
    required this.isPlaying,
    required this.primaryColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 4.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
        side: isPlaying
            ? BorderSide(color: primaryColor, width: 3)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Miniatura con optimización de memoria
            Image.asset(
              video.thumbnailAsset,
              fit: BoxFit.cover,
              cacheWidth: 300,
            ),

            // Gradiente para legibilidad
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.0),
                    Colors.black.withOpacity(0.6)
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),

            Positioned(
              bottom: 8,
              left: 8,
              right: 8,
              child: Text(
                video.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  shadows: [Shadow(blurRadius: 1, color: Colors.black)],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            Center(
              child: Icon(
                isPlaying
                    ? Icons.pause_circle_filled_rounded
                    : Icons.play_circle_fill_rounded,
                color: primaryColor.withOpacity(0.85),
                size: 50,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
