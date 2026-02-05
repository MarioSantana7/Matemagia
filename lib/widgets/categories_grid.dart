import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
// --- TUS IMPORTACIONES ---
import 'package:flutter_application_1/screens/operaciones_pagina.dart';
import 'package:flutter_application_1/screens/formas_pagina.dart';
import 'package:flutter_application_1/screens/numeros_pagina.dart';
import 'package:flutter_application_1/screens/puzzles_pagina.dart';
import 'package:flutter_application_1/screens/medidas_pagina.dart';
import 'package:flutter_application_1/screens/fracciones_pagina.dart';
import 'category_card.dart';

/// Modelo de datos inmutable que representa una categoría en el menú principal.
///
/// Se utiliza para configurar dinámicamente la [CategoriesGrid].
/// Contiene la información visual (icono, imagen, título) y la lógica de navegación
/// ([pageBuilder]) necesaria para construir la tarjeta correspondiente.
class CategoryItem {
  final String title;
  final String imagePath;
  final IconData icon;
  final Widget Function(BuildContext) pageBuilder;

  const CategoryItem({
    required this.title,
    required this.imagePath,
    required this.icon,
    required this.pageBuilder,
  });
}

/// Widget que renderiza la cuadrícula (Grid) de categorías disponibles en el Home.
///
/// Este componente es responsable de:
/// 1. **Gestión de Menú:** Define la lista estática de módulos de la app.
/// 2. **Adaptabilidad:** Ajusta el tamaño de la grilla según el [scaleFactor].
/// 3. **Navegación Condicional:** Intercepta la navegación para módulos complejos como "Fracciones".
class CategoriesGrid extends StatelessWidget {
  /// Factor de escala global para accesibilidad (tamaño de textos y contenedores).
  final double scaleFactor;

  const CategoriesGrid({super.key, required this.scaleFactor});

  // Configuración centralizada de las categorías del menú.
  // Si se añade un nuevo juego, se debe registrar aquí.
  static final List<CategoryItem> _categories = [
    CategoryItem(
      title: 'Operaciones Básicas',
      imagePath: 'assets/img/suma.jpg',
      icon: Icons.calculate,
      pageBuilder: (_) =>
          const OperacionesPagina(titulo: 'Operaciones Básicas'),
    ),
    CategoryItem(
      title: 'Formas',
      imagePath: 'assets/img/geometria.jpg',
      icon: Icons.interests,
      pageBuilder: (_) => const FormasPagina(),
    ),
    CategoryItem(
      title: 'Números',
      imagePath: 'assets/img/numeros.jpg',
      icon: Icons.onetwothree,
      pageBuilder: (_) => const NumerosPagina(),
    ),
    CategoryItem(
      title: 'Puzzles',
      imagePath: 'assets/img/puzzle.jpg',
      icon: Icons.extension,
      pageBuilder: (_) => const PuzzlesPagina(),
    ),
    CategoryItem(
      title: 'Medidas',
      imagePath: 'assets/img/medidas.jpg',
      icon: Icons.square_foot,
      pageBuilder: (_) => const MedidasPagina(),
    ),
    // NOTA: Para Fracciones, el pageBuilder es un placeholder.
    // La navegación real se maneja en el evento onTap del GridView.
    CategoryItem(
      title: 'Fracciones',
      imagePath: 'assets/img/fracciones.jpg',
      icon: Icons.pie_chart,
      pageBuilder: (_) => const FraccionesPagina(difficulty: Difficulty.facil),
    ),
  ];

  /// Muestra un diálogo modal para seleccionar la dificultad del juego de Fracciones.
  ///
  /// Se invoca cuando el usuario selecciona "Fracciones", interrumpiendo
  /// el flujo normal para inyectar la dependencia [Difficulty] requerida.
  void _mostrarOpcionesFracciones(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF005C97).withOpacity(0.95),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Elige la Dificultad',
            textAlign: TextAlign.center,
            style: GoogleFonts.bubblegumSans(color: Colors.white, fontSize: 28),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDifficultyButton(
                  ctx, 'Fácil', Difficulty.facil, Colors.greenAccent),
              const SizedBox(height: 10),
              _buildDifficultyButton(
                  ctx, 'Normal', Difficulty.normal, Colors.yellowAccent),
              const SizedBox(height: 10),
              _buildDifficultyButton(
                  ctx, 'Difícil', Difficulty.dificil, Colors.redAccent),
            ],
          ),
        );
      },
    );
  }

  /// Construye un botón estilizado para el selector de dificultad.
  Widget _buildDifficultyButton(
      BuildContext context, String text, Difficulty difficulty, Color color) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: BorderSide(color: color, width: 3),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        onPressed: () {
          // Cerramos el diálogo
          Navigator.of(context).pop();
          // Navegamos a la página pasando la dificultad seleccionada
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => FraccionesPagina(difficulty: difficulty),
            ),
          );
        },
        child: Text(
          text,
          style: GoogleFonts.bubblegumSans(
              fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Detección del tema actual para adaptar los colores de las tarjetas
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final Color cardColor =
        isDark ? const Color(0xFF2C2C2C) : const Color(0xFFFFFFFF);
    final Color textColor = isDark ? Colors.white : const Color(0xFF333333);

    return GridView.builder(
      shrinkWrap: true,
      physics:
          const NeverScrollableScrollPhysics(), // El scroll lo maneja el padre
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200 * scaleFactor,
        crossAxisSpacing: 15 * scaleFactor,
        mainAxisSpacing: 15 * scaleFactor,
        childAspectRatio: 1.0,
      ),
      itemCount: _categories.length,
      itemBuilder: (context, index) {
        final category = _categories[index];

        return CategoryCard(
          imagePath: category.imagePath,
          icon: category.icon,
          title: category.title,
          color: cardColor,
          textColor: textColor,
          scaleFactor: scaleFactor,
          onTap: () {
            // --- LÓGICA DE NAVEGACIÓN ESPECIAL ---
            if (category.title == 'Fracciones') {
              // Caso especial: Requiere selección de dificultad
              _mostrarOpcionesFracciones(context);
            } else {
              // Navegación estándar definida en el modelo
              Navigator.push(
                context,
                MaterialPageRoute(builder: category.pageBuilder),
              );
            }
          },
        );
      },
    );
  }
}
