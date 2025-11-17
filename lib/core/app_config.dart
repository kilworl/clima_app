import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppConfig {
  final String environment; // 'dev' o 'prod'
  final String apiKey;
  final String baseUrl;

  const AppConfig({
    required this.environment,
    required this.apiKey,
    required this.baseUrl,
  });
}

/// Se sobreescribe en main_dev.dart y main_prod.dart
final appConfigProvider = Provider<AppConfig>((ref) {
  throw UnimplementedError('AppConfig no ha sido configurado');
});
