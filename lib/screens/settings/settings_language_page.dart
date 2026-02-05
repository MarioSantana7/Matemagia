import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'settings_controller.dart';

/// Pantalla de configuración para la selección de Idioma.
///
/// Actualmente está configurada para soportar **Español (ES)** como idioma principal,
/// pero su arquitectura de UI está diseñada para escalar a múltiples idiomas (i18n)
/// en futuras versiones.
class SettingsLanguagePage extends StatelessWidget {
  const SettingsLanguagePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Suscripción al controlador de configuración para mantener la coherencia del tema visual
    final s = context.watch<SettingsController>();

    final Color primaryColor = s.primaryColor;
    final Color accentColor = s.accentColor;

    // Cálculo de contraste para accesibilidad en el AppBar
    final Color foregroundColor =
        primaryColor.computeLuminance() > 0.5 ? Colors.black : Colors.white;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Idioma'),
        foregroundColor: foregroundColor,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [primaryColor, accentColor],
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        children: [
          const SizedBox(height: 10),

          // Etiqueta de sección visual
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 10),
            child: Text(
              'SELECCIONADO',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary.withOpacity(0.7),
                letterSpacing: 1.2,
              ),
            ),
          ),

          // Tarjeta de Opción de Idioma (Español)
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border:
                  Border.all(color: primaryColor.withOpacity(0.5), width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              // Indicador visual del código de idioma (ISO 639-1)
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  'ES',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: primaryColor,
                  ),
                ),
              ),
              title: const Text(
                'Español',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              subtitle: const Text('Idioma predeterminado'),
              // Check visual de confirmación
              trailing: Icon(
                Icons.check_circle_rounded,
                color: primaryColor,
                size: 28,
              ),
              onTap: () {
                // Placeholder para lógica futura de cambio de idioma
              },
            ),
          ),

          const SizedBox(height: 40),

          // Placeholder visual para indicar escalabilidad futura
          Center(
            child: Column(
              children: [
                Icon(Icons.translate,
                    size: 40, color: Colors.grey.withOpacity(0.3)),
                const SizedBox(height: 10),
                Text(
                  'Más idiomas próximamente...',
                  style: TextStyle(
                    color: Colors.grey.withOpacity(0.6),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
