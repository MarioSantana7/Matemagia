import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'settings_controller.dart';

/// Pantalla de configuración visual "Apariencia".
///
/// Permite al usuario personalizar la estética de la aplicación, incluyendo:
/// * Modo Oscuro/Claro.
/// * Temas predefinidos (Presets).
/// * Selección manual de colores primarios y de acento.
///
/// Utiliza [Provider] para escuchar cambios en [SettingsController] y reconstruirse en tiempo real.
class SettingsThemePage extends StatelessWidget {
  const SettingsThemePage({super.key});

  // Paleta de colores predefinida para la selección rápida
  static const List<Color> _presetPrimary = [
    Colors.deepPurple,
    Colors.blue,
    Colors.teal,
    Colors.orange,
    Colors.pink,
    Colors.red,
    Colors.indigo,
  ];

  static const List<Color> _presetSecondary = [
    Colors.purpleAccent,
    Colors.blueAccent,
    Colors.greenAccent,
    Colors.orangeAccent,
    Colors.pinkAccent,
    Colors.redAccent,
    Colors.cyanAccent,
  ];

  @override
  Widget build(BuildContext context) {
    // Suscripción al estado global: cualquier cambio en el tema reconstruirá esta pantalla.
    final s = context.watch<SettingsController>();

    // Cálculo dinámico de contraste para accesibilidad visual en el AppBar.
    final Color foregroundColor =
        s.primaryColor.computeLuminance() > 0.5 ? Colors.black : Colors.white;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Apariencia'),
        backgroundColor: Colors.transparent,
        foregroundColor: foregroundColor,
        elevation: 0,
        // Gradiente dinámico basado en la selección actual
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                s.primaryColor,
                s.accentColor,
              ],
            ),
          ),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          // --- SECCIÓN 1: MODO OSCURO ---
          Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: SwitchListTile(
              title: const Text('Modo oscuro',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Descansa tu vista con colores oscuros'),
              value: s.darkMode,
              onChanged: s.setDarkMode, // Binding directo al controlador
              secondary: Icon(
                s.darkMode ? Icons.dark_mode : Icons.light_mode,
                color: s.primaryColor,
              ),
              activeColor: s.accentColor,
            ),
          ),

          const SizedBox(height: 25),

          // --- SECCIÓN 2: TEMAS PREDEFINIDOS (Presets) ---
          const _SectionHeader(title: 'Estilos Rápidos'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ThemePresetCard(
                title: 'Clásico',
                primary: Colors.deepPurple,
                accent: Colors.purpleAccent,
                controller: s,
              ),
              ThemePresetCard(
                title: 'Océano',
                primary: Colors.blue,
                accent: Colors.cyanAccent,
                controller: s,
              ),
              ThemePresetCard(
                title: 'Bosque',
                primary: Colors.teal,
                accent: Colors.greenAccent,
                controller: s,
              ),
              ThemePresetCard(
                title: 'Atardecer',
                primary: Colors.orange,
                accent: Colors.deepOrangeAccent,
                controller: s,
              ),
              ThemePresetCard(
                title: 'Candy',
                primary: Colors.pink,
                accent: Colors.pinkAccent,
                controller: s,
              ),
            ],
          ),

          const SizedBox(height: 25),
          const Divider(),
          const SizedBox(height: 10),

          // --- SECCIÓN 3: PERSONALIZACIÓN FINA (Custom Color Picker) ---
          const _SectionHeader(title: 'Color Principal'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 15,
            runSpacing: 10,
            children: _presetPrimary.map((color) {
              return ColorOptionCircle(
                color: color,
                isSelected: s.primaryColor.value == color.value,
                onTap: () => s.setPrimaryColor(color),
              );
            }).toList(),
          ),

          const SizedBox(height: 20),

          const _SectionHeader(title: 'Color de Acento'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 15,
            runSpacing: 10,
            children: _presetSecondary.map((color) {
              return ColorOptionCircle(
                color: color,
                isSelected: s.accentColor.value == color.value,
                onTap: () => s.setAccentColor(color),
              );
            }).toList(),
          ),

          const SizedBox(height: 40),

          // --- BOTÓN RESTAURAR ---
          Center(
            child: TextButton.icon(
              onPressed: () => s.resetSettings(),
              icon: const Icon(Icons.restore_rounded),
              label: const Text('Restablecer valores por defecto'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.grey,
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// --- WIDGETS AUXILIARES ---

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.8),
      ),
    );
  }
}

/// Tarjeta que representa un tema predefinido (Preset).
///
/// Permite aplicar una combinación probada de colores primarios y secundarios
/// con un solo toque.
class ThemePresetCard extends StatelessWidget {
  final String title;
  final Color primary;
  final Color accent;
  final SettingsController controller;

  const ThemePresetCard({
    super.key,
    required this.title,
    required this.primary,
    required this.accent,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    // Determina si este preset está activo comparando valores de color
    final bool isActive = controller.primaryColor.value == primary.value &&
        controller.accentColor.value == accent.value;

    final Color textColor =
        primary.computeLuminance() > 0.5 ? Colors.black87 : Colors.white;

    return GestureDetector(
      onTap: () {
        controller.setPrimaryColor(primary);
        controller.setAccentColor(accent);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 100,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          // Borde indicador de selección activa
          border: isActive ? Border.all(color: Colors.white, width: 2) : null,
          boxShadow: [
            BoxShadow(
              color: primary.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ],
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [primary, accent],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isActive)
              const Icon(Icons.check_circle, color: Colors.white, size: 24)
            else
              Container(height: 24),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Círculo de selección de color individual.
class ColorOptionCircle extends StatelessWidget {
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const ColorOptionCircle({
    super.key,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        // Animación de tamaño al seleccionar
        width: isSelected ? 48 : 40,
        height: isSelected ? 48 : 40,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 6,
              offset: const Offset(0, 2),
            )
          ],
          border: isSelected ? Border.all(color: Colors.white, width: 3) : null,
        ),
        child: isSelected
            ? const Icon(Icons.check, color: Colors.white, size: 20)
            : null,
      ),
    );
  }
}
