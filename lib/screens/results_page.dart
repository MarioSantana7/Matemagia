import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'settings/settings_controller.dart';
import '../screens/progress_service.dart';

// Importación necesaria para acceder al observador de navegación global.
// Esto permite que esta pantalla "sepa" cuando entra o sale de la vista.
import '../../main.dart';

/// Pantalla de "Tablero de Victorias" (Dashboard).
///
/// Muestra las estadísticas acumuladas de progreso del estudiante.
/// Implementa un patrón de **Observador de Rutas** para garantizar que los datos
/// estén siempre actualizados cuando el usuario navega de regreso a esta vista.
class ResultsPage extends StatefulWidget {
  const ResultsPage({super.key});

  @override
  State<ResultsPage> createState() => _ResultsPageState();
}

/// Estado de la pantalla de resultados con mixin [RouteAware].
///
/// El mixin [RouteAware] es crucial aquí: permite suscribirse a eventos de navegación
/// (como `didPopNext`) para recargar los datos automáticamente.
class _ResultsPageState extends State<ResultsPage> with RouteAware {
  // --- Metadatos de Categorías ---
  // Mapeo estático entre los IDs de la base de datos y la UI (Título e Icono).
  final List<Map<String, dynamic>> _mathOperations = [
    {'id': 'suma_count', 'title': 'Suma', 'icon': Icons.add_circle},
    {'id': 'resta_count', 'title': 'Resta', 'icon': Icons.remove_circle},
    {'id': 'multi_count', 'title': 'Multi', 'icon': Icons.close},
    {'id': 'divi_count', 'title': 'División', 'icon': Icons.percent},
  ];

  final List<Map<String, dynamic>> _learningSkills = [
    {'id': 'contar_count', 'title': 'Conteo', 'icon': Icons.pets},
    {
      'id': 'secuencia_count',
      'title': 'Sec. Números',
      'icon': Icons.linear_scale
    },
    {
      'id': 'mayor_menor_count',
      'title': 'Mayor/Menor',
      'icon': Icons.swap_vert
    },
    {'id': 'memoria_count', 'title': 'Memoria', 'icon': Icons.psychology},
    {'id': 'patrones_count', 'title': 'Patrones', 'icon': Icons.widgets},
    {'id': 'historias_count', 'title': 'Historias', 'icon': Icons.auto_stories},
    {'id': 'formas_count', 'title': 'Formas', 'icon': Icons.category},
    {'id': 'medidas_count', 'title': 'Medidas', 'icon': Icons.square_foot},
    {'id': 'fracciones_count', 'title': 'Fracciones', 'icon': Icons.pie_chart},
  ];

  // --- Ciclo de Vida del RouteAware ---

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Suscripción al RouteObserver global definido en main.dart
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    // Es vital desuscribirse para evitar fugas de memoria (Memory Leaks)
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  /// Método disparado automáticamente cuando esta pantalla vuelve a ser visible.
  ///
  /// Ejemplo: El usuario entra a "Suma", juega, gana, y presiona "Atrás".
  /// Al volver aquí, `didPopNext` se ejecuta y fuerza la recarga de las victorias.
  @override
  void didPopNext() {
    setState(() {}); // Fuerza el rebuild del FutureBuilder
  }

  /// Recuperación asíncrona y paralela de datos.
  ///
  /// Utiliza [Future.wait] para consultar todas las claves de preferencias compartidas
  /// simultáneamente, en lugar de una por una, optimizando el tiempo de carga.
  Future<Map<String, dynamic>> _getFreshData() async {
    final allItems = [..._mathOperations, ..._learningSkills];

    // Mapeamos cada item a una promesa (Future) de lectura de datos
    final futures =
        allItems.map((item) => ProgressService.getCount(item['id'] as String));

    // Esperamos a que todas las lecturas terminen
    final results = await Future.wait(futures);

    int tempTotal = 0;
    Map<String, int> tempMap = {};

    for (int i = 0; i < allItems.length; i++) {
      final count = results[i];
      final id = allItems[i]['id'] as String;
      tempMap[id] = count;
      tempTotal += count;
    }

    return {'map': tempMap, 'total': tempTotal};
  }

