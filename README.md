# Aplicación del Clima (Flutter)

**Resumen**
- App móvil (Android/iOS) en Flutter que muestra eventos meteorológicos y el clima de los últimos 5 días usando VisualCrossing Weather API.
- Soporte de dos flavors: `dev` y `prod`, con recursos e íconos diferenciados.
- Localización en español e inglés, sistema métrico por defecto.
- Mapa integrado con `flutter_map` y tiles dinámicos según modo de tema (día/noche).
- Persistencia ligera con `SharedPreferences` para favoritos y caché de API con TTL.
- Estado con Riverpod y adaptaciones de UI por tema (día/noche/predeterminado).
- Pruebas unitarias y de widget para repositorio y eventos favoritos.

**Características**
- Eventos: lista y detalle con severidad, tipo e iconografía. Favoritos con persistencia y notificación inmediata.
- Últimos 5 días: “Hoy” con aro animado, métricas inferiores, y lista diaria con estilo profesional.
- Búsqueda: texto libre (“Ciudad,PAIS”) y coordenadas (`lat,lon`). Botón “Mi ubicación” (Geolocator).
- Mapa: muestra coordenadas detectadas o geocodificadas; tiles OSM claros en día y Carto Dark en noche.
- Flavors `dev`/`prod`: nombres y recursos diferenciados para cada plataforma.
- Modo offline: banner de conexión y fallback a datos cacheados cuando falla la red o se alcanza límite (429).

**Arquitectura**
- **Presentación**: Widgets y páginas en `lib/features/weather/presentation/...`, UI con estados observados vía Riverpod.
- **Datos**:
  - `WeatherApiClient`: construye endpoints (`timeline` y `events` con `last{days}days`).
  - `WeatherRepository`: lógica de negocio, caché con TTL, fallback en offline/429.
  - Modelos: `WeatherDay`, `WeatherEvent`.
- **Estado/DI (Riverpod)**: providers en `lib/common/providers.dart` para cliente HTTP, API, repositorio, conectividad, localización, tema y coordenadas.
- **Localización**: `lib/core/l10n/app_localizations.dart` con `supportedLocales` `es`/`en`.

**Por qué SharedPreferences y no Realm**
- **Simplicidad y tamaño binario**: Realm añade binarios grandes y configuración extra. Para caché de respuestas y un set de IDs, `SharedPreferences` es suficiente y más liviano.
- **Compatibilidad**: versiones del plugin Realm han presentado incompatibilidades con nuevas versiones de Flutter/Dart. Evitar dependencias sensibles reduce fricción en CI/CD y actualizaciones.
- **Caso de uso**: el almacenamiento requerido es pequeño y no relacional (cache TTL, favoritos). Realm es más útil cuando se necesitan consultas complejas, relaciones y sincronización sofisticada.
- **Optimización**: con TTL, fallback y Riverpod, el rendimiento es sólido sin la sobrecarga de Realm.

**Mapa y Tema**
- Día/Predeterminado: tiles OSM estándar (`https://tile.openstreetmap.org/...`).
- Noche: tiles oscuros Carto (`https://{s}.basemaps.cartocdn.com/dark_all/...`).
- Color de textos y tarjetas se adapta automáticamente al modo elegido.

**Offline y Caché**
- Caché por `SharedPreferences` con TTL (~30 min).
- Fallback al caché si la red falla o si la API responde 429.
- Coordenadas: se intentan derivar del texto (“Ciudad,PAIS”) usando la respuesta timeline; si el campo de ubicación ya es `lat,lon`, se usa directamente.

**Favoritos**
- Estado con Riverpod (`favoriteEventsProvider`), persistencia con `SharedPreferences`.
- `EventItem` muestra estrella vacía/llena, cambio inmediato al pulsar y guardado en dispositivo.

**Pruebas**
- Unitarias de repositorio: éxitos, 429 y offline, validando caché y fallback (`test/weather_repository_test.dart`).
- Provider de favoritos: carga inicial, agregar/quitar, notificaciones a listeners, persistencia entre sesiones (`test/favorites_provider_test.dart`).
- Widget `EventItem`: interacción del botón de favoritos con estado fake y verificaciones robustas (`test/event_item_widget_test.dart`).
- UI 429: mensaje amigable cuando la API limita peticiones (`test/ui_error_429_test.dart`).

