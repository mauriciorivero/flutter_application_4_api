# NASA Mars Rover Photos API - Información

## 🚀 Descripción
Esta aplicación muestra fotos reales del Rover Curiosity en Marte usando la API oficial de NASA.

## 🔑 API Key

### Actualmente usando DEMO_KEY
La aplicación está configurada con `DEMO_KEY`, que tiene límites:
- **30 solicitudes por hora**
- **50 solicitudes por día**

### Obtener tu propia API Key (GRATIS)
Para uso sin límites, obtén tu propia API key:

1. Visita: https://api.nasa.gov/
2. Completa el formulario con tu email
3. Recibirás la API key al instante por email
4. Reemplaza `DEMO_KEY` en el código por tu API key

**Ubicación en el código:**
```dart
// En lib/main.dart, línea ~55
class NasaApiService {
  static const String apiKey = 'DEMO_KEY'; // ⬅️ Cambia esto por tu API key
  ...
}
```

## 📅 Fechas Importantes

- **Aterrizaje del Curiosity**: 6 de Agosto de 2012
- **Rango de fechas válidas**: Desde 2012-08-06 hasta hoy
- No todas las fechas tienen fotos disponibles

## 🎯 Características Implementadas

✅ Selector de fecha con límites apropiados
✅ Búsqueda de fotos reales del Curiosity
✅ Lista de fotos con scroll
✅ Información de cada foto:
  - Nombre completo de la cámara
  - Código de la cámara
  - ID único de la foto
✅ Manejo de estados:
  - Loading (cargando)
  - Error (sin conexión o sin fotos)
  - Success (fotos encontradas)
✅ Navegación entre vistas

## 📱 Cómo Usar

1. Ejecuta la aplicación:
   ```bash
   flutter run
   ```

2. Selecciona una fecha del calendario

3. Presiona "Buscar Fotos"

4. Explora las fotos de Marte!

## 🎨 Cámaras del Curiosity

El rover tiene múltiples cámaras, verás fotos de:
- **FHAZ**: Front Hazard Avoidance Camera
- **RHAZ**: Rear Hazard Avoidance Camera
- **MAST**: Mast Camera
- **CHEMCAM**: Chemistry and Camera Complex
- **MAHLI**: Mars Hand Lens Imager
- **MARDI**: Mars Descent Imager
- **NAVCAM**: Navigation Camera

## 💡 Sugerencias de Fechas

Algunas fechas con muchas fotos:
- 2012-08-06 (primer día en Marte)
- 2015-02-03
- 2020-07-27
- 2024-01-15

## 🛠️ Tecnologías Usadas

- Flutter 3.9.2+
- Dart
- HTTP package para llamadas a API
- Material Design 3
- NASA Mars Rover Photos API

## 📊 Estructura del Código

```
lib/main.dart
├── MyApp (MaterialApp)
├── MarsPhoto (Modelo de datos)
├── NasaApiService (Servicio API)
└── MyHomePage (Vista principal)
    ├── _buildFormView() - Formulario de búsqueda
    └── _buildPhotosView() - Lista de fotos
```

## 🌐 Endpoint Utilizado

```
GET https://api.nasa.gov/mars-photos/api/v1/rovers/curiosity/photos
Parameters:
  - earth_date: YYYY-MM-DD
  - api_key: tu_api_key
```

## 📝 Próximas Mejoras Posibles

- [ ] Agregar otros rovers (Perseverance, Opportunity, Spirit)
- [ ] Filtro por tipo de cámara
- [ ] Vista de detalle de cada foto (pantalla completa)
- [ ] Guardar fotos favoritas
- [ ] Compartir fotos
- [ ] Búsqueda por Sol (día marciano)
- [ ] Caché de imágenes para offline

---

**Desarrollado con ❤️ usando Flutter y NASA Open APIs**

