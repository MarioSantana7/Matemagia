import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'settings_controller.dart';

/// Pantalla de configuración para la "Escala de Interfaz" (Accesibilidad).
///
/// Permite al usuario ajustar globalmente el tamaño de texto y elementos (`textScaler`),
/// crucial para personas con dificultades visuales o que prefieren botones más grandes.
///
/// ## Características Técnicas:
/// * **Vista Previa Aislada:** Utiliza un [MediaQuery] local para simular el cambio de escala en un widget de ejemplo antes de aplicarlo globalmente.
/// * **Control Granular:** Implementa un [Slider] con divisiones específicas (0.8x a 1.5x).
/// * **Reactividad:** Se reconstruye en tiempo real al cambiar el tema (colores).
class SettingsScalePage extends StatelessWidget {
  const SettingsScalePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Suscripción a cambios en la configuración (Patrón Observer vía Provider)
    final s = context.watch<SettingsController>();

    // Extracción de colores del tema actual para coherencia visual
    final Color primary = s.primaryColor;
    final Color accent = s.accentColor;
    final Color foregroundColor =
        primary.computeLuminance() > 0.5 ? Colors.black : Colors.white;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Escala de Interfaz"),
        backgroundColor: Colors.transparent,
        foregroundColor: foregroundColor,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [primary, accent],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const SizedBox(height: 10),
            // --- SECCIÓN 1: VISTA PREVIA (Preview Area) ---
            const Text(
              "Vista Previa",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),

            // Contenedor de simulación.
            // Muestra cómo se verían los elementos UI comunes (Texto, Botón) con la escala seleccionada.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
                border: Border.all(color: Colors.grey.withOpacity(0.2)),
              ),
              // TRUCO TÉCNICO: MediaQuery local.
              // Sobrescribe el 'textScaler' solo para los hijos de este widget,
              // permitiendo previsualizar el cambio sin afectar la AppBar ni el Slider todavía.
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(s.uiScale),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Así se verá el texto",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: primary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Ajusta el tamaño para mejorar la lectura. Esto afectará a los menús, botones y textos de los juegos.",
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text("Botón de Ejemplo"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: foregroundColor,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),

            // --- SECCIÓN 2: CONTROL DESLIZANTE (Slider) ---
            Text(
              "Factor de escala: ${(s.uiScale * 100).toInt()}%",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: primary,
              ),
            ),
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 10),
                  Icon(Icons.text_decrease, color: Colors.grey[600]),
                  Expanded(
                    // Personalización del Slider para que coincida con el color del tema
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: primary,
                        inactiveTrackColor: primary.withOpacity(0.2),
                        thumbColor: accent,
                        overlayColor: accent.withOpacity(0.2),
                        trackHeight: 6.0,
                        thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 12.0),
                      ),
                      child: Slider(
                        value: s.uiScale,
                        min: 0.8, // 80% (Pequeño)
                        max: 1.5, // 150% (Muy Grande)
                        divisions:
                            7, // Pasos discretos para evitar valores raros
                        label: s.uiScaleLabel, // Tooltip flotante
                        onChanged: (v) =>
                            s.setUiScale(v), // Actualización en tiempo real
                      ),
                    ),
                  ),
                  Icon(Icons.text_increase, color: Colors.grey[600]),
                  const SizedBox(width: 10),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Feedback textual descriptivo para guiar al usuario
            Text(
              _getScaleDescription(s.uiScale),
              style: TextStyle(
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),

            const SizedBox(height: 40),

            // Botón de acceso rápido para volver al estándar
            TextButton.icon(
              onPressed: () => s.setUiScale(1.0),
              icon: const Icon(Icons.restore),
              label: const Text("Restablecer a Normal (100%)"),
              style: TextButton.styleFrom(foregroundColor: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  /// Helper para traducir el valor numérico de escala a un texto amigable.
  String _getScaleDescription(double scale) {
    if (scale < 1.0) return "Compacto: Más contenido en pantalla";
    if (scale == 1.0) return "Normal: El tamaño estándar";
    if (scale < 1.3) return "Grande: Más fácil de leer";
    return "Extra Grande: Máxima visibilidad";
  }
}
