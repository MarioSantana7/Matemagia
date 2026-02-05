import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';

// Importa tus páginas de juegos
import 'suma_page.dart';
import 'resta_page.dart';
import 'multiplicacion_page.dart';
import 'division_page.dart';
import 'results_page.dart';

/// Enumeración que define los niveles de complejidad disponibles para las operaciones.
///
/// Se utiliza para configurar los algoritmos de generación de números
/// en cada minijuego (ej. rangos numéricos más amplios en nivel difícil).
enum Difficulty { facil, normal, dificil }

/// Pantalla de Menú Principal para el módulo de "Operaciones Matemáticas".
///
/// Actúa como un distribuidor de navegación (Hub). Su responsabilidad es
/// presentar las opciones disponibles (Suma, Resta, Multi, División) y capturar
/// la configuración de dificultad antes de redirigir al usuario.
///
/// ## Características Técnicas:
/// * **Diseño Responsivo:** Implementa [LayoutBuilder] para adaptar la grilla a Tablets y Celulares.
/// * **Configuración Centralizada:** Utiliza una lista estática para definir metadatos y rutas, facilitando la escalabilidad.
class OperacionesPagina extends StatelessWidget {
  final String titulo;
  const OperacionesPagina({super.key, required this.titulo});

  // Configuración maestra de los módulos.
  // Mapea la información visual (título, color, icono) con la lógica de navegación (PageBuilder).
  static final List<Map<String, dynamic>> _operations = [
    {
      'title': 'Suma',
      'imagePath': 'assets/img/sumaamigo.jpeg',
      'icon': Icons.add,
      'color': const Color(0xFF6EC6A4),
      'pageBuilder': (Difficulty diff) => SumaPage(difficulty: diff)
    },
    {
      'title': 'Resta',
      'imagePath': 'assets/img/restaamigo.jpeg',
      'icon': Icons.remove,
      'color': const Color(0xFFF8A77D),
      'pageBuilder': (Difficulty diff) => RestaPage(difficulty: diff)
    },
    {
      'title': 'Multiplicación',
      'imagePath': 'assets/img/multiamigo.jpeg',
      'icon': Icons.close,
      'color': const Color(0xFF75C3E6),
      'pageBuilder': (Difficulty diff) => MultiplicacionPage(difficulty: diff)
    },
    {
      'title': 'División',
      'imagePath': 'assets/img/divideamigo.jpeg',
      'icon': Icons.percent_rounded,
      'color': const Color(0xFFF5D26F),
      'pageBuilder': (Difficulty diff) => DivisionPage(difficulty: diff)
    },
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    // Factor de escala para ajustar tamaños de fuente en dispositivos muy pequeños o muy grandes
    final double scale = (screenWidth / 390).clamp(0.9, 1.5);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F5F1),
      appBar: AppBar(
        title: Text(
          titulo,
          style: GoogleFonts.lexend(
            fontWeight: FontWeight.bold,
            fontSize: 24 * scale,
            color: const Color(0xFF4A4A4A),
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF4A4A4A)),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: _AchievementsButton(),
          ),
        ],
      ),
      // LayoutBuilder permite tomar decisiones de diseño basadas en el espacio disponible en tiempo real
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;

          // Lógica de columnas responsivas (Breakpoints)
          int columns = 2; // Celulares estándar
          if (width >= 1000)
            columns = 4; // PC / Tablet apaisada
          else if (width >= 700) columns = 3; // Tablet vertical

          const double baseItemHeight = 230;
          final double itemWidth = (width - (20 * (columns + 1))) / columns;
          final double childAspectRatio = itemWidth / (baseItemHeight * scale);

          return GridView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: _operations.length,
            physics: const BouncingScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              childAspectRatio: childAspectRatio,
            ),
            itemBuilder: (context, index) {
              final op = _operations[index];
              return FadeIn(
                delay: Duration(milliseconds: 100 * index),
                child: OperationCard(
                  title: op['title'],
                  imagePath: op['imagePath'],
                  icon: op['icon'],
                  color: op['color'],
                  scale: scale,
                  onTap: () {
                    // Inicia el flujo de selección de dificultad
                    _mostrarSeleccionDificultad(
                        context, op['color'], op['pageBuilder']);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// Despliega un Modal Bottom Sheet para la selección de dificultad.
  ///
  /// Este patrón de UX evita la navegación innecesaria a una pantalla intermedia,
  /// permitiendo al usuario configurar el juego desde el mismo menú.
  void _mostrarSeleccionDificultad(
      BuildContext context, Color colorTema, Function(Difficulty) pageBuilder) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Permite que el modal se adapte al contenido
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          padding: const EdgeInsets.all(20),
          // ScrollView previene errores de desbordamiento (Overflow) en pantallas pequeñas apaisadas
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10)),
                ),
                Text(
                  "Elige la dificultad",
                  style: GoogleFonts.lexend(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800),
                ),
                const SizedBox(height: 20),
                _botonDificultad(context, "Fácil", "⭐️", Colors.green.shade100,
                    Colors.green.shade700, Difficulty.facil, pageBuilder),
                const SizedBox(height: 10),
                _botonDificultad(
                    context,
                    "Normal",
                    "⭐️⭐️",
                    Colors.orange.shade100,
                    Colors.orange.shade800,
                    Difficulty.normal,
                    pageBuilder),
                const SizedBox(height: 10),
                _botonDificultad(
                    context,
                    "Difícil",
                    "⭐️⭐️⭐️",
                    Colors.red.shade100,
                    Colors.red.shade700,
                    Difficulty.dificil,
                    pageBuilder),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Widget auxiliar para construir los botones de selección de dificultad.
  Widget _botonDificultad(
      BuildContext context,
      String texto,
      String estrellas,
      Color fondo,
      Color textoColor,
      Difficulty dificultad,
      Function(Difficulty) pageBuilder) {
    return InkWell(
      onTap: () {
        Navigator.pop(context); // Cerrar el modal
        // Navegación con inyección de dependencia (dificultad)
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => pageBuilder(dificultad)),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        decoration: BoxDecoration(
          color: fondo,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(texto,
                style: GoogleFonts.lexend(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: textoColor)),
            Text(estrellas, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

// --- WIDGETS AUXILIARES ---

/// Botón de acceso directo a la pantalla de resultados (Dashboard).
class _AchievementsButton extends StatelessWidget {
  const _AchievementsButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            )
          ]),
      child: IconButton(
        icon: const Icon(Icons.emoji_events, color: Colors.amber, size: 28),
        tooltip: 'Ver mis Victorias',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ResultsPage()),
          );
        },
      ),
    );
  }
}

/// Tarjeta visual que representa una operación matemática.
///
/// Utiliza un diseño de [Material] con bordes redondeados e imágenes cacheadas
/// para un mejor rendimiento de memoria.
class OperationCard extends StatelessWidget {
  final String title;
  final String imagePath;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final double scale;

  const OperationCard({
    super.key,
    required this.title,
    required this.imagePath,
    required this.icon,
    required this.color,
    required this.onTap,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 3,
              child: Container(
                decoration: BoxDecoration(
                  color: color.withOpacity(0.25),
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(26)),
                ),
                child: Padding(
                  padding: EdgeInsets.all(12.0 * scale),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Imagen de portada con caché para optimización
                        Image.asset(
                          imagePath,
                          fit: BoxFit.cover,
                          cacheWidth: 300,
                        ),
                        Positioned(
                          top: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              icon,
                              color: Colors.white,
                              size: 20 * scale,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: 16 * scale, vertical: 12 * scale),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.lexend(
                        fontSize: 20 * scale,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF333333),
                      ),
                    ),
                    SizedBox(height: 6 * scale),
                    // Indicador de color para referencia visual rápida
                    Container(
                      height: 4 * scale,
                      width: 40 * scale,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
