// ============================================================================
// IMPORTS - Librerías necesarias para la aplicación
// ============================================================================

// Material: Contiene todos los widgets de diseño Material (botones, cards, etc.)
import 'package:flutter/material.dart';

// HTTP: Permite hacer peticiones a APIs (GET, POST, etc.)
import 'package:http/http.dart' as http;

// Convert: Permite convertir JSON a objetos Dart y viceversa
import 'dart:convert';

// ============================================================================
// FUNCIÓN MAIN - Punto de entrada de la aplicación
// ============================================================================
// Esta es la primera función que se ejecuta cuando inicia la app
void main() {
  runApp(const MyApp()); // Inicia la aplicación con el widget MyApp
}

// ============================================================================
// CLASE MyApp - Widget raíz de la aplicación (StatelessWidget)
// ============================================================================
// StatelessWidget: Widget que NO cambia su estado, es inmutable
// Esta clase configura toda la aplicación (tema, título, página inicial)
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MaterialApp: Widget que envuelve toda la aplicación con Material Design
    return MaterialApp(
      title: 'Mars Curiosity Rover Photos',

      // Theme: Define los colores y estilos de toda la aplicación
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true, // Usa la última versión de Material Design
      ),

      // home: Define la pantalla inicial que se mostrará al abrir la app
      home: const MyHomePage(title: 'Mars Curiosity Rover Photos'),
    );
  }
}

// ============================================================================
// CLASE MarsPhoto - Modelo de datos para una foto de Marte
// ============================================================================
// Esta clase representa una foto individual del rover Curiosity
// Contiene toda la información que viene de la API
class MarsPhoto {
  // Propiedades finales (no se pueden cambiar después de crear el objeto)
  final int id; // ID único de la foto
  final String imgSrc; // URL de la imagen
  final String earthDate; // Fecha en la Tierra cuando se tomó la foto
  final String cameraName; // Código corto de la cámara (ej: FHAZ)
  final String cameraFullName; // Nombre completo de la cámara

  // Constructor: Inicializa todas las propiedades
  // 'required' significa que estos valores son obligatorios
  MarsPhoto({
    required this.id,
    required this.imgSrc,
    required this.earthDate,
    required this.cameraName,
    required this.cameraFullName,
  });

  // Factory Constructor: Crea un objeto MarsPhoto desde JSON
  // Esto convierte la respuesta de la API en un objeto Dart
  factory MarsPhoto.fromJson(Map<String, dynamic> json) {
    return MarsPhoto(
      id: json['id'], // Extrae el ID del JSON
      imgSrc: json['img_src'], // Extrae la URL de la imagen
      earthDate: json['earth_date'], // Extrae la fecha
      cameraName: json['camera']['name'], // Accede a datos anidados
      cameraFullName: json['camera']['full_name'],
    );
  }
}

// ============================================================================
// CLASE NasaApiService - Servicio para comunicarse con la API de NASA
// ============================================================================
// Esta clase maneja todas las peticiones HTTP a la API
// Es una clase estática (no necesita instanciarse)
class NasaApiService {
  // Constantes de configuración de la API
  static const String apiKey =
      'ywXE9oEpcNctR69LPpoQWpzX7tA1tzIUTHmCQugw'; // API Key de NASA
  static const String baseUrl = 'https://rovers.nebulum.one/api/v1';

