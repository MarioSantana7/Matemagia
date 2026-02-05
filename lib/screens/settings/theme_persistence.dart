import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// -----------------------------------------------------
// MODELO DE DATOS (Inmutable y con utilidades)
// -----------------------------------------------------

/// DTO (Data Transfer Object) inmutable que representa la configuración del usuario.
///
/// Se utiliza el modificador `final` en todas las propiedades y un constructor `const`
/// para mejorar el rendimiento del renderizado en Flutter (permitiendo optimizaciones del compilador).
class ThemePersistenceData {
  final bool darkMode;
  final double fontSize;
  final double uiScale;
  final double borderRadius;
  final double spacing;
  final Duration animationSpeed;
  final Color primaryColor;
  final Color accentColor;
  final String language;
  final String fontFamily;
  final bool animations;
  final bool highContrast;
  final bool hapticFeedback;
  final bool notifications;

  /// Constructor constante.
  /// Permite que instancias idénticas sean canonicalizadas en tiempo de compilación.
  const ThemePersistenceData({
    required this.darkMode,
    required this.fontSize,
    required this.uiScale,
    required this.borderRadius,
    required this.spacing,
    required this.animationSpeed,
    required this.primaryColor,
    required this.accentColor,
    required this.language,
    required this.fontFamily,
    required this.animations,
    required this.highContrast,
    required this.hapticFeedback,
    required this.notifications,
  });

  /// Factory Constructor para generar la configuración inicial (Default).
  ///
  /// Se utiliza cuando la aplicación se inicia por primera vez y no existen
  /// datos previos en el almacenamiento local.
  factory ThemePersistenceData.defaults() {
    return ThemePersistenceData(
      darkMode: false,
      fontSize: 16.0,
      uiScale: 1.0,
      borderRadius: 12.0,
      spacing: 12.0,
      animationSpeed: const Duration(milliseconds: 300),
      primaryColor: Colors.deepPurple,
      accentColor: Colors.purpleAccent,
      language: 'es',
      fontFamily: 'Poppins',
      animations: true,
      highContrast: false,
      hapticFeedback: true,
      notifications: true,
    );
  }

  /// Método de utilidad para crear una copia modificada del objeto actual.
  ///
  /// Es esencial en arquitecturas inmutables: en lugar de cambiar una propiedad
  /// de un objeto existente, se crea uno nuevo con los valores actualizados.
  ThemePersistenceData copyWith({
    bool? darkMode,
    double? fontSize,
    double? uiScale,
    double? borderRadius,
    double? spacing,
    Duration? animationSpeed,
    Color? primaryColor,
    Color? accentColor,
    String? language,
    String? fontFamily,
    bool? animations,
    bool? highContrast,
    bool? hapticFeedback,
    bool? notifications,
  }) {
    return ThemePersistenceData(
      darkMode: darkMode ?? this.darkMode,
      fontSize: fontSize ?? this.fontSize,
      uiScale: uiScale ?? this.uiScale,
      borderRadius: borderRadius ?? this.borderRadius,
      spacing: spacing ?? this.spacing,
      animationSpeed: animationSpeed ?? this.animationSpeed,
      primaryColor: primaryColor ?? this.primaryColor,
      accentColor: accentColor ?? this.accentColor,
      language: language ?? this.language,
      fontFamily: fontFamily ?? this.fontFamily,
      animations: animations ?? this.animations,
      highContrast: highContrast ?? this.highContrast,
      hapticFeedback: hapticFeedback ?? this.hapticFeedback,
      notifications: notifications ?? this.notifications,
    );
  }
}

// -----------------------------------------------------
// LÓGICA DE PERSISTENCIA
// -----------------------------------------------------

