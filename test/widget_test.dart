import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:clima_app/app.dart';
import 'package:clima_app/core/app_config.dart';
import 'package:clima_app/common/providers.dart';
import 'package:clima_app/features/weather/domain/repositories/weather_repository.dart' as domain;
import 'package:clima_app/features/weather/data/models/weather_day.dart';
import 'package:clima_app/features/weather/data/models/weather_event.dart';

class _FakeWeatherRepository implements domain.WeatherRepository {
  @override
  Future<List<WeatherDay>> getLast5Days(String location) async => <WeatherDay>[];
  @override
  Future<List<WeatherEvent>> getEvents(String location) async => <WeatherEvent>[];
}

void main() {
  testWidgets('App smoke test: builds home without network', (WidgetTester tester) async {
    final appConfig = const AppConfig(
      environment: 'test',
      apiKey: 'TEST',
      baseUrl: 'https://example.test',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appConfigProvider.overrideWithValue(appConfig),
          weatherRepositoryProvider.overrideWithValue(_FakeWeatherRepository()),
        ],
        child: const MyApp(),
      ),
    );

    await tester.pumpAndSettle(const Duration(milliseconds: 200));

    expect(find.byIcon(Icons.star_border), findsWidgets);
  });
}
