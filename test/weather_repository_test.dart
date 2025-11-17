// test/weather_repository_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:clima_app/features/weather/data/weather_repository.dart'
    as data_repo;
import 'package:clima_app/features/weather/data/weather_api_client.dart';
import 'package:clima_app/core/exceptions.dart';
import 'package:logger/logger.dart';

class MockWeatherApiClient extends Mock implements WeatherApiClient {}

Map<String, dynamic> timelineJson() => {
  "days": List.generate(
    6,
    (i) => {
      "datetime": "2025-11-${(16 + i).toString().padLeft(2, '0')}",
      "temp": 27.0 + i,
      "tempmax": 32.0,
      "tempmin": 25.0,
      "description": "Cloudy with possible storms.",
    },
  ),
};

Map<String, dynamic> eventsJson() => {
  "events": [
    {
      "name": "Storm",
      "type": "storm",
      "start": "2025-11-16T00:00:00Z",
      "end": "2025-11-16T01:00:00Z",
      "severity": "high",
      "description": "desc",
    },
  ],
};

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('getLast5Days returns 5 days', () async {
    final api = MockWeatherApiClient();
    when(() => api.languageCode).thenReturn('en');
    when(
      () => api.getLast30DaysTimeline(any()),
    ).thenAnswer((_) async => timelineJson());
    final repo = data_repo.WeatherRepositoryImpl(
      api,
      Logger(level: Level.nothing),
    );
    final result = await repo.getLast5Days('Cartagena,CO');
    expect(result.length, 5);
  });

  test('getLast5Days falls back to cache on error', () async {
    var api = MockWeatherApiClient();
    when(() => api.languageCode).thenReturn('en');
    when(
      () => api.getLast30DaysTimeline(any()),
    ).thenAnswer((_) async => timelineJson());
    var repo = data_repo.WeatherRepositoryImpl(
      api,
      Logger(level: Level.nothing),
    );
    await repo.getLast5Days('Cartagena,CO');

    api = MockWeatherApiClient();
    when(() => api.languageCode).thenReturn('en');
    when(
      () => api.getLast30DaysTimeline(any()),
    ).thenThrow(HttpRequestException(statusCode: 429, body: ''));
    repo = data_repo.WeatherRepositoryImpl(api, Logger(level: Level.nothing));
    final result = await repo.getLast5Days('Cartagena,CO');
    expect(result.length, 5);
  });

  test('getLast5Days rethrows when no cache', () async {
    final api = MockWeatherApiClient();
    when(() => api.languageCode).thenReturn('en');
    when(
      () => api.getLast30DaysTimeline(any()),
    ).thenThrow(HttpRequestException(statusCode: 500, body: ''));
    final repo = data_repo.WeatherRepositoryImpl(
      api,
      Logger(level: Level.nothing),
    );
    expect(
      () => repo.getLast5Days('Cartagena,CO'),
      throwsA(isA<HttpRequestException>()),
    );
  });

  test('getEvents returns events', () async {
    final api = MockWeatherApiClient();
    when(() => api.languageCode).thenReturn('en');
    when(() => api.getEvents(any())).thenAnswer((_) async => eventsJson());
    final repo = data_repo.WeatherRepositoryImpl(
      api,
      Logger(level: Level.nothing),
    );
    final result = await repo.getEvents('Cartagena,CO');
    expect(result.length, 1);
  });

  test('getEvents falls back to cache on error', () async {
    var api = MockWeatherApiClient();
    when(() => api.languageCode).thenReturn('en');
    when(() => api.getEvents(any())).thenAnswer((_) async => eventsJson());
    var repo = data_repo.WeatherRepositoryImpl(
      api,
      Logger(level: Level.nothing),
    );
    await repo.getEvents('Cartagena,CO');

    api = MockWeatherApiClient();
    when(() => api.languageCode).thenReturn('en');
    when(
      () => api.getEvents(any()),
    ).thenThrow(HttpRequestException(statusCode: 429, body: ''));
    repo = data_repo.WeatherRepositoryImpl(api, Logger(level: Level.nothing));
    final result = await repo.getEvents('Cartagena,CO');
    expect(result.length, 1);
  });
}
