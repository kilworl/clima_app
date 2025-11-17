import '../../../core/app_config.dart';
import '../../../core/http_client.dart';
import 'package:logger/logger.dart';

class WeatherApiClient {
  final AppConfig config;
  final HttpClient httpClient;
  final String languageCode;
  final Logger logger;

  WeatherApiClient({required this.config, required this.httpClient, required this.languageCode, required this.logger});

  /// Timeline para la ubicación. El repo toma solo 5 días.
  /// Soporta "Ciudad,PAIS" o "lat,lon" (ej: "37.4219983,-122.084").
  Future<Map<String, dynamic>> getLast30DaysTimeline(String location) async {
    final uri = Uri.parse('${config.baseUrl}/services/timeline/$location')
        .replace(
          queryParameters: {
            'key': config.apiKey,
            'unitGroup': 'metric',
            'lang': languageCode,
            'include': 'days,current',
            'contentType': 'json',
          },
        );

    final sanitized = uri.replace(queryParameters: {
      ...uri.queryParameters,
      'key': '***',
    });
    logger.d('GET ' + sanitized.toString());
    return httpClient.getJson(uri);
  }

  /// Eventos de clima (hail, storm, etc.)
  Future<Map<String, dynamic>> getEvents(String location, {int days = 30}) async {
    final uri = Uri.parse('${config.baseUrl}/services/timeline/$location/last${days}days')
        .replace(
          queryParameters: {
            'key': config.apiKey,
            'unitGroup': 'metric',
            'lang': languageCode,
            'include': 'events',
            'contentType': 'json',
          },
        );

    final sanitized = uri.replace(queryParameters: {
      ...uri.queryParameters,
      'key': '***',
    });
    logger.d('GET ' + sanitized.toString());
    return httpClient.getJson(uri);
  }
}
