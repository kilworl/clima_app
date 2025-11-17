import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_config.dart';
import 'core/l10n/app_localizations.dart';
import 'common/providers.dart';
import 'features/weather/presentation/page/weather_home_page.dart';
import 'features/weather/presentation/page/weather_event_detail_page.dart';
import 'features/weather/presentation/page/favorites_page.dart';
import 'features/weather/presentation/page/map_page.dart';

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    final appLocale = ref.watch(appLocaleProvider);

    return MaterialApp(
      onGenerateTitle: (context) => context.appTitle + ' ${config.environment}',
      debugShowCheckedModeBanner: config.environment == 'dev',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      locale: appLocale,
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
      initialRoute: '/',
      routes: {
        '/': (_) => const WeatherHomePage(),
        '/event-detail': (_) => const WeatherEventDetailPage(),
        '/favorites': (_) => const FavoritesPage(),
        '/map': (_) => const MapPage(),
      },
    );
  }
}
