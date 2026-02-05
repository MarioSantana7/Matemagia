import 'package:flutter/material.dart';

/// Tarjeta visual interactiva que representa una categoría de juego o lección.
///
/// Este componente es una pieza fundamental de la interfaz de usuario (UI).
/// Diseñado con un enfoque en el **rendimiento gráfico** y la **gestión de memoria**.
///
/// ## Optimizaciones implementadas:
/// * **Renderizado Eficiente:** Utiliza [Material] con `clipBehavior` en lugar de `ClipRRect` para reducir el coste de dibujo.
/// * **Gestión de Memoria:** Implementa `cacheWidth` en [Image.asset] para decodificar las imágenes al tamaño exacto de visualización, reduciendo drásticamente el uso de RAM.
/// * **Escalabilidad:** Todos los tamaños (fuentes, radios, iconos) dependen de un [scaleFactor] para adaptarse a la configuración de accesibilidad.
class CategoryCard extends StatelessWidget {
  /// Ruta del asset de imagen de fondo (ej. 'assets/images/sumas.png').
  final String imagePath;

  /// Icono representativo que aparece en la esquina superior.
  final IconData icon;

  /// Título de la categoría que se muestra en la parte inferior.
  final String title;

  /// Color de fondo base (visible si la imagen no carga o tiene transparencias).
  final Color color;

  /// Color del texto y del icono (por defecto negro).
  final Color textColor;

  /// Factor multiplicador para escalar la UI (1.0 es tamaño normal).
  ///
  /// Se usa para ajustar la accesibilidad o el tamaño en pantallas grandes.
  final double scaleFactor;

  /// Función que se ejecuta al tocar la tarjeta.
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.imagePath,
    required this.icon,
    required this.title,
    required this.color,
    this.textColor = Colors.black,
    required this.scaleFactor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Pre-cálculo de valores para evitar multiplicaciones repetitivas durante el renderizado.
    final double borderRadiusValue = 20 * scaleFactor;
    final double iconSizeLarge = 60 * scaleFactor;
    final double iconSizeSmall = 30 * scaleFactor;
    final double paddingValue = 12 * scaleFactor;

    // Clamp asegura que la fuente no sea ni muy diminuta ni excesivamente gigante.
    final double fontSize = (16 * scaleFactor).clamp(14.0, 18.0);

    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(borderRadiusValue),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      // Usamos las propiedades del Material para recortar y manejar el efecto "ripple" eficientemente.
      child: Material(
        color: Colors.transparent, // El color viene del Container de abajo
        borderRadius: BorderRadius.circular(borderRadiusValue),
        clipBehavior: Clip.antiAlias, // Recorte optimizado
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    // --- Renderizado de Imagen Optimizado ---
                    Image.asset(
                      imagePath,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      // Redimensiona la imagen en memoria para ahorrar RAM
                      cacheWidth: (200 * scaleFactor).toInt(),
                      errorBuilder: (context, error, stackTrace) {
                        return Center(
                          child: Icon(
                            icon,
                            size: iconSizeLarge,
                            color: Colors.grey[400],
                          ),
                        );
                      },
                    ),
                    Positioned(
                      top: 10 * scaleFactor,
                      left: 10 * scaleFactor,
                      child: Icon(
                        icon,
                        size: iconSizeSmall,
                        color: textColor.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.all(paddingValue),
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: fontSize,
                    color: textColor,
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
