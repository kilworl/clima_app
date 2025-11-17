// test/ui_error_429_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:clima_app/features/weather/presentation/page/weather_home_page.dart';
import 'package:clima_app/common/providers.dart';
import 'package:clima_app/core/exceptions.dart';
import 'package:clima_app/core/app_config.dart';
import 'package:clima_app/core/l10n/app_localizations.dart';
import 'package:clima_app/features/weather/data/models/weather_day.dart';

void main() {
  testWidgets('shows friendly message for 429 in days', (tester) async {
    final overrideDays = FutureProvider<List<WeatherDay>>((ref) async {
      throw HttpRequestException(statusCode: 429, body: '');
    });
    final appConfig = const AppConfig(
      environment: 'test',
      apiKey: 'TEST',
      baseUrl: 'https://example.test',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appConfigProvider.overrideWithValue(appConfig),
          last5DaysProvider.overrideWith((ref) async {
            throw HttpRequestException(statusCode: 429, body: '');
          }),
          isOnlineProvider.overrideWithValue(true),
        ],
        child: MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en'),
            Locale('es'),
          ],
          home: const WeatherHomePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Se alcanzó el límite diario'), findsOneWidget);
  });
}
