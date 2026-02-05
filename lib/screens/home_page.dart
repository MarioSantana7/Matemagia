import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';

import '../widgets/categories_grid.dart';
import 'results_page.dart';
import 'help_page.dart';
import 'settings/settings_page_main.dart';

/// Pantalla principal que actúa como el "Shell" (Contenedor) de navegación.
///
/// Esta clase gestiona la estructura base de la aplicación, manteniendo la barra
/// de navegación inferior y el estado de las diferentes secciones.
///
/// ## Características Técnicas:
/// * **Persistencia de Estado:** Utiliza [IndexedStack] para mantener vivas las instancias de las páginas. Esto evita que los juegos se reinicien al cambiar de pestaña.
/// * **Optimización de Renderizado:** Aísla la [BottomNavigationBar] con un [RepaintBoundary].
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  // Lista estática de las secciones principales.
  // Al ser 'const', Flutter optimiza su instanciación en memoria.
  static const List<Widget> _widgetOptions = <Widget>[
    HomePageContent(),
    ResultsPage(),
    HelpPage(),
    SettingsPageMain(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final Brightness brightness = colorScheme.brightness;
    final Color selectedColor = colorScheme.primary;
    final Color unselectedColor = brightness == Brightness.dark
        ? Colors.grey.shade400
        : Colors.grey.shade600;

    return Scaffold(
      // IndexedStack es vital aquí: Mantiene el estado de los widgets hijos.
      // Si usáramos un simple switch o body: _widgetOptions[_selectedIndex],
      // la página se destruiría y reconstruiría cada vez, perdiendo datos temporales.
      body: IndexedStack(
        index: _selectedIndex,
        children: _widgetOptions,
      ),
      // RepaintBoundary asegura que las animaciones en el 'body' no provoquen
      // que la barra de navegación se vuelva a pintar innecesariamente.
      bottomNavigationBar: RepaintBoundary(
        child: BottomNavigationBar(
          items: <BottomNavigationBarItem>[
            _buildNavItem('assets/icons/home/hogar.svg', 'Inicio',
                unselectedColor, selectedColor),
            _buildNavItem('assets/icons/home/estadisticas.svg', 'Resultados',
                unselectedColor, selectedColor),
            _buildNavItem('assets/icons/home/interrogatorio.svg', 'Ayuda',
                unselectedColor, selectedColor),
            _buildNavItem('assets/icons/home/ajustes.svg', 'Configuración',
                unselectedColor, selectedColor),
          ],
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          selectedItemColor: selectedColor,
          unselectedItemColor: unselectedColor,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal),
        ),
      ),
    );
  }

  /// Método helper para construir ítems de navegación de manera consistente.
  /// Utiliza SVGs para garantizar nitidez en cualquier densidad de píxeles.
  BottomNavigationBarItem _buildNavItem(
      String assetPath, String label, Color unselected, Color selected) {
    return BottomNavigationBarItem(
      icon: SvgPicture.asset(
        assetPath,
        width: 24,
        colorFilter: ColorFilter.mode(unselected, BlendMode.srcIn),
      ),
      activeIcon: SvgPicture.asset(
        assetPath,
        width: 24,
        colorFilter: ColorFilter.mode(selected, BlendMode.srcIn),
      ),
      label: label,
    );
  }
}

// ----------------------
// Contenido de la Página de Inicio
// ----------------------

/// Widget que renderiza el contenido visual de la pestaña "Inicio".
///
/// Implementa un **Diseño Responsivo (Responsive Design)** avanzado mediante [LayoutBuilder].
///
/// ## Lógica Adaptativa:
/// * **Móvil (< 900px):** Diseño vertical (Columna). Header arriba, Grid abajo.
/// * **Tablet/Desktop (> 900px):** Diseño horizontal (Fila). Panel de bienvenida a la izquierda, Grid a la derecha.
class HomePageContent extends StatelessWidget {
  const HomePageContent({super.key});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    // Base de referencia para el escalado de fuentes (iPhone 14 Pro aprox)
    const double baseWidth = 390.0;

    // Limitamos el ancho efectivo para que en tablets el texto no sea gigante
    final double effectiveWidth = screenWidth > 600 ? 600 : screenWidth;
    final double scaleFactor = effectiveWidth / baseWidth;

    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.05,
            vertical: screenHeight * 0.02,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // --- PUNTO DE RUPTURA (BREAKPOINT) PARA PANTALLAS ANCHAS ---
              if (screenWidth > 900) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Columna Izquierda: Bienvenida y Animación
                    Expanded(
                      flex: 4,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 40.0, top: 50.0),
                        child: _HeaderWidget(
                            isWideScreen: true, scaleFactor: scaleFactor),
                      ),
                    ),
                    // Columna Derecha: Menú de Juegos
                    Expanded(
                      flex: 6,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(height: screenHeight * 0.1),
                          CategoriesGrid(scaleFactor: scaleFactor),
                        ],
                      ),
                    ),
                  ],
                );
              }
              // --- DISEÑO ESTÁNDAR PARA MÓVIL ---
              else {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HeaderWidget(
                        isWideScreen: false, scaleFactor: scaleFactor),
                    SizedBox(height: 20 * scaleFactor),
                    CategoriesGrid(scaleFactor: scaleFactor),
                  ],
                );
              }
            },
          ),
        ),
      ),
    );
  }
}

/// Componente de cabecera extraído para modularidad.
///
/// Muestra el saludo y la animación Lottie.
class _HeaderWidget extends StatelessWidget {
  final bool isWideScreen;
  final double scaleFactor;

  const _HeaderWidget({
    required this.isWideScreen,
    required this.scaleFactor,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '¡Hola!',
          style: TextStyle(
            // Uso de clamp para asegurar legibilidad mínima y máxima
            fontSize: (32 * scaleFactor).clamp(28.0, 48.0),
            fontWeight: FontWeight.bold,
            color: colorScheme.primary,
            shadows: [
              Shadow(
                blurRadius: 7.0,
                color: Colors.black.withOpacity(0.25),
                offset: const Offset(3.0, 3.0),
              ),
            ],
          ),
        ),
        SizedBox(height: 8 * scaleFactor),
        Text(
          '¡Vamos a aprender y jugar!',
          style: TextStyle(
            fontSize: (16 * scaleFactor).clamp(14.0, 24.0),
            color: colorScheme.onBackground.withOpacity(0.7),
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: isWideScreen ? 20 : 5 * scaleFactor),
        Center(
          child: Lottie.asset(
            'assets/icons/home/welcome.json',
            // Altura adaptativa según el dispositivo
            height: isWideScreen ? 320 : 180 * scaleFactor,
            fit: BoxFit.contain,
          ),
        ),
      ],
    );
  }
}