  @override
  Widget build(BuildContext context) {
    // Consumo de configuración global (Tema y Colores)
    final s = Provider.of<SettingsController>(context);
    final Color primaryColor = s.primaryColor;
    final Color accentColor = s.accentColor;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color cardColor = isDark ? const Color(0xFF2C2C2C) : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black87;

    // Cálculo de contraste para el texto del AppBar
    final Color foregroundColor =
        primaryColor.computeLuminance() > 0.5 ? Colors.black : Colors.white;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Mis Victorias'),
        centerTitle: false,
        foregroundColor: foregroundColor,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [primaryColor, accentColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 0,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _getFreshData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final data = snapshot.data ?? {'map': <String, int>{}, 'total': 0};
          final resultsMap = data['map'] as Map<String, int>;
          final totalWins = data['total'] as int;

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {});
            },
            child: Container(
              color: Theme.of(context).scaffoldBackgroundColor,
              // Uso de CustomScrollView para listas complejas y eficientes (Slivers)
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics()),
                slivers: [
                  SliverToBoxAdapter(
                    child: TotalScoreHeader(
                      totalWins: totalWins,
                      primary: primaryColor,
                      accent: accentColor,
                      textColor: textColor,
                    ),
                  ),
                  SectionTitle(
                    title: 'Operaciones',
                    imagePath: 'assets/icons/home/matematicas.png',
                    textColor: textColor,
                  ),
                  _buildSliverGrid(
                    items: _mathOperations,
                    results: resultsMap,
                    cardColor: cardColor,
                    textColor: textColor,
                    primaryColor: primaryColor,
                    isDark: isDark,
                  ),
                  SectionTitle(
                    title: 'Habilidades y Puzzles',
                    imagePath: 'assets/icons/home/rompecabezas.png',
                    textColor: textColor,
                  ),
                  _buildSliverGrid(
                    items: _learningSkills,
                    results: resultsMap,
                    cardColor: cardColor,
                    textColor: textColor,
                    primaryColor: primaryColor,
                    isDark: isDark,
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 30)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Construye una cuadrícula optimizada (SliverGrid) para las tarjetas de estadísticas.
  Widget _buildSliverGrid({
    required List<Map<String, dynamic>> items,
    required Map<String, int> results,
    required Color cardColor,
    required Color textColor,
    required Color primaryColor,
    required bool isDark,
  }) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200,
          mainAxisSpacing: 15,
          crossAxisSpacing: 15,
          childAspectRatio: 0.85,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final item = items[index];
            final count = results[item['id']] ?? 0;

            return ResultStatCard(
              title: item['title'],
              icon: item['icon'],
              count: count,
              index: index,
              cardColor: cardColor,
              textColor: textColor,
              primaryColor: primaryColor,
              isDark: isDark,
            );
          },
          childCount: items.length,
        ),
      ),
    );
  }
}

// --- WIDGETS AUXILIARES ---

/// Cabecera visual que muestra el total acumulado de victorias.
///
/// Incluye una animación numérica ([TweenAnimationBuilder]) para dar
/// sensación de progreso y logro al usuario.
class TotalScoreHeader extends StatelessWidget {
  final int totalWins;
  final Color primary;
  final Color accent;
  final Color textColor;

  const TotalScoreHeader({
    super.key,
    required this.totalWins,
    required this.primary,
    required this.accent,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primary.withOpacity(0.8), accent.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: totalWins.toDouble()),
        duration: const Duration(seconds: 2),
        curve: Curves.easeOutQuart,
        builder: (context, value, child) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Ganados',
                    style: TextStyle(
                      fontSize: 18,
                      color: textColor.withOpacity(0.9),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${value.toInt()}',
                    style: TextStyle(
                      fontSize: 40,
                      color: textColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: textColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      value > 5 ? '¡Eres un experto!' : '¡A por más victorias!',
                      style: TextStyle(color: textColor, fontSize: 12),
                    ),
                  )
                ],
              ),
              Image.asset(
                'assets/icons/home/trofeo.gif',
                height: 80,
                width: 80,
                fit: BoxFit.contain,
                cacheWidth: 150,
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Título de sección reutilizable para separar categorías en el scroll.
class SectionTitle extends StatelessWidget {
  final String title;
  final String imagePath;
  final Color textColor;

  const SectionTitle({
    super.key,
    required this.title,
    required this.imagePath,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(25, 15, 20, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: textColor.withOpacity(0.8),
                fontFamily: 'Lexend',
              ),
            ),
            const SizedBox(width: 10),
            Image.asset(
              imagePath,
              height: 28,
              fit: BoxFit.contain,
              cacheWidth: 80,
            ),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta individual de estadísticas con gráfico circular de progreso.
///
/// Utiliza [TweenAnimationBuilder] para animar el llenado del círculo de progreso
/// al cargar la pantalla.
class ResultStatCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final int count;
  final int index;
  final Color cardColor;
  final Color textColor;
  final Color primaryColor;
  final bool isDark;

  static const double visualGoal =
      10.0; // Meta visual para llenar el círculo (10 victorias)

  const ResultStatCard({
    super.key,
    required this.title,
    required this.icon,
    required this.count,
    required this.index,
    required this.cardColor,
    required this.textColor,
    required this.primaryColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    // Animación escalonada basada en el índice para efecto cascada
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: count.toDouble()),
      duration: Duration(milliseconds: 1000 + (index * 200)),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        double circleProgress = (value / visualGoal).clamp(0.0, 1.0);

        return Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 5,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 60,
                    height: 60,
                    child: CircularProgressIndicator(
                      value: circleProgress,
                      strokeWidth: 6,
                      backgroundColor:
                          isDark ? Colors.grey[700] : Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                    ),
                  ),
                  Icon(icon, size: 28, color: primaryColor),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                '${value.toInt()} veces',
                style: TextStyle(
                  fontSize: 13,
                  color: textColor.withOpacity(0.6),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