**Requisitos**
- Flutter 3.16+ (stable recomendado).
- Android SDK/iOS toolchain y emuladores/dispositivos configurados.
- API Key de VisualCrossing.

**Configuración**
- Variables por entorno (puedes pasarlas con `--dart-define`):
  - `API_KEY`: tu key de VisualCrossing
  - `BASE_URL`: `https://weather.visualcrossing.com/VisualCrossingWebServices/rest`
- Flavors y `AppConfig`:
  - `lib/main_dev.dart` y `lib/main_prod.dart` sobreescriben `appConfigProvider` con `environment`, `apiKey` y `baseUrl`.

**Cómo iniciar la app**
- Instalar dependencias: `flutter pub get`
- Desarrollo (Dev): `flutter run --flavor dev -t lib/main_dev.dart --dart-define=API_KEY=TU_KEY`
- Producción (Prod): `flutter run --flavor prod -t lib/main_prod.dart --dart-define=API_KEY=TU_KEY`
- iOS: seleccionar esquema `dev` o `prod` desde Xcode, o usar `flutter run` con `--flavor`.
- Ejecución de tests:
  - Todos: `flutter test`
  - Repositorio: `flutter test test/weather_repository_test.dart`
  - Favoritos (provider): `flutter test test/favorites_provider_test.dart`
  - `EventItem` (widget): `flutter test test/event_item_widget_test.dart`

**Uso**
- Buscar ubicación:
  - Escribe `Ciudad,PAIS` (ej. `Cartagena,CO`) o `lat,lon` (ej. `37.7749,-122.4194`).
  - Pulsa el ícono de búsqueda o Enter.
  - “Mi ubicación” utiliza `Geolocator` con `timeout` y fallback a `lastKnownPosition`.
- Navegación:
  - Tab “Pronóstico diario + Eventos”: clima actual, lista diaria y eventos.
  - Tab “Mapa”: coordenadas con marcador.
- Tema:
  - AppBar → ícono de tema: “Predeterminado”, “Modo día”, “Modo noche”.

**Accesibilidad**
- Tooltips en controles críticos (Favoritos, Idioma, Tema, Buscar).
- Contraste adaptado por modo de tema; textos visibles en Día/Noche.

**Limitaciones conocidas**
- Eventos meteorológicos dependen del historial de la ubicación; incluso con `last365days` puede no haber eventos para ciertas ciudades.
- En emuladores, el GPS puede no estar activo; habilita “Location” en “Extended controls” y envía una coordenada.

**Estructura de carpetas (clave)**
- `lib/app.dart`: MaterialApp y rutas.
- `lib/core/app_config.dart`: configuración de entorno (flavor).
- `lib/core/l10n/app_localizations.dart`: localización.
- `lib/common/providers.dart`: DI y estado global (API, repo, conectividad, localización, tema).
- `lib/features/weather/data/...`: API client, repositorio y modelos.
- `lib/features/weather/presentation/...`: UI de clima, eventos, mapa y favoritos.
- `test/...`: suite de pruebas.

**Comandos útiles**
- `flutter pub get`
- `flutter run --flavor dev -t lib/main_dev.dart --dart-define=API_KEY=TU_KEY`
- `flutter run --flavor dev -t lib/main_dev.dart`
- `flutter run --flavor prod -t lib/main_prod.dart --dart-define=API_KEY=TU_KEY`
- `flutter run --flavor prod -t lib/main_prod.dart`
- `flutter test`
- `flutter test --coverage`

**Solución de problemas**
- Ubicación: si el emulador se queda esperando, usa el botón para enviar ubicación en “Extended controls” > “Location” y verifica permisos de la app.
- 429 en API: espera unos minutos, usa otra API Key o confía en el cache TTL.
- Mapa: si no carga, verifica la conectividad y que `coordinatesProvider` resolvió lat/lon (puedes ingresar manualmente `lat,lon`).