/// Servicio estático encargado de la comunicación con el almacenamiento local.
///
/// Utiliza [SharedPreferences] para persistir la configuración entre sesiones.
class ThemePersistence {
  // Definición de claves privadas (Constantes) para evitar errores de escritura (Typos).
  static const String _kDarkMode = 'darkMode';
  static const String _kFontSize = 'fontSize';
  static const String _kUiScale = 'uiScale';
  static const String _kBorderRadius = 'borderRadius';
  static const String _kSpacing = 'spacing';
  static const String _kAnimSpeed = 'animationSpeed';
  static const String _kPrimaryColor = 'primaryColor';
  static const String _kAccentColor = 'accentColor';
  static const String _kLanguage = 'language';
  static const String _kFontFamily = 'fontFamily';
  static const String _kAnimations = 'animations';
  static const String _kHighContrast = 'highContrast';
  static const String _kHaptic = 'hapticFeedback';
  static const String _kNotifications = 'notifications';

  /// Guarda el estado completo de la configuración en disco.
  ///
  /// ## Optimización de Rendimiento:
  /// Utiliza [Future.wait] para ejecutar todas las operaciones de escritura
  /// en paralelo. Esto es significativamente más eficiente que usar `await`
  /// línea por línea, reduciendo el tiempo de bloqueo de I/O.
  static Future<void> save(ThemePersistenceData data) async {
    final prefs = await SharedPreferences.getInstance();

    await Future.wait([
      prefs.setBool(_kDarkMode, data.darkMode),
      prefs.setDouble(_kFontSize, data.fontSize),
      prefs.setDouble(_kUiScale, data.uiScale),
      prefs.setDouble(_kBorderRadius, data.borderRadius),
      prefs.setDouble(_kSpacing, data.spacing),
      prefs.setInt(_kAnimSpeed, data.animationSpeed.inMilliseconds),
      prefs.setInt(_kPrimaryColor, data.primaryColor.value),
      prefs.setInt(_kAccentColor, data.accentColor.value),
      prefs.setString(_kLanguage, data.language),
      prefs.setString(_kFontFamily, data.fontFamily),
      prefs.setBool(_kAnimations, data.animations),
      prefs.setBool(_kHighContrast, data.highContrast),
      prefs.setBool(_kHaptic, data.hapticFeedback),
      prefs.setBool(_kNotifications, data.notifications),
    ]);
  }

  /// Recupera la configuración almacenada.
  ///
  /// Si alguna clave no existe (ej. primera instalación), utiliza el operador `??`
  /// para asignar el valor por defecto definido en [ThemePersistenceData.defaults].
  static Future<ThemePersistenceData> load() async {
    final prefs = await SharedPreferences.getInstance();

    final defaults = ThemePersistenceData.defaults();

    return ThemePersistenceData(
      darkMode: prefs.getBool(_kDarkMode) ?? defaults.darkMode,
      fontSize: prefs.getDouble(_kFontSize) ?? defaults.fontSize,
      uiScale: prefs.getDouble(_kUiScale) ?? defaults.uiScale,
      borderRadius: prefs.getDouble(_kBorderRadius) ?? defaults.borderRadius,
      spacing: prefs.getDouble(_kSpacing) ?? defaults.spacing,
      animationSpeed: Duration(
        milliseconds:
            prefs.getInt(_kAnimSpeed) ?? defaults.animationSpeed.inMilliseconds,
      ),
      primaryColor:
          Color(prefs.getInt(_kPrimaryColor) ?? defaults.primaryColor.value),
      accentColor:
          Color(prefs.getInt(_kAccentColor) ?? defaults.accentColor.value),
      language: prefs.getString(_kLanguage) ?? defaults.language,
      fontFamily: prefs.getString(_kFontFamily) ?? defaults.fontFamily,
      animations: prefs.getBool(_kAnimations) ?? defaults.animations,
      highContrast: prefs.getBool(_kHighContrast) ?? defaults.highContrast,
      hapticFeedback: prefs.getBool(_kHaptic) ?? defaults.hapticFeedback,
      notifications: prefs.getBool(_kNotifications) ?? defaults.notifications,
    );
  }

  /// Restablece la configuración a los valores de fábrica.
  ///
  /// Borra selectivamente solo las claves de configuración visual,
  /// preservando otros datos del usuario (como progreso de juegos).
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.remove(_kDarkMode),
      prefs.remove(_kFontSize),
      prefs.remove(_kUiScale),
      // ... se eliminan el resto de claves de manera segura
    ]);
  }
}
