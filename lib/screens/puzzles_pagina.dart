import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_custom_clippers/flutter_custom_clippers.dart';

// Importa tus páginas de juego
import 'juego_memoria_pagina.dart';
import 'creacion_patrones_pagina.dart';
import 'secuencias_puzzle_pagina.dart';
import 'results_page.dart';

/// Pantalla de Menú para el módulo de "Puzzles y Lógica".
///
/// Actúa como un Hub de navegación centralizado para los juegos cognitivos.
///
/// ## Estrategias de UI/UX Implementadas:
/// * **Diseño Atómico:** La interfaz se descompone en widgets reutilizables ([PuzzleGameCard], [_BackgroundDecor]).
/// * **Optimización de Assets:** Implementación de [ResizeImage] para reducir el consumo de RAM en listas con imágenes.
/// * **Transiciones Hero:** Animaciones de contexto compartido entre la lista y el detalle del juego.
class PuzzlesPagina extends StatelessWidget {
  const PuzzlesPagina({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Aventura de Puzzles',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            shadows: [
              Shadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 3))
            ],
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // Botón de acceso directo a estadísticas
          Padding(
            padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
            child: const _AchievementsButton(),
          ),
        ],
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          // 1. CAPA DE FONDO:
          // Renderizado estático (const) para evitar repintados innecesarios
          const _BackgroundDecor(),

          // 2. CAPA DE CONTENIDO (Scrollable):
          SafeArea(
            child: Center(
              // ConstrainedBox asegura que la UI no se deforme en Tablets anchas
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24.0, vertical: 20),
                  children: const [
                    SizedBox(height: 20),

                    // --- TARJETAS DE JUEGO MODULARES ---

                    PuzzleGameCard(
                      titulo: 'Memoria Épica',
                      subtitulo:
                          '¡Desafía tu mente y encuentra todas las parejas ocultas!',
                      imagenAsset: 'assets/img/memoria.jpeg',
                      accentColor: Color(0xFFFDD835),
                      pagina: JuegoMemoriaPagina(),
                      delay: 100, // Animación en cascada
                    ),

                    SizedBox(height: 30),

                    PuzzleGameCard(
                      titulo: 'Maestro de Patrones',
                      subtitulo:
                          'Aprende la lógica y completa las secuencias de formas.',
                      imagenAsset: 'assets/img/otro.jpeg',
                      accentColor: Color(0xFFEF5350),
                      pagina: CreacionPatronesPagina(),
                      delay: 200,
                    ),

                    SizedBox(height: 30),

                    PuzzleGameCard(
                      titulo: 'Historias en Secuencia',
                      subtitulo:
                          'Ordena los eventos para que la narrativa tenga sentido.',
                      imagenAsset: 'assets/img/secuencias.jpeg',
                      accentColor: Color(0xFF4CAF50),
                      pagina: SecuenciasPuzzlePagina(),
                      delay: 300,
                    ),

                    SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- WIDGETS OPTIMIZADOS Y EXTRAÍDOS ---

/// Botón encapsulado para navegar a la pantalla de resultados.
class _AchievementsButton extends StatelessWidget {
  const _AchievementsButton();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ResultsPage()),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.emoji_events, color: Colors.yellowAccent, size: 24),
            SizedBox(width: 6),
            Text(
              'Logros',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

/// Decoración de fondo compleja separada para mejorar la legibilidad del código principal.
///
/// Utiliza [ClipPath] con [OvalBottomBorderClipper] para crear curvas orgánicas
/// sin usar imágenes pesadas.
class _BackgroundDecor extends StatelessWidget {
  const _BackgroundDecor();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Stack(
      children: [
        ClipPath(
          clipper: OvalBottomBorderClipper(),
          child: Container(
            height: size.height * 0.4,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF6A82FB), Color(0xFFFC5C7D)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
        ),
        // Elementos decorativos flotantes (formas geométricas)
        Positioned(
          top: 0,
          right: -50,
          child: Transform.rotate(
            angle: 0.5,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(50),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: -80,
          child: Transform.rotate(
            angle: -0.8,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(70),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Tarjeta de presentación de juego altamente optimizada.
///
/// **Key Feature:** Implementa [ResizeImage] en el [DecorationImage].
/// Esto es crítico: Si la imagen original es 4000x3000px pero se muestra en un cuadro
/// pequeño, ResizeImage la decodifica en memoria a solo 250px de ancho.
/// Esto reduce el uso de memoria de ~40MB a ~200KB por imagen.
class PuzzleGameCard extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final String imagenAsset;
  final Color accentColor;
  final Widget pagina;
  final int delay;

  const PuzzleGameCard({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.imagenAsset,
    required this.accentColor,
    required this.pagina,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return BounceInUp(
      duration: const Duration(milliseconds: 700),
      delay: Duration(milliseconds: delay),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => pagina),
          );
        },
        child: Container(
          height: 220,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: accentColor.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 15),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Contenido de texto y botones
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 60),
                      Text(
                        titulo,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: accentColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        subtitulo,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => pagina),
                                );
                              },
                              icon: const Icon(Icons.play_arrow_rounded,
                                  size: 24),
                              label: const Text('Jugar Ahora'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: accentColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 12),
                                textStyle: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: accentColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Icon(Icons.star_half_rounded,
                                color: accentColor, size: 28),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Imagen flotante con Animación HERO y Optimización de Memoria
              Positioned(
                top: -30,
                right: 20,
                child: Hero(
                  tag: 'game_image_$titulo',
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      image: DecorationImage(
                        // --- PUNTO CRÍTICO DE RENDIMIENTO ---
                        // CacheWidth: 250 fuerza a Flutter a decodificar la imagen pequeña
                        image: ResizeImage(
                          AssetImage(imagenAsset),
                          width: 250,
                        ),
                        fit: BoxFit.cover,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: accentColor.withOpacity(0.4),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