  // -------------------------------------------------------------------------
  // MÉTODO fetchPhotos: Obtiene fotos del Curiosity por fecha
  // -------------------------------------------------------------------------
  // Future: Indica que es una operación asíncrona (toma tiempo)
  // async/await: Permiten esperar la respuesta sin bloquear la app
  static Future<List<MarsPhoto>> fetchPhotos(String earthDate) async {
    // Uri.parse: Construye la URL completa con los parámetros
    final url = Uri.parse(
      '$baseUrl/rovers/curiosity/photos?earth_date=$earthDate&api_key=$apiKey',
    );

    // 🔍 DEBUG: Imprime información en la consola para debugging
    print('═══════════════════════════════════════');
    print('🚀 URL solicitada: $url');
    print('📅 Fecha enviada: $earthDate');
    print('═══════════════════════════════════════');

    // try-catch: Maneja errores que puedan ocurrir durante la petición
    try {
      // http.get: Hace una petición GET a la API (await espera la respuesta)
      final response = await http.get(url);

      // Imprime el código de respuesta HTTP (200 = éxito)
      print('📊 Status Code: ${response.statusCode}');
      if (response.statusCode != 200) {
        print('❌ Response Body: ${response.body}');
      }

      // Verifica si la petición fue exitosa (código 200)
      if (response.statusCode == 200) {
        // json.decode: Convierte el JSON string en un Map de Dart
        final Map<String, dynamic> data = json.decode(response.body);

        // Extrae la lista de fotos del Map
        final List<dynamic> photosJson = data['photos'];

        // Si no hay fotos, retorna una lista vacía
        if (photosJson.isEmpty) {
          print('⚠️ La API respondió OK pero sin fotos');
          return [];
        }

        print('✅ Fotos encontradas: ${photosJson.length}');

        // map: Transforma cada elemento del JSON en un objeto MarsPhoto
        // toList: Convierte el resultado en una List<MarsPhoto>
        return photosJson
            .map((photoJson) => MarsPhoto.fromJson(photoJson))
            .toList();
      } else if (response.statusCode == 404) {
        // 404: No se encontró el recurso (probablemente no hay fotos)
        print('⚠️ 404 - No hay fotos para esta fecha');
        return [];
      } else {
        // Cualquier otro código de error lanza una excepción
        throw Exception('Error al cargar fotos: ${response.statusCode}');
      }
    } catch (e) {
      // catch: Captura cualquier error y lo imprime
      print('❌ Error completo: $e');
      throw Exception('Error de conexión: $e');
    }
  }
}

// ============================================================================
// CLASE MyHomePage - Página principal (StatefulWidget)
// ============================================================================
// StatefulWidget: Widget que PUEDE cambiar su estado (es mutable)
// Esta clase contiene la pantalla principal con el formulario y las fotos
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title; // Título que se mostrará en el AppBar

  @override
  // createState: Crea el objeto de estado asociado a este widget
  State<MyHomePage> createState() => _MyHomePageState();
}

// ============================================================================
// CLASE _MyHomePageState - Estado de MyHomePage
// ============================================================================
// Esta clase contiene toda la lógica y el estado que puede cambiar
// El guión bajo (_) significa que es privada (solo se usa en este archivo)
class _MyHomePageState extends State<MyHomePage> {
  // -------------------------------------------------------------------------
  // VARIABLES DE ESTADO
  // -------------------------------------------------------------------------
  // Estas variables controlan qué se muestra en la pantalla

  DateTime?
  _selectedDate; // Fecha seleccionada por el usuario (? = puede ser null)
  bool _showPhotos = false; // Controla si mostramos fotos o formulario
  bool _isLoading = false; // Indica si estamos cargando datos
  String? _errorMessage; // Mensaje de error (si hay alguno)
  List<MarsPhoto> _photos = []; // Lista de fotos obtenidas de la API

  // -------------------------------------------------------------------------
  // MÉTODO _selectDate: Abre el selector de fecha
  // -------------------------------------------------------------------------
  Future<void> _selectDate(BuildContext context) async {
    // showDatePicker: Muestra un diálogo nativo para seleccionar fecha
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime(2024, 1, 1), // Fecha inicial
      firstDate: DateTime(
        2012,
        8,
        6,
      ), // Primera fecha válida (aterrizaje del Curiosity)
      lastDate: DateTime.now(), // Última fecha válida (hoy)
    );

