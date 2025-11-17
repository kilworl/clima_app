import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/app_config.dart';
import 'core/app_config.dart' show appConfigProvider;

void main() {
  const apiKey = String.fromEnvironment(
    'API_KEY',
    // defaultValue: 'B93G4UJHSAT45SK4BKECUVSNC',
    defaultValue: '9SX7B8FQPKDC82C2U7SHXCP5E',
  );
  const baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue:
        'https://weather.visualcrossing.com/VisualCrossingWebServices/rest',
  );

  const config = AppConfig(
    environment: 'prod',
    apiKey: apiKey,
    baseUrl: baseUrl,
  );

  runApp(
    ProviderScope(
      overrides: [appConfigProvider.overrideWithValue(config)],
      child: const MyApp(),
    ),
  );
}
