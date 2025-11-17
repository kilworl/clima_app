import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';
import 'package:latlong2/latlong.dart';
import 'dart:convert';

import '../core/app_config.dart';
import '../core/http_client.dart';
import '../features/weather/data/models/weather_day.dart';
import '../features/weather/data/models/weather_event.dart';
import '../features/weather/data/weather_api_client.dart';
import '../features/weather/data/weather_repository.dart';
import '../features/weather/domain/repositories/weather_repository.dart' as domain;

/// Http simple
final httpClientProvider = Provider<HttpClient>((ref) {
  return HttpClient();
});

final loggerProvider = Provider<Logger>((ref) {
  final config = ref.watch(appConfigProvider);
  return Logger(
    level: config.environment == 'dev' ? Level.debug : Level.warning,
    printer: PrettyPrinter(),
  );
});

/// Cliente de API
final weatherApiClientProvider = Provider<WeatherApiClient>((ref) {
  final config = ref.watch(appConfigProvider);
  final http = ref.watch(httpClientProvider);
  final locale = ref.watch(appLocaleProvider);
  return WeatherApiClient(
    config: config,
    httpClient: http,
    languageCode: locale.languageCode,
    logger: ref.watch(loggerProvider),
  );
});

/// Repositorio
final weatherRepositoryProvider = Provider<domain.WeatherRepository>((ref) {
  final api = ref.watch(weatherApiClientProvider);
  final logger = ref.watch(loggerProvider);
  return WeatherRepositoryImpl(api, logger);
});

/// Conectividad: ahora es Stream<List<ConnectivityResult>>
final connectivityStatusProvider = StreamProvider<List<ConnectivityResult>>((
  ref,
) {
  final connectivity = Connectivity();
  // Escuchamos cambios de conectividad (wifi, móvil, none, etc.)
  return connectivity.onConnectivityChanged;
});

/// true = online, false = offline
final isOnlineProvider = Provider<bool>((ref) {
  final statusAsync = ref.watch(connectivityStatusProvider);
  final results = statusAsync.value;

  if (results == null) return true;

  final hasConnection = results.any((r) => r != ConnectivityResult.none);

  return hasConnection;
});

/// Coordenadas a partir de la ubicación actual (lat,lon directo o geocodificando via API)
final coordinatesProvider = FutureProvider<LatLng?>((ref) async {
  final api = ref.watch(weatherApiClientProvider);
  final loc = ref.watch(locationProvider);
  final parts = loc.split(',');
  final lat = parts.isNotEmpty ? double.tryParse(parts[0]) : null;
  final lon = parts.length > 1 ? double.tryParse(parts[1]) : null;
  if (lat != null && lon != null) {
    return LatLng(lat, lon);
  }
  try {
    // Intentamos usar cache previo del repo (si existe)
    final sanitized = loc.replaceAll(' ', '_');
    final lang = api.languageCode;
    final key = 'cache_last5_${sanitized}_$lang';
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(key);
    if (text != null) {
      final decoded = jsonDecode(text);
      final jsonMap = Map<String, dynamic>.from(decoded);
      final cLat = (jsonMap['latitude'] as num?)?.toDouble();
      final cLon = (jsonMap['longitude'] as num?)?.toDouble();
      if (cLat != null && cLon != null) return LatLng(cLat, cLon);
    }
  } catch (_) {}

  try {
    final response = await api.getLast30DaysTimeline(loc);
    final cLat = (response['latitude'] as num?)?.toDouble();
    final cLon = (response['longitude'] as num?)?.toDouble();
    if (cLat != null && cLon != null) return LatLng(cLat, cLon);
  } catch (_) {}
  return null;
});

class LocaleNotifier extends Notifier<Locale> {
  static const _key = 'app_locale';

  @override
  Locale build() {
    _loadFromStorage();
    return const Locale('es');
  }

  Future<void> _loadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_key);
    if (code != null) {
      state = Locale(code);
    }
  }

  Future<void> setLocale(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, code);
    state = Locale(code);
  }
}

final appLocaleProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

/// Ubicación actual (texto tipo "Cartagena,CO" o "lat,lon")
class LocationNotifier extends Notifier<String> {
  @override
  String build() => 'Cartagena,CO';

  void setLocation(String value) {
    if (state == value) return;
    state = value;
  }
}

final locationProvider = NotifierProvider<LocationNotifier, String>(
  LocationNotifier.new,
);

class ThemeModeNotifier extends Notifier<String> {
  static const _key = 'app_theme_mode';

  @override
  String build() {
    _loadFromStorage();
    return 'default';
  }

  Future<void> _loadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final val = prefs.getString(_key);
    if (val != null) {
      state = val;
    }
  }

  Future<void> setMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode);
    state = mode;
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, String>(
  ThemeModeNotifier.new,
);

/// Últimos 5 días
final last5DaysProvider = FutureProvider<List<WeatherDay>>((ref) {
  final repo = ref.watch(weatherRepositoryProvider);
  final location = ref.watch(locationProvider);
  return repo.getLast5Days(location);
});

/// Eventos para la ubicación
final weatherEventsProvider = FutureProvider<List<WeatherEvent>>((ref) {
  final repo = ref.watch(weatherRepositoryProvider);
  final location = ref.watch(locationProvider);
  return repo.getEvents(location);
});
