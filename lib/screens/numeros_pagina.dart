import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:google_fonts/google_fonts.dart';
// Asegúrate de que estos archivos existan en tu proyecto
import 'contar_animales_pagina.dart';
import 'secuencia_numeros_pagina.dart';
import 'mayor_menor_pagina.dart';
import 'results_page.dart';

/// Configuración de comportamiento de scroll personalizada.
///
/// Habilita el arrastre con el mouse en entornos de escritorio (Windows/Mac/Linux/Web),
/// ya que por defecto Flutter solo habilita el arrastre táctil en PageView.
class DesktopScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
      };
}

/// Modelo de datos inmutable que representa un capítulo del libro.
///
/// Encapsula toda la información necesaria para renderizar una página de historia:
/// textos, assets gráficos, paleta de colores y la ruta de navegación al minijuego asociado.
class StoryPageInfo {
  final String titulo;
  final String subtitulo;
  final String ilustracionPath;
  final Color colorFondo;
  final Widget pagina;

  const StoryPageInfo({
    required this.titulo,
    required this.subtitulo,
    required this.ilustracionPath,
    required this.colorFondo,
    required this.pagina,
  });
}

/// Pantalla principal del módulo "Aventura de Números" (Libro Interactivo).
///
/// Implementa una interfaz de tipo **Storytelling**, donde el usuario navega
/// linealmente por capítulos que desbloquean desafíos matemáticos.
class NumerosPagina extends StatefulWidget {
  const NumerosPagina({super.key});

  @override
  State<NumerosPagina> createState() => _NumerosPaginaState();
}

class _NumerosPaginaState extends State<NumerosPagina> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Configuración estática de los capítulos.
  // Centraliza el contenido narrativo para facilitar la edición y traducción.
  static final List<StoryPageInfo> _pages = [
    const StoryPageInfo(
      titulo: 'Capítulo 1: Los Animales Amigos',
      subtitulo: 'Vamos a contar cuántos amigos hay en la granja.',
      ilustracionPath: 'assets/img/contar.jpg',
      colorFondo: Color(0xFFFFFBEB),
      pagina: ContarAnimalesPagina(),
    ),
    const StoryPageInfo(
      titulo: 'Capítulo 2: El Camino Mágico',
      subtitulo: 'Sigue la secuencia de números para no perderte.',
      ilustracionPath: 'assets/img/secuencia.jpg',
      colorFondo: Color(0xFFF0FFF0),
      pagina: SecuenciaNumerosPagina(),
    ),
    const StoryPageInfo(
      titulo: 'Capítulo 3: El Gigante Amable',
      subtitulo: 'Ayúdale a encontrar el número más grande de todos.',
      ilustracionPath: 'assets/img/mayor.jpg',
      colorFondo: Color(0xFFE6F7FF),
      pagina: MayorMenorPagina(),
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.brown.shade700,
      body: SafeArea(
        child: Stack(
          children: [
            // 1. EL LIBRO (PageView)
            // ScrollConfiguration inyecta el comportamiento de mouse para PC
            ScrollConfiguration(
              behavior: DesktopScrollBehavior(),
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  return Center(
                    // ConstrainedBox limita el tamaño máximo en pantallas gigantes (TV/Monitor)
                    child: ConstrainedBox(
                      constraints:
                          const BoxConstraints(maxWidth: 1000, maxHeight: 800),
                      child: _StoryPage(info: _pages[index]),
                    ),
                  );
                },
              ),
            ),

            // 2. CONTROLES DE NAVEGACIÓN (Flechas)
            if (_currentPage > 0)
              Positioned(
                left: 20,
                top: 0,
                bottom: 0,
                child: Center(
                  child: IconButton(
                    onPressed: _prevPage,
                    icon: const Icon(Icons.arrow_circle_left_outlined),
                    color: Colors.white.withOpacity(0.8),
                    iconSize: 50,
                    tooltip: 'Anterior',
                  ),
                ),
              ),

            if (_currentPage < _pages.length - 1)
              Positioned(
                right: 20,
                top: 0,
                bottom: 0,
                child: Center(
                  child: IconButton(
                    onPressed: _nextPage,
                    icon: const Icon(Icons.arrow_circle_right_outlined),
                    color: Colors.white.withOpacity(0.8),
                    iconSize: 50,
                    tooltip: 'Siguiente',
                  ),
                ),
              ),

            // 3. BARRA DE HERRAMIENTAS FLOTANTE
            Positioned(
              top: 20,
              left: 20,
              child: _NavButton(
                icon: Icons.arrow_back_rounded,
                text: 'Atrás',
                color: const Color(0xFFD32F2F),
                onTap: () => Navigator.pop(context),
              ),
            ),

            Positioned(
              top: 20,
              right: 20,
              child: _NavButton(
                icon: Icons.emoji_events,
                text: 'Logros',
                color: Colors.amber[700]!,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const ResultsPage()),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- WIDGETS OPTIMIZADOS ---

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final VoidCallback onTap;

  const _NavButton({
    required this.icon,
    required this.text,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(3, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (text == 'Atrás') ...[
              Icon(icon, color: Colors.white, size: 30),
              const SizedBox(width: 8),
            ],
            Text(
              text,
              style: GoogleFonts.nunito(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (text != 'Atrás') ...[
              const SizedBox(width: 8),
              Icon(icon, color: Colors.white, size: 30),
            ],
          ],
        ),
      ),
    );
  }
}

/// Widget que renderiza el contenido de un capítulo individual.
///
/// Implementa **Diseño Adaptativo (Adaptive Layout)**:
/// * **Pantallas Grandes (> 700px):** Muestra el contenido en dos columnas (Imagen izquierda, Texto derecha).
/// * **Pantallas Pequeñas (Móvil):** Cambia a una columna vertical con scroll para asegurar legibilidad.
class _StoryPage extends StatelessWidget {
  final StoryPageInfo info;

  const _StoryPage({required this.info});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: info.colorFondo,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // --- LOGICA DE BREAKPOINT PARA RESPONSIVIDAD ---
          if (constraints.maxWidth > 700) {
            // Diseño de Escritorio / Tablet Apaisada
            return Row(
              children: [
                Expanded(
                  flex: 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.asset(
                      info.ilustracionPath,
                      fit: BoxFit.cover,
                      height: double.infinity,
                      // Optimización de memoria para pantallas grandes
                      cacheWidth: 500,
                    ),
                  ),
                ),
                const SizedBox(width: 30),
                Expanded(
                  flex: 1,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        info.titulo,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.zillaSlab(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.brown.shade800,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        info.subtitulo,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.lato(
                          fontSize: 20,
                          color: Colors.black54,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 40),
                      _PlayButton(pagina: info.pagina),
                    ],
                  ),
                ),
              ],
            );
          } else {
            // --- DISEÑO MÓVIL (Vertical con Scroll) ---
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 250, // Altura fija para la imagen en móvil
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      image: DecorationImage(
                        image: AssetImage(info.ilustracionPath),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    info.titulo,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.zillaSlab(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.brown.shade800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    info.subtitulo,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.lato(
                      fontSize: 16,
                      color: Colors.black54,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 25),
                  _PlayButton(pagina: info.pagina),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  final Widget pagina;

  const _PlayButton({required this.pagina});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () {
        Navigator.push(
            context, MaterialPageRoute(builder: (context) => pagina));
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFD32F2F),
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        elevation: 5,
      ),
      icon: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
      label: Text(
        'Empezar Aventura',
        style: GoogleFonts.nunito(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}
