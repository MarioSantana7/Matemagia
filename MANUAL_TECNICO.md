# 📚 MANUAL TÉCNICO - MATEMAGIA (Flutter Application)

**Versión:** 1.0.0  
**Fecha:** Diciembre 2025  
**Lenguaje:** Dart + Flutter  
**Enfoque:** Aplicación Educativa Interactiva para Niños (Matemáticas)

---

## 📋 TABLA DE CONTENIDOS

1. [Arquitectura General](#arquitectura-general)
2. [Estructura de Carpetas](#estructura-de-carpetas)
3. [Componentes Principales](#componentes-principales)
4. [Módulos de Juegos](#módulos-de-juegos)
5. [Sistema de Persistencia](#sistema-de-persistencia)
6. [Sistema de Configuración](#sistema-de-configuración)
7. [Patrones de Diseño](#patrones-de-diseño)
8. [Flujos de Datos](#flujos-de-datos)
9. [Optimizaciones de Rendimiento](#optimizaciones-de-rendimiento)
10. [Accesibilidad](#accesibilidad)

---

## 🏗️ ARQUITECTURA GENERAL

### Visión General

**Matemagia** es una aplicación educativa que enseña conceptos matemáticos básicos (sumas, restas, multiplicación, división, fracciones, medidas, formas) a través de juegos interactivos diseñados para niños con énfasis en accesibilidad e inclusión.

### Flujo de Datos Principal

```
main.dart (Punto de Entrada)
    ↓
SettingsController (Estado Global)
    ↓
MyApp (MaterialApp Root)
    ↓
HomePage (Shell de Navegación)
    ↓
├─ CategoriesGrid (Menú de Módulos)
├─ Módulos de Juegos (Suma, Resta, etc.)
├─ ResultsPage (Dashboard de Progreso)
├─ HelpPage (Tutoriales)
└─ SettingsPageMain (Configuración)
    ↓
ProgressService (Persistencia Local)
```

### Capas de Arquitectura

```
┌─────────────────────────────────────────┐
│        Interfaz de Usuario (UI)         │
│    (HomePage, Módulos de Juegos)        │
├─────────────────────────────────────────┤
│        Lógica de Presentación           │
│  (Estado local, AnimationController)    │
├─────────────────────────────────────────┤
│     Servicios (Provider/ChangeNotifier) │
│  (SettingsController, ProgressService)  │
├─────────────────────────────────────────┤
│      Capa de Persistencia                │
│   (SharedPreferences, Storage Local)    │
└─────────────────────────────────────────┘
```

---

## 📁 ESTRUCTURA DE CARPETAS

```
flutter_application_1/
├── lib/
│   ├── main.dart                           # Punto de entrada + Observador de rutas
│   ├── l10n/                               # Archivos de localización (i18n)
│   │   └── app_es.arb                      # Traducciones al español
│   │
│   ├── screens/                            # Pantallas principales (70+ archivos)
│   │   ├── home_page.dart                  # Shell de navegación
│   │   ├── results_page.dart               # Dashboard de progreso
│   │   ├── help_page.dart                  # Tutoriales en video
│   │   ├── progress_service.dart           # Servicio de persistencia
│   │   │
│   │   ├── operaciones_pagina.dart         # Hub de operaciones matemáticas
│   │   ├── suma_page.dart                  # Módulo de Sumas
│   │   ├── resta_page.dart                 # Módulo de Restas
│   │   ├── multiplicacion_page.dart        # Módulo de Multiplicación
│   │   ├── division_page.dart              # Módulo de División
│   │   │
│   │   ├── numeros_pagina.dart             # Hub de Números (Libro interactivo)
│   │   ├── contar_animales_pagina.dart     # Juego de Conteo
│   │   ├── secuencia_numeros_pagina.dart   # Juego de Secuencias Numéricas
│   │   ├── mayor_menor_pagina.dart         # Comparación numérica
│   │   │
│   │   ├── fracciones_pagina.dart          # Módulo de Fracciones
│   │   ├── medidas_pagina.dart             # Clasificación de Medidas
│   │   ├── formas_pagina.dart              # Reconocimiento de Formas
│   │   │
│   │   ├── puzzles_pagina.dart             # Hub de Lógica y Puzzles
│   │   ├── juego_memoria_pagina.dart       # Juego de Memoria (Parejas)
│   │   ├── creacion_patrones_pagina.dart   # Completar Patrones
│   │   ├── secuencias_puzzle_pagina.dart   # Secuencias Lógicas (Historias)
│   │   ├── rompecabezas_deslizante_pagina.dart # Puzzle deslizante
│   │   │
│   │   └── settings/                       # Submódulo de Configuración
│   │       ├── settings_controller.dart    # Controlador de estado
│   │       ├── settings_page_main.dart     # Menú principal
│   │       ├── settings_theme_page.dart    # Personalizador de Tema
│   │       ├── settings_scale_page.dart    # Escala de UI (Accesibilidad)
│   │       ├── settings_language_page.dart # Selección de Idioma
│   │       └── theme_persistence.dart      # Persistencia de Tema
│   │
│   └── widgets/                            # Componentes reutilizables
│       ├── categories_grid.dart            # Grilla de módulos
│       └── category_card.dart              # Tarjeta de categoría
│
├── assets/                                 # Recursos multimedia
│   ├── img/                                # Imágenes estáticas
│   ├── icons/                              # Iconos SVG/PNG por módulo
│   ├── audios/                             # Archivos de audio (retroalimentación)
│   ├── videos/                             # Videos educativos
│   ├── fonts/                              # Fuentes personalizadas
│   └── thumbnails/                         # Miniaturas de videos
│
├── pubspec.yaml                            # Dependencias y configuración
├── l10n.yaml                               # Configuración de localización
├── analysis_options.yaml                   # Reglas de análisis estático
└── README.md                               # Documentación básica
```

---

## 🎯 COMPONENTES PRINCIPALES

### 1. **main.dart - Punto de Entrada**

**Qué es:** Función de arranque principal de la aplicación.

**Para qué sirve:**
- Inicializar el binding de Flutter
- Configurar orientación de pantalla (solo vertical)
- Inyectar el estado global mediante Provider
- Crear la raíz del árbol de widgets (MyApp)

**Cómo funciona:**
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Bloquea la orientación en vertical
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
```

**Componentes internos:**
- `RouteObserver<ModalRoute<void>>`: Observador global para detectar cambios de pantalla
- `MyApp` (clase Consumer): Lee la configuración y aplica tema/idioma/escala

---

### 2. **HomePage - Shell de Navegación**

**Qué es:** Contenedor principal que mantiene la estructura de navegación de toda la app.

**Para qué sirve:**
- Mantener viva la instancia de cada pantalla (no se reinician al cambiar de tab)
- Renderizar la barra de navegación inferior
- Gestionar el índice de la pantalla actual

**Cómo funciona:**

Utiliza `IndexedStack` para mantener todas las páginas en memoria:
```dart
static const List<Widget> _widgetOptions = <Widget>[
  HomePageContent(),     // Pestaña 0: Menú de módulos
  ResultsPage(),         // Pestaña 1: Progreso
  HelpPage(),            // Pestaña 2: Tutoriales
  SettingsPageMain(),    // Pestaña 3: Configuración
];

IndexedStack(
  index: _selectedIndex,
  children: _widgetOptions,
)
```

**Optimizaciones:**
- `RepaintBoundary` alrededor de la barra de navegación para aislar actualizaciones
- `const` en listas para que Flutter las optimice

---

### 3. **HomePageContent - Contenido de Inicio**

**Qué es:** Widget que renderiza el contenido visual de la pestaña "Inicio".

**Para qué sirve:**
- Mostrar saludo personalizado (Hola, Niño/a)
- Mostrar animación Lottie
- Renderizar la grilla de módulos disponibles

**Cómo funciona:**

Implementa **diseño responsivo** con `LayoutBuilder`:
```dart
LayoutBuilder(
  builder: (context, constraints) {
    bool isWide = constraints.maxWidth > 900; // Tablet/Desktop
    
    if (isWide) {
      return Row(
        children: [
          Expanded(child: _headerSection), // Izquierda
          Expanded(child: CategoriesGrid()),// Derecha
        ],
      );
    } else {
      return Column(
        children: [
          _headerSection,      // Arriba
          CategoriesGrid(),     // Abajo
        ],
      );
    }
  },
)
```

---

### 4. **CategoriesGrid - Grilla de Módulos**

**Qué es:** Widget que renderiza la grilla de categorías (Suma, Resta, Memoria, etc.).

**Para qué sirve:**
- Centralizar la configuración de módulos disponibles
- Navegar a cada módulo con dificultad opcional
- Mostrar botón de "Logros" (Resultados)

**Cómo funciona:**

Define lista estática de categorías:
```dart
static final List<CategoryItem> _categories = [
  CategoryItem(
    title: 'Sumas',
    imagePath: 'assets/img/sumas.png',
    icon: Icons.add_circle,
    pageBuilder: (context) => SumaPage(difficulty: Difficulty.normal),
  ),
  // ... más categorías
];
```

Para **Fracciones** (módulo especial), muestra un diálogo de selección de dificultad:
```dart
_showDifficultyDialog(context, 'Fracciones', [
  Difficulty.facil,
  Difficulty.normal,
  Difficulty.dificil,
])
```

---

### 5. **CategoryCard - Tarjeta de Categoría**

**Qué es:** Widget individual que representa una categoría en la grilla.

**Para qué sirve:**
- Renderizar una tarjeta visual con imagen de fondo, icono y título
- Manejar la interacción (tap) para navegar

**Cómo funciona:**

Implementa **optimizaciones de rendimiento**:

1. **Caché de imágenes (cacheWidth)**:
```dart
Image.asset(
  imagePath,
  cacheWidth: (150 * scaleFactor).toInt(), // Decodifica solo al tamaño necesario
  // Reduce RAM de 40MB a ~200KB por imagen
)
```

2. **ClipBehavior en Material**:
```dart
Material(
  clipBehavior: Clip.antiAlias, // Más rápido que ClipRRect
  borderRadius: BorderRadius.circular(20 * scaleFactor),
)
```

3. **Pre-cálculo de valores**:
```dart
final double borderRadiusValue = 20 * scaleFactor;
final double iconSize = 40 * scaleFactor;
```

---

## 🎮 MÓDULOS DE JUEGOS

Cada módulo sigue un patrón similar:

### Patrón General de Módulo

```
Módulo (StatefulWidget)
├── generateQuestion()      # Genera pregunta aleatoria
├── checkAnswer()          # Valida respuesta
├── playAudio()            # Retroalimentación auditiva
├── showConfetti()         # Celebración visual
├── updateProgress()       # Guarda en BD
└── renderUI()            # Interfaz interactiva
```

---

### **1. SUMA_PAGE - Módulo de Sumas**

**Objetivo Pedagógico:** Enseñar adición visual y abstracta.

**Mecánica:** 
- Mostrar 2-3 números a sumar (según dificultad)
- Visualizar objetos marina que representen la cantidad
- Usuario ingresa resultado
- Feedback inmediato (confeti, sonido)

**Características Técnicas:**

1. **Generación de números según dificultad**:
```dart
if (difficulty == Difficulty.facil) {
  a = Random().nextInt(5) + 1;  // 1-5
  b = Random().nextInt(5) + 1;
} else if (difficulty == Difficulty.normal) {
  a = Random().nextInt(10) + 1; // 1-10
  b = Random().nextInt(10) + 1;
} else {
  a = Random().nextInt(20) + 1; // 1-20
  b = Random().nextInt(20) + 1;
}
```

2. **Fondo animado (UnderwaterBackground)**:
```dart
CustomPaint(
  painter: _BubblePainter(_bubbles),
)
```
Dibuja burbujas ascendentes usando `CustomPainter` (más eficiente que widgets).

3. **Botones personalizados (SeaStoneButton)**:
```dart
class SeaStoneButton extends StatefulWidget {
  // Efecto táctil personalizado
  // Sonido al presionar
  // Escala con scaleFactor
}
```

4. **Retroalimentación multisensorial**:
```dart
// Sonido
_audioPlayer.play(AssetSource('audios/suma/exito.mp3'));

// Confeti
_confettiController.play();

// Animación
const Bounce(
  child: Text('¡Correcto!'),
)
```

---

### **2. RESTA_PAGE - Módulo de Restas**

**Objetivo Pedagógico:** Enseñar sustracción mediante manipulación concreta de objetos.

**Mecánica:**
- Mostrar grupo de objetos
- Usuario "quita" objetos arrastrándolos a zona de descarte
- Valida que coincida con el resultado

**Características Técnicas:**

1. **Gestión de Drag & Drop bidireccional**:
```dart
class GameObject {
  final int id;
  final Offset position;
  final String asset;
}

class DragData {
  final GameObject object;
  final int sourceContainerIndex; // null = panel principal
}
```

2. **Dos listas dinámicas**:
```dart
List<GameObject> initialObjects = [...]; // Objetos disponibles
List<GameObject> removedObjects = [];    // Objetos quitados

// El usuario puede:
// 1. Arrastrar initialObjects → removedObjects
// 2. Arrastrar de vuelta (corregir errores)
```

3. **Validación de resta**:
```dart
if (initialObjects.length == remainingCount) {
  showSuccess(); // Correcto
  addVictory();
} else {
  showError();
}
```

---

### **3. MULTIPLICACION_PAGE - Módulo de Multiplicación**

**Objetivo Pedagógico:** Enseñar multiplicación como "arreglos rectangulares".

**Mecánica:**
- Mostrar matriz visual de iconos (N x M)
- Usuario elige el resultado del producto
- Valida respuesta

**Características Técnicas:**

1. **VisualGrid - Renderizado dinámico de matriz**:
```dart
class VisualGrid extends StatelessWidget {
  final int rows;
  final int columns;
  
  @override
  Widget build(context) {
    // Calcula tamaño de icono automáticamente
    final iconSize = calculateIconSize(rows * columns);
    
    return GridView.count(
      crossAxisCount: columns,
      children: [
        for (int i = 0; i < rows * columns; i++)
          Icon(Icons.star, size: iconSize)
      ],
    );
  }
}
```

2. **Adaptación de tamaño**:
Si la matriz es 9x9 (81 elementos), reduce el icono para que quepa en pantalla.

---

### **4. DIVISION_PAGE - Módulo de División**

**Objetivo Pedagógico:** Enseñar división como "reparto equitativo".

**Mecánica:**
- Mostrar cantidad total de objetos (dividendo)
- Mostrar N platos (divisor)
- Usuario arrastra objetos a los platos de manera equitativa
- Valida que cada plato tenga la misma cantidad

**Características Técnicas:**

1. **Validación de equidad**:
```dart
bool isValid() {
  Set<int> counts = _plates.map((p) => p.objects.length).toSet();
  return counts.length == 1; // Todos los platos tienen igual cantidad
}
```

2. **Layout flexible para muchos platos**:
```dart
SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  child: Row(children: _plates),
)
```

---

### **5. FRACCIONES_PAGINA - Módulo de Fracciones**

**Objetivo Pedagógico:** Enseñar fracciones como "parte de un todo".

**Mecánica:**
- Mostrar círculo (tronco de árbol) dividido en secciones
- Usuario toca secciones para seleccionarlas
- Visualiza la fracción (ej: 2/4 = 1/2)

**Características Técnicas:**

1. **Modelo de Fracción**:
```dart
@immutable
class Fraction {
  final int numerator;
  final int denominator;
  
  Fraction simplify() {
    int gcd = _gcd(numerator, denominator);
    return Fraction(numerator ~/ gcd, denominator ~/ gcd);
  }
}
```

2. **Detección de toques en coordenadas polares**:
```dart
// Convertir punto (x,y) a ángulo/radio
double angle = atan2(dy, dx);
double radius = sqrt(dx*dx + dy*dy);

// Determinar qué sección fue tocada
int section = (angle / (2*pi/numSections)).floor();
```

3. **Renderizado con CustomPaint**:
```dart
class _FractionPainter extends CustomPainter {
  void paint(Canvas canvas, Size size) {
    // Dibuja secciones del círculo
    for (int i = 0; i < sections; i++) {
      canvas.drawPath(arcPath, paint);
    }
  }
}
```

---

### **6. FORMAS_PAGINA - Módulo de Formas**

**Objetivo Pedagógico:** Reconocer formas geométricas.

**Mecánica:**
- Mostrar forma objetivo en el centro
- Usuario arrastra la forma correcta hacia el objetivo
- Valida que sea la forma esperada

**Características Técnicas:**

1. **Enum de Formas**:
```dart
enum FormaTipo {
  circulo, cuadrado, triangulo, estrella,
  corazon, pentagono, rombo
}

extension FormaTipoExtension on FormaTipo {
  String get nombre => /* mapeo a nombre */
  IconData get icon => /* mapeo a ícono */
}
```

2. **MaterialShape - Widget reutilizable**:
```dart
class MaterialShape extends StatelessWidget {
  final FormaTipo tipo;
  final double size;
  
  @override
  Widget build(context) {
    return Icon(
      tipo.icon,
      size: size,
      color: color,
    );
  }
}
```

---

### **7. MEDIDAS_PAGINA - Clasificación de Medidas**

**Objetivo Pedagógico:** Agrupar objetos por propiedades físicas (largo, peso, tiempo).

**Mecánica:**
- Arrastrar objetos a su contenedor correspondiente (longitud, peso, tiempo)
- Valida clasificación correcta

**Características Técnicas:**

1. **Modelos de Datos**:
```dart
class SortableItem {
  final String name;
  final String imagePath;
  final MeasureType type; // longitud, peso, tiempo
}

class SortingBin {
  final MeasureType type;
  final List<SortableItem> items = [];
}
```

2. **DragTarget con validación**:
```dart
DragTarget<SortableItem>(
  onAccept: (item) {
    if (item.type == this.type) {
      // Agregar a contenedor
      setState(() => items.add(item));
    } else {
      // Rechazar visualmente
      _showShakeAnimation();
    }
  },
)
```

3. **ZenBackground - Fondo relajante**:
```dart
// Dibuja ondas sinusoidales suaves
// Efecto meditativo para reducir estrés
CustomPaint(
  painter: _ZenWavePainter(animationValue),
)
```

---

### **8. CONTAR_ANIMALES_PAGINA - Conteo**

**Objetivo Pedagógico:** Introducir cardinalidad numérica.

**Mecánica:**
- Mostrar animales en pantalla
- Usuario arrastra animales a "casita"
- Verifica que la cantidad sea correcta

**Características Técnicas:**

1. **Gestión del ciclo de vida**:
```dart
class _ContarAnimalesPaginaState extends State
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }
  
  @override
  void didChangeAppLifecycleState(state) {
    if (state == AppLifecycleState.paused) {
      _audioPlayer.pause(); // Pausa música si app se minimiza
    }
  }
}
```

2. **HillClipper - Forma orgánica**:
```dart
class _HillClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    // Dibuja una colina suave usando curvas cuadráticas
    final path = Path();
    path.quadraticBezierTo(
      size.width / 2, size.height,
      size.width, 0,
    );
    return path;
  }
}
```

---

### **9. MAYOR_MENOR_PAGINA - Comparación Numérica**

**Objetivo Pedagógico:** Desarrollar sentido numérico comparativo.

**Mecánica:**
- Mostrar 2 números
- Usuario elige el mayor O el menor (alternado)
- Confeti + sonido si acierta

**Características Técnicas:**

1. **Lógica alternada**:
```dart
bool _isCheckingMayor = true; // Alterna: mayor, menor, mayor...

void generateQuestion() {
  _isCheckingMayor = !_isCheckingMayor;
  _number1 = Random().nextInt(100);
  _number2 = Random().nextInt(100);
}
```

2. **SketchbookBackground - Estética "dibujada a mano"**:
```dart
// Dibuja doodles (círculos, cuadrados, etc.) flotantes
// Simula un cuaderno de bocetos infantil
class _DoodlePainter extends CustomPainter {
  void paint(Canvas canvas, Size size) {
    // Dibuja primitivas geométricas directamente
  }
}
```

---

### **10. JUEGO_MEMORIA_PAGINA - Memoria**

**Objetivo Pedagógico:** Ejercitar memoria visual de corto plazo.

**Mecánica:**
- 4 parejas de cartas boca abajo
- Usuario toca para voltearse (Flip 3D)
- Encuentra parejas coincidentes
- Confeti al completar

**Características Técnicas:**

1. **FlipCard - Animación 3D**:
```dart
class FlipCard extends StatefulWidget {
  @override
  State createState() => _FlipCardState();
}

class _FlipCardState extends State<FlipCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  
  @override
  void initState() {
    _controller = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
  }
  
  void flip() {
    if (_controller.isDismissed) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }
  
  @override
  Widget build(context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // Transform con matriz de identidad modificada (perspectiva)
        final angle = _controller.value * pi;
        final perspective = Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateY(angle);
        
        return Transform(
          transform: perspective,
          alignment: Alignment.center,
          child: _controller.value < 0.5
            ? _frontCard()
            : _backCard(),
        );
      },
    );
  }
}
```

2. **CardItem - Modelo lógico**:
```dart
class _CardItem {
  final int id;
  final String imagePath;
  bool isFlipped = false;
  bool isMatched = false;
}
```

3. **Bloqueo de entrada durante validación**:
```dart
bool _bloquearToques = false;

Future<void> _checkMatch() async {
  _bloquearToques = true;
  await Future.delayed(Duration(milliseconds: 500));
  
  if (_primeraTarjeta.id == _segundaTarjeta.id) {
    _paresEncontrados++;
  }
  
  _bloquearToques = false;
}
```

---

### **11. CREACION_PATRONES_PAGINA - Patrones**

**Objetivo Pedagógico:** Reconocer y completar patrones secuenciales.

**Mecánica:**
- Mostrar secuencia incompleta (ej: A B A _ )
- Usuario arrastra elemento correcto
- Valida que complete el patrón

**Características Técnicas:**

1. **Generación de patrones**:
```dart
enum PatternItem { itemA, itemB, itemC, itemD }

List<PatternItem> _generatePattern() {
  // Crea patrones simples: ABA, AAB, etc.
  return [A, B, A, B, A];
}
```

2. **DoodleShape - Estilo "garabato"**:
```dart
class DoodleShape extends StatelessWidget {
  @override
  Widget build(context) {
    final rotation = Random().nextDouble() * 0.1; // Rotación leve
    return Transform.rotate(
      angle: rotation,
      child: Icon(...),
    );
  }
}
```

3. **ScribbleBackground - Cuadrícula dibujada**:
```dart
class _GridPainter extends CustomPainter {
  void paint(Canvas canvas, Size size) {
    // Dibuja líneas verticales y horizontales
    // Crea efecto de cuaderno de matemáticas
  }
}
```

---

### **12. SECUENCIAS_PUZZLE_PAGINA - Historias Ordenadas**

**Objetivo Pedagógico:** Desarrollar lógica temporal y comprensión narrativa.

**Mecánica:**
- Mostrar 4 imágenes de una historia desordenada
- Usuario arrastra (Drag & Drop) para ordenar cronológicamente
- Valida secuencia correcta

---

### **13. SECUENCIA_NUMEROS_PAGINA - Aventura Numérica**

**Objetivo Pedagógico:** Encontrar el número faltante en una secuencia.

**Mecánica:**
- Mostrar secuencia: 2, 4, _, 8
- Usuario elige entre opciones múltiples
- Valida si es correcto

**Características Técnicas:**

1. **JungleLeavesBackground - Fondo animado eficiente**:
```dart
// Hojas cayendo desde arriba
// Usa CustomPainter (no widgets) para eficiencia
class _LeavesPainter extends CustomPainter {
  // Dibuja todas las hojas en un solo llamado a paint()
}
```

---

### **14. ROMPECABEZAS_DESLIZANTE_PAGINA - Ordenar Números**

**Objetivo Pedagógico:** Ordenar números del 1 al N.

**Mecánica:**
- Mostrar números desorganizados
- Usuario arrastra a sus posiciones correctas
- Valida orden ascendente

**Características Técnicas:**

1. **OceanBackground - Fondo procedimental**:
```dart
// Similar a UnderwaterBackground
// Burbujas ascendentes usando CustomPaint
```

---

## 💾 SISTEMA DE PERSISTENCIA

### **ProgressService - Servicio de Progreso**

**Qué es:** Capa de abstracción sobre SharedPreferences.

**Para qué sirve:**
- Guardar el número de victorias por cada módulo
- Calcular puntuación total
- Resetear progreso

**Cómo funciona:**

1. **Registro maestro de claves**:
```dart
static const List<String> allGameKeys = [
  'suma_count',
  'resta_count',
  'multiplicacion_count',
  'division_count',
  'fracciones_count',
  'formas_count',
  'medidas_count',
  'contar_count',
  'secuencia_count',
  'mayor_menor_count',
  'memoria_count',
  'patrones_count',
  'historias_count',
  'puzzle_count',
];
```

2. **Operación atómica (Lectura-Incremento-Escritura)**:
```dart
static Future<void> addVictory(String gameId) async {
  final prefs = await SharedPreferences.getInstance();
  int current = prefs.getInt(gameId) ?? 0;
  await prefs.setInt(gameId, current + 1);
  // Notifica a ResultsPage que recargar (RouteAware)
}
```

3. **Cálculo de total**:
```dart
static Future<int> getTotalScore() async {
  final prefs = await SharedPreferences.getInstance();
  int total = 0;
  for (String key in allGameKeys) {
    total += prefs.getInt(key) ?? 0;
  }
  return total;
}
```

4. **Borrado paralelo (Factory Reset)**:
```dart
static Future<void> resetAllProgress() async {
  final prefs = await SharedPreferences.getInstance();
  await Future.wait([
    for (String key in allGameKeys)
      prefs.remove(key),
  ]); // Ejecuta todos en paralelo, no secuencialmente
}
```

---

## ⚙️ SISTEMA DE CONFIGURACIÓN

### **SettingsController - Estado Global**

**Qué es:** Clase que extiende `ChangeNotifier` para gestionar estado global.

**Para qué sirve:**
- Centralizar configuración (Tema, Idioma, Escala)
- Notificar a la app cuando la configuración cambia
- Persistir cambios en SharedPreferences

**Cómo funciona:**

1. **Estado privado**:
```dart
class SettingsController with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  Color _primaryColor = Colors.deepPurple;
  Color _accentColor = Colors.purpleAccent;
  double _uiScale = 1.0;
}
```

2. **Getters públicos (solo lectura)**:
```dart
ThemeMode get themeMode => _themeMode;
bool get darkMode => _themeMode == ThemeMode.dark;
Color get primaryColor => _primaryColor;
double get uiScale => _uiScale;
```

3. **Setters reactivos**:
```dart
Future<void> setDarkMode(bool isDark) async {
  _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
  await _saveToDisk(); // Persistencia
  notifyListeners(); // Reconstruir UI
}
```

4. **Inicialización desde disco**:
```dart
Future<void> loadFromDisk() async {
  final prefs = await SharedPreferences.getInstance();
  _primaryColor = Color(prefs.getInt('primary_color') ?? 0xFF7C3AED);
  _uiScale = prefs.getDouble('ui_scale') ?? 1.0;
  notifyListeners();
}
```

---

### **Pantallas de Configuración**

#### **SettingsPageMain - Menú Principal**

```dart
class SettingsPageMain extends StatelessWidget {
  // Muestra opciones:
  // 1. Idioma
  // 2. Tema (Apariencia)
  // 3. Escala (Accesibilidad)
  // 4. Información
  // 5. Borrar Datos (Confirmación)
}
```

#### **SettingsThemePage - Personalizador de Tema**

```dart
// Permite:
// 1. Cambiar modo Oscuro/Claro (toggle)
// 2. Seleccionar tema predefinido (Presets)
// 3. Elegir color primario manualmente
// 4. Elegir color de acento manualmente

// Presets disponibles:
// - Purple (Predeterminado)
// - Blue
// - Teal
// - Orange
// - Pink
```

**ThemePresetCard:**
```dart
class ThemePresetCard extends StatelessWidget {
  final String title;
  final Color primary;
  final Color accent;
  
  // Al presionar, aplica los colores
}
```

#### **SettingsScalePage - Escala de UI**

```dart
// Slider de 0.8x a 1.5x
// Ajusta textScaler global
// Vista previa en tiempo real

double scale = 1.0;
// 0.8x: Compacto (más contenido)
// 1.0x: Normal (estándar)
// 1.3x: Grande (más legible)
// 1.5x: Extra Grande (máxima accesibilidad)
```

#### **SettingsLanguagePage - Idioma**

```dart
// Actualmente: Español (ES)
// Diseñada para escalar a múltiples idiomas
// Placeholder visual para futuras opciones
```

---

### **ThemePersistence - Persistencia de Tema**

**ThemePersistenceData:**
```dart
@immutable
class ThemePersistenceData {
  final bool darkMode;
  final Color primaryColor;
  final Color accentColor;
  final double fontSize;
  final double uiScale;
  final String language;
  final bool hapticFeedback;
  final bool notifications;
  
  // copyWith() para crear variaciones
}
```

---

## 📊 FLUJOS DE DATOS

### Flujo 1: Usuario Juega y Completa un Nivel

```
1. Usuario entra a SumaPage
   ↓
2. _SumaPageState.initState()
   → generateQuestion()
   → crea números aleatorios según dificultad
   ↓
3. UI renderiza pregunta + campos de entrada
   ↓
4. Usuario ingresa respuesta
   ↓
5. Usuario toca botón "Comprobar"
   → checkAnswer()
   ↓
6. Si correcto:
   → playAudio('exito.mp3')
   → _confettiController.play()
   → ProgressService.addVictory('suma_count')
   → muestra "¡Correcto!"
   ↓
7. Después de 2 segundos:
   → generateQuestion() (siguiente pregunta)
   ↓
8. Si usuario toca "Atrás":
   → Navigator.pop()
   → vuelve a OperacionesPagina
```

---

### Flujo 2: Usuario Ve Progreso

```
1. Usuario toca pestaña "Logros" (ResultsPage)
   ↓
2. _ResultsPageState monta + RouteAware.didPopNext()
   → reloadData()
   ↓
3. Para cada módulo:
   → ProgressService.getCount('suma_count')
   → ProgressService.getTotalScore()
   ↓
4. ResultStatCard se construye con TweenAnimationBuilder
   → anima el círculo de progreso
   → anima el número de victorias
   ↓
5. Muestra tabla de resultados con gráficos
```

---

### Flujo 3: Usuario Cambia Tema

```
1. Usuario entra a SettingsThemePage
   ↓
2. Presiona ColorOptionCircle
   ↓
3. Llama a controller.setPrimaryColor(newColor)
   ↓
4. SettingsController:
   → actualiza _primaryColor
   → guarda en SharedPreferences
   → notifyListeners()
   ↓
5. MyApp (Consumer<SettingsController>):
   → se reconstruye
   → aplica nuevo ColorScheme a MaterialApp
   ↓
6. Toda la app cambia de color (Tema Reactivo)
```

---

### Flujo 4: Usuario Cambia Escala

```
1. Usuario mueve Slider en SettingsScalePage
   ↓
2. controller.setUiScale(0.8)
   ↓
3. SettingsController notifyListeners()
   ↓
4. MyApp (builder):
   → copia MediaQuery con nuevo textScaler
   ↓
5. Todos los Text widgets se escalan globalmente
```

---

## 🚀 OPTIMIZACIONES DE RENDIMIENTO

### 1. **Caché de Imágenes (cacheWidth)**

```dart
Image.asset(
  'assets/icons/suma/suma_icon.png',
  cacheWidth: 150, // Decodifica a 150px, no al tamaño original
)
```

**Impacto:** Reduce memoria de ~40MB a ~200KB por imagen.

---

### 2. **CustomPaint vs Widgets**

En lugar de:
```dart
// Ineficiente: crea 81 widgets
GridView.count(
  crossAxisCount: 9,
  children: [for (int i = 0; i < 81; i++) Icon(...)],
)
```

Usa:
```dart
// Eficiente: un solo Canvas
CustomPaint(
  painter: _BubblePainter(bubbles),
)
```

**Impacto:** 60 FPS incluso con animaciones complejas.

---

### 3. **Object Pooling Implícito**

```dart
class _BubblePainter extends CustomPainter {
  static final Paint _sharedPaint = Paint()
    ..color = Colors.blue
    ..strokeWidth = 2;
  
  @override
  void paint(Canvas canvas, Size size) {
    // Reutiliza _sharedPaint para todas las burbujas
    for (var bubble in bubbles) {
      canvas.drawCircle(bubble.pos, bubble.radius, _sharedPaint);
    }
  }
}
```

**Impacto:** Evita crear objetos Paint redundantes.

---

### 4. **RepaintBoundary**

```dart
RepaintBoundary(
  child: BottomNavigationBar(...),
)
```

Aísla la barra de navegación para que no se redibuje cuando cambia el contenido principal.

---

### 5. **const Constructors**

```dart
static const List<Widget> _widgetOptions = <Widget>[
  HomePageContent(),
  ResultsPage(),
  HelpPage(),
  SettingsPageMain(),
];
```

**Impacto:** Flutter optimiza en tiempo de compilación.

---

### 6. **LayoutBuilder para Diseño Responsivo**

```dart
LayoutBuilder(
  builder: (context, constraints) {
    if (constraints.maxWidth > 900) {
      return Row(...); // Tablet
    } else {
      return Column(...); // Móvil
    }
  },
)
```

Sin recalcular tamaños cada frame.

---

### 7. **AnimationController con vsync**

```dart
AnimationController(
  duration: Duration(milliseconds: 300),
  vsync: this, // Sincroniza con refresh rate del dispositivo (60 FPS)
)
```

---

### 8. **Future.wait para Operaciones Paralelas**

```dart
// Borrar todos los datos en paralelo, no secuencialmente
await Future.wait([
  for (String key in allGameKeys)
    prefs.remove(key),
]);
```

---

## ♿ ACCESIBILIDAD

### 1. **Escala de Interfaz (uiScale)**

```dart
// En main.dart
builder: (context, widgetChild) {
  return MediaQuery(
    data: mediaQuery.copyWith(
      textScaler: TextScaler.linear(settings.uiScale), // 0.8x a 1.5x
    ),
    child: widgetChild!,
  );
}
```

---

### 2. **Alto Contraste**

```dart
final Color foregroundColor = primary.computeLuminance() > 0.5
  ? Colors.black
  : Colors.white;
```

Ajusta automáticamente el color del texto según el color de fondo.

---

### 3. **Modo Oscuro**

```dart
theme: ThemeData(brightness: Brightness.light, ...),
darkTheme: ThemeData(brightness: Brightness.dark, ...),
themeMode: SettingsController.themeMode,
```

---

### 4. **Sonidos Adaptables**

Para niños con autismo (TEA), se controla el volumen de audio:

```dart
// En SumaPage
_audioPlayer.setVolume(0.3); // 30% para no sobrecarga sensorial
```

---

### 5. **Animaciones Deshabilitables**

El controlador de configuración permite deshabilitar animaciones en futuras versiones:

```dart
class ThemePersistenceData {
  final bool animations; // true/false
}
```

---

### 6. **Vibración Háptica**

```dart
HapticFeedback.mediumImpact(); // Retroalimentación táctil
```

Usado en validaciones de respuesta.

---

### 7. **Localización (i18n)**

```dart
// l10n.yaml
arb-dir: lib/l10n
template-arb-file: app_en.arb
output-localization-file: app_localizations.dart
```

Permite traducción de textos (actualmente Español).

---

## 🎮 PATRONES DE DISEÑO UTILIZADOS

### 1. **Observer (ChangeNotifier + Provider)**

```dart
// Provider notifica cambios a toda la app
ChangeNotifierProvider(
  create: (_) => SettingsController(),
  child: const MyApp(),
)

// Widgets escuchan cambios
Consumer<SettingsController>(
  builder: (context, settings, _) {
    // Reconstruye cuando settings cambia
  },
)
```

---

### 2. **State Management (StatefulWidget)**

Cada módulo de juego es un `StatefulWidget` que maneja:
- Lógica de juego
- Estado local (pregunta actual, puntuación)
- Animaciones

---

### 3. **Facade (ProgressService)**

```dart
// Simplifica el acceso a SharedPreferences
static Future<void> addVictory(String gameId) async { ... }

// En lugar de que cada módulo acceda directamente
```

---

### 4. **Adapter (Material Design)**

```dart
// Envuelve Material en capas para agregar comportamiento
Material(
  clipBehavior: Clip.antiAlias,
  borderRadius: ...,
  child: Image(...),
)
```

---

### 5. **Strategy (Difficulty Enum)**

```dart
enum Difficulty { facil, normal, dificil }

if (difficulty == Difficulty.facil) {
  a = Random().nextInt(5);
} else if (difficulty == Difficulty.normal) {
  a = Random().nextInt(10);
}
```

---

### 6. **Composite (CustomPaint)**

Combina múltiples primitivas gráficas en un solo Canvas.

---

### 7. **Template Method (Patrón de módulo)**

Cada juego sigue:
1. `generateQuestion()`
2. `checkAnswer()`
3. `playAudio()`
4. `updateProgress()`

---

## 📱 DEPENDENCIAS PRINCIPALES

```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # UI y Animaciones
  confetti: ^0.8.0          # Efectos de confeti
  animate_do: ^4.2.0        # Animaciones predefinidas
  lottie: ^3.1.2            # Animaciones JSON
  google_fonts: ^6.2.1      # Fuentes personalizadas
  flutter_svg: ^2.0.10      # Soporte para SVG
  flutter_custom_clippers: ^2.0.0 # Clippers avanzados
  
  # Multimedia
  audioplayers: ^6.4.0      # Reproducción de audio
  video_player: ^2.8.6      # Reproducción de video
  chewie: ^1.8.1            # Controles de video avanzados
  
  # Estado y Datos
  provider: ^6.0.0          # State Management
  shared_preferences: ^2.2.2 # Almacenamiento local
  
  # Localización
  intl: ^0.19.0             # Internacionalización
```

---

## 🛠️ FLUJO DE DESARROLLO

### Para Agregar un Nuevo Módulo de Juego:

1. **Crear archivo** en `lib/screens/nuevo_juego_pagina.dart`
2. **Extender StatefulWidget** con lógica de juego
3. **Registrar en CategoriesGrid**:
   ```dart
   CategoryItem(
     title: 'Nuevo Juego',
     pageBuilder: (context) => NuevoJuegoPagina(),
   )
   ```
4. **Registrar clave en ProgressService**:
   ```dart
   static const List<String> allGameKeys = [
     ...
     'nuevo_juego_count', // AGREGAR
   ];
   ```
5. **Mostrar en ResultsPage** si es necesario

---

## 📝 CONCLUSIÓN

**Matemagia** es una aplicación educativa bien estructurada que:

✅ Enseña matemáticas de forma interactiva  
✅ Optimizada para bajo consumo de recursos  
✅ Accesible para niños con necesidades especiales (TEA)  
✅ Persiste progreso del usuario  
✅ Soporta temas personalizables  
✅ Escalable para agregar nuevos módulos  

**Tecnologías clave:**
- Flutter + Dart
- Provider (State Management)
- SharedPreferences (Persistencia)
- CustomPaint (Gráficos eficientes)
- Drag & Drop, Animaciones 3D, Audio

---
 
**Última actualización:** 10 de Diciembre de 2025
