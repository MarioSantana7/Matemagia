import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Controlador de Estado Global para la configuración de la aplicación.
///
/// Utiliza el patrón **Observer** (a través de [ChangeNotifier]) para notificar
/// a toda la aplicación cuando un ajuste cambia (Tema, Idioma, Escala), provocando
/// una reconstrucción reactiva de la interfaz.
///
/// ## Funcionalidades:
/// * **Gestión de Tema:** Alternancia entre Modo Claro/Oscuro y paletas de colores.
/// * **Accesibilidad:** Control del factor de escala de la UI ([uiScale]).
/// * **Persistencia:** Guarda automáticamente las preferencias en disco usando [SharedPreferences].
class SettingsController with ChangeNotifier {
  // --- CONSTANTES DE CONFIGURACIÓN (DEFAULTS) ---
  static const Color _defaultPrimary = Colors.deepPurple;
  static const Color _defaultAccent = Colors.purpleAccent;
  static const double _defaultScale = 1.0;

  // --- CLAVES DE ALMACENAMIENTO (KEYS) ---
  // Definimos las claves como constantes privadas para evitar errores de escritura (typos)
  // y facilitar el mantenimiento si decidimos cambiar el nombre de una clave en el futuro.
  static const String _kDarkMode = 'is_dark_mode';
  static const String _kPrimaryColor = 'primary_color';
  static const String _kAccentColor = 'accent_color';
  static const String _kUiScale = 'ui_scale';

  // --- ESTADO INTERNO (Private) ---
  ThemeMode _themeMode = ThemeMode.system;
  Color _primaryColor = _defaultPrimary;
  Color _accentColor = _defaultAccent;
  double _uiScale = _defaultScale;

  // --- GETTERS PÚBLICOS ---
  // Exponen el estado de forma segura (solo lectura)

  ThemeMode get themeMode => _themeMode;

  /// Retorna `true` si el modo oscuro está forzado.
  bool get darkMode => ThemeMode.dark == _themeMode;

  Color get primaryColor => _primaryColor;
  Color get accentColor => _accentColor;

  /// Factor de escala global para la accesibilidad visual.
  /// 1.0 es el tamaño estándar.
  double get uiScale => _uiScale;

  /// Helper de UI: Retorna una etiqueta legible humana para el valor de escala actual.
  /// Útil para mostrar en sliders o textos de configuración.
  String get uiScaleLabel {
    if (_uiScale <= 0.9) return 'Pequeña';
    if (_uiScale >= 1.1) return 'Grande';
    return 'Normal';
  }

  // --- CONSTRUCTOR ---
  SettingsController() {
    _loadSettings();
  }

  // --- CARGA DE DATOS (Persistencia) ---

  /// Carga asíncrona de las preferencias guardadas en disco.
  ///
  /// Se llama al instanciar el controlador. Si no existen datos guardados,
  /// se mantienen los valores por defecto definidos en las constantes.
  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    // 1. Carga de Tema
    final isDark = prefs.getBool(_kDarkMode) ?? false;
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;

    // 2. Carga de Colores (guardados como enteros ARGB)
    final int? primVal = prefs.getInt(_kPrimaryColor);
    if (primVal != null) _primaryColor = Color(primVal);

    final int? accVal = prefs.getInt(_kAccentColor);
    if (accVal != null) _accentColor = Color(accVal);

    // 3. Carga de Escala
    _uiScale = prefs.getDouble(_kUiScale) ?? _defaultScale;

    // Notifica a la app que la carga ha terminado y debe redibujarse
    notifyListeners();
  }

  // --- SETTERS Y GUARDADO ---

  /// Cambia el modo de tema y persiste el cambio.
  ///
  /// Llama a [notifyListeners] inmediatamente para una respuesta visual instantánea,
  /// mientras guarda en disco en segundo plano (`await`).
  Future<void> setDarkMode(bool isDark) async {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDarkMode, isDark);
  }

  Future<void> setPrimaryColor(Color color) async {
    _primaryColor = color;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kPrimaryColor, color.value);
  }

  Future<void> setAccentColor(Color color) async {
    _accentColor = color;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kAccentColor, color.value);
  }

  Future<void> setUiScale(double value) async {
    _uiScale = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kUiScale, value);
  }

  // --- GESTIÓN DE CONFIGURACIÓN ---

  /// Restablece toda la configuración a los valores de fábrica.
  ///
  /// **Optimización:** Utiliza [Future.wait] para eliminar todas las claves
  /// de preferencias en paralelo, asegurando que la operación sea rápida.
  Future<void> resetSettings() async {
    // 1. Restaurar estado en memoria
    _themeMode = ThemeMode.light;
    _primaryColor = _defaultPrimary;
    _accentColor = _defaultAccent;
    _uiScale = _defaultScale;

    // 2. Actualizar UI
    notifyListeners();

    // 3. Limpiar disco
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.remove(_kDarkMode),
      prefs.remove(_kPrimaryColor),
      prefs.remove(_kAccentColor),
      prefs.remove(_kUiScale),
    ]);
  }
}
