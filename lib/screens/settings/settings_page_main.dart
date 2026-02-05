import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'settings_controller.dart';
import 'settings_language_page.dart';
import 'settings_theme_page.dart';
import 'settings_scale_page.dart';

// Importación del servicio de persistencia para la funcionalidad de borrado
import '../../screens/progress_service.dart';

/// Pantalla Principal de Configuración.
///
/// Actúa como un menú de navegación hacia las sub-secciones de ajustes
/// (Idioma, Tema, Escala) y proporciona acciones críticas como el borrado de datos.
///
/// ## Características Técnicas:
/// * **Diálogos Modales:** Implementación de [AlertDialog] para confirmaciones destructivas.
/// * **Navegación Jerárquica:** Uso de [Navigator.push] para profundizar en los ajustes.
/// * **Información de la App:** Uso de [AboutListTile] para metadatos del proyecto.
class SettingsPageMain extends StatelessWidget {
  const SettingsPageMain({super.key});

  /// Muestra una alerta de seguridad antes de eliminar el progreso.
  ///
  /// Es vital en UX prevenir acciones destructivas accidentales.
  /// Este método utiliza [showDialog] y espera la confirmación del usuario.
  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('¿Eliminar Progreso?'),
          icon: const Icon(Icons.warning_amber_rounded,
              size: 40, color: Colors.redAccent),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: const Text(
            'Estás a punto de borrar todas las victorias y contadores. \n\nEsta acción no se puede deshacer.',
            style: TextStyle(fontSize: 14),
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.spaceEvenly,
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(), // Cancelar
              child:
                  const Text('Cancelar', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                // 1. Cerrar el diálogo primero (UX: Feedback inmediato)
                Navigator.of(ctx).pop();

                // 2. Ejecutar la operación de borrado en segundo plano
                await ProgressService.resetAllProgress();

                // 3. Mostrar confirmación (Check de 'mounted' por seguridad asíncrona)
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Progreso eliminado correctamente'),
                      backgroundColor: Colors.redAccent,
                      behavior: SnackBarBehavior.floating,
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              icon: const Icon(Icons.delete_forever, size: 20),
              label: const Text('ELIMINAR'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Suscripción al controlador de configuración para actualizar colores
    final s = context.watch<SettingsController>();

    final Color primaryColor = s.primaryColor;
    final Color accentColor = s.accentColor;

    // Cálculo de contraste para el texto del AppBar
    final Color foregroundColor =
        primaryColor.computeLuminance() > 0.5 ? Colors.black : Colors.white;
    final Color iconColor = primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
        foregroundColor: foregroundColor,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[primaryColor, accentColor],
            ),
          ),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        children: [
          const SizedBox(height: 10),

          // --- SECCIÓN GENERAL ---
          const _SectionHeader(title: 'GENERAL'),

          _SettingsTile(
            icon: Icons.language,
            iconColor: iconColor,
            title: 'Idioma',
            subtitle: 'Español', // Placeholder para futura expansión i18n
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsLanguagePage()),
            ),
          ),

          _SettingsTile(
            icon: Icons.color_lens,
            iconColor: iconColor,
            title: 'Apariencia',
            subtitle: 'Tema claro/oscuro, colores',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsThemePage()),
            ),
          ),

          _SettingsTile(
            icon: Icons.aspect_ratio,
            iconColor: iconColor,
            title: 'Escala de Interfaz',
            subtitle: s.uiScaleLabel, // Texto dinámico desde el controlador
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScalePage()),
            ),
          ),

          const Divider(height: 30),

          // --- SECCIÓN DATOS ---
          const _SectionHeader(title: 'DATOS Y ALMACENAMIENTO'),

          _SettingsTile(
            icon: Icons.delete_forever,
            iconColor: Colors.redAccent,
            title: 'Reiniciar Victorias',
            subtitle: 'Pone todos los contadores a cero',
            textColor: Colors.redAccent,
            onTap: () => _showDeleteConfirmation(context),
          ),

          const Divider(height: 30),

          // --- SECCIÓN INFORMACIÓN ---
          const _SectionHeader(title: 'INFORMACIÓN'),

          AboutListTile(
            icon: Icon(Icons.info_outline, color: iconColor),
            applicationName: 'Matemagia',
            applicationVersion: '1.0.0',
            applicationLegalese: '© 2025 U.E.M.G.M',
            applicationIcon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.grey.withOpacity(0.3), blurRadius: 5)
                  ]),
              child: const FlutterLogo(size: 40),
            ),
            aboutBoxChildren: const [
              SizedBox(height: 20),
              Text(
                'Esta aplicación fue diseñada para el aprendizaje interactivo de matemáticas y lógica.',
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              Text(
                'Desarrollado con Flutter 💙',
                style: TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
            child: const Text('Acerca de'),
          ),

          const SizedBox(height: 50),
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary.withOpacity(0.8),
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

/// Elemento de lista reutilizable para las opciones de configuración.
///
/// Encapsula el diseño visual (Icono + Título + Subtítulo + Flecha)
/// para mantener la consistencia en toda la pantalla.
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? textColor;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 24),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color),
      ),
      trailing: const Icon(Icons.arrow_forward_ios_rounded,
          size: 16, color: Colors.grey),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}
