import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import 'screens/settings/settings_controller.dart';
import 'screens/home_page.dart';

/// Observador global de rutas de navegación.
///
/// Se utiliza para registrar y monitorear los cambios de pantalla en la pila de navegación.
/// Útil si necesitas detectar cuándo el usuario entra o sale de una vista específica.
final RouteObserver<ModalRoute<void>> routeObserver =
    RouteObserver<ModalRoute<void>>();

/// Punto de entrada principal de la aplicación Matemagia.
///
/// Esta función se encarga de:
/// 1. Inicializar los bindings de Flutter.
/// 2. Configurar la orientación del dispositivo (solo vertical).
/// 3. Inyectar el proveedor de estado global [SettingsController].
/// 4. Ejecutar la aplicación raíz [MyApp].
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Bloqueamos la orientación para que sea solo vertical (Portrait).
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  runApp(
    ChangeNotifierProvider(
      create: (_) => SettingsController(),
      child: const MyApp(),
    ),
  );
}

/// Widget raíz de la aplicación (Root Widget).
///
/// Este widget configura el [MaterialApp] y gestiona la apariencia global
/// basándose en la configuración provista por [SettingsController].
///
/// ## Funcionalidades principales:
/// * **Gestión de Temas:** Alterna entre modo claro y oscuro y aplica colores personalizados.
/// * **Accesibilidad:** Ajusta el [textScaler] según la configuración del usuario.
/// * **Localización:** Configura el idioma español ('es') por defecto.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Usamos Consumer para escuchar cambios en la configuración (Tema, tamaño fuente, etc.)
    return Consumer<SettingsController>(
      builder: (context, settings, child) {
        final isDark = settings.darkMode;
        final themeBrightness = isDark ? Brightness.dark : Brightness.light;

        // Definición del esquema de colores basado en la semilla (seedColor)
        final colorScheme = ColorScheme.fromSeed(
          seedColor: settings.primaryColor,
          primary: settings.primaryColor,
          secondary: settings.accentColor,
          brightness: themeBrightness,
        );

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Matemagia',
          navigatorObservers: [
            routeObserver
          ], // Vinculamos el observador global

          // --- Configuración de Idioma ---
          locale: const Locale('es'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('es'),
          ],

          // --- Builder Global (para escalado de texto) ---
          builder: (context, widgetChild) {
            final mediaQuery = MediaQuery.of(context);
            // Sobrescribimos el textScaler globalmente según los ajustes
            return MediaQuery(
              data: mediaQuery.copyWith(
                textScaler: TextScaler.linear(settings.uiScale),
              ),
              child: widgetChild!,
            );
          },

          // --- Configuración del Tema Visual ---
          theme: ThemeData(
            colorScheme: colorScheme,
            brightness: themeBrightness,
            useMaterial3: true,
            // Color de fondo adaptable
            scaffoldBackgroundColor:
                isDark ? const Color(0xFF121212) : colorScheme.surface,

            // Tema de la Barra Superior (AppBar)
            appBarTheme: AppBarTheme(
              backgroundColor: settings.primaryColor,
              foregroundColor: colorScheme.onPrimary,
              elevation: 0,
              iconTheme: IconThemeData(color: colorScheme.onPrimary),
            ),

            // Botones flotantes
            floatingActionButtonTheme: FloatingActionButtonThemeData(
              backgroundColor: settings.accentColor,
              foregroundColor: colorScheme.onSecondary,
            ),

            // Barra de navegación inferior
            bottomNavigationBarTheme: BottomNavigationBarThemeData(
              selectedItemColor: settings.primaryColor,
              unselectedItemColor: isDark ? Colors.grey[400] : Colors.grey[700],
              backgroundColor:
                  isDark ? const Color(0xFF1E1E1E) : colorScheme.surface,
              type: BottomNavigationBarType.fixed,
            ),
          ),

          // Pantalla inicial
          home: const HomePage(),
        );
      },
    );
  }
}
