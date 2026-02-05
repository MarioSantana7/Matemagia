import 'package:shared_preferences/shared_preferences.dart';

/// Servicio de persistencia de datos encargado de gestionar el progreso del usuario.
///
/// Actúa como una capa de abstracción (Facade) sobre [SharedPreferences],
/// permitiendo guardar, leer y eliminar puntuaciones de forma local en el dispositivo.
///
/// ## Arquitectura de Datos:
/// Utiliza un almacenamiento de tipo **Clave-Valor** donde:
/// * **Clave (Key):** Identificador único del juego (ej. 'suma_count').
/// * **Valor (Value):** Entero que representa la cantidad de veces que se completó el nivel.
class ProgressService {
  /// Registro maestro de claves de base de datos.
  ///
  /// Centraliza todos los IDs de los juegos disponibles. Si se agrega un nuevo
  /// juego a la app, su ID debe registrarse aquí para que el sistema de borrado
  /// y conteo total funcione automáticamente.
  static const List<String> allGameKeys = [
    'suma_count',
    'resta_count',
    'multi_count',
    'divi_count',
    'contar_count',
    'secuencia_count',
    'mayor_menor_count',
    'memoria_count',
    'patrones_count',
    'historias_count',
    'formas_count',
    'medidas_count',
    'fracciones_count',
    'numeros_count',
  ];

  /// Incrementa el contador de victorias para un módulo específico.
  ///
  /// Realiza una operación atómica de lectura-escritura:
  /// 1. Lee el valor actual (o 0 si es nulo).
  /// 2. Lo incrementa en 1.
  /// 3. Guarda el nuevo valor en disco de forma asíncrona.
  static Future<void> addVictory(String gameId) async {
    final prefs = await SharedPreferences.getInstance();
    final currentWins = prefs.getInt(gameId) ?? 0;
    await prefs.setInt(gameId, currentWins + 1);
  }

  /// Recupera el número total de victorias almacenadas para un juego.
  ///
  /// Retorna `0` si el usuario nunca ha jugado ese nivel.
  static Future<int> getCount(String gameId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(gameId) ?? 0;
  }

  /// Elimina permanentemente todo el progreso del usuario (Factory Reset).
  ///
  /// ## Optimización de Rendimiento:
  /// Utiliza [Future.wait] para ejecutar todas las operaciones de borrado
  /// en **paralelo**, en lugar de esperar a que se borre una por una secuencialmente.
  static Future<void> resetAllProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final List<Future<bool>> deletions = [];

    // Preparamos todas las promesas de borrado
    for (String key in allGameKeys) {
      deletions.add(prefs.remove(key));
    }

    // Ejecutamos todas simultáneamente
    await Future.wait(deletions);
  }

  /// Calcula la puntuación global (Score Total) del perfil.
  ///
  /// Itera sobre el registro maestro [allGameKeys] y suma los valores acumulados.
  /// Útil para mostrar medallas o niveles de experiencia globales.
  static Future<int> getTotalWins() async {
    final prefs = await SharedPreferences.getInstance();
    int total = 0;

    for (String key in allGameKeys) {
      total += prefs.getInt(key) ?? 0;
    }
    return total;
  }
}