    // Si el usuario seleccionó una fecha diferente
    if (picked != null && picked != _selectedDate) {
      // setState: Notifica a Flutter que debe redibujar el widget
      setState(() {
        _selectedDate = picked; // Actualiza la fecha seleccionada
      });
    }
  }

  // -------------------------------------------------------------------------
  // MÉTODO _formatDate: Formatea una fecha a string YYYY-MM-DD
  // -------------------------------------------------------------------------
  String _formatDate(DateTime date) {
    // padLeft: Agrega ceros a la izquierda si el número es menor a 2 dígitos
    // Ejemplo: 3 se convierte en "03"
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // -------------------------------------------------------------------------
  // MÉTODO _onSubmit: Maneja el clic en el botón "Buscar Fotos"
  // -------------------------------------------------------------------------
  Future<void> _onSubmit() async {
    // Valida que se haya seleccionado una fecha
    if (_selectedDate == null) {
      // ScaffoldMessenger: Muestra mensajes temporales en pantalla
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona una fecha'),
          backgroundColor: Colors.orange,
        ),
      );
      return; // Sale del método si no hay fecha
    }

    // Actualiza el estado para mostrar el indicador de carga
    setState(() {
      _isLoading = true; // Activa el indicador de carga
      _showPhotos = true; // Cambia a la vista de fotos
      _errorMessage = null; // Limpia errores previos
      _photos = []; // Limpia fotos previas
    });

    try {
      // Formatea la fecha y hace la petición a la API
      final String formattedDate = _formatDate(_selectedDate!);
      final photos = await NasaApiService.fetchPhotos(formattedDate);

      // Actualiza el estado con los resultados
      setState(() {
        _photos = photos; // Guarda las fotos obtenidas
        _isLoading = false; // Desactiva el indicador de carga

        // Si no hay fotos, muestra un mensaje
        if (photos.isEmpty) {
          _errorMessage =
              'No se encontraron fotos para esta fecha.\nIntenta con otra fecha.';
        }
      });
    } catch (e) {
      // Si hay un error, actualiza el estado con el mensaje de error
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  // -------------------------------------------------------------------------
  // MÉTODO build: Construye la interfaz visual
  // -------------------------------------------------------------------------
  // Este método se llama cada vez que cambia el estado
  @override
  Widget build(BuildContext context) {
    // Scaffold: Estructura básica de una pantalla (AppBar + Body)
    return Scaffold(
      // -----------------------------------------------------------------------
      // APPBAR: Barra superior de la aplicación
      // -----------------------------------------------------------------------
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(
          widget.title,
        ), // widget. accede a propiedades del StatefulWidget
        // leading: Widget que aparece al inicio del AppBar (izquierda)
        // Muestra botón de retroceso solo cuando estamos viendo fotos
        leading: _showPhotos
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  // Vuelve a la vista del formulario
                  setState(() {
                    _showPhotos = false;
                    _photos = [];
                    _errorMessage = null;
                  });
                },
              )
            : null, // null = no mostrar nada
      ),

      // -----------------------------------------------------------------------
      // BODY: Contenido principal de la pantalla
      // -----------------------------------------------------------------------
      // Operador ternario: condición ? siVerdadero : siFalso
      // Muestra fotos o formulario dependiendo del estado
      body: _showPhotos ? _buildPhotosView() : _buildFormView(),
    );
  }

  // ===========================================================================
  // MÉTODO _buildFormView: Construye la vista del formulario
  // ===========================================================================
  // Este widget muestra el selector de fecha y el botón de búsqueda
  Widget _buildFormView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0), // Espaciado alrededor
        child: Form(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center, // Centra verticalmente
            children: [
              // Logo de NASA
              Image.network(
                'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e5/NASA_logo.svg/1224px-NASA_logo.svg.png',
                height: 80,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return SizedBox(
                    height: 80,
                    child: Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  // Si falla la carga, muestra el icono del cohete como fallback
                  return const Icon(
                    Icons.rocket_launch,
                    size: 80,
                    color: Colors.deepOrange,
                  );
                },
              ),
              const SizedBox(height: 20), // Espacio vertical
              // Texto instructivo
              const Text(
                'Selecciona una fecha para ver\nfotos del Rover Curiosity',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 30),

              // ---------------------------------------------------------------
              // CAMPO DE FECHA (TextFormField)
              // ---------------------------------------------------------------
              TextFormField(
                readOnly: true, // No se puede escribir, solo seleccionar fecha
                decoration: InputDecoration(
                  labelText: 'Fecha',
                  hintText: _selectedDate == null
                      ? 'Selecciona una fecha'
                      : _formatDate(_selectedDate!),
                  suffixIcon: const Icon(
                    Icons.calendar_today,
                  ), // Icono de calendario
                  border:
                      const OutlineInputBorder(), // Borde alrededor del campo
                  filled: true, // Rellena el fondo
                ),
                onTap: () => _selectDate(context), // Al tocar, abre el selector
              ),
              const SizedBox(height: 20),

              // ---------------------------------------------------------------
              // BOTÓN DE BÚSQUEDA (ElevatedButton)
              // ---------------------------------------------------------------
              ElevatedButton.icon(
                onPressed: _onSubmit, // Función que se ejecuta al presionar
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15,
                  ),
                  backgroundColor: Colors.deepOrange, // Color de fondo
                  foregroundColor: Colors.white, // Color del texto
                ),
                icon: const Icon(Icons.search), // Icono de búsqueda
                label: const Text(
                  'Buscar Fotos',
                  style: TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(height: 30),

              // Texto informativo
              Text(
                'Curiosity aterrizó en Marte\nel 6 de Agosto de 2012',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // MÉTODO _buildPhotosView: Construye la vista de fotos
  // ===========================================================================
  // Este widget maneja tres estados: cargando, error, y éxito con fotos
  Widget _buildPhotosView() {
    // -------------------------------------------------------------------------
    // ESTADO 1: CARGANDO
    // -------------------------------------------------------------------------
    // Muestra un indicador de carga mientras se obtienen las fotos
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(), // Círculo animado de carga
            SizedBox(height: 20),
            Text('Cargando fotos de Marte...', style: TextStyle(fontSize: 16)),
          ],
        ),
      );
    }

    // -------------------------------------------------------------------------
    // ESTADO 2: ERROR
    // -------------------------------------------------------------------------
    // Muestra un mensaje de error si algo salió mal
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 80, color: Colors.red),
              const SizedBox(height: 20),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _showPhotos = false;
                    _errorMessage = null;
                  });
                },
                child: const Text('Volver'),
              ),
            ],
          ),
        ),
      );
    }

    // -------------------------------------------------------------------------
    // ESTADO 3: ÉXITO - MOSTRAR FOTOS
    // -------------------------------------------------------------------------
    return Column(
      children: [
        // -------------------------------------------------------------------
        // HEADER: Información de la búsqueda
        // -------------------------------------------------------------------
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.deepOrange.shade50,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Columna con la fecha seleccionada
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Fecha:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(_formatDate(_selectedDate!)),
                ],
              ),
              // Contador de fotos encontradas
              Text(
                '${_photos.length} fotos encontradas',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),

        // -------------------------------------------------------------------
        // LISTA DE FOTOS (ListView.builder)
        // -------------------------------------------------------------------
        // Expanded: Hace que el ListView ocupe todo el espacio disponible
        Expanded(
          // ListView.builder: Crea una lista scrolleable eficiente
          // Solo construye los elementos visibles en pantalla
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: _photos.length, // Número total de elementos
            // itemBuilder: Función que construye cada elemento de la lista
            itemBuilder: (context, index) {
              final photo = _photos[index]; // Obtiene la foto en esta posición

              // Card: Widget con sombra y bordes redondeados
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                elevation: 4, // Altura de la sombra
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // -------------------------------------------------------
                    // IMAGEN DE LA FOTO
                    // -------------------------------------------------------
                    ClipRRect(
                      // BorderRadius: Redondea las esquinas superiores
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12),
                      ),
                      // Image.network: Carga imagen desde internet
                      child: Image.network(
                        photo.imgSrc, // URL de la imagen
                        fit: BoxFit.cover, // Cubre todo el espacio
                        width: double.infinity, // Ancho completo
                        height: 300,

                        // loadingBuilder: Widget que se muestra mientras carga
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return SizedBox(
                            height: 300,
                            child: Center(
                              child: CircularProgressIndicator(
                                // Muestra progreso de descarga
                                value:
                                    loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                    : null,
                              ),
                            ),
                          );
                        },

                        // errorBuilder: Widget que se muestra si falla la carga
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 300,
                            color: Colors.grey[300],
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.broken_image,
                                  size: 80,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 10),
                                Text('Error al cargar imagen'),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                    // -------------------------------------------------------
                    // INFORMACIÓN DE LA FOTO
                    // -------------------------------------------------------
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Nombre de la cámara con icono
                          Row(
                            children: [
                              const Icon(
                                Icons.camera_alt,
                                size: 20,
                                color: Colors.deepOrange,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  photo.cameraFullName,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Código de la cámara
                          Text(
                            'Código de cámara: ${photo.cameraName}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[700],
                            ),
                          ),
                          const SizedBox(height: 4),

                          // ID único de la foto
                          Text(
                            'ID de foto: ${photo.id}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// FIN DEL ARCHIVO
// ============================================================================
// RESUMEN DE CONCEPTOS CLAVE:
//
// 1. StatelessWidget vs StatefulWidget:
//    - StatelessWidget: No cambia (ej: MyApp)
//    - StatefulWidget: Puede cambiar con setState (ej: MyHomePage)
//
// 2. async/await: Para operaciones que toman tiempo (API calls)
//
// 3. setState: Notifica a Flutter que debe redibujar el widget
//
// 4. Scaffold: Estructura básica de una pantalla (AppBar + Body)
//
// 5. ListView.builder: Lista eficiente para muchos elementos
//
// 6. Future<T>: Representa un valor que estará disponible en el futuro
//
// 7. try-catch: Manejo de errores
//
// 8. JSON parsing: Convertir datos de API en objetos Dart
//
// ============================================================================
